import Foundation
import AppKit
import Execution
import InstructionInput
@testable import Runtime
@testable import Tuning
@testable import Confirmations
@testable import SidebarModel
@testable import UIFontPreference
@testable import Shortcuts
@testable import AgentModel
@testable import AgentSessions
@testable import TabModel
@testable import TabController
@testable import Snapshots
@testable import Attention
@testable import Workspace

public struct StartApplicationInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.startApplication()
    }
}

public struct SetTimeZoneOffsetSecondsInstruction: Instruction {
    let seconds: Int
    public init(seconds: Int) { self.seconds = seconds }
    public func run(in context: ExecutionContext) throws {
        context.setTimeZoneOffsetSeconds(seconds)
    }
}

public struct SeedLegacyScrollbackLeftoverInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.seedLegacyScrollbackLeftover()
    }
}

public struct OpenTabInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.openTab()
    }
}

public struct SetWorkingDirectoryInstruction: Instruction {
    let index: Int
    let directory: String
    public init(index: Int, directory: String) {
        self.index = index
        self.directory = directory
    }
    public func run(in context: ExecutionContext) throws {
        try context.setWorkingDirectory(ofTabAt: index, to: directory)
    }
}

public struct ActivateTabInstruction: Instruction {
    let index: Int
    public init(index: Int) { self.index = index }
    public func run(in context: ExecutionContext) throws {
        try context.activateTab(atIndex: index)
    }
}

public struct RenameTabInstruction: Instruction {
    let index: Int
    let title: String
    public init(index: Int, title: String) {
        self.index = index
        self.title = title
    }
    public func run(in context: ExecutionContext) throws {
        try context.renameTab(atIndex: index, to: title)
    }
}

public struct AnswerOpenConfirmationInstruction: Instruction {
    let accept: Bool
    public init(accept: Bool) { self.accept = accept }
    public func run(in context: ExecutionContext) throws {
        try context.answerOpenConfirmation(accept: accept)
    }
}

public struct CloseTabInstruction: Instruction {
    let index: Int
    public init(index: Int) { self.index = index }
    public func run(in context: ExecutionContext) throws {
        try context.closeTab(atIndex: index)
    }
}

public struct RequestQuitInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.requestQuit()
    }
}

public struct TerminateAllTabsImmediatelyInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.terminateAllTabsImmediately()
    }
}

public struct StartRealProcessTreeInstruction: @preconcurrency Instruction {
    public init() {}
    @MainActor
    public func run(in context: ExecutionContext) throws {
        try context.startRealProcessTree()
    }
}

public struct ExpectRealProcessTreeIsRunningInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertRealProcessTreeIsRunning()
    }
}

public struct TerminateRealProcessTreeInstruction: @preconcurrency Instruction {
    public init() {}
    @MainActor
    public func run(in context: ExecutionContext) throws {
        try context.terminateRealProcessTree()
    }
}

public struct ExpectRealProcessTreeWasTerminatedInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertRealProcessTreeWasTerminated()
    }
}

public struct AdvanceClockInstruction: Instruction {
    let snapshotIntervals: Int
    public init(snapshotIntervals: Int) { self.snapshotIntervals = snapshotIntervals }
    public func run(in context: ExecutionContext) throws {
        context.advanceClock(bySnapshotIntervals: snapshotIntervals)
    }
}

public struct MoveTabInstruction: Instruction {
    let fromIndex: Int
    let toIndex: Int
    public init(fromIndex: Int, toIndex: Int) {
        self.fromIndex = fromIndex
        self.toIndex = toIndex
    }
    public func run(in context: ExecutionContext) throws {
        context.moveTab(fromIndex: fromIndex, toIndex: toIndex)
    }
}

public struct ExpectSidebarTitlesInstruction: Instruction {
    let titles: [String]
    public init(titles: [String]) { self.titles = titles }
    public func run(in context: ExecutionContext) throws {
        try context.assertSidebarTitles(titles)
    }
}

public struct ExpectSidebarSelectionInstruction: Instruction {
    let selection: [Bool]
    public init(selection: [Bool]) { self.selection = selection }
    public func run(in context: ExecutionContext) throws {
        try context.assertSidebarSelection(selection)
    }
}

public struct ExpectWindowTitleInstruction: Instruction {
    let title: String
    public init(title: String) { self.title = title }
    public func run(in context: ExecutionContext) throws {
        try context.assertWindowTitle(title)
    }
}

public struct ExpectTabCountInstruction: Instruction {
    let count: Int
    public init(count: Int) { self.count = count }
    public func run(in context: ExecutionContext) throws {
        try context.assertTabCount(count)
    }
}

public struct ExpectStartedDirectoriesInstruction: Instruction {
    let index: Int
    let directories: [String]
    public init(index: Int, directories: [String]) {
        self.index = index
        self.directories = directories
    }
    public func run(in context: ExecutionContext) throws {
        try context.assertStartedDirectories(ofTabAt: index, equal: directories)
    }
}

public struct ExpectNoWindowSnapshotsExistInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertNoWindowSnapshotsExist()
    }
}

public struct ExpectLegacyScrollbackDirectoryWasDeletedInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertLegacyScrollbackDirectoryWasDeleted()
    }
}

public struct ExpectMatchesFixtureInstruction: Instruction {
    let scenario: String
    public init(scenario: String) { self.scenario = scenario }
    public func run(in context: ExecutionContext) throws {
        try context.assertMatchesFixture(scenario: scenario)
    }
}

public struct ExpectNoTabSnapshotsExistInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertNoTabSnapshotsExist()
    }
}

public struct ExpectQuitDecisionInstruction: Instruction {
    let decision: Bool
    public init(decision: Bool) { self.decision = decision }
    public func run(in context: ExecutionContext) throws {
        try context.assertQuitDecision(decision)
    }
}

public struct ExpectConfirmationPromptsInstruction: Instruction {
    let prompts: [ConfirmationPromptExpectation]
    public init(prompts: [ConfirmationPromptExpectation]) { self.prompts = prompts }
    public func run(in context: ExecutionContext) throws {
        try context.assertConfirmationPrompts(prompts)
    }
}

