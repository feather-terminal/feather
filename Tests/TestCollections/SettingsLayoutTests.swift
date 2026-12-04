import Testing
import InstructionRunner
import InstructionBuilder

/// Regression coverage for a real bug: each Settings tab's content view had its internal stack
/// pinned only by its top edge, leaving the container's own height ambiguous to Auto Layout. It
/// resolved to zero — content rendered (AppKit doesn't clip by default), but there was no
/// hit-testable area underneath any of it, so every button in every tab was unclickable.
///
/// These tests attach each view controller to a real (offscreen) window with the exact constraint
/// setup that `SettingsViewController.showContent` uses, force a layout pass, and check the
/// geometry and hit-testing that an actual click depends on. Direct hit-testing is essential
/// because `NSButton.performClick(nil)` invokes the target/action directly, bypassing real
/// hit-testing entirely.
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
