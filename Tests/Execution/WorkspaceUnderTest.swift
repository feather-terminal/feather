import Foundation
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

public final class WorkspaceUnderTest {
    public static let startDate = Date(timeIntervalSince1970: 1_790_164_800)
    public static let homeDirectory = "/Users/tester"
    public static let timeZone = TimeZone(secondsFromGMT: 2 * 3600)!

    public let clock: LegacyTestClock
    public let terminalSessionFactory: LegacyFakeTerminalSessionFactory
    public let notifier = LegacyRecordingAttentionNotifier()
    public let confirmationPresenter = LegacyAnsweringConfirmationPresenter()
    public let identifierGenerator = SequentialIdentifierGenerator()
    public let claudeSessionReader = LegacyFakeClaudeSessionReader()
    public let codexSessionReader = LegacyFakeCodexSessionReader()
    public let snapshotRootDirectory: URL
    public let store: InstrumentedSnapshotStore
    public let tabController: TabController
    public let restorer: TabRestorer
    public let workspace: Workspace

    public private(set) var sidebarRows: [SidebarRowState] = []
    public private(set) var windowTitle = "Feather"
    public private(set) var shownTabIds: [UUID] = []

    public var isApplicationFocused = true

    public init(scenario: String? = nil) {
        let relativePath = scenario ?? "scratch/\(UUID().uuidString)"
        snapshotRootDirectory = Self.outputDirectory.appendingPathComponent(relativePath)
        try? FileManager.default.removeItem(at: snapshotRootDirectory)
        try? FileManager.default.createDirectory(
            at: snapshotRootDirectory,
            withIntermediateDirectories: true
        )

        clock = LegacyTestClock(startingAt: Self.startDate)
        terminalSessionFactory = LegacyFakeTerminalSessionFactory()
        store = InstrumentedSnapshotStore(
            store: SnapshotStore(rootDirectory: snapshotRootDirectory, timeZone: Self.timeZone)
        )
        tabController = TabController(
            terminalSessionFactory: terminalSessionFactory,
            identifierGenerator: identifierGenerator,
            clock: clock,
            fallbackDirectory: Self.homeDirectory
        )
        let agentSessionReader = AgentSessionReader(
            claudeSessionReader: claudeSessionReader, codexSessionReader: codexSessionReader
        )
        restorer = TabRestorer(
            tabController: tabController,
            store: store,
            agentSessionReader: agentSessionReader
        )
        workspace = Workspace(
            tabController: tabController,
            attentionMonitor: AttentionMonitor(tabController: tabController, clock: clock),
            notifier: notifier,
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
            backgroundRunner: LegacyImmediateBackgroundRunner(),
            snapshotBrowserPresenter: SnapshotBrowserPresenter(
                store: store,
                restorer: restorer,
                failurePresenter: confirmationPresenter
            ),
            sessionBrowserPresenter: SessionBrowserPresenter(
                store: store,
                restorer: restorer,
                failurePresenter: confirmationPresenter
            ),
            clock: clock
        )
    }

    public static var outputDirectory: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("output")
    }

    public static var fixturesDirectory: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Fixtures")
    }

    public func start() {
        workspace.isApplicationFocused = { [weak self] in self?.isApplicationFocused ?? false }
        workspace.onSidebarChanged = { [weak self] rows in self?.sidebarRows = rows }
        workspace.onActiveTabChanged = { [weak self] tab in
            guard let tab else { return }
            self?.shownTabIds.append(tab.id)
        }
        workspace.onWindowTitleChanged = { [weak self] title in self?.windowTitle = title }
        workspace.start()
    }

    public func session(ofTabAt index: Int) -> LegacyFakeTerminalSession {
        workspace.tabs[index].session as! LegacyFakeTerminalSession
    }

    public func clickRow(at index: Int) {
        workspace.activateTab(at: index)
    }

    public func closeTab(at index: Int) {
        workspace.requestClose(of: workspace.tabs[index])
    }

    public func renameTab(at index: Int, to title: String) {
        workspace.renameTab(workspace.tabs[index], to: title)
    }

    public func snapshotFilePaths() -> [String] {
        let urls = FixtureComparison.regularFileURLs(under: snapshotRootDirectory)
        let prefix = snapshotRootDirectory.standardizedFileURL.path + "/"
        return urls.map { $0.standardizedFileURL.path.replacingOccurrences(of: prefix, with: "") }.sorted()
    }
}
