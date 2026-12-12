import Foundation
import AppKit
import Execution
import InstructionInput
@testable import AgentModel
@testable import AgentSessions

public struct StartApplicationInstruction: ActionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.startApplication()
    }
}

public struct SetTimeZoneOffsetSecondsInstruction: ActionInstruction {
    let seconds: Int
    public init(seconds: Int) { self.seconds = seconds }
    public func run(in context: ExecutionContext) throws {
        context.setTimeZoneOffsetSeconds(seconds)
    }
}

public struct OpenTabInstruction: ActionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.openTab()
    }
}

public struct SetWorkingDirectoryInstruction: ActionInstruction {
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

public struct ActivateTabInstruction: ActionInstruction {
    let index: Int
    public init(index: Int) { self.index = index }
    public func run(in context: ExecutionContext) throws {
        try context.activateTab(atIndex: index)
    }
}

public struct RenameTabInstruction: ActionInstruction {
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

public struct AnswerOpenConfirmationInstruction: ActionInstruction {
    let accept: Bool
    public init(accept: Bool) { self.accept = accept }
    public func run(in context: ExecutionContext) throws {
        try context.answerOpenConfirmation(accept: accept)
    }
}

public struct CloseTabInstruction: ActionInstruction {
    let index: Int
    public init(index: Int) { self.index = index }
    public func run(in context: ExecutionContext) throws {
        try context.closeTab(atIndex: index)
    }
}

public struct RequestQuitInstruction: ActionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.requestQuit()
    }
}

public struct TerminateAllTabsImmediatelyInstruction: ActionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.terminateAllTabsImmediately()
    }
}

public struct StartRealProcessTreeInstruction: ActionInstruction {
    public init() {}
    @MainActor
    public func run(in context: ExecutionContext) throws {
        try context.startRealProcessTree()
    }
}

public struct AssertRealProcessTreeIsRunningInstruction: AssertionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertRealProcessTreeIsRunning()
    }
}

public struct TerminateRealProcessTreeInstruction: ActionInstruction {
    public init() {}
    @MainActor
    public func run(in context: ExecutionContext) throws {
        try context.terminateRealProcessTree()
    }
}

public struct AssertRealProcessTreeWasTerminatedInstruction: AssertionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertRealProcessTreeWasTerminated()
    }
}

public struct MoveTabInstruction: ActionInstruction {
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

public struct AssertSidebarTitlesInstruction: AssertionInstruction {
    let titles: [String]
    public init(titles: [String]) { self.titles = titles }
    public func run(in context: ExecutionContext) throws {
        try context.assertSidebarTitles(titles)
    }
}

public struct AssertSidebarSelectionInstruction: AssertionInstruction {
    let selection: [Bool]
    public init(selection: [Bool]) { self.selection = selection }
    public func run(in context: ExecutionContext) throws {
        try context.assertSidebarSelection(selection)
    }
}

public struct AssertWindowTitleInstruction: AssertionInstruction {
    let title: String
    public init(title: String) { self.title = title }
    public func run(in context: ExecutionContext) throws {
        try context.assertWindowTitle(title)
    }
}

public struct AssertTabCountInstruction: AssertionInstruction {
    let count: Int
    public init(count: Int) { self.count = count }
    public func run(in context: ExecutionContext) throws {
        try context.assertTabCount(count)
    }
}

public struct AssertStartedDirectoriesInstruction: AssertionInstruction {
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

public struct AssertNoWindowSnapshotsExistInstruction: AssertionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertNoWindowSnapshotsExist()
    }
}

public struct AssertMatchesFixtureInstruction: AssertionInstruction {
    let scenario: String
    public init(scenario: String) { self.scenario = scenario }
    public func run(in context: ExecutionContext) throws {
        try context.assertMatchesFixture(scenario: scenario)
    }
}

public struct AssertNoTabSnapshotsExistInstruction: AssertionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertNoTabSnapshotsExist()
    }
}

public struct AssertQuitDecisionInstruction: AssertionInstruction {
    let decision: Bool
    public init(decision: Bool) { self.decision = decision }
    public func run(in context: ExecutionContext) throws {
        try context.assertQuitDecision(decision)
    }
}

public struct AssertConfirmationPromptsInstruction: AssertionInstruction {
    let prompts: [ConfirmationPromptExpectation]
    public init(prompts: [ConfirmationPromptExpectation]) { self.prompts = prompts }
    public func run(in context: ExecutionContext) throws {
        try context.assertConfirmationPrompts(prompts)
    }
}

