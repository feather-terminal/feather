import AppKit
import FeatherSettings
import Darwin
import FeatherCore
import FeatherTerminal
import SwiftTerm

protocol TerminalViewProviding {
    var terminalView: NSView { get }
}

final class LiveTerminalSession: TerminalSession, TerminalViewProviding {
    let featherTerminalView: FeatherTerminalView

    init(featherTerminalView: FeatherTerminalView) {
        self.featherTerminalView = featherTerminalView
    }

    var terminalView: NSView {
        featherTerminalView
    }

    var onBell: (() -> Void)? {
        get { featherTerminalView.onBell }
        set { featherTerminalView.onBell = newValue }
    }

    var onNotify: ((String) -> Void)? {
        get { featherTerminalView.onNotify }
        set { featherTerminalView.onNotify = newValue }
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

    func replayHistory(_ text: String) {
        featherTerminalView.feed(text: text)
    }

    func readHistory() -> [HistoryLine] {
        let terminal = featherTerminalView.getTerminal()
        var lines: [HistoryLine] = []
        var row = terminal.buffer.totalLinesTrimmed
        while let line = terminal.getScrollInvariantLine(row: row) {
            lines.append(historyLine(of: line))
            row += 1
        }
        return lines
    }

    private func historyLine(of line: BufferLine) -> HistoryLine {
        var cells: [HistoryCell] = []
        for column in 0..<line.getTrimmedLength() {
            let cell = line[column]
            guard cell.width > 0 else { continue }
            let character = cell.getCharacter()
            cells.append(HistoryCell(
                character: character == "\u{0}" ? " " : character,
                attribute: historyAttribute(of: cell.attribute)
            ))
        }
        return HistoryLine(cells: cells, isWrapped: line.isWrapped)
    }

    private func historyAttribute(of attribute: Attribute) -> HistoryAttribute {
        HistoryAttribute(
            foreground: historyColor(of: attribute.fg),
            background: historyColor(of: attribute.bg),
            style: historyStyle(of: attribute.style)
        )
    }

    private func historyColor(of color: Attribute.Color) -> HistoryColor {
        switch color {
        case .defaultColor, .defaultInvertedColor: .defaultColor
        case .ansi256(let code): .palette(code)
        case .trueColor(let red, let green, let blue): .trueColor(red: red, green: green, blue: blue)
        }
    }

    private func historyStyle(of style: CharacterStyle) -> HistoryStyle {
        let stylesByCharacterStyle: [(CharacterStyle, HistoryStyle)] = [
            (.bold, .bold),
            (.dim, .dim),
            (.italic, .italic),
            (.underline, .underline),
            (.blink, .blink),
            (.inverse, .inverse),
            (.invisible, .invisible),
            (.crossedOut, .crossedOut)
        ]
        return stylesByCharacterStyle.reduce(into: HistoryStyle()) { result, pair in
            guard style.contains(pair.0) else { return }
            result.insert(pair.1)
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
        featherTerminalView.terminate()
    }
}

final class LiveTerminalSessionFactory: TerminalSessionFactory {
    func makeTerminalSession() -> TerminalSession {
        let terminalView = FeatherTerminalView(frame: NSRect(origin: .zero, size: Theme.windowSize))
        terminalView.font = Theme.font
        terminalView.nativeForegroundColor = Theme.terminalForeground
        terminalView.nativeBackgroundColor = Theme.terminalBackground
        terminalView.caretColor = Theme.caret
        terminalView.getTerminal().changeScrollback(Tuning.scrollbackLines)
        Self.registerNotificationHandlers(on: terminalView)
        return LiveTerminalSession(featherTerminalView: terminalView)
    }

    private static func registerNotificationHandlers(on terminalView: FeatherTerminalView) {
        let terminal = terminalView.getTerminal()

        terminal.registerOscHandler(code: 9) { [weak terminalView] data in
            let text = String(bytes: data, encoding: .utf8) ?? ""
            guard !text.hasPrefix("4;"), !text.isEmpty else { return }
            terminalView?.onNotify?(text)
        }

        terminal.registerOscHandler(code: 777) { [weak terminalView] data in
            let fields = (String(bytes: data, encoding: .utf8) ?? "").components(separatedBy: ";")
            guard fields.first == "notify" else { return }
            let message = fields.dropFirst().filter { !$0.isEmpty }.joined(separator: " — ")
            guard !message.isEmpty else { return }
            terminalView?.onNotify?(message)
        }
    }
}
