import Foundation

/// User-chosen override for the font used in Settings and the sidebar's tab names — distinct from
/// the terminal's own font, which isn't configurable. `nil` means "use the built-in default".
/// Stored as a PostScript font name + point size, since that's all `NSFont` needs to reconstruct a
/// specific font, without this module depending on AppKit.
public enum UIFontPreference {
    private static let nameKey = "FeatherUIFontName"
    private static let sizeKey = "FeatherUIFontSize"

    public static var override: (name: String, size: Double)? {
        get {
            guard let name = UserDefaults.standard.string(forKey: nameKey), !name.isEmpty else { return nil }
            let size = UserDefaults.standard.double(forKey: sizeKey)
            return (name, size > 0 ? size : 13)
        }
        set {
            if let newValue {
                UserDefaults.standard.set(newValue.name, forKey: nameKey)
                UserDefaults.standard.set(newValue.size, forKey: sizeKey)
            } else {
                UserDefaults.standard.removeObject(forKey: nameKey)
                UserDefaults.standard.removeObject(forKey: sizeKey)
            }
        }
    }
}
