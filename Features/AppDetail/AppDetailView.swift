import SwiftUI

// MARK: - Scroll Tracking Preference Key

private struct HeaderMaxYPreferenceKey: PreferenceKey {
    static let defaultValue: CGFloat = .greatestFiniteMagnitude

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - App Detail View

/// Complete iOS 26 App Store product page featuring `GlassEffectContainer` sticky toolbar morphing,
/// horizontal metrics strip, zoomable preview screenshots, expandable description, AI review summary,
/// What's New, Accessibility Nutrition Labels, App Privacy cards, Information, and You Might Also Like.
struct AppDetailView: View {
    private let initialApp: AppItem

    @Environment(AppStoreDataStore.self) private var dataStore: AppStoreDataStore?

    @Namespace private var toolbarGlassNamespace
    @State private var resolvedApp: AppItem
    @State private var showStickyNavBar = false
    @State private var isDescriptionExpanded = false

    private let scrollCoordinateSpace = "AppDetailScrollSpace"

    init(app: AppItem) {
        self.initialApp = app
        self._resolvedApp = State(initialValue: app)
    }

    private var app: AppItem {
        resolvedApp
    }

    /// 6 to 9 related apps from `AppStoreDataStore` (prioritizing same category, then same section type)
    /// excluding the current app so users can browse deeply across product pages.
    private var recommendedApps: [AppItem] {
        let pool: [AppItem] = {
            guard let dataStore else {
                return CustomAppOverrideEngine.applyGlobalReplacement(to: MockData.allApps)
            }
            let combined = (app.sectionType == .game
                ? dataStore.topFreeGames + dataStore.topPaidGames + dataStore.arcadeGames
                : dataStore.topFreeApps + dataStore.topPaidApps)
                + dataStore.topFreeApps
                + dataStore.topFreeGames
            let raw = combined.isEmpty ? MockData.allApps : combined
            return CustomAppOverrideEngine.applyGlobalReplacement(to: raw)
        }()

        var seenIDs: Set<UUID> = [app.id]
        var sameCategory: [AppItem] = []
        var fallback: [AppItem] = []

        for candidate in pool where !seenIDs.contains(candidate.id) {
            seenIDs.insert(candidate.id)
            if candidate.category.localizedCaseInsensitiveCompare(app.category) == .orderedSame {
                sameCategory.append(candidate)
            } else if candidate.sectionType == app.sectionType {
                fallback.append(candidate)
            }
        }

        return Array((sameCategory + fallback).prefix(9))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppStoreSpacing.lg) {
                // 1. Header
                headerSection
                    .background {
                        GeometryReader { proxy in
                            Color.clear.preference(
                                key: HeaderMaxYPreferenceKey.self,
                                value: proxy.frame(in: .named(scrollCoordinateSpace)).maxY
                            )
                        }
                    }

                // 2. Metrics Strip
                AppMetricsStripView(app: app)

                // 3. Preview Screenshots (iPhone badge + Zoom + Pinch-to-Zoom)
                AppScreenshotsGalleryView(
                    localScreenshotNames: app.localScreenshotNames,
                    screenshotURLs: app.screenshotURLs,
                    screenshots: app.screenshots
                )

                // 4. Description & Developer Link
                descriptionSection

                // 5. Ratings & Reviews + Apple Intelligence Review Summary
                AppRatingsReviewsSection(app: app)

                // 6. What's New
                whatsNewSection

                // 7. Accessibility Nutrition Labels (iOS 26)
                AppAccessibilitySection(app: app)

                // 8. App Privacy Cards
                AppPrivacySection(app: app)

                // 9. Information List
                informationSection

                // 10. You Might Also Like (Deep NavigationStack browsing)
                if !recommendedApps.isEmpty {
                    youMightAlsoLikeSection
                }
            }
            .padding(.top, AppStoreSpacing.xs)
            .padding(.bottom, AppStoreSpacing.xxl)
        }
        .coordinateSpace(name: scrollCoordinateSpace)
        .onPreferenceChange(HeaderMaxYPreferenceKey.self) { maxY in
            let shouldShow = maxY < 20
            guard shouldShow != showStickyNavBar else { return }
            Task { @MainActor in
                withAnimation(.spring(duration: 0.34, bounce: 0.16)) {
                    showStickyNavBar = shouldShow
                }
            }
        }
        .background(AppStoreColors.background)
        .appStoreSoftScrollEdge()
        .toolbarVisibility(.visible, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: initialApp.id) {
            resolvedApp = initialApp

            // Prefetch first 4 screenshots immediately if already available
            if !initialApp.screenshotURLs.isEmpty {
                ImageCache.shared.prefetch(
                    urls: Array(initialApp.screenshotURLs.prefix(4)),
                    targetSize: CGSize(width: 344, height: 498)
                )
            }

            guard let dataStore, !initialApp.isCustomApp, initialApp.screenshotURLs.isEmpty else {
                return
            }
            let enriched = await dataStore.ensureFullDetails(for: initialApp)
            guard !Task.isCancelled else { return }
            resolvedApp = enriched

            // Prefetch first 4 screenshots right after on-demand lookup completes
            if !enriched.screenshotURLs.isEmpty {
                ImageCache.shared.prefetch(
                    urls: Array(enriched.screenshotURLs.prefix(4)),
                    targetSize: CGSize(width: 344, height: 498)
                )
            }
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                if #available(iOS 26.0, *) {
                    GlassEffectContainer(spacing: 6) {
                        if showStickyNavBar {
                            AppIconView(app: app, size: 28)
                                .glassEffectID("stickyIcon", in: toolbarGlassNamespace)
                                .transition(.scale(scale: 0.72).combined(with: .opacity))
                        }
                    }
                } else if showStickyNavBar {
                    AppIconView(app: app, size: 28)
                        .transition(.scale(scale: 0.72).combined(with: .opacity))
                }
            }

            ToolbarItem(placement: .topBarTrailing) {
                if #available(iOS 26.0, *) {
                    GlassEffectContainer(spacing: 8) {
                        HStack(spacing: 8) {
                            if showStickyNavBar {
                                GetButton(
                                    app: app,
                                    style: .prominent,
                                    showIAPCaption: false
                                )
                                .scaleEffect(0.92)
                                .glassEffectID("stickyGet", in: toolbarGlassNamespace)
                                .transition(.scale(scale: 0.78).combined(with: .opacity))
                            }

                            toolbarShareButton
                                .glassEffectID("stickyShare", in: toolbarGlassNamespace)
                        }
                    }
                } else {
                    HStack(spacing: 8) {
                        if showStickyNavBar {
                            GetButton(
                                app: app,
                                style: .prominent,
                                showIAPCaption: false
                            )
                            .scaleEffect(0.92)
                            .transition(.scale(scale: 0.78).combined(with: .opacity))
                        }

                        toolbarShareButton
                    }
                }
            }
        }
    }

    // MARK: - Toolbar Share Button

    @ViewBuilder
    private var toolbarShareButton: some View {
        if let storeURL = app.storeURL {
            ShareLink(
                item: storeURL,
                subject: Text(app.name),
                message: Text(
                    L10n.text(
                        vi: "Xem \(app.name) của \(app.developer) trên App Store!",
                        en: "Check out \(app.name) by \(app.developer) on the App Store!"
                    )
                )
            ) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 16, weight: .semibold))
            }
            .accessibilityLabel("Share \(app.name)")
        } else {
            ShareLink(
                item: "Check out \(app.name) by \(app.developer) on the App Store!"
            ) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 16, weight: .semibold))
            }
            .accessibilityLabel("Share \(app.name)")
        }
    }

    // MARK: - 1. Header Section

    private var headerSection: some View {
        HStack(alignment: .top, spacing: AppStoreSpacing.md) {
            AppIconView(app: app, size: .large)

            VStack(alignment: .leading, spacing: AppStoreSpacing.xxs) {
                Text(app.name)
                    .font(.title2.bold())
                    .foregroundStyle(AppStoreColors.primaryText)
                    .lineLimit(2)

                Text(app.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(AppStoreColors.secondaryText)
                    .lineLimit(2)

                Spacer(minLength: AppStoreSpacing.sm)

                HStack(alignment: .top) {
                    GetButton(
                        app: app,
                        style: .prominent,
                        showIAPCaption: true
                    )

                    Spacer()

                    if let storeURL = app.storeURL {
                        ShareLink(
                            item: storeURL,
                            subject: Text(app.name),
                            message: Text(
                    L10n.text(
                        vi: "Xem \(app.name) của \(app.developer) trên App Store!",
                        en: "Check out \(app.name) by \(app.developer) on the App Store!"
                    )
                )
                        ) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 19, weight: .medium))
                                .foregroundStyle(AppStoreColors.accent)
                                .frame(width: 34, height: 30)
                        }
                        .accessibilityLabel("Share \(app.name)")
                    } else {
                        ShareLink(
                            item: "Check out \(app.name) by \(app.developer) on the App Store!"
                        ) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 19, weight: .medium))
                                .foregroundStyle(AppStoreColors.accent)
                                .frame(width: 34, height: 30)
                        }
                        .accessibilityLabel("Share \(app.name)")
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: AppIconView.Size.large.rawValue, alignment: .topLeading)
        }
        .appStoreHorizontalPadding()
    }

    // MARK: - 4. Description & Developer Section

    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.lg) {
            Divider()

            ZStack(alignment: .bottomTrailing) {
                Text(app.description)
                    .font(.system(size: 15))
                    .foregroundStyle(AppStoreColors.primaryText)
                    .lineSpacing(4)
                    .lineLimit(isDescriptionExpanded ? nil : 3)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if !isDescriptionExpanded {
                    Button {
                        withAnimation(.snappy(duration: 0.3)) {
                            isDescriptionExpanded = true
                        }
                    } label: {
                        Text(L10n.text(vi: "thêm", en: "more"))
                            .font(.system(size: 15, weight: .regular))
                            .foregroundStyle(AppStoreColors.accent)
                            .padding(.leading, AppStoreSpacing.lg)
                            .background(
                                LinearGradient(
                                    colors: [
                                        AppStoreColors.background.opacity(0),
                                        AppStoreColors.background,
                                        AppStoreColors.background
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    }
                    .buttonStyle(.plain)
                }
            }

            // Developer Link Row
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(app.developer)
                        .font(.system(size: 15, weight: .regular))
                        .foregroundStyle(AppStoreColors.accent)

                    Text(L10n.text(vi: "Nhà phát triển", en: "Developer"))
                        .font(.system(size: 12))
                        .foregroundStyle(AppStoreColors.secondaryText)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AppStoreColors.tertiaryText)
            }
            .padding(.top, AppStoreSpacing.xxs)
        }
        .appStoreHorizontalPadding()
    }

    // MARK: - 6. What's New Section

    private var whatsNewSection: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            Divider()

            Text(L10n.text(vi: "Có gì mới", en: "What's New"))
                .appStoreTypography(.sectionTitle)
                .foregroundStyle(AppStoreColors.primaryText)

            HStack {
                Text(L10n.text(vi: "Phiên bản \(app.version)", en: "Version \(app.version)"))
                    .font(.system(size: 14))
                    .foregroundStyle(AppStoreColors.secondaryText)

                Spacer()

                Text(L10n.text(vi: "2 ngày trước", en: "2d ago"))
                    .font(.system(size: 14))
                    .foregroundStyle(AppStoreColors.secondaryText)
            }

            Text(app.whatsNew)
                .font(.system(size: 15))
                .foregroundStyle(AppStoreColors.primaryText)
                .lineSpacing(4)
        }
        .appStoreHorizontalPadding()
    }

    // MARK: - 9. Information List Section

    private var informationSection: some View {
        let rows: [(label: String, value: String)] = [
            (L10n.text(vi: "Nhà cung cấp", en: "Provider"), app.developer),
            (L10n.text(vi: "Kích cỡ", en: "Size"), app.sizeText),
            (L10n.text(vi: "Danh mục", en: "Category"), app.category),
            (L10n.text(vi: "Tương thích", en: "Compatibility"), L10n.text(vi: "Hoạt động trên iPhone này", en: "Works on this iPhone")),
            (L10n.text(vi: "Ngôn ngữ", en: "Languages"), app.languageText),
            (L10n.text(vi: "Tuổi", en: "Age Rating"), app.ageRating),
            (L10n.text(vi: "Mua in-app", en: "In-App Purchases"), app.hasInAppPurchases ? L10n.text(vi: "Có", en: "Yes") : L10n.text(vi: "Không", en: "No"))
        ]

        return VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            Divider()

            Text(L10n.text(vi: "Thông tin", en: "Information"))
                .appStoreTypography(.sectionTitle)
                .foregroundStyle(AppStoreColors.primaryText)
                .padding(.bottom, AppStoreSpacing.xxs)

            VStack(spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                    HStack(alignment: .firstTextBaseline, spacing: AppStoreSpacing.md) {
                        Text(row.label)
                            .font(.system(size: 14))
                            .foregroundStyle(AppStoreColors.secondaryText)

                        Spacer(minLength: AppStoreSpacing.sm)

                        Text(row.value)
                            .font(.system(size: 14))
                            .foregroundStyle(AppStoreColors.primaryText)
                            .multilineTextAlignment(.trailing)
                    }
                    .padding(.vertical, AppStoreSpacing.sm)

                    if index < rows.count - 1 {
                        Divider()
                    }
                }
            }
        }
        .appStoreHorizontalPadding()
    }

    // MARK: - 10. You Might Also Like Section

    private var youMightAlsoLikeSection: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            SectionHeaderView(
                title: L10n.text(vi: "Có thể bạn cũng thích", en: "You Might Also Like"),
                actionTitle: nil,
                showTopDivider: true
            )

            AppShelfColumnCarousel(
                apps: recommendedApps,
                showRank: false,
                rowsPerColumn: 3
            )
        }
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    NavigationStack {
        AppDetailView(app: MockData.lumina)
            .navigationDestination(for: AppItem.self) { nextApp in
                AppDetailView(app: nextApp)
            }
    }
    .environment(AppDownloadStore())
    .environment(AppStoreDataStore())
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        AppDetailView(app: MockData.proStudio)
            .navigationDestination(for: AppItem.self) { nextApp in
                AppDetailView(app: nextApp)
            }
    }
    .environment(AppDownloadStore())
    .environment(AppStoreDataStore())
    .preferredColorScheme(.dark)
}
