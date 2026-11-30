import SwiftUI

/// Horizontal snapping preview screenshot gallery with full-screen swipeable inspection modal.
struct AppScreenshotsGalleryView: View {
    let screenshots: [ScreenshotMock]

    @State private var selectedScreenshotIndex: Int?

    private struct SelectedIndexItem: Identifiable {
        let id: Int
    }

    private var presentedIndex: Binding<SelectedIndexItem?> {
        Binding(
            get: { selectedScreenshotIndex.map(SelectedIndexItem.init(id:)) },
            set: { selectedScreenshotIndex = $0?.id }
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            Text("Preview")
                .appStoreTypography(.sectionTitle)
                .foregroundStyle(AppStoreColors.primaryText)
                .appStoreHorizontalPadding()

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: AppStoreSpacing.sm) {
                    ForEach(Array(screenshots.enumerated()), id: \.element.id) { index, screenshot in
                        Button {
                            selectedScreenshotIndex = index
                        } label: {
                            ScreenshotMockCard(screenshot: screenshot)
                                .frame(width: 220, height: 420)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .contentMargins(.horizontal, AppStoreSpacing.horizontalPadding, for: .scrollContent)
        }
        .fullScreenCover(item: presentedIndex) { selection in
            ScreenshotFullScreenViewer(
                screenshots: screenshots,
                initialIndex: selection.id
            )
        }
    }
}

// MARK: - Screenshot Card

private struct ScreenshotMockCard: View {
    let screenshot: ScreenshotMock

    var body: some View {
        ZStack {
            screenshot.theme.gradient

            VStack(spacing: AppStoreSpacing.md) {
                Spacer(minLength: AppStoreSpacing.md)

                // Mock status pill accent
                Capsule()
                    .fill(screenshot.theme.foregroundColor.opacity(0.22))
                    .frame(width: 64, height: 18)

                Spacer()

                // Central icon showcase
                ZStack {
                    Circle()
                        .fill(screenshot.theme.foregroundColor.opacity(0.14))
                        .frame(width: 108, height: 108)

                    Image(systemName: screenshot.sfSymbol)
                        .font(.system(size: 48, weight: .semibold))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(screenshot.theme.foregroundColor)
                }

                VStack(spacing: AppStoreSpacing.xs) {
                    Text(screenshot.title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(screenshot.theme.foregroundColor)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)

                    Text(screenshot.subtitle)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(screenshot.theme.secondaryForegroundColor)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                }
                .padding(.horizontal, AppStoreSpacing.md)

                Spacer()

                // Mock bottom UI bars
                VStack(spacing: AppStoreSpacing.xs) {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(screenshot.theme.foregroundColor.opacity(0.16))
                        .frame(height: 36)
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(screenshot.theme.foregroundColor.opacity(0.1))
                        .frame(height: 22)
                }
                .padding(.horizontal, AppStoreSpacing.md)
                .padding(.bottom, AppStoreSpacing.lg)
            }
        }
        .hairlineSquircle(AppStoreRadius.screenshot)
    }
}

// MARK: - Full-Screen Swipeable Viewer

private struct ScreenshotFullScreenViewer: View {
    let screenshots: [ScreenshotMock]
    @State private var currentIndex: Int
    @Environment(\.dismiss) private var dismiss

    init(screenshots: [ScreenshotMock], initialIndex: Int) {
        self.screenshots = screenshots
        self._currentIndex = State(initialValue: initialIndex)
    }

    var body: some View {
        NavigationStack {
            TabView(selection: $currentIndex) {
                ForEach(Array(screenshots.enumerated()), id: \.element.id) { index, screenshot in
                    ScreenshotMockCard(screenshot: screenshot)
                        .frame(maxWidth: 320, maxHeight: 590)
                        .padding(.horizontal, AppStoreSpacing.xl)
                        .padding(.vertical, AppStoreSpacing.lg)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            .background(AppStoreColors.background)
            .navigationTitle("\(currentIndex + 1) of \(screenshots.count)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    AppScreenshotsGalleryView(screenshots: MockData.lumina.screenshots)
        .padding(.vertical, AppStoreSpacing.md)
        .background(AppStoreColors.background)
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    AppScreenshotsGalleryView(screenshots: MockData.aetherfall.screenshots)
        .padding(.vertical, AppStoreSpacing.md)
        .background(AppStoreColors.background)
        .preferredColorScheme(.dark)
}
