import SwiftUI

/// Full iOS 18 App Store Search tab featuring Discover trending queries, Suggested apps,
/// 2-column Explore tiles and debounced (350ms) Live Search (Custom Apps first).
struct SearchView: View {
    var onAccountTap: (() -> Void)? = nil
    var onSelectApp: ((AppItem) -> Void)? = nil
    var onSelectSeeAll: ((SeeAllAppsRoute) -> Void)? = nil

    @Environment(StoreManager.self) private var storeManager: StoreManager?

    @State private var searchText: String
    @State private var liveSearchResults: [AppItem] = []
    @State private var completedQuery: String = ""
    @State private var isSearching = false
    @FocusState private var isSearchFocused: Bool
    @State private var scrollOffset: CGFloat = 0

    /// 0 = large title, 1 = collapsed inline title (like the system large-title nav bar).
    private var collapse: CGFloat { isSearchActive ? 0 : min(1, max(0, scrollOffset / 44)) }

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
        var id: String { genreId.map { "genre-\($0)" } ?? "chart-\(title)" }
        let title: String
        let artwork: ExploreCategoryArtwork
        let colors: [Color]
        var genreId: Int? = nil
        var apps: [AppItem] = []
    }

    /// 4 top-chart tiles first, then one tile per category (loads that genre's Top Free chart).
    private var browseCategoryTiles: [BrowseCategoryTile] {
        let top: [BrowseCategoryTile] = [
            BrowseCategoryTile(
                title: L10n.text(vi: "Top Ứng Dụng Được Tải Về", en: "Top Free Apps"),
                artwork: .topFreeApps,
                colors: [Color(red: 0.62, green: 0.78, blue: 0.99), Color(red: 0.43, green: 0.65, blue: 0.97)],
                apps: storeManager?.topFreeApps ?? MockData.topFreeApps
            ),
            BrowseCategoryTile(
                title: L10n.text(vi: "Top Trò Chơi Được Tải Về", en: "Top Free Games"),
                artwork: .topFreeGames,
                colors: [Color(red: 1.0, green: 0.74, blue: 0.46), Color(red: 0.98, green: 0.56, blue: 0.26)],
                apps: storeManager?.topFreeGames ?? MockData.topGames
            ),
            BrowseCategoryTile(
                title: L10n.text(vi: "Ứng Dụng Bán Chạy Nhất", en: "Top Paid Apps"),
                artwork: .topPaidApps,
                colors: [Color(red: 0.53, green: 0.88, blue: 0.54), Color(red: 0.30, green: 0.78, blue: 0.34)],
                apps: storeManager?.topPaidApps ?? MockData.topPaidApps
            ),
            BrowseCategoryTile(
                title: L10n.text(vi: "Trò Chơi Bán Chạy Nhất", en: "Top Paid Games"),
                artwork: .topPaidGames,
                colors: [Color(red: 0.73, green: 0.60, blue: 1.0), Color(red: 0.57, green: 0.42, blue: 0.98)],
                apps: storeManager?.topPaidGames ?? MockData.topPaidGames
            )
        ]
        return top + Self.genreTiles
    }

    private static let genreTiles: [BrowseCategoryTile] = [
            BrowseCategoryTile(title: "Tài Chính", artwork: .finance, colors: [Color(red: 0.52, green: 0.88, blue: 0.53), Color(red: 0.28, green: 0.78, blue: 0.34)], genreId: 6015, apps: []),
            BrowseCategoryTile(title: "Hiệu Suất", artwork: .productivity, colors: [Color(red: 0.64, green: 0.80, blue: 1.0), Color(red: 0.44, green: 0.66, blue: 0.98)], genreId: 6007, apps: []),
            BrowseCategoryTile(title: "Ảnh & Video", artwork: .photoVideo, colors: [Color(red: 0.99, green: 0.84, blue: 0.45), Color(red: 0.93, green: 0.69, blue: 0.24)], genreId: 6008, apps: []),
            BrowseCategoryTile(title: "Mạng Xã Hội", artwork: .socialNetworking, colors: [Color(red: 0.74, green: 0.61, blue: 1.0), Color(red: 0.58, green: 0.43, blue: 0.98)], genreId: 6005, apps: []),
            BrowseCategoryTile(title: "Tiện Ích", artwork: .utilities, colors: [Color(red: 1.0, green: 0.72, blue: 0.42), Color(red: 0.98, green: 0.54, blue: 0.22)], genreId: 6002, apps: []),
            BrowseCategoryTile(title: "Lối Sống", artwork: .lifestyle, colors: [Color(red: 1.0, green: 0.58, blue: 0.50), Color(red: 0.99, green: 0.44, blue: 0.38)], genreId: 6012, apps: []),
            BrowseCategoryTile(title: "Trò Chơi Hành Động", artwork: .actionGames, colors: [Color(red: 1.0, green: 0.71, blue: 0.42), Color(red: 0.98, green: 0.54, blue: 0.22)], genreId: 7001, apps: []),
            BrowseCategoryTile(title: "Trò Chơi Đố Vui", artwork: .triviaGames, colors: [Color(red: 0.99, green: 0.84, blue: 0.44), Color(red: 0.92, green: 0.69, blue: 0.22)], genreId: 7018, apps: []),
            BrowseCategoryTile(title: "Ẩm Thực", artwork: .foodDrink, colors: [Color(red: 0.52, green: 0.91, blue: 0.74), Color(red: 0.30, green: 0.80, blue: 0.60)], genreId: 6023, apps: []),
            BrowseCategoryTile(title: "Tin Tức", artwork: .news, colors: [Color(red: 1.0, green: 0.72, blue: 0.43), Color(red: 0.98, green: 0.55, blue: 0.22)], genreId: 6009, apps: []),
            BrowseCategoryTile(title: "Trò Chơi Giải Đố", artwork: .puzzleGames, colors: [Color(red: 0.48, green: 0.86, blue: 0.99), Color(red: 0.26, green: 0.74, blue: 0.95)], genreId: 7012, apps: []),
            BrowseCategoryTile(title: "Trò Chơi Nhập Vai", artwork: .rpgGames, colors: [Color(red: 0.98, green: 0.84, blue: 0.44), Color(red: 0.91, green: 0.69, blue: 0.22)], genreId: 7014, apps: []),
            BrowseCategoryTile(title: "Giáo Dục", artwork: .education, colors: [Color(red: 1.0, green: 0.71, blue: 0.42), Color(red: 0.98, green: 0.54, blue: 0.22)], genreId: 6017, apps: []),
            BrowseCategoryTile(title: "Tìm Chữ", artwork: .wordGames, colors: [Color(red: 1.0, green: 0.58, blue: 0.50), Color(red: 0.99, green: 0.44, blue: 0.38)], genreId: 7019, apps: []),
            BrowseCategoryTile(title: "Trò Chơi Phổ Thông", artwork: .casualGames, colors: [Color(red: 0.48, green: 0.86, blue: 0.99), Color(red: 0.26, green: 0.74, blue: 0.95)], genreId: 7003, apps: []),
            BrowseCategoryTile(title: "Kinh Doanh", artwork: .business, colors: [Color(red: 0.62, green: 0.78, blue: 0.99), Color(red: 0.43, green: 0.65, blue: 0.97)], genreId: 6000, apps: [])
    ]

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
        let apps = storeManager?.topFreeApps ?? MockData.topFreeApps
        let games = storeManager?.topFreeGames ?? MockData.topGames
        var combined: [AppItem] = []
        let maxPairs = max(apps.count, games.count)
        for index in 0..<min(maxPairs, 6) {
            if index < apps.count { combined.append(apps[index]) }
            if index < games.count { combined.append(games[index]) }
        }
        return Array(combined.prefix(12))
    }

    /// Custom Apps matching the query show instantly (0 ms); the merged iTunes list replaces them when it arrives.
    private var displayedSearchResults: [AppItem] {
        guard !trimmedQuery.isEmpty else { return [] }
        if completedQuery == trimmedQuery { return liveSearchResults }
        return storeManager?.customSearchMatches(trimmedQuery) ?? filteredApps
    }

    private var isSearchActive: Bool {
        isSearchFocused || !searchText.isEmpty
    }

    private var searchHeader: some View {
            // Large title + avatar collapse into a small centred title while scrolling; the search field stays pinned.
            VStack(spacing: 10) {
                ZStack {
                    HStack(alignment: .center) {
                        Text(L10n.text(vi: "Tìm kiếm", en: "Search"))
                            .font(.system(size: 34, weight: .bold))
                            .foregroundStyle(AppStoreColors.primaryText)

                        Spacer()

                        ProfileAvatarButton(onTap: onAccountTap)
                    }
                    .padding(.horizontal, TodayPixelSpec.horizontalPadding)
                    .padding(.top, TodayPixelSpec.headerTopPadding)
                    .opacity(1 - collapse)
                    .allowsHitTesting(collapse < 0.5)
                    .frame(height: 54 * (1 - collapse))
                    .clipped()

                    Text(L10n.text(vi: "Tìm kiếm", en: "Search"))
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(AppStoreColors.primaryText)
                        .opacity(collapse)
                        .frame(height: 30 * collapse)
                        .clipped()
                }
                .frame(height: isSearchActive ? 0 : nil)
                .opacity(isSearchActive ? 0 : 1)
                .clipped()
                .allowsHitTesting(!isSearchActive)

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

                        if searchText.isEmpty {
                            Image(systemName: "mic.fill")
                                .font(.system(size: 16))
                                .foregroundStyle(.secondary)
                        } else {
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
                            searchText = ""
                            isSearchFocused = false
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
            .background {
                Rectangle().fill(.ultraThinMaterial)
                    .opacity(collapse)
                    .ignoresSafeArea(edges: .top)
            }
    }

    var body: some View {
        Group {
            // Một ScrollView duy nhất cho mọi trạng thái: đổi nội dung bên trong, không thay cả khung cuộn,
            // nếu không ô tìm kiếm mất focus (bàn phím tắt) ngay sau ký tự đầu tiên.
            ScrollView {
                if trimmedQuery.isEmpty {
                    discoverContent
                        .padding(.top, AppStoreSpacing.xs)
                        .padding(.bottom, AppStoreSpacing.xxl)
                } else if displayedSearchResults.isEmpty && isSearching {
                    ProgressView(L10n.text(vi: "Đang tìm kiếm...", en: "Searching..."))
                        .frame(maxWidth: .infinity, minHeight: 360)
                } else if displayedSearchResults.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                        .frame(maxWidth: .infinity, minHeight: 360)
                } else {
                    searchResultsContent
                        .padding(.vertical, AppStoreSpacing.md)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .appStoreSoftScrollEdge()
            .onScrollGeometryChange(for: CGFloat.self) { $0.contentOffset.y + $0.contentInsets.top } action: { _, new in scrollOffset = new }
        }
        .safeAreaInset(edge: .top, spacing: 0) { searchHeader }
        .background(AppStoreColors.background)
        .navigationTitle(L10n.text(vi: "Tìm kiếm", en: "Search"))
        .toolbarVisibility(.hidden, for: .navigationBar)
        .onChange(of: trimmedQuery) { _, newValue in
            if newValue.isEmpty {
                liveSearchResults = []
                completedQuery = ""
                isSearching = false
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
                try await Task.sleep(for: .milliseconds(250)) // debounce; .task(id:) cancels the stale search
            } catch {
                return
            }
            guard !Task.isCancelled else { return }

            if let storeManager {
                let results = await storeManager.searchApps(query: query)
                guard !Task.isCancelled, trimmedQuery == query else { return }
                liveSearchResults = results
                completedQuery = query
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
                NavigationLink(value: SeeAllAppsRoute(title: L10n.text(vi: "Được Đề Xuất", en: "Suggested"), apps: suggestedApps)) {
                    HStack(spacing: 5) {
                        Text(L10n.text(vi: "Được Đề Xuất", en: "Suggested"))
                            .font(.system(size: 22, weight: .bold))
                        Image(systemName: "chevron.right")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(AppStoreColors.secondaryText)
                            .padding(.top, 3)
                        Spacer()
                    }
                    .foregroundStyle(AppStoreColors.primaryText)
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
                NavigationLink(value: ExploreAllRoute()) {
                    HStack(spacing: 5) {
                        Text(L10n.text(vi: "Khám Phá", en: "Explore"))
                            .font(.system(size: 22, weight: .bold))
                        Image(systemName: "chevron.right")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(AppStoreColors.secondaryText)
                            .padding(.top, 3)
                        Spacer()
                    }
                    .foregroundStyle(AppStoreColors.primaryText)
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
                        Group {
                            if let genreId = tile.genreId {
                                NavigationLink(value: CategoryChartRoute(title: tile.title, genreId: genreId)) {
                                    browseCategoryCard(tile)
                                }
                            } else {
                                NavigationLink(value: SeeAllAppsRoute(title: tile.title, apps: tile.apps, showRank: true)) {
                                    browseCategoryCard(tile)
                                }
                            }
                        }
                        .buttonStyle(.plain)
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
                .scaleEffect(0.98, anchor: .topTrailing)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(.top, 8)
                .padding(.trailing, 8)

            // Bold white category title anchored at bottom-leading
            Text(tile.title)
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
                .padding(.vertical, 16)
            }

            if isSearching && completedQuery != trimmedQuery {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppStoreSpacing.sm)
            }
        }
        .appStoreHorizontalPadding()
    }
}

// MARK: - Search Result Card with 3 Real Screenshots

private struct SearchResultItemView: View {
    let app: AppItem

    /// "★★★★☆" filled by `rating` (rounded to the nearest whole star).
    private func starString(for rating: Double) -> String {
        let filled = max(0, min(5, Int(rating.rounded())))
        return String(repeating: "★", count: filled) + String(repeating: "☆", count: 5 - filled)
    }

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
                    HStack(spacing: 8) {
                        HStack(spacing: 3) {
                            Text(starString(for: app.rating))
                                .font(.system(size: 10))
                            Text(app.ratingCountText.isEmpty ? app.formattedRating : app.ratingCountText)
                                .font(.system(size: 11, weight: .medium))
                        }
                        .fixedSize()

                        Text("·")

                        Label(app.developer, systemImage: "person.crop.square")
                            .font(.system(size: 11))
                            .lineLimit(1)
                            .layoutPriority(-1)

                        Text("·")

                        Text(app.chartRank.map { "#\($0) \(app.category)" } ?? app.category)
                            .font(.system(size: 11))
                            .lineLimit(1)
                            .fixedSize()

                        Spacer(minLength: 0)

                        Text(app.ageRating)
                            .font(.system(size: 11, weight: .semibold))
                            .fixedSize()
                    }
                    .lineLimit(1)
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
    .environment(StoreManager())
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
    .environment(StoreManager())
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
    .environment(StoreManager())
    .preferredColorScheme(.light)
}
