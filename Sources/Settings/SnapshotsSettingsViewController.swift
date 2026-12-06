import AppKit
import Snapshots

final class SnapshotsSettingsViewController: NSViewController {
    init() {
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private let pathField = NSTextField(labelWithString: "")
    lazy var resetButton = NSButton(
        title: "Reset to Default",
        target: self,
        action: #selector(resetToDefault)
    )
    override func loadView() {
        view = NSView()

        let locationHeading = NSTextField(labelWithString: "Snapshot Location")
        locationHeading.font = Theme.uiFontBold

        pathField.lineBreakMode = .byTruncatingMiddle
        pathField.font = Theme.filesystemPathFont
        letTheLongPathTruncateInsteadOfWideningTheWindow()

        let chooseButton = NSButton(title: "Choose…", target: self, action: #selector(choose))
        chooseButton.font = Theme.uiFont
        resetButton.font = Theme.uiFont
        let pathRow = NSStackView(views: [pathField, chooseButton, resetButton])
        pathRow.orientation = .horizontal
        pathRow.spacing = Theme.settingsSpacing

        let stack = NSStackView(views: [
            locationHeading, pathRow
        ])
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = Theme.settingsSpacing
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        let bottom = SettingsContentLayout.constraintResolvingTheContainersAmbiguousHeight(pinning: stack, to: view)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.topAnchor),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottom,
            pathRow.widthAnchor.constraint(equalTo: stack.widthAnchor)
        ])
    }

    private func letTheLongPathTruncateInsteadOfWideningTheWindow() {
        pathField.setContentHuggingPriority(.defaultLow, for: .horizontal)
        pathField.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    }

    override func viewWillAppear() {
        super.viewWillAppear()
        render()
    }

    private func render() {
        pathField.stringValue = SnapshotLocation.root.path
        resetButton.isEnabled = SnapshotLocation.override != nil
    }

    @objc private func choose() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = true
        panel.directoryURL = SnapshotLocation.root
        panel.message = "Choose where Feather stores session snapshots."
        guard let window = view.window else { return }
        panel.beginSheetModal(for: window) { [weak self] response in
            guard response == .OK, let url = panel.urls.first else { return }
            SnapshotLocation.override = url
            self?.render()
        }
    }

    @objc private func resetToDefault() {
        SnapshotLocation.override = nil
        render()
    }
}
