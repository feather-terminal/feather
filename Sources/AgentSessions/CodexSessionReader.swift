import Foundation
import AgentModel

public protocol CodexSessionReading {
    func readCodexSession(belowShellProcessIdentifier processIdentifier: Int32, workingDirectory: String) -> CodexSession?
    func hasTranscript(for session: CodexSession) -> Bool
}

public final class CodexSessionReader: CodexSessionReading {
    private enum RecordType: String, Decodable {
        case sessionMetadata = "session_meta"
    }

    private enum SessionSource: String, Decodable {
        case commandLine = "cli"
        case editor = "vscode"
    }

    private struct SessionMetadataRecord: Decodable {
        let type: RecordType
        let payload: SessionMetadata
    }

    private struct SessionMetadata: Decodable {
        let sessionId: UUID
        let workingDirectory: String
        let source: SessionSource
        let originator: String?

        private enum CodingKeys: String, CodingKey {
            case sessionId = "id"
            case workingDirectory = "cwd"
            case source, originator
        }
    }

    private static let maximumMetadataBytes = 256 * 1024
    private let codexRootDirectory: URL
    private let processTreeReader: ProcessTreeReading
    private let fileManager = FileManager.default
    private let decoder = JSONDecoder()

    public init(codexRootDirectory: URL, processTreeReader: ProcessTreeReading) {
        self.codexRootDirectory = codexRootDirectory
        self.processTreeReader = processTreeReader
    }

    public func readCodexSession(
        belowShellProcessIdentifier processIdentifier: Int32,
        workingDirectory: String
    ) -> CodexSession? {
        guard processIdentifier > 0 else { return nil }
        let descendants = processTreeReader.descendantProcessIdentifiers(of: processIdentifier)
        let nativeProcesses = descendants.filter { descendant in
            guard let executable = processTreeReader.arguments(ofProcessIdentifier: descendant).first else { return false }
            return URL(fileURLWithPath: executable).lastPathComponent == "codex"
        }
        let openSessions = Set(nativeProcesses.flatMap { descendant in
            processTreeReader.openFilePaths(ofProcessIdentifier: descendant)
                .filter(isTranscriptPath)
        }).compactMap { readTranscript(at: URL(fileURLWithPath: $0)) }
        if openSessions.count == 1 { return openSessions.first }
        guard openSessions.isEmpty else { return nil }

        let codexProcesses = nativeProcesses.filter { descendant in
            let arguments = processTreeReader.arguments(ofProcessIdentifier: descendant)
            return !arguments.contains("app-server") && !arguments.contains("exec")
        }
        guard codexProcesses.count == 1, let codexProcess = codexProcesses.first else { return nil }
        let arguments = processTreeReader.arguments(ofProcessIdentifier: codexProcess)
        guard arguments.contains("--no-daemon") else { return nil }
        if let sessionId = readExplicitSessionIdentifier(in: arguments, following: "resume") {
            return findSession(withId: sessionId)
        }
        guard let parentSessionId = readExplicitSessionIdentifier(in: arguments, following: "fork") else { return nil }
        return findSession(withId: parentSessionId)
    }

    public func hasTranscript(for session: CodexSession) -> Bool {
        readTranscript(at: URL(fileURLWithPath: session.transcriptPath))?.sessionId == session.sessionId
    }

    private func isTranscriptPath(_ path: String) -> Bool {
        let url = URL(fileURLWithPath: path)
        return url.lastPathComponent.hasPrefix("rollout-") && url.pathExtension == "jsonl"
    }

    private func readTranscript(at url: URL) -> CodexSession? {
        guard let file = try? FileHandle(forReadingFrom: url) else { return nil }
        defer { try? file.close() }
        guard let data = try? file.read(upToCount: Self.maximumMetadataBytes),
              let newline = data.firstIndex(of: 10),
              let record = try? decoder.decode(SessionMetadataRecord.self, from: data[..<newline]),
              record.type == .sessionMetadata,
              record.payload.source == .commandLine
                || (record.payload.source == .editor && record.payload.originator == "codex-tui") else { return nil }
        return CodexSession(
            sessionId: record.payload.sessionId,
            workingDirectory: record.payload.workingDirectory,
            transcriptPath: url.path
        )
    }

    private func readExplicitSessionIdentifier(in arguments: [String], following command: String) -> UUID? {
        guard let commandIndex = arguments.firstIndex(of: command) else { return nil }
        for argument in arguments.dropFirst(commandIndex + 1) {
            if argument == "--no-daemon" || argument == "--all" { continue }
            return UUID(uuidString: argument)
        }
        return nil
    }

    private func findSession(withId sessionId: UUID) -> CodexSession? {
        let directory = codexRootDirectory.appendingPathComponent("sessions")
        guard let files = fileManager.enumerator(at: directory, includingPropertiesForKeys: nil) else { return nil }
        let suffix = sessionId.uuidString.lowercased() + ".jsonl"
        for case let file as URL in files where file.lastPathComponent.hasSuffix(suffix) {
            if let session = readTranscript(at: file), session.sessionId == sessionId { return session }
        }
        return nil
    }
}
