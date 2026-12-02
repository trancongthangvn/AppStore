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

// MARK: - Infinite Feed Blueprint Registry (Calibrated to Vietnamese App Store video.MP4)

enum FeedBlueprint {

    // MARK: - Apps Tab Blueprints (16 distinct non-overlapping Vietnamese sections)

    static var appsCatalog: [FeedSectionBlueprint] {
        [
            FeedSectionBlueprint(title: L10n.text(vi: "Ứng Dụng Hỗ Trợ Làm Việc", en: "Apps to Get Work Done"), subtitle: nil, source: .genre(id: 6007), layout: .compactShelf),
            FeedSectionBlueprint(title: L10n.text(vi: "Mua Sắm Thông Minh, Tiết Kiệm", en: "Shop Smarter & Save"), subtitle: nil, source: .genre(id: 6024), layout: .twoRowShelf),
            FeedSectionBlueprint(title: L10n.text(vi: "Lên Kế Hoạch Tiếp Theo", en: "Plan Your Finances"), subtitle: nil, source: .genre(id: 6015), layout: .compactShelf),
            FeedSectionBlueprint(title: L10n.text(vi: "Giúp Bạn Chuyên Tâm Học Tập", en: "Stay Focused & Learn"), subtitle: nil, source: .genre(id: 6017), layout: .screenshotSpotlight),
            FeedSectionBlueprint(title: L10n.text(vi: "Tăng Năng Suất Làm Việc", en: "Boost Your Productivity"), subtitle: L10n.text(vi: "Ứng dụng hiệu suất thiết yếu", en: "Essential productivity tools"), source: .topic(keyword: "PDF Scanner Cloud"), layout: .compactShelf),
            FeedSectionBlueprint(title: L10n.text(vi: "Nên Dùng với Apple Intelligence", en: "Great with Apple Intelligence"), subtitle: nil, source: .topic(keyword: "Notes Writing AI"), layout: .twoRowShelf),
            FeedSectionBlueprint(title: L10n.text(vi: "Chỉnh Sửa Ảnh & Video", en: "Photo & Video Editors"), subtitle: L10n.text(vi: "Sáng tạo hình ảnh ấn tượng", en: "Create stunning visuals"), source: .genre(id: 6008), layout: .screenshotSpotlight),
            FeedSectionBlueprint(title: L10n.text(vi: "Sức Khoẻ & Thể Dục", en: "Health & Fitness"), subtitle: L10n.text(vi: "Tập luyện, giấc ngủ & thiền định", en: "Workouts, sleep & mindfulness"), source: .genre(id: 6013), layout: .iconTileCarousel),
            FeedSectionBlueprint(title: L10n.text(vi: "Âm Nhạc & Podcast", en: "Music & Podcasts"), subtitle: L10n.text(vi: "Nghe nhạc chất lượng cao mọi lúc", en: "Stream your favorites anywhere"), source: .genre(id: 6011), layout: .compactShelf),
            FeedSectionBlueprint(title: L10n.text(vi: "Du Lịch & Bản Đồ", en: "Travel & Navigation"), subtitle: L10n.text(vi: "Đặt vé, dẫn đường & khám phá", en: "Book trips & explore"), source: .genre(id: 6003), layout: .twoRowShelf),
            FeedSectionBlueprint(title: L10n.text(vi: "Tiện Ích Thiết Yếu", en: "Essential Utilities"), subtitle: L10n.text(vi: "Công cụ thông minh cho iPhone", en: "Smart everyday tools"), source: .genre(id: 6002), layout: .iconTileCarousel),
            FeedSectionBlueprint(title: L10n.text(vi: "Ẩm Thực & Đồ Uống", en: "Food & Drink"), subtitle: L10n.text(vi: "Đặt món & khám phá quán ngon", en: "Delivery & dining favorites"), source: .genre(id: 6023), layout: .compactShelf),
            FeedSectionBlueprint(title: L10n.text(vi: "Tin Tức & Đọc Sách", en: "News & Reading"), subtitle: L10n.text(vi: "Cập nhật nhanh mỗi sáng", en: "Stay informed every morning"), source: .genre(id: 6009), layout: .twoRowShelf),
            FeedSectionBlueprint(title: L10n.text(vi: "Thiết Kế & Đồ Hoạ", en: "Graphics & Design"), subtitle: L10n.text(vi: "Vẽ, phác thảo & sáng tạo", en: "Draw, sketch & design"), source: .genre(id: 6027), layout: .screenshotSpotlight),
            FeedSectionBlueprint(title: L10n.text(vi: "Lối Sống & Nhà Cửa", en: "Lifestyle & Home"), subtitle: L10n.text(vi: "Sắp xếp cuộc sống gọn gàng hơn", en: "Organize your daily life"), source: .genre(id: 6012), layout: .compactShelf),
            FeedSectionBlueprint(title: L10n.text(vi: "Tài Chính Cá Nhân", en: "Personal Finance"), subtitle: L10n.text(vi: "Quản lý thu chi thông minh", en: "Track budgets & savings"), source: .topic(keyword: "Budget Expense Tracker"), layout: .editorialSpotlight)
        ]
    }

