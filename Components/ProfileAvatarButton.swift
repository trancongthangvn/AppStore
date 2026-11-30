import SwiftUI

/// Circular 34x34pt profile avatar button placed in the top-right corner of Today,
/// Games, and Apps feeds. Tapping opens `AccountSheetView` as a modal sheet.
struct ProfileAvatarButton: View {
    let initials: String
    let theme: AppColorTheme
    let onTap: (() -> Void)?

    @State private var isShowingAccount = false

    init(
        initials: String = "DK",
        theme: AppColorTheme = .ocean,
        onTap: (() -> Void)? = nil
    ) {
        self.initials = initials
        self.theme = theme
        self.onTap = onTap
    }

    var body: some View {
        Button {
            if let onTap {
                onTap()
            } else {
                isShowingAccount = true
            }
        } label: {
            ZStack {
                Circle()
                    .fill(theme.gradient)

                Text(initials)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .frame(width: 34, height: 34)
            .overlay {
                Circle()
                    .strokeBorder(AppStoreColors.hairlineBorder, lineWidth: 0.5)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Account")
        .sheet(isPresented: $isShowingAccount) {
            AccountSheetView(initials: initials, theme: theme)
        }
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    NavigationStack {
        Color.clear
            .background(AppStoreColors.background)
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    ProfileAvatarButton()
                }
            }
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        Color.clear
            .background(AppStoreColors.background)
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    ProfileAvatarButton()
                }
            }
    }
    .preferredColorScheme(.dark)
}
