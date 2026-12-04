import AppKit
import Carbon.HIToolbox
import Darwin
import SwiftTerm

public enum ShiftReturn {
    public static let bytes: [UInt8] = [0x1b, 13]

    public static func isPressed(in event: NSEvent) -> Bool {
        guard event.keyCode == UInt16(kVK_Return) else { return false }
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        guard flags.contains(.shift) else { return false }
        return flags.isDisjoint(with: [.control, .option, .command])
    }
}

public final class FeatherTerminalView: LocalProcessTerminalView {
    public var onBell: (() -> Void)?
    public var onNotify: ((String) -> Void)?
    public private(set) var lastOutputAt: Date?
    public private(set) var lastInputAt: Date?

    public func sendShiftReturn(for event: NSEvent) -> Bool {
        guard ShiftReturn.isPressed(in: event),
              getTerminal().keyboardEnhancementFlags.isEmpty
        else { return false }
        send(ShiftReturn.bytes)
        return true
    }

    public override func dataReceived(slice: ArraySlice<UInt8>) {
        lastOutputAt = Date()
        allowMouseReporting = getTerminal().mouseMode != .off
        super.dataReceived(slice: slice)
    }

    public override func send(source: TerminalView, data: ArraySlice<UInt8>) {
        lastInputAt = Date()
        super.send(source: source, data: data)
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
