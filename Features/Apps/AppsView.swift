import SwiftUI

/// Dynamic, infinitely scrollable Apps tab powered by `StoreSectionRenderer` and `AppStoreDataStore`.
/// Automatically pre-fetches 3 new varied sections when scrolling within 2 sections of the bottom.
struct AppsView: View {
    var onAccountTap: (() -> Void)? = nil
    var onSelectApp: ((AppItem) -> Void)? = nil
    var onSelectSeeAll: ((SeeAllAppsRoute) -> Void)? = nil
    var onSelectGenre: ((AppleGenre) -> Void)? = nil
    var onSelectAllCategories: ((AllCategoriesRoute) -> Void)? = nil

    @Environment(AppStoreDataStore.self) private var dataStore: AppStoreDataStore?
    @State private var selectedEditorial: EditorialItem?

    private var sections: [StoreSection] {
        if let live = dataStore?.appsSections, !live.isEmpty {
            return live
        }
        return [
            StoreSection(kind: .categoryPills(AppleGenreCatalog.appGenres.map(AppCategoryItem.init(genre:)))),
            StoreSection(kind: .featuredBanners(MockData.appsFeaturedBanners)),
            StoreSection(kind: .rankedShelf(title: L10n.text(vi: "Top Ứng Dụng Miễn Phí", en: "Top Free Apps"), subtitle: nil, apps: MockData.topFreeApps)),
            StoreSection(kind: .inAppEvents(title: L10n.text(vi: "Sự Kiện Trong Ứng Dụng", en: "In-App Events"), subtitle: L10n.text(vi: "Đang diễn ra", en: "Happening now"), events: MockData.appInAppEvents))
        ]
    }

    private var isInitialLoading: Bool {
        dataStore?.isInitialLoading ?? false
    }

    private var isLoadingMore: Bool {
        dataStore?.isLoadingMoreApps ?? false
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .center) {
                    Text(L10n.text(vi: "Ứng dụng", en: "Apps"))
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(AppStoreColors.primaryText)

                    Spacer()

                    ProfileAvatarButton(onTap: onAccountTap)
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)

                ForEach(Array(sections.enumerated()), id: \.element.id) { index, section in
                    StoreSectionRenderer(
                        section: section,
                        onSelectApp: { app in
                            onSelectApp?(app)
                        },
                        onSelectEditorial: { editorial in
                            selectedEditorial = editorial
                        },
                        onSeeAll: { title, apps in
                            let route = makeSeeAllRoute(title: title, apps: apps, section: section)
                            onSelectSeeAll?(route)
                        },
                        onSelectCategory: { category in
                            if let genre = category.appleGenre {
                                onSelectGenre?(genre)
                            } else {
                                onSelectSeeAll?(
                                    SeeAllAppsRoute(
                                        title: category.name,
                                        apps: MockData.apps(for: category),
                                        showRank: false
                                    )
                                )
                            }
                        },
                        onSeeAllCategories: {
                            onSelectAllCategories?(
                                AllCategoriesRoute(
                                    title: L10n.text(vi: "Danh mục ứng dụng", en: "App Categories"),
                                    genres: AppleGenreCatalog.appGenres
                                )
                            )
                        }
                    )
                    .onAppear {
                        if index >= sections.count - 2 {
                            Task {
                                await dataStore?.loadMoreAppsSections()
                            }
                        }
                    }
                }

                if isLoadingMore {
                    HStack {
                        Spacer()
                        ProgressView()
                            .controlSize(.regular)
                        Spacer()
                    }
                    .padding(.vertical, AppStoreSpacing.md)
                }
            }
            .appStoreShimmer(isLoading: isInitialLoading)
            .padding(.top, AppStoreSpacing.xs)
            .padding(.bottom, AppStoreSpacing.xl)
        }
        .appStoreSoftScrollEdge()
        .background(AppStoreColors.background)
        .toolbarVisibility(.hidden, for: .navigationBar)
        .refreshable {
            await dataStore?.refresh()
        }
        .sheet(item: $selectedEditorial) { editorial in
            EditorialStorySheetView(item: editorial) { app in
                onSelectApp?(app)
            }
        }
    }

    private func makeSeeAllRoute(title: String, apps: [AppItem], section: StoreSection) -> SeeAllAppsRoute {
        if title == L10n.text(vi: "Top Ứng Dụng Miễn Phí", en: "Top Free Apps") {
            return SeeAllAppsRoute(
                title: L10n.text(vi: "Top Ứng Dụng", en: "Top Apps"),
                apps: dataStore?.topFreeApps ?? apps,
                showRank: true,
                chartScope: .globalApps,
                initialChartType: .topFree
            )
        }
        if title == L10n.text(vi: "Top Ứng Dụng Trả Phí", en: "Top Paid Apps") {
            return SeeAllAppsRoute(
                title: L10n.text(vi: "Top Ứng Dụng", en: "Top Apps"),
                apps: dataStore?.topPaidApps ?? apps,
                showRank: true,
                chartScope: .globalApps,
                initialChartType: .topPaid
            )
        }
        if title == L10n.text(vi: "Top Doanh Thu Cao", en: "Top Grossing") {
            return SeeAllAppsRoute(
                title: L10n.text(vi: "Top Ứng Dụng", en: "Top Apps"),
                apps: dataStore?.topGrossingApps ?? apps,
                showRank: true,
                chartScope: .globalApps,
                initialChartType: .topGrossing
            )
        }
        let showRank: Bool = {
            if case .rankedShelf = section.kind { return true }
            return false
        }()
        return SeeAllAppsRoute(title: title, apps: apps, showRank: showRank)
    }
}

// MARK: - Previews

private struct AppsPreviewWrapper: View {
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            AppsView(
                onSelectApp: { path.append($0) },
                onSelectSeeAll: { path.append($0) }
            )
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
}

#Preview("Light Mode") {
    AppsPreviewWrapper()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    AppsPreviewWrapper()
        .preferredColorScheme(.dark)
}
 