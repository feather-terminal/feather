import Foundation
import Instruction
import InstructionInput

public func given(_ actions: ActionInstruction...) -> ActionListInstruction {
    ActionListInstruction(actions)
}

public func given(_ actions: [ActionInstruction]) -> ActionListInstruction {
    ActionListInstruction(actions)
}

public func when(_ actions: ActionInstruction...) -> ActionListInstruction {
    ActionListInstruction(actions)
}

public func when(_ actions: [ActionInstruction]) -> ActionListInstruction {
    ActionListInstruction(actions)
}

public func givenWhen(_ actions: ActionInstruction...) -> ActionListInstruction {
    ActionListInstruction(actions)
}

public func givenWhen(_ actions: [ActionInstruction]) -> ActionListInstruction {
    ActionListInstruction(actions)
}

public func then(_ assertions: AssertionInstruction...) -> AssertionListInstruction {
    AssertionListInstruction(assertions)
}

public func then(_ assertions: [AssertionInstruction]) -> AssertionListInstruction {
    AssertionListInstruction(assertions)
}

public func startApplication() -> ActionInstruction {
    StartApplicationInstruction()
}

public func setTimeZoneOffsetSeconds(_ seconds: Int) -> ActionInstruction {
    SetTimeZoneOffsetSecondsInstruction(seconds: seconds)
}

public func openTab() -> ActionInstruction {
    OpenTabInstruction()
}

public func setTabWorkingDirectoryAtIndex(_ index: Int, to directory: String) -> ActionInstruction {
    SetWorkingDirectoryInstruction(index: index, directory: directory)
}

public func clickTabAtIndex(_ index: Int) -> ActionInstruction {
    ActivateTabInstruction(index: index)
}

public func renameTabAtIndex(_ index: Int, to title: String) -> ActionInstruction {
    RenameTabInstruction(index: index, title: title)
}

public func acceptOpenConfirmation() -> ActionInstruction {
    AnswerOpenConfirmationInstruction(accept: true)
}

public func declineOpenConfirmation() -> ActionInstruction {
    AnswerOpenConfirmationInstruction(accept: false)
}

public func closeTabAtIndex(_ index: Int) -> ActionInstruction {
    CloseTabInstruction(index: index)
}

public func requestQuit() -> ActionInstruction {
    RequestQuitInstruction()
}

public func terminateAllTabsImmediately() -> ActionInstruction {
    TerminateAllTabsImmediatelyInstruction()
}

public func startRealProcessTree() -> ActionInstruction {
    StartRealProcessTreeInstruction()
}

public func assertThatRealProcessTreeIsRunning() -> AssertionInstruction {
    AssertRealProcessTreeIsRunningInstruction()
}

public func terminateRealProcessTree() -> ActionInstruction {
    TerminateRealProcessTreeInstruction()
}

public func assertThatRealProcessTreeWasTerminated() -> AssertionInstruction {
    AssertRealProcessTreeWasTerminatedInstruction()
}

public func moveTab(fromIndex: Int, toIndex: Int) -> ActionInstruction {
    MoveTabInstruction(fromIndex: fromIndex, toIndex: toIndex)
}

public func assertThatSidebarTitles(_ titles: [String]) -> AssertionInstruction {
    AssertSidebarTitlesInstruction(titles: titles)
}

public func assertThatSidebarSelection(_ selection: [Bool]) -> AssertionInstruction {
    AssertSidebarSelectionInstruction(selection: selection)
}

public func assertThatWindowTitle(_ title: String) -> AssertionInstruction {
    AssertWindowTitleInstruction(title: title)
}

public func assertThatTabCount(_ count: Int) -> AssertionInstruction {
    AssertTabCountInstruction(count: count)
}

public func assertThatTabStartedDirectoriesAtIndex(_ index: Int, equal directories: [String]) -> AssertionInstruction {
    AssertStartedDirectoriesInstruction(index: index, directories: directories)
}

public func assertThatNoWindowSnapshotsExist() -> AssertionInstruction {
    AssertNoWindowSnapshotsExistInstruction()
}

public func assertThatMatchesFixture(scenario: String) -> AssertionInstruction {
    AssertMatchesFixtureInstruction(scenario: scenario)
}

public func assertThatNoTabSnapshotsExist() -> AssertionInstruction {
    AssertNoTabSnapshotsExistInstruction()
}

public func assertThatQuitAccepted() -> AssertionInstruction {
    AssertQuitDecisionInstruction(decision: true)
}

public func assertThatQuitDeclined() -> AssertionInstruction {
    AssertQuitDecisionInstruction(decision: false)
}

