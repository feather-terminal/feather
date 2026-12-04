import Foundation
import Testing
import InstructionRunner
import InstructionBuilder

struct CodexSnapshotTests {
    private static let sessionId = "874c2fd1-6528-4160-8452-d655ecd863cc"
    private static let workingDirectory = "/Users/tester/projects/feather"
    private static let transcriptPath = "/Users/tester/.codex/sessions/2026/10/07/rollout-test.jsonl"

    @Test
    func restoreCodexTabForksSession() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            setTabShellProcessIdentifierAtIndex(0, to: 4242),
            injectCodexSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/feather", transcriptPath: "/Users/tester/.codex/sessions/2026/10/07/rollout-test.jsonl"),
            recordWindowSnapshot(),
            closeTabAtIndex(0),
            acceptOpenConfirmation(),
            expectLastTabSnapshotHasCodexSessionWithId(Self.sessionId, workingDirectory: Self.workingDirectory, transcriptPath: Self.transcriptPath),
            expectLastTabSnapshotClaudeSessionIsNil(),
            restoreTabFromLastSnapshot(),
            expectTabAtIndexHasResumeCommandEqual(0, to: "cd /Users/tester/projects/feather && codex fork --no-daemon 874c2fd1-6528-4160-8452-d655ecd863cc"),
            expectTabAtIndexIsAwaitingFirstVisit(0),
            expectTabSentLinesAtIndex(0, equal: [
                "cd /Users/tester/projects/feather && codex fork --no-daemon 874c2fd1-6528-4160-8452-d655ecd863cc"
            ])
        ])
    }

    @Test
    func restoreWindowWithProviderCommands() throws {
        try InstructionRunner.run([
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
            restoreWindowFromSnapshotAtIndex(0),
            expectTabSentLinesAtIndex(0, equal: [
                "cd /Users/tester/projects/feather && codex fork --no-daemon 874c2fd1-6528-4160-8452-d655ecd863cc"
            ]),
            expectTabSentLinesAtIndex(1, equal: [
                "cd /claude && claude --resume claude-id --fork-session"
            ])
        ])
    }

    @Test
    func displayMissingTranscriptWithoutLaunchingCodex() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            setTabShellProcessIdentifierAtIndex(0, to: 4242),
            injectCodexSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/feather", transcriptPath: "/Users/tester/.codex/sessions/2026/10/07/rollout-test.jsonl"),
            recordWindowSnapshot(),
            closeTabAtIndex(0),
            acceptOpenConfirmation(),
            clearCodexTranscriptPaths(),
            restoreTabFromLastSnapshot(),
            expectTabSentLinesAtIndex(0, equal: [
                "echo \"The Codex session in this tab is gone — its transcript no longer exists.\""
            ])
        ])
    }

    @Test
    func recordCodexSessionAcrossHourlySnapshots() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            recordWindowSnapshot(),
            setTabShellProcessIdentifierAtIndex(0, to: 4242),
            injectCodexSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/feather", transcriptPath: "/Users/tester/.codex/sessions/2026/10/07/rollout-test.jsonl"),
            recordWindowSnapshot(),
            expectTabSnapshotsCodexSessions([nil, codexSession(sessionId: Self.sessionId, workingDirectory: Self.workingDirectory, transcriptPath: Self.transcriptPath)])
        ])
    }

    @Test
    func retainSavedSessionUntilForkTranscriptExists() throws {
        let forkSessionId = UUID().uuidString
        let forkWorkingDirectory = "/fork"
        let forkTranscriptPath = "/fork.jsonl"

        try InstructionRunner.run([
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
            recordWindowSnapshot(),
            expectLastWindowSnapshotFirstTabHasCodexSessionWithId(Self.sessionId, workingDirectory: Self.workingDirectory, transcriptPath: Self.transcriptPath),

            injectCodexSessionWithTranscriptForTabAtIndex(0, sessionId: forkSessionId, workingDirectory: forkWorkingDirectory, transcriptPath: forkTranscriptPath),
            recordWindowSnapshot(),
            expectLastWindowSnapshotFirstTabHasCodexSessionWithId(forkSessionId, workingDirectory: forkWorkingDirectory, transcriptPath: forkTranscriptPath)
        ])
    }

    @Test
    func decodeSnapshotWithoutCodexMetadata() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            recordWindowSnapshot(),
            expectLastTabSnapshotDecodedWithoutCodexField()
        ])
    }

    @Test
    func restoreCommandsQuoteDirectoriesAndClaudeIdentifiers() throws {
        try InstructionRunner.run([
            startApplication(),
            expectAgentSessionCodexResumeCommand(sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/tmp/Bart's projects; echo unsafe", transcriptPath: "/session", equal: "cd '/tmp/Bart'\"'\"'s projects; echo unsafe' && codex fork --no-daemon 874c2fd1-6528-4160-8452-d655ecd863cc"),
            expectAgentSessionClaudeResumeCommand(sessionId: "id; echo unsafe", workingDirectory: "/tmp/a b", transcriptPath: "/session", equal: "cd '/tmp/a b' && claude --resume 'id; echo unsafe' --fork-session")
        ])
    }
}
