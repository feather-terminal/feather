import AppKit
import FeatherTerminal
import UserNotifications

final class AppDelegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {
    private var windowController: MainWindowController?
    private var keyMonitor: Any?

    func applicationDidFinishLaunching(_ notification: Notification) {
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

        NSApp.activate(ignoringOtherApps: true)
    }

    private func handle(_ event: NSEvent) -> NSEvent? {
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
