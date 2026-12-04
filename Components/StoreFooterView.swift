import SwiftUI

/// Footer shown at the end of Today / Games / Apps / Arcade: quick links, account buttons, terms.
struct StoreFooterView: View {
    enum Kind { case today, games, apps, arcade }

    let kind: Kind
    @Environment(StoreManager.self) private var storeManager: StoreManager?
    @State private var alertMessage: String?

    private var links: [String] {
        switch kind {
        case .today:
            return []
        case .games:
            return [
                L10n.text(vi: "Báo Cáo Sự Cố", en: "Report a Problem"),
                L10n.text(vi: "Ứng Dụng & Trò Chơi Cho Trẻ Em", en: "Apps & Games for Kids"),
                L10n.text(vi: "Giới Thiệu Về Mua In-App", en: "About In-App Purchases"),
                L10n.text(vi: "Đổi Phương Thức Thanh Toán", en: "Change Payment Method"),
                L10n.text(vi: "Giới Thiệu Về Cá Nhân Hóa", en: "About Personalization"),
                L10n.text(vi: "Khám Phá Apple Arcade", en: "Explore Apple Arcade")
            ]
        case .apps:
            return [
                L10n.text(vi: "Báo Cáo Sự Cố", en: "Report a Problem"),
                L10n.text(vi: "Ứng Dụng & Trò Chơi Cho Trẻ Em", en: "Apps & Games for Kids"),
                L10n.text(vi: "Giới Thiệu Về Mua In-App", en: "About In-App Purchases"),
                L10n.text(vi: "Giới Thiệu Về Chia Sẻ Trong Gia Đình", en: "About Family Sharing"),
                L10n.text(vi: "Quản Lý Gói Đăng Ký", en: "Manage Subscriptions"),
                L10n.text(vi: "Ứng Dụng Cho Trợ Năng", en: "Apps for Accessibility"),
                L10n.text(vi: "Ứng Dụng Có VoiceOver", en: "Apps with VoiceOver"),
                L10n.text(vi: "Đổi Phương Thức Thanh Toán", en: "Change Payment Method"),
                L10n.text(vi: "Giới Thiệu Về Cá Nhân Hóa", en: "About Personalization")
            ]
        case .arcade:
            return [
                L10n.text(vi: "Báo Cáo Sự Cố", en: "Report a Problem"),
                L10n.text(vi: "Giới Thiệu Về Apple Arcade", en: "About Apple Arcade"),
                L10n.text(vi: "Giới Thiệu Về Chia Sẻ Trong Gia Đình", en: "About Family Sharing"),
                L10n.text(vi: "Quản Lý Gói Đăng Ký", en: "Manage Subscriptions"),
                L10n.text(vi: "Đổi Phương Thức Thanh Toán", en: "Change Payment Method"),
                L10n.text(vi: "Giới Thiệu Về Cá Nhân Hóa", en: "About Personalization")
            ]
        }
    }

    private var buttons: [String] {
        [
            L10n.text(vi: "Quy đổi", en: "Redeem"),
            L10n.text(vi: "Gửi quà", en: "Send Gift"),
            L10n.text(vi: "Nạp tiền vào Tài khoản Apple", en: "Add Funds to Apple Account")
        ]
    }

    private var arcadeWall: some View {
        let games = storeManager?.arcadeGames ?? MockData.arcadeGames
        let row1 = Array(games.enumerated().filter { $0.offset % 2 == 0 }.map(\.element))
        let row2 = Array(games.enumerated().filter { $0.offset % 2 == 1 }.map(\.element))
        return VStack(spacing: 14) {
            HStack(spacing: 14) { ForEach(row1) { AppIconView(app: $0, size: 88) } }
                .fixedSize()
                .frame(width: TodayPixelSpec.screenWidthForWall, alignment: .center)
                .offset(x: -30)
            HStack(spacing: 14) { ForEach(row2) { AppIconView(app: $0, size: 88) } }
                .fixedSize()
                .frame(width: TodayPixelSpec.screenWidthForWall, alignment: .center)
                .offset(x: 30)
            HStack(spacing: 3) {
                Image(systemName: "apple.logo").font(.system(size: 14, weight: .semibold))
                Text("Arcade").font(.system(size: 16, weight: .semibold))
            }
            .padding(.top, 4)
            Button { alertMessage = L10n.text(vi: "Xem tất cả trò chơi", en: "See All Games") } label: {
                Text(L10n.text(vi: "Xem tất cả trò chơi", en: "See All Games"))
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(AppStoreColors.primaryText)
                    .frame(maxWidth: .infinity)
                    .frame(height: 46)
                    .background(Color(.secondarySystemFill).opacity(0.7), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(.plain)
            .padding(.horizontal, TodayPixelSpec.horizontalPadding)
        }
        .frame(width: TodayPixelSpec.screenWidthForWall)
        .clipped()
        .padding(.horizontal, -TodayPixelSpec.horizontalPadding)
        .padding(.top, 20)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if kind == .arcade { arcadeWall }
            if !links.isEmpty && kind != .arcade {
                Text(L10n.text(vi: "Liên Kết Nhanh", en: "Quick Links"))
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(AppStoreColors.primaryText)
                    .padding(.top, 20)
                    .padding(.bottom, 10)

                ForEach(Array(links.enumerated()), id: \.offset) { index, title in
                    Button { alertMessage = title } label: {
                        Text(title)
                            .font(.system(size: 20))
                            .foregroundStyle(AppStoreColors.accent)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.plain)
                    if index < links.count - 1 {
                        Divider().overlay(AppStoreColors.separator)
                    }
                }
            }

            VStack(spacing: 12) {
                ForEach(kind == .arcade ? [] : buttons, id: \.self) { title in
                    Button { alertMessage = title } label: {
                        Text(title)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(AppStoreColors.primaryText)
                            .frame(maxWidth: .infinity)
                            .frame(height: 46)
                            .background(Color(.secondarySystemFill).opacity(0.7), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, kind == .arcade ? 0 : (links.isEmpty ? 8 : 28))

            Divider().overlay(AppStoreColors.separator).padding(.top, kind == .arcade ? 28 : 36)

            Button { alertMessage = L10n.text(vi: "Điều khoản & điều kiện", en: "Terms & Conditions") } label: {
                HStack {
                    Text(L10n.text(vi: "Điều khoản & điều kiện", en: "Terms & Conditions"))
                    Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold))
                    Spacer()
                }
                .font(.system(size: 17))
                .foregroundStyle(.secondary)
                .padding(.vertical, 14)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, TodayPixelSpec.horizontalPadding)
        .padding(.bottom, 8)
        .alert(alertMessage ?? "", isPresented: Binding(get: { alertMessage != nil }, set: { if !$0 { alertMessage = nil } })) {
            Button(L10n.text(vi: "Đóng", en: "Close"), role: .cancel) {}
        } message: {
            Text(L10n.text(vi: "Tính năng này chưa khả dụng trong bản mô phỏng.", en: "This feature isn't available in the simulated store."))
        }
    }
}

private extension TodayPixelSpec {
    /// Full window width (the footer sits inside a padded column, the icon wall is edge to edge).
    @MainActor static var screenWidthForWall: CGFloat {
        (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.screen.bounds.width ?? 402
    }
}
