import Foundation
import Testing
import InstructionRunner
import InstructionBuilder

@MainActor
struct CodexSessionTests {
    private static let shellProcessIdentifier: Int32 = 800
    private static let codexProcessIdentifier: Int32 = 801
    private static let sessionId = UUID(uuidString: "874c2fd1-6528-4160-8452-d655ecd863cc")!
    private static let forkSessionId = UUID(uuidString: "874c2fd1-0000-0000-0000-000000000001")!
    private static let subagentSessionId = UUID(uuidString: "874c2fd1-0000-0000-0000-000000000002")!
    private static let workingDirectory = "/Users/tester/projects/feather"
    private static let startDate = Date(timeIntervalSince1970: 1_791_396_000)

    @Test
    func readDescendantTranscript() throws {
        try run(
            givenWhen(
                createCodexRootDirectory(),
                createCodexTranscriptWithSessionId(Self.sessionId, workingDirectory: Self.workingDirectory, startDate: Self.startDate, source: "cli"),
                configureCodexProcessOpenFilePathsFor(processId: Self.codexProcessIdentifier, toTranscriptIndices: [0]),
                configureCodexProcessStartDateFor(processId: Self.codexProcessIdentifier, to: Self.startDate),
                readCodexSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: "/different/shell/directory")
            ),
            then(
                assertThatLastCodexSessionIdEqual(Self.sessionId),
                assertThatLastCodexSessionWorkingDirectoryEqual(Self.workingDirectory),
                assertThatLastCodexSessionTranscriptPathEqualTranscriptAtIndex(0)
            )
        )
    }

    @Test
    func ignoresSharedDaemonSessionEvenWhenDirectoryAndStartTimeMatch() throws {
        try run(
            givenWhen(
                createCodexRootDirectory(),
                createCodexTranscriptWithSessionId(Self.sessionId, workingDirectory: Self.workingDirectory, startDate: Self.startDate, source: "vscode", originator: "codex-tui"),
                configureCodexProcessStartDateFor(processId: Self.codexProcessIdentifier, to: Self.startDate),
                readCodexSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastCodexSessionIsNil()
            )
        )
    }

    @Test
    func rejectMultipleUnassociatedSessions() throws {
        try run(
            givenWhen(
                createCodexRootDirectory(),
                createCodexTranscriptWithSessionId(Self.sessionId, workingDirectory: Self.workingDirectory, startDate: Self.startDate, source: "cli"),
                createCodexTranscriptWithSessionId(UUID(), workingDirectory: Self.workingDirectory, startDate: Self.startDate, source: "cli"),
                configureCodexProcessStartDateFor(processId: Self.codexProcessIdentifier, to: Self.startDate),
                readCodexSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastCodexSessionIsNil()
            )
        )
    }

    @Test
    func ignoreUnassociatedTranscripts() throws {
        try run(
            given(
                createCodexRootDirectory(),
                createCodexTranscriptWithSessionId(Self.sessionId, workingDirectory: Self.workingDirectory, startDate: Self.startDate.addingTimeInterval(-60), source: "cli"),
                createCodexTranscriptWithSessionId(UUID(), workingDirectory: "/other/project", startDate: Self.startDate, source: "cli"),
                createCodexTranscriptWithSessionId(UUID(), workingDirectory: Self.workingDirectory, startDate: Self.startDate, source: "vscode", originator: "codex-extension"),
                configureCodexProcessStartDateFor(processId: Self.codexProcessIdentifier, to: Self.startDate),
                readCodexSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastCodexSessionIsNil()
            ),
            when(
                configureCodexProcessArgumentsFor(processId: Self.codexProcessIdentifier, to: ["zsh"]),
                createCodexTranscriptWithSessionId(UUID(), workingDirectory: Self.workingDirectory, startDate: Self.startDate, source: "cli"),
                readCodexSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastCodexSessionIsNil()
            )
        )
    }

    @Test
    func readExplicitlyResumedOldSession() throws {
        try run(
            givenWhen(
                createCodexRootDirectory(),
                createCodexTranscriptWithSessionId(Self.sessionId, workingDirectory: Self.workingDirectory, startDate: Self.startDate.addingTimeInterval(-86400), source: "cli"),
                configureCodexProcessArgumentsFor(processId: Self.codexProcessIdentifier, to: ["codex", "--no-daemon", "resume", Self.sessionId.uuidString.lowercased()]),
                configureCodexProcessStartDateFor(processId: Self.codexProcessIdentifier, to: Self.startDate),
                readCodexSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastCodexSessionIdEqual(Self.sessionId)
            )
        )
    }

    @Test
    func retainForkParentUntilChildTranscriptOpens() throws {
        try run(
            given(
                createCodexRootDirectory(),
                createCodexTranscriptWithSessionId(Self.sessionId, workingDirectory: Self.workingDirectory, startDate: Self.startDate.addingTimeInterval(-86400), source: "cli"),
                configureCodexProcessArgumentsFor(processId: Self.codexProcessIdentifier, to: ["codex", "fork", "--no-daemon", Self.sessionId.uuidString.lowercased()]),
                configureCodexProcessStartDateFor(processId: Self.codexProcessIdentifier, to: Self.startDate),
                readCodexSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastCodexSessionIdEqual(Self.sessionId)
            ),
            when(
                createCodexTranscriptWithSessionId(Self.forkSessionId, workingDirectory: Self.workingDirectory, startDate: Self.startDate.addingTimeInterval(7200), source: "cli"),
                readCodexSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastCodexSessionIdEqual(Self.sessionId)
            ),
            when(
                configureCodexProcessOpenFilePathsFor(processId: Self.codexProcessIdentifier, toTranscriptIndices: [1]),
                readCodexSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastCodexSessionIdEqual(Self.forkSessionId)
            ),
            when(
                configureCodexProcessTreeDescendantsOf(shellProcessId: Self.shellProcessIdentifier, to: []),
                readCodexSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastCodexSessionIsNil()
            )
        )
    }

    @Test
    func rejectMalformedOrReplacedTranscripts() throws {
        try run(
            given(
                createCodexRootDirectory(),
                createCodexTranscriptWithSessionId(Self.sessionId, workingDirectory: Self.workingDirectory, startDate: Self.startDate, source: "cli"),
                configureCodexProcessOpenFilePathsFor(processId: Self.codexProcessIdentifier, toTranscriptIndices: [0]),
                configureCodexProcessStartDateFor(processId: Self.codexProcessIdentifier, to: Self.startDate),
                readCodexSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastCodexSessionIdEqual(Self.sessionId),
                assertThatCodexReaderHasTranscriptForLastSession()
            ),
            when(
                overwriteCodexTranscriptFileAtIndex(0)
            ),
            then(
                assertThatCodexReaderDoesNotHaveTranscriptForLastSession(),
                assertThatReadingCodexSessionBelowShellProcessIdIsNil(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            when(
                overwriteCodexTranscriptAtFileIndex(0, withNewFile: UUID(), workingDirectory: Self.workingDirectory, startDate: Self.startDate, source: "cli", originator: nil)
            ),
            then(
                assertThatCodexReaderDoesNotHaveTranscriptForLastSession()
            )
        )
    }

    @Test
    func readEditorOriginatedTranscriptOpenedByStandaloneCodex() throws {
        try run(
            givenWhen(
                createCodexRootDirectory(),
                createCodexTranscriptWithSessionId(Self.sessionId, workingDirectory: Self.workingDirectory, startDate: Self.startDate, source: "vscode", originator: "codex-tui"),
                configureCodexProcessArgumentsFor(processId: Self.codexProcessIdentifier, to: ["codex", "--no-daemon"]),
                configureCodexProcessOpenFilePathsFor(processId: Self.codexProcessIdentifier, toTranscriptIndices: [0]),
                configureCodexProcessStartDateFor(processId: Self.codexProcessIdentifier, to: Self.startDate),
                readCodexSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastCodexSessionIdEqual(Self.sessionId)
            )
        )
    }

    @Test
    func rejectDaemonForkAndResumeArgumentsWithoutOpenTranscript() throws {
        try run(
            given(
                createCodexRootDirectory(),
                createCodexTranscriptWithSessionId(Self.sessionId, workingDirectory: Self.workingDirectory, startDate: Self.startDate, source: "cli"),
                configureCodexProcessStartDateFor(processId: Self.codexProcessIdentifier, to: Self.startDate),
                configureCodexProcessArgumentsFor(processId: Self.codexProcessIdentifier, to: ["codex", "fork", Self.sessionId.uuidString]),
                readCodexSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastCodexSessionIsNil()
            ),
            when(
                configureCodexProcessArgumentsFor(processId: Self.codexProcessIdentifier, to: ["codex", "resume", Self.sessionId.uuidString]),
                readCodexSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastCodexSessionIsNil()
            )
        )
    }

    @Test
    func rejectAmbiguousOpenTranscripts() throws {
        try run(
            givenWhen(
                createCodexRootDirectory(),
                createCodexTranscriptWithSessionId(Self.sessionId, workingDirectory: Self.workingDirectory, startDate: Self.startDate, source: "cli"),
                createCodexTranscriptWithSessionId(UUID(), workingDirectory: Self.workingDirectory, startDate: Self.startDate, source: "cli"),
                configureCodexProcessOpenFilePathsFor(processId: Self.codexProcessIdentifier, toTranscriptIndices: [0, 1]),
                configureCodexProcessArgumentsFor(processId: Self.codexProcessIdentifier, to: ["codex", "fork", "--no-daemon", Self.sessionId.uuidString]),
                configureCodexProcessStartDateFor(processId: Self.codexProcessIdentifier, to: Self.startDate),
                readCodexSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastCodexSessionIsNil()
            )
        )
    }

    @Test
    func deduplicateOpenTranscriptsAndIgnoreSubagents() throws {
        try run(
            givenWhen(
                createCodexRootDirectory(),
                createCodexTranscriptWithSessionId(Self.sessionId, workingDirectory: Self.workingDirectory, startDate: Self.startDate, source: "cli"),
                createCodexTranscriptWithSessionId(Self.subagentSessionId, workingDirectory: Self.workingDirectory, startDate: Self.startDate, source: "cli"),
                mutateLastCodexTranscriptAsSubagentForkedFromSessionAtIndex(0),
                configureCodexProcessTreeDescendantsOf(shellProcessId: Self.shellProcessIdentifier, to: [801, 802]),
                configureCodexProcessOpenFilePathsFor(processId: 801, toTranscriptIndices: [0, 1]),
                configureCodexProcessOpenFilePathsFor(processId: 802, toTranscriptIndices: [0]),
                configureCodexProcessArgumentsFor(processId: 802, to: ["codex", "app-server"]),
                configureCodexProcessStartDateFor(processId: 801, to: Self.startDate),
                configureCodexProcessStartDateFor(processId: 802, to: Self.startDate),
                readCodexSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastCodexSessionIdEqual(Self.sessionId)
            )
        )
    }

    @Test
    func ignoreTranscriptOpenedByUnrelatedCommand() throws {
        try run(
            givenWhen(
                createCodexRootDirectory(),
                createCodexTranscriptWithSessionId(Self.sessionId, workingDirectory: Self.workingDirectory, startDate: Self.startDate, source: "cli"),
                configureCodexProcessArgumentsFor(processId: Self.codexProcessIdentifier, to: ["/bin/cat"]),
                configureCodexProcessOpenFilePathsFor(processId: Self.codexProcessIdentifier, toTranscriptIndices: [0]),
                configureCodexProcessStartDateFor(processId: Self.codexProcessIdentifier, to: Self.startDate),
                readCodexSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastCodexSessionIsNil()
            )
        )
    }

    @Test
    func rejectInvalidShellProcessIdentifiers() throws {
        try run(
            given(
                createCodexRootDirectory(),
                createCodexTranscriptWithSessionId(Self.sessionId, workingDirectory: Self.workingDirectory, startDate: Self.startDate, source: "cli"),
                configureCodexProcessOpenFilePathsFor(processId: Self.codexProcessIdentifier, toTranscriptIndices: [0]),
                configureCodexProcessTreeDescendantsOf(shellProcessId: 0, to: [Self.codexProcessIdentifier]),
                configureCodexProcessStartDateFor(processId: Self.codexProcessIdentifier, to: Self.startDate),
                readCodexSessionBelowShellProcessId(0, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastCodexSessionIsNil()
            ),
            when(
                configureCodexProcessTreeDescendantsOf(shellProcessId: -1, to: [Self.codexProcessIdentifier]),
                readCodexSessionBelowShellProcessId(-1, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastCodexSessionIsNil()
            )
        )
    }

    @Test
    func readLiveProcessArgumentsAndOpenFiles() throws {
        try run(
            given(
                createCodexRootDirectory(),
                createCodexTranscriptWithSessionId(Self.sessionId, workingDirectory: Self.workingDirectory, startDate: Self.startDate, source: "cli"),
                openLastCodexTranscriptFileForReading(),
                readCodexSessionWithLiveProcessTreeBelowCurrentProcess(workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLiveProcessTreeReaderHasNonEmptyArgumentsForCurrentProcess(),
                assertThatLiveProcessTreeReaderHasOpenFileMatchingLastCodexTranscript()
            ),
            when(
                closeOpenedCodexTranscriptFile()
            )
        )
    }
}
