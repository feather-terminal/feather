import Testing
import InstructionRunner
import InstructionBuilder

struct SessionBrowserPresenterTests {
    @Test
    func aTabWithNoAgentNeverAppearsAsASession() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            recordWindowSnapshot(),
            loadSessions(),
            expectSessionBrowserRowCount(0),
            expectSessionBrowserCannotLoadMoreSessions()
        ])
    }

    @Test
    func theSameSessionSnapshottedTwiceAppearsOnlyOnce() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            setTabShellProcessIdentifierAtIndex(0, to: 4242),
            injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
            recordWindowSnapshot(),
            advanceClockBySnapshotIntervals(1),
            recordWindowSnapshot(),
            loadSessions(),
            expectSessionBrowserRowCount(1),
            expectSessionBrowserRowNames(["Tab 1"]),
            expectSessionBrowserRowAgentDisplayNames(["Claude"])
        ])
    }

    @Test
    func theNewestWindowSnapshotDeterminesWhichSessionComesFirst() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            setTabShellProcessIdentifierAtIndex(0, to: 4242),
            injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "claude-session", workingDirectory: "/Users/tester/projects/notes"),
            recordWindowSnapshot(),
            advanceClockByTimeInterval(60),
            closeTabAtIndex(0),
            acceptOpenConfirmation(),
            advanceClockByTimeInterval(60),
            openTab(),
            setTabShellProcessIdentifierAtIndex(0, to: 4343),
            injectCodexSessionWithTranscriptForTabAtIndex(0, sessionId: "00000000-0000-0000-0000-000000000099", workingDirectory: "/Users/tester/projects/newer"),
            recordWindowSnapshot(),
            loadSessions(),
            expectSessionBrowserRowAgentDisplayNames(["Codex", "Claude"])
        ])
    }

    @Test
    func loadingSessionsStartsWithTenMostRecentAndLoadsMoreOnDemand() throws {
        var instructions = [startApplication(), openTab()]
        for index in 0..<15 {
            instructions.append(setTabShellProcessIdentifierAtIndex(0, to: Int32(1000 + index)))
            instructions.append(injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "session-\(index)", workingDirectory: "/Users/tester/projects/notes"))
            instructions.append(recordWindowSnapshot())
            instructions.append(advanceClockByTimeInterval(1))
        }
        instructions.append(contentsOf: [
            loadSessions(),
            expectSessionBrowserRowCount(10),
            expectSessionBrowserCanLoadMoreSessions(),
            loadMoreSessions(),
            expectSessionBrowserRowCount(15),
            expectSessionBrowserRowsHaveDistinctTabSnapshotIdCount(15),
            expectSessionBrowserCannotLoadMoreSessions()
        ])
        try InstructionRunner.run(instructions)
    }

    @Test
    func restoringTheSelectedSessionDelegatesToTheRestorer() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            setTabShellProcessIdentifierAtIndex(0, to: 4242),
            injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
            closeTabAtIndex(0),
            acceptOpenConfirmation(),
            loadSessions(),
            selectSessionAtIndex(0),
            restoreSelectedSession(),
            expectTabCount(1),
            expectTabSentLinesAtIndex(0, equal: [
                "cd /Users/tester/projects/notes && claude --resume 874c2fd1-6528-4160-8452-d655ecd863cc --fork-session"
            ])
        ])
    }

    @Test
    func restoringDoesNothingWhenNoSessionIsSelected() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            setTabShellProcessIdentifierAtIndex(0, to: 4242),
            injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
            closeTabAtIndex(0),
            acceptOpenConfirmation(),
            loadSessions(),
            restoreSelectedSession(),
            expectTabCount(0)
        ])
    }
}
