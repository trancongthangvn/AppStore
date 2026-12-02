import SwiftUI

/// Dynamic, infinitely scrollable Arcade tab pairing the Apple Arcade Hero Banner with
/// `StoreSectionRenderer` and pre-fetching infinite pagination via `AppStoreDataStore`.
struct ArcadeView: View {
    var onAccountTap: (() -> Void)? = nil
    var onSelectApp: ((AppItem) -> Void)? = nil
    var onSelectSeeAll: ((SeeAllAppsRoute) -> Void)? = nil

    @Environment(AppStoreDataStore.self) private var dataStore: AppStoreDataStore?
    @State private var isShowingTrialAlert = false
    @State private var selectedEditorial: EditorialItem?

    private var sections: [StoreSection] {
        if let live = dataStore?.arcadeSections, !live.isEmpty {
            return live
        }
        return [
            StoreSection(kind: .categoryPills(MockData.arcadeCategories)),
            StoreSection(kind: .featuredBanners(MockData.arcadeFeaturedBanners)),
            StoreSection(kind: .rankedShelf(title: "Top Arcade Games", subtitle: "Play offline with zero ads", apps: MockData.arcadeGames)),
            StoreSection(kind: .twoRowShelf(title: "New Releases", subtitle: "Fresh exclusives on Arcade", apps: Array(MockData.arcadeGames.reversed())))
        ]
    }

    private var isInitialLoading: Bool {
        dataStore?.isInitialLoading ?? false
    }

    private var isLoadingMore: Bool {
        dataStore?.isLoadingMoreArcade ?? false
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .center) {
                    Text("Arcade")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(AppStoreColors.primaryText)

                    Spacer()

                    ProfileAvatarButton(onTap: onAccountTap)
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)

                // Hero Banner at top of Arcade tab
                arcadeHeroBanner
                    .scrollTransition(.interactive, axis: .vertical) { content, phase in
                        content
                            .scaleEffect(phase.isIdentity ? 1.0 : 0.98)
                    }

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
                                await dataStore?.loadMoreArcadeSections()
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
        .appStoreSoftScrollEdge()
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
        .alert("Apple Arcade", isPresented: $isShowingTrialAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(
                L10n.text(
                    vi: "Bắt đầu dùng thử miễn phí 1 tháng để chơi hơn 200 tựa game không quảng cáo trên iPhone, iPad, Mac và Apple TV.",
                    en: "Start your 1-month free trial to enjoy 200+ ad-free games across iPhone, iPad, Mac, and Apple TV."
                )
            )
        }
    }

    // MARK: - Arcade Hero Banner

    private var arcadeHeroBanner: some View {
        ZStack(alignment: .bottomLeading) {
            MeshGradient(
                width: 3,
                height: 3,
                points: [
                    [0.0, 0.0], [0.5, 0.0], [1.0, 0.0],
                    [0.0, 0.5], [0.55, 0.45], [1.0, 0.5],
                    [0.0, 1.0], [0.5, 1.0], [1.0, 1.0]
                ],
                colors: [
                    Color(red: 0.14, green: 0.12, blue: 0.24),
                    Color(red: 0.30, green: 0.16, blue: 0.52),
                    Color(red: 0.72, green: 0.16, blue: 0.42),
                    Color(red: 0.12, green: 0.10, blue: 0.20),
                    Color(red: 0.28, green: 0.14, blue: 0.48),
                    Color(red: 0.52, green: 0.12, blue: 0.38),
                    Color.black,
                    Color(red: 0.10, green: 0.08, blue: 0.16),
                    Color(red: 0.18, green: 0.08, blue: 0.24)
                ]
            )

            Image("TabArcadeJoystick")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 112, height: 112)
                .foregroundStyle(.white.opacity(0.16))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(.top, AppStoreSpacing.lg)
                .padding(.trailing, AppStoreSpacing.lg)

            VStack(alignment: .leading, spacing: AppStoreSpacing.xs) {
                HStack(spacing: 6) {
                    Image("TabArcadeJoystick")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 16, height: 16)
                        .foregroundStyle(.white)

                    Text("ARCADE")
                        .appStoreTypography(.eyebrow)
                        .foregroundStyle(.white.opacity(0.9))
                }

                Text(L10n.text(vi: "Hơn 200 trò chơi cực vui.", en: "200+ incredibly fun games."))
                    .appStoreTypography(.editorialTitle)
                    .foregroundStyle(.white)

                Text(L10n.text(vi: "Không quảng cáo. Không mua in-app.", en: "No ads. No in-app purchases."))
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.white.opacity(0.84))

                HStack(spacing: AppStoreSpacing.sm) {
                    Button {
                        isShowingTrialAlert = true
                    } label: {
                        Text(L10n.text(vi: "Chấp nhận ưu đãi", en: "Accept Free Trial"))
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, AppStoreSpacing.lg)
                            .padding(.vertical, 9)
                            .background(AppStoreColors.accent, in: Capsule())
                    }
                    .buttonStyle(.plain)

                    Text(L10n.text(vi: "Miễn phí 1 tháng, sau đó là 179.000 đ/tháng.", en: "1 month free, then $6.99/month."))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.white.opacity(0.75))
                }
                .padding(.top, AppStoreSpacing.xs)
            }
            .padding(AppStoreSpacing.lg)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 268)
        .hairlineSquircle(20)
        .appStoreHorizontalPadding()
    }
}

// MARK: - Previews

private struct ArcadePreviewWrapper: View {
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            ArcadeView(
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
    ArcadePreviewWrapper()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ArcadePreviewWrapper()
        .preferredColorScheme(.dark)
}
