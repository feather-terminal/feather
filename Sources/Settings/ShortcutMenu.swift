import AppKit
import Shortcuts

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

    /// Invokes `action`'s menu item directly through the responder chain, the same way AppKit
    /// would if the item's key equivalent had matched. Used so a shortcut can fire from
    /// `ShortcutBindings.action(matching:)` without depending on AppKit's own key-equivalent
    /// matching.
    @discardableResult
    public static func trigger(_ action: ShortcutAction) -> Bool {
        guard let item = NSApp.mainMenu?.deepItem(withIdentifier: identifier(for: action)),
              let selector = item.action
        else { return false }
        return NSApp.sendAction(selector, to: item.target, from: item)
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
