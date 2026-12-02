import Foundation

/// Data model representing an App Store browse category used in `CategoryPillsBar`
/// and `TopCategoriesSection`.
struct AppCategoryItem: Identifiable, Hashable, Sendable {
    let id: UUID
    let genreId: Int?
    let name: String
    let iconSymbol: String
    let color: AppColorTheme
    let sectionType: AppSectionType

    init(
        id: UUID = UUID(),
        genreId: Int? = nil,
        name: String,
        iconSymbol: String,
        color: AppColorTheme,
        sectionType: AppSectionType
    ) {
        self.id = id
        self.genreId = genreId
        self.name = name
        self.iconSymbol = iconSymbol
        self.color = color
        self.sectionType = sectionType
    }

    init(genre: AppleGenre) {
        self.id = UUID()
        self.genreId = genre.id
        self.name = genre.localizedName
        self.iconSymbol = genre.sfSymbol
        self.color = genre.theme
        self.sectionType = genre.sectionType
    }

    /// Resolves the official `AppleGenre` from `AppleGenreCatalog`, if backed by a genre ID.
    var appleGenre: AppleGenre? {
        if let genreId, let found = AppleGenreCatalog.genre(for: genreId) {
            return found
        }
        return AppleGenreCatalog.allGenres.first {
            $0.sectionType == sectionType &&
            ($0.vietnameseName.localizedCaseInsensitiveCompare(name) == .orderedSame ||
             $0.englishName.localizedCaseInsensitiveCompare(name) == .orderedSame)
        }
    }
}
