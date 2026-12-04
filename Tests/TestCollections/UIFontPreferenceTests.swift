import Testing
import InstructionRunner
import InstructionBuilder

// Serialized: every test resets UIFontPreference.override in ExecutionContext.init(),
// and UIFontPreference stores to the shared, global UserDefaults.standard,
// so running tests concurrently lets one test's reset wipe another's just-set state mid-assertion.
@Suite(.serialized)
struct UIFontPreferenceTests {
    @Test
    func noOverrideMeansNil() throws {
        try run(
            then(
                assertThatUIFontPreferenceOverrideIsNil()
            )
        )
    }

    @Test
    func settingAnOverrideIsReadBack() throws {
        try run(
            givenWhen(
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
            givenWhen(
                setUIFontPreferenceOverride(name: "Helvetica-Bold", size: 15),
                clearUIFontPreferenceOverride()
            ),
            then(
                assertThatUIFontPreferenceOverrideIsNil()
            )
        )
    }
}
