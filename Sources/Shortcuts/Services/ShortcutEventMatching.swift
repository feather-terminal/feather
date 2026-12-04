import AppKit

public extension KeyModifiers {
    init(_ flags: NSEvent.ModifierFlags) {
        var modifiers: KeyModifiers = []
        if flags.contains(.command) { modifiers.insert(.command) }
        if flags.contains(.shift) { modifiers.insert(.shift) }
        if flags.contains(.option) { modifiers.insert(.option) }
        if flags.contains(.control) { modifiers.insert(.control) }
        self = modifiers
    }
}

public extension ShortcutBindings {
    /// The action currently bound to `event`, by comparing `event`'s own modifier flags and base
    /// character directly against each binding, rather than going through AppKit's own
    /// `NSMenuItem` key-equivalent matching (which `ShortcutMenu` still sets, for display, but
    /// which does not reliably fire for a binding on a non-US keyboard layout).
    static func action(matching event: NSEvent) -> ShortcutAction? {
        let modifiers = KeyModifiers(event.modifierFlags)
        guard !modifiers.isEmpty,
              let key = event.charactersIgnoringModifiers?.lowercased(),
              !key.isEmpty
        else { return nil }
        let candidate = KeyBinding(key: key, modifiers: modifiers)
        return ShortcutAction.allCases.first { binding(for: $0) == candidate }
    }
}
