import Foundation
import Instruction
import InstructionInput

public func startApplication() -> Instruction {
    StartApplicationInstruction()
}

public func setTimeZoneOffsetSeconds(_ seconds: Int) -> Instruction {
    SetTimeZoneOffsetSecondsInstruction(seconds: seconds)
}

public func seedLegacyScrollbackLeftover() -> Instruction {
    SeedLegacyScrollbackLeftoverInstruction()
}

public func openTab() -> Instruction {
    OpenTabInstruction()
}

public func setTabWorkingDirectoryAtIndex(_ index: Int, to directory: String) -> Instruction {
    SetWorkingDirectoryInstruction(index: index, directory: directory)
}

public func clickTabAtIndex(_ index: Int) -> Instruction {
    ActivateTabInstruction(index: index)
}

public func renameTabAtIndex(_ index: Int, to title: String) -> Instruction {
    RenameTabInstruction(index: index, title: title)
}

public func acceptOpenConfirmation() -> Instruction {
    AnswerOpenConfirmationInstruction(accept: true)
}

public func declineOpenConfirmation() -> Instruction {
    AnswerOpenConfirmationInstruction(accept: false)
}

public func closeTabAtIndex(_ index: Int) -> Instruction {
    CloseTabInstruction(index: index)
}

public func requestQuit() -> Instruction {
    RequestQuitInstruction()
}

public func terminateAllTabsImmediately() -> Instruction {
    TerminateAllTabsImmediatelyInstruction()
}

public func startRealProcessTree() -> Instruction {
    StartRealProcessTreeInstruction()
}

public func expectRealProcessTreeIsRunning() -> Instruction {
    ExpectRealProcessTreeIsRunningInstruction()
}

public func terminateRealProcessTree() -> Instruction {
    TerminateRealProcessTreeInstruction()
}

public func expectRealProcessTreeWasTerminated() -> Instruction {
    ExpectRealProcessTreeWasTerminatedInstruction()
}

public func advanceClockBySnapshotIntervals(_ count: Int) -> Instruction {
    AdvanceClockInstruction(snapshotIntervals: count)
}

public func moveTab(fromIndex: Int, toIndex: Int) -> Instruction {
    MoveTabInstruction(fromIndex: fromIndex, toIndex: toIndex)
}

public func expectSidebarTitles(_ titles: [String]) -> Instruction {
    ExpectSidebarTitlesInstruction(titles: titles)
}

public func expectSidebarSelection(_ selection: [Bool]) -> Instruction {
    ExpectSidebarSelectionInstruction(selection: selection)
}

public func expectWindowTitle(_ title: String) -> Instruction {
    ExpectWindowTitleInstruction(title: title)
}

public func expectTabCount(_ count: Int) -> Instruction {
    ExpectTabCountInstruction(count: count)
}

public func expectTabStartedDirectoriesAtIndex(_ index: Int, equal directories: [String]) -> Instruction {
    ExpectStartedDirectoriesInstruction(index: index, directories: directories)
}

public func expectNoWindowSnapshotsExist() -> Instruction {
    ExpectNoWindowSnapshotsExistInstruction()
}

public func expectLegacyScrollbackDirectoryWasDeleted() -> Instruction {
    ExpectLegacyScrollbackDirectoryWasDeletedInstruction()
}

public func expectMatchesFixture(scenario: String) -> Instruction {
    ExpectMatchesFixtureInstruction(scenario: scenario)
}

public func expectNoTabSnapshotsExist() -> Instruction {
    ExpectNoTabSnapshotsExistInstruction()
}

public func expectQuitAccepted() -> Instruction {
    ExpectQuitDecisionInstruction(decision: true)
}

public func expectQuitDeclined() -> Instruction {
    ExpectQuitDecisionInstruction(decision: false)
}

public func expectConfirmationPrompts(_ prompts: [ConfirmationPromptExpectation]) -> Instruction {
    ExpectConfirmationPromptsInstruction(prompts: prompts)
}

public func expectConfirmationPrompt(message: String, detail: String) -> ConfirmationPromptExpectation {
    ConfirmationPromptExpectation(message: message, detail: detail)
}

public func expectTabNamedIsTerminated(_ name: String) -> Instruction {
    ExpectSessionTerminatedInstruction(name: name, isTerminated: true)
}

