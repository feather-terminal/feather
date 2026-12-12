import Execution
import Instruction
import InstructionBuilder

public enum WorkspaceFuzzAction: Hashable, Sendable, CaseIterable {
    case openTab
    case closeTab
    case clickTab
    case renameTab
    case moveTab
    case focusApplication
    case unfocusApplication
    case triggerBell
    case triggerNotify
    case startForegroundCommand
    case finishForegroundCommand
    case markOutputJustArrived
    case advanceClockPastThePollInterval
    case advanceClockPastTheAttentionDebounce
    case recordWindowSnapshot
    case requestQuit
    case acceptConfirmation
    case declineConfirmation
    case emitTerminalBytes

    public var needsTheFakeTerminalSession: Bool {
        switch self {
        case .triggerBell, .triggerNotify, .startForegroundCommand,
             .finishForegroundCommand, .markOutputJustArrived:
            return true
        default:
            return false
        }
    }

    public func isAvailable(in state: ExecutionContext.FuzzObservableState) -> Bool {
        if state.pendingConfirmationCount > 0 {
            return self == .acceptConfirmation || self == .declineConfirmation
        }
        switch self {
        case .acceptConfirmation, .declineConfirmation:
            return false
        case .emitTerminalBytes:
            return state.tabCount >= 1
        case .openTab, .advanceClockPastThePollInterval, .advanceClockPastTheAttentionDebounce:
            return true
        case .focusApplication:
            return !state.isApplicationFocused
        case .unfocusApplication:
            return state.isApplicationFocused
        case .moveTab:
            return state.tabCount >= 2
        case .recordWindowSnapshot, .requestQuit:
            return state.tabCount >= 1
        default:
            return state.tabCount >= 1
        }
    }

    @MainActor
    public func instruction(
        in state: ExecutionContext.FuzzObservableState,
        choosing randomness: inout FuzzRandomness
    ) -> ActionInstruction {
        let index = state.tabCount > 0 ? randomness.index(upTo: state.tabCount) : 0
        switch self {
        case .openTab: return InstructionBuilder.openTab()
        case .closeTab: return InstructionBuilder.closeTabAtIndex(index)
        case .clickTab: return InstructionBuilder.clickTabAtIndex(index)
        case .renameTab: return InstructionBuilder.renameTabAtIndex(index, to: "Fuzzed \(randomness.index(upTo: 1000))")
        case .moveTab: return InstructionBuilder.moveTab(fromIndex: index, toIndex: randomness.index(upTo: state.tabCount))
        case .focusApplication: return InstructionBuilder.focusApplication()
        case .unfocusApplication: return InstructionBuilder.unfocusApplication()
        case .triggerBell: return InstructionBuilder.triggerTabBellAtIndex(index)
        case .triggerNotify: return InstructionBuilder.triggerTabNotifyAtIndex(index, message: "Fuzzed notification")
        case .startForegroundCommand: return InstructionBuilder.setTabForegroundCommandRunningAtIndex(index)
        case .finishForegroundCommand: return InstructionBuilder.setTabForegroundCommandNotRunningAtIndex(index)
        case .markOutputJustArrived: return InstructionBuilder.setTabLastOutputTimeToNowAtIndex(index)
        case .advanceClockPastThePollInterval: return InstructionBuilder.advanceClockByCommandPollIntervals(1)
        case .advanceClockPastTheAttentionDebounce: return InstructionBuilder.advanceClockByAttentionDebounces(1)
        case .recordWindowSnapshot: return InstructionBuilder.recordWindowSnapshot()
        case .requestQuit: return InstructionBuilder.requestQuit()
        case .emitTerminalBytes: return InstructionBuilder.openTab()
        case .acceptConfirmation: return InstructionBuilder.acceptOpenConfirmation()
        case .declineConfirmation: return InstructionBuilder.declineOpenConfirmation()
        }
    }
}

public struct FuzzRandomness {
    private var state: UInt64

    public init(seed: UInt64) {
        state = seed == 0 ? 0x9E3779B97F4A7C15 : seed
    }

    public mutating func next() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }

    public mutating func index(upTo limit: Int) -> Int {
        guard limit > 0 else { return 0 }
        return Int(next() % UInt64(limit))
    }

    public mutating func unitInterval() -> Double {
        Double(next() % 1_000_000) / 1_000_000
    }
}
