import AppKit
import Settings
import Darwin
import TabModel
import TabController
import Tuning
import Terminal
import SwiftTerm

@MainActor
protocol TerminalViewProviding {
    var terminalView: NSView { get }
}

@MainActor
final class LiveTerminalSession: TerminalSession, TerminalViewProviding {
    let featherTerminalView: FeatherTerminalView
    private let notificationSequenceObservationHeldToKeepOscEventsFlowing: TerminalOscObservation

    init(featherTerminalView: FeatherTerminalView, notificationSequenceObservation: TerminalOscObservation) {
        self.featherTerminalView = featherTerminalView
        self.notificationSequenceObservationHeldToKeepOscEventsFlowing = notificationSequenceObservation
    }

    var terminalView: NSView {
        featherTerminalView
    }

    var onBell: (@MainActor () -> Void)? {
        get { featherTerminalView.onBell }
        set { featherTerminalView.onBell = newValue }
    }

    var onNotify: (@MainActor (String) -> Void)? {
        get { featherTerminalView.onNotify }
        set { featherTerminalView.onNotify = newValue }
    }

    var onSessionEndingCommandTyped: (@MainActor () -> Void)? {
        get { featherTerminalView.onSessionEndingCommandTyped }
        set { featherTerminalView.onSessionEndingCommandTyped = newValue }
    }

    var lastOutputAt: Date? {
        featherTerminalView.lastOutputAt
    }

    var lastInputAt: Date? {
        featherTerminalView.lastInputAt
    }

    var shellProcessIdentifier: Int32 {
        featherTerminalView.process?.shellPid ?? 0
    }

    var isShellRunning: Bool {
        guard let process = featherTerminalView.process else { return false }
        return process.childfd >= 0 && process.shellPid > 0
    }

    var isForegroundCommandRunning: Bool {
        guard let process = featherTerminalView.process, process.childfd >= 0, process.shellPid > 0 else {
            return false
        }
        let foreground = tcgetpgrp(process.childfd)
        return foreground > 0 && foreground != process.shellPid
    }

    var workingDirectory: String? {
        let pid = shellProcessIdentifier
        guard pid > 0 else { return nil }

        var info = proc_vnodepathinfo()
        let size = Int32(MemoryLayout<proc_vnodepathinfo>.size)
        let read = withUnsafeMutablePointer(to: &info) {
            proc_pidinfo(pid, PROC_PIDVNODEPATHINFO, 0, $0, size)
        }
        guard read == size else { return nil }

        return withUnsafeBytes(of: &info.pvi_cdir.vip_path) { raw in
            guard let base = raw.baseAddress else { return nil as String? }
            return String(cString: base.assumingMemoryBound(to: CChar.self))
        }
    }

    func startShell(in directory: String) {
        let shell = ProcessInfo.processInfo.environment["SHELL"] ?? "/bin/zsh"
        featherTerminalView.startProcess(
            executable: shell,
            args: ["-l"],
            environment: TerminalEnvironment.variables(),
            execName: "-" + (shell as NSString).lastPathComponent,
            currentDirectory: directory
        )
    }

    func sendLine(_ text: String) {
        featherTerminalView.send(txt: text + "\n")
    }

    func terminate() {
        featherTerminalView.terminateProcessTree()
    }
}

@MainActor
final class LiveTerminalSessionFactory: TerminalSessionFactory {
    func makeTerminalSession() -> TerminalSession {
        let terminalView = FeatherTerminalView(frame: NSRect(origin: .zero, size: Theme.windowSize))
        terminalView.font = Theme.font
        terminalView.nativeForegroundColor = Theme.terminalForeground
        terminalView.nativeBackgroundColor = Theme.terminalBackground
        terminalView.caretColor = Theme.caret
        terminalView.changeScrollback(Tuning.scrollbackLines)
        let observation = Self.observeNotificationSequencesOnTheCallersMainThread(terminalView)
        return LiveTerminalSession(
            featherTerminalView: terminalView,
            notificationSequenceObservation: observation
        )
    }

    private static func observeNotificationSequencesOnTheCallersMainThread(
        _ terminalView: FeatherTerminalView
    ) -> TerminalOscObservation {
        MainActor.assumeIsolated { observeNotificationSequences(on: terminalView) }
    }

    @MainActor
    private static func observeNotificationSequences(on terminalView: FeatherTerminalView) -> TerminalOscObservation {
        let notifyingView = terminalView
        return terminalView.observeOscEvents(codes: [9, 777]) { event in
            let payload = String(bytes: event.payload, encoding: .utf8) ?? ""
            guard let message = notificationMessage(code: event.code, payload: payload) else { return }
            DispatchQueue.main.async {
                MainActor.assumeIsolated { notifyingView.onNotify?(message) }
            }
        }
    }

    private nonisolated static func notificationMessage(code: Int, payload: String) -> String? {
        switch code {
        case 9:
            guard !payload.hasPrefix("4;"), !payload.isEmpty else { return nil }
            return payload
        case 777:
            let fields = payload.components(separatedBy: ";")
            guard fields.first == "notify" else { return nil }
            let message = fields.dropFirst().filter { !$0.isEmpty }.joined(separator: " — ")
            return message.isEmpty ? nil : message
        default:
            return nil
        }
    }
}
