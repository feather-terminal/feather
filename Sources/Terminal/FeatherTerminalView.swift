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
    public var onExitCommandTyped: (() -> Void)?
    public private(set) var lastInputAt: Date?

    /// SwiftTerm parses process output on its own I/O thread, so the arrival time is recorded
    /// behind a lock rather than in a plain property the attention monitor reads from the main
    /// thread.
    private let lastOutputTimestamp = OSAllocatedUnfairLock<Date?>(initialState: nil)

    public var lastOutputAt: Date? {
        lastOutputTimestamp.withLock { $0 }
    }

    private static let exitCommand = "/exit"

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
        if submittedLineMatchesExitCommand(in: data) || (data.elementsEqual([13]) && currentInputLineMatchesExitCommand()) {
            onExitCommandTyped?()
        }
        super.send(source: source, data: data)
    }

    /// Catches a one-shot paste whose clipboard text itself ends in a newline — those bytes are
    /// available directly here, before the terminal has had any chance to echo them back.
    private func submittedLineMatchesExitCommand(in data: ArraySlice<UInt8>) -> Bool {
        var bytes = Array(data)
        if bytes.starts(with: EscapeSequences.bracketedPasteStart) {
            bytes.removeFirst(EscapeSequences.bracketedPasteStart.count)
        }
        if bytes.count >= EscapeSequences.bracketedPasteEnd.count,
           bytes.suffix(EscapeSequences.bracketedPasteEnd.count).elementsEqual(EscapeSequences.bracketedPasteEnd) {
            bytes.removeLast(EscapeSequences.bracketedPasteEnd.count)
        }
        guard let lastByte = bytes.last, lastByte == 0x0d || lastByte == 0x0a else { return false }
        let text = String(decoding: bytes, as: UTF8.self)
        let lastLine = text.split(whereSeparator: { $0 == "\r" || $0 == "\n" }).last.map(String.init) ?? ""
        return matchesExitCommand(lastLine)
    }

    /// Catches a plain Enter submitting a line that was typed character-by-character, or recalled
    /// from the CLI's own command history with the arrow keys — in both cases the CLI has already
    /// redrawn the line (it has to, for the user to see what they're about to submit), so by the
    /// time Enter arrives the terminal's own rendered buffer already shows the real text, even
    /// though none of the individual bytes we ever forwarded ourselves spelled out "/exit".
    private func currentInputLineMatchesExitCommand() -> Bool {
        // Only the live screen is copied, and the caret's row is reported in the same
        // scroll-invariant numbering as the copied rows — so this reads the row the caret is on
        // even while the viewport sits somewhere up in the scrollback.
        guard let screen = terminalContentSnapshot(region: .history(maximumScrollbackRows: -1)),
              let caretRow = screen.rows.first(where: { $0.absoluteRow == screen.cursorRow })
        else { return false }
        return matchesExitCommand(caretRow.text)
    }

    /// "/exit" is recognized as a standalone trailing token, not a substring — a prompt's leading
    /// chrome (">", a box-drawing border, …) and surrounding whitespace don't prevent a match, but
    /// ordinary prose that happens to end in the word "exit" preceded by a slash still needs a word
    /// boundary before it, so it isn't mistaken for the command.
    private func matchesExitCommand(_ line: String) -> Bool {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        guard trimmed.hasSuffix(Self.exitCommand) else { return false }
        let prefix = trimmed.dropLast(Self.exitCommand.count)
        guard let lastPrefixCharacter = prefix.last else { return true }
        return lastPrefixCharacter.isWhitespace || lastPrefixCharacter.isPunctuation || lastPrefixCharacter.isSymbol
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
