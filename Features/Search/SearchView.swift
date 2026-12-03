import SwiftUI

/// Full iOS 18 App Store Search tab featuring Discover trending queries, Suggested apps,
/// 2-column Browse Categories, infinitely scrollable dynamic discovery sections via
/// `StoreSectionRenderer`, and debounced Live Search with "Load More Results" pagination.
struct SearchView: View {
    var onAccountTap: (() -> Void)? = nil
    var onSelectApp: ((AppItem) -> Void)? = nil
    var onSelectSeeAll: ((SeeAllAppsRoute) -> Void)? = nil

    @Environment(AppStoreDataStore.self) private var dataStore: AppStoreDataStore?

    @State private var searchText: String
    @State private var liveSearchResults: [AppItem] = []
    @State private var completedQuery: String = ""
    @State private var isSearching = false
    @State private var currentSearchLimit = 20
    @State private var isLoadingMoreResults = false
    @FocusState private var isSearchFocused: Bool

    init(
        initialSearchText: String = "",
        onAccountTap: (() -> Void)? = nil,
        onSelectApp: ((AppItem) -> Void)? = nil,
        onSelectSeeAll: ((SeeAllAppsRoute) -> Void)? = nil
    ) {
        self._searchText = State(initialValue: initialSearchText)
        self.onAccountTap = onAccountTap
        self.onSelectApp = onSelectApp
        self.onSelectSeeAll = onSelectSeeAll
    }

    private struct BrowseCategoryTile: Identifiable {
        let id = UUID()
        let title: String
        let artwork: ExploreCategoryArtwork
        let colors: [Color]
        let genreId: Int?
        let chartScope: TopChartsScope?
        let initialChartType: ChartFeedType
        let fallbackApps: [AppItem]

        var appleGenre: AppleGenre? {
            genreId.flatMap(AppleGenreCatalog.genre(for:))
        }
    }