public func expectTabNamedIsNotTerminated(_ name: String) -> Instruction {
    ExpectSessionTerminatedInstruction(name: name, isTerminated: false)
}

public func setTabForegroundCommandRunningAtIndex(_ index: Int) -> Instruction {
    SetTabForegroundCommandRunningInstruction(index: index, value: true)
}

public func setTabForegroundCommandNotRunningAtIndex(_ index: Int) -> Instruction {
    SetTabForegroundCommandRunningInstruction(index: index, value: false)
}

public func setTabLastOutputTimeAtIndex(_ index: Int, to date: Date) -> Instruction {
    SetTabLastOutputTimeInstruction(index: index, date: date)
}

public func setTabLastOutputTimeAtIndex(_ index: Int, offset: TimeInterval) -> Instruction {
    SetTabLastOutputTimeRelativeToStartInstruction(index: index, offset: offset)
}

public func setTabLastOutputTimeToNowAtIndex(_ index: Int) -> Instruction {
    SetTabLastOutputTimeToNowInstruction(index: index)
}

public func setTabLastOutputTimeAtIndex(_ index: Int, offsetFromNow: TimeInterval) -> Instruction {
    SetTabLastOutputTimeOffsetFromNowInstruction(index: index, offset: offsetFromNow)
}

public func setTabShellProcessIdentifierAtIndex(_ index: Int, to identifier: Int32) -> Instruction {
    SetTabShellProcessIdentifierInstruction(index: index, identifier: identifier)
}

public func triggerTabBellAtIndex(_ index: Int) -> Instruction {
    TriggerTabBellInstruction(index: index)
}

public func triggerTabNotifyAtIndex(_ index: Int, message: String) -> Instruction {
    TriggerTabNotifyInstruction(index: index, message: message)
}

public func focusApplication() -> Instruction {
    SetApplicationFocusedInstruction(focused: true)
}

public func unfocusApplication() -> Instruction {
    SetApplicationFocusedInstruction(focused: false)
}

public func injectClaudeSessionWithTranscriptForTabAtIndex(_ index: Int, sessionId: String, workingDirectory: String) -> Instruction {
    InjectClaudeSessionForTabInstruction(index: index, sessionId: sessionId, workingDirectory: workingDirectory, hasTranscript: true)
}

public func injectClaudeSessionWithoutTranscriptForTabAtIndex(_ index: Int, sessionId: String, workingDirectory: String) -> Instruction {
    InjectClaudeSessionForTabInstruction(index: index, sessionId: sessionId, workingDirectory: workingDirectory, hasTranscript: false)
}

public func advanceClockByCommandPollIntervals(_ count: Int) -> Instruction {
    AdvanceClockByCommandPollIntervalsInstruction(count: count)
}

public func advanceClockByAttentionDebounces(_ count: Int) -> Instruction {
    AdvanceClockByAttentionDebouncesInstruction(count: count)
}

public func advanceClockByCommandNotifyThresholds(_ count: Int) -> Instruction {
    AdvanceClockByCommandNotifyThresholdsInstruction(count: count)
}

public func advanceClockByTimeInterval(_ interval: TimeInterval) -> Instruction {
    AdvanceClockByTimeIntervalInstruction(interval: interval)
}

public func expectPostedNotifications(_ notifications: [PostedNotification]) -> Instruction {
    ExpectPostedNotificationsInstruction(notifications: notifications)
}

public func expectNotification(title: String, body: String) -> PostedNotification {
    PostedNotification(title: title, body: body)
}

public func expectTabsAttention(_ attention: [Bool]) -> Instruction {
    ExpectTabsAttentionInstruction(attention: attention)
}

public func saveAndRestoreTabWithClaudeSessionWithTranscriptAtIndex(_ index: Int, sessionId: String, workingDirectory: String) -> Instruction {
    SaveAndRestoreTabWithClaudeSessionInstruction(index: index, sessionId: sessionId, workingDirectory: workingDirectory, hasTranscript: true)
}

public func saveAndRestoreTabWithClaudeSessionWithoutTranscriptAtIndex(_ index: Int, sessionId: String, workingDirectory: String) -> Instruction {
    SaveAndRestoreTabWithClaudeSessionInstruction(index: index, sessionId: sessionId, workingDirectory: workingDirectory, hasTranscript: false)
}

