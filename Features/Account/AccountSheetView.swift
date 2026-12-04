import SwiftUI

/// Modal Account sheet faithfully mirroring the native iOS App Store Account screen:
/// Profile header (with Account Settings & Country/Region), clean iconless menu sections,
/// Gift Card actions, Personalized Recommendations, and live Upcoming / Recent App Updates.
struct AccountSheetView: View {
    private let defaultFullName: String
    private let defaultEmail: String
    private let defaultInitials: String
    let theme: AppColorTheme

    @Environment(AuthSession.self) private var auth: AuthSession?
    @State private var isShowingAuth = false

    private var fullName: String { auth?.user?.name ?? defaultFullName }
    private var email: String { auth?.user?.email ?? defaultEmail }
    private var initials: String { auth?.user?.initials ?? defaultInitials }
    private var isSignedIn: Bool { auth?.isSignedIn == true }

    @Environment(StoreManager.self) private var storeManager: StoreManager?
    @Environment(\.dismiss) private var dismiss

    @State private var activeAlertTitle: String?
    @State private var updatingAppIDs: Set<UUID> = []
    @State private var updatedAppIDs: Set<UUID> = []
    @State private var expandedNotesIDs: Set<UUID> = []
    @State private var customApps: [AppItem] = []

    init(
        fullName: String = "Hà Khánh",
        email: String = "hakhanh@icloud.com",
        initials: String = "HK",
        theme: AppColorTheme = .ocean
    ) {
        self.defaultFullName = fullName
        self.defaultEmail = email
        self.defaultInitials = initials
        self.theme = theme
    }

    private var catalogApps: [AppItem] {
        let live = storeManager?.topFreeApps ?? []
        return live.isEmpty ? MockData.topFreeApps : live
    }

    /// Chỉ Custom App (admin cấp) mới có "cập nhật": phiên bản admin đặt khác phiên bản đã cài trên máy.
    private var pendingUpdateApps: [AppItem] {
        customApps.filter {
            !updatedAppIDs.contains($0.id) && CustomAppUpdateTracker.hasUpdate($0)
        }
    }

    private func refreshCustomApps() {
        let apps = CustomAppsCatalog.placements.map(\.app)
        CustomAppUpdateTracker.seedBaseline(apps)
        customApps = apps
    }

    private func dateLabel(for app: AppItem) -> String {
        let days = CustomAppUpdateTracker.daysPending(app)
        switch days {
        case 0: return L10n.text(vi: "Hôm nay", en: "Today")
        case 1: return L10n.text(vi: "Hôm qua", en: "Yesterday")
        default: return L10n.text(vi: "\(days) ngày trước", en: "\(days) days ago")
        }
    }

