import InstructionBuilder
import InstructionRunner
import Testing

@MainActor
struct TerminalFuzzSafetyTests {
    @Test
    func theFuzzEmitterIsAByteCopierReadingOnlyAScratchPipe() throws {
        try run(
            givenWhen(
                startApplicationWithRealTerminalPipelines(),
                openTab(),
                openTab()
            ),
            then(
                assertThatEveryTerminalEmitterIsTheByteCopier(),
                assertThatEveryTerminalEmitterReadsOnlyAScratchPipe()
            )
        )
    }

    @Test
    func aCorpusLargerThanTheCapIsRefusedRatherThanEmitted() throws {
        try run(
            givenWhen(
                startApplicationWithRealTerminalPipelines(),
                openTab()
            ),
            then(
                assertThatAnOversizedCorpusIsRefusedForTabAtIndex(0)
            )
        )
    }
}
