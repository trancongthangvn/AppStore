import SwiftUI

// MARK: - Editorial Card Press Style

/// Tactile spring scale-down button style mirroring the App Store Today card interaction.
struct EditorialCardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(duration: 0.35, bounce: 0.2), value: configuration.isPressed)
    }
}

/// Observes button press state without transforming the label itself so an enclosing card
/// (including its footer and shadow) can scale uniformly as a single surface.
private struct PressStateReportingButtonStyle: ButtonStyle {
    @Binding var isPressed: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { _, newValue in
                isPressed = newValue
            }
    }
}

// MARK: - Editorial Card View

/// Full-bleed editorial card for the Today (`Hôm nay`) tab calibrated 1:1 via `TodayPixelSpec`:
/// 465pt height, 22pt continuous squircle, full-bleed scaled artwork, multi-stop lower scrim
/// (`42% -> 100%`), lower text stack, and edge-to-edge 76pt app footer.
struct EditorialCardView: View {
    let item: EditorialItem
    let onSelectApp: (AppItem) -> Void
    let onSelectCard: (EditorialItem) -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.displayScale) private var displayScale
    @State private var isCardPressed = false

    var body: some View {
        Group {
            switch item.style {
            case .appOfTheDay:
                appOfTheDayCard
            case .story:
                storyCard
            case .collection:
                collectionCard
            }
        }
        .squircle(TodayPixelSpec.cardCornerRadius)
        .overlay {
            if item.style == .collection {
                RoundedRectangle(cornerRadius: TodayPixelSpec.cardCornerRadius, style: .continuous)
                    .strokeBorder(
                        AppStoreColors.hairlineBorder,
                        lineWidth: TodayPixelSpec.hairlineWidth(for: displayScale)
                    )
            }
        }
        .shadow(
            color: Color.black.opacity(
                colorScheme == .light
                    ? TodayPixelSpec.shadowLightOpacity
                    : TodayPixelSpec.shadowDarkOpacity
            ),
            radius: TodayPixelSpec.shadowRadius,
            x: 0,
            y: TodayPixelSpec.shadowY
        )
        .scaleEffect(isCardPressed ? 0.97 : 1.0)
        .animation(.spring(duration: 0.35, bounce: 0.2), value: isCardPressed)
    }

    // MARK: - 1. App of the Day / Featured Hero Card

    private var appOfTheDayCard: some View {
        ZStack {
            // Full-bleed artwork + lower multi-stop scrim (42% -> 100%, zero top dark band)
            heroArtworkBackground
            lowerMultiStopScrim

            // Unified vertical layout: interactive story area on top + edge-to-edge 76pt footer at bottom
            VStack(spacing: 0) {
                Button {
                    onSelectCard(item)
                } label: {
                    VStack(alignment: .leading, spacing: TodayPixelSpec.cardTextSpacing) {
                        Spacer(minLength: 0)

                        Text(item.eyebrow)
                            .font(.system(size: TodayPixelSpec.cardEyebrowFontSize, weight: .semibold))
                            .textCase(.uppercase)
                            .tracking(TodayPixelSpec.cardEyebrowTracking)
                            .foregroundStyle(.white.opacity(0.82))

                        Text(item.title)
                            .font(.system(size: TodayPixelSpec.cardTitleFontSize, weight: .bold))
                            .lineSpacing(TodayPixelSpec.cardTitleLineSpacing)
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.leading)
                            .lineLimit(3)

                        Text(resolvedSubtitle)
                            .font(.system(size: TodayPixelSpec.cardSubtitleFontSize, weight: .regular))
                            .foregroundStyle(.white.opacity(0.88))
                            .multilineTextAlignment(.leading)
                            .lineLimit(2)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                    .padding(.horizontal, TodayPixelSpec.cardInnerHorizontalPadding)
                    .padding(.bottom, TodayPixelSpec.cardTextBottomPadding)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressStateReportingButtonStyle(isPressed: $isCardPressed))

                if let primaryApp = item.primaryApp {
                    appOfTheDayFooter(app: primaryApp)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: TodayPixelSpec.heroCardHeight)
        .clipped()
    }

    private func appOfTheDayFooter(app: AppItem) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Button {
                onSelectApp(app)
            } label: {
                HStack(alignment: .center, spacing: 12) {
                    AppIconView(app: app, size: TodayPixelSpec.footerIconSize)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(app.name)
                            .font(.system(size: TodayPixelSpec.footerAppTitleFontSize, weight: .semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .truncationMode(.tail)

                        Text(app.subtitle)
                            .font(.system(size: TodayPixelSpec.footerAppSubtitleFontSize, weight: .regular))
                            .foregroundStyle(.white.opacity(0.8))
                            .lineLimit(1)
                            .truncationMode(.tail)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Spacer(minLength: 8)

            GetButton(
                app: app,
                style: .onDark,
                showIAPCaption: true
            )
            .layoutPriority(1)
        }
        .padding(.horizontal, TodayPixelSpec.footerHorizontalPadding)
        .frame(maxWidth: .infinity)
        .frame(height: TodayPixelSpec.footerHeight)
        .background {
            ZStack {
                Rectangle().fill(.ultraThinMaterial)
                Color.black.opacity(TodayPixelSpec.footerOverlayDarkOpacity)
            }
        }
        .environment(\.colorScheme, .dark)
    }

    // MARK: - 2. Story Card

    private var storyCard: some View {
        Button {
            onSelectCard(item)
        } label: {
            ZStack(alignment: .bottomLeading) {
                heroArtworkBackground
                lowerMultiStopScrim

                VStack(alignment: .leading, spacing: TodayPixelSpec.cardTextSpacing) {
                    Text(item.eyebrow)
                        .font(.system(size: TodayPixelSpec.cardEyebrowFontSize, weight: .semibold))
                        .textCase(.uppercase)
                        .tracking(TodayPixelSpec.cardEyebrowTracking)
                        .foregroundStyle(.white.opacity(0.82))

                    Text(item.title)
                        .font(.system(size: TodayPixelSpec.cardTitleFontSize, weight: .bold))
                        .lineSpacing(TodayPixelSpec.cardTitleLineSpacing)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)

                    Text(resolvedSubtitle)
                        .font(.system(size: TodayPixelSpec.cardSubtitleFontSize, weight: .regular))
                        .foregroundStyle(.white.opacity(0.88))
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, TodayPixelSpec.cardInnerHorizontalPadding)
                .padding(.bottom, TodayPixelSpec.cardTextBottomPadding)
            }
            .frame(maxWidth: .infinity)
            .frame(height: TodayPixelSpec.heroCardHeight)
            .clipped()
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStateReportingButtonStyle(isPressed: $isCardPressed))
    }

    // MARK: - 3. Dark Collection Card

    private var collectionCard: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            Button {
                onSelectCard(item)
            } label: {
                VStack(alignment: .leading, spacing: AppStoreSpacing.xxs) {
                    Text(item.eyebrow)
                        .font(.system(size: TodayPixelSpec.cardEyebrowFontSize, weight: .semibold))
                        .textCase(.uppercase)
                        .tracking(TodayPixelSpec.cardEyebrowTracking)
                        .foregroundStyle(AppStoreColors.secondaryText)

                    Text(item.title)
                        .font(.system(size: TodayPixelSpec.cardTitleFontSize, weight: .bold))
                        .lineSpacing(TodayPixelSpec.cardTitleLineSpacing)
                        .foregroundStyle(AppStoreColors.primaryText)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressStateReportingButtonStyle(isPressed: $isCardPressed))

            let apps = Array(item.featuredApps.prefix(4))
            VStack(spacing: 0) {
                ForEach(Array(apps.enumerated()), id: \.element.id) { index, app in
                    AppRowView(
                        app: app,
                        rank: nil,
                        iconSize: .small,
                        titleLineLimit: 1,
                        showDivider: index < apps.count - 1,
                        showIAPCaption: false,
                        buttonStyle: .tinted,
                        onSelect: { onSelectApp(app) }
                    )
                }
            }
        }
        .padding(TodayPixelSpec.cardInnerHorizontalPadding)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(AppStoreColors.cardBackground)
    }

    // MARK: - Shared Helpers

    private var resolvedSubtitle: String {
        let trimmed = item.subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            return trimmed
        }
        if let app = item.primaryApp {
            return "Khám phá trải nghiệm nổi bật cùng \(app.name) trên iPhone."
        }
        return "Tuyển chọn nổi bật từ đội ngũ biên tập App Store."
    }

    private var resolvedLocalHeroImage: UIImage? {
        guard let names = item.primaryApp?.localScreenshotNames else { return nil }
        for name in names where !name.isEmpty {
            if let image = UIImage(named: name) {
                return image
            }
        }
        return nil
    }

    /// Top inset for fallback hero artwork (icon / symbol): keeps it above the lower text stack.
    private static let heroFallbackTopInset: CGFloat = 40

    private var heroArtworkBackground: some View {
        ZStack {
            item.heroTheme.gradient

            if let localHero = resolvedLocalHeroImage {
                Color.clear
                    .overlay {
                        Image(uiImage: localHero)
                            .resizable()
                            .scaledToFill()
                    }
                    .clipped()
            } else if let heroImageURL = item.primaryApp?.screenshotURLs.first ?? item.primaryApp?.screenshots.first?.imageURL {
                CachedAsyncImage(
                    url: heroImageURL,
                    contentMode: .fill,
                    targetSize: CGSize(width: 420, height: TodayPixelSpec.heroCardHeight)
                ) {
                    item.heroTheme.gradient
                }
                .scaleEffect(TodayPixelSpec.heroImageScale)
                .clipped()
            } else if let primaryApp = item.primaryApp, primaryApp.localIconName != nil || primaryApp.iconURL != nil {
                // Keep the icon in the clear upper area so it never collides with the text stack.
                AppIconView(app: primaryApp, size: .large)
                    .shadow(color: .black.opacity(0.28), radius: 20, y: 10)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .padding(.top, Self.heroFallbackTopInset)
            } else {
                Image(systemName: item.heroSymbol)
                    .font(.system(size: 148, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(.white.opacity(0.24))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .padding(.top, Self.heroFallbackTopInset)
            }

            // Animated App Preview replaces the static poster once its first frame is ready.
            if let primaryApp = item.primaryApp {
                AppPreviewVideoLayer(app: primaryApp)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()
    }

    /// Multi-stop lower scrim (`42% -> 100%`, opacity `0.0 -> 0.35 -> 0.72 -> 0.88`)
    /// harmonizing with `item.heroTheme` and leaving the upper artwork completely clear.
    private var lowerMultiStopScrim: some View {
        let baseTone = item.heroTheme.colors.last ?? .black

        return LinearGradient(
            stops: [
                .init(color: .clear, location: 0.32),
                .init(color: baseTone.opacity(0.45), location: 0.50),
                .init(color: Color.black.opacity(0.80), location: 0.75),
                .init(color: Color.black.opacity(0.92), location: 1.0)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .allowsHitTesting(false)
    }
}

// MARK: - Previews

private struct EditorialCardPreviewCatalog: View {
    var body: some View {
        ScrollView {
            VStack(spacing: TodayPixelSpec.cardSpacing) {
                ForEach(MockData.todayEditorials.prefix(3)) { editorial in
                    EditorialCardView(
                        item: editorial,
                        onSelectApp: { _ in },
                        onSelectCard: { _ in }
                    )
                }
            }
            .padding(.vertical, AppStoreSpacing.lg)
            .padding(.horizontal, TodayPixelSpec.horizontalPadding)
        }
        .background(AppStoreColors.background)
    }
}

#Preview("Light Mode") {
    EditorialCardPreviewCatalog()
        .environment(AppDownloadStore())
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    EditorialCardPreviewCatalog()
        .environment(AppDownloadStore())
        .preferredColorScheme(.dark)
}
