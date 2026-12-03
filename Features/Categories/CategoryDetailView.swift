import SwiftUI

// MARK: - All Categories Route

/// Navigation route pushing the complete list of all 24 App genres, 16 Game genres, or all 40 genres.
struct AllCategoriesRoute: Hashable, Sendable {
    let title: String
    let genres: [AppleGenre]
}

// MARK: - CategoryDetailView

/// Native App Store category detail screen for any of the 40 official VN `AppleGenre`s.
/// Uses an **RSS-First + Lazy Section** strategy:
/// - Opening a category triggers **1 single RSS request** for Top Free (`limit = 100`) so content appears immediately.
/// - Only the Top 5 apps are enriched in 1 lightweight 5-ID lookup for Featured Banner screenshots.
/// - Top Paid & Top Grossing load lazily only when scrolled into view (`.onAppear`), and all
///   in-flight tasks cancel automatically when navigating back or switching categories.
struct CategoryDetailView: View {
    let genre: AppleGenre

    @Environment(AppStoreDataStore.self) private var dataStore: AppStoreDataStore?

    @State private var topFreeApps: [AppItem] = []
    @State private var bannerApps: [AppItem] = []
    @State private var topPaidApps: [AppItem] = []
    @State private var topGrossingApps: [AppItem] = []

    @State private var isLoadingPrimary = true
    @State private var hasRequestedPaid = false
    @State private var hasRequestedGrossing = false
    @State private var paidTask: Task<Void, Never>?
    @State private var grossingTask: Task<Void, Never>?

    @State private var selectedSeeAllRoute: SeeAllAppsRoute?

    private var featuredBanners: [FeaturedBannerItem] {
        let source = bannerApps.isEmpty ? Array(topFreeApps.prefix(5)) : bannerApps
        let eyebrows = [
            L10n.text(vi: "NỔI BẬT", en: "FEATURED"),
            L10n.text(vi: "ĐƯỢC YÊU THÍCH", en: "FAVORITES"),
            L10n.text(vi: "XU HƯỚNG", en: "TRENDING"),
            L10n.text(vi: "CẬP NHẬT MỚI", en: "NEW UPDATE"),
            L10n.text(vi: "TỪ CÁC BIÊN TẬP VIÊN", en: "EDITORS' CHOICE")
        ]
        let themes: [AppColorTheme] = [genre.theme, .ocean, .indigo, .violet, .teal]
        return source.prefix(5).enumerated().map { index, app in
            FeaturedBannerItem(
                eyebrow: eyebrows[index % eyebrows.count],
                title: app.name,
                subtitle: app.subtitle,
                theme: themes[index % themes.count],
                app: app
            )
        }
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 18) {
                if isLoadingPrimary && topFreeApps.isEmpty {
                    VStack(spacing: AppStoreSpacing.md) {
                        ProgressView(L10n.text(vi: "Đang tải \(genre.localizedName)...", en: "Loading \(genre.localizedName)..."))
                            .controlSize(.regular)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 80)
                } else {
                    // 1. Featured Banner Carousel (Top 5 apps of this category)
                    if !featuredBanners.isEmpty {
                        FeaturedBannerCarousel(banners: featuredBanners)
                    }

                    // 2. Top Miễn Phí (Loaded immediately via 1 RSS request)
                    if !topFreeApps.isEmpty {
                        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                            SectionHeaderView(
                                title: L10n.text(vi: "Top Miễn Phí", en: "Top Free"),
                                subtitle: genre.localizedName,
                                showTopDivider: true
                            ) {
                                selectedSeeAllRoute = SeeAllAppsRoute(
                                    title: genre.localizedName,
                                    apps: topFreeApps,
                                    showRank: true,
                                    chartScope: .genre(genre),
                                    initialChartType: .topFree
                                )
                            }

                            AppShelfColumnCarousel(
                                apps: Array(topFreeApps.prefix(12)),
                                showRank: true,
                                rowsPerColumn: 3
                            )
                        }
                    }

                    // 3. Lazy Top Trả Phí (Only fetched when scrolled into view)
                    Group {
                        if !topPaidApps.isEmpty {
                            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                                SectionHeaderView(
                                    title: L10n.text(vi: "Top Trả Phí", en: "Top Paid"),
                                    subtitle: genre.localizedName,
                                    showTopDivider: true
                                ) {
                                    selectedSeeAllRoute = SeeAllAppsRoute(
                                        title: genre.localizedName,
                                        apps: topPaidApps,
                                        showRank: true,
                                        chartScope: .genre(genre),
                                        initialChartType: .topPaid
                                    )
                                }

                                AppShelfColumnCarousel(
                                    apps: Array(topPaidApps.prefix(12)),
                                    showRank: true,
                                    rowsPerColumn: 3
                                )
                            }
                        } else if !hasRequestedPaid {
                            Color.clear
                                .frame(height: 1)
                                .onAppear {
                                    triggerLazyPaidLoad()
                                }
                        }
                    }

