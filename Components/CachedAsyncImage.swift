import SwiftUI
import UIKit

/// Production cached remote image view with `ImageIO` downsampling (`targetSize`),
/// cell-reuse URL binding, zero-flicker synchronous RAM cache hits, smooth fade-in (`0.2s`),
/// and automatic off-screen task cancellation via `.task(id: url)`.
struct CachedAsyncImage<Placeholder: View>: View {
    let url: URL?
    let contentMode: ContentMode
    let targetSize: CGSize?
    private let placeholder: () -> Placeholder

    @Environment(\.displayScale) private var displayScale
    @State private var loadedImage: UIImage?
    @State private var loadedURL: URL?
    @State private var didFadeIn = false

    init(
        url: URL?,
        contentMode: ContentMode = .fill,
        targetSize: CGSize? = nil,
        @ViewBuilder placeholder: @escaping () -> Placeholder
    ) {
        self.url = url
        self.contentMode = contentMode
        self.targetSize = targetSize
        self.placeholder = placeholder

        if let url, let cached = ImageCache.shared.cachedImage(for: url, targetSize: targetSize, scale: 3.0) {
            self._loadedImage = State(initialValue: cached)
            self._loadedURL = State(initialValue: url)
            self._didFadeIn = State(initialValue: true)
        }
    }

    /// Always returns the image strictly matching the current `url` (preventing any reuse flash).
    private var activeImage: UIImage? {
        guard let url else { return nil }
        if loadedURL == url, let loadedImage {
            return loadedImage
        }
        return ImageCache.shared.cachedImage(for: url, targetSize: targetSize, scale: displayScale)
    }

    var body: some View {
        Group {
            if contentMode == .fill {
                Color.clear
                    .overlay {
                        if let image = activeImage {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .opacity((loadedURL == url ? didFadeIn : true) ? 1 : 0)
                        } else {
                            placeholder()
                        }
                    }
                    .clipped()
            } else {
                ZStack {
                    if let image = activeImage {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .opacity((loadedURL == url ? didFadeIn : true) ? 1 : 0)
                    } else {
                        placeholder()
                    }
                }
            }
        }
        .task(id: url) {
            guard let url else {
                loadedImage = nil
                loadedURL = nil
                didFadeIn = false
                return
            }

            if let cached = ImageCache.shared.cachedImage(for: url, targetSize: targetSize, scale: displayScale) {
                loadedImage = cached
                loadedURL = url
                didFadeIn = true
                return
            }

            loadedImage = nil
            loadedURL = nil
            didFadeIn = false

            guard let fetched = await ImageCache.shared.image(
                for: url,
                targetSize: targetSize,
                scale: displayScale
            ), !Task.isCancelled else {
                return
            }

            loadedImage = fetched
            loadedURL = url
            withAnimation(.easeInOut(duration: 0.2)) {
                didFadeIn = true
            }
        }
    }
}

// MARK: - Default Semantic Placeholder Extension

extension CachedAsyncImage where Placeholder == DefaultCachedImagePlaceholder {
    init(url: URL?, contentMode: ContentMode = .fill, targetSize: CGSize? = nil) {
        self.init(url: url, contentMode: contentMode, targetSize: targetSize) {
            DefaultCachedImagePlaceholder()
        }
    }
}

/// Subtle semantic fill placeholder used while remote App Store artwork is loading.
struct DefaultCachedImagePlaceholder: View {
    var body: some View {
        Color(uiColor: .tertiarySystemFill)
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    VStack(spacing: AppStoreSpacing.md) {
        CachedAsyncImage(url: nil, targetSize: CGSize(width: 84, height: 84))
            .frame(width: 84, height: 84)
            .hairlineSquircle(19)

        CachedAsyncImage(url: nil, targetSize: CGSize(width: 220, height: 140)) {
            AppColorTheme.ocean.gradient
                .overlay {
                    Image(systemName: "photo.fill")
                        .font(.title)
                        .foregroundStyle(.white)
                }
        }
        .frame(width: 220, height: 140)
        .hairlineSquircle(AppStoreRadius.featuredBanner)
    }
    .padding()
    .background(AppStoreColors.background)
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    CachedAsyncImage(url: nil, targetSize: CGSize(width: 120, height: 120))
        .frame(width: 120, height: 120)
        .hairlineSquircle(24)
        .padding()
        .background(AppStoreColors.background)
        .preferredColorScheme(.dark)
}
