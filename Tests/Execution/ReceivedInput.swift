import Foundation

public struct ReceivedInput {
    private let directory: URL
    private let readyPath: String
    private let outputPath: String

    public init() throws {
        directory = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("feather-shift-return-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        readyPath = directory.appendingPathComponent("ready").path
        outputPath = directory.appendingPathComponent("input").path
    }

    public var recordingCommand: String {
        "touch '\(readyPath)'; head -c 2 > '\(outputPath)'"
    }

    public func waitUntilReady() async throws {
        try await waitForFile(atPath: readyPath)
    }

    public func bytes() async throws -> [UInt8] {
        try await waitForFile(atPath: outputPath, minimumSize: 2)
        return [UInt8](try Data(contentsOf: URL(fileURLWithPath: outputPath)))
    }

    private func waitForFile(atPath path: String, minimumSize: Int = 0) async throws {
        for _ in 0..<200 {
            let attributes = try? FileManager.default.attributesOfItem(atPath: path)
            if let size = attributes?[.size] as? Int, size >= minimumSize {
                return
            }
            try await Task.sleep(nanoseconds: 25_000_000)
        }
        throw ReceivedInputTimeout(path: path)
    }
}

public struct ReceivedInputTimeout: Error {
    public let path: String
}
