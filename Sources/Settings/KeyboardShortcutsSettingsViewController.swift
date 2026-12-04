import AppKit
import Shortcuts

/// Content of the "Keyboard Shortcuts" settings tab: one recordable shortcut per configurable
/// action, a way to unbind it, and a visible warning when a new shortcut steals one already in use
/// elsewhere. Changes apply immediately — there's no "next launch" note here, unlike Snapshots.
public final class KeyboardShortcutsSettingsViewController: NSViewController {
    private static let titleColumnWidth: CGFloat = 160

    private var recorders: [ShortcutAction: ShortcutRecorderControl] = [:]
    private let conflictLabel = NSTextField(wrappingLabelWithString: "")

    public init() {
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override public func loadView() {
        view = NSView()

        let heading = NSTextField(labelWithString: "Shortcuts")
        heading.font = Theme.uiFontBold

        let rows = ShortcutAction.allCases.map(makeRow)
        let rowStack = NSStackView(views: rows)
        rowStack.orientation = .vertical
        rowStack.alignment = .leading
        rowStack.spacing = Theme.settingsSpacing

        conflictLabel.font = Theme.uiFont(ofSize: 11)
        conflictLabel.textColor = .secondaryLabelColor

        let stack = NSStackView(views: [heading, rowStack, conflictLabel])
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = Theme.settingsSpacing
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        // Closes the loop on view's height — see the matching comment in
        // SnapshotsSettingsViewController.
        let bottom = stack.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        bottom.priority = .defaultHigh

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.topAnchor),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottom,
            rowStack.widthAnchor.constraint(equalTo: stack.widthAnchor),
            conflictLabel.widthAnchor.constraint(equalTo: stack.widthAnchor)
        ])
    }

    private func makeRow(for action: ShortcutAction) -> NSView {
        let titleLabel = NSTextField(wrappingLabelWithString: action.title)
        titleLabel.font = Theme.uiFont
        titleLabel.preferredMaxLayoutWidth = Self.titleColumnWidth
        titleLabel.widthAnchor.constraint(equalToConstant: Self.titleColumnWidth).isActive = true

        let recorder = ShortcutRecorderControl()
        recorder.binding = ShortcutBindings.binding(for: action)
        recorder.onBindingRecorded = { [weak self] newBinding in
            self?.commit(newBinding, for: action)
        }
        recorders[action] = recorder

        let clearButton = NSButton(
            image: NSImage(systemSymbolName: "xmark.circle.fill", accessibilityDescription: "Clear shortcut")
                ?? NSImage(),
            target: self,
            action: #selector(clearShortcut(_:))
        )
        clearButton.isBordered = false
        clearButton.tag = ShortcutAction.allCases.firstIndex(of: action) ?? 0

        let row = NSStackView(views: [titleLabel, recorder, clearButton])
        row.orientation = .horizontal
        row.spacing = Theme.settingsSpacing
        row.alignment = .centerY
        return row
    }

    private func commit(_ binding: KeyBinding, for action: ShortcutAction) {
        if let conflicting = ShortcutBindings.action(boundTo: binding, excluding: action) {
            ShortcutBindings.setBinding(nil, for: conflicting)
            recorders[conflicting]?.binding = nil
            ShortcutMenu.refresh(conflicting)
            conflictLabel.stringValue =
                "\(ShortcutRecorderControl.displayString(for: binding)) was already used by "
                + "\(conflicting.title) — moved it here instead."
        } else {
            conflictLabel.stringValue = ""
        }

        ShortcutBindings.setBinding(binding, for: action)
        recorders[action]?.binding = binding
        ShortcutMenu.refresh(action)
    }

    @objc private func clearShortcut(_ sender: NSButton) {
        guard ShortcutAction.allCases.indices.contains(sender.tag) else { return }
        let action = ShortcutAction.allCases[sender.tag]
        conflictLabel.stringValue = ""
        ShortcutBindings.setBinding(nil, for: action)
        recorders[action]?.binding = nil
        ShortcutMenu.refresh(action)
    }
}
