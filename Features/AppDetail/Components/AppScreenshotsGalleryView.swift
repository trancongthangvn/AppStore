import SwiftUI
import UIKit

/// Horizontal snapping preview screenshot gallery rendering local Asset Catalog screenshots first
/// (for Custom Apps), then real App Store screenshots via `CachedAsyncImage`, in standard iPhone
/// proportions (`230 × 498pt`, 18pt continuous squircle, 0.5pt hairline border), an iPhone device
/// indicator, and an iOS 26 Zoom Transition full-screen viewer supporting pinch-to-zoom.
struct AppScreenshotsGalleryView: View {
    let localScreenshotNames: [String]
    let screenshotURLs: [URL]
    let fallbackScreenshots: [ScreenshotMock]
    /// App whose App Preview video (if any) leads the gallery, like the App Store.
    let previewVideoApp: AppItem?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var previewVideoURL: URL?
    @Namespace private var screenshotNamespace
    @Environment(\.displayScale) private var displayScale
    @State private var selectedScreenshotIndex: Int?
    @State private var detectedLandscape: Bool?

    private static let hdTargetSize = CGSize(width: 344, height: 498)
    private static let portraitCardSize = CGSize(width: 230, height: 498)
    private static let landscapeCardSize = CGSize(width: 344, height: 194)

    init(
        localScreenshotNames: [String] = [],
        screenshotURLs: [URL] = [],
        screenshots: [ScreenshotMock],
        previewVideoApp: AppItem? = nil
    ) {
        self.previewVideoApp = previewVideoApp
        self.localScreenshotNames = localScreenshotNames
        self.screenshotURLs = screenshotURLs
        self.fallbackScreenshots = screenshots
    }

    private var validLocalImages: [UIImage] {
        localScreenshotNames.compactMap { name in
            guard !name.isEmpty else { return nil }
            return UIImage(named: name)
        }
    }

    private var hasLocalImages: Bool {
        !validLocalImages.isEmpty
    }

    private var hasRealURLs: Bool {
        !screenshotURLs.isEmpty
    }

    private var resolvedCardSize: CGSize {
        if let firstLocal = validLocalImages.first {
            return firstLocal.size.width > firstLocal.size.height * 1.15
                ? Self.landscapeCardSize
                : Self.portraitCardSize
        }
        if let detectedLandscape {
            return detectedLandscape ? Self.landscapeCardSize : Self.portraitCardSize
        }
        if let firstURL = screenshotURLs.first,
           let cached = ImageCache.shared.cachedMemoryImage(for: firstURL) {
            return cached.size.width > cached.size.height * 1.15
                ? Self.landscapeCardSize
                : Self.portraitCardSize
        }
        return Self.portraitCardSize
    }

    private struct SelectedIndexItem: Identifiable {
        let id: Int
    }

    private var presentedIndex: Binding<SelectedIndexItem?> {
        Binding(
            get: { selectedScreenshotIndex.map(SelectedIndexItem.init(id:)) },
            set: { selectedScreenshotIndex = $0?.id }
        )
    }

