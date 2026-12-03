import Foundation

// MARK: - APICacheKey

/// Composite cache key uniquely identifying an App Store API response across feeds, genres, regions, and limits.
struct APICacheKey: Hashable, Sendable {
    let feedType: String
    let genreId: Int?
    let country: String
    let limit: Int

    init(
        feedType: String,
        genreId: Int? = nil,
        country: String,
        limit: Int
    ) {
        self.feedType = feedType
        self.genreId = genreId
        self.country = country.lowercased()
        self.limit = limit
    }

    /// Filesystem-safe deterministic JSON filename inside the Caches directory.
    var diskFilename: String {
        let safeFeed = feedType
            .lowercased()
            .replacingOccurrences(of: "[^a-z0-9_-]", with: "_", options: .regularExpression)
            .prefix(80)
        let genrePart = genreId.map { "g\($0)" } ?? "global"
        let safeCountry = country
            .lowercased()
            .replacingOccurrences(of: "[^a-z0-9]", with: "", options: .regularExpression)
        return "\(safeFeed)_\(genrePart)_\(safeCountry)_l\(limit).json"
    }
}

// MARK: - APIRateLimiter

/// Lightweight async concurrency limiter & request pacer protecting Apple's public iTunes API
/// from rate limits (HTTP 403 / 429):
/// - Allows up to `maxRSSConcurrent` (default `6`) parallel static CDN RSS requests so initial launch
///   and category browsing finish in a single round-trip.
/// - Caps `/lookup` & `/search` calls (`paced == true`) to at most `maxPacedConcurrent` (default `2`)
///   with a minimum `150ms` spacing between calls.
actor APIRateLimiter {
    static let shared = APIRateLimiter()

    private let maxRSSConcurrent: Int
    private let maxPacedConcurrent: Int
    private let minLookupSearchSpacing: TimeInterval

    private var activeRSSCount: Int = 0
    private var rssWaiters: [CheckedContinuation<Void, Never>] = []

    private var activePacedCount: Int = 0
    private var pacedWaiters: [CheckedContinuation<Void, Never>] = []
    private var lastPacedRequestDate: Date = .distantPast

    init(
        maxRSSConcurrent: Int = 6,
        maxPacedConcurrent: Int = 2,
        minLookupSearchSpacing: TimeInterval = 0.15
    ) {
        self.maxRSSConcurrent = max(1, maxRSSConcurrent)
        self.maxPacedConcurrent = max(1, maxPacedConcurrent)
        self.minLookupSearchSpacing = minLookupSearchSpacing
    }

    /// Executes `operation` using the fast 6-slot CDN pool for RSS or the 2-slot paced pool for `/lookup` & `/search`.
    func withPermit<T: Sendable>(
        paced: Bool = false,
        operation: @Sendable () async throws -> T
    ) async throws -> T {
        try Task.checkCancellation()
        if paced {
            await acquirePacedSlot()
        } else {
            await acquireRSSSlot()
        }
        defer {
            if paced {
                releasePacedSlot()
            } else {
                releaseRSSSlot()
            }
        }

        try Task.checkCancellation()
        if paced {
            await enforcePacing()
            try Task.checkCancellation()
        }

        return try await operation()
    }

    private func acquireRSSSlot() async {
        if activeRSSCount < maxRSSConcurrent {
            activeRSSCount += 1
            return
        }
        await withCheckedContinuation { continuation in
            rssWaiters.append(continuation)
        }
    }

    private func releaseRSSSlot() {
        if !rssWaiters.isEmpty {
            let next = rssWaiters.removeFirst()
            next.resume()
        } else {
            activeRSSCount = max(0, activeRSSCount - 1)
        }
    }

    private func acquirePacedSlot() async {
        if activePacedCount < maxPacedConcurrent {
            activePacedCount += 1
            return
        }
        await withCheckedContinuation { continuation in
            pacedWaiters.append(continuation)
        }
    }

    private func releasePacedSlot() {
        if !pacedWaiters.isEmpty {
            let next = pacedWaiters.removeFirst()
            next.resume()
        } else {
            activePacedCount = max(0, activePacedCount - 1)
        }
    }

    private func enforcePacing() async {
        let elapsed = Date().timeIntervalSince(lastPacedRequestDate)
        if elapsed < minLookupSearchSpacing {
            let remainingNs = UInt64((minLookupSearchSpacing - elapsed) * 1_000_000_000)
            try? await Task.sleep(nanoseconds: remainingNs)
        }
        lastPacedRequestDate = Date()
    }
}

// MARK: - APICacheManager

