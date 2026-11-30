import Foundation

/// Data model representing an App Store browse category used in `CategoryPillsBar`
/// and `TopCategoriesSection`.
struct AppCategoryItem: Identifiable, Hashable, Sendable {
    let id: UUID
    let name: String
    let iconSymbol: String
    let color: AppColorTheme
    let sectionType: AppSectionType

    init(
        id: UUID = UUID(),
        name: String,
        iconSymbol: String,
        color: AppColorTheme,
        sectionType: AppSectionType
    ) {
        self.id = id
        self.name = name
        self.iconSymbol = iconSymbol
        self.color = color
        self.sectionType = sectionType
    }
}
