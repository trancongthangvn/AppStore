import Foundation
import UIKit

/// Phát hiện và mở Custom App đã cài qua TestFlight mà KHÔNG cần khai báo URL scheme.
/// Dùng bundle ID (tra từ iTunes theo trackId, có cache) kết hợp `LSApplicationWorkspace`.
/// Tên lớp/selector ghép từ chuỗi lúc chạy; mọi bước đều có phương án dự phòng (scheme -> TestFlight).
@MainActor
enum CustomAppLauncher {
    // MARK: Bundle ID

    private static func cacheKey(_ trackId: Int) -> String { "customApp.bundleID.\(trackId)" }

    static func cachedBundleID(trackId: Int?) -> String? {
        guard let trackId else { return nil }
        return UserDefaults.standard.string(forKey: cacheKey(trackId))
    }

    /// Tra bundle ID từ Apple (`lookup?id=`), lưu cache. Trả nil nếu không tra được.
    static func resolveBundleID(trackId: Int?) async -> String? {
        guard let trackId, trackId > 0 else { return nil }
        if let cached = cachedBundleID(trackId: trackId) { return cached }
        for country in ["vn", "us"] {
            guard let url = URL(string: "https://itunes.apple.com/lookup?id=\(trackId)&country=\(country)"),
                  let (data, _) = try? await URLSession.shared.data(from: url),
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let first = (json["results"] as? [[String: Any]])?.first,
                  let bundleID = first["bundleId"] as? String, !bundleID.isEmpty else { continue }
            UserDefaults.standard.set(bundleID, forKey: cacheKey(trackId))
            return bundleID
        }
        return nil
    }

    // MARK: Workspace (runtime)

    private static var workspace: NSObject? {
        guard let cls = NSClassFromString("LSApplication" + "Workspace") as? NSObject.Type else { return nil }
        let sel = NSSelectorFromString("default" + "Workspace")
        guard cls.responds(to: sel) else { return nil }
        return cls.perform(sel)?.takeUnretainedValue() as? NSObject
    }

    private static func boolCall(_ selector: String, _ bundleID: String) -> Bool? {
        guard let ws = workspace else { return nil }
        let sel = NSSelectorFromString(selector)
        guard ws.responds(to: sel), let result = ws.perform(sel, with: bundleID) else { return nil }
        return (Int(bitPattern: result.toOpaque()) & 0xFF) != 0
    }

    /// nil = không hỏi được workspace (khi đó dùng cờ "đã bấm Tải" làm dự phòng).
    static func installedState(bundleID: String) -> Bool? {
        boolCall("application" + "IsInstalled:", bundleID)
    }

    @discardableResult
    static func open(bundleID: String) -> Bool {
        boolCall("openApplication" + "WithBundleID:", bundleID) ?? false
    }

    // MARK: TestFlight

    /// Mở thẳng trang tham gia beta bằng `itms-beta://` (giữ mã `/join/XXXX`); lỗi thì quay về link https.
    static func openTestFlight(_ url: URL) {
        guard url.host?.lowercased() == "testflight.apple.com",
              var comps = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            UIApplication.shared.open(url)
            return
        }
        comps.scheme = "itms-beta"
        guard let betaURL = comps.url else {
            UIApplication.shared.open(url)
            return
        }
        UIApplication.shared.open(betaURL, options: [:]) { success in
            if !success { UIApplication.shared.open(url) }
        }
    }
}
