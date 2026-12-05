import Testing
import InstructionRunner
import InstructionBuilder

@MainActor
struct SelectionTests {
    @Test
    func aSelectionSurvivesOutputArrivingUnderneathIt() throws {
        try run(
            givenWhen(
                createStandaloneTerminalView(),
                feedStandaloneTerminalViewWithText("hello\r\n"),
                selectRowInStandaloneTerminalView(0),
                feedStandaloneTerminalViewWithText("more output\r\nand more\r\n")
            ),
            then(
                assertThatStandaloneTerminalViewHasActiveSelection()
            )
        )
    }

    @Test
    func aSelectionIsClearedWhileTheRunningApplicationTracksTheMouse() throws {
        try run(
            givenWhen(
                createStandaloneTerminalView(),
                feedStandaloneTerminalViewWithText("\u{1b}[?1000h"),
                selectAllInStandaloneTerminalView(),
                feedStandaloneTerminalViewWithText("more output\r\n")
            ),
            then(
                assertThatStandaloneTerminalViewHasNoActiveSelection()
            )
        )
    }
}
