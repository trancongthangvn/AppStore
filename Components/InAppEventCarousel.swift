import SwiftUI

/// Horizontal snapping carousel for App Store In-App Events featuring an event status badge,
/// 16pt continuous artwork card, and an attached mini app footer bar with isolated `GetButton`.
struct InAppEventCarousel: View {
    let events: [InAppEventItem]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: AppStoreSpacing.sm) {
                ForEach(events) { event in
                    InAppEventCardView(event: event)
                        .containerRelativeFrame(.horizontal) { length, _ in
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

// MARK: - Event Card

private struct InAppEventCardView: View {
    let event: InAppEventItem

    var body: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.xs) {
            // Event status badge + time remaining
            HStack(spacing: 4) {
                Text(event.badge)
                    .appStoreTypography(.eyebrow)
                    .foregroundStyle(AppStoreColors.accent)

                Text("·")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppStoreColors.secondaryText)

                Text(event.timeLabel)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(AppStoreColors.secondaryText)
            }

            // Unified 16pt squircle container: Artwork top + attached App mini-bar bottom
            VStack(spacing: 0) {
                NavigationLink(value: event.app) {
                    ZStack(alignment: .bottomLeading) {
                        event.theme.gradient

                        Image(systemName: event.symbol)
                            .font(.system(size: 86, weight: .semibold))
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(.white.opacity(0.24))
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                            .padding(.top, AppStoreSpacing.md)
                            .padding(.trailing, AppStoreSpacing.md)

                        LinearGradient(
                            stops: [
                                .init(color: .clear, location: 0.28),
                                .init(color: .black.opacity(0.64), location: 1.0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )

                        VStack(alignment: .leading, spacing: AppStoreSpacing.xxs) {
                            Text(event.title)
                                .font(.system(size: 20, weight: .bold))
                                .foregroundStyle(.white)
                                .lineLimit(2)

                            Text(event.subtitle)
                                .appStoreTypography(.appSubtitle)
                                .foregroundStyle(.white.opacity(0.86))
                                .lineLimit(2)
                        }
                        .padding(AppStoreSpacing.md)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 176)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                // Attached mini app bar with sibling GetButton
                HStack(spacing: AppStoreSpacing.sm) {
                    NavigationLink(value: event.app) {
                        HStack(spacing: AppStoreSpacing.sm) {
                            AppIconView(app: event.app, size: .small)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(event.app.name)
                                    .appStoreTypography(.appTitle)
                                    .foregroundStyle(AppStoreColors.primaryText)
                                    .lineLimit(1)
                                    .truncationMode(.tail)

                                Text(event.app.subtitle)
                                    .appStoreTypography(.appSubtitle)
                                    .foregroundStyle(AppStoreColors.secondaryText)
                                    .lineLimit(1)
                                    .truncationMode(.tail)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    GetButton(
                        app: event.app,
                        style: .tinted,
                        showIAPCaption: false
                    )
                    .layoutPriority(1)
                }
                .padding(.horizontal, AppStoreSpacing.md)
                .padding(.vertical, AppStoreSpacing.sm)
                .background(AppStoreColors.secondaryBackground)
            }
            .hairlineSquircle(AppStoreRadius.screenshot)
        }
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    NavigationStack {
        ScrollView {
            InAppEventCarousel(events: MockData.gameInAppEvents)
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
            InAppEventCarousel(events: MockData.appInAppEvents)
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