public func injectCodexSessionWithTranscriptForTabAtIndex(_ index: Int, sessionId: String, workingDirectory: String, transcriptPath: String? = nil) -> Instruction {
    InjectCodexSessionForTabInstruction(index: index, sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: transcriptPath, hasTranscript: true)
}

public func injectCodexSessionWithoutTranscriptForTabAtIndex(_ index: Int, sessionId: String, workingDirectory: String, transcriptPath: String? = nil) -> Instruction {
    InjectCodexSessionForTabInstruction(index: index, sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: transcriptPath, hasTranscript: false)
}

public func recordWindowSnapshot() -> Instruction {
    RecordWindowSnapshotInstruction()
}

public func clearCodexTranscriptPaths() -> Instruction {
    ClearCodexTranscriptPathsInstruction()
}

public func restoreTabFromSnapshotWithId(_ snapshotId: UUID) -> Instruction {
    RestoreTabFromSnapshotInstruction(snapshotId: snapshotId)
}

public func restoreTabFromLastSnapshot() -> Instruction {
    RestoreTabFromLastSnapshotInstruction()
}

public func restoreWindowFromSnapshotWithId(_ snapshotId: UUID) -> Instruction {
    RestoreWindowFromSnapshotInstruction(snapshotId: snapshotId)
}

public func restoreWindowFromLastSnapshot() -> Instruction {
    RestoreWindowFromLastSnapshotInstruction()
}

public func expectTabSentLinesAtIndex(_ index: Int, equal lines: [String]) -> Instruction {
    ExpectTabSentLinesInstruction(index: index, lines: lines)
}

public func expectLastTabSnapshotHasCodexSessionWithId(_ sessionId: String, workingDirectory: String, transcriptPath: String) -> Instruction {
    ExpectLastTabSnapshotHasCodexSessionInstruction(sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: transcriptPath)
}

public func expectLastTabSnapshotHasNoCodexSession() -> Instruction {
    ExpectLastTabSnapshotHasCodexSessionInstruction(sessionId: nil, workingDirectory: nil, transcriptPath: nil)
}

public func expectLastTabSnapshotClaudeSessionIsNil() -> Instruction {
    ExpectLastTabSnapshotClaudeSessionIsNilInstruction()
}

public func codexSession(sessionId: String, workingDirectory: String, transcriptPath: String) -> CodexSessionExpectation {
    CodexSessionExpectation(sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: transcriptPath)
}

public func expectTabSnapshotsCodexSessions(_ sessions: [CodexSessionExpectation?]) -> Instruction {
    ExpectTabSnapshotsCodexSessionsInstruction(sessions: sessions)
}

public func expectTabAtIndexHasResumeCommandEqual(_ index: Int, to command: String) -> Instruction {
    ExpectTabAtIndexHasResumeCommandInstruction(index: index, command: command)
}

public func expectTabAtIndexIsAwaitingFirstVisit(_ index: Int) -> Instruction {
    ExpectTabAtIndexIsAwaitingFirstVisitInstruction(index: index)
}

public func expectLastWindowSnapshotTabCount(_ count: Int) -> Instruction {
    ExpectLastWindowSnapshotTabCountInstruction(count: count)
}

public func expectLastTabSnapshotDecodedWithoutCodexField() -> Instruction {
    ExpectLastTabSnapshotDecodedWithoutCodexFieldInstruction()
}

public func expectAgentSessionCodexResumeCommand(sessionId: String, workingDirectory: String, transcriptPath: String, equal expectedCommand: String) -> Instruction {
    AssertAgentSessionCodexResumeCommandInstruction(sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: transcriptPath, expectedCommand: expectedCommand)
}

public func expectAgentSessionClaudeResumeCommand(sessionId: String, workingDirectory: String, transcriptPath: String, equal expectedCommand: String) -> Instruction {
    AssertAgentSessionClaudeResumeCommandInstruction(sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: transcriptPath, expectedCommand: expectedCommand)
}

public func expectLastWindowSnapshotFirstTabHasCodexSessionWithId(_ sessionId: String, workingDirectory: String, transcriptPath: String) -> Instruction {
    ExpectLastWindowSnapshotFirstTabHasCodexSessionInstruction(sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: transcriptPath)
}