                    // 4. Lazy Top Doanh Thu Cao (Only fetched when scrolled into view)
                    Group {
                        if !topGrossingApps.isEmpty {
                            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                                SectionHeaderView(
                                    title: L10n.text(vi: "Top Doanh Thu Cao", en: "Top Grossing"),
                                    subtitle: genre.localizedName,
                                    showTopDivider: true
                                ) {
                                    selectedSeeAllRoute = SeeAllAppsRoute(
                                        title: genre.localizedName,
                                        apps: topGrossingApps,
                                        showRank: true,
                                        chartScope: .genre(genre),
                                        initialChartType: .topGrossing
                                    )
                                }

                                AppShelfColumnCarousel(
                                    apps: Array(topGrossingApps.prefix(12)),
                                    showRank: true,
                                    rowsPerColumn: 3
                                )
                            }
                        } else if !hasRequestedGrossing {
                            Color.clear
                                .frame(height: 1)
                                .onAppear {
                                    triggerLazyGrossingLoad()
                                }
                        }
                    }

                    if topFreeApps.isEmpty && topPaidApps.isEmpty && topGrossingApps.isEmpty {
                        ContentUnavailableView(
                            L10n.text(vi: "Chưa có dữ liệu", en: "No Data Available"),
                            systemImage: genre.sfSymbol,
                            description: Text(
                                L10n.text(
                                    vi: "Kéo xuống để tải lại danh mục \(genre.localizedName).",
                                    en: "Pull down to reload \(genre.localizedName)."
                                )
                            )
                        )
                        .padding(.top, 60)
                    }
                }
            }
            .padding(.top, AppStoreSpacing.xs)
            .padding(.bottom, AppStoreSpacing.xxl)
        }
        .appStoreSoftScrollEdge()
        .background(AppStoreColors.background)
        .toolbarVisibility(.visible, for: .navigationBar)
        .navigationTitle(genre.localizedName)
        .navigationBarTitleDisplayMode(.large)
        .navigationDestination(item: $selectedSeeAllRoute) { route in
            SeeAllAppsView(route: route)
        }
        .task(id: genre.id) {
            cancelSecondaryTasks()
            hasRequestedPaid = false
            hasRequestedGrossing = false
            topPaidApps = []
            topGrossingApps = []
            await loadPrimaryTopFree()
        }
        .onDisappear {
            cancelSecondaryTasks()
        }
        .refreshable {
            cancelSecondaryTasks()
            hasRequestedPaid = false
            hasRequestedGrossing = false
            await loadPrimaryTopFree()
        }
    }

    // MARK: - RSS-First Primary Load (1 Request) + Lightweight Top-5 Banner Enrichment

    private func loadPrimaryTopFree() async {
        isLoadingPrimary = true
        defer { isLoadingPrimary = false }

        guard let dataStore else {
            topFreeApps = CustomAppOverrideEngine.mergeGenreChart(MockData.topFreeApps, genreId: genre.id)
            bannerApps = Array(topFreeApps.prefix(5))
            return
        }

        // Single RSS request for Top Free (6h Disk+Memory cached, zero /lookup storm)
        let free = await dataStore.fetchGenreApps(genreId: genre.id, type: .topFree, limit: 100)
        guard !Task.isCancelled else { return }

        topFreeApps = free
        bannerApps = Array(free.prefix(5))
        isLoadingPrimary = false

        // Enrich ONLY the top 5 apps in 1 lightweight 5-ID lookup for crisp Featured Banner screenshots
        guard !free.isEmpty, !Task.isCancelled else { return }
        let enrichedTop5 = await dataStore.enrichTopSpotlights(for: free)
        guard !Task.isCancelled else { return }
        bannerApps = enrichedTop5
    }

    private func triggerLazyPaidLoad() {
        guard !hasRequestedPaid, let dataStore else { return }
        hasRequestedPaid = true
        paidTask?.cancel()
        paidTask = Task {
            let paid = await dataStore.fetchGenreApps(genreId: genre.id, type: .topPaid, limit: 100)
            guard !Task.isCancelled else { return }
            topPaidApps = paid
        }
    }

    private func triggerLazyGrossingLoad() {
        guard !hasRequestedGrossing, let dataStore else { return }
        hasRequestedGrossing = true
        grossingTask?.cancel()
        grossingTask = Task {
            let grossing = await dataStore.fetchGenreApps(genreId: genre.id, type: .topGrossing, limit: 100)
            guard !Task.isCancelled else { return }
            topGrossingApps = grossing
        }
    }

    private func cancelSecondaryTasks() {
        paidTask?.cancel()
        paidTask = nil
        grossingTask?.cancel()
        grossingTask = nil
    }
}

