import AppKit
import FeatherCore

/// Bridges `ShortcutBindings` (plain Foundation) to the live `NSMenuItem`s that carry the key
/// equivalents, so a change in Settings → Keyboard Shortcuts is reflected immediately.
public enum ShortcutMenu {
    public static func identifier(for action: ShortcutAction) -> NSUserInterfaceItemIdentifier {
        NSUserInterfaceItemIdentifier("shortcut.\(action.rawValue)")
    }

    public static func apply(_ binding: KeyBinding?, to item: NSMenuItem) {
        item.keyEquivalent = binding?.key ?? ""
        item.keyEquivalentModifierMask = binding?.modifiers.nsEventModifierFlags ?? []
    }

    /// Re-reads `action`'s current binding and applies it to its menu item, wherever in the menu
    /// bar it lives.
    public static func refresh(_ action: ShortcutAction) {
        guard let item = NSApp.mainMenu?.deepItem(withIdentifier: identifier(for: action)) else { return }
        apply(ShortcutBindings.binding(for: action), to: item)
    }
}

extension KeyModifiers {
    var nsEventModifierFlags: NSEvent.ModifierFlags {
        var flags: NSEvent.ModifierFlags = []
        if contains(.command) { flags.insert(.command) }
        if contains(.shift) { flags.insert(.shift) }
        if contains(.option) { flags.insert(.option) }
        if contains(.control) { flags.insert(.control) }
        return flags
    }

    init(_ flags: NSEvent.ModifierFlags) {
        var modifiers: KeyModifiers = []
        if flags.contains(.command) { modifiers.insert(.command) }
        if flags.contains(.shift) { modifiers.insert(.shift) }
        if flags.contains(.option) { modifiers.insert(.option) }
        if flags.contains(.control) { modifiers.insert(.control) }
        self = modifiers
    }
}

private extension NSMenu {
    func deepItem(withIdentifier identifier: NSUserInterfaceItemIdentifier) -> NSMenuItem? {
        for item in items {
            if item.identifier == identifier { return item }
            if let submenu = item.submenu, let found = submenu.deepItem(withIdentifier: identifier) {
                return found
            }
        }
        return nil
    }
}
