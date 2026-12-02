import SwiftUI
import UIKit

// MARK: - Spacing

/// Standard spacing scale following Apple Human Interface Guidelines for the iOS App Store.
enum AppStoreSpacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 20
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32

    /// Standard leading/trailing margin for Today, Games, and Apps feeds on iPhone.
    static let horizontalPadding: CGFloat = 20
}

// MARK: - Corner Radius

/// Continuous corner radius (squircle) presets for App Store surfaces and icons.
enum AppStoreRadius {
    /// Large editorial hero card on the Today tab (iOS 17/18 exact spec: 16pt).
    static let editorialCard: CGFloat = 16
    /// Horizontal featured banner on Apps & Games tabs (exact spec: 10pt).
    static let featuredBanner: CGFloat = 10
    /// Primary app icon on the App Detail header.
    static let appIconLarge: CGFloat = 26
    /// Standard app icon in Top Charts and horizontal shelves (62 * 0.2237 ≈ 13.8pt).
    static let appIconMedium: CGFloat = 13.8
    /// Compact app icon in Today card footers or mini rows.
    static let appIconSmall: CGFloat = 10
    /// App preview screenshots in galleries.
    static let screenshot: CGFloat = 18
}

// MARK: - Semantic Colors

/// Semantic color tokens backed by UIKit dynamic system colors for automatic Light & Dark Mode support.
enum AppStoreColors {
    static let background = Color(uiColor: .systemBackground)
    static let secondaryBackground = Color(uiColor: .secondarySystemBackground)
    static let groupedBackground = Color(uiColor: .systemGroupedBackground)
    static let cardBackground = Color(uiColor: .secondarySystemGroupedBackground)
    /// Neutral pill fill used behind the Get / Open button (exact spec: secondarySystemFill).
    static let pillBackground = Color(uiColor: .secondarySystemFill)
    /// Signature App Store interactive tint color.
    static let accent = Color.blue
    /// Subtle hairline border framing app icons and screenshots against matching backgrounds.
    static let hairlineBorder = Color.primary.opacity(0.08)

    // Additional semantic helpers for consistent text & divider hierarchy
    static let primaryText = Color.primary
    static let secondaryText = Color.secondary
    static let tertiaryText = Color(uiColor: .tertiaryLabel)
    static let separator = Color(uiColor: .separator)
}

// MARK: - Typography

/// Typography presets and semantic text styles aligned with App Store visual hierarchy.
enum AppStoreTypography {
    static let largeTitle: Font = .system(size: 34, weight: .bold)
    static let sectionTitle: Font = .system(size: 22, weight: .bold)
    static let editorialTitle: Font = .system(size: 28, weight: .bold)
    static let eyebrow: Font = .system(size: 11, weight: .semibold)
    static let appTitle: Font = .system(size: 16, weight: .medium)
    static let appSubtitle: Font = .system(size: 13, weight: .regular)
    static let getButtonText: Font = .system(size: 15, weight: .bold)

    enum Style {
        case largeTitle
        case sectionTitle
        case editorialTitle
        case eyebrow
        case appTitle
        case appSubtitle
        case getButtonText
    }
}

struct AppStoreTypographyModifier: ViewModifier {
    let style: AppStoreTypography.Style

    func body(content: Content) -> some View {
        switch style {
        case .largeTitle:
            content
                .font(AppStoreTypography.largeTitle)
        case .sectionTitle:
            content
                .font(AppStoreTypography.sectionTitle)
        case .editorialTitle:
            content
                .font(AppStoreTypography.editorialTitle)
        case .eyebrow:
            content
                .font(AppStoreTypography.eyebrow)
                .textCase(.uppercase)
                .tracking(0.8)
        case .appTitle:
            content
                .font(AppStoreTypography.appTitle)
        case .appSubtitle:
            content
                .font(AppStoreTypography.appSubtitle)
        case .getButtonText:
            content
                .font(AppStoreTypography.getButtonText)
        }
    }
}

// MARK: - Theme Showcase View

