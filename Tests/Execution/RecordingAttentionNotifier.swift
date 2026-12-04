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

final class RecordingAttentionNotifier: AttentionNotifier {
    struct PostedNotification {
        let title: String
        let body: String
    }

    private(set) var postedNotifications: [PostedNotification] = []

    func postAttention(title: String, body: String, tabId: UUID) {
        postedNotifications.append(PostedNotification(title: title, body: body))
    }
}

final class ImmediateBackgroundRunner: BackgroundRunning {
    func run(_ work: @escaping () -> Void) {
        work()
    }
}

final class NullClaudeSessionReader: ClaudeSessionReading {
    func readClaudeSession(belowShellProcessIdentifier processIdentifier: Int32, workingDirectory: String) -> ClaudeSession? {
        nil
    }

    func hasTranscript(for session: ClaudeSession) -> Bool {
        false
    }
}

final class NullCodexSessionReader: CodexSessionReading {
    func readCodexSession(belowShellProcessIdentifier processIdentifier: Int32, workingDirectory: String) -> CodexSession? {
        nil
    }

    func hasTranscript(for session: CodexSession) -> Bool {
        false
    }
}
