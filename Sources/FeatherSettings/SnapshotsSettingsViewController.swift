import AppKit
import FeatherCore

/// Content of the "Snapshots" settings tab: where snapshots are stored, and whether Feather takes
/// one automatically every hour.
final class SnapshotsSettingsViewController: NSViewController {
    private let pathField = NSTextField(labelWithString: "")
    // Internal rather than private so tests can hit-test it directly — see
    // SettingsLayoutTests.
    lazy var resetButton = NSButton(
        title: "Reset to Default",
        target: self,
        action: #selector(resetToDefault)
    )
    private lazy var automaticSnapshotsCheckbox = NSButton(
        checkboxWithTitle: "Take a snapshot automatically every hour",
        target: self,
        action: #selector(toggleAutomaticSnapshots)
    )

    override func loadView() {
        view = NSView()

        let locationHeading = NSTextField(labelWithString: "Snapshot Location")
        locationHeading.font = Theme.uiFontBold

        // Kept in the terminal's monospaced font deliberately — this displays a filesystem path,
        // not dialog chrome text.
        pathField.lineBreakMode = .byTruncatingMiddle
        pathField.font = Theme.font
        pathField.setContentHuggingPriority(.defaultLow, for: .horizontal)
        // Without this, Auto Layout treats the full (untruncated) path as non-negotiable, and a
        // long path plus both buttons needing more width than the fixed window allows forces the
        // window itself to grow instead of the path just truncating as intended.
        pathField.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        let chooseButton = NSButton(title: "Choose…", target: self, action: #selector(choose))
        chooseButton.font = Theme.uiFont
        resetButton.font = Theme.uiFont
        let pathRow = NSStackView(views: [pathField, chooseButton, resetButton])
        pathRow.orientation = .horizontal
        pathRow.spacing = Theme.settingsSpacing

        let automaticHeading = NSTextField(labelWithString: "Automatic Snapshots")
        automaticHeading.font = Theme.uiFontBold
        automaticSnapshotsCheckbox.font = Theme.uiFont

        let note = NSTextField(wrappingLabelWithString: "Changes take effect the next time Feather starts.")
        note.font = Theme.uiFont(ofSize: 11)
        note.textColor = .secondaryLabelColor

        let stack = NSStackView(views: [
            locationHeading, pathRow, automaticHeading, automaticSnapshotsCheckbox, note
        ])
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = Theme.settingsSpacing
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        // Closes the loop on view's height: without this, nothing ties the container's bottom
        // edge to anything, leaving its height ambiguous — Auto Layout was resolving that to zero,
        // so content rendered (unclipped) but had no actual hit-testable area underneath it.
        let bottom = stack.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        bottom.priority = .defaultHigh

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.topAnchor),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottom,
            pathRow.widthAnchor.constraint(equalTo: stack.widthAnchor),
            note.widthAnchor.constraint(equalTo: stack.widthAnchor)
        ])
    }

    override func viewWillAppear() {
        super.viewWillAppear()
        render()
    }

    private func render() {
        pathField.stringValue = Tuning.snapshotRoot.path
        resetButton.isEnabled = Tuning.snapshotRootOverride != nil
        automaticSnapshotsCheckbox.state = Tuning.automaticSnapshotsEnabled ? .on : .off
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

    @objc private func toggleAutomaticSnapshots() {
        Tuning.automaticSnapshotsEnabled = automaticSnapshotsCheckbox.state == .on
    }
}
