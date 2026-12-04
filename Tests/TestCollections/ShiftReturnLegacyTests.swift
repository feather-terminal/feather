import AppKit
import Carbon.HIToolbox
import Testing
@testable import Terminal
import Execution

@MainActor
struct ShiftReturnLegacyTests {
    @Test
    func shiftReturnReachesTheProcessAsEscapeThenCarriageReturn() async throws {
        // Given
        let received = try ReceivedInput()
        let terminalView = FeatherTerminalView(frame: NSRect(x: 0, y: 0, width: 400, height: 200))
        terminalView.startProcess(executable: "/bin/sh", args: ["-c", received.recordingCommand])
        try await received.waitUntilReady()

        // When
        _ = terminalView.sendShiftReturn(for: keyEvent(keyCode: kVK_Return, flags: .shift))

        // Then
        #expect(try await received.bytes() == [0x1b, 0x0a])
    }

    @Test
    func theShellIsToldWhichTerminalItIsRunningIn() {
        // Given
        let variables = TerminalEnvironment.variables()

        // When
        let termProgram = variables.first { $0.hasPrefix("TERM_PROGRAM=") }

        // Then
        #expect(termProgram == "TERM_PROGRAM=ghostty")
        #expect(variables.contains("TERM=xterm-256color"))
    }

    @Test
    func shiftReturnIsLeftToTheTerminalOnceTheKittyProtocolIsOn() {
        // Given
        let terminalView = FeatherTerminalView(frame: NSRect(x: 0, y: 0, width: 400, height: 200))
        terminalView.getTerminal().feed(text: "\u{1b}[>1u")

        // When
        let handled = terminalView.sendShiftReturn(for: keyEvent(keyCode: kVK_Return, flags: .shift))

        // Then
        #expect(handled == false)
    }

    @Test
    func plainReturnIsLeftToTheTerminal() {
        // Given
        let event = keyEvent(keyCode: kVK_Return, flags: [])

        // When
        let handled = ShiftReturn.isPressed(in: event)

        // Then
        #expect(handled == false)
    }

    @Test
    func shiftReturnWithCapsLockOnIsStillShiftReturn() {
        // Given
        let event = keyEvent(keyCode: kVK_Return, flags: [.shift, .capsLock])

        // When
        let handled = ShiftReturn.isPressed(in: event)

        // Then
        #expect(handled)
    }

    @Test
    func shiftReturnCombinedWithAnotherModifierIsLeftToTheTerminal() {
        // Given
        let events = [
            keyEvent(keyCode: kVK_Return, flags: [.shift, .command]),
            keyEvent(keyCode: kVK_Return, flags: [.shift, .option]),
            keyEvent(keyCode: kVK_Return, flags: [.shift, .control])
        ]

        // When
        let handled = events.map(ShiftReturn.isPressed(in:))

        // Then
        #expect(handled == [false, false, false])
    }

    @Test
    func shiftOnAnotherKeyIsLeftToTheTerminal() {
        // Given
        let event = keyEvent(keyCode: kVK_ANSI_A, flags: .shift)

        // When
        let handled = ShiftReturn.isPressed(in: event)

        // Then
        #expect(handled == false)
    }

    @Test
    func theFocusedTerminalViewIsFoundThroughTheViewHierarchy() {
        // Given
        let terminalView = FeatherTerminalView(frame: NSRect(x: 0, y: 0, width: 400, height: 200))
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 400, height: 200),
            styleMask: [.titled],
            backing: .buffered,
            defer: true
        )
        window.contentView?.addSubview(terminalView)

        // When
        let found = FocusedTerminalView.inside(window)

        // Then
        #expect(found === terminalView)
    }

    @Test
    func aTerminalViewIsNotFoundWhileATextFieldHasFocus() {
        // Given
        let terminalView = FeatherTerminalView(frame: NSRect(x: 0, y: 0, width: 400, height: 200))
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 400, height: 200),
            styleMask: [.titled],
            backing: .buffered,
            defer: true
        )
        let textField = NSTextField(frame: NSRect(x: 0, y: 0, width: 100, height: 20))
        window.contentView?.addSubview(terminalView)
        window.contentView?.addSubview(textField)
        window.makeFirstResponder(textField)

        // When
        let found = FocusedTerminalView.inside(window)

        // Then
        #expect(found == nil)
    }

    private func keyEvent(keyCode: Int, flags: NSEvent.ModifierFlags) -> NSEvent {
        NSEvent.keyEvent(
            with: .keyDown,
            location: .zero,
            modifierFlags: flags,
            timestamp: 0,
            windowNumber: 0,
            context: nil,
            characters: "\r",
            charactersIgnoringModifiers: "\r",
            isARepeat: false,
            keyCode: UInt16(keyCode)
        )!
    }
}
