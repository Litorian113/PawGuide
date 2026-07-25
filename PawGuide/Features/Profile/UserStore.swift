import Foundation
import Observation

/// App interface language (mirrors the Recall/Mira app's AppLanguage).
enum AppLanguage: String, CaseIterable, Identifiable {
    case en, zh

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .en: "English"
        case .zh: "中文"
        }
    }
}

/// Local-only account data, ported from the Recall/Mira app's UserStore —
/// stored on-device for the hackathon, no backend.
@MainActor
@Observable
final class UserStore {

    static let shared = UserStore()

    var firstName: String
    var lastName: String
    var email: String
    var language: AppLanguage

    /// Full display name; falls back to the email handle if unset.
    var fullName: String {
        let joined = [firstName, lastName]
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
        if !joined.isEmpty { return joined }
        return String(email.split(separator: "@").first ?? "Traveler").capitalized
    }

    var initials: String {
        let letters = [firstName, lastName]
            .compactMap { $0.trimmingCharacters(in: .whitespaces).first }
            .map(String.init)
            .joined()
        return letters.isEmpty ? "🐾" : letters.uppercased()
    }

    private enum Keys {
        static let firstName = "pawguide.user.firstName"
        static let lastName = "pawguide.user.lastName"
        static let email = "pawguide.user.email"
        static let language = "pawguide.user.language"
    }

    init() {
        let defaults = UserDefaults.standard
        firstName = defaults.string(forKey: Keys.firstName) ?? ""
        lastName = defaults.string(forKey: Keys.lastName) ?? ""
        email = defaults.string(forKey: Keys.email) ?? ""
        language = AppLanguage(rawValue: defaults.string(forKey: Keys.language) ?? "en") ?? .en
    }

    func persist() {
        let defaults = UserDefaults.standard
        defaults.set(firstName, forKey: Keys.firstName)
        defaults.set(lastName, forKey: Keys.lastName)
        defaults.set(email, forKey: Keys.email)
        defaults.set(language.rawValue, forKey: Keys.language)
    }
}
