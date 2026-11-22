import AppKit
import FeatherSettings
import FeatherCore

enum MainMenu {
    static func make() -> NSMenu {
        let mainMenu = NSMenu()
        mainMenu.addItem(wrap(applicationMenu()))
        mainMenu.addItem(wrap(fileMenu()))
        mainMenu.addItem(wrap(editMenu()))
        return mainMenu
    }

    private static func wrap(_ menu: NSMenu) -> NSMenuItem {
        let item = NSMenuItem()
        item.submenu = menu
        return item
    }

    private static func applicationMenu() -> NSMenu {
        let menu = NSMenu(title: "Feather")
        menu.addItem(withTitle: "About Feather", action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)), keyEquivalent: "")
        menu.addItem(.separator())
        menu.addItem(shortcutItem(.openSettings, title: "Settings…", selector: #selector(MainWindowController.openSettings(_:))))
        menu.addItem(.separator())
        menu.addItem(withTitle: "Hide Feather", action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit Feather", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        return menu
    }

    private static func fileMenu() -> NSMenu {
        let menu = NSMenu(title: "File")
        menu.addItem(shortcutItem(.newTab, title: "New Tab", selector: #selector(MainWindowController.newTab(_:))))
        menu.addItem(shortcutItem(.openSnapshot, title: "Open Snapshot…", selector: #selector(MainWindowController.openSnapshotBrowser(_:))))
        menu.addItem(shortcutItem(.saveSnapshot, title: "Snapshot Window…", selector: #selector(MainWindowController.snapshotWindow(_:))))
        menu.addItem(shortcutItem(.renameTab, title: "Rename Tab…", selector: #selector(MainWindowController.renameActiveTab(_:))))

        menu.addItem(.separator())
        menu.addItem(shortcutItem(.closeTab, title: "Close Tab", selector: #selector(MainWindowController.closeActiveTab(_:))))
        return menu
    }

    private static func editMenu() -> NSMenu {
        let menu = NSMenu(title: "Edit")
        menu.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        menu.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        menu.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Find…", action: #selector(MainWindowController.findInTerminal(_:)), keyEquivalent: "f")
        return menu
    }

    /// A menu item whose key equivalent is user-configurable from Settings → Keyboard Shortcuts.
    private static func shortcutItem(_ shortcutAction: ShortcutAction, title: String, selector: Selector) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: selector, keyEquivalent: "")
        item.identifier = ShortcutMenu.identifier(for: shortcutAction)
        ShortcutMenu.apply(ShortcutBindings.binding(for: shortcutAction), to: item)
        return item
    }
}