public func assertThatConfirmationPrompts(_ prompts: [ConfirmationPromptExpectation]) -> AssertionInstruction {
    AssertConfirmationPromptsInstruction(prompts: prompts)
}

public func expectConfirmationPrompt(message: String, detail: String) -> ConfirmationPromptExpectation {
    ConfirmationPromptExpectation(message: message, detail: detail)
}

public func assertThatTabNamedIsTerminated(_ name: String) -> AssertionInstruction {
    AssertSessionTerminatedInstruction(name: name, isTerminated: true)
}

public func assertThatTabNamedIsNotTerminated(_ name: String) -> AssertionInstruction {
    AssertSessionTerminatedInstruction(name: name, isTerminated: false)
}

public func setTabForegroundCommandRunningAtIndex(_ index: Int) -> ActionInstruction {
    SetTabForegroundCommandRunningInstruction(index: index, value: true)
}

public func setTabForegroundCommandNotRunningAtIndex(_ index: Int) -> ActionInstruction {
    SetTabForegroundCommandRunningInstruction(index: index, value: false)
}

public func setTabLastOutputTimeAtIndex(_ index: Int, to date: Date) -> ActionInstruction {
    SetTabLastOutputTimeInstruction(index: index, date: date)
}

public func setTabLastOutputTimeAtIndex(_ index: Int, offset: TimeInterval) -> ActionInstruction {
    SetTabLastOutputTimeRelativeToStartInstruction(index: index, offset: offset)
}

public func setTabLastOutputTimeToNowAtIndex(_ index: Int) -> ActionInstruction {
    SetTabLastOutputTimeToNowInstruction(index: index)
}

public func setTabLastOutputTimeAtIndex(_ index: Int, offsetFromNow: TimeInterval) -> ActionInstruction {
    SetTabLastOutputTimeOffsetFromNowInstruction(index: index, offset: offsetFromNow)
}

public func setTabShellProcessIdentifierAtIndex(_ index: Int, to identifier: Int32) -> ActionInstruction {
    SetTabShellProcessIdentifierInstruction(index: index, identifier: identifier)
}

public func triggerTabBellAtIndex(_ index: Int) -> ActionInstruction {
    TriggerTabBellInstruction(index: index)
}

public func triggerTabNotifyAtIndex(_ index: Int, message: String) -> ActionInstruction {
    TriggerTabNotifyInstruction(index: index, message: message)
}

public func focusApplication() -> ActionInstruction {
    SetApplicationFocusedInstruction(focused: true)
}

public func unfocusApplication() -> ActionInstruction {
    SetApplicationFocusedInstruction(focused: false)
}

public func injectClaudeSessionWithTranscriptForTabAtIndex(_ index: Int, sessionId: String, workingDirectory: String) -> ActionInstruction {
    InjectClaudeSessionForTabInstruction(index: index, sessionId: sessionId, workingDirectory: workingDirectory, hasTranscript: true)
}

public func injectClaudeSessionWithoutTranscriptForTabAtIndex(_ index: Int, sessionId: String, workingDirectory: String) -> ActionInstruction {
    InjectClaudeSessionForTabInstruction(index: index, sessionId: sessionId, workingDirectory: workingDirectory, hasTranscript: false)
}

public func advanceClockByCommandPollIntervals(_ count: Int) -> ActionInstruction {
    AdvanceClockByCommandPollIntervalsInstruction(count: count)
}

public func advanceClockByAttentionDebounces(_ count: Int) -> ActionInstruction {
    AdvanceClockByAttentionDebouncesInstruction(count: count)
}

public func advanceClockByCommandNotifyThresholds(_ count: Int) -> ActionInstruction {
    AdvanceClockByCommandNotifyThresholdsInstruction(count: count)
}

public func advanceClockByTimeInterval(_ interval: TimeInterval) -> ActionInstruction {
    AdvanceClockByTimeIntervalInstruction(interval: interval)
}

public func assertThatPostedNotifications(_ notifications: [PostedNotification]) -> AssertionInstruction {
    AssertPostedNotificationsInstruction(notifications: notifications)
}

public func expectNotification(title: String, body: String) -> PostedNotification {
    PostedNotification(title: title, body: body)
}

public func assertThatTabsAttention(_ attention: [Bool]) -> AssertionInstruction {
    AssertTabsAttentionInstruction(attention: attention)
}

public func saveAndRestoreTabWithClaudeSessionWithTranscriptAtIndex(_ index: Int, sessionId: String, workingDirectory: String) -> ActionInstruction {
    SaveAndRestoreTabWithClaudeSessionInstruction(index: index, sessionId: sessionId, workingDirectory: workingDirectory, hasTranscript: true)
}