public struct AssertSessionTerminatedInstruction: AssertionInstruction {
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

public struct SetTabForegroundCommandRunningInstruction: ActionInstruction {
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

public struct SetTabLastOutputTimeRelativeToStartInstruction: ActionInstruction {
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

public struct SetTabLastOutputTimeToNowInstruction: ActionInstruction {
    let index: Int
    public init(index: Int) { self.index = index }
    public func run(in context: ExecutionContext) throws {
        try context.setTabLastOutputTimeToNow(atIndex: index)
    }
}

public struct SetTabLastOutputTimeOffsetFromNowInstruction: ActionInstruction {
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

public struct SetTabShellProcessIdentifierInstruction: ActionInstruction {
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

public struct TriggerTabBellInstruction: ActionInstruction {
    let index: Int
    public init(index: Int) { self.index = index }
    public func run(in context: ExecutionContext) throws {
        try context.triggerTabBell(atIndex: index)
    }
}

public struct TriggerTabNotifyInstruction: ActionInstruction {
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

public struct SetApplicationFocusedInstruction: ActionInstruction {
    let focused: Bool
    public init(focused: Bool) { self.focused = focused }
    public func run(in context: ExecutionContext) throws {
        context.setApplicationFocused(focused)
    }
}

public struct InjectClaudeSessionForTabInstruction: ActionInstruction {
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

public struct AdvanceClockByCommandPollIntervalsInstruction: ActionInstruction {
    let count: Int
    public init(count: Int) { self.count = count }
    public func run(in context: ExecutionContext) throws {
        context.advanceClock(byCommandPollIntervals: count)
    }
}

public struct AdvanceClockByAttentionDebouncesInstruction: ActionInstruction {
    let count: Int
    public init(count: Int) { self.count = count }
    public func run(in context: ExecutionContext) throws {
        context.advanceClock(byAttentionDebounces: count)
    }
}

public struct AdvanceClockByCommandNotifyThresholdsInstruction: ActionInstruction {
    let count: Int
    public init(count: Int) { self.count = count }
    public func run(in context: ExecutionContext) throws {
        context.advanceClock(byCommandNotifyThresholds: count)
    }
}

public struct AdvanceClockByTimeIntervalInstruction: ActionInstruction {
    let interval: TimeInterval
    public init(interval: TimeInterval) { self.interval = interval }
    public func run(in context: ExecutionContext) throws {
        context.advanceClock(byTimeInterval: interval)
    }
}

public struct AssertPostedNotificationsInstruction: AssertionInstruction {
    let notifications: [PostedNotification]
    public init(notifications: [PostedNotification]) {
        self.notifications = notifications
    }
    public func run(in context: ExecutionContext) throws {
        try context.assertPostedNotifications(notifications)
    }
}

public struct AssertTabsAttentionInstruction: AssertionInstruction {
    let attention: [Bool]
    public init(attention: [Bool]) { self.attention = attention }
    public func run(in context: ExecutionContext) throws {
        try context.assertTabsAttention(attention)
    }
}

public struct SaveAndRestoreTabWithClaudeSessionInstruction: ActionInstruction {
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

public struct InjectCodexSessionForTabInstruction: ActionInstruction {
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

public struct RecordWindowSnapshotInstruction: ActionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.recordWindowSnapshot()
    }
}

public struct ClearCodexTranscriptPathsInstruction: ActionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.clearCodexTranscriptPaths()
    }
}

public struct ClearClaudeTranscriptPathsInstruction: ActionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.clearClaudeTranscriptPaths()
    }
}

public struct RestoreTabFromLastSnapshotInstruction: ActionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.restoreTabFromLastSnapshot()
    }
}

public struct AssertTabSentLinesInstruction: AssertionInstruction {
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

public struct AssertLastTabSnapshotHasCodexSessionInstruction: AssertionInstruction {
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

public struct AssertLastTabSnapshotClaudeSessionIsNilInstruction: AssertionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertLastTabSnapshotClaudeSessionIsNil()
    }
}

public struct AssertTabSnapshotsCodexSessionsInstruction: AssertionInstruction {
    let sessions: [CodexSessionExpectation?]
    public init(sessions: [CodexSessionExpectation?]) { self.sessions = sessions }
    public func run(in context: ExecutionContext) throws {
        try context.assertTabSnapshotsCodexSessions(sessions)
    }
}

public struct AssertTabAtIndexHasResumeCommandInstruction: AssertionInstruction {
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

public struct AssertTabAtIndexIsAwaitingFirstVisitInstruction: AssertionInstruction {
    let index: Int
    public init(index: Int) { self.index = index }
    public func run(in context: ExecutionContext) throws {
        try context.assertTabAtIndexIsAwaitingFirstVisit(atIndex: index)
    }
}

public struct AssertLastTabSnapshotDecodedWithoutCodexFieldInstruction: AssertionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertLastTabSnapshotDecodedWithoutCodexFieldHasCodexSessionNil()
    }
}

