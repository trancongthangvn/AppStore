import SwiftUI

// MARK: - Route Model

/// Hashable navigation route pushed when tapping "Xem tất cả" on a section header.
struct SeeAllAppsRoute: Hashable, Sendable {
    let title: String
    let apps: [AppItem]
    let showRank: Bool

    init(title: String, apps: [AppItem], showRank: Bool = false) {
        self.title = title
        self.apps = apps
        self.showRank = showRank
    }
}

// MARK: - SeeAllAppsView

/// Full vertical list of apps (no extra network calls).
struct SeeAllAppsView: View {
    let title: String
    let apps: [AppItem]
    var showRank: Bool = false

    init(title: String, apps: [AppItem], showRank: Bool = false) {
        self.title = title
        self.apps = apps
        self.showRank = showRank
    }

    init(route: SeeAllAppsRoute) {
        self.init(title: route.title, apps: route.apps, showRank: route.showRank)
    }

    var body: some View {
        ScrollView {
            if apps.isEmpty {
                ContentUnavailableView(
                    L10n.text(vi: "Chưa có dữ liệu", en: "Nothing Here Yet"),
                    systemImage: "square.stack.fill",
                    description: Text(L10n.text(vi: "Không tìm thấy ứng dụng cho mục này.", en: "No apps found for this list."))
                )
                .padding(.top, 60)
            } else {
                LazyVStack(spacing: 0) {
                    ForEach(Array(apps.enumerated()), id: \.element.id) { index, app in
                        AppRowView(
                            app: app,
                            rank: showRank ? (index + 1) : nil,
                            showDivider: index < apps.count - 1,
                            showIAPCaption: true
                        )
                    }
                }
                .appStoreHorizontalPadding()
                .padding(.bottom, AppStoreSpacing.xl)
            }
        }
        .appStoreSoftScrollEdge()
        .background(AppStoreColors.background)
        .toolbarVisibility(.visible, for: .navigationBar)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.large)
    }
}

// MARK: - Previews

#Preview("Top 100 Segmented Charts") {
    NavigationStack {
        SeeAllAppsView(
            title: "Bảng xếp hạng",
            apps: MockData.topFreeApps,
            showRank: true
        )
        .navigationDestination(for: AppItem.self) { app in
            AppDetailView(app: app)
        }
    }
    .environment(AppDownloadStore())
    .environment(StoreManager())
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
