import Foundation
@testable import FeatherCore

struct SnapshotWriteRefused: Error {}

final class InstrumentedSnapshotStore: SnapshotStoring {
    private let store: SnapshotStore

    var refusesWrites = false

    init(store: SnapshotStore) {
        self.store = store
    }

    func listWindowSnapshots() -> [SnapshotReference] {
        store.listWindowSnapshots()
    }

    func listTabSnapshots() -> [SnapshotReference] {
        store.listTabSnapshots()
    }

    func readWindowSnapshot(id: UUID) throws -> WindowSnapshot {
        try store.readWindowSnapshot(id: id)
    }

    func readTabSnapshot(id: UUID) throws -> TabSnapshot {
        try store.readTabSnapshot(id: id)
    }

    func readWindowSnapshot(at reference: SnapshotReference) throws -> WindowSnapshot {
        try store.readWindowSnapshot(at: reference)
    }

    func readTabSnapshot(at reference: SnapshotReference) throws -> TabSnapshot {
        try store.readTabSnapshot(at: reference)
    }

    func writeWindowSnapshot(_ snapshot: WindowSnapshot) throws {
        guard !refusesWrites else { throw SnapshotWriteRefused() }
        try store.writeWindowSnapshot(snapshot)
    }

    func writeTabSnapshot(_ snapshot: TabSnapshot) throws {
        guard !refusesWrites else { throw SnapshotWriteRefused() }
        try store.writeTabSnapshot(snapshot)
    }

    func deleteSnapshot(at reference: SnapshotReference) throws {
        try store.deleteSnapshot(at: reference)
    }

    func removeEmptyTabDirectories() {
        store.removeEmptyTabDirectories()
    }

    func deleteLegacyContentSnapshots() {
        store.deleteLegacyContentSnapshots()
    }
}