/// Thread-safe `actor` implementing a 2-tier (Memory + Disk `Caches`) JSON response cache with:
/// - **6-hour TTL** for RSS category/global charts (`rssChartTTL`)
/// - **24-hour TTL** for `/lookup` full app details (`lookupDetailTTL`)
/// - **In-flight deduplication** so concurrent callers share a single network `Task`
/// - **Stale Disk Cache fallback** if Apple returns HTTP 403/429 or network fails
actor APICacheManager {
    private struct CacheEnvelope: Codable, Sendable {
        let savedAt: Date
        let items: [AppItem]
    }

    static let shared = APICacheManager()

    /// 6-hour disk/memory TTL for RSS genre and global charts.
    static let rssChartTTL: TimeInterval = 6 * 60 * 60
    /// 24-hour disk/memory TTL for individual `/lookup` app detail payloads.
    static let lookupDetailTTL: TimeInterval = 24 * 60 * 60

    private let defaultTTL: TimeInterval
    private let cacheDirectoryURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    private var memoryCache: [APICacheKey: CacheEnvelope] = [:]
    private var inFlightTasks: [APICacheKey: Task<[AppItem], Error>] = [:]

    init(
        ttl: TimeInterval = APICacheManager.rssChartTTL,
        subdirectoryName: String = "AppStoreAPICache"
    ) {
        self.defaultTTL = ttl

        let baseCachesURL = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        let dirURL = baseCachesURL.appendingPathComponent(subdirectoryName, isDirectory: true)
        self.cacheDirectoryURL = dirURL

        let jsonEncoder = JSONEncoder()
        jsonEncoder.dateEncodingStrategy = .iso8601
        self.encoder = jsonEncoder

        let jsonDecoder = JSONDecoder()
        jsonDecoder.dateDecodingStrategy = .iso8601
        self.decoder = jsonDecoder

        try? FileManager.default.createDirectory(at: dirURL, withIntermediateDirectories: true)
    }

    // MARK: - Public API

    /// Returns cached items from Memory or Disk if within `ttl`; otherwise deduplicates
    /// concurrent requests into a single in-flight `Task`, executes `fetcher`, and persists the result.
    /// If `fetcher` fails (e.g. HTTP 403/429 rate limit or offline), gracefully falls back to stale
    /// Disk Cache instead of returning an empty screen.
    func cachedOrFetch(
        for key: APICacheKey,
        ttl: TimeInterval? = nil,
        fetcher: @escaping @Sendable () async throws -> [AppItem]
    ) async throws -> [AppItem] {
        let effectiveTTL = ttl ?? defaultTTL

        // 1. Fast path: Memory cache hit
        if let memEntry = memoryCache[key], !isExpired(memEntry.savedAt, ttl: effectiveTTL) {
            return memEntry.items
        }

        // 2. Warm path: Disk cache hit (keep reference to stale entry as emergency fallback)
        let diskEntry = readFromDisk(for: key)
        if let diskEntry, !isExpired(diskEntry.savedAt, ttl: effectiveTTL) {
            memoryCache[key] = diskEntry
            return diskEntry.items
        }

        // 3. In-flight deduplication: share an existing network Task if one is already running for this key
        if let existingTask = inFlightTasks[key] {
            do {
                return try await existingTask.value
            } catch {
                if let stale = diskEntry?.items, !stale.isEmpty {
                    return stale
                }
                throw error
            }
        }

        // 4. Cold path: create and track a single network fetch Task
        let task = Task<[AppItem], Error> {
            try await fetcher()
        }
        inFlightTasks[key] = task

        do {
            let items = try await task.value
            inFlightTasks[key] = nil

            if !items.isEmpty {
                let envelope = CacheEnvelope(savedAt: Date(), items: items)
                memoryCache[key] = envelope
                writeToDisk(envelope, for: key)
                return items
            }

            // Empty live response -> fall back to stale cache if available
            if let stale = diskEntry?.items, !stale.isEmpty {
                return stale
            }
            return items
        } catch {
            inFlightTasks[key] = nil
            // Respect explicit task cancellation immediately
            if error is CancellationError || Task.isCancelled {
                throw error
            }
            // Rate-limit (403/429) or transient network error -> serve stale disk cache instead of blank UI
            if let stale = diskEntry?.items, !stale.isEmpty {
                memoryCache[key] = CacheEnvelope(savedAt: Date(), items: stale)
                return stale
            }
            throw error
        }
    }

    /// Reads fresh cached items synchronously within the actor without triggering a network request.
    func cachedItems(for key: APICacheKey, ttl: TimeInterval? = nil) -> [AppItem]? {
        let effectiveTTL = ttl ?? defaultTTL
        if let memEntry = memoryCache[key], !isExpired(memEntry.savedAt, ttl: effectiveTTL) {
            return memEntry.items
        }
        if let diskEntry = readFromDisk(for: key), !isExpired(diskEntry.savedAt, ttl: effectiveTTL) {
            memoryCache[key] = diskEntry
            return diskEntry.items
        }
        return nil
    }

    /// Reads disk cache even if expired (used as emergency fallback on HTTP 403/429).
    func staleCachedItems(for key: APICacheKey) -> [AppItem]? {
        if let memEntry = memoryCache[key] {
            return memEntry.items
        }
        return readFromDisk(for: key)?.items
    }

    /// Saves items explicitly to both Memory and Disk caches.
    func store(_ items: [AppItem], for key: APICacheKey) {
        guard !items.isEmpty else { return }
        let envelope = CacheEnvelope(savedAt: Date(), items: items)
        memoryCache[key] = envelope
        writeToDisk(envelope, for: key)
    }

    /// Clears all in-memory and on-disk cached API responses (e.g. on manual pull-to-refresh or region switch).
    func clearAll() {
        memoryCache.removeAll()
        inFlightTasks.values.forEach { $0.cancel() }
        inFlightTasks.removeAll()

        if let files = try? FileManager.default.contentsOfDirectory(
            at: cacheDirectoryURL,
            includingPropertiesForKeys: nil
        ) {
            for fileURL in files {
                try? FileManager.default.removeItem(at: fileURL)
            }
        }
    }

    // MARK: - Private Disk Helpers

    private func isExpired(_ savedAt: Date, ttl: TimeInterval) -> Bool {
        Date().timeIntervalSince(savedAt) >= ttl
    }

    private func fileURL(for key: APICacheKey) -> URL {
        cacheDirectoryURL.appendingPathComponent(key.diskFilename, isDirectory: false)
    }

    private func readFromDisk(for key: APICacheKey) -> CacheEnvelope? {
        let url = fileURL(for: key)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? decoder.decode(CacheEnvelope.self, from: data)
    }

    private func writeToDisk(_ envelope: CacheEnvelope, for key: APICacheKey) {
        let url = fileURL(for: key)
        guard let data = try? encoder.encode(envelope) else { return }
        try? data.write(to: url, options: .atomic)
    }
}