public struct AssertAgentSessionCodexResumeCommandInstruction: AssertionInstruction {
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

public struct AssertAgentSessionClaudeResumeCommandInstruction: AssertionInstruction {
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

public struct AssertLastWindowSnapshotFirstTabHasCodexSessionInstruction: AssertionInstruction {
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

public struct RequestWindowSnapshotInstruction: ActionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.requestWindowSnapshot()
    }
}

public struct SetStoreRefusesWritesInstruction: ActionInstruction {
    let refusesWrites: Bool
    public init(refusesWrites: Bool) { self.refusesWrites = refusesWrites }
    public func run(in context: ExecutionContext) throws {
        context.setStoreRefusesWrites(refusesWrites)
    }
}

public struct AssertFailureMessagesInstruction: AssertionInstruction {
    let messages: [String]
    public init(messages: [String]) { self.messages = messages }
    public func run(in context: ExecutionContext) throws {
        try context.expectFailureMessages(messages)
    }
}

public struct StopWorkspaceInstruction: ActionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.stopWorkspace()
    }
}

public struct CollectExpiredSnapshotsInstruction: ActionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.collectExpiredSnapshots()
    }
}

public struct AssertWindowSnapshotCountInstruction: AssertionInstruction {
    let count: Int
    public init(count: Int) { self.count = count }
    public func run(in context: ExecutionContext) throws {
        try context.expectWindowSnapshotCount(count)
    }
}

public struct AssertTabSnapshotCountInstruction: AssertionInstruction {
    let count: Int
    public init(count: Int) { self.count = count }
    public func run(in context: ExecutionContext) throws {
        try context.expectTabSnapshotCount(count)
    }
}

public struct AssertLastWindowSnapshotTabNamesInstruction: AssertionInstruction {
    let names: [String]
    public init(names: [String]) { self.names = names }
    public func run(in context: ExecutionContext) throws {
        try context.expectLastWindowSnapshotTabNames(names)
    }
}

public struct AssertTabSnapshotsLastActiveAtOffsetsFromStartInstruction: AssertionInstruction {
    let offsets: [TimeInterval?]
    public init(offsets: [TimeInterval?]) { self.offsets = offsets }
    public func run(in context: ExecutionContext) throws {
        try context.expectTabSnapshotsLastActiveAtOffsetsFromStart(offsets)
    }
}

public struct AssertLastTabSnapshotHasClaudeSessionWithIdInstruction: AssertionInstruction {
    let sessionId: String
    public init(sessionId: String) { self.sessionId = sessionId }
    public func run(in context: ExecutionContext) throws {
        try context.expectLastTabSnapshotHasClaudeSessionWithId(sessionId)
    }
}

public struct AssertDistinctTabSnapshotIdentityCountInstruction: AssertionInstruction {
    let count: Int
    public init(count: Int) { self.count = count }
    public func run(in context: ExecutionContext) throws {
        try context.expectDistinctTabSnapshotIdentityCount(count)
    }
}

public struct AssertTabAtIndexHasIdentitySameAsTabNamedInstruction: AssertionInstruction {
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

public struct AssertTabAtIndexHasIdentityDifferentFromTabNamedInstruction: AssertionInstruction {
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

public struct RestoreTabFromSnapshotAtIndexInstruction: ActionInstruction {
    let index: Int
    public init(index: Int) { self.index = index }
    public func run(in context: ExecutionContext) throws {
        try context.restoreTabFromSnapshotAtIndex(index)
    }
}

public struct RestoreWindowFromSnapshotAtIndexInstruction: ActionInstruction {
    let index: Int
    public init(index: Int) { self.index = index }
    public func run(in context: ExecutionContext) throws {
        try context.restoreWindowFromSnapshotAtIndex(index)
    }
}

public struct CreateClaudeRootDirectoryInstruction: ActionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.createClaudeRootDirectory()
    }
}

