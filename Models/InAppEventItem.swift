import Foundation

/// Data model representing an App Store In-App Event card (e.g. "HAPPENING NOW", "SPECIAL EVENT").
struct InAppEventItem: Identifiable, Hashable, Sendable {
    let id: UUID
    let badge: String
    let title: String
    let subtitle: String
    let timeLabel: String
    let theme: AppColorTheme
    let symbol: String
    let app: AppItem

    init(
        id: UUID = UUID(),
        badge: String,
        title: String,
        subtitle: String,
        timeLabel: String,
        theme: AppColorTheme,
        symbol: String,
        app: AppItem
    ) {
        self.id = id
        self.badge = badge
        self.title = title
        self.subtitle = subtitle
        self.timeLabel = timeLabel
        self.theme = theme
        self.symbol = symbol
        self.app = app
    }
}
