import Execution
import Foundation
import Instruction
import InstructionBuilder

public struct FuzzFinding: Error, CustomStringConvertible {
    public let seed: UInt64
    public let actions: [WorkspaceFuzzAction]
    public let underlying: String

    public var description: String {
        "seed \(seed) failed after \(actions.count) actions: \(underlying)\n"
            + actions.enumerated().map { "  \($0.offset + 1). \($0.element)" }.joined(separator: "\n")
    }
}

public struct FuzzCampaignReport: Sendable {
    public var sequencesRun = 0
    public var actionsApplied = 0
    public var actionsRejectedByPrecondition = 0
    public var distinctStatesVisited = 0
    public var distinctTransitionsCovered = 0
    public var notificationsProvoked = 0
    public var tabsFlaggedForAttention = 0

    public var productiveActionShare: Double {
        actionsApplied == 0 ? 0 : Double(notificationsProvoked) / Double(actionsApplied)
    }
}

public struct FuzzTransition: Hashable, Sendable {
    let before: AbstractWorkspaceState
    let action: WorkspaceFuzzAction
    let after: AbstractWorkspaceState
}

public struct AbstractWorkspaceState: Hashable, Sendable {
    let tabCountBucket: Int
    let activeIsFirst: Bool
    let activeIsLast: Bool
    let isApplicationFocused: Bool
    let hasPendingConfirmation: Bool
    let hasFlaggedTab: Bool
}

public struct WorkspaceFuzzCampaign {
    public enum Strategy: Sendable, CustomStringConvertible, CaseIterable {
        case uniform
        case swarmWithPerturbedWeights
        case omittingTheActionsThatSuppressAttention

        public var description: String {
            switch self {
            case .uniform: return "uniform"
            case .swarmWithPerturbedWeights: return "swarm"
            case .omittingTheActionsThatSuppressAttention: return "omitting the attention suppressors"
            }
        }
    }

    private let strategy: Strategy
    private let sequenceCount: Int
    private let actionsPerSequence: Int

    public init(strategy: Strategy, sequenceCount: Int, actionsPerSequence: Int) {
        self.strategy = strategy
        self.sequenceCount = sequenceCount
        self.actionsPerSequence = actionsPerSequence
    }

    @MainActor
    public func run(startingAtSeed firstSeed: UInt64) throws -> FuzzCampaignReport {
        var report = FuzzCampaignReport()
        var statesSeen: Set<ExecutionContext.FuzzObservableState> = []
        var transitionsSeen: Set<FuzzTransition> = []
        for offset in 0..<sequenceCount {
            let seed = firstSeed &+ UInt64(offset)
            try runOneSequence(
                seed: seed, report: &report, statesSeen: &statesSeen, transitionsSeen: &transitionsSeen
            )
        }
        report.distinctStatesVisited = statesSeen.count
        report.distinctTransitionsCovered = transitionsSeen.count
        return report
    }

    private static let actionsThatSuppressAttention: Set<WorkspaceFuzzAction> = [
        .clickTab, .focusApplication
    ]

    private func alphabet(for seed: UInt64) -> [WorkspaceFuzzAction] {
        if case .omittingTheActionsThatSuppressAttention = strategy {
            return WorkspaceFuzzAction.allCases.filter { !Self.actionsThatSuppressAttention.contains($0) }
        }
        guard case .swarmWithPerturbedWeights = strategy else { return WorkspaceFuzzAction.allCases }
        var randomness = FuzzRandomness(seed: seed &* 0x2545F4914F6CDD1D)
        let omitted = WorkspaceFuzzAction.allCases.filter { action in
            guard action != .acceptConfirmation, action != .declineConfirmation else { return false }
            return randomness.unitInterval() < 0.25
        }
        let kept = WorkspaceFuzzAction.allCases.filter { !omitted.contains($0) }
        return kept.isEmpty ? WorkspaceFuzzAction.allCases : kept
    }

    private func weights(for seed: UInt64, over alphabet: [WorkspaceFuzzAction]) -> [Double] {
        guard case .swarmWithPerturbedWeights = strategy else {
            return Array(repeating: 1, count: alphabet.count)
        }
        var randomness = FuzzRandomness(seed: seed &* 0x9E3779B97F4A7C15 &+ 7)
        return alphabet.map { _ in 0.25 + randomness.unitInterval() * 3.75 }
    }

    @MainActor
    private func runOneSequence(
        seed: UInt64,
        report: inout FuzzCampaignReport,
        statesSeen: inout Set<ExecutionContext.FuzzObservableState>,
        transitionsSeen: inout Set<FuzzTransition>
    ) throws {
        let context = ExecutionContext()
        try InstructionBuilder.startApplication().run(in: context)
        try InstructionBuilder.openTab().run(in: context)

        let availableAlphabet = alphabet(for: seed)
        let actionWeights = weights(for: seed, over: availableAlphabet)
        var randomness = FuzzRandomness(seed: seed)
        var applied: [WorkspaceFuzzAction] = []
        let notificationsBefore = context.fuzzObservableState.postedNotificationCount

        for _ in 0..<actionsPerSequence {
            let state = context.fuzzObservableState
            statesSeen.insert(state)
            let candidates = availableAlphabet.enumerated().filter { $0.element.isAvailable(in: state) }
            report.actionsRejectedByPrecondition += availableAlphabet.count - candidates.count
            guard !candidates.isEmpty else { break }
            let chosen = pick(from: candidates, weights: actionWeights, using: &randomness)
            let instruction = chosen.instruction(in: state, choosing: &randomness)
            applied.append(chosen)
            do {
                try instruction.run(in: context)
                try context.checkWorkspaceInvariants()
            } catch {
                throw FuzzFinding(seed: seed, actions: applied, underlying: "\(error)")
            }
            transitionsSeen.insert(
                FuzzTransition(before: abstraction(of: state), action: chosen,
                               after: abstraction(of: context.fuzzObservableState))
            )
            report.actionsApplied += 1
        }

        let finalState = context.fuzzObservableState
        statesSeen.insert(finalState)
        report.sequencesRun += 1
        report.notificationsProvoked += finalState.postedNotificationCount - notificationsBefore
        report.tabsFlaggedForAttention += finalState.flaggedTabCount
    }

    private func abstraction(of state: ExecutionContext.FuzzObservableState) -> AbstractWorkspaceState {
        AbstractWorkspaceState(
            tabCountBucket: min(state.tabCount, 3),
            activeIsFirst: state.activeIndex == 0,
            activeIsLast: state.tabCount > 0 && state.activeIndex == state.tabCount - 1,
            isApplicationFocused: state.isApplicationFocused,
            hasPendingConfirmation: state.pendingConfirmationCount > 0,
            hasFlaggedTab: state.flaggedTabCount > 0
        )
    }

    private func pick(
        from candidates: [(offset: Int, element: WorkspaceFuzzAction)],
        weights: [Double],
        using randomness: inout FuzzRandomness
    ) -> WorkspaceFuzzAction {
        let total = candidates.reduce(0.0) { $0 + weights[$1.offset] }
        var target = randomness.unitInterval() * total
        for candidate in candidates {
            target -= weights[candidate.offset]
            if target <= 0 { return candidate.element }
        }
        return candidates[candidates.count - 1].element
    }
}
