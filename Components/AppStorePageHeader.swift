import SwiftUI

// MARK: - Scroll Tracking Preference Key

private struct PageHeaderMaxYKey: PreferenceKey {
    static var defaultValue: CGFloat = .greatestFiniteMagnitude

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - AppStorePageHeader

/// Unified top-of-page header shared across all 5 App Store tabs (Today, Games, Apps, Arcade, Search)
/// so the 34pt Bold title, 20pt horizontal margins, and 34x34pt `ProfileAvatarButton` align to 0pt
/// when switching between tabs.
struct AppStorePageHeader: View {
    let title: String
    let dateText: String?
    let onTapAvatar: (() -> Void)?

    init(
        title: String,
        dateText: String? = nil,
        onTapAvatar: (() -> Void)? = nil
    ) {
        self.title = title
        self.dateText = dateText
        self.onTapAvatar = onTapAvatar
    }

    var body: some View {
        HStack(alignment: .center, spacing: AppStoreSpacing.sm) {
            HStack(alignment: .firstTextBaseline, spacing: AppStoreSpacing.xs) {
                Text(title)
                    .appStoreTypography(.largeTitle)
                    .foregroundStyle(AppStoreColors.primaryText)
                    .lineLimit(1)

                if let dateText, !dateText.isEmpty {
                    Text(dateText)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(AppStoreColors.secondaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }

            Spacer(minLength: AppStoreSpacing.xs)

            ProfileAvatarButton(onTap: onTapAvatar)
        }
        .frame(height: 44)
        .padding(.top, AppStoreSpacing.md)
        .padding(.bottom, AppStoreSpacing.xs)
        .appStoreHorizontalPadding()
    }
}

// MARK: - Scroll Header Modifier

/// Wraps a scrollable tab screen with a unified `AppStorePageHeader` at the top and a smooth
/// `.ultraThinMaterial` inline Navigation Bar that fades in once the user scrolls past the header.
struct AppStoreScrollHeaderModifier: ViewModifier {
    let title: String
    let dateText: String?
    let onTapAvatar: (() -> Void)?

    @State private var showInlineBar = false

    private let coordinateSpaceName = "AppStorePageScrollSpace"

    func body(content: Content) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                AppStorePageHeader(
                    title: title,
                    dateText: dateText,
                    onTapAvatar: onTapAvatar
                )
                .background {
                    GeometryReader { proxy in
                        Color.clear.preference(
                            key: PageHeaderMaxYKey.self,
                            value: proxy.frame(in: .named(coordinateSpaceName)).maxY
                        )
                    }
                }

                content
            }
        }
        .coordinateSpace(name: coordinateSpaceName)
        .onPreferenceChange(PageHeaderMaxYKey.self) { maxY in
            let shouldShow = maxY < 16
            if shouldShow != showInlineBar {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showInlineBar = shouldShow
                }
            }
        }
        .overlay(alignment: .top) {
            if showInlineBar {
                inlineStickyBar
                    .transition(.opacity)
            }
        }
        .background(AppStoreColors.background)
        .navigationTitle(title)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var inlineStickyBar: some View {
        VStack(spacing: 0) {
            ZStack {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(AppStoreColors.primaryText)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 44)

            Divider()
        }
        .background(.ultraThinMaterial, ignoresSafeAreaEdges: .top)
    }
}

// MARK: - View Extension

extension View {
    /// Applies the unified iOS 17/18 App Store scroll container, aligned `AppStorePageHeader`,
    /// and smooth `.ultraThinMaterial` inline sticky bar on scroll.
    func appStoreScrollHeader(
        title: String,
        dateText: String? = nil,
        onTapAvatar: (() -> Void)? = nil
    ) -> some View {
        modifier(
            AppStoreScrollHeaderModifier(
                title: title,
                dateText: dateText,
                onTapAvatar: onTapAvatar
            )
        )
    }
}

// MARK: - Previews

#Preview("Light Mode · Today") {
    NavigationStack {
        VStack(spacing: AppStoreSpacing.lg) {
            ForEach(0..<8, id: \.self) { index in
                RoundedRectangle(cornerRadius: AppStoreRadius.featuredBanner, style: .continuous)
                    .fill(AppStoreColors.secondaryBackground)
                    .frame(height: 120)
                    .overlay(Text("Scroll Content \(index + 1)").foregroundStyle(AppStoreColors.secondaryText))
                    .appStoreHorizontalPadding()
            }
        }
        .padding(.top, AppStoreSpacing.sm)
        .appStoreScrollHeader(title: "Today", dateText: "30 November")
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode · Apps") {
    NavigationStack {
        VStack(spacing: AppStoreSpacing.lg) {
            ForEach(0..<8, id: \.self) { index in
                RoundedRectangle(cornerRadius: AppStoreRadius.featuredBanner, style: .continuous)
                    .fill(AppStoreColors.secondaryBackground)
                    .frame(height: 120)
                    .overlay(Text("Scroll Content \(index + 1)").foregroundStyle(AppStoreColors.secondaryText))
                    .appStoreHorizontalPadding()
            }
        }
        .padding(.top, AppStoreSpacing.sm)
        .appStoreScrollHeader(title: "Apps")
    }
    .preferredColorScheme(.dark)
}
