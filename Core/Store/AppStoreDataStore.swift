import Observation
import SwiftUI

// MARK: - Today Day Group

/// Represents a single day's editorial feed on the Today tab, enabling infinite backward scrolling
/// ("Today", "Yesterday", "Sunday, November 29", ...) just like the native iOS App Store.
struct TodayDayGroup: Identifiable, Hashable, Sendable {
    let id: UUID
    let date: Date
    let dateTitle: String
    let cards: [EditorialItem]

    init(
        id: UUID = UUID(),
        date: Date,
        dateTitle: String,
        cards: [EditorialItem]
    ) {
        self.id = id
        self.date = date
        self.dateTitle = dateTitle
        self.cards = cards
    }
}

// MARK: - AppStoreDataStore

/// Centralized production `@Observable @MainActor` store powering real App Store charts,
/// dynamic multi-layout sections (`StoreSection`), and true infinite pagination across
/// Today, Games, Apps, and Arcade, with graceful rate-limit and offline fallback.
@Observable
@MainActor
final class AppStoreDataStore {
    // MARK: - Global Loading & Region State

    private(set) var isLoading = false
    private(set) var errorMessage: String?
    var countryCode: String = "vn"
    private(set) var hasLoadedLiveData = false

    // MARK: - Core Charts & Featured Data (MockData fallback on init)

    private(set) var topFreeApps: [AppItem] = MockData.topFreeApps
    private(set) var topPaidApps: [AppItem] = MockData.topPaidApps
    private(set) var topGrossingApps: [AppItem] = []
    private(set) var topFreeGames: [AppItem] = MockData.topFreeGames
    private(set) var topPaidGames: [AppItem] = MockData.topPaidGames
    private(set) var topGrossingGames: [AppItem] = []
    private(set) var arcadeGames: [AppItem] = MockData.arcadeGames
    private(set) var todayEditorials: [EditorialItem] = MockData.todayEditorials
    private(set) var featuredApps: [FeaturedBannerItem] = MockData.appsFeaturedBanners
    private(set) var featuredGames: [FeaturedBannerItem] = MockData.gamesFeaturedBanners

    // MARK: - Dynamic Infinite Pagination State per Tab

    private(set) var appsSections: [StoreSection] = []
    private(set) var appsPageIndex: Int = 0
    private(set) var isLoadingMoreApps: Bool = false

    private(set) var gamesSections: [StoreSection] = []
    private(set) var gamesPageIndex: Int = 0
    private(set) var isLoadingMoreGames: Bool = false

    private(set) var arcadeSections: [StoreSection] = []
    private(set) var arcadePageIndex: Int = 0
    private(set) var isLoadingMoreArcade: Bool = false

    private(set) var todayDays: [TodayDayGroup] = []
    private(set) var todayDayOffset: Int = 0
    private(set) var isLoadingMoreToday: Bool = false

    private(set) var searchExploreSections: [StoreSection] = []
    private(set) var searchExplorePageIndex: Int = 0
    private(set) var isLoadingMoreSearchExplore: Bool = false

    private var hasLoadedInitialData = false
    private var cachedRealAppPool: [AppItem] = []

    @ObservationIgnored
    private var usedAppIDsInApps: Set<UUID> = []
    @ObservationIgnored
    private var usedAppIDsInGames: Set<UUID> = []
    @ObservationIgnored
    private var usedAppIDsInArcade: Set<UUID> = []
    @ObservationIgnored
    private var usedAppIDsInSearch: Set<UUID> = []

    @ObservationIgnored
    private let apiService: AppStoreAPIService

    @ObservationIgnored
    private let curatedSpotlightIDs: [Int] = [
        1235601864, // TikTok
        579523206,  // Zalo
        544007664,  // YouTube
        324684580,  // Spotify
        1500855883, // CapCut
        1232780281, // Notion
        570060128   // Duolingo
    ]

    init(apiService: AppStoreAPIService = AppStoreAPIService()) {
        self.apiService = apiService
        self.topFreeApps = CustomAppOverrideEngine.mergeTopFreeApps(MockData.topFreeApps)
        self.topPaidApps = CustomAppOverrideEngine.applyGlobalReplacement(to: MockData.topPaidApps)
        self.topFreeGames = CustomAppOverrideEngine.mergeTopFreeGames(MockData.topFreeGames)
        self.topPaidGames = CustomAppOverrideEngine.applyGlobalReplacement(to: MockData.topPaidGames)
        rebuildFeaturedBanners(spotlights: [])
        rebuildTodayEditorials(spotlights: [])
        rebuildBaseDynamicFeeds()
    }

    // MARK: - Computed Helpers

    var isInitialLoading: Bool {
        isLoading && !hasLoadedLiveData
    }

    var editorsChoiceApps: [AppItem] {
        let pool = Array(topFreeApps.dropFirst(3)) + topPaidApps
        return pool.isEmpty ? MockData.editorsChoiceApps : Array(pool.prefix(9))
    }

    var editorsChoiceGames: [AppItem] {
        let pool = Array(topFreeGames.dropFirst(3)) + topPaidGames
        return pool.isEmpty ? MockData.editorsChoiceGames : Array(pool.prefix(9))
    }

    var appInAppEvents: [InAppEventItem] {
        guard hasLoadedLiveData, topFreeApps.count >= 4 else { return MockData.appInAppEvents }
        let localizedTemplates: [(badge: String, title: String, timeLabel: String, symbol: String)] = [
            (
                L10n.text(vi: "ĐANG DIỄN RA", en: "HAPPENING NOW"),
                L10n.text(vi: "Cập Nhật Tính Năng Mới", en: "New Feature Update"),
                L10n.text(vi: "Kết thúc Thứ Sáu", en: "Ends Friday"),
                "sparkles"
            ),
            (
                L10n.text(vi: "SỰ KIỆN ĐẶC BIỆT", en: "SPECIAL EVENT"),
                L10n.text(vi: "Ưu Đãi Thành Viên", en: "Member Spotlight"),
                L10n.text(vi: "Còn 3 ngày", en: "3 days left"),
                "star.fill"
            ),
            (
                L10n.text(vi: "MÙA MỚI", en: "NEW SEASON"),
                L10n.text(vi: "Khám Phá Bộ Sưu Tập Mới", en: "Explore New Collection"),
                L10n.text(vi: "Kết thúc Chủ Nhật", en: "Ends Sunday"),
                "flame.fill"
            ),
            (
                L10n.text(vi: "CẬP NHẬT LỚN", en: "MAJOR UPDATE"),
                L10n.text(vi: "Trải Nghiệm Thế Hệ Mới", en: "Next-Gen Experience"),
                L10n.text(vi: "Đang diễn ra", en: "Live now"),
                "bolt.fill"
            )
        ]

        // Use real non-custom apps from topFreeApps so Events showcase varied live apps
        let eventCandidates = topFreeApps.filter { !$0.isCustomApp }
        let pool = eventCandidates.count >= 4 ? eventCandidates : topFreeApps

        return localizedTemplates.enumerated().map { idx, template in
            let liveApp = pool[idx % pool.count]
            return InAppEventItem(
                badge: template.badge,
                title: "\(liveApp.name): \(template.title)",
                subtitle: liveApp.whatsNew,
                timeLabel: template.timeLabel,
                theme: liveApp.iconStyle,
                symbol: template.symbol,
                app: liveApp
            )
        }
    }

