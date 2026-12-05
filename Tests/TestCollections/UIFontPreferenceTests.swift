import Testing
import InstructionRunner
import InstructionBuilder

// Serialized: UIFontPreference stores to the shared, global UserDefaults.standard, so these tests
// cannot run concurrently with each other — one test's clear would wipe another's just-set state
// mid-assertion. Each test clears the override itself rather than relying on ExecutionContext,
// which deliberately leaves this process-wide state alone.
@Suite(.serialized)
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