public struct ExpectSessionTerminatedInstruction: Instruction {
    let name: String
    let isTerminated: Bool
    public init(name: String, isTerminated: Bool) {
        self.name = name
        self.isTerminated = isTerminated
    }
    public func run(in context: ExecutionContext) throws {
        try context.assertSessionNamed(name, isTerminated: isTerminated)
    }
}

public struct SetTabForegroundCommandRunningInstruction: Instruction {
    let index: Int
    let value: Bool
    public init(index: Int, value: Bool) {
        self.index = index
        self.value = value
    }
    public func run(in context: ExecutionContext) throws {
        try context.setTabForegroundCommandRunning(atIndex: index, to: value)
    }
}

public struct SetTabLastOutputTimeInstruction: Instruction {
    let index: Int
    let date: Date
    public init(index: Int, date: Date) {
        self.index = index
        self.date = date
    }
    public func run(in context: ExecutionContext) throws {
        try context.setTabLastOutputTime(atIndex: index, to: date)
    }
}

public struct SetTabLastOutputTimeRelativeToStartInstruction: Instruction {
    let index: Int
    let offset: TimeInterval
    public init(index: Int, offset: TimeInterval) {
        self.index = index
        self.offset = offset
    }
    public func run(in context: ExecutionContext) throws {
        try context.setTabLastOutputTimeRelativeToStart(atIndex: index, offset: offset)
    }
}

public struct SetTabLastOutputTimeToNowInstruction: Instruction {
    let index: Int
    public init(index: Int) { self.index = index }
    public func run(in context: ExecutionContext) throws {
        try context.setTabLastOutputTimeToNow(atIndex: index)
    }
}

public struct SetTabLastOutputTimeOffsetFromNowInstruction: Instruction {
    let index: Int
    let offset: TimeInterval
    public init(index: Int, offset: TimeInterval) {
        self.index = index
        self.offset = offset
    }
    public func run(in context: ExecutionContext) throws {
        try context.setTabLastOutputTimeOffsetFromNow(atIndex: index, offset: offset)
    }
}

public struct SetTabShellProcessIdentifierInstruction: Instruction {
    let index: Int
    let identifier: Int32
    public init(index: Int, identifier: Int32) {
        self.index = index
        self.identifier = identifier
    }
    public func run(in context: ExecutionContext) throws {
        try context.setTabShellProcessIdentifier(atIndex: index, to: identifier)
    }
}

public struct TriggerTabBellInstruction: Instruction {
    let index: Int
    public init(index: Int) { self.index = index }
    public func run(in context: ExecutionContext) throws {
        try context.triggerTabBell(atIndex: index)
    }
}

public struct TriggerTabNotifyInstruction: Instruction {
    let index: Int
    let message: String
    public init(index: Int, message: String) {
        self.index = index
        self.message = message
    }
    public func run(in context: ExecutionContext) throws {
        try context.triggerTabNotify(atIndex: index, message: message)
    }
}

public struct SetApplicationFocusedInstruction: Instruction {
    let focused: Bool
    public init(focused: Bool) { self.focused = focused }
    public func run(in context: ExecutionContext) throws {
        context.setApplicationFocused(focused)
    }
}

public struct InjectClaudeSessionForTabInstruction: Instruction {
    let index: Int
    let sessionId: String
    let workingDirectory: String
    let hasTranscript: Bool
    public init(index: Int, sessionId: String, workingDirectory: String, hasTranscript: Bool) {
        self.index = index
        self.sessionId = sessionId
        self.workingDirectory = workingDirectory
        self.hasTranscript = hasTranscript
    }
    public func run(in context: ExecutionContext) throws {
        try context.injectClaudeSessionForTab(atIndex: index, sessionId: sessionId, workingDirectory: workingDirectory, hasTranscript: hasTranscript)
    }
}

public struct AdvanceClockByCommandPollIntervalsInstruction: Instruction {
    let count: Int
    public init(count: Int) { self.count = count }
    public func run(in context: ExecutionContext) throws {
        context.advanceClock(byCommandPollIntervals: count)
    }
}

public struct AdvanceClockByAttentionDebouncesInstruction: Instruction {
    let count: Int
    public init(count: Int) { self.count = count }
    public func run(in context: ExecutionContext) throws {
        context.advanceClock(byAttentionDebounces: count)
    }
}

public struct AdvanceClockByCommandNotifyThresholdsInstruction: Instruction {
    let count: Int
    public init(count: Int) { self.count = count }
    public func run(in context: ExecutionContext) throws {
        context.advanceClock(byCommandNotifyThresholds: count)
    }
}

public struct AdvanceClockByTimeIntervalInstruction: Instruction {
    let interval: TimeInterval
    public init(interval: TimeInterval) { self.interval = interval }
    public func run(in context: ExecutionContext) throws {
        context.advanceClock(byTimeInterval: interval)
    }
}

public struct ExpectPostedNotificationsInstruction: Instruction {
    let notifications: [PostedNotification]
    public init(notifications: [PostedNotification]) {
        self.notifications = notifications
    }
    public func run(in context: ExecutionContext) throws {
        try context.assertPostedNotifications(notifications)
    }
}

public struct ExpectTabsAttentionInstruction: Instruction {
    let attention: [Bool]
    public init(attention: [Bool]) { self.attention = attention }
    public func run(in context: ExecutionContext) throws {
        try context.assertTabsAttention(attention)
    }
}

public struct SaveAndRestoreTabWithClaudeSessionInstruction: Instruction {
    let index: Int
    let sessionId: String
    let workingDirectory: String
    let hasTranscript: Bool
    public init(index: Int, sessionId: String, workingDirectory: String, hasTranscript: Bool) {
        self.index = index
        self.sessionId = sessionId
        self.workingDirectory = workingDirectory
        self.hasTranscript = hasTranscript
    }
    public func run(in context: ExecutionContext) throws {
        try context.saveAndRestoreTabWithClaudeSession(atIndex: index, sessionId: sessionId, workingDirectory: workingDirectory, hasTranscript: hasTranscript)
    }
}

