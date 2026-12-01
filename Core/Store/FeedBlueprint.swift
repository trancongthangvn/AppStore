import Foundation

// MARK: - Feed Blueprint Models

/// Defines where a dynamically generated section fetches its live App Store data.
enum FeedSource: Hashable, Sendable {
    case genre(id: Int, isPaid: Bool = false)
    case topic(keyword: String)
}

/// Visual layout style rotated across paginated sections so no two adjacent sections repeat.
enum FeedLayoutStyle: Hashable, Sendable, CaseIterable {
    case rankedShelf
    case screenshotSpotlight
    case compactShelf
    case iconTileCarousel
    case twoRowShelf
    case editorialSpotlight
}

/// Declarative blueprint describing a single dynamically generated App Store section.
struct FeedSectionBlueprint: Hashable, Sendable {
    let title: String
    let subtitle: String?
    let source: FeedSource
    let layout: FeedLayoutStyle
    let isArcadeBadge: Bool

    init(
        title: String,
        subtitle: String? = nil,
        source: FeedSource,
        layout: FeedLayoutStyle,
        isArcadeBadge: Bool = false
    ) {
        self.title = title
        self.subtitle = subtitle
        self.source = source
        self.layout = layout
        self.isArcadeBadge = isArcadeBadge
    }
}

// MARK: - Infinite Feed Blueprint Registry

/// Provides curated multi-genre & editorial topic blueprints for Apps, Games, and Arcade,
/// plus an infinite procedural generator once a user scrolls past the initial catalog.
enum FeedBlueprint {

    // MARK: - Apps Tab Blueprints (19 curated sections, alternating layouts)

    static let appsCatalog: [FeedSectionBlueprint] = [
        FeedSectionBlueprint(title: "Photo & Video", subtitle: "Capture and edit like a pro", source: .genre(id: 6008), layout: .screenshotSpotlight),
        FeedSectionBlueprint(title: "Productivity Essentials", subtitle: "Get more done every day", source: .genre(id: 6007), layout: .rankedShelf),
        FeedSectionBlueprint(title: "Smart Productivity Tools", subtitle: "Work faster on iPhone", source: .topic(keyword: "Productivity"), layout: .iconTileCarousel),
        FeedSectionBlueprint(title: "Essential Utilities", subtitle: "Everyday iPhone power tools", source: .genre(id: 6002), layout: .twoRowShelf),
        FeedSectionBlueprint(title: "Social & Messaging", subtitle: "Stay close with friends", source: .genre(id: 6005), layout: .compactShelf),
        FeedSectionBlueprint(title: "Video Editors We Love", subtitle: "Cut, color & share reels", source: .topic(keyword: "Video Editor"), layout: .editorialSpotlight),
        FeedSectionBlueprint(title: "Personal Finance", subtitle: "Budgeting, banking & investing", source: .genre(id: 6015), layout: .rankedShelf),
        FeedSectionBlueprint(title: "Entertainment Picks", subtitle: "Stream, watch & unwind", source: .genre(id: 6016), layout: .screenshotSpotlight),
        FeedSectionBlueprint(title: "Home Screen Widgets", subtitle: "Customize your iPhone look", source: .topic(keyword: "Widgets"), layout: .iconTileCarousel),
        FeedSectionBlueprint(title: "Health & Fitness", subtitle: "Sleep, workouts & mindfulness", source: .genre(id: 6013), layout: .twoRowShelf),
        FeedSectionBlueprint(title: "Music & Audio", subtitle: "Listen, mix & create sound", source: .genre(id: 6011), layout: .compactShelf),
        FeedSectionBlueprint(title: "Smart Notes & Writing", subtitle: "Capture ideas effortlessly", source: .topic(keyword: "Notes"), layout: .screenshotSpotlight),
        FeedSectionBlueprint(title: "Travel & Navigation", subtitle: "Flights, maps & local guides", source: .genre(id: 6003), layout: .rankedShelf),
        FeedSectionBlueprint(title: "Learn Something New", subtitle: "Languages, coding & courses", source: .genre(id: 6017), layout: .iconTileCarousel),
        FeedSectionBlueprint(title: "Deep Focus & Timers", subtitle: "Build calm daily habits", source: .topic(keyword: "Focus Timer"), layout: .editorialSpotlight),
        FeedSectionBlueprint(title: "Shopping Favorites", subtitle: "Deals, fashion & delivery", source: .genre(id: 6024), layout: .twoRowShelf),
        FeedSectionBlueprint(title: "Graphics & Design", subtitle: "Draw, vector & layout on iPhone", source: .genre(id: 6027), layout: .screenshotSpotlight),
        FeedSectionBlueprint(title: "Lifestyle & Home", subtitle: "Recipes, decor & daily rituals", source: .genre(id: 6012), layout: .compactShelf),
        FeedSectionBlueprint(title: "Cloud Storage & Files", subtitle: "Keep documents everywhere", source: .topic(keyword: "Cloud Storage"), layout: .iconTileCarousel)
    ]

