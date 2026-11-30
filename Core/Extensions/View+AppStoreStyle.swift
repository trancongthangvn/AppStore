import SwiftUI

// MARK: - Hairline Squircle Modifier

/// Clips a view into a continuous rounded rectangle (squircle) and adds a subtle hairline stroke.
/// Ideal for app icons, screenshots, and framed media cards.
struct HairlineSquircleModifier: ViewModifier {
    let radius: CGFloat
    let borderColor: Color
    let lineWidth: CGFloat

    func body(content: Content) -> some View {
        content
            .clipShape(.rect(cornerRadius: radius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(borderColor, lineWidth: lineWidth)
            }
    }
}

// MARK: - Card Elevation Modifier

/// Applies an adaptive HIG-inspired shadow for elevated editorial cards.
/// Uses a soft ambient shadow in Light Mode and relies on surface contrast in Dark Mode.
struct AppStoreCardShadowModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .shadow(
                color: colorScheme == .light ? Color.black.opacity(0.12) : Color.clear,
                radius: colorScheme == .light ? 16 : 0,
                x: 0,
                y: colorScheme == .light ? 8 : 0
            )
    }
}

// MARK: - View Extensions

extension View {
    /// Clips the view using a continuous corner radius (Apple squircle).
    func squircle(_ radius: CGFloat) -> some View {
        clipShape(.rect(cornerRadius: radius, style: .continuous))
    }

    /// Clips the view into a continuous squircle and strokes an inner hairline border.
    func hairlineSquircle(
        _ radius: CGFloat,
        borderColor: Color = AppStoreColors.hairlineBorder,
        lineWidth: CGFloat = 0.5
    ) -> some View {
        modifier(
            HairlineSquircleModifier(
                radius: radius,
                borderColor: borderColor,
                lineWidth: lineWidth
            )
        )
    }

    /// Applies a semantic App Store typography preset.
    func appStoreTypography(_ style: AppStoreTypography.Style) -> some View {
        modifier(AppStoreTypographyModifier(style: style))
    }

    /// Applies standard 20pt leading and trailing screen margins.
    func appStoreHorizontalPadding() -> some View {
        padding(.horizontal, AppStoreSpacing.horizontalPadding)
    }

    /// Applies adaptive elevation shadow matching App Store Today editorial cards.
    func appStoreCardShadow() -> some View {
        modifier(AppStoreCardShadowModifier())
    }
}

// MARK: - Preview

#Preview("App Store Style Modifiers") {
    VStack(spacing: AppStoreSpacing.lg) {
        HStack(spacing: AppStoreSpacing.md) {
            ZStack {
                AppStoreColors.background
                Image(systemName: "app.badge.fill")
                    .font(.title)
                    .foregroundStyle(AppStoreColors.accent)
            }
            .frame(width: 64, height: 64)
            .hairlineSquircle(AppStoreRadius.appIconMedium)

            VStack(alignment: .leading, spacing: AppStoreSpacing.xxs) {
                Text("Featured")
                    .appStoreTypography(.eyebrow)
                    .foregroundStyle(AppStoreColors.accent)
                Text("Hairline Squircle Style")
                    .appStoreTypography(.appTitle)
                Text("14pt continuous corners with 0.5pt border")
                    .appStoreTypography(.appSubtitle)
                    .foregroundStyle(AppStoreColors.secondaryText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppStoreSpacing.md)
        .background(AppStoreColors.cardBackground)
        .squircle(AppStoreRadius.editorialCard)
        .appStoreCardShadow()
    }
    .appStoreHorizontalPadding()
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(AppStoreColors.groupedBackground)
}
