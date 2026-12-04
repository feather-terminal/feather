import Testing
import InstructionRunner
import InstructionBuilder

@MainActor
struct SelectionTests {
    @Test
    func aSelectionSurvivesOutputArrivingUnderneathIt() throws {
        try InstructionRunner.run([
            createStandaloneTerminalView(),
            feedStandaloneTerminalViewWithText("hello\r\n"),
            selectAllInStandaloneTerminalView(),
            feedStandaloneTerminalViewWithText("more output\r\nand more\r\n"),
            expectStandaloneTerminalViewHasActiveSelection()
        ])
    }

    @Test
    func aSelectionIsClearedWhileTheRunningApplicationTracksTheMouse() throws {
        try InstructionRunner.run([
            createStandaloneTerminalView(),
            feedStandaloneTerminalViewWithText("\u{1b}[?1000h"),
            selectAllInStandaloneTerminalView(),
            feedStandaloneTerminalViewWithText("more output\r\n"),
            expectStandaloneTerminalViewHasNoActiveSelection()
        ])
    }
}
