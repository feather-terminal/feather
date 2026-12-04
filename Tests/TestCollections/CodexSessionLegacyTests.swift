import Darwin
import Foundation
import Testing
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
import Execution

struct CodexSessionLegacyTests {
    private static let shellProcessIdentifier: Int32 = 800
    private static let codexProcessIdentifier: Int32 = 801
    private static let sessionId = UUID(uuidString: "874c2fd1-6528-4160-8452-d655ecd863cc")!
    private static let workingDirectory = "/Users/tester/projects/feather"
    private static let startDate = Date(timeIntervalSince1970: 1_791_396_000)

    @Test
    func readDescendantTranscript() throws {
        let fixture = try SessionFixture()
        defer { fixture.removeFiles() }
        let transcript = try fixture.writeTranscript()
        fixture.processes.openFilePathsByProcessIdentifier[CodexSessionLegacyTests.codexProcessIdentifier] = [transcript.path]
        let session = fixture.reader.readCodexSession(
            belowShellProcessIdentifier: CodexSessionLegacyTests.shellProcessIdentifier, workingDirectory: "/different/shell/directory"
        )
        #expect(session?.sessionId == Self.sessionId)
        #expect(session?.workingDirectory == CodexSessionLegacyTests.workingDirectory)
        #expect(session?.transcriptPath == transcript.path)
    }

    @Test
    func ignoresSharedDaemonSessionEvenWhenDirectoryAndStartTimeMatch() throws {
        let fixture = try SessionFixture()
        defer { fixture.removeFiles() }
        _ = try fixture.writeTranscript(source: "vscode", originator: "codex-tui")
        #expect(fixture.readSession() == nil)
    }

    @Test
    func rejectMultipleUnassociatedSessions() throws {
        let fixture = try SessionFixture()
        defer { fixture.removeFiles() }
        _ = try fixture.writeTranscript()
        _ = try fixture.writeTranscript(sessionId: UUID())
        #expect(fixture.readSession() == nil)
    }

    @Test
    func ignoreUnassociatedTranscripts() throws {
        let fixture = try SessionFixture()
        defer { fixture.removeFiles() }
        _ = try fixture.writeTranscript(startDate: CodexSessionLegacyTests.startDate.addingTimeInterval(-60))
        _ = try fixture.writeTranscript(sessionId: UUID(), workingDirectory: "/other/project")
        _ = try fixture.writeTranscript(sessionId: UUID(), source: "vscode", originator: "codex-extension")
        #expect(fixture.readSession() == nil)
        fixture.processes.argumentsByProcessIdentifier[CodexSessionLegacyTests.codexProcessIdentifier] = ["zsh"]
        _ = try fixture.writeTranscript(sessionId: UUID())
        #expect(fixture.readSession() == nil)
    }

    @Test
    func readExplicitlyResumedOldSession() throws {
        let fixture = try SessionFixture()
        defer { fixture.removeFiles() }
        _ = try fixture.writeTranscript(startDate: CodexSessionLegacyTests.startDate.addingTimeInterval(-86400))
        fixture.processes.argumentsByProcessIdentifier[CodexSessionLegacyTests.codexProcessIdentifier] = [
            "codex", "--no-daemon", "resume", Self.sessionId.uuidString.lowercased()
        ]
        #expect(fixture.readSession()?.sessionId == Self.sessionId)
    }

    @Test
    func retainForkParentUntilChildTranscriptOpens() throws {
        let fixture = try SessionFixture()
        defer { fixture.removeFiles() }
        _ = try fixture.writeTranscript(startDate: CodexSessionLegacyTests.startDate.addingTimeInterval(-86400))
        fixture.processes.argumentsByProcessIdentifier[CodexSessionLegacyTests.codexProcessIdentifier] = [
            "codex", "fork", "--no-daemon", Self.sessionId.uuidString.lowercased()
        ]
        #expect(fixture.readSession()?.sessionId == Self.sessionId)
        let forkSessionId = UUID()
        let transcript = try fixture.writeTranscript(
            sessionId: forkSessionId,
            startDate: Self.startDate.addingTimeInterval(7200)
        )
        #expect(fixture.readSession()?.sessionId == Self.sessionId)
        fixture.processes.openFilePathsByProcessIdentifier[Self.codexProcessIdentifier] = [transcript.path]
        #expect(fixture.readSession()?.sessionId == forkSessionId)
        fixture.processes.descendantsByProcessIdentifier[Self.shellProcessIdentifier] = []
        #expect(fixture.readSession() == nil)
    }

