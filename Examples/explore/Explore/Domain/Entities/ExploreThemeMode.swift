import DeunaSDK
import Foundation

enum ExploreThemeMode: String, Codable, CaseIterable, Identifiable {
    case light
    case dark
    case system

    var id: String { rawValue }

    var title: String {
        switch self {
        case .light: return "Light"
        case .dark: return "Dark"
        case .system: return "System"
        }
    }

    var sdkThemeMode: ThemeMode? {
        switch self {
        case .light: return .light
        case .dark: return .dark
        case .system: return .system
        }
    }

    /// True when the dark background color applies (Dark, or System which may resolve to dark).
    var supportsDarkBackgroundColor: Bool {
        self != .light
    }

    /// Never fails: a previously persisted "default" (removed option) or any unknown value maps to `.light`.
    init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        self = ExploreThemeMode(rawValue: raw) ?? .light
    }
}
