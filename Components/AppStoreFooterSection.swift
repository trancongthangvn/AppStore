import SwiftUI

/// Signature bottom footer shared across App Store tabs featuring Quick Links,
/// 3 full-width account action buttons, and Terms & Conditions with safe bottom padding.
struct AppStoreFooterSection: View {
    let showQuickLinks: Bool

    @State private var selectedAlertTitle: String?

    init(showQuickLinks: Bool = true) {
        self.showQuickLinks = showQuickLinks
    }

    private let quickLinks: [String] = [
        "About In-App Purchases",
        "Parents' Guide to the App Store",
        "Report a Problem",
        "Manage Subscriptions"
    ]

    private let actionButtons: [String] = [
        "Redeem",
        "Send Gift",
        "Add Funds to Apple Account"
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.lg) {
            // Quick Links (optional — hidden on Today tab)
            if showQuickLinks {
                VStack(alignment: .leading, spacing: AppStoreSpacing.xs) {
                    SectionHeaderView(
                        title: "Quick Links",
                        actionTitle: nil,
                        showTopDivider: true
                    )

                    VStack(spacing: 0) {
                        ForEach(Array(quickLinks.enumerated()), id: \.offset) { index, link in
                            Button {
                                selectedAlertTitle = link
                            } label: {
                                HStack {
                                    Text(link)
                                        .font(.system(size: 16, weight: .regular))
                                        .foregroundStyle(AppStoreColors.accent)
                                    Spacer()
                                }
                                .padding(.vertical, AppStoreSpacing.sm)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            if index < quickLinks.count - 1 {
                                Divider()
                            }
                        }
                    }
                    .appStoreHorizontalPadding()
                }
            } else {
                Divider()
                    .appStoreHorizontalPadding()
            }

            // 3 Full-Width Account Action Buttons
            VStack(spacing: AppStoreSpacing.sm) {
                ForEach(actionButtons, id: \.self) { title in
                    Button {
                        selectedAlertTitle = title
                    } label: {
                        Text(title)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(AppStoreColors.primaryText)
                            .frame(maxWidth: .infinity)
                            .frame(height: 46)
                            .background(AppStoreColors.pillBackground)
                            .squircle(12)
                    }
                    .buttonStyle(.plain)
                }
            }
            .appStoreHorizontalPadding()

            // Terms & Conditions
            Button {
                selectedAlertTitle = "Terms & Conditions"
            } label: {
                HStack(spacing: 4) {
                    Text("Terms & Conditions")
                        .font(.system(size: 13, weight: .regular))
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .semibold))
                }
                .foregroundStyle(AppStoreColors.secondaryText)
            }
            .buttonStyle(.plain)
            .appStoreHorizontalPadding()
            .padding(.top, AppStoreSpacing.xs)
        }
        .padding(.bottom, AppStoreSpacing.xxl)
        .alert(
            selectedAlertTitle ?? "",
            isPresented: Binding(
                get: { selectedAlertTitle != nil },
                set: { if !$0 { selectedAlertTitle = nil } }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("This App Store link is available as a demo preview.")
        }
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    ScrollView {
        AppStoreFooterSection()
            .padding(.top, AppStoreSpacing.lg)
    }
    .background(AppStoreColors.background)
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ScrollView {
        AppStoreFooterSection()
            .padding(.top, AppStoreSpacing.lg)
    }
    .background(AppStoreColors.background)
    .preferredColorScheme(.dark)
}
