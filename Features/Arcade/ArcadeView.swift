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

    private var arcadeCategoryPills: [(title: String, symbol: String, tint: Color, genre: AppleGenre?)] {
        [
            (L10n.text(vi: "Tất Cả Trò Chơi", en: "All Games"), "square.grid.2x2.fill", Color(red: 0.94, green: 0.34, blue: 0.30), nil),
            (L10n.text(vi: "Mô Phỏng", en: "Simulation"), "cube.fill", Color(red: 0.25, green: 0.72, blue: 0.95), AppleGenreCatalog.gameGenres.first { $0.id == 7015 }),
            (L10n.text(vi: "Thẻ Bài", en: "Card"), "suit.club.fill", Color(uiColor: .systemGray2), AppleGenreCatalog.gameGenres.first { $0.id == 7005 }),
            (L10n.text(vi: "Hành Động", en: "Action"), "flame.fill", Color.orange, AppleGenreCatalog.gameGenres.first { $0.id == 7001 }),
            (L10n.text(vi: "Phiêu Lưu", en: "Adventure"), "map.fill", Color.green, AppleGenreCatalog.gameGenres.first { $0.id == 7002 }),
            (L10n.text(vi: "Đố Vui", en: "Puzzle"), "puzzlepiece.extension.fill", Color.purple, AppleGenreCatalog.gameGenres.first { $0.id == 7012 }),
            (L10n.text(vi: "Đua Xe", en: "Racing"), "flag.checkered", Color.indigo, AppleGenreCatalog.gameGenres.first { $0.id == 7013 }),
            (L10n.text(vi: "Thể Thao", en: "Sports"), "sportscourt.fill", Color.teal, AppleGenreCatalog.gameGenres.first { $0.id == 7016 })
        ]
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 20) {
                // 1. Full-bleed Edge-to-Edge Apple Arcade Hero (behind status bar, floating avatar)
                arcadeHeroHeader
                    .unredacted()

                // 2. Arcade Category Pill Strip ("Tất Cả Trò Chơi", "Mô Phỏng", "Thẻ Bài"...)
                arcadeCategoryPillStrip
                    .unredacted()

                // 3. Top Trò Chơi Arcade + Dynamic Sections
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
                                    apps: dataStore?.arcadeGames ?? MockData.arcadeGames,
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
            .padding(.bottom, AppStoreSpacing.xl)
        }
        .ignoresSafeArea(edges: .top)
        .scrollIndicators(.hidden)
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

    // MARK: - 1:1 Authentic iOS 18 Full-Bleed Apple Arcade Hero

    private var arcadeHeroHeader: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .topTrailing) {
                Image("ArcadeHeroArtwork")
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 360)
                    .clipped()
                    .overlay(alignment: .bottom) {
                        LinearGradient(
                            stops: [
                                .init(color: .clear, location: 0.65),
                                .init(color: AppStoreColors.background.opacity(0.65), location: 0.88),
                                .init(color: AppStoreColors.background, location: 1.0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .allowsHitTesting(false)
                    }

                ProfileAvatarButton(onTap: onAccountTap)
                    .padding(.top, 56)
                    .padding(.trailing, 18)
                    .zIndex(2)
            }

            // Centered Arcade Lockup + Tagline + Wide Blue CTA + Pricing Caption
            VStack(spacing: 12) {
                HStack(spacing: 3) {
                    Image(systemName: "apple.logo")
                        .font(.system(size: 19, weight: .semibold))
                    Text("Arcade")
                        .font(.system(size: 21, weight: .semibold))
                        .tracking(-0.3)
                }
                .foregroundStyle(AppStoreColors.primaryText)

                Text(
                    L10n.text(
                        vi: "Không có mua in-app. Không\ncó quảng cáo. Chỉ có niềm vui.",
                        en: "No In-App Purchases. No Ads.\nJust Fun."
                    )
                )
                .font(.system(size: 26, weight: .bold))
                .tracking(-0.3)
                .multilineTextAlignment(.center)
                .foregroundStyle(AppStoreColors.primaryText)
                .padding(.horizontal, 20)

                Button {
                    isShowingTrialAlert = true
                } label: {
                    Text(L10n.text(vi: "Chấp nhận ưu đãi", en: "Accept Free Trial"))
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: 274)
                        .frame(height: 50)
                        .background(
                            AppStoreColors.accent,
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                        )
                }
                .buttonStyle(.plain)
                .padding(.top, 6)

                Text(
                    L10n.text(
                        vi: "Miễn phí 1 tháng, sau đó là 179.000 đ/tháng.",
                        en: "1 month free, then $6.99/month."
                    )
                )
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(AppStoreColors.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.top, 2)
            }
            .padding(.top, 2)
            .padding(.bottom, 6)
        }
    }

    // MARK: - Horizontal Arcade Category Pill Strip

    private var arcadeCategoryPillStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(arcadeCategoryPills, id: \.title) { pill in
                    Button {
                        let games = dataStore?.arcadeGames ?? MockData.arcadeGames
                        onSelectSeeAll?(
                            SeeAllAppsRoute(
                                title: pill.title,
                                apps: games,
                                showRank: pill.genre == nil
                            )
                        )
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: pill.symbol)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(pill.tint)

                            Text(pill.title)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(AppStoreColors.primaryText)
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 14)
                        .frame(height: 40)
                        .background(
                            AppStoreColors.secondaryBackground,
                            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, AppStoreSpacing.horizontalPadding)
        }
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
