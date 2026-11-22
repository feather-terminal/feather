import AppKit

enum Theme {
    static let font = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)
    static let terminalBackground = NSColor(calibratedWhite: 1.0, alpha: 1)
    static let terminalForeground = NSColor(calibratedWhite: 0.13, alpha: 1)
    static let caret = NSColor(calibratedRed: 0.10, green: 0.45, blue: 0.85, alpha: 1)

    static let sidebarWidth: CGFloat = 250
    static let sidebarMinWidth: CGFloat = 180
    static let terminalMinWidth: CGFloat = 320
    static let sidebarRowHeight: CGFloat = 36
    static let sidebarRowPadding: CGFloat = 10
    static let sidebarBackground = NSColor(calibratedWhite: 1.0, alpha: 1)
    static let sidebarTitleFont = NSFont.systemFont(ofSize: 13, weight: .medium)

    static let attentionDot = NSColor(calibratedRed: 0.10, green: 0.45, blue: 0.85, alpha: 1)
    static let attentionDotSize: CGFloat = 8

    static let resizeSettleDelay: TimeInterval = 0.1

    static let searchBarSize = NSSize(width: 320, height: 32)
    static let searchBarMargin: CGFloat = 12

    static let snapshotBrowserSize = NSSize(width: 820, height: 460)
    static let snapshotBrowserSpacing: CGFloat = 12
    static let snapshotBrowserButtonRowHeight: CGFloat = 56
    static let snapshotBrowserWindowPaneWidth: CGFloat = 300
    static let snapshotBrowserNameColumnWidth: CGFloat = 160
    static let snapshotBrowserDateColumnWidth: CGFloat = 140
    static let snapshotBrowserCountColumnWidth: CGFloat = 70

    static let windowSize = NSSize(width: 2200, height: 1400)
    static let windowMinSize = NSSize(width: 520, height: 320)

    static let settingsSize = NSSize(width: 460, height: 190)
    static let settingsSpacing: CGFloat = 12
}
