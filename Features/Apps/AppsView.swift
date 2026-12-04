import SwiftUI

/// Finite Apps tab powered by `StoreSectionRenderer` and `StoreManager`.
/// Automatically pre-fetches 3 new varied sections when scrolling within 2 sections of the bottom.
struct AppsView: View {
    var onAccountTap: (() -> Void)? = nil
    var onSelectApp: ((AppItem) -> Void)? = nil
    var onSelectSeeAll: ((SeeAllAppsRoute) -> Void)? = nil
    var onSelectGenre: ((AppleGenre) -> Void)? = nil

    @Environment(StoreManager.self) private var storeManager: StoreManager?
    @State private var selectedEditorial: EditorialItem?

    private var sections: [StoreSection] {
        if let live = storeManager?.appsSections, !live.isEmpty {
            return live + (storeManager?.moreShelves[.apps] ?? [])
        }
        return [
            StoreSection(kind: .categoryPills(AppleGenreCatalog.appGenres.map(AppCategoryItem.init(genre:)))),
            StoreSection(kind: .featuredBanners(MockData.appsFeaturedBanners)),
            StoreSection(kind: .rankedShelf(title: L10n.text(vi: "Top Ứng Dụng Miễn Phí", en: "Top Free Apps"), subtitle: nil, apps: MockData.topFreeApps)),
            StoreSection(kind: .inAppEvents(title: L10n.text(vi: "Sự Kiện Trong Ứng Dụng", en: "In-App Events"), subtitle: L10n.text(vi: "Đang diễn ra", en: "Happening now"), events: MockData.appInAppEvents))
        ]
    }

    private var isInitialLoading: Bool {
        storeManager?.isInitialLoading ?? false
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
                .padding(.horizontal, TodayPixelSpec.horizontalPadding)
                .padding(.top, TodayPixelSpec.headerTopPadding)

                ForEach(sections) { section in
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
                            if let genre = category.appleGenre { onSelectGenre?(genre) }
                        }
                    )
                    // Tải kệ tiếp theo khi còn cách đáy 3 kệ, để cuộn nhanh không đụng chân trang.
                    .onAppear {
                        if sections.suffix(3).contains(where: { $0.id == section.id }) { storeManager?.loadMoreShelves(.apps) }
                    }
                }

                Color.clear.frame(height: 1)
                    .onAppear { storeManager?.loadMoreShelves(.apps) }

                // Đang tải kệ tiếp: hiện vòng quay thay chân trang, để kệ mới hiện đúng chỗ đang xem.
                if storeManager?.loadingMore.contains(.apps) == true {
                    ProgressView().frame(maxWidth: .infinity).padding(.vertical, 24)
                } else {
                    StoreFooterView(kind: .apps)
                }

            }
            .appStoreShimmer(isLoading: isInitialLoading)
            .padding(.top, AppStoreSpacing.xs)
            .padding(.bottom, AppStoreSpacing.xl)
        }
        .appStoreSoftScrollEdge()
        .statusBarScrim()
        .background(AppStoreColors.background)
        .navigationTitle(L10n.text(vi: "Ứng dụng", en: "Apps"))
        .toolbarVisibility(.hidden, for: .navigationBar)
        .refreshable {
            await storeManager?.refresh()
        }
        .sheet(item: $selectedEditorial) { editorial in
            EditorialStorySheetView(item: editorial) { app in
                onSelectApp?(app)
            }
        }
    }

    private func makeSeeAllRoute(title: String, apps: [AppItem], section: StoreSection) -> SeeAllAppsRoute {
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
        .environment(StoreManager())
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
 