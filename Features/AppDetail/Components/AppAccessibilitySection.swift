import SwiftUI

/// iOS 26 App Store Accessibility Nutrition Labels section displaying developer-declared
/// accessibility features in a clean horizontal/grid card layout.
struct AppAccessibilitySection: View {
    let app: AppItem

    private struct AccessibilityFeature: Identifiable, Hashable {
        let id: String
        let title: String
        let iconSymbol: String
    }

    private static var allFeatures: [AccessibilityFeature] {
        [
            AccessibilityFeature(
                id: "voiceover",
                title: "VoiceOver",
                iconSymbol: "waveform.circle.fill"
            ),
            AccessibilityFeature(
                id: "larger_text",
                title: L10n.text(vi: "Chữ lớn hơn", en: "Larger Text"),
                iconSymbol: "textformat.size"
            ),
            AccessibilityFeature(
                id: "dark_interface",
                title: L10n.text(vi: "Giao diện tối", en: "Dark Interface"),
                iconSymbol: "circle.lefthalf.filled"
            ),
            AccessibilityFeature(
                id: "contrast",
                title: L10n.text(vi: "Độ tương phản cao", en: "Sufficient Contrast"),
                iconSymbol: "circle.righthalf.filled"
            ),
            AccessibilityFeature(
                id: "reduced_motion",
                title: L10n.text(vi: "Giảm chuyển động", en: "Reduced Motion"),
                iconSymbol: "figure.walk.motion"
            ),
            AccessibilityFeature(
                id: "differentiate_color",
                title: L10n.text(vi: "Phân biệt không cần màu sắc", en: "Differentiate Without Color Alone"),
                iconSymbol: "eye.circle.fill"
            )
        ]
    }

    /// Deterministically selects 3 to 5 supported accessibility features for each app.
    private var supportedFeatures: [AccessibilityFeature] {
        let seed = abs(app.trackId ?? app.name.hashValue)
        let count = 3 + (seed % 3) // 3, 4, or 5 features
        let startOffset = seed % 2
        var selected: [AccessibilityFeature] = []
        for index in 0..<count {
            let feature = Self.allFeatures[(startOffset + index) % Self.allFeatures.count]
            selected.append(feature)
        }
        return selected
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            Divider()
                .appStoreHorizontalPadding()

            VStack(alignment: .leading, spacing: AppStoreSpacing.xxs) {
                Text(L10n.text(vi: "Trợ năng", en: "Accessibility"))
                    .appStoreTypography(.sectionTitle)
                    .foregroundStyle(AppStoreColors.primaryText)

                Text(
                    L10n.text(
                        vi: "Nhà phát triển cho biết ứng dụng này hỗ trợ các tính năng trợ năng sau.",
                        en: "The developer indicated that this app supports the following accessibility features."
                    )
                )
                    .font(.system(size: 13))
                    .foregroundStyle(AppStoreColors.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .appStoreHorizontalPadding()

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppStoreSpacing.sm) {
                    ForEach(supportedFeatures) { feature in
                        VStack(alignment: .leading, spacing: AppStoreSpacing.xs) {
                            Image(systemName: feature.iconSymbol)
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(AppStoreColors.accent)
                                .frame(width: 32, height: 32)
                                .background(
                                    AppStoreColors.accent.opacity(0.12),
                                    in: Circle()
                                )

                            Text(feature.title)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(AppStoreColors.primaryText)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)

                            Spacer(minLength: 0)
                        }
                        .padding(AppStoreSpacing.sm)
                        .frame(width: 132, height: 102, alignment: .topLeading)
                        .background(AppStoreColors.secondaryBackground)
                        .hairlineSquircle(16)
                    }
                }
            }
            .contentMargins(.horizontal, AppStoreSpacing.horizontalPadding, for: .scrollContent)
        }
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    ScrollView {
        AppAccessibilitySection(app: MockData.lumina)
            .padding(.vertical, AppStoreSpacing.md)
    }
    .background(AppStoreColors.background)
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ScrollView {
        AppAccessibilitySection(app: MockData.proStudio)
            .padding(.vertical, AppStoreSpacing.md)
    }
    .background(AppStoreColors.background)
    .preferredColorScheme(.dark)
}