public func saveAndRestoreTabWithClaudeSessionWithoutTranscriptAtIndex(_ index: Int, sessionId: String, workingDirectory: String) -> ActionInstruction {
    SaveAndRestoreTabWithClaudeSessionInstruction(index: index, sessionId: sessionId, workingDirectory: workingDirectory, hasTranscript: false)
}

public func injectCodexSessionWithTranscriptForTabAtIndex(_ index: Int, sessionId: String, workingDirectory: String, transcriptPath: String? = nil) -> ActionInstruction {
    InjectCodexSessionForTabInstruction(index: index, sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: transcriptPath, hasTranscript: true)
}

public func injectCodexSessionWithoutTranscriptForTabAtIndex(_ index: Int, sessionId: String, workingDirectory: String, transcriptPath: String? = nil) -> ActionInstruction {
    InjectCodexSessionForTabInstruction(index: index, sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: transcriptPath, hasTranscript: false)
}

public func recordWindowSnapshot() -> ActionInstruction {
    RecordWindowSnapshotInstruction()
}

public func clearCodexTranscriptPaths() -> ActionInstruction {
    ClearCodexTranscriptPathsInstruction()
}

public func restoreTabFromSnapshotWithId(_ snapshotId: UUID) -> ActionInstruction {
    RestoreTabFromSnapshotInstruction(snapshotId: snapshotId)
}

public func restoreTabFromLastSnapshot() -> ActionInstruction {
    RestoreTabFromLastSnapshotInstruction()
}

public func restoreWindowFromSnapshotWithId(_ snapshotId: UUID) -> ActionInstruction {
    RestoreWindowFromSnapshotInstruction(snapshotId: snapshotId)
}

public func restoreWindowFromLastSnapshot() -> ActionInstruction {
    RestoreWindowFromLastSnapshotInstruction()
}

public func assertThatTabSentLinesAtIndex(_ index: Int, equal lines: [String]) -> AssertionInstruction {
    AssertTabSentLinesInstruction(index: index, lines: lines)
}

public func assertThatLastTabSnapshotHasCodexSessionWithId(_ sessionId: String, workingDirectory: String, transcriptPath: String) -> AssertionInstruction {
    AssertLastTabSnapshotHasCodexSessionInstruction(sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: transcriptPath)
}

public func assertThatLastTabSnapshotHasNoCodexSession() -> AssertionInstruction {
    AssertLastTabSnapshotHasCodexSessionInstruction(sessionId: nil, workingDirectory: nil, transcriptPath: nil)
}

public func assertThatLastTabSnapshotClaudeSessionIsNil() -> AssertionInstruction {
    AssertLastTabSnapshotClaudeSessionIsNilInstruction()
}

public func codexSession(sessionId: String, workingDirectory: String, transcriptPath: String) -> CodexSessionExpectation {
    CodexSessionExpectation(sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: transcriptPath)
}

public func assertThatTabSnapshotsCodexSessions(_ sessions: [CodexSessionExpectation?]) -> AssertionInstruction {
    AssertTabSnapshotsCodexSessionsInstruction(sessions: sessions)
}

public func assertThatTabAtIndexHasResumeCommandEqual(_ index: Int, to command: String) -> AssertionInstruction {
    AssertTabAtIndexHasResumeCommandInstruction(index: index, command: command)
}

public func assertThatTabAtIndexIsAwaitingFirstVisit(_ index: Int) -> AssertionInstruction {
    AssertTabAtIndexIsAwaitingFirstVisitInstruction(index: index)
}

public func assertThatLastWindowSnapshotTabCount(_ count: Int) -> AssertionInstruction {
    AssertLastWindowSnapshotTabCountInstruction(count: count)
}

public func assertThatLastTabSnapshotDecodedWithoutCodexField() -> AssertionInstruction {
    AssertLastTabSnapshotDecodedWithoutCodexFieldInstruction()
}

public func assertThatAgentSessionCodexResumeCommand(sessionId: String, workingDirectory: String, transcriptPath: String, equal expectedCommand: String) -> AssertionInstruction {
    AssertAgentSessionCodexResumeCommandInstruction(sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: transcriptPath, expectedCommand: expectedCommand)
}

public func assertThatAgentSessionClaudeResumeCommand(sessionId: String, workingDirectory: String, transcriptPath: String, equal expectedCommand: String) -> AssertionInstruction {
    AssertAgentSessionClaudeResumeCommandInstruction(sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: transcriptPath, expectedCommand: expectedCommand)
}

public func assertThatLastWindowSnapshotFirstTabHasCodexSessionWithId(_ sessionId: String, workingDirectory: String, transcriptPath: String) -> AssertionInstruction {
    AssertLastWindowSnapshotFirstTabHasCodexSessionInstruction(sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: transcriptPath)
}

