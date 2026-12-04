import Foundation

// MARK: - Lossy Array Decoder (Never crashes an entire list if 1 item is malformed)

/// Decodes JSON arrays defensively: if a single element fails to decode, it is skipped
/// gracefully instead of throwing and discarding the rest of the App Store response.
struct LossyDecodableArray<Element: Decodable & Sendable>: Decodable, Sendable {
    let elements: [Element]

    private struct EmptyElement: Decodable {}

    init(from decoder: Decoder) throws {
        var container = try decoder.unkeyedContainer()
        var decoded: [Element] = []

        while !container.isAtEnd {
            if let item = try? container.decode(Element.self) {
                decoded.append(item)
            } else {
                _ = try? container.decode(EmptyElement.self)
            }
        }
        self.elements = decoded
    }
}

// MARK: - 1. Apple Marketing Tools RSS DTO (rss.applemarketingtools.com / rss.marketingtools.apple.com)

struct MarketingToolsRSSResponse: Decodable, Sendable {
    let feed: MarketingToolsRSSFeed?
}

struct MarketingToolsRSSFeed: Decodable, Sendable {
    let results: LossyDecodableArray<MarketingToolsRSSEntry>?
}

struct MarketingToolsRSSGenre: Decodable, Sendable {
    let genreId: String?
    let name: String?
}

struct MarketingToolsRSSEntry: Decodable, Sendable {
    let id: String?
    let name: String?
    let artistName: String?
    let artworkUrl100: String?
    let url: String?
    let genres: [MarketingToolsRSSGenre]?

    /// Parses a lightweight `AppItem` directly from Apple Marketing Tools RSS without needing `/lookup`.
    func toLightweightAppItem(rank: Int, forcedSectionType: AppSectionType? = nil) -> AppItem? {
        guard let rawName = name?.trimmingCharacters(in: .whitespacesAndNewlines),
              !rawName.isEmpty else {
            return nil
        }

        let resolvedTrackId = id.flatMap(Int.init)
        let isGameEntry = genres?.contains(where: { genre in
            if let gid = genre.genreId.flatMap(Int.init), AppleGenreCatalog.isGameGenre(gid) {
                return true
            }
            return genre.name?.localizedCaseInsensitiveContains("game") == true ||
                genre.name?.localizedCaseInsensitiveContains("trò chơi") == true
        }) ?? false

        let resolvedSection: AppSectionType = forcedSectionType ?? (isGameEntry ? .game : .app)
        let themes = AppColorTheme.allCases
        let themeIndex = abs(resolvedTrackId ?? rawName.hashValue) % themes.count
        let fallbackTheme = themes[themeIndex]

        let rawCategory = genres?.first(where: { ($0.name?.isEmpty == false) })?.name
            ?? (resolvedSection == .game ? "Games" : "Apps")
        let categoryName = AppleGenreCatalog.localizedCategoryName(for: rawCategory)
        let developerName = artistName?.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty
            ?? L10n.text(vi: "Nhà phát triển", en: "Developer")

        let iconURL = artworkUrl100.flatMap {
            ITunesAppDTO.upgradedAppleImageURL(from: $0, maxDimension: 200)
        }
        let storeURL = url.flatMap(URL.init(string:))
        let stableID = resolvedTrackId.map(ITunesAppDTO.deterministicUUID(for:)) ?? UUID()

        return AppItem(
            id: stableID,
            trackId: resolvedTrackId,
            name: rawName,
            subtitle: categoryName,
            developer: developerName,
            sectionType: resolvedSection,
            category: categoryName,
            iconSymbol: resolvedSection == .game ? "gamecontroller.fill" : "app.fill",
            iconStyle: fallbackTheme,
            iconURL: iconURL,
            screenshotURLs: [],
            storeURL: storeURL,
            priceValue: 0,
            defaultAction: .get,
            hasInAppPurchases: false,
            isArcade: false,
            rating: 4.6,
            ratingCountText: "",
            ageRating: "4+",
            chartRank: rank,
            sizeText: "",
            languageText: L10n.isVietnamese ? "VI" : "EN",
            version: "",
            whatsNew: L10n.text(vi: "Cải thiện hiệu năng và sửa lỗi.", en: "Performance improvements and bug fixes."),
            description: "\(rawName) — \(developerName).",
            screenshots: []
        )
    }
}

// MARK: - 2. Classic iTunes RSS DTO (itunes.apple.com/<country>/rss/.../json)

struct ITunesRSSResponse: Decodable, Sendable {
    let feed: ITunesRSSFeed?
}

struct ITunesRSSFeed: Decodable, Sendable {
    let entry: LossyDecodableArray<ITunesRSSEntry>?
}

