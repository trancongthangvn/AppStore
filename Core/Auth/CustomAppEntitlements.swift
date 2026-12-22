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
    /// URL scheme (không kèm "://") để mở thẳng app đã cài; admin cấu hình. Thiếu/rỗng = chỉ mở TestFlight.
    let urlScheme: String?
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
        let catalog = Dictionary(CustomAppsCatalog.allPlacements.map { ($0.app.id.uuidString.lowercased(), $0) }, uniquingKeysWith: { first, _ in first })
        var seen = Set<String>()
        var result: [CustomAppPlacement] = []
        var extra = 0
        for r in remote {
            let key = r.id.lowercased()
            guard seen.insert(key).inserted else { continue }
            if let base = catalog[key] {
                // App có sẵn trong bản dựng: giữ vị trí cố định, chỉ áp thông tin admin chỉnh.
                result.append(CustomAppPlacement(
                    app: base.app.applying(r),
                    replaceTargetTrackId: base.replaceTargetTrackId,
                    pinToTodayHero: base.pinToTodayHero,
                    pinToTopFreeAppsIndex: base.pinToTopFreeAppsIndex,
                    pinToTopFreeGamesIndex: base.pinToTopFreeGamesIndex
                ))
            } else {
                // App admin thêm mới (không có trong bản dựng): dựng thẳng từ dữ liệu server.
                // Track ID thật > 0 thì thay đúng app thật đó ở mọi nơi; 0 thì chỉ ghim vào Top Miễn Phí.
                result.append(CustomAppPlacement(
                    app: makeApp(from: r),
                    replaceTargetTrackId: r.trackId > 0 ? r.trackId : nil,
                    pinToTopFreeAppsIndex: CustomAppsCatalog.allPlacements.count + extra
                ))
                extra += 1
            }
        }
        return result
    }

    private static func makeApp(from r: RemoteCustomApp) -> AppItem {
        let join = CustomLaunchMode.normalizedJoinCode(r.testflightJoin)
        return AppItem(
            id: UUID(uuidString: r.id) ?? UUID(),
            trackId: r.trackId > 0 ? r.trackId : nil,
            name: r.name, subtitle: r.subtitle, developer: r.developer,
            sectionType: .app, category: r.category,
            iconSymbol: "app.fill", iconStyle: .ocean,
            iconURL: URL(string: r.iconURL),
            screenshotURLs: r.screenshotURLs.compactMap(URL.init(string:)),
            storeURL: join.isEmpty ? nil : URL(string: "https://testflight.apple.com/join/\(join)"),
            rating: r.rating, ratingCountText: r.ratingCountText, ageRating: r.ageRating,
            sizeText: r.sizeText, languageText: r.languageText, version: r.version,
            whatsNew: r.whatsNew, description: r.description, screenshots: [],
            isCustomApp: true,
            launchMode: join.isEmpty ? nil : .testFlight(join: join, scheme: CustomLaunchMode.scheme(admin: r.urlScheme, join: join))
        )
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
        let join = CustomLaunchMode.normalizedJoinCode(r.testflightJoin)
        if !join.isEmpty {
            var scheme = ""
            if case .externalTestFlight(_, let s) = launchMode { scheme = s }
            let resolved = CustomLaunchMode.scheme(admin: r.urlScheme, join: join)
            if !resolved.isEmpty { scheme = resolved }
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

extension CustomLaunchMode {
    /// Nhận link TestFlight đầy đủ (`https://testflight.apple.com/join/<mã>?...`) hoặc chỉ mã, trả về mã.
    /// Khớp `normalizeTestflightJoin` ở admin (admin/src/lib/testflight.ts): dán nhầm cả link vẫn ra đúng mã.
    static func normalizedJoinCode(_ raw: String) -> String {
        var s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if let range = s.range(of: "testflight.apple.com/join/", options: .caseInsensitive) {
            s = String(s[range.upperBound...])
        }
        if let end = s.firstIndex(where: { "/?#".contains($0) || $0.isWhitespace }) { s = String(s[..<end]) }
        return s
    }
}

extension CustomLaunchMode {
    /// "mbbank", "mbbank://" hoặc "mbbank://open" đều ra "mbbank". Sai định dạng = rỗng.
    static func normalizedScheme(_ raw: String?) -> String {
        var s = (raw ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if let colon = s.firstIndex(of: ":") { s = String(s[..<colon]) }
        guard let first = s.first, first.isLetter,
              s.allSatisfy({ $0.isLetter || $0.isNumber || "+-.".contains($0) }) else { return "" }
        return s
    }
}

extension CustomLaunchMode {
    /// Mã TestFlight -> bundle ID (lấy từ App Store Connect), dùng làm URL scheme của app đó.
    private static let knownSchemes: [String: String] = [
        "tTXQwUPc": "banklive.people.com",
        "zeBEbVSs": "bidv.cm.people.com",
        "YmcVsn9r": "bidv.people.com",
        "MYbtAWbx": "bn.people.com",
        "aWavVVHx": "com.people.tp",
        "ESj42xNS": "gp.people.com",
        "Yzbvm5dS": "hdbank.people.com",
        "GzdKSq3x": "msb.people.com",
        "dQb67hx2": "msbnoel.people.com",
        "A7kBFpzx": "namabank.people.com",
        "tVY465wK": "seamobile.people.com",
        "MK1Jf3ej": "shb.people.vn",
        "wgMeCSzf": "soncoshi.acb",
        "M8Dh88dy": "soncoshi.agri.bank",
        "E2bw4Y4d": "soncoshi.bidv.bank",
        "yT3wbXxN": "soncoshi.mb-30-4",
        "YbmK2rzR": "soncoshi.mb-bank",
        "KFYZyQAa": "soncoshi.mb-confident-connect",
        "tNNwf1zA": "soncoshi.mb-priority",
        "p2eG3Juv": "soncoshi.mb-tet",
        "PavJmQUd": "soncoshi.sacom-bank",
        "Tt5QWB5T": "soncoshi.tcb.com",
        "V6g35NU7": "soncoshi.techcombank",
        "Mt9UzbJk": "soncoshi.vcb.priority",
        "r6MjN9sk": "soncoshi.vcb.standard",
        "DbArncNP": "soncoshi.vietin",
        "zDCRVh8C": "soncoshi.vpb.bank",
        "dPurn5ee": "tpcm.soncoshi.com",
        "9bvWqce1": "vietinbank.people.com",
        "ubXW9A7b": "vn.banklive.momo",
        "19aMpyen": "vp.people.com",
    ]

    /// Scheme admin nhập được ưu tiên; không có thì dùng scheme đã biết.
    static func scheme(admin: String?, join: String) -> String {
        let fromAdmin = normalizedScheme(admin)
        return fromAdmin.isEmpty ? (knownSchemes[join] ?? "") : fromAdmin
    }
}
