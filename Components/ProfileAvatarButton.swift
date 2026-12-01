import SwiftUI

/// Circular 38×38pt neutral App Store profile button placed inline with the page title
/// on Today, Games, Apps, Arcade, and Search. Tapping opens `AccountSheetView`.
struct ProfileAvatarButton: View {
    let initials: String
    let theme: AppColorTheme
    let onTap: (() -> Void)?

    @Environment(\.displayScale) private var displayScale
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
                    .fill(Color(uiColor: .secondarySystemFill))

                Image(systemName: "person.fill")
                    .font(.system(size: TodayPixelSpec.avatarSymbolSize, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: TodayPixelSpec.avatarSize, height: TodayPixelSpec.avatarSize)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Tài khoản")
        .sheet(isPresented: $isShowingAccount) {
            AccountSheetView(initials: initials, theme: theme)
        }
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    HStack {
        Text("Hôm nay")
            .font(.system(size: TodayPixelSpec.pageTitleFontSize, weight: .bold))
        Spacer()
        ProfileAvatarButton()
    }
    .padding(.horizontal, TodayPixelSpec.horizontalPadding)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(AppStoreColors.background)
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    HStack {
        Text("Hôm nay")
            .font(.system(size: TodayPixelSpec.pageTitleFontSize, weight: .bold))
        Spacer()
        ProfileAvatarButton()
    }
    .padding(.horizontal, TodayPixelSpec.horizontalPadding)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(AppStoreColors.background)
    .preferredColorScheme(.dark)
}
