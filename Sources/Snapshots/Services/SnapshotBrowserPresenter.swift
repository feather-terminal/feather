import Foundation
import Tuning
import Confirmations

@MainActor
public final class SnapshotBrowserPresenter {
    private let store: SnapshotStoring
    private let restorer: TabRestorer
    private let failurePresenter: FailurePresenting

    private var windowSnapshotReferences: [SnapshotReference] = []
    private var windowSnapshots: [WindowSnapshot] = []
    private var tabSnapshots: [TabSnapshot] = []
    private var loadedWindowSnapshotCount = 0
    private var selectedWindowIndex: Int?
    private var selectedTabIndex: Int?

    public var onRowsChanged: (() -> Void)?

    public init(store: SnapshotStoring, restorer: TabRestorer, failurePresenter: FailurePresenting) {
        self.store = store
        self.restorer = restorer
        self.failurePresenter = failurePresenter
    }

    public var windowRows: [WindowSnapshotRowState] {
        windowSnapshots.enumerated().map { index, snapshot in
            WindowSnapshotRowState(
                id: snapshot.id,
                createdAt: snapshot.createdAt,
                tabCount: snapshot.tabSnapshotIds.count,
                isSelected: index == selectedWindowIndex
            )
        }
    }

    public var tabRows: [TabSnapshotRowState] {
        tabSnapshots.enumerated().map { index, snapshot in
            TabSnapshotRowState(
                id: snapshot.id,
                name: snapshot.name,
                agentDisplayName: snapshot.agentSession?.displayName ?? "—",
                createdAt: snapshot.createdAt,
                lastActiveAt: snapshot.lastActiveAt,
                isSelected: index == selectedTabIndex
            )
        }
    }

    public var canLoadMoreWindowSnapshots: Bool {
        loadedWindowSnapshotCount < windowSnapshotReferences.count
    }

    public func loadWindowSnapshots() {
        windowSnapshotReferences = store.listWindowSnapshots()
        windowSnapshots = []
        loadedWindowSnapshotCount = 0
        selectedWindowIndex = nil
        appendNextPageOfWindowSnapshots()
        loadTabSnapshotsOfSelectedWindow()
    }

    public func loadMoreWindowSnapshots() {
        guard canLoadMoreWindowSnapshots else { return }
        appendNextPageOfWindowSnapshots()
        onRowsChanged?()
    }

    private func appendNextPageOfWindowSnapshots() {
        let page = windowSnapshotReferences
            .dropFirst(loadedWindowSnapshotCount)
            .prefix(Tuning.windowSnapshotPageSize)
        loadedWindowSnapshotCount += page.count
        windowSnapshots += page.compactMap { try? store.readWindowSnapshot(at: $0) }
    }

    public func selectWindowSnapshot(at index: Int) {
        guard windowSnapshots.indices.contains(index) else { return }
        selectedWindowIndex = index
        loadTabSnapshotsOfSelectedWindow()
    }

    public func selectTabSnapshot(at index: Int) {
        guard tabSnapshots.indices.contains(index) else { return }
        selectedTabIndex = index
        onRowsChanged?()
    }

    public func restoreSelectedWindow() {
        guard selectedWindowIndex != nil else { return }
        restore(tabSnapshotIds: tabSnapshots.map(\.id))
    }

    private func restore(tabSnapshotIds: [UUID]) {
        do {
            for tabSnapshotId in tabSnapshotIds {
                try restorer.restoreTab(tabSnapshotId: tabSnapshotId)
            }
        } catch {
            failurePresenter.reportFailure(
                message: "Could not restore the snapshot.",
                detail: "\(error)"
            )
        }
    }

    private func loadTabSnapshotsOfSelectedWindow() {
        let selected = selectedWindowIndex.flatMap { windowSnapshots.indices.contains($0) ? windowSnapshots[$0] : nil }
        tabSnapshots = (selected?.tabSnapshotIds ?? []).compactMap { try? store.readTabSnapshot(id: $0) }
        selectedTabIndex = nil
        onRowsChanged?()
    }
}
