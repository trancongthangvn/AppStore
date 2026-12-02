import SwiftUI

/// Vertical browse list of App Store categories featuring colored SF Symbol badges,
/// disclosure chevrons, and text-aligned hairline dividers.
struct TopCategoriesSection: View {
    let title: String
    let categories: [AppCategoryItem]
    var onSelectCategory: ((AppCategoryItem) -> Void)? = nil
    var onSeeAllCategories: (() -> Void)? = nil

    init(
        title: String = "Top Categories",
        categories: [AppCategoryItem],
        onSelectCategory: ((AppCategoryItem) -> Void)? = nil,
        onSeeAllCategories: (() -> Void)? = nil
    ) {
        self.title = title
        self.categories = categories
        self.onSelectCategory = onSelectCategory
        self.onSeeAllCategories = onSeeAllCategories
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            SectionHeaderView(
                title: title,
                actionTitle: onSeeAllCategories != nil ? L10n.text(vi: "Xem tất cả", en: "See All") : nil,
                showTopDivider: true,
                onAction: onSeeAllCategories
            )

            VStack(spacing: 0) {
                ForEach(Array(categories.enumerated()), id: \.element.id) { index, category in
                    VStack(spacing: 0) {
                        if let onSelectCategory {
                            Button {
                                onSelectCategory(category)
                            } label: {
                                categoryRow(category)
                            }
                            .buttonStyle(.plain)
                        } else {
                            NavigationLink(
                                value: SeeAllAppsRoute(
                                    title: category.name,
                                    apps: MockData.apps(for: category),
                                    showRank: false
                                )
                            ) {
                                categoryRow(category)
                            }
                            .buttonStyle(.plain)
                        }

                        if index < categories.count - 1 {
                            Divider()
                                .padding(.leading, 44)
                        }
                    }
                }
            }
            .appStoreHorizontalPadding()
        }
    }

    private func categoryRow(_ category: AppCategoryItem) -> some View {
        HStack(spacing: AppStoreSpacing.sm) {
            ZStack {
                category.color.gradient

                Image(systemName: category.iconSymbol)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 32, height: 32)
            .squircle(8)

            Text(category.name)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(AppStoreColors.primaryText)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(AppStoreColors.tertiaryText)
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    NavigationStack {
        ScrollView {
            TopCategoriesSection(categories: MockData.appCategories)
                .padding(.vertical, AppStoreSpacing.md)
        }
        .background(AppStoreColors.background)
        .navigationDestination(for: SeeAllAppsRoute.self) { route in
            SeeAllAppsView(route: route)
        }
        .navigationDestination(for: AppItem.self) { app in
            AppDetailView(app: app)
        }
    }
    .environment(AppDownloadStore())
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        ScrollView {
            TopCategoriesSection(categories: MockData.gameCategories)
                .padding(.vertical, AppStoreSpacing.md)
        }
        .background(AppStoreColors.background)
        .navigationDestination(for: SeeAllAppsRoute.self) { route in
            SeeAllAppsView(route: route)
        }
        .navigationDestination(for: AppItem.self) { app in
            AppDetailView(app: app)
        }
    }
    .environment(AppDownloadStore())
    .preferredColorScheme(.dark)
}
