import Foundation
import UIKit

// MARK: - Today Day Group

/// One day block of editorial cards on the Today tab.
struct TodayDayGroup: Identifiable, Hashable, Sendable {
    let id: UUID
    let date: Date
    let dateTitle: String
    let cards: [EditorialItem]

    init(id: UUID = UUID(), date: Date, dateTitle: String, cards: [EditorialItem]) {
        self.id = id
        self.date = date
        self.dateTitle = dateTitle
        self.cards = cards
    }
}

// MARK: - StoreManager

/// The single central store: Apple RSS / iTunes API (plain `URLSession`, cached by the system `URLCache`),
/// the Custom Apps merge, and Custom App install state. No pagination, no manual disk cache.
///
/// Network surface (everything else is derived):
/// 1. Top 50 Free Apps VN   2. Top 50 Free Games VN (`genre=6014`)
/// 3. Live search           4. Lookup (lazy detail + one small batch for Today/banner artwork)
@Observable
@MainActor
final class StoreManager {
    // MARK: Custom App launch state

    /// Custom App currently running inside the clone (Logic 1). Presented as a root full-screen cover.
    var activeEmbeddedApp: AppItem?
    /// IDs of `.externalTestFlight` Custom Apps whose URL scheme is installed on this device.
    private(set) var installedAppIDs: Set<UUID> = []

    /// `true` when a standalone Custom App can be opened through its URL scheme.
    /// Đã mở được app bằng URL scheme ít nhất một lần (nhớ qua các lần mở app). `canOpenURL` chỉ thấy scheme khai trong Info.plist,
    /// còn scheme admin cấu hình thêm thì xác nhận bằng lần mở thật.
    private static let confirmedKey = "customApps.confirmedInstalled"
    private var confirmedInstalledIDs: Set<UUID> {
        Set((UserDefaults.standard.stringArray(forKey: Self.confirmedKey) ?? []).compactMap(UUID.init(uuidString:)))
    }

    /// Gọi sau khi mở app bằng scheme: `true` = app có trên máy (nút thành "Mở"), `false` = chưa cài / đã xóa (về "Nhận").
    func setInstalled(_ installed: Bool, for appID: UUID) {
        var ids = confirmedInstalledIDs
        if installed { ids.insert(appID) } else { ids.remove(appID) }
        UserDefaults.standard.set(ids.map(\.uuidString), forKey: Self.confirmedKey)
        if installed { installedAppIDs.insert(appID) } else { installedAppIDs.remove(appID) }
    }

    func isInstalled(_ app: AppItem) -> Bool {
        installedAppIDs.contains(app.id)
    }

    /// Re-checks every `.externalTestFlight` scheme with `canOpenURL`. Call whenever the scene becomes active.
    /// Schemes must be listed in `LSApplicationQueriesSchemes` (see `Info.plist`).
    func refreshInstallStates() {
        var installed: Set<UUID> = confirmedInstalledIDs
        for placement in CustomAppsCatalog.placements {
            guard case .externalTestFlight(_, let scheme) = placement.app.launchMode else { continue }
            // Không cần scheme: hỏi hệ thống theo bundle ID (tra từ trackId, có cache).
            if let bid = CustomAppLauncher.cachedBundleID(trackId: placement.app.trackId),
               CustomAppLauncher.installedState(bundleID: bid) == true {
                installed.insert(placement.app.id)
            } else if let bid = CustomAppLauncher.cachedBundleID(trackId: placement.app.trackId),
                      CustomAppLauncher.installedState(bundleID: bid) == false {
                installed.remove(placement.app.id)
                var ids = confirmedInstalledIDs; ids.remove(placement.app.id)
                UserDefaults.standard.set(ids.map(\.uuidString), forKey: Self.confirmedKey)
                continue
            }
            let trimmed = scheme.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty, let url = URL(string: "\(trimmed)://") else { continue }
            if UIApplication.shared.canOpenURL(url) { installed.insert(placement.app.id) }
        }
        if installed != installedAppIDs { installedAppIDs = installed }
        resolveBundleIDsIfNeeded()
    }

    /// Tra bundle ID (một lần, cache) cho các Custom App TestFlight có trackId thật rồi kiểm tra lại.
    private func resolveBundleIDsIfNeeded() {
        let missing = CustomAppsCatalog.placements.compactMap { p -> Int? in
            guard case .externalTestFlight = p.app.launchMode, let t = p.app.trackId, t > 0,
                  CustomAppLauncher.cachedBundleID(trackId: t) == nil else { return nil }
            return t
        }
        guard !missing.isEmpty, !isResolvingBundleIDs, !didResolveBundleIDs else { return }
        isResolvingBundleIDs = true
        didResolveBundleIDs = true
        Task { [weak self] in
            for t in Set(missing) { _ = await CustomAppLauncher.resolveBundleID(trackId: t) }
            guard let self else { return }
            self.isResolvingBundleIDs = false
            self.refreshInstallStates()
        }
    }
    private var isResolvingBundleIDs = false
    private var didResolveBundleIDs = false

    // MARK: Loading state

    private(set) var isLoading = false
    private(set) var errorMessage: String?
    var countryCode: String = "vn"
    private(set) var hasLoadedLiveData = false

    var isInitialLoading: Bool { isLoading && !hasLoadedLiveData }

    // MARK: Data (MockData fallback until live data arrives)

    private(set) var topFreeApps: [AppItem] = []
    private(set) var topFreeGames: [AppItem] = []
    private(set) var topPaidApps: [AppItem] = MockData.topPaidApps
    private(set) var topPaidGames: [AppItem] = MockData.topPaidGames
    private(set) var arcadeGames: [AppItem] = MockData.arcadeGames
    /// Real Apple Arcade titles (one batch lookup, cached 24 h on disk). Empty until loaded.
    private var realArcadeGames: [AppItem] = []
    private var pinnedStoryGameTrackID: Int?
    /// Verified App Store track ids of Apple Arcade titles (looked up by name on the VN store).
    private static let arcadeTrackIDs: [Int] = [
        1098342019, // Sneaky Sasquatch
        6744608300, // Subway Surfers+
        1552127102, // Fruit Ninja Classic+
        1609094795, // Sonic Dream Team
        1478978570, // Crossy Road Castle
        1584423325, // Bloons TD 6+
        1539172625, // Angry Birds Reloaded
        1553505132, // Hello Kitty Island Adventure
        1453901000, // Mini Motorways
        1556715867, // Solitaire by MobilityWare+
        1563005359, // Asphalt 8: Airborne+
        6746876060  // Flow Free+
    ]
    private(set) var todayEditorials: [EditorialItem] = MockData.todayEditorials
    private(set) var featuredApps: [FeaturedBannerItem] = MockData.appsFeaturedBanners
    private(set) var featuredGames: [FeaturedBannerItem] = MockData.gamesFeaturedBanners

    /// Bảng xếp hạng thật của Apple (chưa thay Custom App): dựng lại danh sách khi quyền Custom App của người dùng đổi.
    private var rawFreeApps: [AppItem] = MockData.topFreeApps
    private var rawFreeGames: [AppItem] = MockData.topFreeGames
    private(set) var appsSections: [StoreSection] = []
    private(set) var gamesSections: [StoreSection] = []
    private(set) var arcadeSections: [StoreSection] = []
    private(set) var todayDays: [TodayDayGroup] = []
    /// Past days appended while scrolling Today (endless).
    private var olderDays: [TodayDayGroup] = []

    private var hasLoadedInitialData = false
    /// Spotlight artwork (curated apps) kept so every rebuild keeps real banners.
    private var lastSpotlights: [AppItem] = []
    /// Top Free chart per genre id (extra shelves on Apps / Games).
    private var chartCache: [String: [AppItem]] = [:]

