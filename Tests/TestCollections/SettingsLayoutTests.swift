import Testing
import InstructionRunner
import InstructionBuilder

@MainActor
struct SettingsLayoutTests {
    private static let minimumSaneHeight: Double = 40

    @Test
    func theSnapshotsTabHasAHitTestableResetButton() throws {
        try run(
            givenWhen(
                createSettingsViewController(tabName: "snapshots"),
                attachSettingsViewControllerToWindow()
            ),
            then(
                assertThatSettingsViewHeightGreaterThan(Self.minimumSaneHeight),
                assertThatSettingsResetButtonIsHitTestable()
            )
        )
    }

    @Test
    func theKeyboardShortcutsTabHasANonZeroHeight() throws {
        try run(
            givenWhen(
                createSettingsViewController(tabName: "keyboardShortcuts"),
                attachSettingsViewControllerToWindow()
            ),
            then(
                assertThatSettingsViewHeightGreaterThan(Self.minimumSaneHeight)
            )
        )
    }

    @Test
    func theAppearanceTabHasANonZeroHeight() throws {
        try run(
            givenWhen(
                createSettingsViewController(tabName: "appearance"),
                attachSettingsViewControllerToWindow()
            ),
            then(
                assertThatSettingsViewHeightGreaterThan(Self.minimumSaneHeight)
            )
        )
    }
}
