import SwiftUI

/// Dynamic, infinitely scrollable Arcade tab pairing the Apple Arcade Hero Banner with
/// `StoreSectionRenderer` and pre-fetching infinite pagination via `StoreManager`.
struct ArcadeView: View {
    var onAccountTap: (() -> Void)? = nil
    var onSelectApp: ((AppItem) -> Void)? = nil
    var onSelectSeeAll: ((SeeAllAppsRoute) -> Void)? = nil
    var onSelectGenre: ((AppleGenre) -> Void)? = nil

    @Environment(StoreManager.self) private var storeManager: StoreManager?
    @State private var isShowingTrialAlert = false
    @State private var scrollOffset: CGFloat = 0
    @State private var selectedEditorial: EditorialItem?

    private var sections: [StoreSection] {
        if let live = storeManager?.arcadeSections, !live.isEmpty {
            return live + (storeManager?.moreShelves[.arcade] ?? [])
        }
        return [
            StoreSection(kind: .featuredBanners(MockData.arcadeFeaturedBanners)),
            StoreSection(kind: .rankedShelf(title: "Top Arcade Games", subtitle: "Play offline with zero ads", apps: MockData.arcadeGames)),
            StoreSection(kind: .twoRowShelf(title: "New Releases", subtitle: "Fresh exclusives on Arcade", apps: Array(MockData.arcadeGames.reversed())))
        ]
    }

    private var isInitialLoading: Bool {
        storeManager?.isInitialLoading ?? false
    }

    private var arcadeCategoryPills: [(title: String, symbol: String, tint: Color, genre: AppleGenre?)] {
        [
            (L10n.text(vi: "Tất Cả Trò Chơi", en: "All Games"), "square.grid.2x2.fill", Color(red: 0.94, green: 0.34, blue: 0.30), nil),
            (L10n.text(vi: "Mô Phỏng", en: "Simulation"), "cube.fill", Color(red: 0.25, green: 0.72, blue: 0.95), AppleGenreCatalog.genre(for: 7015)),
            (L10n.text(vi: "Thẻ Bài", en: "Card"), "suit.club.fill", Color(uiColor: .systemGray2), AppleGenreCatalog.genre(for: 7005)),
            (L10n.text(vi: "Hành Động", en: "Action"), "flame.fill", Color.orange, AppleGenreCatalog.genre(for: 7001)),
            (L10n.text(vi: "Phiêu Lưu", en: "Adventure"), "map.fill", Color.green, AppleGenreCatalog.genre(for: 7002)),
            (L10n.text(vi: "Đố Vui", en: "Puzzle"), "puzzlepiece.extension.fill", Color.purple, AppleGenreCatalog.genre(for: 7012)),
            (L10n.text(vi: "Đua Xe", en: "Racing"), "flag.checkered", Color.indigo, AppleGenreCatalog.genre(for: 7013)),
            (L10n.text(vi: "Thể Thao", en: "Sports"), "sportscourt.fill", Color.teal, AppleGenreCatalog.genre(for: 7016))
        ]
    }

    private var arcadeStickyBar: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 4) {
                    Image(systemName: "apple.logo")
                    Text("Arcade")
                }
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(AppStoreColors.primaryText)
                Text(L10n.text(vi: "Miễn phí 1 tháng, sau đó là 179.000 đ/tháng.", en: "1 month free, then 179,000 VND/month."))
                    .font(.system(size: 11))
                    .foregroundStyle(AppStoreColors.secondaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Spacer(minLength: 8)
            Button {
                isShowingTrialAlert = true
            } label: {
                Text(L10n.text(vi: "Chấp nhận ưu đãi", en: "Accept Offer"))
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(AppStoreColors.accent, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial, ignoresSafeAreaEdges: .top)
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
                    if index == 4 { arcadeCategoryShelf }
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
                        }
                    )
                }

                Color.clear.frame(height: 1)
                    .onAppear { storeManager?.loadMoreShelves(.arcade) }

                StoreFooterView(kind: .arcade)

            }
            .appStoreShimmer(isLoading: isInitialLoading)
            .padding(.bottom, AppStoreSpacing.xl)
        }
        .ignoresSafeArea(edges: .top)
        .scrollIndicators(.hidden)
        .appStoreSoftScrollEdge()
        .statusBarScrim(offset: $scrollOffset)
        .overlay(alignment: .top) {
            if scrollOffset > 340 {
                arcadeStickyBar
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.smooth(duration: 0.25), value: scrollOffset > 340)
        .background(AppStoreColors.background)
        .navigationTitle("Arcade")
        .toolbarVisibility(.hidden, for: .navigationBar)
        .refreshable {
            await storeManager?.refresh()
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

    // MARK: - "Danh mục" shelf: 2-row horizontal grid of glossy genre tiles (as in the original Arcade tab)

    private var arcadeCategoryShelf: some View {
        let order = ["Chiến Thuật", "Giải Đố", "Hành Động", "Thẻ Bài", "Phổ Thông", "Gia Đình", "Thể Thao", "Phiêu Lưu"]
        let all = ExploreAllView.gameList
        let tiles = order.compactMap { name in all.first { $0.0 == name } }
        let columns = stride(from: 0, to: tiles.count, by: 2).map { Array(tiles[$0..<min($0 + 2, tiles.count)]) }
        return VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            Text(L10n.text(vi: "Danh mục", en: "Categories"))
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(AppStoreColors.primaryText)
                .appStoreHorizontalPadding()
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 10) {
                    ForEach(Array(columns.enumerated()), id: \.offset) { _, col in
                        VStack(spacing: 10) {
                            ForEach(col, id: \.0) { tile in
                                Button {
                                    if let genre = AppleGenreCatalog.genre(for: tile.1) { onSelectGenre?(genre) }
                                } label: {
                                    ExploreTileCard(title: tile.0, colors: tile.3.colors, artwork: tile.2)
                                        .frame(width: 186)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, AppStoreSpacing.horizontalPadding)
            }
        }
    }

    // MARK: - Horizontal Arcade Category Pill Strip

    private var arcadeCategoryPillStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(Array(arcadeCategoryPills.enumerated()), id: \.element.title) { index, pill in
                    Button {
                        if let genre = pill.genre {
                            onSelectGenre?(genre)
                            return
                        }
                        let games = storeManager?.arcadeGames ?? MockData.arcadeGames
                        onSelectSeeAll?(
                            SeeAllAppsRoute(
                                title: pill.title,
                                apps: games,
                                showRank: index == 0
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
        .environment(StoreManager())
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