    // MARK: Endless shelves (Apps / Games / Arcade keep producing sections while scrolling)

    enum FeedKind: Hashable, Sendable { case apps, games, arcade }
    private(set) var moreShelves: [FeedKind: [StoreSection]] = [:]
    private var shelfCursor: [FeedKind: Int] = [:]
    private(set) var loadingMore: Set<FeedKind> = []
    private var shelfGeneration = 0

    /// Curated apps whose artwork feeds the Today hero cards and featured banners.
    private let curatedSpotlightIDs: [Int] = [
        1235601864, // TikTok
        579523206,  // Zalo
        544007664,  // YouTube
        324684580,  // Spotify
        1500855883, // CapCut
        1232780281, // Notion
        570060128   // Duolingo
    ]

    private static let gamesGenreId = 6014

    init() {
        topFreeApps = mergeCustomApps(MockData.topFreeApps, mode: .freeApps)
        topFreeGames = mergeCustomApps(MockData.topFreeGames, mode: .freeGames)
        restoreSnapshot()
        rebuildFeeds(spotlights: [])
        if hasLoadedLiveData { prefetchFirstScreenImages() }
    }

    // MARK: - Disk snapshot (instant first paint on relaunch)

    private struct Snapshot: Codable {
        var apps: [AppItem]
        var games: [AppItem]
        var spotlights: [AppItem]
        var arcade: [AppItem]
        var chartCache: [String: [AppItem]]
    }

    private static func snapshotURL(country: String) -> URL? {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?
            .appendingPathComponent("store-snapshot-\(country).json")
    }

    private func restoreSnapshot() {
        guard let url = Self.snapshotURL(country: countryCode),
              let data = try? Data(contentsOf: url),
              let snap = try? JSONDecoder().decode(Snapshot.self, from: data),
              snap.apps.count >= 10, snap.games.count >= 10 else { return }
        rawFreeApps = snap.apps.filter { !$0.isCustomApp }
        rawFreeGames = snap.games.filter { !$0.isCustomApp }
        topFreeApps = mergeCustomApps(rawFreeApps, mode: .freeApps)
        topFreeGames = mergeCustomApps(rawFreeGames, mode: .freeGames)
        lastSpotlights = snap.spotlights
        realArcadeGames = snap.arcade
        chartCache = snap.chartCache
        arcadeGames = makeArcadeGames()
        hasLoadedLiveData = true
    }

    private func saveSnapshot() {
        guard let url = Self.snapshotURL(country: countryCode) else { return }
        let snap = Snapshot(
            apps: topFreeApps.filter { !$0.isCustomApp }, games: topFreeGames.filter { !$0.isCustomApp },
            spotlights: lastSpotlights, arcade: realArcadeGames, chartCache: chartCache
        )
        Task.detached(priority: .utility) {
            if let data = try? JSONEncoder().encode(snap) { try? data.write(to: url, options: .atomic) }
        }
    }

    // MARK: - Loading

