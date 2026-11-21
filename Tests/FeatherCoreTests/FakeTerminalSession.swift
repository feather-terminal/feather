import Foundation
@testable import FeatherCore

final class FakeTerminalSession: TerminalSession {
    var workingDirectory: String?
    var shellProcessIdentifier: Int32 = 0
    var isShellRunning = true
    var isForegroundCommandRunning = false
    var lastOutputAt: Date?
    var lastInputAt: Date?
    var onBell: (() -> Void)?
    var onNotify: ((String) -> Void)?

    var history = ""
    var replayedHistory: [String] = []
    var startedDirectories: [String] = []
    var sentLines: [String] = []
    var isTerminated = false

    func replayHistory(_ text: String) {
        replayedHistory.append(text)
    }

    func startShell(in directory: String) {
        startedDirectories.append(directory)
        workingDirectory = directory
    }

    func readHistory() -> [HistoryLine] {
        history.split(separator: "\n", omittingEmptySubsequences: false).map { line in
            HistoryLine(
                cells: line.map { HistoryCell(character: $0, attribute: .plain) },
                isWrapped: false
            )
        }
    }

    func sendLine(_ text: String) {
        sentLines.append(text)
    }

    func terminate() {
        isTerminated = true
        isShellRunning = false
    }
}

final class FakeTerminalSessionFactory: TerminalSessionFactory {
    private(set) var madeSessions: [FakeTerminalSession] = []

    func makeTerminalSession() -> TerminalSession {
        let session = FakeTerminalSession()
        madeSessions.append(session)
        return session
    }
}
