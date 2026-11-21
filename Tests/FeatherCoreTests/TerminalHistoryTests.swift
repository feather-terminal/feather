import Testing
@testable import FeatherCore

@Suite
struct TerminalHistoryTests {
    private static let red = HistoryAttribute(foreground: .palette(1), background: .defaultColor, style: [])
    private static let boldRed = HistoryAttribute(foreground: .palette(1), background: .defaultColor, style: .bold)
    private static let onBlue = HistoryAttribute(foreground: .defaultColor, background: .palette(4), style: [])

    @Test
    func historyWithNoColourEncodesToTheSamePlainText() {
        // Given
        let lines = [plainLine("make build"), plainLine("Done.")]

        // When
        let text = TerminalHistory.ansiText(of: lines)

        // Then
        #expect(text == "make build\nDone.")
    }

    @Test
    func aRunOfOneColourCostsOneSequenceAndOneResetAtTheLineEnd() {
        // Given
        let lines = [line(cells("FAIL", Self.red) + cells(" tests", .plain))]

        // When
        let text = TerminalHistory.ansiText(of: lines)

        // Then
        #expect(text == "\u{1b}[31mFAIL\u{1b}[0m tests")
    }

    @Test
    func aStyleChangeWithinTheSameColourStartsANewRun() {
        // Given
        let lines = [line(cells("ab", Self.red) + cells("cd", Self.boldRed))]

        // When
        let text = TerminalHistory.ansiText(of: lines)

        // Then
        #expect(text == "\u{1b}[31mab\u{1b}[1;31mcd\u{1b}[0m")
    }

    @Test
    func everyLineEndsWithItsColourResetSoTheNextLineStartsClean() {
        // Given
        let lines = [line(cells("red", Self.red)), line(cells("red", Self.red))]

        // When
        let text = TerminalHistory.ansiText(of: lines)

        // Then
        #expect(text == "\u{1b}[31mred\u{1b}[0m\n\u{1b}[31mred\u{1b}[0m")
    }

    @Test
    func trailingBlanksGoWhenNothingWasPaintedOnThem() {
        // Given
        let lines = [plainLine("make build    ")]

        // When
        let text = TerminalHistory.ansiText(of: lines)

        // Then
        #expect(text == "make build")
    }

    @Test
    func trailingBlanksStayWhenTheyCarryABackgroundColour() {
        // Given
        let lines = [line(cells("bar", .plain) + cells("  ", Self.onBlue))]

        // When
        let text = TerminalHistory.ansiText(of: lines)

        // Then
        #expect(text == "bar\u{1b}[44m  \u{1b}[0m")
    }

    @Test
    func blankLinesAtTheBottomOfTheBufferAreNotStored() {
        // Given
        let lines = [plainLine("make build"), plainLine(""), plainLine("   ")]

        // When
        let text = TerminalHistory.ansiText(of: lines)

        // Then
        #expect(text == "make build")
    }

    @Test
    func aBlankLineBetweenTwoWrittenLinesIsKept() {
        // Given
        let lines = [plainLine("one"), plainLine(""), plainLine("two")]

        // When
        let text = TerminalHistory.ansiText(of: lines)

        // Then
        #expect(text == "one\n\ntwo")
    }

    @Test
    func aWrappedRowJoinsTheNextOneSoTheLineCanReflow() {
        // Given
        let lines = [
            HistoryLine(cells: cells("a long ", .plain), isWrapped: true),
            plainLine("sentence")
        ]

        // When
        let text = TerminalHistory.ansiText(of: lines)

        // Then
        #expect(text == "a long sentence")
    }

    @Test
    func aColourCarriesAcrossAWrappedRowWithoutBeingRepeated() {
        // Given
        let lines = [
            HistoryLine(cells: cells("a long ", Self.red), isWrapped: true),
            line(cells("sentence", Self.red))
        ]

        // When
        let text = TerminalHistory.ansiText(of: lines)

        // Then
        #expect(text == "\u{1b}[31ma long sentence\u{1b}[0m")
    }

    @Test
    func aBrightColourUsesTheShortCodeAndATrueColourTheLongOne() {
        // Given
        let bright = HistoryAttribute(foreground: .palette(12), background: .defaultColor, style: [])
        let exact = HistoryAttribute(
            foreground: .trueColor(red: 215, green: 0, blue: 95),
            background: .palette(238),
            style: []
        )
        let lines = [line(cells("a", bright)), line(cells("b", exact))]

        // When
        let text = TerminalHistory.ansiText(of: lines)

        // Then
        #expect(text == "\u{1b}[94ma\u{1b}[0m\n\u{1b}[38;2;215;0;95;48;5;238mb\u{1b}[0m")
    }

    @Test
    func everyStoredLineBreakBecomesACarriageReturnAndLineFeed() {
        // Given
        let history = "alpha\nbeta\ngamma"

        // When
        let converted = TerminalHistory.convertingNewlinesForReplay(history)

        // Then
        #expect(converted == "alpha\r\nbeta\r\ngamma")
    }

    @Test
    func aHistoryThatAlreadyCarriesCarriageReturnsGainsNoSecondOne() {
        // Given
        let history = "alpha\r\nbeta\ngamma"

        // When
        let converted = TerminalHistory.convertingNewlinesForReplay(history)

        // Then
        #expect(converted == "alpha\r\nbeta\r\ngamma")
    }

    @Test
    func anEscapeSequenceSurvivesTheConversionToCarriageReturns() {
        // Given
        let history = "\u{1b}[31mred\u{1b}[0m\nplain"

        // When
        let converted = TerminalHistory.convertingNewlinesForReplay(history)

        // Then
        #expect(converted == "\u{1b}[31mred\u{1b}[0m\r\nplain")
    }

    private func cells(_ text: String, _ attribute: HistoryAttribute) -> [HistoryCell] {
        text.map { HistoryCell(character: $0, attribute: attribute) }
    }

    private func line(_ cells: [HistoryCell]) -> HistoryLine {
        HistoryLine(cells: cells, isWrapped: false)
    }

    private func plainLine(_ text: String) -> HistoryLine {
        line(cells(text, .plain))
    }
}