    func loadInitialData(forceRefresh: Bool = false) async {
        if hasLoadedInitialData && !forceRefresh { return }
        isLoading = true
        errorMessage = nil

        let country = countryCode
        var succeeded = false

        // Show each chart the moment it arrives instead of waiting for both.
        await withTaskGroup(of: (isGames: Bool, items: [AppItem]?).self) { group in
            group.addTask { (false, await self.fetchSafely { try await self.fetchTopFreeApps(country: country) }) }
            group.addTask { (true, await self.fetchSafely { try await self.fetchTopFreeGames(country: country) }) }
            for await result in group {
                guard let items = result.items, !items.isEmpty else { continue }
                succeeded = true
                if result.isGames {
                    rawFreeGames = items.filter { !$0.isCustomApp }
                    topFreeGames = mergeCustomApps(items, mode: .freeGames)
                } else {
                    rawFreeApps = items.filter { !$0.isCustomApp }
                    topFreeApps = mergeCustomApps(items, mode: .freeApps)
                }
                hasLoadedLiveData = true
                arcadeGames = makeArcadeGames()
                rebuildFeeds(spotlights: [])
                prefetchFirstScreenImages()
            }
        }

        guard succeeded else {
            errorMessage = L10n.text(vi: "Không thể kết nối App Store. Đang hiển thị danh mục ngoại tuyến.", en: "Unable to connect to the App Store. Showing offline catalog.")
            isLoading = false
            return
        }

        hasLoadedInitialData = true
        isLoading = false
        preloadFirstShelves()

        // Everything below is independent: run it concurrently so banners / shelves fill in fast.
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await self.loadArcadeAndRebuild(country: country) }
            group.addTask { await self.loadSpotlights(country: country) }
            group.addTask { await self.enrichChartsWithArtwork(country: country) }
            group.addTask { await self.loadPaidCharts(country: country) }
        }
        saveSnapshot()
    }

    private func loadArcadeAndRebuild(country: String) async {
        await loadRealArcadeGames(country: country)
        arcadeGames = makeArcadeGames()
        rebuildFeeds(spotlights: [])
    }

    /// One small batched lookup so Today heroes / banners get real screenshots.
    private func loadSpotlights(country: String) async {
        let spotlights = await fetchSpotlightArtwork(country: country)
        guard !spotlights.isEmpty else { return }
        lastSpotlights = spotlights
        rebuildFeeds(spotlights: spotlights)
        prefetchFirstScreenImages()
    }

    // MARK: - Endless Today (one past day per call)

    func loadMoreDays(count: Int = 2) {
        guard hasLoadedLiveData else { return }
        let apps = topFreeApps.filter { !$0.isCustomApp && !$0.screenshotURLs.isEmpty }
        let games = topFreeGames.filter { !$0.screenshotURLs.isEmpty }
        guard apps.count >= 6, games.count >= 6 else { return }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: L10n.appleAPILanguageCode)
        formatter.setLocalizedDateFormatFromTemplate("EEEEdMMMM")
        for _ in 0..<count {
            let k = olderDays.count + 1
            let date = Calendar.current.date(byAdding: .day, value: -k, to: .now) ?? .now
            let app = apps[(k * 3) % apps.count]
            let game = games[(k * 5 + 1) % games.count]
            let storyGame = games[(k * 7 + 2) % games.count]
            let collection = (0..<4).map { apps[(k * 4 + $0 + 1) % apps.count] }
            let gameCollection = (0..<4).map { games[(k * 4 + $0 + 3) % games.count] }
            let cards = [
                EditorialItem(
                    eyebrow: L10n.text(vi: "ỨNG DỤNG CỦA NGÀY", en: "APP OF THE DAY"), title: app.name,
                    subtitle: app.subtitle.isEmpty ? L10n.text(vi: "Khám phá ngay hôm nay trên App Store.", en: "Discover it on the App Store today.") : app.subtitle,
                    style: .appOfTheDay, heroTheme: app.iconStyle, heroSymbol: app.iconSymbol,
                    featuredApps: [app], storyBody: app.description),
                EditorialItem(
                    eyebrow: L10n.text(vi: "CƠ BẢN CẦN CÓ", en: "THE BASICS"),
                    title: L10n.text(vi: "Khám Phá \(storyGame.name)", en: "Discover \(storyGame.name)"),
                    subtitle: L10n.text(vi: "Thế giới trò chơi sống động và những trải nghiệm không thể bỏ lỡ.", en: "A vibrant game world with unforgettable adventures."),
                    style: .story, heroTheme: storyGame.iconStyle, heroSymbol: storyGame.iconSymbol,
                    featuredApps: [storyGame], storyBody: storyGame.description),
                EditorialItem(
                    eyebrow: L10n.text(vi: "BỘ SƯU TẬP", en: "COLLECTION"),
                    title: k % 2 == 0 ? L10n.text(vi: "Ứng Dụng Đáng Thử Hôm Nay", en: "Apps Worth Trying") : L10n.text(vi: "Trò Chơi Đáng Chơi Hôm Nay", en: "Games Worth Playing"),
                    subtitle: L10n.text(vi: "Chọn lọc từ bảng xếp hạng App Store.", en: "Picked from the App Store charts."),
                    style: .collection, heroTheme: k % 2 == 0 ? .emerald : .sunset, heroSymbol: k % 2 == 0 ? "sparkles.rectangle.stack.fill" : "gamecontroller.fill",
                    featuredApps: k % 2 == 0 ? collection : gameCollection,
                    storyBody: L10n.text(vi: "Cập nhật trực tiếp từ bảng xếp hạng App Store.", en: "Updated directly from live App Store charts.")),
                EditorialItem(
                    eyebrow: L10n.text(vi: "TRÒ CHƠI CỦA NGÀY", en: "GAME OF THE DAY"), title: game.name,
                    subtitle: L10n.text(vi: "Tham gia ngay những màn chơi kịch tính nhất.", en: "Jump into the most thrilling matches."),
                    style: .appOfTheDay, heroTheme: game.iconStyle, heroSymbol: game.iconSymbol,
                    featuredApps: [game], storyBody: game.description)
            ]
            olderDays.append(TodayDayGroup(date: date, dateTitle: formatter.string(from: date).capitalized(with: formatter.locale), cards: cards))
        }
        todayDays = [todayDays[0]] + olderDays
    }

    // MARK: - Endless shelves

    /// Tải sẵn loạt kệ đầu của tab Ứng dụng / Trò chơi để cuộn tới là có ngay.
    private func preloadFirstShelves() {
        for kind in [FeedKind.apps, .games] where moreShelves[kind, default: []].isEmpty {
            loadMoreShelves(kind)
        }
    }

    /// Appends the next few shelves of a tab (called when the user nears the end of the list).
    func loadMoreShelves(_ kind: FeedKind, count: Int = 3) {
        guard hasLoadedLiveData || kind == .arcade, !loadingMore.contains(kind) else { return }
        loadingMore.insert(kind)
        let generation = shelfGeneration
        Task {
            var added: [StoreSection] = []
            var attempts = 0
            while added.count < count && attempts < count * 6 {
                attempts += 1
                let n = shelfCursor[kind, default: 0]
                shelfCursor[kind] = n + 1
                if let section = await makeShelf(kind, index: n) { added.append(section) }
            }
            // Quyền Custom App vừa đổi trong lúc tải: bỏ kết quả cũ.
            guard generation == shelfGeneration else { return }
            moreShelves[kind, default: []].append(contentsOf: added)
            loadingMore.remove(kind)
            if !added.isEmpty { saveSnapshot() }
        }
    }

    private func cachedChart(feed: String, genreId: Int) async -> [AppItem] {
        let key = "\(feed)-\(genreId)"
        if let hit = chartCache[key] { return hit }
        let country = countryCode
        let isGame = AppleGenreCatalog.isGameGenre(genreId)
        let items = await fetchSafely {
            try await self.fetchRSSChart(feed: feed, genre: genreId, country: country, forcedSection: isGame ? .game : nil)
        } ?? []
        let merged = mergeCustomApps(items, mode: .replaceOnly)
        if !merged.isEmpty { chartCache[key] = merged }
        return merged
    }

    private func makeShelf(_ kind: FeedKind, index n: Int) async -> StoreSection? {
        if kind == .arcade { return makeArcadeShelf(index: n) }
        let genres = (kind == .games ? AppleGenreCatalog.gameGenres : AppleGenreCatalog.appGenres).map(\.id)
        guard !genres.isEmpty else { return nil }
        let round = n / genres.count
        let genreId = genres[(n + round) % genres.count]
        guard let genre = AppleGenreCatalog.genre(for: genreId) else { return nil }
        let paid = round % 2 == 1
        let page = (round / 2) % 5
        let chart = await cachedChart(feed: paid ? "toppaidapplications" : "topfreeapplications", genreId: genreId)
        let slice = Array(chart.dropFirst(page * 9).prefix(9))
        guard slice.count >= 3 else { return nil }
        let name = genre.vietnameseName
        let isGame = kind == .games
        let title: String
        switch (paid, page) {
        case (false, 0): title = isGame ? L10n.text(vi: "Trò Chơi \(name) Nổi Bật", en: "Top \(genre.englishName) Games") : L10n.text(vi: "\(name) Nổi Bật", en: "Top in \(genre.englishName)")
        case (true, _): title = isGame ? L10n.text(vi: "Trò Chơi \(name) Trả Phí", en: "Paid \(genre.englishName) Games") : L10n.text(vi: "\(name) Đáng Đồng Tiền", en: "Paid in \(genre.englishName)")
        default: title = isGame ? L10n.text(vi: "Thêm Trò Chơi \(name) Hay", en: "More \(genre.englishName) Games") : L10n.text(vi: "Khám Phá Thêm \(name)", en: "Discover More \(genre.englishName)")
        }
        let subtitle: String? = n % 3 == 1 ? L10n.text(vi: "Được người dùng Việt Nam yêu thích", en: "Loved by people near you") : nil
        if n % 3 == 2 {
            return StoreSection(kind: .twoRowShelf(title: title, subtitle: subtitle, apps: slice))
        }
        return StoreSection(kind: .compactShelf(title: title, subtitle: subtitle, apps: slice))
    }

    private func makeArcadeShelf(index n: Int) -> StoreSection? {
        let pool = arcadeGames
        // The original Arcade tab is finite: Top, New, then these 6 shelves, then the footer.
        guard pool.count >= 3, n < 6 else { return nil }
        // Same order as the original Arcade tab (after Top + New Games), then it keeps cycling.
        let titles: [(String, String)] = [
            (L10n.text(vi: "Khám Phá Đặc Quyền Của Arcade", en: "Discover Arcade Exclusives"), L10n.text(vi: "Trò chơi chỉ có trên Apple Arcade", en: "Only on Apple Arcade")),
            (L10n.text(vi: "Không Quảng Cáo Hay Mua In-App", en: "No Ads or In-App Purchases"), L10n.text(vi: "Chơi game hay trên App Store", en: "Play great games")),
            (L10n.text(vi: "Loạt Game Đình Đám Trên Arcade", en: "Hit Game Series on Arcade"), L10n.text(vi: "Gặp gỡ các nhân vật quen thuộc", en: "Meet familiar characters")),
            (L10n.text(vi: "Chơi Bản Trọn Vẹn Trên Arcade", en: "Play the Full Version on Arcade"), L10n.text(vi: "Bao gồm tất cả nội dung mở rộng", en: "All expansions included")),
            (L10n.text(vi: "Cả Nhà Cùng Vui", en: "Fun for the Whole Family"), L10n.text(vi: "Tô màu, tùy biến và xây dựng", en: "Color, create and build")),
            (L10n.text(vi: "Chơi Thử Thách Mới Mỗi Ngày", en: "A New Challenge Every Day"), L10n.text(vi: "Giải đố, săn điểm cao và hơn thế", en: "Puzzles, high scores and more"))
        ]
        let t = titles[n % titles.count]
        let start = (n * 4) % pool.count
        let rotated = Array(pool[start...] + pool[..<start])
        let apps = Array(rotated.prefix(n % 3 == 2 ? 8 : 6))
        return StoreSection(kind: n % 3 == 2
            ? .twoRowShelf(title: t.0, subtitle: t.1, apps: apps)
            : .compactShelf(title: t.0, subtitle: t.1, apps: apps))
    }

    private func enrichChartsWithArtwork(country: String) async {
        let ids = Array(NSOrderedSet(array: (topFreeApps + topFreeGames).filter { !$0.isCustomApp }.compactMap(\.trackId))) as? [Int] ?? []
        guard !ids.isEmpty else { return }
        let chunks = stride(from: 0, to: ids.count, by: 40).map { Array(ids[$0..<min($0 + 40, ids.count)]) }

        var enriched: [Int: AppItem] = [:]
        await withTaskGroup(of: [AppItem].self) { group in
            for chunk in chunks {
                group.addTask { await self.fetchSafely { try await self.lookupApps(ids: chunk, country: country) } ?? [] }
            }
            for await items in group {
                for item in items { if let tid = item.trackId { enriched[tid] = item } }
            }
        }
        guard !enriched.isEmpty else { return }

        func upgrade(_ list: [AppItem]) -> [AppItem] {
            list.map { item in
                guard !item.isCustomApp, let tid = item.trackId, let full = enriched[tid] else { return item }
                return full.withChartRank(item.chartRank)
            }
        }
        topFreeApps = upgrade(topFreeApps)
        topFreeGames = upgrade(topFreeGames)
        rawFreeApps = upgrade(rawFreeApps)
        rawFreeGames = upgrade(rawFreeGames)
        arcadeGames = makeArcadeGames()
        rebuildFeeds(spotlights: [])
        prefetchFirstScreenImages()
    }

    /// Warms the RAM cache with the first Today hero and the first 3 banners of Apps/Games.
    private func prefetchFirstScreenImages() {
        let heroURLs = todayEditorials.prefix(2).compactMap { $0.primaryApp?.screenshotURLs.first }
        ImageCache.shared.prefetch(Array(heroURLs), targetSize: CGSize(width: 420, height: 580))
        let bannerURLs = (featuredApps.prefix(3) + featuredGames.prefix(3)).compactMap { FeaturedBannerCard.preferredBannerURL(for: $0.app) }
        ImageCache.shared.prefetch(Array(bannerURLs), targetSize: CGSize(width: 360, height: 234))

        // Resolve App Preview video links for the same apps (hero first), de-duplicated, real apps only.
        var seen = Set<Int>()
        let videoTargets: [(trackId: Int, storeURL: URL?)] = (
            todayEditorials.prefix(3).compactMap(\.primaryApp)
            + featuredApps.prefix(3).map(\.app)
            + featuredGames.prefix(3).map(\.app)
        ).compactMap { app in
            guard !app.isCustomApp, let tid = app.trackId, seen.insert(tid).inserted else { return nil }
            return (tid, app.storeURL)
        }
        AppPreviewVideoService.shared.prewarm(videoTargets)
    }

    func refresh() async {
        await loadInitialData(forceRefresh: true)
    }

    /// Switches storefront region (`"vn"` / `"us"`) and reloads the charts.
    func switchCountry(to newCountryCode: String) async {
        let normalized = newCountryCode.lowercased()
        guard normalized != countryCode else { return }
        countryCode = normalized
        hasLoadedLiveData = false
        hasLoadedInitialData = false
        await loadInitialData(forceRefresh: true)
    }

    // MARK: - Search / Detail

    /// Live search: Custom Apps matching the query first, then iTunes results (duplicates removed).
    /// Callers debounce (350 ms) and cancel stale tasks.
    func searchApps(query: String, limit: Int = 30) async -> [AppItem] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        let remote: [AppItem]
        do {
            remote = try await lookupJSON(
                path: "search",
                items: [
                    URLQueryItem(name: "term", value: trimmed),
                    URLQueryItem(name: "entity", value: "software"),
                    URLQueryItem(name: "limit", value: "\(limit)")
                ]
            )
        } catch {
            remote = offlineSearchFallback(query: trimmed)
        }
        return mergeCustomApps(remote, mode: .search(query: trimmed))
    }

    /// Lazy `/lookup` for `AppDetailView`: only Apple apps that have no screenshots yet.
    func ensureFullDetails(for app: AppItem) async -> AppItem {
        guard !app.isCustomApp, app.screenshotURLs.isEmpty, let trackId = app.trackId else { return app }
        guard let fetched = await fetchSafely({
            try await self.lookupApps(ids: [trackId], country: self.countryCode)
        }), let full = fetched.first else {
            return app
        }
        let replaced = mergeCustomApps([full], mode: .replaceOnly).first ?? full
        return replaced.withChartRank(app.chartRank)
    }

    func relatedApps(for app: AppItem, limit: Int = 9) -> [AppItem] {
        Array(
            (topFreeApps + topFreeGames)
                .filter { $0.id != app.id && $0.sectionType == app.sectionType }
                .prefix(limit)
        )
    }

    // MARK: - Custom Apps merge (the single merge function)

    enum MergeMode {
        /// Top Free Apps: strip originals, pin the 13 Custom Apps at #1...#13, Apple apps follow.
        case freeApps
        /// Top Free Games: swap replaced originals and apply optional game pins.
        case freeGames
        /// Any list: only swap replaced originals for their Custom App.
        case replaceOnly
        /// Search: matching Custom Apps on top, then the remote results.
        case search(query: String)
    }

    func mergeCustomApps(_ apple: [AppItem], mode: MergeMode) -> [AppItem] {
        let originals = indexByTrackId(apple)
        let replacements = CustomAppsCatalog.replacementByTrackId

        func swapReplaced(_ items: [AppItem]) -> [AppItem] {
            deduplicated(items.map { item in
                guard let tid = item.trackId, let custom = replacements[tid] else { return item }
                return enrich(custom, with: item, rank: item.chartRank)
            })
        }

        func ranked(_ items: [AppItem]) -> [AppItem] {
            deduplicated(items).enumerated().map { $1.withChartRank($0 + 1) }
        }

        switch mode {
        case .replaceOnly:
            return swapReplaced(apple)

        case .freeApps:
            var blockedTrackIds = Set(replacements.keys)
            CustomAppsCatalog.allCustomApps.compactMap(\.trackId).forEach { blockedTrackIds.insert($0) }
            let blockedIDs = Set(CustomAppsCatalog.allCustomApps.map(\.id))

            var merged = apple.filter { item in
                if blockedIDs.contains(item.id) { return false }
                if let tid = item.trackId, blockedTrackIds.contains(tid) { return false }
                return true
            }
            for pin in CustomAppsCatalog.topFreeAppsPins {
                let custom = pin.app.trackId.flatMap { originals[$0] }.map { enrich(pin.app, with: $0, rank: nil) } ?? pin.app
                merged.insert(custom, at: min(max(0, pin.index), merged.count))
            }
            return ranked(merged)

        case .freeGames:
            var merged = swapReplaced(apple)
            let pins = CustomAppsCatalog.topFreeGamesPins
            if !pins.isEmpty {
                let pinned = Set(pins.map(\.app.id))
                merged.removeAll { pinned.contains($0.id) }
                for pin in pins { merged.insert(pin.app, at: min(max(0, pin.index), merged.count)) }
            }
            return ranked(merged)

        case .search(let query):
            let matching = customSearchMatches(query)
                .map { custom in custom.trackId.flatMap { originals[$0] }.map { enrich(custom, with: $0, rank: nil) } ?? custom }
            return deduplicated(matching + swapReplaced(apple))
        }
    }

    /// Custom App identity wins; fresh secondary metadata is inherited from the Apple original.
    private func enrich(_ custom: AppItem, with original: AppItem, rank: Int?) -> AppItem {
        AppItem(
            id: custom.id,
            trackId: custom.trackId ?? original.trackId,
            name: custom.name,
            subtitle: custom.subtitle,
            developer: custom.developer,
            sectionType: custom.sectionType,
            category: custom.category,
            iconSymbol: custom.iconSymbol,
            iconStyle: custom.iconStyle,
            iconURL: custom.iconURL ?? original.iconURL,
            screenshotURLs: custom.screenshotURLs.isEmpty ? original.screenshotURLs : custom.screenshotURLs,
            storeURL: custom.storeURL,
            priceValue: custom.priceValue,
            defaultAction: custom.defaultAction,
            hasInAppPurchases: custom.hasInAppPurchases,
            isArcade: custom.isArcade,
            rating: original.rating > 0 ? original.rating : custom.rating,
            ratingCountText: original.ratingCountText.isEmpty ? custom.ratingCountText : original.ratingCountText,
            ageRating: original.ageRating.isEmpty ? custom.ageRating : original.ageRating,
            chartRank: rank ?? custom.chartRank,
            sizeText: original.sizeText.isEmpty ? custom.sizeText : original.sizeText,
            languageText: custom.languageText,
            version: original.version.isEmpty ? custom.version : original.version,
            whatsNew: custom.whatsNew.isEmpty ? original.whatsNew : custom.whatsNew,
            description: custom.description.isEmpty ? original.description : custom.description,
            screenshots: custom.screenshots.isEmpty ? original.screenshots : custom.screenshots,
            isCustomApp: true,
            localIconName: custom.localIconName,
            localScreenshotNames: custom.localScreenshotNames,
            launchMode: custom.launchMode
        )
    }

    // MARK: Search scoring

    private static func fold(_ text: String) -> String {
        text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .lowercased()
            .replacingOccurrences(of: "đ", with: "d")
    }

    /// Relevance of a Custom App for `query` (0 = no match).
    /// 100 name starts with query · 70 a word of the name starts with it · 40 name contains it ·
    /// 15 only subtitle/developer/category contains it (ignored for 1-2 letter queries to avoid
    /// "mb" matching the middle of "Vietcombank").
    func searchScore(_ query: String, app: AppItem) -> Int {
        let q = Self.fold(query.trimmingCharacters(in: .whitespacesAndNewlines))
        guard !q.isEmpty else { return 0 }
        let name = Self.fold(app.name)
        let words = name.split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init)
        let compactQ = q.replacingOccurrences(of: " ", with: "")
        let compactName = name.replacingOccurrences(of: " ", with: "")

        var score = 0
        if name.hasPrefix(q) || compactName.hasPrefix(compactQ) {
            score = 100
        } else if words.contains(where: { $0.hasPrefix(q) }) {
            score = 70
        } else if name.contains(q) || compactName.contains(compactQ) {
            score = 40
        } else if q.count >= 3 {
            let rest = Self.fold("\(app.subtitle) \(app.developer) \(app.category)")
            if rest.contains(q) || rest.replacingOccurrences(of: " ", with: "").contains(compactQ) { score = 15 }
        }

        // Common Vietnamese banking shorthands.
        let aliases: [String: String] = ["tcb": "techcombank", "tpb": "tpbank", "stb": "sacombank", "vcb": "vietcombank"]
        if score < 70, let target = aliases[compactQ], compactName.contains(target) || Self.fold(app.developer).contains(target) {
            score = 70
        }
        return score
    }

    /// Matching Custom Apps, best score first (ties keep catalog order #1 -> #13). Synchronous, 0 ms.
    func customSearchMatches(_ query: String) -> [AppItem] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        var scored: [(offset: Int, score: Int, app: AppItem)] = []
        for (offset, app) in CustomAppsCatalog.allCustomApps.enumerated() {
            let score = searchScore(trimmed, app: app)
            if score > 0 { scored.append((offset, score, app)) }
        }
        scored.sort { lhs, rhs in
            lhs.score != rhs.score ? lhs.score > rhs.score : lhs.offset < rhs.offset
        }
        return scored.map { $0.app }
    }

    private func indexByTrackId(_ items: [AppItem]) -> [Int: AppItem] {
        var map: [Int: AppItem] = [:]
        for item in items where !item.isCustomApp {
            if let tid = item.trackId, map[tid] == nil { map[tid] = item }
        }
        return map
    }

    /// De-duplicates by `id` and `trackId`, keeping the first occurrence.
    private func deduplicated(_ items: [AppItem]) -> [AppItem] {
        var seenIDs = Set<UUID>()
        var seenTrackIds = Set<Int>()
        return items.filter { item in
            guard seenIDs.insert(item.id).inserted else { return false }
            if let tid = item.trackId { return seenTrackIds.insert(tid).inserted }
            return true
        }
    }

    // MARK: - Networking (plain URLSession; caching is handled by the system URLCache)

    private func fetchTopFreeApps(country: String) async throws -> [AppItem] {
        // iTunes RSS trước (~0,3 s). Nguồn Marketing Tools hay treo đến hết timeout nên chỉ dùng dự phòng.
        if let url = URL(string: "https://itunes.apple.com/\(country)/rss/topfreeapplications/limit=100/json"),
           let decoded = try? await fetchJSON(ITunesRSSResponse.self, from: url) {
            var rank = 0
            let apps = (decoded.feed?.entry?.elements ?? []).compactMap { entry -> AppItem? in
                guard let item = entry.toLightweightAppItem(rank: rank + 1, forcedSectionType: nil),
                      item.sectionType == .app else { return nil }
                rank += 1
                return item
            }
            if !apps.isEmpty { return Array(apps.prefix(50)) }
        }

        guard let url = URL(string: "https://rss.marketingtools.apple.com/api/v2/\(country)/apps/top-free/100/apps.json") else {
            throw URLError(.badURL)
        }
        let decoded = try await fetchJSON(MarketingToolsRSSResponse.self, from: url)
        var rank = 0
        let apps = (decoded.feed?.results?.elements ?? []).compactMap { entry -> AppItem? in
            guard let item = entry.toLightweightAppItem(rank: rank + 1, forcedSectionType: nil),
                  item.sectionType == .app else { return nil }
            rank += 1
            return item
        }
        return Array(apps.prefix(50))
    }

    private func fetchTopFreeGames(country: String) async throws -> [AppItem] {
        try await fetchRSSChart(feed: "topfreeapplications", genre: Self.gamesGenreId, country: country, forcedSection: .game)
    }

    /// iTunes RSS chart (`topfreeapplications` / `toppaidapplications`), optionally for one genre.
    private func fetchRSSChart(feed: String, genre: Int?, country: String, forcedSection: AppSectionType?) async throws -> [AppItem] {
        let genrePart = genre.map { "/genre=\($0)" } ?? ""
        guard let url = URL(string: "https://itunes.apple.com/\(country)/rss/\(feed)/limit=50\(genrePart)/json") else {
            throw URLError(.badURL)
        }
        let decoded = try await fetchJSON(ITunesRSSResponse.self, from: url)
        var rank = 0
        return (decoded.feed?.entry?.elements ?? []).compactMap { entry -> AppItem? in
            guard let item = entry.toLightweightAppItem(rank: rank + 1, forcedSectionType: forcedSection) else { return nil }
            rank += 1
            return item
        }
    }

    /// Top Free chart of one genre (Search > Explore category tiles). Finance (6015) gets the Custom Apps on top.
    func fetchGenreChart(genreId: Int) async -> [AppItem] {
        let isGame = AppleGenreCatalog.isGameGenre(genreId)
        guard let items = await fetchSafely({
            try await self.fetchRSSChart(feed: "topfreeapplications", genre: genreId, country: self.countryCode, forcedSection: isGame ? .game : nil)
        }) else { return [] }
        return genreId == 6015 ? mergeCustomApps(items, mode: .freeApps) : mergeCustomApps(items, mode: .replaceOnly)
    }

    private func loadPaidCharts(country: String) async {
        async let apps = fetchSafely { try await self.fetchRSSChart(feed: "toppaidapplications", genre: nil, country: country, forcedSection: .app) }
        async let games = fetchSafely { try await self.fetchRSSChart(feed: "toppaidapplications", genre: Self.gamesGenreId, country: country, forcedSection: .game) }
        let (a, g) = await (apps, games)
        if let a, !a.isEmpty { topPaidApps = a }
        if let g, !g.isEmpty { topPaidGames = g }
    }

    private func lookupApps(ids: [Int], country: String) async throws -> [AppItem] {
        guard !ids.isEmpty else { return [] }
        return try await lookupJSON(
            path: "lookup",
            items: [URLQueryItem(name: "id", value: ids.map(String.init).joined(separator: ","))],
            country: country
        )
    }

    /// Shared `search` / `lookup` request for iTunes (`country` + `lang=vi_vn` are added here).
    private func lookupJSON(path: String, items: [URLQueryItem], country: String? = nil) async throws -> [AppItem] {
        var components = URLComponents(string: "https://itunes.apple.com/\(path)")
        components?.queryItems = items + [
            URLQueryItem(name: "country", value: country ?? countryCode),
            URLQueryItem(name: "lang", value: L10n.appleAPILanguageCode)
        ]
        guard let url = components?.url else { throw URLError(.badURL) }
        let decoded = try await fetchJSON(ITunesLookupResponse.self, from: url)
        return (decoded.results?.elements ?? []).compactMap { $0.toAppItem(rank: nil, forcedSectionType: nil) }
    }

    private func fetchJSON<T: Decodable>(_ type: T.Type, from url: URL) async throws -> T {
        var request = URLRequest(url: url, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 15)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        let (data, response) = try await URLSession.shared.data(for: request)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(T.self, from: data)
    }

    private func fetchSafely<T>(_ operation: @escaping () async throws -> T) async -> T? {
        do { return try await operation() } catch { return nil }
    }

    private func offlineSearchFallback(query: String) -> [AppItem] {
        deduplicated(topFreeApps + topFreeGames).filter {
            $0.name.localizedStandardContains(query) || $0.developer.localizedStandardContains(query)
        }
    }

    /// Real top apps/games (+ curated picks) used for Today heroes and featured banners.
    private func fetchSpotlightArtwork(country: String) async -> [AppItem] {
        let realTop = (topFreeApps.filter { !$0.isCustomApp }.prefix(4) + topFreeGames.prefix(5)).compactMap(\.trackId)
        let ids = Array(NSOrderedSet(array: curatedSpotlightIDs + realTop)) as? [Int] ?? curatedSpotlightIDs
        guard let looked = await fetchSafely({ try await self.lookupApps(ids: Array(ids.prefix(20)), country: country) }) else {
            return []
        }
        return mergeCustomApps(looked, mode: .replaceOnly)
    }

    /// ONE `/lookup` for every Arcade id; the raw response is cached 24 h in Caches (stale copy used if offline).
    private func loadRealArcadeGames(country: String) async {
        let ids = Self.arcadeTrackIDs
        let cacheURL = URL.cachesDirectory.appending(path: "arcade-lookup-\(country).json")
        let modified = (try? cacheURL.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate
        let isFresh = modified.map { Date().timeIntervalSince($0) < 24 * 3600 } ?? false

        func decode(_ data: Data) -> [AppItem] {
            guard let decoded = try? JSONDecoder().decode(ITunesLookupResponse.self, from: data) else { return [] }
            let items = (decoded.results?.elements ?? []).compactMap { $0.toAppItem(rank: nil, forcedSectionType: .game) }
            let order = Dictionary(uniqueKeysWithValues: ids.enumerated().map { ($1, $0) })
            return items.sorted { (order[$0.trackId ?? 0] ?? 99) < (order[$1.trackId ?? 0] ?? 99) }
        }

        if isFresh, let data = try? Data(contentsOf: cacheURL) {
            let items = decode(data)
            if !items.isEmpty { realArcadeGames = items; return }
        }

        var components = URLComponents(string: "https://itunes.apple.com/lookup")
        components?.queryItems = [
            URLQueryItem(name: "id", value: ids.map(String.init).joined(separator: ",")),
            URLQueryItem(name: "country", value: country),
            URLQueryItem(name: "lang", value: L10n.appleAPILanguageCode)
        ]
        if let url = components?.url,
           let (data, response) = try? await URLSession.shared.data(from: url),
           (response as? HTTPURLResponse)?.statusCode == 200 {
            let items = decode(data)
            if !items.isEmpty {
                realArcadeGames = items
                try? data.write(to: cacheURL, options: .atomic)
                return
            }
        }
        // Offline / error: reuse a stale cache, else keep the chart-derived pool.
        if let data = try? Data(contentsOf: cacheURL) {
            let items = decode(data)
            if !items.isEmpty { realArcadeGames = items }
        }
    }

    private func makeArcadeGames() -> [AppItem] {
        if !realArcadeGames.isEmpty {
            return realArcadeGames.map { item in
                AppItem(
                    id: item.id, trackId: item.trackId, name: item.name, subtitle: item.subtitle,
                    developer: item.developer, sectionType: .game, category: item.category,
                    iconSymbol: item.iconSymbol, iconStyle: item.iconStyle, iconURL: item.iconURL,
                    screenshotURLs: item.screenshotURLs, storeURL: item.storeURL, priceValue: 0,
                    defaultAction: .get, hasInAppPurchases: false, isArcade: true, rating: item.rating,
                    ratingCountText: item.ratingCountText, ageRating: item.ageRating, chartRank: nil,
                    sizeText: item.sizeText, languageText: item.languageText, version: item.version,
                    whatsNew: item.whatsNew, description: item.description, screenshots: item.screenshots
                )
            }
        }
        let pool = Array(topFreeGames.dropFirst(18).prefix(18))
        let source = pool.count >= 6 ? pool : Array(topFreeGames.reversed().prefix(18))
        return source.map { item in
            AppItem(
                id: item.id, trackId: item.trackId, name: item.name, subtitle: item.subtitle,
                developer: item.developer, sectionType: .game, category: item.category,
                iconSymbol: item.iconSymbol, iconStyle: item.iconStyle, iconURL: item.iconURL,
                screenshotURLs: item.screenshotURLs, storeURL: item.storeURL, priceValue: 0,
                defaultAction: .get, hasInAppPurchases: false, isArcade: true, rating: item.rating,
                ratingCountText: item.ratingCountText, ageRating: item.ageRating, chartRank: item.chartRank,
                sizeText: item.sizeText, languageText: item.languageText, version: item.version,
                whatsNew: item.whatsNew, description: item.description, screenshots: item.screenshots
            )
        }
    }

    // MARK: - Derived feeds (finite, no pagination)

    private func rebuildFeeds(spotlights incoming: [AppItem]) {
        let spotlights = incoming.isEmpty ? lastSpotlights : incoming
        rebuildFeaturedBanners(spotlights: spotlights)
        rebuildTodayEditorials(spotlights: spotlights)

        let favoriteApps = Array(topFreeApps.dropFirst(CustomAppsCatalog.allCustomApps.count).prefix(9))
        let popularApps = favoriteApps.count >= 3 ? favoriteApps : Array(topFreeApps.reversed().prefix(9))

        appsSections = [
            StoreSection(kind: .categoryPills(AppleGenreCatalog.appGenres.map(AppCategoryItem.init(genre:)))),
            StoreSection(kind: .featuredBanners(featuredApps)),
            StoreSection(kind: .rankedShelf(title: L10n.text(vi: "Top Ứng Dụng Miễn Phí", en: "Top Free Apps"), subtitle: nil, apps: topFreeApps)),
            StoreSection(kind: .compactShelf(title: L10n.text(vi: "Được Yêu Thích Ở Việt Nam", en: "Popular Near You"), subtitle: nil, apps: popularApps)),
            StoreSection(kind: .inAppEvents(title: L10n.text(vi: "Sự Kiện Trong Ứng Dụng", en: "In-App Events"), subtitle: L10n.text(vi: "Đang diễn ra", en: "Happening now"), events: appInAppEvents))
        ]

        let gamesWePlay = Array(topFreeGames.dropFirst(9).prefix(9))
        let gamesWePlayList = gamesWePlay.count >= 3 ? gamesWePlay : Array(topFreeGames.reversed().prefix(9))
        gamesSections = [
            StoreSection(kind: .categoryPills(AppleGenreCatalog.gameGenres.map(AppCategoryItem.init(genre:)))),
            StoreSection(kind: .featuredBanners(featuredGames)),
            StoreSection(kind: .rankedShelf(title: L10n.text(vi: "Top Trò Chơi Miễn Phí", en: "Top Free Games"), subtitle: nil, apps: topFreeGames)),
            StoreSection(kind: .compactShelf(title: L10n.text(vi: "Trò Chơi Chúng Tôi Đang Chơi", en: "Games We're Playing"), subtitle: nil, apps: gamesWePlayList)),
            StoreSection(kind: .compactShelf(title: L10n.text(vi: "Dành Cho Bạn Trong Apple Arcade", en: "For You in Apple Arcade"), subtitle: nil, apps: Array(arcadeGames.prefix(6)))),
            StoreSection(kind: .inAppEvents(title: L10n.text(vi: "Sự Kiện Đặc Sắc Trong Trò Chơi", en: "Events You Might Like"), subtitle: L10n.text(vi: "Đang diễn ra", en: "Happening now"), events: gameInAppEvents))
        ]

        let primary = Array(arcadeGames.prefix(12))
        let secondary = Array((arcadeGames.dropFirst(6) + arcadeGames.prefix(6)).prefix(8))
        arcadeSections = [
            StoreSection(kind: .rankedShelf(title: L10n.text(vi: "Top Trò Chơi Arcade", en: "Top Arcade Games"), subtitle: nil, apps: primary)),
            StoreSection(kind: .twoRowShelf(title: L10n.text(vi: "Trò Chơi Mới", en: "New Games"), subtitle: L10n.text(vi: "Thưởng thức game hay vừa ra mắt", en: "Fresh games to enjoy"), apps: secondary.isEmpty ? primary : secondary))
        ]

        todayDays = [
            TodayDayGroup(date: .now, dateTitle: L10n.text(vi: "Hôm nay", en: "Today"), cards: todayEditorials)
        ] + olderDays
    }

    // MARK: - Quyền Custom App theo người dùng

    /// Gọi khi danh sách Custom App được cấp cho người dùng đổi (đăng nhập, đăng xuất, admin sửa): dựng lại mọi danh sách từ dữ liệu thật.
    func entitlementsChanged() {
        chartCache = [:]
        moreShelves = [:]
        shelfCursor = [:]
        loadingMore = []
        shelfGeneration += 1
        topFreeApps = mergeCustomApps(rawFreeApps, mode: .freeApps)
        topFreeGames = mergeCustomApps(rawFreeGames, mode: .freeGames)
        arcadeGames = makeArcadeGames()
        refreshInstallStates()
        rebuildFeeds(spotlights: [])
        if hasLoadedInitialData { preloadFirstShelves() }
    }

    /// Short tagline that never just repeats the category shown in the banner footer.
    private static func bannerTagline(for app: AppItem) -> String {
        let sub = app.subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if !sub.isEmpty, sub.caseInsensitiveCompare(app.category) != .orderedSame { return sub }
        let firstLine = app.description.split(whereSeparator: \.isNewline).first.map(String.init) ?? ""
        let sentence = firstLine.split(separator: ".").first.map(String.init) ?? firstLine
        if sentence.count >= 8 { return sentence.count > 70 ? String(sentence.prefix(67)) + "..." : sentence }
        return L10n.text(vi: "Nổi bật trên App Store hôm nay", en: "Featured on the App Store today")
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
                FeaturedBannerItem(eyebrow: eyebrows[index % eyebrows.count], title: app.name, subtitle: Self.bannerTagline(for: app), theme: themes[index % themes.count], app: app)
            }
        }

        let gameCandidates = deduplicated(spotlights.filter { $0.sectionType == .game } + topFreeGames)
        if gameCandidates.count >= 5 {
            let eyebrows = [
                L10n.text(vi: "TỪ CÁC BIÊN TẬP VIÊN", en: "EDITORS' CHOICE"),
                L10n.text(vi: "CẬP NHẬT MỚI", en: "NEW UPDATE"),
                L10n.text(vi: "ĐƯỢC YÊU THÍCH", en: "FAVORITES"),
                L10n.text(vi: "TRÒ CHƠI NỔI BẬT", en: "FEATURED GAME"),
                L10n.text(vi: "SỰ KIỆN ĐẶC SẮC", en: "SPECIAL EVENT")
            ]
            let themes: [AppColorTheme] = [.indigo, .crimson, .amber, .ocean, .violet]
            featuredGames = gameCandidates.prefix(5).enumerated().map { index, game in
                FeaturedBannerItem(eyebrow: eyebrows[index % eyebrows.count], title: game.name, subtitle: Self.bannerTagline(for: game), theme: themes[index % themes.count], app: game)
            }
        }
    }

    private func rebuildTodayEditorials(spotlights: [AppItem]) {
        let appPool = deduplicated(spotlights.filter { $0.sectionType == .app } + topFreeApps)
        let gamePool = deduplicated(spotlights.filter { $0.sectionType == .game } + topFreeGames)

        guard let fallbackHero = appPool.first, let gameOfTheDay = gamePool.first, appPool.count >= 5 else { return }

        // TPBank Mobile (Custom App) is pinned as Hero #1.
        let appOfTheDay = resolveTodayHero(from: appPool, fallback: fallbackHero)
        let remainingApps = appPool.filter { $0.id != appOfTheDay.id && $0.trackId != appOfTheDay.trackId }
        let basicsCollection = Array(remainingApps.prefix(4))
        let storyCandidates = Array(gamePool.dropFirst(2).prefix(8))
        // Pinned once chosen so the card keeps one image across rebuilds / scrolling.
        let storyGame: AppItem
        if let pinned = pinnedStoryGameTrackID, let kept = gamePool.first(where: { $0.trackId == pinned }), !kept.screenshotURLs.isEmpty {
            storyGame = kept
        } else {
            storyGame = storyCandidates.first(where: { !$0.screenshotURLs.isEmpty }) ?? storyCandidates.first ?? gameOfTheDay
            if !storyGame.screenshotURLs.isEmpty { pinnedStoryGameTrackID = storyGame.trackId }
        }
        let trendingGames = Array(gamePool.dropFirst(3).prefix(4))
        let trendingCollection = trendingGames.count >= 3 ? trendingGames : Array(remainingApps.dropFirst(4).prefix(4))

        todayEditorials = [
            EditorialItem(
                eyebrow: L10n.text(vi: "ĐƯỢC YÊU THÍCH", en: "FAVORITES"),
                title: appOfTheDay.name,
                subtitle: L10n.text(
                    vi: "Khám phá trải nghiệm sáng tạo và kết nối nổi bật mỗi ngày cùng \(appOfTheDay.name).",
                    en: "Discover standout everyday experiences with \(appOfTheDay.name)."
                ),
                style: .appOfTheDay, heroTheme: appOfTheDay.iconStyle, heroSymbol: appOfTheDay.iconSymbol,
                featuredApps: [appOfTheDay], storyBody: appOfTheDay.description
            ),
            EditorialItem(
                eyebrow: L10n.text(vi: "ĐƯỢC YÊU THÍCH", en: "FAVORITES"),
                title: L10n.text(vi: "Ứng Dụng Thiết Yếu Mỗi Ngày", en: "Everyday Essential Apps"),
                subtitle: L10n.text(vi: "Bốn ứng dụng dẫn đầu bảng xếp hạng App Store hôm nay.", en: "Four standout apps topping the App Store charts today."),
                style: .collection, heroTheme: .emerald, heroSymbol: "sparkles.rectangle.stack.fill",
                featuredApps: basicsCollection,
                storyBody: L10n.text(vi: "Khám phá bốn ứng dụng được người dùng iPhone tin dùng hàng ngày.", en: "Explore four apps trusted by iPhone users every day.")
            ),
            EditorialItem(
                eyebrow: L10n.text(vi: "TRÒ CHƠI CỦA NGÀY", en: "GAME OF THE DAY"),
                title: gameOfTheDay.name,
                subtitle: L10n.text(vi: "Tham gia ngay những màn đối đầu kịch tính và sự kiện mới nhất.", en: "Jump into thrilling matches and brand-new seasonal events."),
                style: .appOfTheDay, heroTheme: gameOfTheDay.iconStyle, heroSymbol: gameOfTheDay.iconSymbol,
                featuredApps: [gameOfTheDay], storyBody: gameOfTheDay.description
            ),
            EditorialItem(
                eyebrow: L10n.text(vi: "CƠ BẢN CẦN CÓ", en: "THE BASICS"),
                title: L10n.text(vi: "Khám Phá \(storyGame.name)", en: "Discover \(storyGame.name)"),
                subtitle: L10n.text(vi: "Thế giới trò chơi sống động và những trải nghiệm không thể bỏ lỡ.", en: "A vibrant game world with unforgettable adventures."),
                style: .story, heroTheme: storyGame.iconStyle, heroSymbol: storyGame.iconSymbol,
                featuredApps: [storyGame], storyBody: storyGame.description
            ),
            EditorialItem(
                eyebrow: L10n.text(vi: "BỘ SƯU TẬP", en: "COLLECTION"),
                title: L10n.text(vi: "Trò Chơi Thú Vị Chúng Tôi Đang Chơi", en: "Great Games We're Playing"),
                subtitle: L10n.text(vi: "Những tựa game được yêu thích nhất trên App Store hôm nay.", en: "Top-rated games loved by players on the App Store today."),
                style: .collection, heroTheme: .sunset, heroSymbol: "heart.fill",
                featuredApps: trendingCollection,
                storyBody: L10n.text(vi: "Cập nhật trực tiếp từ bảng xếp hạng App Store.", en: "Updated directly from live App Store charts.")
            )
        ]
    }

    private func resolveTodayHero(from pool: [AppItem], fallback: AppItem) -> AppItem {
        guard let hero = CustomAppsCatalog.todayHeroApp else { return fallback }
        if let tid = hero.trackId, let live = pool.first(where: { $0.trackId == tid && !$0.isCustomApp }) {
            return enrich(hero, with: live, rank: hero.chartRank)
        }
        return hero
    }

    // MARK: - In-App Events (generated from live top lists)

    var appInAppEvents: [InAppEventItem] {
        guard hasLoadedLiveData, topFreeApps.count >= 4 else { return MockData.appInAppEvents }
        let templates: [(badge: String, title: String, time: String, symbol: String)] = [
            (L10n.text(vi: "ĐANG DIỄN RA", en: "HAPPENING NOW"), L10n.text(vi: "Cập Nhật Tính Năng Mới", en: "New Feature Update"), L10n.text(vi: "Kết thúc Thứ Sáu", en: "Ends Friday"), "sparkles"),
            (L10n.text(vi: "HIỆN CÓ SẴN", en: "AVAILABLE NOW"), L10n.text(vi: "Ưu Đãi Thành Viên", en: "Member Spotlight"), L10n.text(vi: "Kết thúc Chủ Nhật", en: "Ends Sunday"), "star.fill"),
            (L10n.text(vi: "SỰ KIỆN ĐẶC BIỆT", en: "SPECIAL EVENT"), L10n.text(vi: "Khám Phá Bộ Sưu Tập Mới", en: "Explore New Collection"), L10n.text(vi: "Còn 3 ngày", en: "3 days left"), "flame.fill"),
            (L10n.text(vi: "CẬP NHẬT LỚN", en: "MAJOR UPDATE"), L10n.text(vi: "Trải Nghiệm Thế Hệ Mới", en: "Next-Gen Experience"), L10n.text(vi: "Mùa giải mới", en: "New season"), "bolt.fill")
        ]
        let taken = Set((featuredApps.map(\.app) + todayEditorials.compactMap(\.primaryApp)).compactMap(\.trackId))
        let candidates = topFreeApps.filter { !$0.isCustomApp && !taken.contains($0.trackId ?? -1) }
        let pool = candidates.count >= 4 ? candidates : topFreeApps
        return makeEvents(templates: templates, pool: pool)
    }

    var gameInAppEvents: [InAppEventItem] {
        guard hasLoadedLiveData, topFreeGames.count >= 4 else { return MockData.gameInAppEvents }
        let templates: [(badge: String, title: String, time: String, symbol: String)] = [
            (L10n.text(vi: "ĐANG DIỄN RA", en: "HAPPENING NOW"), L10n.text(vi: "Sự Kiện Mùa Giải Mới", en: "New Season Event"), L10n.text(vi: "Kết thúc Thứ Sáu", en: "Ends Friday"), "flame.fill"),
            (L10n.text(vi: "GIẢI ĐẤU", en: "TOURNAMENT"), L10n.text(vi: "Thử Thách Đấu Trường", en: "Arena Challenge"), L10n.text(vi: "Còn 4 ngày", en: "4 days left"), "trophy.fill"),
            (L10n.text(vi: "CẬP NHẬT LỚN", en: "MAJOR UPDATE"), L10n.text(vi: "Bản Đồ & Trang Phục Mới", en: "New Map & Outfits"), L10n.text(vi: "Kết thúc Chủ Nhật", en: "Ends Sunday"), "sparkles"),
            (L10n.text(vi: "SỰ KIỆN ĐẶC BIỆT", en: "SPECIAL EVENT"), L10n.text(vi: "Quà Tặng Giới Hạn", en: "Limited-Time Rewards"), L10n.text(vi: "Đang diễn ra", en: "Live now"), "gift.fill")
        ]
        let taken = Set((featuredGames.map(\.app) + todayEditorials.compactMap(\.primaryApp)).compactMap(\.trackId))
        let fresh = topFreeGames.filter { !taken.contains($0.trackId ?? -1) }
        return makeEvents(templates: templates, pool: fresh.count >= 4 ? fresh : topFreeGames)
    }

    /// Short natural event blurb by category (never the release notes).
    private static func eventDescription(for app: AppItem) -> String {
        let category = app.category.isEmpty ? L10n.text(vi: "ứng dụng", en: "app") : app.category.lowercased()
        if app.sectionType == .game {
            return L10n.text(vi: "Tham gia thử thách giới hạn trong \(app.name) và nhận phần thưởng độc quyền.", en: "Join a limited-time challenge in \(app.name) and earn exclusive rewards.")
        }
        return L10n.text(vi: "Khám phá tính năng mới của \(app.name), ứng dụng \(category) được nhiều người dùng yêu thích.", en: "Explore what's new in \(app.name), a popular \(category) app.")
    }

    private func makeEvents(templates: [(badge: String, title: String, time: String, symbol: String)], pool: [AppItem]) -> [InAppEventItem] {
        templates.enumerated().map { index, template in
            let app = pool[index % pool.count]
            return InAppEventItem(
                badge: template.badge,
                title: "\(app.name): \(template.title)",
                subtitle: Self.eventDescription(for: app),
                timeLabel: template.time,
                theme: app.iconStyle,
                symbol: template.symbol,
                app: app
            )
        }
    }
}
