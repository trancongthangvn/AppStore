import Foundation

// MARK: - Editorial Card Style

/// Visual presentation layout for editorial cards on the Today tab.
enum EditorialCardStyle: String, CaseIterable, Hashable, Sendable {
    case appOfTheDay
    case story
    case collection
}

// MARK: - Editorial Item

/// Data model representing an editorial hero card and its expanded story sheet on the Today tab.
struct EditorialItem: Identifiable, Hashable, Sendable {
    let id: UUID
    let eyebrow: String
    let title: String
    let subtitle: String
    let style: EditorialCardStyle
    let heroTheme: AppColorTheme
    let heroSymbol: String
    let featuredApps: [AppItem]
    let storyBody: String

    init(
        id: UUID = UUID(),
        eyebrow: String,
        title: String,
        subtitle: String,
        style: EditorialCardStyle,
        heroTheme: AppColorTheme,
        heroSymbol: String,
        featuredApps: [AppItem],
        storyBody: String
    ) {
        self.id = id
        self.eyebrow = eyebrow
        self.title = title
        self.subtitle = subtitle
        self.style = style
        self.heroTheme = heroTheme
        self.heroSymbol = heroSymbol
        self.featuredApps = featuredApps
        self.storyBody = storyBody
    }

    /// Convenience accessor for single-app highlights such as App of the Day.
    var primaryApp: AppItem? {
        featuredApps.first
    }
}
