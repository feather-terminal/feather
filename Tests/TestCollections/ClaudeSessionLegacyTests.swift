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

struct ClaudeSessionLegacyTests {
    private static let shellProcessIdentifier: Int32 = 900
    private static let claudeProcessIdentifier: Int32 = 901
    private static let otherClaudeProcessIdentifier: Int32 = 902
    private static let sessionId = "60f1bde6-c265-492a-9402-e40cf357b37a"
    private static let workingDirectory = "/Users/tester/projects/feather"
    private static let processStartDate = Date(timeIntervalSince1970: 1_790_164_166)

    @Test
    func aRegisteredSessionIsFoundWhenTheProcessStartedWhenTheRegistrySaysInUniversalTime() throws {
        // Given
        let root = try makeClaudeRootDirectory(procStart: "Wed Sep 23 11:49:26 2026")
        try makeTranscript(in: root)
        let reader = ClaudeSessionReader(claudeRootDirectory: root, processTreeReader: makeProcessTreeReader())

        // When
        let session = reader.readClaudeSession(
            belowShellProcessIdentifier: Self.shellProcessIdentifier,
            workingDirectory: Self.workingDirectory
        )

        // Then
        #expect(session?.sessionId == Self.sessionId)
        #expect(session?.workingDirectory == "/Users/tester/projects/feather")
    }

    @Test
    func aRegisteredSessionThatWroteNoTranscriptIsPassedOverForOneThatDid() throws {
        // Given
        let sessionWithATranscript = "1f1b1f6c-0000-4000-8000-000000000001"
        let root = try makeClaudeRootDirectory(procStart: "Wed Sep 23 11:49:26 2026")
        try makeRegistryEntry(
            in: root,
            processIdentifier: Self.otherClaudeProcessIdentifier,
            sessionId: sessionWithATranscript,
            procStart: "Wed Sep 23 11:49:26 2026"
        )
        try makeTranscript(in: root, sessionId: sessionWithATranscript)
        let processTreeReader = makeProcessTreeReader()
        processTreeReader.descendantsByProcessIdentifier[Self.shellProcessIdentifier] = [
            Self.claudeProcessIdentifier,
            Self.otherClaudeProcessIdentifier
        ]
        processTreeReader.startDateByProcessIdentifier[Self.otherClaudeProcessIdentifier] = Self.processStartDate
        let reader = ClaudeSessionReader(claudeRootDirectory: root, processTreeReader: processTreeReader)

        // When
        let session = reader.readClaudeSession(
            belowShellProcessIdentifier: Self.shellProcessIdentifier,
            workingDirectory: Self.workingDirectory
        )

        // Then
        #expect(session?.sessionId == sessionWithATranscript)
    }

    @Test
    func aRegisteredSessionWithNoTranscriptIsReportedWhenNoOtherSessionHasOne() throws {
        // Given
        let root = try makeClaudeRootDirectory(procStart: "Wed Sep 23 11:49:26 2026")
        let reader = ClaudeSessionReader(claudeRootDirectory: root, processTreeReader: makeProcessTreeReader())

        // When
        let session = reader.readClaudeSession(
            belowShellProcessIdentifier: Self.shellProcessIdentifier,
            workingDirectory: Self.workingDirectory
        )

        // Then
        let reported = try #require(session)
        #expect(reported.sessionId == Self.sessionId)
        #expect(reader.hasTranscript(for: reported) == false)
    }

    @Test
    func aRegisteredSessionIsIgnoredWhenTheProcessStartedAtAnotherTime() throws {
        // Given
        let root = try makeClaudeRootDirectory(procStart: "Wed Sep 23 09:49:26 2026")
        let reader = ClaudeSessionReader(claudeRootDirectory: root, processTreeReader: makeProcessTreeReader())

        // When
        let session = reader.readClaudeSession(
            belowShellProcessIdentifier: Self.shellProcessIdentifier,
            workingDirectory: Self.workingDirectory
        )

        // Then
        #expect(session == nil)
    }

    @Test
    func anUnregisteredSessionIsFoundByTheBirthDateOfItsEnvironmentDirectory() throws {
        // Given
        let root = try makeClaudeRootDirectory(procStart: nil)
        try makeSessionEnvironmentDirectory(in: root)
        try makeTranscript(in: root)
        let reader = ClaudeSessionReader(
            claudeRootDirectory: root,
            processTreeReader: makeProcessTreeReader(startDate: Date())
        )

        // When
        let session = reader.readClaudeSession(
            belowShellProcessIdentifier: Self.shellProcessIdentifier,
            workingDirectory: Self.workingDirectory
        )

        // Then
        #expect(session?.sessionId == Self.sessionId)
    }

    @Test
    func anUnregisteredSessionWithNoTranscriptIsNotGuessedAt() throws {
        // Given
        let root = try makeClaudeRootDirectory(procStart: nil)
        try makeSessionEnvironmentDirectory(in: root)
        let reader = ClaudeSessionReader(
            claudeRootDirectory: root,
            processTreeReader: makeProcessTreeReader(startDate: Date())
        )

        // When
        let session = reader.readClaudeSession(
            belowShellProcessIdentifier: Self.shellProcessIdentifier,
            workingDirectory: Self.workingDirectory
        )

        // Then
        #expect(session == nil)
    }

    private func makeProcessTreeReader(startDate: Date = ClaudeSessionLegacyTests.processStartDate)
        -> LegacyFakeProcessTreeReader {
        let reader = LegacyFakeProcessTreeReader()
        reader.descendantsByProcessIdentifier[Self.shellProcessIdentifier] = [Self.claudeProcessIdentifier]
        reader.startDateByProcessIdentifier[Self.claudeProcessIdentifier] = startDate
        return reader
    }

    private func makeClaudeRootDirectory(procStart: String?) throws -> URL {
        let root = WorkspaceUnderTest.outputDirectory
            .appendingPathComponent("scratch/\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        guard let procStart else { return root }
        try makeRegistryEntry(
            in: root,
            processIdentifier: Self.claudeProcessIdentifier,
            sessionId: Self.sessionId,
            procStart: procStart
        )
        return root
    }

    private func makeRegistryEntry(
        in root: URL,
        processIdentifier: Int32,
        sessionId: String,
        procStart: String
    ) throws {
        let sessions = root.appendingPathComponent("sessions")
        try FileManager.default.createDirectory(at: sessions, withIntermediateDirectories: true)
        let entry = """
        {"pid":\(processIdentifier),\
        "sessionId":"\(sessionId)",\
        "cwd":"\(Self.workingDirectory)",\
        "procStart":"\(procStart)"}
        """
        try Data(entry.utf8).write(to: sessions.appendingPathComponent("\(processIdentifier).json"))
    }

    private func makeSessionEnvironmentDirectory(in root: URL) throws {
        try FileManager.default.createDirectory(
            at: root.appendingPathComponent("session-env").appendingPathComponent(Self.sessionId),
            withIntermediateDirectories: true
        )
    }

    private func makeTranscript(in root: URL, sessionId: String = ClaudeSessionLegacyTests.sessionId) throws {
        let slug = String(Self.workingDirectory.map { $0.isLetter || $0.isNumber ? $0 : "-" })
        let project = root.appendingPathComponent("projects").appendingPathComponent(slug)
        try FileManager.default.createDirectory(at: project, withIntermediateDirectories: true)
        try Data().write(to: project.appendingPathComponent("\(sessionId).jsonl"))
    }
}
