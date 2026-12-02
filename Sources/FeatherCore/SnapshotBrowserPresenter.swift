import Foundation

public struct WindowSnapshotRowState: Equatable {
    public let id: UUID
    public let createdAt: Date
    public let tabCount: Int
    public let isSelected: Bool
}

public struct TabSnapshotRowState: Equatable {
    public let id: UUID
    public let name: String
    public let agentDisplayName: String
    public let createdAt: Date
    public let lastActiveAt: Date?
    public let isSelected: Bool
}

public final class SnapshotBrowserPresenter {
    private let store: SnapshotStoring
    private let restorer: TabRestorer
    private let failurePresenter: FailurePresenting

    private var windowSnapshotReferences: [SnapshotReference] = []
    private var windowSnapshots: [WindowSnapshot] = []
    private var tabSnapshots: [TabSnapshot] = []
    private var loadedWindowSnapshotCount = 0
    private var selectedWindowIndex = 0
    private var selectedTabIndex = 0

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
        selectedWindowIndex = 0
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

    public func restoreSelectedTab() {
        guard tabSnapshots.indices.contains(selectedTabIndex) else { return }
        restore(tabSnapshotIds: [tabSnapshots[selectedTabIndex].id])
    }

    public func restoreSelectedWindow() {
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
        let selected = windowSnapshots.indices.contains(selectedWindowIndex)
            ? windowSnapshots[selectedWindowIndex]
            : nil
        tabSnapshots = (selected?.tabSnapshotIds ?? []).compactMap { try? store.readTabSnapshot(id: $0) }
        selectedTabIndex = 0
        onRowsChanged?()
    }
}
