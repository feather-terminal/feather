import AppKit
import Testing
@testable import FeatherSettings

/// Regression coverage for a real bug: each Settings tab's content view had its internal stack
/// pinned only by its top edge, leaving the container's own height ambiguous to Auto Layout. It
/// resolved to zero — content rendered (AppKit doesn't clip by default), but there was no
/// hit-testable area underneath any of it, so every button in every tab was unclickable.
///
/// `NSButton.performClick(nil)` would NOT have caught this: it invokes the target/action directly,
/// bypassing real hit-testing entirely. These tests instead attach each view controller to a real
/// (offscreen) window, force a layout pass, and check the geometry and hit-testing that an actual
/// click depends on.
@MainActor
struct SettingsLayoutTests {
    private static let minimumSaneHeight: CGFloat = 40

    @Test
    func theSnapshotsTabHasAHitTestableResetButton() {
        let controller = SnapshotsSettingsViewController()
        let window = attachAndLayout(controller)

        #expect(controller.view.bounds.height > Self.minimumSaneHeight)
        #expect(hitTest(controller.resetButton, in: window) === controller.resetButton)
    }

    @Test
    func theKeyboardShortcutsTabHasANonZeroHeight() {
        let controller = KeyboardShortcutsSettingsViewController()
        attachAndLayout(controller)

        #expect(controller.view.bounds.height > Self.minimumSaneHeight)
    }

    @Test
    func theAppearanceTabHasANonZeroHeight() {
        let controller = AppearanceSettingsViewController()
        attachAndLayout(controller)

        #expect(controller.view.bounds.height > Self.minimumSaneHeight)
    }

    /// Embeds `controller.view` in a real window, reproducing exactly how
    /// `SettingsViewController.showContent` embeds it (top/leading/trailing pinned, bottom only
    /// `lessThanOrEqualTo`, `translatesAutoresizingMaskIntoConstraints = false`) — not just forcing
    /// a frame, which would auto-generate constraints that mask the real ambiguity.
    @discardableResult
    private func attachAndLayout(_ controller: NSViewController) -> NSWindow {
        let size = Theme.settingsSize
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.titled],
            backing: .buffered,
            defer: true
        )
        let container = NSView(frame: NSRect(origin: .zero, size: size))
        window.contentView = container

        controller.view.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(controller.view)
        NSLayoutConstraint.activate([
            controller.view.topAnchor.constraint(equalTo: container.topAnchor),
            controller.view.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            controller.view.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            controller.view.bottomAnchor.constraint(lessThanOrEqualTo: container.bottomAnchor)
        ])
        container.layoutSubtreeIfNeeded()
        return window
    }

    /// The standard idiom for simulating "what would a click here actually hit": convert to the
    /// window's base coordinate system, then hit-test from the window's content view.
    private func hitTest(_ view: NSView, in window: NSWindow) -> NSView? {
        let centerInWindow = view.convert(NSPoint(x: view.bounds.midX, y: view.bounds.midY), to: nil)
        return window.contentView?.hitTest(centerInWindow)
    }
}
