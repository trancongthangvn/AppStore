import SwiftUI

/// Compatibility alias preserving callers across Games, Apps, and Arcade tabs.
typealias EditorialStorySheetView = EditorialStoryDetailView

/// Full-screen editorial story detail view with full-bleed Sticky Stretch Hero,
/// floating iOS 26 Liquid Glass close button, and Zoom Navigation Transition support.
struct EditorialStoryDetailView: View {
    let item: EditorialItem
    var onSelectApp: ((AppItem) -> Void)? = nil

    @Environment(\.dismiss) private var dismiss
    @State private var scrollOffset: CGFloat = 0
    @State private var dragY: CGFloat = 0
    @State private var isDraggingToDismiss = false

    private let baseHeroHeight: CGFloat = 400
    private let dismissDistance: CGFloat = 130

    /// 0...1 progress of the pull-down gesture.
    private var dragProgress: CGFloat { min(1, max(0, dragY / 400)) }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: AppStoreSpacing.xl) {
                    heroHeader

                    VStack(alignment: .leading, spacing: AppStoreSpacing.md) {
                        let paragraphs = item.storyBody
                            .components(separatedBy: "\n\n")
                            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                            .filter { !$0.isEmpty }
                        ForEach(Array(paragraphs.enumerated()), id: \.offset) { _, paragraph in
                            Text(paragraph)
                                .font(.body)
                                .foregroundStyle(AppStoreColors.primaryText)
                                .lineSpacing(6)
                        }
                    }
                    .appStoreHorizontalPadding()

                    if !item.featuredApps.isEmpty {
                        featuredAppsSection
                    }
                }
                .padding(.bottom, AppStoreSpacing.xxl)
            }
            .appStoreSoftScrollEdge()
            .scrollDisabled(isDraggingToDismiss)
            .onScrollGeometryChange(for: CGFloat.self) { $0.contentOffset.y + $0.contentInsets.top } action: { _, new in
                scrollOffset = new
            }
            .ignoresSafeArea(edges: .top)
            .background(AppStoreColors.background)

            // Floating iOS 26 Liquid Glass close button pinned in top-right safe area
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .appStoreGlassCircle()
                    .environment(\.colorScheme, .dark)
            }
            .buttonStyle(.plain)
            .padding(.top, AppStoreSpacing.xs)
            .padding(.trailing, AppStoreSpacing.md)
            .accessibilityLabel("Close story")
        }
        .toolbar(.hidden, for: .navigationBar)
        // Pull down from the top to dismiss: the card follows the finger and shrinks, like the original.
        .clipShape(RoundedRectangle(cornerRadius: 12 + dragProgress * 40, style: .continuous))
        .scaleEffect(1 - dragProgress * 0.14, anchor: .top)
        .offset(y: dragY * 0.6)
        .simultaneousGesture(
            DragGesture(minimumDistance: 8)
                .onChanged { value in
                    if !isDraggingToDismiss {
                        guard scrollOffset <= 1, value.translation.height > 0,
                              value.translation.height > abs(value.translation.width) else { return }
                        isDraggingToDismiss = true
                    }
                    dragY = max(0, value.translation.height)
                }
                .onEnded { value in
                    guard isDraggingToDismiss else { return }
                    isDraggingToDismiss = false
                    if dragY > dismissDistance || value.predictedEndTranslation.height > 520 {
                        dismiss()
                    } else {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { dragY = 0 }
                    }
                }
        )
    }

    // MARK: - Sticky Stretch Full-Bleed Hero Header

    private var heroHeader: some View {
        ZStack(alignment: .bottomLeading) {
            Color.clear

            VStack(alignment: .leading, spacing: AppStoreSpacing.xs) {
                Text(item.eyebrow)
                    .appStoreTypography(.eyebrow)
                    .foregroundStyle(.white.opacity(0.88))

                Text(item.title)
                    .appStoreTypography(.editorialTitle)
                    .foregroundStyle(.white)

                Text(item.subtitle)
                    .appStoreTypography(.appSubtitle)
                    .foregroundStyle(.white.opacity(0.9))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 40)
            .padding(.horizontal, AppStoreSpacing.lg)
            .padding(.bottom, AppStoreSpacing.lg)
            .background {
                ZStack {
                    Rectangle().fill(.ultraThinMaterial)
                    LinearGradient(
                        colors: [.black.opacity(0.46), .black.opacity(0.82)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
                .mask(
                    LinearGradient(
                        stops: [
                            .init(color: .clear, location: 0.0),
                            .init(color: .black, location: 0.28),
                            .init(color: .black, location: 1.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
            .environment(\.colorScheme, .dark)
        }
        .frame(maxWidth: .infinity)
        .frame(height: baseHeroHeight)
        .background {
            heroArtwork
                .clipped()
                .visualEffect { content, proxy in
                    let minY = proxy.frame(in: .scrollView).minY
                    let overscroll = max(0, minY)
                    let scale = 1 + (overscroll / baseHeroHeight)
                    return content
                        .scaleEffect(scale, anchor: .bottom)
                        .offset(y: -overscroll * 0.5)
                }
        }
    }

    private var heroArtwork: some View {
        ZStack {
            item.heroTheme.gradient

            if let heroImageURL = item.primaryApp?.screenshotURLs.first ?? item.primaryApp?.screenshots.first?.imageURL {
                CachedAsyncImage(
                    url: heroImageURL,
                    contentMode: .fill,
                    targetSize: CGSize(width: 420, height: 460)
                ) {
                    item.heroTheme.gradient
                }
            } else {
                Image(systemName: item.heroSymbol)
                    .font(.system(size: 160, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(.white.opacity(0.22))
                    .offset(y: -24)
            }
        }
    }

    // MARK: - Featured App Footer

    private var featuredAppsSection: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            Text(item.featuredApps.count == 1 ? L10n.text(vi: "Ứng Dụng Nổi Bật", en: "Featured App") : L10n.text(vi: "Trong Câu Chuyện Này", en: "Featured in This Story"))
                .appStoreTypography(.sectionTitle)
                .foregroundStyle(AppStoreColors.primaryText)
                .appStoreHorizontalPadding()

            VStack(spacing: 0) {
                ForEach(Array(item.featuredApps.enumerated()), id: \.element.id) { index, app in
                    AppRowView(
                        app: app,
                        rank: nil,
                        iconSize: .medium,
                        titleLineLimit: 1,
                        showDivider: index < item.featuredApps.count - 1,
                        showIAPCaption: true,
                        buttonStyle: .tinted,
                        onSelect: {
                            dismiss()
                            onSelectApp?(app)
                        }
                    )
                }
            }
            .padding(.horizontal, AppStoreSpacing.md)
            .padding(.vertical, AppStoreSpacing.xs)
            .background(AppStoreColors.secondaryBackground)
            .hairlineSquircle(AppStoreRadius.screenshot)
            .appStoreHorizontalPadding()
        }
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    EditorialStoryDetailView(item: MockData.todayEditorials[0])
        .environment(AppDownloadStore())
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    EditorialStoryDetailView(item: MockData.todayEditorials[1])
        .environment(AppDownloadStore())
        .preferredColorScheme(.dark)
}
