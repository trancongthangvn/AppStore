import SwiftUI

/// Centralized data-driven renderer that maps any `StoreSection` to its corresponding
/// App Store UI component with uniform 20pt hairline dividers and consistent navigation callbacks.
struct StoreSectionRenderer: View {
    let section: StoreSection
    let onSelectApp: (AppItem) -> Void
    let onSelectEditorial: (EditorialItem) -> Void
    let onSeeAll: (String, [AppItem]) -> Void
    let onSelectCategory: (AppCategoryItem) -> Void
    var onSeeAllCategories: (() -> Void)? = nil

    var body: some View {
        switch section.kind {
        case .categoryPills(let categories):
            CategoryPillsBar(
                categories: categories,
                onSelectCategory: onSelectCategory
            )

        case .featuredBanners(let banners):
            FeaturedBannerCarousel(banners: banners)

        case .rankedShelf(let title, let subtitle, let apps):
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                SectionHeaderView(
                    title: title,
                    subtitle: subtitle,
                    showTopDivider: true,
                    onAction: { onSeeAll(title, apps) }
                )

                AppShelfColumnCarousel(
                    apps: apps,
                    showRank: true,
                    rowsPerColumn: 3,
                    onSelectApp: onSelectApp
                )
            }

        case .compactShelf(let title, let subtitle, let apps):
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                SectionHeaderView(
                    title: title,
                    subtitle: subtitle,
                    showTopDivider: true,
                    onAction: { onSeeAll(title, apps) }
                )

                AppShelfColumnCarousel(
                    apps: apps,
                    showRank: false,
                    rowsPerColumn: 3,
                    onSelectApp: onSelectApp
                )
            }

        case .twoRowShelf(let title, let subtitle, let apps):
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                SectionHeaderView(
                    title: title,
                    subtitle: subtitle,
                    showTopDivider: true,
                    onAction: { onSeeAll(title, apps) }
                )

                AppShelfColumnCarousel(
                    apps: apps,
                    showRank: false,
                    rowsPerColumn: 2,
                    onSelectApp: onSelectApp
                )
            }

        case .inAppEvents(let title, let subtitle, let events):
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                SectionHeaderView(
                    title: title,
                    subtitle: subtitle,
                    actionTitle: nil,
                    showTopDivider: true
                )

                InAppEventCarousel(events: events)
            }

        case .screenshotSpotlight(let title, let subtitle, let apps):
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                SectionHeaderView(
                    title: title,
                    subtitle: subtitle,
                    showTopDivider: true,
                    onAction: { onSeeAll(title, apps) }
                )

                ScreenshotSpotlightCarousel(
                    apps: apps,
                    onSelectApp: onSelectApp
                )
            }

        case .iconTileCarousel(let title, let subtitle, let apps):
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                SectionHeaderView(
                    title: title,
                    subtitle: subtitle,
                    showTopDivider: true,
                    onAction: { onSeeAll(title, apps) }
                )

                IconTileCarousel(
                    apps: apps,
                    onSelectApp: onSelectApp
                )
            }

        case .editorialSpotlight(let editorial):
            VStack(alignment: .leading, spacing: AppStoreSpacing.md) {
                Divider()
                    .appStoreHorizontalPadding()

                EditorialCardView(
                    item: editorial,
                    onSelectApp: onSelectApp,
                    onSelectCard: onSelectEditorial
                )
                .appStoreHorizontalPadding()
            }

        case .topCategories(let title, let categories):
            TopCategoriesSection(
                title: title,
                categories: categories,
                onSelectCategory: onSelectCategory,
                onSeeAllCategories: onSeeAllCategories
            )
        }
    }
}

// MARK: - Previews

private struct StoreSectionRendererPreview: View {
    private var sampleSections: [StoreSection] {
        [
            StoreSection(kind: .categoryPills(MockData.appCategories)),
            StoreSection(kind: .featuredBanners(MockData.appsFeaturedBanners)),
            StoreSection(kind: .rankedShelf(title: "Top Free Apps", subtitle: "Most downloaded", apps: MockData.topFreeApps)),
            StoreSection(kind: .screenshotSpotlight(title: "Apps to Try Right Now", subtitle: "See them in action", apps: Array(MockData.editorsChoiceApps.prefix(4)))),
            StoreSection(kind: .iconTileCarousel(title: "Quick Picks", subtitle: "Essential daily utilities", apps: MockData.editorsChoiceApps)),
            StoreSection(kind: .twoRowShelf(title: "Editors' Choice", subtitle: "Handpicked for quality", apps: Array(MockData.topPaidApps + MockData.topFreeApps.prefix(3)))),
            StoreSection(kind: .editorialSpotlight(MockData.todayEditorials[0])),
            StoreSection(kind: .topCategories(title: "Top Categories", categories: Array(MockData.appCategories.prefix(5))))
        ]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 20) {
                    ForEach(sampleSections) { section in
                        StoreSectionRenderer(
                            section: section,
                            onSelectApp: { _ in },
                            onSelectEditorial: { _ in },
                            onSeeAll: { _, _ in },
                            onSelectCategory: { _ in }
                        )
                    }
                }
                .padding(.vertical, AppStoreSpacing.md)
            }
            .background(AppStoreColors.background)
            .navigationTitle("Dynamic Engine")
        }
        .environment(AppDownloadStore())
    }
}

#Preview("Light Mode") {
    StoreSectionRendererPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    StoreSectionRendererPreview()
        .preferredColorScheme(.dark)
}