/// Visual design system catalog for inspecting Typography, Semantic Colors, Squircle Radii,
/// Hairline Borders, and Spacing in both Light Mode and Dark Mode on Xcode Canvas.
struct ThemeShowcaseView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppStoreSpacing.xl) {
                    typographySection
                    colorsSection
                    radiusAndHairlineSection
                    spacingSection
                }
                .padding(.vertical, AppStoreSpacing.lg)
                .appStoreHorizontalPadding()
            }
            .background(AppStoreColors.groupedBackground)
            .navigationTitle("Design System")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: Typography Section

    private var typographySection: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            sectionHeader("Typography")

            VStack(alignment: .leading, spacing: AppStoreSpacing.md) {
                typographyRow("largeTitle · 34pt Bold") {
                    Text("Today")
                        .appStoreTypography(.largeTitle)
                }

                Divider()

                typographyRow("editorialTitle · 28pt Bold") {
                    Text("App of the Day")
                        .appStoreTypography(.editorialTitle)
                }

                Divider()

                typographyRow("sectionTitle · 22pt Bold") {
                    Text("Essential Apps")
                        .appStoreTypography(.sectionTitle)
                }

                Divider()

                typographyRow("eyebrow · 11pt Semibold · Uppercase · +0.8") {
                    Text("Apple Design Award")
                        .appStoreTypography(.eyebrow)
                        .foregroundStyle(AppStoreColors.accent)
                }

                Divider()

                typographyRow("appTitle · 16pt Medium") {
                    Text("Procreate Dreams")
                        .appStoreTypography(.appTitle)
                }

                Divider()

                typographyRow("appSubtitle · 13pt Regular") {
                    Text("2D animation made for everyone")
                        .appStoreTypography(.appSubtitle)
                        .foregroundStyle(AppStoreColors.secondaryText)
                }

                Divider()

                typographyRow("getButtonText · 14pt Bold") {
                    Text("GET")
                        .appStoreTypography(.getButtonText)
                        .foregroundStyle(AppStoreColors.accent)
                        .padding(.horizontal, AppStoreSpacing.lg)
                        .padding(.vertical, 6)
                        .background(AppStoreColors.pillBackground, in: Capsule())
                }
            }
            .padding(AppStoreSpacing.md)
            .background(AppStoreColors.cardBackground)
            .squircle(AppStoreRadius.featuredBanner)
        }
    }

    private func typographyRow<Content: View>(
        _ label: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.xxs) {
            Text(label)
                .font(.caption2.monospaced())
                .foregroundStyle(AppStoreColors.secondaryText)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Colors Section

    private var colorsSection: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            sectionHeader("Semantic Colors")

            let swatches: [(name: String, subtitle: String, color: Color)] = [
                ("background", "systemBackground", AppStoreColors.background),
                ("groupedBackground", "systemGroupedBackground", AppStoreColors.groupedBackground),
                ("cardBackground", "secondarySystemGroupedBackground", AppStoreColors.cardBackground),
                ("pillBackground", "tertiarySystemFill", AppStoreColors.pillBackground),
                ("accent", "Color.blue", AppStoreColors.accent),
                ("hairlineBorder", "primary 8%", AppStoreColors.hairlineBorder)
            ]

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: AppStoreSpacing.sm),
                    GridItem(.flexible(), spacing: AppStoreSpacing.sm)
                ],
                spacing: AppStoreSpacing.sm
            ) {
                ForEach(swatches, id: \.name) { swatch in
                    VStack(alignment: .leading, spacing: AppStoreSpacing.xs) {
                        RoundedRectangle(cornerRadius: AppStoreRadius.appIconSmall, style: .continuous)
                            .fill(swatch.color)
                            .frame(height: 52)
                            .overlay {
                                RoundedRectangle(cornerRadius: AppStoreRadius.appIconSmall, style: .continuous)
                                    .strokeBorder(AppStoreColors.hairlineBorder, lineWidth: 1)
                            }

                        VStack(alignment: .leading, spacing: 2) {
                            Text(swatch.name)
                                .appStoreTypography(.appTitle)
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)
                            Text(swatch.subtitle)
                                .font(.caption2.monospaced())
                                .foregroundStyle(AppStoreColors.secondaryText)
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                    }
                    .padding(AppStoreSpacing.sm)
                    .background(AppStoreColors.cardBackground)
                    .squircle(AppStoreRadius.featuredBanner)
                }
            }
        }
    }

    // MARK: Radius & Hairline Section

    private var radiusAndHairlineSection: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            sectionHeader("Squircle Radii & Hairline")

            VStack(spacing: AppStoreSpacing.md) {
                // Editorial card preview
                VStack(alignment: .leading, spacing: AppStoreSpacing.xxs) {
                    Text("editorialCard · 22pt")
                        .appStoreTypography(.eyebrow)
                        .foregroundStyle(.white.opacity(0.85))
                    Text("Continuous Squircle Card")
                        .appStoreTypography(.editorialTitle)
                        .foregroundStyle(.white)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(AppStoreSpacing.lg)
                .background(
                    LinearGradient(
                        colors: [AppStoreColors.accent, .indigo],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .squircle(AppStoreRadius.editorialCard)
                .appStoreCardShadow()

                // Banner & Screenshot preview
                HStack(spacing: AppStoreSpacing.sm) {
                    radiusSampleBox(
                        title: "featuredBanner",
                        radius: AppStoreRadius.featuredBanner,
                        height: 76
                    )
                    radiusSampleBox(
                        title: "screenshot",
                        radius: AppStoreRadius.screenshot,
                        height: 76
                    )
                }

                // App icon sizes with hairline border
                HStack(alignment: .bottom, spacing: AppStoreSpacing.lg) {
                    appIconSample(
                        label: "Large\n26pt",
                        size: 96,
                        radius: AppStoreRadius.appIconLarge,
                        symbol: "sparkles",
                        tint: .blue
                    )
                    appIconSample(
                        label: "Medium\n14pt",
                        size: 62,
                        radius: AppStoreRadius.appIconMedium,
                        symbol: "paintbrush.fill",
                        tint: .orange
                    )
                    appIconSample(
                        label: "Small\n10pt",
                        size: 44,
                        radius: AppStoreRadius.appIconSmall,
                        symbol: "gamecontroller.fill",
                        tint: .purple
                    )
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppStoreSpacing.md)
                .background(AppStoreColors.cardBackground)
                .squircle(AppStoreRadius.featuredBanner)
            }
        }
    }

    private func radiusSampleBox(title: String, radius: CGFloat, height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption.weight(.semibold))
            Text("\(Int(radius))pt continuous")
                .font(.caption2.monospaced())
                .foregroundStyle(AppStoreColors.secondaryText)
        }
        .frame(maxWidth: .infinity, minHeight: height, alignment: .bottomLeading)
        .padding(AppStoreSpacing.sm)
        .background(AppStoreColors.cardBackground)
        .hairlineSquircle(radius)
    }

    private func appIconSample(
        label: String,
        size: CGFloat,
        radius: CGFloat,
        symbol: String,
        tint: Color
    ) -> some View {
        VStack(spacing: AppStoreSpacing.xs) {
            ZStack {
                AppStoreColors.background
                Image(systemName: symbol)
                    .font(.system(size: size * 0.42, weight: .semibold))
                    .foregroundStyle(tint)
            }
            .frame(width: size, height: size)
            .hairlineSquircle(radius)

            Text(label)
                .font(.caption2.monospaced())
                .multilineTextAlignment(.center)
                .foregroundStyle(AppStoreColors.secondaryText)
        }
    }

    // MARK: Spacing Section

    private var spacingSection: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            sectionHeader("Spacing Scale")

            let spacings: [(name: String, value: CGFloat)] = [
                ("xxs", AppStoreSpacing.xxs),
                ("xs", AppStoreSpacing.xs),
                ("sm", AppStoreSpacing.sm),
                ("md", AppStoreSpacing.md),
                ("lg / horizontalPadding", AppStoreSpacing.lg),
                ("xl", AppStoreSpacing.xl),
                ("xxl", AppStoreSpacing.xxl)
            ]

            VStack(alignment: .leading, spacing: AppStoreSpacing.xs) {
                ForEach(spacings, id: \.name) { item in
                    HStack(spacing: AppStoreSpacing.sm) {
                        Text(item.name)
                            .font(.caption.monospaced())
                            .frame(width: 155, alignment: .leading)

                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(AppStoreColors.accent.opacity(0.85))
                            .frame(width: item.value * 3, height: 12)

                        Spacer()

                        Text("\(Int(item.value))pt")
                            .font(.caption.monospaced())
                            .foregroundStyle(AppStoreColors.secondaryText)
                    }
                }
            }
            .padding(AppStoreSpacing.md)
            .background(AppStoreColors.cardBackground)
            .squircle(AppStoreRadius.featuredBanner)
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .appStoreTypography(.sectionTitle)
            .foregroundStyle(AppStoreColors.primaryText)
    }
}