public struct CreateRegistryEntryInClaudeRootInstruction: ActionInstruction {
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

public struct CreateSessionEnvironmentDirectoryInClaudeRootInstruction: ActionInstruction {
    let sessionId: String
    public init(sessionId: String) { self.sessionId = sessionId }
    public func run(in context: ExecutionContext) throws {
        try context.createSessionEnvironmentDirectoryInClaudeRoot(for: sessionId)
    }
}

public struct CreateTranscriptInClaudeRootInstruction: ActionInstruction {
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

public struct ConfigureProcessTreeDescendantsInstruction: ActionInstruction {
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

public struct ConfigureProcessStartDateInstruction: ActionInstruction {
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

public struct ReadClaudeSessionBelowShellProcessIdInstruction: ActionInstruction {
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

public struct AssertLastClaudeSessionIdInstruction: AssertionInstruction {
    let sessionId: String
    public init(sessionId: String) { self.sessionId = sessionId }
    public func run(in context: ExecutionContext) throws {
        try context.assertLastClaudeSessionIdEqual(sessionId)
    }
}

public struct AssertLastClaudeSessionWorkingDirectoryInstruction: AssertionInstruction {
    let workingDirectory: String
    public init(workingDirectory: String) { self.workingDirectory = workingDirectory }
    public func run(in context: ExecutionContext) throws {
        try context.assertLastClaudeSessionWorkingDirectoryEqual(workingDirectory)
    }
}

public struct AssertLastClaudeSessionIsNilInstruction: AssertionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertLastClaudeSessionIsNil()
    }
}

public struct AssertLastClaudeSessionHasTranscriptInstruction: AssertionInstruction {
    let expected: Bool
    public init(expected: Bool) { self.expected = expected }
    public func run(in context: ExecutionContext) throws {
        try context.assertLastClaudeSessionHasTranscript(expected)
    }
}

public struct CreateCodexRootDirectoryInstruction: ActionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.createCodexRootDirectory()
    }
}

public struct CreateCodexTranscriptInstruction: ActionInstruction {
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

public struct ConfigureCodexProcessTreeDescendantsInstruction: ActionInstruction {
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

public struct ConfigureCodexProcessArgumentsInstruction: ActionInstruction {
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

public struct ConfigureCodexProcessOpenFilePathsByTranscriptIndexInstruction: ActionInstruction {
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

public struct ConfigureCodexProcessStartDateInstruction: ActionInstruction {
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

public struct ReadCodexSessionBelowShellProcessIdInstruction: ActionInstruction {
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

public struct AssertReadingCodexSessionIsNilInstruction: AssertionInstruction {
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

public struct ReadCodexSessionWithLiveProcessTreeInstruction: ActionInstruction {
    let workingDirectory: String

    public init(workingDirectory: String) {
        self.workingDirectory = workingDirectory
    }

    public func run(in context: ExecutionContext) throws {
        try context.readCodexSessionWithLiveProcessTreeBelowOwnProcessId(workingDirectory: workingDirectory)
    }
}

public struct AssertLastCodexSessionIsNilInstruction: AssertionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertLastCodexSessionIsNil()
    }
}

public struct AssertLastCodexSessionIdInstruction: AssertionInstruction {
    let sessionId: UUID
    public init(sessionId: UUID) { self.sessionId = sessionId }
    public func run(in context: ExecutionContext) throws {
        try context.assertLastCodexSessionIdEqual(sessionId)
    }
}

public struct AssertLastCodexSessionWorkingDirectoryInstruction: AssertionInstruction {
    let workingDirectory: String
    public init(workingDirectory: String) { self.workingDirectory = workingDirectory }
    public func run(in context: ExecutionContext) throws {
        try context.assertLastCodexSessionWorkingDirectoryEqual(workingDirectory)
    }
}

public struct AssertLastCodexSessionTranscriptPathEqualTranscriptAtIndexInstruction: AssertionInstruction {
    let index: Int
    public init(index: Int) { self.index = index }
    public func run(in context: ExecutionContext) throws {
        let transcriptPath = try context.getCodexTranscriptPathAtIndex(index)
        try context.assertLastCodexSessionTranscriptPathEqual(transcriptPath)
    }
}

public struct AssertCodexReaderHasTranscriptInstruction: AssertionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertCodexReaderHasTranscriptForLastSession()
    }
}

public struct AssertCodexReaderDoesNotHaveTranscriptInstruction: AssertionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertCodexReaderDoesNotHaveTranscriptForLastSession()
    }
}

public struct MutateLastCodexTranscriptAsSubagentInstruction: ActionInstruction {
    let parentSessionIndex: Int
    public init(parentSessionIndex: Int) { self.parentSessionIndex = parentSessionIndex }
    public func run(in context: ExecutionContext) throws {
        try context.mutateLastCodexTranscriptFileToBeSubagentForkedFromSessionAtIndex(parentSessionIndex)
    }
}

public struct OverwriteCodexTranscriptFileInstruction: ActionInstruction {
    let fileIndex: Int
    public init(fileIndex: Int) { self.fileIndex = fileIndex }
    public func run(in context: ExecutionContext) throws {
        try context.overwriteTranscriptAtFileIndexWithNewFile(fileIndex)
    }
}

public struct AssertLiveProcessTreeReaderArgumentsInstruction: AssertionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertLiveProcessTreeReaderHasNonEmptyArgumentsForCurrentProcess()
    }
}

public struct AssertLiveProcessTreeReaderOpenFilesInstruction: AssertionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.assertLiveProcessTreeReaderHasOpenFileMatchingLastCodexTranscript()
    }
}

public struct OpenLastCodexTranscriptFileInstruction: ActionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.openLastCodexTranscriptFileForReading()
    }
}

