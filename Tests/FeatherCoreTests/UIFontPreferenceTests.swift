import Testing
@testable import FeatherCore

// Serialized: touches the shared, global UserDefaults.standard, same reasoning as
// ShortcutBindingsTests.
@Suite(.serialized)
struct UIFontPreferenceTests {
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