    // MARK: - Games Tab Blueprints (18 curated sections, alternating layouts)

    static let gamesCatalog: [FeedSectionBlueprint] = [
        FeedSectionBlueprint(title: "Action Hits", subtitle: "Fast-paced reflexes & combat", source: .genre(id: 7001), layout: .screenshotSpotlight),
        FeedSectionBlueprint(title: "Top Role-Playing Games", subtitle: "Epic quests & character builds", source: .genre(id: 7014), layout: .rankedShelf),
        FeedSectionBlueprint(title: "Open World Adventures", subtitle: "Explore without limits", source: .topic(keyword: "Open World Game"), layout: .iconTileCarousel),
        FeedSectionBlueprint(title: "Strategy & Tactics", subtitle: "Outthink rivals on every turn", source: .genre(id: 7017), layout: .twoRowShelf),
        FeedSectionBlueprint(title: "Brain-Teasing Puzzles", subtitle: "Clever logic & relaxing grids", source: .genre(id: 7012), layout: .compactShelf),
        FeedSectionBlueprint(title: "Great Offline Games", subtitle: "Play anywhere, no Wi-Fi needed", source: .topic(keyword: "Offline Games"), layout: .editorialSpotlight),
        FeedSectionBlueprint(title: "High-Speed Racing", subtitle: "Drift, tune & chase the podium", source: .genre(id: 7013), layout: .screenshotSpotlight),
        FeedSectionBlueprint(title: "Story-Rich Adventures", subtitle: "Unforgettable worlds to discover", source: .genre(id: 7002), layout: .rankedShelf),
        FeedSectionBlueprint(title: "Play Together: Multiplayer", subtitle: "Squad up with friends online", source: .topic(keyword: "Multiplayer Game"), layout: .iconTileCarousel),
        FeedSectionBlueprint(title: "Simulation Worlds", subtitle: "Build cities, farms & empires", source: .genre(id: 7015), layout: .twoRowShelf),
        FeedSectionBlueprint(title: "Sports Champions", subtitle: "Football, basketball & racing", source: .genre(id: 7016), layout: .compactShelf),
        FeedSectionBlueprint(title: "Indie Gems", subtitle: "Handcrafted games with heart", source: .topic(keyword: "Indie Game"), layout: .screenshotSpotlight),
        FeedSectionBlueprint(title: "Casual Favorites", subtitle: "Instant fun for quick breaks", source: .genre(id: 7003), layout: .rankedShelf),
        FeedSectionBlueprint(title: "Card & Deckbuilders", subtitle: "Collect, craft & duel", source: .genre(id: 7005), layout: .iconTileCarousel),
        FeedSectionBlueprint(title: "Survival Challenges", subtitle: "Craft, endure & explore", source: .topic(keyword: "Survival Game"), layout: .editorialSpotlight),
        FeedSectionBlueprint(title: "Board & Tabletop", subtitle: "Classic matches reimagined", source: .genre(id: 7004), layout: .twoRowShelf),
        FeedSectionBlueprint(title: "Music & Rhythm Games", subtitle: "Tap and flow on the beat", source: .genre(id: 7011), layout: .compactShelf),
        FeedSectionBlueprint(title: "Anime RPG Spotlight", subtitle: "Stylized worlds & squad battles", source: .topic(keyword: "Anime RPG"), layout: .screenshotSpotlight)
    ]

