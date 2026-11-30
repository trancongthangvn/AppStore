import SwiftUI

@main
struct AppStoreApp: App {
    @State private var downloadStore = AppDownloadStore()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .tint(AppStoreColors.accent)
                .environment(downloadStore)
        }
    }
}

#Preview("App Entry Point") {
    MainTabView()
        .tint(AppStoreColors.accent)
        .environment(AppDownloadStore())
}