// MARK: - iOS 26 Liquid Glass Modifiers (with iOS 18 Material Fallbacks)

extension View {
    /// Applies interactive iOS 26 Liquid Glass capsule styling with an `.ultraThinMaterial` fallback on iOS 18.
    @ViewBuilder
    func appStoreGlassPill() -> some View {
        if #available(iOS 26.0, *) {
            glassEffect(.regular.interactive(), in: .capsule)
        } else {
            background(.ultraThinMaterial, in: Capsule())
        }
    }

    /// Applies iOS 26 Liquid Glass card styling with continuous squircle geometry and iOS 18 material fallback.
    @ViewBuilder
    func appStoreGlassCard(radius: CGFloat = AppStoreRadius.editorialCard) -> some View {
        if #available(iOS 26.0, *) {
            glassEffect(.regular, in: .rect(cornerRadius: radius, style: .continuous))
        } else {
            background(.ultraThinMaterial, in: .rect(cornerRadius: radius, style: .continuous))
        }
    }

    /// Applies interactive circular iOS 26 Liquid Glass styling with an `.ultraThinMaterial` fallback on iOS 18.
    @ViewBuilder
    func appStoreGlassCircle() -> some View {
        if #available(iOS 26.0, *) {
            glassEffect(.regular.interactive(), in: .circle)
        } else {
            background(.ultraThinMaterial, in: Circle())
        }
    }

    /// Applies soft scroll edge blur on iOS 26+ while remaining a clean no-op on iOS 18.
    @ViewBuilder
    func appStoreSoftScrollEdge() -> some View {
        if #available(iOS 26.0, *) {
            scrollEdgeEffectStyle(.soft, for: .all)
        } else {
            self
        }
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    ThemeShowcaseView()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ThemeShowcaseView()
        .preferredColorScheme(.dark)
}
