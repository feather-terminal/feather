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

// Serialized: touches the shared, global UserDefaults.standard, same reasoning as
// ShortcutBindingsTests.
@Suite(.serialized)
struct UIFontPreferenceLegacyTests {
    init() {
        UIFontPreference.override = nil
    }

    @Test
    func noOverrideMeansNil() {
        #expect(UIFontPreference.override == nil)
    }

    @Test
    func settingAnOverrideIsReadBack() {
        UIFontPreference.override = (name: "Helvetica-Bold", size: 15)

        let readBack = UIFontPreference.override
        #expect(readBack?.name == "Helvetica-Bold")
        #expect(readBack?.size == 15)
    }

    @Test
    func clearingAPreviouslySetOverrideReturnsNilAgain() {
        UIFontPreference.override = (name: "Helvetica-Bold", size: 15)

        UIFontPreference.override = nil

        #expect(UIFontPreference.override == nil)
    }
}
