import Foundation

private struct RecordedContentSnapshot {
    let id: UUID
    let createdAt: Date
}

public final class SnapshotRecorder {
    private let store: SnapshotStoring
    private let clock: Clock
    private let identifierGenerator: IdentifierGenerator
    private let agentSessionReader: AgentSessionReading

    public init(
        store: SnapshotStoring,
        clock: Clock,
        identifierGenerator: IdentifierGenerator,
        agentSessionReader: AgentSessionReading
    ) {
        self.store = store
        self.clock = clock
        self.identifierGenerator = identifierGenerator
        self.agentSessionReader = agentSessionReader
    }

    @discardableResult
    public func recordTab(_ tab: TerminalTab) throws -> TabSnapshot {
        let content = try recordContentIfChanged(of: tab)
        let workingDirectory = tab.workingDirectory ?? ""
        let agentSession = readResumableAgentSession(of: tab, workingDirectory: workingDirectory)
        let snapshot = TabSnapshot(
            id: identifierGenerator.nextIdentifier(),
            tabId: tab.id,
            name: tab.title,
            createdAt: clock.now(),
            lastActiveAt: tab.lastActivityAt,
            contentSnapshotId: content.id,
            workingDirectory: workingDirectory,
            claudeSession: agentSession?.claudeSession,
            codexSession: agentSession?.codexSession
        )
        try store.writeTabSnapshot(snapshot)
        try verify(snapshot)
        return snapshot
    }

    @discardableResult
    public func recordWindow(of tabs: [TerminalTab]) throws -> WindowSnapshot {
        let tabSnapshots = try tabs.map { try recordTab($0) }
        let snapshot = WindowSnapshot(
            id: identifierGenerator.nextIdentifier(),
            createdAt: clock.now(),
            tabSnapshotIds: tabSnapshots.map(\.id)
        )
        try store.writeWindowSnapshot(snapshot)
        _ = try store.readWindowSnapshot(id: snapshot.id)
        return snapshot
    }

    private func recordContentIfChanged(of tab: TerminalTab) throws -> RecordedContentSnapshot {
        if let lastContentSnapshotId = tab.lastContentSnapshotId,
           let lastContentSnapshotAt = tab.lastContentSnapshotAt,
           !tab.hasChangedSinceLastContentSnapshot {
            return RecordedContentSnapshot(id: lastContentSnapshotId, createdAt: lastContentSnapshotAt)
        }
        let snapshot = TabContentSnapshot(
            id: identifierGenerator.nextIdentifier(),
            tabId: tab.id,
            createdAt: clock.now(),
            terminalHistory: TerminalHistory.ansiText(of: tab.session.readHistory())
        )
        try store.writeContentSnapshot(snapshot)
        tab.lastContentSnapshotId = snapshot.id
        tab.lastContentSnapshotAt = snapshot.createdAt
        return RecordedContentSnapshot(id: snapshot.id, createdAt: snapshot.createdAt)
    }

    private func readResumableAgentSession(of tab: TerminalTab, workingDirectory: String) -> AgentSession? {
        guard let running = agentSessionReader.readAgentSession(
            belowShellProcessIdentifier: tab.session.shellProcessIdentifier,
            workingDirectory: workingDirectory
        ) else { return nil }
        guard agentSessionReader.hasTranscript(for: running) else {
            return previousSession(of: tab, for: running) ?? running
        }
        tab.resumableAgentSession = running
        return running
    }

    private func previousSession(of tab: TerminalTab, for running: AgentSession) -> AgentSession? {
        guard let previous = tab.resumableAgentSession else { return nil }
        switch (previous, running) {
        case (.claude, .claude), (.codex, .codex): return previous
        default: return nil
        }
    }

    private func verify(_ snapshot: TabSnapshot) throws {
        _ = try store.readTabSnapshot(id: snapshot.id)
    }
}
