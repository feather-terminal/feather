import Foundation

public enum SnapshotStoreError: Error, Equatable {
    case snapshotNotFound(UUID)
    case snapshotUnreadable(UUID)
}

private enum SnapshotCategory: CaseIterable {
    case window
    case tab
}

public protocol SnapshotStoring: AnyObject {
    func listWindowSnapshots() -> [SnapshotReference]
    func listTabSnapshots() -> [SnapshotReference]

    func readWindowSnapshot(id: UUID) throws -> WindowSnapshot
    func readTabSnapshot(id: UUID) throws -> TabSnapshot

    func readWindowSnapshot(at reference: SnapshotReference) throws -> WindowSnapshot
    func readTabSnapshot(at reference: SnapshotReference) throws -> TabSnapshot

    func writeWindowSnapshot(_ snapshot: WindowSnapshot) throws
    func writeTabSnapshot(_ snapshot: TabSnapshot) throws

    func deleteSnapshot(at reference: SnapshotReference) throws
    func removeEmptyTabDirectories()
    func deleteLegacyContentSnapshots()
}

public final class SnapshotStore: SnapshotStoring {
    private static let windowSnapshotsDirectoryName = "window_snapshots"
    private static let tabSnapshotsDirectoryName = "tab_snapshots"
    private static let legacyContentSnapshotsDirectoryName = "tab_content_snapshots"
    private static let snapshotPathExtension = "json"

    private let rootDirectory: URL
    private let fileNameFormatter: DateFormatter
    private let fieldFormatter: DateFormatter
    private let fileManager = FileManager.default
    private let lock = NSRecursiveLock()
    private var indexes: [SnapshotCategory: [UUID: SnapshotReference]] = [:]
    private lazy var encoder: JSONEncoder = makeEncoder()
    private lazy var decoder: JSONDecoder = makeDecoder()

    public init(rootDirectory: URL, timeZone: TimeZone) {
        self.rootDirectory = rootDirectory
        fileNameFormatter = Self.makeFormatter(format: "yyyy-MM-dd'T'HH-mm-ssZZZ", timeZone: timeZone)
        fieldFormatter = Self.makeFormatter(format: "yyyy-MM-dd'T'HH:mm:ssZZZZZ", timeZone: timeZone)
    }

