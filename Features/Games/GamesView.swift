import SwiftUI

/// Finite Games tab powered by `StoreSectionRenderer` and `StoreManager`.
/// Automatically pre-fetches 3 new varied game sections when scrolling within 2 sections of the bottom.
struct GamesView: View {
    var onAccountTap: (() -> Void)? = nil
    var onSelectApp: ((AppItem) -> Void)? = nil
    var onSelectSeeAll: ((SeeAllAppsRoute) -> Void)? = nil
    var onSelectGenre: ((AppleGenre) -> Void)? = nil

    @Environment(StoreManager.self) private var storeManager: StoreManager?
    @State private var selectedEditorial: EditorialItem?

    private var sections: [StoreSection] {
        if let live = storeManager?.gamesSections, !live.isEmpty {
            return live + (storeManager?.moreShelves[.games] ?? [])
        }
        return [
            StoreSection(kind: .categoryPills(AppleGenreCatalog.gameGenres.map(AppCategoryItem.init(genre:)))),
            StoreSection(kind: .featuredBanners(MockData.gamesFeaturedBanners)),
            StoreSection(kind: .rankedShelf(title: L10n.text(vi: "Top Trò Chơi Miễn Phí", en: "Top Free Games"), subtitle: nil, apps: MockData.topFreeGames)),
            StoreSection(kind: .inAppEvents(title: L10n.text(vi: "Sự Kiện Đặc Sắc Trong Trò Chơi", en: "Events You Might Like"), subtitle: L10n.text(vi: "Đang diễn ra", en: "Happening now"), events: MockData.gameInAppEvents))
        ]
    }

    private var isInitialLoading: Bool {
        storeManager?.isInitialLoading ?? false
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .center) {
                    Text(L10n.text(vi: "Trò chơi", en: "Games"))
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
                        if sections.suffix(3).contains(where: { $0.id == section.id }) { storeManager?.loadMoreShelves(.games) }
                    }
                }

                Color.clear.frame(height: 1)
                    .onAppear { storeManager?.loadMoreShelves(.games) }

                // Đang tải kệ tiếp: hiện vòng quay thay chân trang, để kệ mới hiện đúng chỗ đang xem.
                if storeManager?.loadingMore.contains(.games) == true {
                    ProgressView().frame(maxWidth: .infinity).padding(.vertical, 24)
                } else {
                    StoreFooterView(kind: .games)
                }

            }
            .appStoreShimmer(isLoading: isInitialLoading)
            .padding(.top, AppStoreSpacing.xs)
            .padding(.bottom, AppStoreSpacing.xl)
        }
        .appStoreSoftScrollEdge()
        .statusBarScrim()
        .background(AppStoreColors.background)
        .navigationTitle(L10n.text(vi: "Trò chơi", en: "Games"))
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

private struct GamesPreviewWrapper: View {
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            GamesView(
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
    GamesPreviewWrapper()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    GamesPreviewWrapper()
        .preferredColorScheme(.dark)
}
