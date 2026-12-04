import Foundation
import Security
import Observation

/// Tài khoản dùng chung với trang quản trị (admin/): cùng endpoint `/api/v1/auth/*`, cùng quy tắc kiểm tra
/// (`admin/src/lib/validation.ts`) và cùng một câu lỗi khi sai email/mật khẩu.
struct AuthUser: Codable, Sendable, Equatable {
    let id: String
    let name: String
    let email: String
    let role: String

    var initials: String {
        let parts = name.split(separator: " ").filter { !$0.isEmpty }
        let letters = (parts.count >= 2 ? [parts.first!, parts.last!] : parts.prefix(1)).compactMap { $0.first }
        return String(letters).uppercased()
    }
}

enum AuthValidation {
    static let passwordMin = 1
    static func email(_ s: String) -> Bool {
        s.trimmingCharacters(in: .whitespaces).range(of: #"^[^\s@]+@[^\s@]+\.[^\s@]{2,}$"#, options: .regularExpression) != nil
    }
    static func register(name: String, email e: String, password: String, confirm: String? = nil) -> String? {
        if name.trimmingCharacters(in: .whitespaces).count < 2 { return "Vui lòng nhập họ tên (ít nhất 2 ký tự)." }
        if !email(e) { return "Email không hợp lệ." }
        if password.count < passwordMin { return "Mật khẩu cần ít nhất \(passwordMin) ký tự." }
        if let confirm, confirm != password { return "Mật khẩu nhập lại không khớp." }
        return nil
    }
    static func login(email e: String, password: String) -> String? {
        if e.trimmingCharacters(in: .whitespaces).isEmpty { return "Vui lòng nhập email hoặc tên đăng nhập." }
        if password.isEmpty { return "Vui lòng nhập mật khẩu." }
        return nil
    }
}

@Observable @MainActor
final class AuthSession {
    private(set) var user: AuthUser?
    private(set) var isBusy = false
    /// Tăng mỗi khi danh sách Custom App được cấp thay đổi; giao diện theo dõi để dựng lại danh sách.
    private(set) var entitlementVersion = 0
    /// Lý do bị đăng xuất do máy chủ (hết hạn, ngoài khung giờ, bị khóa); giao diện hiện rồi xóa.
    var notice: String? { didSet { UserDefaults.standard.set(notice, forKey: Self.noticeKey) } }
    /// Lý do đăng xuất gần nhất, giữ lại đến khi đăng nhập lại để người dùng luôn thấy trong màn Tài khoản.
    var lastNotice: String? { UserDefaults.standard.string(forKey: Self.noticeKey) }
    private static let noticeKey = "auth.notice"

    private static let tokenKey = "auth.token"
    private static let userKey = "auth.user"
    private static let baseKey = "adminAPIBaseURL"
    nonisolated static let defaultBase = "https://adminappstore.yeuthuong.online"

    var baseURL: String {
        get { Self.defaultBase } // cố định, không cho nhập tay để tránh nhầm máy chủ
        set { UserDefaults.standard.set(newValue.trimmingCharacters(in: .whitespaces), forKey: Self.baseKey) }
    }

