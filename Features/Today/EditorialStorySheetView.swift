import SwiftUI

/// Modal editorial story reader presented when tapping a Today editorial card.
struct EditorialStorySheetView: View {
    let item: EditorialItem
    var onSelectApp: ((AppItem) -> Void)? = nil

    @Environment(\.dismiss) private var dismiss

    private var paragraphs: [String] {
        item.storyBody
            .components(separatedBy: "\n\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: AppStoreSpacing.xl) {
                    heroHeader

                    VStack(alignment: .leading, spacing: AppStoreSpacing.md) {
                        ForEach(Array(paragraphs.enumerated()), id: \.offset) { _, paragraph in
                            Text(paragraph)
                                .font(.body)
                                .foregroundStyle(AppStoreColors.primaryText)
                                .lineSpacing(6)
                        }
                    }
                    .appStoreHorizontalPadding()

                    if !item.featuredApps.isEmpty {
                        featuredAppsSection
                    }
                }
                .padding(.bottom, AppStoreSpacing.xxl)
            }
            .ignoresSafeArea(edges: .top)
            .background(AppStoreColors.background)

            // Floating material close button
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 30))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.white, .black.opacity(0.35))
                    .background(.ultraThinMaterial, in: Circle())
                    .environment(\.colorScheme, .dark)
            }
            .buttonStyle(.plain)
            .padding(AppStoreSpacing.md)
            .accessibilityLabel("Close story")
        }
    }

    // MARK: - Hero Header

    private var heroHeader: some View {
        ZStack(alignment: .bottomLeading) {
            item.heroTheme.gradient

            Image(systemName: item.heroSymbol)
                .font(.system(size: 160, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.white.opacity(0.22))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .offset(y: -24)

            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0.3),
                    .init(color: .black.opacity(0.66), location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: AppStoreSpacing.xs) {
                Text(item.eyebrow)
                    .appStoreTypography(.eyebrow)
                    .foregroundStyle(.white.opacity(0.85))

                Text(item.title)
                    .appStoreTypography(.editorialTitle)
                    .foregroundStyle(.white)

                Text(item.subtitle)
                    .appStoreTypography(.appSubtitle)
                    .foregroundStyle(.white.opacity(0.88))
            }
            .padding(AppStoreSpacing.lg)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 360)
    }

    // MARK: - Featured App Footer

    private var featuredAppsSection: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            Text(item.featuredApps.count == 1 ? "Featured App" : "Featured in This Story")
                .appStoreTypography(.sectionTitle)
                .foregroundStyle(AppStoreColors.primaryText)
                .appStoreHorizontalPadding()

            VStack(spacing: 0) {
                ForEach(Array(item.featuredApps.enumerated()), id: \.element.id) { index, app in
                    AppRowView(
                        app: app,
                        rank: nil,
                        iconSize: .medium,
                        showDivider: index < item.featuredApps.count - 1,
                        showIAPCaption: true,
                        buttonStyle: .tinted,
                        onSelect: {
                            dismiss()
                            onSelectApp?(app)
                        }
                    )
                }
            }
            .padding(.horizontal, AppStoreSpacing.md)
            .padding(.vertical, AppStoreSpacing.xs)
            .background(AppStoreColors.secondaryBackground)
            .squircle(AppStoreRadius.featuredBanner)
            .overlay {
                RoundedRectangle(cornerRadius: AppStoreRadius.featuredBanner, style: .continuous)
                    .strokeBorder(AppStoreColors.hairlineBorder, lineWidth: 0.5)
            }
            .appStoreHorizontalPadding()
        }
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    EditorialStorySheetView(item: MockData.todayEditorials[0])
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    EditorialStorySheetView(item: MockData.todayEditorials[1])
        .preferredColorScheme(.dark)
}
