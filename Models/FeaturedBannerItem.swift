import Foundation

/// Data model for the horizontal featured banner carousel at the top of the Apps and Games tabs.
struct FeaturedBannerItem: Identifiable, Hashable, Sendable {
    let id: UUID
    let eyebrow: String
    let title: String
    let subtitle: String
    let theme: AppColorTheme
    let app: AppItem

    init(
        id: UUID = UUID(),
        eyebrow: String,
        title: String,
        subtitle: String,
        theme: AppColorTheme,
        app: AppItem
    ) {
        self.id = id
        self.eyebrow = eyebrow
        self.title = title
        self.subtitle = subtitle
        self.theme = theme
        self.app = app
    }
}
