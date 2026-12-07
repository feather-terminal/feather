import Testing
import InstructionRunner
import InstructionBuilder

@MainActor
struct OptionKeyTests {
    @Test
    func optionBackspaceReachesTheProcessAsEscapeThenDelete() throws {
        try run(
            givenWhen(
                createProcessTerminalView(),
                startProcessInTerminalView(),
                waitForProcessReadiness(),
                pressOptionBackspaceInProcessTerminalView()
            ),
            then(
                assertThatProcessReceivedBytes([0x1b, 0x7f])
            )
        )
    }

    @Test
    func optionReturnReachesTheProcessAsEscapeThenCarriageReturn() throws {
        try run(
            givenWhen(
                createProcessTerminalView(),
                startProcessInTerminalView(),
                waitForProcessReadiness(),
                pressOptionReturnInProcessTerminalView()
            ),
            then(
                assertThatProcessReceivedBytes([0x1b, 0x0d])
            )
        )
    }

    @Test
    func optionOnALetterTypesTheCharacterTheKeyboardLayoutComposesInsteadOfEscapeThenThatLetter() throws {
        try run(
            givenWhen(
                createProcessTerminalView(),
                startProcessInTerminalView(),
                waitForProcessReadiness(),
                pressOptionLetterInProcessTerminalView()
            ),
            then(
                assertThatProcessReceivedBytes([0xc5, 0x93])
            )
        )
    }

    @Test
    func controlOnALetterReachesTheProcessAsItsControlByte() throws {
        try run(
            givenWhen(
                createProcessTerminalView(),
                startProcessInTerminalView(recordedByteCount: 1),
                waitForProcessReadiness(),
                pressControlLetterInProcessTerminalView()
            ),
            then(
                assertThatProcessReceivedBytes([0x01])
            )
        )
    }

    @Test
    func theTerminalViewIsBornWithOptionLeftToTheKeyboardLayoutExceptOnKeysThatComposeNothing() throws {
        try run(
            givenWhen(
                createStandaloneTerminalView()
            ),
            then(
                assertThatTerminalViewLeavesOptionToTheKeyboardLayoutExceptOnKeysThatComposeNothing()
            )
        )
    }
}