    // MARK: - Arcade Tab Blueprints (15 curated sections, alternating layouts)

    static let arcadeCatalog: [FeedSectionBlueprint] = [
        FeedSectionBlueprint(title: "Arcade Originals", subtitle: "Exclusive worlds crafted for Arcade", source: .topic(keyword: "Apple Arcade"), layout: .screenshotSpotlight, isArcadeBadge: true),
        FeedSectionBlueprint(title: "Timeless Classics+", subtitle: "Iconic hits with zero ads", source: .topic(keyword: "Classic Puzzle Game"), layout: .rankedShelf, isArcadeBadge: true),
        FeedSectionBlueprint(title: "Cozy & Relaxing Picks", subtitle: "Unwind at your own pace", source: .topic(keyword: "Cozy Game"), layout: .iconTileCarousel, isArcadeBadge: true),
        FeedSectionBlueprint(title: "Family Game Night", subtitle: "Fun for every age group", source: .genre(id: 7009), layout: .twoRowShelf, isArcadeBadge: true),
        FeedSectionBlueprint(title: "Pure Puzzle Craft", subtitle: "No timers, no interruptions", source: .genre(id: 7012, isPaid: true), layout: .compactShelf, isArcadeBadge: true),
        FeedSectionBlueprint(title: "Indie Story Spotlight", subtitle: "Award-winning narrative journeys", source: .topic(keyword: "Adventure Indie"), layout: .editorialSpotlight, isArcadeBadge: true),
        FeedSectionBlueprint(title: "Retro Arcade Action", subtitle: "Pixel art & high-score thrills", source: .topic(keyword: "Retro Arcade"), layout: .screenshotSpotlight, isArcadeBadge: true),
        FeedSectionBlueprint(title: "Tactical Strategy+", subtitle: "Deep turn-based mastery", source: .genre(id: 7017, isPaid: true), layout: .rankedShelf, isArcadeBadge: true),
        FeedSectionBlueprint(title: "Rhythm & Soundscapes", subtitle: "Headphones recommended", source: .genre(id: 7011), layout: .iconTileCarousel, isArcadeBadge: true),
        FeedSectionBlueprint(title: "Controller-Ready Hits", subtitle: "Console feel on iPhone", source: .topic(keyword: "Controller Game"), layout: .twoRowShelf, isArcadeBadge: true),
        FeedSectionBlueprint(title: "Sports on Arcade", subtitle: "Championship play without IAP", source: .genre(id: 7016), layout: .compactShelf, isArcadeBadge: true),
        FeedSectionBlueprint(title: "Creative Sandboxes", subtitle: "Build, experiment & share", source: .topic(keyword: "Sandbox Builder"), layout: .screenshotSpotlight, isArcadeBadge: true),
        FeedSectionBlueprint(title: "Tabletop & Card Classics", subtitle: "Solitaire, chess & strategy", source: .genre(id: 7004, isPaid: true), layout: .rankedShelf, isArcadeBadge: true),
        FeedSectionBlueprint(title: "Racing Without Limits", subtitle: "Full garages unlocked from day one", source: .genre(id: 7013, isPaid: true), layout: .iconTileCarousel, isArcadeBadge: true),
        FeedSectionBlueprint(title: "Offline Travel Companions", subtitle: "Perfect for flights & commutes", source: .topic(keyword: "Offline Adventure"), layout: .editorialSpotlight, isArcadeBadge: true)
    ]

    // MARK: - Infinite Procedural Loop Extensions