// MARK: - AllCategoriesView

/// Complete vertical list of Apple App Store categories (24 Apps, 16 Games, or all 40 genres).
struct AllCategoriesView: View {
    let title: String
    let genres: [AppleGenre]

    init(title: String, genres: [AppleGenre]) {
        self.title = title
        self.genres = genres
    }

    init(route: AllCategoriesRoute) {
        self.title = route.title
        self.genres = route.genres
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(Array(genres.enumerated()), id: \.element.id) { index, genre in
                    VStack(spacing: 0) {
                        NavigationLink(value: genre) {
                            HStack(spacing: AppStoreSpacing.sm) {
                                ZStack {
                                    genre.theme.gradient

                                    Image(systemName: genre.sfSymbol)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(.white)
                                }
                                .frame(width: 32, height: 32)
                                .squircle(8)

                                Text(genre.localizedName)
                                    .font(.system(size: 16, weight: .regular))
                                    .foregroundStyle(AppStoreColors.primaryText)

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(AppStoreColors.tertiaryText)
                            }
                            .padding(.vertical, 11)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        if index < genres.count - 1 {
                            Divider()
                                .padding(.leading, 44)
                        }
                    }
                }
            }
            .padding(.vertical, AppStoreSpacing.sm)
            .appStoreHorizontalPadding()
        }
        .appStoreSoftScrollEdge()
        .background(AppStoreColors.background)
        .toolbarVisibility(.visible, for: .navigationBar)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.large)
    }
}

// MARK: - Previews

#Preview("Finance Category (6015)") {
    NavigationStack {
        CategoryDetailView(genre: AppleGenreCatalog.appGenres[0])
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
            .navigationDestination(for: SeeAllAppsRoute.self) { route in
                SeeAllAppsView(route: route)
            }
    }
    .environment(AppDownloadStore())
    .environment(AppStoreDataStore())
}

#Preview("All 24 App Categories") {
    NavigationStack {
        AllCategoriesView(title: L10n.text(vi: "Danh mục ứng dụng", en: "App Categories"), genres: AppleGenreCatalog.appGenres)
            .navigationDestination(for: AppleGenre.self) { genre in
                CategoryDetailView(genre: genre)
            }
    }
    .environment(AppDownloadStore())
    .environment(AppStoreDataStore())
}
