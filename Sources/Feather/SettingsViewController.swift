import AppKit
import FeatherCore

final class SettingsViewController: NSViewController {
    private let pathField = NSTextField(labelWithString: "")
    private lazy var resetButton = NSButton(
        title: "Reset to Default",
        target: self,
        action: #selector(resetToDefault)
    )

    override func loadView() {
        view = NSView(frame: NSRect(origin: .zero, size: Theme.settingsSize))
        preferredContentSize = Theme.settingsSize

        let heading = NSTextField(labelWithString: "Snapshot Location")
        heading.font = NSFont.boldSystemFont(ofSize: 13)

        pathField.lineBreakMode = .byTruncatingMiddle
        pathField.font = Theme.font

        let chooseButton = NSButton(title: "Choose…", target: self, action: #selector(choose))

        let pathRow = NSStackView(views: [pathField, chooseButton, resetButton])
        pathRow.orientation = .horizontal
        pathRow.spacing = Theme.settingsSpacing
        pathField.setContentHuggingPriority(.defaultLow, for: .horizontal)

        let note = NSTextField(labelWithString: "Changes take effect the next time Feather starts.")
        note.font = NSFont.systemFont(ofSize: 11)
        note.textColor = .secondaryLabelColor

        let close = NSButton(title: "Close", target: self, action: #selector(closeSettings))
        close.keyEquivalent = "\u{1b}"
        let closeRow = NSStackView(views: [close])
        closeRow.orientation = .horizontal

        let stack = NSStackView(views: [heading, pathRow, note, closeRow])
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = Theme.settingsSpacing
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.topAnchor, constant: Theme.settingsSpacing),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Theme.settingsSpacing),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Theme.settingsSpacing),
            pathRow.widthAnchor.constraint(equalTo: stack.widthAnchor)
        ])
    }

    override func viewWillAppear() {
        super.viewWillAppear()
        render()
    }

    private func render() {
        let isOverridden = Tuning.snapshotRootOverride != nil
        pathField.stringValue = Tuning.snapshotRoot.path
        resetButton.isEnabled = isOverridden
    }

    @objc private func choose() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = true
        panel.directoryURL = Tuning.snapshotRoot
        panel.message = "Choose where Feather stores session snapshots."
        guard let window = view.window else { return }
        panel.beginSheetModal(for: window) { [weak self] response in
            guard response == .OK, let url = panel.urls.first else { return }
            Tuning.snapshotRootOverride = url
            self?.render()
        }
    }

    @objc private func resetToDefault() {
        Tuning.snapshotRootOverride = nil
        render()
    }

    @objc private func closeSettings() {
        presentingViewController?.dismiss(self)
    }
}
