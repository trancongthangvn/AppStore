import SwiftUI

/// App Store App Privacy nutrition summary cards displaying data tracking/linking practices
/// in two uniform 16pt continuous squircle cards.
struct AppPrivacySection: View {
    let app: AppItem

    private struct PrivacyCardModel: Identifiable {
        let id: String
        let title: String
        let subtitle: String
        let iconSymbol: String
        let items: [String]
    }

    private var cards: [PrivacyCardModel] {
        let isPrivacyMinimal = app.priceValue > 0 || app.isArcade

        if isPrivacyMinimal {
            return [
                PrivacyCardModel(
                    id: "not_collected",
                    title: "Data Not Collected",
                    subtitle: "The developer does not collect any data from this app.",
                    iconSymbol: "hand.raised.fill",
                    items: ["No Tracking", "On-Device Processing"]
                ),
                PrivacyCardModel(
                    id: "diagnostics_only",
                    title: "Data Not Linked to You",
                    subtitle: "Anonymous crash logs may be used to improve stability.",
                    iconSymbol: "checkmark.shield.fill",
                    items: ["Diagnostics", "Performance"]
                )
            ]
        }

        return [
            PrivacyCardModel(
                id: "track_you",
                title: "Data Used to Track You",
                subtitle: "May be used to track you across apps and websites:",
                iconSymbol: "location.viewfinder",
                items: ["Usage Data", "Identifiers"]
            ),
            PrivacyCardModel(
                id: "linked_to_you",
                title: "Data Linked to You",
                subtitle: "May be collected and linked to your identity:",
                iconSymbol: "person.crop.circle.fill",
                items: ["Contact Info", "Usage Data", "Diagnostics"]
            )
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            Divider()

            VStack(alignment: .leading, spacing: AppStoreSpacing.xxs) {
                Text("Quyền riêng tư của ứng dụng")
                    .appStoreTypography(.sectionTitle)
                    .foregroundStyle(AppStoreColors.primaryText)

                Text("Nhà phát triển \(app.developer) cho biết phương thức bảo mật của ứng dụng có thể bao gồm việc xử lý dữ liệu như mô tả bên dưới.")
                    .font(.system(size: 13))
                    .foregroundStyle(AppStoreColors.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(alignment: .top, spacing: AppStoreSpacing.sm) {
                ForEach(cards) { card in
                    VStack(alignment: .center, spacing: AppStoreSpacing.xs) {
                        Image(systemName: card.iconSymbol)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 38, height: 38)
                            .background(AppStoreColors.accent, in: Circle())
                            .padding(.top, 2)

                        Text(card.title)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(AppStoreColors.primaryText)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)

                        Text(card.subtitle)
                            .font(.system(size: 12))
                            .foregroundStyle(AppStoreColors.secondaryText)
                            .multilineTextAlignment(.center)
                            .lineLimit(3)

                        Divider()
                            .padding(.vertical, 2)

                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(card.items, id: \.self) { item in
                                HStack(spacing: 6) {
                                    Circle()
                                        .fill(AppStoreColors.accent)
                                        .frame(width: 5, height: 5)

                                    Text(item)
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundStyle(AppStoreColors.primaryText)
                                        .lineLimit(1)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Spacer(minLength: 0)
                    }
                    .padding(AppStoreSpacing.md)
                    .frame(maxWidth: .infinity, minHeight: 208, alignment: .top)
                    .background(AppStoreColors.secondaryBackground)
                    .hairlineSquircle(16)
                }
            }
        }
        .appStoreHorizontalPadding()
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    ScrollView {
        AppPrivacySection(app: MockData.lumina)
            .padding(.vertical, AppStoreSpacing.md)
    }
    .background(AppStoreColors.background)
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ScrollView {
        AppPrivacySection(app: MockData.proStudio)
            .padding(.vertical, AppStoreSpacing.md)
    }
    .background(AppStoreColors.background)
    .preferredColorScheme(.dark)
}