public func requestWindowSnapshot() -> ActionInstruction {
    RequestWindowSnapshotInstruction()
}

public func setStoreRefusesWrites() -> ActionInstruction {
    SetStoreRefusesWritesInstruction(refusesWrites: true)
}

public func assertThatFailureMessages(_ messages: [String]) -> AssertionInstruction {
    AssertFailureMessagesInstruction(messages: messages)
}

public func stopWorkspace() -> ActionInstruction {
    StopWorkspaceInstruction()
}

public func collectExpiredSnapshots() -> ActionInstruction {
    CollectExpiredSnapshotsInstruction()
}

public func assertThatWindowSnapshotCount(_ count: Int) -> AssertionInstruction {
    AssertWindowSnapshotCountInstruction(count: count)
}

public func assertThatTabSnapshotCount(_ count: Int) -> AssertionInstruction {
    AssertTabSnapshotCountInstruction(count: count)
}

public func assertThatLastWindowSnapshotTabNames(_ names: [String]) -> AssertionInstruction {
    AssertLastWindowSnapshotTabNamesInstruction(names: names)
}

public func assertThatAllWindowSnapshotTabNames(_ names: [String]) -> AssertionInstruction {
    AssertAllWindowSnapshotTabNamesInstruction(names: names)
}

public func assertThatTabSnapshotsLastActiveAtOffsetsFromStart(_ offsets: [TimeInterval?]) -> AssertionInstruction {
    AssertTabSnapshotsLastActiveAtOffsetsFromStartInstruction(offsets: offsets)
}

public func assertThatTabSnapshotsClaudeSessionIds(_ sessionIds: [String?]) -> AssertionInstruction {
    AssertTabSnapshotsClaudeSessionIdsInstruction(sessionIds: sessionIds)
}

public func assertThatLastTabSnapshotHasClaudeSessionWithId(_ sessionId: String) -> AssertionInstruction {
    AssertLastTabSnapshotHasClaudeSessionWithIdInstruction(sessionId: sessionId)
}

public func assertThatDistinctTabSnapshotIdentityCount(_ count: Int) -> AssertionInstruction {
    AssertDistinctTabSnapshotIdentityCountInstruction(count: count)
}

public func assertThatTabAtIndexHasIdentitySameAsTabNamed(_ index: Int, _ name: String) -> AssertionInstruction {
    AssertTabAtIndexHasIdentitySameAsTabNamedInstruction(index: index, name: name)
}

public func assertThatTabAtIndexHasIdentityDifferentFromTabNamed(_ index: Int, _ name: String) -> AssertionInstruction {
    AssertTabAtIndexHasIdentityDifferentFromTabNamedInstruction(index: index, name: name)
}

public func restoreTabFromSnapshotAtIndex(_ index: Int) -> ActionInstruction {
    RestoreTabFromSnapshotAtIndexInstruction(index: index)
}

public func restoreWindowFromSnapshotAtIndex(_ index: Int) -> ActionInstruction {
    RestoreWindowFromSnapshotAtIndexInstruction(index: index)
}

public func createClaudeRootDirectory() -> ActionInstruction {
    CreateClaudeRootDirectoryInstruction()
}

public func createRegistryEntryInClaudeRootFor(
    processIdentifier: Int32,
    sessionId: String,
    workingDirectory: String,
    processStartDate: String
) -> ActionInstruction {
    CreateRegistryEntryInClaudeRootInstruction(
        processIdentifier: processIdentifier,
        sessionId: sessionId,
        workingDirectory: workingDirectory,
        processStartDate: processStartDate
    )
}

public func createSessionEnvironmentDirectoryInClaudeRootFor(sessionId: String) -> ActionInstruction {
    CreateSessionEnvironmentDirectoryInClaudeRootInstruction(sessionId: sessionId)
}

public func createTranscriptInClaudeRootFor(sessionId: String, inWorkingDirectory workingDirectory: String) -> ActionInstruction {
    CreateTranscriptInClaudeRootInstruction(sessionId: sessionId, workingDirectory: workingDirectory)
}

public func configureProcessTreeDescendantsOf(
    shellProcessId: Int32,
    to descendantProcessIds: [Int32]
) -> ActionInstruction {
    ConfigureProcessTreeDescendantsInstruction(shellProcessId: shellProcessId, descendantProcessIds: descendantProcessIds)
}

public func configureProcessStartDateFor(processId: Int32, to date: Date) -> ActionInstruction {
    ConfigureProcessStartDateInstruction(processId: processId, date: date)
}

