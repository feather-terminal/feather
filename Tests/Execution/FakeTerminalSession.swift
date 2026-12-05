import Foundation
@testable import TabModel
@testable import TabController

final class FakeTerminalSession: TerminalSession {
    var workingDirectory: String?
    var shellProcessIdentifier: Int32 = 0
    var isShellRunning = true
    var isForegroundCommandRunning = false
    var lastOutputAt: Date?
    var lastInputAt: Date?
    var onBell: (() -> Void)?
    var onNotify: ((String) -> Void)?
    var onSessionEndingCommandTyped: (() -> Void)?

    private(set) var startedDirectories: [String] = []
    private(set) var sentLines: [String] = []
    private(set) var isTerminated = false

    func startShell(in directory: String) {
        startedDirectories.append(directory)
        workingDirectory = directory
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
