import Testing
import InstructionRunner
import InstructionBuilder

struct ProcessTerminationTests {
    @Test
    func anEmergencyShutdownTerminatesEveryOpenTabWithoutAskingForConfirmation() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),

            // When
            terminateAllTabsImmediately(),

            // Then
            expectConfirmationPrompts([]),
            expectTabNamedIsTerminated("Tab 1"),
            expectTabNamedIsTerminated("Tab 2")
        ])
    }

    @Test
    func terminatingTheProcessTreeKillsAForegroundChildProcessTooNotJustTheShell() throws {
        try InstructionRunner.run([
            // Given
            startRealProcessTree(),
            expectRealProcessTreeIsRunning(),

            // When
            terminateRealProcessTree(),

            // Then
            expectRealProcessTreeWasTerminated()
        ])
    }
}