public struct CloseOpenedCodexTranscriptFileInstruction: ActionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        try context.closeOpenedCodexTranscriptFile()
    }
}

public struct LoadSessionsInstruction: ActionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.loadSessions()
    }
}

public struct LoadMoreSessionsInstruction: ActionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.loadMoreSessions()
    }
}

public struct SelectSessionInstruction: ActionInstruction {
    let index: Int
    public init(index: Int) { self.index = index }
    public func run(in context: ExecutionContext) throws {
        context.selectSession(atIndex: index)
    }
}

public struct RestoreSelectedSessionInstruction: ActionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.restoreSelectedSession()
    }
}

public struct LoadWindowSnapshotsInstruction: ActionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.loadWindowSnapshots()
    }
}

public struct SelectWindowSnapshotInstruction: ActionInstruction {
    let index: Int
    public init(index: Int) { self.index = index }
    public func run(in context: ExecutionContext) throws {
        context.selectWindowSnapshot(atIndex: index)
    }
}

public struct RestoreSelectedWindowSnapshotInstruction: ActionInstruction {
    public init() {}
    public func run(in context: ExecutionContext) throws {
        context.restoreSelectedWindowSnapshot()
    }
}

public struct AssertSessionBrowserRowCountInstruction: AssertionInstruction {
    let expected: Int
    public init(expected: Int) { self.expected = expected }
    public func run(in context: ExecutionContext) throws {
        try context.assertSessionBrowserRowCount(expected)
    }
}

public struct AssertSessionBrowserRowNamesInstruction: AssertionInstruction {
    let names: [String]
    public init(names: [String]) { self.names = names }
    public func run(in context: ExecutionContext) throws {
        try context.assertSessionBrowserRowNames(names)
    }
}

public struct AssertSessionBrowserRowAgentDisplayNamesInstruction: AssertionInstruction {
    let names: [String]
    public init(names: [String]) { self.names = names }
    public func run(in context: ExecutionContext) throws {
        try context.assertSessionBrowserRowAgentDisplayNames(names)
    }
}

public struct AssertSessionBrowserCanLoadMoreSessionsInstruction: AssertionInstruction {
    let expected: Bool
    public init(expected: Bool) { self.expected = expected }
    public func run(in context: ExecutionContext) throws {
        try context.assertSessionBrowserCanLoadMoreSessions(expected)
    }
}

public struct AssertSessionBrowserRowsDistinctTabSnapshotIdsInstruction: AssertionInstruction {
    let expected: Int
    public init(expected: Int) { self.expected = expected }
    public func run(in context: ExecutionContext) throws {
        try context.assertSessionBrowserRowsHaveDistinctTabSnapshotIds(expected)
    }
}

public struct SetShortcutActionBindingInstruction: ActionInstruction {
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

public struct ClearShortcutActionBindingInstruction: ActionInstruction {
    let action: String

    public init(action: String) {
        self.action = action
    }

    public func run(in context: ExecutionContext) throws {
        try context.clearShortcutActionBinding(action: action)
    }
}

public struct ResetAllShortcutActionsToDefaultsInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        context.resetAllShortcutActionsToDefaults()
    }
}

public struct ResetShortcutActionToDefaultInstruction: ActionInstruction {
    let action: String

    public init(action: String) {
        self.action = action
    }

    public func run(in context: ExecutionContext) throws {
        try context.resetShortcutActionToDefault(action: action)
    }
}

public struct AssertShortcutActionBindingInstruction: AssertionInstruction {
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

public struct AssertActionBoundToKeyInstruction: AssertionInstruction {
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

public struct SetUIFontPreferenceOverrideInstruction: ActionInstruction {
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

public struct ClearUIFontPreferenceOverrideInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        context.clearUIFontPreferenceOverride()
    }
}

public struct AssertUIFontPreferenceOverrideInstruction: AssertionInstruction {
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

public struct CreateStandaloneTerminalViewInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        context.createStandaloneTerminalView()
    }
}

public struct FeedStandaloneTerminalViewWithBytesInstruction: ActionInstruction {
    let bytes: [UInt8]

    public init(bytes: [UInt8]) {
        self.bytes = bytes
    }

    public func run(in context: ExecutionContext) throws {
        try context.feedStandaloneTerminalViewWithBytes(bytes)
    }
}

public struct SelectRowInStandaloneTerminalViewInstruction: ActionInstruction {
    let row: Int

    public init(row: Int) {
        self.row = row
    }

    public func run(in context: ExecutionContext) throws {
        try context.selectRowInStandaloneTerminalView(row)
    }
}

public struct SelectAllInStandaloneTerminalViewInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.selectAllInStandaloneTerminalView()
    }
}

public struct AssertStandaloneTerminalViewHasActiveSelectionInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertStandaloneTerminalViewHasActiveSelection()
    }
}