public func requestWindowSnapshot() -> Instruction {
    RequestWindowSnapshotInstruction()
}

public func setStoreRefusesWrites() -> Instruction {
    SetStoreRefusesWritesInstruction(refusesWrites: true)
}

public func expectFailureMessages(_ messages: [String]) -> Instruction {
    ExpectFailureMessagesInstruction(messages: messages)
}

public func stopWorkspace() -> Instruction {
    StopWorkspaceInstruction()
}

public func collectExpiredSnapshots() -> Instruction {
    CollectExpiredSnapshotsInstruction()
}

public func expectWindowSnapshotCount(_ count: Int) -> Instruction {
    ExpectWindowSnapshotCountInstruction(count: count)
}

public func expectTabSnapshotCount(_ count: Int) -> Instruction {
    ExpectTabSnapshotCountInstruction(count: count)
}

public func expectLastWindowSnapshotTabNames(_ names: [String]) -> Instruction {
    ExpectLastWindowSnapshotTabNamesInstruction(names: names)
}

public func expectAllWindowSnapshotTabNames(_ names: [String]) -> Instruction {
    ExpectAllWindowSnapshotTabNamesInstruction(names: names)
}

public func expectTabSnapshotsLastActiveAtOffsetsFromStart(_ offsets: [TimeInterval?]) -> Instruction {
    ExpectTabSnapshotsLastActiveAtOffsetsFromStartInstruction(offsets: offsets)
}

public func expectTabSnapshotsClaudeSessionIds(_ sessionIds: [String?]) -> Instruction {
    ExpectTabSnapshotsClaudeSessionIdsInstruction(sessionIds: sessionIds)
}

public func expectLastTabSnapshotHasClaudeSessionWithId(_ sessionId: String) -> Instruction {
    ExpectLastTabSnapshotHasClaudeSessionWithIdInstruction(sessionId: sessionId)
}

public func expectDistinctTabSnapshotIdentityCount(_ count: Int) -> Instruction {
    ExpectDistinctTabSnapshotIdentityCountInstruction(count: count)
}

public func expectTabAtIndexHasIdentitySameAsTabNamed(_ index: Int, _ name: String) -> Instruction {
    ExpectTabAtIndexHasIdentitySameAsTabNamedInstruction(index: index, name: name)
}

public func expectTabAtIndexHasIdentityDifferentFromTabNamed(_ index: Int, _ name: String) -> Instruction {
    ExpectTabAtIndexHasIdentityDifferentFromTabNamedInstruction(index: index, name: name)
}

public func restoreTabFromSnapshotAtIndex(_ index: Int) -> Instruction {
    RestoreTabFromSnapshotAtIndexInstruction(index: index)
}

public func restoreWindowFromSnapshotAtIndex(_ index: Int) -> Instruction {
    RestoreWindowFromSnapshotAtIndexInstruction(index: index)
}

public func createClaudeRootDirectory() -> Instruction {
    CreateClaudeRootDirectoryInstruction()
}

public func createRegistryEntryInClaudeRootFor(
    processIdentifier: Int32,
    sessionId: String,
    workingDirectory: String,
    processStartDate: String
) -> Instruction {
    CreateRegistryEntryInClaudeRootInstruction(
        processIdentifier: processIdentifier,
        sessionId: sessionId,
        workingDirectory: workingDirectory,
        processStartDate: processStartDate
    )
}

public func createSessionEnvironmentDirectoryInClaudeRootFor(sessionId: String) -> Instruction {
    CreateSessionEnvironmentDirectoryInClaudeRootInstruction(sessionId: sessionId)
}

public func createTranscriptInClaudeRootFor(sessionId: String, inWorkingDirectory workingDirectory: String) -> Instruction {
    CreateTranscriptInClaudeRootInstruction(sessionId: sessionId, workingDirectory: workingDirectory)
}

public func configureProcessTreeDescendantsOf(
    shellProcessId: Int32,
    to descendantProcessIds: [Int32]
) -> Instruction {
    ConfigureProcessTreeDescendantsInstruction(shellProcessId: shellProcessId, descendantProcessIds: descendantProcessIds)
}

public func configureProcessStartDateFor(processId: Int32, to date: Date) -> Instruction {
    ConfigureProcessStartDateInstruction(processId: processId, date: date)
}

