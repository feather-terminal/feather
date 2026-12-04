import AppKit
import Darwin
import Settings
import Shortcuts
import Terminal
import UserNotifications

final class AppDelegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {
    private var windowController: MainWindowController?
    private var keyMonitor: Any?
    private var terminationSignalSource: DispatchSourceSignal?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // AppKit reads this key (from the app's own defaults domain, not the system-wide one) to
        // decide how long to wait before showing a tooltip, including the expansion tooltips used
        // for truncated table cell text — there's no typed API for it.
        UserDefaults.standard.register(defaults: ["NSInitialToolTipDelay": 500])

        NSApp.appearance = NSAppearance(named: .aqua)
        NSApp.mainMenu = MainMenu.make()
        UNUserNotificationCenter.current().delegate = self
        Notifier.requestAuthorization()

        let controller = MainWindowController()
        controller.start()
        controller.showWindow(nil)
        windowController = controller

        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.handle(event) ?? event
        }

        installEmergencyTerminationHandler()

        NSApp.activate(ignoringOtherApps: true)
    }

    /// Covers termination requests delivered as a raw signal rather than through AppKit's normal
    /// quit flow (a plain `kill <pid>`, or a system shutdown/logout) — `applicationShouldTerminate`
    /// never runs for those, so without this every tab's shell (and anything running in it, like a
    /// `claude` session) would be orphaned. This can't help against SIGKILL — that signal can't be
    /// caught by any process, on any app, so a literal `kill -9` or Activity Monitor's "Force Quit"
    /// remains unrecoverable here exactly as it is for every other terminal emulator.
    private func installEmergencyTerminationHandler() {
        signal(SIGTERM, SIG_IGN)
        let source = DispatchSource.makeSignalSource(signal: SIGTERM, queue: .main)
        source.setEventHandler { [weak self] in
            self?.windowController?.terminateAllSessionsImmediately()
            exit(0)
        }
        source.resume()
        terminationSignalSource = source
    }

    private func handle(_ event: NSEvent) -> NSEvent? {
        if let action = ShortcutBindings.action(matching: event), ShortcutMenu.trigger(action) {
            return nil
        }
        guard let terminalView = FocusedTerminalView.inside(NSApp.keyWindow),
              terminalView.sendShiftReturn(for: event)
        else { return event }
        return nil
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo
        if let raw = userInfo[Notifier.tabIdKey] as? String, let id = UUID(uuidString: raw) {
            NSApp.activate(ignoringOtherApps: true)
            windowController?.focusTab(withId: id)
        }
        completionHandler()
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard let controller = windowController, controller.window != nil else {
            return .terminateNow
        }
        controller.requestQuit { confirmed in
            NSApp.reply(toApplicationShouldTerminate: confirmed)
        }
        return .terminateLater
    }
}
