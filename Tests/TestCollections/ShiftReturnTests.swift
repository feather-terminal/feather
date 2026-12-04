import Testing
import InstructionRunner
import InstructionBuilder

@MainActor
struct ShiftReturnTests {
    @Test
    func shiftReturnReachesTheProcessAsEscapeThenCarriageReturn() async throws {
        try run(
            givenWhen(
                createProcessTerminalView(),
                startProcessInTerminalView(),
                waitForProcessReadiness(),
                sendShiftReturnToProcess()
            ),
            then(
                assertThatProcessReceivedBytes([0x1b, 0x0a])
            )
        )
    }

    @Test
    func theShellIsToldWhichTerminalItIsRunningIn() throws {
        try run(
            then(
                assertThatTerminalEnvironmentVariablesCorrect()
            )
        )
    }

    @Test
    func shiftReturnIsLeftToTheTerminalOnceTheKittyProtocolIsOn() throws {
        try run(
            givenWhen(
                createStandaloneTerminalView(),
                feedTerminalWithKittyEnableSequence(),
                sendShiftReturnToTerminalAndStoreResult()
            ),
            then(
                assertThatLastShiftReturnWasNotHandled()
            )
        )
    }

    @Test
    func plainReturnIsLeftToTheTerminal() throws {
        try run(
            then(
                assertShiftReturnNotPressedWithReturnAlone()
            )
        )
    }

    @Test
    func shiftReturnWithCapsLockOnIsStillShiftReturn() throws {
        try run(
            then(
                assertShiftReturnPressedWithReturnShiftAndCapsLock()
            )
        )
    }

    @Test
    func shiftReturnCombinedWithAnotherModifierIsLeftToTheTerminal() throws {
        try run(
            then(
                assertShiftReturnNotPressedWithReturnShiftAndCommand(),
                assertShiftReturnNotPressedWithReturnShiftAndOption(),
                assertShiftReturnNotPressedWithReturnShiftAndControl()
            )
        )
    }

    @Test
    func shiftOnAnotherKeyIsLeftToTheTerminal() throws {
        try run(
            then(
                assertShiftOnAKeyNotPressed()
            )
        )
    }

    @Test
    func theFocusedTerminalViewIsFoundThroughTheViewHierarchy() throws {
        try run(
            givenWhen(
                createWindowWithTerminalView()
            ),
            then(
                assertThatFocusedTerminalViewFoundInWindow()
            )
        )
    }

    @Test
    func aTerminalViewIsNotFoundWhileATextFieldHasFocus() throws {
        try run(
            givenWhen(
                createWindowWithTerminalView(),
                addTextFieldToWindowAndMakeFirstResponder()
            ),
            then(
                assertThatFocusedTerminalViewNotFoundInWindow()
            )
        )
    }
}
