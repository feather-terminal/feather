import Foundation
@testable import FeatherCore

final class FakeProcessTreeReader: ProcessTreeReading {
    var descendantsByProcessIdentifier: [Int32: [Int32]] = [:]
    var argumentsByProcessIdentifier: [Int32: [String]] = [:]
    var openFilePathsByProcessIdentifier: [Int32: [String]] = [:]
    var startDateByProcessIdentifier: [Int32: Date] = [:]

    func descendantProcessIdentifiers(of processIdentifier: Int32) -> [Int32] {
        descendantsByProcessIdentifier[processIdentifier] ?? []
    }

    func arguments(ofProcessIdentifier processIdentifier: Int32) -> [String] {
        argumentsByProcessIdentifier[processIdentifier] ?? []
    }

    func openFilePaths(ofProcessIdentifier processIdentifier: Int32) -> [String] {
        openFilePathsByProcessIdentifier[processIdentifier] ?? []
    }

    func startDate(ofProcessIdentifier processIdentifier: Int32) -> Date? {
        startDateByProcessIdentifier[processIdentifier]
    }
}