public func readClaudeSessionBelowShellProcessId(
    _ shellProcessId: Int32,
    workingDirectory: String
) -> ActionInstruction {
    ReadClaudeSessionBelowShellProcessIdInstruction(shellProcessId: shellProcessId, workingDirectory: workingDirectory)
}

public func assertThatLastClaudeSessionIdEqual(_ sessionId: String) -> AssertionInstruction {
    AssertLastClaudeSessionIdInstruction(sessionId: sessionId)
}

public func assertThatLastClaudeSessionWorkingDirectoryEqual(_ workingDirectory: String) -> AssertionInstruction {
    AssertLastClaudeSessionWorkingDirectoryInstruction(workingDirectory: workingDirectory)
}

public func assertThatLastClaudeSessionIsNil() -> AssertionInstruction {
    AssertLastClaudeSessionIsNilInstruction()
}

public func assertThatLastClaudeSessionWithTranscript() -> AssertionInstruction {
    AssertLastClaudeSessionHasTranscriptInstruction(expected: true)
}

public func assertThatLastClaudeSessionWithoutTranscript() -> AssertionInstruction {
    AssertLastClaudeSessionHasTranscriptInstruction(expected: false)
}

// MARK: - Codex Session Reader

public func createCodexRootDirectory() -> ActionInstruction {
    CreateCodexRootDirectoryInstruction()
}

public func createCodexTranscriptWithSessionId(
    _ sessionId: UUID,
    workingDirectory: String,
    startDate: Date,
    source: String,
    originator: String? = nil
) -> ActionInstruction {
    CreateCodexTranscriptInstruction(
        sessionId: sessionId,
        workingDirectory: workingDirectory,
        startDate: startDate,
        source: source,
        originator: originator
    )
}

public func overwriteCodexTranscriptAtFileIndex(_ index: Int, withNewFile sessionId: UUID, workingDirectory: String, startDate: Date, source: String, originator: String?) -> ActionInstruction {
    CreateCodexTranscriptInstruction(
        sessionId: sessionId,
        workingDirectory: workingDirectory,
        startDate: startDate,
        source: source,
        originator: originator,
        fileIndex: index
    )
}

public func configureCodexProcessTreeDescendantsOf(
    shellProcessId: Int32,
    to descendantProcessIds: [Int32]
) -> ActionInstruction {
    ConfigureCodexProcessTreeDescendantsInstruction(
        shellProcessId: shellProcessId,
        descendantProcessIds: descendantProcessIds
    )
}

public func configureCodexProcessArgumentsFor(
    processId: Int32,
    to arguments: [String]
) -> ActionInstruction {
    ConfigureCodexProcessArgumentsInstruction(processId: processId, arguments: arguments)
}

public func configureCodexProcessOpenFilePathsFor(
    processId: Int32,
    to paths: [String]
) -> ActionInstruction {
    ConfigureCodexProcessOpenFilePathsInstruction(processId: processId, paths: paths)
}

public func configureCodexProcessOpenFilePathsFor(
    processId: Int32,
    toTranscriptIndices indices: [Int]
) -> ActionInstruction {
    ConfigureCodexProcessOpenFilePathsByTranscriptIndexInstruction(processId: processId, indices: indices)
}

public func configureCodexProcessStartDateFor(processId: Int32, to date: Date) -> ActionInstruction {
    ConfigureCodexProcessStartDateInstruction(processId: processId, date: date)
}

public func readCodexSessionBelowShellProcessId(
    _ shellProcessId: Int32,
    workingDirectory: String
) -> ActionInstruction {
    ReadCodexSessionBelowShellProcessIdInstruction(
        shellProcessId: shellProcessId,
        workingDirectory: workingDirectory
    )
}

public func assertThatReadingCodexSessionBelowShellProcessIdIsNil(_ shellProcessId: Int32, workingDirectory: String) -> AssertionInstruction {
    AssertReadingCodexSessionIsNilInstruction(shellProcessId: shellProcessId, workingDirectory: workingDirectory)
}

public func readCodexSessionWithLiveProcessTreeBelowCurrentProcess(workingDirectory: String) -> ActionInstruction {
    ReadCodexSessionWithLiveProcessTreeInstruction(workingDirectory: workingDirectory)
}

public func assertThatLastCodexSessionIsNil() -> AssertionInstruction {
    AssertLastCodexSessionIsNilInstruction()
}

public func assertThatLastCodexSessionIdEqual(_ sessionId: UUID) -> AssertionInstruction {
    AssertLastCodexSessionIdInstruction(sessionId: sessionId)
}

public func assertThatLastCodexSessionWorkingDirectoryEqual(_ workingDirectory: String) -> AssertionInstruction {
    AssertLastCodexSessionWorkingDirectoryInstruction(workingDirectory: workingDirectory)
}