    // MARK: - Games Tab Blueprints (15 distinct non-overlapping sections)

    static var gamesCatalog: [FeedSectionBlueprint] {
        [
            FeedSectionBlueprint(title: L10n.text(vi: "Các Tựa Game Không Thể Bỏ Lỡ", en: "Must-Play Action Games"), subtitle: nil, source: .genre(id: 7001), layout: .compactShelf),
            FeedSectionBlueprint(title: L10n.text(vi: "Game Thích Hợp Với iPhone", en: "Great on iPhone"), subtitle: nil, source: .genre(id: 7014), layout: .screenshotSpotlight),
            FeedSectionBlueprint(title: L10n.text(vi: "Game Vui Cho Cả Gia Đình", en: "Family Favorites"), subtitle: nil, source: .genre(id: 7009), layout: .compactShelf),
            FeedSectionBlueprint(title: L10n.text(vi: "Đua Xe Tốc Độ Cao", en: "High-Speed Racing"), subtitle: L10n.text(vi: "Chinh phục mọi đường đua", en: "Master every track"), source: .genre(id: 7013), layout: .twoRowShelf),
            FeedSectionBlueprint(title: L10n.text(vi: "Chiến Thuật Đỉnh Cao", en: "Top Strategy Games"), subtitle: L10n.text(vi: "Đấu trí từng nước đi", en: "Outsmart your rivals"), source: .genre(id: 7017), layout: .compactShelf),
            FeedSectionBlueprint(title: L10n.text(vi: "Giải Đố Thư Giãn", en: "Relaxing Puzzles"), subtitle: L10n.text(vi: "Luyện trí não mỗi ngày", en: "Train your mind daily"), source: .genre(id: 7012), layout: .iconTileCarousel),
            FeedSectionBlueprint(title: L10n.text(vi: "Thế Giới Mô Phỏng", en: "Simulation Worlds"), subtitle: L10n.text(vi: "Xây dựng thành phố & nông trại", en: "Build cities & worlds"), source: .genre(id: 7015), layout: .screenshotSpotlight),
            FeedSectionBlueprint(title: L10n.text(vi: "Thể Thao Đối Kháng", en: "Competitive Sports"), subtitle: L10n.text(vi: "Bóng đá, bóng rổ & hơn thế", en: "Soccer, basketball & more"), source: .genre(id: 7016), layout: .compactShelf),
            FeedSectionBlueprint(title: L10n.text(vi: "Chơi Cùng Bạn Bè", en: "Play With Friends"), subtitle: L10n.text(vi: "Lập đội trực tuyến cực vui", en: "Team up online"), source: .topic(keyword: "Multiplayer Game"), layout: .twoRowShelf),
            FeedSectionBlueprint(title: L10n.text(vi: "Phiêu Lưu Giàu Cốt Truyện", en: "Story-Rich Adventures"), subtitle: L10n.text(vi: "Khám phá thế giới kỳ ảo", en: "Explore rich worlds"), source: .genre(id: 7002), layout: .editorialSpotlight),
            FeedSectionBlueprint(title: L10n.text(vi: "Thẻ Bài & Đấu Trường", en: "Card & Arena Battles"), subtitle: L10n.text(vi: "Sưu tầm & xây dựng bộ bài", en: "Collect & build decks"), source: .genre(id: 7005), layout: .compactShelf),
            FeedSectionBlueprint(title: L10n.text(vi: "Nhịp Điệu & Âm Nhạc", en: "Music & Rhythm"), subtitle: L10n.text(vi: "Chạm đúng nhịp điệu sôi động", en: "Tap to the beat"), source: .genre(id: 7011), layout: .iconTileCarousel),
            FeedSectionBlueprint(title: L10n.text(vi: "Game Offline Đáng Chơi", en: "Great Offline Games"), subtitle: L10n.text(vi: "Giải trí mọi nơi không cần mạng", en: "Play anywhere offline"), source: .topic(keyword: "Offline Game"), layout: .screenshotSpotlight),
            FeedSectionBlueprint(title: L10n.text(vi: "Cờ Bàn & Trò Chơi Cổ Điển", en: "Board & Classic Games"), subtitle: L10n.text(vi: "Kinh điển quen thuộc", en: "Timeless tabletop hits"), source: .genre(id: 7004), layout: .twoRowShelf),
            FeedSectionBlueprint(title: L10n.text(vi: "Sinh Tồn & Khám Phá", en: "Survival & Exploration"), subtitle: L10n.text(vi: "Chế tạo, sinh tồn & chinh phục", en: "Craft, survive & conquer"), source: .topic(keyword: "Survival Craft"), layout: .compactShelf)
        ]
    }

