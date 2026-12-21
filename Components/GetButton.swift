import SwiftUI
import UIKit

// MARK: - Button Style Variant

/// Visual presentation style for `GetButton` based on the surface behind it.
enum GetButtonStyle: Hashable, Sendable {
    /// Neutral pill fill with blue accent text (standard lists, shelves, and cards).
    case tinted
    /// Solid blue accent pill with white text (App Detail primary CTA).
    case prominent
    /// Translucent ultra-thin material pill with white text (Today editorial hero cards).
    case onDark
}

// MARK: - GetButton

/// Authentic iOS App Store download button synchronized globally via `AppDownloadStore`
/// with iOS 17+ `.sensoryFeedback` haptics for download start and completion.
struct GetButton: View {
    let appID: UUID
    let initialState: AppActionState
    let hasInAppPurchases: Bool
    let isCustomApp: Bool
    let testFlightURL: URL?
    let customURLScheme: String?
    let trackId: Int?
    let style: GetButtonStyle
    let showIAPCaption: Bool
    let onOpen: (() -> Void)?

    @Environment(AppDownloadStore.self) private var downloadStore: AppDownloadStore?
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase

    // Local fallback state when rendered in an isolated preview without an injected store
    @State private var fallbackStore = AppDownloadStore()
    @State private var isSpinnerRotating = false
    @State private var startImpactTrigger = 0
    @State private var isCustomAppInstalled = false
    @State private var resolvedBundleID: String?

    init(
        appID: UUID = UUID(),
        initialState: AppActionState,
        hasInAppPurchases: Bool = false,
        isCustomApp: Bool = false,
        testFlightURL: URL? = nil,
        customURLScheme: String? = nil,
        trackId: Int? = nil,
        style: GetButtonStyle = .tinted,
        showIAPCaption: Bool = false,
        onOpen: (() -> Void)? = nil
    ) {
        self.appID = appID
        self.initialState = initialState
        self.hasInAppPurchases = hasInAppPurchases
        self.isCustomApp = isCustomApp
        self.testFlightURL = testFlightURL
        self.customURLScheme = customURLScheme
        self.trackId = trackId
        self.style = style
        self.showIAPCaption = showIAPCaption
        self.onOpen = onOpen
    }

    init(
        app: AppItem,
        style: GetButtonStyle = .tinted,
        showIAPCaption: Bool = false,
        onOpen: (() -> Void)? = nil
    ) {
        self.appID = app.id
        self.initialState = app.defaultAction
        self.hasInAppPurchases = app.hasInAppPurchases
        self.isCustomApp = app.isCustomApp
        self.testFlightURL = app.testFlightURL
        self.customURLScheme = app.customURLScheme
        self.trackId = app.trackId
        self.style = style
        self.showIAPCaption = showIAPCaption
        self.onOpen = onOpen
    }

    private var activeStore: AppDownloadStore {
        downloadStore ?? fallbackStore
    }

    private var resolvedCustomSchemeURL: URL? {
        guard isCustomApp,
              let scheme = customURLScheme?.trimmingCharacters(in: .whitespacesAndNewlines),
              !scheme.isEmpty else {
            return nil
        }
        // Chấp nhận "tpbank", "tpbank:" hoặc "tpbank://..." đều được.
        return URL(string: scheme.contains(":") ? scheme : "\(scheme)://")
    }

    private var actionState: AppActionState {
        if isCustomApp && isCustomAppInstalled {
            return .open
        }
        return activeStore.state(for: appID, fallback: initialState)
    }

    private var isPreparingDownload: Bool {
        activeStore.isPreparing(appID)
    }

    private var completionSuccessTrigger: Int {
        activeStore.completionCount(for: appID)
    }