public func assertThatLastCodexSessionTranscriptPathEqual(_ transcriptPath: String) -> AssertionInstruction {
    AssertLastCodexSessionTranscriptPathInstruction(transcriptPath: transcriptPath)
}

public func assertThatLastCodexSessionTranscriptPathEqualTranscriptAtIndex(_ index: Int) -> AssertionInstruction {
    AssertLastCodexSessionTranscriptPathEqualTranscriptAtIndexInstruction(index: index)
}

public func assertThatCodexSessionHasTranscript() -> AssertionInstruction {
    AssertCodexSessionHasTranscriptInstruction()
}

public func assertThatCodexReaderHasTranscriptForLastSession() -> AssertionInstruction {
    AssertCodexReaderHasTranscriptInstruction()
}

public func assertThatCodexReaderDoesNotHaveTranscriptForLastSession() -> AssertionInstruction {
    AssertCodexReaderDoesNotHaveTranscriptInstruction()
}

public func mutateLastCodexTranscriptAsSubagentForkedFromSessionAtIndex(_ index: Int) -> ActionInstruction {
    MutateLastCodexTranscriptAsSubagentInstruction(parentSessionIndex: index)
}

public func overwriteCodexTranscriptFileAtIndex(_ index: Int) -> ActionInstruction {
    OverwriteCodexTranscriptFileInstruction(fileIndex: index)
}

public func assertThatLiveProcessTreeReaderHasNonEmptyArgumentsForCurrentProcess() -> AssertionInstruction {
    AssertLiveProcessTreeReaderArgumentsInstruction()
}

public func assertThatLiveProcessTreeReaderHasOpenFileMatchingLastCodexTranscript() -> AssertionInstruction {
    AssertLiveProcessTreeReaderOpenFilesInstruction()
}

public func openLastCodexTranscriptFileForReading() -> ActionInstruction {
    OpenLastCodexTranscriptFileInstruction()
}

public func closeOpenedCodexTranscriptFile() -> ActionInstruction {
    CloseOpenedCodexTranscriptFileInstruction()
}

public func loadSessions() -> ActionInstruction {
    LoadSessionsInstruction()
}

public func loadMoreSessions() -> ActionInstruction {
    LoadMoreSessionsInstruction()
}

public func selectSessionAtIndex(_ index: Int) -> ActionInstruction {
    SelectSessionInstruction(index: index)
}

public func restoreSelectedSession() -> ActionInstruction {
    RestoreSelectedSessionInstruction()
}

public func loadWindowSnapshots() -> ActionInstruction {
    LoadWindowSnapshotsInstruction()
}

public func selectWindowSnapshotAtIndex(_ index: Int) -> ActionInstruction {
    SelectWindowSnapshotInstruction(index: index)
}

public func restoreSelectedWindowSnapshot() -> ActionInstruction {
    RestoreSelectedWindowSnapshotInstruction()
}

public func assertThatSessionBrowserRowCount(_ expected: Int) -> AssertionInstruction {
    AssertSessionBrowserRowCountInstruction(expected: expected)
}

public func assertThatSessionBrowserRowNames(_ names: [String]) -> AssertionInstruction {
    AssertSessionBrowserRowNamesInstruction(names: names)
}

public func assertThatSessionBrowserRowAgentDisplayNames(_ names: [String]) -> AssertionInstruction {
    AssertSessionBrowserRowAgentDisplayNamesInstruction(names: names)
}

public func assertThatSessionBrowserCanLoadMoreSessions() -> AssertionInstruction {
    AssertSessionBrowserCanLoadMoreSessionsInstruction(expected: true)
}

public func assertThatSessionBrowserCannotLoadMoreSessions() -> AssertionInstruction {
    AssertSessionBrowserCanLoadMoreSessionsInstruction(expected: false)
}

public func assertThatSessionBrowserRowsHaveDistinctTabSnapshotIdCount(_ expected: Int) -> AssertionInstruction {
    AssertSessionBrowserRowsDistinctTabSnapshotIdsInstruction(expected: expected)
}

// MARK: - Shortcut Bindings

public func setShortcutActionBinding(_ action: String, key: String, modifiers: [String]) -> ActionInstruction {
    SetShortcutActionBindingInstruction(action: action, key: key, modifiers: modifiers)
}

public func clearShortcutActionBinding(_ action: String) -> ActionInstruction {
    ClearShortcutActionBindingInstruction(action: action)
}

public func resetAllShortcutActionsToDefaults() -> ActionInstruction {
    ResetAllShortcutActionsToDefaultsInstruction()
}

public func resetShortcutActionToDefault(_ action: String) -> ActionInstruction {
    ResetShortcutActionToDefaultInstruction(action: action)
}

