import Testing
import InstructionRunner
import InstructionBuilder

@MainActor
struct SessionEndingCommandTests {
    @Test
    func theClearCommandOnALineOfItsOwnIsRecognized() throws {
        try run(
            then(
                assertThatSessionEndingCommandMatchesLine("/clear")
            )
        )
    }

    @Test
    func theClearCommandIsRecognizedBehindAnAgentPromptsOwnChrome() throws {
        try run(
            then(
                assertThatSessionEndingCommandMatchesLine("> /clear"),
                assertThatSessionEndingCommandMatchesLine("│ /clear")
            )
        )
    }

    @Test
    func theExitCommandIsStillRecognized() throws {
        try run(
            then(
                assertThatSessionEndingCommandMatchesLine("/exit"),
                assertThatSessionEndingCommandMatchesLine("> /exit")
            )
        )
    }

    @Test
    func aPathEndingInTheCommandNameIsNotMistakenForTheCommand() throws {
        try run(
            then(
                assertThatSessionEndingCommandDoesNotMatchLine("cd ~/projects/clear"),
                assertThatSessionEndingCommandDoesNotMatchLine("open src/exit")
            )
        )
    }

    @Test
    func aLineThatOnlyStartsWithTheCommandIsNotRecognized() throws {
        try run(
            then(
                assertThatSessionEndingCommandDoesNotMatchLine("/clear the build directory"),
                assertThatSessionEndingCommandDoesNotMatchLine("/clearing out the cache")
            )
        )
    }

    @Test
    func typingTheClearCommandAndPressingReturnCountsAsSubmitted() throws {
        try run(
            then(
                assertThatSessionEndingCommandIsSubmittedInTypedText("/clear\r")
            )
        )
    }

    @Test
    func typingTheClearCommandWithoutPressingReturnDoesNotCountAsSubmitted() throws {
        try run(
            then(
                assertThatSessionEndingCommandIsNotSubmittedInTypedText("/clear")
            )
        )
    }

    @Test
    func pastingTheClearCommandWithATrailingNewlineCountsAsSubmitted() throws {
        try run(
            then(
                assertThatSessionEndingCommandIsSubmittedInPastedText("/clear\n")
            )
        )
    }

    @Test
    func pastingTheClearCommandWithoutATrailingNewlineDoesNotCountAsSubmitted() throws {
        try run(
            then(
                assertThatSessionEndingCommandIsNotSubmittedInPastedText("/clear")
            )
        )
    }

    @Test
    func typingTheClearCommandFollowedByALineFeedCountsAsSubmitted() throws {
        try run(
            then(
                assertThatSessionEndingCommandIsSubmittedInTypedText("/clear\n")
            )
        )
    }

    @Test
    func pastingSeveralLinesEndingInTheClearCommandCountsAsSubmitted() throws {
        try run(
            then(
                assertThatSessionEndingCommandIsSubmittedInPastedText("first line\nsecond line\n/clear\n")
            )
        )
    }

    @Test
    func pastingSeveralLinesWhoseLastLineIsNotASessionEndingCommandDoesNotCountAsSubmitted() throws {
        try run(
            then(
                assertThatSessionEndingCommandIsNotSubmittedInPastedText("/clear\nsecond line\n")
            )
        )
    }

    @Test
    func typingASessionEndingCommandIntoATabWritesAWindowSnapshot() throws {
        try run(
            givenWhen(
                startApplication(),
                openTab(),
                typeSessionEndingCommandInTabAtIndex(0)
            ),
            then(
                assertThatWindowSnapshotCount(1)
            )
        )
    }
}
