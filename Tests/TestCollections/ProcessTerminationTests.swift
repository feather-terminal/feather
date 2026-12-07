import Testing
import InstructionRunner
import InstructionBuilder

@MainActor
struct ProcessTerminationTests {
    @Test
    func anEmergencyShutdownTerminatesEveryOpenTabWithoutAskingForConfirmation() throws {
        try run(
            given(
                startApplication(),
                openTab(),
                openTab()
            ),
            when(
                terminateAllTabsImmediately()
            ),
            then(
                assertThatConfirmationPrompts([]),
                assertThatTabNamedIsTerminated("Tab 1"),
                assertThatTabNamedIsTerminated("Tab 2")
            )
        )
    }

    @Test
    func terminatingTheProcessTreeKillsAForegroundChildProcessTooNotJustTheShell() throws {
        try run(
            given(
                startRealProcessTree()
            ),
            then(
                assertThatRealProcessTreeIsRunning()
            ),
            when(
                terminateRealProcessTree()
            ),
            then(
                assertThatRealProcessTreeWasTerminated()
            )
        )
    }
}
