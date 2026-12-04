import SwiftUI

/// Full-screen host for Custom Apps that run INSIDE the clone (`CustomLaunchMode.embedded`).
///
/// To embed an app: build its SwiftUI root view, then add a `case "<moduleId>":` below that returns it,
/// and set `launchMode: .embedded(moduleId: "<moduleId>")` for that app in `CustomAppsCatalog`.
struct EmbeddedAppHostView: View {
    let app: AppItem
    let onClose: () -> Void

    var body: some View {
        ZStack(alignment: .topLeading) {
            moduleContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            closeButton
        }
        .background(AppStoreColors.background.ignoresSafeArea())
        .gesture(edgeSwipeToClose)
    }

    // MARK: - Module Registry

    @ViewBuilder
    private var moduleContent: some View {
        switch moduleId {
        // case "tpbank": TPBankRootView()
        default:
            placeholder
        }
    }

    private var moduleId: String {
        if case .embedded(let id) = app.launchMode { return id }
        return ""
    }

    private var placeholder: some View {
        VStack(spacing: AppStoreSpacing.md) {
            AppIconView(app: app, size: .large)

            Text(app.name)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(AppStoreColors.primaryText)

            Text(L10n.text(
                vi: "Mô-đun “\(moduleId)” chưa được nhúng.",
                en: "Module “\(moduleId)” is not embedded yet."
            ))
            .font(.system(size: 15))
            .foregroundStyle(AppStoreColors.secondaryText)
            .multilineTextAlignment(.center)
        }
        .padding(AppStoreSpacing.xl)
    }

    // MARK: - Close Affordances

    private var closeButton: some View {
        Button(action: onClose) {
            HStack(spacing: 4) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .bold))
                Text(L10n.text(vi: "App Store", en: "App Store"))
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundStyle(AppStoreColors.primaryText)
            .frame(height: 32)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.leading, AppStoreSpacing.lg)
        .padding(.top, AppStoreSpacing.xs)
        .accessibilityLabel(L10n.text(vi: "Quay lại App Store", en: "Back to App Store"))
    }

    /// Swipe right from the left edge to return to the App Store clone.
    private var edgeSwipeToClose: some Gesture {
        DragGesture(minimumDistance: 24)
            .onEnded { value in
                if value.startLocation.x < 28, value.translation.width > 90 {
                    onClose()
                }
            }
    }
}