struct ITunesRSSLabel: Decodable, Sendable {
    let label: String?
}

struct ITunesRSSPriceAttributes: Decodable, Sendable {
    let amount: String?
    let currency: String?
}

struct ITunesRSSPrice: Decodable, Sendable {
    let label: String?
    let attributes: ITunesRSSPriceAttributes?
}

struct ITunesRSSCategoryAttributes: Decodable, Sendable {
    let imID: String?
    let label: String?

    enum CodingKeys: String, CodingKey {
        case imID = "im:id"
        case label
    }
}

struct ITunesRSSCategory: Decodable, Sendable {
    let attributes: ITunesRSSCategoryAttributes?
}

struct ITunesRSSEntry: Decodable, Sendable {
    let id: ITunesRSSID?
    let imName: ITunesRSSLabel?
    let imArtist: ITunesRSSLabel?
    let imImage: [ITunesRSSLabel]?
    let imPrice: ITunesRSSPrice?
    let category: ITunesRSSCategory?
    let summary: ITunesRSSLabel?

    enum CodingKeys: String, CodingKey {
        case id
        case imName = "im:name"
        case imArtist = "im:artist"
        case imImage = "im:image"
        case imPrice = "im:price"
        case category
        case summary
    }

    /// Parses a lightweight `AppItem` directly from classic iTunes RSS JSON without needing `/lookup`.
    func toLightweightAppItem(rank: Int, forcedSectionType: AppSectionType? = nil) -> AppItem? {
        guard let rawName = imName?.label?.trimmingCharacters(in: .whitespacesAndNewlines),
              !rawName.isEmpty else {
            return nil
        }

        let resolvedTrackId = id?.attributes?.imID.flatMap(Int.init)
        let genreId = category?.attributes?.imID.flatMap(Int.init)
        let isGameEntry = genreId.map(AppleGenreCatalog.isGameGenre) ??
            (category?.attributes?.label?.localizedCaseInsensitiveContains("game") == true)

        let resolvedSection: AppSectionType = forcedSectionType ?? (isGameEntry ? .game : .app)
        let themes = AppColorTheme.allCases
        let themeIndex = abs(resolvedTrackId ?? rawName.hashValue) % themes.count
        let fallbackTheme = themes[themeIndex]

        let rawCategory = category?.attributes?.label?.nilIfEmpty
            ?? (resolvedSection == .game ? "Games" : "Apps")
        let categoryName = AppleGenreCatalog.localizedCategoryName(for: rawCategory)
        let developerName = imArtist?.label?.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty
            ?? L10n.text(vi: "Nhà phát triển", en: "Developer")

        // Upgrade RSS icon URL (typically 100x100bb) to crisp 200x200bb
        let rawIconString = imImage?.last?.label ?? imImage?.first?.label
        let iconURL = rawIconString.flatMap {
            ITunesAppDTO.upgradedAppleImageURL(from: $0, maxDimension: 200)
        }
        let storeURL = id?.label.flatMap(URL.init(string:))

        let resolvedPrice = imPrice?.attributes?.amount.flatMap(Double.init) ?? 0
        let resolvedAction: AppActionState = {
            if resolvedPrice > 0, let formatted = imPrice?.label?.trimmingCharacters(in: .whitespacesAndNewlines), !formatted.isEmpty {
                return .price(formatted)
            }
            return .get
        }()

        let cleanDesc = summary?.label?.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty
            ?? "\(rawName) — \(developerName)."
        let stableID = resolvedTrackId.map(ITunesAppDTO.deterministicUUID(for:)) ?? UUID()

        return AppItem(
            id: stableID,
            trackId: resolvedTrackId,
            name: rawName,
            subtitle: categoryName,
            developer: developerName,
            sectionType: resolvedSection,
            category: categoryName,
            iconSymbol: resolvedSection == .game ? "gamecontroller.fill" : "app.fill",
            iconStyle: fallbackTheme,
            iconURL: iconURL,
            screenshotURLs: [],
            storeURL: storeURL,
            priceValue: resolvedPrice,
            defaultAction: resolvedAction,
            hasInAppPurchases: false,
            isArcade: false,
            rating: 4.6,
            ratingCountText: "",
            ageRating: "4+",
            chartRank: rank,
            sizeText: "",
            languageText: L10n.isVietnamese ? "VI" : "EN",
            version: "",
            whatsNew: L10n.text(vi: "Cải thiện hiệu năng và sửa lỗi.", en: "Performance improvements and bug fixes."),
            description: cleanDesc,
            screenshots: []
        )
    }
}

