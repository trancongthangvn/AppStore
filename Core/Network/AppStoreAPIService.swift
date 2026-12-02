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
/// Supports Top 100 global & per-genre charts across all 40 VN App Store categories,
/// 50-ID batched lookups preserving exact RSS rank order, and a 30-minute Memory + Disk
/// response cache with in-flight request deduplication (`APICacheManager`).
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

    init(
        session: URLSession = .shared,
        country: String = "vn",
        cacheManager: APICacheManager = .shared
    ) {
        self.session = session
        self.defaultCountry = country.lowercased()
        self.cacheManager = cacheManager
    }

    // MARK: - 1. Global Top Charts (Top Free / Top Paid / Top Grossing, up to Top 100)

    /// Fetches the global storefront chart (up to Top 100) with 30-minute Memory + Disk caching
    /// and in-flight deduplication.
    /// - Prioritizes `rss.applemarketingtools.com/api/v2/<country>/apps/...` for `.topFree` / `.topPaid`.
    /// - Uses `itunes.apple.com/<country>/rss/topgrossingapplications/...` for `.topGrossing`.
    func fetchGlobalChart(
        type: ChartFeedType,
        limit: Int = 100,
        country: String = "vn"
    ) async throws -> [AppItem] {
        let resolvedCountry = country.lowercased()
        let clampedLimit = min(max(limit, 1), 100)
        let cacheKey = APICacheKey(
            feedType: "global_\(type.rawValue)",
            genreId: nil,
            country: resolvedCountry,
            limit: clampedLimit
        )

        return try await cacheManager.cachedOrFetch(for: cacheKey) { [self] in
            let orderedTrackIds = try await self.fetchGlobalChartTrackIds(
                type: type,
                limit: clampedLimit,
                country: resolvedCountry
            )
            guard !orderedTrackIds.isEmpty else { return [] }

            let lookedUp = try await self.lookupAppsBatched(
                trackIds: orderedTrackIds,
                country: resolvedCountry
            )

            // Assign exact chart ranks (1...N) preserving RSS order
            return lookedUp.enumerated().map { index, item in
                item.withChartRank(index + 1)
            }
        }
    }

    // MARK: - 2. Per-Genre Top Charts (All 24 App Genres & 16 Game Subgenres, up to Top 100)

    /// Fetches up to Top 100 apps/games for a specific Apple `genreId` (e.g., `6015` Finance,
    /// `7001` Action Games) preserving the exact rank order returned by Apple's RSS feed.
    func fetchGenreChart(
        genreId: Int,
        type: ChartFeedType = .topFree,
        limit: Int = 100,
        country: String = "vn"
    ) async throws -> [AppItem] {
        let resolvedCountry = country.lowercased()
        let clampedLimit = min(max(limit, 1), 100)
        let cacheKey = APICacheKey(
            feedType: type.rawValue,
            genreId: genreId,
            country: resolvedCountry,
            limit: clampedLimit
        )

        return try await cacheManager.cachedOrFetch(for: cacheKey) { [self] in
            guard let rssURL = URL(
                string: "https://itunes.apple.com/\(resolvedCountry)/rss/\(type.rawValue)/limit=\(clampedLimit)/genre=\(genreId)/json"
            ) else {
                throw APIError.invalidURL
            }

            let rssData = try await self.fetchData(from: rssURL)
            let decodedRSS = try JSONDecoder().decode(ITunesRSSResponse.self, from: rssData)
            let orderedTrackIds = (decodedRSS.feed?.entry?.elements ?? [])
                .compactMap { $0.id?.attributes?.imID }
                .compactMap(Int.init)
            guard !orderedTrackIds.isEmpty else { return [] }

            let forcedSection: AppSectionType? = AppleGenreCatalog.isGameGenre(genreId) ? .game : nil
            let lookedUp = try await self.lookupAppsBatched(
                trackIds: orderedTrackIds,
                country: resolvedCountry,
                forcedSectionType: forcedSection
            )

            return lookedUp.enumerated().map { index, item in
                item.withChartRank(index + 1)
            }
        }
    }

    // MARK: - 3. Batched Lookup (Chunks of Max 50 IDs, Preserving Exact Input Order)

    /// Looks up full App Store metadata for an arbitrarily large array of `trackIds`.
    /// Automatically splits `trackIds` into chunks of at most 50 IDs per request calling
    /// `https://itunes.apple.com/lookup?id=...&country=<country>&lang=vi_vn`, then reassembles
    /// the resulting `[AppItem]` in the exact original order of `trackIds`.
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
        // Deduplicate while strictly preserving original caller order
        var seen = Set<Int>()
        let uniqueOrderedIDs = trackIds.filter { seen.insert($0).inserted }
        guard !uniqueOrderedIDs.isEmpty else { return [] }

        let resolvedCountry = country.lowercased()
        let lang = languageCode(for: resolvedCountry)

        // Split into chunks of at most 50 IDs per request
        var dtoByTrackID: [Int: ITunesAppDTO] = [:]
        dtoByTrackID.reserveCapacity(uniqueOrderedIDs.count)

        var startIndex = 0
        while startIndex < uniqueOrderedIDs.count {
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

        // Reassemble strictly in the original order of `trackIds`
        return uniqueOrderedIDs.compactMap { id in
            dtoByTrackID[id]?.toAppItem(rank: nil, forcedSectionType: forcedSectionType)
        }
    }

    // MARK: - 4. Backward-Compatible Storefront Helpers

    func fetchTopChart(
        _ kind: ChartKind,
        country: String? = nil,
        maxItems: Int = 18
    ) async throws -> [AppItem] {
        let resolvedCountry = (country ?? defaultCountry).lowercased()
        let requestLimit = min(max(maxItems * 2, 25), 100)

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

        // Keep Apps charts focused on apps and Games charts focused on games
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

        return try await cacheManager.cachedOrFetch(for: cacheKey) { [self] in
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

    // MARK: - 5. Live App Store Search & Editorial Topic Feeds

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

        return try await cacheManager.cachedOrFetch(for: cacheKey) { [self] in
            var components = URLComponents(string: "https://itunes.apple.com/search")
            components?.queryItems = [
                URLQueryItem(name: "term", value: trimmed),
                URLQueryItem(name: "country", value: resolvedCountry),
                URLQueryItem(name: "lang", value: self.languageCode(for: resolvedCountry)),
                URLQueryItem(name: "entity", value: "software"),
                URLQueryItem(name: "limit", value: "\(limit)")
            ]

            guard let url = components?.url else { throw APIError.invalidURL }

            let data = try await self.fetchData(from: url)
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

    /// Clears both Memory and Disk API response caches (used on manual refresh or country switch).
    func clearCache() async {
        await cacheManager.clearAll()
    }

    // MARK: - Private Network Helpers

    private func fetchGlobalChartTrackIds(
        type: ChartFeedType,
        limit: Int,
        country: String
    ) async throws -> [Int] {
        // Primary for topFree & topPaid: Apple Marketing Tools v2 RSS API
        if let slug = type.marketingToolsSlug,
           let marketingURL = URL(
               string: "https://rss.applemarketingtools.com/api/v2/\(country)/apps/\(slug)/\(limit)/apps.json"
           ) {
            do {
                let data = try await fetchData(from: marketingURL)
                let decoded = try JSONDecoder().decode(MarketingToolsRSSResponse.self, from: data)
                let ids = (decoded.feed?.results?.elements ?? [])
                    .compactMap(\.id)
                    .compactMap(Int.init)
                if !ids.isEmpty {
                    return ids
                }
            } catch {
                // Gracefully fall through to classic iTunes RSS feed
            }
        }

        // Primary for topGrossing & fallback for topFree/topPaid: Classic iTunes RSS feed
        guard let classicURL = URL(
            string: "https://itunes.apple.com/\(country)/rss/\(type.rawValue)/limit=\(limit)/json"
        ) else {
            throw APIError.invalidURL
        }

        let data = try await fetchData(from: classicURL)
        let decoded = try JSONDecoder().decode(ITunesRSSResponse.self, from: data)
        return (decoded.feed?.entry?.elements ?? [])
            .compactMap { $0.id?.attributes?.imID }
            .compactMap(Int.init)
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

        let data = try await fetchData(from: url)
        let decoded = try JSONDecoder().decode(ITunesLookupResponse.self, from: data)
        return decoded.results?.elements ?? []
    }

    private func fetchData(from url: URL) async throws -> Data {
        var request = URLRequest(url: url, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 20)
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await session.data(for: request)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw APIError.invalidHTTPStatus(http.statusCode)
        }
        return data
    }

    nonisolated private func languageCode(for country: String) -> String {
        L10n.appleAPILanguageCode
    }
}
