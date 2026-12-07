import Testing
import InstructionRunner
import InstructionBuilder

@Suite(.serialized)
@MainActor
struct ShortcutDispatchTests {
    @Test
    func aShortcutActionDispatchedTwiceForOneKeyPressRunsOnce() throws {
        try run(
            given(
                createShortcutActionDispatcher(),
                setCurrentEventToKeyPress(characters: "t", modifiers: ["command"])
            ),
            when(
                dispatchShortcutActionForCurrentEvent("newTab"),
                dispatchShortcutActionForCurrentEvent("newTab")
            ),
            then(
                assertThatShortcutActionRunCount("newTab", equals: 1)
            )
        )
    }

    @Test
    func aShortcutActionDispatchedForTwoSeparateKeyPressesRunsTwice() throws {
        try run(
            given(
                createShortcutActionDispatcher(),
                setCurrentEventToKeyPress(characters: "t", modifiers: ["command"])
            ),
            when(
                dispatchShortcutActionForCurrentEvent("newTab"),
                setCurrentEventToKeyPress(characters: "t", modifiers: ["command"]),
                dispatchShortcutActionForCurrentEvent("newTab")
            ),
            then(
                assertThatShortcutActionRunCount("newTab", equals: 2)
            )
        )
    }

    @Test
    func twoShortcutActionsSharingOneKeyPressBothRun() throws {
        try run(
            given(
                createShortcutActionDispatcher(),
                setCurrentEventToKeyPress(characters: "t", modifiers: ["command"])
            ),
            when(
                dispatchShortcutActionForCurrentEvent("newTab"),
                dispatchShortcutActionForCurrentEvent("closeTab")
            ),
            then(
                assertThatShortcutActionRunCount("newTab", equals: 1),
                assertThatShortcutActionRunCount("closeTab", equals: 1)
            )
        )
    }

    @Test
    func aShortcutActionDispatchedWithoutAnyEventRunsEveryTime() throws {
        try run(
            given(
                createShortcutActionDispatcher()
            ),
            when(
                dispatchShortcutActionForCurrentEvent("openSettings"),
                dispatchShortcutActionForCurrentEvent("openSettings")
            ),
            then(
                assertThatShortcutActionRunCount("openSettings", equals: 2)
            )
        )
    }

    @Test
    func aMenuClickAfterAKeyPressRunsTheActionAgain() throws {
        try run(
            given(
                createShortcutActionDispatcher(),
                setCurrentEventToKeyPress(characters: "t", modifiers: ["command"])
            ),
            when(
                dispatchShortcutActionForCurrentEvent("newTab"),
                setCurrentEventToMouseClick(),
                dispatchShortcutActionForCurrentEvent("newTab")
            ),
            then(
                assertThatShortcutActionRunCount("newTab", equals: 2)
            )
        )
    }

    @Test
    func aShortcutPressedWhileASheetIsOnScreenDoesNotRun() throws {
        try run(
            given(
                createShortcutActionDispatcher(),
                showASheetOnTheWindow(),
                setCurrentEventToKeyPress(characters: "o", modifiers: ["command"])
            ),
            when(
                dispatchShortcutActionForCurrentEvent("openSnapshot")
            ),
            then(
                assertThatShortcutActionRunCount("openSnapshot", equals: 0)
            )
        )
    }

    @Test
    func aShortcutPressedAfterTheSheetClosesRunsAgain() throws {
        try run(
            given(
                createShortcutActionDispatcher(),
                showASheetOnTheWindow(),
                setCurrentEventToKeyPress(characters: "o", modifiers: ["command"])
            ),
            when(
                dispatchShortcutActionForCurrentEvent("openSnapshot"),
                closeTheSheetOnTheWindow(),
                setCurrentEventToKeyPress(characters: "o", modifiers: ["command"]),
                dispatchShortcutActionForCurrentEvent("openSnapshot")
            ),
            then(
                assertThatShortcutActionRunCount("openSnapshot", equals: 1)
            )
        )
    }

    @Test
    func aShortcutFromTheKeyMonitorWaitsForTheMenuBarBeforeRunning() throws {
        try run(
            given(
                createShortcutActionDispatcher(),
                setCurrentEventToKeyPress(characters: "t", modifiers: ["command"])
            ),
            when(
                dispatchShortcutActionFromTheKeyMonitor("newTab")
            ),
            then(
                assertThatShortcutActionRunCount("newTab", equals: 0)
            )
        )
    }

    @Test
    func aShortcutFromTheKeyMonitorRunsOnceWhenTheMenuBarStaysSilent() throws {
        try run(
            given(
                createShortcutActionDispatcher(),
                setCurrentEventToKeyPress(characters: "t", modifiers: ["command"])
            ),
            when(
                dispatchShortcutActionFromTheKeyMonitor("newTab"),
                letTheMenuBarGracePeriodElapse()
            ),
            then(
                assertThatShortcutActionRunCount("newTab", equals: 1)
            )
        )
    }

    @Test
    func aShortcutTheMenuBarAlreadyRanDoesNotRunAgainWhenTheGracePeriodElapses() throws {
        try run(
            given(
                createShortcutActionDispatcher(),
                setCurrentEventToKeyPress(characters: "t", modifiers: ["command"])
            ),
            when(
                dispatchShortcutActionFromTheKeyMonitor("newTab"),
                dispatchShortcutActionForCurrentEvent("newTab"),
                letTheMenuBarGracePeriodElapse()
            ),
            then(
                assertThatShortcutActionRunCount("newTab", equals: 1)
            )
        )
    }

    @Test
    func aSecondKeyPressDoesNotReviveTheFirstPressesDeferredDispatch() throws {
        try run(
            given(
                createShortcutActionDispatcher(),
                setCurrentEventToKeyPress(characters: "t", modifiers: ["command"])
            ),
            when(
                dispatchShortcutActionFromTheKeyMonitor("newTab"),
                dispatchShortcutActionForCurrentEvent("newTab"),
                setCurrentEventToKeyPress(characters: "t", modifiers: ["command"]),
                dispatchShortcutActionFromTheKeyMonitor("newTab"),
                dispatchShortcutActionForCurrentEvent("newTab"),
                letTheMenuBarGracePeriodElapse()
            ),
            then(
                assertThatShortcutActionRunCount("newTab", equals: 2)
            )
        )
    }

    @Test
    func everyShortcutActionIsFoundBackFromTheMenuItemIdentifyingIt() throws {
        try run(
            then(
                assertThatAMenuItemIdentifiedForActionResolvesBackToIt("newTab"),
                assertThatAMenuItemIdentifiedForActionResolvesBackToIt("closeTab"),
                assertThatAMenuItemIdentifiedForActionResolvesBackToIt("renameTab"),
                assertThatAMenuItemIdentifiedForActionResolvesBackToIt("openSnapshot"),
                assertThatAMenuItemIdentifiedForActionResolvesBackToIt("saveSnapshot"),
                assertThatAMenuItemIdentifiedForActionResolvesBackToIt("openSettings")
            )
        )
    }

    @Test
    func aMenuItemThatCarriesNoShortcutIdentifierResolvesToNoAction() throws {
        try run(
            then(
                assertThatAMenuItemWithoutAShortcutIdentifierResolvesToNoAction()
            )
        )
    }
}
