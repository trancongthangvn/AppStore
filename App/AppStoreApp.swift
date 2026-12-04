import SwiftUI

@main
struct AppStoreApp: App {
    init() {
        // System-managed HTTP + image disk cache (replaces the old manual JSON/disk caches).
        URLCache.shared = URLCache(memoryCapacity: 50 * 1024 * 1024, diskCapacity: 200 * 1024 * 1024)
    }

    @State private var downloadStore = AppDownloadStore()
    @State private var storeManager = StoreManager()
    @State private var authSession = AuthSession()

    var body: some Scene {
        WindowGroup {
            // Chưa có phiên đăng nhập thì chỉ thấy màn đăng nhập; đã đăng nhập một lần thì vào thẳng app.
            Group {
                if authSession.isSignedIn {
                    MainTabView()
                } else {
                    AuthSheetView(isGate: true)
                        .onAppear { storeManager.activeEmbeddedApp = nil }
                }
            }
                // Đặt ở gốc để không lỡ thay đổi quyền trong lúc đang ở màn đăng nhập.
                .onChange(of: authSession.entitlementVersion) { _, _ in
                    storeManager.entitlementsChanged()
                }
                .tint(AppStoreColors.accent)
                .environment(downloadStore)
                .environment(storeManager)
                .environment(authSession)
                // `appstoreclone://` from a standalone Custom App: stay on the clone so the user can tap "Mở".
                .onOpenURL { _ in
                    storeManager.refreshInstallStates()
                }
        }
    }
}

#Preview("App Entry Point") {
    MainTabView()
        .tint(AppStoreColors.accent)
        .environment(AppDownloadStore())
        .environment(StoreManager())
}
