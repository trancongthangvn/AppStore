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
    let launchMode: CustomLaunchMode?
    let app: AppItem?
    let style: GetButtonStyle
    let showIAPCaption: Bool
    let onOpen: (() -> Void)?

    @Environment(AppDownloadStore.self) private var downloadStore: AppDownloadStore?
    @Environment(StoreManager.self) private var storeManager: StoreManager?
    @Environment(\.openURL) private var openURL

    // Local fallback state when rendered in an isolated preview without an injected store
    @State private var fallbackStore = AppDownloadStore()
    @State private var isSpinnerRotating = false
    @State private var startImpactTrigger = 0

    init(
        appID: UUID = UUID(),
        initialState: AppActionState,
        hasInAppPurchases: Bool = false,
        style: GetButtonStyle = .tinted,
        showIAPCaption: Bool = false,
        onOpen: (() -> Void)? = nil
    ) {
        self.appID = appID
        self.initialState = initialState
        self.hasInAppPurchases = hasInAppPurchases
        self.launchMode = nil
        self.app = nil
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
        var mode = app.isCustomApp ? app.launchMode : nil
        #if targetEnvironment(simulator)
        // Simulator has no TestFlight: "Nhận" on a Custom App runs the fake download -> "Mở".
        if case .externalTestFlight = mode { mode = nil }
        #endif
        self.launchMode = mode
        self.app = app
        self.style = style
        self.showIAPCaption = showIAPCaption
        self.onOpen = onOpen
    }

    private var activeStore: AppDownloadStore {
        downloadStore ?? fallbackStore
    }

    /// Custom Apps never use the simulated download: `.embedded` is always "Mở";
    /// `.externalTestFlight` stays locked on "Nhận" until its URL scheme is detected as installed.
    private var actionState: AppActionState {
        switch launchMode {
        case .embedded:
            return .open
        case .externalTestFlight:
            return storeManager?.installedAppIDs.contains(appID) == true ? .open : .get
        case nil:
            return activeStore.state(for: appID, fallback: initialState)
        }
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
                        : L10n.text(vi: "Mua in-app", en: "In-App\nPurchases")
                )
                    .font(.system(size: style == .onDark ? TodayPixelSpec.iapCaptionFontSize : 8.5, weight: .regular))
                    .lineSpacing(0.5)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(iapCaptionColor)
                    .lineLimit(style == .onDark ? 1 : 2)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, style == .onDark ? 0 : 2)
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
            }
        }
        .fixedSize()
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

    private func handleTap() {
        switch launchMode {
        case .embedded:
            startImpactTrigger += 1
            if let app { storeManager?.activeEmbeddedApp = app }
            onOpen?()
            return

        case .externalTestFlight(let testFlightURL, let urlScheme):
            startImpactTrigger += 1
            // Có scheme: thử mở thẳng app trước (kể cả khi nút đang là "Nhận"). Mở được = app đã cài, nhớ lại để nút thành "Mở".
            // Không mở được (chưa cài / đã xóa) mới chuyển sang link TestFlight.
            let id = appID
            if let url = Self.launchURL(scheme: urlScheme) {
                openURL(url) { accepted in
                    // Scheme chưa khai trong Info.plist (app mới đẩy lên sau bản dựng này) thì không dò được đã cài hay chưa:
                    // vẫn để nút "Mở" sau khi sang TestFlight, bấm "Mở" sẽ thử mở app trước.
                    storeManager?.setInstalled(accepted || !Self.isQueryable(urlScheme), for: id)
                    if accepted { onOpen?() } else { CustomAppLauncher.openTestFlight(testFlightURL) }
                }
            } else {
                // Chưa có URL scheme: không dò được app đã cài. Bấm "Nhận" -> sang TestFlight và nhớ để nút thành "Mở";
                // bấm "Mở" -> quay lại trang TestFlight của app (đã cài sẽ có nút Mở/Open, chưa cài thì Cài đặt).
                if storeManager?.installedAppIDs.contains(id) != true { storeManager?.setInstalled(true, for: id) }
                CustomAppLauncher.openTestFlight(testFlightURL)
            }
            return

        case nil:
            break
        }

        switch actionState {
        case .get, .price, .cloud:
            startImpactTrigger += 1
            activeStore.startDownload(for: appID, initialState: initialState)
        case .downloading:
            startImpactTrigger += 1
            activeStore.cancelDownload(for: appID, initialState: initialState)
        case .open:
            startImpactTrigger += 1
            onOpen?()
        }
    }

    private static func isQueryable(_ scheme: String) -> Bool {
        (Bundle.main.object(forInfoDictionaryKey: "LSApplicationQueriesSchemes") as? [String])?.contains(scheme) ?? false
    }

    private static func launchURL(scheme: String) -> URL? {
        let trimmed = scheme.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return URL(string: "\(trimmed)://open?from=appstoreclone")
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
