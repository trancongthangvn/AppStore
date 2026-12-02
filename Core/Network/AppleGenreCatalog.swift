import Foundation

// MARK: - AppleGenre

/// Represents an official Apple App Store category or game subcategory with localized Vietnamese metadata.
struct AppleGenre: Identifiable, Hashable, Sendable {
    let id: Int
    let vietnameseName: String
    let englishName: String
    let sfSymbol: String
    let theme: AppColorTheme
    let sectionType: AppSectionType

    /// Localized genre display name matching the active iOS system language (`vi` vs `en`).
    var localizedName: String {
        L10n.isVietnamese ? vietnameseName : englishName
    }

    init(
        id: Int,
        vietnameseName: String,
        englishName: String,
        sfSymbol: String,
        theme: AppColorTheme,
        sectionType: AppSectionType
    ) {
        self.id = id
        self.vietnameseName = vietnameseName
        self.englishName = englishName
        self.sfSymbol = sfSymbol
        self.theme = theme
        self.sectionType = sectionType
    }
}

// MARK: - AppleGenreCatalog

/// Complete catalog of official Apple App Store Vietnam categories:
/// - 24 App categories (`sectionType == .app`)
/// - 16 Game subcategories under root genre `6014` (`sectionType == .game`)
enum AppleGenreCatalog {
    /// Root Apple genre ID for all iOS Games.
    static let gamesRootGenreId: Int = 6014

    // MARK: - 24 App Categories

    static let appGenres: [AppleGenre] = [
        AppleGenre(id: 6015, vietnameseName: "Tài chính", englishName: "Finance", sfSymbol: "creditcard.fill", theme: .emerald, sectionType: .app),
        AppleGenre(id: 6005, vietnameseName: "Mạng xã hội", englishName: "Social Networking", sfSymbol: "bubble.left.and.bubble.right.fill", theme: .ocean, sectionType: .app),
        AppleGenre(id: 6008, vietnameseName: "Ảnh & Video", englishName: "Photo & Video", sfSymbol: "camera.fill", theme: .sunset, sectionType: .app),
        AppleGenre(id: 6016, vietnameseName: "Giải trí", englishName: "Entertainment", sfSymbol: "popcorn.fill", theme: .crimson, sectionType: .app),
        AppleGenre(id: 6024, vietnameseName: "Mua sắm", englishName: "Shopping", sfSymbol: "bag.fill", theme: .amber, sectionType: .app),
        AppleGenre(id: 6002, vietnameseName: "Tiện ích", englishName: "Utilities", sfSymbol: "wrench.and.screwdriver.fill", theme: .slate, sectionType: .app),
        AppleGenre(id: 6007, vietnameseName: "Năng suất", englishName: "Productivity", sfSymbol: "checkmark.circle.fill", theme: .indigo, sectionType: .app),
        AppleGenre(id: 6011, vietnameseName: "Nhạc", englishName: "Music", sfSymbol: "music.note", theme: .crimson, sectionType: .app),
        AppleGenre(id: 6013, vietnameseName: "Sức khỏe & Thể hình", englishName: "Health & Fitness", sfSymbol: "heart.fill", theme: .crimson, sectionType: .app),
        AppleGenre(id: 6003, vietnameseName: "Du lịch", englishName: "Travel", sfSymbol: "airplane", theme: .ocean, sectionType: .app),
        AppleGenre(id: 6012, vietnameseName: "Lối sống", englishName: "Lifestyle", sfSymbol: "sparkles", theme: .violet, sectionType: .app),
        AppleGenre(id: 6017, vietnameseName: "Giáo dục", englishName: "Education", sfSymbol: "graduationcap.fill", theme: .indigo, sectionType: .app),
        AppleGenre(id: 6000, vietnameseName: "Kinh doanh", englishName: "Business", sfSymbol: "briefcase.fill", theme: .slate, sectionType: .app),
        AppleGenre(id: 6009, vietnameseName: "Tin tức", englishName: "News", sfSymbol: "newspaper.fill", theme: .crimson, sectionType: .app),
        AppleGenre(id: 6023, vietnameseName: "Đồ ăn & Đồ uống", englishName: "Food & Drink", sfSymbol: "fork.knife", theme: .sunset, sectionType: .app),
        AppleGenre(id: 6010, vietnameseName: "Dẫn đường", englishName: "Navigation", sfSymbol: "location.north.fill", theme: .teal, sectionType: .app),
        AppleGenre(id: 6027, vietnameseName: "Đồ họa & Thiết kế", englishName: "Graphics & Design", sfSymbol: "paintbrush.pointed.fill", theme: .violet, sectionType: .app),
        AppleGenre(id: 6018, vietnameseName: "Sách", englishName: "Books", sfSymbol: "book.fill", theme: .amber, sectionType: .app),
        AppleGenre(id: 6001, vietnameseName: "Thời tiết", englishName: "Weather", sfSymbol: "cloud.sun.fill", theme: .ocean, sectionType: .app),
        AppleGenre(id: 6004, vietnameseName: "Thể thao", englishName: "Sports", sfSymbol: "sportscourt.fill", theme: .forest, sectionType: .app),
        AppleGenre(id: 6020, vietnameseName: "Y tế", englishName: "Medical", sfSymbol: "cross.case.fill", theme: .crimson, sectionType: .app),
        AppleGenre(id: 6006, vietnameseName: "Tra cứu", englishName: "Reference", sfSymbol: "books.vertical.fill", theme: .teal, sectionType: .app),
        AppleGenre(id: 6026, vietnameseName: "Công cụ nhà phát triển", englishName: "Developer Tools", sfSymbol: "chevron.left.forwardslash.chevron.right", theme: .slate, sectionType: .app),
        AppleGenre(id: 6021, vietnameseName: "Báo & Tạp chí", englishName: "Magazines & Newspapers", sfSymbol: "doc.richtext.fill", theme: .indigo, sectionType: .app)
    ]

