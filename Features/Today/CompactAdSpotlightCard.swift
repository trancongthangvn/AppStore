import SwiftUI

/// Compact 186pt App Spotlight / Ad card placed directly below the first Today Hero card.
/// Features a `-12°` rotated 3-screenshot blurred collage background, rich color wash gradient,
/// centered 76×76pt `AppIconView`, `"Quảng cáo"` pill badge, and an isolated on-dark `GetButton`.
struct CompactAdSpotlightCard: View {
    let app: AppItem
    let onSelectApp: (AppItem) -> Void

    private var collageURLs: [URL] {
        let urls = app.screenshotURLs
        if urls.count >= 3 {
            return Array(urls.prefix(3))
        }
        if let first = urls.first {
            return [first, first, first]
        }
        return []
    }

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Button {
                onSelectApp(app)
            } label: {
                ZStack {
                    Color.clear

                    VStack {
                        AppIconView(app: app, size: TodayPixelSpec.compactAdIconSize)
                            .shadow(color: .black.opacity(0.32), radius: 14, y: 6)
                            .padding(.top, 14)
                        Spacer(minLength: 0)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: TodayPixelSpec.compactAdHeight)
                .background {
                    collageBackground
                }
                .clipped()
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            // Bottom info + GetButton row
            HStack(alignment: .bottom, spacing: AppStoreSpacing.sm) {
                Button {
                    onSelectApp(app)
                } label: {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(app.name)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .truncationMode(.tail)

                        HStack(spacing: 6) {
                            Text(L10n.text(vi: "Quảng cáo", en: "Ad"))
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(
                                    Color.white.opacity(0.25),
                                    in: RoundedRectangle(cornerRadius: 5, style: .continuous)
                                )

                            Text(app.category)
                                .font(.system(size: 13, weight: .regular))
                                .foregroundStyle(.white.opacity(0.82))
                                .lineLimit(1)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                GetButton(
                    app: app,
                    style: .onDark,
                    showIAPCaption: true
                )
                .layoutPriority(1)
            }
            .padding(.horizontal, TodayPixelSpec.compactAdHorizontalPadding)
            .padding(.bottom, TodayPixelSpec.compactAdBottomPadding)
        }
        .frame(height: TodayPixelSpec.compactAdHeight)
        .squircle(TodayPixelSpec.cardCornerRadius)
        .appStoreContextMenu(app: app) {
            onSelectApp(app)
        }
    }

    private var collageBackground: some View {
        let primaryTint = app.iconStyle.colors.first ?? Color(uiColor: .systemBlue)
        let deepTint = app.iconStyle.colors.last ?? Color(uiColor: .systemTeal)

        return ZStack {
            app.iconStyle.gradient

            // 3-screenshot rotated collage (`-12°`) with soft `2pt` blur
            if !collageURLs.isEmpty {
                HStack(spacing: 8) {
                    ForEach(Array(collageURLs.enumerated()), id: \.offset) { _, url in
                        CachedAsyncImage(
                            url: url,
                            contentMode: .fill,
                            targetSize: CGSize(width: 140, height: 220)
                        ) {
                            app.iconStyle.gradient
                        }
                        .frame(width: 132, height: 236)
                        .clipShape(.rect(cornerRadius: 12, style: .continuous))
                    }
                }
                .rotationEffect(.degrees(TodayPixelSpec.compactAdCollageRotation))
                .blur(radius: TodayPixelSpec.compactAdCollageBlur)
                .opacity(0.55)
            }

            // Rich adaptive color wash darkening cleanly toward the bottom for crisp white text
            LinearGradient(
                stops: [
                    .init(color: primaryTint.opacity(0.45), location: 0.0),
                    .init(color: deepTint.opacity(0.68), location: 0.55),
                    .init(color: Color.black.opacity(0.82), location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    CompactAdSpotlightCard(app: MockData.aetherfall) { _ in }
        .padding(.horizontal, TodayPixelSpec.horizontalPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppStoreColors.background)
        .environment(AppDownloadStore())
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    CompactAdSpotlightCard(app: MockData.aetherfall) { _ in }
        .padding(.horizontal, TodayPixelSpec.horizontalPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppStoreColors.background)
        .environment(AppDownloadStore())
        .preferredColorScheme(.dark)
}