struct ITunesRSSID: Decodable, Sendable {
    let label: String?
    let attributes: ITunesRSSIDAttributes?
}

struct ITunesRSSIDAttributes: Decodable, Sendable {
    let imID: String?

    enum CodingKeys: String, CodingKey {
        case imID = "im:id"
    }
}

private extension String {
    var nilIfEmpty: String? {
        isEmpty ? nil : self
    }
}

// MARK: - 3. iTunes Lookup & Search DTO (itunes.apple.com/lookup & /search)

struct ITunesLookupResponse: Decodable, Sendable {
    let resultCount: Int?
    let results: LossyDecodableArray<ITunesAppDTO>?
}

/// Defensive DTO where every potentially missing Apple JSON field is Optional (`?`).
struct ITunesAppDTO: Decodable, Sendable {
    let trackId: Int?
    let trackName: String?
    let sellerName: String?
    let artistName: String?
    let primaryGenreName: String?
    let genres: [String]?
    let artworkUrl512: String?
    let artworkUrl100: String?
    let artworkUrl60: String?
    let screenshotUrls: [String]?
    let ipadScreenshotUrls: [String]?
    let trackViewUrl: String?
    let averageUserRating: Double?
    let userRatingCount: Int?
    let contentAdvisoryRating: String?
    let price: Double?
    let formattedPrice: String?
    let version: String?
    let releaseNotes: String?
    let description: String?
    let fileSizeBytes: String?
    let languageCodesISO2A: [String]?

    var isGame: Bool {
        if primaryGenreName?.localizedCaseInsensitiveContains("game") == true ||
            primaryGenreName?.localizedCaseInsensitiveContains("trò chơi") == true {
            return true
        }
        return genres?.contains(where: {
            $0.localizedCaseInsensitiveContains("game") ||
            $0.localizedCaseInsensitiveContains("trò chơi")
        }) ?? false
    }

    /// Safely maps this DTO into an `AppItem` with crash-proof fallbacks for every optional field.
    func toAppItem(rank: Int? = nil, forcedSectionType: AppSectionType? = nil) -> AppItem? {
        guard let rawName = trackName?.trimmingCharacters(in: .whitespacesAndNewlines),
              !rawName.isEmpty else {
            return nil
        }

        let resolvedTrackId = trackId
        let resolvedSection: AppSectionType = forcedSectionType ?? (isGame ? .game : .app)
        let themes = AppColorTheme.allCases
        let themeIndex = abs(resolvedTrackId ?? rawName.hashValue) % themes.count
        let fallbackTheme = themes[themeIndex]

        // Prefer crisp 512px Retina app icon
        let resolvedIconURL: URL? = {
            if let rawIcon = artworkUrl512 ?? artworkUrl100 ?? artworkUrl60 {
                return Self.upgradedAppleImageURL(from: rawIcon, maxDimension: 512)
            }
            return nil
        }()

        // Parse real iPhone screenshots (falling back to iPad screenshots if needed)
        // and upgrade Apple's default low-res thumbnails (e.g. 320x480bb / 406x228bb) to Retina 1920px HD.
        let rawScreenshotStrings = (screenshotUrls?.isEmpty == false)
            ? (screenshotUrls ?? [])
            : (ipadScreenshotUrls ?? [])
        let resolvedScreenshotURLs = rawScreenshotStrings
            .prefix(10)
            .compactMap { Self.upgradedAppleImageURL(from: $0, maxDimension: 1920) }

        let resolvedPrice = price ?? 0
        let resolvedAction: AppActionState = {
            if resolvedPrice > 0, let formatted = formattedPrice?.trimmingCharacters(in: .whitespacesAndNewlines), !formatted.isEmpty {
                return .price(formatted)
            }
            return .get
        }()

        let developerName = sellerName ?? artistName ?? L10n.text(vi: "Nhà phát triển", en: "Developer")
        let rawCategoryName = primaryGenreName ?? (resolvedSection == .game ? "Games" : "Apps")
        let categoryName = AppleGenreCatalog.localizedCategoryName(for: rawCategoryName)
        let fallbackSymbol = resolvedSection == .game ? "gamecontroller.fill" : "app.fill"

        // Build ScreenshotMock array preserving remote imageURL + local theme fallback
        let mappedScreenshots: [ScreenshotMock] = {
            guard !resolvedScreenshotURLs.isEmpty else {
                return [
                    ScreenshotMock(
                        title: rawName,
                        subtitle: categoryName,
                        theme: fallbackTheme,
                        sfSymbol: fallbackSymbol
                    )
                ]
            }
            return resolvedScreenshotURLs.enumerated().map { index, url in
                ScreenshotMock(
                    title: rawName,
                    subtitle: "\(categoryName) · Preview \(index + 1)",
                    theme: themes[(themeIndex + index) % themes.count],
                    sfSymbol: fallbackSymbol,
                    imageURL: url
                )
            }
        }()

        let cleanDescription: String = {
            let trimmed = description?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return trimmed.isEmpty ? "\(rawName) by \(developerName)." : trimmed
        }()

        let cleanWhatsNew: String = {
            let trimmed = releaseNotes?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return trimmed.isEmpty
                ? L10n.text(vi: "Cải thiện hiệu năng và sửa lỗi.", en: "Performance improvements and bug fixes.")
                : trimmed
        }()

        // Apple's public Lookup API does not expose the short App Store subtitle field.
        // Using `primaryGenreName` matches native App Store rows cleanly without pulling
        // raw markdown bullets or bracketed headers from `description`.
        let cleanSubtitle = categoryName

        let stableID: UUID = {
            if let resolvedTrackId {
                return Self.deterministicUUID(for: resolvedTrackId)
            }
            return UUID()
        }()

        return AppItem(
            id: stableID,
            trackId: resolvedTrackId,
            name: rawName,
            subtitle: cleanSubtitle,
            developer: developerName,
            sectionType: resolvedSection,
            category: categoryName,
            iconSymbol: fallbackSymbol,
            iconStyle: fallbackTheme,
            iconURL: resolvedIconURL,
            screenshotURLs: resolvedScreenshotURLs,
            storeURL: trackViewUrl.flatMap(URL.init(string:)),
            priceValue: resolvedPrice,
            defaultAction: resolvedAction,
            hasInAppPurchases: resolvedPrice == 0,
            isArcade: false,
            rating: averageUserRating ?? 4.7,
            ratingCountText: Self.formatRatingCount(userRatingCount ?? 0),
            ageRating: contentAdvisoryRating ?? "4+",
            chartRank: rank,
            sizeText: Self.formatByteSize(fileSizeBytes),
            languageText: Self.formatLanguages(languageCodesISO2A),
            version: version ?? "1.0",
            whatsNew: cleanWhatsNew,
            description: cleanDescription,
            screenshots: mappedScreenshots
        )
    }

