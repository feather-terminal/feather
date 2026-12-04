import Testing
import InstructionRunner
import InstructionBuilder

@MainActor
struct ShiftReturnTests {
    @Test
    func shiftReturnReachesTheProcessAsEscapeThenCarriageReturn() async throws {
        try InstructionRunner.run([
            createProcessTerminalView(),
            startProcessInTerminalView(),
            waitForProcessReadiness(),
            sendShiftReturnToProcess(),
            expectProcessReceivedBytes([0x1b, 0x0a])
        ])
    }

    @Test
    func theShellIsToldWhichTerminalItIsRunningIn() throws {
        try InstructionRunner.run([
            expectTerminalEnvironmentVariablesCorrect()
        ])
    }

    @Test
    func shiftReturnIsLeftToTheTerminalOnceTheKittyProtocolIsOn() throws {
        try InstructionRunner.run([
            createStandaloneTerminalView(),
            feedTerminalWithKittyEnableSequence(),
            sendShiftReturnToTerminalAndStoreResult(),
            expectLastShiftReturnWasNotHandled()
        ])
    }

    @Test
    func plainReturnIsLeftToTheTerminal() throws {
        try InstructionRunner.run([
            assertShiftReturnNotPressedWithReturnAlone()
        ])
    }

    @Test
    func shiftReturnWithCapsLockOnIsStillShiftReturn() throws {
        try InstructionRunner.run([
            assertShiftReturnPressedWithReturnShiftAndCapsLock()
        ])
    }

    @Test
    func shiftReturnCombinedWithAnotherModifierIsLeftToTheTerminal() throws {
        try InstructionRunner.run([
            assertShiftReturnNotPressedWithReturnShiftAndCommand(),
            assertShiftReturnNotPressedWithReturnShiftAndOption(),
            assertShiftReturnNotPressedWithReturnShiftAndControl()
        ])
    }

    @Test
    func shiftOnAnotherKeyIsLeftToTheTerminal() throws {
        try InstructionRunner.run([
            assertShiftOnAKeyNotPressed()
        ])
    }

    @Test
    func theFocusedTerminalViewIsFoundThroughTheViewHierarchy() throws {
        try InstructionRunner.run([
            createWindowWithTerminalView(),
            expectFocusedTerminalViewFoundInWindow()
        ])
    }

    @Test
    func aTerminalViewIsNotFoundWhileATextFieldHasFocus() throws {
        try InstructionRunner.run([
            createWindowWithTerminalView(),
            addTextFieldToWindowAndMakeFirstResponder(),
            expectFocusedTerminalViewNotFoundInWindow()
        ])
    }
}
