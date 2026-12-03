import SwiftUI
import UIKit

/// Horizontal snapping spotlight carousel where each card pairs an `AppRowView` header
/// (with isolated `GetButton`) above a 3-column strip of real `CachedAsyncImage` screenshots.
struct ScreenshotSpotlightCarousel: View {
    let apps: [AppItem]
    var onSelectApp: ((AppItem) -> Void)? = nil

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: AppStoreSpacing.sm) {
                ForEach(apps) { app in
                    ScreenshotSpotlightCard(app: app, onSelectApp: onSelectApp)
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

// MARK: - Spotlight Card

private struct ScreenshotSpotlightCard: View {
    let app: AppItem
    let onSelectApp: ((AppItem) -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            AppRowView(
                app: app,
                rank: nil,
                iconSize: .medium,
                titleLineLimit: 1,
                showDivider: false,
                showIAPCaption: false,
                buttonStyle: .tinted,
                onSelect: onSelectApp.map { callback in
                    { callback(app) }
                }
            )

            // 3-screenshot strip cleanly separated from GetButton
            if let onSelectApp {
                Button {
                    onSelectApp(app)
                } label: {
                    screenshotsRow
                }
                .buttonStyle(.plain)
            } else {
                NavigationLink(value: app) {
                    screenshotsRow
                }
                .buttonStyle(.plain)
            }
        }
        .padding(AppStoreSpacing.md)
        .background(AppStoreColors.secondaryBackground)
        .hairlineSquircle(16)
        .appStoreContextMenu(
            app: app,
            onOpenDetail: onSelectApp.map { callback in
                { callback(app) }
            }
        )
    }

    private var validLocalScreenshots: [UIImage] {
        app.localScreenshotNames.compactMap { name in
            guard !name.isEmpty else { return nil }
            return UIImage(named: name)
        }
    }

    private var screenshotsRow: some View {
        HStack(spacing: AppStoreSpacing.xs) {
            if !validLocalScreenshots.isEmpty {
                ForEach(Array(validLocalScreenshots.prefix(3).enumerated()), id: \.offset) { _, uiImage in
                    Color.clear
                        .overlay {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 184)
                        .clipped()
                        .hairlineSquircle(10, borderColor: Color.primary.opacity(0.1), lineWidth: 0.5)
                }
            } else if !app.screenshotURLs.isEmpty {
                ForEach(Array(app.screenshotURLs.prefix(3).enumerated()), id: \.offset) { _, url in
                    CachedAsyncImage(
                        url: url,
                        contentMode: .fill,
                        targetSize: CGSize(width: 180, height: 220)
                    ) {
                        Color(uiColor: .tertiarySystemFill)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 184)
                    .clipped()
                    .hairlineSquircle(10, borderColor: Color.primary.opacity(0.1), lineWidth: 0.5)
                }
            } else {
                ForEach(Array(app.screenshots.prefix(3))) { screenshot in
                    spotlightFallbackTile(screenshot)
                }
            }
        }
        .contentShape(Rectangle())
    }

    private func spotlightFallbackTile(_ screenshot: ScreenshotMock) -> some View {
        Group {
            if let imageURL = screenshot.imageURL {
                CachedAsyncImage(url: imageURL, contentMode: .fill) {
                    fallbackGradientTile(screenshot)
                }
            } else {
                fallbackGradientTile(screenshot)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 184)
        .clipped()
        .hairlineSquircle(10, borderColor: Color.primary.opacity(0.1), lineWidth: 0.5)
    }

    private func fallbackGradientTile(_ screenshot: ScreenshotMock) -> some View {
        ZStack {
            screenshot.theme.gradient

            VStack(spacing: AppStoreSpacing.xs) {
                Image(systemName: screenshot.sfSymbol)
                    .font(.system(size: 26, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(screenshot.theme.foregroundColor)

                Text(screenshot.title)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(screenshot.theme.foregroundColor)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.horizontal, AppStoreSpacing.xxs)
            }
        }
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    NavigationStack {
        ScrollView {
            ScreenshotSpotlightCarousel(apps: Array(MockData.allApps.prefix(4)))
                .padding(.vertical, AppStoreSpacing.md)
        }
        .background(AppStoreColors.background)
        .navigationDestination(for: AppItem.self) { app in
            AppDetailView(app: app)
        }
    }
    .environment(AppDownloadStore())
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        ScrollView {
            ScreenshotSpotlightCarousel(apps: Array(MockData.allApps.prefix(4)))
                .padding(.vertical, AppStoreSpacing.md)
        }
        .background(AppStoreColors.background)
        .navigationDestination(for: AppItem.self) { app in
            AppDetailView(app: app)
        }
    }
    .environment(AppDownloadStore())
    .preferredColorScheme(.dark)
}