    private var browseCategoryTiles: [BrowseCategoryTile] {
        let freeApps = dataStore?.topFreeApps ?? MockData.topFreeApps
        let freeGames = dataStore?.topFreeGames ?? MockData.topGames
        let paidApps = dataStore?.topPaidApps ?? MockData.topPaidApps
        let paidGames = dataStore?.topPaidGames ?? MockData.arcadeGames

        return [
            BrowseCategoryTile(
                title: L10n.text(vi: "Top Ứng Dụng Được Tải", en: "Top Free Apps"),
                artwork: .topFreeApps,
                colors: [Color(red: 0.62, green: 0.78, blue: 0.99), Color(red: 0.43, green: 0.65, blue: 0.97)],
                genreId: nil,
                chartScope: .globalApps,
                initialChartType: .topFree,
                fallbackApps: freeApps
            ),
            BrowseCategoryTile(
                title: L10n.text(vi: "Top Trò Chơi Được Tải Về", en: "Top Free Games"),
                artwork: .topFreeGames,
                colors: [Color(red: 1.0, green: 0.74, blue: 0.46), Color(red: 0.98, green: 0.56, blue: 0.26)],
                genreId: nil,
                chartScope: .globalGames,
                initialChartType: .topFree,
                fallbackApps: freeGames
            ),
            BrowseCategoryTile(
                title: L10n.text(vi: "Ứng Dụng Bán Chạy Nhất", en: "Top Paid Apps"),
                artwork: .topPaidApps,
                colors: [Color(red: 0.53, green: 0.88, blue: 0.54), Color(red: 0.30, green: 0.78, blue: 0.34)],
                genreId: nil,
                chartScope: .globalApps,
                initialChartType: .topPaid,
                fallbackApps: paidApps
            ),
            BrowseCategoryTile(
                title: L10n.text(vi: "Trò Chơi Bán Chạy Nhất", en: "Top Paid Games"),
                artwork: .topPaidGames,
                colors: [Color(red: 0.73, green: 0.60, blue: 1.0), Color(red: 0.57, green: 0.42, blue: 0.98)],
                genreId: nil,
                chartScope: .globalGames,
                initialChartType: .topPaid,
                fallbackApps: paidGames
            ),
            BrowseCategoryTile(
                title: "Tài Chính",
                artwork: .finance,
                colors: [Color(red: 0.52, green: 0.88, blue: 0.53), Color(red: 0.28, green: 0.78, blue: 0.34)],
                genreId: 6015,
                chartScope: nil,
                initialChartType: .topFree,
                fallbackApps: freeApps
            ),
            BrowseCategoryTile(
                title: "Năng Suất",
                artwork: .productivity,
                colors: [Color(red: 0.64, green: 0.80, blue: 1.0), Color(red: 0.44, green: 0.66, blue: 0.98)],
                genreId: 6007,
                chartScope: nil,
                initialChartType: .topFree,
                fallbackApps: freeApps
            ),
            BrowseCategoryTile(
                title: "Ảnh & Video",
                artwork: .photoVideo,
                colors: [Color(red: 0.99, green: 0.84, blue: 0.45), Color(red: 0.93, green: 0.69, blue: 0.24)],
                genreId: 6008,
                chartScope: nil,
                initialChartType: .topFree,
                fallbackApps: freeApps
            ),
            BrowseCategoryTile(
                title: "Mạng Xã Hội",
                artwork: .socialNetworking,
                colors: [Color(red: 0.74, green: 0.61, blue: 1.0), Color(red: 0.58, green: 0.43, blue: 0.98)],
                genreId: 6005,
                chartScope: nil,
                initialChartType: .topFree,
                fallbackApps: freeApps
            ),
            BrowseCategoryTile(
                title: "Tiện Ích",
                artwork: .utilities,
                colors: [Color(red: 1.0, green: 0.72, blue: 0.42), Color(red: 0.98, green: 0.54, blue: 0.22)],
                genreId: 6002,
                chartScope: nil,
                initialChartType: .topFree,
                fallbackApps: freeApps
            ),
            BrowseCategoryTile(
                title: "Lối Sống",
                artwork: .lifestyle,
                colors: [Color(red: 1.0, green: 0.58, blue: 0.50), Color(red: 0.99, green: 0.44, blue: 0.38)],
                genreId: 6012,
                chartScope: nil,
                initialChartType: .topFree,
                fallbackApps: freeApps
            ),
            BrowseCategoryTile(
                title: "Trò Chơi Hành Động",
                artwork: .actionGames,
                colors: [Color(red: 1.0, green: 0.71, blue: 0.42), Color(red: 0.98, green: 0.54, blue: 0.22)],
                genreId: 7001,
                chartScope: nil,
                initialChartType: .topFree,
                fallbackApps: freeGames
            ),
            BrowseCategoryTile(
                title: "Trò Chơi Đố Vui",
                artwork: .triviaGames,
                colors: [Color(red: 0.99, green: 0.84, blue: 0.44), Color(red: 0.92, green: 0.69, blue: 0.22)],
                genreId: 7018,
                chartScope: nil,
                initialChartType: .topFree,
                fallbackApps: freeGames
            ),
            BrowseCategoryTile(
                title: "Đồ Ăn & Đồ Uống",
                artwork: .foodDrink,
                colors: [Color(red: 0.52, green: 0.91, blue: 0.74), Color(red: 0.30, green: 0.80, blue: 0.60)],
                genreId: 6023,
                chartScope: nil,
                initialChartType: .topFree,
                fallbackApps: freeApps
            ),
            BrowseCategoryTile(
                title: "Tin Tức",
                artwork: .news,
                colors: [Color(red: 1.0, green: 0.72, blue: 0.43), Color(red: 0.98, green: 0.55, blue: 0.22)],
                genreId: 6009,
                chartScope: nil,
                initialChartType: .topFree,
                fallbackApps: freeApps
            ),
            BrowseCategoryTile(
                title: "Trò Chơi Giải Đố",
                artwork: .puzzleGames,
                colors: [Color(red: 0.48, green: 0.86, blue: 0.99), Color(red: 0.26, green: 0.74, blue: 0.95)],
                genreId: 7012,
                chartScope: nil,
                initialChartType: .topFree,
                fallbackApps: freeGames
            ),
            BrowseCategoryTile(
                title: "Trò Chơi Nhập Vai",
                artwork: .rpgGames,
                colors: [Color(red: 0.98, green: 0.84, blue: 0.44), Color(red: 0.91, green: 0.69, blue: 0.22)],
                genreId: 7014,
                chartScope: nil,
                initialChartType: .topFree,
                fallbackApps: freeGames
            ),
            BrowseCategoryTile(
                title: "Giáo Dục",
                artwork: .education,
                colors: [Color(red: 1.0, green: 0.71, blue: 0.42), Color(red: 0.98, green: 0.54, blue: 0.22)],
                genreId: 6017,
                chartScope: nil,
                initialChartType: .topFree,
                fallbackApps: freeApps
            ),
            BrowseCategoryTile(
                title: "Tìm Chữ",
                artwork: .wordGames,
                colors: [Color(red: 1.0, green: 0.58, blue: 0.50), Color(red: 0.99, green: 0.44, blue: 0.38)],
                genreId: 7019,
                chartScope: nil,
                initialChartType: .topFree,
                fallbackApps: freeGames
            ),
            BrowseCategoryTile(
                title: "Trò Chơi Phổ Thông",
                artwork: .casualGames,
                colors: [Color(red: 0.48, green: 0.86, blue: 0.99), Color(red: 0.26, green: 0.74, blue: 0.95)],
                genreId: 7003,
                chartScope: nil,
                initialChartType: .topFree,
                fallbackApps: freeGames
            ),
            BrowseCategoryTile(
                title: "Kinh Doanh",
                artwork: .business,
                colors: [Color(red: 0.62, green: 0.78, blue: 0.99), Color(red: 0.43, green: 0.65, blue: 0.97)],
                genreId: 6000,
                chartScope: nil,
                initialChartType: .topFree,
                fallbackApps: freeApps
            )
        ]
    }

