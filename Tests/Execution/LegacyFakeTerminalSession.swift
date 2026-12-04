import Foundation
@testable import Runtime
@testable import Tuning
@testable import Confirmations
@testable import SidebarModel
@testable import UIFontPreference
@testable import Shortcuts
@testable import AgentModel
@testable import AgentSessions
@testable import TabModel
@testable import TabController
@testable import Snapshots
@testable import Attention
@testable import Workspace

public final class LegacyFakeTerminalSession: TerminalSession {
    public init() {}

    public var workingDirectory: String?
    public var shellProcessIdentifier: Int32 = 0
    public var isShellRunning = true
    public var isForegroundCommandRunning = false
    public var lastOutputAt: Date?
    public var lastInputAt: Date?
    public var onBell: (() -> Void)?
    public var onNotify: ((String) -> Void)?

    public var startedDirectories: [String] = []
    public var sentLines: [String] = []
    public var isTerminated = false

    public func startShell(in directory: String) {
        startedDirectories.append(directory)
        workingDirectory = directory
    }

    public func sendLine(_ text: String) {
        sentLines.append(text)
    }

    public func terminate() {
        isTerminated = true
        isShellRunning = false
    }
}

public final class LegacyFakeTerminalSessionFactory: TerminalSessionFactory {
    public init() {}

    public private(set) var madeSessions: [LegacyFakeTerminalSession] = []

    public func makeTerminalSession() -> TerminalSession {
        let session = LegacyFakeTerminalSession()
        madeSessions.append(session)
        return session
    }
}
