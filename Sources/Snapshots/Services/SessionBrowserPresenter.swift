import Foundation
import Tuning
import Confirmations

public final class SessionBrowserPresenter {
    private let store: SnapshotStoring
    private let restorer: TabRestorer
    private let failurePresenter: FailurePresenting

    private var windowReferences: [SnapshotReference] = []
    private var consumedWindowCount = 0
    private var seenDedupeKeys: Set<String> = []
    private var loadedSessions: [TabSnapshot] = []
    private var selectedIndex: Int?

    public var onRowsChanged: (() -> Void)?

    public init(store: SnapshotStoring, restorer: TabRestorer, failurePresenter: FailurePresenting) {
        self.store = store
        self.restorer = restorer
        self.failurePresenter = failurePresenter
    }

    public var sessionRows: [AgentSessionRowState] {
        loadedSessions.enumerated().map { index, snapshot in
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

    public var canLoadMoreSessions: Bool {
        consumedWindowCount < windowReferences.count
    }

    /// Window snapshots are already newest-first, and a session's most recent recording is
    /// whichever window snapshot referencing it was taken last — so walking windows newest-first
    /// and keeping only the first (i.e. newest) sighting of each session id naturally yields
    /// sessions most-recently-active first, without decoding every tab snapshot up front.
    public func loadSessions() {
        windowReferences = store.listWindowSnapshots()
        consumedWindowCount = 0
        seenDedupeKeys = []
        loadedSessions = []
        selectedIndex = nil
        appendNextPageOfSessions()
    }

    public func loadMoreSessions() {
        guard canLoadMoreSessions else { return }
        appendNextPageOfSessions()
        onRowsChanged?()
    }

    public func selectSession(at index: Int) {
        guard loadedSessions.indices.contains(index) else { return }
        selectedIndex = index
        onRowsChanged?()
    }

    public func restoreSelectedSession() {
        guard let selectedIndex, loadedSessions.indices.contains(selectedIndex) else { return }
        do {
            try restorer.restoreTab(tabSnapshotId: loadedSessions[selectedIndex].id)
        } catch {
            failurePresenter.reportFailure(
                message: "Could not restore the session.",
                detail: "\(error)"
            )
        }
    }

    private func appendNextPageOfSessions() {
        var addedCount = 0
        while addedCount < Tuning.windowSnapshotPageSize, consumedWindowCount < windowReferences.count {
            let reference = windowReferences[consumedWindowCount]
            consumedWindowCount += 1
            guard let window = try? store.readWindowSnapshot(at: reference) else { continue }
            for tabId in window.tabSnapshotIds {
                guard let tab = try? store.readTabSnapshot(id: tabId),
                      let agentSession = tab.agentSession,
                      seenDedupeKeys.insert(agentSession.dedupeKey).inserted
                else { continue }
                loadedSessions.append(tab)
                addedCount += 1
            }
        }
    }
}