public struct AssertStandaloneTerminalViewHasNoActiveSelectionInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertStandaloneTerminalViewHasNoActiveSelection()
    }
}

public struct CreateTerminalSearchSessionOnStandaloneTerminalViewInstruction: ActionInstruction {
    public init() {}

    @MainActor
    public func run(in context: ExecutionContext) throws {
        try context.createTerminalSearchSessionOnStandaloneTerminalView()
    }
}

public struct ResumeTerminalSearchSessionWithTermInstruction: ActionInstruction {
    let term: String

    public init(term: String) {
        self.term = term
    }

    @MainActor
    public func run(in context: ExecutionContext) throws {
        try context.resumeTerminalSearchSessionWithTerm(term)
    }
}

public struct SearchLookForInstruction: ActionInstruction {
    let term: String

    public init(term: String) {
        self.term = term
    }

    @MainActor
    public func run(in context: ExecutionContext) throws {
        try context.searchLookFor(term)
    }
}

public struct SearchNextInstruction: ActionInstruction {
    public init() {}

    @MainActor
    public func run(in context: ExecutionContext) throws {
        try context.searchNext()
    }
}

public struct SearchPreviousInstruction: ActionInstruction {
    public init() {}

    @MainActor
    public func run(in context: ExecutionContext) throws {
        try context.searchPrevious()
    }
}

public struct SearchEndInstruction: ActionInstruction {
    public init() {}

    @MainActor
    public func run(in context: ExecutionContext) throws {
        try context.searchEnd()
    }
}

public struct AssertSearchSummaryInstruction: AssertionInstruction {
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

public struct AssertStandaloneTerminalViewSelectionEqualsInstruction: AssertionInstruction {
    let expectedText: String

    public init(text: String) {
        self.expectedText = text
    }

    @MainActor
    public func run(in context: ExecutionContext) throws {
        try context.assertStandaloneTerminalViewSelectionEquals(expectedText)
    }
}

public struct CreateSidebarControllerInstruction: ActionInstruction {
    let rowCount: Int

    public init(rowCount: Int) {
        self.rowCount = rowCount
    }

    public func run(in context: ExecutionContext) throws {
        context.createSidebarController(rowCount: rowCount)
    }
}

public struct CreateSidebarDraggingInfoInstruction: ActionInstruction {
    let sourceRowIndex: Int

    public init(sourceRowIndex: Int) {
        self.sourceRowIndex = sourceRowIndex
    }

    public func run(in context: ExecutionContext) throws {
        _ = context.createDraggingInfoForSidebarRow(atIndex: sourceRowIndex)
    }
}

public struct AcceptSidebarDropInstruction: ActionInstruction {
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

public struct ValidateSidebarDropInstruction: ActionInstruction {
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

public struct AssertSidebarRowMovedInstruction: AssertionInstruction {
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

public struct AssertSidebarRowMovedCallbackNotCalledInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertSidebarRowMovedCallbackNotCalled()
    }
}

public struct CreateEmptySidebarDraggingInfoInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        _ = context.createEmptySidebarDraggingInfo()
    }
}

public struct AssertSidebarDropValidationReturnsMoveInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertSidebarDropValidationReturnsMove()
    }
}

public struct CreateSettingsViewControllerInstruction: ActionInstruction {
    let tabName: String

    public init(tabName: String) {
        self.tabName = tabName
    }

    public func run(in context: ExecutionContext) throws {
        try context.createSettingsViewController(tabName: tabName)
    }
}

public struct AttachSettingsViewControllerToWindowInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.attachSettingsViewControllerToWindow()
    }
}

public struct AssertSettingsViewHeightInstruction: AssertionInstruction {
    let minimumHeight: Double

    public init(minimumHeight: Double) {
        self.minimumHeight = minimumHeight
    }

    public func run(in context: ExecutionContext) throws {
        try context.assertSettingsViewHeightGreaterThan(minimumHeight)
    }
}

public struct AssertSettingsResetButtonIsHitTestableInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertSettingsResetButtonIsHitTestable()
    }
}

public struct CreateProcessTerminalViewInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        context.createProcessTerminalView()
    }
}

public struct StartApplicationWithRealTerminalPipelinesInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.startApplicationWithRealTerminalPipelines()
    }
}

public struct DiscardEmittedTerminalCorporaInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        context.discardEmittedTerminalCorpora()
    }
}

public struct AssertEveryTerminalEmitterIsTheByteCopierInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertEveryTerminalEmitterIsTheByteCopier()
    }
}

public struct AssertEveryTerminalEmitterReadsOnlyAScratchPipeInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertEveryTerminalEmitterReadsOnlyAPipeInTheTemporaryDirectory()
    }
}

