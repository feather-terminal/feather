import Foundation
import Testing
import InstructionRunner
import InstructionBuilder

@MainActor
struct ClaudeSessionTests {
    private static let shellProcessIdentifier: Int32 = 900
    private static let claudeProcessIdentifier: Int32 = 901
    private static let otherClaudeProcessIdentifier: Int32 = 902
    private static let sessionId = "60f1bde6-c265-492a-9402-e40cf357b37a"
    private static let workingDirectory = "/Users/tester/projects/feather"
    private static let processStartDate = Date(timeIntervalSince1970: 1_790_164_166)

    @Test
    func aRegisteredSessionIsFoundWhenTheProcessStartedWhenTheRegistrySaysInUniversalTime() throws {
        try run(
            givenWhen(
                createClaudeRootDirectory(),
                createRegistryEntryInClaudeRootFor(
                    processIdentifier: Self.claudeProcessIdentifier,
                    sessionId: Self.sessionId,
                    workingDirectory: Self.workingDirectory,
                    processStartDate: "Wed Sep 23 11:49:26 2026"
                ),
                createTranscriptInClaudeRootFor(sessionId: Self.sessionId, inWorkingDirectory: Self.workingDirectory),
                configureProcessTreeDescendantsOf(shellProcessId: Self.shellProcessIdentifier, to: [Self.claudeProcessIdentifier]),
                configureProcessStartDateFor(processId: Self.claudeProcessIdentifier, to: Self.processStartDate),
                readClaudeSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastClaudeSessionIdEqual(Self.sessionId),
                assertThatLastClaudeSessionWorkingDirectoryEqual(Self.workingDirectory)
            )
        )
    }

    @Test
    func aRegisteredSessionThatWroteNoTranscriptIsPassedOverForOneThatDid() throws {
        let sessionWithATranscript = "1f1b1f6c-0000-4000-8000-000000000001"
        try run(
            givenWhen(
                createClaudeRootDirectory(),
                createRegistryEntryInClaudeRootFor(
                    processIdentifier: Self.claudeProcessIdentifier,
                    sessionId: Self.sessionId,
                    workingDirectory: Self.workingDirectory,
                    processStartDate: "Wed Sep 23 11:49:26 2026"
                ),
                createRegistryEntryInClaudeRootFor(
                    processIdentifier: Self.otherClaudeProcessIdentifier,
                    sessionId: sessionWithATranscript,
                    workingDirectory: Self.workingDirectory,
                    processStartDate: "Wed Sep 23 11:49:26 2026"
                ),
                createTranscriptInClaudeRootFor(sessionId: sessionWithATranscript, inWorkingDirectory: Self.workingDirectory),
                configureProcessTreeDescendantsOf(shellProcessId: Self.shellProcessIdentifier, to: [Self.claudeProcessIdentifier, Self.otherClaudeProcessIdentifier]),
                configureProcessStartDateFor(processId: Self.claudeProcessIdentifier, to: Self.processStartDate),
                configureProcessStartDateFor(processId: Self.otherClaudeProcessIdentifier, to: Self.processStartDate),
                readClaudeSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastClaudeSessionIdEqual(sessionWithATranscript)
            )
        )
    }

    @Test
    func aRegisteredSessionWithNoTranscriptIsReportedWhenNoOtherSessionHasOne() throws {
        try run(
            givenWhen(
                createClaudeRootDirectory(),
                createRegistryEntryInClaudeRootFor(
                    processIdentifier: Self.claudeProcessIdentifier,
                    sessionId: Self.sessionId,
                    workingDirectory: Self.workingDirectory,
                    processStartDate: "Wed Sep 23 11:49:26 2026"
                ),
                configureProcessTreeDescendantsOf(shellProcessId: Self.shellProcessIdentifier, to: [Self.claudeProcessIdentifier]),
                configureProcessStartDateFor(processId: Self.claudeProcessIdentifier, to: Self.processStartDate),
                readClaudeSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastClaudeSessionIdEqual(Self.sessionId),
                assertThatLastClaudeSessionWithoutTranscript()
            )
        )
    }

    @Test
    func aRegisteredSessionIsIgnoredWhenTheProcessStartedAtAnotherTime() throws {
        try run(
            givenWhen(
                createClaudeRootDirectory(),
                createRegistryEntryInClaudeRootFor(
                    processIdentifier: Self.claudeProcessIdentifier,
                    sessionId: Self.sessionId,
                    workingDirectory: Self.workingDirectory,
                    processStartDate: "Wed Sep 23 09:49:26 2026"
                ),
                configureProcessTreeDescendantsOf(shellProcessId: Self.shellProcessIdentifier, to: [Self.claudeProcessIdentifier]),
                configureProcessStartDateFor(processId: Self.claudeProcessIdentifier, to: Self.processStartDate),
                readClaudeSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastClaudeSessionIsNil()
            )
        )
    }

    @Test
    func anUnregisteredSessionIsFoundByTheBirthDateOfItsEnvironmentDirectory() throws {
        try run(
            givenWhen(
                createClaudeRootDirectory(),
                createSessionEnvironmentDirectoryInClaudeRootFor(sessionId: Self.sessionId),
                createTranscriptInClaudeRootFor(sessionId: Self.sessionId, inWorkingDirectory: Self.workingDirectory),
                configureProcessTreeDescendantsOf(shellProcessId: Self.shellProcessIdentifier, to: [Self.claudeProcessIdentifier]),
                configureProcessStartDateFor(processId: Self.claudeProcessIdentifier, to: Date()),
                readClaudeSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastClaudeSessionIdEqual(Self.sessionId)
            )
        )
    }

    @Test
    func anUnregisteredSessionWithNoTranscriptIsNotGuessedAt() throws {
        try run(
            givenWhen(
                createClaudeRootDirectory(),
                createSessionEnvironmentDirectoryInClaudeRootFor(sessionId: Self.sessionId),
                configureProcessTreeDescendantsOf(shellProcessId: Self.shellProcessIdentifier, to: [Self.claudeProcessIdentifier]),
                configureProcessStartDateFor(processId: Self.claudeProcessIdentifier, to: Date()),
                readClaudeSessionBelowShellProcessId(Self.shellProcessIdentifier, workingDirectory: Self.workingDirectory)
            ),
            then(
                assertThatLastClaudeSessionIsNil()
            )
        )
    }
}
