import Foundation

/// Thread-safe `actor` wrapping Apple's official public RSS & iTunes Lookup/Search APIs.
/// Implements a 2-step batched fetch strategy (RSS IDs -> single Lookup of up to 25 IDs)
/// plus an in-memory TTL cache to respect Apple's ~20 req/min rate limit.
actor AppStoreAPIService {
    enum ChartKind: String, Sendable {
        case topFreeApps
        case topPaidApps
        case topFreeGames
        case topPaidGames

        func rssURL(country: String) -> URL? {
            let cc = country.lowercased()
            switch self {
            case .topFreeApps:
                return URL(string: "https://itunes.apple.com/\(cc)/rss/topfreeapplications/limit=25/json")
            case .topPaidApps:
                return URL(string: "https://itunes.apple.com/\(cc)/rss/toppaidapplications/limit=25/json")
            case .topFreeGames:
                return URL(string: "https://itunes.apple.com/\(cc)/rss/topfreeapplications/limit=25/genre=6014/json")
            case .topPaidGames:
                return URL(string: "https://itunes.apple.com/\(cc)/rss/toppaidapplications/limit=25/genre=6014/json")
            }
        }

        func marketingToolsRSSURL(country: String) -> URL? {
            let cc = country.lowercased()
            switch self {
            case .topFreeApps:
                return URL(string: "https://rss.applemarketingtools.com/api/v2/\(cc)/apps/top-free/25/apps.json")
            case .topPaidApps:
                return URL(string: "https://rss.applemarketingtools.com/api/v2/\(cc)/apps/top-paid/25/apps.json")
            case .topFreeGames, .topPaidGames:
                return nil
            }
        }

        var sectionType: AppSectionType {
            switch self {
            case .topFreeApps, .topPaidApps: .app
            case .topFreeGames, .topPaidGames: .game
            }
        }
    }

    enum APIError: Error, LocalizedError {
        case invalidURL
        case invalidHTTPStatus(Int)

        var errorDescription: String? {
            switch self {
            case .invalidURL:
                "Could not construct a valid App Store API URL."
            case .invalidHTTPStatus(let code):
                "App Store API returned HTTP status \(code)."
            }
        }
    }

    private struct CacheEntry {
        let items: [AppItem]
        let timestamp: Date
    }

    private let session: URLSession
    private let defaultCountry: String
    private let cacheTTL: TimeInterval

    private var chartCache: [String: CacheEntry] = [:]
    private var genreCache: [String: CacheEntry] = [:]
    private var idLookupCache: [String: CacheEntry] = [:]
    private var searchCache: [String: CacheEntry] = [:]

    init(
        session: URLSession = .shared,
        country: String = "vn",
        cacheTTL: TimeInterval = 300 // 5 minutes
    ) {
        self.session = session
        self.defaultCountry = country.lowercased()
        self.cacheTTL = cacheTTL
    }

    // MARK: - 1. Two-Step Top Chart Fetching (RSS -> Single Batched Lookup)

    func fetchTopChart(
        _ kind: ChartKind,
        country: String? = nil,
        maxItems: Int = 18
    ) async throws -> [AppItem] {
        let resolvedCountry = (country ?? defaultCountry).lowercased()
        let cacheKey = "\(resolvedCountry)::\(kind.rawValue)::\(maxItems)"

        if let cached = chartCache[cacheKey], Date().timeIntervalSince(cached.timestamp) < cacheTTL {
            return cached.items
        }

        // Step 1: Fetch ordered App IDs from Apple RSS (max 25 IDs)
        let orderedIDs = try await fetchChartIDs(kind: kind, country: resolvedCountry)
        let batchIDs = Array(orderedIDs.prefix(25))
        guard !batchIDs.isEmpty else { return [] }

        // Step 2: Single batched Lookup request for up to 25 IDs
        let dtos = try await performBatchedLookup(ids: batchIDs, country: resolvedCountry)
        let dtoByTrackID = Dictionary(
            dtos.compactMap { dto -> (Int, ITunesAppDTO)? in
                guard let id = dto.trackId else { return nil }
                return (id, dto)
            },
            uniquingKeysWith: { first, _ in first }
        )

        var mapped: [AppItem] = []
        var rank = 1

        for rawID in batchIDs {
            guard let trackID = Int(rawID), let dto = dtoByTrackID[trackID] else { continue }

            // Keep Apps charts focused on apps and Games charts focused on games
            if kind.sectionType == .app && dto.isGame { continue }
            if kind.sectionType == .game && !dto.isGame { continue }

            if let item = dto.toAppItem(rank: rank, forcedSectionType: kind.sectionType) {
                mapped.append(item)
                rank += 1
                if mapped.count >= maxItems { break }
            }
        }

        chartCache[cacheKey] = CacheEntry(items: mapped, timestamp: Date())
        return mapped
    }

    // MARK: - 2. Batch Lookup by Specific App IDs (Today & Featured Banners)

    func fetchApps(byIds ids: [Int], country: String? = nil) async throws -> [AppItem] {
        let resolvedCountry = (country ?? defaultCountry).lowercased()
        let limitedIDs = Array(ids.prefix(25))
        guard !limitedIDs.isEmpty else { return [] }

        let idStrings = limitedIDs.map(String.init)
        let cacheKey = "\(resolvedCountry)::ids::\(idStrings.joined(separator: ","))"

        if let cached = idLookupCache[cacheKey], Date().timeIntervalSince(cached.timestamp) < cacheTTL {
            return cached.items
        }

        let dtos = try await performBatchedLookup(ids: idStrings, country: resolvedCountry)
        let dtoByTrackID = Dictionary(
            dtos.compactMap { dto -> (Int, ITunesAppDTO)? in
                guard let id = dto.trackId else { return nil }
                return (id, dto)
            },
            uniquingKeysWith: { first, _ in first }
        )

        // Preserve caller's requested ID order
        let orderedItems = limitedIDs.compactMap { id -> AppItem? in
            dtoByTrackID[id]?.toAppItem(rank: nil, forcedSectionType: nil)
        }

        idLookupCache[cacheKey] = CacheEntry(items: orderedItems, timestamp: Date())
        return orderedItems
    }

    // MARK: - 3. Live App Store Search

    func searchApps(
        query: String,
        country: String? = nil,
        limit: Int = 20
    ) async throws -> [AppItem] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        let resolvedCountry = (country ?? defaultCountry).lowercased()
        let cacheKey = "\(resolvedCountry)::search::\(trimmed.lowercased())::\(limit)"

        if let cached = searchCache[cacheKey], Date().timeIntervalSince(cached.timestamp) < cacheTTL {
            return cached.items
        }

        var components = URLComponents(string: "https://itunes.apple.com/search")
        components?.queryItems = [
            URLQueryItem(name: "term", value: trimmed),
            URLQueryItem(name: "country", value: resolvedCountry),
            URLQueryItem(name: "lang", value: languageCode(for: resolvedCountry)),
            URLQueryItem(name: "entity", value: "software"),
            URLQueryItem(name: "limit", value: "\(limit)")
        ]

        guard let url = components?.url else { throw APIError.invalidURL }

        let data = try await fetchData(from: url)
        let decoded = try JSONDecoder().decode(ITunesLookupResponse.self, from: data)
        let items = (decoded.results?.elements ?? []).compactMap {
            $0.toAppItem(rank: nil, forcedSectionType: nil)
        }

        searchCache[cacheKey] = CacheEntry(items: items, timestamp: Date())
        return items
    }

    // MARK: - 4. Top Charts by Apple Genre ID (RSS -> Single Batched Lookup)

    /// Fetches top free or paid apps for a specific Apple App Store `genreId` (e.g. `6008` Photo & Video,
    /// `7001` Action Games) using a 2-step RSS + single batched Lookup call with in-memory caching.
    func fetchTopByGenre(
        genreId: Int,
        isPaid: Bool = false,
        limit: Int = 15,
        country: String? = nil
    ) async throws -> [AppItem] {
        let resolvedCountry = (country ?? defaultCountry).lowercased()
        let clampedLimit = min(max(limit, 1), 25)
        let cacheKey = "\(resolvedCountry)::genre::\(genreId)::\(isPaid)::\(clampedLimit)"

        if let cached = genreCache[cacheKey], Date().timeIntervalSince(cached.timestamp) < cacheTTL {
            return cached.items
        }

        let feedType = isPaid ? "toppaidapplications" : "topfreeapplications"
        guard let rssURL = URL(string: "https://itunes.apple.com/\(resolvedCountry)/rss/\(feedType)/limit=\(clampedLimit)/genre=\(genreId)/json") else {
            throw APIError.invalidURL
        }

        let rssData = try await fetchData(from: rssURL)
        let decodedRSS = try JSONDecoder().decode(ITunesRSSResponse.self, from: rssData)
        let orderedIDs = Array((decodedRSS.feed?.entry?.elements ?? []).compactMap { $0.id?.attributes?.imID }.prefix(25))
        guard !orderedIDs.isEmpty else { return [] }

        let dtos = try await performBatchedLookup(ids: orderedIDs, country: resolvedCountry)
        let dtoByTrackID = Dictionary(
            dtos.compactMap { dto -> (Int, ITunesAppDTO)? in
                guard let id = dto.trackId else { return nil }
                return (id, dto)
            },
            uniquingKeysWith: { first, _ in first }
        )

        let forcedSection: AppSectionType? = (genreId >= 7000 || genreId == 6014) ? .game : nil
        var mapped: [AppItem] = []
        var rank = 1

        for rawID in orderedIDs {
            guard let trackID = Int(rawID), let dto = dtoByTrackID[trackID] else { continue }
            if let item = dto.toAppItem(rank: rank, forcedSectionType: forcedSection) {
                mapped.append(item)
                rank += 1
            }
        }

        genreCache[cacheKey] = CacheEntry(items: mapped, timestamp: Date())
        return mapped
    }

    // MARK: - 5. Editorial Topic Feed (iTunes Search with Endpoint Caching)

    /// Fetches real apps matching an editorial topic keyword (e.g. `"Photo Editor"`, `"Open World"`)
    /// with per-(keyword, country) caching to avoid redundant API calls.
    func fetchTopicFeed(
        keyword: String,
        limit: Int = 15,
        country: String? = nil
    ) async throws -> [AppItem] {
        try await searchApps(query: keyword, country: country, limit: limit)
    }

    /// Clears all in-memory API response caches (used on manual refresh or country switch).
    func clearCache() {
        chartCache.removeAll()
        genreCache.removeAll()
        idLookupCache.removeAll()
        searchCache.removeAll()
    }

    // MARK: - Private Network Helpers

    private func fetchChartIDs(kind: ChartKind, country: String) async throws -> [String] {
        // Primary: Classic iTunes RSS feed (supports both Apps and Games genre=6014 reliably)
        if let rssURL = kind.rssURL(country: country) {
            do {
                let data = try await fetchData(from: rssURL)
                let decoded = try JSONDecoder().decode(ITunesRSSResponse.self, from: data)
                let ids = (decoded.feed?.entry?.elements ?? []).compactMap { $0.id?.attributes?.imID }
                if !ids.isEmpty { return ids }
            } catch {
                // Fall through to Marketing Tools RSS if available
            }
        }

        // Secondary: Apple Marketing Tools RSS feed
        if let marketingURL = kind.marketingToolsRSSURL(country: country) {
            let data = try await fetchData(from: marketingURL)
            let decoded = try JSONDecoder().decode(MarketingToolsRSSResponse.self, from: data)
            return (decoded.feed?.results?.elements ?? []).compactMap(\.id)
        }

        return []
    }

    private func performBatchedLookup(ids: [String], country: String) async throws -> [ITunesAppDTO] {
        var components = URLComponents(string: "https://itunes.apple.com/lookup")
        components?.queryItems = [
            URLQueryItem(name: "id", value: ids.joined(separator: ",")),
            URLQueryItem(name: "country", value: country),
            URLQueryItem(name: "lang", value: languageCode(for: country))
        ]

        guard let url = components?.url else { throw APIError.invalidURL }

        let data = try await fetchData(from: url)
        let decoded = try JSONDecoder().decode(ITunesLookupResponse.self, from: data)
        return decoded.results?.elements ?? []
    }

    private func fetchData(from url: URL) async throws -> Data {
        var request = URLRequest(url: url, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 15)
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await session.data(for: request)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw APIError.invalidHTTPStatus(http.statusCode)
        }
        return data
    }

    private func languageCode(for country: String) -> String {
        country == "vn" ? "vi_vn" : "en_us"
    }
}
