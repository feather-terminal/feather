import Testing
import InstructionRunner
import InstructionBuilder

@Suite(.serialized)
@MainActor
struct ShortcutBindingsTests {
    @Test
    func anActionNeverConfiguredReportsItsDefaultBinding() throws {
        try run(
            given(
                resetAllShortcutActionsToDefaults()
            ),
            then(
                assertThatShortcutActionBindingIsDefault("newTab")
            )
        )
    }

    @Test
    func settingABindingIsReadBackByTheSameAction() throws {
        try run(
            given(
                resetAllShortcutActionsToDefaults()
            ),
            when(
                setShortcutActionBinding("newTab", key: "k", modifiers: ["command", "shift"])
            ),
            then(
                assertThatShortcutActionBinding("newTab", key: "k", modifiers: ["command", "shift"])
            )
        )
    }

    @Test
    func unbindingAnActionReportsNoBindingRatherThanFallingBackToTheDefault() throws {
        try run(
            given(
                resetAllShortcutActionsToDefaults()
            ),
            when(
                clearShortcutActionBinding("closeTab")
            ),
            then(
                assertThatShortcutActionBindingIsNil("closeTab")
            )
        )
    }

    @Test
    func resettingAPreviouslyChangedActionRestoresItsDefault() throws {
        try run(
            given(
                resetAllShortcutActionsToDefaults(),
                setShortcutActionBinding("openSettings", key: "z", modifiers: ["command"])
            ),
            when(
                resetShortcutActionToDefault("openSettings")
            ),
            then(
                assertThatShortcutActionBindingIsDefault("openSettings")
            )
        )
    }

    @Test
    func theActionAlreadyUsingABindingIsFoundExcludingTheActionAsking() throws {
        try run(
            given(
                resetAllShortcutActionsToDefaults()
            ),
            when(
                setShortcutActionBinding("newTab", key: "p", modifiers: ["command"])
            ),
            then(
                assertThatActionBoundToKey(key: "p", modifiers: ["command"], expectedAction: "newTab", excluding: "closeTab"),
                assertThatActionBoundToKey(key: "p", modifiers: ["command"], expectedAction: nil, excluding: "newTab")
            )
        )
    }

    @Test
    func aBindingNobodyUsesReportsNoConflict() throws {
        try run(
            given(
                resetAllShortcutActionsToDefaults()
            ),
            then(
                assertThatActionBoundToKey(key: "9", modifiers: ["command", "option"], expectedAction: nil, excluding: "newTab")
            )
        )
    }

    @Test
    func anEventMatchesABindingRecordedWithoutShiftForAShiftedUSCharacter() throws {
        try run(
            given(
                resetAllShortcutActionsToDefaults()
            ),
            when(
                setShortcutActionBinding("renameTab", key: "$", modifiers: ["command"])
            ),
            then(
                assertThatActionMatchingEvent(characters: "$", modifiers: ["command"], expectedAction: "renameTab")
            )
        )
    }

    @Test
    func anEventMissingARequiredModifierDoesNotMatch() throws {
        try run(
            given(
                resetAllShortcutActionsToDefaults()
            ),
            when(
                setShortcutActionBinding("renameTab", key: "$", modifiers: ["command", "shift"])
            ),
            then(
                assertThatActionMatchingEvent(characters: "$", modifiers: ["command"], expectedAction: nil)
            )
        )
    }

    @Test
    func anEventWithAnExtraModifierDoesNotMatch() throws {
        try run(
            given(
                resetAllShortcutActionsToDefaults()
            ),
            when(
                setShortcutActionBinding("renameTab", key: "$", modifiers: ["command"])
            ),
            then(
                assertThatActionMatchingEvent(characters: "$", modifiers: ["command", "shift"], expectedAction: nil)
            )
        )
    }

    @Test
    func anEventWithNoModifiersNeverMatchesAnything() throws {
        try run(
            given(
                resetAllShortcutActionsToDefaults()
            ),
            then(
                assertThatActionMatchingEvent(characters: "t", modifiers: [], expectedAction: nil)
            )
        )
    }

    @Test
    func anUnboundActionIsNeverMatched() throws {
        try run(
            given(
                resetAllShortcutActionsToDefaults()
            ),
            when(
                clearShortcutActionBinding("renameTab")
            ),
            then(
                assertThatActionMatchingEvent(characters: "r", modifiers: ["command", "shift"], expectedAction: nil)
            )
        )
    }
}
