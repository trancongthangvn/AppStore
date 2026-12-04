import Foundation

// MARK: - App Section Type

/// Distinguishes standard applications from games across App Store tabs and search filters.
enum AppSectionType: String, CaseIterable, Hashable, Codable, Sendable {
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
enum AppActionState: Hashable, Codable, Sendable {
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
// MARK: - Custom Launch Mode

/// How a Custom App is opened from the clone. Configure with ONE line per app in `CustomAppsCatalog`.
enum CustomLaunchMode: Hashable, Codable, Sendable {
    /// Logic 1: runs inside the clone. `moduleId` is switched on in `EmbeddedAppHostView`.
    case embedded(moduleId: String)
    /// Logic 2: installed via TestFlight, then opened standalone through `urlScheme` (empty = unknown yet).
    case externalTestFlight(testFlightURL: URL, urlScheme: String)

    /// Convenience for `https://testflight.apple.com/join/<code>`.
    static func testFlight(join code: String, scheme: String = "") -> CustomLaunchMode {
        .externalTestFlight(
            testFlightURL: URL(string: "https://testflight.apple.com/join/\(code)") ?? URL(string: "https://testflight.apple.com")!,
            urlScheme: scheme
        )
    }
}

struct ScreenshotMock: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    let title: String
    let subtitle: String
    let theme: AppColorTheme
    let sfSymbol: String
    let imageURL: URL?

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        theme: AppColorTheme,
        sfSymbol: String,
        imageURL: URL? = nil
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.theme = theme
        self.sfSymbol = sfSymbol
        self.imageURL = imageURL
    }
}

// MARK: - App Item

/// Core data model representing an app or game across Today, Games, Apps, Search, and App Detail.
struct AppItem: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    let trackId: Int?
    let name: String
    let subtitle: String
    let developer: String
    let sectionType: AppSectionType
    let category: String
    let iconSymbol: String
    let iconStyle: AppColorTheme
    let iconURL: URL?
    let screenshotURLs: [URL]
    let storeURL: URL?
    let priceValue: Double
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

    // MARK: - Custom App & TestFlight Distribution
    let isCustomApp: Bool
    let localIconName: String?
    let localScreenshotNames: [String]
    /// `nil` for regular Apple apps; set for the 13 Custom Apps.
    let launchMode: CustomLaunchMode?

    /// TestFlight link when this app uses `.externalTestFlight`.
    var testFlightURL: URL? {
        if case .externalTestFlight(let url, _) = launchMode { return url }
        return nil
    }

    /// Alias preserving compatibility with existing views referencing `artworkURL`.
    var artworkURL: URL? { iconURL }

    init(
        id: UUID = UUID(),
        trackId: Int? = nil,
        name: String,
        subtitle: String,
        developer: String,
        sectionType: AppSectionType,
        category: String,
        iconSymbol: String,
        iconStyle: AppColorTheme,
        iconURL: URL? = nil,
        artworkURL: URL? = nil,
        screenshotURLs: [URL] = [],
        storeURL: URL? = nil,
        priceValue: Double = 0,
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
        screenshots: [ScreenshotMock],
        isCustomApp: Bool = false,
        localIconName: String? = nil,
        localScreenshotNames: [String] = [],
        launchMode: CustomLaunchMode? = nil
    ) {
        self.id = id
        self.trackId = trackId
        self.name = name
        self.subtitle = subtitle
        self.developer = developer
        self.sectionType = sectionType
        self.category = category
        self.iconSymbol = iconSymbol
        self.iconStyle = iconStyle
        self.iconURL = iconURL ?? artworkURL
        self.screenshotURLs = screenshotURLs
        self.storeURL = storeURL
        self.priceValue = priceValue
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
        self.isCustomApp = isCustomApp
        self.localIconName = localIconName
        self.localScreenshotNames = localScreenshotNames
        self.launchMode = launchMode
    }

    /// Returns a copy with an updated `chartRank` while preserving all metadata and Custom App fields.
    func withChartRank(_ newRank: Int?) -> AppItem {
        AppItem(
            id: id,
            trackId: trackId,
            name: name,
            subtitle: subtitle,
            developer: developer,
            sectionType: sectionType,
            category: category,
            iconSymbol: iconSymbol,
            iconStyle: iconStyle,
            iconURL: iconURL,
            screenshotURLs: screenshotURLs,
            storeURL: storeURL,
            priceValue: priceValue,
            defaultAction: defaultAction,
            hasInAppPurchases: hasInAppPurchases,
            isArcade: isArcade,
            rating: rating,
            ratingCountText: ratingCountText,
            ageRating: ageRating,
            chartRank: newRank,
            sizeText: sizeText,
            languageText: languageText,
            version: version,
            whatsNew: whatsNew,
            description: description,
            screenshots: screenshots,
            isCustomApp: isCustomApp,
            localIconName: localIconName,
            localScreenshotNames: localScreenshotNames,
            launchMode: launchMode
        )
    }

    /// Formatted single-decimal rating string (e.g. "4.8").
    var formattedRating: String {
        String(format: "%.1f", locale: Locale(identifier: L10n.appleAPILanguageCode), rating)
    }
}
