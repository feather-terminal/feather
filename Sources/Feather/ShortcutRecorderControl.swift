import AppKit
import FeatherCore

/// A click-to-record shortcut field, in the style of VSCode's or Warp's keybinding editors: shows
/// the current binding as a chip (e.g. "⌘T"), and on click waits for the next key combination.
/// Escape while recording cancels without changing anything.
final class ShortcutRecorderControl: NSButton {
    var binding: KeyBinding? {
        didSet { updateTitle() }
    }
    var onBindingRecorded: ((KeyBinding) -> Void)?

    private var isRecording = false
    private var monitor: Any?

    init() {
        super.init(frame: .zero)
        bezelStyle = .rounded
        setButtonType(.momentaryPushIn)
        font = Theme.uiFont
        target = self
        action = #selector(toggleRecording)
        widthAnchor.constraint(greaterThanOrEqualToConstant: 92).isActive = true
        updateTitle()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    deinit {
        if let monitor { NSEvent.removeMonitor(monitor) }
    }

    @objc private func toggleRecording() {
        if isRecording {
            stopRecording()
        } else {
            startRecording()
        }
    }

    private func startRecording() {
        isRecording = true
        title = "Press shortcut…"
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.handle(event)
            return nil
        }
    }

    private func stopRecording() {
        isRecording = false
        if let monitor {
            NSEvent.removeMonitor(monitor)
        }
        monitor = nil
        updateTitle()
    }

    private func handle(_ event: NSEvent) {
        guard event.keyCode != 53 else { // Escape cancels
            stopRecording()
            return
        }
        let modifiers = KeyModifiers(event.modifierFlags)
        guard !modifiers.isEmpty,
              let characters = event.charactersIgnoringModifiers?.lowercased(),
              !characters.isEmpty
        else { return }
        stopRecording()
        onBindingRecorded?(KeyBinding(key: characters, modifiers: modifiers))
    }

    private func updateTitle() {
        if isRecording { return }
        title = binding.map(Self.displayString) ?? "None"
    }

    static func displayString(for binding: KeyBinding) -> String {
        var symbol = ""
        if binding.modifiers.contains(.control) { symbol += "⌃" }
        if binding.modifiers.contains(.option) { symbol += "⌥" }
        if binding.modifiers.contains(.shift) { symbol += "⇧" }
        if binding.modifiers.contains(.command) { symbol += "⌘" }
        symbol += binding.key.uppercased()
        return symbol
    }
}