public func readClaudeSessionBelowShellProcessId(
    _ shellProcessId: Int32,
    workingDirectory: String
) -> Instruction {
    ReadClaudeSessionBelowShellProcessIdInstruction(shellProcessId: shellProcessId, workingDirectory: workingDirectory)
}

public func expectLastClaudeSessionIdEqual(_ sessionId: String) -> Instruction {
    AssertLastClaudeSessionIdInstruction(sessionId: sessionId)
}

public func expectLastClaudeSessionWorkingDirectoryEqual(_ workingDirectory: String) -> Instruction {
    AssertLastClaudeSessionWorkingDirectoryInstruction(workingDirectory: workingDirectory)
}

public func expectLastClaudeSessionIsNil() -> Instruction {
    AssertLastClaudeSessionIsNilInstruction()
}

public func expectLastClaudeSessionWithTranscript() -> Instruction {
    AssertLastClaudeSessionHasTranscriptInstruction(expected: true)
}

public func expectLastClaudeSessionWithoutTranscript() -> Instruction {
    AssertLastClaudeSessionHasTranscriptInstruction(expected: false)
}

// MARK: - Codex Session Reader

public func createCodexRootDirectory() -> Instruction {
    CreateCodexRootDirectoryInstruction()
}

public func createCodexTranscriptWithSessionId(
    _ sessionId: UUID,
    workingDirectory: String,
    startDate: Date,
    source: String,
    originator: String? = nil
) -> Instruction {
    CreateCodexTranscriptInstruction(
        sessionId: sessionId,
        workingDirectory: workingDirectory,
        startDate: startDate,
        source: source,
        originator: originator
    )
}

public func overwriteCodexTranscriptAtFileIndex(_ index: Int, withNewFile sessionId: UUID, workingDirectory: String, startDate: Date, source: String, originator: String?) -> Instruction {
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
) -> Instruction {
    ConfigureCodexProcessTreeDescendantsInstruction(
        shellProcessId: shellProcessId,
        descendantProcessIds: descendantProcessIds
    )
}

public func configureCodexProcessArgumentsFor(
    processId: Int32,
    to arguments: [String]
) -> Instruction {
    ConfigureCodexProcessArgumentsInstruction(processId: processId, arguments: arguments)
}

public func configureCodexProcessOpenFilePathsFor(
    processId: Int32,
    to paths: [String]
) -> Instruction {
    ConfigureCodexProcessOpenFilePathsInstruction(processId: processId, paths: paths)
}

public func configureCodexProcessOpenFilePathsFor(
    processId: Int32,
    toTranscriptIndices indices: [Int]
) -> Instruction {
    ConfigureCodexProcessOpenFilePathsByTranscriptIndexInstruction(processId: processId, indices: indices)
}

public func configureCodexProcessStartDateFor(processId: Int32, to date: Date) -> Instruction {
    ConfigureCodexProcessStartDateInstruction(processId: processId, date: date)
}

public func readCodexSessionBelowShellProcessId(
    _ shellProcessId: Int32,
    workingDirectory: String
) -> Instruction {
    ReadCodexSessionBelowShellProcessIdInstruction(
        shellProcessId: shellProcessId,
        workingDirectory: workingDirectory
    )
}

public func expectReadingCodexSessionBelowShellProcessIdIsNil(_ shellProcessId: Int32, workingDirectory: String) -> Instruction {
    AssertReadingCodexSessionIsNilInstruction(shellProcessId: shellProcessId, workingDirectory: workingDirectory)
}

public func readCodexSessionWithLiveProcessTreeBelowCurrentProcess(workingDirectory: String) -> Instruction {
    ReadCodexSessionWithLiveProcessTreeInstruction(workingDirectory: workingDirectory)
}

public func expectLastCodexSessionIsNil() -> Instruction {
    AssertLastCodexSessionIsNilInstruction()
}

public func expectLastCodexSessionIdEqual(_ sessionId: UUID) -> Instruction {
    AssertLastCodexSessionIdInstruction(sessionId: sessionId)
}

public func expectLastCodexSessionWorkingDirectoryEqual(_ workingDirectory: String) -> Instruction {
    AssertLastCodexSessionWorkingDirectoryInstruction(workingDirectory: workingDirectory)
}