    // MARK: - Arcade Tab Blueprints (10 distinct Arcade sections)

    static var arcadeCatalog: [FeedSectionBlueprint] {
        [
            FeedSectionBlueprint(title: L10n.text(vi: "Chơi Game Thể Thao Trên Arcade", en: "Play Sports on Arcade"), subtitle: L10n.text(vi: "Bóng rổ, golf và hơn thế", en: "Basketball, golf & more"), source: .genre(id: 7016), layout: .twoRowShelf, isArcadeBadge: true),
            FeedSectionBlueprint(title: L10n.text(vi: "Thư Giãn Cùng Không Gian Riêng", en: "Cozy & Relaxing Games"), subtitle: L10n.text(vi: "Chơi nhẹ nhàng không quảng cáo", en: "Ad-free relaxing play"), source: .genre(id: 7012, isPaid: true), layout: .screenshotSpotlight, isArcadeBadge: true),
            FeedSectionBlueprint(title: L10n.text(vi: "Hành Động Kịch Tính Trên Arcade", en: "Action Hits on Arcade"), subtitle: L10n.text(vi: "Trải nghiệm mượt không mua in-app", en: "Smooth play with no IAPs"), source: .genre(id: 7001, isPaid: true), layout: .compactShelf, isArcadeBadge: true),
            FeedSectionBlueprint(title: L10n.text(vi: "Chơi Cùng Gia Đình", en: "Fun for the Whole Family"), subtitle: L10n.text(vi: "Vui cho mọi lứa tuổi", en: "Great for all ages"), source: .genre(id: 7009), layout: .twoRowShelf, isArcadeBadge: true),
            FeedSectionBlueprint(title: L10n.text(vi: "Chiến Thuật & Đấu Trí+", en: "Strategy & Tactics+"), subtitle: L10n.text(vi: "Mở khoá trọn vẹn ngay từ đầu", en: "Full game unlocked"), source: .genre(id: 7017, isPaid: true), layout: .iconTileCarousel, isArcadeBadge: true),
            FeedSectionBlueprint(title: L10n.text(vi: "Kinh Điển Vượt Thời Gian+", en: "Timeless Classics+"), subtitle: L10n.text(vi: "Những tựa game huyền thoại", en: "Legendary games reborn"), source: .genre(id: 7004, isPaid: true), layout: .compactShelf, isArcadeBadge: true),
            FeedSectionBlueprint(title: L10n.text(vi: "Đua Xe Không Giới Hạn", en: "Unlimited Racing"), subtitle: L10n.text(vi: "Đầy đủ xe & đường đua", en: "All cars & tracks included"), source: .genre(id: 7013, isPaid: true), layout: .screenshotSpotlight, isArcadeBadge: true),
            FeedSectionBlueprint(title: L10n.text(vi: "Phiêu Lưu Indie Đặc Sắc", en: "Indie Adventures"), subtitle: L10n.text(vi: "Câu chuyện giàu cảm xúc", en: "Heartfelt stories"), source: .genre(id: 7002, isPaid: true), layout: .editorialSpotlight, isArcadeBadge: true),
            FeedSectionBlueprint(title: L10n.text(vi: "Nhịp Điệu & Âm Thanh", en: "Rhythm & Sound"), subtitle: L10n.text(vi: "Trải nghiệm tuyệt hơn với tai nghe", en: "Best with headphones"), source: .genre(id: 7011), layout: .twoRowShelf, isArcadeBadge: true),
            FeedSectionBlueprint(title: L10n.text(vi: "Chơi Mượt Khi Di Chuyển", en: "Great On the Go"), subtitle: L10n.text(vi: "Không cần kết nối mạng", en: "Play offline anywhere"), source: .topic(keyword: "Offline Adventure"), layout: .compactShelf, isArcadeBadge: true)
        ]
    }

