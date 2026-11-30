import SwiftUI

/// Full App Store Arcade tab featuring a sleek dark Apple Arcade hero banner,
/// Arcade-specific category pills, featured Arcade banners, Top Arcade Games,
/// New Releases, and the bottom App Store footer.
struct ArcadeView: View {
    var onAccountTap: (() -> Void)? = nil
    var onSelectSeeAll: ((SeeAllAppsRoute) -> Void)? = nil

    @State private var isShowingTrialAlert = false

    private var newReleases: [AppItem] {
        Array(MockData.arcadeGames.reversed())
    }

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 28) {
            // 1. Apple Arcade Hero Banner (20pt squircle, dark luxurious gradient)
            arcadeHeroBanner

            // 2. Arcade Category Pills
            CategoryPillsBar(categories: MockData.arcadeCategories)

            // 3. Featured Arcade Banners
            FeaturedBannerCarousel(banners: MockData.arcadeFeaturedBanners)

            // 4. Top Arcade Games
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                SectionHeaderView(
                    title: "Top Arcade Games",
                    subtitle: "Play offline with zero ads",
                    onAction: {
                        onSelectSeeAll?(
                            SeeAllAppsRoute(
                                title: "Top Arcade Games",
                                apps: MockData.arcadeGames,
                                showRank: true
                            )
                        )
                    }
                )

                AppShelfColumnCarousel(
                    apps: MockData.arcadeGames,
                    showRank: true
                )
            }

            // 5. New Releases
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                SectionHeaderView(
                    title: "New Releases",
                    subtitle: "Fresh exclusives included with Arcade",
                    onAction: {
                        onSelectSeeAll?(
                            SeeAllAppsRoute(
                                title: "New Releases",
                                apps: newReleases,
                                showRank: false
                            )
                        )
                    }
                )

                AppShelfColumnCarousel(
                    apps: newReleases,
                    showRank: false
                )
            }

            // 6. Footer (without Quick Links)
            AppStoreFooterSection(showQuickLinks: false)
        }
        .padding(.top, AppStoreSpacing.xs)
        .appStoreScrollHeader(
            title: "Arcade",
            onTapAvatar: onAccountTap
        )
        .alert("Apple Arcade", isPresented: $isShowingTrialAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Start your 1-month free trial to enjoy 200+ ad-free games across iPhone, iPad, Mac, and Apple TV.")
        }
    }

    // MARK: - Arcade Hero Banner

    private var arcadeHeroBanner: some View {
        ZStack(alignment: .bottomLeading) {
            // Deep luxurious dark slate-to-indigo gradient
            LinearGradient(
                colors: [
                    Color(uiColor: .darkGray).opacity(0.95),
                    Color.indigo.opacity(0.72),
                    Color.black
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Subtle ambient highlight glow
            RadialGradient(
                colors: [Color.pink.opacity(0.28), Color.clear],
                center: .topTrailing,
                startRadius: 10,
                endRadius: 210
            )

            // Decorative Arcade emblem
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

                Text("200+ incredibly fun games.")
                    .appStoreTypography(.editorialTitle)
                    .foregroundStyle(.white)

                Text("No ads. No in-app purchases.")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.white.opacity(0.84))

                HStack(spacing: AppStoreSpacing.sm) {
                    Button {
                        isShowingTrialAlert = true
                    } label: {
                        Text("Try It Free")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.black)
                            .padding(.horizontal, AppStoreSpacing.lg)
                            .padding(.vertical, 9)
                            .background(.white, in: Capsule())
                    }
                    .buttonStyle(.plain)

                    Text("1 month free, then $6.99/mo")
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
            ArcadeView(onSelectSeeAll: { route in
                path.append(route)
            })
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
            .navigationDestination(for: SeeAllAppsRoute.self) { route in
                SeeAllAppsView(route: route)
            }
        }
        .environment(AppDownloadStore())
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