public struct AssertAnOversizedCorpusIsRefusedInstruction: AssertionInstruction {
    let index: Int

    public init(index: Int) { self.index = index }

    public func run(in context: ExecutionContext) throws {
        try context.assertAnOversizedCorpusIsRefusedForTab(atIndex: index)
    }
}

public struct RecordWhichThreadTheBellHandlerRunsOnInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.recordWhichThreadTheBellHandlerRunsOn()
    }
}

public struct RecordWhichThreadEveryTerminalCallbackRunsOnInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.recordWhichThreadEveryTerminalCallbackRunsOn()
    }
}

public struct StartProcessEmittingMixedEscapeSequencesInTerminalViewInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.startProcessEmittingMixedEscapeSequencesInTerminalView()
    }
}

public struct AssertNoTerminalCallbackRanOffTheMainThreadInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertNoTerminalCallbackRanOffTheMainThread()
    }
}

public struct StartProcessEmittingBellInTerminalViewInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.startProcessEmittingBellInTerminalView()
    }
}

public struct WaitForTheTerminalToParseTheBellInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.waitForTheTerminalToParseTheBell()
    }
}

public struct AssertBellHandlerNeverRanOffTheMainThreadInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertBellHandlerNeverRanOffTheMainThread()
    }
}

public struct StartProcessInTerminalViewInstruction: ActionInstruction {
    let recordedByteCount: Int

    public init(recordedByteCount: Int) {
        self.recordedByteCount = recordedByteCount
    }

    public func run(in context: ExecutionContext) throws {
        try context.startProcessInTerminalView(recordedByteCount: recordedByteCount)
    }
}

public struct WaitForProcessReadinessInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.waitForProcessReadiness()
    }
}

public struct SendShiftReturnToProcessInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.sendShiftReturnToProcess()
    }
}

public struct PressOptionBackspaceInProcessTerminalViewInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.pressOptionBackspaceInProcessTerminalView()
    }
}

public struct PressOptionReturnInProcessTerminalViewInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.pressOptionReturnInProcessTerminalView()
    }
}

public struct PressOptionLetterInProcessTerminalViewInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.pressOptionLetterInProcessTerminalView()
    }
}

public struct PressControlLetterInProcessTerminalViewInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.pressControlLetterInProcessTerminalView()
    }
}

public struct AssertProcessReceivedBytesInstruction: AssertionInstruction {
    let expectedBytes: [UInt8]

    public init(expectedBytes: [UInt8]) {
        self.expectedBytes = expectedBytes
    }

    public func run(in context: ExecutionContext) throws {
        try context.assertProcessReceivedBytes(expectedBytes)
    }
}

public struct AssertTerminalViewOptionKeyConfigurationInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertTerminalViewLeavesOptionToTheKeyboardLayoutExceptOnKeysThatComposeNothing()
    }
}

public struct AssertTerminalEnvironmentVariablesInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertTerminalEnvironmentVariables()
    }
}

public struct FeedTerminalWithKittyEnableSequenceInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.feedTerminalWithKittyEnableSequence()
    }
}

public struct SendShiftReturnToTerminalAndStoreResultInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.sendShiftReturnToTerminalAndStoreResult()
    }
}

public struct AssertLastShiftReturnWasNotHandledInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertLastShiftReturnWasNotHandled()
    }
}

public struct AssertShiftReturnNotPressedWithReturnAloneInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertShiftReturnNotPressedWithReturnAlone()
    }
}

public struct AssertShiftReturnPressedWithReturnShiftAndCapsLockInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertShiftReturnPressedWithReturnShiftAndCapsLock()
    }
}

public struct AssertShiftReturnNotPressedWithReturnShiftAndCommandInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertShiftReturnNotPressedWithReturnShiftAndCommand()
    }
}

public struct AssertShiftReturnNotPressedWithReturnShiftAndOptionInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertShiftReturnNotPressedWithReturnShiftAndOption()
    }
}

public struct AssertShiftReturnNotPressedWithReturnShiftAndControlInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertShiftReturnNotPressedWithReturnShiftAndControl()
    }
}

public struct AssertActionMatchingEventInstruction: AssertionInstruction {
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

public struct AssertShiftOnAKeyNotPressedInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertShiftOnAKeyNotPressed()
    }
}

public struct CreateWindowWithTerminalViewInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        context.createWindowWithTerminalView()
    }
}

public struct AddTextFieldToWindowAndMakeFirstResponderInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.addTextFieldToWindowAndMakeFirstResponder()
    }
}

public struct AssertFocusedTerminalViewFoundInWindowInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertFocusedTerminalViewFoundInWindow()
    }
}

public struct AssertFocusedTerminalViewNotFoundInWindowInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertFocusedTerminalViewNotFoundInWindow()
    }
}

