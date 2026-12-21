import SwiftUI

/// Route for the "Khám Phá >" page (segmented Games / Apps category grid), like the original Search tab.
struct ExploreAllRoute: Hashable, Sendable {}

/// Full category grid with a "Trò chơi | Ứng dụng" segmented control.
struct ExploreAllView: View {
    @Environment(StoreManager.self) private var storeManager: StoreManager?
    @State private var showsGames = true

    private struct Tile: Identifiable {
        let id: String
        let title: String
        let symbol: String
        let colors: [Color]
        var genreId: Int?
        var apps: [AppItem] = []
        var artwork: ExploreCategoryArtwork?
    }


    enum Hue { case orange, purple, green, cyan, yellow, salmon, blue, mint
        var colors: [Color] {
            switch self {
            case .orange: return [Color(red: 1.0, green: 0.72, blue: 0.43), Color(red: 0.98, green: 0.55, blue: 0.22)]
            case .purple: return [Color(red: 0.73, green: 0.60, blue: 1.0), Color(red: 0.57, green: 0.42, blue: 0.98)]
            case .green: return [Color(red: 0.52, green: 0.88, blue: 0.53), Color(red: 0.28, green: 0.78, blue: 0.34)]
            case .cyan: return [Color(red: 0.48, green: 0.86, blue: 0.99), Color(red: 0.26, green: 0.74, blue: 0.95)]
            case .yellow: return [Color(red: 0.99, green: 0.84, blue: 0.45), Color(red: 0.93, green: 0.69, blue: 0.24)]
            case .salmon: return [Color(red: 1.0, green: 0.58, blue: 0.50), Color(red: 0.99, green: 0.44, blue: 0.38)]
            case .blue: return [Color(red: 0.62, green: 0.78, blue: 0.99), Color(red: 0.43, green: 0.65, blue: 0.97)]
            case .mint: return [Color(red: 0.62, green: 0.93, blue: 0.78), Color(red: 0.35, green: 0.80, blue: 0.60)]
            }
        }
    }

    /// Titles, order and colours exactly as in the original Explore page (alphabetical, Vietnamese collation).
    static let gameList: [(String, Int, ExploreCategoryArtwork, Hue)] = [
        ("Board Game", 7004, .board, .purple), ("Chiến Thuật", 7017, .strategy, .green), ("Gia Đình", 7009, .family, .green),
        ("Giải Đố", 7012, .puzzleGames, .cyan), ("Hành Động", 7001, .actionGames, .orange), ("Mô Phỏng", 7015, .simulation, .mint),
        ("Nhạc", 7011, .musicGame, .purple), ("Nhập Vai", 7014, .rpgGames, .yellow), ("Phiêu Lưu", 7002, .adventure, .green),
        ("Phổ Thông", 7003, .casualGames, .cyan), ("Thẻ Bài", 7005, .card, .yellow), ("Sòng Bạc", 7006, .casino, .salmon),
        ("Đua Xe", 7013, .racing, .cyan), ("Thể Thao", 7016, .sportsGame, .orange), ("Đố Vui", 7018, .triviaGames, .green), ("Tìm Chữ", 7019, .wordGames, .cyan)
    ]

    static let appList: [(String, Int, ExploreCategoryArtwork, Hue)] = [
        ("Công Cụ Nhà Phát Triển", 6026, .developerTools, .cyan), ("Du Lịch", 6003, .travel, .cyan), ("Dẫn Đường", 6010, .navigation, .blue),
        ("Giáo Dục", 6017, .education, .orange), ("Giải Trí", 6016, .entertainment, .salmon), ("Hiệu Suất", 6007, .productivity, .blue),
        ("Kinh Doanh", 6000, .business, .blue), ("Lối Sống", 6012, .lifestyle, .salmon), ("Mua Sắm", 6024, .shopping, .green),
        ("Mạng Xã Hội", 6005, .socialNetworking, .purple), ("Nhạc", 6011, .musicApp, .cyan), ("Sách", 6018, .books, .yellow),
        ("Sức Khỏe & Thể Dục", 6013, .health, .green), ("Tham Khảo", 6006, .reference, .orange), ("Thể Thao", 6004, .sportsApp, .yellow),
        ("Thời Tiết", 6001, .weather, .cyan), ("Tin Tức", 6009, .news, .orange), ("Tiện Ích", 6002, .utilities, .orange),
        ("Tài Chính", 6015, .finance, .green), ("Tạp Chí & Báo", 6021, .magazines, .blue), ("Đồ Họa & Thiết Kế", 6027, .design, .yellow),
        ("Ảnh & Video", 6008, .photoVideo, .yellow), ("Ẩm Thực", 6023, .foodDrink, .mint)
    ]