public func assertThatShortcutActionBinding(_ action: String, key: String, modifiers: [String]) -> AssertionInstruction {
    AssertShortcutActionBindingInstruction(action: action, key: key, modifiers: modifiers, expectNil: false, expectDefault: false)
}

public func assertThatShortcutActionBindingIsDefault(_ action: String) -> AssertionInstruction {
    AssertShortcutActionBindingInstruction(action: action, expectDefault: true)
}

public func assertThatShortcutActionBindingIsNil(_ action: String) -> AssertionInstruction {
    AssertShortcutActionBindingInstruction(action: action, expectNil: true)
}

public func assertThatActionMatchingEvent(characters: String, modifiers: [String], expectedAction: String?) -> AssertionInstruction {
    AssertActionMatchingEventInstruction(characters: characters, modifiers: modifiers, expectedAction: expectedAction)
}

public func assertThatActionBoundToKey(key: String, modifiers: [String], expectedAction: String?, excluding excludingAction: String) -> AssertionInstruction {
    AssertActionBoundToKeyInstruction(key: key, modifiers: modifiers, expectedAction: expectedAction, excludingAction: excludingAction)
}

public func setUIFontPreferenceOverride(name: String, size: Double) -> ActionInstruction {
    SetUIFontPreferenceOverrideInstruction(name: name, size: size)
}

public func clearUIFontPreferenceOverride() -> ActionInstruction {
    ClearUIFontPreferenceOverrideInstruction()
}

public func assertThatUIFontPreferenceOverrideIsNil() -> AssertionInstruction {
    AssertUIFontPreferenceOverrideInstruction(expectNil: true)
}

public func assertThatUIFontPreferenceOverride(name: String, size: Double) -> AssertionInstruction {
    AssertUIFontPreferenceOverrideInstruction(expectedName: name, expectedSize: size)
}

// MARK: - Standalone Terminal View

public func createStandaloneTerminalView() -> ActionInstruction {
    CreateStandaloneTerminalViewInstruction()
}

public func feedStandaloneTerminalViewWithText(_ text: String) -> ActionInstruction {
    FeedStandaloneTerminalViewWithBytesInstruction(bytes: Array(text.utf8))
}

public func selectAllInStandaloneTerminalView() -> ActionInstruction {
    SelectAllInStandaloneTerminalViewInstruction()
}

public func assertThatStandaloneTerminalViewHasActiveSelection() -> AssertionInstruction {
    AssertStandaloneTerminalViewHasActiveSelectionInstruction()
}

public func assertThatStandaloneTerminalViewHasNoActiveSelection() -> AssertionInstruction {
    AssertStandaloneTerminalViewHasNoActiveSelectionInstruction()
}

public func openNewSearchSessionOnStandaloneTerminalView() -> ActionInstruction {
    CreateTerminalSearchSessionOnStandaloneTerminalViewInstruction()
}

public func resumeSearchSessionWithTermOnStandaloneTerminalView(_ term: String) -> ActionInstruction {
    ResumeTerminalSearchSessionWithTermInstruction(term: term)
}

public func searchLookFor(_ term: String) -> ActionInstruction {
    SearchLookForInstruction(term: term)
}

public func searchNext() -> ActionInstruction {
    SearchNextInstruction()
}

public func searchPrevious() -> ActionInstruction {
    SearchPreviousInstruction()
}

public func searchEnd() -> ActionInstruction {
    SearchEndInstruction()
}

public func assertThatSearchIndexIs(_ index: Int, totalMatches total: Int) -> AssertionInstruction {
    AssertSearchSummaryInstruction(index: index, total: total)
}

public func assertThatStandaloneTerminalViewSelectionEquals(_ text: String) -> AssertionInstruction {
    AssertStandaloneTerminalViewSelectionEqualsInstruction(text: text)
}

// MARK: - Sidebar Drag Reorder

public func createSidebarWithRowCount(_ count: Int) -> ActionInstruction {
    CreateSidebarControllerInstruction(rowCount: count)
}

public func createDraggingInfoForSidebarRowAtIndex(_ index: Int) -> ActionInstruction {
    CreateSidebarDraggingInfoInstruction(sourceRowIndex: index)
}

public func acceptSidebarDropAboveRow(_ row: Int) -> ActionInstruction {
    AcceptSidebarDropInstruction(targetRowIndex: row, dropAbove: true)
}

public func acceptSidebarDropOnRow(_ row: Int) -> ActionInstruction {
    AcceptSidebarDropInstruction(targetRowIndex: row, dropAbove: false)
}

