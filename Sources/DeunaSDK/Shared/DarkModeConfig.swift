import UIKit

/// Dark mode options for DEUNA widgets.
///
/// These options only take effect when the resolved theme is dark
/// (`ThemeMode.dark`, or `ThemeMode.system` resolving to dark).
///
/// New options are added as optional properties with `nil` defaults, so the
/// initializers below never change.
public class DarkModeConfig: NSObject {
    /// Background color shown behind the WebView/loader while a widget loads in dark mode.
    /// Format: `#RRGGBB` (exactly 6 hex digits, case-insensitive).
    /// Invalid or missing values fall back to the default `#302E33`.
    public var backgroundColor: String?

    public override init() {
        super.init()
    }

    public convenience init(backgroundColor: String?) {
        self.init()
        self.backgroundColor = backgroundColor
    }

    // MARK: - Internal

    /// Parses `#RRGGBB` (surrounding whitespace allowed). Returns `nil` for anything else
    /// (missing `#`, 3 or 8 digits, empty, non-hex characters).
    static func parseHexColor(_ hex: String?) -> UIColor? {
        guard let trimmed = hex?.trimmingCharacters(in: .whitespacesAndNewlines),
              trimmed.count == 7,
              trimmed.hasPrefix("#") else {
            return nil
        }
        let digits = trimmed.dropFirst()
        guard digits.allSatisfy({ $0.isASCII && $0.isHexDigit }),
              let value = UInt32(digits, radix: 16) else {
            return nil
        }
        return UIColor(
            red: CGFloat((value >> 16) & 0xFF) / 255.0,
            green: CGFloat((value >> 8) & 0xFF) / 255.0,
            blue: CGFloat(value & 0xFF) / 255.0,
            alpha: 1.0
        )
    }

    /// Single place that resolves the dark background color: config color if valid, else the default.
    static func resolveDarkBackgroundColor(_ config: DarkModeConfig?) -> UIColor {
        return parseHexColor(config?.backgroundColor) ?? ThemeMode.darkBackgroundColor
    }
}