    var body: some View {
        let cardSize = resolvedCardSize

        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            Text(L10n.text(vi: "Xem trước", en: "Preview"))
                .appStoreTypography(.sectionTitle)
                .foregroundStyle(AppStoreColors.primaryText)
                .appStoreHorizontalPadding()

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: AppStoreSpacing.sm) {
                    if hasLocalImages {
                        ForEach(Array(validLocalImages.enumerated()), id: \.offset) { index, uiImage in
                            Button {
                                selectedScreenshotIndex = index
                            } label: {
                                LocalScreenshotCard(uiImage: uiImage)
                                    .frame(width: cardSize.width, height: cardSize.height)
                                    .matchedTransitionSource(id: index, in: screenshotNamespace)
                            }
                            .buttonStyle(.plain)
                        }
                    } else if hasRealURLs {
                        if let previewVideoURL, let poster = screenshotURLs.first {
                            ZStack {
                                RealScreenshotCard(url: poster, contentMode: .fill, targetSize: Self.hdTargetSize)
                                AppPreviewVideoPlayer(url: previewVideoURL)
                            }
                            .frame(width: cardSize.width, height: cardSize.height)
                            .clipShape(.rect(cornerRadius: 18, style: .continuous))
                            .transition(.opacity)
                        }

                        ForEach(Array(screenshotURLs.enumerated()), id: \.offset) { index, url in
                            Button {
                                selectedScreenshotIndex = index
                            } label: {
                                RealScreenshotCard(
                                    url: url,
                                    contentMode: .fill,
                                    targetSize: Self.hdTargetSize
                                )
                                .frame(width: cardSize.width, height: cardSize.height)
                                .matchedTransitionSource(id: index, in: screenshotNamespace)
                            }
                            .buttonStyle(.plain)
                        }
                    } else {
                        ForEach(Array(fallbackScreenshots.enumerated()), id: \.element.id) { index, screenshot in
                            Button {
                                selectedScreenshotIndex = index
                            } label: {
                                ScreenshotMockCard(screenshot: screenshot)
                                    .frame(width: Self.portraitCardSize.width, height: Self.portraitCardSize.height)
                                    .matchedTransitionSource(id: index, in: screenshotNamespace)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .contentMargins(.horizontal, AppStoreSpacing.horizontalPadding, for: .scrollContent)
            .animation(.easeOut(duration: 0.2), value: detectedLandscape)
            .animation(.easeOut(duration: 0.25), value: previewVideoURL)
            .task(id: previewVideoApp?.trackId) {
                guard let app = previewVideoApp,
                      !app.isCustomApp,
                      let trackId = app.trackId,
                      hasRealURLs,
                      AppPreviewVideoPolicy.isAutoplayAllowed(reduceMotion: reduceMotion) else {
                    previewVideoURL = nil
                    return
                }
                previewVideoURL = await AppPreviewVideoService.shared.videoURL(trackId: trackId, storeURL: app.storeURL)
            }
            .task(id: screenshotURLs.first) {
                guard let firstURL = screenshotURLs.first, !hasLocalImages else {
                    detectedLandscape = nil
                    return
                }
                if let cached = ImageCache.shared.cachedMemoryImage(for: firstURL) {
                    detectedLandscape = cached.size.width > cached.size.height * 1.15
                    return
                }
                if let loaded = await ImageCache.shared.image(for: firstURL), !Task.isCancelled {
                    detectedLandscape = loaded.size.width > loaded.size.height * 1.15
                }
            }

            // Authentic App Store device caption below preview gallery
            HStack(spacing: 6) {
                Image(systemName: "iphone")
                    .font(.system(size: 13, weight: .semibold))
                Text("iPhone")
                    .font(.system(size: 13, weight: .semibold))
            }
            .foregroundStyle(AppStoreColors.secondaryText)
            .appStoreHorizontalPadding()
            .padding(.top, 2)
        }
        .fullScreenCover(item: presentedIndex) { selection in
            ScreenshotFullScreenViewer(
                localImages: validLocalImages,
                screenshotURLs: screenshotURLs,
                fallbackScreenshots: fallbackScreenshots,
                initialIndex: selection.id
            )
            .navigationTransition(.zoom(sourceID: selection.id, in: screenshotNamespace))
        }
    }
}

// MARK: - Local Asset Screenshot Card

private struct LocalScreenshotCard: View {
    let uiImage: UIImage

    var body: some View {
        Color.clear
            .overlay {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            }
            .clipped()
            .hairlineSquircle(18, borderColor: Color.primary.opacity(0.1), lineWidth: 0.5)
    }
}

// MARK: - Real Remote Screenshot Card

private struct RealScreenshotCard: View {
    let url: URL
    let contentMode: ContentMode
    var targetSize: CGSize = CGSize(width: 344, height: 498)

    var body: some View {
        CachedAsyncImage(
            url: url,
            contentMode: contentMode,
            targetSize: targetSize
        ) {
            Color(uiColor: .tertiarySystemFill)
        }
        .clipped()
        .hairlineSquircle(18, borderColor: Color.primary.opacity(0.1), lineWidth: 0.5)
    }
}

// MARK: - Mock Fallback Screenshot Card

private struct ScreenshotMockCard: View {
    let screenshot: ScreenshotMock

    var body: some View {
        Group {
            if let imageURL = screenshot.imageURL {
                RealScreenshotCard(url: imageURL, contentMode: .fill)
            } else {
                fallbackCard
                    .hairlineSquircle(18, borderColor: Color.primary.opacity(0.1), lineWidth: 0.5)
            }
        }
    }

    private var fallbackCard: some View {
        ZStack {
            screenshot.theme.gradient

            VStack(spacing: AppStoreSpacing.md) {
                Spacer(minLength: AppStoreSpacing.md)

                Capsule()
                    .fill(screenshot.theme.foregroundColor.opacity(0.22))
                    .frame(width: 64, height: 18)

                Spacer()

                ZStack {
                    Circle()
                        .fill(screenshot.theme.foregroundColor.opacity(0.14))
                        .frame(width: 108, height: 108)

                    Image(systemName: screenshot.sfSymbol)
                        .font(.system(size: 48, weight: .semibold))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(screenshot.theme.foregroundColor)
                }

                VStack(spacing: AppStoreSpacing.xs) {
                    Text(screenshot.title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(screenshot.theme.foregroundColor)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)

                    Text(screenshot.subtitle)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(screenshot.theme.secondaryForegroundColor)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                }
                .padding(.horizontal, AppStoreSpacing.md)

                Spacer()

                VStack(spacing: AppStoreSpacing.xs) {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(screenshot.theme.foregroundColor.opacity(0.16))
                        .frame(height: 36)
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(screenshot.theme.foregroundColor.opacity(0.1))
                        .frame(height: 22)
                }
                .padding(.horizontal, AppStoreSpacing.md)
                .padding(.bottom, AppStoreSpacing.lg)
            }
        }
    }
}

// MARK: - Zoomable Screenshot Container (MagnifyGesture + Double-Tap)

private struct ZoomableScreenshotItem<Content: View>: View {
    @ViewBuilder let content: () -> Content

    @State private var committedScale: CGFloat = 1.0
    @State private var liveMagnification: CGFloat = 1.0

    private var effectiveScale: CGFloat {
        min(max(committedScale * liveMagnification, 1.0), 3.5)
    }

    var body: some View {
        content()
            .scaleEffect(effectiveScale)
            .gesture(
                MagnifyGesture()
                    .onChanged { value in
                        liveMagnification = value.magnification
                    }
                    .onEnded { value in
                        let nextScale = min(max(committedScale * value.magnification, 1.0), 3.5)
                        withAnimation(.spring(duration: 0.3, bounce: 0.15)) {
                            committedScale = nextScale < 1.08 ? 1.0 : nextScale
                            liveMagnification = 1.0
                        }
                    }
            )
            .onTapGesture(count: 2) {
                withAnimation(.spring(duration: 0.3, bounce: 0.15)) {
                    committedScale = committedScale > 1.2 ? 1.0 : 2.2
                    liveMagnification = 1.0
                }
            }
    }
}

// MARK: - Full-Screen Swipeable Viewer with Liquid Glass Close Button

private struct ScreenshotFullScreenViewer: View {
    let localImages: [UIImage]
    let screenshotURLs: [URL]
    let fallbackScreenshots: [ScreenshotMock]

    @State private var currentIndex: Int
    @Environment(\.dismiss) private var dismiss

    init(
        localImages: [UIImage] = [],
        screenshotURLs: [URL],
        fallbackScreenshots: [ScreenshotMock],
        initialIndex: Int
    ) {
        self.localImages = localImages
        self.screenshotURLs = screenshotURLs
        self.fallbackScreenshots = fallbackScreenshots
        self._currentIndex = State(initialValue: initialIndex)
    }

    private var hasLocalImages: Bool {
        !localImages.isEmpty
    }

    private var hasRealURLs: Bool {
        !screenshotURLs.isEmpty
    }

    private var count: Int {
        if hasLocalImages { return localImages.count }
        return hasRealURLs ? screenshotURLs.count : fallbackScreenshots.count
    }

    var body: some View {
        ZStack(alignment: .top) {
            AppStoreColors.background
                .ignoresSafeArea()

            TabView(selection: $currentIndex) {
                if hasLocalImages {
                    ForEach(Array(localImages.enumerated()), id: \.offset) { index, uiImage in
                        ZoomableScreenshotItem {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFit()
                                .hairlineSquircle(18, borderColor: Color.primary.opacity(0.12), lineWidth: 0.5)
                        }
                        .padding(.horizontal, AppStoreSpacing.lg)
                        .padding(.top, 56)
                        .padding(.bottom, AppStoreSpacing.xl)
                        .tag(index)
                    }
                } else if hasRealURLs {
                    ForEach(Array(screenshotURLs.enumerated()), id: \.offset) { index, url in
                        ZoomableScreenshotItem {
                            CachedAsyncImage(url: url, contentMode: .fit) {
                                Color(uiColor: .tertiarySystemFill)
                            }
                            .hairlineSquircle(18, borderColor: Color.primary.opacity(0.12), lineWidth: 0.5)
                        }
                        .padding(.horizontal, AppStoreSpacing.lg)
                        .padding(.top, 56)
                        .padding(.bottom, AppStoreSpacing.xl)
                        .tag(index)
                    }
                } else {
                    ForEach(Array(fallbackScreenshots.enumerated()), id: \.element.id) { index, screenshot in
                        ZoomableScreenshotItem {
                            ScreenshotMockCard(screenshot: screenshot)
                                .frame(maxWidth: 320, maxHeight: 620)
                        }
                        .padding(.horizontal, AppStoreSpacing.xl)
                        .padding(.top, 56)
                        .padding(.bottom, AppStoreSpacing.lg)
                        .tag(index)
                    }
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))

            // Floating top bar with counter pill + iOS 26 Liquid Glass circular close button
            HStack {
                Text("\(currentIndex + 1) / \(max(count, 1))")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AppStoreColors.primaryText)
                    .padding(.horizontal, 12)
                    .frame(height: 32)
                    .appStoreGlassPill()

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(AppStoreColors.primaryText)
                        .frame(width: 36, height: 36)
                        .appStoreGlassCircle()
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close screenshots")
            }
            .padding(.horizontal, AppStoreSpacing.md)
            .padding(.top, AppStoreSpacing.xs)
        }
        // Swipe down anywhere to leave the viewer (the X button still works too).
        .simultaneousGesture(
            DragGesture(minimumDistance: 30)
                .onEnded { value in
                    if value.translation.height > 110, abs(value.translation.width) < value.translation.height {
                        dismiss()
                    }
                }
        )
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    AppScreenshotsGalleryView(screenshots: MockData.lumina.screenshots)
        .padding(.vertical, AppStoreSpacing.md)
        .background(AppStoreColors.background)
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    AppScreenshotsGalleryView(screenshots: MockData.aetherfall.screenshots)
        .padding(.vertical, AppStoreSpacing.md)
        .background(AppStoreColors.background)
        .preferredColorScheme(.dark)
}
