import Foundation

/// Resolves the App Store "App Preview" video (HLS) for an app.
///
/// The public iTunes Lookup/Search APIs do not expose preview videos, so the URL is read from
/// the app's public App Store web page (`serialized-server-data` JSON, first `"videoUrl"`).
/// Results (including "no video") are cached on disk so each page is downloaded at most once
/// per TTL, and page requests run one at a time, spaced apart, and retry after HTTP 429.
actor AppPreviewVideoService {
    static let shared = AppPreviewVideoService()

    private struct Entry: Codable {
        var url: String?
        var date: Date
    }

    private let hitTTL: TimeInterval = 7 * 24 * 3600
    private let missTTL: TimeInterval = 24 * 3600
    private let maxConcurrent = 1
    private let minRequestGap: TimeInterval = 1.5
    private var lastRequest: Date = .distantPast

    private var entries: [Int: Entry] = [:]
    private var inFlight: [Int: Task<URL?, Never>] = [:]
    private var running = 0
    private var waiters: [CheckedContinuation<Void, Never>] = []
    private let session: URLSession
    private let fileURL: URL

    init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 20
        configuration.httpAdditionalHeaders = [
            // A desktop UA is required: iOS UAs are redirected to itms-appss:// (opens the App Store app).
            "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15",
            "Accept-Language": "vi-VN,vi;q=0.9,en;q=0.8"
        ]
        session = URLSession(configuration: configuration)

        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        fileURL = caches.appendingPathComponent("app-preview-videos.json")
        if let data = try? Data(contentsOf: fileURL),
           let decoded = try? JSONDecoder().decode([Int: Entry].self, from: data) {
            entries = decoded
        }
    }

    /// Returns the HLS preview URL or `nil` when the app has no preview video (or it is unreachable).
    func videoURL(trackId: Int, storeURL: URL?) async -> URL? {
        if let entry = entries[trackId] {
            let age = Date().timeIntervalSince(entry.date)
            if entry.url != nil, age < hitTTL { return entry.url.flatMap(URL.init(string:)) }
            if entry.url == nil, age < missTTL { return nil }
        }
        if let task = inFlight[trackId] { return await task.value }

        let task = Task<URL?, Never> { await self.fetch(trackId: trackId, storeURL: storeURL) }
        inFlight[trackId] = task
        let result = await task.value
        inFlight[trackId] = nil
        return result
    }

    /// Resolves preview links for the first-screen apps in the background (in the given order), so the
    /// videos start immediately when the banners appear. Results land in the disk cache.
    nonisolated func prewarm(_ targets: [(trackId: Int, storeURL: URL?)]) {
        guard !ProcessInfo.processInfo.isLowPowerModeEnabled else { return }
        Task.detached(priority: .utility) {
            for target in targets {
                _ = await self.videoURL(trackId: target.trackId, storeURL: target.storeURL)
            }
        }
    }

    // MARK: - Fetching

    private func fetch(trackId: Int, storeURL: URL?) async -> URL? {
        await acquireSlot()
        defer { releaseSlot() }

        let pageURL = Self.pageURL(trackId: trackId, storeURL: storeURL)
        for _ in 0..<3 {
            let wait = minRequestGap - Date().timeIntervalSince(lastRequest)
            if wait > 0 { try? await Task.sleep(for: .seconds(wait)) }
            lastRequest = Date()

            do {
                let (bytes, response) = try await session.bytes(from: pageURL)
                let http = response as? HTTPURLResponse
                if http?.statusCode == 429 {
                    let retryAfter = Double(http?.value(forHTTPHeaderField: "Retry-After") ?? "") ?? 20
                    try? await Task.sleep(for: .seconds(min(retryAfter, 30) + 1))
                    continue
                }
                guard let http, (200..<300).contains(http.statusCode) else { return nil }
                // Stop reading as soon as the first `videoUrl` is found: no need to download the whole page.
                var buffer = Data()
                var found: URL?
                var scanned = 0
                let key = Data("\"videoUrl\":\"".utf8)
                var keyStart: Int?
                var searchFrom = 0
                for try await byte in bytes {
                    buffer.append(byte)
                    if buffer.count - scanned >= 16_384 {
                        scanned = buffer.count
                        // Only the newly received bytes are searched; rescanning the whole page each time is quadratic.
                        if keyStart == nil {
                            keyStart = buffer.range(of: key, in: searchFrom..<buffer.count)?.lowerBound
                            searchFrom = max(0, buffer.count - key.count)
                        }
                        if let keyStart, let url = Self.parseVideoURL(from: buffer[keyStart...]) { found = url; break }
                    }
                }
                if found == nil { found = Self.parseVideoURL(from: buffer) }
                entries[trackId] = Entry(url: found?.absoluteString, date: Date())
                persist()
                return found
            } catch {
                return nil // transient failure: do not cache, retry on next appearance
            }
        }
        return nil
    }

    private static func pageURL(trackId: Int, storeURL: URL?) -> URL {
        if let storeURL,
           var components = URLComponents(url: storeURL, resolvingAgainstBaseURL: false),
           components.host == "apps.apple.com" {
            components.query = nil
            components.scheme = "https" // store links often use itms-apps(s):// which URLSession rejects
            if let url = components.url { return url }
        }
        return URL(string: "https://apps.apple.com/vn/app/id\(trackId)")!
    }

    /// Extracts the first `"videoUrl":"...m3u8|mp4"` value from the page JSON.
    nonisolated static func parseVideoURL(from data: Data) -> URL? {
        let html = String(decoding: data, as: UTF8.self)
        guard let keyRange = html.range(of: "\"videoUrl\":\"") else { return nil }
        let tail = html[keyRange.upperBound...]
        guard let end = tail.firstIndex(of: "\"") else { return nil }
        let raw = String(tail[..<end]).replacingOccurrences(of: "\\/", with: "/")
        guard raw.hasPrefix("https://"), raw.contains(".m3u8") || raw.contains(".mp4") else { return nil }
        return URL(string: raw)
    }

    // MARK: - Concurrency gate + persistence

    private func acquireSlot() async {
        if running < maxConcurrent {
            running += 1
            return
        }
        await withCheckedContinuation { waiters.append($0) }
    }

    private func releaseSlot() {
        if waiters.isEmpty {
            running -= 1
        } else {
            waiters.removeFirst().resume()
        }
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(entries) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }
}