public struct InjectCodexSessionForTabInstruction: Instruction {
    let index: Int
    let sessionId: String
    let workingDirectory: String
    let transcriptPath: String?
    let hasTranscript: Bool
    public init(index: Int, sessionId: String, workingDirectory: String, transcriptPath: String? = nil, hasTranscript: Bool) {
        self.index = index
        self.sessionId = sessionId
        self.workingDirectory = workingDirectory
        self.transcriptPath = transcriptPath
        self.hasTranscript = hasTranscript
    }
    public func run(in context: ExecutionContext) throws {
        try context.injectCodexSessionForTab(atIndex: index, sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: transcriptPath, hasTranscript: hasTranscript)
    }
}

public struct RecordWindowSnapshotInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.recordWindowSnapshot()
    }
}

public struct ClearCodexTranscriptPathsInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.clearCodexTranscriptPaths()
    }
}

public struct RestoreTabFromSnapshotInstruction: Instruction {
    let snapshotId: UUID
    public init(snapshotId: UUID) { self.snapshotId = snapshotId }
    public func run(in context: ExecutionContext) throws {
        try context.restoreTab(fromSnapshotId: snapshotId)
    }
}

public struct RestoreTabFromLastSnapshotInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.restoreTabFromLastSnapshot()
    }
}

public struct RestoreWindowFromSnapshotInstruction: Instruction {
    let snapshotId: UUID
    public init(snapshotId: UUID) { self.snapshotId = snapshotId }
    public func run(in context: ExecutionContext) throws {
        try context.restoreWindow(fromSnapshotId: snapshotId)
    }
}

public struct RestoreWindowFromLastSnapshotInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.restoreWindowFromLastSnapshot()
    }
}

public struct ExpectTabSentLinesInstruction: Instruction {
    let index: Int
    let lines: [String]
    public init(index: Int, lines: [String]) {
        self.index = index
        self.lines = lines
    }
    public func run(in context: ExecutionContext) throws {
        try context.assertTabSentLinesAtIndex(index, equal: lines)
    }
}

public struct ExpectLastTabSnapshotHasCodexSessionInstruction: Instruction {
    let sessionId: String?
    let workingDirectory: String?
    let transcriptPath: String?
    public init(sessionId: String?, workingDirectory: String?, transcriptPath: String?) {
        self.sessionId = sessionId
        self.workingDirectory = workingDirectory
        self.transcriptPath = transcriptPath
    }
    public func run(in context: ExecutionContext) throws {
        try context.assertLastTabSnapshotHasCodexSession(sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: transcriptPath)
    }
}

public struct ExpectLastTabSnapshotClaudeSessionIsNilInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertLastTabSnapshotClaudeSessionIsNil()
    }
}

public struct ExpectTabSnapshotsCodexSessionsInstruction: Instruction {
    let sessions: [CodexSessionExpectation?]
    public init(sessions: [CodexSessionExpectation?]) { self.sessions = sessions }
    public func run(in context: ExecutionContext) throws {
        try context.assertTabSnapshotsCodexSessions(sessions)
    }
}

public struct ExpectTabAtIndexHasResumeCommandInstruction: Instruction {
    let index: Int
    let command: String
    public init(index: Int, command: String) {
        self.index = index
        self.command = command
    }
    public func run(in context: ExecutionContext) throws {
        try context.assertTabAtIndexHasResumeCommandEqual(atIndex: index, to: command)
    }
}

public struct ExpectTabAtIndexIsAwaitingFirstVisitInstruction: Instruction {
    let index: Int
    public init(index: Int) { self.index = index }
    public func run(in context: ExecutionContext) throws {
        try context.assertTabAtIndexIsAwaitingFirstVisit(atIndex: index)
    }
}

public struct ExpectLastWindowSnapshotTabCountInstruction: Instruction {
    let count: Int
    public init(count: Int) { self.count = count }
    public func run(in context: ExecutionContext) throws {
        try context.assertLastWindowSnapshotTabCountEqual(count)
    }
}

public struct ExpectLastTabSnapshotDecodedWithoutCodexFieldInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertLastTabSnapshotDecodedWithoutCodexFieldHasCodexSessionNil()
    }
}

public struct AssertAgentSessionCodexResumeCommandInstruction: Instruction {
    let sessionId: String
    let workingDirectory: String
    let transcriptPath: String
    let expectedCommand: String
    public init(sessionId: String, workingDirectory: String, transcriptPath: String, expectedCommand: String) {
        self.sessionId = sessionId
        self.workingDirectory = workingDirectory
        self.transcriptPath = transcriptPath
        self.expectedCommand = expectedCommand
    }
    public func run(in context: ExecutionContext) throws {
        let session = CodexSession(sessionId: UUID(uuidString: sessionId)!, workingDirectory: workingDirectory, transcriptPath: transcriptPath)
        let actualCommand = AgentSession.codex(session).resumeCommand
        guard actualCommand == expectedCommand else {
            throw ExecutionError("expected resumeCommand \"\(expectedCommand)\" but got \"\(actualCommand)\"")
        }
    }
}

public struct AssertAgentSessionClaudeResumeCommandInstruction: Instruction {
    let sessionId: String
    let workingDirectory: String
    let transcriptPath: String
    let expectedCommand: String
    public init(sessionId: String, workingDirectory: String, transcriptPath: String, expectedCommand: String) {
        self.sessionId = sessionId
        self.workingDirectory = workingDirectory
        self.transcriptPath = transcriptPath
        self.expectedCommand = expectedCommand
    }
    public func run(in context: ExecutionContext) throws {
        let session = ClaudeSession(sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: transcriptPath)
        let actualCommand = AgentSession.claude(session).resumeCommand
        guard actualCommand == expectedCommand else {
            throw ExecutionError("expected resumeCommand \"\(expectedCommand)\" but got \"\(actualCommand)\"")
        }
    }
}

public struct ExpectLastWindowSnapshotFirstTabHasCodexSessionInstruction: Instruction {
    let sessionId: String?
    let workingDirectory: String?
    let transcriptPath: String?
    public init(sessionId: String?, workingDirectory: String?, transcriptPath: String?) {
        self.sessionId = sessionId
        self.workingDirectory = workingDirectory
        self.transcriptPath = transcriptPath
    }
    public func run(in context: ExecutionContext) throws {
        try context.assertLastWindowSnapshotFirstTabHasCodexSession(sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: transcriptPath)
    }
}