    var gameInAppEvents: [InAppEventItem] {
        guard hasLoadedLiveData, topFreeGames.count >= 4 else { return MockData.gameInAppEvents }
        let localizedTemplates: [(badge: String, title: String, timeLabel: String, symbol: String)] = [
            (
                L10n.text(vi: "ĐANG DIỄN RA", en: "HAPPENING NOW"),
                L10n.text(vi: "Sự Kiện Mùa Giải Mới", en: "New Season Event"),
                L10n.text(vi: "Kết thúc Thứ Sáu", en: "Ends Friday"),
                "flame.fill"
            ),
            (
                L10n.text(vi: "GIẢI ĐẤU", en: "TOURNAMENT"),
                L10n.text(vi: "Thử Thách Đấu Trường", en: "Arena Challenge"),
                L10n.text(vi: "Còn 4 ngày", en: "4 days left"),
                "trophy.fill"
            ),
            (
                L10n.text(vi: "CẬP NHẬT LỚN", en: "MAJOR UPDATE"),
                L10n.text(vi: "Bản Đồ & Trang Phục Mới", en: "New Map & Outfits"),
                L10n.text(vi: "Kết thúc Chủ Nhật", en: "Ends Sunday"),
                "sparkles"
            ),
            (
                L10n.text(vi: "SỰ KIỆN ĐẶC BIỆT", en: "SPECIAL EVENT"),
                L10n.text(vi: "Quà Tặng Giới Hạn", en: "Limited-Time Rewards"),
                L10n.text(vi: "Đang diễn ra", en: "Live now"),
                "gift.fill"
            )
        ]

        return localizedTemplates.enumerated().map { idx, template in
            let liveGame = topFreeGames[idx % topFreeGames.count]
            return InAppEventItem(
                badge: template.badge,
                title: "\(liveGame.name): \(template.title)",
                subtitle: liveGame.whatsNew,
                timeLabel: template.timeLabel,
                theme: liveGame.iconStyle,
                symbol: template.symbol,
                app: liveGame
            )
        }
    }

    // MARK: - Initial Load & Region Switching

    func loadInitialData(forceRefresh: Bool = false) async {
        if hasLoadedInitialData && !forceRefresh { return }

        isLoading = true
        errorMessage = nil

        if forceRefresh {
            await apiService.clearCache()
            resetPaginationState()
        }

        let currentCountry = countryCode

        async let freeAppsResult = fetchSafely {
            try await self.apiService.fetchTopChart(.topFreeApps, country: currentCountry, maxItems: 100)
        }
        async let paidAppsResult = fetchSafely {
            try await self.apiService.fetchTopChart(.topPaidApps, country: currentCountry, maxItems: 50)
        }
        async let grossingAppsResult = fetchSafely {
            try await self.apiService.fetchGlobalChart(type: .topGrossing, limit: 50, country: currentCountry)
        }
        async let freeGamesResult = fetchSafely {
            try await self.apiService.fetchTopChart(.topFreeGames, country: currentCountry, maxItems: 100)
        }
        async let paidGamesResult = fetchSafely {
            try await self.apiService.fetchTopChart(.topPaidGames, country: currentCountry, maxItems: 50)
        }
        async let grossingGamesResult = fetchSafely {
            try await self.apiService.fetchGenreChart(
                genreId: AppleGenreCatalog.gamesRootGenreId,
                type: .topGrossing,
                limit: 50,
                country: currentCountry
            )
        }
        async let spotlightResult = fetchSafely {
            try await self.apiService.fetchApps(byIds: self.curatedSpotlightIDs, country: currentCountry)
        }

        let (freeApps, paidApps, grossingApps, freeGames, paidGames, grossingGames, spotlightApps) = await (
            freeAppsResult,
            paidAppsResult,
            grossingAppsResult,
            freeGamesResult,
            paidGamesResult,
            grossingGamesResult,
            spotlightResult
        )

        var succeededCount = 0

        if let freeApps, !freeApps.isEmpty {
            topFreeApps = CustomAppOverrideEngine.mergeTopFreeApps(freeApps)
            appendToRealPool(topFreeApps)
            prefetchIcons(for: topFreeApps)
            succeededCount += 1
        }
        if let paidApps, !paidApps.isEmpty {
            topPaidApps = CustomAppOverrideEngine.applyGlobalReplacement(to: paidApps)
            appendToRealPool(topPaidApps)
            succeededCount += 1
        }
        if let grossingApps, !grossingApps.isEmpty {
            topGrossingApps = CustomAppOverrideEngine.applyGlobalReplacement(to: grossingApps)
            appendToRealPool(topGrossingApps)
            succeededCount += 1
        }
        if let freeGames, !freeGames.isEmpty {
            topFreeGames = CustomAppOverrideEngine.mergeTopFreeGames(freeGames)
            appendToRealPool(topFreeGames)
            prefetchIcons(for: topFreeGames)
            succeededCount += 1
        }
        if let paidGames, !paidGames.isEmpty {
            topPaidGames = CustomAppOverrideEngine.applyGlobalReplacement(to: paidGames)
            appendToRealPool(topPaidGames)
            succeededCount += 1
        }
        if let grossingGames, !grossingGames.isEmpty {
            topGrossingGames = CustomAppOverrideEngine.mergeGenreChart(
                grossingGames,
                genreId: AppleGenreCatalog.gamesRootGenreId
            )
            appendToRealPool(topGrossingGames)
            succeededCount += 1
        }

        let rawSpotlights = (spotlightApps?.isEmpty == false) ? (spotlightApps ?? []) : []
        let resolvedSpotlights = CustomAppOverrideEngine.applyGlobalReplacement(to: rawSpotlights)
        if !resolvedSpotlights.isEmpty {
            appendToRealPool(resolvedSpotlights)
            succeededCount += 1
        }

        if succeededCount > 0 {
            // Populate Apple Arcade with real Apple games (real HD icons & screenshots, zero SF Symbol placeholders)
            let realArcadePool = deduplicated(topPaidGames + Array(topFreeGames.dropFirst(18)))
            if !realArcadePool.isEmpty {
                arcadeGames = realArcadePool.prefix(18).map { item in
                    AppItem(
                        id: item.id,
                        trackId: item.trackId,
                        name: item.name,
                        subtitle: item.subtitle,
                        developer: item.developer,
                        sectionType: .game,
                        category: item.category,
                        iconSymbol: item.iconSymbol,
                        iconStyle: item.iconStyle,
                        iconURL: item.iconURL,
                        screenshotURLs: item.screenshotURLs,
                        storeURL: item.storeURL,
                        priceValue: 0,
                        defaultAction: .get,
                        hasInAppPurchases: false,
                        isArcade: true,
                        rating: item.rating,
                        ratingCountText: item.ratingCountText,
                        ageRating: item.ageRating,
                        chartRank: item.chartRank,
                        sizeText: item.sizeText,
                        languageText: item.languageText,
                        version: item.version,
                        whatsNew: item.whatsNew,
                        description: item.description,
                        screenshots: item.screenshots
                    )
                }
            }

            rebuildFeaturedBanners(spotlights: resolvedSpotlights)
            rebuildTodayEditorials(spotlights: resolvedSpotlights)
            hasLoadedInitialData = true
            hasLoadedLiveData = true
            rebuildBaseDynamicFeeds()
            isLoading = false

            // Hydrate featured/hero/event artwork asynchronously in 1 batched /lookup (24h cached)
            // without blocking initial screen interactivity
            let spotlightsSnapshot = resolvedSpotlights
            Task { @MainActor [weak self] in
                await self?.enrichFeaturedArtworkForAllTabs(spotlights: spotlightsSnapshot)
            }
            return
        } else {
            errorMessage = "Unable to connect to the App Store. Showing offline catalog."
        }

        isLoading = false
    }