    var body: some View {
        VStack(spacing: style == .onDark ? TodayPixelSpec.iapCaptionTopSpacing : 0) {
            actionButton
                .sensoryFeedback(.impact(weight: .light), trigger: startImpactTrigger)
                .sensoryFeedback(.success, trigger: completionSuccessTrigger)
                .accessibilityLabel(accessibilityLabel)

            if shouldShowIAPCaption {
                Text(
                    style == .onDark
                        ? L10n.text(vi: "Mua in-app", en: "In-App Purchases")
                        : L10n.text(vi: "Mua\nin-app", en: "In-App\nPurchases")
                )
                    .font(.system(size: style == .onDark ? TodayPixelSpec.iapCaptionFontSize : 8.5, weight: .regular))
                    .lineSpacing(0.5)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(iapCaptionColor)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, style == .onDark ? 0 : 2)
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
            }
        }
        .fixedSize()
        .onAppear {
            resolvedBundleID = CustomAppLauncher.cachedBundleID(trackId: trackId)
            refreshCustomAppInstallationStatus()
        }
        .task(id: trackId) {
            guard isCustomApp, resolvedBundleID == nil else { return }
            resolvedBundleID = await CustomAppLauncher.resolveBundleID(trackId: trackId)
            refreshCustomAppInstallationStatus()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                refreshCustomAppInstallationStatus()
            }
        }
    }

    @ViewBuilder
    private var actionButton: some View {
        let minWidth: CGFloat = style == .onDark ? TodayPixelSpec.onDarkGetButtonMinWidth : 74
        let maxWidth: CGFloat? = style == .onDark ? TodayPixelSpec.onDarkGetButtonMaxWidth : nil
        let height: CGFloat = style == .onDark ? TodayPixelSpec.onDarkGetButtonHeight : 28

        Button(action: handleTap) {
            buttonContent
                .frame(minWidth: minWidth, maxWidth: maxWidth, minHeight: height, maxHeight: height)
                .contentShape(Capsule())
        }
        .buttonStyle(GetButtonPressStyle())
    }

    // MARK: - Subviews

    @ViewBuilder
    private var buttonContent: some View {
        switch actionState {
        case .get:
            pillLabel(L10n.text(vi: "Nhận", en: "Get"))

        case .price(let formattedPrice):
            pillLabel(formattedPrice)

        case .open:
            pillLabel(L10n.text(vi: "Mở", en: "Open"))

        case .cloud:
            cloudButton

        case .downloading(let progress):
            downloadingRing(progress: progress)
        }
    }

    @ViewBuilder
    private func pillLabel(_ title: String) -> some View {
        let minWidth: CGFloat = style == .onDark ? TodayPixelSpec.onDarkGetButtonMinWidth : 74
        let maxWidth: CGFloat? = style == .onDark ? TodayPixelSpec.onDarkGetButtonMaxWidth : nil
        let height: CGFloat = style == .onDark ? TodayPixelSpec.onDarkGetButtonHeight : 28
        let fontSize: CGFloat = style == .onDark ? TodayPixelSpec.onDarkGetButtonFontSize : 15

        let label = Text(title)
            .font(.system(size: fontSize, weight: .bold))
            .foregroundStyle(pillForegroundColor)
            .lineLimit(1)
            .contentTransition(.interpolate)
            .padding(.horizontal, AppStoreSpacing.md)
            .frame(minWidth: minWidth, maxWidth: maxWidth, minHeight: height, maxHeight: height)

        switch style {
        case .tinted:
            label
                .background(AppStoreColors.pillBackground, in: Capsule())
        case .prominent:
            label
                .background(AppStoreColors.accent, in: Capsule())
        case .onDark:
            label
                .background(
                    Color.white.opacity(TodayPixelSpec.onDarkGetButtonFillOpacity),
                    in: Capsule()
                )
        }
    }

    @ViewBuilder
    private var cloudButton: some View {
        switch style {
        case .onDark:
            Image(systemName: "icloud.and.arrow.down")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(
                    minWidth: TodayPixelSpec.onDarkGetButtonMinWidth,
                    maxWidth: TodayPixelSpec.onDarkGetButtonMaxWidth,
                    minHeight: TodayPixelSpec.onDarkGetButtonHeight,
                    maxHeight: TodayPixelSpec.onDarkGetButtonHeight
                )
                .background(
                    Color.white.opacity(TodayPixelSpec.onDarkGetButtonFillOpacity),
                    in: Capsule()
                )
        case .tinted, .prominent:
            Image(systemName: "icloud.and.arrow.down")
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(AppStoreColors.accent)
                .frame(minWidth: 74, minHeight: 30, maxHeight: 30)
        }
    }

    private func downloadingRing(progress: Double) -> some View {
        ZStack {
            if isPreparingDownload {
                Circle()
                    .trim(from: 0.15, to: 0.92)
                    .stroke(
                        ringActiveColor,
                        style: StrokeStyle(lineWidth: 2.5, lineCap: .round)
                    )
                    .rotationEffect(.degrees(isSpinnerRotating ? 360 : 0))
                    .onAppear {
                        isSpinnerRotating = false
                        withAnimation(.linear(duration: 0.7).repeatForever(autoreverses: false)) {
                            isSpinnerRotating = true
                        }
                    }
                    .onDisappear {
                        isSpinnerRotating = false
                    }
            } else {
                Circle()
                    .stroke(ringTrackColor, lineWidth: 2.5)

                Circle()
                    .trim(from: 0, to: max(0.04, min(progress, 1.0)))
                    .stroke(
                        ringActiveColor,
                        style: StrokeStyle(lineWidth: 2.5, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 0.06), value: progress)

                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(ringActiveColor)
                    .frame(width: 8.5, height: 8.5)
            }
        }
        .frame(width: 28, height: 28)
        .frame(minWidth: 74, minHeight: 30, maxHeight: 30)
        .transition(.scale(scale: 0.75).combined(with: .opacity))
    }

    // MARK: - Styling Helpers

    private var pillForegroundColor: Color {
        switch style {
        case .tinted:
            AppStoreColors.accent
        case .prominent, .onDark:
            .white
        }
    }

    private var ringTrackColor: Color {
        switch style {
        case .tinted, .prominent:
            AppStoreColors.pillBackground
        case .onDark:
            Color.white.opacity(0.28)
        }
    }

    private var ringActiveColor: Color {
        switch style {
        case .tinted, .prominent:
            AppStoreColors.accent
        case .onDark:
            .white
        }
    }

    private var iapCaptionColor: Color {
        style == .onDark ? Color.white.opacity(0.76) : AppStoreColors.secondaryText
    }

    private var shouldShowIAPCaption: Bool {
        showIAPCaption && hasInAppPurchases && actionState != .open
    }

    private var accessibilityLabel: String {
        switch actionState {
        case .get: "Get"
        case .price(let amount): "Buy for \(amount)"
        case .downloading(let progress): "Downloading \(Int(progress * 100)) percent, tap to cancel"
        case .open: "Open"
        case .cloud: "Redownload from iCloud"
        }
    }

    // MARK: - Interaction

    /// Cờ nhớ người dùng đã bấm "Tải" -> TestFlight. Dùng làm phương án dự phòng khi app chưa có
    /// `customURLScheme`: nút chuyển thành "Mở" và dẫn tới trang TestFlight (đã cài thì TestFlight hiện "Mở").
    private var testFlightRequestedKey: String { "customApp.testFlightRequested.\(appID.uuidString)" }

    private func refreshCustomAppInstallationStatus() {
        if let url = resolvedCustomSchemeURL, UIApplication.shared.canOpenURL(url) {
            isCustomAppInstalled = true
            return
        }
        guard isCustomApp else {
            isCustomAppInstalled = false
            return
        }
        // Hỏi trực tiếp hệ thống app đã cài chưa (chính xác); không hỏi được thì dùng cờ đã bấm Tải.
        if let id = resolvedBundleID, let installed = CustomAppLauncher.installedState(bundleID: id) {
            isCustomAppInstalled = installed
        } else {
            isCustomAppInstalled = testFlightURL != nil
                && UserDefaults.standard.bool(forKey: testFlightRequestedKey)
        }
    }

    /// Mở thẳng trang tham gia beta của TestFlight bằng scheme `itms-beta://` (giữ nguyên mã `/join/XXXX`),
    /// tránh trường hợp universal link chỉ bật app TestFlight mà không đi tới link. Lỗi thì quay về https.
    private func openTestFlight(_ url: URL) {
        guard url.host?.lowercased() == "testflight.apple.com",
              var comps = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            openURL(url)
            return
        }
        comps.scheme = "itms-beta"
        guard let betaURL = comps.url else {
            openURL(url)
            return
        }
        UIApplication.shared.open(betaURL, options: [:]) { success in
            if !success { UIApplication.shared.open(url) }
        }
    }

    private func handleTap() {
        switch actionState {
        case .get, .price, .cloud:
            startImpactTrigger += 1
            if isCustomApp, let testFlightURL {
                #if targetEnvironment(simulator)
                // On Simulator (no TestFlight app), keep simulated download animation for UI testing
                activeStore.startDownload(for: appID, initialState: initialState)
                #else
                UserDefaults.standard.set(true, forKey: testFlightRequestedKey)
                refreshCustomAppInstallationStatus()
                openTestFlight(testFlightURL)
                #endif
            } else {
                activeStore.startDownload(for: appID, initialState: initialState)
            }
        case .downloading:
            startImpactTrigger += 1
            activeStore.cancelDownload(for: appID, initialState: initialState)
        case .open:
            startImpactTrigger += 1
            if isCustomApp {
                if let url = resolvedCustomSchemeURL, UIApplication.shared.canOpenURL(url) {
                    openURL(url)
                } else if let id = resolvedBundleID, CustomAppLauncher.open(bundleID: id) {
                    // Đã mở thẳng app bằng bundle ID.
                } else if let testFlightURL {
                    // Chưa có scheme: mở qua TestFlight (app đã cài sẽ có nút "Mở").
                    openTestFlight(testFlightURL)
                }
            }
            onOpen?()
        }
    }
}

