import AppKit
import Confirmations

@MainActor
final class ConfirmSheet: ConfirmationPresenting, FailurePresenting {
    var window: NSWindow?

    func confirm(
        message: String,
        detail: String,
        onConfirm: @escaping () -> Void,
        onCancel: @escaping () -> Void
    ) {
        guard let window else { return }
        let alert = NSAlert()
        alert.messageText = message
        alert.informativeText = detail
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Confirm")
        alert.addButton(withTitle: "Cancel")
        for button in alert.buttons {
            button.keyEquivalent = ""
            button.keyEquivalentModifierMask = []
        }
        alert.buttons.first?.keyEquivalent = "\r"
        alert.buttons.last?.keyEquivalent = "\u{1b}"
        alert.beginSheetModal(for: window) { response in
            if response == .alertFirstButtonReturn {
                onConfirm()
            } else {
                onCancel()
            }
        }
        focus(alert)
    }

    private func focus(_ alert: NSAlert) {
        alert.window.makeFirstResponder(alert.buttons.first)
        alert.window.makeKeyAndOrderFront(nil)
    }

    func reportFailure(message: String, detail: String) {
        guard let window else { return }
        let alert = NSAlert()
        alert.messageText = message
        alert.informativeText = detail
        alert.alertStyle = .critical
        alert.addButton(withTitle: "OK")
        alert.beginSheetModal(for: window) { _ in }
    }
}