public func expectLastCodexSessionTranscriptPathEqual(_ transcriptPath: String) -> Instruction {
    AssertLastCodexSessionTranscriptPathInstruction(transcriptPath: transcriptPath)
}

public func expectLastCodexSessionTranscriptPathEqualTranscriptAtIndex(_ index: Int) -> Instruction {
    AssertLastCodexSessionTranscriptPathEqualTranscriptAtIndexInstruction(index: index)
}

public func expectCodexSessionHasTranscript() -> Instruction {
    AssertCodexSessionHasTranscriptInstruction()
}

public func expectCodexReaderHasTranscriptForLastSession() -> Instruction {
    AssertCodexReaderHasTranscriptInstruction()
}

public func expectCodexReaderDoesNotHaveTranscriptForLastSession() -> Instruction {
    AssertCodexReaderDoesNotHaveTranscriptInstruction()
}

public func mutateLastCodexTranscriptAsSubagentForkedFromSessionAtIndex(_ index: Int) -> Instruction {
    MutateLastCodexTranscriptAsSubagentInstruction(parentSessionIndex: index)
}

public func overwriteCodexTranscriptFileAtIndex(_ index: Int) -> Instruction {
    OverwriteCodexTranscriptFileInstruction(fileIndex: index)
}

public func expectLiveProcessTreeReaderHasNonEmptyArgumentsForCurrentProcess() -> Instruction {
    AssertLiveProcessTreeReaderArgumentsInstruction()
}

public func expectLiveProcessTreeReaderHasOpenFileMatchingLastCodexTranscript() -> Instruction {
    AssertLiveProcessTreeReaderOpenFilesInstruction()
}

public func openLastCodexTranscriptFileForReading() -> Instruction {
    OpenLastCodexTranscriptFileInstruction()
}

public func closeOpenedCodexTranscriptFile() -> Instruction {
    CloseOpenedCodexTranscriptFileInstruction()
}

public func loadSessions() -> Instruction {
    LoadSessionsInstruction()
}

public func loadMoreSessions() -> Instruction {
    LoadMoreSessionsInstruction()
}

public func selectSessionAtIndex(_ index: Int) -> Instruction {
    SelectSessionInstruction(index: index)
}

public func restoreSelectedSession() -> Instruction {
    RestoreSelectedSessionInstruction()
}

public func loadWindowSnapshots() -> Instruction {
    LoadWindowSnapshotsInstruction()
}

public func selectWindowSnapshotAtIndex(_ index: Int) -> Instruction {
    SelectWindowSnapshotInstruction(index: index)
}

public func restoreSelectedWindowSnapshot() -> Instruction {
    RestoreSelectedWindowSnapshotInstruction()
}

public func expectSessionBrowserRowCount(_ expected: Int) -> Instruction {
    AssertSessionBrowserRowCountInstruction(expected: expected)
}

public func expectSessionBrowserRowNames(_ names: [String]) -> Instruction {
    AssertSessionBrowserRowNamesInstruction(names: names)
}

public func expectSessionBrowserRowAgentDisplayNames(_ names: [String]) -> Instruction {
    AssertSessionBrowserRowAgentDisplayNamesInstruction(names: names)
}

public func expectSessionBrowserCanLoadMoreSessions() -> Instruction {
    AssertSessionBrowserCanLoadMoreSessionsInstruction(expected: true)
}

public func expectSessionBrowserCannotLoadMoreSessions() -> Instruction {
    AssertSessionBrowserCanLoadMoreSessionsInstruction(expected: false)
}

public func expectSessionBrowserRowsHaveDistinctTabSnapshotIdCount(_ expected: Int) -> Instruction {
    AssertSessionBrowserRowsDistinctTabSnapshotIdsInstruction(expected: expected)
}

// MARK: - Shortcut Bindings

public func setShortcutActionBinding(_ action: String, key: String, modifiers: [String]) -> Instruction {
    SetShortcutActionBindingInstruction(action: action, key: key, modifiers: modifiers)
}

public func clearShortcutActionBinding(_ action: String) -> Instruction {
    ClearShortcutActionBindingInstruction(action: action)
}

public func resetShortcutActionToDefault(_ action: String) -> Instruction {
    ResetShortcutActionToDefaultInstruction(action: action)
}

public func expectShortcutActionBinding(_ action: String, key: String, modifiers: [String]) -> Instruction {
    AssertShortcutActionBindingInstruction(action: action, key: key, modifiers: modifiers, expectNil: false, expectDefault: false)
}

