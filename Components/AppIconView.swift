import SwiftUI

/// Reusable iOS App Store squircle app icon rendered with `AppColorTheme` gradients,
/// a proportionally scaled SF Symbol, continuous corner radius (~22.5%), and hairline border.
struct AppIconView: View {
    enum Size: CGFloat, CaseIterable, Hashable, Sendable {
        case small = 44
        case medium = 62
        case large = 118
    }

    let symbol: String
    let style: AppColorTheme
    let size: CGFloat

    init(symbol: String, style: AppColorTheme, size: Size = .medium) {
        self.symbol = symbol
        self.style = style
        self.size = size.rawValue
    }

    init(symbol: String, style: AppColorTheme, size: CGFloat) {
        self.symbol = symbol
        self.style = style
        self.size = size
    }

    init(app: AppItem, size: Size = .medium) {
        self.symbol = app.iconSymbol
        self.style = app.iconStyle
        self.size = size.rawValue
    }

    init(app: AppItem, size: CGFloat) {
        self.symbol = app.iconSymbol
        self.style = app.iconStyle
        self.size = size
    }

    /// Standard iOS icon squircle corner ratio (~22.5% of icon dimension).
    private var cornerRadius: CGFloat {
        size * 0.225
    }

    var body: some View {
        ZStack {
            style.gradient

            Image(systemName: symbol)
                .font(.system(size: size * 0.48, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.white)
                .minimumScaleFactor(0.7)
                .frame(width: size * 0.72, height: size * 0.72)
                .shadow(color: .black.opacity(0.14), radius: size * 0.04, x: 0, y: size * 0.02)
        }
        .frame(width: size, height: size)
        .squircle(cornerRadius)
        .overlay {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(AppStoreColors.hairlineBorder, lineWidth: 0.5)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Preview

private struct AppIconPreviewCatalog: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppStoreSpacing.xl) {
                VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                    Text("Preset Sizes")
                        .appStoreTypography(.sectionTitle)

                    HStack(alignment: .bottom, spacing: AppStoreSpacing.xl) {
                        sizeColumn(title: ".small", subtitle: "44pt", size: .small, app: MockData.zenith)
                        sizeColumn(title: ".medium", subtitle: "62pt", size: .medium, app: MockData.lumina)
                        sizeColumn(title: ".large", subtitle: "118pt", size: .large, app: MockData.proStudio)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(AppStoreSpacing.lg)
                    .background(AppStoreColors.cardBackground)
                    .squircle(AppStoreRadius.featuredBanner)
                }

                VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                    Text("Catalog Themes")
                        .appStoreTypography(.sectionTitle)

                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: AppStoreSpacing.md), count: 4),
                        spacing: AppStoreSpacing.md
                    ) {
                        ForEach(MockData.allApps.prefix(8)) { app in
                            VStack(spacing: AppStoreSpacing.xxs) {
                                AppIconView(app: app, size: .medium)
                                Text(app.name)
                                    .font(.caption2)
                                    .foregroundStyle(AppStoreColors.secondaryText)
                                    .lineLimit(1)
                            }
                        }
                    }
                    .padding(AppStoreSpacing.md)
                    .background(AppStoreColors.cardBackground)
                    .squircle(AppStoreRadius.featuredBanner)
                }
            }
            .padding(.vertical, AppStoreSpacing.lg)
            .appStoreHorizontalPadding()
        }
        .background(AppStoreColors.groupedBackground)
    }

    private func sizeColumn(
        title: String,
        subtitle: String,
        size: AppIconView.Size,
        app: AppItem
    ) -> some View {
        VStack(spacing: AppStoreSpacing.xs) {
            AppIconView(app: app, size: size)
            VStack(spacing: 2) {
                Text(title)
                    .font(.caption.monospaced().weight(.semibold))
                Text(subtitle)
                    .font(.caption2.monospaced())
                    .foregroundStyle(AppStoreColors.secondaryText)
            }
        }
    }
}

#Preview("Light Mode") {
    AppIconPreviewCatalog()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    AppIconPreviewCatalog()
        .preferredColorScheme(.dark)
}
