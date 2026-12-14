import Foundation
import AgentModel
import TabModel
import TabController
import AgentSessions

@MainActor
public final class TabRestorer {
    private let tabController: TabController
    private let store: SnapshotStoring
    private let agentSessionReader: AgentSessionReading

    public init(
        tabController: TabController,
        store: SnapshotStoring,
        agentSessionReader: AgentSessionReading
    ) {
        self.tabController = tabController
        self.store = store
        self.agentSessionReader = agentSessionReader
    }

    public func restoreWindow(windowSnapshotId: UUID) throws {
        let window = try store.readWindowSnapshot(id: windowSnapshotId)
        for tabSnapshotId in window.tabSnapshotIds {
            try restoreTab(tabSnapshotId: tabSnapshotId)
        }
    }

    @discardableResult
    public func restoreTab(tabSnapshotId: UUID) throws -> TerminalTab {
        let tabSnapshot = try store.readTabSnapshot(id: tabSnapshotId)
        let resumableSession = tabSnapshot.agentSession.flatMap {
            agentSessionReader.hasTranscript(for: $0) ? $0 : nil
        }

        let tab = tabController.appendRestoredTab(
            id: tabSnapshot.tabId,
            title: tabSnapshot.name,
            directory: tabSnapshot.workingDirectory,
            lastActiveAt: tabSnapshot.lastActiveAt
        )
        if let resumableSession {
            tab.resumableAgentSession = resumableSession
            tab.isAwaitingFirstVisit = true
            tab.session.sendLine(resumableSession.resumeCommand)
        } else if let unresumableSession = tabSnapshot.agentSession {
            tab.session.sendLine("echo \"\(missingTranscriptNotice(for: unresumableSession, in: tabSnapshot))\"")
        }
        return tab
    }

    private func missingTranscriptNotice(for session: AgentSession, in tabSnapshot: TabSnapshot) -> String {
        if tabSnapshot.agentSessionNeverWroteTranscript {
            return "The \(session.displayName) session in this tab had no messages, so \(session.displayName) never wrote a transcript to resume."
        } else {
            return "The \(session.displayName) session in this tab is gone — its transcript no longer exists."
        }
    }
}
