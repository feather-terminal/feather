import Foundation

public enum HistoryColor: Equatable {
    case defaultColor
    case palette(UInt8)
    case trueColor(red: UInt8, green: UInt8, blue: UInt8)
}

public struct HistoryStyle: OptionSet {
    public let rawValue: UInt8

    public init(rawValue: UInt8) {
        self.rawValue = rawValue
    }

    public static let bold = HistoryStyle(rawValue: 1 << 0)
    public static let dim = HistoryStyle(rawValue: 1 << 1)
    public static let italic = HistoryStyle(rawValue: 1 << 2)
    public static let underline = HistoryStyle(rawValue: 1 << 3)
    public static let blink = HistoryStyle(rawValue: 1 << 4)
    public static let inverse = HistoryStyle(rawValue: 1 << 5)
    public static let invisible = HistoryStyle(rawValue: 1 << 6)
    public static let crossedOut = HistoryStyle(rawValue: 1 << 7)
}

public struct HistoryAttribute: Equatable {
    public static let plain = HistoryAttribute(
        foreground: .defaultColor,
        background: .defaultColor,
        style: []
    )

    public let foreground: HistoryColor
    public let background: HistoryColor
    public let style: HistoryStyle

    public init(foreground: HistoryColor, background: HistoryColor, style: HistoryStyle) {
        self.foreground = foreground
        self.background = background
        self.style = style
    }

    public var isPlain: Bool {
        self == Self.plain
    }
}

public struct HistoryCell {
    public let character: Character
    public let attribute: HistoryAttribute

    public init(character: Character, attribute: HistoryAttribute) {
        self.character = character
        self.attribute = attribute
    }

    public var isBlank: Bool {
        character == " " && attribute.background == .defaultColor && !attribute.style.contains(.inverse)
    }
}

public struct HistoryLine {
    public let cells: [HistoryCell]
    public let isWrapped: Bool

    public init(cells: [HistoryCell], isWrapped: Bool) {
        self.cells = cells
        self.isWrapped = isWrapped
    }
}
