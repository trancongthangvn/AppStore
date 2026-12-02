import SwiftUI

// MARK: - Top Charts Scope

/// Defines which live Top 100 chart family `SeeAllAppsView` loads when segmented mode is active.
enum TopChartsScope: Hashable, Sendable {
    case globalApps
    case globalGames
    case genre(AppleGenre)
}

// MARK: - Route Model

/// Hashable navigation route pushed when tapping "Xem tất cả" on a section header or Top Chart.
struct SeeAllAppsRoute: Hashable, Sendable {
    let title: String
    let apps: [AppItem]
    let showRank: Bool
    let chartScope: TopChartsScope?
    let initialChartType: ChartFeedType

    init(
        title: String,
        apps: [AppItem],
        showRank: Bool = false,
        chartScope: TopChartsScope? = nil,
        initialChartType: ChartFeedType = .topFree
    ) {
        self.title = title
        self.apps = apps
        self.showRank = showRank
        self.chartScope = chartScope
        self.initialChartType = initialChartType
    }
}

// MARK: - SeeAllAppsView

/// Full vertical App Store list & Top 100 Charts view.
/// When `chartScope` is provided, renders a native segmented `Picker` directly under the navigation bar
/// (**Miễn phí** / **Trả phí** / **Doanh thu cao**) and loads up to 100 ranked items (`#1 -> #100`)
/// smoothly inside a 120Hz `LazyVStack` routed through `CustomAppOverrideEngine`.
struct SeeAllAppsView: View {
    let title: String
    let initialApps: [AppItem]
    let showRank: Bool
    let chartScope: TopChartsScope?

    @Environment(AppStoreDataStore.self) private var dataStore: AppStoreDataStore?

    @State private var selectedChartType: ChartFeedType
    @State private var loadedByType: [ChartFeedType: [AppItem]]
    @State private var isLoadingSegment = false

    init(
        title: String,
        apps: [AppItem],
        showRank: Bool = false,
        chartScope: TopChartsScope? = nil,
        initialChartType: ChartFeedType = .topFree
    ) {
        self.title = title
        self.initialApps = apps
        self.showRank = showRank
        self.chartScope = chartScope
        self._selectedChartType = State(initialValue: initialChartType)
        self._loadedByType = State(initialValue: apps.isEmpty ? [:] : [initialChartType: apps])
    }

    init(route: SeeAllAppsRoute) {
        self.init(
            title: route.title,
            apps: route.apps,
            showRank: route.showRank,
            chartScope: route.chartScope,
            initialChartType: route.initialChartType
        )
    }

    private var displayedApps: [AppItem] {
        guard chartScope != nil else { return initialApps }
        return loadedByType[selectedChartType] ?? []
    }

    private var shouldShowRank: Bool {
        showRank || chartScope != nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                if chartScope != nil {
                    Picker(L10n.text(vi: "Bảng xếp hạng", en: "Top Charts"), selection: $selectedChartType) {
                        Text(L10n.text(vi: "Miễn phí", en: "Free")).tag(ChartFeedType.topFree)
                        Text(L10n.text(vi: "Trả phí", en: "Paid")).tag(ChartFeedType.topPaid)
                        Text(L10n.text(vi: "Doanh thu cao", en: "Top Grossing")).tag(ChartFeedType.topGrossing)
                    }
                    .pickerStyle(.segmented)
                    .appStoreHorizontalPadding()
                    .padding(.top, AppStoreSpacing.xs)
                }

                if isLoadingSegment && displayedApps.isEmpty {
                    VStack(spacing: AppStoreSpacing.sm) {
                        ProgressView(L10n.text(vi: "Đang tải bảng xếp hạng...", en: "Loading Top Charts..."))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 72)
                } else if displayedApps.isEmpty {
                    ContentUnavailableView(
                        L10n.text(vi: "Chưa có dữ liệu", en: "No Charts Available"),
                        systemImage: "chart.bar.fill",
                        description: Text(L10n.text(vi: "Không tìm thấy ứng dụng cho mục này.", en: "No apps found for this chart."))
                    )
                    .padding(.top, 60)
                } else {
                    LazyVStack(spacing: 0) {
                        ForEach(Array(displayedApps.enumerated()), id: \.element.id) { index, app in
                            AppRowView(
                                app: app,
                                rank: shouldShowRank ? (index + 1) : nil,
                                showDivider: index < displayedApps.count - 1,
                                showIAPCaption: true
                            )
                        }
                    }
                    .appStoreHorizontalPadding()
                }
            }
            .padding(.bottom, AppStoreSpacing.xl)
        }
        .appStoreSoftScrollEdge()
        .background(AppStoreColors.background)
        .toolbarVisibility(.visible, for: .navigationBar)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.large)
        .task(id: selectedChartType) {
            await loadChartIfNeeded(for: selectedChartType, forceRefresh: false)
        }
        .refreshable {
            await loadChartIfNeeded(for: selectedChartType, forceRefresh: true)
        }
    }

    private func loadChartIfNeeded(for type: ChartFeedType, forceRefresh: Bool) async {
        guard let chartScope, let dataStore else { return }

        // If we already have a full chart (>= 25 items) and not forcing refresh, skip refetch
        if !forceRefresh, let existing = loadedByType[type], existing.count >= 25 {
            return
        }

        isLoadingSegment = true
        defer { isLoadingSegment = false }

        let fetched: [AppItem]
        switch chartScope {
        case .globalApps:
            fetched = await dataStore.fetchGlobalChart(type: type, limit: 100)
        case .globalGames:
            fetched = await dataStore.fetchGenreApps(
                genreId: AppleGenreCatalog.gamesRootGenreId,
                type: type,
                limit: 100
            )
        case .genre(let genre):
            fetched = await dataStore.fetchGenreApps(
                genreId: genre.id,
                type: type,
                limit: 100
            )
        }

        if !fetched.isEmpty {
            loadedByType[type] = fetched
        }
    }
}

// MARK: - Previews

#Preview("Top 100 Segmented Charts") {
    NavigationStack {
        SeeAllAppsView(
            title: "Bảng xếp hạng",
            apps: MockData.topFreeApps,
            showRank: true,
            chartScope: .globalApps,
            initialChartType: .topFree
        )
        .navigationDestination(for: AppItem.self) { app in
            AppDetailView(app: app)
        }
    }
    .environment(AppDownloadStore())
    .environment(AppStoreDataStore())
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        SeeAllAppsView(
            title: "Ứng dụng nổi bật",
            apps: MockData.essentialApps,
            showRank: false
        )
        .navigationDestination(for: AppItem.self) { app in
            AppDetailView(app: app)
        }
    }
    .environment(AppDownloadStore())
    .preferredColorScheme(.dark)
}