    private var trimmedQuery: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var filteredApps: [AppItem] {
        guard !trimmedQuery.isEmpty else { return [] }

        let directMatches = MockData.allApps.filter { app in
            app.name.localizedCaseInsensitiveContains(trimmedQuery) ||
            app.subtitle.localizedCaseInsensitiveContains(trimmedQuery) ||
            app.category.localizedCaseInsensitiveContains(trimmedQuery) ||
            app.developer.localizedCaseInsensitiveContains(trimmedQuery)
        }

        if !directMatches.isEmpty {
            return directMatches
        }

        let tokens = trimmedQuery
            .split(whereSeparator: { $0.isWhitespace })
            .map(String.init)
            .filter { $0.count >= 3 }

        guard tokens.count > 1 else { return [] }

        return MockData.allApps.filter { app in
            let searchableCorpus = [
                app.name,
                app.subtitle,
                app.category,
                app.developer,
                app.sectionType.displayName,
                app.description
            ].joined(separator: " ")

            return tokens.contains { token in
                searchableCorpus.localizedCaseInsensitiveContains(token)
            }
        }
    }

    private var suggestedApps: [AppItem] {
        let apps = dataStore?.topFreeApps ?? MockData.topFreeApps
        let games = dataStore?.topFreeGames ?? MockData.topGames
        var combined: [AppItem] = []
        let maxPairs = max(apps.count, games.count)
        for index in 0..<min(maxPairs, 6) {
            if index < apps.count { combined.append(apps[index]) }
            if index < games.count { combined.append(games[index]) }
        }
        return Array(combined.prefix(12))
    }

    private var displayedSearchResults: [AppItem] {
        guard !trimmedQuery.isEmpty else { return [] }
        if completedQuery == trimmedQuery {
            return liveSearchResults
        }
        return filteredApps
    }

    private var canLoadMoreSearchResults: Bool {
        dataStore != nil &&
        completedQuery == trimmedQuery &&
        displayedSearchResults.count >= currentSearchLimit &&
        currentSearchLimit < 60
    }

    private var isSearchActive: Bool {
        isSearchFocused || !trimmedQuery.isEmpty
    }

