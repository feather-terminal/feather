import AppKit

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
        menu.addItem(withTitle: "Settings…", action: #selector(MainWindowController.openSettings(_:)), keyEquivalent: ",")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Hide Feather", action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit Feather", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        return menu
    }

    private static func fileMenu() -> NSMenu {
        let menu = NSMenu(title: "File")
        menu.addItem(withTitle: "New Tab", action: #selector(MainWindowController.newTab(_:)), keyEquivalent: "t")
        menu.addItem(withTitle: "Open Snapshot…", action: #selector(MainWindowController.openSnapshotBrowser(_:)), keyEquivalent: "o")
        menu.addItem(withTitle: "Snapshot Window…", action: #selector(MainWindowController.snapshotWindow(_:)), keyEquivalent: "s")

        let rename = menu.addItem(withTitle: "Rename Tab…", action: #selector(MainWindowController.renameActiveTab(_:)), keyEquivalent: "$")
        rename.keyEquivalentModifierMask = [.command]

        menu.addItem(.separator())
        menu.addItem(withTitle: "Close Tab", action: #selector(MainWindowController.closeActiveTab(_:)), keyEquivalent: "w")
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
}