    var body: some View {
        NavigationStack {
            List {
                // 1. Apple Account Profile Header (tappable -> Account Settings + Country/Region)
                if !isSignedIn {
                    Section {
                        Button {
                            isShowingAuth = true
                        } label: {
                            HStack(spacing: AppStoreSpacing.sm) {
                                Image(systemName: "person.crop.circle.fill")
                                    .font(.system(size: 54))
                                    .foregroundStyle(Color(uiColor: .systemGray3))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(L10n.text(vi: "Đăng nhập", en: "Sign In"))
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundStyle(AppStoreColors.accent)
                                    if let why = auth?.lastNotice {
                                        Text(why)
                                            .font(.system(size: 13))
                                            .foregroundStyle(.red)
                                    } else {
                                        Text(L10n.text(vi: "Đăng nhập hoặc đăng ký tài khoản", en: "Sign in or create an account"))
                                            .font(.system(size: 13))
                                            .foregroundStyle(AppStoreColors.secondaryText)
                                    }
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }
                if isSignedIn {
                Section {
                    NavigationLink {
                        AccountSettingsDetailView(
                            fullName: fullName,
                            email: email,
                            initials: initials,
                            theme: theme
                        )
                    } label: {
                        HStack(spacing: AppStoreSpacing.sm) {
                            ZStack {
                                Circle()
                                    .fill(LinearGradient(colors: [Color(uiColor: .systemGray2), Color(uiColor: .systemGray)], startPoint: .top, endPoint: .bottom))

                                Text(initials)
                                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                                    .foregroundStyle(.white)
                            }
                            .frame(width: 56, height: 56)
                            .overlay {
                                Circle()
                                    .strokeBorder(AppStoreColors.hairlineBorder, lineWidth: 0.5)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text(fullName)
                                    .font(.system(size: 17, weight: .regular))
                                    .foregroundStyle(AppStoreColors.primaryText)

                                Text(email)
                                    .font(.system(size: 13, weight: .regular))
                                    .foregroundStyle(AppStoreColors.secondaryText)
                            }
                        }
                    }
                    .navigationLinkIndicatorVisibility(.hidden)
                    .listRowInsets(EdgeInsets(top: 10, leading: 20, bottom: 10, trailing: 20))
                }
                }

                // 2. Core Library & Activity (clean native App Store text rows without Settings-style icons)
                Section {
                    NavigationLink("Ứng dụng") {
                        PurchasedAppsListView(apps: catalogApps)
                    }
                    accountTextRow("Lịch sử mua", description: "Xem lại các giao dịch mua và hoá đơn App Store gần đây.")
                    accountTextRow("Thông báo", description: "Quản lý thông báo cập nhật ứng dụng và đề xuất mới.")
                }

                // 3. Gift Cards & Apple Account Balance
                Section {
                    Button("Quy đổi thẻ quà tặng hoặc mã") {
                        activeAlertTitle = "Quy đổi thẻ quà tặng hoặc mã"
                    }
                    .foregroundStyle(AppStoreColors.accent)

                    Button("Gửi thẻ quà tặng bằng email") {
                        activeAlertTitle = "Gửi thẻ quà tặng bằng email"
                    }
                    .foregroundStyle(AppStoreColors.accent)

                    Button("Nạp tiền vào Tài khoản Apple") {
                        activeAlertTitle = "Nạp tiền vào Tài khoản Apple"
                    }
                    .foregroundStyle(AppStoreColors.accent)
                }

                // 4. Personalized Recommendations
                Section {
                    accountTextRow(
                        "Đề xuất được cá nhân hóa",
                        description: "Xem cách hoạt động trên App Store giúp cá nhân hóa gợi ý ứng dụng và trò chơi."
                    )
                }

                // 5. Bản cập nhật tự động sắp tới (chỉ Custom App)
                if !pendingUpdateApps.isEmpty {
                    Section {
                        Button {
                            triggerUpdateAll()
                        } label: {
                            HStack {
                                Text(L10n.text(vi: "Cập nhật tất cả", en: "Update All"))
                                    .foregroundStyle(AppStoreColors.accent)
                                Spacer()
                                Text("\(pendingUpdateApps.count)")
                                    .foregroundStyle(AppStoreColors.secondaryText)
                            }
                        }
                        ForEach(pendingUpdateApps) { app in
                            updateAppRow(app: app, dateLabel: dateLabel(for: app), isUpdated: false)
                        }
                    } header: {
                        Text(L10n.text(vi: "BẢN CẬP NHẬT TỰ ĐỘNG SẮP TỚI", en: "UPCOMING AUTOMATIC UPDATES"))
                            .font(.system(size: 13, weight: .regular))
                            .foregroundStyle(AppStoreColors.secondaryText)
                    }
                }

                // 6. Sign out (last row, like the original)
                if isSignedIn {
                    Section {
                        Button("Đăng xuất") {
                            auth?.signOut()
                        }
                        .foregroundStyle(AppStoreColors.accent)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .listSectionSpacing(.custom(35))
            .environment(\.defaultMinListRowHeight, 42)
            .refreshable {
                await storeManager?.refresh()
                refreshCustomApps()
            }
            .onAppear { refreshCustomApps() }
            .navigationTitle(L10n.text(vi: "Tài khoản", en: "Account"))
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $isShowingAuth) { AuthSheetView() }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Xong") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .alert(
                activeAlertTitle ?? "",
                isPresented: Binding(
                    get: { activeAlertTitle != nil },
                    set: { if !$0 { activeAlertTitle = nil } }
                )
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(L10n.text(vi: "Đăng nhập bằng Tài khoản Apple để tiếp tục.", en: "Sign in with your Apple Account to continue."))
            }
        }
    }

    // MARK: - Subviews

    private func accountTextRow(_ title: String, description: String) -> some View {
        NavigationLink(title) {
            ContentUnavailableView(
                title,
                systemImage: "person.crop.circle",
                description: Text(description)
            )
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func updateAppRow(app: AppItem, dateLabel: String, isUpdated: Bool) -> some View {
        let isUpdating = updatingAppIDs.contains(app.id)
        let isExpanded = expandedNotesIDs.contains(app.id)

        return VStack(alignment: .leading, spacing: AppStoreSpacing.xs) {
            HStack(spacing: AppStoreSpacing.sm) {
                AppIconView(app: app, size: .small)

                VStack(alignment: .leading, spacing: 2) {
                    Text(app.name)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(AppStoreColors.primaryText)
                        .lineLimit(1)

                    Text(dateLabel)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(AppStoreColors.secondaryText)
                }

                Spacer(minLength: AppStoreSpacing.xs)

                if isUpdated {
                    Button {
                        activeAlertTitle = "Mở \(app.name)"
                    } label: {
                        Text(L10n.text(vi: "Mở", en: "Open"))
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(AppStoreColors.accent)
                            .padding(.horizontal, 16)
                            .frame(minWidth: 74, minHeight: 28, maxHeight: 28)
                            .background(AppStoreColors.pillBackground)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                } else if isUpdating {
                    ProgressView()
                        .controlSize(.small)
                        .frame(width: 74, height: 28)
                } else {
                    Button {
                        triggerUpdate(for: app.id)
                    } label: {
                        Text(L10n.text(vi: "Cập nhật", en: "Update"))
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(AppStoreColors.accent)
                            .padding(.horizontal, 14)
                            .frame(minWidth: 74, minHeight: 28, maxHeight: 28)
                            .background(AppStoreColors.pillBackground)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }

            // Release notes preview with expandable "more" button
            if !app.whatsNew.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text(app.whatsNew)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(AppStoreColors.primaryText.opacity(0.9))
                        .lineLimit(isExpanded ? nil : 2)

                    HStack {
                        Text(L10n.text(vi: "Phiên bản \(app.version) · \(app.sizeText)", en: "Version \(app.version) · \(app.sizeText)"))
                            .font(.system(size: 12, weight: .regular))
                            .foregroundStyle(AppStoreColors.secondaryText)

                        Spacer()

                        if !isExpanded && app.whatsNew.count > 75 {
                            Button("more") {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    _ = expandedNotesIDs.insert(app.id)
                                }
                            }
                            .font(.system(size: 13, weight: .regular))
                            .foregroundStyle(AppStoreColors.accent)
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.top, 2)
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Update Simulation

    private func triggerUpdate(for appID: UUID) {
        guard !updatingAppIDs.contains(appID) else { return }
        updatingAppIDs.insert(appID)
        Task {
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.25)) {
                    _ = updatingAppIDs.remove(appID)
                    _ = updatedAppIDs.insert(appID)
                    if let app = customApps.first(where: { $0.id == appID }) {
                        CustomAppUpdateTracker.markInstalled(app)
                    }
                }
            }
        }
    }

    private func triggerUpdateAll() {
        for app in pendingUpdateApps {
            triggerUpdate(for: app.id)
        }
    }
}

// MARK: - Account Settings Detail (Country/Region lives here, matching real App Store)

private struct AccountSettingsDetailView: View {
    let fullName: String
    let email: String
    let initials: String
    let theme: AppColorTheme

    @Environment(StoreManager.self) private var storeManager: StoreManager?

    private var selectedCountryBinding: Binding<String> {
        Binding(
            get: { storeManager?.countryCode ?? "vn" },
            set: { newCode in
                Task {
                    await storeManager?.switchCountry(to: newCode)
                }
            }
        )
    }

    var body: some View {
        List {
            Section {
                HStack(spacing: AppStoreSpacing.sm) {
                    ZStack {
                        Circle()
                            .fill(theme.gradient)
                        Text(initials)
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                    }
                    .frame(width: 48, height: 48)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(fullName)
                            .font(.system(size: 17, weight: .semibold))
                        Text(email)
                            .font(.system(size: 13))
                            .foregroundStyle(AppStoreColors.secondaryText)
                    }
                }
            }

            Section {
                HStack {
                    Text(L10n.text(vi: "Quốc gia/Vùng", en: "Country/Region"))
                        .foregroundStyle(AppStoreColors.primaryText)

                    Spacer()

                    Picker(L10n.text(vi: "Quốc gia/Vùng", en: "Country/Region"), selection: selectedCountryBinding) {
                        Text(L10n.text(vi: "Việt Nam", en: "Vietnam")).tag("vn")
                        Text(L10n.text(vi: "Hoa Kỳ", en: "United States")).tag("us")
                    }
                    .pickerStyle(.menu)
                    .labelsHidden()
                }

                HStack {
                    Text(L10n.text(vi: "Số dư Tài khoản Apple", en: "Apple Account Balance"))
                    Spacer()
                    Text(L10n.text(vi: "0 đ", en: "$0.00"))
                        .foregroundStyle(AppStoreColors.secondaryText)
                }
            } footer: {
                if let storeManager, storeManager.isLoading {
                    Text(
                        L10n.text(
                            vi: "Đang làm mới bảng xếp hạng cho App Store (\(storeManager.countryCode.uppercased()))...",
                            en: "Refreshing charts for \(storeManager.countryCode.uppercased()) App Store..."
                        )
                    )
                } else {
                    Text(
                        L10n.text(
                            vi: "Đổi vùng cửa hàng để duyệt Bảng xếp hạng và Tìm kiếm từ Việt Nam hoặc Hoa Kỳ.",
                            en: "Change your storefront to browse live Top Charts and Search results from Vietnam or the United States."
                        )
                    )
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(L10n.text(vi: "Cài đặt tài khoản", en: "Account Settings"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Purchased Apps List

private struct PurchasedAppsListView: View {
    let apps: [AppItem]

    @State private var searchText = ""

    private var filtered: [AppItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return apps }
        return apps.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        List {
            ForEach(filtered) { app in
                AppRowView(
                    app: app,
                    iconSize: .small,
                    titleLineLimit: 1,
                    showDivider: false,
                    showIAPCaption: false
                )
            }
        }
        .listStyle(.plain)
        .searchable(text: $searchText, prompt: L10n.text(vi: "Tìm kiếm", en: "Search"))
        .navigationTitle(L10n.text(vi: "Ứng dụng của tôi", en: "My Apps"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    AccountSheetView()
        .environment(AppDownloadStore())
        .environment(StoreManager())
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    AccountSheetView()
        .environment(AppDownloadStore())
        .environment(StoreManager())
        .preferredColorScheme(.dark)
}


// MARK: - Custom App update tracking

/// Theo dõi phiên bản Custom App đã "cài" trên máy. Lần đầu thấy app = coi như đã cập nhật (không báo).
/// Khi admin nâng `version` của app, mục "Bản cập nhật tự động sắp tới" xuất hiện cho tới khi người dùng cập nhật.
private enum CustomAppUpdateTracker {
    private static let versionsKey = "customAppInstalledVersions"
    private static let sinceKey = "customAppPendingSince"
    private static var defaults: UserDefaults { .standard }

    private static var versions: [String: String] {
        get { defaults.dictionary(forKey: versionsKey) as? [String: String] ?? [:] }
        set { defaults.set(newValue, forKey: versionsKey) }
    }
    private static var since: [String: Double] {
        get { defaults.dictionary(forKey: sinceKey) as? [String: Double] ?? [:] }
        set { defaults.set(newValue, forKey: sinceKey) }
    }

    static func seedBaseline(_ apps: [AppItem]) {
        var v = versions, s = since
        for app in apps {
            let id = app.id.uuidString
            if v[id] == nil { v[id] = app.version }
            if v[id] != app.version { if s[id] == nil { s[id] = Date().timeIntervalSince1970 } }
            else { s[id] = nil }
        }
        versions = v; since = s
    }

    static func hasUpdate(_ app: AppItem) -> Bool {
        guard let installed = versions[app.id.uuidString] else { return false }
        return installed != app.version
    }

    static func markInstalled(_ app: AppItem) {
        var v = versions, s = since
        v[app.id.uuidString] = app.version
        s[app.id.uuidString] = nil
        versions = v; since = s
    }

    static func daysPending(_ app: AppItem) -> Int {
        guard let t = since[app.id.uuidString] else { return 0 }
        let start = Calendar.current.startOfDay(for: Date(timeIntervalSince1970: t))
        return max(0, Calendar.current.dateComponents([.day], from: start, to: Calendar.current.startOfDay(for: Date())).day ?? 0)
    }
}
