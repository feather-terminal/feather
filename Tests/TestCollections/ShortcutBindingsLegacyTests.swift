import Testing
@testable import Runtime
@testable import Tuning
@testable import Confirmations
@testable import SidebarModel
@testable import UIFontPreference
@testable import Shortcuts
@testable import AgentModel
@testable import AgentSessions
@testable import TabModel
@testable import TabController
@testable import Snapshots
@testable import Attention
@testable import Workspace

// Serialized: every test resets ALL actions' keys in the shared, global UserDefaults.standard,
// so running tests concurrently lets one test's init() wipe another's just-set state mid-assertion.
@Suite(.serialized)
struct ShortcutBindingsLegacyTests {
    init() {
        for action in ShortcutAction.allCases {
            ShortcutBindings.resetToDefault(action)
        }
    }

    @Test
    func anActionNeverConfiguredReportsItsDefaultBinding() {
        #expect(ShortcutBindings.binding(for: .newTab) == ShortcutAction.newTab.defaultBinding)
    }

    @Test
    func settingABindingIsReadBackByTheSameAction() {
        let binding = KeyBinding(key: "k", modifiers: [.command, .shift])

        ShortcutBindings.setBinding(binding, for: .newTab)

        #expect(ShortcutBindings.binding(for: .newTab) == binding)
    }

    @Test
    func unbindingAnActionReportsNoBindingRatherThanFallingBackToTheDefault() {
        ShortcutBindings.setBinding(nil, for: .closeTab)

        #expect(ShortcutBindings.binding(for: .closeTab) == nil)
    }

    @Test
    func resettingAPreviouslyChangedActionRestoresItsDefault() {
        ShortcutBindings.setBinding(KeyBinding(key: "z", modifiers: .command), for: .openSettings)

        ShortcutBindings.resetToDefault(.openSettings)

        #expect(ShortcutBindings.binding(for: .openSettings) == ShortcutAction.openSettings.defaultBinding)
    }

    @Test
    func theActionAlreadyUsingABindingIsFoundExcludingTheActionAsking() {
        let binding = KeyBinding(key: "p", modifiers: .command)
        ShortcutBindings.setBinding(binding, for: .newTab)

        #expect(ShortcutBindings.action(boundTo: binding, excluding: .closeTab) == .newTab)
        #expect(ShortcutBindings.action(boundTo: binding, excluding: .newTab) == nil)
    }

    @Test
    func aBindingNobodyUsesReportsNoConflict() {
        let binding = KeyBinding(key: "9", modifiers: [.command, .option])

        #expect(ShortcutBindings.action(boundTo: binding, excluding: .newTab) == nil)
    }
}