public struct RequestWindowSnapshotInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.requestWindowSnapshot()
    }
}

public struct SetStoreRefusesWritesInstruction: Instruction {
    let refusesWrites: Bool
    public init(refusesWrites: Bool) { self.refusesWrites = refusesWrites }
    public func run(in context: ExecutionContext) throws {
        context.setStoreRefusesWrites(refusesWrites)
    }
}

public struct ExpectFailureMessagesInstruction: Instruction {
    let messages: [String]
    public init(messages: [String]) { self.messages = messages }
    public func run(in context: ExecutionContext) throws {
        try context.expectFailureMessages(messages)
    }
}

public struct StopWorkspaceInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.stopWorkspace()
    }
}

public struct CollectExpiredSnapshotsInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.collectExpiredSnapshots()
    }
}

public struct ExpectWindowSnapshotCountInstruction: Instruction {
    let count: Int
    public init(count: Int) { self.count = count }
    public func run(in context: ExecutionContext) throws {
        try context.expectWindowSnapshotCount(count)
    }
}

public struct ExpectTabSnapshotCountInstruction: Instruction {
    let count: Int
    public init(count: Int) { self.count = count }
    public func run(in context: ExecutionContext) throws {
        try context.expectTabSnapshotCount(count)
    }
}

public struct ExpectLastWindowSnapshotTabNamesInstruction: Instruction {
    let names: [String]
    public init(names: [String]) { self.names = names }
    public func run(in context: ExecutionContext) throws {
        try context.expectLastWindowSnapshotTabNames(names)
    }
}

public struct ExpectAllWindowSnapshotTabNamesInstruction: Instruction {
    let names: [String]
    public init(names: [String]) { self.names = names }
    public func run(in context: ExecutionContext) throws {
        try context.expectAllWindowSnapshotTabNames(names)
    }
}

public struct ExpectTabSnapshotsLastActiveAtOffsetsFromStartInstruction: Instruction {
    let offsets: [TimeInterval?]
    public init(offsets: [TimeInterval?]) { self.offsets = offsets }
    public func run(in context: ExecutionContext) throws {
        try context.expectTabSnapshotsLastActiveAtOffsetsFromStart(offsets)
    }
}

public struct ExpectTabSnapshotsClaudeSessionIdsInstruction: Instruction {
    let sessionIds: [String?]
    public init(sessionIds: [String?]) { self.sessionIds = sessionIds }
    public func run(in context: ExecutionContext) throws {
        try context.expectTabSnapshotsClaudeSessionIds(sessionIds)
    }
}

public struct ExpectLastTabSnapshotHasClaudeSessionWithIdInstruction: Instruction {
    let sessionId: String
    public init(sessionId: String) { self.sessionId = sessionId }
    public func run(in context: ExecutionContext) throws {
        try context.expectLastTabSnapshotHasClaudeSessionWithId(sessionId)
    }
}

public struct ExpectDistinctTabSnapshotIdentityCountInstruction: Instruction {
    let count: Int
    public init(count: Int) { self.count = count }
    public func run(in context: ExecutionContext) throws {
        try context.expectDistinctTabSnapshotIdentityCount(count)
    }
}

public struct ExpectTabAtIndexHasIdentitySameAsTabNamedInstruction: Instruction {
    let index: Int
    let name: String
    public init(index: Int, name: String) {
        self.index = index
        self.name = name
    }
    public func run(in context: ExecutionContext) throws {
        try context.expectTabAtIndexHasIdentitySameAsTabNamed(index, name)
    }
}

public struct ExpectTabAtIndexHasIdentityDifferentFromTabNamedInstruction: Instruction {
    let index: Int
    let name: String
    public init(index: Int, name: String) {
        self.index = index
        self.name = name
    }
    public func run(in context: ExecutionContext) throws {
        try context.expectTabAtIndexHasIdentityDifferentFromTabNamed(index, name)
    }
}

public struct RestoreTabFromSnapshotAtIndexInstruction: Instruction {
    let index: Int
    public init(index: Int) { self.index = index }
    public func run(in context: ExecutionContext) throws {
        try context.restoreTabFromSnapshotAtIndex(index)
    }
}

public struct RestoreWindowFromSnapshotAtIndexInstruction: Instruction {
    let index: Int
    public init(index: Int) { self.index = index }
    public func run(in context: ExecutionContext) throws {
        try context.restoreWindowFromSnapshotAtIndex(index)
    }
}

public struct CreateClaudeRootDirectoryInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.createClaudeRootDirectory()
    }
}

public struct CreateRegistryEntryInClaudeRootInstruction: Instruction {
    let processIdentifier: Int32
    let sessionId: String
    let workingDirectory: String
    let processStartDate: String
    public init(processIdentifier: Int32, sessionId: String, workingDirectory: String, processStartDate: String) {
        self.processIdentifier = processIdentifier
        self.sessionId = sessionId
        self.workingDirectory = workingDirectory
        self.processStartDate = processStartDate
    }
    public func run(in context: ExecutionContext) throws {
        try context.createRegistryEntryInClaudeRoot(
            for: processIdentifier,
            sessionId: sessionId,
            workingDirectory: workingDirectory,
            processStartDate: processStartDate
        )
    }
}

public struct CreateSessionEnvironmentDirectoryInClaudeRootInstruction: Instruction {
    let sessionId: String
    public init(sessionId: String) { self.sessionId = sessionId }
    public func run(in context: ExecutionContext) throws {
        try context.createSessionEnvironmentDirectoryInClaudeRoot(for: sessionId)
    }
}

public struct CreateTranscriptInClaudeRootInstruction: Instruction {
    let sessionId: String
    let workingDirectory: String
    public init(sessionId: String, workingDirectory: String) {
        self.sessionId = sessionId
        self.workingDirectory = workingDirectory
    }
    public func run(in context: ExecutionContext) throws {
        try context.createTranscriptInClaudeRoot(for: sessionId, inWorkingDirectory: workingDirectory)
    }
}

