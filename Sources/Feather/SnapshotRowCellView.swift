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

    func configure(title: String, columnWidth: CGFloat) {
        titleField.stringValue = title
        toolTip = titleIsTruncated(title, within: columnWidth) ? title : nil
    }

    private func titleIsTruncated(_ title: String, within columnWidth: CGFloat) -> Bool {
        let availableWidth = columnWidth - 2 * Theme.sidebarRowPadding
        let textWidth = (title as NSString).size(withAttributes: [.font: Theme.uiFont]).width
        return textWidth > availableWidth
    }
}
