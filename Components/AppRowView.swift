import SwiftUI

/// Standard horizontal app row used across Top Charts, Essential Apps, Search Results,
/// and Today Collection cards. Follows Apple HIG with aligned baseline rankings,
/// text-inset hairline dividers, and isolated `GetButton` hit testing.
struct AppRowView: View {
    let app: AppItem
    let rank: Int?
    let iconSize: AppIconView.Size
    let titleLineLimit: Int
    let showDivider: Bool
    let showIAPCaption: Bool
    let buttonStyle: GetButtonStyle
    let onSelect: (() -> Void)?

    init(
        app: AppItem,
        rank: Int? = nil,
        iconSize: AppIconView.Size = .medium,
        titleLineLimit: Int = 2,
        showDivider: Bool = true,
        showIAPCaption: Bool = true,
        buttonStyle: GetButtonStyle = .tinted,
        onSelect: (() -> Void)? = nil
    ) {
        self.app = app
        self.rank = rank
        self.iconSize = iconSize
        self.titleLineLimit = titleLineLimit
        self.showDivider = showDivider
        self.showIAPCaption = showIAPCaption
        self.buttonStyle = buttonStyle
        self.onSelect = onSelect
    }

    /// Exact Apple HIG divider inset: `62 + 12 = 74pt` without rank, `74 + 28 = 102pt` with rank.
    private var dividerLeadingInset: CGFloat {
        let base = iconSize.rawValue + AppStoreSpacing.sm
        return rank != nil ? base + 28 : base
    }

    private var primaryTextColor: Color {
        buttonStyle == .onDark ? .white : AppStoreColors.primaryText
    }

    private var secondaryTextColor: Color {
        buttonStyle == .onDark ? .white.opacity(0.78) : AppStoreColors.secondaryText
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .center, spacing: AppStoreSpacing.sm) {
                if let onSelect {
                    Button(action: onSelect) {
                        leadingContent
                    }
                    .buttonStyle(.plain)
                } else {
                    NavigationLink(value: app) {
                        leadingContent
                    }
                    .buttonStyle(.plain)
                }

                GetButton(
                    app: app,
                    style: buttonStyle,
                    showIAPCaption: app.isArcade ? false : showIAPCaption
                )
                .layoutPriority(1)
            }
            .padding(.vertical, 7)
            .frame(height: iconSize == .medium ? 76 : nil)
            .appStoreContextMenu(app: app, onOpenDetail: onSelect)

            if showDivider {
                Rectangle()
                    .fill(buttonStyle == .onDark ? Color.white.opacity(0.18) : AppStoreColors.separator)
                    .frame(height: 0.5)
                    .padding(.leading, dividerLeadingInset)
            }
        }
    }

    private var leadingContent: some View {
        HStack(alignment: .center, spacing: AppStoreSpacing.sm) {
            AppIconView(app: app, size: iconSize)

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                if let rank {
                    Text("\(rank)")
                        .font(.system(size: 16, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(primaryTextColor)
                        .frame(width: 24, alignment: .leading)
                }

                VStack(alignment: .leading, spacing: 2) {
                    if app.isArcade {
                        Text("Apple Arcade")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(secondaryTextColor)
                            .lineLimit(1)
                    }

                    Text(app.name)
                        .appStoreTypography(.appTitle)
                        .foregroundStyle(primaryTextColor)
                        .lineLimit(titleLineLimit)
                        .truncationMode(.tail)

                    Text(app.subtitle)
                        .appStoreTypography(.appSubtitle)
                        .foregroundStyle(secondaryTextColor)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .contentShape(Rectangle())
    }
}

// MARK: - Previews

private struct AppRowPreviewCatalog: View {
    @State private var lastSelectedName: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppStoreSpacing.xl) {
                if let lastSelectedName {
                    Text("Selected row: \(lastSelectedName)")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AppStoreColors.accent)
                        .padding(.horizontal, AppStoreSpacing.sm)
                        .padding(.vertical, AppStoreSpacing.xs)
                        .background(AppStoreColors.pillBackground, in: Capsule())
                }

                // Ranked list (Top Charts style)
                VStack(alignment: .leading, spacing: AppStoreSpacing.xs) {
                    Text("Top Charts (Ranked · Short & Long Names)")
                        .appStoreTypography(.sectionTitle)

                    let rankedApps = Array(MockData.topFreeApps.prefix(4))
                    VStack(spacing: 0) {
                        ForEach(Array(rankedApps.enumerated()), id: \.element.id) { index, app in
                            AppRowView(
                                app: app,
                                rank: index + 1,
                                showDivider: index < rankedApps.count - 1,
                                showIAPCaption: true,
                                onSelect: { lastSelectedName = app.name }
                            )
                        }
                    }
                }

                // Unranked list (Essential Apps / Search style)
                VStack(alignment: .leading, spacing: AppStoreSpacing.xs) {
                    Text("Essential Apps (Unranked)")
                        .appStoreTypography(.sectionTitle)

                    let unrankedApps = [
                        MockData.skycast,
                        MockData.sonata,
                        MockData.aetherfall,
                        MockData.monolith
                    ]
                    VStack(spacing: 0) {
                        ForEach(Array(unrankedApps.enumerated()), id: \.element.id) { index, app in
                            AppRowView(
                                app: app,
                                rank: nil,
                                showDivider: index < unrankedApps.count - 1,
                                showIAPCaption: true,
                                onSelect: { lastSelectedName = app.name }
                            )
                        }
                    }
                }
            }
            .padding(.vertical, AppStoreSpacing.lg)
            .appStoreHorizontalPadding()
        }
        .background(AppStoreColors.background)
    }
}

#Preview("Light Mode") {
    AppRowPreviewCatalog()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    AppRowPreviewCatalog()
        .preferredColorScheme(.dark)
}
