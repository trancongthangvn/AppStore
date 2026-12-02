import SwiftUI
import UIKit

/// Reusable gradient themes used across app icons, editorial hero cards,
/// featured banners, and mock screenshots without requiring external image assets.
enum AppColorTheme: String, CaseIterable, Hashable, Codable, Sendable {
    case ocean
    case sunset
    case indigo
    case emerald
    case amber
    case slate
    case crimson
    case violet
    case teal
    case forest

    /// Gradient color stops derived from Apple system colors.
    var colors: [Color] {
        switch self {
        case .ocean:
            [.cyan, .blue]
        case .sunset:
            [.orange, .pink]
        case .indigo:
            [.indigo, .blue]
        case .emerald:
            [.mint, .teal]
        case .amber:
            [.yellow, .orange]
        case .slate:
            [Color(uiColor: .darkGray), .black]
        case .crimson:
            [.red, .pink]
        case .violet:
            [.purple, .indigo]
        case .teal:
            [.teal, .blue]
        case .forest:
            [.green, .teal]
        }
    }

    /// Primary accent color representing this theme.
    var accentColor: Color {
        switch self {
        case .ocean: .blue
        case .sunset: .orange
        case .indigo: .indigo
        case .emerald: .mint
        case .amber: .orange
        case .slate: Color(uiColor: .darkGray)
        case .crimson: .red
        case .violet: .purple
        case .teal: .teal
        case .forest: .green
        }
    }

    /// Standard diagonal gradient used for app icons and editorial cards.
    var gradient: LinearGradient {
        gradient(startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    /// Creates a linear gradient with custom start and end points.
    func gradient(
        startPoint: UnitPoint = .topLeading,
        endPoint: UnitPoint = .bottomTrailing
    ) -> LinearGradient {
        LinearGradient(
            colors: colors,
            startPoint: startPoint,
            endPoint: endPoint
        )
    }

    /// Indicates whether the gradient is bright enough to require dark foreground text.
    var isLightBackground: Bool {
        switch self {
        case .amber:
            true
        default:
            false
        }
    }

    /// High-contrast primary foreground color for titles and symbols over this gradient.
    var foregroundColor: Color {
        isLightBackground ? .black.opacity(0.88) : .white
    }

    /// Secondary foreground color for eyebrows and subtitles over this gradient.
    var secondaryForegroundColor: Color {
        isLightBackground ? .black.opacity(0.65) : .white.opacity(0.82)
    }
}
