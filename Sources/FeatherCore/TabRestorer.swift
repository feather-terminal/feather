import Foundation

public final class TabRestorer {
    private static let separatorLine = "———— restored by Feather ————"

    private let tabController: TabController
    private let store: SnapshotStoring
    private let agentSessionReader: AgentSessionReading
    private let clock: Clock

    public init(
        tabController: TabController,
        store: SnapshotStoring,
        agentSessionReader: AgentSessionReading,
        clock: Clock
    ) {
        self.tabController = tabController
        self.store = store
        self.agentSessionReader = agentSessionReader
        self.clock = clock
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
        let content = try store.readContentSnapshot(id: tabSnapshot.contentSnapshotId)
        let resumableSession = tabSnapshot.agentSession.flatMap {
            agentSessionReader.hasTranscript(for: $0) ? $0 : nil
        }

        let tab = tabController.appendRestoredTab(
            id: tabSnapshot.tabId,
            title: tabSnapshot.name,
            directory: tabSnapshot.workingDirectory,
            replayedHistory: replayedHistory(
                of: content.terminalHistory,
                agentSession: tabSnapshot.agentSession,
                isResumable: resumableSession != nil
            ),
            lastActiveAt: tabSnapshot.lastActiveAt
        )
        if let resumableSession {
            tab.resumableAgentSession = resumableSession
            tab.isAwaitingFirstVisit = true
            tab.session.sendLine(resumableSession.resumeCommand)
        }
        tab.lastContentSnapshotId = tabSnapshot.contentSnapshotId
        tab.lastContentSnapshotAt = clock.now()
        return tab
    }

    private func replayedHistory(
        of terminalHistory: String,
        agentSession: AgentSession?,
        isResumable: Bool
    ) -> String {
        var lines = [TerminalHistory.convertingNewlinesForReplay(terminalHistory), Self.separatorLine]
        if let agentSession, !isResumable {
            lines.append("The \(agentSession.displayName) session in this tab is gone — its transcript no longer exists.")
        }
        return lines.joined(separator: "\r\n") + "\r\n"
    }
}