    // MARK: - Formatting Helpers

    /// Upgrades Apple CDN (`mzstatic.com`) artwork and screenshot thumbnail URLs
    /// (e.g. `320x480bb.jpg`, `406x228bb.jpg`, `392x696bb.png`) to crisp Retina resolution
    /// while preserving original aspect ratio via Apple's bounding-box (`bb`) transform.
    static func upgradedAppleImageURL(from rawString: String, maxDimension: Int) -> URL? {
        let trimmed = rawString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        guard trimmed.contains("mzstatic.com") else { return URL(string: trimmed) }

        let pattern = #"/\d+x\d+[a-zA-Z0-9-]*\.(jpg|jpeg|png|webp)$"#
        let upgraded = trimmed.replacingOccurrences(
            of: pattern,
            with: "/\(maxDimension)x\(maxDimension)bb.jpg",
            options: [.regularExpression, .caseInsensitive]
        )
        return URL(string: upgraded) ?? URL(string: trimmed)
    }

    static func deterministicUUID(for trackId: Int) -> UUID {
        let hex = String(format: "00000000-0000-4000-8000-%012llX", UInt64(abs(trackId)))
        return UUID(uuidString: hex) ?? UUID()
    }

    private static func formatRatingCount(_ count: Int) -> String {
        switch count {
        case 1_000_000...:
            return String(format: "%.1f Tr", Double(count) / 1_000_000).replacingOccurrences(of: ".", with: ",")
        case 1_000...:
            return String(format: "%.1f N", Double(count) / 1_000).replacingOccurrences(of: ".", with: ",")
        case 1...:
            return "\(count)"
        default:
            return "New"
        }
    }

    private static func formatByteSize(_ raw: String?) -> String {
        guard let raw, let bytes = Double(raw), bytes > 0 else { return "N/A" }
        let mb = bytes / (1024 * 1024)
        if mb >= 1024 {
            return String(format: "%.1f GB", locale: Locale(identifier: L10n.appleAPILanguageCode), mb / 1024)
        }
        return String(format: "%.1f MB", locale: Locale(identifier: L10n.appleAPILanguageCode), mb)
    }

    private static func formatLanguages(_ codes: [String]?) -> String {
        guard let codes, !codes.isEmpty else { return "EN" }
        if codes.count == 1 { return codes[0] }
        return L10n.text(vi: "+\(codes.count - 1) ngôn ngữ", en: "+\(codes.count - 1) More")
    }
}
