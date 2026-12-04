import AppKit
import UIFontPreference

/// Content of the "Appearance" settings tab: the font used in Settings and in the sidebar's tab
/// names — distinct from the terminal's own font, which stays fixed. Uses the system Font Panel,
/// and applies immediately.
public final class AppearanceSettingsViewController: NSViewController {
    var onFontChanged: (() -> Void)?

    private let previewLabel = NSTextField(wrappingLabelWithString: "")
    private lazy var resetButton = NSButton(
        title: "Reset to Default",
        target: self,
        action: #selector(resetToDefault)
    )

    public init() {
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override public func loadView() {
        view = NSView()

        let heading = NSTextField(labelWithString: "UI Font")
        heading.font = Theme.uiFontBold

        previewLabel.lineBreakMode = .byWordWrapping

        let chooseButton = NSButton(title: "Select Font…", target: self, action: #selector(chooseFont))
        chooseButton.font = Theme.uiFont
        resetButton.font = Theme.uiFont

        let buttonRow = NSStackView(views: [chooseButton, resetButton])
        buttonRow.orientation = .horizontal
        buttonRow.spacing = Theme.settingsSpacing

        let note = NSTextField(
            wrappingLabelWithString: "Used in this Settings window and for tab names in the sidebar."
        )
        note.font = Theme.uiFont(ofSize: 11)
        note.textColor = .secondaryLabelColor

        let stack = NSStackView(views: [heading, previewLabel, buttonRow, note])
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
            previewLabel.widthAnchor.constraint(equalTo: stack.widthAnchor),
            note.widthAnchor.constraint(equalTo: stack.widthAnchor)
        ])
    }

    override public func viewWillAppear() {
        super.viewWillAppear()
        render()
    }

    deinit {
        if NSFontManager.shared.target === self {
            NSFontManager.shared.target = nil
        }
    }

    private func render() {
        let font = Theme.uiFont
        previewLabel.font = font
        previewLabel.stringValue =
            "\(font.displayName ?? font.fontName), \(Int(font.pointSize))pt — "
            + "The quick brown fox jumps over the lazy dog."
        resetButton.isEnabled = UIFontPreference.override != nil
    }

    @objc private func chooseFont() {
        let fontManager = NSFontManager.shared
        fontManager.target = self
        fontManager.setSelectedFont(Theme.uiFont, isMultiple: false)
        fontManager.orderFrontFontPanel(self)
    }

    @objc func changeFont(_ sender: NSFontManager?) {
        guard let sender else { return }
        let newFont = sender.convert(Theme.uiFont)
        UIFontPreference.override = (name: newFont.fontName, size: Double(newFont.pointSize))
        render()
        onFontChanged?()
    }

    @objc private func resetToDefault() {
        UIFontPreference.override = nil
        render()
        onFontChanged?()
    }
}
