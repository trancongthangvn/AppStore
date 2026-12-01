import SwiftUI

// MARK: - Route Model

/// Hashable navigation route pushed when tapping "See All" on a section header.
struct SeeAllAppsRoute: Hashable, Sendable {
    let title: String
    let apps: [AppItem]
    let showRank: Bool
}

// MARK: - SeeAllAppsView

/// Full vertical app list displayed after tapping "See All" on Apps or Games sections.
struct SeeAllAppsView: View {
    let title: String
    let apps: [AppItem]
    let showRank: Bool

    init(title: String, apps: [AppItem], showRank: Bool = false) {
        self.title = title
        self.apps = apps
        self.showRank = showRank
    }

    init(route: SeeAllAppsRoute) {
        self.title = route.title
        self.apps = route.apps
        self.showRank = route.showRank
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(Array(apps.enumerated()), id: \.element.id) { index, app in
                    AppRowView(
                        app: app,
                        rank: showRank ? index + 1 : nil,
                        showDivider: index < apps.count - 1,
                        showIAPCaption: true
                    )
                }
            }
            .padding(.vertical, AppStoreSpacing.sm)
            .appStoreHorizontalPadding()
        }
        .scrollEdgeEffectStyle(.soft, for: .all)
        .background(AppStoreColors.background)
        .toolbarVisibility(.visible, for: .navigationBar)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.large)
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    NavigationStack {
        SeeAllAppsView(
            title: "Top Free Apps",
            apps: MockData.topFreeApps,
            showRank: true
        )
        .navigationDestination(for: AppItem.self) { app in
            AppDetailView(app: app)
        }
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        SeeAllAppsView(
            title: "Essential Apps",
            apps: MockData.essentialApps,
            showRank: false
        )
        .navigationDestination(for: AppItem.self) { app in
            AppDetailView(app: app)
        }
    }
    .preferredColorScheme(.dark)
}
