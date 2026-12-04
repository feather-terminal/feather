import Testing
import InstructionRunner
import InstructionBuilder

// Serialized: every test resets/sets actions' keys in the shared, global UserDefaults.standard,
// so running tests concurrently lets one test's reset wipe another's just-set state mid-assertion.
@Suite(.serialized)
struct ShortcutBindingsTests {
    @Test
    func anActionNeverConfiguredReportsItsDefaultBinding() throws {
        try run(
            then(
                assertThatShortcutActionBindingIsDefault("newTab")
            )
        )
    }

    @Test
    func settingABindingIsReadBackByTheSameAction() throws {
        try run(
            givenWhen(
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
            givenWhen(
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
            givenWhen(
                setShortcutActionBinding("openSettings", key: "z", modifiers: ["command"]),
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
            givenWhen(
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
            then(
                assertThatActionBoundToKey(key: "9", modifiers: ["command", "option"], expectedAction: nil, excluding: "newTab")
            )
        )
    }

    // On AZERTY the "$" key needs no Shift, unlike on a US keyboard, so a binding recorded there
    // never carries a shift modifier — matching must honor that instead of assuming Shift is
    // always needed to produce "$".
    @Test
    func anEventMatchesABindingRecordedWithoutShiftForAShiftedUSCharacter() throws {
        try run(
            givenWhen(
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
            givenWhen(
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
            givenWhen(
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
            then(
                assertThatActionMatchingEvent(characters: "t", modifiers: [], expectedAction: nil)
            )
        )
    }

    @Test
    func anUnboundActionIsNeverMatched() throws {
        try run(
            givenWhen(
                clearShortcutActionBinding("renameTab")
            ),
            then(
                assertThatActionMatchingEvent(characters: "r", modifiers: ["command", "shift"], expectedAction: nil)
            )
        )
    }
}
