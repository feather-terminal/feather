import Foundation
import Fuzzing
import Testing

@MainActor
struct WorkspaceFuzzTests {
    private static var sequenceCount: Int {
        ProcessInfo.processInfo.environment["FEATHER_FUZZ_SEQUENCES"].flatMap(Int.init) ?? 20
    }

    private static var actionsPerSequence: Int {
        ProcessInfo.processInfo.environment["FEATHER_FUZZ_ACTIONS"].flatMap(Int.init) ?? 25
    }

    private static var pipelineSequenceCount: Int {
        ProcessInfo.processInfo.environment["FEATHER_FUZZ_PIPELINE_SEQUENCES"].flatMap(Int.init) ?? 6
    }

    private static var startingSeed: UInt64 {
        ProcessInfo.processInfo.environment["FEATHER_FUZZ_SEED"].flatMap(UInt64.init) ?? 1
    }

    @Test
    func aRealTerminalPipelineNeverRendersTheSidebarOffTheMainThread() async throws {
        let campaign = TerminalPipelineFuzzCampaign(
            sequenceCount: Self.pipelineSequenceCount,
            stepsPerSequence: 8
        )
        let report = try await campaign.run(startingAtSeed: Self.startingSeed)
        print("pipeline: \(report)")
        #expect(report.sequencesRun == Self.pipelineSequenceCount)
        #expect(report.corpusBytesEmitted > 0)
    }

    @Test(arguments: [
        WorkspaceFuzzCampaign.Strategy.uniform,
        .swarmWithPerturbedWeights,
        .omittingTheActionsThatSuppressAttention
    ])
    func everyFuzzStrategyKeepsTheSidebarConsistentWithTheWorkspace(
        strategy: WorkspaceFuzzCampaign.Strategy
    ) throws {
        let campaign = WorkspaceFuzzCampaign(
            strategy: strategy,
            sequenceCount: Self.sequenceCount,
            actionsPerSequence: Self.actionsPerSequence
        )
        let report = try campaign.run(startingAtSeed: Self.startingSeed)
        print("\(strategy): \(report)")
        #expect(report.sequencesRun == Self.sequenceCount)
        #expect(report.actionsApplied > 0)
    }
}
