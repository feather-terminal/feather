import AppKit
import Shortcuts

public enum ShortcutMenu {
    public static func identifier(for action: ShortcutAction) -> NSUserInterfaceItemIdentifier {
        NSUserInterfaceItemIdentifier("shortcut.\(action.rawValue)")
    }

    public static func action(forMenuItem item: NSMenuItem) -> ShortcutAction? {
        ShortcutAction.allCases.first { identifier(for: $0) == item.identifier }
    }

    public static func apply(_ binding: KeyBinding?, to item: NSMenuItem) {
        item.keyEquivalent = binding?.key ?? ""
        item.keyEquivalentModifierMask = binding?.modifiers.nsEventModifierFlags ?? []
    }

    public static func refresh(_ action: ShortcutAction) {
        guard let item = NSApp.mainMenu?.deepItem(withIdentifier: identifier(for: action)) else { return }
        apply(ShortcutBindings.binding(for: action), to: item)
    }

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
