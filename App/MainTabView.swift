import SwiftUI

// MARK: - App Tab

/// Primary navigation destinations in the App Store bottom tab bar.
enum AppTab: Hashable, CaseIterable, Sendable {
    case today
    case games
    case apps
    case arcade
    case search
}

// MARK: - Main Tab View

/// Root application shell managing 5 independent `NavigationStack`s and a centralized Account sheet.
struct MainTabView: View {
    @Environment(AppStoreDataStore.self) private var dataStore: AppStoreDataStore?

    @State private var selectedTab: AppTab = .today
    @State private var todayPath = NavigationPath()
    @State private var gamesPath = NavigationPath()
    @State private var appsPath = NavigationPath()
    @State private var arcadePath = NavigationPath()
    @State private var searchPath = NavigationPath()
    @State private var isShowingAccount = false

    var body: some View {
        tabContent
            .tint(AppStoreColors.accent)
            .overlay {
                AppStoreToastOverlay()
            }
            .pixelCompareDebugOverlay()
            .sheet(isPresented: $isShowingAccount) {
                AccountSheetView()
            }
            .task {
                await dataStore?.loadInitialData()
            }
    }

    // MARK: - iOS 26 Liquid Glass Tab Bar + Detached Search Role

    private var tabContent: some View {
        TabView(selection: $selectedTab) {
            Tab("Hôm nay", image: "TabTodayCard", value: AppTab.today) {
                todayStack
            }

            Tab("Trò chơi", image: "TabGamesRocket", value: AppTab.games) {
                gamesStack
            }

            Tab("Ứng dụng", systemImage: "square.stack.3d.up.fill", value: AppTab.apps) {
                appsStack
            }

            Tab("Arcade", image: "TabArcadeJoystick", value: AppTab.arcade) {
                arcadeStack
            }

            Tab("Tìm kiếm", systemImage: "magnifyingglass", value: AppTab.search) {
                searchStack
            }
        }
        .tabBarMinimizeBehavior(.never)
    }

    // MARK: - Independent Navigation Stacks

    private var todayStack: some View {
        NavigationStack(path: $todayPath) {
            TodayView(
                onAccountTap: openAccountSheet,
                onSelectApp: { app in
                    todayPath.append(app)
                }
            )
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
        }
    }

    private var gamesStack: some View {
        NavigationStack(path: $gamesPath) {
            GamesView(
                onAccountTap: openAccountSheet,
                onSelectApp: { app in
                    gamesPath.append(app)
                },
                onSelectSeeAll: { route in
                    gamesPath.append(route)
                }
            )
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
            .navigationDestination(for: SeeAllAppsRoute.self) { route in
                SeeAllAppsView(route: route)
            }
        }
    }

    private var appsStack: some View {
        NavigationStack(path: $appsPath) {
            AppsView(
                onAccountTap: openAccountSheet,
                onSelectApp: { app in
                    appsPath.append(app)
                },
                onSelectSeeAll: { route in
                    appsPath.append(route)
                }
            )
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
            .navigationDestination(for: SeeAllAppsRoute.self) { route in
                SeeAllAppsView(route: route)
            }
        }
    }

    private var arcadeStack: some View {
        NavigationStack(path: $arcadePath) {
            ArcadeView(
                onAccountTap: openAccountSheet,
                onSelectApp: { app in
                    arcadePath.append(app)
                },
                onSelectSeeAll: { route in
                    arcadePath.append(route)
                }
            )
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
            .navigationDestination(for: SeeAllAppsRoute.self) { route in
                SeeAllAppsView(route: route)
            }
        }
    }

    private var searchStack: some View {
        NavigationStack(path: $searchPath) {
            SearchView(
                onAccountTap: openAccountSheet,
                onSelectApp: { app in
                    searchPath.append(app)
                },
                onSelectSeeAll: { route in
                    searchPath.append(route)
                }
            )
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
            .navigationDestination(for: SeeAllAppsRoute.self) { route in
                SeeAllAppsView(route: route)
            }
        }
    }

    private func openAccountSheet() {
        isShowingAccount = true
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    MainTabView()
        .environment(AppDownloadStore())
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    MainTabView()
        .environment(AppDownloadStore())
        .preferredColorScheme(.dark)
}
