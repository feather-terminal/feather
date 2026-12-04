import Testing
import InstructionRunner
import InstructionBuilder

// Serialized: every test resets/sets actions' keys in the shared, global UserDefaults.standard,
// so running tests concurrently lets one test's reset wipe another's just-set state mid-assertion.
@Suite(.serialized)
struct ShortcutBindingsTests {
    @Test
    func anActionNeverConfiguredReportsItsDefaultBinding() throws {
        try InstructionRunner.run([
            expectShortcutActionBindingIsDefault("newTab")
        ])
    }

    @Test
    func settingABindingIsReadBackByTheSameAction() throws {
        try InstructionRunner.run([
            setShortcutActionBinding("newTab", key: "k", modifiers: ["command", "shift"]),
            expectShortcutActionBinding("newTab", key: "k", modifiers: ["command", "shift"])
        ])
    }

    @Test
    func unbindingAnActionReportsNoBindingRatherThanFallingBackToTheDefault() throws {
        try InstructionRunner.run([
            clearShortcutActionBinding("closeTab"),
            expectShortcutActionBindingIsNil("closeTab")
        ])
    }

    @Test
    func resettingAPreviouslyChangedActionRestoresItsDefault() throws {
        try InstructionRunner.run([
            setShortcutActionBinding("openSettings", key: "z", modifiers: ["command"]),
            resetShortcutActionToDefault("openSettings"),
            expectShortcutActionBindingIsDefault("openSettings")
        ])
    }

    @Test
    func theActionAlreadyUsingABindingIsFoundExcludingTheActionAsking() throws {
        try InstructionRunner.run([
            setShortcutActionBinding("newTab", key: "p", modifiers: ["command"]),
            expectActionBoundToKey(key: "p", modifiers: ["command"], expectedAction: "newTab", excluding: "closeTab"),
            expectActionBoundToKey(key: "p", modifiers: ["command"], expectedAction: nil, excluding: "newTab")
        ])
    }

    @Test
    func aBindingNobodyUsesReportsNoConflict() throws {
        try InstructionRunner.run([
            expectActionBoundToKey(key: "9", modifiers: ["command", "option"], expectedAction: nil, excluding: "newTab")
        ])
    }

    // On AZERTY the "$" key needs no Shift, unlike on a US keyboard, so a binding recorded there
    // never carries a shift modifier — matching must honor that instead of assuming Shift is
    // always needed to produce "$".
    @Test
    func anEventMatchesABindingRecordedWithoutShiftForAShiftedUSCharacter() throws {
        try InstructionRunner.run([
            setShortcutActionBinding("renameTab", key: "$", modifiers: ["command"]),
            expectActionMatchingEvent(characters: "$", modifiers: ["command"], expectedAction: "renameTab")
        ])
    }

    @Test
    func anEventMissingARequiredModifierDoesNotMatch() throws {
        try InstructionRunner.run([
            setShortcutActionBinding("renameTab", key: "$", modifiers: ["command", "shift"]),
            expectActionMatchingEvent(characters: "$", modifiers: ["command"], expectedAction: nil)
        ])
    }

    @Test
    func anEventWithAnExtraModifierDoesNotMatch() throws {
        try InstructionRunner.run([
            setShortcutActionBinding("renameTab", key: "$", modifiers: ["command"]),
            expectActionMatchingEvent(characters: "$", modifiers: ["command", "shift"], expectedAction: nil)
        ])
    }

    @Test
    func anEventWithNoModifiersNeverMatchesAnything() throws {
        try InstructionRunner.run([
            expectActionMatchingEvent(characters: "t", modifiers: [], expectedAction: nil)
        ])
    }

    @Test
    func anUnboundActionIsNeverMatched() throws {
        try InstructionRunner.run([
            clearShortcutActionBinding("renameTab"),
            expectActionMatchingEvent(characters: "r", modifiers: ["command", "shift"], expectedAction: nil)
        ])
    }
}
