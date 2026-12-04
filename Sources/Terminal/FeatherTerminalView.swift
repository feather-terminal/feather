import AppKit
import Carbon.HIToolbox
import SwiftTerm

public enum ShiftReturn {
    public static let bytes: [UInt8] = [0x1b, 13]

    public static func isPressed(in event: NSEvent) -> Bool {
        guard event.keyCode == UInt16(kVK_Return) else { return false }
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        guard flags.contains(.shift) else { return false }
        return flags.isDisjoint(with: [.control, .option, .command])
    }
}

public final class FeatherTerminalView: LocalProcessTerminalView {
    public var onBell: (() -> Void)?
    public var onNotify: ((String) -> Void)?
    public private(set) var lastOutputAt: Date?
    public private(set) var lastInputAt: Date?

    public func sendShiftReturn(for event: NSEvent) -> Bool {
        guard ShiftReturn.isPressed(in: event),
              getTerminal().keyboardEnhancementFlags.isEmpty
        else { return false }
        send(ShiftReturn.bytes)
        return true
    }

    public override func dataReceived(slice: ArraySlice<UInt8>) {
        lastOutputAt = Date()
        allowMouseReporting = getTerminal().mouseMode != .off
        super.dataReceived(slice: slice)
    }

    public override func send(source: TerminalView, data: ArraySlice<UInt8>) {
        lastInputAt = Date()
        super.send(source: source, data: data)
    }

    public override func bell(source: Terminal) {
        onBell?()
        super.bell(source: source)
    }
}
