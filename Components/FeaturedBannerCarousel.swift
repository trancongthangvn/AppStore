import SwiftUI

/// Horizontal paging banner carousel at the top of the Apps and Games tabs.
/// Uses iOS 17+ `.scrollTargetBehavior(.viewAligned)` and `.containerRelativeFrame`
/// for smooth card snapping with a subtle peek of the next banner.
struct FeaturedBannerCarousel: View {
    let banners: [FeaturedBannerItem]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 10) {
                ForEach(banners) { banner in
                    NavigationLink(value: banner.app) {
                        FeaturedBannerCard(banner: banner)
                    }
                    .buttonStyle(.plain)
                    .appStoreContextMenu(app: banner.app)
                    .containerRelativeFrame(.horizontal) { length, _ in
                        // `length` already accounts for 40pt horizontal contentMargins -> `length - 8` == `screenWidth - 48`
                        max(length - 8, 280)
                    }
                    .scrollTransition(.interactive, axis: .horizontal) { content, phase in
                        content
                            .scaleEffect(phase.isIdentity ? 1.0 : 0.98)
                            .offset(x: phase.value * -8)
                    }
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .contentMargins(.horizontal, 16, for: .scrollContent)
    }
}

// MARK: - Banner Card

private struct FeaturedBannerCard: View {
    let banner: FeaturedBannerItem

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Divider()
                .padding(.bottom, 2)

            VStack(alignment: .leading, spacing: 1) {
                Text(banner.eyebrow)
                    .appStoreTypography(.eyebrow)
                    .foregroundStyle(AppStoreColors.accent)

                Text(banner.title)
                    .font(.system(size: 22, weight: .regular))
                    .foregroundStyle(AppStoreColors.primaryText)
                    .lineLimit(1)
                    .truncationMode(.tail)

                Text(banner.subtitle)
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(AppStoreColors.secondaryText)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }

            // Artwork container (234pt height, 14pt continuous squircle matching iPhone 12 App Store)
            ZStack(alignment: .bottomLeading) {
                LinearGradient(
                    stops: [
                        .init(color: .clear, location: 0.45),
                        .init(color: .black.opacity(0.58), location: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )

                // Compact frosted bottom app overlay bar
                HStack(spacing: AppStoreSpacing.xs) {
                    AppIconView(app: banner.app, size: 38)

                    VStack(alignment: .leading, spacing: 1) {
                        Text(banner.app.name)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)

                        Text(banner.app.category)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundStyle(.white.opacity(0.82))
                            .lineLimit(1)
                    }

                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 234)
            .background {
                ZStack {
                    bannerFallbackMesh

                    if let heroImageURL = banner.app.screenshotURLs.first ?? banner.app.screenshots.first?.imageURL {
                        CachedAsyncImage(
                            url: heroImageURL,
                            contentMode: .fill,
                            targetSize: CGSize(width: 360, height: 234)
                        ) {
                            bannerFallbackMesh
                        }
                    } else {
                        Image(systemName: banner.app.iconSymbol)
                            .font(.system(size: 92, weight: .semibold))
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(.white.opacity(0.26))
                            .offset(y: -14)
                    }
                }
            }
            .clipped()
            .hairlineSquircle(14)
        }
        .contentShape(Rectangle())
    }

    private var bannerFallbackMesh: some View {
        let baseColors = banner.theme.colors
        let primary = baseColors.first ?? Color(uiColor: .systemBlue)
        let secondary = baseColors.last ?? Color(uiColor: .systemIndigo)

        return MeshGradient(
            width: 3,
            height: 3,
            points: [
                [0.0, 0.0], [0.5, 0.0], [1.0, 0.0],
                [0.0, 0.5], [0.5, 0.5], [1.0, 0.5],
                [0.0, 1.0], [0.5, 1.0], [1.0, 1.0]
            ],
            colors: [
                primary, primary.opacity(0.88), secondary,
                primary.opacity(0.92), secondary.opacity(0.85), primary.opacity(0.8),
                secondary, primary.opacity(0.75), secondary.opacity(0.95)
            ]
        )
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    NavigationStack {
        ScrollView {
            FeaturedBannerCarousel(banners: MockData.appsFeaturedBanners)
                .padding(.vertical, AppStoreSpacing.md)
        }
        .background(AppStoreColors.background)
        .navigationDestination(for: AppItem.self) { app in
            AppDetailView(app: app)
        }
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        ScrollView {
            FeaturedBannerCarousel(banners: MockData.gamesFeaturedBanners)
                .padding(.vertical, AppStoreSpacing.md)
        }
        .background(AppStoreColors.background)
        .navigationDestination(for: AppItem.self) { app in
            AppDetailView(app: app)
        }
    }
    .preferredColorScheme(.dark)
}
