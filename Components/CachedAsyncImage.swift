import SwiftUI
import UIKit

/// Remote image view: RAM cache hit renders on the very first frame; otherwise the original URL is
/// downloaded with `URLSession.shared` and faded in. `targetSize` is kept for call-site compatibility.
struct CachedAsyncImage<Placeholder: View>: View {
    let url: URL?
    let contentMode: ContentMode
    let targetSize: CGSize?
    private let placeholder: () -> Placeholder

    @State private var fetchedImage: UIImage?
    @State private var fetchedURL: URL?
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
    }

    /// URL actually requested (downsized for banners/icons when `targetSize` is known).
    private var effectiveURL: URL? {
        url.map { ImageCache.sized($0, for: targetSize) }
    }

    var body: some View {
        let url = effectiveURL
        // 0ms synchronous RAM cache check directly on MainThread
        let memoryHit: UIImage? = url.flatMap {
            ImageCache.shared.cachedMemoryImage(for: $0)
        }

        if let memoryHit {
            // Instant first-frame render — no placeholder, no .task, no redundant fade-in
            renderedImage(memoryHit, opacity: 1.0)
        } else {
            let activeFetched: UIImage? = (fetchedURL == url) ? fetchedImage : nil

            Group {
                if let activeFetched {
                    renderedImage(activeFetched, opacity: didFadeIn ? 1.0 : 0.0)
                } else {
                    renderedPlaceholder
                }
            }
            .task(id: url) {
                guard let url else {
                    fetchedImage = nil
                    fetchedURL = nil
                    didFadeIn = false
                    return
                }

                // Double-check RAM cache in case another view finished loading this URL first
                if let cached = ImageCache.shared.cachedMemoryImage(for: url) {
                    fetchedImage = cached
                    fetchedURL = url
                    didFadeIn = true
                    return
                }

                fetchedImage = nil
                fetchedURL = nil
                didFadeIn = false

                guard let downloaded = await ImageCache.shared.image(for: url),
                      !Task.isCancelled else {
                    return
                }

                fetchedImage = downloaded
                fetchedURL = url
                withAnimation(.easeOut(duration: 0.12)) {
                    didFadeIn = true
                }
            }
        }
    }

    @ViewBuilder
    private func renderedImage(_ uiImage: UIImage, opacity: Double) -> some View {
        if contentMode == .fill {
            Color.clear
                .overlay {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .opacity(opacity)
                }
                .clipped()
        } else {
            Image(uiImage: uiImage)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .opacity(opacity)
        }
    }

    @ViewBuilder
    private var renderedPlaceholder: some View {
        if contentMode == .fill {
            Color.clear
                .overlay {
                    placeholder()
                }
                .clipped()
        } else {
            placeholder()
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
        .hairlineSquircle(16)
    }
    .padding(AppStoreSpacing.lg)
    .background(AppStoreColors.background)
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    CachedAsyncImage(url: nil, targetSize: CGSize(width: 84, height: 84))
        .frame(width: 84, height: 84)
        .hairlineSquircle(19)
        .padding(AppStoreSpacing.lg)
        .background(AppStoreColors.background)
        .preferredColorScheme(.dark)
}
