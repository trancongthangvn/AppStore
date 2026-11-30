import SwiftUI

// MARK: - Editorial Card Press Style

/// Tactile spring scale-down button style mirroring the App Store Today card interaction.
struct EditorialCardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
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

/// Full-bleed editorial card for the Today tab supporting `.appOfTheDay`, `.story`,
/// and `.collection` layouts with continuous squircle corners and adaptive shadows.
struct EditorialCardView: View {
    let item: EditorialItem
    let onSelectApp: (AppItem) -> Void
    let onSelectCard: (EditorialItem) -> Void

    @Environment(\.colorScheme) private var colorScheme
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
        .squircle(AppStoreRadius.editorialCard)
        .overlay {
            if item.style == .collection {
                RoundedRectangle(cornerRadius: AppStoreRadius.editorialCard, style: .continuous)
                    .strokeBorder(AppStoreColors.hairlineBorder, lineWidth: 0.5)
            }
        }
        .shadow(
            color: Color.black.opacity(colorScheme == .light ? 0.14 : 0.32),
            radius: 14,
            x: 0,
            y: 8
        )
        .scaleEffect(isCardPressed ? 0.97 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isCardPressed)
    }

    // MARK: - 1. App of the Day Card

    private var appOfTheDayCard: some View {
        ZStack(alignment: .bottom) {
            Button {
                onSelectCard(item)
            } label: {
                ZStack(alignment: .topLeading) {
                    item.heroTheme.gradient

                    // Decorative centered SF Symbol artwork
                    Image(systemName: item.heroSymbol)
                        .font(.system(size: 148, weight: .semibold))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(.white.opacity(0.24))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .offset(y: -12)

                    // Subtle readability scrims
                    LinearGradient(
                        colors: [.black.opacity(0.32), .clear, .black.opacity(0.28)],
                        startPoint: .top,
                        endPoint: .bottom
                    )

                    VStack(alignment: .leading, spacing: AppStoreSpacing.xxs) {
                        Text(item.eyebrow)
                            .appStoreTypography(.eyebrow)
                            .foregroundStyle(.white.opacity(0.86))

                        Text(item.title)
                            .appStoreTypography(.editorialTitle)
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.leading)
                            .lineLimit(3)
                    }
                    .padding(AppStoreSpacing.lg)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 425)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressStateReportingButtonStyle(isPressed: $isCardPressed))

            if let primaryApp = item.primaryApp {
                appOfTheDayFooter(app: primaryApp)
            }
        }
        .frame(height: 425)
    }

    private func appOfTheDayFooter(app: AppItem) -> some View {
        HStack(spacing: AppStoreSpacing.sm) {
            Button {
                onSelectApp(app)
            } label: {
                HStack(spacing: AppStoreSpacing.sm) {
                    AppIconView(app: app, size: .small)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(app.name)
                            .appStoreTypography(.appTitle)
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .truncationMode(.tail)

                        Text(app.subtitle)
                            .appStoreTypography(.appSubtitle)
                            .foregroundStyle(.white.opacity(0.8))
                            .lineLimit(1)
                            .truncationMode(.tail)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            GetButton(
                app: app,
                style: .onDark,
                showIAPCaption: false
            )
            .layoutPriority(1)
        }
        .padding(.horizontal, AppStoreSpacing.md)
        .padding(.vertical, AppStoreSpacing.sm)
        .background(.ultraThinMaterial)
        .environment(\.colorScheme, .dark)
    }

    // MARK: - 2. Story Card

    private var storyCard: some View {
        Button {
            onSelectCard(item)
        } label: {
            ZStack(alignment: .bottomLeading) {
                item.heroTheme.gradient

                // Artistic oversized symbol
                Image(systemName: item.heroSymbol)
                    .font(.system(size: 164, weight: .regular))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(.white.opacity(0.24))
                    .rotationEffect(.degrees(-8))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .offset(y: -44)

                // Bottom dark scrim for high-contrast text legibility
                LinearGradient(
                    stops: [
                        .init(color: .clear, location: 0.35),
                        .init(color: .black.opacity(0.68), location: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )

                VStack(alignment: .leading, spacing: AppStoreSpacing.xs) {
                    Text(item.eyebrow)
                        .appStoreTypography(.eyebrow)
                        .foregroundStyle(.white.opacity(0.84))

                    Text(item.title)
                        .appStoreTypography(.editorialTitle)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)

                    Text(item.subtitle)
                        .appStoreTypography(.appSubtitle)
                        .foregroundStyle(.white.opacity(0.88))
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                }
                .padding(AppStoreSpacing.lg)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 425)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStateReportingButtonStyle(isPressed: $isCardPressed))
    }

    // MARK: - 3. Collection Card

    private var collectionCard: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            Button {
                onSelectCard(item)
            } label: {
                VStack(alignment: .leading, spacing: AppStoreSpacing.xxs) {
                    Text(item.eyebrow)
                        .appStoreTypography(.eyebrow)
                        .foregroundStyle(AppStoreColors.secondaryText)

                    Text(item.title)
                        .appStoreTypography(.editorialTitle)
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
                        showDivider: index < apps.count - 1,
                        showIAPCaption: false,
                        buttonStyle: .tinted,
                        onSelect: { onSelectApp(app) }
                    )
                }
            }
        }
        .padding(AppStoreSpacing.lg)
        .frame(maxWidth: .infinity, minHeight: 420, alignment: .topLeading)
        .background(AppStoreColors.cardBackground)
    }
}

// MARK: - Previews

private struct EditorialCardPreviewCatalog: View {
    var body: some View {
        ScrollView {
            VStack(spacing: AppStoreSpacing.xl) {
                ForEach(MockData.todayEditorials.prefix(3)) { editorial in
                    EditorialCardView(
                        item: editorial,
                        onSelectApp: { _ in },
                        onSelectCard: { _ in }
                    )
                }
            }
            .padding(.vertical, AppStoreSpacing.lg)
            .appStoreHorizontalPadding()
        }
        .background(AppStoreColors.background)
    }
}

#Preview("Light Mode") {
    EditorialCardPreviewCatalog()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    EditorialCardPreviewCatalog()
        .preferredColorScheme(.dark)
}