// MARK: - Tactile Press Style

private struct GetButtonPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1.0)
            .opacity(configuration.isPressed ? 0.84 : 1.0)
            .animation(.snappy(duration: 0.16), value: configuration.isPressed)
    }
}

// MARK: - Previews

private struct GetButtonPreviewCatalog: View {
    @State private var store = AppDownloadStore()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppStoreSpacing.xl) {
                VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                    Text(".tinted (Synced across rows)")
                        .appStoreTypography(.sectionTitle)

                    VStack(spacing: AppStoreSpacing.md) {
                        previewRow(app: MockData.lumina, style: .tinted, showIAP: true)
                        Divider()
                        previewRow(app: MockData.proStudio, style: .tinted, showIAP: true)
                        Divider()
                        previewRow(app: MockData.skycast, style: .tinted, showIAP: true)
                        Divider()
                        previewRow(app: MockData.zenith, style: .tinted, showIAP: true)
                    }
                    .padding(AppStoreSpacing.md)
                    .background(AppStoreColors.cardBackground)
                    .squircle(AppStoreRadius.featuredBanner)
                }

                VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                    Text(".prominent (Synced with Lumina above)")
                        .appStoreTypography(.sectionTitle)

                    HStack(spacing: AppStoreSpacing.lg) {
                        GetButton(app: MockData.lumina, style: .prominent, showIAPCaption: true)
                        GetButton(app: MockData.proStudio, style: .prominent, showIAPCaption: true)
                        GetButton(app: MockData.zenith, style: .prominent)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(AppStoreSpacing.md)
                    .background(AppStoreColors.cardBackground)
                    .squircle(AppStoreRadius.featuredBanner)
                }

                VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                    Text(".onDark (Hero Card)")
                        .appStoreTypography(.sectionTitle)

                    HStack(spacing: AppStoreSpacing.md) {
                        AppIconView(app: MockData.aetherfall, size: .small)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(MockData.aetherfall.name)
                                .appStoreTypography(.appTitle)
                                .foregroundStyle(.white)
                                .lineLimit(1)
                            Text(MockData.aetherfall.subtitle)
                                .appStoreTypography(.appSubtitle)
                                .foregroundStyle(.white.opacity(0.8))
                                .lineLimit(1)
                        }

                        Spacer(minLength: AppStoreSpacing.xs)

                        GetButton(app: MockData.aetherfall, style: .onDark, showIAPCaption: true)
                    }
                    .padding(AppStoreSpacing.md)
                    .background(AppColorTheme.indigo.gradient)
                    .squircle(AppStoreRadius.editorialCard)
                }
            }
            .padding(.vertical, AppStoreSpacing.lg)
            .appStoreHorizontalPadding()
        }
        .background(AppStoreColors.groupedBackground)
        .environment(store)
    }

    private func previewRow(app: AppItem, style: GetButtonStyle, showIAP: Bool) -> some View {
        HStack(spacing: AppStoreSpacing.sm) {
            AppIconView(app: app, size: .small)

            VStack(alignment: .leading, spacing: 2) {
                Text(app.name)
                    .appStoreTypography(.appTitle)
                    .lineLimit(1)
                Text(app.subtitle)
                    .appStoreTypography(.appSubtitle)
                    .foregroundStyle(AppStoreColors.secondaryText)
                    .lineLimit(1)
            }

            Spacer(minLength: AppStoreSpacing.xs)

            GetButton(app: app, style: style, showIAPCaption: showIAP)
        }
    }
}

#Preview("Light Mode") {
    GetButtonPreviewCatalog()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    GetButtonPreviewCatalog()
        .preferredColorScheme(.dark)
}
