import AppKit
import UIFontPreference

public enum Theme {
    public static let font = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)
    public static let terminalBackground = NSColor(calibratedWhite: 1.0, alpha: 1)
    public static let terminalForeground = NSColor(calibratedWhite: 0.13, alpha: 1)
    public static let caret = NSColor(calibratedRed: 0.10, green: 0.45, blue: 0.85, alpha: 1)

    public static let sidebarWidth: CGFloat = 250
    public static let sidebarMinWidth: CGFloat = 180
    public static let terminalMinWidth: CGFloat = 320
    public static let sidebarRowHeight: CGFloat = 36
    public static let sidebarRowPadding: CGFloat = 10
    public static let sidebarBackground = NSColor(calibratedWhite: 1.0, alpha: 1)

    /// Built-in default for `uiFont`, below. Not used directly elsewhere.
    public static let sidebarTitleFont = NSFont.systemFont(ofSize: 13, weight: .medium)

    /// The font used throughout Settings and for sidebar tab names — user-configurable from
    /// Settings → Appearance, unlike the terminal's own font. Falls back to `sidebarTitleFont`
    /// until the user picks something else.
    public static var uiFont: NSFont {
        if let override = UIFontPreference.override,
           let font = NSFont(name: override.name, size: CGFloat(override.size)) {
            return font
        }
        return sidebarTitleFont
    }

    public static var uiFontBold: NSFont {
        NSFontManager.shared.convert(uiFont, toHaveTrait: .boldFontMask)
    }

    public static func uiFont(ofSize size: CGFloat) -> NSFont {
        NSFontManager.shared.convert(uiFont, toSize: size)
    }

    public static let attentionDot = NSColor(calibratedRed: 0.10, green: 0.45, blue: 0.85, alpha: 1)
    public static let attentionDotSize: CGFloat = 8

    public static let resizeSettleDelay: TimeInterval = 0.1

    public static let searchBarSize = NSSize(width: 320, height: 32)
    public static let searchBarMargin: CGFloat = 12

    public static let snapshotBrowserSize = NSSize(width: 820, height: 500)
    public static let snapshotBrowserSpacing: CGFloat = 12
    public static let snapshotBrowserModeRowHeight: CGFloat = 24
    public static let snapshotBrowserButtonRowHeight: CGFloat = 56
    public static let snapshotBrowserWindowPaneWidth: CGFloat = 300
    public static let snapshotBrowserNameColumnWidth: CGFloat = 160
    public static let snapshotBrowserDateColumnWidth: CGFloat = 140
    public static let snapshotBrowserCountColumnWidth: CGFloat = 70
    public static let snapshotBrowserAgentColumnWidth: CGFloat = 80
    public static let snapshotBrowserDirectoryColumnWidth: CGFloat = 220

    public static let windowSize = NSSize(width: 2200, height: 1400)
    public static let windowMinSize = NSSize(width: 520, height: 320)

    public static let settingsSize = NSSize(width: 620, height: 380)
    public static let settingsSpacing: CGFloat = 12
    public static let settingsSidebarWidth: CGFloat = 170
    public static let settingsTabRowHeight: CGFloat = 28
}
