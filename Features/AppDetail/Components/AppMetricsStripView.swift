import SwiftUI

/// Horizontal scrollable metrics strip displaying Ratings, Age, Chart Rank, Developer,
/// Language, and App Size separated by subtle vertical hairline dividers.
struct AppMetricsStripView: View {
    let app: AppItem

    var body: some View {
        VStack(spacing: 0) {
            Divider()
                .appStoreHorizontalPadding()

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .center, spacing: 0) {
                    // 1. Ratings
                    metricCell(
                        eyebrow: L10n.text(vi: "\(app.ratingCountText) XẾP HẠNG", en: "\(app.ratingCountText) RATINGS"),
                        footer: nil
                    ) {
                        VStack(spacing: 3) {
                            Text(app.formattedRating)
                                .font(.system(size: 21, weight: .bold, design: .rounded))
                                .foregroundStyle(AppStoreColors.secondaryText)

                            starRow(rating: app.rating)
                        }
                    }

                    verticalDivider

                    // 2. Age Rating
                    metricCell(
                        eyebrow: L10n.text(vi: "TUỔI", en: "AGE"),
                        footer: L10n.text(vi: "Tuổi", en: "Years Old")
                    ) {
                        Text(app.ageRating)
                            .font(.system(size: 21, weight: .bold, design: .rounded))
                            .foregroundStyle(AppStoreColors.secondaryText)
                    }

                    // 3. Chart Rank (if ranked)
                    if let rank = app.chartRank {
                        verticalDivider

                        metricCell(
                            eyebrow: L10n.text(vi: "BẢNG XẾP HẠNG", en: "CHART"),
                            footer: app.category
                        ) {
                            Text("#\(rank)")
                                .font(.system(size: 21, weight: .bold, design: .rounded))
                                .foregroundStyle(AppStoreColors.secondaryText)
                        }
                    }

                    verticalDivider

                    // 4. Developer
                    metricCell(
                        eyebrow: L10n.text(vi: "NHÀ PHÁT TRIỂN", en: "DEVELOPER"),
                        footer: app.developer
                    ) {
                        Image(systemName: "person.crop.square")
                            .font(.system(size: 21, weight: .medium))
                            .foregroundStyle(AppStoreColors.secondaryText)
                    }

                    verticalDivider

                    // 5. Language
                    metricCell(
                        eyebrow: L10n.text(vi: "NGÔN NGỮ", en: "LANGUAGE"),
                        footer: app.languageText.hasPrefix("+")
                            ? L10n.text(vi: "Tiếng Việt", en: "English")
                            : L10n.text(vi: "Chính", en: "Primary")
                    ) {
                        Text(app.languageText)
                            .font(.system(size: 19, weight: .bold, design: .rounded))
                            .foregroundStyle(AppStoreColors.secondaryText)
                            .lineLimit(1)
                    }

                    verticalDivider

                    // 6. Size
                    metricCell(
                        eyebrow: L10n.text(vi: "KÍCH CỠ", en: "SIZE"),
                        footer: L10n.text(vi: "Tải về", en: "Download")
                    ) {
                        Text(app.sizeText)
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundStyle(AppStoreColors.secondaryText)
                            .lineLimit(1)
                    }
                }
                .padding(.vertical, AppStoreSpacing.sm)
            }
            .contentMargins(.horizontal, AppStoreSpacing.horizontalPadding, for: .scrollContent)

            Divider()
                .appStoreHorizontalPadding()
        }
    }

    // MARK: - Helpers

    private var verticalDivider: some View {
        Divider()
            .frame(height: 32)
            .padding(.horizontal, AppStoreSpacing.md)
    }

    private func metricCell<Content: View>(
        eyebrow: String,
        footer: String?,
        @ViewBuilder value: () -> Content
    ) -> some View {
        VStack(spacing: AppStoreSpacing.xxs) {
            Text(eyebrow)
                .font(.system(size: 10, weight: .semibold))
                .tracking(0.5)
                .foregroundStyle(AppStoreColors.tertiaryText)
                .lineLimit(1)

            value()
                .frame(height: 30)

            if let footer {
                Text(footer)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(AppStoreColors.secondaryText)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .frame(maxWidth: 96)
            }
        }
        .frame(minWidth: 74)
    }

    private func starRow(rating: Double) -> some View {
        HStack(spacing: 1.5) {
            ForEach(0..<5, id: \.self) { index in
                let threshold = Double(index) + 0.5
                let symbol: String = {
                    if rating >= Double(index + 1) - 0.15 {
                        return "star.fill"
                    } else if rating >= threshold {
                        return "star.leadinghalf.filled"
                    } else {
                        return "star"
                    }
                }()

                Image(systemName: symbol)
                    .font(.system(size: 9))
                    .foregroundStyle(AppStoreColors.secondaryText)
            }
        }
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    AppMetricsStripView(app: MockData.lumina)
        .background(AppStoreColors.background)
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    AppMetricsStripView(app: MockData.aetherfall)
        .background(AppStoreColors.background)
        .preferredColorScheme(.dark)
}
