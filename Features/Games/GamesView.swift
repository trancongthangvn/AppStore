import SwiftUI

/// Dynamic, infinitely scrollable Games tab powered by `StoreSectionRenderer` and `AppStoreDataStore`.
/// Automatically pre-fetches 3 new varied game sections when scrolling within 2 sections of the bottom.
struct GamesView: View {
    var onAccountTap: (() -> Void)? = nil
    var onSelectApp: ((AppItem) -> Void)? = nil
    var onSelectSeeAll: ((SeeAllAppsRoute) -> Void)? = nil

    @Environment(AppStoreDataStore.self) private var dataStore: AppStoreDataStore?
    @State private var selectedEditorial: EditorialItem?

    private var sections: [StoreSection] {
        if let live = dataStore?.gamesSections, !live.isEmpty {
            return live
        }
        return [
            StoreSection(kind: .categoryPills(MockData.gameCategories)),
            StoreSection(kind: .featuredBanners(MockData.gamesFeaturedBanners)),
            StoreSection(kind: .rankedShelf(title: "Top Free Games", subtitle: "Most downloaded", apps: MockData.topFreeGames)),
            StoreSection(kind: .inAppEvents(title: "Events You Might Like", subtitle: "Happening right now", events: MockData.gameInAppEvents)),
            StoreSection(kind: .topCategories(title: "Top Categories", categories: Array(MockData.gameCategories.prefix(6))))
        ]
    }

    private var isInitialLoading: Bool {
        dataStore?.isInitialLoading ?? false
    }

    private var isLoadingMore: Bool {
        dataStore?.isLoadingMoreGames ?? false
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .center) {
                    Text("Trò chơi")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(AppStoreColors.primaryText)

                    Spacer()

                    ProfileAvatarButton(onTap: onAccountTap)
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)

                ForEach(Array(sections.enumerated()), id: \.element.id) { index, section in
                    StoreSectionRenderer(
                        section: section,
                        onSelectApp: { app in
                            onSelectApp?(app)
                        },
                        onSelectEditorial: { editorial in
                            selectedEditorial = editorial
                        },
                        onSeeAll: { title, apps in
                            let showRank: Bool = {
                                if case .rankedShelf = section.kind { return true }
                                return false
                            }()
                            onSelectSeeAll?(SeeAllAppsRoute(title: title, apps: apps, showRank: showRank))
                        },
                        onSelectCategory: { category in
                            onSelectSeeAll?(
                                SeeAllAppsRoute(
                                    title: category.name,
                                    apps: MockData.apps(for: category),
                                    showRank: false
                                )
                            )
                        }
                    )
                    .onAppear {
                        if index >= sections.count - 2 {
                            Task {
                                await dataStore?.loadMoreGamesSections()
                            }
                        }
                    }
                }

                if isLoadingMore {
                    HStack {
                        Spacer()
                        ProgressView()
                            .controlSize(.regular)
                        Spacer()
                    }
                    .padding(.vertical, AppStoreSpacing.md)
                }
            }
            .appStoreShimmer(isLoading: isInitialLoading)
            .padding(.top, AppStoreSpacing.xs)
            .padding(.bottom, AppStoreSpacing.xl)
        }
        .scrollEdgeEffectStyle(.soft, for: .all)
        .background(AppStoreColors.background)
        .toolbarVisibility(.hidden, for: .navigationBar)
        .refreshable {
            await dataStore?.refresh()
        }
        .sheet(item: $selectedEditorial) { editorial in
            EditorialStorySheetView(item: editorial) { app in
                onSelectApp?(app)
            }
        }
    }
}

// MARK: - Previews

private struct GamesPreviewWrapper: View {
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            GamesView(
                onSelectApp: { path.append($0) },
                onSelectSeeAll: { path.append($0) }
            )
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
            .navigationDestination(for: SeeAllAppsRoute.self) { route in
                SeeAllAppsView(route: route)
            }
        }
        .environment(AppDownloadStore())
        .environment(AppStoreDataStore())
    }
}

#Preview("Light Mode") {
    GamesPreviewWrapper()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    GamesPreviewWrapper()
        .preferredColorScheme(.dark)
}
