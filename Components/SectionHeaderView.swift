import SwiftUI

/// Standard App Store section header with optional top hairline divider,
/// bold section title, optional subtitle, and trailing accent action button ("See All").
struct SectionHeaderView: View {
    let title: String
    let subtitle: String?
    let actionTitle: String?
    let showTopDivider: Bool
    let onAction: (() -> Void)?

    init(
        title: String,
        subtitle: String? = nil,
        actionTitle: String? = "See All",
        showTopDivider: Bool = true,
        onAction: (() -> Void)? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.actionTitle = actionTitle
        self.showTopDivider = showTopDivider
        self.onAction = onAction
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            if showTopDivider {
                Divider()
            }

            HStack(alignment: .firstTextBaseline, spacing: AppStoreSpacing.sm) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .appStoreTypography(.sectionTitle)
                        .foregroundStyle(AppStoreColors.primaryText)

                    if let subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .appStoreTypography(.appSubtitle)
                            .foregroundStyle(AppStoreColors.secondaryText)
                    }
                }

                Spacer(minLength: AppStoreSpacing.xs)

                if let onAction, let actionTitle, !actionTitle.isEmpty {
                    Button(action: onAction) {
                        Text(actionTitle)
                            .font(.system(size: 16, weight: .regular))
                            .foregroundStyle(AppStoreColors.accent)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .appStoreHorizontalPadding()
    }
}

// MARK: - Previews

private struct SectionHeaderPreviewCatalog: View {
    @State private var tappedSection: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppStoreSpacing.xl) {
                if let tappedSection {
                    Text("Action tapped: \(tappedSection)")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AppStoreColors.accent)
                        .padding(.horizontal, AppStoreSpacing.sm)
                        .padding(.vertical, AppStoreSpacing.xs)
                        .background(AppStoreColors.pillBackground, in: Capsule())
                        .appStoreHorizontalPadding()
                }

                SectionHeaderView(
                    title: "Top Free Apps",
                    subtitle: "Most popular on iPhone today",
                    showTopDivider: false,
                    onAction: { tappedSection = "Top Free Apps" }
                )

                SectionHeaderView(
                    title: "Essential Apps",
                    onAction: { tappedSection = "Essential Apps" }
                )

                SectionHeaderView(
                    title: "Handpicked for You",
                    subtitle: "No action button variant"
                )

                SectionHeaderView(
                    title: "Ratings & Reviews",
                    subtitle: "Custom action label variant",
                    actionTitle: "Write a Review",
                    onAction: { tappedSection = "Write a Review" }
                )
            }
            .padding(.vertical, AppStoreSpacing.lg)
        }
        .background(AppStoreColors.background)
    }
}

#Preview("Light Mode") {
    SectionHeaderPreviewCatalog()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    SectionHeaderPreviewCatalog()
        .preferredColorScheme(.dark)
}