public func validateSidebarDropAboveRow(_ row: Int) -> ActionInstruction {
    ValidateSidebarDropInstruction(targetRowIndex: row, dropAbove: true)
}

public func validateSidebarDropOnRow(_ row: Int) -> ActionInstruction {
    ValidateSidebarDropInstruction(targetRowIndex: row, dropAbove: false)
}

public func assertThatSidebarRowMovedFromTo(_ fromIndex: Int, _ toIndex: Int) -> AssertionInstruction {
    AssertSidebarRowMovedInstruction(fromIndex: fromIndex, toIndex: toIndex)
}

public func assertThatSidebarRowMovedCallbackNotCalled() -> AssertionInstruction {
    AssertSidebarRowMovedCallbackNotCalledInstruction()
}

public func createEmptySidebarDraggingInfo() -> ActionInstruction {
    CreateEmptySidebarDraggingInfoInstruction()
}

public func assertThatSidebarDropValidationReturnsMove() -> AssertionInstruction {
    AssertSidebarDropValidationReturnsMoveInstruction()
}

// MARK: - Settings View Controller

public func createSettingsViewController(tabName: String) -> ActionInstruction {
    CreateSettingsViewControllerInstruction(tabName: tabName)
}

public func attachSettingsViewControllerToWindow() -> ActionInstruction {
    AttachSettingsViewControllerToWindowInstruction()
}

public func assertThatSettingsViewHeightGreaterThan(_ minimumHeight: Double) -> AssertionInstruction {
    AssertSettingsViewHeightInstruction(minimumHeight: minimumHeight)
}

public func assertThatSettingsResetButtonIsHitTestable() -> AssertionInstruction {
    AssertSettingsResetButtonIsHitTestableInstruction()
}

// MARK: - Shift Return Tests

public func createProcessTerminalView() -> ActionInstruction {
    CreateProcessTerminalViewInstruction()
}

public func startProcessInTerminalView() -> ActionInstruction {
    StartProcessInTerminalViewInstruction()
}

public func waitForProcessReadiness() -> ActionInstruction {
    WaitForProcessReadinessInstruction()
}

public func sendShiftReturnToProcess() -> ActionInstruction {
    SendShiftReturnToProcessInstruction()
}

public func assertThatProcessReceivedBytes(_ bytes: [Int]) -> AssertionInstruction {
    AssertProcessReceivedBytesInstruction(expectedBytes: bytes.map(UInt8.init))
}

public func assertThatTerminalEnvironmentVariablesCorrect() -> AssertionInstruction {
    AssertTerminalEnvironmentVariablesInstruction()
}

public func feedTerminalWithKittyEnableSequence() -> ActionInstruction {
    FeedTerminalWithKittyEnableSequenceInstruction()
}

public func sendShiftReturnToTerminalAndStoreResult() -> ActionInstruction {
    SendShiftReturnToTerminalAndStoreResultInstruction()
}

public func assertThatLastShiftReturnWasNotHandled() -> AssertionInstruction {
    AssertLastShiftReturnWasNotHandledInstruction()
}

public func assertShiftReturnNotPressedWithReturnAlone() -> AssertionInstruction {
    AssertShiftReturnNotPressedWithReturnAloneInstruction()
}

public func assertShiftReturnPressedWithReturnShiftAndCapsLock() -> AssertionInstruction {
    AssertShiftReturnPressedWithReturnShiftAndCapsLockInstruction()
}

public func assertShiftReturnNotPressedWithReturnShiftAndCommand() -> AssertionInstruction {
    AssertShiftReturnNotPressedWithReturnShiftAndCommandInstruction()
}

public func assertShiftReturnNotPressedWithReturnShiftAndOption() -> AssertionInstruction {
    AssertShiftReturnNotPressedWithReturnShiftAndOptionInstruction()
}

public func assertShiftReturnNotPressedWithReturnShiftAndControl() -> AssertionInstruction {
    AssertShiftReturnNotPressedWithReturnShiftAndControlInstruction()
}

public func assertShiftOnAKeyNotPressed() -> AssertionInstruction {
    AssertShiftOnAKeyNotPressedInstruction()
}

public func createWindowWithTerminalView() -> ActionInstruction {
    CreateWindowWithTerminalViewInstruction()
}

public func addTextFieldToWindowAndMakeFirstResponder() -> ActionInstruction {
    AddTextFieldToWindowAndMakeFirstResponderInstruction()
}

public func assertThatFocusedTerminalViewFoundInWindow() -> AssertionInstruction {
    AssertFocusedTerminalViewFoundInWindowInstruction()
}

public func assertThatFocusedTerminalViewNotFoundInWindow() -> AssertionInstruction {
    AssertFocusedTerminalViewNotFoundInWindowInstruction()
}
