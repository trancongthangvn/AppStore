import Foundation

/// Custom App do admin cấp cho người dùng hiện tại (`GET /api/v1/custom-apps`), kèm thông tin chi tiết admin đã chỉnh.
/// Chưa đăng nhập hoặc không được cấp app nào = danh sách rỗng = người dùng chỉ thấy app thật.
struct RemoteCustomApp: Codable, Sendable, Equatable {
    let id: String
    let trackId: Int
    let name: String
    let subtitle: String
    let developer: String
    let category: String
    let version: String
    let testflightJoin: String
    let iconURL: String
    let screenshotURLs: [String]
    let description: String
    let whatsNew: String
    let ageRating: String
    let sizeText: String
    let languageText: String
    let rating: Double
    let ratingCountText: String
}

/// Kho quyền Custom App (an toàn đa luồng). `CustomAppsCatalog.placements` chỉ trả các placement nằm trong kho này.
final class CustomAppEntitlements: @unchecked Sendable {
    static let shared = CustomAppEntitlements()

    private let lock = NSLock()
    private var remote: [RemoteCustomApp]
    private var cachedPlacements: [CustomAppPlacement]

    private static var cacheURL: URL? {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?.appendingPathComponent("custom-app-entitlements.json")
    }

    private init() {
        let saved = Self.cacheURL.flatMap { try? Data(contentsOf: $0) }.flatMap { try? JSONDecoder().decode([RemoteCustomApp].self, from: $0) } ?? []
        remote = saved
        cachedPlacements = Self.build(saved)
    }

    var placements: [CustomAppPlacement] {
        lock.lock(); defer { lock.unlock() }
        return cachedPlacements
    }

    /// `true` khi nội dung thật sự đổi (để dựng lại danh sách).
    @discardableResult
    func update(_ new: [RemoteCustomApp]) -> Bool {
        lock.lock()
        let changed = new != remote
        if changed { remote = new; cachedPlacements = Self.build(new) }
        lock.unlock()
        if changed, let url = Self.cacheURL, let data = try? JSONEncoder().encode(new) { try? data.write(to: url, options: .atomic) }
        return changed
    }

    /// Đăng xuất: quay về app thật.
    @discardableResult
    func clear() -> Bool { update([]) }

    private static func build(_ remote: [RemoteCustomApp]) -> [CustomAppPlacement] {
        let byId = Dictionary(remote.map { ($0.id.lowercased(), $0) }, uniquingKeysWith: { first, _ in first })
        return CustomAppsCatalog.allPlacements.compactMap { base in
            guard let r = byId[base.app.id.uuidString.lowercased()] else { return nil }
            return CustomAppPlacement(
                app: base.app.applying(r),
                replaceTargetTrackId: base.replaceTargetTrackId,
                pinToTodayHero: base.pinToTodayHero,
                pinToTopFreeAppsIndex: base.pinToTopFreeAppsIndex,
                pinToTopFreeGamesIndex: base.pinToTopFreeGamesIndex
            )
        }
    }

    /// Lấy danh sách được cấp. `nil` khi lỗi mạng (giữ nguyên); 401/403 do `AuthSession` xử lý.
    static func fetch(baseURL: String, token: String) async -> [RemoteCustomApp]? {
        guard let url = URL(string: baseURL)?.appendingPathComponent("api/v1/custom-apps") else { return nil }
        var req = URLRequest(url: url, timeoutInterval: 8)
        req.cachePolicy = .reloadIgnoringLocalCacheData
        req.setValue("Bearer \(token)", forHTTPHeaderField: "authorization")
        struct Body: Decodable { let apps: [RemoteCustomApp] }
        guard let (data, resp) = try? await URLSession.shared.data(for: req),
              (resp as? HTTPURLResponse)?.statusCode == 200,
              let body = try? JSONDecoder().decode(Body.self, from: data) else { return nil }
        return body.apps
    }
}

extension AppItem {
    /// Bản sao với thông tin chi tiết do admin chỉnh. Ảnh nội bộ (Asset Catalog) chỉ bị bỏ khi admin đổi URL tương ứng.
    func applying(_ r: RemoteCustomApp) -> AppItem {
        let newIcon = URL(string: r.iconURL)
        let newShots = r.screenshotURLs.compactMap(URL.init(string:))
        let iconChanged = newIcon != nil && newIcon != iconURL
        let shotsChanged = !newShots.isEmpty && newShots != screenshotURLs

        var mode = launchMode
        var store = storeURL
        let join = r.testflightJoin.trimmingCharacters(in: .whitespacesAndNewlines)
        if !join.isEmpty {
            var scheme = ""
            if case .externalTestFlight(_, let s) = launchMode { scheme = s }
            if case .embedded = launchMode {} else {
                mode = .testFlight(join: join, scheme: scheme)
                store = URL(string: "https://testflight.apple.com/join/\(join)") ?? storeURL
            }
        }

        return AppItem(
            id: id, trackId: trackId, name: r.name, subtitle: r.subtitle, developer: r.developer,
            sectionType: sectionType, category: r.category, iconSymbol: iconSymbol, iconStyle: iconStyle,
            iconURL: iconChanged ? newIcon : iconURL,
            screenshotURLs: shotsChanged ? newShots : screenshotURLs,
            storeURL: store, priceValue: priceValue, defaultAction: defaultAction,
            hasInAppPurchases: hasInAppPurchases, isArcade: isArcade,
            rating: r.rating, ratingCountText: r.ratingCountText, ageRating: r.ageRating, chartRank: chartRank,
            sizeText: r.sizeText, languageText: r.languageText, version: r.version, whatsNew: r.whatsNew,
            description: r.description, screenshots: screenshots, isCustomApp: isCustomApp,
            localIconName: iconChanged ? nil : localIconName,
            localScreenshotNames: shotsChanged ? [] : localScreenshotNames,
            launchMode: mode
        )
    }
}
