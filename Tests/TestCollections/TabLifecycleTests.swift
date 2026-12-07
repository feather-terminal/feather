import Testing
import InstructionRunner
import InstructionBuilder

@MainActor
struct TabLifecycleTests {
    @Test
    func openingASecondTabSelectsItAndStartsItInTheFirstTabsDirectory() throws {
        try run(
            given(
                startApplication(),
                openTab(),
                setTabWorkingDirectoryAtIndex(0, to: "/Users/tester/projects/feather"),
                openTab()
            ),
            then(
                assertThatSidebarTitles(["Tab 1", "Tab 2"]),
                assertThatSidebarSelection([false, true]),
                assertThatTabStartedDirectoriesAtIndex(1, equal: ["/Users/tester/projects/feather"])
            )
        )
    }

    @Test
    func launchingOpensNoTabs() throws {
        try run(
            givenWhen(
                startApplication()
            ),
            then(
                assertThatTabCount(0),
                assertThatSidebarTitles([]),
                assertThatWindowTitle("Feather")
            )
        )
    }

    @Test
    func theFirstTabStartsInTheHomeDirectory() throws {
        try run(
            given(
                startApplication(),
                openTab()
            ),
            then(
                assertThatTabStartedDirectoriesAtIndex(0, equal: ["/Users/tester"])
            )
        )
    }

    @Test
    func quittingWithNoTabsOpenAsksNothing() throws {
        try run(
            given(
                startApplication(),
                requestQuit()
            ),
            then(
                assertThatQuitAccepted(),
                assertThatConfirmationPrompts([]),
                assertThatNoWindowSnapshotsExist()
            )
        )
    }

    @Test
    func clickingARowSwitchesTheSelectionAndTheWindowTitle() throws {
        try run(
            given(
                startApplication(),
                openTab(),
                openTab()
            ),
            when(
                clickTabAtIndex(0)
            ),
            then(
                assertThatSidebarSelection([true, false]),
                assertThatWindowTitle("Feather — Tab 1")
            )
        )
    }

    @Test
    func renamingATabUpdatesItsRowAndRenamingItToBlankLeavesItAlone() throws {
        try run(
            given(
                startApplication(),
                openTab()
            ),
            when(
                renameTabAtIndex(0, to: "  notes  "),
                renameTabAtIndex(0, to: "   ")
            ),
            then(
                assertThatSidebarTitles(["notes"]),
                assertThatWindowTitle("Feather — notes")
            )
        )
    }

    @Test
    func closingATabRemovesItOnlyWhenTheConfirmationIsAccepted() throws {
        try run(
            given(
                startApplication(),
                openTab(),
                openTab()
            ),
            when(
                closeTabAtIndex(1),
                declineOpenConfirmation()
            ),
            then(
                assertThatTabCount(2),
                assertThatTabNamedIsNotTerminated("Tab 2"),
                assertThatConfirmationPrompts([
                    expectConfirmationPrompt(
                        message: "Close tab “Tab 2”?",
                        detail: "The shell running in this tab will be terminated."
                    )
                ])
            ),
            when(
                closeTabAtIndex(1),
                acceptOpenConfirmation()
            ),
            then(
                assertThatTabCount(1),
                assertThatTabNamedIsTerminated("Tab 2")
            )
        )
    }

    @Test
    func closingTheActiveMiddleTabSelectsTheOneBeforeIt() throws {
        try run(
            given(
                startApplication(),
                openTab(),
                openTab(),
                openTab(),
                clickTabAtIndex(1)
            ),
            when(
                closeTabAtIndex(1),
                acceptOpenConfirmation()
            ),
            then(
                assertThatSidebarTitles(["Tab 1", "Tab 3"]),
                assertThatSidebarSelection([true, false])
            )
        )
    }

    @Test
    func closingATabOtherThanTheActiveOneKeepsTheSelection() throws {
        try run(
            given(
                startApplication(),
                openTab(),
                openTab(),
                openTab()
            ),
            when(
                closeTabAtIndex(1),
                acceptOpenConfirmation()
            ),
            then(
                assertThatSidebarTitles(["Tab 1", "Tab 3"]),
                assertThatSidebarSelection([false, true])
            )
        )
    }

