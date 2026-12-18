import UIKit

/// Theme mode for DEUNA widgets.
/// - `.light`: Forces light mode.
/// - `.dark`: Forces dark mode.
/// - `.system`: Resolves dynamically from the device's `UITraitCollection.current.userInterfaceStyle`.
public enum ThemeMode: String {
    case light
    case dark
    case system

    static let darkBackgroundColor = UIColor(
        red: 48.0 / 255.0,
        green: 46.0 / 255.0,
        blue: 51.0 / 255.0,
        alpha: 1.0
    )

    public var resolvedValue: String {
        switch self {
        case .light:
            return "light"
        case .dark:
            return "dark"
        case .system:
            if #available(iOS 13.0, *) {
                return UITraitCollection.current.userInterfaceStyle == .dark ? "dark" : "light"
            }
            return "light"
        }
    }
}
