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

public final class LegacyFakeClaudeSessionReader: ClaudeSessionReading {
    public init() {}

    public var sessionsByShellProcessIdentifier: [Int32: ClaudeSession] = [:]
    public var transcriptPathsThatExist: Set<String> = []

    public func readClaudeSession(
        belowShellProcessIdentifier processIdentifier: Int32,
        workingDirectory: String
    ) -> ClaudeSession? {
        sessionsByShellProcessIdentifier[processIdentifier]
    }

    public func hasTranscript(for session: ClaudeSession) -> Bool {
        transcriptPathsThatExist.contains(session.transcriptPath)
    }
}
