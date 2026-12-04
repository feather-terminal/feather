import Testing
import InstructionRunner
import InstructionBuilder

@MainActor
struct TerminalSearchTests {
    @Test
    func aTermIsCountedAcrossEveryLineItAppearsOn() throws {
        try InstructionRunner.run([
            createStandaloneTerminalView(),
            feedStandaloneTerminalViewWithText("alpha\r\nbeta\r\nalpha\r\n"),
            openNewSearchSessionOnStandaloneTerminalView(),
            searchLookFor("alpha"),
            expectSearchIndexIs(1, totalMatches: 2)
        ])
    }

    @Test
    func steppingForwardMovesToTheNextMatch() throws {
        try InstructionRunner.run([
            createStandaloneTerminalView(),
            feedStandaloneTerminalViewWithText("alpha\r\nbeta\r\nalpha\r\n"),
            openNewSearchSessionOnStandaloneTerminalView(),
            searchLookFor("alpha"),
            searchNext(),
            expectSearchIndexIs(2, totalMatches: 2)
        ])
    }

    @Test
    func steppingBackwardsReturnsToTheEarlierMatch() throws {
        try InstructionRunner.run([
            createStandaloneTerminalView(),
            feedStandaloneTerminalViewWithText("alpha\r\nbeta\r\nalpha\r\n"),
            openNewSearchSessionOnStandaloneTerminalView(),
            searchLookFor("alpha"),
            searchNext(),
            searchPrevious(),
            expectSearchIndexIs(1, totalMatches: 2)
        ])
    }

    @Test
    func aTermThatIsNowhereOnScreenReportsNoMatches() throws {
        try InstructionRunner.run([
            createStandaloneTerminalView(),
            feedStandaloneTerminalViewWithText("alpha\r\nbeta\r\n"),
            openNewSearchSessionOnStandaloneTerminalView(),
            searchLookFor("gamma"),
            expectSearchIndexIs(0, totalMatches: 0)
        ])
    }

    @Test
    func aFoundMatchIsSelectedInTheTerminal() throws {
        try InstructionRunner.run([
            createStandaloneTerminalView(),
            feedStandaloneTerminalViewWithText("alpha\r\nbeta\r\n"),
            openNewSearchSessionOnStandaloneTerminalView(),
            searchLookFor("beta"),
            expectStandaloneTerminalViewSelectionEquals("beta")
        ])
    }

    @Test
    func endingTheSearchDropsTheHighlight() throws {
        try InstructionRunner.run([
            createStandaloneTerminalView(),
            feedStandaloneTerminalViewWithText("alpha\r\nbeta\r\n"),
            openNewSearchSessionOnStandaloneTerminalView(),
            searchLookFor("beta"),
            searchEnd(),
            expectStandaloneTerminalViewHasNoActiveSelection()
        ])
    }

    @Test
    func aSearchPickedBackUpKeepsItsMatchesAndItsHighlight() throws {
        try InstructionRunner.run([
            createStandaloneTerminalView(),
            feedStandaloneTerminalViewWithText("alpha\r\nbeta\r\nalpha\r\n"),
            openNewSearchSessionOnStandaloneTerminalView(),
            searchLookFor("alpha"),
            resumeSearchSessionWithTermOnStandaloneTerminalView("alpha"),
            expectSearchIndexIs(1, totalMatches: 2),
            expectStandaloneTerminalViewSelectionEquals("alpha")
        ])
    }

    @Test
    func aSearchPickedBackUpStepsOnFromTheMatchItLeftOff() throws {
        try InstructionRunner.run([
            createStandaloneTerminalView(),
            feedStandaloneTerminalViewWithText("alpha\r\nbeta\r\nalpha\r\n"),
            openNewSearchSessionOnStandaloneTerminalView(),
            searchLookFor("alpha"),
            resumeSearchSessionWithTermOnStandaloneTerminalView("alpha"),
            searchNext(),
            expectSearchIndexIs(2, totalMatches: 2)
        ])
    }
}
