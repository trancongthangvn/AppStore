import SwiftUI

@main
struct AppStoreApp: App {
    @State private var downloadStore = AppDownloadStore()
    @State private var dataStore = AppStoreDataStore()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .tint(AppStoreColors.accent)
                .environment(downloadStore)
                .environment(dataStore)
        }
    }
}

#Preview("App Entry Point") {
    MainTabView()
        .tint(AppStoreColors.accent)
        .environment(AppDownloadStore())
        .environment(AppStoreDataStore())
}
