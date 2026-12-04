import Foundation
@testable import Runtime
@testable import Tuning
@testable import Confirmations
@testable import SidebarModel
@testable import UIFontPreference
@testable import Shortcuts
@testable import AgentModel
@testable import AgentSessions
@testable import TabModel
@testable import TabController
@testable import Snapshots
@testable import Attention
@testable import Workspace

public struct SnapshotWriteRefused: Error {
    public init() {}
}

public final class InstrumentedSnapshotStore: SnapshotStoring {
    private let store: SnapshotStore

    public var refusesWrites = false

    public init(store: SnapshotStore) {
        self.store = store
    }

    public func listWindowSnapshots() -> [SnapshotReference] {
        store.listWindowSnapshots()
    }

    public func listTabSnapshots() -> [SnapshotReference] {
        store.listTabSnapshots()
    }

    public func readWindowSnapshot(id: UUID) throws -> WindowSnapshot {
        try store.readWindowSnapshot(id: id)
    }

    public func readTabSnapshot(id: UUID) throws -> TabSnapshot {
        try store.readTabSnapshot(id: id)
    }

    public func readWindowSnapshot(at reference: SnapshotReference) throws -> WindowSnapshot {
        try store.readWindowSnapshot(at: reference)
    }

    public func readTabSnapshot(at reference: SnapshotReference) throws -> TabSnapshot {
        try store.readTabSnapshot(at: reference)
    }

    public func writeWindowSnapshot(_ snapshot: WindowSnapshot) throws {
        guard !refusesWrites else { throw SnapshotWriteRefused() }
        try store.writeWindowSnapshot(snapshot)
    }

    public func writeTabSnapshot(_ snapshot: TabSnapshot) throws {
        guard !refusesWrites else { throw SnapshotWriteRefused() }
        try store.writeTabSnapshot(snapshot)
    }

    public func deleteSnapshot(at reference: SnapshotReference) throws {
        try store.deleteSnapshot(at: reference)
    }

    public func removeEmptyTabDirectories() {
        store.removeEmptyTabDirectories()
    }

    public func deleteLegacyContentSnapshots() {
        store.deleteLegacyContentSnapshots()
    }
}
