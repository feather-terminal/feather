import Foundation

public enum ShortcutBindings {
    private static let unboundMarker = "unbound"

    private static func storageKey(for action: ShortcutAction) -> String {
        "FeatherShortcut.\(action.rawValue)"
    }

    public static func binding(for action: ShortcutAction) -> KeyBinding? {
        guard let raw = UserDefaults.standard.string(forKey: storageKey(for: action)) else {
            return action.defaultBinding
        }
        guard raw != unboundMarker else { return nil }
        return KeyBinding(encoded: raw) ?? action.defaultBinding
    }

    public static func setBinding(_ binding: KeyBinding?, for action: ShortcutAction) {
        UserDefaults.standard.set(binding?.encoded ?? unboundMarker, forKey: storageKey(for: action))
    }

    public static func resetToDefault(_ action: ShortcutAction) {
        UserDefaults.standard.removeObject(forKey: storageKey(for: action))
    }

    public static func action(boundTo binding: KeyBinding, excluding: ShortcutAction) -> ShortcutAction? {
        ShortcutAction.allCases.first { $0 != excluding && Self.binding(for: $0) == binding }
    }
}
