import Testing
import InstructionRunner
import InstructionBuilder

struct SnapshotTests {
    @Test
    func closingATabWritesAWindowSnapshotCoveringEveryTabIncludingTheClosingOne() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            closeTabAtIndex(0),
            acceptOpenConfirmation(),
            expectWindowSnapshotCount(1),
            expectLastWindowSnapshotTabNames(["Tab 1", "Tab 2"])
        ])
    }

    @Test
    func closingATabWritesItsTabSnapshot() throws {
        try InstructionRunner.run([
            setTimeZoneOffsetSeconds(2 * 3600),
            startApplication(),
            openTab(),
            setTabWorkingDirectoryAtIndex(0, to: "/Users/tester/projects/feather"),
            closeTabAtIndex(0),
            acceptOpenConfirmation(),
            expectTabCount(0),
            expectMatchesFixture(scenario: "closing-a-tab")
        ])
    }

    @Test
    func startingAnAgentSessionWritesAWindowSnapshot() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            setTabShellProcessIdentifierAtIndex(0, to: 4242),
            injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
            setTabForegroundCommandRunningAtIndex(0),
            advanceClockByCommandPollIntervals(1),
            expectWindowSnapshotCount(1),
            expectLastTabSnapshotHasClaudeSessionWithId("874c2fd1-6528-4160-8452-d655ecd863cc")
        ])
    }

    @Test
    func startingAgentSessionsInTwoTabsDuringTheSamePollWritesOnlyOneSnapshot() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            setTabShellProcessIdentifierAtIndex(0, to: 4242),
            injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
            setTabShellProcessIdentifierAtIndex(1, to: 4343),
            injectClaudeSessionWithTranscriptForTabAtIndex(1, sessionId: "1a0b0f2e-0000-4000-8000-000000000001", workingDirectory: "/Users/tester/projects/other"),
            setTabForegroundCommandRunningAtIndex(0),
            setTabForegroundCommandRunningAtIndex(1),
            advanceClockByCommandPollIntervals(1),
            expectWindowSnapshotCount(1)
        ])
    }

    @Test
    func startingAnOrdinaryForegroundCommandWritesNoSnapshot() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            setTabForegroundCommandRunningAtIndex(0),
            advanceClockByCommandPollIntervals(1),
            expectNoWindowSnapshotsExist()
        ])
    }

    @Test
    func renamingATabWritesAWindowSnapshotCoveringEveryTab() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            renameTabAtIndex(0, to: "notes"),
            expectWindowSnapshotCount(1),
            expectLastWindowSnapshotTabNames(["notes", "Tab 2"])
        ])
    }

    @Test
    func renamingATabToBlankWritesNoSnapshot() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            renameTabAtIndex(0, to: "   "),
            expectNoWindowSnapshotsExist()
        ])
    }

    @Test
    func quittingWritesOneWindowSnapshotNamingEveryTabInSidebarOrder() throws {
        try InstructionRunner.run([
            setTimeZoneOffsetSeconds(2 * 3600),
            startApplication(),
            openTab(),
            openTab(),
            openTab(),
            requestQuit(),
            acceptOpenConfirmation(),
            expectWindowSnapshotCount(1),
            expectLastWindowSnapshotTabNames(["Tab 1", "Tab 2", "Tab 3"]),
            expectMatchesFixture(scenario: "quitting-with-three-tabs")
        ])
    }

    @Test
    func askingForASnapshotWritesOneOnlyWhenTheConfirmationIsAccepted() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            requestWindowSnapshot(),
            expectConfirmationPrompts([
                expectConfirmationPrompt(message: "Snapshot this window?", detail: "2 tabs will be saved.")
            ]),
            declineOpenConfirmation(),
            expectWindowSnapshotCount(0),
            requestWindowSnapshot(),
            acceptOpenConfirmation(),
            expectWindowSnapshotCount(1),
            expectLastWindowSnapshotTabNames(["Tab 1", "Tab 2"])
        ])
    }

    @Test
    func askingForASnapshotWithNoTabsOpenAsksNothing() throws {
        try InstructionRunner.run([
            startApplication(),
            requestWindowSnapshot(),
            expectWindowSnapshotCount(0),
            expectConfirmationPrompts([])
        ])
    }

    @Test
    func aTabWithNoAgentHasNoLastActiveTime() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            recordWindowSnapshot(),
            expectTabSnapshotsLastActiveAtOffsetsFromStart([nil])
        ])
    }

    @Test
    func aTabWithAnAgentKeepsTheTimeItWasOpenedAsItsLastActiveTime() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            setTabShellProcessIdentifierAtIndex(0, to: 4242),
            injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
            recordWindowSnapshot(),
            recordWindowSnapshot(),
            expectTabSnapshotsLastActiveAtOffsetsFromStart([0, 0])
        ])
    }

    @Test
    func aTabWithAnAgentThatWentQuietLongBeforeTheSnapshotIsLastActiveWhenItWentQuiet() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            setTabShellProcessIdentifierAtIndex(0, to: 4242),
            injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
            advanceClockByCommandPollIntervals(6),
            setTabLastOutputTimeToNowAtIndex(0),
            recordWindowSnapshot(),
            expectTabSnapshotsLastActiveAtOffsetsFromStart([60])
        ])
    }

    @Test
    func theOutputAShellPrintsWhenItStartsIsNotActivity() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            setTabShellProcessIdentifierAtIndex(0, to: 4242),
            injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
            advanceClockByTimeInterval(2.0),
            setTabLastOutputTimeToNowAtIndex(0),
            recordWindowSnapshot(),
            expectTabSnapshotsLastActiveAtOffsetsFromStart([0])
        ])
    }

    @Test
    func aStoreThatRefusesToWriteRefusesTheClose() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            setStoreRefusesWrites(),
            closeTabAtIndex(0),
            acceptOpenConfirmation(),
            expectTabCount(1),
            expectFailureMessages(["Could not save a snapshot of tab \u{201C}Tab 1\u{201D}."])
        ])
    }

    @Test
    func restoringATabBringsBackItsNameIdentifierAndDirectory() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            setTabWorkingDirectoryAtIndex(0, to: "/Users/tester/projects/notes"),
            renameTabAtIndex(0, to: "notes"),
            closeTabAtIndex(0),
            acceptOpenConfirmation(),
            restoreTabFromSnapshotAtIndex(0),
            expectSidebarTitles(["notes"]),
            expectTabAtIndexHasIdentitySameAsTabNamed(0, "notes"),
            expectTabStartedDirectoriesAtIndex(0, equal: ["/Users/tester/projects/notes"])
        ])
    }

    @Test
    func restoringAWindowBringsBackEveryTabInOrder() throws {
        try InstructionRunner.run([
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
            restoreWindowFromSnapshotAtIndex(0),
            expectSidebarTitles(["Tab 1", "Tab 2", "Tab 3"])
        ])
    }

    @Test
    func restoringTheSameTabTwiceGivesTheSecondCopyItsOwnIdentifier() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            renameTabAtIndex(0, to: "first"),
            closeTabAtIndex(0),
            acceptOpenConfirmation(),
            restoreTabFromSnapshotAtIndex(0),
            expectTabAtIndexHasIdentitySameAsTabNamed(0, "first"),
            restoreTabFromSnapshotAtIndex(0),
            expectTabAtIndexHasIdentityDifferentFromTabNamed(1, "first"),
            recordWindowSnapshot(),
            expectDistinctTabSnapshotIdentityCount(2)
        ])
    }

    @Test
    func restoringATabWithALiveClaudeSessionResumesItForked() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            setTabShellProcessIdentifierAtIndex(0, to: 4242),
            injectClaudeSessionWithTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
            recordWindowSnapshot(),
            closeTabAtIndex(0),
            acceptOpenConfirmation(),
            restoreTabFromSnapshotAtIndex(0),
            expectTabSentLinesAtIndex(0, equal: [
                "cd /Users/tester/projects/notes && claude --resume 874c2fd1-6528-4160-8452-d655ecd863cc --fork-session"
            ])
        ])
    }

    @Test
    func restoringATabWhoseTranscriptIsGoneSaysSoAndLaunchesNothing() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            setTabShellProcessIdentifierAtIndex(0, to: 4242),
            injectClaudeSessionWithoutTranscriptForTabAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
            recordWindowSnapshot(),
            closeTabAtIndex(0),
            acceptOpenConfirmation(),
            restoreTabFromSnapshotAtIndex(0),
            expectTabSentLinesAtIndex(0, equal: [
                "echo \"The Claude session in this tab is gone — its transcript no longer exists.\""
            ])
        ])
    }

    @Test
    func aResumedClaudeThatWroteNoTranscriptYetKeepsTheSessionTheTabWasRestoredFrom() throws {
        try InstructionRunner.run([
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
            recordWindowSnapshot(),
            expectLastTabSnapshotHasNoCodexSession(),
            expectLastTabSnapshotHasClaudeSessionWithId("874c2fd1-6528-4160-8452-d655ecd863cc")
        ])
    }

    @Test
    func collectingDropsExpiredSnapshots() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            stopWorkspace(),
            recordWindowSnapshot(),
            advanceClockByTimeInterval(2592000.0 + 3600.0),
            recordWindowSnapshot(),
            collectExpiredSnapshots(),
            expectWindowSnapshotCount(1),
            expectTabSnapshotCount(1)
        ])
    }

    @Test
    func reorderingTabsWritesNoSnapshot() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            openTab(),
            moveTab(fromIndex: 0, toIndex: 2),
            expectNoWindowSnapshotsExist(),
            expectNoTabSnapshotsExist()
        ])
    }

    @Test
    func aSnapshotTakenAfterReorderingTabsReflectsTheNewOrder() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            openTab(),
            moveTab(fromIndex: 0, toIndex: 2),
            recordWindowSnapshot(),
            expectWindowSnapshotCount(1),
            expectLastWindowSnapshotTabNames(["Tab 2", "Tab 3", "Tab 1"])
        ])
    }

    @Test
    func startingDeletesAnyLegacyScrollbackLeftOverFromAnOlderVersion() throws {
        try InstructionRunner.run([
            seedLegacyScrollbackLeftover(),
            startApplication(),
            expectLegacyScrollbackDirectoryWasDeleted()
        ])
    }

    @Test
    func theBrowserRestoresTheSelectedWindowOnlyAfterOneIsSelected() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            recordWindowSnapshot(),
            closeTabAtIndex(1),
            acceptOpenConfirmation(),
            closeTabAtIndex(0),
            acceptOpenConfirmation(),
            loadWindowSnapshots(),
            restoreSelectedWindowSnapshot(),
            expectTabCount(0),
            selectWindowSnapshotAtIndex(0),
            restoreSelectedWindowSnapshot(),
            expectSidebarTitles(["Tab 1", "Tab 2"])
        ])
    }
}
