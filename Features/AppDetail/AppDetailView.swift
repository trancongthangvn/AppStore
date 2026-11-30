import SwiftUI

// MARK: - Scroll Tracking Preference Key

private struct HeaderMaxYPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = .greatestFiniteMagnitude

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - App Detail View

/// Complete iOS 17+ App Store product page featuring a sticky scrolling Navigation Bar,
/// horizontal metrics strip, interactive preview screenshots, expandable description,
/// ratings & reviews, What's New, and Information rows.
struct AppDetailView: View {
    let app: AppItem

    @State private var showStickyNavBar = false
    @State private var isDescriptionExpanded = false

    private let scrollCoordinateSpace = "AppDetailScrollSpace"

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

                // 3. Preview Screenshots
                AppScreenshotsGalleryView(screenshots: app.screenshots)

                // 4. Description & Developer Link
                descriptionSection

                // 5. Ratings & Reviews
                AppRatingsReviewsSection(app: app)

                // 6. What's New
                whatsNewSection

                // 7. Information List
                informationSection
            }
            .padding(.top, AppStoreSpacing.xs)
            .padding(.bottom, AppStoreSpacing.xxl)
        }
        .coordinateSpace(name: scrollCoordinateSpace)
        .onPreferenceChange(HeaderMaxYPreferenceKey.self) { maxY in
            let shouldShow = maxY < 24
            if shouldShow != showStickyNavBar {
                withAnimation(.easeInOut(duration: 0.22)) {
                    showStickyNavBar = shouldShow
                }
            }
        }
        .background(AppStoreColors.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                AppIconView(app: app, size: 28)
                    .opacity(showStickyNavBar ? 1 : 0)
                    .scaleEffect(showStickyNavBar ? 1 : 0.85)
            }

            ToolbarItem(placement: .topBarTrailing) {
                GetButton(
                    app: app,
                    style: .prominent,
                    showIAPCaption: false
                )
                .scaleEffect(showStickyNavBar ? 0.92 : 0.8)
                .opacity(showStickyNavBar ? 1 : 0)
                .allowsHitTesting(showStickyNavBar)
            }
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
                        Text("more")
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

                    Text("Developer")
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

            Text("What's New")
                .appStoreTypography(.sectionTitle)
                .foregroundStyle(AppStoreColors.primaryText)

            HStack {
                Text("Version \(app.version)")
                    .font(.system(size: 14))
                    .foregroundStyle(AppStoreColors.secondaryText)

                Spacer()

                Text("2d ago")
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

    // MARK: - 7. Information List Section

    private var informationSection: some View {
        let rows: [(label: String, value: String)] = [
            ("Provider", app.developer),
            ("Size", app.sizeText),
            ("Category", app.category),
            ("Compatibility", "Works on this iPhone"),
            ("Languages", app.languageText),
            ("Age Rating", app.ageRating),
            ("In-App Purchases", app.hasInAppPurchases ? "Yes" : "No")
        ]

        return VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            Divider()

            Text("Information")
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
}

// MARK: - Previews

#Preview("Light Mode") {
    NavigationStack {
        AppDetailView(app: MockData.lumina)
    }
    .environment(AppDownloadStore())
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        AppDetailView(app: MockData.proStudio)
    }
    .environment(AppDownloadStore())
    .preferredColorScheme(.dark)
}