    func refresh() async {
        await loadInitialData(forceRefresh: true)
    }

    /// Switches storefront region (`"vn"` / `"us"`), resets all pagination indices, and reloads feeds.
    func switchCountry(to newCountryCode: String) async {
        let normalized = newCountryCode.lowercased()
        guard normalized != countryCode else { return }
        countryCode = normalized
        hasLoadedLiveData = false
        hasLoadedInitialData = false
        cachedRealAppPool = []
        await loadInitialData(forceRefresh: true)
    }

    // MARK: - Infinite Pagination: Apps Tab

    /// Loads 3 new visually varied `StoreSection`s for the Apps tab.
    func loadMoreAppsSections() async {
        guard !isLoadingMoreApps else { return }
        isLoadingMoreApps = true
        defer { isLoadingMoreApps = false }

        let batchSize = 3
        let startIndex = appsPageIndex
        let blueprints = (startIndex..<(startIndex + batchSize)).map { FeedBlueprint.appsBlueprint(at: $0) }
        let (newSections, updatedIDs) = await resolveSections(
            from: blueprints,
            preferredSection: .app,
            initialUsedIDs: usedAppIDsInApps
        )

        usedAppIDsInApps = updatedIDs
        appsSections.append(contentsOf: newSections)
        appsPageIndex += batchSize
    }

    // MARK: - Infinite Pagination: Games Tab

    /// Loads 3 new visually varied `StoreSection`s for the Games tab.
    func loadMoreGamesSections() async {
        guard !isLoadingMoreGames else { return }
        isLoadingMoreGames = true
        defer { isLoadingMoreGames = false }

        let batchSize = 3
        let startIndex = gamesPageIndex
        let blueprints = (startIndex..<(startIndex + batchSize)).map { FeedBlueprint.gamesBlueprint(at: $0) }
        let (newSections, updatedIDs) = await resolveSections(
            from: blueprints,
            preferredSection: .game,
            initialUsedIDs: usedAppIDsInGames
        )

        usedAppIDsInGames = updatedIDs
        gamesSections.append(contentsOf: newSections)
        gamesPageIndex += batchSize
    }

    // MARK: - Infinite Pagination: Arcade Tab

    /// Loads 3 new visually varied `StoreSection`s for the Arcade tab.
    func loadMoreArcadeSections() async {
        guard !isLoadingMoreArcade else { return }
        isLoadingMoreArcade = true
        defer { isLoadingMoreArcade = false }

        let batchSize = 3
        let startIndex = arcadePageIndex
        let blueprints = (startIndex..<(startIndex + batchSize)).map { FeedBlueprint.arcadeBlueprint(at: $0) }
        let (newSections, updatedIDs) = await resolveSections(
            from: blueprints,
            preferredSection: .game,
            initialUsedIDs: usedAppIDsInArcade
        )

        usedAppIDsInArcade = updatedIDs
        arcadeSections.append(contentsOf: newSections)
        arcadePageIndex += batchSize
    }

    // MARK: - Infinite Pagination: Today Tab (Past Days)

    /// Loads 2 additional past days (`Yesterday`, `Sunday, November 29`, ...) with unique real-app
    /// editorial cards (App of the Day, Game of the Day, Collection, Story).
    func loadMoreTodayDays() async {
        guard !isLoadingMoreToday else { return }
        isLoadingMoreToday = true
        defer { isLoadingMoreToday = false }

        let daysPerBatch = 2
        let currentOffset = todayDayOffset
        var appendedDays: [TodayDayGroup] = []

        for step in 1...daysPerBatch {
            let dayOffset = currentOffset + step
            let targetDate = Calendar.current.date(byAdding: .day, value: -dayOffset, to: .now) ?? .now
            let title = Self.formatDayGroupTitle(for: targetDate, offsetFromToday: dayOffset)

            // Fetch a fresh app & game topic batch per past day (with smooth cached fallback)
            let appBP = FeedBlueprint.appsBlueprint(at: dayOffset + 2)
            let gameBP = FeedBlueprint.gamesBlueprint(at: dayOffset + 2)

            async let dayApps = fetchBlueprintApps(appBP, preferredSection: .app)
            async let dayGames = fetchBlueprintApps(gameBP, preferredSection: .game)

            let (fetchedApps, fetchedGames) = await (dayApps, dayGames)
            let enrichedCandidates = await enrichTopSpotlights(
                for: Array(fetchedApps.prefix(2)) + Array(fetchedGames.prefix(2))
            )
            let enrichedById = Dictionary(uniqueKeysWithValues: enrichedCandidates.map { ($0.id, $0) })
            let hydratedApps = fetchedApps.map { enrichedById[$0.id] ?? $0 }
            let hydratedGames = fetchedGames.map { enrichedById[$0.id] ?? $0 }

            let cards = buildEditorialCardsForPastDay(
                dayOffset: dayOffset,
                appTopicTitle: appBP.title,
                apps: hydratedApps,
                games: hydratedGames
            )

            appendedDays.append(
                TodayDayGroup(
                    date: targetDate,
                    dateTitle: title,
                    cards: cards
                )
            )
        }

        todayDays.append(contentsOf: appendedDays)
        todayDayOffset += daysPerBatch
    }

    // MARK: - Infinite Pagination: Search Discovery Feed

    /// Loads 2 additional discovery sections at the bottom of the Search tab's Discover feed.
    func loadMoreSearchExploreSections() async {
        guard !isLoadingMoreSearchExplore else { return }
        isLoadingMoreSearchExplore = true
        defer { isLoadingMoreSearchExplore = false }

        let index = searchExplorePageIndex
        let appBP = FeedBlueprint.appsBlueprint(at: index + 4)
        let gameBP = FeedBlueprint.gamesBlueprint(at: index + 4)

        let (newSections, updatedIDs) = await resolveSections(
            from: [appBP, gameBP],
            preferredSection: .app,
            initialUsedIDs: usedAppIDsInSearch
        )
        usedAppIDsInSearch = updatedIDs
        searchExploreSections.append(contentsOf: newSections)
        searchExplorePageIndex += 1
    }

