import Foundation
import Tuning
import Confirmations

@MainActor
public final class SessionBrowserPresenter {
    private let store: SnapshotStoring
    private let restorer: TabRestorer
    private let failurePresenter: FailurePresenting

    private var windowReferencesNewestFirst: [SnapshotReference] = []
    private var consumedWindowCount = 0
    private var dedupeKeysOfSessionsAlreadySeen: Set<String> = []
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
        consumedWindowCount < windowReferencesNewestFirst.count
    }

    public func loadSessions() {
        windowReferencesNewestFirst = store.listWindowSnapshots()
        consumedWindowCount = 0
        dedupeKeysOfSessionsAlreadySeen = []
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
        while addedCount < Tuning.windowSnapshotPageSize, consumedWindowCount < windowReferencesNewestFirst.count {
            let reference = windowReferencesNewestFirst[consumedWindowCount]
            consumedWindowCount += 1
            guard let window = try? store.readWindowSnapshot(at: reference) else { continue }
            for tabId in window.tabSnapshotIds {
                guard let tab = try? store.readTabSnapshot(id: tabId),
                      let agentSession = tab.agentSession,
                      dedupeKeysOfSessionsAlreadySeen.insert(agentSession.dedupeKey).inserted
                else { continue }
                loadedSessions.append(tab)
                addedCount += 1
            }
        }
    }
}