    private static func makeFormatter(format: String, timeZone: TimeZone) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = timeZone
        return formatter
    }

    private var windowSnapshotsDirectory: URL {
        rootDirectory.appendingPathComponent(Self.windowSnapshotsDirectoryName)
    }

    private var tabSnapshotsDirectory: URL {
        rootDirectory.appendingPathComponent(Self.tabSnapshotsDirectoryName)
    }

    private var legacyContentSnapshotsDirectory: URL {
        rootDirectory.appendingPathComponent(Self.legacyContentSnapshotsDirectoryName)
    }

    public func listWindowSnapshots() -> [SnapshotReference] {
        locked {
            references(of: .window).values.sorted { first, second in
                first.createdAt == second.createdAt
                    ? first.fileURL.path < second.fileURL.path
                    : first.createdAt > second.createdAt
            }
        }
    }

    public func listTabSnapshots() -> [SnapshotReference] {
        locked { inFileOrder(references(of: .tab)) }
    }

    public func readWindowSnapshot(id: UUID) throws -> WindowSnapshot {
        try locked { try decode(at: try resolve(.window, id: id), id: id) }
    }

    public func readTabSnapshot(id: UUID) throws -> TabSnapshot {
        try locked { try decode(at: try resolve(.tab, id: id), id: id) }
    }

    public func readWindowSnapshot(at reference: SnapshotReference) throws -> WindowSnapshot {
        try locked { try decode(at: reference, id: reference.id) }
    }

    public func readTabSnapshot(at reference: SnapshotReference) throws -> TabSnapshot {
        try locked { try decode(at: reference, id: reference.id) }
    }

    public func writeWindowSnapshot(_ snapshot: WindowSnapshot) throws {
        try locked {
            let url = try write(
                snapshot,
                to: windowSnapshotsDirectory,
                fileName: fileName(id: snapshot.id, createdAt: snapshot.createdAt)
            )
            addToIndex(
                SnapshotReference(id: snapshot.id, tabId: nil, createdAt: snapshot.createdAt, fileURL: url),
                in: .window
            )
        }
    }

    public func writeTabSnapshot(_ snapshot: TabSnapshot) throws {
        try locked {
            let url = try write(
                snapshot,
                to: tabSnapshotsDirectory.appendingPathComponent(snapshot.tabId.uuidString),
                fileName: fileName(id: snapshot.id, createdAt: snapshot.createdAt)
            )
            addToIndex(
                SnapshotReference(
                    id: snapshot.id,
                    tabId: snapshot.tabId,
                    createdAt: snapshot.createdAt,
                    fileURL: url
                ),
                in: .tab
            )
        }
    }

    public func deleteSnapshot(at reference: SnapshotReference) throws {
        try locked {
            try fileManager.removeItem(at: reference.fileURL)
            for category in SnapshotCategory.allCases
            where indexes[category]?[reference.id]?.fileURL == reference.fileURL {
                indexes[category]?.removeValue(forKey: reference.id)
            }
        }
    }

    public func removeEmptyTabDirectories() {
        locked {
            for directory in childDirectories(of: tabSnapshotsDirectory) where childURLs(of: directory).isEmpty {
                try? fileManager.removeItem(at: directory)
            }
        }
    }

    public func deleteLegacyContentSnapshots() {
        locked {
            try? fileManager.removeItem(at: legacyContentSnapshotsDirectory)
        }
    }

    private func resolve(_ category: SnapshotCategory, id: UUID) throws -> SnapshotReference {
        if let reference = references(of: category)[id],
           fileManager.fileExists(atPath: reference.fileURL.path) {
            return reference
        }
        rebuildIndex(of: category)
        guard let reference = indexes[category]?[id] else {
            throw SnapshotStoreError.snapshotNotFound(id)
        }
        return reference
    }

    private func decode<Snapshot: Decodable>(at reference: SnapshotReference, id: UUID) throws -> Snapshot {
        guard let data = fileManager.contents(atPath: reference.fileURL.path),
              let snapshot = try? decoder.decode(Snapshot.self, from: data) else {
            throw SnapshotStoreError.snapshotUnreadable(id)
        }
        return snapshot
    }

    private func references(of category: SnapshotCategory) -> [UUID: SnapshotReference] {
        if let existing = indexes[category] { return existing }
        rebuildIndex(of: category)
        return indexes[category] ?? [:]
    }

    private func rebuildIndex(of category: SnapshotCategory) {
        indexes[category] = Dictionary(
            scan(category).map { ($0.id, $0) },
            uniquingKeysWith: { first, _ in first }
        )
    }

    private func addToIndex(_ reference: SnapshotReference, in category: SnapshotCategory) {
        guard indexes[category] != nil else { return }
        indexes[category]?[reference.id] = reference
    }

    private func scan(_ category: SnapshotCategory) -> [SnapshotReference] {
        switch category {
        case .window:
            return referencesInFlatDirectory(windowSnapshotsDirectory)
        case .tab:
            return referencesInTabDirectories(
                tabSnapshotsDirectory,
                pathExtensions: [Self.snapshotPathExtension]
            )
        }
    }

    private func inFileOrder(_ references: [UUID: SnapshotReference]) -> [SnapshotReference] {
        references.values.sorted { $0.fileURL.path < $1.fileURL.path }
    }

    private func locked<Value>(_ work: () throws -> Value) rethrows -> Value {
        lock.lock()
        defer { lock.unlock() }
        return try work()
    }

    @discardableResult
    private func write<Snapshot: Encodable>(
        _ snapshot: Snapshot,
        to directory: URL,
        fileName: String
    ) throws -> URL {
        try writeData(try encoder.encode(snapshot), to: directory, fileName: fileName)
    }

    @discardableResult
    private func writeData(_ data: Data, to directory: URL, fileName: String) throws -> URL {
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = directory.appendingPathComponent(fileName)
        try data.write(to: url, options: .withoutOverwriting)
        return url
    }

    private func makeEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .formatted(fieldFormatter)
        return encoder
    }

    private func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .formatted(fieldFormatter)
        return decoder
    }

    private func fileName(id: UUID, createdAt: Date) -> String {
        "\(id.uuidString)_\(fileNameFormatter.string(from: createdAt)).\(Self.snapshotPathExtension)"
    }

    private func referencesInFlatDirectory(_ directory: URL) -> [SnapshotReference] {
        childFiles(of: directory, pathExtensions: [Self.snapshotPathExtension])
            .compactMap { reference(at: $0, tabId: nil) }
    }

    private func referencesInTabDirectories(
        _ parent: URL,
        pathExtensions: [String]
    ) -> [SnapshotReference] {
        childDirectories(of: parent).flatMap { directory -> [SnapshotReference] in
            let tabId = UUID(uuidString: directory.lastPathComponent)
            return childFiles(of: directory, pathExtensions: pathExtensions)
                .compactMap { reference(at: $0, tabId: tabId) }
        }
    }

    private func reference(at url: URL, tabId: UUID?) -> SnapshotReference? {
        let name = url.deletingPathExtension().lastPathComponent
        let parts = name.split(separator: "_", maxSplits: 1)
        guard parts.count == 2,
              let id = UUID(uuidString: String(parts[0])),
              let createdAt = fileNameFormatter.date(from: String(parts[1])) else { return nil }
        return SnapshotReference(id: id, tabId: tabId, createdAt: createdAt, fileURL: url)
    }

    private func childFiles(of directory: URL, pathExtensions: [String]) -> [URL] {
        childURLs(of: directory).filter { pathExtensions.contains($0.pathExtension) }
    }

    private func childDirectories(of directory: URL) -> [URL] {
        childURLs(of: directory).filter { url in
            (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true
        }
    }

    private func childURLs(of directory: URL) -> [URL] {
        let contents = try? fileManager.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]
        )
        return (contents ?? []).sorted { $0.lastPathComponent < $1.lastPathComponent }
    }
}