public struct ConfigureProcessTreeDescendantsInstruction: Instruction {
    let shellProcessId: Int32
    let descendantProcessIds: [Int32]
    public init(shellProcessId: Int32, descendantProcessIds: [Int32]) {
        self.shellProcessId = shellProcessId
        self.descendantProcessIds = descendantProcessIds
    }
    public func run(in context: ExecutionContext) throws {
        try context.configureProcessTreeDescendants(of: shellProcessId, to: descendantProcessIds)
    }
}

public struct ConfigureProcessStartDateInstruction: Instruction {
    let processId: Int32
    let date: Date
    public init(processId: Int32, date: Date) {
        self.processId = processId
        self.date = date
    }
    public func run(in context: ExecutionContext) throws {
        try context.configureProcessStartDate(for: processId, to: date)
    }
}

public struct ReadClaudeSessionBelowShellProcessIdInstruction: Instruction {
    let shellProcessId: Int32
    let workingDirectory: String
    public init(shellProcessId: Int32, workingDirectory: String) {
        self.shellProcessId = shellProcessId
        self.workingDirectory = workingDirectory
    }
    public func run(in context: ExecutionContext) throws {
        try context.readClaudeSessionBelowShellProcessId(shellProcessId, workingDirectory: workingDirectory)
    }
}

public struct AssertLastClaudeSessionIdInstruction: Instruction {
    let sessionId: String
    public init(sessionId: String) { self.sessionId = sessionId }
    public func run(in context: ExecutionContext) throws {
        try context.assertLastClaudeSessionIdEqual(sessionId)
    }
}

public struct AssertLastClaudeSessionWorkingDirectoryInstruction: Instruction {
    let workingDirectory: String
    public init(workingDirectory: String) { self.workingDirectory = workingDirectory }
    public func run(in context: ExecutionContext) throws {
        try context.assertLastClaudeSessionWorkingDirectoryEqual(workingDirectory)
    }
}

public struct AssertLastClaudeSessionIsNilInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertLastClaudeSessionIsNil()
    }
}

public struct AssertLastClaudeSessionHasTranscriptInstruction: Instruction {
    let expected: Bool
    public init(expected: Bool) { self.expected = expected }
    public func run(in context: ExecutionContext) throws {
        try context.assertLastClaudeSessionHasTranscript(expected)
    }
}

// MARK: - Codex Session Reader

public struct CreateCodexRootDirectoryInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.createCodexRootDirectory()
    }
}

public struct CreateCodexTranscriptInstruction: Instruction {
    let sessionId: UUID
    let workingDirectory: String
    let startDate: Date
    let source: String
    let originator: String?
    let fileIndex: Int?

    public init(
        sessionId: UUID,
        workingDirectory: String,
        startDate: Date,
        source: String,
        originator: String?,
        fileIndex: Int? = nil
    ) {
        self.sessionId = sessionId
        self.workingDirectory = workingDirectory
        self.startDate = startDate
        self.source = source
        self.originator = originator
        self.fileIndex = fileIndex
    }

    public func run(in context: ExecutionContext) throws {
        try context.createCodexTranscriptWithSessionId(
            sessionId,
            workingDirectory: workingDirectory,
            startDate: startDate,
            source: source,
            originator: originator,
            atFileIndex: fileIndex
        )
    }
}

public struct ConfigureCodexProcessTreeDescendantsInstruction: Instruction {
    let shellProcessId: Int32
    let descendantProcessIds: [Int32]

    public init(shellProcessId: Int32, descendantProcessIds: [Int32]) {
        self.shellProcessId = shellProcessId
        self.descendantProcessIds = descendantProcessIds
    }

    public func run(in context: ExecutionContext) throws {
        try context.configureCodexProcessTreeDescendants(of: shellProcessId, to: descendantProcessIds)
    }
}

public struct ConfigureCodexProcessArgumentsInstruction: Instruction {
    let processId: Int32
    let arguments: [String]

    public init(processId: Int32, arguments: [String]) {
        self.processId = processId
        self.arguments = arguments
    }

    public func run(in context: ExecutionContext) throws {
        try context.configureCodexProcessArguments(for: processId, to: arguments)
    }
}

public struct ConfigureCodexProcessOpenFilePathsInstruction: Instruction {
    let processId: Int32
    let paths: [String]

    public init(processId: Int32, paths: [String]) {
        self.processId = processId
        self.paths = paths
    }

    public func run(in context: ExecutionContext) throws {
        try context.configureCodexProcessOpenFilePaths(for: processId, to: paths)
    }
}

public struct ConfigureCodexProcessOpenFilePathsByTranscriptIndexInstruction: Instruction {
    let processId: Int32
    let indices: [Int]

    public init(processId: Int32, indices: [Int]) {
        self.processId = processId
        self.indices = indices
    }

    public func run(in context: ExecutionContext) throws {
        try context.configureCodexProcessOpenFilePathsByTranscriptIndex(for: processId, indices: indices)
    }
}

public struct ConfigureCodexProcessStartDateInstruction: Instruction {
    let processId: Int32
    let date: Date

    public init(processId: Int32, date: Date) {
        self.processId = processId
        self.date = date
    }

    public func run(in context: ExecutionContext) throws {
        try context.configureCodexProcessStartDate(for: processId, to: date)
    }
}

public struct ReadCodexSessionBelowShellProcessIdInstruction: Instruction {
    let shellProcessId: Int32
    let workingDirectory: String

    public init(shellProcessId: Int32, workingDirectory: String) {
        self.shellProcessId = shellProcessId
        self.workingDirectory = workingDirectory
    }

    public func run(in context: ExecutionContext) throws {
        try context.readCodexSessionBelowShellProcessId(shellProcessId, workingDirectory: workingDirectory)
    }
}

public struct AssertReadingCodexSessionIsNilInstruction: Instruction {
    let shellProcessId: Int32
    let workingDirectory: String

    public init(shellProcessId: Int32, workingDirectory: String) {
        self.shellProcessId = shellProcessId
        self.workingDirectory = workingDirectory
    }

    public func run(in context: ExecutionContext) throws {
        try context.assertReadingCodexSessionIsNil(belowShellProcessId: shellProcessId, workingDirectory: workingDirectory)
    }
}

