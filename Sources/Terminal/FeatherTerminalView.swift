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
    public var onBell: (() -> Void)?
    public var onNotify: ((String) -> Void)?
    public var onSessionEndingCommandTyped: (() -> Void)?
    public private(set) var lastInputAt: Date?

    /// SwiftTerm parses process output on its own I/O thread, so the arrival time is recorded
    /// behind a lock rather than in a plain property the attention monitor reads from the main
    /// thread.
    private let lastOutputTimestamp = OSAllocatedUnfairLock<Date?>(initialState: nil)

    public var lastOutputAt: Date? {
        lastOutputTimestamp.withLock { $0 }
    }

    public override init(frame: CGRect) {
        super.init(frame: frame)
        recordWhenProcessOutputArrives()
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        recordWhenProcessOutputArrives()
    }

    /// The handler runs on the parse thread once a batch of process output has been applied, with
    /// no terminal state and a requirement to return promptly — so it only stamps the clock. The
    /// mouse mode no longer needs following here: SwiftTerm itself now gates reporting on the mode
    /// the application last asked for, with `allowMouseReporting` left as the host's own veto.
    private func recordWhenProcessOutputArrives() {
        let timestamp = lastOutputTimestamp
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
        // Checked, and the callback (if any) run, before forwarding — a snapshot taken from the
        // callback needs the agent process still alive to read its resumable session, and once
        // these bytes reach the child it may already be on its way out.
        if SessionEndingCommand.isSubmitted(in: data) || (data.elementsEqual([13]) && currentInputLineMatchesSessionEndingCommand()) {
            onSessionEndingCommandTyped?()
        }
        super.send(source: source, data: data)
    }

    /// Catches a plain Enter submitting a line that was typed character-by-character, or recalled
    /// from the CLI's own command history with the arrow keys — in both cases the CLI has already
    /// redrawn the line (it has to, for the user to see what they're about to submit), so by the
    /// time Enter arrives the terminal's own rendered buffer already shows the real text, even
    /// though none of the individual bytes we ever forwarded ourselves spelled out the command.
    private func currentInputLineMatchesSessionEndingCommand() -> Bool {
        // Only the live screen is copied, and the caret's row is reported in the same
        // scroll-invariant numbering as the copied rows — so this reads the row the caret is on
        // even while the viewport sits somewhere up in the scrollback.
        guard let screen = terminalContentSnapshot(region: .history(maximumScrollbackRows: -1)),
              let caretRow = screen.rows.first(where: { $0.absoluteRow == screen.cursorRow })
        else { return false }
        return SessionEndingCommand.matches(caretRow.text)
    }

    public override func bell(source: Terminal) {
        onBell?()
        super.bell(source: source)
    }

    /// `LocalProcess.terminate()` only signals the shell's own pid, so a foreground command the
    /// shell launched (e.g. a running `claude` session) sits in its own process group and never
    /// receives that signal — it's reparented to launchd and keeps running after the tab closes.
    /// Real terminals avoid this by hanging up the whole tty's process tree instead of the shell
    /// alone; we do the same by signaling the foreground process group (if one is active) as well
    /// as the shell's own group before falling back to the base implementation. SIGHUP goes first
    /// to give a well-behaved foreground command (or a shell trap) a chance to react normally to
    /// what looks like a real hangup; SIGKILL follows immediately after to guarantee the process
    /// actually dies even if SIGHUP was blocked, trapped, or ignored — the whole point here is no
    /// orphaned processes, not a graceful exit.
    public func terminateProcessTree() {
        defer { terminate() }
        guard let process, process.shellPid > 0 else { return }

        let shellPid = process.shellPid
        if process.childfd >= 0 {
            let foregroundGroup = tcgetpgrp(process.childfd)
            if foregroundGroup > 0, foregroundGroup != shellPid {
                killpg(foregroundGroup, SIGHUP)
                killpg(foregroundGroup, SIGKILL)
            }
        }
        killpg(shellPid, SIGHUP)
        killpg(shellPid, SIGKILL)
    }
}
