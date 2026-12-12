import AppKit

@MainActor
public enum FocusedTerminalView {
    public static func inside(_ window: NSWindow?) -> FeatherTerminalView? {
        guard let window else { return nil }
        if let view = window.firstResponder as? FeatherTerminalView { return view }
        if window.firstResponder is NSText { return nil }
        guard let contentView = window.contentView else { return nil }
        return firstTerminalView(under: contentView)
    }

    private static func firstTerminalView(under view: NSView) -> FeatherTerminalView? {
        if let terminalView = view as? FeatherTerminalView { return terminalView }
        for subview in view.subviews {
            if let found = firstTerminalView(under: subview) { return found }
        }
        return nil
    }
}
