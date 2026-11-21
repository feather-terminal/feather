import Foundation

public final class SnapshotCollector {
    private let store: SnapshotStoring
    private let clock: Clock

    public init(store: SnapshotStoring, clock: Clock) {
        self.store = store
        self.clock = clock
    }

    public func collect() {
        let expiryDate = clock.now().addingTimeInterval(-Tuning.snapshotRetention)
        var hasDeletedSnapshot = false

        let survivingWindowSnapshots = store.listWindowSnapshots().filter { reference in
            guard reference.createdAt < expiryDate else { return true }
            try? store.deleteSnapshot(at: reference)
            hasDeletedSnapshot = true
            return false
        }

        let referencedTabSnapshotIds = Set(survivingWindowSnapshots.flatMap { reference in
            (try? store.readWindowSnapshot(at: reference))?.tabSnapshotIds ?? []
        })

        let survivingTabSnapshots = store.listTabSnapshots().filter { reference in
            guard reference.createdAt < expiryDate, !referencedTabSnapshotIds.contains(reference.id) else {
                return true
            }
            try? store.deleteSnapshot(at: reference)
            hasDeletedSnapshot = true
            return false
        }

        guard hasDeletedSnapshot else {
            store.removeEmptyTabDirectories()
            return
        }

        var referencedContentSnapshotIds: Set<UUID> = []
        var hasUnreadableTabSnapshot = false
        for reference in survivingTabSnapshots {
            guard let snapshot = try? store.readTabSnapshot(at: reference) else {
                hasUnreadableTabSnapshot = true
                continue
            }
            referencedContentSnapshotIds.insert(snapshot.contentSnapshotId)
        }

        if !hasUnreadableTabSnapshot {
            for reference in store.listContentSnapshots()
            where !referencedContentSnapshotIds.contains(reference.id) {
                try? store.deleteSnapshot(at: reference)
            }
        }

        store.removeEmptyTabDirectories()
    }
}
