import Testing
import InstructionRunner
import InstructionBuilder

@MainActor
struct TerminalSearchTests {
    @Test
    func aTermIsCountedAcrossEveryLineItAppearsOn() throws {
        try run(
            givenWhen(
                createStandaloneTerminalView(),
                feedStandaloneTerminalViewWithText("alpha\r\nbeta\r\nalpha\r\n"),
                openNewSearchSessionOnStandaloneTerminalView(),
                searchLookFor("alpha")
            ),
            then(
                assertThatSearchIndexIs(1, totalMatches: 2)
            )
        )
    }

    @Test
    func steppingForwardMovesToTheNextMatch() throws {
        try run(
            givenWhen(
                createStandaloneTerminalView(),
                feedStandaloneTerminalViewWithText("alpha\r\nbeta\r\nalpha\r\n"),
                openNewSearchSessionOnStandaloneTerminalView(),
                searchLookFor("alpha"),
                searchNext()
            ),
            then(
                assertThatSearchIndexIs(2, totalMatches: 2)
            )
        )
    }

    @Test
    func steppingBackwardsReturnsToTheEarlierMatch() throws {
        try run(
            givenWhen(
                createStandaloneTerminalView(),
                feedStandaloneTerminalViewWithText("alpha\r\nbeta\r\nalpha\r\n"),
                openNewSearchSessionOnStandaloneTerminalView(),
                searchLookFor("alpha"),
                searchNext(),
                searchPrevious()
            ),
            then(
                assertThatSearchIndexIs(1, totalMatches: 2)
            )
        )
    }

    @Test
    func aTermThatIsNowhereOnScreenReportsNoMatches() throws {
        try run(
            givenWhen(
                createStandaloneTerminalView(),
                feedStandaloneTerminalViewWithText("alpha\r\nbeta\r\n"),
                openNewSearchSessionOnStandaloneTerminalView(),
                searchLookFor("gamma")
            ),
            then(
                assertThatSearchIndexIs(0, totalMatches: 0)
            )
        )
    }

    @Test
    func aFoundMatchIsSelectedInTheTerminal() throws {
        try run(
            givenWhen(
                createStandaloneTerminalView(),
                feedStandaloneTerminalViewWithText("alpha\r\nbeta\r\n"),
                openNewSearchSessionOnStandaloneTerminalView(),
                searchLookFor("beta")
            ),
            then(
                assertThatStandaloneTerminalViewSelectionEquals("beta")
            )
        )
    }

    @Test
    func endingTheSearchDropsTheHighlight() throws {
        try run(
            givenWhen(
                createStandaloneTerminalView(),
                feedStandaloneTerminalViewWithText("alpha\r\nbeta\r\n"),
                openNewSearchSessionOnStandaloneTerminalView(),
                searchLookFor("beta"),
                searchEnd()
            ),
            then(
                assertThatStandaloneTerminalViewHasNoActiveSelection()
            )
        )
    }

    @Test
    func aSearchPickedBackUpKeepsItsMatchesAndItsHighlight() throws {
        try run(
            givenWhen(
                createStandaloneTerminalView(),
                feedStandaloneTerminalViewWithText("alpha\r\nbeta\r\nalpha\r\n"),
                openNewSearchSessionOnStandaloneTerminalView(),
                searchLookFor("alpha"),
                resumeSearchSessionWithTermOnStandaloneTerminalView("alpha")
            ),
            then(
                assertThatSearchIndexIs(1, totalMatches: 2),
                assertThatStandaloneTerminalViewSelectionEquals("alpha")
            )
        )
    }

    @Test
    func aSearchPickedBackUpStepsOnFromTheMatchItLeftOff() throws {
        try run(
            givenWhen(
                createStandaloneTerminalView(),
                feedStandaloneTerminalViewWithText("alpha\r\nbeta\r\nalpha\r\n"),
                openNewSearchSessionOnStandaloneTerminalView(),
                searchLookFor("alpha"),
                resumeSearchSessionWithTermOnStandaloneTerminalView("alpha"),
                searchNext()
            ),
            then(
                assertThatSearchIndexIs(2, totalMatches: 2)
            )
        )
    }
}
