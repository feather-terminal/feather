import Foundation
import AppKit
import Carbon.HIToolbox
import Darwin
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
@testable import Terminal
import InstructionInput
@testable import Settings
import SwiftTerm

private struct ReceivedInputHelper {
    private let directory: URL
    private let readyPath: String
    private let outputPath: String
    private let recordedByteCount: Int

    init(recordedByteCount: Int) throws {
        directory = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("feather-terminal-input-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        readyPath = directory.appendingPathComponent("ready").path
        outputPath = directory.appendingPathComponent("input").path
        self.recordedByteCount = recordedByteCount
    }

    private static let putThePseudoTerminalInRawModeSoEveryByteArrivesUnchanged = "stty raw -echo"

    var recordingCommand: String {
        "\(Self.putThePseudoTerminalInRawModeSoEveryByteArrivesUnchanged); "
            + "touch '\(readyPath)'; head -c \(recordedByteCount) > '\(outputPath)'"
    }

    func waitUntilReady() throws {
        try waitForFile(atPath: readyPath)
    }

    func bytes() throws -> [UInt8] {
        try waitForFile(atPath: outputPath, minimumSize: recordedByteCount)
        return [UInt8](try Data(contentsOf: URL(fileURLWithPath: outputPath)))
    }

    private func waitForFile(atPath path: String, minimumSize: Int = 0) throws {
        for _ in 0..<200 {
            let attributes = try? FileManager.default.attributesOfItem(atPath: path)
            if let size = attributes?[.size] as? Int, size >= minimumSize {
                return
            }
            Thread.sleep(forTimeInterval: 0.025)
        }
        throw ExecutionError("timeout waiting for file at \(path)")
    }
}

private final class TestProcessTreeReader: ProcessTreeReading {
    var descendantsByProcessIdentifier: [Int32: [Int32]] = [:]
    var startDateByProcessIdentifier: [Int32: Date] = [:]
    var argumentsByProcessIdentifier: [Int32: [String]] = [:]
    var openFilePathsByProcessIdentifier: [Int32: [String]] = [:]

    func descendantProcessIdentifiers(of processIdentifier: Int32) -> [Int32] {
        descendantsByProcessIdentifier[processIdentifier] ?? []
    }

    func arguments(ofProcessIdentifier processIdentifier: Int32) -> [String] {
        argumentsByProcessIdentifier[processIdentifier] ?? []
    }

    func openFilePaths(ofProcessIdentifier processIdentifier: Int32) -> [String] {
        openFilePathsByProcessIdentifier[processIdentifier] ?? []
    }

    func startDate(ofProcessIdentifier processIdentifier: Int32) -> Date? {
        startDateByProcessIdentifier[processIdentifier]
    }
}

private final class InstrumentedStore: SnapshotStoring {
    private let underlyingStore: SnapshotStore
    var refusesWrites = false

    init(store: SnapshotStore) {
        self.underlyingStore = store
    }

    func listWindowSnapshots() -> [SnapshotReference] {
        underlyingStore.listWindowSnapshots()
    }

    func listTabSnapshots() -> [SnapshotReference] {
        underlyingStore.listTabSnapshots()
    }

    func readWindowSnapshot(id: UUID) throws -> WindowSnapshot {
        try underlyingStore.readWindowSnapshot(id: id)
    }

    func readTabSnapshot(id: UUID) throws -> TabSnapshot {
        try underlyingStore.readTabSnapshot(id: id)
    }

    func readWindowSnapshot(at reference: SnapshotReference) throws -> WindowSnapshot {
        try underlyingStore.readWindowSnapshot(at: reference)
    }

    func writeWindowSnapshot(_ snapshot: WindowSnapshot) throws {
        guard !refusesWrites else { throw ExecutionError("store refuses writes") }
        try underlyingStore.writeWindowSnapshot(snapshot)
    }

    func writeTabSnapshot(_ snapshot: TabSnapshot) throws {
        guard !refusesWrites else { throw ExecutionError("store refuses writes") }
        try underlyingStore.writeTabSnapshot(snapshot)
    }

    func deleteSnapshot(at reference: SnapshotReference) throws {
        try underlyingStore.deleteSnapshot(at: reference)
    }

    func removeEmptyTabDirectories() {
        underlyingStore.removeEmptyTabDirectories()
    }
}

public final class ExecutionContext {
    public static let homeDirectory = "/Users/tester"
    public static let startDate = Date(timeIntervalSince1970: 1_790_164_800)

    private let clock: TestClock
    private let confirmationPresenter: AnsweringConfirmationPresenter
    private var store: SnapshotStoring!
    private var instrumentedStore: InstrumentedStore!
    private var workspace: Workspace!
    private let recordingNotifier: RecordingAttentionNotifier
    private let claudeSessionReader: FakeClaudeSessionReader
    private let codexSessionReader: FakeCodexSessionReader
    private var tabRestorer: TabRestorer!
    private let snapshotRootDirectory: URL
    private var timeZoneOffsetSeconds = 0

