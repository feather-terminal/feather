import Foundation
@testable import TabModel
@testable import TabController

@MainActor
final class FakeTerminalSession: TerminalSession {
    var workingDirectory: String?
    var shellProcessIdentifier: Int32 = 0
    var isShellRunning = true
    var isForegroundCommandRunning = false
    var lastOutputAt: Date?
    var lastInputAt: Date?
    var onBell: (@MainActor () -> Void)?
    var onNotify: (@MainActor (String) -> Void)?
    var onSessionEndingCommandTyped: (@MainActor () -> Void)?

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

@MainActor
final class FakeTerminalSessionFactory: TerminalSessionFactory {
    private(set) var madeSessions: [FakeTerminalSession] = []

    func makeTerminalSession() -> TerminalSession {
        let session = FakeTerminalSession()
        madeSessions.append(session)
        return session
    }
}
