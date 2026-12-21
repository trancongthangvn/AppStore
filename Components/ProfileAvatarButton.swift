import SwiftUI

/// Circular 38×38pt neutral App Store profile button placed inline with the page title
/// on Today, Games, Apps, Arcade, and Search. Tapping opens `AccountSheetView`.
struct ProfileAvatarButton: View {
    let initials: String
    let theme: AppColorTheme
    let onTap: (() -> Void)?

    @Environment(\.displayScale) private var displayScale
    @Environment(AuthSession.self) private var auth: AuthSession?
    @State private var isShowingAccount = false

    init(
        initials: String = "HK",
        theme: AppColorTheme = .ocean,
        onTap: (() -> Void)? = nil
    ) {
        self.initials = initials
        self.theme = theme
        self.onTap = onTap
    }

    var body: some View {
        if let onTap {
            avatarButton(action: onTap)
        } else {
            avatarButton {
                isShowingAccount = true
            }
            .sheet(isPresented: $isShowingAccount) {
                AccountSheetView(initials: initials, theme: theme)
            }
        }
    }

    private func avatarButton(action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack {
                // Chữ cái tên chỉ hiện khi đã đăng nhập; chưa đăng nhập hiện hình người mặc định.
                if let user = auth?.user {
                    Circle()
                        .fill(Color(uiColor: .secondarySystemFill))

                    Text(user.initials)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.white.opacity(0.9))
                } else {
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .foregroundStyle(Color(uiColor: .systemGray3))
                }
            }
            .frame(width: TodayPixelSpec.avatarSize, height: TodayPixelSpec.avatarSize)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
            .offset(y: TodayPixelSpec.avatarYOffset)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L10n.text(vi: "Tài khoản", en: "Account"))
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