    @Test
    func rejectMalformedOrReplacedTranscripts() throws {
        let fixture = try SessionFixture()
        defer { fixture.removeFiles() }
        let transcript = try fixture.writeTranscript()
        fixture.processes.openFilePathsByProcessIdentifier[Self.codexProcessIdentifier] = [transcript.path]
        let session = try #require(fixture.readSession())
        #expect(fixture.reader.hasTranscript(for: session))
        try Data("{unfinished".utf8).write(to: transcript)
        #expect(!fixture.reader.hasTranscript(for: session))
        #expect(fixture.readSession() == nil)
        _ = try fixture.writeTranscript(sessionId: UUID(), fileURL: transcript)
        #expect(!fixture.reader.hasTranscript(for: session))
    }

    @Test
    func readEditorOriginatedTranscriptOpenedByStandaloneCodex() throws {
        let fixture = try SessionFixture()
        defer { fixture.removeFiles() }
        let transcript = try fixture.writeTranscript(source: "vscode", originator: "codex-tui")
        fixture.processes.argumentsByProcessIdentifier[Self.codexProcessIdentifier] = ["codex", "--no-daemon"]
        fixture.processes.openFilePathsByProcessIdentifier[Self.codexProcessIdentifier] = [transcript.path]

        #expect(fixture.readSession()?.sessionId == Self.sessionId)
    }

    @Test
    func rejectDaemonForkAndResumeArgumentsWithoutOpenTranscript() throws {
        let fixture = try SessionFixture()
        defer { fixture.removeFiles() }
        _ = try fixture.writeTranscript()
        for command in ["fork", "resume"] {
            fixture.processes.argumentsByProcessIdentifier[Self.codexProcessIdentifier] = [
                "codex", command, Self.sessionId.uuidString
            ]
            #expect(fixture.readSession() == nil)
        }
    }

    @Test
    func rejectAmbiguousOpenTranscripts() throws {
        let fixture = try SessionFixture()
        defer { fixture.removeFiles() }
        let first = try fixture.writeTranscript()
        let second = try fixture.writeTranscript(sessionId: UUID())
        fixture.processes.openFilePathsByProcessIdentifier[Self.codexProcessIdentifier] = [first.path, second.path]
        fixture.processes.argumentsByProcessIdentifier[Self.codexProcessIdentifier] = [
            "codex", "fork", "--no-daemon", Self.sessionId.uuidString
        ]

        #expect(fixture.readSession() == nil)
    }

    @Test
    func deduplicateOpenTranscriptsAndIgnoreSubagents() throws {
        let fixture = try SessionFixture()
        defer { fixture.removeFiles() }
        let root = try fixture.writeTranscript()
        let subagent = try fixture.writeTranscript(sessionId: UUID())
        var record = try #require(JSONSerialization.jsonObject(with: Data(contentsOf: subagent)) as? [String: Any])
        var payload = try #require(record["payload"] as? [String: Any])
        payload["source"] = ["subagent": ["thread_spawn": ["parent_thread_id": Self.sessionId.uuidString]]]
        record["payload"] = payload
        var data = try JSONSerialization.data(withJSONObject: record)
        data.append(10)
        try data.write(to: subagent)
        fixture.processes.descendantsByProcessIdentifier[Self.shellProcessIdentifier] = [801, 802]
        fixture.processes.openFilePathsByProcessIdentifier[801] = [root.path, subagent.path]
        fixture.processes.openFilePathsByProcessIdentifier[802] = [root.path]
        fixture.processes.argumentsByProcessIdentifier[802] = ["codex", "app-server"]

        #expect(fixture.readSession()?.sessionId == Self.sessionId)
    }

