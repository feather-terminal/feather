import Foundation
import Tuning

public final class SnapshotCollector: Sendable {
    private let store: any SnapshotStoring

    public init(store: any SnapshotStoring) {
        self.store = store
    }

    public static func expiryDate(forSnapshotsAt now: Date) -> Date {
        now.addingTimeInterval(-Tuning.snapshotRetention)
    }

    public func collect(removingSnapshotsCreatedBefore expiryDate: Date) {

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
