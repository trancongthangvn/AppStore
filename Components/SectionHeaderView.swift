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
        actionTitle: String? = L10n.text(vi: "Xem tất cả", en: "See All"),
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

            if let onAction, let actionTitle, !actionTitle.isEmpty {
                Button(action: onAction) {
                    headerRow(showChevron: true)
                }
                .buttonStyle(.plain)
            } else {
                headerRow(showChevron: false)
            }
        }
        .padding(.horizontal, 16)
    }

    private func headerRow(showChevron: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 5) {
                Text(title)
                    .appStoreTypography(.sectionTitle)
                    .foregroundStyle(AppStoreColors.primaryText)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .truncationMode(.tail)

                if showChevron {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(AppStoreColors.secondaryText)
                }

                Spacer(minLength: 0)
            }

            if let subtitle, !subtitle.isEmpty {
                Text(subtitle)
                    .appStoreTypography(.appSubtitle)
                    .foregroundStyle(AppStoreColors.secondaryText)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
        }
        .contentShape(Rectangle())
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
