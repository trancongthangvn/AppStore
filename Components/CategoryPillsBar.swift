import SwiftUI

/// Horizontal scrolling category pill bar placed directly beneath the Games, Apps, and Arcade headers.
/// Tapping any pill opens `SeeAllAppsView` filtered to that category.
struct CategoryPillsBar: View {
    let categories: [AppCategoryItem]
    var onSelectCategory: ((AppCategoryItem) -> Void)? = nil

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: AppStoreSpacing.xs) {
                ForEach(categories) { category in
                    if let onSelectCategory {
                        Button {
                            onSelectCategory(category)
                        } label: {
                            pillLabel(for: category)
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
                            pillLabel(for: category)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .contentMargins(.horizontal, AppStoreSpacing.horizontalPadding, for: .scrollContent)
    }

    private func pillLabel(for category: AppCategoryItem) -> some View {
        HStack(spacing: 6) {
            Image(systemName: category.iconSymbol)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(category.color.accentColor)

            Text(category.name)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(AppStoreColors.primaryText)
                .lineLimit(1)
        }
        .padding(.horizontal, AppStoreSpacing.sm)
        .padding(.vertical, AppStoreSpacing.xs)
        .background(AppStoreColors.secondaryBackground, in: Capsule())
        .overlay {
            Capsule()
                .strokeBorder(AppStoreColors.hairlineBorder, lineWidth: 0.5)
        }
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    NavigationStack {
        VStack(spacing: AppStoreSpacing.lg) {
            CategoryPillsBar(categories: MockData.appCategories)
            CategoryPillsBar(categories: MockData.gameCategories)
        }
        .padding(.vertical, AppStoreSpacing.md)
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
        VStack(spacing: AppStoreSpacing.lg) {
            CategoryPillsBar(categories: MockData.gameCategories)
        }
        .padding(.vertical, AppStoreSpacing.md)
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
