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

public final class LegacyFakeProcessTreeReader: ProcessTreeReading {
    public var descendantsByProcessIdentifier: [Int32: [Int32]] = [:]
    public var argumentsByProcessIdentifier: [Int32: [String]] = [:]
    public var openFilePathsByProcessIdentifier: [Int32: [String]] = [:]
    public var startDateByProcessIdentifier: [Int32: Date] = [:]

    public init() {}

    public func descendantProcessIdentifiers(of processIdentifier: Int32) -> [Int32] {
        descendantsByProcessIdentifier[processIdentifier] ?? []
    }

    public func arguments(ofProcessIdentifier processIdentifier: Int32) -> [String] {
        argumentsByProcessIdentifier[processIdentifier] ?? []
    }

    public func openFilePaths(ofProcessIdentifier processIdentifier: Int32) -> [String] {
        openFilePathsByProcessIdentifier[processIdentifier] ?? []
    }

    public func startDate(ofProcessIdentifier processIdentifier: Int32) -> Date? {
        startDateByProcessIdentifier[processIdentifier]
    }
}
