import AppKit
import Testing
@testable import FeatherTerminal

@MainActor
struct SelectionTests {
    @Test
    func aSelectionSurvivesOutputArrivingUnderneathIt() {
        // Given
        let terminalView = FeatherTerminalView(frame: NSRect(x: 0, y: 0, width: 400, height: 200))
        terminalView.dataReceived(slice: ArraySlice(Array("hello\r\n".utf8)))
        terminalView.selectAll()

        // When
        terminalView.dataReceived(slice: ArraySlice(Array("more output\r\nand more\r\n".utf8)))

        // Then
        #expect(terminalView.selectionActive)
    }

    @Test
    func aSelectionIsClearedWhileTheRunningApplicationTracksTheMouse() {
        // Given
        let terminalView = FeatherTerminalView(frame: NSRect(x: 0, y: 0, width: 400, height: 200))
        terminalView.dataReceived(slice: ArraySlice(Array("\u{1b}[?1000h".utf8)))
        terminalView.selectAll()

        // When
        terminalView.dataReceived(slice: ArraySlice(Array("more output\r\n".utf8)))

        // Then
        #expect(terminalView.selectionActive == false)
    }
}
