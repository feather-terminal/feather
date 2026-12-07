import Testing
import InstructionRunner
import InstructionBuilder

@Suite(.serialized)
@MainActor
struct UIFontPreferenceTests {
    @Test
    func noOverrideMeansNil() throws {
        try run(
            given(
                clearUIFontPreferenceOverride()
            ),
            then(
                assertThatUIFontPreferenceOverrideIsNil()
            )
        )
    }

    @Test
    func settingAnOverrideIsReadBack() throws {
        try run(
            given(
                clearUIFontPreferenceOverride()
            ),
            when(
                setUIFontPreferenceOverride(name: "Helvetica-Bold", size: 15)
            ),
            then(
                assertThatUIFontPreferenceOverride(name: "Helvetica-Bold", size: 15)
            )
        )
    }

    @Test
    func clearingAPreviouslySetOverrideReturnsNilAgain() throws {
        try run(
            given(
                clearUIFontPreferenceOverride(),
                setUIFontPreferenceOverride(name: "Helvetica-Bold", size: 15)
            ),
            when(
                clearUIFontPreferenceOverride()
            ),
            then(
                assertThatUIFontPreferenceOverrideIsNil()
            )
        )
    }
}
