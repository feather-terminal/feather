import AppKit
import FeatherSettings

final class TabRowCellView: NSTableCellView {
    static let identifier = NSUserInterfaceItemIdentifier("TabRowCellView")

    let titleField = NSTextField(labelWithString: "")
    private let closeButton = NSButton()
    private let attentionDot = NSView()

    var onClose: (() -> Void)?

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
        titleField.focusRingType = .none
        addSubview(titleField)
        textField = titleField

        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.image = NSImage(systemSymbolName: "xmark", accessibilityDescription: "Close tab")
        closeButton.isBordered = false
        closeButton.bezelStyle = .inline
        closeButton.imageScaling = .scaleProportionallyDown
        closeButton.contentTintColor = .secondaryLabelColor
        closeButton.target = self
        closeButton.action = #selector(closeClicked)
        closeButton.refusesFirstResponder = true
        addSubview(closeButton)

        attentionDot.translatesAutoresizingMaskIntoConstraints = false
        attentionDot.wantsLayer = true
        attentionDot.layer?.backgroundColor = Theme.attentionDot.cgColor
        attentionDot.layer?.cornerRadius = Theme.attentionDotSize / 2
        attentionDot.isHidden = true
        addSubview(attentionDot)

        let padding = Theme.sidebarRowPadding
        NSLayoutConstraint.activate([
            titleField.leadingAnchor.constraint(equalTo: leadingAnchor, constant: padding),
            titleField.centerYAnchor.constraint(equalTo: centerYAnchor),
            titleField.trailingAnchor.constraint(lessThanOrEqualTo: attentionDot.leadingAnchor, constant: -6),

            attentionDot.trailingAnchor.constraint(equalTo: closeButton.leadingAnchor, constant: -6),
            attentionDot.centerYAnchor.constraint(equalTo: centerYAnchor),
            attentionDot.widthAnchor.constraint(equalToConstant: Theme.attentionDotSize),
            attentionDot.heightAnchor.constraint(equalToConstant: Theme.attentionDotSize),

            closeButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -padding),
            closeButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            closeButton.widthAnchor.constraint(equalToConstant: 12),
            closeButton.heightAnchor.constraint(equalToConstant: 12),
        ])
    }

    func configure(title: String, needsAttention: Bool) {
        titleField.stringValue = title
        attentionDot.isHidden = !needsAttention
    }

    @objc private func closeClicked() {
        onClose?()
    }

    func startEditing(delegate: NSTextFieldDelegate) {
        titleField.delegate = delegate
        titleField.isEditable = true
        titleField.isSelectable = true
        titleField.isBordered = true
        titleField.drawsBackground = true
        titleField.focusRingType = .default
        window?.makeFirstResponder(titleField)
        titleField.currentEditor()?.selectAll(nil)
    }

    func stopEditing() {
        titleField.isEditable = false
        titleField.isSelectable = false
        titleField.isBordered = false
        titleField.drawsBackground = false
        titleField.focusRingType = .none
    }
}
