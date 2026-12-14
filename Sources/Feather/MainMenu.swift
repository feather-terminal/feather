import AppKit
import Settings
import Shortcuts

@MainActor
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
        menu.addItem(userConfigurableShortcutItem(.openSettings, title: "Settings…"))
        menu.addItem(.separator())
        menu.addItem(withTitle: "Hide Feather", action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit Feather", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        return menu
    }

    private static func fileMenu() -> NSMenu {
        let menu = NSMenu(title: "File")
        menu.addItem(userConfigurableShortcutItem(.newTab, title: "New Tab"))
        menu.addItem(userConfigurableShortcutItem(.openSnapshot, title: "Open Snapshot…"))
        menu.addItem(userConfigurableShortcutItem(.saveSnapshot, title: "Snapshot Window…"))
        menu.addItem(userConfigurableShortcutItem(.renameTab, title: "Rename Tab…"))

        menu.addItem(.separator())
        menu.addItem(userConfigurableShortcutItem(.closeTab, title: "Close Tab"))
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

    private static func userConfigurableShortcutItem(_ shortcutAction: ShortcutAction, title: String) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: #selector(MainWindowController.performUserConfigurableShortcut(_:)), keyEquivalent: "")
        item.identifier = ShortcutMenu.identifier(for: shortcutAction)
        ShortcutMenu.apply(ShortcutBindings.binding(for: shortcutAction), to: item)
        return item
    }
}
