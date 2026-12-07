import Testing
import InstructionRunner
import InstructionBuilder

@MainActor
struct SnapshotTests {
    @Test
    func closingATabWritesAWindowSnapshotCoveringEveryTabIncludingTheClosingOne() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                openTab(),
                closeTabAtIndex(0),
                acceptOpenConfirmation()
            ),
            then(
                assertThatWindowSnapshotCount(1),
                assertThatLastWindowSnapshotTabNames(["Tab 1", "Tab 2"])
            )
        )
    }

    @Test
    func closingATabWritesItsTabSnapshot() throws {
        try run(
            givenWhen(
                setTimeZoneOffsetSeconds(2 * 3600),
                startApplication(),
                openTab(),
                setTabWorkingDirectoryAtIndex(0, to: "/Users/tester/projects/feather"),
                closeTabAtIndex(0),
                acceptOpenConfirmation()
            ),
            then(
                assertThatTabCount(0),
                assertThatMatchesFixture(scenario: "closing-a-tab")
            )
        )
    }

    @Test
    func startingAnAgentSessionWritesAWindowSnapshot() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                setTabShellProcessIdentifierAtIndex(0, to: 4242),
                injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
                setTabForegroundCommandRunningAtIndex(0),
                advanceClockByCommandPollIntervals(1)
            ),
            then(
                assertThatWindowSnapshotCount(1),
                assertThatLastTabSnapshotHasClaudeSessionWithId("874c2fd1-6528-4160-8452-d655ecd863cc")
            )
        )
    }

    @Test
    func startingAgentSessionsInTwoTabsDuringTheSamePollWritesOnlyOneSnapshot() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                openTab(),
                setTabShellProcessIdentifierAtIndex(0, to: 4242),
                injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
                setTabShellProcessIdentifierAtIndex(1, to: 4343),
                injectClaudeSessionWithTranscriptForTabAtIndex(1, sessionId: "1a0b0f2e-0000-4000-8000-000000000001", workingDirectory: "/Users/tester/projects/other"),
                setTabForegroundCommandRunningAtIndex(0),
                setTabForegroundCommandRunningAtIndex(1),
                advanceClockByCommandPollIntervals(1)
            ),
            then(
                assertThatWindowSnapshotCount(1)
            )
        )
    }

    @Test
    func startingAnOrdinaryForegroundCommandWritesNoSnapshot() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                setTabForegroundCommandRunningAtIndex(0),
                advanceClockByCommandPollIntervals(1)
            ),
            then(
                assertThatNoWindowSnapshotsExist()
            )
        )
    }

    @Test
    func renamingATabWritesAWindowSnapshotCoveringEveryTab() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                openTab(),
                renameTabAtIndex(0, to: "notes")
            ),
            then(
                assertThatWindowSnapshotCount(1),
                assertThatLastWindowSnapshotTabNames(["notes", "Tab 2"])
            )
        )
    }

    @Test
    func renamingATabToBlankWritesNoSnapshot() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                renameTabAtIndex(0, to: "   ")
            ),
            then(
                assertThatNoWindowSnapshotsExist()
            )
        )
    }

    @Test
    func quittingWritesOneWindowSnapshotNamingEveryTabInSidebarOrder() throws {
        try run(
            givenWhen(
                setTimeZoneOffsetSeconds(2 * 3600),
                startApplication(),
                openTab(),
                openTab(),
                openTab(),
                requestQuit(),
                acceptOpenConfirmation()
            ),
            then(
                assertThatWindowSnapshotCount(1),
                assertThatLastWindowSnapshotTabNames(["Tab 1", "Tab 2", "Tab 3"]),
                assertThatMatchesFixture(scenario: "quitting-with-three-tabs")
            )
        )
    }

    @Test
    func askingForASnapshotWritesOneOnlyWhenTheConfirmationIsAccepted() throws {
        try run(
            given(
                startApplication(),
                openTab(),
                openTab(),
                requestWindowSnapshot()
            ),
            then(
                assertThatConfirmationPrompts([
                    expectConfirmationPrompt(message: "Snapshot this window?", detail: "2 tabs will be saved.")
                ])
            ),
            when(
                declineOpenConfirmation()
            ),
            then(
                assertThatWindowSnapshotCount(0)
            ),
            when(
                requestWindowSnapshot(),
                acceptOpenConfirmation()
            ),
            then(
                assertThatWindowSnapshotCount(1),
                assertThatLastWindowSnapshotTabNames(["Tab 1", "Tab 2"])
            )
        )
    }

    @Test
    func askingForASnapshotWithNoTabsOpenAsksNothing() throws {
        try run(
            givenWhen(
                startApplication(),
                requestWindowSnapshot()
            ),
            then(
                assertThatWindowSnapshotCount(0),
                assertThatConfirmationPrompts([])
            )
        )
    }

    @Test
    func aTabWithNoAgentHasNoLastActiveTime() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                recordWindowSnapshot()
            ),
            then(
                assertThatTabSnapshotsLastActiveAtOffsetsFromStart([nil])
            )
        )
    }

    @Test
    func aTabWithAnAgentKeepsTheTimeItWasOpenedAsItsLastActiveTime() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                setTabShellProcessIdentifierAtIndex(0, to: 4242),
                injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
                recordWindowSnapshot(),
                recordWindowSnapshot()
            ),
            then(
                assertThatTabSnapshotsLastActiveAtOffsetsFromStart([0, 0])
            )
        )
    }

    @Test
    func aTabWithAnAgentThatWentQuietLongBeforeTheSnapshotIsLastActiveWhenItWentQuiet() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                setTabShellProcessIdentifierAtIndex(0, to: 4242),
                injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
                advanceClockByCommandPollIntervals(6),
                setTabLastOutputTimeToNowAtIndex(0),
                recordWindowSnapshot()
            ),
            then(
                assertThatTabSnapshotsLastActiveAtOffsetsFromStart([60])
            )
        )
    }

    @Test
    func theOutputAShellPrintsWhenItStartsIsNotActivity() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                setTabShellProcessIdentifierAtIndex(0, to: 4242),
                injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
                advanceClockByTimeInterval(2.0),
                setTabLastOutputTimeToNowAtIndex(0),
                recordWindowSnapshot()
            ),
            then(
                assertThatTabSnapshotsLastActiveAtOffsetsFromStart([0])
            )
        )
    }

    @Test
    func aStoreThatRefusesToWriteRefusesTheClose() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                setStoreRefusesWrites(),
                closeTabAtIndex(0),
                acceptOpenConfirmation()
            ),
            then(
                assertThatTabCount(1),
                assertThatFailureMessages(["Could not save a snapshot of tab \u{201C}Tab 1\u{201D}."])
            )
        )
    }

    @Test
    func restoringATabBringsBackItsNameIdentifierAndDirectory() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                setTabWorkingDirectoryAtIndex(0, to: "/Users/tester/projects/notes"),
                renameTabAtIndex(0, to: "notes"),
                closeTabAtIndex(0),
                acceptOpenConfirmation(),
                restoreTabFromSnapshotAtIndex(0)
            ),
            then(
                assertThatSidebarTitles(["notes"]),
                assertThatTabAtIndexHasIdentitySameAsTabNamed(0, "notes"),
                assertThatTabStartedDirectoriesAtIndex(0, equal: ["/Users/tester/projects/notes"])
            )
        )
    }

    @Test
    func restoringAWindowBringsBackEveryTabInOrder() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                openTab(),
                openTab(),
                recordWindowSnapshot(),
                closeTabAtIndex(2),
                acceptOpenConfirmation(),
                closeTabAtIndex(1),
                acceptOpenConfirmation(),
                closeTabAtIndex(0),
                acceptOpenConfirmation(),
                restoreWindowFromSnapshotAtIndex(0)
            ),
            then(
                assertThatSidebarTitles(["Tab 1", "Tab 2", "Tab 3"])
            )
        )
    }

    @Test
    func restoringTheSameTabTwiceGivesTheSecondCopyItsOwnIdentifier() throws {
        try run(
            given(
                startApplication(),
                openTab(),
                renameTabAtIndex(0, to: "first"),
                closeTabAtIndex(0),
                acceptOpenConfirmation(),
                restoreTabFromSnapshotAtIndex(0)
            ),
            then(
                assertThatTabAtIndexHasIdentitySameAsTabNamed(0, "first")
            ),
            when(
                restoreTabFromSnapshotAtIndex(0)
            ),
            then(
                assertThatTabAtIndexHasIdentityDifferentFromTabNamed(1, "first")
            ),
            when(
                recordWindowSnapshot()
            ),
            then(
                assertThatDistinctTabSnapshotIdentityCount(2)
            )
        )
    }

    @Test
    func restoringATabWithALiveClaudeSessionResumesItForked() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                setTabShellProcessIdentifierAtIndex(0, to: 4242),
                injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
                recordWindowSnapshot(),
                closeTabAtIndex(0),
                acceptOpenConfirmation(),
                restoreTabFromSnapshotAtIndex(0)
            ),
            then(
                assertThatTabSentLinesAtIndex(0, equal: [
                    "cd /Users/tester/projects/notes && claude --resume 874c2fd1-6528-4160-8452-d655ecd863cc --fork-session"
                ])
            )
        )
    }

    @Test
    func restoringATabWhoseClaudeNeverWroteATranscriptSaysTheSessionHadNoMessages() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                setTabShellProcessIdentifierAtIndex(0, to: 4242),
                injectClaudeSessionWithoutTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
                recordWindowSnapshot(),
                closeTabAtIndex(0),
                acceptOpenConfirmation(),
                restoreTabFromSnapshotAtIndex(0)
            ),
            then(
                assertThatTabSentLinesAtIndex(0, equal: [
                    "echo \"The Claude session in this tab had no messages, so Claude never wrote a transcript to resume.\""
                ])
            )
        )
    }

    @Test
    func restoringATabWhoseClaudeTranscriptWasDeletedSaysTheTranscriptIsGone() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                setTabShellProcessIdentifierAtIndex(0, to: 4242),
                injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
                recordWindowSnapshot(),
                closeTabAtIndex(0),
                acceptOpenConfirmation(),
                clearClaudeTranscriptPaths(),
                restoreTabFromLastSnapshot()
            ),
            then(
                assertThatTabSentLinesAtIndex(0, equal: [
                    "echo \"The Claude session in this tab is gone — its transcript no longer exists.\""
                ])
            )
        )
    }

    @Test
    func aResumedClaudeThatWroteNoTranscriptYetKeepsTheSessionTheTabWasRestoredFrom() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                stopWorkspace(),
                setTabShellProcessIdentifierAtIndex(0, to: 4242),
                injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
                recordWindowSnapshot(),
                closeTabAtIndex(0),
                acceptOpenConfirmation(),
                restoreTabFromSnapshotAtIndex(0),
                setTabShellProcessIdentifierAtIndex(0, to: 4343),
                injectClaudeSessionWithoutTranscriptForTabAtIndex(0, sessionId: "1a0b0f2e-0000-4000-8000-000000000001", workingDirectory: "/Users/tester/projects/notes"),
                advanceClockByTimeInterval(60),
                setTabLastOutputTimeToNowAtIndex(0),
                recordWindowSnapshot()
            ),
            then(
                assertThatLastTabSnapshotHasNoCodexSession(),
                assertThatLastTabSnapshotHasClaudeSessionWithId("874c2fd1-6528-4160-8452-d655ecd863cc")
            )
        )
    }

    @Test
    func collectingDropsExpiredSnapshots() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                stopWorkspace(),
                recordWindowSnapshot(),
                advanceClockByTimeInterval(2592000.0 + 3600.0),
                recordWindowSnapshot(),
                collectExpiredSnapshots()
            ),
            then(
                assertThatWindowSnapshotCount(1),
                assertThatTabSnapshotCount(1)
            )
        )
    }

    @Test
    func reorderingTabsWritesNoSnapshot() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                openTab(),
                openTab(),
                moveTab(fromIndex: 0, toIndex: 2)
            ),
            then(
                assertThatNoWindowSnapshotsExist(),
                assertThatNoTabSnapshotsExist()
            )
        )
    }

    @Test
    func aSnapshotTakenAfterReorderingTabsReflectsTheNewOrder() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                openTab(),
                openTab(),
                moveTab(fromIndex: 0, toIndex: 2),
                recordWindowSnapshot()
            ),
            then(
                assertThatWindowSnapshotCount(1),
                assertThatLastWindowSnapshotTabNames(["Tab 2", "Tab 3", "Tab 1"])
            )
        )
    }

    @Test
    func theBrowserRestoresTheSelectedWindowOnlyAfterOneIsSelected() throws {
        try run(
            given(
                startApplication(),
                openTab(),
                openTab(),
                recordWindowSnapshot(),
                closeTabAtIndex(1),
                acceptOpenConfirmation(),
                closeTabAtIndex(0),
                acceptOpenConfirmation(),
                loadWindowSnapshots(),
                restoreSelectedWindowSnapshot()
            ),
            then(
                assertThatTabCount(0)
            ),
            when(
                selectWindowSnapshotAtIndex(0),
                restoreSelectedWindowSnapshot()
            ),
            then(
                assertThatSidebarTitles(["Tab 1", "Tab 2"])
            )
        )
    }
}