public func expectShortcutActionBindingIsDefault(_ action: String) -> Instruction {
    AssertShortcutActionBindingInstruction(action: action, expectDefault: true)
}

public func expectShortcutActionBindingIsNil(_ action: String) -> Instruction {
    AssertShortcutActionBindingInstruction(action: action, expectNil: true)
}

public func expectActionMatchingEvent(characters: String, modifiers: [String], expectedAction: String?) -> Instruction {
    AssertActionMatchingEventInstruction(characters: characters, modifiers: modifiers, expectedAction: expectedAction)
}

public func expectActionBoundToKey(key: String, modifiers: [String], expectedAction: String?, excluding excludingAction: String) -> Instruction {
    AssertActionBoundToKeyInstruction(key: key, modifiers: modifiers, expectedAction: expectedAction, excludingAction: excludingAction)
}

public func setUIFontPreferenceOverride(name: String, size: Double) -> Instruction {
    SetUIFontPreferenceOverrideInstruction(name: name, size: size)
}

public func clearUIFontPreferenceOverride() -> Instruction {
    ClearUIFontPreferenceOverrideInstruction()
}

public func expectUIFontPreferenceOverrideIsNil() -> Instruction {
    AssertUIFontPreferenceOverrideInstruction(expectNil: true)
}

public func expectUIFontPreferenceOverride(name: String, size: Double) -> Instruction {
    AssertUIFontPreferenceOverrideInstruction(expectedName: name, expectedSize: size)
}

// MARK: - Standalone Terminal View

public func createStandaloneTerminalView() -> Instruction {
    CreateStandaloneTerminalViewInstruction()
}

public func feedStandaloneTerminalViewWithText(_ text: String) -> Instruction {
    FeedStandaloneTerminalViewWithBytesInstruction(bytes: Array(text.utf8))
}

public func selectAllInStandaloneTerminalView() -> Instruction {
    SelectAllInStandaloneTerminalViewInstruction()
}

public func expectStandaloneTerminalViewHasActiveSelection() -> Instruction {
    AssertStandaloneTerminalViewHasActiveSelectionInstruction()
}

public func expectStandaloneTerminalViewHasNoActiveSelection() -> Instruction {
    AssertStandaloneTerminalViewHasNoActiveSelectionInstruction()
}

public func openNewSearchSessionOnStandaloneTerminalView() -> Instruction {
    CreateTerminalSearchSessionOnStandaloneTerminalViewInstruction()
}

public func resumeSearchSessionWithTermOnStandaloneTerminalView(_ term: String) -> Instruction {
    ResumeTerminalSearchSessionWithTermInstruction(term: term)
}

public func searchLookFor(_ term: String) -> Instruction {
    SearchLookForInstruction(term: term)
}

public func searchNext() -> Instruction {
    SearchNextInstruction()
}

public func searchPrevious() -> Instruction {
    SearchPreviousInstruction()
}

public func searchEnd() -> Instruction {
    SearchEndInstruction()
}

public func expectSearchIndexIs(_ index: Int, totalMatches total: Int) -> Instruction {
    AssertSearchSummaryInstruction(index: index, total: total)
}

public func expectStandaloneTerminalViewSelectionEquals(_ text: String) -> Instruction {
    AssertStandaloneTerminalViewSelectionEqualsInstruction(text: text)
}

// MARK: - Sidebar Drag Reorder

public func createSidebarWithRowCount(_ count: Int) -> Instruction {
    CreateSidebarControllerInstruction(rowCount: count)
}

public func createDraggingInfoForSidebarRowAtIndex(_ index: Int) -> Instruction {
    CreateSidebarDraggingInfoInstruction(sourceRowIndex: index)
}

public func acceptSidebarDropAboveRow(_ row: Int) -> Instruction {
    AcceptSidebarDropInstruction(targetRowIndex: row, dropAbove: true)
}

public func acceptSidebarDropOnRow(_ row: Int) -> Instruction {
    AcceptSidebarDropInstruction(targetRowIndex: row, dropAbove: false)
}

public func validateSidebarDropAboveRow(_ row: Int) -> Instruction {
    ValidateSidebarDropInstruction(targetRowIndex: row, dropAbove: true)
}