public struct ReadCodexSessionWithLiveProcessTreeInstruction: Instruction {
    let workingDirectory: String

    public init(workingDirectory: String) {
        self.workingDirectory = workingDirectory
    }

    public func run(in context: ExecutionContext) throws {
        try context.readCodexSessionWithLiveProcessTreeBelowOwnProcessId(workingDirectory: workingDirectory)
    }
}

public struct AssertLastCodexSessionIsNilInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertLastCodexSessionIsNil()
    }
}

public struct AssertLastCodexSessionIdInstruction: Instruction {
    let sessionId: UUID
    public init(sessionId: UUID) { self.sessionId = sessionId }
    public func run(in context: ExecutionContext) throws {
        try context.assertLastCodexSessionIdEqual(sessionId)
    }
}

public struct AssertLastCodexSessionWorkingDirectoryInstruction: Instruction {
    let workingDirectory: String
    public init(workingDirectory: String) { self.workingDirectory = workingDirectory }
    public func run(in context: ExecutionContext) throws {
        try context.assertLastCodexSessionWorkingDirectoryEqual(workingDirectory)
    }
}

public struct AssertLastCodexSessionTranscriptPathInstruction: Instruction {
    let transcriptPath: String
    public init(transcriptPath: String) { self.transcriptPath = transcriptPath }
    public func run(in context: ExecutionContext) throws {
        try context.assertLastCodexSessionTranscriptPathEqual(transcriptPath)
    }
}

public struct AssertLastCodexSessionTranscriptPathEqualTranscriptAtIndexInstruction: Instruction {
    let index: Int
    public init(index: Int) { self.index = index }
    public func run(in context: ExecutionContext) throws {
        let transcriptPath = try context.getCodexTranscriptPathAtIndex(index)
        try context.assertLastCodexSessionTranscriptPathEqual(transcriptPath)
    }
}

public struct AssertCodexSessionHasTranscriptInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertCodexSessionHasTranscript()
    }
}

public struct AssertCodexReaderHasTranscriptInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertCodexReaderHasTranscriptForLastSession()
    }
}

public struct AssertCodexReaderDoesNotHaveTranscriptInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertCodexReaderDoesNotHaveTranscriptForLastSession()
    }
}

public struct MutateLastCodexTranscriptAsSubagentInstruction: Instruction {
    let parentSessionIndex: Int
    public init(parentSessionIndex: Int) { self.parentSessionIndex = parentSessionIndex }
    public func run(in context: ExecutionContext) throws {
        try context.mutateLastCodexTranscriptFileToBeSubagentForkedFromSessionAtIndex(parentSessionIndex)
    }
}

public struct OverwriteCodexTranscriptFileInstruction: Instruction {
    let fileIndex: Int
    public init(fileIndex: Int) { self.fileIndex = fileIndex }
    public func run(in context: ExecutionContext) throws {
        try context.overwriteTranscriptAtFileIndexWithNewFile(fileIndex)
    }
}

public struct AssertLiveProcessTreeReaderArgumentsInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertLiveProcessTreeReaderHasNonEmptyArgumentsForCurrentProcess()
    }
}

public struct AssertLiveProcessTreeReaderOpenFilesInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertLiveProcessTreeReaderHasOpenFileMatchingLastCodexTranscript()
    }
}

public struct OpenLastCodexTranscriptFileInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.openLastCodexTranscriptFileForReading()
    }
}

public struct CloseOpenedCodexTranscriptFileInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.closeOpenedCodexTranscriptFile()
    }
}

public struct LoadSessionsInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.loadSessions()
    }
}

public struct LoadMoreSessionsInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.loadMoreSessions()
    }
}

public struct SelectSessionInstruction: Instruction {
    let index: Int
    public init(index: Int) { self.index = index }
    public func run(in context: ExecutionContext) throws {
        context.selectSession(atIndex: index)
    }
}

public struct RestoreSelectedSessionInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.restoreSelectedSession()
    }
}

public struct LoadWindowSnapshotsInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.loadWindowSnapshots()
    }
}

public struct SelectWindowSnapshotInstruction: Instruction {
    let index: Int
    public init(index: Int) { self.index = index }
    public func run(in context: ExecutionContext) throws {
        context.selectWindowSnapshot(atIndex: index)
    }
}

public struct RestoreSelectedWindowSnapshotInstruction: Instruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.restoreSelectedWindowSnapshot()
    }
}

public struct AssertSessionBrowserRowCountInstruction: Instruction {
    let expected: Int
    public init(expected: Int) { self.expected = expected }
    public func run(in context: ExecutionContext) throws {
        try context.assertSessionBrowserRowCount(expected)
    }
}

public struct AssertSessionBrowserRowNamesInstruction: Instruction {
    let names: [String]
    public init(names: [String]) { self.names = names }
    public func run(in context: ExecutionContext) throws {
        try context.assertSessionBrowserRowNames(names)
    }
}

public struct AssertSessionBrowserRowAgentDisplayNamesInstruction: Instruction {
    let names: [String]
    public init(names: [String]) { self.names = names }
    public func run(in context: ExecutionContext) throws {
        try context.assertSessionBrowserRowAgentDisplayNames(names)
    }
}

public struct AssertSessionBrowserCanLoadMoreSessionsInstruction: Instruction {
    let expected: Bool
    public init(expected: Bool) { self.expected = expected }
    public func run(in context: ExecutionContext) throws {
        try context.assertSessionBrowserCanLoadMoreSessions(expected)
    }
}

public struct AssertSessionBrowserRowsDistinctTabSnapshotIdsInstruction: Instruction {
    let expected: Int
    public init(expected: Int) { self.expected = expected }
    public func run(in context: ExecutionContext) throws {
        try context.assertSessionBrowserRowsHaveDistinctTabSnapshotIds(expected)
    }
}

// MARK: - Shortcut Bindings

public struct SetShortcutActionBindingInstruction: Instruction {
    let action: String
    let key: String
    let modifiers: [String]

    public init(action: String, key: String, modifiers: [String]) {
        self.action = action
        self.key = key
        self.modifiers = modifiers
    }

    public func run(in context: ExecutionContext) throws {
        try context.setShortcutActionBinding(action: action, key: key, modifiers: modifiers)
    }
}

