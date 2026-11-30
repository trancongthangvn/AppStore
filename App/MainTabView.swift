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
    @State private var selectedTab: AppTab = .today
    @State private var todayPath = NavigationPath()
    @State private var gamesPath = NavigationPath()
    @State private var appsPath = NavigationPath()
    @State private var arcadePath = NavigationPath()
    @State private var searchPath = NavigationPath()
    @State private var isShowingAccount = false

    var body: some View {
        TabView(selection: $selectedTab) {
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
            .tabItem {
                Label("Today", systemImage: "doc.text.image")
            }
            .tag(AppTab.today)

            NavigationStack(path: $gamesPath) {
                GamesView(
                    onAccountTap: openAccountSheet,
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
            .tabItem {
                Label("Games", image: "TabGamesRocket")
            }
            .tag(AppTab.games)

            NavigationStack(path: $appsPath) {
                AppsView(
                    onAccountTap: openAccountSheet,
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
            .tabItem {
                Label("Apps", systemImage: "square.stack.3d.up.fill")
            }
            .tag(AppTab.apps)

            NavigationStack(path: $arcadePath) {
                ArcadeView(
                    onAccountTap: openAccountSheet,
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
            .tabItem {
                Label("Arcade", image: "TabArcadeJoystick")
            }
            .tag(AppTab.arcade)

            NavigationStack(path: $searchPath) {
                SearchView(onAccountTap: openAccountSheet)
                    .navigationDestination(for: AppItem.self) { app in
                        AppDetailView(app: app)
                    }
                    .navigationDestination(for: SeeAllAppsRoute.self) { route in
                        SeeAllAppsView(route: route)
                    }
            }
            .tabItem {
                Label("Search", systemImage: "magnifyingglass")
            }
            .tag(AppTab.search)
        }
        .tint(AppStoreColors.accent)
        .sheet(isPresented: $isShowingAccount) {
            AccountSheetView()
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
