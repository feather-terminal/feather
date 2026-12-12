import AppKit
import Shortcuts

final class ShortcutRecorderControl: NSButton {
    var binding: KeyBinding? {
        didSet { updateTitle() }
    }
    var onBindingRecorded: ((KeyBinding) -> Void)?

    private static let escapeKeyCode: UInt16 = 53
    private var isRecording = false
    nonisolated(unsafe) private var keyDownMonitorRemovedWhenThisControlGoesAway: Any?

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
        if let keyDownMonitorRemovedWhenThisControlGoesAway { NSEvent.removeMonitor(keyDownMonitorRemovedWhenThisControlGoesAway) }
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
        keyDownMonitorRemovedWhenThisControlGoesAway = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.handle(event)
            return nil
        }
    }

    private func stopRecording() {
        isRecording = false
        if let keyDownMonitorRemovedWhenThisControlGoesAway {
            NSEvent.removeMonitor(keyDownMonitorRemovedWhenThisControlGoesAway)
        }
        keyDownMonitorRemovedWhenThisControlGoesAway = nil
        updateTitle()
    }

    private func handle(_ event: NSEvent) {
        guard event.keyCode != Self.escapeKeyCode else {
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
