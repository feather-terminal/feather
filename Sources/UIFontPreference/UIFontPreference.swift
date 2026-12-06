import Foundation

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