    private var tiles: [Tile] {
        (showsGames ? Self.gameList : Self.appList).map { title, id, art, hue in
            Tile(id: "g\(id)", title: title, symbol: "", colors: hue.colors, genreId: id, artwork: art)
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Picker("", selection: $showsGames) {
                    Text(L10n.text(vi: "Trò chơi", en: "Games")).tag(true)
                    Text(L10n.text(vi: "Ứng Dụng", en: "Apps")).tag(false)
                }
                .pickerStyle(.segmented)

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                    ForEach(topTiles) { tile in
                        NavigationLink(value: SeeAllAppsRoute(title: tile.title, apps: tile.apps, showRank: true)) { card(tile) }
                            .buttonStyle(.plain)
                    }
                    ForEach(tiles) { tile in
                        NavigationLink(value: CategoryChartRoute(title: tile.title, genreId: tile.genreId ?? 0)) { card(tile) }
                            .buttonStyle(.plain)
                    }
                }
            }
            .appStoreHorizontalPadding()
            .padding(.top, 8)
            .padding(.bottom, AppStoreSpacing.xl)
        }
        .appStoreSoftScrollEdge()
        .background(AppStoreColors.background)
        .navigationTitle(L10n.text(vi: "Khám Phá", en: "Explore"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private var topTiles: [Tile] {
        if showsGames {
            return [
                Tile(id: "tfg", title: L10n.text(vi: "Top Trò Chơi Được Tải Về", en: "Top Free Games"), symbol: "star.fill", colors: Hue.orange.colors, apps: storeManager?.topFreeGames ?? MockData.topGames, artwork: .topFreeGames),
                Tile(id: "tpg", title: L10n.text(vi: "Trò Chơi Bán Chạy Nhất", en: "Top Paid Games"), symbol: "star.circle.fill", colors: Hue.purple.colors, apps: storeManager?.topPaidGames ?? MockData.topPaidGames, artwork: .topPaidGames)
            ]
        }
        return [
            Tile(id: "tfa", title: L10n.text(vi: "Top Ứng Dụng Được Tải Về", en: "Top Free Apps"), symbol: "star.fill", colors: Hue.blue.colors, apps: storeManager?.topFreeApps ?? MockData.topFreeApps, artwork: .topFreeApps),
            Tile(id: "tpa", title: L10n.text(vi: "Ứng Dụng Bán Chạy Nhất", en: "Top Paid Apps"), symbol: "star.circle.fill", colors: Hue.green.colors, apps: storeManager?.topPaidApps ?? MockData.topPaidApps, artwork: .topPaidApps)
        ]
    }

    private func card(_ tile: Tile) -> some View {
        ExploreTileCard(title: tile.title, colors: tile.colors, artwork: tile.artwork, symbol: tile.symbol)
    }
}

/// One glossy category tile (shared by the Explore page and the Arcade "Danh mục" shelf).
struct ExploreTileCard: View {
    let title: String
    let colors: [Color]
    var artwork: ExploreCategoryArtwork?
    var symbol: String = ""

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
            LinearGradient(colors: [.white.opacity(0.16), .clear, .black.opacity(0.14)], startPoint: .top, endPoint: .bottom)
            if let artwork {
                ExploreCategoryArtworkView(artwork: artwork)
                    .scaleEffect(0.98, anchor: .topTrailing)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(.top, 8)
                    .padding(.trailing, 8)
            } else if !symbol.isEmpty {
                Image(systemName: symbol)
                    .font(.system(size: 44, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.85))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(.top, 14)
                    .padding(.trailing, 14)
            }
            Text(title)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
                .padding(.trailing, 24)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 112)
        .hairlineSquircle(14)
    }
}

private extension String {
    /// "Trò chơi" stays as written; only the first letter of each word is capitalised (Vietnamese Title Case).
    var capitalizedFirstOfEachWord: String {
        split(separator: " ").map { $0.prefix(1).uppercased() + $0.dropFirst() }.joined(separator: " ")
    }
}