    private var sessionsBySpawnName: [String: FakeTerminalSession] = [:]
    private var tabIdsBySpawnName: [String: UUID] = [:]
    private var lastQuitDecision: Bool?
    private var isApplicationFocused = true
    private var sidebarRows: [SidebarRowState] = []
    private var lastTabSnapshotId: UUID?
    private var lastWindowSnapshotId: UUID?
    private var claudeRootDirectory: URL?
    private var claudeProcessTreeReader: TestProcessTreeReader?
    private var lastClaudeSession: ClaudeSession?
    private var codexRootDirectory: URL?
    private var codexProcessTreeReader: TestProcessTreeReader?
    private var writtenCodexTranscripts: [URL] = []
    private var lastCodexSession: CodexSession?
    private var standaloneTerminalView: FeatherTerminalView?
    private var currentTerminalSearchSession: TerminalSearch?
    private var lastTerminalSearchResult: TerminalSearchSummary?
    private var sidebarViewController: SidebarViewController?
    private let workspaceSidebarViewController = SidebarViewController()
    private lazy var workspaceSidebarWindow: NSWindow = {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 250, height: 400),
            styleMask: [.titled],
            backing: .buffered,
            defer: false
        )
        window.contentViewController = workspaceSidebarViewController
        return window
    }()
    private lazy var workspaceSidebarTableView: NSTableView = {
        _ = workspaceSidebarWindow
        return firstTableView(under: workspaceSidebarViewController.view) ?? NSTableView()
    }()
    private var sidebarTableView: NSTableView?
    private var sidebarRowMovedCapture: (from: Int, to: Int)?
    private var lastSidebarDraggingInfo: NSDraggingInfo?
    private var lastSidebarDropValidationResult: NSDragOperation?
    private var settingsViewController: NSViewController?
    private var settingsWindow: NSWindow?
    private var processTerminalView: FeatherTerminalView?
    private let terminalCallbackThreadRecorder = TerminalCallbackThreadRecorder()
    private var processTreeTestView: FeatherTerminalView?
    private var processTreeTestChildPid: pid_t?
    private var testWindow: NSWindow?
    private var lastShiftReturnHandled: Bool?
    private var receivedInputHelper: ReceivedInputHelper?
    private var isASheetOnScreen = false
    private var shortcutActionDispatcher: ShortcutActionDispatcher?
    private var shortcutActionRunCounts: [ShortcutAction: Int] = [:]
    private var currentEvent: NSEvent?
    private var syntheticEventTimestampCounter: Int = 0
    private var workWaitingOnTheMenuBarGracePeriod: [() -> Void] = []
    private let offMainThreadSidebarRenders = OffMainThreadRenderCounter()
    private var emittedTerminalCorpus: EmittedTerminalCorpus?
    private var corpusEmittingTerminalSessionFactory: CorpusEmittingTerminalSessionFactory?

    public init() {
        let testOutputDirectory = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("feather-dsl-tests")
        self.snapshotRootDirectory = testOutputDirectory.appendingPathComponent("scratch/\(UUID().uuidString)")
        try? FileManager.default.removeItem(at: snapshotRootDirectory)
        try? FileManager.default.createDirectory(at: snapshotRootDirectory, withIntermediateDirectories: true)
        clock = TestClock(startingAt: Self.startDate)
        confirmationPresenter = AnsweringConfirmationPresenter()
        recordingNotifier = RecordingAttentionNotifier()
        claudeSessionReader = FakeClaudeSessionReader()
        codexSessionReader = FakeCodexSessionReader()
    }

    public func setTimeZoneOffsetSeconds(_ seconds: Int) {
        timeZoneOffsetSeconds = seconds
    }

    public func startApplication() {
        startApplication(terminalSessionFactory: FakeTerminalSessionFactory())
    }

    public func startApplicationWithRealTerminalPipelines() throws {
        let corpus = try EmittedTerminalCorpus()
        emittedTerminalCorpus = corpus
        let factory = CorpusEmittingTerminalSessionFactory(corpus: corpus)
        corpusEmittingTerminalSessionFactory = factory
        startApplication(terminalSessionFactory: factory)
    }

    public func emitTerminalBytes(_ bytes: [UInt8], intoTabAt index: Int) throws {
        guard let factory = corpusEmittingTerminalSessionFactory else {
            throw ExecutionError("the workspace was not started with real terminal pipelines")
        }
        guard workspace.tabs.indices.contains(index) else { return }
        guard let session = workspace.tabs[index].session as? CorpusEmittingTerminalSession else {
            throw ExecutionError("tab at index \(index) is not backed by a real terminal pipeline")
        }
        guard session.isShellRunning else { return }
        do {
            try session.emit(bytes)
        } catch {
            factory.recordRefusal("\(error)")
            throw error
        }
    }

    public var everyTabHasParsedSomeOutput: Bool {
        let sessions = corpusEmittingTerminalSessionFactory?.madeSessions ?? []
        guard !sessions.isEmpty else { return false }
        return sessions.allSatisfy { $0.lastOutputAt != nil }
    }

    public var terminalCorpusRefusals: [String] {
        corpusEmittingTerminalSessionFactory?.refusals ?? []
    }

    public func assertEveryTerminalEmitterIsTheByteCopier() throws {
        let paths = emitterExecutablePathsInUse
        guard !paths.isEmpty else { throw ExecutionError("no terminal emitter was started") }
        let unexpected = paths.filter { $0 != TerminalCorpusLimits.emitterExecutablePath }
        guard unexpected.isEmpty else {
            throw ExecutionError(
                "terminal emitters ran \(unexpected) instead of \(TerminalCorpusLimits.emitterExecutablePath); "
                + "fuzzed bytes must never reach a process that interprets them"
            )
        }
    }

    public func assertEveryTerminalEmitterReadsOnlyAPipeInTheTemporaryDirectory() throws {
        let argumentLists = emitterArgumentsInUse
        guard !argumentLists.isEmpty else { throw ExecutionError("no terminal emitter was started") }
        for arguments in argumentLists {
            guard arguments.count == 1 else {
                throw ExecutionError("a terminal emitter was given \(arguments.count) arguments, expected one")
            }
            let path = arguments[0]
            guard path.hasPrefix(NSTemporaryDirectory()), path.hasSuffix(".fifo") else {
                throw ExecutionError("a terminal emitter was pointed at \(path), outside the scratch directory")
            }
        }
    }

    public func assertAnOversizedCorpusIsRefusedForTab(atIndex index: Int) throws {
        do {
            try emitDeliberatelyOversizedCorpusIntoTabAt(index)
        } catch {
            return
        }
        throw ExecutionError("a corpus larger than the cap was emitted instead of refused")
    }

    public var emitterExecutablePathsInUse: [String] {
        (corpusEmittingTerminalSessionFactory?.madeSessions ?? []).map(\.emitterExecutablePathUsed)
    }

    public var emitterArgumentsInUse: [[String]] {
        (corpusEmittingTerminalSessionFactory?.madeSessions ?? []).map(\.emitterArgumentsUsed)
    }

    public func emitDeliberatelyOversizedCorpusIntoTabAt(_ index: Int) throws {
        let oversized = [UInt8](repeating: 0x41, count: TerminalCorpusLimits.maximumCorpusByteCount + 1)
        try emitTerminalBytes(oversized, intoTabAt: index)
    }

    public func discardEmittedTerminalCorpora() {
        for session in corpusEmittingTerminalSessionFactory?.madeSessions ?? [] {
            session.terminate()
        }
        emittedTerminalCorpus?.removeEverythingWritten()
    }

    private func startApplication(terminalSessionFactory: any TerminalSessionFactory) {
        let identifierGenerator = SequentialIdentifierGenerator()
        let baseStore = SnapshotStore(rootDirectory: snapshotRootDirectory, timeZone: TimeZone(secondsFromGMT: timeZoneOffsetSeconds)!)
        instrumentedStore = InstrumentedStore(store: baseStore)
        store = instrumentedStore

        let tabController = TabController(
            terminalSessionFactory: terminalSessionFactory,
            identifierGenerator: identifierGenerator,
            clock: clock,
            fallbackDirectory: Self.homeDirectory
        )
        let agentSessionReader = AgentSessionReader(
            claudeSessionReader: claudeSessionReader,
            codexSessionReader: codexSessionReader
        )
        tabRestorer = TabRestorer(tabController: tabController, store: store, agentSessionReader: agentSessionReader)
        workspace = Workspace(
            tabController: tabController,
            attentionMonitor: AttentionMonitor(tabController: tabController, clock: clock),
            notifier: recordingNotifier,
            confirmationPresenter: confirmationPresenter,
            failurePresenter: confirmationPresenter,
            store: store,
            snapshotRecorder: SnapshotRecorder(
                store: store,
                clock: clock,
                identifierGenerator: identifierGenerator,
                agentSessionReader: agentSessionReader
            ),
            snapshotCollector: SnapshotCollector(store: store, clock: clock),
            backgroundRunner: ImmediateBackgroundRunner(),
            snapshotBrowserPresenter: SnapshotBrowserPresenter(
                store: store, restorer: tabRestorer, failurePresenter: confirmationPresenter
            ),
            sessionBrowserPresenter: SessionBrowserPresenter(
                store: store, restorer: tabRestorer, failurePresenter: confirmationPresenter
            ),
            clock: clock
        )
        workspace.isApplicationFocused = { [weak self] in self?.isApplicationFocused ?? false }
        workspace.onSidebarChanged = { [weak self] rows in
            guard Thread.isMainThread else {
                self?.offMainThreadSidebarRenders.recordOneRender()
                return
            }
            self?.sidebarRows = rows
            self?.renderRowsInTheRealSidebarSoAppKitEnforcesTheMainThread(rows)
        }
        workspace.start()
    }

    private func renderRowsInTheRealSidebarSoAppKitEnforcesTheMainThread(_ rows: [SidebarRowState]) {
        workspaceSidebarViewController.render(rows)
        realizeSidebarRowViewsSoTheAutoLayoutEngineIsLive(rowCount: rows.count)
    }

    private func realizeSidebarRowViewsSoTheAutoLayoutEngineIsLive(rowCount: Int) {
        let tableView = workspaceSidebarTableView
        for row in 0..<rowCount {
            _ = tableView.rowView(atRow: row, makeIfNecessary: true)
            _ = tableView.view(atColumn: 0, row: row, makeIfNecessary: true)
        }
        tableView.layoutSubtreeIfNeeded()
    }

    public struct FuzzObservableState: Hashable, Sendable {
        public let tabCount: Int
        public let activeIndex: Int
        public let isApplicationFocused: Bool
        public let pendingConfirmationCount: Int
        public let postedNotificationCount: Int
        public let flaggedTabCount: Int
    }

    public var fuzzObservableState: FuzzObservableState {
        let rows = workspace.sidebarRows
        return FuzzObservableState(
            tabCount: rows.count,
            activeIndex: rows.firstIndex(where: \.isSelected) ?? -1,
            isApplicationFocused: isApplicationFocused,
            pendingConfirmationCount: confirmationPresenter.pendingConfirmationCount,
            postedNotificationCount: recordingNotifier.postedNotifications.count,
            flaggedTabCount: rows.filter(\.needsAttention).count
        )
    }

    public func focusApplication() {
        setApplicationFocused(true)
    }

    public func checkWorkspaceInvariants() throws {
        let offMainRenderCount = offMainThreadSidebarRenders.renderCount
        guard offMainRenderCount == 0 else {
            throw ExecutionError(
                "the sidebar was asked to render \(offMainRenderCount) time(s) off the main thread, "
                + "which corrupts the Auto Layout engine and aborts the process"
            )
        }
        let currentRows = workspace.sidebarRows
        guard sidebarRows == currentRows else {
            throw ExecutionError(
                "the sidebar was last rendered with \(sidebarRows.map(\.title)) "
                + "but the workspace now holds \(currentRows.map(\.title))"
            )
        }
        let selectedRowCount = currentRows.filter(\.isSelected).count
        guard selectedRowCount == (currentRows.isEmpty ? 0 : 1) else {
            throw ExecutionError("\(selectedRowCount) sidebar rows are selected across \(currentRows.count) tabs")
        }
        let distinctTabIdentifiers = Set(currentRows.map(\.tabId))
        guard distinctTabIdentifiers.count == currentRows.count else {
            throw ExecutionError("the sidebar lists the same tab more than once")
        }
    }

    public func openTab() {
        workspace.openTab()
        if let tab = workspace.tabs.last, let session = tab.session as? FakeTerminalSession {
            sessionsBySpawnName[tab.title] = session
            tabIdsBySpawnName[tab.title] = tab.id
        }
    }

    public func setWorkingDirectory(ofTabAt index: Int, to directory: String) throws {
        try session(ofTabAt: index).workingDirectory = directory
    }

    public func activateTab(atIndex index: Int) throws {
        guard workspace.tabs.indices.contains(index) else {
            throw ExecutionError("no tab at index \(index) (there are \(workspace.tabs.count) open tabs)")
        }
        workspace.activateTab(at: index)
    }

    public func renameTab(atIndex index: Int, to title: String) throws {
        let tab = try tab(atIndex: index)
        let previousTabSnapshotCount = store.listTabSnapshots().count
        let previousWindowSnapshotCount = store.listWindowSnapshots().count

        workspace.renameTab(tab, to: title)
        tabIdsBySpawnName[title] = tab.id

        let currentTabSnapshotCount = store.listTabSnapshots().count
        let currentWindowSnapshotCount = store.listWindowSnapshots().count

        if currentTabSnapshotCount > previousTabSnapshotCount, let tabSnapshot = store.listTabSnapshots().last {
            lastTabSnapshotId = tabSnapshot.id
        }
        if currentWindowSnapshotCount > previousWindowSnapshotCount, let windowSnapshot = store.listWindowSnapshots().last {
            lastWindowSnapshotId = windowSnapshot.id
        }
    }

    public func answerOpenConfirmation(accept: Bool) throws {
        let previousTabSnapshotCount = store.listTabSnapshots().count
        let previousWindowSnapshotCount = store.listWindowSnapshots().count

        try confirmationPresenter.answerOldestPendingConfirmation(accept: accept)

        let currentTabSnapshotCount = store.listTabSnapshots().count
        let currentWindowSnapshotCount = store.listWindowSnapshots().count

        if currentTabSnapshotCount > previousTabSnapshotCount, let tabSnapshot = store.listTabSnapshots().last {
            lastTabSnapshotId = tabSnapshot.id
        }
        if currentWindowSnapshotCount > previousWindowSnapshotCount, let windowSnapshot = store.listWindowSnapshots().last {
            lastWindowSnapshotId = windowSnapshot.id
        }
    }

    public func closeTab(atIndex index: Int) throws {
        workspace.requestClose(of: try tab(atIndex: index))
    }

    public func saveAndRestoreTabWithClaudeSession(atIndex index: Int, sessionId: String, workingDirectory: String, hasTranscript: Bool) throws {
        try setTabShellProcessIdentifier(atIndex: index, to: 4242)
        try injectClaudeSessionForTab(atIndex: index, sessionId: sessionId, workingDirectory: workingDirectory, hasTranscript: hasTranscript)
        workspace.requestClose(of: try tab(atIndex: index))
        try confirmationPresenter.answerOldestPendingConfirmation(accept: true)
        openTab()
        let snapshots = store.listTabSnapshots()
        guard !snapshots.isEmpty else {
            throw ExecutionError("no tab snapshots created when closing tab")
        }
        try tabRestorer.restoreTab(tabSnapshotId: snapshots[0].id)
    }

    public func requestQuit() {
        workspace.requestQuit { [weak self] decision in self?.lastQuitDecision = decision }
    }

    public func terminateAllTabsImmediately() {
        workspace.terminateAllTabsImmediately()
    }

    public func moveTab(fromIndex: Int, toIndex: Int) {
        workspace.moveTab(fromIndex: fromIndex, toIndex: toIndex)
    }

    public func setTabForegroundCommandRunning(atIndex index: Int, to value: Bool) throws {
        try session(ofTabAt: index).isForegroundCommandRunning = value
    }

    public func setTabLastOutputTimeRelativeToStart(atIndex index: Int, offset: TimeInterval) throws {
        try session(ofTabAt: index).lastOutputAt = Self.startDate.addingTimeInterval(offset)
    }

    public func setTabLastOutputTimeToNow(atIndex index: Int) throws {
        try session(ofTabAt: index).lastOutputAt = clock.now()
    }

    public func setTabLastOutputTimeOffsetFromNow(atIndex index: Int, offset: TimeInterval) throws {
        try session(ofTabAt: index).lastOutputAt = clock.now().addingTimeInterval(offset)
    }

    public func setTabShellProcessIdentifier(atIndex index: Int, to identifier: Int32) throws {
        try session(ofTabAt: index).shellProcessIdentifier = identifier
    }

    public func triggerTabBell(atIndex index: Int) throws {
        try session(ofTabAt: index).onBell?()
    }

    public func triggerTabNotify(atIndex index: Int, message: String) throws {
        try session(ofTabAt: index).onNotify?(message)
    }

    public func typeSessionEndingCommandInTab(atIndex index: Int) throws {
        try session(ofTabAt: index).onSessionEndingCommandTyped?()
    }

    public func setApplicationFocused(_ focused: Bool) {
        isApplicationFocused = focused
    }

    public func injectClaudeSessionForTab(atIndex index: Int, sessionId: String, workingDirectory: String, hasTranscript: Bool) throws {
        let shellProcessId = try session(ofTabAt: index).shellProcessIdentifier
        let session = ClaudeSession(sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: "/fake/\(sessionId).jsonl")
        claudeSessionReader.sessionsByShellProcessIdentifier[shellProcessId] = session
        if hasTranscript {
            claudeSessionReader.transcriptPathsThatExist.insert(session.transcriptPath)
        }
    }

    public func injectCodexSessionForTab(atIndex index: Int, sessionId: String, workingDirectory: String, transcriptPath: String?, hasTranscript: Bool) throws {
        let shellProcessId = try session(ofTabAt: index).shellProcessIdentifier
        let path = transcriptPath ?? "/fake/\(sessionId).jsonl"
        let session = CodexSession(sessionId: UUID(uuidString: sessionId)!, workingDirectory: workingDirectory, transcriptPath: path)
        codexSessionReader.sessionsByShellProcessIdentifier[shellProcessId] = session
        if hasTranscript {
            codexSessionReader.transcriptPathsThatExist.insert(session.transcriptPath)
        }
    }

    public func recordWindowSnapshot() {
        workspace.recordWindowSnapshot()
        if let tabSnapshot = store.listTabSnapshots().last {
            lastTabSnapshotId = tabSnapshot.id
        }
        if let windowSnapshot = store.listWindowSnapshots().last {
            lastWindowSnapshotId = windowSnapshot.id
        }
    }

    public func clearCodexTranscriptPaths() {
        codexSessionReader.transcriptPathsThatExist = []
    }

    public func clearClaudeTranscriptPaths() {
        claudeSessionReader.transcriptPathsThatExist = []
    }

    public func restoreTab(fromSnapshotId snapshotId: UUID) throws {
        _ = try tabRestorer.restoreTab(tabSnapshotId: snapshotId)
        if let tab = workspace.tabs.last, let session = tab.session as? FakeTerminalSession {
            sessionsBySpawnName[tab.title] = session
        }
    }

    public func restoreTabFromLastSnapshot() throws {
        guard let snapshotId = lastTabSnapshotId else {
            throw ExecutionError("no tab snapshot recorded")
        }
        _ = try tabRestorer.restoreTab(tabSnapshotId: snapshotId)
        if let tab = workspace.tabs.last, let session = tab.session as? FakeTerminalSession {
            sessionsBySpawnName[tab.title] = session
        }
    }

    public func restoreWindow(fromSnapshotId snapshotId: UUID) throws {
        try tabRestorer.restoreWindow(windowSnapshotId: snapshotId)
        for tab in workspace.tabs {
            if let session = tab.session as? FakeTerminalSession {
                sessionsBySpawnName[tab.title] = session
            }
        }
    }

    public func advanceClock(byCommandPollIntervals count: Int) {
        advanceClock(byTimeInterval: Tuning.commandPollInterval * Double(count))
    }

    public func advanceClock(byAttentionDebounces count: Int) {
        advanceClock(byTimeInterval: Tuning.attentionDebounce * Double(count))
    }

    public func advanceClock(byCommandNotifyThresholds count: Int) {
        advanceClock(byTimeInterval: Tuning.commandNotifyThreshold * Double(count))
    }

    public func advanceClock(byTimeInterval interval: TimeInterval) {
        recordingAnySnapshotTakenByAPollTickCrossedAlongTheWay {
            clock.advance(by: interval)
        }
    }

    private func recordingAnySnapshotTakenByAPollTickCrossedAlongTheWay(_ advance: () -> Void) {
        let previousTabSnapshotCount = store.listTabSnapshots().count
        let previousWindowSnapshotCount = store.listWindowSnapshots().count

        advance()

        if store.listTabSnapshots().count > previousTabSnapshotCount, let tabSnapshot = store.listTabSnapshots().last {
            lastTabSnapshotId = tabSnapshot.id
        }
        if store.listWindowSnapshots().count > previousWindowSnapshotCount,
           let windowSnapshot = store.listWindowSnapshots().last {
            lastWindowSnapshotId = windowSnapshot.id
        }
    }

    public func loadSessions() {
        workspace.sessionBrowserPresenter.loadSessions()
    }

    public func loadMoreSessions() {
        workspace.sessionBrowserPresenter.loadMoreSessions()
    }

    public func selectSession(atIndex index: Int) {
        workspace.sessionBrowserPresenter.selectSession(at: index)
    }

    public func restoreSelectedSession() {
        workspace.sessionBrowserPresenter.restoreSelectedSession()
    }

    public func loadWindowSnapshots() {
        workspace.snapshotBrowserPresenter.loadWindowSnapshots()
    }

    public func selectWindowSnapshot(atIndex index: Int) {
        workspace.snapshotBrowserPresenter.selectWindowSnapshot(at: index)
    }

    public func restoreSelectedWindowSnapshot() {
        workspace.snapshotBrowserPresenter.restoreSelectedWindow()
    }

    public func assertSidebarTitles(_ expected: [String]) throws {
        let actual = workspace.sidebarRows.map(\.title)
        guard actual == expected else {
            throw ExecutionError("expected sidebar titles \(expected) but got \(actual)")
        }
    }

    public func assertSidebarSelection(_ expected: [Bool]) throws {
        let actual = workspace.sidebarRows.map(\.isSelected)
        guard actual == expected else {
            throw ExecutionError("expected sidebar selection \(expected) but got \(actual)")
        }
    }

    public func assertWindowTitle(_ expected: String) throws {
        guard workspace.windowTitle == expected else {
            throw ExecutionError("expected window title \"\(expected)\" but got \"\(workspace.windowTitle)\"")
        }
    }

    public func assertTabCount(_ expected: Int) throws {
        guard workspace.tabCount == expected else {
            throw ExecutionError("expected \(expected) open tabs but got \(workspace.tabCount)")
        }
    }

    public func assertStartedDirectories(ofTabAt index: Int, equal expected: [String]) throws {
        let actual = try session(ofTabAt: index).startedDirectories
        guard actual == expected else {
            throw ExecutionError("expected started directories \(expected) but got \(actual)")
        }
    }

    private static var fixturesDirectory: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Fixtures")
    }

    private static func regularFileURLs(under directory: URL) -> [URL] {
        let enumerator = FileManager.default.enumerator(
            at: directory,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles]
        )
        return (enumerator?.allObjects as? [URL] ?? []).filter { url in
            (try? url.resourceValues(forKeys: [.isRegularFileKey]))?.isRegularFile == true
        }
    }

    private static func filePaths(under directory: URL) -> [String] {
        let urls = regularFileURLs(under: directory)
        let prefix = directory.standardizedFileURL.path + "/"
        return urls.map { $0.standardizedFileURL.path.replacingOccurrences(of: prefix, with: "") }.sorted()
    }

    private func snapshotFilePaths() -> [String] {
        Self.filePaths(under: snapshotRootDirectory)
    }

    public func assertMatchesFixture(scenario: String) throws {
        let fixtureDirectory = Self.fixturesDirectory.appendingPathComponent(scenario)
        if ProcessInfo.processInfo.environment["FEATHER_UPDATE_FIXTURES"] == "1" {
            try? FileManager.default.removeItem(at: fixtureDirectory)
            try? FileManager.default.createDirectory(
                at: fixtureDirectory.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try? FileManager.default.copyItem(at: snapshotRootDirectory, to: fixtureDirectory)
            return
        }

        let producedPaths = snapshotFilePaths()
        let expectedPaths = Self.filePaths(under: fixtureDirectory)
        guard producedPaths == expectedPaths else {
            throw ExecutionError("produced \(producedPaths) but the fixture holds \(expectedPaths)")
        }
        for path in producedPaths {
            let produced = FileManager.default.contents(
                atPath: snapshotRootDirectory.appendingPathComponent(path).path
            )
            let expected = FileManager.default.contents(
                atPath: fixtureDirectory.appendingPathComponent(path).path
            )
            guard produced == expected else {
                throw ExecutionError("\(path) does not match the fixture")
            }
        }
    }

    public func assertNoWindowSnapshotsExist() throws {
        guard store.listWindowSnapshots().isEmpty else {
            throw ExecutionError("expected no window snapshots but some exist")
        }
    }

    public func assertNoTabSnapshotsExist() throws {
        guard store.listTabSnapshots().isEmpty else {
            throw ExecutionError("expected no tab snapshots but some exist")
        }
    }

    public func assertQuitDecision(_ expected: Bool) throws {
        guard lastQuitDecision == expected else {
            throw ExecutionError("expected quit decision \(expected) but got \(String(describing: lastQuitDecision))")
        }
    }

    public func assertConfirmationPrompts(_ expected: [ConfirmationPromptExpectation]) throws {
        let actual = confirmationPresenter.prompts.map { ConfirmationPromptExpectation(message: $0.message, detail: $0.detail) }
        guard actual == expected else {
            throw ExecutionError("expected confirmation prompts \(expected) but got \(actual)")
        }
    }

    public func assertSessionNamed(_ name: String, isTerminated expected: Bool) throws {
        guard let session = sessionsBySpawnName[name] else {
            throw ExecutionError("no tab was ever named \"\(name)\"")
        }
        guard session.isTerminated == expected else {
            throw ExecutionError("expected tab \"\(name)\" isTerminated \(expected) but got \(session.isTerminated)")
        }
    }

    public func assertPostedNotifications(_ expected: [PostedNotification]) throws {
        let actual = recordingNotifier.postedNotifications.map { PostedNotification(title: $0.title, body: $0.body) }
        guard actual == expected else {
            throw ExecutionError("expected posted notifications \(expected) but got \(actual)")
        }
    }

    public func assertTabsAttention(_ expected: [Bool]) throws {
        let actual = sidebarRows.map(\.needsAttention)
        guard actual == expected else {
            throw ExecutionError("expected tabs attention \(expected) but got \(actual)")
        }
    }

    public func assertTabSentLinesAtIndex(_ index: Int, equal lines: [String]) throws {
        let actual = try session(ofTabAt: index).sentLines
        guard actual == lines else {
            throw ExecutionError("expected sentLines \(lines) but got \(actual)")
        }
    }

    public func assertLastTabSnapshotHasCodexSession(sessionId: String?, workingDirectory: String?, transcriptPath: String?) throws {
        let codexSession = Self.makeCodexSession(sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: transcriptPath)
        guard let snapshotId = lastTabSnapshotId else {
            throw ExecutionError("no tab snapshot recorded")
        }
        let snapshot = try store.readTabSnapshot(id: snapshotId)
        guard snapshot.codexSession == codexSession else {
            throw ExecutionError("expected codexSession \(String(describing: codexSession)) but got \(String(describing: snapshot.codexSession))")
        }
    }

    private static func makeCodexSession(sessionId: String?, workingDirectory: String?, transcriptPath: String?) -> CodexSession? {
        guard let sessionId, let workingDirectory, let transcriptPath else { return nil }
        return CodexSession(sessionId: UUID(uuidString: sessionId)!, workingDirectory: workingDirectory, transcriptPath: transcriptPath)
    }

    public func assertLastTabSnapshotClaudeSessionIsNil() throws {
        guard let snapshotId = lastTabSnapshotId else {
            throw ExecutionError("no tab snapshot recorded")
        }
        let snapshot = try store.readTabSnapshot(id: snapshotId)
        guard snapshot.claudeSession == nil else {
            throw ExecutionError("expected claudeSession nil but got \(String(describing: snapshot.claudeSession))")
        }
    }

    public func assertTabSnapshotsCodexSessions(_ expected: [CodexSessionExpectation?]) throws {
        let expectedSessions = expected.map { expectation in
            expectation.map { CodexSession(sessionId: UUID(uuidString: $0.sessionId)!, workingDirectory: $0.workingDirectory, transcriptPath: $0.transcriptPath) }
        }
        let snapshots = store.listTabSnapshots()
        var actual: [CodexSession?] = []
        for snapshot in snapshots {
            let read = try store.readTabSnapshot(id: snapshot.id)
            actual.append(read.codexSession)
        }
        guard actual == expectedSessions else {
            throw ExecutionError("expected codexSessions \(expectedSessions) but got \(actual)")
        }
    }

    public func assertTabAtIndexHasResumeCommandEqual(atIndex index: Int, to expected: String) throws {
        guard workspace.tabs.indices.contains(index) else {
            throw ExecutionError("no tab at index \(index)")
        }
        let tab = workspace.tabs[index]
        guard let resumeAgentSession = tab.resumableAgentSession else {
            throw ExecutionError("tab at index \(index) has no resumableAgentSession")
        }
        let actual = resumeAgentSession.resumeCommand
        guard actual == expected else {
            throw ExecutionError("expected resumeCommand \"\(expected)\" but got \"\(actual)\"")
        }
    }

    public func assertTabAtIndexIsAwaitingFirstVisit(atIndex index: Int) throws {
        guard workspace.tabs.indices.contains(index) else {
            throw ExecutionError("no tab at index \(index)")
        }
        let tab = workspace.tabs[index]
        guard tab.isAwaitingFirstVisit else {
            throw ExecutionError("expected tab at index \(index) to be awaiting first visit but it is not")
        }
    }

    public func assertLastTabSnapshotDecodedWithoutCodexFieldHasCodexSessionNil() throws {
        guard let snapshotId = lastTabSnapshotId else {
            throw ExecutionError("no tab snapshot recorded")
        }
        let snapshot = try store.readTabSnapshot(id: snapshotId)
        let encoded = try JSONEncoder().encode(snapshot)
        var json = try JSONSerialization.jsonObject(with: encoded) as! [String: Any]
        json.removeValue(forKey: "codexSession")
        let reencoded = try JSONSerialization.data(withJSONObject: json)
        let decoded = try JSONDecoder().decode(TabSnapshot.self, from: reencoded)
        guard decoded.codexSession == nil else {
            throw ExecutionError("expected decoded codexSession nil but got \(String(describing: decoded.codexSession))")
        }
        guard decoded.tabId == snapshot.tabId else {
            throw ExecutionError("expected decoded tabId \(snapshot.tabId) but got \(decoded.tabId)")
        }
    }

    public func assertLastWindowSnapshotFirstTabHasCodexSession(sessionId: String?, workingDirectory: String?, transcriptPath: String?) throws {
        let expected = Self.makeCodexSession(sessionId: sessionId, workingDirectory: workingDirectory, transcriptPath: transcriptPath)
        guard let windowSnapshotId = lastWindowSnapshotId else {
            throw ExecutionError("no window snapshot recorded")
        }
        let windowSnapshot = try store.readWindowSnapshot(id: windowSnapshotId)
        guard !windowSnapshot.tabSnapshotIds.isEmpty else {
            throw ExecutionError("window snapshot has no tabs")
        }
        let firstTabSnapshot = try store.readTabSnapshot(id: windowSnapshot.tabSnapshotIds[0])
        guard firstTabSnapshot.codexSession == expected else {
            throw ExecutionError("expected first tab codexSession \(String(describing: expected)) but got \(String(describing: firstTabSnapshot.codexSession))")
        }
    }

    public func requestWindowSnapshot() throws {
        workspace.requestWindowSnapshot()
    }

    public func setStoreRefusesWrites(_ refusesWrites: Bool) {
        instrumentedStore.refusesWrites = refusesWrites
    }

    public func expectFailureMessages(_ expected: [String]) throws {
        let actual = confirmationPresenter.failures.map(\.message)
        guard actual == expected else {
            throw ExecutionError("expected failure messages \(expected) but got \(actual)")
        }
    }

    public func stopWorkspace() {
        workspace.stop()
    }

    public func collectExpiredSnapshots() {
        SnapshotCollector(store: store, clock: clock).collect()
    }

    public func expectWindowSnapshotCount(_ expected: Int) throws {
        let actual = store.listWindowSnapshots().count
        guard actual == expected else {
            throw ExecutionError("expected \(expected) window snapshots but got \(actual)")
        }
    }

    public func expectTabSnapshotCount(_ expected: Int) throws {
        let actual = store.listTabSnapshots().count
        guard actual == expected else {
            throw ExecutionError("expected \(expected) tab snapshots but got \(actual)")
        }
    }

    public func expectLastWindowSnapshotTabNames(_ expected: [String]) throws {
        guard let windowSnapshotId = lastWindowSnapshotId else {
            throw ExecutionError("no window snapshot recorded")
        }
        let window = try store.readWindowSnapshot(id: windowSnapshotId)
        let actual = try window.tabSnapshotIds.map { try store.readTabSnapshot(id: $0).name }
        guard actual == expected else {
            throw ExecutionError("expected tab names \(expected) but got \(actual)")
        }
    }

    public func expectTabSnapshotsLastActiveAtOffsetsFromStart(_ expectedOffsets: [TimeInterval?]) throws {
        let snapshots = store.listTabSnapshots()
        var actual: [TimeInterval?] = []
        for snapshot in snapshots {
            let read = try store.readTabSnapshot(id: snapshot.id)
            if let lastActiveAt = read.lastActiveAt {
                let offset = lastActiveAt.timeIntervalSince(Self.startDate)
                actual.append(offset)
            } else {
                actual.append(nil)
            }
        }
        guard actual == expectedOffsets else {
            throw ExecutionError("expected lastActiveAt offsets \(expectedOffsets) but got \(actual)")
        }
    }

    public func expectLastTabSnapshotHasClaudeSessionWithId(_ expectedId: String) throws {
        guard let snapshotId = lastTabSnapshotId else {
            throw ExecutionError("no tab snapshot recorded")
        }
        let snapshot = try store.readTabSnapshot(id: snapshotId)
        guard let actualId = snapshot.claudeSession?.sessionId else {
            throw ExecutionError("expected claudeSession with id \(expectedId) but got nil")
        }
        guard actualId == expectedId else {
            throw ExecutionError("expected claudeSession id \(expectedId) but got \(actualId)")
        }
    }

    public func expectDistinctTabSnapshotIdentityCount(_ expected: Int) throws {
        let snapshots = store.listTabSnapshots()
        let distinct = Set(snapshots.compactMap(\.tabId)).count
        guard distinct == expected else {
            throw ExecutionError("expected \(expected) distinct tab snapshot identities but got \(distinct)")
        }
    }

    public func expectTabAtIndexHasIdentitySameAsTabNamed(_ index: Int, _ name: String) throws {
        guard workspace.tabs.indices.contains(index) else {
            throw ExecutionError("no tab at index \(index)")
        }
        let tabId = workspace.tabs[index].id
        guard let expectedId = tabIdsBySpawnName[name] else {
            throw ExecutionError("no tab was ever named \"\(name)\"")
        }
        guard tabId == expectedId else {
            throw ExecutionError("expected tab at index \(index) to have same identity as tab named \"\(name)\" but tab at index has identity \(tabId) and tab named \(name) has identity \(expectedId)")
        }
    }

    public func expectTabAtIndexHasIdentityDifferentFromTabNamed(_ index: Int, _ name: String) throws {
        guard workspace.tabs.indices.contains(index) else {
            throw ExecutionError("no tab at index \(index)")
        }
        let tabId = workspace.tabs[index].id
        guard let expectedId = tabIdsBySpawnName[name] else {
            throw ExecutionError("no tab was ever named \"\(name)\"")
        }
        guard tabId != expectedId else {
            throw ExecutionError("expected tab at index \(index) to have different identity than tab named \"\(name)\" but they are the same")
        }
    }

    public func restoreTabFromSnapshotAtIndex(_ index: Int) throws {
        let snapshots = store.listTabSnapshots()
        guard snapshots.indices.contains(index) else {
            throw ExecutionError("no tab snapshot at index \(index) (there are \(snapshots.count) tab snapshots)")
        }
        try restoreTab(fromSnapshotId: snapshots[index].id)
    }

    public func restoreWindowFromSnapshotAtIndex(_ index: Int) throws {
        let snapshots = store.listWindowSnapshots()
        guard snapshots.indices.contains(index) else {
            throw ExecutionError("no window snapshot at index \(index) (there are \(snapshots.count) window snapshots)")
        }
        try restoreWindow(fromSnapshotId: snapshots[index].id)
    }

    public func assertSessionBrowserRowCount(_ expected: Int) throws {
        let actual = workspace.sessionBrowserPresenter.sessionRows.count
        guard actual == expected else {
            throw ExecutionError("expected \(expected) session browser rows but got \(actual)")
        }
    }

    public func assertSessionBrowserRowNames(_ expected: [String]) throws {
        let actual = workspace.sessionBrowserPresenter.sessionRows.map(\.name)
        guard actual == expected else {
            throw ExecutionError("expected session row names \(expected) but got \(actual)")
        }
    }

    public func assertSessionBrowserRowAgentDisplayNames(_ expected: [String]) throws {
        let actual = workspace.sessionBrowserPresenter.sessionRows.map(\.agentDisplayName)
        guard actual == expected else {
            throw ExecutionError("expected session row agent display names \(expected) but got \(actual)")
        }
    }

    public func assertSessionBrowserCanLoadMoreSessions(_ expected: Bool) throws {
        let actual = workspace.sessionBrowserPresenter.canLoadMoreSessions
        guard actual == expected else {
            throw ExecutionError("expected session browser canLoadMoreSessions \(expected) but got \(actual)")
        }
    }

    public func assertSessionBrowserRowsHaveDistinctTabSnapshotIds(_ expected: Int) throws {
        let rows = workspace.sessionBrowserPresenter.sessionRows
        let distinct = Set(rows.map(\.tabSnapshotId)).count
        guard distinct == expected else {
            throw ExecutionError("expected \(expected) distinct tab snapshot IDs in session rows but got \(distinct)")
        }
    }

    public func createClaudeRootDirectory() throws {
        let testOutputDirectory = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("feather-dsl-tests")
        let root = testOutputDirectory.appendingPathComponent("scratch/\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        claudeRootDirectory = root
        claudeProcessTreeReader = TestProcessTreeReader()
    }

    public func createRegistryEntryInClaudeRoot(
        for processIdentifier: Int32,
        sessionId: String,
        workingDirectory: String,
        processStartDate: String
    ) throws {
        guard let root = claudeRootDirectory else {
            throw ExecutionError("no claude root directory created")
        }
        let sessions = root.appendingPathComponent("sessions")
        try FileManager.default.createDirectory(at: sessions, withIntermediateDirectories: true)
        let entry = """
        {"pid":\(processIdentifier),\
        "sessionId":"\(sessionId)",\
        "cwd":"\(workingDirectory)",\
        "procStart":"\(processStartDate)"}
        """
        try Data(entry.utf8).write(to: sessions.appendingPathComponent("\(processIdentifier).json"))
    }

    public func createSessionEnvironmentDirectoryInClaudeRoot(for sessionId: String) throws {
        guard let root = claudeRootDirectory else {
            throw ExecutionError("no claude root directory created")
        }
        try FileManager.default.createDirectory(
            at: root.appendingPathComponent("session-env").appendingPathComponent(sessionId),
            withIntermediateDirectories: true
        )
    }

    public func createTranscriptInClaudeRoot(
        for sessionId: String,
        inWorkingDirectory workingDirectory: String
    ) throws {
        guard let root = claudeRootDirectory else {
            throw ExecutionError("no claude root directory created")
        }
        let slug = String(workingDirectory.map { $0.isLetter || $0.isNumber ? $0 : "-" })
        let project = root.appendingPathComponent("projects").appendingPathComponent(slug)
        try FileManager.default.createDirectory(at: project, withIntermediateDirectories: true)
        try Data().write(to: project.appendingPathComponent("\(sessionId).jsonl"))
    }

    public func configureProcessTreeDescendants(
        of shellProcessId: Int32,
        to descendantProcessIds: [Int32]
    ) throws {
        guard let reader = claudeProcessTreeReader else {
            throw ExecutionError("process tree reader not initialized")
        }
        reader.descendantsByProcessIdentifier[shellProcessId] = descendantProcessIds
    }

    public func configureProcessStartDate(for processId: Int32, to date: Date) throws {
        guard let reader = claudeProcessTreeReader else {
            throw ExecutionError("process tree reader not initialized")
        }
        reader.startDateByProcessIdentifier[processId] = date
    }

    public func readClaudeSessionBelowShellProcessId(
        _ shellProcessId: Int32,
        workingDirectory: String
    ) throws {
        guard let root = claudeRootDirectory else {
            throw ExecutionError("no claude root directory created")
        }
        guard let reader = claudeProcessTreeReader else {
            throw ExecutionError("process tree reader not initialized")
        }
        let sessionReader = ClaudeSessionReader(claudeRootDirectory: root, processTreeReader: reader)
        lastClaudeSession = sessionReader.readClaudeSession(
            belowShellProcessIdentifier: shellProcessId,
            workingDirectory: workingDirectory
        )
    }

    public func assertLastClaudeSessionIdEqual(_ expected: String) throws {
        guard let session = lastClaudeSession else {
            throw ExecutionError("expected claude session with id \(expected) but got nil")
        }
        guard session.sessionId == expected else {
            throw ExecutionError("expected session id \(expected) but got \(session.sessionId)")
        }
    }

    public func assertLastClaudeSessionWorkingDirectoryEqual(_ expected: String) throws {
        guard let session = lastClaudeSession else {
            throw ExecutionError("expected claude session with working directory \(expected) but got nil")
        }
        guard session.workingDirectory == expected else {
            throw ExecutionError("expected working directory \(expected) but got \(session.workingDirectory)")
        }
    }

    public func assertLastClaudeSessionIsNil() throws {
        guard lastClaudeSession == nil else {
            throw ExecutionError("expected session to be nil but got \(String(describing: lastClaudeSession))")
        }
    }

    public func assertLastClaudeSessionHasTranscript(_ expected: Bool) throws {
        guard let session = lastClaudeSession else {
            throw ExecutionError("expected session but got nil")
        }
        let root = claudeRootDirectory
        let slug = String(session.workingDirectory.map { $0.isLetter || $0.isNumber ? $0 : "-" })
        let transcriptPath = root?.appendingPathComponent("projects")
            .appendingPathComponent(slug)
            .appendingPathComponent("\(session.sessionId).jsonl")
        guard let path = transcriptPath else {
            throw ExecutionError("cannot determine transcript path")
        }
        let hasTranscript = FileManager.default.fileExists(atPath: path.path)
        guard hasTranscript == expected else {
            throw ExecutionError("expected session hasTranscript \(expected) but file existence is \(hasTranscript)")
        }
    }

    public func createCodexRootDirectory() throws {
        let testOutputDirectory = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("feather-dsl-tests")
        let root = testOutputDirectory.appendingPathComponent("scratch/\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        codexRootDirectory = root

        let reader = TestProcessTreeReader()
        reader.descendantsByProcessIdentifier[800] = [801]
        reader.argumentsByProcessIdentifier[801] = ["/usr/local/bin/codex"]
        codexProcessTreeReader = reader
        writtenCodexTranscripts = []
    }

    public func createCodexTranscriptWithSessionId(
        _ sessionId: UUID,
        workingDirectory: String,
        startDate: Date,
        source: String,
        originator: String?,
        atFileIndex fileIndex: Int?
    ) throws {
        guard let root = codexRootDirectory else {
            throw ExecutionError("no codex root directory created")
        }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy/MM/dd"
        let directory = root.appendingPathComponent("sessions/\(formatter.string(from: startDate))")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        let url: URL
        if let fileIndex = fileIndex, fileIndex < writtenCodexTranscripts.count {
            url = writtenCodexTranscripts[fileIndex]
        } else {
            url = directory.appendingPathComponent("rollout-test-\(sessionId.uuidString.lowercased()).jsonl")
            writtenCodexTranscripts.append(url)
        }

        struct MetadataRecord: Encodable {
            let type = "session_meta"
            let payload: Metadata

            struct Metadata: Encodable {
                let id: UUID
                let cwd: String
                let timestamp: Date
                let source: String
                let originator: String?
            }
        }

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        var data = try encoder.encode(MetadataRecord(payload: .init(
            id: sessionId, cwd: workingDirectory, timestamp: startDate, source: source, originator: originator
        )))
        data.append(10)
        try data.write(to: url)
    }

    public func configureCodexProcessTreeDescendants(
        of shellProcessId: Int32,
        to descendantProcessIds: [Int32]
    ) throws {
        guard let reader = codexProcessTreeReader else {
            throw ExecutionError("codex process tree reader not initialized")
        }
        reader.descendantsByProcessIdentifier[shellProcessId] = descendantProcessIds
    }

    public func configureCodexProcessArguments(
        for processId: Int32,
        to arguments: [String]
    ) throws {
        guard let reader = codexProcessTreeReader else {
            throw ExecutionError("codex process tree reader not initialized")
        }
        reader.argumentsByProcessIdentifier[processId] = arguments
    }

    public func configureCodexProcessOpenFilePaths(
        for processId: Int32,
        to paths: [String]
    ) throws {
        guard let reader = codexProcessTreeReader else {
            throw ExecutionError("codex process tree reader not initialized")
        }
        reader.openFilePathsByProcessIdentifier[processId] = paths
    }

    public func configureCodexProcessOpenFilePathsByTranscriptIndex(
        for processId: Int32,
        indices: [Int]
    ) throws {
        let paths = try indices.map { index in
            guard index < writtenCodexTranscripts.count else {
                throw ExecutionError("transcript index \(index) out of bounds (only \(writtenCodexTranscripts.count) transcripts)")
            }
            return writtenCodexTranscripts[index].path
        }
        try configureCodexProcessOpenFilePaths(for: processId, to: paths)
    }

    public func configureCodexProcessStartDate(for processId: Int32, to date: Date) throws {
        guard let reader = codexProcessTreeReader else {
            throw ExecutionError("codex process tree reader not initialized")
        }
        reader.startDateByProcessIdentifier[processId] = date
    }

    public func assertReadingCodexSessionIsNil(
        belowShellProcessId shellProcessId: Int32,
        workingDirectory: String
    ) throws {
        guard let root = codexRootDirectory else {
            throw ExecutionError("no codex root directory created")
        }
        guard let reader = codexProcessTreeReader else {
            throw ExecutionError("codex process tree reader not initialized")
        }
        let sessionReader = CodexSessionReader(codexRootDirectory: root, processTreeReader: reader)
        let session = sessionReader.readCodexSession(
            belowShellProcessIdentifier: shellProcessId,
            workingDirectory: workingDirectory
        )
        guard session == nil else {
            throw ExecutionError("expected session to be nil but got \(String(describing: session))")
        }
    }

    public func readCodexSessionBelowShellProcessId(
        _ shellProcessId: Int32,
        workingDirectory: String
    ) throws {
        guard let root = codexRootDirectory else {
            throw ExecutionError("no codex root directory created")
        }
        guard let reader = codexProcessTreeReader else {
            throw ExecutionError("codex process tree reader not initialized")
        }
        let sessionReader = CodexSessionReader(codexRootDirectory: root, processTreeReader: reader)
        lastCodexSession = sessionReader.readCodexSession(
            belowShellProcessIdentifier: shellProcessId,
            workingDirectory: workingDirectory
        )
    }

    public func readCodexSessionWithLiveProcessTreeBelowOwnProcessId(workingDirectory: String) throws {
        guard let root = codexRootDirectory else {
            throw ExecutionError("no codex root directory created")
        }
        let liveReader = LiveProcessTreeReader()
        let sessionReader = CodexSessionReader(codexRootDirectory: root, processTreeReader: liveReader)
        lastCodexSession = sessionReader.readCodexSession(
            belowShellProcessIdentifier: getpid(),
            workingDirectory: workingDirectory
        )
    }

    public func assertLastCodexSessionIsNil() throws {
        guard lastCodexSession == nil else {
            throw ExecutionError("expected session to be nil but got \(String(describing: lastCodexSession))")
        }
    }

    public func assertLastCodexSessionIdEqual(_ expected: UUID) throws {
        guard let session = lastCodexSession else {
            throw ExecutionError("expected codex session with id \(expected) but got nil")
        }
        guard session.sessionId == expected else {
            throw ExecutionError("expected session id \(expected) but got \(session.sessionId)")
        }
    }

    public func assertLastCodexSessionWorkingDirectoryEqual(_ expected: String) throws {
        guard let session = lastCodexSession else {
            throw ExecutionError("expected codex session with working directory \(expected) but got nil")
        }
        guard session.workingDirectory == expected else {
            throw ExecutionError("expected working directory \(expected) but got \(session.workingDirectory)")
        }
    }

    public func assertLastCodexSessionTranscriptPathEqual(_ expected: String) throws {
        guard let session = lastCodexSession else {
            throw ExecutionError("expected codex session with transcript path \(expected) but got nil")
        }
        guard session.transcriptPath == expected else {
            throw ExecutionError("expected transcript path \(expected) but got \(session.transcriptPath)")
        }
    }

    public func assertCodexReaderHasTranscriptForLastSession() throws {
        guard let root = codexRootDirectory else {
            throw ExecutionError("no codex root directory created")
        }
        guard let reader = codexProcessTreeReader else {
            throw ExecutionError("codex process tree reader not initialized")
        }
        guard let session = lastCodexSession else {
            throw ExecutionError("expected session but got nil")
        }
        let sessionReader = CodexSessionReader(codexRootDirectory: root, processTreeReader: reader)
        guard sessionReader.hasTranscript(for: session) else {
            throw ExecutionError("expected reader to have transcript for session but it does not")
        }
    }

    public func assertCodexReaderDoesNotHaveTranscriptForLastSession() throws {
        guard let root = codexRootDirectory else {
            throw ExecutionError("no codex root directory created")
        }
        guard let reader = codexProcessTreeReader else {
            throw ExecutionError("codex process tree reader not initialized")
        }
        guard let session = lastCodexSession else {
            throw ExecutionError("expected session but got nil")
        }
        let sessionReader = CodexSessionReader(codexRootDirectory: root, processTreeReader: reader)
        guard !sessionReader.hasTranscript(for: session) else {
            throw ExecutionError("expected reader to NOT have transcript for session but it does")
        }
    }

    public func mutateLastCodexTranscriptFileToBeSubagentForkedFromSessionAtIndex(_ index: Int) throws {
        guard !writtenCodexTranscripts.isEmpty else {
            throw ExecutionError("no transcripts written")
        }
        guard index < writtenCodexTranscripts.count else {
            throw ExecutionError("transcript index \(index) out of bounds")
        }

        let url = writtenCodexTranscripts.last!
        let record = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any]
        guard var record = record else { throw ExecutionError("could not deserialize transcript") }
        guard var payload = record["payload"] as? [String: Any] else { throw ExecutionError("missing payload") }

        let parentSessionId = try parentSessionId(ofCodexTranscriptAt: index)

        payload["source"] = ["subagent": ["thread_spawn": ["parent_thread_id": parentSessionId]]]
        record["payload"] = payload
        var data = try JSONSerialization.data(withJSONObject: record)
        data.append(10)
        try data.write(to: url)
    }

    private func parentSessionId(ofCodexTranscriptAt index: Int) throws -> String {
        let indexedUrl = writtenCodexTranscripts[index]
        let indexedRecord = try JSONSerialization.jsonObject(with: Data(contentsOf: indexedUrl)) as? [String: Any]
        guard let indexedPayload = indexedRecord?["payload"] as? [String: Any] else {
            throw ExecutionError("could not read indexed transcript payload")
        }
        guard let parentSessionId = indexedPayload["id"] as? String else {
            throw ExecutionError("could not get id from indexed transcript")
        }
        return parentSessionId
    }

    public func overwriteTranscriptAtFileIndexWithNewFile(_ fileIndex: Int) throws {
        guard fileIndex < writtenCodexTranscripts.count else {
            throw ExecutionError("file index \(fileIndex) out of bounds")
        }
        let url = writtenCodexTranscripts[fileIndex]
        try Data().write(to: url)
    }

    public func assertLiveProcessTreeReaderHasNonEmptyArgumentsForCurrentProcess() throws {
        let reader = LiveProcessTreeReader()
        let args = reader.arguments(ofProcessIdentifier: getpid())
        guard !args.isEmpty else {
            throw ExecutionError("expected live process tree reader to have non-empty arguments for current process")
        }
    }

    public func assertLiveProcessTreeReaderHasOpenFileMatchingLastCodexTranscript() throws {
        guard !writtenCodexTranscripts.isEmpty else {
            throw ExecutionError("no transcripts written")
        }
        let reader = LiveProcessTreeReader()
        let openFiles = reader.openFilePaths(ofProcessIdentifier: getpid())
        let lastTranscriptPath = writtenCodexTranscripts.last!.path
        guard openFiles.contains(where: { $0.hasSuffix(lastTranscriptPath) }) else {
            throw ExecutionError("expected live process tree reader to have open file matching transcript \(lastTranscriptPath)")
        }
    }

    public func getCodexTranscriptPathAtIndex(_ index: Int) throws -> String {
        guard index < writtenCodexTranscripts.count else {
            throw ExecutionError("transcript index \(index) out of bounds")
        }
        return writtenCodexTranscripts[index].path
    }

    private var openTranscriptFileHandle: FileHandle?

    public func openLastCodexTranscriptFileForReading() throws {
        guard !writtenCodexTranscripts.isEmpty else {
            throw ExecutionError("no transcripts written")
        }
        let url = writtenCodexTranscripts.last!
        openTranscriptFileHandle = try FileHandle(forReadingFrom: url)
    }

    public func closeOpenedCodexTranscriptFile() throws {
        try openTranscriptFileHandle?.close()
        openTranscriptFileHandle = nil
    }

    public func setShortcutActionBinding(action actionName: String, key: String, modifiers: [String]) throws {
        let action = try shortcutAction(forName: actionName)
        let keyModifiers = try keyModifiers(fromNames: modifiers)
        let binding = KeyBinding(key: key, modifiers: keyModifiers)
        ShortcutBindings.setBinding(binding, for: action)
    }

    public func clearShortcutActionBinding(action actionName: String) throws {
        let action = try shortcutAction(forName: actionName)
        ShortcutBindings.setBinding(nil, for: action)
    }

    public func resetShortcutActionToDefault(action actionName: String) throws {
        let action = try shortcutAction(forName: actionName)
        ShortcutBindings.resetToDefault(action)
    }

    public func resetAllShortcutActionsToDefaults() {
        for action in ShortcutAction.allCases {
            ShortcutBindings.resetToDefault(action)
        }
    }

    public func assertShortcutActionBinding(
        action actionName: String,
        key expectedKey: String? = nil,
        modifiers expectedModifiers: [String]? = nil,
        expectNil: Bool = false,
        expectDefault: Bool = false
    ) throws {
        let action = try shortcutAction(forName: actionName)
        let actualBinding = ShortcutBindings.binding(for: action)

        if expectNil {
            guard actualBinding == nil else {
                throw ExecutionError("expected shortcut action \"\(actionName)\" to have no binding but got \(String(describing: actualBinding))")
            }
        } else if expectDefault {
            let defaultBinding = action.defaultBinding
            guard actualBinding == defaultBinding else {
                throw ExecutionError("expected shortcut action \"\(actionName)\" to have default binding \(defaultBinding) but got \(String(describing: actualBinding))")
            }
        } else if let expectedKey = expectedKey, let expectedModifiers = expectedModifiers {
            let expectedKeyModifiers = try keyModifiers(fromNames: expectedModifiers)
            let expectedBinding = KeyBinding(key: expectedKey, modifiers: expectedKeyModifiers)
            guard actualBinding == expectedBinding else {
                throw ExecutionError("expected shortcut action \"\(actionName)\" to have binding \(expectedBinding) but got \(String(describing: actualBinding))")
            }
        }
    }

    public func assertActionBoundToKey(key: String, modifiers: [String], expectedAction: String?, excluding excludingActionName: String) throws {
        let keyModifiers = try keyModifiers(fromNames: modifiers)
        let binding = KeyBinding(key: key, modifiers: keyModifiers)
        let excludingAction = try shortcutAction(forName: excludingActionName)

        let actualAction = ShortcutBindings.action(boundTo: binding, excluding: excludingAction)

        if let expectedAction = expectedAction {
            let expectedActionEnum = try shortcutAction(forName: expectedAction)
            guard actualAction == expectedActionEnum else {
                throw ExecutionError("expected action bound to key \"\(key)\" with modifiers \(modifiers) to be \"\(expectedAction)\" but got \(String(describing: actualAction))")
            }
        } else {
            guard actualAction == nil else {
                throw ExecutionError("expected no action bound to key \"\(key)\" with modifiers \(modifiers) but got \(String(describing: actualAction))")
            }
        }
    }

    public func assertActionMatchingEvent(characters: String, modifiers: [String], expectedAction: String?) throws {
        let flags = try keyModifiers(fromNames: modifiers).nsEventModifierFlags
        let event = NSEvent.keyEvent(
            with: .keyDown,
            location: .zero,
            modifierFlags: flags,
            timestamp: 0,
            windowNumber: 0,
            context: nil,
            characters: characters,
            charactersIgnoringModifiers: characters,
            isARepeat: false,
            keyCode: 0
        )!

        let actualAction = ShortcutBindings.action(matching: event)

        if let expectedAction = expectedAction {
            let expectedActionEnum = try shortcutAction(forName: expectedAction)
            guard actualAction == expectedActionEnum else {
                throw ExecutionError("expected event \"\(characters)\"+\(modifiers) to match \"\(expectedAction)\" but got \(String(describing: actualAction))")
            }
        } else {
            guard actualAction == nil else {
                throw ExecutionError("expected event \"\(characters)\"+\(modifiers) to match no action but got \(String(describing: actualAction))")
            }
        }
    }

    private func shortcutAction(forName name: String) throws -> ShortcutAction {
        switch name {
        case "newTab": return .newTab
        case "closeTab": return .closeTab
        case "renameTab": return .renameTab
        case "openSnapshot": return .openSnapshot
        case "saveSnapshot": return .saveSnapshot
        case "openSettings": return .openSettings
        default: throw ExecutionError("unknown shortcut action: \"\(name)\"")
        }
    }

    private func keyModifiers(fromNames names: [String]) throws -> KeyModifiers {
        var modifiers: KeyModifiers = []
        for name in names {
            switch name {
            case "command": modifiers.insert(.command)
            case "shift": modifiers.insert(.shift)
            case "option": modifiers.insert(.option)
            case "control": modifiers.insert(.control)
            default: throw ExecutionError("unknown modifier: \"\(name)\"")
            }
        }
        return modifiers
    }

    public func setUIFontPreferenceOverride(name: String, size: Double) {
        UIFontPreference.override = (name: name, size: size)
    }

    public func clearUIFontPreferenceOverride() {
        UIFontPreference.override = nil
    }

    public func assertUIFontPreferenceOverride(expectedName: String?, expectedSize: Double?, expectNil: Bool) throws {
        let actual = UIFontPreference.override

        if expectNil {
            guard actual == nil else {
                throw ExecutionError("expected UIFontPreference.override to be nil but got \(String(describing: actual))")
            }
        } else if let expectedName = expectedName, let expectedSize = expectedSize {
            guard let actual = actual else {
                throw ExecutionError("expected UIFontPreference.override to be set but got nil")
            }
            guard actual.name == expectedName else {
                throw ExecutionError("expected UIFontPreference.override.name to be \"\(expectedName)\" but got \"\(actual.name)\"")
            }
            guard actual.size == expectedSize else {
                throw ExecutionError("expected UIFontPreference.override.size to be \(expectedSize) but got \(actual.size)")
            }
        }
    }

    public func createStandaloneTerminalView() {
        standaloneTerminalView = FeatherTerminalView(frame: NSRect(x: 0, y: 0, width: 400, height: 200))
    }

    public func feedStandaloneTerminalViewWithBytes(_ bytes: [UInt8]) throws {
        guard let view = standaloneTerminalView else {
            throw ExecutionError("no standalone terminal view created")
        }
        view.feed(byteArray: ArraySlice(bytes))
    }

    public func selectRowInStandaloneTerminalView(_ row: Int) throws {
        guard let view = standaloneTerminalView else {
            throw ExecutionError("no standalone terminal view created")
        }
        let columns = view.terminalInputStateSnapshot()?.dimensions.cols ?? 0
        view.setSelectionRange(start: Position(col: 0, row: row), end: Position(col: max(0, columns - 1), row: row))
    }

    public func selectAllInStandaloneTerminalView() throws {
        guard let view = standaloneTerminalView else {
            throw ExecutionError("no standalone terminal view created")
        }
        view.selectAll()
    }

    public func assertStandaloneTerminalViewHasActiveSelection() throws {
        guard let view = standaloneTerminalView else {
            throw ExecutionError("no standalone terminal view created")
        }
        guard view.selectionActive else {
            throw ExecutionError("expected standalone terminal view to have active selection but it does not")
        }
    }

    public func assertStandaloneTerminalViewHasNoActiveSelection() throws {
        guard let view = standaloneTerminalView else {
            throw ExecutionError("no standalone terminal view created")
        }
        guard !view.selectionActive else {
            throw ExecutionError("expected standalone terminal view to have no active selection but it does")
        }
    }

    @MainActor
    public func createTerminalSearchSessionOnStandaloneTerminalView() throws {
        guard let view = standaloneTerminalView else {
            throw ExecutionError("no standalone terminal view created")
        }
        currentTerminalSearchSession = TerminalSearch(terminalView: view)
        lastTerminalSearchResult = nil
    }

    @MainActor
    public func resumeTerminalSearchSessionWithTerm(_ term: String) throws {
        guard let view = standaloneTerminalView else {
            throw ExecutionError("no standalone terminal view created")
        }
        let newSearchSession = TerminalSearch(terminalView: view)
        lastTerminalSearchResult = newSearchSession.resume(term)
        currentTerminalSearchSession = newSearchSession
    }

    @MainActor
    public func searchLookFor(_ term: String) throws {
        guard let session = currentTerminalSearchSession else {
            throw ExecutionError("no terminal search session created")
        }
        lastTerminalSearchResult = session.look(for: term)
    }

    @MainActor
    public func searchNext() throws {
        guard let session = currentTerminalSearchSession else {
            throw ExecutionError("no terminal search session created")
        }
        lastTerminalSearchResult = session.next()
    }

    @MainActor
    public func searchPrevious() throws {
        guard let session = currentTerminalSearchSession else {
            throw ExecutionError("no terminal search session created")
        }
        lastTerminalSearchResult = session.previous()
    }

    @MainActor
    public func searchEnd() throws {
        guard let session = currentTerminalSearchSession else {
            throw ExecutionError("no terminal search session created")
        }
        session.end()
    }

    @MainActor
    public func assertSearchSummaryIndexIs(_ expectedIndex: Int, totalIs expectedTotal: Int) throws {
        guard let summary = lastTerminalSearchResult else {
            throw ExecutionError("no search result available")
        }
        guard summary.index == expectedIndex else {
            throw ExecutionError("expected search result index \(expectedIndex) but got \(summary.index)")
        }
        guard summary.total == expectedTotal else {
            throw ExecutionError("expected search result total \(expectedTotal) but got \(summary.total)")
        }
    }

    @MainActor
    public func assertStandaloneTerminalViewSelectionEquals(_ expectedText: String) throws {
        guard let view = standaloneTerminalView else {
            throw ExecutionError("no standalone terminal view created")
        }
        let actualSelection = view.getSelection()
        guard actualSelection == expectedText else {
            throw ExecutionError("expected selection \"\(expectedText)\" but got \"\(actualSelection ?? "nil")\"")
        }
    }

    public func createSidebarController(rowCount: Int) {
        let rows = (1...rowCount).map { SidebarRowState(tabId: UUID(), title: "Tab \($0)", needsAttention: false, isSelected: false) }
        let controller = SidebarViewController()
        controller.loadView()
        controller.render(rows)
        sidebarRowMovedCapture = nil
        controller.onRowMoved = { [weak self] from, to in
            self?.sidebarRowMovedCapture = (from: from, to: to)
        }
        let tableView = NSTableView(frame: NSRect(x: 0, y: 0, width: 200, height: 300))
        tableView.dataSource = controller
        tableView.delegate = controller
        tableView.addTableColumn(NSTableColumn(identifier: NSUserInterfaceItemIdentifier("title")))
        sidebarViewController = controller
        sidebarTableView = tableView
    }

    public func createDraggingInfoForSidebarRow(atIndex sourceRowIndex: Int) -> NSDraggingInfo {
        guard let controller = sidebarViewController else {
            preconditionFailure("no sidebar controller created")
        }
        guard let tableView = sidebarTableView else {
            preconditionFailure("no sidebar table view created")
        }
        let writer = controller.tableView(tableView, pasteboardWriterForRow: sourceRowIndex)
        let pasteboard = NSPasteboard(name: NSPasteboard.Name(rawValue: "test-drag-\(UUID().uuidString)"))
        pasteboard.clearContents()
        pasteboard.writeObjects([writer].compactMap { $0 })
        let draggingInfo = FakeDraggingInfo(pasteboard: pasteboard)
        lastSidebarDraggingInfo = draggingInfo
        return draggingInfo
    }

    public func acceptSidebarDrop(atRow targetRowIndex: Int, dropOperation: NSTableView.DropOperation) -> Bool {
        guard let controller = sidebarViewController else {
            preconditionFailure("no sidebar controller created")
        }
        guard let tableView = sidebarTableView else {
            preconditionFailure("no sidebar table view created")
        }
        guard let draggingInfo = lastSidebarDraggingInfo else {
            preconditionFailure("no sidebar dragging info created")
        }
        return controller.tableView(tableView, acceptDrop: draggingInfo, row: targetRowIndex, dropOperation: dropOperation)
    }

    public func validateSidebarDrop(atRow targetRowIndex: Int, dropOperation: NSTableView.DropOperation) -> NSDragOperation {
        guard let controller = sidebarViewController else {
            preconditionFailure("no sidebar controller created")
        }
        guard let tableView = sidebarTableView else {
            preconditionFailure("no sidebar table view created")
        }
        guard let draggingInfo = lastSidebarDraggingInfo else {
            preconditionFailure("no sidebar dragging info created")
        }
        let result = controller.tableView(tableView, validateDrop: draggingInfo, proposedRow: targetRowIndex, proposedDropOperation: dropOperation)
        lastSidebarDropValidationResult = result
        return result
    }

    public func assertSidebarRowMovedFromTo(fromIndex: Int, toIndex: Int) throws {
        guard let (actualFrom, actualTo) = sidebarRowMovedCapture else {
            throw ExecutionError("expected sidebar row moved callback to be called but it was not")
        }
        guard actualFrom == fromIndex else {
            throw ExecutionError("expected sidebar row moved from index \(fromIndex) but got \(actualFrom)")
        }
        guard actualTo == toIndex else {
            throw ExecutionError("expected sidebar row moved to index \(toIndex) but got \(actualTo)")
        }
    }

    public func assertSidebarRowMovedCallbackNotCalled() throws {
        guard sidebarRowMovedCapture == nil else {
            let (from, to) = sidebarRowMovedCapture!
            throw ExecutionError("expected sidebar row moved callback not to be called but it was called with from: \(from), to: \(to)")
        }
    }

    public func createEmptySidebarDraggingInfo() -> NSDraggingInfo {
        let pasteboard = NSPasteboard(name: NSPasteboard.Name(rawValue: "test-empty-drag-\(UUID().uuidString)"))
        pasteboard.clearContents()
        let draggingInfo = FakeDraggingInfo(pasteboard: pasteboard)
        lastSidebarDraggingInfo = draggingInfo
        return draggingInfo
    }

    public func assertSidebarDropValidationReturnsMove() throws {
        guard let result = lastSidebarDropValidationResult else {
            throw ExecutionError("no sidebar drop validation result available")
        }
        guard result == .move else {
            throw ExecutionError("expected sidebar drop validation to return .move but got \(result)")
        }
    }

    public func createSettingsViewController(tabName: String) throws {
        let controller: NSViewController = switch tabName {
        case "snapshots":
            SnapshotsSettingsViewController()
        case "keyboardShortcuts":
            KeyboardShortcutsSettingsViewController()
        case "appearance":
            AppearanceSettingsViewController()
        default:
            throw ExecutionError("unknown settings tab: \"\(tabName)\"")
        }
        settingsViewController = controller
    }

    public func attachSettingsViewControllerToWindow() throws {
        guard let controller = settingsViewController else {
            throw ExecutionError("no settings view controller created")
        }
        let size = Theme.settingsSize
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.titled],
            backing: .buffered,
            defer: true
        )
        let container = NSView(frame: NSRect(origin: .zero, size: size))
        window.contentView = container

        controller.view.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(controller.view)
        NSLayoutConstraint.activate([
            controller.view.topAnchor.constraint(equalTo: container.topAnchor),
            controller.view.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            controller.view.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            controller.view.bottomAnchor.constraint(lessThanOrEqualTo: container.bottomAnchor)
        ])
        container.layoutSubtreeIfNeeded()
        settingsWindow = window
    }

    public func assertSettingsViewHeightGreaterThan(_ minimumHeight: Double) throws {
        guard let controller = settingsViewController else {
            throw ExecutionError("no settings view controller created")
        }
        guard controller.view.bounds.height > minimumHeight else {
            throw ExecutionError("expected settings view height \(controller.view.bounds.height) to be greater than \(minimumHeight)")
        }
    }

    public func assertSettingsResetButtonIsHitTestable() throws {
        guard let controller = settingsViewController as? SnapshotsSettingsViewController else {
            throw ExecutionError("settings view controller is not SnapshotsSettingsViewController or not created")
        }
        guard let window = settingsWindow else {
            throw ExecutionError("no settings window")
        }
        let centerInWindow = controller.resetButton.convert(NSPoint(x: controller.resetButton.bounds.midX, y: controller.resetButton.bounds.midY), to: nil)
        let hitTestResult = window.contentView?.hitTest(centerInWindow)
        guard hitTestResult === controller.resetButton else {
            throw ExecutionError("expected reset button to be hit-testable but got \(String(describing: hitTestResult))")
        }
    }

    private func tab(atIndex index: Int) throws -> TerminalTab {
        guard workspace.tabs.indices.contains(index) else {
            throw ExecutionError("no tab at index \(index) (there are \(workspace.tabs.count) open tabs)")
        }
        return workspace.tabs[index]
    }

    private func session(ofTabAt index: Int) throws -> FakeTerminalSession {
        guard let session = try tab(atIndex: index).session as? FakeTerminalSession else {
            throw ExecutionError("tab at index \(index) has no FakeTerminalSession")
        }
        return session
    }

    public func createProcessTerminalView() {
        processTerminalView = FeatherTerminalView(frame: NSRect(x: 0, y: 0, width: 400, height: 200))
    }

    public func recordWhichThreadTheBellHandlerRunsOn() throws {
        guard let view = processTerminalView else {
            throw ExecutionError("no process terminal view created")
        }
        let recorder = terminalCallbackThreadRecorder
        view.onBell = { recorder.recordThatCallbackRan(named: "onBell", onMainThread: Thread.isMainThread) }
    }

    public func recordWhichThreadEveryTerminalCallbackRunsOn() throws {
        guard let view = processTerminalView else {
            throw ExecutionError("no process terminal view created")
        }
        let recorder = terminalCallbackThreadRecorder
        view.onBell = { recorder.recordThatCallbackRan(named: "onBell", onMainThread: Thread.isMainThread) }
        view.onNotify = { _ in
            recorder.recordThatCallbackRan(named: "onNotify", onMainThread: Thread.isMainThread)
        }
        view.onSessionEndingCommandTyped = {
            recorder.recordThatCallbackRan(named: "onSessionEndingCommandTyped", onMainThread: Thread.isMainThread)
        }
    }

    public func startProcessEmittingMixedEscapeSequencesInTerminalView() throws {
        guard let view = processTerminalView else {
            throw ExecutionError("no process terminal view created")
        }
        view.startProcess(executable: "/bin/sh", args: ["-c", Self.mixedEscapeSequenceBattery])
    }

    private static let mixedEscapeSequenceBattery = [
        #"printf '\033]0;Feather test\a'"#,
        #"printf '\a'"#,
        #"printf '\033]7;file://localhost/tmp\a'"#,
        #"printf '\033]9;Build finished\a'"#,
        #"printf '\033]777;notify;Build;finished\a'"#,
        #"printf '\033[2 q'"#,
        #"printf '\033[?1000h'"#,
        #"printf '\033[31mred\033[0m'"#,
        #"printf '\033[?1049h'"#,
        #"printf '\a\a\a\a\a'"#,
        #"printf '\033[?1049l'"#,
        #"printf '\a'"#,
        "sleep 5"
    ].joined(separator: "; ")

    public func assertNoTerminalCallbackRanOffTheMainThread() throws {
        let offenders = terminalCallbackThreadRecorder.callbacksThatRanOffTheMainThread
        guard offenders.isEmpty else {
            throw ExecutionError(
                "\(offenders.joined(separator: ", ")) ran on SwiftTerm's parse thread, "
                + "where touching AppKit aborts the process"
            )
        }
    }

    public func startProcessEmittingBellInTerminalView() throws {
        guard let view = processTerminalView else {
            throw ExecutionError("no process terminal view created")
        }
        view.startProcess(executable: "/bin/sh", args: ["-c", #"printf '\a'; sleep 5"#])
    }

    public func waitForTheTerminalToParseTheBell() throws {
        guard let view = processTerminalView else {
            throw ExecutionError("no process terminal view created")
        }
        for _ in 0..<400 {
            if view.lastOutputAt != nil { return }
            Thread.sleep(forTimeInterval: 0.025)
        }
        throw ExecutionError("the terminal never parsed any process output")
    }

    public func assertBellHandlerNeverRanOffTheMainThread() throws {
        guard !terminalCallbackThreadRecorder.callbacksThatRanOffTheMainThread.contains("onBell") else {
            throw ExecutionError(
                "the bell handler ran on SwiftTerm's parse thread, where touching AppKit aborts the process"
            )
        }
    }

    public func startProcessInTerminalView(recordedByteCount: Int) throws {
        guard let view = processTerminalView else {
            throw ExecutionError("no process terminal view created")
        }
        do {
            receivedInputHelper = try ReceivedInputHelper(recordedByteCount: recordedByteCount)
            guard let helper = receivedInputHelper else {
                throw ExecutionError("failed to create received input helper")
            }
            view.startProcess(executable: "/bin/sh", args: ["-c", helper.recordingCommand])
        } catch {
            throw ExecutionError("failed to start process: \(error)")
        }
    }

    public func waitForProcessReadiness() throws {
        guard let helper = receivedInputHelper else {
            throw ExecutionError("no received input helper created")
        }
        try helper.waitUntilReady()
    }

    public func sendShiftReturnToProcess() throws {
        guard let view = processTerminalView else {
            throw ExecutionError("no process terminal view created")
        }
        let event = NSEvent.keyEvent(
            with: .keyDown,
            location: .zero,
            modifierFlags: .shift,
            timestamp: 0,
            windowNumber: 0,
            context: nil,
            characters: "\r",
            charactersIgnoringModifiers: "\r",
            isARepeat: false,
            keyCode: UInt16(kVK_Return)
        )!
        _ = view.sendShiftReturn(for: event)
    }

    public func pressOptionBackspaceInProcessTerminalView() throws {
        try pressInProcessTerminalView(
            modifierFlags: .option,
            characters: "\u{7f}",
            charactersIgnoringModifiers: "\u{7f}",
            keyCode: UInt16(kVK_Delete)
        )
    }

    public func pressOptionReturnInProcessTerminalView() throws {
        try pressInProcessTerminalView(
            modifierFlags: .option,
            characters: "\r",
            charactersIgnoringModifiers: "\r",
            keyCode: UInt16(kVK_Return)
        )
    }

    private static let characterTheUnitedStatesLayoutComposesForOptionQ = "\u{153}"

    public func pressOptionLetterInProcessTerminalView() throws {
        try pressInProcessTerminalView(
            modifierFlags: .option,
            characters: Self.characterTheUnitedStatesLayoutComposesForOptionQ,
            charactersIgnoringModifiers: "q",
            keyCode: UInt16(kVK_ANSI_Q)
        )
    }

    public func pressControlLetterInProcessTerminalView() throws {
        try pressInProcessTerminalView(
            modifierFlags: .control,
            characters: "\u{01}",
            charactersIgnoringModifiers: "a",
            keyCode: UInt16(kVK_ANSI_A)
        )
    }

    private func pressInProcessTerminalView(
        modifierFlags: NSEvent.ModifierFlags,
        characters: String,
        charactersIgnoringModifiers: String,
        keyCode: UInt16
    ) throws {
        guard let view = processTerminalView else {
            throw ExecutionError("no process terminal view created")
        }
        let event = NSEvent.keyEvent(
            with: .keyDown,
            location: .zero,
            modifierFlags: modifierFlags,
            timestamp: 0,
            windowNumber: 0,
            context: nil,
            characters: characters,
            charactersIgnoringModifiers: charactersIgnoringModifiers,
            isARepeat: false,
            keyCode: keyCode
        )!
        view.keyDown(with: event)
    }

    public func assertProcessReceivedBytes(_ expectedBytes: [UInt8]) throws {
        guard let helper = receivedInputHelper else {
            throw ExecutionError("no received input helper created")
        }
        let receivedBytes = try helper.bytes()
        guard receivedBytes == expectedBytes else {
            throw ExecutionError("expected process to receive \(expectedBytes) but got \(receivedBytes)")
        }
    }

    public func assertTerminalViewLeavesOptionToTheKeyboardLayoutExceptOnKeysThatComposeNothing() throws {
        guard let view = standaloneTerminalView else {
            throw ExecutionError("no standalone terminal view created")
        }
        guard view.optionAsMetaKey == false else {
            throw ExecutionError("expected option to be left to the keyboard layout for composable characters")
        }
        guard view.optionAsMetaKeyForFunctionalKeys else {
            throw ExecutionError("expected option to stay meta on keys the layout composes nothing for")
        }
    }

    public func assertTerminalEnvironmentVariables() throws {
        let variables = TerminalEnvironment.variables()

        let termProgram = variables.first { $0.hasPrefix("TERM_PROGRAM=") }
        guard termProgram == "TERM_PROGRAM=ghostty" else {
            throw ExecutionError("expected TERM_PROGRAM=ghostty but got \(termProgram ?? "nil")")
        }

        guard variables.contains("TERM=xterm-256color") else {
            throw ExecutionError("expected TERM=xterm-256color in environment variables")
        }
    }

    public func startRealProcessTree() throws {
        let directory = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("feather-process-tree-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let childPidPath = directory.appendingPathComponent("child.pid").path

        var shellPid: pid_t = 0
        Self.runOnTheMainThreadSwiftTestingDoesNotGuarantee {
            let view = FeatherTerminalView(frame: NSRect(x: 0, y: 0, width: 400, height: 200))
            self.processTreeTestView = view
            view.startProcess(
                executable: "/bin/bash",
                args: ["-c", Self.foregroundJobShellCommand(writingChildProcessIdentifierTo: childPidPath)]
            )
            shellPid = view.process?.shellPid ?? 0
        }

        guard shellPid > 0 else {
            throw ExecutionError("failed to start the test shell")
        }
        try Self.waitUntilRunning(shellPid)

        let childPid = try Self.waitForPid(atPath: childPidPath)
        try Self.waitUntilRunning(childPid)
        processTreeTestChildPid = childPid
    }

    private static let enableJobControlSoANestedCommandGetsItsOwnProcessGroup = "set -m"

    private static func foregroundJobShellCommand(writingChildProcessIdentifierTo path: String) -> String {
        "\(enableJobControlSoANestedCommandGetsItsOwnProcessGroup); sh -c 'echo $$ > \(path); exec sleep 60'"
    }

    public func assertRealProcessTreeIsRunning() throws {
        let (shellPid, childPid) = try realProcessTreePids()
        guard Self.isProcessAlive(shellPid) else {
            throw ExecutionError("expected test shell \(shellPid) to still be running")
        }
        guard Self.isProcessAlive(childPid) else {
            throw ExecutionError("expected foreground child \(childPid) to still be running")
        }
    }

    public func terminateRealProcessTree() throws {
        guard let view = processTreeTestView else {
            throw ExecutionError("no real process tree was started")
        }
        Self.runOnTheMainThreadSwiftTestingDoesNotGuarantee {
            view.terminateProcessTree()
        }
    }

    public func assertRealProcessTreeWasTerminated() throws {
        let (shellPid, childPid) = try realProcessTreePids()
        try Self.waitUntilTerminated(shellPid)
        try Self.waitUntilTerminated(childPid)
    }

    private func realProcessTreePids() throws -> (shellPid: pid_t, childPid: pid_t) {
        guard let shellPid = processTreeTestView?.process?.shellPid, let childPid = processTreeTestChildPid else {
            throw ExecutionError("no real process tree was started")
        }
        return (shellPid, childPid)
    }

    private static func waitForPid(atPath path: String, timeout: TimeInterval = 5) throws -> pid_t {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if let contents = try? String(contentsOfFile: path, encoding: .utf8),
               let pid = pid_t(contents.trimmingCharacters(in: .whitespacesAndNewlines)), pid > 0 {
                return pid
            }
            Thread.sleep(forTimeInterval: 0.025)
        }
        throw ExecutionError("timeout waiting for child pid file at \(path)")
    }

    private static let bsdProcessStatusZombie: UInt32 = 5

    private static func isProcessAlive(_ pid: pid_t) -> Bool {
        processTableEntryExists(for: pid) && !hasExitedWithoutBeingReaped(pid)
    }

    private static func processTableEntryExists(for pid: pid_t) -> Bool {
        kill(pid, 0) == 0
    }

    private static func hasExitedWithoutBeingReaped(_ pid: pid_t) -> Bool {
        guard let status = bsdProcessStatus(of: pid) else { return true }
        return status == bsdProcessStatusZombie
    }

    private static func bsdProcessStatus(of pid: pid_t) -> UInt32? {
        var info = proc_bsdinfo()
        let size = Int32(MemoryLayout<proc_bsdinfo>.size)
        let written = withUnsafeMutablePointer(to: &info) {
            proc_pidinfo(pid, PROC_PIDTBSDINFO, 0, $0, size)
        }
        guard written == size else { return nil }
        return info.pbi_status
    }

    private static func runOnTheMainThreadSwiftTestingDoesNotGuarantee(_ work: () -> Void) {
        if Thread.isMainThread {
            work()
        } else {
            DispatchQueue.main.sync(execute: work)
        }
    }

    private static func waitUntilRunning(_ pid: pid_t, timeout: TimeInterval = 5) throws {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if isProcessAlive(pid) { return }
            Thread.sleep(forTimeInterval: 0.025)
        }
        throw ExecutionError("timeout waiting for process \(pid) to start")
    }

    private static func waitUntilTerminated(_ pid: pid_t, timeout: TimeInterval = 5) throws {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if !isProcessAlive(pid) { return }
            Thread.sleep(forTimeInterval: 0.025)
        }
        throw ExecutionError("timeout waiting for process \(pid) to terminate")
    }

    public func feedTerminalWithKittyEnableSequence() throws {
        guard let view = standaloneTerminalView else {
            throw ExecutionError("no standalone terminal view created")
        }
        view.feed(text: "\u{1b}[>1u")
    }

    public func sendShiftReturnToTerminalAndStoreResult() throws {
        guard let view = standaloneTerminalView else {
            throw ExecutionError("no standalone terminal view created")
        }
        let event = NSEvent.keyEvent(
            with: .keyDown,
            location: .zero,
            modifierFlags: .shift,
            timestamp: 0,
            windowNumber: 0,
            context: nil,
            characters: "\r",
            charactersIgnoringModifiers: "\r",
            isARepeat: false,
            keyCode: UInt16(kVK_Return)
        )!
        lastShiftReturnHandled = view.sendShiftReturn(for: event)
    }

    public func assertLastShiftReturnWasNotHandled() throws {
        guard let handled = lastShiftReturnHandled else {
            throw ExecutionError("no shift return result stored")
        }
        guard handled == false else {
            throw ExecutionError("expected shift return to not be handled but it was")
        }
    }

    public func assertShiftReturnNotPressedWithReturnAlone() throws {
        let event = NSEvent.keyEvent(
            with: .keyDown,
            location: .zero,
            modifierFlags: [],
            timestamp: 0,
            windowNumber: 0,
            context: nil,
            characters: "\r",
            charactersIgnoringModifiers: "\r",
            isARepeat: false,
            keyCode: UInt16(kVK_Return)
        )!
        guard !ShiftReturn.isPressed(in: event) else {
            throw ExecutionError("expected shift return not pressed for plain return")
        }
    }

    public func assertShiftReturnPressedWithReturnShiftAndCapsLock() throws {
        let event = NSEvent.keyEvent(
            with: .keyDown,
            location: .zero,
            modifierFlags: [.shift, .capsLock],
            timestamp: 0,
            windowNumber: 0,
            context: nil,
            characters: "\r",
            charactersIgnoringModifiers: "\r",
            isARepeat: false,
            keyCode: UInt16(kVK_Return)
        )!
        guard ShiftReturn.isPressed(in: event) else {
            throw ExecutionError("expected shift return pressed for return+shift+capslock")
        }
    }

    public func assertShiftReturnNotPressedWithReturnShiftAndCommand() throws {
        let event = NSEvent.keyEvent(
            with: .keyDown,
            location: .zero,
            modifierFlags: [.shift, .command],
            timestamp: 0,
            windowNumber: 0,
            context: nil,
            characters: "\r",
            charactersIgnoringModifiers: "\r",
            isARepeat: false,
            keyCode: UInt16(kVK_Return)
        )!
        guard !ShiftReturn.isPressed(in: event) else {
            throw ExecutionError("expected shift return not pressed for return+shift+command")
        }
    }

    public func assertShiftReturnNotPressedWithReturnShiftAndOption() throws {
        let event = NSEvent.keyEvent(
            with: .keyDown,
            location: .zero,
            modifierFlags: [.shift, .option],
            timestamp: 0,
            windowNumber: 0,
            context: nil,
            characters: "\r",
            charactersIgnoringModifiers: "\r",
            isARepeat: false,
            keyCode: UInt16(kVK_Return)
        )!
        guard !ShiftReturn.isPressed(in: event) else {
            throw ExecutionError("expected shift return not pressed for return+shift+option")
        }
    }

    public func assertShiftReturnNotPressedWithReturnShiftAndControl() throws {
        let event = NSEvent.keyEvent(
            with: .keyDown,
            location: .zero,
            modifierFlags: [.shift, .control],
            timestamp: 0,
            windowNumber: 0,
            context: nil,
            characters: "\r",
            charactersIgnoringModifiers: "\r",
            isARepeat: false,
            keyCode: UInt16(kVK_Return)
        )!
        guard !ShiftReturn.isPressed(in: event) else {
            throw ExecutionError("expected shift return not pressed for return+shift+control")
        }
    }

    public func assertShiftOnAKeyNotPressed() throws {
        let event = NSEvent.keyEvent(
            with: .keyDown,
            location: .zero,
            modifierFlags: .shift,
            timestamp: 0,
            windowNumber: 0,
            context: nil,
            characters: "a",
            charactersIgnoringModifiers: "a",
            isARepeat: false,
            keyCode: UInt16(kVK_ANSI_A)
        )!
        guard !ShiftReturn.isPressed(in: event) else {
            throw ExecutionError("expected shift return not pressed for shift+a key")
        }
    }

    public func assertThatSessionEndingCommandMatchesLine(_ line: String) throws {
        guard SessionEndingCommand.matches(line) else {
            throw ExecutionError("expected session ending command to match line '\(line)'")
        }
    }

    public func assertThatSessionEndingCommandDoesNotMatchLine(_ line: String) throws {
        guard !SessionEndingCommand.matches(line) else {
            throw ExecutionError("expected session ending command to not match line '\(line)'")
        }
    }

    public func assertThatSessionEndingCommandIsSubmittedInTypedText(_ text: String) throws {
        let bytes = Array(text.utf8)
        guard SessionEndingCommand.isSubmitted(in: bytes[...]) else {
            throw ExecutionError("expected session ending command to be submitted in typed text '\(text)'")
        }
    }

    public func assertThatSessionEndingCommandIsNotSubmittedInTypedText(_ text: String) throws {
        let bytes = Array(text.utf8)
        guard !SessionEndingCommand.isSubmitted(in: bytes[...]) else {
            throw ExecutionError("expected session ending command to not be submitted in typed text '\(text)'")
        }
    }

    public func assertThatSessionEndingCommandIsSubmittedInPastedText(_ text: String) throws {
        var bytes = EscapeSequences.bracketedPasteStart
        bytes.append(contentsOf: Array(text.utf8))
        bytes.append(contentsOf: EscapeSequences.bracketedPasteEnd)
        guard SessionEndingCommand.isSubmitted(in: bytes[...]) else {
            throw ExecutionError("expected session ending command to be submitted in pasted text '\(text)'")
        }
    }

    public func assertThatSessionEndingCommandIsNotSubmittedInPastedText(_ text: String) throws {
        var bytes = EscapeSequences.bracketedPasteStart
        bytes.append(contentsOf: Array(text.utf8))
        bytes.append(contentsOf: EscapeSequences.bracketedPasteEnd)
        guard !SessionEndingCommand.isSubmitted(in: bytes[...]) else {
            throw ExecutionError("expected session ending command to not be submitted in pasted text '\(text)'")
        }
    }

    public func createWindowWithTerminalView() {
        let terminalView = FeatherTerminalView(frame: NSRect(x: 0, y: 0, width: 400, height: 200))
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 400, height: 200),
            styleMask: [.titled],
            backing: .buffered,
            defer: true
        )
        window.contentView?.addSubview(terminalView)
        standaloneTerminalView = terminalView
        testWindow = window
    }

    public func addTextFieldToWindowAndMakeFirstResponder() throws {
        guard let window = testWindow else {
            throw ExecutionError("no test window created")
        }
        let textField = NSTextField(frame: NSRect(x: 0, y: 0, width: 100, height: 20))
        window.contentView?.addSubview(textField)
        window.makeFirstResponder(textField)
    }

    public func assertFocusedTerminalViewFoundInWindow() throws {
        guard let window = testWindow else {
            throw ExecutionError("no test window created")
        }
        let found = FocusedTerminalView.inside(window)
        guard found === standaloneTerminalView else {
            throw ExecutionError("expected focused terminal view to be found")
        }
    }

    public func assertFocusedTerminalViewNotFoundInWindow() throws {
        guard let window = testWindow else {
            throw ExecutionError("no test window created")
        }
        let found = FocusedTerminalView.inside(window)
        guard found == nil else {
            throw ExecutionError("expected focused terminal view to not be found but it was")
        }
    }

    public func createShortcutActionDispatcher() {
        shortcutActionDispatcher = ShortcutActionDispatcher(
            isASheetAlreadyOnScreen: { [weak self] in self?.isASheetOnScreen ?? false },
            afterTheMenuBarHasHadItsChance: { [weak self] work in self?.workWaitingOnTheMenuBarGracePeriod.append(work) },
            performAction: { [weak self] action in
                self?.shortcutActionRunCounts[action, default: 0] += 1
            }
        )
    }

    public func showASheetOnTheWindow() {
        isASheetOnScreen = true
    }

    public func closeTheSheetOnTheWindow() {
        isASheetOnScreen = false
    }

    public func setCurrentEventToKeyPress(characters: String, modifiers: [String]) throws {
        syntheticEventTimestampCounter += 1
        let modifierFlags = try keyModifiers(fromNames: modifiers).nsEventModifierFlags
        currentEvent = NSEvent.keyEvent(
            with: .keyDown,
            location: .zero,
            modifierFlags: modifierFlags,
            timestamp: TimeInterval(syntheticEventTimestampCounter),
            windowNumber: 0,
            context: nil,
            characters: characters,
            charactersIgnoringModifiers: characters,
            isARepeat: false,
            keyCode: 0
        )!
    }

    public func setCurrentEventToMouseClick() {
        currentEvent = NSEvent.mouseEvent(
            with: .leftMouseUp,
            location: .zero,
            modifierFlags: [],
            timestamp: 0,
            windowNumber: 0,
            context: nil,
            eventNumber: 1,
            clickCount: 1,
            pressure: 1
        )!
    }

    public func dispatchShortcutActionForCurrentEvent(_ name: String) throws {
        guard let dispatcher = shortcutActionDispatcher else {
            throw ExecutionError("no shortcut action dispatcher created")
        }
        let action = try shortcutAction(forName: name)
        dispatcher.dispatch(action, causedBy: currentEvent)
    }

    public func assertThatShortcutActionRunCount(_ name: String, equals expected: Int) throws {
        let action = try shortcutAction(forName: name)
        let actual = shortcutActionRunCounts[action] ?? 0
        guard actual == expected else {
            throw ExecutionError("expected shortcut action \"\(name)\" run count \(expected) but got \(actual)")
        }
    }

    public func dispatchShortcutActionFromTheKeyMonitor(_ name: String) throws {
        guard let dispatcher = shortcutActionDispatcher else {
            throw ExecutionError("no shortcut action dispatcher created")
        }
        guard let event = currentEvent else {
            throw ExecutionError("no current event set")
        }
        let action = try shortcutAction(forName: name)
        dispatcher.dispatchUnlessTheMenuBarDispatchesFirst(action, causedBy: event)
    }

    public func letTheMenuBarGracePeriodElapse() throws {
        guard !workWaitingOnTheMenuBarGracePeriod.isEmpty else {
            throw ExecutionError("no work waiting on the menu bar grace period")
        }
        let queue = workWaitingOnTheMenuBarGracePeriod
        workWaitingOnTheMenuBarGracePeriod = []
        for work in queue {
            work()
        }
    }

    public func assertThatAMenuItemIdentifiedForActionResolvesBackToIt(_ name: String) throws {
        let action = try shortcutAction(forName: name)
        let menuItem = NSMenuItem()
        menuItem.identifier = ShortcutMenu.identifier(for: action)
        let resolvedAction = ShortcutMenu.action(forMenuItem: menuItem)
        guard resolvedAction == action else {
            throw ExecutionError("expected menu item identified for action \"\(name)\" to resolve back to that action but got \(String(describing: resolvedAction))")
        }
    }

    public func assertThatAMenuItemWithoutAShortcutIdentifierResolvesToNoAction() throws {
        let menuItem = NSMenuItem()
        let resolvedAction = ShortcutMenu.action(forMenuItem: menuItem)
        guard resolvedAction == nil else {
            throw ExecutionError("expected menu item without shortcut identifier to resolve to no action but got \(String(describing: resolvedAction))")
        }
    }
}


final class TerminalCallbackThreadRecorder: @unchecked Sendable {
    private let state = NSLock()
    private var offThreadCallbackNames: Set<String> = []

    var callbacksThatRanOffTheMainThread: [String] {
        state.lock()
        defer { state.unlock() }
        return offThreadCallbackNames.sorted()
    }

    func recordThatCallbackRan(named name: String, onMainThread isMainThread: Bool) {
        guard !isMainThread else { return }
        state.lock()
        defer { state.unlock() }
        offThreadCallbackNames.insert(name)
    }
}


func firstTableView(under view: NSView) -> NSTableView? {
    if let tableView = view as? NSTableView { return tableView }
    for subview in view.subviews {
        if let found = firstTableView(under: subview) { return found }
    }
    return nil
}


final class OffMainThreadRenderCounter: @unchecked Sendable {
    private let state = NSLock()
    private var observedRenderCount = 0

    var renderCount: Int {
        state.lock()
        defer { state.unlock() }
        return observedRenderCount
    }

    func recordOneRender() {
        state.lock()
        defer { state.unlock() }
        observedRenderCount += 1
    }
}
