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
    @Environment(StoreManager.self) private var storeManager: StoreManager?
    @Environment(AuthSession.self) private var auth: AuthSession?

    @State private var selectedTab: AppTab = .today
    @State private var todayPath = NavigationPath()
    @State private var gamesPath = NavigationPath()
    @State private var appsPath = NavigationPath()
    @State private var arcadePath = NavigationPath()
    @State private var searchPath = NavigationPath()
    @State private var isShowingAccount = false
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        tabContent
            .tint(AppStoreColors.accent)
            .alert(L10n.text(vi: "Đã đăng xuất", en: "Signed out"), isPresented: Binding(
                get: { auth?.notice != nil },
                set: { if !$0 { auth?.notice = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(auth?.notice ?? "")
            }
            .overlay {
                AppStoreToastOverlay()
            }
            .sheet(isPresented: $isShowingAccount) {
                AccountSheetView()
            }
            .overlay {
                // Slides in from the right like a navigation push; leaves to the right on back.
                if let app = storeManager?.activeEmbeddedApp {
                    EmbeddedAppHostView(app: app) {
                        storeManager?.activeEmbeddedApp = nil
                    }
                    .transition(.move(edge: .trailing))
                    .zIndex(1)
                }
            }
            .animation(.smooth(duration: 0.35), value: storeManager?.activeEmbeddedApp?.id)
            .task {
                storeManager?.refreshInstallStates()
                await auth?.refresh()
                await storeManager?.loadInitialData()
            }
            .onChange(of: auth?.entitlementVersion) { _, _ in
                storeManager?.entitlementsChanged()
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .active {
                    storeManager?.refreshInstallStates()
                    Task { await auth?.refresh() }
                }
            }
    }

    // MARK: - iOS 26 Liquid Glass Tab Bar + Detached Search Role

    @ViewBuilder
    private var tabContent: some View {
        let instantSelection = Binding<AppTab>(
            get: { selectedTab },
            set: { newValue in
                // Tapping the already-selected tab: pop to root, or scroll to the top (like the real App Store).
                if newValue == selectedTab {
                    handleTabReselect(newValue)
                    return
                }
                var transaction = Transaction()
                transaction.disablesAnimations = true
                withTransaction(transaction) { selectedTab = newValue }
            }
        )
        let baseTabView = TabView(selection: instantSelection) {
            Tab(value: AppTab.today) {
                todayStack
            } label: {
                Label(L10n.text(vi: "Hôm nay", en: "Today"), systemImage: "text.rectangle.page")
                    .environment(\.symbolVariants, .none)
            }

            Tab(L10n.text(vi: "Trò chơi", en: "Games"), image: "TabGamesRocket", value: AppTab.games) {
                gamesStack
            }

            Tab(L10n.text(vi: "Ứng dụng", en: "Apps"), image: "TabAppsStack", value: AppTab.apps) {
                appsStack
            }

            Tab("Arcade", image: "TabArcadeJoystick", value: AppTab.arcade) {
                arcadeStack
            }

            Tab(L10n.text(vi: "Tìm kiếm", en: "Search"), systemImage: "magnifyingglass", value: AppTab.search) {
                searchStack
            }
        }

        Group {
            if #available(iOS 26.0, *) {
                baseTabView.tabBarMinimizeBehavior(.never)
            } else {
                baseTabView
            }
        }
        .transaction(value: selectedTab) { $0.disablesAnimations = true }
        .overlay(alignment: .bottom) {
            // iOS 26 glass tab bar only: subtle dark underlay so content doesn't bleed through the labels.
            // Older systems use the flat system bar, which already blurs uniformly (original has no underlay).
            if #available(iOS 26.0, *) {
                LinearGradient(colors: [.clear, Color.black.opacity(isDark ? 0.32 : 0)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 96)
                    .ignoresSafeArea(edges: .bottom)
                    .allowsHitTesting(false)
            }
        }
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
            .navigationDestination(for: SeeAllAppsRoute.self) { route in
                SeeAllAppsView(route: route)
            }
            .navigationDestination(for: AppleGenre.self) { genre in
                CategoryDetailView(genre: genre)
            }
            .navigationDestination(for: CategoryChartRoute.self) { route in
                CategoryChartView(route: route)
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
                },
                onSelectGenre: { genre in
                    gamesPath.append(genre)
                }
            )
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
            .navigationDestination(for: AppleGenre.self) { genre in
                CategoryDetailView(genre: genre)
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
                },
                onSelectGenre: { genre in
                    appsPath.append(genre)
                }
            )
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
            .navigationDestination(for: AppleGenre.self) { genre in
                CategoryDetailView(genre: genre)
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
                },
                onSelectGenre: { genre in
                    arcadePath.append(genre)
                }
            )
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
            .navigationDestination(for: AppleGenre.self) { genre in
                CategoryDetailView(genre: genre)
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
            .navigationDestination(for: CategoryChartRoute.self) { route in
                CategoryChartView(route: route)
            }
            .navigationDestination(for: ExploreAllRoute.self) { _ in
                ExploreAllView()
            }
            .navigationDestination(for: SeeAllAppsRoute.self) { route in
                SeeAllAppsView(route: route)
            }
        }
    }

    private func handleTabReselect(_ tab: AppTab) {
        switch tab {
        case .today where !todayPath.isEmpty: todayPath = NavigationPath()
        case .games where !gamesPath.isEmpty: gamesPath = NavigationPath()
        case .apps where !appsPath.isEmpty: appsPath = NavigationPath()
        case .arcade where !arcadePath.isEmpty: arcadePath = NavigationPath()
        case .search where !searchPath.isEmpty: searchPath = NavigationPath()
        default: ActiveScrollViewScroller.scrollToTop()
        }
    }

    private func openAccountSheet() {
        isShowingAccount = true
    }
}

// MARK: - Scroll to top

/// Scrolls the visible vertical scroll view (the current tab's main content) to its top with the
/// native UIKit animation, the same one the status-bar tap and the real App Store use.
@MainActor
enum ActiveScrollViewScroller {
    static func scrollToTop() {
        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene }).flatMap(\.windows).first(where: \.isKeyWindow) else { return }

        var best: (view: UIScrollView, area: CGFloat)?
        func visit(_ view: UIView) {
            if let scroll = view as? UIScrollView, !view.isHidden, view.alpha > 0.01,
               scroll.contentSize.width <= scroll.bounds.width + 1,
               scroll.contentSize.height > scroll.bounds.height {
                let visible = scroll.convert(scroll.bounds, to: window).intersection(window.bounds)
                let area = visible.isNull ? 0 : visible.width * visible.height
                if area > (best?.area ?? 0) { best = (scroll, area) }
            }
            view.subviews.forEach(visit)
        }
        visit(window)

        guard let scroll = best?.view else { return }
        let top = -scroll.adjustedContentInset.top
        guard scroll.contentOffset.y > top + 0.5 else { return }
        scroll.setContentOffset(CGPoint(x: scroll.contentOffset.x, y: top), animated: true)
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
