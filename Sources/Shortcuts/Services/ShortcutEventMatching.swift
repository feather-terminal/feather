import AppKit

public extension ShortcutBindings {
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