    // MARK: - 16 Game Subcategories (Under Root 6014)

    static let gameGenres: [AppleGenre] = [
        AppleGenre(id: 7001, vietnameseName: "Hành động", englishName: "Action", sfSymbol: "bolt.fill", theme: .crimson, sectionType: .game),
        AppleGenre(id: 7002, vietnameseName: "Phiêu lưu", englishName: "Adventure", sfSymbol: "map.fill", theme: .forest, sectionType: .game),
        AppleGenre(id: 7003, vietnameseName: "Phổ thông", englishName: "Casual", sfSymbol: "sparkles", theme: .sunset, sectionType: .game),
        AppleGenre(id: 7004, vietnameseName: "Cờ bàn", englishName: "Board", sfSymbol: "checkerboard.rectangle", theme: .amber, sectionType: .game),
        AppleGenre(id: 7005, vietnameseName: "Thẻ bài", englishName: "Card", sfSymbol: "suit.spade.fill", theme: .slate, sectionType: .game),
        AppleGenre(id: 7006, vietnameseName: "Sòng bạc", englishName: "Casino", sfSymbol: "dice.fill", theme: .crimson, sectionType: .game),
        AppleGenre(id: 7009, vietnameseName: "Gia đình", englishName: "Family", sfSymbol: "figure.2.and.child.holdinghands", theme: .emerald, sectionType: .game),
        AppleGenre(id: 7011, vietnameseName: "Âm nhạc", englishName: "Music", sfSymbol: "music.quarternote.3", theme: .violet, sectionType: .game),
        AppleGenre(id: 7012, vietnameseName: "Giải đố", englishName: "Puzzle", sfSymbol: "puzzlepiece.extension.fill", theme: .teal, sectionType: .game),
        AppleGenre(id: 7013, vietnameseName: "Đua xe", englishName: "Racing", sfSymbol: "flag.checkered", theme: .crimson, sectionType: .game),
        AppleGenre(id: 7014, vietnameseName: "Nhập vai", englishName: "Role Playing", sfSymbol: "shield.lefthalf.filled", theme: .indigo, sectionType: .game),
        AppleGenre(id: 7015, vietnameseName: "Mô phỏng", englishName: "Simulation", sfSymbol: "cube.fill", theme: .ocean, sectionType: .game),
        AppleGenre(id: 7016, vietnameseName: "Thể thao", englishName: "Sports", sfSymbol: "soccerball", theme: .forest, sectionType: .game),
        AppleGenre(id: 7017, vietnameseName: "Chiến thuật", englishName: "Strategy", sfSymbol: "crown.fill", theme: .amber, sectionType: .game),
        AppleGenre(id: 7018, vietnameseName: "Đố vui", englishName: "Trivia", sfSymbol: "questionmark.circle.fill", theme: .violet, sectionType: .game),
        AppleGenre(id: 7019, vietnameseName: "Tìm chữ", englishName: "Word", sfSymbol: "textformat.abc", theme: .teal, sectionType: .game)
    ]

    /// Combined list of all 40 official App Store categories and game subcategories.
    static let allGenres: [AppleGenre] = appGenres + gameGenres

    /// O(1) lookup dictionary keyed by Apple genre ID.
    private static let genresById: [Int: AppleGenre] = Dictionary(
        uniqueKeysWithValues: allGenres.map { ($0.id, $0) }
    )

    /// Returns the `AppleGenre` matching an Apple genre ID, if present in the catalog.
    static func genre(for id: Int) -> AppleGenre? {
        genresById[id]
    }

    /// Returns `true` if the given Apple genre ID belongs to Games (`6014` or `7000...7099`).
    static func isGameGenre(_ id: Int) -> Bool {
        id == gamesRootGenreId || (7000...7099).contains(id)
    }

    /// Maps an Apple API `primaryGenreName` (which Apple often returns in English such as `"Games"` or `"Finance"`)
    /// to the localized name matching the user's active iOS system language (`vi` vs `en`).
    static func localizedCategoryName(for rawCategory: String) -> String {
        let trimmed = rawCategory.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return rawCategory }

        if trimmed.localizedCaseInsensitiveCompare("Games") == .orderedSame ||
            trimmed.localizedCaseInsensitiveCompare("Trò chơi") == .orderedSame {
            return L10n.text(vi: "Trò chơi", en: "Games")
        }

        if let match = allGenres.first(where: {
            $0.englishName.localizedCaseInsensitiveCompare(trimmed) == .orderedSame ||
            $0.vietnameseName.localizedCaseInsensitiveCompare(trimmed) == .orderedSame
        }) {
            return match.localizedName
        }

        return trimmed
    }
}
