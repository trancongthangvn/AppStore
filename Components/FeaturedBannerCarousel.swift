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
                    FeaturedBannerCard(banner: banner)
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

struct FeaturedBannerCard: View {
    let banner: FeaturedBannerItem

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Divider()
                .padding(.bottom, 2)

            NavigationLink(value: banner.app) {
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
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            // Artwork container (234pt height, 14pt continuous squircle matching iPhone 12 App Store)
            ZStack(alignment: .bottomLeading) {
                NavigationLink(value: banner.app) {
                    LinearGradient(
                        stops: [
                            .init(color: .clear, location: 0.45),
                            .init(color: .black.opacity(0.58), location: 1.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                // Compact frosted bottom app overlay bar with isolated GetButton (matching Frame 08)
                HStack(spacing: AppStoreSpacing.xs) {
                    NavigationLink(value: banner.app) {
                        HStack(spacing: AppStoreSpacing.xs) {
                            AppIconView(app: banner.app, size: 40)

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
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    GetButton(
                        app: banner.app,
                        style: .onDark,
                        showIAPCaption: true
                    )
                    .layoutPriority(1)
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

                    if let localHeroName = banner.app.localScreenshotNames.first(where: { !$0.isEmpty && UIImage(named: $0) != nil }),
                       let localHero = UIImage(named: localHeroName) {
                        Color.clear
                            .overlay {
                                Image(uiImage: localHero)
                                    .resizable()
                                    .scaledToFill()
                            }
                            .clipped()
                    } else if let heroImageURL = Self.preferredBannerURL(for: banner.app) {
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

                    // Animated App Preview replaces the static banner once its first frame is ready.
                    AppPreviewVideoLayer(app: banner.app)
                }
            }
            .clipped()
            .hairlineSquircle(14)
        }
        .contentShape(Rectangle())
    }

    /// mzstatic names encode size (`/392x696bb.jpg`): prefer a landscape shot so white portrait screenshots don't wash the banner out.
    static func preferredBannerURL(for app: AppItem) -> URL? {
        let urls = app.screenshotURLs + app.screenshots.compactMap(\.imageURL)
        for url in urls {
            let parts = url.lastPathComponent.split(separator: ".").first?.dropLast(2).split(separator: "x")
            if let parts, parts.count == 2, let w = Double(parts[0]), let h = Double(parts[1]), w > h { return url }
        }
        return urls.first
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