public func validateSidebarDropOnRow(_ row: Int) -> Instruction {
    ValidateSidebarDropInstruction(targetRowIndex: row, dropAbove: false)
}

public func expectSidebarRowMovedFromTo(_ fromIndex: Int, _ toIndex: Int) -> Instruction {
    AssertSidebarRowMovedInstruction(fromIndex: fromIndex, toIndex: toIndex)
}

public func expectSidebarRowMovedCallbackNotCalled() -> Instruction {
    AssertSidebarRowMovedCallbackNotCalledInstruction()
}

public func createEmptySidebarDraggingInfo() -> Instruction {
    CreateEmptySidebarDraggingInfoInstruction()
}

public func expectSidebarDropValidationReturnsMove() -> Instruction {
    AssertSidebarDropValidationReturnsMoveInstruction()
}

// MARK: - Settings View Controller

public func createSettingsViewController(tabName: String) -> Instruction {
    CreateSettingsViewControllerInstruction(tabName: tabName)
}

public func attachSettingsViewControllerToWindow() -> Instruction {
    AttachSettingsViewControllerToWindowInstruction()
}

public func expectSettingsViewHeightGreaterThan(_ minimumHeight: Double) -> Instruction {
    AssertSettingsViewHeightInstruction(minimumHeight: minimumHeight)
}

public func expectSettingsResetButtonIsHitTestable() -> Instruction {
    AssertSettingsResetButtonIsHitTestableInstruction()
}

// MARK: - Shift Return Tests

public func createProcessTerminalView() -> Instruction {
    CreateProcessTerminalViewInstruction()
}

public func startProcessInTerminalView() -> Instruction {
    StartProcessInTerminalViewInstruction()
}

public func waitForProcessReadiness() -> Instruction {
    WaitForProcessReadinessInstruction()
}

public func sendShiftReturnToProcess() -> Instruction {
    SendShiftReturnToProcessInstruction()
}

public func expectProcessReceivedBytes(_ bytes: [Int]) -> Instruction {
    AssertProcessReceivedBytesInstruction(expectedBytes: bytes.map(UInt8.init))
}

public func expectTerminalEnvironmentVariablesCorrect() -> Instruction {
    AssertTerminalEnvironmentVariablesInstruction()
}

public func feedTerminalWithKittyEnableSequence() -> Instruction {
    FeedTerminalWithKittyEnableSequenceInstruction()
}

public func sendShiftReturnToTerminalAndStoreResult() -> Instruction {
    SendShiftReturnToTerminalAndStoreResultInstruction()
}

public func expectLastShiftReturnWasNotHandled() -> Instruction {
    AssertLastShiftReturnWasNotHandledInstruction()
}

public func assertShiftReturnNotPressedWithReturnAlone() -> Instruction {
    AssertShiftReturnNotPressedWithReturnAloneInstruction()
}

public func assertShiftReturnPressedWithReturnShiftAndCapsLock() -> Instruction {
    AssertShiftReturnPressedWithReturnShiftAndCapsLockInstruction()
}

public func assertShiftReturnNotPressedWithReturnShiftAndCommand() -> Instruction {
    AssertShiftReturnNotPressedWithReturnShiftAndCommandInstruction()
}

public func assertShiftReturnNotPressedWithReturnShiftAndOption() -> Instruction {
    AssertShiftReturnNotPressedWithReturnShiftAndOptionInstruction()
}

public func assertShiftReturnNotPressedWithReturnShiftAndControl() -> Instruction {
    AssertShiftReturnNotPressedWithReturnShiftAndControlInstruction()
}

public func assertShiftOnAKeyNotPressed() -> Instruction {
    AssertShiftOnAKeyNotPressedInstruction()
}

public func createWindowWithTerminalView() -> Instruction {
    CreateWindowWithTerminalViewInstruction()
}

public func addTextFieldToWindowAndMakeFirstResponder() -> Instruction {
    AddTextFieldToWindowAndMakeFirstResponderInstruction()
}

public func expectFocusedTerminalViewFoundInWindow() -> Instruction {
    AssertFocusedTerminalViewFoundInWindowInstruction()
}

public func expectFocusedTerminalViewNotFoundInWindow() -> Instruction {
    AssertFocusedTerminalViewNotFoundInWindowInstruction()
}
