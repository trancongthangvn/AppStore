import UIKit

/// Minimal remote image pipeline: RAM `NSCache` (synchronous 0ms hit) -> direct download of the original URL.
///
/// Disk caching is delegated to the system: `URLSession.shared` goes through `URLCache.shared`
/// (200 MB, configured in `AppStoreApp`), so no manual disk cache, URL rewriting or prefetcher is needed.
final class ImageCache: @unchecked Sendable {
    static let shared = ImageCache()

    private let cache: NSCache<NSURL, UIImage> = {
        let cache = NSCache<NSURL, UIImage>()
        cache.countLimit = 400
        cache.totalCostLimit = 160 * 1024 * 1024
        return cache
    }()

    private init() {}

    /// Synchronous RAM lookup, safe to call while building a view body.
    func cachedMemoryImage(for url: URL) -> UIImage? {
        cache.object(forKey: url as NSURL)
    }

    private let lock = NSLock()
    private var inFlight: [URL: Task<UIImage?, Never>] = [:]

    private static let diskDirectory: URL? = {
        guard let base = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first else { return nil }
        let dir = base.appendingPathComponent("image-cache", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }()

    private static func diskFile(for url: URL) -> URL? {
        guard let dir = diskDirectory else { return nil }
        var hash: UInt64 = 14695981039346656037
        for byte in url.absoluteString.utf8 { hash = (hash ^ UInt64(byte)) &* 1099511628211 }
        return dir.appendingPathComponent(String(hash, radix: 16))
    }

    /// Returns the cached image or loads it: RAM -> own disk cache (no network, survives relaunch) -> download.
    /// Concurrent requests for the same URL (prefetch + view) share one task.
    func image(for url: URL) async -> UIImage? {
        if let hit = cachedMemoryImage(for: url) { return hit }

        let (task, isOwner): (Task<UIImage?, Never>, Bool) = lock.withLock {
            if let running = inFlight[url] { return (running, false) }
            let created = Task<UIImage?, Never>(priority: .userInitiated) { await self.load(url) }
            inFlight[url] = created
            return (created, true)
        }

        let result = await task.value
        if isOwner { lock.withLock { inFlight[url] = nil } }
        return result
    }

    private func load(_ url: URL) async -> UIImage? {
        let file = Self.diskFile(for: url)
        var data: Data?
        if let file, let cached = try? Data(contentsOf: file, options: .mappedIfSafe) { data = cached }

        if data == nil {
            guard let (downloaded, response) = try? await URLSession.shared.data(from: url),
                  (response as? HTTPURLResponse).map({ (200..<300).contains($0.statusCode) }) ?? true else {
                return nil
            }
            data = downloaded
            if let file, UIImage(data: downloaded) != nil { try? downloaded.write(to: file, options: .atomic) }
        }

        guard let data, let decoded = UIImage(data: data) else { return nil }
        let image = await decoded.byPreparingForDisplay() ?? decoded
        let cost = Int(image.size.width * image.size.height * image.scale * image.scale * 4)
        cache.setObject(image, forKey: url as NSURL, cost: cost)
        return image
    }

    /// Rewrites an `mzstatic` URL (`.../1920x1920bb.jpg`) to a smaller box that still covers `targetSize`
    /// at ~3.5x. Other URLs, and URLs already small enough, are returned unchanged.
    static func sized(_ url: URL, for targetSize: CGSize?) -> URL {
        guard let targetSize, url.host?.hasSuffix("mzstatic.com") == true else { return url }
        let wanted = min(1400, max(300, Int(max(targetSize.width, targetSize.height) * 3.5)))
        let string = url.absoluteString
        guard let range = string.range(of: #"/(\d+)x(\d+)bb(-\d+)?\.(jpg|png|webp)$"#, options: .regularExpression) else {
            return url
        }
        let current = string[range].split(separator: "x").first.flatMap { Int($0.dropFirst()) } ?? 0
        guard current > wanted else { return url }
        return URL(string: string.replacingCharacters(in: range, with: "/\(wanted)x\(wanted)bb.jpg")) ?? url
    }

    /// Fire-and-forget warm-up for the few images the first screen needs.
    func prefetch(_ urls: [URL?], targetSize: CGSize?) {
        for url in urls.compactMap({ $0 }) {
            let sized = Self.sized(url, for: targetSize)
            guard cachedMemoryImage(for: sized) == nil else { continue }
            Task.detached(priority: .userInitiated) { _ = await ImageCache.shared.image(for: sized) }
        }
    }

    func clearMemoryCache() {
        cache.removeAllObjects()
    }
}
