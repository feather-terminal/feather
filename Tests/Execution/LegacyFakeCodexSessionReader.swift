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

public final class LegacyFakeCodexSessionReader: CodexSessionReading {
    public init() {}

    public var sessionsByShellProcessIdentifier: [Int32: CodexSession] = [:]
    public var transcriptPathsThatExist: Set<String> = []

    public func readCodexSession(belowShellProcessIdentifier processIdentifier: Int32, workingDirectory: String) -> CodexSession? {
        sessionsByShellProcessIdentifier[processIdentifier]
    }

    public func hasTranscript(for session: CodexSession) -> Bool {
        transcriptPathsThatExist.contains(session.transcriptPath)
    }
}