    @Test
    func ignoreTranscriptOpenedByUnrelatedCommand() throws {
        let fixture = try SessionFixture()
        defer { fixture.removeFiles() }
        let transcript = try fixture.writeTranscript()
        fixture.processes.argumentsByProcessIdentifier[Self.codexProcessIdentifier] = ["/bin/cat", transcript.path]
        fixture.processes.openFilePathsByProcessIdentifier[Self.codexProcessIdentifier] = [transcript.path]

        #expect(fixture.readSession() == nil)
    }

    @Test
    func rejectInvalidShellProcessIdentifiers() throws {
        let fixture = try SessionFixture()
        defer { fixture.removeFiles() }
        let transcript = try fixture.writeTranscript()
        fixture.processes.openFilePathsByProcessIdentifier[Self.codexProcessIdentifier] = [transcript.path]
        for identifier in [Int32(0), -1] {
            fixture.processes.descendantsByProcessIdentifier[identifier] = [Self.codexProcessIdentifier]
            #expect(fixture.reader.readCodexSession(
                belowShellProcessIdentifier: identifier, workingDirectory: Self.workingDirectory
            ) == nil)
        }
    }

    @Test
    func readLiveProcessArgumentsAndOpenFiles() throws {
        let fixture = try SessionFixture()
        defer { fixture.removeFiles() }
        let transcript = try fixture.writeTranscript()
        let file = try FileHandle(forReadingFrom: transcript)
        defer { try? file.close() }
        let processes = LiveProcessTreeReader()
        #expect(!processes.arguments(ofProcessIdentifier: getpid()).isEmpty)
        #expect(processes.openFilePaths(ofProcessIdentifier: getpid()).contains { $0.hasSuffix(transcript.path) })
    }

    private struct MetadataRecord: Encodable {
        let type = "session_meta"
        let payload: Metadata
    }

    private struct Metadata: Encodable {
        let id: UUID
        let cwd: String
        let timestamp: Date
        let source: String
        let originator: String?
    }

    private final class SessionFixture {
        let root: URL
        let processes = LegacyFakeProcessTreeReader()
        let reader: CodexSessionReader

        init() throws {
            root = FileManager.default.temporaryDirectory.appendingPathComponent("feather-codex-\(UUID())")
            try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
            processes.descendantsByProcessIdentifier[CodexSessionLegacyTests.shellProcessIdentifier] = [CodexSessionLegacyTests.codexProcessIdentifier]
            processes.argumentsByProcessIdentifier[CodexSessionLegacyTests.codexProcessIdentifier] = ["/usr/local/bin/codex"]
            processes.startDateByProcessIdentifier[CodexSessionLegacyTests.codexProcessIdentifier] = CodexSessionLegacyTests.startDate
            reader = CodexSessionReader(codexRootDirectory: root, processTreeReader: processes)
        }

        func removeFiles() {
            try? FileManager.default.removeItem(at: root)
        }

        func readSession() -> CodexSession? {
            reader.readCodexSession(
                belowShellProcessIdentifier: CodexSessionLegacyTests.shellProcessIdentifier, workingDirectory: CodexSessionLegacyTests.workingDirectory
            )
        }

        func writeTranscript(
            sessionId: UUID = CodexSessionLegacyTests.sessionId,
            workingDirectory: String = CodexSessionLegacyTests.workingDirectory,
            startDate: Date = CodexSessionLegacyTests.startDate,
            source: String = "cli",
            originator: String? = nil,
            fileURL: URL? = nil
        ) throws -> URL {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.dateFormat = "yyyy/MM/dd"
            let directory = root.appendingPathComponent("sessions/\(formatter.string(from: startDate))")
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let url = fileURL ?? directory.appendingPathComponent("rollout-test-\(sessionId.uuidString.lowercased()).jsonl")
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            var data = try encoder.encode(MetadataRecord(payload: Metadata(
                id: sessionId, cwd: workingDirectory, timestamp: startDate, source: source, originator: originator
            )))
            data.append(10)
            try data.write(to: url)
            return url
        }
    }
}
