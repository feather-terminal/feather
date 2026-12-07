import AppKit
import Carbon.HIToolbox
import Darwin
import os
import SwiftTerm

enum ShiftReturn {
    static let bytes: [UInt8] = [0x1b, 13]

    static func isPressed(in event: NSEvent) -> Bool {
        guard event.keyCode == UInt16(kVK_Return) else { return false }
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        guard flags.contains(.shift) else { return false }
        return flags.isDisjoint(with: [.control, .option, .command])
    }
}

public final class FeatherTerminalView: LocalProcessTerminalView {
    public var onBell: (@MainActor () -> Void)?
    public var onNotify: (@MainActor (String) -> Void)?
    public var onSessionEndingCommandTyped: (@MainActor () -> Void)?
    public private(set) var lastInputAt: Date?

    private let lastOutputTimestampWrittenOnTheParseThread = OSAllocatedUnfairLock<Date?>(initialState: nil)

    public var lastOutputAt: Date? {
        lastOutputTimestampWrittenOnTheParseThread.withLock { $0 }
    }

    public override init(frame: CGRect) {
        super.init(frame: frame)
        keepOptionForKeyboardLayoutCompositionButMetaOnKeysThatComposeNothing()
        recordWhenProcessOutputArrives()
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        keepOptionForKeyboardLayoutCompositionButMetaOnKeysThatComposeNothing()
        recordWhenProcessOutputArrives()
    }

    private func keepOptionForKeyboardLayoutCompositionButMetaOnKeysThatComposeNothing() {
        optionAsMetaKey = false
        optionAsMetaKeyForFunctionalKeys = true
    }

    private func recordWhenProcessOutputArrives() {
        let timestamp = lastOutputTimestampWrittenOnTheParseThread
        setProcessOutputHandler { timestamp.withLock { $0 = Date() } }
    }

    public func sendShiftReturn(for event: NSEvent) -> Bool {
        guard ShiftReturn.isPressed(in: event),
              keyboardEnhancementFlags.isEmpty
        else { return false }
        send(ShiftReturn.bytes)
        return true
    }

    public override func send(source: TerminalView, data: ArraySlice<UInt8>) {
        lastInputAt = Date()
        notifyBeforeTheAgentProcessCanExit(ifSessionEndingCommandIsSubmittedIn: data)
        super.send(source: source, data: data)
    }

    private static let carriageReturn: [UInt8] = [13]

    private func notifyBeforeTheAgentProcessCanExit(ifSessionEndingCommandIsSubmittedIn data: ArraySlice<UInt8>) {
        let submitted = SessionEndingCommand.isSubmitted(in: data)
            || (data.elementsEqual(Self.carriageReturn) && currentInputLineMatchesSessionEndingCommand())
        guard submitted else { return }
        onSessionEndingCommandTyped?()
    }

    private func currentInputLineMatchesSessionEndingCommand() -> Bool {
        guard let caretRowText = textOfTheRowTheCaretIsOnRegardlessOfScrollPosition() else { return false }
        return SessionEndingCommand.matches(caretRowText)
    }

    private func textOfTheRowTheCaretIsOnRegardlessOfScrollPosition() -> String? {
        guard let screen = terminalContentSnapshot(region: .history(maximumScrollbackRows: -1)) else { return nil }
        return screen.rows.first { $0.absoluteRow == screen.cursorRow }?.text
    }

    public override nonisolated func bell(source: Terminal) {
        deliverBellOnTheMainThreadBecauseSwiftTermParsesOnADedicatedThread()
        super.bell(source: source)
    }

    private nonisolated func deliverBellOnTheMainThreadBecauseSwiftTermParsesOnADedicatedThread() {
        DispatchQueue.main.async { MainActor.assumeIsolated { self.onBell?() } }
    }

    public func terminateProcessTree() {
        defer { terminate() }
        guard let process, process.shellPid > 0 else { return }
        if let foregroundGroup = foregroundProcessGroupDistinctFromTheShell(of: process) {
            hangUpThenKill(processGroup: foregroundGroup)
        }
        hangUpThenKill(processGroup: process.shellPid)
    }

    private func foregroundProcessGroupDistinctFromTheShell(of process: LocalProcess) -> pid_t? {
        guard process.childfd >= 0 else { return nil }
        let foregroundGroup = tcgetpgrp(process.childfd)
        guard foregroundGroup > 0, foregroundGroup != process.shellPid else { return nil }
        return foregroundGroup
    }

    private func hangUpThenKill(processGroup: pid_t) {
        killpg(processGroup, SIGHUP)
        killpg(processGroup, SIGKILL)
    }
}
