import Testing
import InstructionRunner
import InstructionBuilder

@MainActor
struct TerminalBellThreadingTests {
    @Test
    func aBellFromARealProcessNeverReachesTheAttentionHandlerOnTheParseThread() throws {
        try run(
            givenWhen(
                createProcessTerminalView(),
                recordWhichThreadTheBellHandlerRunsOn(),
                startProcessEmittingBellInTerminalView(),
                waitForTheTerminalToParseTheBell()
            ),
            then(
                assertThatTheBellHandlerNeverRanOffTheMainThread()
            )
        )
    }
}