    var body: some View {
        VStack(spacing: 0) {
            // Inline Search Header matching Today / Games / Apps 1:1 ("Tìm kiếm" + Avatar on exact same row)
            VStack(spacing: 10) {
                if !isSearchActive {
                    HStack(alignment: .center) {
                        Text(L10n.text(vi: "Tìm kiếm", en: "Search"))
                            .font(.system(size: 34, weight: .bold))
                            .foregroundStyle(AppStoreColors.primaryText)

                        Spacer()

                        ProfileAvatarButton(onTap: onAccountTap)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }

                // Native iOS App Store Search Field
                HStack(spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(AppStoreColors.secondaryText)

                        TextField(
                            L10n.text(vi: "Trò chơi, ứng dụng, câu chuyện, v.v.", en: "Games, Apps, Stories, and More"),
                            text: $searchText
                        )
                        .font(.system(size: 16))
                        .foregroundStyle(AppStoreColors.primaryText)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.search)
                        .focused($isSearchFocused)

                        if !searchText.isEmpty {
                            Button {
                                searchText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 16))
                                    .foregroundStyle(AppStoreColors.secondaryText)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 10)
                    .frame(height: 36)
                    .background(
                        Color(uiColor: .tertiarySystemFill),
                        in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                    )

                    if isSearchActive {
                        Button(L10n.text(vi: "Hủy", en: "Cancel")) {
                            withAnimation(.easeOut(duration: 0.2)) {
                                searchText = ""
                                isSearchFocused = false
                            }
                        }
                        .font(.system(size: 17))
                        .foregroundStyle(AppStoreColors.accent)
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, isSearchActive ? 8 : 0)
                .padding(.bottom, 10)
            }
            .animation(.easeOut(duration: 0.2), value: isSearchActive)

            Group {
                if trimmedQuery.isEmpty {
                    ScrollView {
                        discoverContent
                            .padding(.top, AppStoreSpacing.xs)
                            .padding(.bottom, AppStoreSpacing.xxl)
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .appStoreSoftScrollEdge()
                } else if isSearching && completedQuery != trimmedQuery {
                    ProgressView(L10n.text(vi: "Đang tìm kiếm...", en: "Searching..."))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if displayedSearchResults.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        searchResultsContent
                            .padding(.vertical, AppStoreSpacing.md)
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .appStoreSoftScrollEdge()
                }
            }
        }
        .background(AppStoreColors.background)
        .toolbarVisibility(.hidden, for: .navigationBar)
        .onChange(of: trimmedQuery) { _, newValue in
            currentSearchLimit = 20
            if newValue.isEmpty {
                liveSearchResults = []
                completedQuery = ""
                isSearching = false
                isLoadingMoreResults = false
            }
        }
        .task(id: trimmedQuery) {
            let query = trimmedQuery
            guard !query.isEmpty else {
                liveSearchResults = []
                completedQuery = ""
                isSearching = false
                return
            }

            isSearching = true
            do {
                try await Task.sleep(nanoseconds: 400_000_000) // 400ms debounce
            } catch {
                return
            }
            guard !Task.isCancelled else { return }

            if let dataStore {
                let results = await dataStore.searchApps(query: query, limit: currentSearchLimit)
                guard !Task.isCancelled, trimmedQuery == query else { return }
                liveSearchResults = results
                completedQuery = query
                prefetchSearchArtwork(for: results)
            } else {
                liveSearchResults = filteredApps
                completedQuery = query
            }
            isSearching = false
        }
    }

    // MARK: - Discover State (Suggested 3-Row Shelf + Explore 2-Column Category Grid)

    private var discoverContent: some View {
        LazyVStack(alignment: .leading, spacing: AppStoreSpacing.xl) {
            // 1. Suggested > (Horizontal 3-row snapping carousel matching native App Store Search)
            VStack(alignment: .leading, spacing: AppStoreSpacing.xs) {
                Button {
                    onSelectSeeAll?(
                        SeeAllAppsRoute(
                            title: "Được Đề Xuất",
                            apps: suggestedApps,
                            showRank: false
                        )
                    )
                } label: {
                    HStack(spacing: 5) {
                        Text(L10n.text(vi: "Được Đề Xuất", en: "Suggested"))
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(AppStoreColors.primaryText)

                        Image(systemName: "chevron.right")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(AppStoreColors.secondaryText)

                        Spacer()
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .appStoreHorizontalPadding()

                AppShelfColumnCarousel(
                    apps: suggestedApps,
                    showRank: false,
                    rowsPerColumn: 3,
                    onSelectApp: onSelectApp
                )
            }

            // 2. Explore > (2-column vibrant category cards opening live CategoryDetailView / Top 100 Charts)
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                NavigationLink(
                    value: AllCategoriesRoute(
                        title: L10n.text(vi: "Tất cả danh mục", en: "All Categories"),
                        genres: AppleGenreCatalog.allGenres
                    )
                ) {
                    HStack(spacing: 5) {
                        Text(L10n.text(vi: "Khám Phá", en: "Explore"))
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(AppStoreColors.primaryText)

                        Image(systemName: "chevron.right")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(AppStoreColors.secondaryText)

                        Spacer()
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .appStoreHorizontalPadding()

                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 10),
                        GridItem(.flexible(), spacing: 10)
                    ],
                    spacing: 10
                ) {
                    ForEach(browseCategoryTiles) { tile in
                        if let genre = tile.appleGenre {
                            NavigationLink(value: genre) {
                                browseCategoryCard(tile)
                            }
                            .buttonStyle(.plain)
                        } else {
                            NavigationLink(
                                value: SeeAllAppsRoute(
                                    title: tile.title,
                                    apps: tile.fallbackApps,
                                    showRank: true,
                                    chartScope: tile.chartScope,
                                    initialChartType: tile.initialChartType
                                )
                            ) {
                                browseCategoryCard(tile)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .appStoreHorizontalPadding()
            }
        }
    }

    private func browseCategoryCard(_ tile: BrowseCategoryTile) -> some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(
                colors: tile.colors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Subtle glossy highlight on upper edge
            LinearGradient(
                colors: [.white.opacity(0.16), .clear, .black.opacity(0.14)],
                startPoint: .top,
                endPoint: .bottom
            )

            // 3D-styled colorful illustration anchored in top-right matching App Store Explore cards
            ExploreCategoryArtworkView(artwork: tile.artwork)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(.top, 8)
                .padding(.trailing, 8)

            // Bold white category title anchored at bottom-leading
            Text(tile.appleGenre?.localizedName ?? tile.title)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .shadow(color: .black.opacity(0.18), radius: 2, x: 0, y: 1)
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
                .padding(.trailing, 24)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 112)
        .hairlineSquircle(14)
    }

    // MARK: - Search Results State + Load More Results

    private var searchResultsContent: some View {
        LazyVStack(alignment: .leading, spacing: AppStoreSpacing.lg) {
            ForEach(Array(displayedSearchResults.enumerated()), id: \.element.id) { index, app in
                VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                    SearchResultItemView(app: app)

                    if index < displayedSearchResults.count - 1 {
                        Divider()
                            .padding(.top, AppStoreSpacing.xs)
                    }
                }
            }

            if canLoadMoreSearchResults {
                Button {
                    Task {
                        await loadMoreSearchResults()
                    }
                } label: {
                    HStack(spacing: AppStoreSpacing.xs) {
                        if isLoadingMoreResults {
                            ProgressView()
                                .controlSize(.small)
                        }
                        Text(isLoadingMoreResults ? "Đang tải thêm..." : "Tải thêm kết quả")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(AppStoreColors.accent)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(AppStoreColors.pillBackground)
                    .squircle(12)
                }
                .buttonStyle(.plain)
                .disabled(isLoadingMoreResults)
                .padding(.top, AppStoreSpacing.xs)
            }
        }
        .appStoreHorizontalPadding()
    }

    private func loadMoreSearchResults() async {
        guard !isLoadingMoreResults, let dataStore else { return }
        let query = trimmedQuery
        guard !query.isEmpty else { return }

        isLoadingMoreResults = true
        let nextLimit = min(currentSearchLimit + 20, 60)
        let results = await dataStore.searchApps(query: query, limit: nextLimit)
        if trimmedQuery == query {
            currentSearchLimit = nextLimit
            liveSearchResults = results
            completedQuery = query
            prefetchSearchArtwork(for: results)
        }
        isLoadingMoreResults = false
    }

    /// Prefetches icons + first 3 mini screenshots of the top 5 search results for instant rendering.
    private func prefetchSearchArtwork(for results: [AppItem]) {
        let topFive = Array(results.prefix(5))
        let iconURLs = topFive.compactMap(\.iconURL)
        ImageCache.shared.prefetch(urls: iconURLs, targetSize: CGSize(width: 62, height: 62))

        let miniShotURLs = topFive.flatMap { Array($0.screenshotURLs.prefix(3)) }
        ImageCache.shared.prefetch(urls: miniShotURLs, targetSize: CGSize(width: 120, height: 176))
    }
}

// MARK: - Search Result Card with 3 Real Screenshots

private struct SearchResultItemView: View {
    let app: AppItem

    var body: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            AppRowView(
                app: app,
                rank: nil,
                iconSize: .medium,
                showDivider: false,
                showIAPCaption: true
            )

            NavigationLink(value: app) {
                VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                    HStack(spacing: AppStoreSpacing.md) {
                        HStack(spacing: 3) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 11))
                            Text("\(app.formattedRating) (\(app.ratingCountText))")
                                .font(.system(size: 12, weight: .medium))
                        }

                        Label(app.developer, systemImage: "person.crop.square")
                            .font(.system(size: 12))
                            .lineLimit(1)

                        Spacer(minLength: 0)

                        Text(app.ageRating)
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(AppStoreColors.secondaryText)

                    let localImages: [UIImage] = app.localScreenshotNames.compactMap { name in
                        guard !name.isEmpty else { return nil }
                        return UIImage(named: name)
                    }

                    HStack(spacing: AppStoreSpacing.xs) {
                        if !localImages.isEmpty {
                            ForEach(Array(localImages.prefix(3).enumerated()), id: \.offset) { _, uiImage in
                                Color.clear
                                    .overlay {
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFill()
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 176)
                                    .clipped()
                                    .hairlineSquircle(10, borderColor: Color.primary.opacity(0.1), lineWidth: 0.5)
                            }
                        } else if !app.screenshotURLs.isEmpty {
                            ForEach(Array(app.screenshotURLs.prefix(3).enumerated()), id: \.offset) { _, url in
                                CachedAsyncImage(
                                    url: url,
                                    contentMode: .fill,
                                    targetSize: CGSize(width: 120, height: 184)
                                ) {
                                    Color(uiColor: .tertiarySystemFill)
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 176)
                                .clipped()
                                .hairlineSquircle(10, borderColor: Color.primary.opacity(0.1), lineWidth: 0.5)
                            }
                        } else {
                            ForEach(Array(app.screenshots.prefix(3))) { screenshot in
                                MiniScreenshotPreviewCard(screenshot: screenshot)
                            }
                        }
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
}

private struct MiniScreenshotPreviewCard: View {
    let screenshot: ScreenshotMock

    var body: some View {
        Group {
            if let imageURL = screenshot.imageURL {
                CachedAsyncImage(url: imageURL, contentMode: .fill) {
                    fallbackTile
                }
            } else {
                fallbackTile
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 176)
        .clipped()
        .hairlineSquircle(10, borderColor: Color.primary.opacity(0.1), lineWidth: 0.5)
    }

    private var fallbackTile: some View {
        ZStack {
            screenshot.theme.gradient

            VStack(spacing: AppStoreSpacing.xs) {
                Image(systemName: screenshot.sfSymbol)
                    .font(.system(size: 28, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(screenshot.theme.foregroundColor)

                Text(screenshot.title)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(screenshot.theme.foregroundColor)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.horizontal, AppStoreSpacing.xs)
            }
        }
    }
}

// MARK: - Previews

#Preview("Discover · Light") {
    NavigationStack {
        SearchView()
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
            .navigationDestination(for: SeeAllAppsRoute.self) { route in
                SeeAllAppsView(route: route)
            }
    }
    .environment(AppDownloadStore())
    .environment(AppStoreDataStore())
    .preferredColorScheme(.light)
}

#Preview("Discover · Dark") {
    NavigationStack {
        SearchView()
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
            .navigationDestination(for: SeeAllAppsRoute.self) { route in
                SeeAllAppsView(route: route)
            }
    }
    .environment(AppDownloadStore())
    .environment(AppStoreDataStore())
    .preferredColorScheme(.dark)
}

#Preview("Results · Mini Screenshots") {
    NavigationStack {
        SearchView(initialSearchText: "Photo")
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
    }
    .environment(AppDownloadStore())
    .environment(AppStoreDataStore())
    .preferredColorScheme(.light)
}
