import AppKit
import Settings

final class SnapshotRowCellView: NSTableCellView {
    static let identifier = NSUserInterfaceItemIdentifier("SnapshotRowCellView")

    private let titleField = NSTextField(labelWithString: "")

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        buildLayout()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        buildLayout()
    }

    private func buildLayout() {
        titleField.translatesAutoresizingMaskIntoConstraints = false
        titleField.font = Theme.uiFont
        titleField.lineBreakMode = .byTruncatingTail
        titleField.isEditable = false
        titleField.isSelectable = false
        titleField.isBordered = false
        titleField.drawsBackground = false
        addSubview(titleField)
        textField = titleField

        NSLayoutConstraint.activate([
            titleField.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Theme.sidebarRowPadding),
            titleField.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Theme.sidebarRowPadding),
            titleField.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    /// `maxWidth` is the column's width, used to decide whether to show a tooltip at all. The
    /// tooltip lives on the cell view itself (which already spans the full row) rather than on
    /// `titleField` (which is only as tall as its text) — that way it triggers anywhere over the
    /// row without needing to stretch the text field and break its vertical centering. A plain
    /// `toolTip` string also hides the instant the mouse leaves, unlike `allowsExpansionToolTips`.
    func configure(title: String, maxWidth: CGFloat) {
        titleField.stringValue = title
        let availableWidth = maxWidth - 2 * Theme.sidebarRowPadding
        let textWidth = (title as NSString).size(withAttributes: [.font: Theme.uiFont]).width
        toolTip = textWidth > availableWidth ? title : nil
    }
}
