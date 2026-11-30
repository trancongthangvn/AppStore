import Foundation

// MARK: - App Section Type

/// Distinguishes standard applications from games across App Store tabs and search filters.
enum AppSectionType: String, CaseIterable, Hashable, Sendable {
    case app
    case game

    var displayName: String {
        switch self {
        case .app: "Apps"
        case .game: "Games"
        }
    }
}

// MARK: - App Action State

/// Represents the interactive state of the App Store download/action pill button.
enum AppActionState: Hashable, Sendable {
    case get
    case price(String)
    case downloading(progress: Double)
    case open
    case cloud

    var isDownloading: Bool {
        if case .downloading = self { return true }
        return false
    }
}

// MARK: - Screenshot Mock

/// Lightweight mock screenshot model rendered as a rich SwiftUI preview card on App Detail.
struct ScreenshotMock: Identifiable, Hashable, Sendable {
    let id: UUID
    let title: String
    let subtitle: String
    let theme: AppColorTheme
    let sfSymbol: String

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        theme: AppColorTheme,
        sfSymbol: String
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.theme = theme
        self.sfSymbol = sfSymbol
    }
}

// MARK: - App Item

/// Core data model representing an app or game across Today, Games, Apps, Search, and App Detail.
struct AppItem: Identifiable, Hashable, Sendable {
    let id: UUID
    let name: String
    let subtitle: String
    let developer: String
    let sectionType: AppSectionType
    let category: String
    let iconSymbol: String
    let iconStyle: AppColorTheme
    let defaultAction: AppActionState
    let hasInAppPurchases: Bool
    let isArcade: Bool
    let rating: Double
    let ratingCountText: String
    let ageRating: String
    let chartRank: Int?
    let sizeText: String
    let languageText: String
    let version: String
    let whatsNew: String
    let description: String
    let screenshots: [ScreenshotMock]

    init(
        id: UUID = UUID(),
        name: String,
        subtitle: String,
        developer: String,
        sectionType: AppSectionType,
        category: String,
        iconSymbol: String,
        iconStyle: AppColorTheme,
        defaultAction: AppActionState = .get,
        hasInAppPurchases: Bool = false,
        isArcade: Bool = false,
        rating: Double,
        ratingCountText: String,
        ageRating: String = "4+",
        chartRank: Int? = nil,
        sizeText: String,
        languageText: String = "EN",
        version: String,
        whatsNew: String,
        description: String,
        screenshots: [ScreenshotMock]
    ) {
        self.id = id
        self.name = name
        self.subtitle = subtitle
        self.developer = developer
        self.sectionType = sectionType
        self.category = category
        self.iconSymbol = iconSymbol
        self.iconStyle = iconStyle
        self.defaultAction = defaultAction
        self.hasInAppPurchases = hasInAppPurchases
        self.isArcade = isArcade
        self.rating = rating
        self.ratingCountText = ratingCountText
        self.ageRating = ageRating
        self.chartRank = chartRank
        self.sizeText = sizeText
        self.languageText = languageText
        self.version = version
        self.whatsNew = whatsNew
        self.description = description
        self.screenshots = screenshots
    }

    /// Formatted single-decimal rating string (e.g. "4.8").
    var formattedRating: String {
        String(format: "%.1f", rating)
    }
}
