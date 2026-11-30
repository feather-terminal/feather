import Foundation

public struct AgentSessionRowState: Equatable {
    public let tabSnapshotId: UUID
    public let name: String
    public let agentDisplayName: String
    public let workingDirectory: String
    public let lastActiveAt: Date?
    public let isSelected: Bool
}

public final class SessionBrowserPresenter {
    private let store: SnapshotStoring
    private let restorer: TabRestorer
    private let failurePresenter: FailurePresenting

    private var snapshots: [TabSnapshot] = []
    private var selectedIndex = 0

    public var onRowsChanged: (() -> Void)?

    public init(store: SnapshotStoring, restorer: TabRestorer, failurePresenter: FailurePresenting) {
        self.store = store
        self.restorer = restorer
        self.failurePresenter = failurePresenter
    }

    public var sessionRows: [AgentSessionRowState] {
        snapshots.enumerated().map { index, snapshot in
            AgentSessionRowState(
                tabSnapshotId: snapshot.id,
                name: snapshot.name,
                agentDisplayName: snapshot.agentSession?.displayName ?? "—",
                workingDirectory: snapshot.workingDirectory,
                lastActiveAt: snapshot.lastActiveAt,
                isSelected: index == selectedIndex
            )
        }
    }

    public func loadSessions() {
        let allWithAgents = store.listTabSnapshots()
            .compactMap { try? store.readTabSnapshot(at: $0) }
            .filter { $0.agentSession != nil }

        let mostRecentByKey = Dictionary(grouping: allWithAgents) { $0.agentSession!.dedupeKey }
            .values
            .compactMap { group in group.max { recency(of: $0) < recency(of: $1) } }

        snapshots = mostRecentByKey.sorted { recency(of: $0) > recency(of: $1) }
        selectedIndex = 0
        onRowsChanged?()
    }

    public func selectSession(at index: Int) {
        guard snapshots.indices.contains(index) else { return }
        selectedIndex = index
        onRowsChanged?()
    }

    public func restoreSelectedSession() {
        guard snapshots.indices.contains(selectedIndex) else { return }
        do {
            try restorer.restoreTab(tabSnapshotId: snapshots[selectedIndex].id)
        } catch {
            failurePresenter.reportFailure(
                message: "Could not restore the session.",
                detail: "\(error)"
            )
        }
    }

    private func recency(of snapshot: TabSnapshot) -> Date {
        snapshot.lastActiveAt ?? snapshot.createdAt
    }
}
