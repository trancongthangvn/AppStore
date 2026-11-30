import SwiftUI

/// Full App Store Apps tab featuring 8 rich vertical & horizontal sections:
/// Category Pills, Featured Banners, Top Free Apps, In-App Events, Top Paid Apps,
/// Essential Apps, Top Categories, and the App Store Quick Links Footer.
struct AppsView: View {
    var onAccountTap: (() -> Void)? = nil
    var onSelectSeeAll: ((SeeAllAppsRoute) -> Void)? = nil

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 28) {
            // 1. Category Pills Bar
            CategoryPillsBar(categories: MockData.appCategories)

            // 2. Featured Banners (5 banners with right-edge peek)
            FeaturedBannerCarousel(banners: MockData.appsFeaturedBanners)

            // 3. Top Free Apps (3 columns of 3)
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                SectionHeaderView(
                    title: "Top Free Apps",
                    subtitle: "Most downloaded",
                    onAction: {
                        onSelectSeeAll?(
                            SeeAllAppsRoute(
                                title: "Top Free Apps",
                                apps: MockData.topFreeApps,
                                showRank: true
                            )
                        )
                    }
                )

                AppShelfColumnCarousel(
                    apps: MockData.topFreeApps,
                    showRank: true
                )
            }

            // 4. In-App Events
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                SectionHeaderView(
                    title: "In-App Events",
                    subtitle: "Happening right now",
                    actionTitle: nil
                )

                InAppEventCarousel(events: MockData.appInAppEvents)
            }

            // 5. Top Paid Apps
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                SectionHeaderView(
                    title: "Top Paid Apps",
                    subtitle: "Worth every penny",
                    onAction: {
                        onSelectSeeAll?(
                            SeeAllAppsRoute(
                                title: "Top Paid Apps",
                                apps: MockData.topPaidApps,
                                showRank: true
                            )
                        )
                    }
                )

                AppShelfColumnCarousel(
                    apps: MockData.topPaidApps,
                    showRank: true
                )
            }

            // 6. Essential Apps (Editors' Choice)
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                SectionHeaderView(
                    title: "Essential Apps",
                    subtitle: "Editors' picks for everyday use",
                    onAction: {
                        onSelectSeeAll?(
                            SeeAllAppsRoute(
                                title: "Essential Apps",
                                apps: MockData.editorsChoiceApps,
                                showRank: false
                            )
                        )
                    }
                )

                AppShelfColumnCarousel(
                    apps: MockData.editorsChoiceApps,
                    showRank: false
                )
            }

            // 7. Top Categories
            TopCategoriesSection(
                title: "Top Categories",
                categories: Array(MockData.appCategories.prefix(6))
            )

            // 8. Footer with Quick Links
            AppStoreFooterSection(showQuickLinks: true)
        }
        .padding(.top, AppStoreSpacing.xs)
        .appStoreScrollHeader(
            title: "Apps",
            onTapAvatar: onAccountTap
        )
    }
}

// MARK: - Previews

private struct AppsPreviewWrapper: View {
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            AppsView(onSelectSeeAll: { route in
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
    AppsPreviewWrapper()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    AppsPreviewWrapper()
        .preferredColorScheme(.dark)
}
