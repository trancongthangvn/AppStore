import SwiftUI

/// Full App Store Games tab featuring 8 rich vertical & horizontal sections:
/// Category Pills, Featured Banners, Top Free Games, Events You Might Like,
/// Top Paid Games, Games We Love, Top Categories, and the Quick Links Footer.
struct GamesView: View {
    var onAccountTap: (() -> Void)? = nil
    var onSelectSeeAll: ((SeeAllAppsRoute) -> Void)? = nil

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 28) {
            // 1. Category Pills Bar
            CategoryPillsBar(categories: MockData.gameCategories)

            // 2. Featured Banners (5 banners with right-edge peek)
            FeaturedBannerCarousel(banners: MockData.gamesFeaturedBanners)

            // 3. Top Free Games (3 columns of 3)
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                SectionHeaderView(
                    title: "Top Free Games",
                    subtitle: "Most downloaded",
                    onAction: {
                        onSelectSeeAll?(
                            SeeAllAppsRoute(
                                title: "Top Free Games",
                                apps: MockData.topFreeGames,
                                showRank: true
                            )
                        )
                    }
                )

                AppShelfColumnCarousel(
                    apps: MockData.topFreeGames,
                    showRank: true
                )
            }

            // 4. Events You Might Like
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                SectionHeaderView(
                    title: "Events You Might Like",
                    subtitle: "Happening right now",
                    actionTitle: nil
                )

                InAppEventCarousel(events: MockData.gameInAppEvents)
            }

            // 5. Top Paid Games
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                SectionHeaderView(
                    title: "Top Paid Games",
                    subtitle: "Worth every penny",
                    onAction: {
                        onSelectSeeAll?(
                            SeeAllAppsRoute(
                                title: "Top Paid Games",
                                apps: MockData.topPaidGames,
                                showRank: true
                            )
                        )
                    }
                )

                AppShelfColumnCarousel(
                    apps: MockData.topPaidGames,
                    showRank: true
                )
            }

            // 6. Games We Love
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                SectionHeaderView(
                    title: "Games We Love",
                    subtitle: "Handpicked adventures & indie hits",
                    onAction: {
                        onSelectSeeAll?(
                            SeeAllAppsRoute(
                                title: "Games We Love",
                                apps: MockData.editorsChoiceGames,
                                showRank: false
                            )
                        )
                    }
                )

                AppShelfColumnCarousel(
                    apps: MockData.editorsChoiceGames,
                    showRank: false
                )
            }

            // 7. Top Categories
            TopCategoriesSection(
                title: "Top Categories",
                categories: Array(MockData.gameCategories.prefix(6))
            )

            // 8. Footer with Quick Links
            AppStoreFooterSection(showQuickLinks: true)
        }
        .padding(.top, AppStoreSpacing.xs)
        .appStoreScrollHeader(
            title: "Games",
            onTapAvatar: onAccountTap
        )
    }
}

// MARK: - Previews

private struct GamesPreviewWrapper: View {
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            GamesView(onSelectSeeAll: { route in
                path.append(route)
            })
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
            .navigationDestination(for: SeeAllAppsRoute.self) { route in
                SeeAllAppsView(route: route)
            }
        }
        .environment(AppDownloadStore())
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