    // MARK: - Infinite Procedural Loop Extensions

    private static let infiniteAppModifiers: [(title: String, subtitle: String, keyword: String)] = [
        ("Thiết Kế Tối Giản", "Gọn gàng & tinh tế", "Minimalist"),
        ("Sáng Tạo Mọi Lúc", "Nghệ thuật, âm thanh & video", "Creative Studio"),
        ("Thói Quen Tích Cực", "Theo dõi mục tiêu mỗi ngày", "Habit Tracker"),
        ("Học Ngoại Ngữ Nhanh", "Luyện tập 10 phút mỗi ngày", "Language Learning"),
        ("Thư Giãn & Thiền Định", "Cân bằng tâm trí mỗi tối", "Meditation Sleep"),
        ("Bộ Lọc & Máy Ảnh Đẹp", "Nâng tầm từng khung hình", "Camera Filter"),
        ("Nghe Podcast Hay", "Kiến thức & giải trí trên đường", "Podcast"),
        ("Công Cụ Thiết Kế", "Bảng màu & phác thảo nhanh", "Design Sketch")
    ]

    private static let infiniteGameModifiers: [(title: String, subtitle: String, keyword: String)] = [
        ("Đồ Hoạ Pixel Cổ Điển", "Hoài niệm & cuốn hút", "Pixel Art Game"),
        ("Khoa Học Viễn Tưởng", "Khám phá thiên hà xa xôi", "Sci-Fi Game"),
        ("Vương Quốc Phép Thuật", "Rồng, hiệp sĩ & nhiệm vụ lớn", "Fantasy RPG"),
        ("Tốc Độ & Phản Xạ", "Chinh phục kỷ lục mới", "Endless Runner"),
        ("Giải Đố Vật Lý", "Sáng tạo từng màn chơi", "Physics Puzzle"),
        ("Bí Ẩn & Trinh Thám", "Giải mã manh mối ẩn giấu", "Mystery Detective")
    ]

    private static let layoutRotation: [FeedLayoutStyle] = [
        .compactShelf,
        .twoRowShelf,
        .screenshotSpotlight,
        .iconTileCarousel,
        .rankedShelf,
        .editorialSpotlight
    ]

    // MARK: - Infinite Accessors

    static func appsBlueprint(at index: Int) -> FeedSectionBlueprint {
        if index < appsCatalog.count {
            return appsCatalog[index]
        }
        let overflow = index - appsCatalog.count
        let modifier = infiniteAppModifiers[overflow % infiniteAppModifiers.count]
        let layout = layoutRotation[index % layoutRotation.count]
        return FeedSectionBlueprint(
            title: modifier.title,
            subtitle: modifier.subtitle,
            source: .topic(keyword: modifier.keyword),
            layout: layout
        )
    }

    static func gamesBlueprint(at index: Int) -> FeedSectionBlueprint {
        if index < gamesCatalog.count {
            return gamesCatalog[index]
        }
        let overflow = index - gamesCatalog.count
        let modifier = infiniteGameModifiers[overflow % infiniteGameModifiers.count]
        let layout = layoutRotation[index % layoutRotation.count]
        return FeedSectionBlueprint(
            title: modifier.title,
            subtitle: modifier.subtitle,
            source: .topic(keyword: modifier.keyword),
            layout: layout
        )
    }

    static func arcadeBlueprint(at index: Int) -> FeedSectionBlueprint {
        if index < arcadeCatalog.count {
            return arcadeCatalog[index]
        }
        let overflow = index - arcadeCatalog.count
        let modifier = infiniteGameModifiers[overflow % infiniteGameModifiers.count]
        let layout = layoutRotation[index % layoutRotation.count]
        return FeedSectionBlueprint(
            title: "\(modifier.title) trên Arcade",
            subtitle: modifier.subtitle,
            source: .topic(keyword: modifier.keyword),
            layout: layout,
            isArcadeBadge: true
        )
    }
}
