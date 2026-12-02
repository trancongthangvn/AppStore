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

// MARK: - APICacheManager

/// Thread-safe `actor` implementing a 2-tier (Memory + Disk `Caches`) JSON response cache
/// with a 30-minute TTL and in-flight request deduplication so concurrent views requesting
/// the same `(feedType, genreId, country, limit)` share a single network `Task`.
actor APICacheManager {
    private struct CacheEnvelope: Codable, Sendable {
        let savedAt: Date
        let items: [AppItem]
    }

    static let shared = APICacheManager()

    private let ttl: TimeInterval
    private let cacheDirectoryURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    private var memoryCache: [APICacheKey: CacheEnvelope] = [:]
    private var inFlightTasks: [APICacheKey: Task<[AppItem], Error>] = [:]

    init(
        ttl: TimeInterval = 30 * 60, // 30 minutes
        subdirectoryName: String = "AppStoreAPICache"
    ) {
        self.ttl = ttl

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

    /// Returns cached items from Memory or Disk if within TTL; otherwise deduplicates
    /// concurrent requests into a single in-flight `Task`, executes `fetcher`, and persists the result.
    func cachedOrFetch(
        for key: APICacheKey,
        fetcher: @escaping @Sendable () async throws -> [AppItem]
    ) async throws -> [AppItem] {
        // 1. Fast path: Memory cache hit
        if let memEntry = memoryCache[key], !isExpired(memEntry.savedAt) {
            return memEntry.items
        }

        // 2. Warm path: Disk cache hit
        if let diskEntry = readFromDisk(for: key) {
            if !isExpired(diskEntry.savedAt) {
                memoryCache[key] = diskEntry
                return diskEntry.items
            } else {
                removeDiskFile(for: key)
            }
        }

        // 3. In-flight deduplication: share an existing network Task if one is already running for this key
        if let existingTask = inFlightTasks[key] {
            return try await existingTask.value
        }

        // 4. Cold path: create and track a single network fetch Task
        let task = Task<[AppItem], Error> {
            try await fetcher()
        }
        inFlightTasks[key] = task

        do {
            let items = try await task.value
            inFlightTasks[key] = nil

            // Persist non-empty results to both Memory and Disk
            if !items.isEmpty {
                let envelope = CacheEnvelope(savedAt: Date(), items: items)
                memoryCache[key] = envelope
                writeToDisk(envelope, for: key)
            }
            return items
        } catch {
            inFlightTasks[key] = nil
            throw error
        }
    }

    /// Reads cached items synchronously within the actor without triggering a network request.
    func cachedItems(for key: APICacheKey) -> [AppItem]? {
        if let memEntry = memoryCache[key], !isExpired(memEntry.savedAt) {
            return memEntry.items
        }
        if let diskEntry = readFromDisk(for: key), !isExpired(diskEntry.savedAt) {
            memoryCache[key] = diskEntry
            return diskEntry.items
        }
        return nil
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

    /// Removes expired JSON files from disk to keep cache storage lean.
    func pruneExpiredDiskEntries() {
        guard let files = try? FileManager.default.contentsOfDirectory(
            at: cacheDirectoryURL,
            includingPropertiesForKeys: nil
        ) else {
            return
        }

        for fileURL in files where fileURL.pathExtension == "json" {
            guard let data = try? Data(contentsOf: fileURL),
                  let envelope = try? decoder.decode(CacheEnvelope.self, from: data) else {
                try? FileManager.default.removeItem(at: fileURL)
                continue
            }
            if isExpired(envelope.savedAt) {
                try? FileManager.default.removeItem(at: fileURL)
            }
        }
    }

    // MARK: - Private Disk Helpers

    private func isExpired(_ savedAt: Date) -> Bool {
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

    private func removeDiskFile(for key: APICacheKey) {
        let url = fileURL(for: key)
        try? FileManager.default.removeItem(at: url)
    }
}
