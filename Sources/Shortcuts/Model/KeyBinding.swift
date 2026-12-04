import AppKit

public struct KeyModifiers: OptionSet, Equatable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }

    public static let command = KeyModifiers(rawValue: 1 << 0)
    public static let shift = KeyModifiers(rawValue: 1 << 1)
    public static let option = KeyModifiers(rawValue: 1 << 2)
    public static let control = KeyModifiers(rawValue: 1 << 3)

    public init(_ flags: NSEvent.ModifierFlags) {
        var modifiers: KeyModifiers = []
        if flags.contains(.command) { modifiers.insert(.command) }
        if flags.contains(.shift) { modifiers.insert(.shift) }
        if flags.contains(.option) { modifiers.insert(.option) }
        if flags.contains(.control) { modifiers.insert(.control) }
        self = modifiers
    }
}

/// A single key plus modifiers, e.g. ⌘T. `key` is the lowercased character a key produces with no
/// modifiers applied (what `NSEvent.charactersIgnoringModifiers` reports), so it round-trips with
/// `NSMenuItem.keyEquivalent`.
public struct KeyBinding: Equatable {
    public var key: String
    public var modifiers: KeyModifiers

    public init(key: String, modifiers: KeyModifiers) {
        self.key = key
        self.modifiers = modifiers
    }
}

extension KeyBinding {
    var encoded: String {
        "\(modifiers.rawValue):\(key)"
    }

    init?(encoded raw: String) {
        let parts = raw.split(separator: ":", maxSplits: 1)
        guard parts.count == 2, let modifiersRawValue = Int(parts[0]), !parts[1].isEmpty else { return nil }
        self.key = String(parts[1])
        self.modifiers = KeyModifiers(rawValue: modifiersRawValue)
    }
}
