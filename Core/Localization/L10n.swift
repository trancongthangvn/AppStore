import Foundation

/// Native iOS system-language localization helper following the user's iPhone/iPad
/// preferred language (`Locale.preferredLanguages`) so the entire App Store clone
/// stays 100% consistent in Vietnamese (`vi`) or English (`en`) without mixed copy.
enum L10n: Sendable {
    /// `true` when the user's active iOS system (or per-app) language is Vietnamese.
    static var isVietnamese: Bool {
        guard let preferred = Locale.preferredLanguages.first?.lowercased() else {
            return Locale.current.language.languageCode?.identifier == "vi"
        }
        return preferred.hasPrefix("vi")
    }

    /// Active system locale matching the user's iOS language preference.
    static var activeLocale: Locale {
        Locale(identifier: isVietnamese ? "vi_VN" : "en_US")
    }

    /// Apple iTunes API `lang` parameter matching the active system language.
    static var appleAPILanguageCode: String {
        isVietnamese ? "vi_vn" : "en_us"
    }

    /// Returns the native localized string matching the active iOS system language.
    static func text(vi: String, en: String) -> String {
        isVietnamese ? vi : en
    }
}
