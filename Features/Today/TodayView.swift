import SwiftUI

/// Infinitely scrollable App Store Today (`Hôm nay`) feed calibrated 1:1 via `TodayPixelSpec`
/// with inline header, Zoom Navigation Transitions, `CompactAdSpotlightCard` rhythm, and past-day history.
struct TodayView: View {
    var onAccountTap: (() -> Void)? = nil
    var onSelectApp: ((AppItem) -> Void)? = nil

    @Environment(StoreManager.self) private var storeManager: StoreManager?
    @Environment(\.displayScale) private var displayScale
    @Namespace private var editorialNamespace
    @State private var selectedEditorial: EditorialItem?

    private var days: [TodayDayGroup] {
        if let live = storeManager?.todayDays, !live.isEmpty {
            return live
        }
        return [
            TodayDayGroup(date: .now, dateTitle: "Hôm nay", cards: MockData.todayEditorials)
        ]
    }

    private var compactSpotlightApp: AppItem? {
        let games = storeManager?.topFreeGames ?? MockData.topGames
        return games.dropFirst(1).first ?? games.first
    }

    private var todayInAppEvents: [InAppEventItem] {
        let gameEvents = storeManager?.gameInAppEvents ?? MockData.gameInAppEvents
        let appEvents = storeManager?.appInAppEvents ?? MockData.appInAppEvents
        return Array(gameEvents.prefix(2)) + Array(appEvents.prefix(2))
    }

    /// "3 tháng 12" (vi) / "December 3" (en).
    private var todayDateLabel: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: L10n.appleAPILanguageCode)
        formatter.setLocalizedDateFormatFromTemplate("dMMMM")
        return formatter.string(from: .now)
    }

    private var isInitialLoading: Bool {
        storeManager?.isInitialLoading ?? false
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: TodayPixelSpec.cardSpacing) {
                // Today Header: "Hôm nay  x tháng y" + Account Avatar
                HStack(alignment: .center, spacing: 8) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(L10n.text(vi: "Hôm nay", en: "Today"))
                            .font(.system(size: TodayPixelSpec.pageTitleFontSize, weight: .bold))
                            .tracking(TodayPixelSpec.pageTitleTracking)
                            .foregroundStyle(AppStoreColors.primaryText)

                        Text(todayDateLabel)
                            .font(.system(size: TodayPixelSpec.dateLabelFontSize, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }

                    Spacer(minLength: 8)

                    ProfileAvatarButton(onTap: onAccountTap)
                }
                .padding(.horizontal, TodayPixelSpec.horizontalPadding)
                .padding(.top, TodayPixelSpec.headerTopPadding)
                .unredacted()
                .zIndex(2)

                ForEach(Array(days.enumerated()), id: \.element.id) { dayIndex, dayGroup in
                    // Past Day Header
                    if dayIndex > 0 {
                        VStack(alignment: .leading, spacing: AppStoreSpacing.md) {
                            Rectangle()
                                .fill(AppStoreColors.separator)
                                .frame(height: TodayPixelSpec.hairlineWidth(for: displayScale))
                                .padding(.horizontal, TodayPixelSpec.horizontalPadding)

                            Text(dayGroup.dateTitle)
                                .font(.system(size: TodayPixelSpec.pastDayTitleFontSize, weight: .bold))
                                .foregroundStyle(AppStoreColors.primaryText)
                                .padding(.horizontal, TodayPixelSpec.horizontalPadding)
                        }
                        .padding(.top, AppStoreSpacing.xs)
                        .padding(.bottom, -AppStoreSpacing.xs)
                    }

                    // Cards for this day
                    ForEach(Array(dayGroup.cards.enumerated()), id: \.element.id) { cardIndex, editorial in
                        EditorialCardView(
                            item: editorial,
                            onSelectApp: { app in
                                onSelectApp?(app)
                            },
                            onSelectCard: { item in
                                selectedEditorial = item
                            }
                        )
                        .matchedTransitionSource(id: editorial.id, in: editorialNamespace)
                        .padding(.horizontal, TodayPixelSpec.horizontalPadding)

                        // Compact 186pt Ad Spotlight Card directly below Card 1
                        if dayIndex == 0 && cardIndex == 0, let spotlightApp = compactSpotlightApp {
                            CompactAdSpotlightCard(app: spotlightApp) { app in
                                onSelectApp?(app)
                            }
                            .padding(.horizontal, TodayPixelSpec.horizontalPadding)
                        }

                        // Interleave In-App Events after card 3 on Today and periodically on even past days
                        if (dayIndex == 0 && cardIndex == 2) || (dayIndex > 0 && dayIndex.isMultiple(of: 2) && cardIndex == 1) {
                            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                                SectionHeaderView(
                                    title: L10n.text(vi: "Sự Kiện Trong Ứng Dụng", en: "In-App Events"),
                                    subtitle: L10n.text(vi: "Đang diễn ra trên App Store", en: "Happening now on the App Store"),
                                    actionTitle: nil,
                                    showTopDivider: true
                                )

                                InAppEventCarousel(events: todayInAppEvents)
                            }
                        }
                    }
                }

                Color.clear.frame(height: 1)
                    .onAppear { storeManager?.loadMoreDays() }

                StoreFooterView(kind: .today)
            }
            .appStoreShimmer(isLoading: isInitialLoading)
            .padding(.bottom, TodayPixelSpec.bottomSafePadding)
        }
        .scrollIndicators(.hidden)
        .appStoreSoftScrollEdge()
        .statusBarScrim()
        .background(AppStoreColors.background)
        .navigationTitle(L10n.text(vi: "Hôm nay", en: "Today"))
        .toolbarVisibility(.hidden, for: .navigationBar)
        .refreshable {
            // Reload in the background so the pull spinner closes right away (no tall empty gap).
            Task { await storeManager?.refresh() }
            try? await Task.sleep(for: .milliseconds(450))
        }
        .fullScreenCover(item: $selectedEditorial) { editorial in
            EditorialStoryDetailView(item: editorial) { app in
                onSelectApp?(app)
            }
            .navigationTransition(.zoom(sourceID: editorial.id, in: editorialNamespace))
        }
    }
}

// MARK: - Previews

private struct TodayPreviewWrapper: View {
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            TodayView(onSelectApp: { path.append($0) })
                .navigationDestination(for: AppItem.self) { app in
                    AppDetailView(app: app)
                }
        }
        .environment(AppDownloadStore())
        .environment(StoreManager())
    }
}

#Preview("Light Mode") {
    TodayPreviewWrapper()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    TodayPreviewWrapper()
        .preferredColorScheme(.dark)
}
