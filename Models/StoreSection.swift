import Foundation

// MARK: - Store Section Model

/// Server/data-driven section model powering infinite, visually varied vertical feeds
/// across Today, Games, Apps, Arcade, and Search.
struct StoreSection: Identifiable, Hashable, Sendable {
    let id: UUID
    let kind: StoreSectionKind

    init(id: UUID = UUID(), kind: StoreSectionKind) {
        self.id = id
        self.kind = kind
    }
}

// MARK: - Store Section Kind (10 Authentic App Store Layouts)

/// Enumerates the 10 distinct visual section layouts rendered by `StoreSectionRenderer`.
enum StoreSectionKind: Hashable, Sendable {
    /// Horizontal category pill bar directly beneath page headers.
    case categoryPills([AppCategoryItem])

    /// Large horizontal paging banners with right-edge peek.
    case featuredBanners([FeaturedBannerItem])

    /// 3-row horizontal column shelf with numbered Top Chart ranks (1, 2, 3...).
    case rankedShelf(title: String, subtitle: String?, apps: [AppItem])

    /// 3-row horizontal column shelf without rank numbers.
    case compactShelf(title: String, subtitle: String?, apps: [AppItem])

    /// Roomier 2-row horizontal column shelf for curated editorial collections.
    case twoRowShelf(title: String, subtitle: String?, apps: [AppItem])

    /// Horizontal In-App Events carousel with status badge and attached app bar.
    case inAppEvents(title: String, subtitle: String?, events: [InAppEventItem])

    /// Large horizontal spotlight cards pairing an `AppRowView` header with 3 live screenshots below.
    case screenshotSpotlight(title: String, subtitle: String?, apps: [AppItem])

    /// Single-row horizontal strip of 88x88pt app icon tiles with title, category, and compact Get button.
    case iconTileCarousel(title: String, subtitle: String?, apps: [AppItem])

    /// Full-width editorial card inserted mid-feed to break visual rhythm.
    case editorialSpotlight(EditorialItem)

    /// Vertical category directory list with colored SF Symbol badges and disclosure chevrons.
    case topCategories(title: String, categories: [AppCategoryItem])
}
