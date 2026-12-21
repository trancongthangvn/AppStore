import Foundation
import UIKit

/// Mở trang tham gia beta TestFlight. Thử trên iOS 26: API không công khai (LSApplicationWorkspace) bị chặn,
/// nên việc nhận biết/mở app đã cài chỉ dựa vào URL scheme (admin cấu hình) hoặc đi qua TestFlight.
@MainActor
enum CustomAppLauncher {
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
