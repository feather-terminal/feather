import Testing
import InstructionRunner
import InstructionBuilder

struct TabLifecycleTests {
    @Test
    func openingASecondTabSelectsItAndStartsItInTheFirstTabsDirectory() throws {
        // Given / When
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            setTabWorkingDirectoryAtIndex(0, to: "/Users/tester/projects/feather"),
            openTab(),

            // Then
            expectSidebarTitles(["Tab 1", "Tab 2"]),
            expectSidebarSelection([false, true]),
            expectTabStartedDirectoriesAtIndex(1, equal: ["/Users/tester/projects/feather"])
        ])
    }

    @Test
    func launchingOpensNoTabs() throws {
        // Given / When / Then
        try InstructionRunner.run([
            startApplication(),
            expectTabCount(0),
            expectSidebarTitles([]),
            expectWindowTitle("Feather")
        ])
    }

    @Test
    func theFirstTabStartsInTheHomeDirectory() throws {
        // Given / When
        try InstructionRunner.run([
            startApplication(),
            openTab(),

            // Then
            expectTabStartedDirectoriesAtIndex(0, equal: ["/Users/tester"])
        ])
    }

    @Test
    func quittingWithNoTabsOpenAsksNothing() throws {
        // Given / When
        try InstructionRunner.run([
            startApplication(),
            requestQuit(),

            // Then
            expectQuitAccepted(),
            expectConfirmationPrompts([]),
            expectNoWindowSnapshotsExist()
        ])
    }

    @Test
    func anHourlySnapshotWithNoTabsOpenWritesNothing() throws {
        // Given / When
        try InstructionRunner.run([
            startApplication(),
            advanceClockBySnapshotIntervals(2),

            // Then
            expectNoWindowSnapshotsExist(),
            expectNoTabSnapshotsExist()
        ])
    }

    @Test
    func clickingARowSwitchesTheSelectionAndTheWindowTitle() throws {
        // Given
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),

            // When
            clickTabAtIndex(0),

            // Then
            expectSidebarSelection([true, false]),
            expectWindowTitle("Feather — Tab 1")
        ])
    }

    @Test
    func renamingATabUpdatesItsRowAndRenamingItToBlankLeavesItAlone() throws {
        // Given
        try InstructionRunner.run([
            startApplication(),
            openTab(),

            // When
            renameTabAtIndex(0, to: "  notes  "),
            renameTabAtIndex(0, to: "   "),

            // Then
            expectSidebarTitles(["notes"]),
            expectWindowTitle("Feather — notes")
        ])
    }

    @Test
    func closingATabRemovesItOnlyWhenTheConfirmationIsAccepted() throws {
        // Given
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),

            // When
            closeTabAtIndex(1),
            declineOpenConfirmation(),

            // Then
            expectTabCount(2),
            expectTabNamedIsNotTerminated("Tab 2"),
            expectConfirmationPrompts([
                expectConfirmationPrompt(
                    message: "Close tab “Tab 2”?",
                    detail: "The shell running in this tab will be terminated."
                )
            ]),

            // When
            closeTabAtIndex(1),
            acceptOpenConfirmation(),

            // Then
            expectTabCount(1),
            expectTabNamedIsTerminated("Tab 2")
        ])
    }

    @Test
    func closingTheActiveMiddleTabSelectsTheOneBeforeIt() throws {
        // Given
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            openTab(),
            clickTabAtIndex(1),

            // When
            closeTabAtIndex(1),
            acceptOpenConfirmation(),

            // Then
            expectSidebarTitles(["Tab 1", "Tab 3"]),
            expectSidebarSelection([true, false])
        ])
    }

    @Test
    func closingATabOtherThanTheActiveOneKeepsTheSelection() throws {
        // Given
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            openTab(),

            // When
            closeTabAtIndex(1),
            acceptOpenConfirmation(),

            // Then
            expectSidebarTitles(["Tab 1", "Tab 3"]),
            expectSidebarSelection([false, true])
        ])
    }

    @Test
    func closingTheFirstTabSelectsTheOneAfterIt() throws {
        // Given
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            clickTabAtIndex(0),

            // When
            closeTabAtIndex(0),
            acceptOpenConfirmation(),

            // Then
            expectSidebarTitles(["Tab 2"]),
            expectSidebarSelection([true])
        ])
    }

    @Test
    func closingTheLastTabLeavesTheWindowOpenWithNoTabs() throws {
        // Given
        try InstructionRunner.run([
            startApplication(),
            openTab(),

            // When
            closeTabAtIndex(0),
            acceptOpenConfirmation(),

            // Then
            expectTabCount(0),
            expectSidebarTitles([]),
            expectWindowTitle("Feather")
        ])
    }

    @Test
    func quittingAsksAboutEveryOpenTab() throws {
        // Given
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),

            // When
            requestQuit(),
            acceptOpenConfirmation(),

            // Then
            expectQuitAccepted(),
            expectConfirmationPrompts([
                expectConfirmationPrompt(message: "Close Feather?", detail: "2 tabs will be closed.")
            ]),
            expectTabNamedIsTerminated("Tab 1"),
            expectTabNamedIsTerminated("Tab 2")
        ])
    }

    @Test
    func draggingATabToALaterPositionReordersTheSidebar() throws {
        // Given
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            openTab(),

            // When
            moveTab(fromIndex: 0, toIndex: 2),

            // Then
            expectSidebarTitles(["Tab 2", "Tab 3", "Tab 1"])
        ])
    }

    @Test
    func draggingATabToAnEarlierPositionReordersTheSidebar() throws {
        // Given
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            openTab(),

            // When
            moveTab(fromIndex: 2, toIndex: 0),

            // Then
            expectSidebarTitles(["Tab 3", "Tab 1", "Tab 2"])
        ])
    }

    @Test
    func theActiveTabStaysSelectedWhenAnotherTabIsDraggedPastIt() throws {
        // Given
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            openTab(),
            clickTabAtIndex(1),

            // When
            moveTab(fromIndex: 0, toIndex: 2),

            // Then
            expectSidebarTitles(["Tab 2", "Tab 3", "Tab 1"]),
            expectSidebarSelection([true, false, false])
        ])
    }

    @Test
    func draggingTheActiveTabItselfKeepsItSelectedAtItsNewPosition() throws {
        // Given
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            openTab(),
            clickTabAtIndex(0),

            // When
            moveTab(fromIndex: 0, toIndex: 2),

            // Then
            expectSidebarTitles(["Tab 2", "Tab 3", "Tab 1"]),
            expectSidebarSelection([false, false, true])
        ])
    }

    @Test
    func droppingATabOnItsOwnPositionChangesNothing() throws {
        // Given
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),

            // When
            moveTab(fromIndex: 1, toIndex: 1),

            // Then
            expectSidebarTitles(["Tab 1", "Tab 2"])
        ])
    }

    @Test
    func anOutOfRangeMoveIsIgnored() throws {
        // Given
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),

            // When
            moveTab(fromIndex: 0, toIndex: 5),

            // Then
            expectSidebarTitles(["Tab 1", "Tab 2"])
        ])
    }
}
