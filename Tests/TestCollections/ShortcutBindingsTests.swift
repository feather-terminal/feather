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
}
