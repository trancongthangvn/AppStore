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
    private(set) var topFreeGames: [AppItem] = MockData.topFreeGames
    private(set) var topPaidGames: [AppItem] = MockData.topPaidGames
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
        return MockData.appInAppEvents.enumerated().map { idx, template in
            let liveApp = topFreeApps[idx % topFreeApps.count]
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
        return MockData.gameInAppEvents.enumerated().map { idx, template in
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
            try await self.apiService.fetchTopChart(.topFreeApps, country: currentCountry, maxItems: 12)
        }
        async let paidAppsResult = fetchSafely {
            try await self.apiService.fetchTopChart(.topPaidApps, country: currentCountry, maxItems: 9)
        }
        async let freeGamesResult = fetchSafely {
            try await self.apiService.fetchTopChart(.topFreeGames, country: currentCountry, maxItems: 12)
        }
        async let paidGamesResult = fetchSafely {
            try await self.apiService.fetchTopChart(.topPaidGames, country: currentCountry, maxItems: 9)
        }
        async let spotlightResult = fetchSafely {
            try await self.apiService.fetchApps(byIds: self.curatedSpotlightIDs, country: currentCountry)
        }

        let (freeApps, paidApps, freeGames, paidGames, spotlightApps) = await (
            freeAppsResult,
            paidAppsResult,
            freeGamesResult,
            paidGamesResult,
            spotlightResult
        )

        var succeededCount = 0

        if let freeApps, !freeApps.isEmpty {
            topFreeApps = freeApps
            appendToRealPool(freeApps)
            succeededCount += 1
        }
        if let paidApps, !paidApps.isEmpty {
            topPaidApps = paidApps
            appendToRealPool(paidApps)
            succeededCount += 1
        }
        if let freeGames, !freeGames.isEmpty {
            topFreeGames = freeGames
            appendToRealPool(freeGames)
            succeededCount += 1
        }
        if let paidGames, !paidGames.isEmpty {
            topPaidGames = paidGames
            appendToRealPool(paidGames)
            succeededCount += 1
        }

        let resolvedSpotlights = (spotlightApps?.isEmpty == false) ? (spotlightApps ?? []) : []
        if !resolvedSpotlights.isEmpty {
            appendToRealPool(resolvedSpotlights)
            succeededCount += 1
        }

        if succeededCount > 0 {
            rebuildFeaturedBanners(spotlights: resolvedSpotlights)
            rebuildTodayEditorials(spotlights: resolvedSpotlights)
            hasLoadedInitialData = true
            hasLoadedLiveData = true
            rebuildBaseDynamicFeeds()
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
        let newSections = await resolveSections(from: blueprints, preferredSection: .app)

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
        let newSections = await resolveSections(from: blueprints, preferredSection: .game)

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
        let newSections = await resolveSections(from: blueprints, preferredSection: .game)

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
            let cards = buildEditorialCardsForPastDay(
                dayOffset: dayOffset,
                appTopicTitle: appBP.title,
                apps: fetchedApps,
                games: fetchedGames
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

        let newSections = await resolveSections(from: [appBP, gameBP], preferredSection: .app)
        searchExploreSections.append(contentsOf: newSections)
        searchExplorePageIndex += 1
    }

    // MARK: - Live Search

    func searchApps(query: String, limit: Int = 20) async -> [AppItem] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        do {
            let results = try await apiService.searchApps(query: trimmed, country: countryCode, limit: limit)
            appendToRealPool(results)
            return results
        } catch {
            return offlineSearchFallback(query: trimmed)
        }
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

        // Base Apps Feed (initial sections before infinite scroll)
        appsSections = [
            StoreSection(kind: .categoryPills(MockData.appCategories)),
            StoreSection(kind: .featuredBanners(featuredApps)),
            StoreSection(kind: .rankedShelf(title: "Top Free Apps", subtitle: "Most downloaded", apps: topFreeApps)),
            StoreSection(kind: .inAppEvents(title: "In-App Events", subtitle: "Happening right now", events: appInAppEvents)),
            StoreSection(kind: .screenshotSpotlight(title: "Apps to Try Right Now", subtitle: "See them in action", apps: Array(editorsChoiceApps.prefix(5)))),
            StoreSection(kind: .rankedShelf(title: "Top Paid Apps", subtitle: "Worth every penny", apps: topPaidApps)),
            StoreSection(kind: .iconTileCarousel(title: "Quick Picks", subtitle: "Essential daily utilities", apps: editorsChoiceApps)),
            StoreSection(kind: .topCategories(title: "Top Categories", categories: Array(MockData.appCategories.prefix(6))))
        ]

        // Base Games Feed
        gamesSections = [
            StoreSection(kind: .categoryPills(MockData.gameCategories)),
            StoreSection(kind: .featuredBanners(featuredGames)),
            StoreSection(kind: .rankedShelf(title: "Top Free Games", subtitle: "Most downloaded", apps: topFreeGames)),
            StoreSection(kind: .inAppEvents(title: "Events You Might Like", subtitle: "Happening right now", events: gameInAppEvents)),
            StoreSection(kind: .screenshotSpotlight(title: "Games to Play Today", subtitle: "Console-quality visuals on iPhone", apps: Array(editorsChoiceGames.prefix(5)))),
            StoreSection(kind: .rankedShelf(title: "Top Paid Games", subtitle: "Worth every penny", apps: topPaidGames)),
            StoreSection(kind: .iconTileCarousel(title: "Jump Right In", subtitle: "Instant favorites", apps: editorsChoiceGames)),
            StoreSection(kind: .topCategories(title: "Top Categories", categories: Array(MockData.gameCategories.prefix(6))))
        ]

        // Base Arcade Feed
        arcadeSections = [
            StoreSection(kind: .categoryPills(MockData.arcadeCategories)),
            StoreSection(kind: .featuredBanners(MockData.arcadeFeaturedBanners)),
            StoreSection(kind: .rankedShelf(title: "Top Arcade Games", subtitle: "Play offline with zero ads", apps: arcadeGames)),
            StoreSection(kind: .twoRowShelf(title: "New Releases", subtitle: "Fresh exclusives on Arcade", apps: Array(arcadeGames.reversed())))
        ]

        // Base Today Feed (Day 0 = Today)
        todayDays = [
            TodayDayGroup(
                date: .now,
                dateTitle: "Today",
                cards: todayEditorials
            )
        ]

        // Base Search Discovery Feed (below Browse Categories)
        searchExplorePageIndex = 0
        searchExploreSections = [
            StoreSection(kind: .iconTileCarousel(title: "Trending Now", subtitle: "Rising fast on the App Store", apps: Array(topFreeApps.prefix(8)))),
            StoreSection(kind: .twoRowShelf(title: "Editors' Picks", subtitle: "Handpicked apps & games", apps: Array(editorsChoiceApps.prefix(4) + editorsChoiceGames.prefix(4)))),
            StoreSection(kind: .screenshotSpotlight(title: "Apps with Great Screenshots", subtitle: "Preview before you download", apps: Array(editorsChoiceApps.prefix(4))))
        ]
    }

    private func resolveSections(
        from blueprints: [FeedSectionBlueprint],
        preferredSection: AppSectionType
    ) async -> [StoreSection] {
        var resolved: [StoreSection] = []

        for blueprint in blueprints {
            let apps = await fetchBlueprintApps(blueprint, preferredSection: preferredSection)
            guard !apps.isEmpty else { continue }
            let section = makeStoreSection(from: blueprint, apps: apps)
            resolved.append(section)
        }

        return resolved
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
            appendToRealPool(fetched)
            return fetched
        }

        // Rate-limit / offline fallback: slice rotated real apps from cache or MockData so scroll never stalls
        return fallbackSlice(for: blueprint.title, preferredSection: preferredSection, count: 9)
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
                eyebrow: blueprint.isArcadeBadge ? "ARCADE SPOTLIGHT" : "FEATURED STORY",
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
            return "Today"
        case 1:
            return "Yesterday"
        default:
            return date.formatted(.dateTime.weekday(.wide).month(.wide).day())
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
            let eyebrows = ["EDITOR'S CHOICE", "MAJOR UPDATE", "POPULAR NOW", "ESSENTIAL APP", "TRENDING"]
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
            let eyebrows = ["TOP GAME #1", "HAPPENING NOW", "FAN FAVORITE", "MOST PLAYED", "CRITICS' PICK"]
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

        guard let appOfTheDay = appPool.first,
              let gameOfTheDay = gamePool.first,
              appPool.count >= 4 else {
            return
        }

        let basicsCollection = Array(appPool.prefix(4))
        let storyGame = gamePool.dropFirst().first ?? gameOfTheDay
        let trendingCollection = Array(topFreeApps.prefix(4))

        todayEditorials = [
            EditorialItem(
                eyebrow: "ĐƯỢC YÊU THÍCH",
                title: appOfTheDay.name,
                subtitle: "Khám phá trải nghiệm sáng tạo và kết nối nổi bật mỗi ngày cùng \(appOfTheDay.name).",
                style: .appOfTheDay,
                heroTheme: appOfTheDay.iconStyle,
                heroSymbol: appOfTheDay.iconSymbol,
                featuredApps: [appOfTheDay],
                storyBody: appOfTheDay.description
            ),
            EditorialItem(
                eyebrow: "ĐƯỢC YÊU THÍCH",
                title: "Ứng Dụng Thiết Yếu Mỗi Ngày",
                subtitle: "Bốn ứng dụng dẫn đầu bảng xếp hạng App Store hôm nay.",
                style: .collection,
                heroTheme: .emerald,
                heroSymbol: "sparkles.rectangle.stack.fill",
                featuredApps: basicsCollection,
                storyBody: "Khám phá bốn ứng dụng được người dùng iPhone tin dùng hàng ngày."
            ),
            EditorialItem(
                eyebrow: "TRÒ CHƠI CỦA NGÀY",
                title: gameOfTheDay.name,
                subtitle: "Tham gia ngay những màn đối đầu kịch tính và sự kiện mới nhất.",
                style: .appOfTheDay,
                heroTheme: gameOfTheDay.iconStyle,
                heroSymbol: gameOfTheDay.iconSymbol,
                featuredApps: [gameOfTheDay],
                storyBody: gameOfTheDay.description
            ),
            EditorialItem(
                eyebrow: "CƠ BẢN CẦN CÓ",
                title: "Khám Phá \(storyGame.name)",
                subtitle: "Thế giới trò chơi sống động và những trải nghiệm không thể bỏ lỡ.",
                style: .story,
                heroTheme: storyGame.iconStyle,
                heroSymbol: storyGame.iconSymbol,
                featuredApps: [storyGame],
                storyBody: storyGame.description
            ),
            EditorialItem(
                eyebrow: "BỘ SƯU TẬP",
                title: "Game Thú Vị Chúng Tôi Đang Chơi",
                subtitle: "Các ứng dụng miễn phí được tải nhiều nhất hiện nay.",
                style: .collection,
                heroTheme: .sunset,
                heroSymbol: "heart.fill",
                featuredApps: trendingCollection,
                storyBody: "Updated directly from Apple's live App Store charts."
            )
        ]
    }

    private func deduplicated(_ items: [AppItem]) -> [AppItem] {
        var seen = Set<UUID>()
        return items.filter { seen.insert($0.id).inserted }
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
