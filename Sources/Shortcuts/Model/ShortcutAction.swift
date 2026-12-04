import Foundation

/// The commands whose keyboard shortcut can be changed from Settings → Keyboard Shortcuts. Every
/// other shortcut in the app (Copy, Quit, …) stays fixed.
public enum ShortcutAction: String, CaseIterable, Equatable {
    case newTab
    case closeTab
    case renameTab
    case openSnapshot
    case saveSnapshot
    case openSettings

    public var title: String {
        switch self {
        case .newTab: return "New Tab"
        case .closeTab: return "Close Tab"
        case .renameTab: return "Rename Tab…"
        case .openSnapshot: return "Open Snapshot…"
        case .saveSnapshot: return "Snapshot Window…"
        case .openSettings: return "Settings…"
        }
    }

    public var defaultBinding: KeyBinding {
        switch self {
        case .newTab: return KeyBinding(key: "t", modifiers: .command)
        case .closeTab: return KeyBinding(key: "w", modifiers: .command)
        case .renameTab: return KeyBinding(key: "$", modifiers: [.command, .shift])
        case .openSnapshot: return KeyBinding(key: "o", modifiers: .command)
        case .saveSnapshot: return KeyBinding(key: "s", modifiers: .command)
        case .openSettings: return KeyBinding(key: ",", modifiers: .command)
        }
    }
}