    var isSignedIn: Bool { user != nil }

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.userKey), Keychain.read(Self.tokenKey) != nil {
            user = try? JSONDecoder().decode(AuthUser.self, from: data)
        }
    }

    struct Failure: LocalizedError { let message: String; var errorDescription: String? { message } }
    private struct AuthResponse: Decodable { let token: String; let user: AuthUser }
    private struct ErrorBody: Decodable { let error: String }

    func signIn(email: String, password: String) async throws {
        if let e = AuthValidation.login(email: email, password: password) { throw Failure(message: e) }
        try await authenticate(path: "login", body: ["email": email, "password": password])
    }

    func register(name: String, email: String, password: String, confirm: String? = nil) async throws {
        if let e = AuthValidation.register(name: name, email: email, password: password, confirm: confirm) { throw Failure(message: e) }
        try await authenticate(path: "register", body: ["name": name, "email": email, "password": password])
    }

    /// Hỏi máy chủ xem phiên còn được phép không. 401/403 thì đăng xuất; lỗi mạng thì giữ nguyên.
    func refresh() async {
        guard isSignedIn, let token = Keychain.read(Self.tokenKey),
              let url = URL(string: baseURL)?.appendingPathComponent("api/v1/auth/me") else { return }
        var req = URLRequest(url: url, timeoutInterval: 8)
        req.setValue("Bearer \(token)", forHTTPHeaderField: "authorization")
        guard let (data, resp) = try? await URLSession.shared.data(for: req), let http = resp as? HTTPURLResponse else { return }
        switch http.statusCode {
        case 200..<300: await syncEntitlements()
        case 401, 403:
            notice = (try? JSONDecoder().decode(ErrorBody.self, from: data))?.error ?? "Phiên đăng nhập đã hết hạn."
            signOut()
        default: break
        }
    }

    func signOut() {
        Keychain.delete(Self.tokenKey)
        UserDefaults.standard.removeObject(forKey: Self.userKey)
        user = nil
        if CustomAppEntitlements.shared.clear() { entitlementVersion += 1 }
    }

    /// Lấy Custom App được cấp cho tài khoản này. Lỗi mạng: giữ danh sách đang có.
    func syncEntitlements() async {
        guard isSignedIn, let token = Keychain.read(Self.tokenKey) else { return }
        guard let apps = await CustomAppEntitlements.fetch(baseURL: baseURL, token: token) else { return }
        if CustomAppEntitlements.shared.update(apps) { entitlementVersion += 1 }
    }

    private func authenticate(path: String, body: [String: String]) async throws {
        guard let url = URL(string: baseURL)?.appendingPathComponent("api/v1/auth/\(path)") else {
            throw Failure(message: "Địa chỉ máy chủ không hợp lệ.")
        }
        var req = URLRequest(url: url, timeoutInterval: 15)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "content-type")
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        isBusy = true
        defer { isBusy = false }
        let data: Data, resp: URLResponse
        do { (data, resp) = try await URLSession.shared.data(for: req) }
        catch { throw Failure(message: "Không kết nối được máy chủ. Kiểm tra địa chỉ máy chủ và mạng.") }
        guard let http = resp as? HTTPURLResponse else { throw Failure(message: "Phản hồi không hợp lệ.") }
        guard (200..<300).contains(http.statusCode) else {
            throw Failure(message: (try? JSONDecoder().decode(ErrorBody.self, from: data))?.error ?? "Có lỗi xảy ra, thử lại sau.")
        }
        let ok = try JSONDecoder().decode(AuthResponse.self, from: data)
        Keychain.write(Self.tokenKey, ok.token)
        UserDefaults.standard.set(try? JSONEncoder().encode(ok.user), forKey: Self.userKey)
        user = ok.user
        notice = nil // didSet xóa luôn lý do đã lưu, không hiện lại sau khi đăng nhập
        await syncEntitlements()
    }
}

private enum Keychain {
    static func write(_ key: String, _ value: String) {
        delete(key)
        let q: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrAccount as String: key,
                                kSecValueData as String: Data(value.utf8), kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock]
        SecItemAdd(q as CFDictionary, nil)
    }
    static func read(_ key: String) -> String? {
        let q: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrAccount as String: key,
                                kSecReturnData as String: true, kSecMatchLimit as String: kSecMatchLimitOne]
        var out: AnyObject?
        guard SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess, let d = out as? Data else { return nil }
        return String(data: d, encoding: .utf8)
    }
    static func delete(_ key: String) {
        SecItemDelete([kSecClass as String: kSecClassGenericPassword, kSecAttrAccount as String: key] as CFDictionary)
    }
}