    private static let infiniteAppModifiers: [(title: String, subtitle: String, keyword: String)] = [
        ("Minimalist Essentials", "Clean design with zero clutter", "Minimalist"),
        ("Creative Studio Tools", "Make art, audio & video anywhere", "Creative"),
        ("Dark Mode Beauties", "Crafted for OLED displays", "Dark Mode"),
        ("Pro Power Tools", "Built for demanding workflows", "Pro Tools"),
        ("Daily Habit Builders", "Small steps that stick", "Daily Habits"),
        ("Lifelong Learning", "Pick up a new skill in minutes", "Learning"),
        ("Calm & Mindful Apps", "Breathe, journal & unwind", "Mindfulness"),
        ("Smart Camera & Filters", "Elevate every shot on iPhone", "Camera Filter"),
        ("Audio & Podcast Picks", "Crisp listening for commutes", "Podcast Audio"),
        ("Design & Color Palettes", "Inspiration for visual thinkers", "Design Tool")
    ]

    private static let infiniteGameModifiers: [(title: String, subtitle: String, keyword: String)] = [
        ("Retro Pixel Classics", "Nostalgic charm, modern polish", "Retro Pixel"),
        ("Co-op Squad Favorites", "Better with friends", "Co-op Game"),
        ("Sci-Fi Odyssey", "Explore distant galaxies", "Sci-Fi Game"),
        ("Tactical Roguelikes", "Every run tells a new story", "Roguelike"),
        ("Cozy Island Escapes", "Warm visuals & gentle gameplay", "Cozy Island"),
        ("Speedrun & Arcade", "Shave milliseconds off your best", "Arcade Runner"),
        ("Fantasy Kingdoms", "Dragons, magic & grand quests", "Fantasy RPG"),
        ("Physics & Logic Toys", "Playful experiments on touch", "Physics Puzzle"),
        ("Motorsport Legends", "Precision racing on every turn", "Motorsport"),
        ("Stealth & Mystery", "Unravel secrets in the shadows", "Mystery Game")
    ]

    private static let layoutRotation: [FeedLayoutStyle] = [
        .screenshotSpotlight,
        .rankedShelf,
        .iconTileCarousel,
        .twoRowShelf,
        .compactShelf,
        .editorialSpotlight
    ]

    // MARK: - Infinite Accessors

    static func appsBlueprint(at index: Int) -> FeedSectionBlueprint {
        if index < appsCatalog.count {
            return appsCatalog[index]
        }
        let overflow = index - appsCatalog.count
        let theme = infiniteAppModifiers[overflow % infiniteAppModifiers.count]
        let cycle = (overflow / infiniteAppModifiers.count) + 1
        let title = cycle > 1 ? "\(theme.title) · Vol. \(cycle)" : theme.title
        let layout = layoutRotation[index % layoutRotation.count]
        return FeedSectionBlueprint(
            title: title,
            subtitle: theme.subtitle,
            source: .topic(keyword: theme.keyword),
            layout: layout
        )
    }

    static func gamesBlueprint(at index: Int) -> FeedSectionBlueprint {
        if index < gamesCatalog.count {
            return gamesCatalog[index]
        }
        let overflow = index - gamesCatalog.count
        let theme = infiniteGameModifiers[overflow % infiniteGameModifiers.count]
        let cycle = (overflow / infiniteGameModifiers.count) + 1
        let title = cycle > 1 ? "\(theme.title) · Vol. \(cycle)" : theme.title
        let layout = layoutRotation[index % layoutRotation.count]
        return FeedSectionBlueprint(
            title: title,
            subtitle: theme.subtitle,
            source: .topic(keyword: theme.keyword),
            layout: layout
        )
    }

    static func arcadeBlueprint(at index: Int) -> FeedSectionBlueprint {
        if index < arcadeCatalog.count {
            return arcadeCatalog[index]
        }
        let overflow = index - arcadeCatalog.count
        let theme = infiniteGameModifiers[(overflow + 3) % infiniteGameModifiers.count]
        let cycle = (overflow / infiniteGameModifiers.count) + 1
        let title = cycle > 1 ? "\(theme.title)+ · Vol. \(cycle)" : "\(theme.title)+"
        let layout = layoutRotation[index % layoutRotation.count]
        return FeedSectionBlueprint(
            title: title,
            subtitle: "Included with Apple Arcade · \(theme.subtitle)",
            source: .topic(keyword: theme.keyword),
            layout: layout,
            isArcadeBadge: true
        )
    }
}
