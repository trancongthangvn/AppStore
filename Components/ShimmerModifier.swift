import SwiftUI

/// Smooth sweeping shimmer placeholder modifier replacing flat `.redacted` skeletons
/// during initial App Store data loads, with lifecycle-safe animation cleanup on disappear.
struct ShimmerModifier: ViewModifier {
    let isLoading: Bool

    @State private var phase: CGFloat = -1.2

    func body(content: Content) -> some View {
        content
            .redacted(reason: isLoading ? .placeholder : [])
            .overlay {
                if isLoading {
                    GeometryReader { proxy in
                        let width = max(proxy.size.width, 1)
                        LinearGradient(
                            stops: [
                                .init(color: .clear, location: 0.0),
                                .init(color: Color.white.opacity(0.28), location: 0.45),
                                .init(color: Color.white.opacity(0.42), location: 0.50),
                                .init(color: Color.white.opacity(0.28), location: 0.55),
                                .init(color: .clear, location: 1.0)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .frame(width: width * 1.6)
                        .offset(x: phase * width)
                        .allowsHitTesting(false)
                    }
                    .clipped()
                    .allowsHitTesting(false)
                    .onAppear {
                        phase = -1.2
                        withAnimation(.linear(duration: 1.25).repeatForever(autoreverses: false)) {
                            phase = 1.4
                        }
                    }
                    .onDisappear {
                        phase = -1.2
                    }
                }
            }
            .onChange(of: isLoading) { _, newValue in
                if !newValue {
                    phase = -1.2
                }
            }
    }
}

extension View {
    /// Applies a smooth sweeping shimmer over redacted placeholder content while `isLoading` is true.
    func appStoreShimmer(isLoading: Bool) -> some View {
        modifier(ShimmerModifier(isLoading: isLoading))
    }
}

// MARK: - Previews

#Preview("Shimmer Light") {
    VStack(spacing: AppStoreSpacing.md) {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(AppStoreColors.secondaryBackground)
            .frame(height: 180)
        AppRowView(app: MockData.lumina, showDivider: false)
    }
    .padding()
    .appStoreShimmer(isLoading: true)
    .background(AppStoreColors.background)
    .preferredColorScheme(.light)
}

#Preview("Shimmer Dark") {
    VStack(spacing: AppStoreSpacing.md) {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(AppStoreColors.secondaryBackground)
            .frame(height: 180)
        AppRowView(app: MockData.lumina, showDivider: false)
    }
    .padding()
    .appStoreShimmer(isLoading: true)
    .background(AppStoreColors.background)
    .preferredColorScheme(.dark)
}
