import Foundation
import Runtime
import Tuning

public final class SnapshotCollector {
    private let store: SnapshotStoring
    private let clock: Clock

    public init(store: SnapshotStoring, clock: Clock) {
        self.store = store
        self.clock = clock
    }

    public func collect() {
        let expiryDate = clock.now().addingTimeInterval(-Tuning.snapshotRetention)

        let survivingWindowSnapshots = store.listWindowSnapshots().filter { reference in
            guard reference.createdAt < expiryDate else { return true }
            try? store.deleteSnapshot(at: reference)
            return false
        }

        let referencedTabSnapshotIds = Set(survivingWindowSnapshots.flatMap { reference in
            (try? store.readWindowSnapshot(at: reference))?.tabSnapshotIds ?? []
        })

        for reference in store.listTabSnapshots()
        where reference.createdAt < expiryDate && !referencedTabSnapshotIds.contains(reference.id) {
            try? store.deleteSnapshot(at: reference)
        }

        store.removeEmptyTabDirectories()
    }
}
