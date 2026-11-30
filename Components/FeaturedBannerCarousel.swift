import SwiftUI

/// Horizontal paging banner carousel at the top of the Apps and Games tabs.
/// Uses iOS 17+ `.scrollTargetBehavior(.viewAligned)` and `.containerRelativeFrame`
/// for smooth card snapping with a subtle peek of the next banner.
struct FeaturedBannerCarousel: View {
    let banners: [FeaturedBannerItem]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: AppStoreSpacing.sm) {
                ForEach(banners) { banner in
                    NavigationLink(value: banner.app) {
                        FeaturedBannerCard(banner: banner)
                    }
                    .buttonStyle(.plain)
                    .containerRelativeFrame(.horizontal) { length, _ in
                        // `length` already accounts for 40pt horizontal contentMargins -> `length - 8` == `screenWidth - 48`
                        max(length - 8, 280)
                    }
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .contentMargins(.horizontal, AppStoreSpacing.horizontalPadding, for: .scrollContent)
    }
}

// MARK: - Banner Card

private struct FeaturedBannerCard: View {
    let banner: FeaturedBannerItem

    var body: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.xs) {
            Divider()
                .padding(.bottom, AppStoreSpacing.xxs)

            VStack(alignment: .leading, spacing: 2) {
                Text(banner.eyebrow)
                    .appStoreTypography(.eyebrow)
                    .foregroundStyle(AppStoreColors.accent)

                Text(banner.title)
                    .font(.system(size: 21, weight: .regular))
                    .foregroundStyle(AppStoreColors.primaryText)
                    .lineLimit(1)
                    .truncationMode(.tail)

                Text(banner.subtitle)
                    .font(.system(size: 18, weight: .regular))
                    .foregroundStyle(AppStoreColors.secondaryText)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }

            // Artwork container
            ZStack(alignment: .bottomLeading) {
                banner.theme.gradient

                // Decorative centered symbol
                Image(systemName: banner.app.iconSymbol)
                    .font(.system(size: 92, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(.white.opacity(0.26))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .offset(y: -14)

                // Subtle bottom scrim for caption contrast
                LinearGradient(
                    stops: [
                        .init(color: .clear, location: 0.45),
                        .init(color: .black.opacity(0.52), location: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )

                // Bottom-left app badge
                HStack(spacing: AppStoreSpacing.xs) {
                    AppIconView(app: banner.app, size: .small)

                    VStack(alignment: .leading, spacing: 1) {
                        Text(banner.app.category.uppercased())
                            .font(.system(size: 10, weight: .semibold))
                            .tracking(0.6)
                            .foregroundStyle(.white.opacity(0.78))

                        Text(banner.app.developer)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                    }
                }
                .padding(AppStoreSpacing.md)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 216)
            .hairlineSquircle(AppStoreRadius.featuredBanner)
        }
        .contentShape(Rectangle())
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
