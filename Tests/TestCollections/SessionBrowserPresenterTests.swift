import Testing
import InstructionRunner
import InstructionBuilder

@MainActor
struct SessionBrowserPresenterTests {
    @Test
    func aTabWithNoAgentNeverAppearsAsASession() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                recordWindowSnapshot(),
                loadSessions()
            ),
            then(
                assertThatSessionBrowserRowCount(0),
                assertThatSessionBrowserCannotLoadMoreSessions()
            )
        )
    }

    @Test
    func theSameSessionSnapshottedTwiceAppearsOnlyOnce() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                setTabShellProcessIdentifierAtIndex(0, to: 4242),
                injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
                recordWindowSnapshot(),
                advanceClockByTimeInterval(3600),
                recordWindowSnapshot(),
                loadSessions()
            ),
            then(
                assertThatSessionBrowserRowCount(1),
                assertThatSessionBrowserRowNames(["Tab 1"]),
                assertThatSessionBrowserRowAgentDisplayNames(["Claude"])
            )
        )
    }

    @Test
    func theNewestWindowSnapshotDeterminesWhichSessionComesFirst() throws {
        try run(
            givenWhen(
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
                loadSessions()
            ),
            then(
                assertThatSessionBrowserRowAgentDisplayNames(["Codex", "Claude"])
            )
        )
    }

    @Test
    func loadingSessionsStartsWithTenMostRecentAndLoadsMoreOnDemand() throws {
        var actions = [startApplication(), openTab()]
        for index in 0..<15 {
            actions.append(setTabShellProcessIdentifierAtIndex(0, to: Int32(1000 + index)))
            actions.append(injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "session-\(index)", workingDirectory: "/Users/tester/projects/notes"))
            actions.append(recordWindowSnapshot())
            actions.append(advanceClockByTimeInterval(1))
        }
        actions.append(loadSessions())
        try run(
            givenWhen(actions),
            then(
                assertThatSessionBrowserRowCount(10),
                assertThatSessionBrowserCanLoadMoreSessions()
            ),
            when(
                loadMoreSessions()
            ),
            then(
                assertThatSessionBrowserRowCount(15),
                assertThatSessionBrowserRowsHaveDistinctTabSnapshotIdCount(15),
                assertThatSessionBrowserCannotLoadMoreSessions()
            )
        )
    }

    @Test
    func restoringTheSelectedSessionDelegatesToTheRestorer() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                setTabShellProcessIdentifierAtIndex(0, to: 4242),
                injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
                closeTabAtIndex(0),
                acceptOpenConfirmation(),
                loadSessions(),
                selectSessionAtIndex(0),
                restoreSelectedSession()
            ),
            then(
                assertThatTabCount(1),
                assertThatTabSentLinesAtIndex(0, equal: [
                    "cd /Users/tester/projects/notes && claude --resume 874c2fd1-6528-4160-8452-d655ecd863cc --fork-session"
                ])
            )
        )
    }

    @Test
    func restoringDoesNothingWhenNoSessionIsSelected() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                setTabShellProcessIdentifierAtIndex(0, to: 4242),
                injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
                closeTabAtIndex(0),
                acceptOpenConfirmation(),
                loadSessions(),
                restoreSelectedSession()
            ),
            then(
                assertThatTabCount(0)
            )
        )
    }
}
