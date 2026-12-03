import Foundation

// MARK: - ChartFeedType

/// Official Apple App Store RSS chart feed types supporting Top Free, Top Paid, and Top Grossing.
enum ChartFeedType: String, CaseIterable, Hashable, Sendable {
    case topFree = "topfreeapplications"
    case topPaid = "toppaidapplications"
    case topGrossing = "topgrossingapplications"

    /// Corresponding path slug on `rss.applemarketingtools.com`, when supported.
    var marketingToolsSlug: String? {
        switch self {
        case .topFree: "top-free"
        case .topPaid: "top-paid"
        case .topGrossing: nil
        }
    }
}

// MARK: - AppStoreAPIService

/// Thread-safe `actor` wrapping Apple's official public RSS & iTunes Lookup/Search APIs.
/// Uses an **RSS-First + On-Demand Lazy Lookup** architecture:
/// - Global & Genre charts parse lightweight `AppItem`s directly from RSS JSON in **1 single HTTP request**
///   (zero `/lookup` storms) with a **6-hour** Disk + Memory cache (`APICacheManager.rssChartTTL`).
/// - Full app metadata & screenshots are fetched on-demand via `fetchAppDetail(trackId:country:)`
///   with a **24-hour** Disk + Memory cache (`APICacheManager.lookupDetailTTL`), or in a single 5-ID
///   batch for Featured Banners (`lookupTopSpotlights`).
/// - Protected by `APIRateLimiter` (max 2 concurrent Apple API requests, >= 150ms pacing on `/lookup` & `/search`),
///   automatic 1-time retry after `1.2s` on HTTP 403/429, and stale Disk Cache fallback.
actor AppStoreAPIService {
    enum ChartKind: String, Sendable {
        case topFreeApps
        case topPaidApps
        case topFreeGames
        case topPaidGames

        var feedType: ChartFeedType {
            switch self {
            case .topFreeApps, .topFreeGames: .topFree
            case .topPaidApps, .topPaidGames: .topPaid
            }
        }

        var genreId: Int? {
            switch self {
            case .topFreeApps, .topPaidApps: nil
            case .topFreeGames, .topPaidGames: AppleGenreCatalog.gamesRootGenreId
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

    /// Apple iTunes Lookup API safe batch size per HTTP request.
    private static let lookupBatchSize = 50

    private let session: URLSession
    private let defaultCountry: String
    private let cacheManager: APICacheManager
    private let rateLimiter: APIRateLimiter

    init(
        session: URLSession = .shared,
        country: String = "vn",
        cacheManager: APICacheManager = .shared,
        rateLimiter: APIRateLimiter = .shared
    ) {
        self.session = session
        self.defaultCountry = country.lowercased()
        self.cacheManager = cacheManager
        self.rateLimiter = rateLimiter
    }

    // MARK: - 1. RSS-First Global Top Charts (1 HTTP Request, Zero /lookup)

    /// Fetches up to Top 100 global chart items directly from Apple RSS JSON (**1 request only**,
    /// no `/lookup` calls), cached for **6 hours** on Disk & Memory with stale fallback.
    func fetchGlobalChart(
        type: ChartFeedType,
        limit: Int = 100,
        country: String = "vn"
    ) async throws -> [AppItem] {
        let resolvedCountry = country.lowercased()
        let clampedLimit = min(max(limit, 1), 100)
        let cacheKey = APICacheKey(
            feedType: "rss_global_\(type.rawValue)",
            genreId: nil,
            country: resolvedCountry,
            limit: clampedLimit
        )

        return try await cacheManager.cachedOrFetch(
            for: cacheKey,
            ttl: APICacheManager.rssChartTTL
        ) { [self] in
            try await self.fetchGlobalChartRSSItems(
                type: type,
                limit: clampedLimit,
                country: resolvedCountry
            )
        }
    }

    // MARK: - 2. RSS-First Per-Genre Top Charts (1 HTTP Request, Zero /lookup)

    /// Fetches up to Top 100 items for any of the 40 VN genres directly from Apple's RSS JSON
    /// (**1 request only**, no `/lookup` calls), cached for **6 hours** on Disk & Memory with stale fallback.
    func fetchGenreChart(
        genreId: Int,
        type: ChartFeedType = .topFree,
        limit: Int = 100,
        country: String = "vn"
    ) async throws -> [AppItem] {
        let resolvedCountry = country.lowercased()
        let clampedLimit = min(max(limit, 1), 100)
        let cacheKey = APICacheKey(
            feedType: "rss_\(type.rawValue)",
            genreId: genreId,
            country: resolvedCountry,
            limit: clampedLimit
        )

        return try await cacheManager.cachedOrFetch(
            for: cacheKey,
            ttl: APICacheManager.rssChartTTL
        ) { [self] in
            guard let rssURL = URL(
                string: "https://itunes.apple.com/\(resolvedCountry)/rss/\(type.rawValue)/limit=\(clampedLimit)/genre=\(genreId)/json"
            ) else {
                throw APIError.invalidURL
            }

            let rssData = try await self.fetchData(from: rssURL, paced: false)
            let decodedRSS = try JSONDecoder().decode(ITunesRSSResponse.self, from: rssData)
            let forcedSection: AppSectionType? = AppleGenreCatalog.isGameGenre(genreId) ? .game : nil

            var mapped: [AppItem] = []
            var rank = 1
            for entry in decodedRSS.feed?.entry?.elements ?? [] {
                if let item = entry.toLightweightAppItem(rank: rank, forcedSectionType: forcedSection) {
                    mapped.append(item)
                    rank += 1
                }
            }
            return mapped
        }
    }

    // MARK: - 3. On-Demand Single-App Full Detail Lookup (24h Disk Cache)

    /// Fetches full App Store metadata (HD screenshots, ratings, release notes, description, size)
    /// for a single `trackId` when the user opens `AppDetailView`. Cached on Disk & Memory for **24 hours**.
    func fetchAppDetail(trackId: Int, country: String = "vn") async throws -> AppItem? {
        let resolvedCountry = country.lowercased()
        let cacheKey = APICacheKey(
            feedType: "detail_\(trackId)",
            genreId: nil,
            country: resolvedCountry,
            limit: 1
        )

        let items = try await cacheManager.cachedOrFetch(
            for: cacheKey,
            ttl: APICacheManager.lookupDetailTTL
        ) { [self] in
            let dtos = try await self.performSingleLookupChunk(
                ids: [trackId],
                country: resolvedCountry,
                lang: self.languageCode(for: resolvedCountry)
            )
            return dtos.compactMap { $0.toAppItem(rank: nil, forcedSectionType: nil) }
        }
        return items.first
    }

    // MARK: - 4. Batched Lookup (Max 50 IDs/Request, Top-5 Banner Enrichment)

    /// Enriches up to 5 spotlight apps (Featured Banner / Screenshot Spotlight) in 1 single `/lookup` call.
    func lookupTopSpotlights(trackIds: [Int], country: String = "vn") async throws -> [AppItem] {
        let limited = Array(trackIds.prefix(5))
        guard !limited.isEmpty else { return [] }
        let resolvedCountry = country.lowercased()
        let sig = limited.map(String.init).joined(separator: "-")
        let cacheKey = APICacheKey(
            feedType: "spotlight_\(sig)",
            genreId: nil,
            country: resolvedCountry,
            limit: limited.count
        )

        return try await cacheManager.cachedOrFetch(
            for: cacheKey,
            ttl: APICacheManager.lookupDetailTTL
        ) { [self] in
            try await self.lookupAppsBatched(trackIds: limited, country: resolvedCountry)
        }
    }

    /// Looks up full App Store metadata for an array of `trackIds`, automatically splitting into chunks
    /// of at most 50 IDs per request (`lang=vi_vn` / `en_us`) and strictly preserving original order.
    func lookupAppsBatched(
        trackIds: [Int],
        country: String = "vn"
    ) async throws -> [AppItem] {
        try await lookupAppsBatched(
            trackIds: trackIds,
            country: country,
            forcedSectionType: nil
        )
    }

    private func lookupAppsBatched(
        trackIds: [Int],
        country: String,
        forcedSectionType: AppSectionType?
    ) async throws -> [AppItem] {
        var seen = Set<Int>()
        let uniqueOrderedIDs = trackIds.filter { seen.insert($0).inserted }
        guard !uniqueOrderedIDs.isEmpty else { return [] }

        let resolvedCountry = country.lowercased()
        let lang = languageCode(for: resolvedCountry)

        var dtoByTrackID: [Int: ITunesAppDTO] = [:]
        dtoByTrackID.reserveCapacity(uniqueOrderedIDs.count)

        var startIndex = 0
        while startIndex < uniqueOrderedIDs.count {
            try Task.checkCancellation()
            let endIndex = min(startIndex + Self.lookupBatchSize, uniqueOrderedIDs.count)
            let chunk = Array(uniqueOrderedIDs[startIndex..<endIndex])
            let chunkDTOs = try await performSingleLookupChunk(
                ids: chunk,
                country: resolvedCountry,
                lang: lang
            )
            for dto in chunkDTOs {
                if let id = dto.trackId, dtoByTrackID[id] == nil {
                    dtoByTrackID[id] = dto
                }
            }
            startIndex = endIndex
        }

        return uniqueOrderedIDs.compactMap { id in
            dtoByTrackID[id]?.toAppItem(rank: nil, forcedSectionType: forcedSectionType)
        }
    }

    // MARK: - 5. Backward-Compatible Storefront Helpers

    func fetchTopChart(
        _ kind: ChartKind,
        country: String? = nil,
        maxItems: Int = 18
    ) async throws -> [AppItem] {
        let resolvedCountry = (country ?? defaultCountry).lowercased()
        let requestLimit = min(max(maxItems, 25), 100)

        let rawItems: [AppItem]
        if let genreId = kind.genreId {
            rawItems = try await fetchGenreChart(
                genreId: genreId,
                type: kind.feedType,
                limit: requestLimit,
                country: resolvedCountry
            )
        } else {
            rawItems = try await fetchGlobalChart(
                type: kind.feedType,
                limit: requestLimit,
                country: resolvedCountry
            )
        }

        let filtered = rawItems.filter { item in
            kind.sectionType == .app ? item.sectionType == .app : item.sectionType == .game
        }

        return Array(filtered.prefix(maxItems)).enumerated().map { index, item in
            item.withChartRank(index + 1)
        }
    }

    func fetchApps(byIds ids: [Int], country: String? = nil) async throws -> [AppItem] {
        let resolvedCountry = (country ?? defaultCountry).lowercased()
        guard !ids.isEmpty else { return [] }

        let idSignature = ids.map(String.init).joined(separator: "-")
        let cacheKey = APICacheKey(
            feedType: "lookup_\(idSignature)",
            genreId: nil,
            country: resolvedCountry,
            limit: ids.count
        )

        return try await cacheManager.cachedOrFetch(
            for: cacheKey,
            ttl: APICacheManager.lookupDetailTTL
        ) { [self] in
            try await self.lookupAppsBatched(trackIds: ids, country: resolvedCountry)
        }
    }

    func fetchTopByGenre(
        genreId: Int,
        isPaid: Bool = false,
        limit: Int = 15,
        country: String? = nil
    ) async throws -> [AppItem] {
        try await fetchGenreChart(
            genreId: genreId,
            type: isPaid ? .topPaid : .topFree,
            limit: limit,
            country: country ?? defaultCountry
        )
    }

    // MARK: - 6. Live App Store Search & Editorial Topic Feeds

    func searchApps(
        query: String,
        country: String? = nil,
        limit: Int = 20
    ) async throws -> [AppItem] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        let resolvedCountry = (country ?? defaultCountry).lowercased()
        let cacheKey = APICacheKey(
            feedType: "search_\(trimmed.lowercased())",
            genreId: nil,
            country: resolvedCountry,
            limit: limit
        )

        return try await cacheManager.cachedOrFetch(
            for: cacheKey,
            ttl: APICacheManager.rssChartTTL
        ) { [self] in
            var components = URLComponents(string: "https://itunes.apple.com/search")
            components?.queryItems = [
                URLQueryItem(name: "term", value: trimmed),
                URLQueryItem(name: "country", value: resolvedCountry),
                URLQueryItem(name: "lang", value: self.languageCode(for: resolvedCountry)),
                URLQueryItem(name: "entity", value: "software"),
                URLQueryItem(name: "limit", value: "\(limit)")
            ]

            guard let url = components?.url else { throw APIError.invalidURL }

            let data = try await self.fetchData(from: url, paced: true)
            let decoded = try JSONDecoder().decode(ITunesLookupResponse.self, from: data)
            return (decoded.results?.elements ?? []).compactMap {
                $0.toAppItem(rank: nil, forcedSectionType: nil)
            }
        }
    }

    func fetchTopicFeed(
        keyword: String,
        limit: Int = 15,
        country: String? = nil
    ) async throws -> [AppItem] {
        try await searchApps(query: keyword, country: country, limit: limit)
    }

    /// Clears both Memory and Disk API response caches.
    func clearCache() async {
        await cacheManager.clearAll()
    }

    // MARK: - Private RSS & Rate-Limited Network Helpers

    private func fetchGlobalChartRSSItems(
        type: ChartFeedType,
        limit: Int,
        country: String
    ) async throws -> [AppItem] {
        // Primary for topFree & topPaid: Apple Marketing Tools v2 RSS API
        if let slug = type.marketingToolsSlug,
           let marketingURL = URL(
               string: "https://rss.applemarketingtools.com/api/v2/\(country)/apps/\(slug)/\(limit)/apps.json"
           ) {
            do {
                let data = try await fetchData(from: marketingURL, paced: false)
                let decoded = try JSONDecoder().decode(MarketingToolsRSSResponse.self, from: data)
                var mapped: [AppItem] = []
                var rank = 1
                for entry in decoded.feed?.results?.elements ?? [] {
                    if let item = entry.toLightweightAppItem(rank: rank, forcedSectionType: nil) {
                        mapped.append(item)
                        rank += 1
                    }
                }
                if !mapped.isEmpty {
                    return mapped
                }
            } catch is CancellationError {
                throw CancellationError()
            } catch {
                // Fall through to classic iTunes RSS feed
            }
        }

        // Primary for topGrossing & fallback for topFree/topPaid: Classic iTunes RSS feed
        guard let classicURL = URL(
            string: "https://itunes.apple.com/\(country)/rss/\(type.rawValue)/limit=\(limit)/json"
        ) else {
            throw APIError.invalidURL
        }

        let data = try await fetchData(from: classicURL, paced: false)
        let decoded = try JSONDecoder().decode(ITunesRSSResponse.self, from: data)
        var mapped: [AppItem] = []
        var rank = 1
        for entry in decoded.feed?.entry?.elements ?? [] {
            if let item = entry.toLightweightAppItem(rank: rank, forcedSectionType: nil) {
                mapped.append(item)
                rank += 1
            }
        }
        return mapped
    }

    private func performSingleLookupChunk(
        ids: [Int],
        country: String,
        lang: String
    ) async throws -> [ITunesAppDTO] {
        var components = URLComponents(string: "https://itunes.apple.com/lookup")
        components?.queryItems = [
            URLQueryItem(name: "id", value: ids.map(String.init).joined(separator: ",")),
            URLQueryItem(name: "country", value: country),
            URLQueryItem(name: "lang", value: lang)
        ]

        guard let url = components?.url else { throw APIError.invalidURL }

        let data = try await fetchData(from: url, paced: true)
        let decoded = try JSONDecoder().decode(ITunesLookupResponse.self, from: data)
        return decoded.results?.elements ?? []
    }

    /// Executes a rate-limited HTTP GET with automatic 1-time retry after `1.2s` on HTTP 403 or 429.
    private func fetchData(from url: URL, paced: Bool) async throws -> Data {
        for attempt in 0...1 {
            try Task.checkCancellation()
            do {
                return try await rateLimiter.withPermit(paced: paced) { [session] in
                    var request = URLRequest(url: url, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 15)
                    request.setValue("application/json", forHTTPHeaderField: "Accept")

                    let (data, response) = try await session.data(for: request)
                    if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                        throw APIError.invalidHTTPStatus(http.statusCode)
                    }
                    return data
                }
            } catch APIError.invalidHTTPStatus(let code) where (code == 403 || code == 429) && attempt == 0 {
                // Rate limited by Apple -> wait 1.2s then retry once
                try await Task.sleep(nanoseconds: 1_200_000_000)
                continue
            }
        }
        throw APIError.invalidHTTPStatus(429)
    }

    nonisolated private func languageCode(for country: String) -> String {
        L10n.appleAPILanguageCode
    }
}
