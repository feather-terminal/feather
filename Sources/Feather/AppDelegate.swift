import AppKit
import Darwin
import Shortcuts
import Terminal
import UserNotifications

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {
    private var windowController: MainWindowController?
    private var keyMonitor: Any?
    private var terminationSignalSource: DispatchSourceSignal?

    func applicationDidFinishLaunching(_ notification: Notification) {
        registerTheToolTipDelayAppKitOffersNoTypedApiFor()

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

    private func installEmergencyTerminationHandler() {
        signal(SIGTERM, SIG_IGN)
        let source = DispatchSource.makeSignalSource(signal: SIGTERM, queue: .main)
        source.setEventHandler { [weak self] in
            MainActor.assumeIsolated {
                self?.windowController?.terminateAllSessionsImmediately()
                exit(0)
            }
        }
        source.resume()
        terminationSignalSource = source
    }

    private static let appKitInitialToolTipDelayDefaultsKey = "NSInitialToolTipDelay"
    private static let initialToolTipDelayInMilliseconds = 500

    private func registerTheToolTipDelayAppKitOffersNoTypedApiFor() {
        UserDefaults.standard.register(
            defaults: [Self.appKitInitialToolTipDelayDefaultsKey: Self.initialToolTipDelayInMilliseconds]
        )
    }

    private func handle(_ event: NSEvent) -> NSEvent? {
        if let action = ShortcutBindings.action(matching: event), let controller = windowController {
            controller.dispatchShortcutFromTheKeyMonitor(action, causedBy: event)
            return nil
        }
        guard let terminalView = FocusedTerminalView.inside(NSApp.keyWindow),
              terminalView.sendShiftReturn(for: event)
        else { return event }
        return nil
    }

    @objc func performUserConfigurableShortcut(_ sender: Any?) {
        windowController?.performUserConfigurableShortcut(sender)
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo
        let tabId = (userInfo[Notifier.tabIdKey] as? String).flatMap(UUID.init(uuidString:))
        focusOnTheMainThreadBecauseNotificationResponsesArriveOffIt(tabId)
        completionHandler()
    }

    private nonisolated func focusOnTheMainThreadBecauseNotificationResponsesArriveOffIt(_ tabId: UUID?) {
        guard let tabId else { return }
        DispatchQueue.main.async {
            MainActor.assumeIsolated {
                NSApp.activate(ignoringOtherApps: true)
                self.windowController?.focusTab(withId: tabId)
            }
        }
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
