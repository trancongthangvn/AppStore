import ImageIO
import UIKit

/// Production two-tier image cache with ImageIO background downsampling (`CGImageSourceCreateThumbnailAtIndex`),
/// an 80 MB decoded-bitmap `NSCache`, a 300 MB disk `URLCache`, in-flight deduplication,
/// and cooperative task cancellation when scrolling fast through infinite feeds.
final class ImageCache: @unchecked Sendable {
    static let shared = ImageCache()

    private let memoryCache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 350
        cache.totalCostLimit = 80 * 1024 * 1024 // 80 MB exact decoded bitmap budget
        return cache
    }()

    private let urlSession: URLSession = {
        let urlCache = URLCache(
            memoryCapacity: 64 * 1024 * 1024,  // 64 MB encoded response cache
            diskCapacity: 300 * 1024 * 1024,   // 300 MB disk cache
            diskPath: "AppStoreImageCache"
        )
        let config = URLSessionConfiguration.default
        config.urlCache = urlCache
        config.requestCachePolicy = .returnCacheDataElseLoad
        config.httpMaximumConnectionsPerHost = 8
        config.timeoutIntervalForRequest = 15
        return URLSession(configuration: config)
    }()

    private let coordinator = InFlightImageCoordinator()

    private init() {}

    /// Computes a quantized pixel dimension bucket (rounded up to nearest 32px) so slight
    /// layout variations reuse the exact same downsampled bitmap in `NSCache`.
    private static func maxPixelDimension(for targetSize: CGSize?, scale: CGFloat) -> Int? {
        guard let targetSize, targetSize.width > 0, targetSize.height > 0 else { return nil }
        let rawMax = max(targetSize.width, targetSize.height) * max(scale, 1.0)
        let bucket = Int(ceil(rawMax / 32.0)) * 32
        return max(bucket, 64)
    }

    private static func cacheKey(for url: URL, maxPixelSize: Int?) -> String {
        if let maxPixelSize {
            return "\(url.absoluteString)#\(maxPixelSize)"
        }
        return url.absoluteString
    }

    /// Instant synchronous RAM lookup for already-downsampled & decoded bitmaps so
    /// `LazyVStack` / `LazyHStack` scrolling never flickers.
    func cachedImage(for url: URL, targetSize: CGSize? = nil, scale: CGFloat = 3.0) -> UIImage? {
        let maxPixels = Self.maxPixelDimension(for: targetSize, scale: scale)
        let key = Self.cacheKey(for: url, maxPixelSize: maxPixels)
        return memoryCache.object(forKey: key as NSString)
    }

    /// Loads, downsamples via `ImageIO` on a background thread, and caches an image while
    /// deduplicating concurrent requests and honoring structured concurrency cancellation.
    func image(for url: URL, targetSize: CGSize? = nil, scale: CGFloat = 3.0) async -> UIImage? {
        let maxPixels = Self.maxPixelDimension(for: targetSize, scale: scale)
        let key = Self.cacheKey(for: url, maxPixelSize: maxPixels)

        if let cached = memoryCache.object(forKey: key as NSString) {
            return cached
        }

        guard !Task.isCancelled else { return nil }

        return await coordinator.load(key: key) { [weak self] in
            guard let self, !Task.isCancelled else { return nil }
            do {
                let request = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 15)
                let (data, response) = try await self.urlSession.data(for: request)
                guard !Task.isCancelled else { return nil }
                if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                    return nil
                }

                // Perform ImageIO downsampling + decode off the main actor
                let decoded: UIImage? = await Task.detached(priority: .userInitiated) {
                    guard !Task.isCancelled else { return nil }
                    if let maxPixels {
                        return Self.downsample(data: data, maxPixelSize: maxPixels, scale: scale)
                    }
                    guard let fullImage = UIImage(data: data) else { return nil }
                    return fullImage.preparingForDisplay() ?? fullImage
                }.value

                guard let decoded, !Task.isCancelled else { return nil }

                let cost = Self.decodedByteCost(for: decoded, fallbackDataSize: data.count)
                self.memoryCache.setObject(decoded, forKey: key as NSString, cost: cost)
                return decoded
            } catch {
                return nil
            }
        }
    }

    /// Downsamples encoded image bytes directly via `ImageIO` without ever allocating
    /// the full-resolution uncompressed bitmap in RAM.
    nonisolated private static func downsample(data: Data, maxPixelSize: Int, scale: CGFloat) -> UIImage? {
        let sourceOptions: [CFString: Any] = [
            kCGImageSourceShouldCache: false
        ]
        guard let imageSource = CGImageSourceCreateWithData(data as CFData, sourceOptions as CFDictionary) else {
            return UIImage(data: data)
        }

        let thumbnailOptions: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize
        ]

        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(imageSource, 0, thumbnailOptions as CFDictionary) else {
            return UIImage(data: data)
        }

        return UIImage(cgImage: cgImage, scale: max(scale, 1.0), orientation: .up)
    }

    /// Computes exact uncompressed bitmap RAM usage in bytes for accurate `NSCache` eviction.
    nonisolated private static func decodedByteCost(for image: UIImage, fallbackDataSize: Int) -> Int {
        if let cgImage = image.cgImage {
            return cgImage.bytesPerRow * cgImage.height
        }
        let estimated = Int(image.size.width * image.size.height * image.scale * image.scale * 4)
        return max(estimated, fallbackDataSize)
    }

    /// Clears the in-memory decoded image cache (disk cache remains intact).
    func clearMemoryCache() {
        memoryCache.removeAllObjects()
    }
}

// MARK: - In-Flight Deduplication Actor with Reference-Counted Cancellation

private actor InFlightImageCoordinator {
    private struct Entry {
        let task: Task<UIImage?, Never>
        var waiters: Int
    }

    private var entries: [String: Entry] = [:]

    func load(key: String, loader: @escaping @Sendable () async -> UIImage?) async -> UIImage? {
        let task: Task<UIImage?, Never>
        if var existing = entries[key] {
            existing.waiters += 1
            entries[key] = existing
            task = existing.task
        } else {
            let newTask = Task<UIImage?, Never> {
                await loader()
            }
            entries[key] = Entry(task: newTask, waiters: 1)
            task = newTask
        }

        return await withTaskCancellationHandler {
            let result = await task.value
            releaseWaiter(for: key)
            return result
        } onCancel: {
            Task {
                await self.cancelWaiter(for: key)
            }
        }
    }

    private func releaseWaiter(for key: String) {
        guard var entry = entries[key] else { return }
        entry.waiters -= 1
        if entry.waiters <= 0 {
            entries[key] = nil
        } else {
            entries[key] = entry
        }
    }

    private func cancelWaiter(for key: String) {
        guard var entry = entries[key] else { return }
        entry.waiters -= 1
        if entry.waiters <= 0 {
            entry.task.cancel()
            entries[key] = nil
        } else {
            entries[key] = entry
        }
    }
}
