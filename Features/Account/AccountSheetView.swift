import SwiftUI

/// Modal Account sheet faithfully mirroring the native iOS App Store Account screen:
/// Profile header (with Account Settings & Country/Region), clean iconless menu sections,
/// Gift Card actions, Personalized Recommendations, and live Upcoming / Recent App Updates.
struct AccountSheetView: View {
    let fullName: String
    let email: String
    let initials: String
    let theme: AppColorTheme

    @Environment(AppStoreDataStore.self) private var dataStore: AppStoreDataStore?
    @Environment(\.dismiss) private var dismiss

    @State private var activeAlertTitle: String?
    @State private var updatingAppIDs: Set<UUID> = []
    @State private var updatedAppIDs: Set<UUID> = []
    @State private var expandedNotesIDs: Set<UUID> = []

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

    private var catalogApps: [AppItem] {
        let live = dataStore?.topFreeApps ?? []
        return live.isEmpty ? MockData.topFreeApps : live
    }

    private var pendingUpdateApps: [AppItem] {
        Array(catalogApps.prefix(3)).filter { !updatedAppIDs.contains($0.id) }
    }

    private var recentlyUpdatedApps: [AppItem] {
        let freshlyUpdated = Array(catalogApps.prefix(3)).filter { updatedAppIDs.contains($0.id) }
        let baseRecent = Array(catalogApps.dropFirst(3).prefix(3))
        return freshlyUpdated + baseRecent
    }

    var body: some View {
        NavigationStack {
            List {
                // 1. Apple Account Profile Header (tappable -> Account Settings + Country/Region)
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
                                    .fill(theme.gradient)

                                Text(initials)
                                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                                    .foregroundStyle(.white)
                            }
                            .frame(width: 54, height: 54)
                            .overlay {
                                Circle()
                                    .strokeBorder(AppStoreColors.hairlineBorder, lineWidth: 0.5)
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text(fullName)
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundStyle(AppStoreColors.primaryText)

                                Text(email)
                                    .font(.system(size: 13, weight: .regular))
                                    .foregroundStyle(AppStoreColors.secondaryText)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }

                // 2. Core Library & Activity (clean native App Store text rows without Settings-style icons)
                Section {
                    NavigationLink("Ứng dụng") {
                        PurchasedAppsListView(apps: catalogApps)
                    }
                    accountTextRow("Đăng ký", description: "Xem và quản lý các gói đăng ký App Store hiện tại.")
                    accountTextRow("Lịch sử mua hàng", description: "Xem lại các giao dịch mua và hoá đơn App Store gần đây.")
                    accountTextRow("Thông báo", description: "Quản lý thông báo cập nhật ứng dụng và đề xuất mới.")
                }

                // 3. Gift Cards & Apple Account Balance
                Section {
                    Button("Quy đổi thẻ quà tặng hoặc mã") {
                        activeAlertTitle = "Quy đổi thẻ quà tặng hoặc mã"
                    }
                    .foregroundStyle(AppStoreColors.accent)

                    Button("Gửi thẻ quà tặng qua email") {
                        activeAlertTitle = "Gửi thẻ quà tặng qua email"
                    }
                    .foregroundStyle(AppStoreColors.accent)

                    Button("Thêm tiền vào tài khoản") {
                        activeAlertTitle = "Thêm tiền vào tài khoản"
                    }
                    .foregroundStyle(AppStoreColors.accent)
                }

                // 4. Personalized Recommendations
                Section {
                    accountTextRow(
                        "Đề xuất được cá nhân hoá",
                        description: "Xem cách hoạt động trên App Store giúp cá nhân hoá gợi ý ứng dụng và trò chơi."
                    )
                }

                // 5. Upcoming Automatic Updates (signature App Store Account section)
                if !pendingUpdateApps.isEmpty {
                    Section {
                        ForEach(Array(pendingUpdateApps.enumerated()), id: \.element.id) { index, app in
                            updateAppRow(
                                app: app,
                                dateLabel: index == 0 ? "Hôm nay" : "Hôm qua",
                                isUpdated: false
                            )
                        }
                    } header: {
                        HStack {
                            Text(L10n.text(vi: "CẬP NHẬT TỰ ĐỘNG SẮP TỚI", en: "UPCOMING AUTOMATIC UPDATES"))
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(AppStoreColors.secondaryText)

                            Spacer()

                            Button("Cập nhật tất cả") {
                                triggerUpdateAll()
                            }
                            .font(.system(size: 14, weight: .regular))
                            .foregroundStyle(AppStoreColors.accent)
                            .textCase(nil)
                        }
                    }
                }

                // 6. Updated Recently
                if !recentlyUpdatedApps.isEmpty {
                    Section {
                        ForEach(Array(recentlyUpdatedApps.enumerated()), id: \.element.id) { index, app in
                            updateAppRow(
                                app: app,
                                dateLabel: updatedAppIDs.contains(app.id) ? "Vừa xong" : (index == 0 ? "Hôm qua" : "\(index + 1) ngày trước"),
                                isUpdated: true
                            )
                        }
                    } header: {
                        Text(L10n.text(vi: "ĐÃ CẬP NHẬT GẦN ĐÂY", en: "UPDATED RECENTLY"))
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(AppStoreColors.secondaryText)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .refreshable {
                await dataStore?.refresh()
            }
            .navigationTitle(L10n.text(vi: "Tài khoản", en: "Account"))
            .navigationBarTitleDisplayMode(.inline)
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

    @Environment(AppStoreDataStore.self) private var dataStore: AppStoreDataStore?

    private var selectedCountryBinding: Binding<String> {
        Binding(
            get: { dataStore?.countryCode ?? "vn" },
            set: { newCode in
                Task {
                    await dataStore?.switchCountry(to: newCode)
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
                if let dataStore, dataStore.isLoading {
                    Text(
                        L10n.text(
                            vi: "Đang làm mới bảng xếp hạng cho App Store (\(dataStore.countryCode.uppercased()))...",
                            en: "Refreshing charts for \(dataStore.countryCode.uppercased()) App Store..."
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
        .environment(AppStoreDataStore())
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    AccountSheetView()
        .environment(AppDownloadStore())
        .environment(AppStoreDataStore())
        .preferredColorScheme(.dark)
}
