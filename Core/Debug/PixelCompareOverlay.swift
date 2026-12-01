import SwiftUI
import UIKit

#if DEBUG

// MARK: - Reference Screen Asset Catalog Keys

enum PixelCompareScreen: String, CaseIterable, Identifiable, Sendable {
    case today = "ref_today"
    case games = "ref_games"
    case apps = "ref_apps"
    case arcade = "ref_arcade"
    case search = "ref_search"
    case detail = "ref_detail"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .today: "Today"
        case .games: "Games"
        case .apps: "Apps"
        case .arcade: "Arcade"
        case .search: "Search"
        case .detail: "Detail"
        }
    }
}

// MARK: - Pixel Compare Overlay Modifier

struct PixelCompareOverlayModifier: ViewModifier {
    @State private var isEnabled = false
    @State private var isExpanded = false
    @State private var selectedScreen: PixelCompareScreen = .today
    @State private var opacity: Double = 0.5
    @State private var useDifferenceBlend = false
    @State private var yOffset: CGFloat = 0

    // Draggable control position offset
    @State private var committedDragOffset: CGSize = .zero
    @State private var liveDragOffset: CGSize = .zero

    private var currentReferenceImage: UIImage? {
        UIImage(named: selectedScreen.rawValue)
    }

    private var totalDragOffset: CGSize {
        CGSize(
            width: committedDragOffset.width + liveDragOffset.width,
            height: committedDragOffset.height + liveDragOffset.height
        )
    }

    func body(content: Content) -> some View {
        ZStack {
            content

            // 1. Full-screen pass-through reference screenshot overlay
            if isEnabled {
                referenceOverlayLayer
                    .allowsHitTesting(false)
            }

            // 2. Draggable floating debug controller (collapsed circle or expanded panel)
            GeometryReader { proxy in
                floatingController
                    .position(
                        x: (isExpanded ? proxy.size.width * 0.5 : proxy.size.width - 28) + totalDragOffset.width,
                        y: (isExpanded ? proxy.size.height * 0.62 : proxy.size.height * 0.45) + totalDragOffset.height
                    )
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                liveDragOffset = value.translation
                            }
                            .onEnded { value in
                                committedDragOffset = CGSize(
                                    width: committedDragOffset.width + value.translation.width,
                                    height: committedDragOffset.height + value.translation.height
                                )
                                liveDragOffset = .zero
                            }
                    )
            }
        }
    }

    // MARK: - Reference Image Layer

    @ViewBuilder
    private var referenceOverlayLayer: some View {
        if let uiImage = currentReferenceImage {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .offset(y: yOffset)
                .opacity(opacity)
                .blendMode(useDifferenceBlend ? .difference : .normal)
        } else {
            VStack {
                Text("Chưa có ảnh: \"\(selectedScreen.rawValue)\" trong Assets.xcassets")
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(.red.opacity(0.85), in: Capsule())
                    .padding(.top, 58)
                Spacer()
            }
            .ignoresSafeArea()
        }
    }

    // MARK: - Floating Controller

    @ViewBuilder
    private var floatingController: some View {
        if isExpanded {
            expandedPanel
                .transition(.scale(scale: 0.85).combined(with: .opacity))
        } else {
            Button {
                withAnimation(.spring(duration: 0.3, bounce: 0.2)) {
                    isExpanded = true
                }
            } label: {
                ZStack {
                    Image(systemName: isEnabled ? "viewfinder.circle.fill" : "viewfinder")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(isEnabled ? AppStoreColors.accent : AppStoreColors.primaryText)
                }
                .frame(width: 40, height: 40)
                .appStoreGlassCircle()
                .shadow(color: .black.opacity(0.24), radius: 8, y: 4)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Pixel Compare Debug")
        }
    }

    private var expandedPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header + Collapse
            HStack {
                Image(systemName: "viewfinder")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(AppStoreColors.accent)

                Text("Pixel Compare")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(AppStoreColors.primaryText)

                Spacer()

                Toggle("", isOn: $isEnabled)
                    .labelsHidden()
                    .scaleEffect(0.8)

                Button {
                    withAnimation(.spring(duration: 0.28, bounce: 0.18)) {
                        isExpanded = false
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(AppStoreColors.secondaryText)
                }
                .buttonStyle(.plain)
            }

            // Reference Screen Selector (5 tabs + Detail)
            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
                spacing: 6
            ) {
                ForEach(PixelCompareScreen.allCases) { screen in
                    let isSelected = selectedScreen == screen
                    let hasAsset = UIImage(named: screen.rawValue) != nil

                    Button {
                        selectedScreen = screen
                        if !isEnabled { isEnabled = true }
                    } label: {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(hasAsset ? Color.green : Color.gray.opacity(0.45))
                                .frame(width: 5, height: 5)

                            Text(screen.label)
                                .font(.system(size: 11, weight: .semibold))
                                .lineLimit(1)
                        }
                        .foregroundStyle(isSelected ? .white : AppStoreColors.primaryText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 26)
                        .background(
                            isSelected ? AppStoreColors.accent : Color(uiColor: .tertiarySystemFill),
                            in: Capsule()
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            // Opacity Slider
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text("Opacity")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(AppStoreColors.secondaryText)
                    Spacer()
                    Text("\(Int(opacity * 100))%")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(AppStoreColors.primaryText)
                }

                Slider(value: $opacity, in: 0...1, step: 0.05)
                    .controlSize(.mini)
            }

            // Blend Mode Picker (.normal vs .difference)
            Picker("Blend", selection: $useDifferenceBlend) {
                Text("Normal").tag(false)
                Text("Difference").tag(true)
            }
            .pickerStyle(.segmented)
            .controlSize(.small)

            // Y-Axis Nudge (-10pt ... +10pt)
            HStack(spacing: 8) {
                Text("Y:")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(AppStoreColors.secondaryText)

                Button {
                    yOffset = max(-10, yOffset - 1)
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 11, weight: .bold))
                        .frame(width: 24, height: 24)
                        .background(Color(uiColor: .tertiarySystemFill), in: Circle())
                }
                .buttonStyle(.plain)

                Slider(value: $yOffset, in: -10...10, step: 0.5)
                    .controlSize(.mini)

                Button {
                    yOffset = min(10, yOffset + 1)
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 11, weight: .bold))
                        .frame(width: 24, height: 24)
                        .background(Color(uiColor: .tertiarySystemFill), in: Circle())
                }
                .buttonStyle(.plain)

                Button {
                    yOffset = 0
                } label: {
                    Text(String(format: "%+.1f", yOffset))
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(AppStoreColors.accent)
                        .frame(width: 38, alignment: .trailing)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .frame(width: 280)
        .appStoreGlassCard(radius: 18)
        .shadow(color: .black.opacity(0.24), radius: 14, y: 6)
    }
}

#endif

// MARK: - View Extension (Zero-Cost No-Op in Release Builds)

extension View {
    /// Attaches the internal `PixelCompareOverlay` debug tool in `#if DEBUG` builds only.
    @ViewBuilder
    func pixelCompareDebugOverlay() -> some View {
        #if DEBUG
        modifier(PixelCompareOverlayModifier())
        #else
        self
        #endif
    }
}

// MARK: - Preview

#Preview("Pixel Compare Overlay") {
    Color(uiColor: .systemBackground)
        .overlay {
            Text("App Content Underneath")
                .font(.title2.bold())
        }
        .pixelCompareDebugOverlay()
}
