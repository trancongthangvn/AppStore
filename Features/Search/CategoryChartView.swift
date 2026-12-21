import SwiftUI

/// Navigation route for a Search > Explore category tile.
struct CategoryChartRoute: Hashable, Sendable {
    let title: String
    let genreId: Int
}

/// Top Free chart of one genre, loaded on demand (one request).
struct CategoryChartView: View {
    let route: CategoryChartRoute

    @Environment(StoreManager.self) private var storeManager: StoreManager?
    @State private var apps: [AppItem] = []
    @State private var isLoading = true

    var body: some View {
        Group {
            if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .navigationTitle(route.title)
            } else {
                SeeAllAppsView(title: route.title, apps: apps, showRank: true)
            }
        }
        .background(AppStoreColors.background)
        .task {
            apps = await storeManager?.fetchGenreChart(genreId: route.genreId) ?? []
            isLoading = false
        }
    }
}
