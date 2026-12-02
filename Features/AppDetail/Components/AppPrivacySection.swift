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
                    title: L10n.text(vi: "Không thu thập dữ liệu", en: "Data Not Collected"),
                    subtitle: L10n.text(
                        vi: "Nhà phát triển không thu thập bất kỳ dữ liệu nào từ ứng dụng này.",
                        en: "The developer does not collect any data from this app."
                    ),
                    iconSymbol: "hand.raised.fill",
                    items: [
                        L10n.text(vi: "Không theo dõi", en: "No Tracking"),
                        L10n.text(vi: "Xử lý trên thiết bị", en: "On-Device Processing")
                    ]
                ),
                PrivacyCardModel(
                    id: "diagnostics_only",
                    title: L10n.text(vi: "Dữ liệu không liên kết với bạn", en: "Data Not Linked to You"),
                    subtitle: L10n.text(
                        vi: "Nhật ký sự cố ẩn danh có thể được dùng để cải thiện độ ổn định.",
                        en: "Anonymous crash logs may be used to improve stability."
                    ),
                    iconSymbol: "checkmark.shield.fill",
                    items: [
                        L10n.text(vi: "Chẩn đoán", en: "Diagnostics"),
                        L10n.text(vi: "Hiệu năng", en: "Performance")
                    ]
                )
            ]
        }

        return [
            PrivacyCardModel(
                id: "track_you",
                title: L10n.text(vi: "Dữ liệu dùng để theo dõi bạn", en: "Data Used to Track You"),
                subtitle: L10n.text(
                    vi: "Có thể được dùng để theo dõi bạn trên các ứng dụng và trang web:",
                    en: "May be used to track you across apps and websites:"
                ),
                iconSymbol: "location.viewfinder",
                items: [
                    L10n.text(vi: "Dữ liệu sử dụng", en: "Usage Data"),
                    L10n.text(vi: "Mã định danh", en: "Identifiers")
                ]
            ),
            PrivacyCardModel(
                id: "linked_to_you",
                title: L10n.text(vi: "Dữ liệu liên kết với bạn", en: "Data Linked to You"),
                subtitle: L10n.text(
                    vi: "Có thể được thu thập và liên kết với danh tính của bạn:",
                    en: "May be collected and linked to your identity:"
                ),
                iconSymbol: "person.crop.circle.fill",
                items: [
                    L10n.text(vi: "Thông tin liên hệ", en: "Contact Info"),
                    L10n.text(vi: "Dữ liệu sử dụng", en: "Usage Data"),
                    L10n.text(vi: "Chẩn đoán", en: "Diagnostics")
                ]
            )
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            Divider()

            VStack(alignment: .leading, spacing: AppStoreSpacing.xxs) {
                Text(L10n.text(vi: "Quyền riêng tư của ứng dụng", en: "App Privacy"))
                    .appStoreTypography(.sectionTitle)
                    .foregroundStyle(AppStoreColors.primaryText)

                Text(
                    L10n.text(
                        vi: "Nhà phát triển \(app.developer) cho biết phương thức bảo mật của ứng dụng có thể bao gồm việc xử lý dữ liệu như mô tả bên dưới.",
                        en: "The developer, \(app.developer), indicated that the app's privacy practices may include handling of data as described below."
                    )
                )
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
