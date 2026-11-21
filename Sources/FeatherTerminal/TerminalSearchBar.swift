import AppKit

@MainActor
public final class TerminalSearchBar: NSView, NSTextFieldDelegate {
    public var onTermChanged: ((String) -> Void)?
    public var onNext: (() -> Void)?
    public var onPrevious: (() -> Void)?
    public var onClose: (() -> Void)?

    private let field = NSTextField()
    private let counter = NSTextField(labelWithString: "")

    public override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        buildSubviews()
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    public var term: String {
        field.stringValue
    }

    public func show(_ summary: TerminalSearchSummary) {
        if field.stringValue.isEmpty {
            counter.stringValue = ""
        } else if summary.total == 0 {
            counter.stringValue = "No matches"
        } else if summary.index == 0 {
            counter.stringValue = "\(summary.total) matches"
        } else {
            counter.stringValue = "\(summary.index)/\(summary.total)"
        }
    }

    public func takeFocus() {
        window?.makeFirstResponder(field)
        field.currentEditor()?.selectAll(nil)
    }

    public func restore(_ term: String) {
        field.stringValue = term
    }

    public func reset() {
        field.stringValue = ""
        counter.stringValue = ""
    }

    public func controlTextDidChange(_ notification: Notification) {
        onTermChanged?(field.stringValue)
    }

    public func control(_ control: NSControl, textView: NSTextView, doCommandBy selector: Selector) -> Bool {
        switch selector {
        case #selector(NSResponder.insertNewline(_:)):
            onNext?()
        case #selector(NSResponder.insertNewlineIgnoringFieldEditor(_:)), #selector(NSResponder.insertBacktab(_:)):
            onPrevious?()
        case #selector(NSResponder.cancelOperation(_:)):
            onClose?()
        default:
            return false
        }
        return true
    }

    private func buildSubviews() {
        wantsLayer = true
        layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
        layer?.borderColor = NSColor.separatorColor.cgColor
        layer?.borderWidth = 1
        layer?.cornerRadius = 6

        field.placeholderString = "Find"
        field.delegate = self
        field.font = NSFont.systemFont(ofSize: 12)
        field.translatesAutoresizingMaskIntoConstraints = false

        counter.font = NSFont.systemFont(ofSize: 11)
        counter.textColor = .secondaryLabelColor
        counter.alignment = .right
        counter.translatesAutoresizingMaskIntoConstraints = false

        addSubview(field)
        addSubview(counter)

        NSLayoutConstraint.activate([
            field.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            field.centerYAnchor.constraint(equalTo: centerYAnchor),
            field.widthAnchor.constraint(equalToConstant: 200),
            counter.leadingAnchor.constraint(equalTo: field.trailingAnchor, constant: 8),
            counter.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            counter.centerYAnchor.constraint(equalTo: centerYAnchor),
            counter.widthAnchor.constraint(greaterThanOrEqualToConstant: 72)
        ])
    }
}
