import SwiftUI
import UIKit

// MARK: - Global Liquid Glass Toast Center

/// Lightweight centralized toast presenter for transient Liquid Glass feedback banners
/// such as "Link Copied" triggered from App Store context menus.
@Observable
@MainActor
final class AppStoreToastCenter {
    static let shared = AppStoreToastCenter()

    private(set) var currentMessage: String?

    @ObservationIgnored
    private var dismissTask: Task<Void, Never>?

    private init() {}

    func show(_ message: String, duration: TimeInterval = 1.5) {
        dismissTask?.cancel()

        withAnimation(.spring(duration: 0.32, bounce: 0.18)) {
            currentMessage = message
        }

        dismissTask = Task { @MainActor [weak self] in
            let nanoseconds = UInt64(duration * 1_000_000_000)
            do {
                try await Task.sleep(nanoseconds: nanoseconds)
            } catch {
                return
            }
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.25)) {
                self?.currentMessage = nil
            }
        }
    }
}

/// Top floating Liquid Glass toast overlay attached once at the root `MainTabView`.
struct AppStoreToastOverlay: View {
    private var toastCenter = AppStoreToastCenter.shared

    var body: some View {
        VStack {
            if let message = toastCenter.currentMessage {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppStoreColors.accent)

                    Text(message)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AppStoreColors.primaryText)
                }
                .padding(.horizontal, 16)
                .frame(height: 38)
                .appStoreGlassPill()
                .shadow(color: .black.opacity(0.14), radius: 12, y: 6)
                .transition(.move(edge: .top).combined(with: .opacity))
                .padding(.top, AppStoreSpacing.xs)
            }

            Spacer()
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Rich App Store Context Menu Modifier

struct AppStoreContextMenuModifier: ViewModifier {
    let app: AppItem
    let onOpenDetail: (() -> Void)?

    @Environment(AppDownloadStore.self) private var downloadStore: AppDownloadStore?

    private var currentActionState: AppActionState {
        downloadStore?.state(for: app.id, fallback: app.defaultAction) ?? app.defaultAction
    }

    private var shareURL: URL {
        if let storeURL = app.storeURL {
            return storeURL
        }
        let encodedName = app.name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "app"
        return URL(string: "https://apps.apple.com/search?term=\(encodedName)")!
    }

    func body(content: Content) -> some View {
        content
            .contextMenu {
                // 1. Download / Open / Cancel action synchronized with AppDownloadStore
                downloadMenuButton

                // 2. View App detail
                if let onOpenDetail {
                    Button {
                        onOpenDetail()
                    } label: {
                        Label(L10n.text(vi: "Xem ứng dụng", en: "View App"), systemImage: "arrow.up.right.square")
                    }
                }

                // 3. Share App
                ShareLink(
                    item: shareURL,
                    subject: Text(app.name),
                    message: Text(L10n.text(vi: "Xem \(app.name) trên App Store!", en: "Check out \(app.name) on the App Store!"))
                ) {
                    Label(L10n.text(vi: "Chia sẻ ứng dụng", en: "Share App"), systemImage: "square.and.arrow.up")
                }

                // 4. Copy Link + Liquid Glass Toast
                Button {
                    UIPasteboard.general.string = shareURL.absoluteString
                    AppStoreToastCenter.shared.show(L10n.text(vi: "Đã sao chép liên kết", en: "Link Copied"))
                } label: {
                    Label(L10n.text(vi: "Sao chép liên kết", en: "Copy Link"), systemImage: "doc.on.doc")
                }
            } preview: {
                AppContextPreviewCard(app: app)
            }
    }

    @ViewBuilder
    private var downloadMenuButton: some View {
        switch currentActionState {
        case .get:
            Button {
                downloadStore?.startDownload(for: app.id, initialState: app.defaultAction)
            } label: {
                Label("Nhận", systemImage: "arrow.down.circle")
            }
        case .price(let formattedPrice):
            Button {
                downloadStore?.startDownload(for: app.id, initialState: app.defaultAction)
            } label: {
                Label("Mua \(formattedPrice)", systemImage: "cart")
            }
        case .cloud:
            Button {
                downloadStore?.startDownload(for: app.id, initialState: app.defaultAction)
            } label: {
                Label("Tải lại", systemImage: "icloud.and.arrow.down")
            }
        case .downloading:
            Button(role: .destructive) {
                downloadStore?.cancelDownload(for: app.id, initialState: app.defaultAction)
            } label: {
                Label("Huỷ tải", systemImage: "xmark.circle")
            }
        case .open:
            Button {
                onOpenDetail?()
            } label: {
                Label("Mở", systemImage: "arrow.up.forward.app")
            }
        }
    }
}

// MARK: - Context Menu Mini Preview Card

private struct AppContextPreviewCard: View {
    let app: AppItem

    var body: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            HStack(spacing: AppStoreSpacing.sm) {
                AppIconView(app: app, size: .medium)

                VStack(alignment: .leading, spacing: 3) {
                    Text(app.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(AppStoreColors.primaryText)
                        .lineLimit(2)

                    Text(app.developer)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(AppStoreColors.secondaryText)
                        .lineLimit(1)

                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.orange)

                        Text(
                            L10n.text(
                                vi: "\(app.formattedRating) · \(app.ratingCountText) đánh giá",
                                en: "\(app.formattedRating) · \(app.ratingCountText) Ratings"
                            )
                        )
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(AppStoreColors.secondaryText)
                    }
                }
            }

            if let firstURL = app.screenshotURLs.first ?? app.screenshots.first?.imageURL {
                CachedAsyncImage(
                    url: firstURL,
                    contentMode: .fill,
                    targetSize: CGSize(width: 300, height: 176)
                ) {
                    Color(uiColor: .tertiarySystemFill)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 176)
                .hairlineSquircle(12, borderColor: Color.primary.opacity(0.1), lineWidth: 0.5)
            }
        }
        .padding(AppStoreSpacing.md)
        .frame(width: 300, alignment: .leading)
        .background(AppStoreColors.background)
    }
}

// MARK: - View Extension

extension View {
    /// Attaches a rich App Store press-and-hold context menu with a mini screenshot preview
    /// and synchronized Get/Open, View App, Share, and Copy Link actions.
    func appStoreContextMenu(
        app: AppItem,
        onOpenDetail: (() -> Void)? = nil
    ) -> some View {
        modifier(AppStoreContextMenuModifier(app: app, onOpenDetail: onOpenDetail))
    }
}

// MARK: - Previews

#Preview("Context Preview Card") {
    AppContextPreviewCard(app: MockData.lumina)
        .hairlineSquircle(18)
        .shadow(color: .black.opacity(0.18), radius: 14, y: 6)
        .padding()
        .background(AppStoreColors.groupedBackground)
}