    // MARK: - Live Search & Catalog Fetchers (Routed via CustomAppOverrideEngine)

    func searchApps(query: String, limit: Int = 20) async -> [AppItem] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        do {
            let remoteResults = try await apiService.searchApps(query: trimmed, country: countryCode, limit: limit)
            let merged = CustomAppOverrideEngine.mergeSearchResults(query: trimmed, remoteResults: remoteResults)
            appendToRealPool(merged)
            return merged
        } catch {
            return CustomAppOverrideEngine.mergeSearchResults(
                query: trimmed,
                remoteResults: offlineSearchFallback(query: trimmed)
            )
        }
    }

    /// Fetches up to Top 100 apps/games for any of the 40 official VN genres, routed through
    /// `CustomAppOverrideEngine` (Finance `6015` automatically surfaces all 13 Custom Apps on top).
    func fetchGenreApps(
        genreId: Int,
        type: ChartFeedType = .topFree,
        limit: Int = 100
    ) async -> [AppItem] {
        let currentCountry = countryCode
        let fetched = await fetchSafely {
            try await self.apiService.fetchGenreChart(
                genreId: genreId,
                type: type,
                limit: limit,
                country: currentCountry
            )
        }
        let merged = CustomAppOverrideEngine.mergeGenreChart(fetched ?? [], genreId: genreId)
        if !merged.isEmpty {
            appendToRealPool(merged)
            prefetchIcons(for: merged)
        }
        return merged
    }

    /// Fetches up to Top 100 global chart (Top Free, Top Paid, or Top Grossing),
    /// routed through `CustomAppOverrideEngine`.
    func fetchGlobalChart(
        type: ChartFeedType,
        limit: Int = 100
    ) async -> [AppItem] {
        let currentCountry = countryCode
        let fetched = await fetchSafely {
            try await self.apiService.fetchGlobalChart(
                type: type,
                limit: limit,
                country: currentCountry
            )
        } ?? []

        let merged: [AppItem]
        switch type {
        case .topFree:
            merged = CustomAppOverrideEngine.mergeTopFreeApps(fetched)
        case .topPaid, .topGrossing:
            merged = CustomAppOverrideEngine.applyGlobalReplacement(to: fetched)
        }
        if !merged.isEmpty {
            appendToRealPool(merged)
            prefetchIcons(for: merged)
        }
        return merged
    }

    /// Proactively prefetches the first 18 app icons (`62x62`) into RAM + Disk cache at `.utility` priority.
    private func prefetchIcons(for apps: [AppItem]) {
        let urls = apps.prefix(18).compactMap(\.iconURL)
        ImageCache.shared.prefetch(urls: urls, targetSize: CGSize(width: 62, height: 62))
    }

    /// Returns related apps ("Có thể bạn cũng thích") strictly routed through `CustomAppOverrideEngine`.
    func relatedApps(for app: AppItem, limit: Int = 9) -> [AppItem] {
        let pool = CustomAppOverrideEngine.applyGlobalReplacement(
            to: cachedRealAppPool + topFreeApps + topFreeGames
        )
        return Array(
            pool.filter { $0.id != app.id && $0.sectionType == app.sectionType }
                .prefix(limit)
        )
    }

    /// On-demand full detail lookup for `AppDetailView`.
    /// - If `app.isCustomApp` or `app.screenshotURLs` is already populated, returns immediately.
    /// - Otherwise fetches full metadata from Apple `/lookup?id=<trackId>` (24h cached on disk & memory),
    ///   routes through `CustomAppOverrideEngine`, and preserves `chartRank` / `isArcade`.
    func ensureFullDetails(for app: AppItem) async -> AppItem {
        guard !app.isCustomApp, app.screenshotURLs.isEmpty, let trackId = app.trackId else {
            return app
        }
        let currentCountry = countryCode
        guard let fetched = await fetchSafely({
            try await self.apiService.fetchAppDetail(trackId: trackId, country: currentCountry)
        }), let fullApp = fetched else {
            return app
        }

        let overridden = CustomAppOverrideEngine.applyGlobalReplacement(to: [fullApp]).first ?? fullApp
        return overridden.withChartRank(app.chartRank)
    }

    /// Enriches only the top 5 apps of a category or spotlight section in **1 single 5-ID `/lookup` request**
    /// so Featured Banners & Screenshot Spotlights have crisp HD screenshots without touching items #6..#100.
    func enrichTopSpotlights(for apps: [AppItem]) async -> [AppItem] {
        let topFive = Array(apps.prefix(5))
        let missingTrackIds = topFive.compactMap { app -> Int? in
            guard !app.isCustomApp, app.screenshotURLs.isEmpty else { return nil }
            return app.trackId
        }
        guard !missingTrackIds.isEmpty else { return topFive }

        let currentCountry = countryCode
        guard let lookedUp = await fetchSafely({
            try await self.apiService.lookupTopSpotlights(trackIds: missingTrackIds, country: currentCountry)
        }), !lookedUp.isEmpty else {
            return topFive
        }

        let enrichedByTrackId = Dictionary(
            lookedUp.compactMap { item -> (Int, AppItem)? in
                guard let tid = item.trackId else { return nil }
                return (tid, item)
            },
            uniquingKeysWith: { first, _ in first }
        )

        let merged = topFive.map { original -> AppItem in
            guard let tid = original.trackId, let full = enrichedByTrackId[tid] else {
                return original
            }
            return full.withChartRank(original.chartRank)
        }
        return CustomAppOverrideEngine.applyGlobalReplacement(to: merged)
    }

    /// Hydrates full HD screenshots & metadata for featured/hero/event/banner apps across
    /// Today, Apps, Games, and Arcade in **1 single batched `/lookup` request** (cached 24h on disk),
    /// eliminating flat gradient / SF Symbol fallback cards while keeping RSS-First speed intact.
    private func enrichFeaturedArtworkForAllTabs(spotlights: [AppItem]) async {
        let nonCustomFreeApps = Array(topFreeApps.filter { !$0.isCustomApp }.prefix(6))
        let topGamesSlice = Array(topFreeGames.prefix(6))
        let topArcadeSlice = Array(arcadeGames.prefix(5))
        let topPaidAppsSlice = Array(topPaidApps.prefix(3))
        let topPaidGamesSlice = Array(topPaidGames.prefix(3))

        var seenIds = Set<Int>()
        let candidateTrackIds: [Int] = (nonCustomFreeApps + topGamesSlice + topArcadeSlice + topPaidAppsSlice + topPaidGamesSlice)
            .compactMap { app -> Int? in
                guard !app.isCustomApp, app.screenshotURLs.isEmpty, let tid = app.trackId else {
                    return nil
                }
                return seenIds.insert(tid).inserted ? tid : nil
            }

        guard !candidateTrackIds.isEmpty else { return }

        let currentCountry = countryCode
        guard let lookedUp = await fetchSafely({
            try await self.apiService.fetchApps(byIds: candidateTrackIds, country: currentCountry)
        }), !lookedUp.isEmpty else {
            return
        }

        let overridden = CustomAppOverrideEngine.applyGlobalReplacement(to: lookedUp)
        let enrichedByTrackId = Dictionary(
            overridden.compactMap { item -> (Int, AppItem)? in
                guard let tid = item.trackId else { return nil }
                return (tid, item)
            },
            uniquingKeysWith: { first, _ in first }
        )

        func hydrate(_ list: [AppItem], forceArcade: Bool = false) -> [AppItem] {
            list.map { original in
                guard !original.isCustomApp,
                      let tid = original.trackId,
                      let full = enrichedByTrackId[tid] else {
                    return original
                }
                let ranked = full.withChartRank(original.chartRank)
                guard forceArcade || original.isArcade else { return ranked }
                return AppItem(
                    id: ranked.id,
                    trackId: ranked.trackId,
                    name: ranked.name,
                    subtitle: ranked.subtitle,
                    developer: ranked.developer,
                    sectionType: .game,
                    category: ranked.category,
                    iconSymbol: ranked.iconSymbol,
                    iconStyle: ranked.iconStyle,
                    iconURL: ranked.iconURL,
                    screenshotURLs: ranked.screenshotURLs,
                    storeURL: ranked.storeURL,
                    priceValue: 0,
                    defaultAction: .get,
                    hasInAppPurchases: false,
                    isArcade: true,
                    rating: ranked.rating,
                    ratingCountText: ranked.ratingCountText,
                    ageRating: ranked.ageRating,
                    chartRank: ranked.chartRank,
                    sizeText: ranked.sizeText,
                    languageText: ranked.languageText,
                    version: ranked.version,
                    whatsNew: ranked.whatsNew,
                    description: ranked.description,
                    screenshots: ranked.screenshots
                )
            }
        }

        topFreeApps = hydrate(topFreeApps)
        topPaidApps = hydrate(topPaidApps)
        topGrossingApps = hydrate(topGrossingApps)
        topFreeGames = hydrate(topFreeGames)
        topPaidGames = hydrate(topPaidGames)
        topGrossingGames = hydrate(topGrossingGames)
        arcadeGames = hydrate(arcadeGames, forceArcade: true)
        appendToRealPool(overridden)

        rebuildFeaturedBanners(spotlights: spotlights)
        rebuildTodayEditorials(spotlights: spotlights)
        rebuildBaseDynamicFeeds()

        // Proactively prefetch hero/banner/event artwork so cards paint instantly with HD screenshots
        let heroArtworkURLs = overridden.compactMap { $0.screenshotURLs.first }
        ImageCache.shared.prefetch(urls: heroArtworkURLs, targetSize: CGSize(width: 400, height: 300))
    }

    // MARK: - Dynamic Section Resolution & Fallbacks

    private func resetPaginationState() {
        appsPageIndex = 0
        gamesPageIndex = 0
        arcadePageIndex = 0
        todayDayOffset = 0
        searchExplorePageIndex = 0
        isLoadingMoreApps = false
        isLoadingMoreGames = false
        isLoadingMoreArcade = false
        isLoadingMoreToday = false
        isLoadingMoreSearchExplore = false
    }

    private func rebuildBaseDynamicFeeds() {
        appsPageIndex = 0
        gamesPageIndex = 0
        arcadePageIndex = 0
        todayDayOffset = 0
        usedAppIDsInApps = []
        usedAppIDsInGames = []
        usedAppIDsInArcade = []
        usedAppIDsInSearch = []

        // Non-overlapping Apps partitions backed by all 24 official VN Apple App genres + Top 100 charts
        let allAppCategoryItems = AppleGenreCatalog.appGenres.map(AppCategoryItem.init(genre:))
        let favoriteAppsVNSlice = Array(topFreeApps.dropFirst(CustomAppsCatalog.allCustomApps.count).prefix(9))
        let favoriteAppsVN = favoriteAppsVNSlice.count >= 3 ? favoriteAppsVNSlice : Array(topFreeApps.reversed().prefix(9))
        usedAppIDsInApps.formUnion(favoriteAppsVN.map(\.id))
        usedAppIDsInApps.formUnion(topFreeApps.prefix(15).map(\.id))

        var builtAppsSections: [StoreSection] = [
            StoreSection(kind: .categoryPills(allAppCategoryItems)),
            StoreSection(kind: .featuredBanners(featuredApps)),
            StoreSection(kind: .rankedShelf(title: L10n.text(vi: "Top Ứng Dụng Miễn Phí", en: "Top Free Apps"), subtitle: nil, apps: topFreeApps)),
            StoreSection(kind: .compactShelf(title: L10n.text(vi: "Được Yêu Thích Ở Việt Nam", en: "Popular Near You"), subtitle: nil, apps: favoriteAppsVN)),
            StoreSection(kind: .inAppEvents(title: L10n.text(vi: "Sự Kiện Trong Ứng Dụng", en: "In-App Events"), subtitle: L10n.text(vi: "Đang diễn ra", en: "Happening now"), events: appInAppEvents)),
            StoreSection(kind: .rankedShelf(title: L10n.text(vi: "Top Ứng Dụng Trả Phí", en: "Top Paid Apps"), subtitle: nil, apps: topPaidApps))
        ]
        if !topGrossingApps.isEmpty {
            builtAppsSections.append(
                StoreSection(kind: .rankedShelf(title: L10n.text(vi: "Top Doanh Thu Cao", en: "Top Grossing"), subtitle: nil, apps: topGrossingApps))
            )
        }
        appsSections = builtAppsSections

        // Non-overlapping Games partitions backed by all 16 official VN Apple Game genres + Top 100 charts
        let allGameCategoryItems = AppleGenreCatalog.gameGenres.map(AppCategoryItem.init(genre:))
        let gamesWePlay = Array(topFreeGames.dropFirst(9).prefix(9))
        let gamesWePlayFallback = gamesWePlay.count >= 3 ? gamesWePlay : Array(topFreeGames.reversed().prefix(9))
        let arcadePreviewSlice = Array(arcadeGames.prefix(6))
        usedAppIDsInGames.formUnion(gamesWePlayFallback.map(\.id))
        usedAppIDsInGames.formUnion(topFreeGames.prefix(9).map(\.id))

        var builtGamesSections: [StoreSection] = [
            StoreSection(kind: .categoryPills(allGameCategoryItems)),
            StoreSection(kind: .featuredBanners(featuredGames)),
            StoreSection(kind: .rankedShelf(title: L10n.text(vi: "Top Trò Chơi Miễn Phí", en: "Top Free Games"), subtitle: nil, apps: topFreeGames)),
            StoreSection(kind: .compactShelf(title: L10n.text(vi: "Game Chúng Tôi Đang Chơi", en: "Games We're Playing"), subtitle: nil, apps: gamesWePlayFallback)),
            StoreSection(kind: .compactShelf(title: L10n.text(vi: "Dành Cho Bạn Trong Apple Arcade", en: "For You in Apple Arcade"), subtitle: nil, apps: arcadePreviewSlice)),
            StoreSection(kind: .inAppEvents(title: L10n.text(vi: "Các Sự Kiện Đặc Sắc Trong Game", en: "Events You Might Like"), subtitle: L10n.text(vi: "Đang diễn ra", en: "Happening now"), events: gameInAppEvents)),
            StoreSection(kind: .rankedShelf(title: L10n.text(vi: "Top Trò Chơi Trả Phí", en: "Top Paid Games"), subtitle: nil, apps: topPaidGames))
        ]
        if !topGrossingGames.isEmpty {
            builtGamesSections.append(
                StoreSection(kind: .rankedShelf(title: L10n.text(vi: "Top Doanh Thu Cao", en: "Top Grossing"), subtitle: nil, apps: topGrossingGames))
            )
        }
        gamesSections = builtGamesSections

        // Non-overlapping Arcade partitions (matches native iOS 18 App Store Arcade: Top Trò Chơi Arcade first)
        let halfIndex = max(arcadeGames.count / 2, 1)
        let arcadePrimary = Array(arcadeGames.prefix(halfIndex))
        let arcadeSecondary = Array(arcadeGames.dropFirst(halfIndex))
        usedAppIDsInArcade.formUnion(arcadeGames.map(\.id))

        arcadeSections = [
            StoreSection(kind: .rankedShelf(title: L10n.text(vi: "Top Trò Chơi Arcade", en: "Top Arcade Games"), subtitle: nil, apps: arcadePrimary)),
            StoreSection(kind: .twoRowShelf(title: L10n.text(vi: "Cập Nhật Gần Đây", en: "Recently Updated"), subtitle: L10n.text(vi: "Với nhiều tính năng và sự kiện mới", en: "With new features and events"), apps: arcadeSecondary.isEmpty ? arcadePrimary : arcadeSecondary))
        ]

        // Base Today Feed (Day 0 = Today / Hôm nay)
        todayDays = [
            TodayDayGroup(
                date: .now,
                dateTitle: L10n.text(vi: "Hôm nay", en: "Today"),
                cards: todayEditorials
            )
        ]

        // Base Search Discovery Feed
        searchExplorePageIndex = 0
        searchExploreSections = []
    }

    private func resolveSections(
        from blueprints: [FeedSectionBlueprint],
        preferredSection: AppSectionType,
        initialUsedIDs: Set<UUID>
    ) async -> (sections: [StoreSection], updatedUsedIDs: Set<UUID>) {
        var resolved: [StoreSection] = []
        var usedIDs = initialUsedIDs

        for blueprint in blueprints {
            var apps = await fetchBlueprintApps(blueprint, preferredSection: preferredSection)
            guard !apps.isEmpty else { continue }

            // Mark Arcade items explicitly when generated for Arcade blueprints
            if blueprint.isArcadeBadge {
                apps = apps.map { item in
                    AppItem(
                        id: item.id,
                        trackId: item.trackId,
                        name: item.name,
                        subtitle: item.subtitle,
                        developer: item.developer,
                        sectionType: .game,
                        category: item.category,
                        iconSymbol: item.iconSymbol,
                        iconStyle: item.iconStyle,
                        iconURL: item.iconURL,
                        screenshotURLs: item.screenshotURLs,
                        storeURL: item.storeURL,
                        priceValue: 0,
                        defaultAction: .get,
                        hasInAppPurchases: false,
                        isArcade: true,
                        rating: item.rating,
                        ratingCountText: item.ratingCountText,
                        ageRating: item.ageRating,
                        chartRank: item.chartRank,
                        sizeText: item.sizeText,
                        languageText: item.languageText,
                        version: item.version,
                        whatsNew: item.whatsNew,
                        description: item.description,
                        screenshots: item.screenshots
                    )
                }
            }

            // Strictly prioritize apps not yet shown on this tab to eliminate repetitive shelves
            let unseen = apps.filter { !usedIDs.contains($0.id) }
            let selectedApps: [AppItem]
            if unseen.count >= 3 {
                selectedApps = unseen
            } else {
                // Keep unseen first, then pad only if needed
                let seen = apps.filter { usedIDs.contains($0.id) }
                selectedApps = unseen + seen.prefix(max(0, 6 - unseen.count))
            }

            // Sliding dedup window so infinite scroll stays fresh without ever exhausting
            if usedIDs.count > 60 {
                usedIDs.removeAll()
            }
            usedIDs.formUnion(selectedApps.prefix(9).map(\.id))

            // Hydrate HD screenshots for visual spotlight/editorial cards before rendering
            let finalApps: [AppItem]
            if blueprint.layout == .screenshotSpotlight || blueprint.layout == .editorialSpotlight {
                let enrichedTop = await enrichTopSpotlights(for: selectedApps)
                let enrichedById = Dictionary(uniqueKeysWithValues: enrichedTop.map { ($0.id, $0) })
                finalApps = selectedApps.map { enrichedById[$0.id] ?? $0 }
            } else {
                finalApps = selectedApps
            }

            let section = makeStoreSection(from: blueprint, apps: finalApps)
            resolved.append(section)
        }

        return (resolved, usedIDs)
    }

    private func fetchBlueprintApps(
        _ blueprint: FeedSectionBlueprint,
        preferredSection: AppSectionType
    ) async -> [AppItem] {
        let currentCountry = countryCode

        let fetched: [AppItem]? = await fetchSafely {
            switch blueprint.source {
            case .genre(let id, let isPaid):
                return try await self.apiService.fetchTopByGenre(
                    genreId: id,
                    isPaid: isPaid,
                    limit: 12,
                    country: currentCountry
                )
            case .topic(let keyword):
                return try await self.apiService.fetchTopicFeed(
                    keyword: keyword,
                    limit: 12,
                    country: currentCountry
                )
            }
        }

        if let fetched, !fetched.isEmpty {
            let overridden: [AppItem]
            switch blueprint.source {
            case .genre(let id, _):
                overridden = CustomAppOverrideEngine.mergeGenreChart(fetched, genreId: id)
            case .topic:
                overridden = CustomAppOverrideEngine.applyGlobalReplacement(to: fetched)
            }
            appendToRealPool(overridden)
            return overridden
        }

        // Rate-limit / offline fallback: slice rotated real apps from cache or MockData so scroll never stalls
        let fallback = fallbackSlice(for: blueprint.title, preferredSection: preferredSection, count: 9)
        switch blueprint.source {
        case .genre(let id, _):
            return CustomAppOverrideEngine.mergeGenreChart(fallback, genreId: id)
        case .topic:
            return CustomAppOverrideEngine.applyGlobalReplacement(to: fallback)
        }
    }

    private func makeStoreSection(from blueprint: FeedSectionBlueprint, apps: [AppItem]) -> StoreSection {
        switch blueprint.layout {
        case .rankedShelf:
            return StoreSection(kind: .rankedShelf(title: blueprint.title, subtitle: blueprint.subtitle, apps: apps))

        case .compactShelf:
            return StoreSection(kind: .compactShelf(title: blueprint.title, subtitle: blueprint.subtitle, apps: apps))

        case .twoRowShelf:
            return StoreSection(kind: .twoRowShelf(title: blueprint.title, subtitle: blueprint.subtitle, apps: apps))

        case .screenshotSpotlight:
            return StoreSection(kind: .screenshotSpotlight(title: blueprint.title, subtitle: blueprint.subtitle, apps: Array(apps.prefix(5))))

        case .iconTileCarousel:
            return StoreSection(kind: .iconTileCarousel(title: blueprint.title, subtitle: blueprint.subtitle, apps: Array(apps.prefix(10))))

        case .editorialSpotlight:
            let heroApp = apps[0]
            let editorial = EditorialItem(
                eyebrow: blueprint.isArcadeBadge ? "APPLE ARCADE" : "BÀI VIẾT NỔI BẬT",
                title: blueprint.title,
                subtitle: blueprint.subtitle ?? heroApp.subtitle,
                style: .appOfTheDay,
                heroTheme: heroApp.iconStyle,
                heroSymbol: heroApp.iconSymbol,
                featuredApps: [heroApp],
                storyBody: heroApp.description
            )
            return StoreSection(kind: .editorialSpotlight(editorial))
        }
    }

    private func buildEditorialCardsForPastDay(
        dayOffset: Int,
        appTopicTitle: String,
        apps: [AppItem],
        games: [AppItem]
    ) -> [EditorialItem] {
        let appPick = apps[dayOffset % max(apps.count, 1)]
        let gamePick = games[dayOffset % max(games.count, 1)]
        let collectionApps = Array(apps.prefix(4))
        let storyPick = games.dropFirst().first ?? appPick

        let isEvenDay = dayOffset.isMultiple(of: 2)
        if isEvenDay {
            return [
                EditorialItem(
                    eyebrow: "ỨNG DỤNG CỦA NGÀY",
                    title: appPick.name,
                    subtitle: "Khám phá trải nghiệm nổi bật hàng đầu cùng \(appPick.name) ngay hôm nay.",
                    style: .appOfTheDay,
                    heroTheme: appPick.iconStyle,
                    heroSymbol: appPick.iconSymbol,
                    featuredApps: [appPick],
                    storyBody: appPick.description
                ),
                EditorialItem(
                    eyebrow: "BỘ SƯU TẬP",
                    title: "Ứng Dụng Thiết Yếu Mỗi Ngày",
                    subtitle: "Tuyển chọn nổi bật từ đội ngũ biên tập App Store.",
                    style: .collection,
                    heroTheme: appPick.iconStyle,
                    heroSymbol: "sparkles.rectangle.stack.fill",
                    featuredApps: collectionApps,
                    storyBody: "Khám phá những ứng dụng được yêu thích nhất trong mục \(appTopicTitle)."
                ),
                EditorialItem(
                    eyebrow: "TRÒ CHƠI CỦA NGÀY",
                    title: gamePick.name,
                    subtitle: "Sẵn sàng chinh phục thử thách hấp dẫn trong \(gamePick.name)?",
                    style: .appOfTheDay,
                    heroTheme: gamePick.iconStyle,
                    heroSymbol: gamePick.iconSymbol,
                    featuredApps: [gamePick],
                    storyBody: gamePick.description
                )
            ]
        } else {
            return [
                EditorialItem(
                    eyebrow: "TRÒ CHƠI CỦA NGÀY",
                    title: gamePick.name,
                    subtitle: "Trải nghiệm đồ hoạ sắc nét và lối chơi cuốn hút trên iPhone.",
                    style: .appOfTheDay,
                    heroTheme: gamePick.iconStyle,
                    heroSymbol: gamePick.iconSymbol,
                    featuredApps: [gamePick],
                    storyBody: gamePick.description
                ),
                EditorialItem(
                    eyebrow: "ĐƯỢC YÊU THÍCH",
                    title: "Khám Phá \(storyPick.name)",
                    subtitle: "Lý do tựa game này đang dẫn đầu bảng xếp hạng trên App Store.",
                    style: .story,
                    heroTheme: storyPick.iconStyle,
                    heroSymbol: storyPick.iconSymbol,
                    featuredApps: [storyPick],
                    storyBody: storyPick.description
                ),
                EditorialItem(
                    eyebrow: "ĐƯỢC YÊU THÍCH",
                    title: "Game Thú Vị Chúng Tôi Đang Chơi",
                    subtitle: "Những lựa chọn đáng thử nhất hôm nay.",
                    style: .collection,
                    heroTheme: storyPick.iconStyle,
                    heroSymbol: "heart.fill",
                    featuredApps: collectionApps,
                    storyBody: "Bốn ứng dụng nổi bật được yêu thích nhất trong \(appTopicTitle)."
                )
            ]
        }
    }

    private static func formatDayGroupTitle(for date: Date, offsetFromToday: Int) -> String {
        switch offsetFromToday {
        case 0:
            return L10n.text(vi: "Hôm nay", en: "Today")
        case 1:
            return L10n.text(vi: "Hôm qua", en: "Yesterday")
        default:
            return date.formatted(
                Date.FormatStyle()
                    .weekday(.wide)
                    .day()
                    .month(.wide)
                    .locale(L10n.activeLocale)
            )
        }
    }

    // MARK: - Pool & Composition Helpers

    private func appendToRealPool(_ items: [AppItem]) {
        var existingIDs = Set(cachedRealAppPool.map(\.id))
        for item in items where existingIDs.insert(item.id).inserted {
            cachedRealAppPool.append(item)
        }
    }

    private func fallbackSlice(
        for seed: String,
        preferredSection: AppSectionType,
        count: Int
    ) -> [AppItem] {
        let realFiltered = cachedRealAppPool.filter { $0.sectionType == preferredSection }
        let basePool: [AppItem] = {
            if realFiltered.count >= 4 { return realFiltered }
            if !cachedRealAppPool.isEmpty { return cachedRealAppPool }
            return preferredSection == .game ? MockData.topGames : MockData.topFreeApps
        }()

        guard !basePool.isEmpty else { return [] }
        let shift = abs(seed.hashValue) % basePool.count
        let rotated = Array(basePool[shift...]) + Array(basePool[..<shift])
        return Array(rotated.prefix(count))
    }

    private func rebuildFeaturedBanners(spotlights: [AppItem]) {
        let appCandidates = deduplicated(spotlights.filter { $0.sectionType == .app } + topFreeApps)
        if appCandidates.count >= 5 {
            let eyebrows = [
                L10n.text(vi: "CẬP NHẬT MỚI", en: "NEW UPDATE"),
                L10n.text(vi: "ĐƯỢC YÊU THÍCH", en: "FAVORITES"),
                L10n.text(vi: "ỨNG DỤNG NỔI BẬT", en: "FEATURED APP"),
                L10n.text(vi: "TỪ CÁC BIÊN TẬP VIÊN", en: "EDITORS' CHOICE"),
                L10n.text(vi: "XU HƯỚNG", en: "TRENDING")
            ]
            let themes: [AppColorTheme] = [.ocean, .violet, .sunset, .teal, .emerald]
            featuredApps = appCandidates.prefix(5).enumerated().map { index, app in
                FeaturedBannerItem(
                    eyebrow: eyebrows[index % eyebrows.count],
                    title: app.name,
                    subtitle: app.subtitle,
                    theme: themes[index % themes.count],
                    app: app
                )
            }
        }

        let gameCandidates = deduplicated(topFreeGames + topPaidGames)
        if gameCandidates.count >= 5 {
            let eyebrows = [
                L10n.text(vi: "TỪ CÁC BIÊN TẬP VIÊN", en: "EDITORS' CHOICE"),
                L10n.text(vi: "CẬP NHẬT MỚI", en: "NEW UPDATE"),
                L10n.text(vi: "ĐƯỢC YÊU THÍCH", en: "FAVORITES"),
                L10n.text(vi: "GAME NỔI BẬT", en: "FEATURED GAME"),
                L10n.text(vi: "SỰ KIỆN ĐẶC SẮC", en: "SPECIAL EVENT")
            ]
            let themes: [AppColorTheme] = [.indigo, .crimson, .amber, .ocean, .violet]
            featuredGames = gameCandidates.prefix(5).enumerated().map { index, game in
                FeaturedBannerItem(
                    eyebrow: eyebrows[index % eyebrows.count],
                    title: game.name,
                    subtitle: game.subtitle,
                    theme: themes[index % themes.count],
                    app: game
                )
            }
        }
    }

    private func rebuildTodayEditorials(spotlights: [AppItem]) {
        let appPool = deduplicated(spotlights + topFreeApps)
        let gamePool = deduplicated(topFreeGames + topPaidGames)

        guard let fallbackHero = appPool.first,
              let gameOfTheDay = gamePool.first,
              appPool.count >= 5 else {
            return
        }

        // Prioritize Custom App pinned to Today Hero (#1 card) via CustomAppOverrideEngine
        let appOfTheDay = CustomAppOverrideEngine.resolveTodayHero(from: appPool, fallback: fallbackHero)
        let remainingApps = appPool.filter { $0.id != appOfTheDay.id && $0.trackId != appOfTheDay.trackId }
        let basicsCollection = Array(remainingApps.prefix(4))
        let storyGame = gamePool.dropFirst(2).first ?? gameOfTheDay
        let trendingGamesSlice = Array(gamePool.dropFirst(3).prefix(4))
        let trendingCollection = trendingGamesSlice.count >= 3 ? trendingGamesSlice : Array(remainingApps.dropFirst(4).prefix(4))

        todayEditorials = [
            EditorialItem(
                eyebrow: L10n.text(vi: "ĐƯỢC YÊU THÍCH", en: "FAVORITES"),
                title: appOfTheDay.name,
                subtitle: L10n.text(
                    vi: "Khám phá trải nghiệm sáng tạo và kết nối nổi bật mỗi ngày cùng \(appOfTheDay.name).",
                    en: "Discover standout everyday experiences with \(appOfTheDay.name)."
                ),
                style: .appOfTheDay,
                heroTheme: appOfTheDay.iconStyle,
                heroSymbol: appOfTheDay.iconSymbol,
                featuredApps: [appOfTheDay],
                storyBody: appOfTheDay.description
            ),
            EditorialItem(
                eyebrow: L10n.text(vi: "ĐƯỢC YÊU THÍCH", en: "FAVORITES"),
                title: L10n.text(vi: "Ứng Dụng Thiết Yếu Mỗi Ngày", en: "Everyday Essential Apps"),
                subtitle: L10n.text(
                    vi: "Bốn ứng dụng dẫn đầu bảng xếp hạng App Store hôm nay.",
                    en: "Four standout apps topping the App Store charts today."
                ),
                style: .collection,
                heroTheme: .emerald,
                heroSymbol: "sparkles.rectangle.stack.fill",
                featuredApps: basicsCollection,
                storyBody: L10n.text(
                    vi: "Khám phá bốn ứng dụng được người dùng iPhone tin dùng hàng ngày.",
                    en: "Explore four apps trusted by iPhone users every day."
                )
            ),
            EditorialItem(
                eyebrow: L10n.text(vi: "TRÒ CHƠI CỦA NGÀY", en: "GAME OF THE DAY"),
                title: gameOfTheDay.name,
                subtitle: L10n.text(
                    vi: "Tham gia ngay những màn đối đầu kịch tính và sự kiện mới nhất.",
                    en: "Jump into thrilling matches and brand-new seasonal events."
                ),
                style: .appOfTheDay,
                heroTheme: gameOfTheDay.iconStyle,
                heroSymbol: gameOfTheDay.iconSymbol,
                featuredApps: [gameOfTheDay],
                storyBody: gameOfTheDay.description
            ),
            EditorialItem(
                eyebrow: L10n.text(vi: "CƠ BẢN CẦN CÓ", en: "THE BASICS"),
                title: L10n.text(vi: "Khám Phá \(storyGame.name)", en: "Discover \(storyGame.name)"),
                subtitle: L10n.text(
                    vi: "Thế giới trò chơi sống động và những trải nghiệm không thể bỏ lỡ.",
                    en: "A vibrant game world with unforgettable adventures."
                ),
                style: .story,
                heroTheme: storyGame.iconStyle,
                heroSymbol: storyGame.iconSymbol,
                featuredApps: [storyGame],
                storyBody: storyGame.description
            ),
            EditorialItem(
                eyebrow: L10n.text(vi: "BỘ SƯU TẬP", en: "COLLECTION"),
                title: L10n.text(vi: "Game Thú Vị Chúng Tôi Đang Chơi", en: "Great Games We're Playing"),
                subtitle: L10n.text(
                    vi: "Những tựa game được yêu thích nhất trên App Store hôm nay.",
                    en: "Top-rated games loved by players on the App Store today."
                ),
                style: .collection,
                heroTheme: .sunset,
                heroSymbol: "heart.fill",
                featuredApps: trendingCollection,
                storyBody: L10n.text(
                    vi: "Cập nhật trực tiếp từ bảng xếp hạng App Store.",
                    en: "Updated directly from live App Store charts."
                )
            )
        ]
    }

    private func deduplicated(_ items: [AppItem]) -> [AppItem] {
        CustomAppOverrideEngine.deduplicated(items)
    }

    private func offlineSearchFallback(query: String) -> [AppItem] {
        let pool = deduplicated(cachedRealAppPool + topFreeApps + topFreeGames + topPaidApps + topPaidGames)
        return pool.filter { app in
            app.name.localizedCaseInsensitiveContains(query) ||
            app.subtitle.localizedCaseInsensitiveContains(query) ||
            app.category.localizedCaseInsensitiveContains(query) ||
            app.developer.localizedCaseInsensitiveContains(query)
        }
    }

    private func fetchSafely<T>(_ operation: @escaping () async throws -> T) async -> T? {
        do {
            return try await operation()
        } catch {
            return nil
        }
    }
}
