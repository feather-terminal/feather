import AppKit

@MainActor
enum SettingsContentLayout {
    static func constraintResolvingTheContainersAmbiguousHeight(
        pinning stack: NSStackView,
        to container: NSView
    ) -> NSLayoutConstraint {
        let bottom = stack.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        bottom.priority = .defaultHigh
        return bottom
    }
}
