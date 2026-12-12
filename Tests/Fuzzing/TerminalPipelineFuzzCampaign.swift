import Execution
import Foundation
import Instruction
import InstructionBuilder

public struct TerminalPipelineFuzzReport: Sendable {
    public var sequencesRun = 0
    public var tabsOpened = 0
    public var byteEmissions = 0
    public var corpusBytesEmitted = 0
    public var lifecycleActionsApplied = 0
    public var attentionReportsProvoked = 0
    public var tabsFlaggedForAttention = 0
}

public struct TerminalPipelineFuzzCampaign {
    private let sequenceCount: Int
    private let stepsPerSequence: Int
    private let escapeSequencesPerEmission: Int

    public init(sequenceCount: Int, stepsPerSequence: Int, escapeSequencesPerEmission: Int = 40) {
        self.sequenceCount = sequenceCount
        self.stepsPerSequence = stepsPerSequence
        self.escapeSequencesPerEmission = escapeSequencesPerEmission
    }

    @MainActor
    public func run(startingAtSeed firstSeed: UInt64) async throws -> TerminalPipelineFuzzReport {
        var report = TerminalPipelineFuzzReport()
        for offset in 0..<sequenceCount {
            try await runOneSequence(seed: firstSeed &+ UInt64(offset), report: &report)
        }
        return report
    }

    @MainActor
    private func runOneSequence(seed: UInt64, report: inout TerminalPipelineFuzzReport) async throws {
        let context = ExecutionContext()
        try context.startApplicationWithRealTerminalPipelines()
        defer { context.discardEmittedTerminalCorpora() }

        let generator = TerminalCorpusGenerator()
        var randomness = FuzzRandomness(seed: seed)
        var trail: [WorkspaceFuzzAction] = []
        var corpusSeed = seed

        try await openAndVisitTwoTabs(in: context, trail: &trail, report: &report, seed: seed)

        for step in 0..<stepsPerSequence {
            let state = context.fuzzObservableState
            if state.pendingConfirmationCount == 0, step % 2 == 0, state.tabCount > 0 {
                corpusSeed = corpusSeed &+ 0x9E3779B97F4A7C15
                let bytes = generator.corpus(seed: corpusSeed, sequenceCount: escapeSequencesPerEmission)
                let targetTab = randomness.index(upTo: state.tabCount)
                trail.append(.emitTerminalBytes)
                do {
                    try context.emitTerminalBytes(bytes, intoTabAt: targetTab)
                } catch {
                    throw FuzzFinding(seed: seed, actions: trail, underlying: "\(error)")
                }
                report.byteEmissions += 1
                report.corpusBytesEmitted += bytes.count
                try await settle(context, seed: seed, trail: trail)
                continue
            }

            let candidates = WorkspaceFuzzAction.allCases.filter {
                $0.isAvailable(in: state) && !$0.needsTheFakeTerminalSession && $0 != .emitTerminalBytes
            }
            guard !candidates.isEmpty else { break }
            let chosen = candidates[randomness.index(upTo: candidates.count)]
            trail.append(chosen)
            do {
                try chosen.instruction(in: state, choosing: &randomness).run(in: context)
            } catch {
                throw FuzzFinding(seed: seed, actions: trail, underlying: "\(error)")
            }
            report.lifecycleActionsApplied += 1
            try await settle(context, seed: seed, trail: trail)
        }

        let finalState = context.fuzzObservableState
        report.sequencesRun += 1
        report.attentionReportsProvoked += finalState.postedNotificationCount
        report.tabsFlaggedForAttention += finalState.flaggedTabCount
    }

    @MainActor
    private func openAndVisitTwoTabs(
        in context: ExecutionContext,
        trail: inout [WorkspaceFuzzAction],
        report: inout TerminalPipelineFuzzReport,
        seed: UInt64
    ) async throws {
        for _ in 0..<2 {
            trail.append(.openTab)
            try InstructionBuilder.openTab().run(in: context)
            report.tabsOpened += 1
        }
        trail.append(.clickTab)
        try InstructionBuilder.clickTabAtIndex(0).run(in: context)
        trail.append(.clickTab)
        try InstructionBuilder.clickTabAtIndex(1).run(in: context)
        trail.append(.unfocusApplication)
        try InstructionBuilder.unfocusApplication().run(in: context)
        try await settle(context, seed: seed, trail: trail)
    }

    @MainActor
    private func settle(_ context: ExecutionContext, seed: UInt64, trail: [WorkspaceFuzzAction]) async throws {
        for _ in 0..<6 {
            try? await Task.sleep(nanoseconds: 5_000_000)
        }
        do {
            try context.checkWorkspaceInvariants()
        } catch {
            throw FuzzFinding(seed: seed, actions: trail, underlying: "\(error)")
        }
        if let refusal = context.terminalCorpusRefusals.first {
            throw FuzzFinding(seed: seed, actions: trail, underlying: "the harness refused work: \(refusal)")
        }
    }
}