public struct ClearShortcutActionBindingInstruction: Instruction {
    let action: String

    public init(action: String) {
        self.action = action
    }

    public func run(in context: ExecutionContext) throws {
        try context.clearShortcutActionBinding(action: action)
    }
}

public struct ResetShortcutActionToDefaultInstruction: Instruction {
    let action: String

    public init(action: String) {
        self.action = action
    }

    public func run(in context: ExecutionContext) throws {
        try context.resetShortcutActionToDefault(action: action)
    }
}

public struct AssertShortcutActionBindingInstruction: Instruction {
    let action: String
    let key: String?
    let modifiers: [String]?
    let expectNil: Bool
    let expectDefault: Bool

    public init(
        action: String,
        key: String? = nil,
        modifiers: [String]? = nil,
        expectNil: Bool = false,
        expectDefault: Bool = false
    ) {
        self.action = action
        self.key = key
        self.modifiers = modifiers
        self.expectNil = expectNil
        self.expectDefault = expectDefault
    }

    public func run(in context: ExecutionContext) throws {
        try context.assertShortcutActionBinding(
            action: action,
            key: key,
            modifiers: modifiers,
            expectNil: expectNil,
            expectDefault: expectDefault
        )
    }
}

public struct AssertActionBoundToKeyInstruction: Instruction {
    let key: String
    let modifiers: [String]
    let expectedAction: String?
    let excludingAction: String

    public init(key: String, modifiers: [String], expectedAction: String?, excludingAction: String) {
        self.key = key
        self.modifiers = modifiers
        self.expectedAction = expectedAction
        self.excludingAction = excludingAction
    }

    public func run(in context: ExecutionContext) throws {
        try context.assertActionBoundToKey(key: key, modifiers: modifiers, expectedAction: expectedAction, excluding: excludingAction)
    }
}

public struct SetUIFontPreferenceOverrideInstruction: Instruction {
    let name: String
    let size: Double

    public init(name: String, size: Double) {
        self.name = name
        self.size = size
    }

    public func run(in context: ExecutionContext) throws {
        context.setUIFontPreferenceOverride(name: name, size: size)
    }
}

public struct ClearUIFontPreferenceOverrideInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        context.clearUIFontPreferenceOverride()
    }
}

public struct AssertUIFontPreferenceOverrideInstruction: Instruction {
    let expectedName: String?
    let expectedSize: Double?
    let expectNil: Bool

    public init(expectedName: String? = nil, expectedSize: Double? = nil, expectNil: Bool = false) {
        self.expectedName = expectedName
        self.expectedSize = expectedSize
        self.expectNil = expectNil
    }

    public func run(in context: ExecutionContext) throws {
        try context.assertUIFontPreferenceOverride(expectedName: expectedName, expectedSize: expectedSize, expectNil: expectNil)
    }
}

// MARK: - Standalone Terminal View

public struct CreateStandaloneTerminalViewInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        context.createStandaloneTerminalView()
    }
}

public struct FeedStandaloneTerminalViewWithBytesInstruction: Instruction {
    let bytes: [UInt8]

    public init(bytes: [UInt8]) {
        self.bytes = bytes
    }

    public func run(in context: ExecutionContext) throws {
        try context.feedStandaloneTerminalViewWithBytes(bytes)
    }
}

public struct SelectAllInStandaloneTerminalViewInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.selectAllInStandaloneTerminalView()
    }
}

public struct AssertStandaloneTerminalViewHasActiveSelectionInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertStandaloneTerminalViewHasActiveSelection()
    }
}

public struct AssertStandaloneTerminalViewHasNoActiveSelectionInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertStandaloneTerminalViewHasNoActiveSelection()
    }
}

public struct CreateTerminalSearchSessionOnStandaloneTerminalViewInstruction: @preconcurrency Instruction {
    public init() {}

    @MainActor
    public func run(in context: ExecutionContext) throws {
        try context.createTerminalSearchSessionOnStandaloneTerminalView()
    }
}

public struct ResumeTerminalSearchSessionWithTermInstruction: @preconcurrency Instruction {
    let term: String

    public init(term: String) {
        self.term = term
    }

    @MainActor
    public func run(in context: ExecutionContext) throws {
        try context.resumeTerminalSearchSessionWithTerm(term)
    }
}

public struct SearchLookForInstruction: @preconcurrency Instruction {
    let term: String

    public init(term: String) {
        self.term = term
    }

    @MainActor
    public func run(in context: ExecutionContext) throws {
        try context.searchLookFor(term)
    }
}

public struct SearchNextInstruction: @preconcurrency Instruction {
    public init() {}

    @MainActor
    public func run(in context: ExecutionContext) throws {
        try context.searchNext()
    }
}

public struct SearchPreviousInstruction: @preconcurrency Instruction {
    public init() {}

    @MainActor
    public func run(in context: ExecutionContext) throws {
        try context.searchPrevious()
    }
}

public struct SearchEndInstruction: @preconcurrency Instruction {
    public init() {}

    @MainActor
    public func run(in context: ExecutionContext) throws {
        try context.searchEnd()
    }
}

public struct AssertSearchSummaryInstruction: @preconcurrency Instruction {
    let expectedIndex: Int
    let expectedTotal: Int

    public init(index: Int, total: Int) {
        self.expectedIndex = index
        self.expectedTotal = total
    }

    @MainActor
    public func run(in context: ExecutionContext) throws {
        try context.assertSearchSummaryIndexIs(expectedIndex, totalIs: expectedTotal)
    }
}

public struct AssertStandaloneTerminalViewSelectionEqualsInstruction: @preconcurrency Instruction {
    let expectedText: String

    public init(text: String) {
        self.expectedText = text
    }

    @MainActor
    public func run(in context: ExecutionContext) throws {
        try context.assertStandaloneTerminalViewSelectionEquals(expectedText)
    }
}

// MARK: - Sidebar Drag-Reorder

public struct CreateSidebarControllerInstruction: Instruction {
    let rowCount: Int

    public init(rowCount: Int) {
        self.rowCount = rowCount
    }

