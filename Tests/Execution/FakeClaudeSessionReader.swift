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

final class FakeClaudeSessionReader: ClaudeSessionReading {
    var sessionsByShellProcessIdentifier: [Int32: ClaudeSession] = [:]
    var transcriptPathsThatExist: Set<String> = []

    func readClaudeSession(
        belowShellProcessIdentifier processIdentifier: Int32,
        workingDirectory: String
    ) -> ClaudeSession? {
        sessionsByShellProcessIdentifier[processIdentifier]
    }

    func hasTranscript(for session: ClaudeSession) -> Bool {
        transcriptPathsThatExist.contains(session.transcriptPath)
    }
}

final class FakeCodexSessionReader: CodexSessionReading {
    var sessionsByShellProcessIdentifier: [Int32: CodexSession] = [:]
    var transcriptPathsThatExist: Set<String> = []

    func readCodexSession(
        belowShellProcessIdentifier processIdentifier: Int32,
        workingDirectory: String
    ) -> CodexSession? {
        sessionsByShellProcessIdentifier[processIdentifier]
    }

    func hasTranscript(for session: CodexSession) -> Bool {
        transcriptPathsThatExist.contains(session.transcriptPath)
    }
}
