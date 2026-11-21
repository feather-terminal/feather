import AppKit
import Testing
@testable import FeatherTerminal

@MainActor
struct TerminalSearchTests {
    @Test
    func aTermIsCountedAcrossEveryLineItAppearsOn() {
        // Given
        let search = TerminalSearch(terminalView: terminalView(showing: "alpha\r\nbeta\r\nalpha\r\n"))

        // When
        let summary = search.look(for: "alpha")

        // Then
        #expect(summary == TerminalSearchSummary(index: 1, total: 2))
    }

    @Test
    func steppingForwardMovesToTheNextMatch() {
        // Given
        let search = TerminalSearch(terminalView: terminalView(showing: "alpha\r\nbeta\r\nalpha\r\n"))
        _ = search.look(for: "alpha")

        // When
        let summary = search.next()

        // Then
        #expect(summary == TerminalSearchSummary(index: 2, total: 2))
    }

    @Test
    func steppingBackwardsReturnsToTheEarlierMatch() {
        // Given
        let search = TerminalSearch(terminalView: terminalView(showing: "alpha\r\nbeta\r\nalpha\r\n"))
        _ = search.look(for: "alpha")
        _ = search.next()

        // When
        let summary = search.previous()

        // Then
        #expect(summary == TerminalSearchSummary(index: 1, total: 2))
    }

    @Test
    func aTermThatIsNowhereOnScreenReportsNoMatches() {
        // Given
        let search = TerminalSearch(terminalView: terminalView(showing: "alpha\r\nbeta\r\n"))

        // When
        let summary = search.look(for: "gamma")

        // Then
        #expect(summary == TerminalSearchSummary(index: 0, total: 0))
    }

    @Test
    func aFoundMatchIsSelectedInTheTerminal() {
        // Given
        let view = terminalView(showing: "alpha\r\nbeta\r\n")
        let search = TerminalSearch(terminalView: view)

        // When
        _ = search.look(for: "beta")

        // Then
        #expect(view.getSelection() == "beta")
    }

    @Test
    func endingTheSearchDropsTheHighlight() {
        // Given
        let view = terminalView(showing: "alpha\r\nbeta\r\n")
        let search = TerminalSearch(terminalView: view)
        _ = search.look(for: "beta")

        // When
        search.end()

        // Then
        #expect(view.selectionActive == false)
    }

    @Test
    func aSearchPickedBackUpKeepsItsMatchesAndItsHighlight() {
        // Given
        let view = terminalView(showing: "alpha\r\nbeta\r\nalpha\r\n")
        _ = TerminalSearch(terminalView: view).look(for: "alpha")

        // When
        let summary = TerminalSearch(terminalView: view).resume("alpha")

        // Then
        #expect(summary == TerminalSearchSummary(index: 1, total: 2))
        #expect(view.getSelection() == "alpha")
    }

    @Test
    func aSearchPickedBackUpStepsOnFromTheMatchItLeftOff() {
        // Given
        let view = terminalView(showing: "alpha\r\nbeta\r\nalpha\r\n")
        _ = TerminalSearch(terminalView: view).look(for: "alpha")
        let resumed = TerminalSearch(terminalView: view)
        _ = resumed.resume("alpha")

        // When
        let summary = resumed.next()

        // Then
        #expect(summary == TerminalSearchSummary(index: 2, total: 2))
    }

    private func terminalView(showing text: String) -> FeatherTerminalView {
        let view = FeatherTerminalView(frame: NSRect(x: 0, y: 0, width: 400, height: 200))
        view.dataReceived(slice: ArraySlice(Array(text.utf8)))
        return view
    }
}