    public func run(in context: ExecutionContext) throws {
        context.createSidebarController(rowCount: rowCount)
    }
}

public struct CreateSidebarDraggingInfoInstruction: Instruction {
    let sourceRowIndex: Int

    public init(sourceRowIndex: Int) {
        self.sourceRowIndex = sourceRowIndex
    }

    public func run(in context: ExecutionContext) throws {
        _ = context.createDraggingInfoForSidebarRow(atIndex: sourceRowIndex)
    }
}

public struct AcceptSidebarDropInstruction: Instruction {
    let targetRowIndex: Int
    let dropAbove: Bool

    public init(targetRowIndex: Int, dropAbove: Bool) {
        self.targetRowIndex = targetRowIndex
        self.dropAbove = dropAbove
    }

    public func run(in context: ExecutionContext) throws {
        _ = context.acceptSidebarDrop(atRow: targetRowIndex, dropOperation: dropAbove ? .above : .on)
    }
}

public struct ValidateSidebarDropInstruction: Instruction {
    let targetRowIndex: Int
    let dropAbove: Bool

    public init(targetRowIndex: Int, dropAbove: Bool) {
        self.targetRowIndex = targetRowIndex
        self.dropAbove = dropAbove
    }

    public func run(in context: ExecutionContext) throws {
        _ = context.validateSidebarDrop(atRow: targetRowIndex, dropOperation: dropAbove ? .above : .on)
    }
}

public struct AssertSidebarRowMovedInstruction: Instruction {
    let fromIndex: Int
    let toIndex: Int

    public init(fromIndex: Int, toIndex: Int) {
        self.fromIndex = fromIndex
        self.toIndex = toIndex
    }

    public func run(in context: ExecutionContext) throws {
        try context.assertSidebarRowMovedFromTo(fromIndex: fromIndex, toIndex: toIndex)
    }
}

public struct AssertSidebarRowMovedCallbackNotCalledInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertSidebarRowMovedCallbackNotCalled()
    }
}

public struct CreateEmptySidebarDraggingInfoInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        _ = context.createEmptySidebarDraggingInfo()
    }
}

public struct AssertSidebarDropValidationReturnsMoveInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertSidebarDropValidationReturnsMove()
    }
}

// MARK: - Settings View Controller

public struct CreateSettingsViewControllerInstruction: Instruction {
    let tabName: String

    public init(tabName: String) {
        self.tabName = tabName
    }

    public func run(in context: ExecutionContext) throws {
        try context.createSettingsViewController(tabName: tabName)
    }
}

public struct AttachSettingsViewControllerToWindowInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.attachSettingsViewControllerToWindow()
    }
}

public struct AssertSettingsViewHeightInstruction: Instruction {
    let minimumHeight: Double

    public init(minimumHeight: Double) {
        self.minimumHeight = minimumHeight
    }

    public func run(in context: ExecutionContext) throws {
        try context.assertSettingsViewHeightGreaterThan(minimumHeight)
    }
}

public struct AssertSettingsResetButtonIsHitTestableInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertSettingsResetButtonIsHitTestable()
    }
}

// MARK: - Shift Return Tests

public struct CreateProcessTerminalViewInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        context.createProcessTerminalView()
    }
}

public struct StartProcessInTerminalViewInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.startProcessInTerminalView()
    }
}

public struct WaitForProcessReadinessInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.waitForProcessReadiness()
    }
}

public struct SendShiftReturnToProcessInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.sendShiftReturnToProcess()
    }
}

public struct AssertProcessReceivedBytesInstruction: Instruction {
    let expectedBytes: [UInt8]

    public init(expectedBytes: [UInt8]) {
        self.expectedBytes = expectedBytes
    }

    public func run(in context: ExecutionContext) throws {
        try context.assertProcessReceivedBytes(expectedBytes)
    }
}

public struct AssertTerminalEnvironmentVariablesInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertTerminalEnvironmentVariables()
    }
}

public struct FeedTerminalWithKittyEnableSequenceInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.feedTerminalWithKittyEnableSequence()
    }
}

public struct SendShiftReturnToTerminalAndStoreResultInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.sendShiftReturnToTerminalAndStoreResult()
    }
}

public struct AssertLastShiftReturnWasNotHandledInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertLastShiftReturnWasNotHandled()
    }
}

public struct AssertShiftReturnNotPressedWithReturnAloneInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertShiftReturnNotPressedWithReturnAlone()
    }
}

public struct AssertShiftReturnPressedWithReturnShiftAndCapsLockInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertShiftReturnPressedWithReturnShiftAndCapsLock()
    }
}

public struct AssertShiftReturnNotPressedWithReturnShiftAndCommandInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertShiftReturnNotPressedWithReturnShiftAndCommand()
    }
}

public struct AssertShiftReturnNotPressedWithReturnShiftAndOptionInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertShiftReturnNotPressedWithReturnShiftAndOption()
    }
}

public struct AssertShiftReturnNotPressedWithReturnShiftAndControlInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertShiftReturnNotPressedWithReturnShiftAndControl()
    }
}

public struct AssertActionMatchingEventInstruction: Instruction {
    let characters: String
    let modifiers: [String]
    let expectedAction: String?

    public init(characters: String, modifiers: [String], expectedAction: String?) {
        self.characters = characters
        self.modifiers = modifiers
        self.expectedAction = expectedAction
    }

    public func run(in context: ExecutionContext) throws {
        try context.assertActionMatchingEvent(characters: characters, modifiers: modifiers, expectedAction: expectedAction)
    }
}

public struct AssertShiftOnAKeyNotPressedInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertShiftOnAKeyNotPressed()
    }
}

public struct CreateWindowWithTerminalViewInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        context.createWindowWithTerminalView()
    }
}

public struct AddTextFieldToWindowAndMakeFirstResponderInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.addTextFieldToWindowAndMakeFirstResponder()
    }
}

public struct AssertFocusedTerminalViewFoundInWindowInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertFocusedTerminalViewFoundInWindow()
    }
}

public struct AssertFocusedTerminalViewNotFoundInWindowInstruction: Instruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertFocusedTerminalViewNotFoundInWindow()
    }
}
