import Foundation
import Testing
import InstructionRunner
import InstructionBuilder

@MainActor
struct CodexSnapshotTests {
    private static let sessionId = "874c2fd1-6528-4160-8452-d655ecd863cc"
    private static let workingDirectory = "/Users/tester/projects/feather"
    private static let transcriptPath = "/Users/tester/.codex/sessions/2026/10/07/rollout-test.jsonl"

    @Test
    func restoreCodexTabForksSession() throws {
        try run(
            given(
                startApplication(),
                openTab(),
                setTabShellProcessIdentifierAtIndex(0, to: 4242),
                injectCodexSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/feather", transcriptPath: "/Users/tester/.codex/sessions/2026/10/07/rollout-test.jsonl"),
                recordWindowSnapshot(),
                closeTabAtIndex(0),
                acceptOpenConfirmation()
            ),
            then(
                assertThatLastTabSnapshotHasCodexSessionWithId(Self.sessionId, workingDirectory: Self.workingDirectory, transcriptPath: Self.transcriptPath),
                assertThatLastTabSnapshotClaudeSessionIsNil()
            ),
            when(
                restoreTabFromLastSnapshot()
            ),
            then(
                assertThatTabAtIndexHasResumeCommandEqual(0, to: "cd /Users/tester/projects/feather && codex fork --no-daemon 874c2fd1-6528-4160-8452-d655ecd863cc"),
                assertThatTabAtIndexIsAwaitingFirstVisit(0),
                assertThatTabSentLinesAtIndex(0, equal: [
                    "cd /Users/tester/projects/feather && codex fork --no-daemon 874c2fd1-6528-4160-8452-d655ecd863cc"
                ])
            )
        )
    }

    @Test
    func restoreWindowWithProviderCommands() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                openTab(),
                setTabShellProcessIdentifierAtIndex(0, to: 4242),
                injectCodexSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/feather", transcriptPath: "/Users/tester/.codex/sessions/2026/10/07/rollout-test.jsonl"),
                setTabShellProcessIdentifierAtIndex(1, to: 4243),
                injectClaudeSessionWithTranscriptForTabAtIndex(1, sessionId: "claude-id", workingDirectory: "/claude"),
                recordWindowSnapshot(),
                closeTabAtIndex(1),
                acceptOpenConfirmation(),
                closeTabAtIndex(0),
                acceptOpenConfirmation(),
                restoreWindowFromSnapshotAtIndex(0)
            ),
            then(
                assertThatTabSentLinesAtIndex(0, equal: [
                    "cd /Users/tester/projects/feather && codex fork --no-daemon 874c2fd1-6528-4160-8452-d655ecd863cc"
                ]),
                assertThatTabSentLinesAtIndex(1, equal: [
                    "cd /claude && claude --resume claude-id --fork-session"
                ])
            )
        )
    }

    @Test
    func displayMissingTranscriptWithoutLaunchingCodex() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                setTabShellProcessIdentifierAtIndex(0, to: 4242),
                injectCodexSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/feather", transcriptPath: "/Users/tester/.codex/sessions/2026/10/07/rollout-test.jsonl"),
                recordWindowSnapshot(),
                closeTabAtIndex(0),
                acceptOpenConfirmation(),
                clearCodexTranscriptPaths(),
                restoreTabFromLastSnapshot()
            ),
            then(
                assertThatTabSentLinesAtIndex(0, equal: [
                    "echo \"The Codex session in this tab is gone — its transcript no longer exists.\""
                ])
            )
        )
    }

    @Test
    func displayNoMessagesNoticeWhenCodexNeverWroteATranscript() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                setTabShellProcessIdentifierAtIndex(0, to: 4242),
                injectCodexSessionWithoutTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/feather", transcriptPath: "/Users/tester/.codex/sessions/2026/10/07/rollout-test.jsonl"),
                recordWindowSnapshot(),
                closeTabAtIndex(0),
                acceptOpenConfirmation(),
                restoreTabFromLastSnapshot()
            ),
            then(
                assertThatTabSentLinesAtIndex(0, equal: [
                    "echo \"The Codex session in this tab had no messages, so Codex never wrote a transcript to resume.\""
                ])
            )
        )
    }

    @Test
    func recordCodexSessionAcrossWindowSnapshots() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                recordWindowSnapshot(),
                setTabShellProcessIdentifierAtIndex(0, to: 4242),
                injectCodexSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/feather", transcriptPath: "/Users/tester/.codex/sessions/2026/10/07/rollout-test.jsonl"),
                recordWindowSnapshot()
            ),
            then(
                assertThatTabSnapshotsCodexSessions([nil, codexSession(sessionId: Self.sessionId, workingDirectory: Self.workingDirectory, transcriptPath: Self.transcriptPath)])
            )
        )
    }

    @Test
    func retainSavedSessionUntilForkTranscriptExists() throws {
        let forkSessionId = UUID().uuidString
        let forkWorkingDirectory = "/fork"
        let forkTranscriptPath = "/fork.jsonl"

        try run(
            given(
                startApplication(),
                openTab(),
                setTabShellProcessIdentifierAtIndex(0, to: 4242),
                injectCodexSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/feather", transcriptPath: "/Users/tester/.codex/sessions/2026/10/07/rollout-test.jsonl"),
                recordWindowSnapshot(),
                closeTabAtIndex(0),
                acceptOpenConfirmation(),
                restoreTabFromLastSnapshot(),
                setTabShellProcessIdentifierAtIndex(0, to: 4343),
                injectCodexSessionWithoutTranscriptForTabAtIndex(0, sessionId: forkSessionId, workingDirectory: forkWorkingDirectory, transcriptPath: forkTranscriptPath),
                recordWindowSnapshot()
            ),
            then(
                assertThatLastWindowSnapshotFirstTabHasCodexSessionWithId(Self.sessionId, workingDirectory: Self.workingDirectory, transcriptPath: Self.transcriptPath)
            ),
            when(
                injectCodexSessionWithTranscriptForTabAtIndex(0, sessionId: forkSessionId, workingDirectory: forkWorkingDirectory, transcriptPath: forkTranscriptPath),
                recordWindowSnapshot()
            ),
            then(
                assertThatLastWindowSnapshotFirstTabHasCodexSessionWithId(forkSessionId, workingDirectory: forkWorkingDirectory, transcriptPath: forkTranscriptPath)
            )
        )
    }

    @Test
    func decodeSnapshotWithoutCodexMetadata() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                recordWindowSnapshot()
            ),
            then(
                assertThatLastTabSnapshotDecodedWithoutCodexField()
            )
        )
    }

    @Test
    func restoreCommandsQuoteDirectoriesAndClaudeIdentifiers() throws {
        try run(
            givenWhen(
                startApplication()
            ),
            then(
                assertThatAgentSessionCodexResumeCommand(sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/tmp/Bart's projects; echo unsafe", transcriptPath: "/session", equal: "cd '/tmp/Bart'\"'\"'s projects; echo unsafe' && codex fork --no-daemon 874c2fd1-6528-4160-8452-d655ecd863cc"),
                assertThatAgentSessionClaudeResumeCommand(sessionId: "id; echo unsafe", workingDirectory: "/tmp/a b", transcriptPath: "/session", equal: "cd '/tmp/a b' && claude --resume 'id; echo unsafe' --fork-session")
            )
        )
    }
}