public struct AssertSessionEndingCommandMatchesLineInstruction: AssertionInstruction {
    let line: String

    public init(line: String) {
        self.line = line
    }

    public func run(in context: ExecutionContext) throws {
        try context.assertThatSessionEndingCommandMatchesLine(line)
    }
}

public struct AssertSessionEndingCommandDoesNotMatchLineInstruction: AssertionInstruction {
    let line: String

    public init(line: String) {
        self.line = line
    }

    public func run(in context: ExecutionContext) throws {
        try context.assertThatSessionEndingCommandDoesNotMatchLine(line)
    }
}

public struct TypeSessionEndingCommandInTabAtIndexInstruction: ActionInstruction {
    let tabIndex: Int

    public init(tabIndex: Int) {
        self.tabIndex = tabIndex
    }

    public func run(in context: ExecutionContext) throws {
        try context.typeSessionEndingCommandInTab(atIndex: tabIndex)
    }
}

public struct AssertSessionEndingCommandIsSubmittedInTypedTextInstruction: AssertionInstruction {
    let text: String

    public init(text: String) {
        self.text = text
    }

    public func run(in context: ExecutionContext) throws {
        try context.assertThatSessionEndingCommandIsSubmittedInTypedText(text)
    }
}

public struct AssertSessionEndingCommandIsNotSubmittedInTypedTextInstruction: AssertionInstruction {
    let text: String

    public init(text: String) {
        self.text = text
    }

    public func run(in context: ExecutionContext) throws {
        try context.assertThatSessionEndingCommandIsNotSubmittedInTypedText(text)
    }
}

public struct AssertSessionEndingCommandIsSubmittedInPastedTextInstruction: AssertionInstruction {
    let text: String

    public init(text: String) {
        self.text = text
    }

    public func run(in context: ExecutionContext) throws {
        try context.assertThatSessionEndingCommandIsSubmittedInPastedText(text)
    }
}

public struct AssertSessionEndingCommandIsNotSubmittedInPastedTextInstruction: AssertionInstruction {
    let text: String

    public init(text: String) {
        self.text = text
    }

    public func run(in context: ExecutionContext) throws {
        try context.assertThatSessionEndingCommandIsNotSubmittedInPastedText(text)
    }
}

public struct CreateShortcutActionDispatcherInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        context.createShortcutActionDispatcher()
    }
}

public struct ShowASheetOnTheWindowInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        context.showASheetOnTheWindow()
    }
}

public struct CloseTheSheetOnTheWindowInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        context.closeTheSheetOnTheWindow()
    }
}

public struct SetCurrentEventToKeyPressInstruction: ActionInstruction {
    let characters: String
    let modifiers: [String]

    public init(characters: String, modifiers: [String]) {
        self.characters = characters
        self.modifiers = modifiers
    }

    public func run(in context: ExecutionContext) throws {
        try context.setCurrentEventToKeyPress(characters: characters, modifiers: modifiers)
    }
}

public struct SetCurrentEventToMouseClickInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        context.setCurrentEventToMouseClick()
    }
}

public struct DispatchShortcutActionForCurrentEventInstruction: ActionInstruction {
    let name: String

    public init(name: String) {
        self.name = name
    }

    public func run(in context: ExecutionContext) throws {
        try context.dispatchShortcutActionForCurrentEvent(name)
    }
}

public struct AssertShortcutActionRunCountInstruction: AssertionInstruction {
    let name: String
    let expected: Int

    public init(name: String, expected: Int) {
        self.name = name
        self.expected = expected
    }

    public func run(in context: ExecutionContext) throws {
        try context.assertThatShortcutActionRunCount(name, equals: expected)
    }
}

public struct DispatchShortcutActionFromTheKeyMonitorInstruction: ActionInstruction {
    let name: String

    public init(name: String) {
        self.name = name
    }

    public func run(in context: ExecutionContext) throws {
        try context.dispatchShortcutActionFromTheKeyMonitor(name)
    }
}

public struct LetTheMenuBarGracePeriodElapseInstruction: ActionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.letTheMenuBarGracePeriodElapse()
    }
}

public struct AssertThatAMenuItemIdentifiedForActionResolvesBackToItInstruction: AssertionInstruction {
    let name: String

    public init(name: String) {
        self.name = name
    }

    public func run(in context: ExecutionContext) throws {
        try context.assertThatAMenuItemIdentifiedForActionResolvesBackToIt(name)
    }
}

public struct AssertThatAMenuItemWithoutAShortcutIdentifierResolvesToNoActionInstruction: AssertionInstruction {
    public init() {}

    public func run(in context: ExecutionContext) throws {
        try context.assertThatAMenuItemWithoutAShortcutIdentifierResolvesToNoAction()
    }
}