    @Test
    func closingTheFirstTabSelectsTheOneAfterIt() throws {
        try run(
            given(
                startApplication(),
                openTab(),
                openTab(),
                clickTabAtIndex(0)
            ),
            when(
                closeTabAtIndex(0),
                acceptOpenConfirmation()
            ),
            then(
                assertThatSidebarTitles(["Tab 2"]),
                assertThatSidebarSelection([true])
            )
        )
    }

    @Test
    func closingTheLastTabLeavesTheWindowOpenWithNoTabs() throws {
        try run(
            given(
                startApplication(),
                openTab()
            ),
            when(
                closeTabAtIndex(0),
                acceptOpenConfirmation()
            ),
            then(
                assertThatTabCount(0),
                assertThatSidebarTitles([]),
                assertThatWindowTitle("Feather")
            )
        )
    }

    @Test
    func quittingAsksAboutEveryOpenTab() throws {
        try run(
            given(
                startApplication(),
                openTab(),
                openTab()
            ),
            when(
                requestQuit(),
                acceptOpenConfirmation()
            ),
            then(
                assertThatQuitAccepted(),
                assertThatConfirmationPrompts([
                    expectConfirmationPrompt(message: "Close Feather?", detail: "2 tabs will be closed.")
                ]),
                assertThatTabNamedIsTerminated("Tab 1"),
                assertThatTabNamedIsTerminated("Tab 2")
            )
        )
    }

    @Test
    func draggingATabToALaterPositionReordersTheSidebar() throws {
        try run(
            given(
                startApplication(),
                openTab(),
                openTab(),
                openTab()
            ),
            when(
                moveTab(fromIndex: 0, toIndex: 2)
            ),
            then(
                assertThatSidebarTitles(["Tab 2", "Tab 3", "Tab 1"])
            )
        )
    }

    @Test
    func draggingATabToAnEarlierPositionReordersTheSidebar() throws {
        try run(
            given(
                startApplication(),
                openTab(),
                openTab(),
                openTab()
            ),
            when(
                moveTab(fromIndex: 2, toIndex: 0)
            ),
            then(
                assertThatSidebarTitles(["Tab 3", "Tab 1", "Tab 2"])
            )
        )
    }

    @Test
    func theActiveTabStaysSelectedWhenAnotherTabIsDraggedPastIt() throws {
        try run(
            given(
                startApplication(),
                openTab(),
                openTab(),
                openTab(),
                clickTabAtIndex(1)
            ),
            when(
                moveTab(fromIndex: 0, toIndex: 2)
            ),
            then(
                assertThatSidebarTitles(["Tab 2", "Tab 3", "Tab 1"]),
                assertThatSidebarSelection([true, false, false])
            )
        )
    }

    @Test
    func draggingTheActiveTabItselfKeepsItSelectedAtItsNewPosition() throws {
        try run(
            given(
                startApplication(),
                openTab(),
                openTab(),
                openTab(),
                clickTabAtIndex(0)
            ),
            when(
                moveTab(fromIndex: 0, toIndex: 2)
            ),
            then(
                assertThatSidebarTitles(["Tab 2", "Tab 3", "Tab 1"]),
                assertThatSidebarSelection([false, false, true])
            )
        )
    }

    @Test
    func droppingATabOnItsOwnPositionChangesNothing() throws {
        try run(
            given(
                startApplication(),
                openTab(),
                openTab()
            ),
            when(
                moveTab(fromIndex: 1, toIndex: 1)
            ),
            then(
                assertThatSidebarTitles(["Tab 1", "Tab 2"])
            )
        )
    }

    @Test
    func anOutOfRangeMoveIsIgnored() throws {
        try run(
            given(
                startApplication(),
                openTab(),
                openTab()
            ),
            when(
                moveTab(fromIndex: 0, toIndex: 5)
            ),
            then(
                assertThatSidebarTitles(["Tab 1", "Tab 2"])
            )
        )
    }
}
