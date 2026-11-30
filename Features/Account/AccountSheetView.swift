import SwiftUI

/// Modal Account sheet mirroring the native iOS App Store Account screen.
struct AccountSheetView: View {
    let fullName: String
    let email: String
    let initials: String
    let theme: AppColorTheme

    @Environment(\.dismiss) private var dismiss

    init(
        fullName: String = "Duy Khanh",
        email: String = "duykhanh@icloud.com",
        initials: String = "DK",
        theme: AppColorTheme = .ocean
    ) {
        self.fullName = fullName
        self.email = email
        self.initials = initials
        self.theme = theme
    }

    var body: some View {
        NavigationStack {
            List {
                // Apple Account Header
                Section {
                    HStack(spacing: AppStoreSpacing.sm) {
                        ZStack {
                            Circle()
                                .fill(theme.gradient)

                            Text(initials)
                                .font(.system(size: 19, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white)
                        }
                        .frame(width: 50, height: 50)
                        .overlay {
                            Circle()
                                .strokeBorder(AppStoreColors.hairlineBorder, lineWidth: 0.5)
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text(fullName)
                                .appStoreTypography(.appTitle)
                                .foregroundStyle(AppStoreColors.primaryText)

                            Text(email)
                                .appStoreTypography(.appSubtitle)
                                .foregroundStyle(AppStoreColors.secondaryText)
                        }
                    }
                    .padding(.vertical, AppStoreSpacing.xxs)
                }

                // Core Library & Purchases
                Section {
                    accountNavigationRow("Apps", systemImage: "square.stack.3d.up.fill", tint: .blue)
                    accountNavigationRow("Subscriptions", systemImage: "arrow.triangle.2.circlepath", tint: .indigo)
                    accountNavigationRow("Purchase History", systemImage: "clock.arrow.circlepath", tint: .teal)
                }

                // Gift Card & Account Actions
                Section {
                    Button {} label: {
                        Text("Redeem Gift Card or Code")
                            .foregroundStyle(AppStoreColors.accent)
                    }
                }

                // Preferences
                Section {
                    accountNavigationRow("Notifications", systemImage: "bell.badge.fill", tint: .red)
                    accountNavigationRow("Personalized Recommendations", systemImage: "sparkles", tint: .purple)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Account")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private func accountNavigationRow(
        _ title: String,
        systemImage: String,
        tint: Color
    ) -> some View {
        NavigationLink {
            ContentUnavailableView(
                title,
                systemImage: systemImage,
                description: Text("Manage your \(title.lowercased()) settings in this section.")
            )
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
        } label: {
            Label {
                Text(title)
                    .foregroundStyle(AppStoreColors.primaryText)
            } icon: {
                Image(systemName: systemImage)
                    .foregroundStyle(tint)
            }
        }
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    AccountSheetView()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    AccountSheetView()
        .preferredColorScheme(.dark)
}
