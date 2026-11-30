import Foundation
@testable import FeatherCore

final class WorkspaceUnderTest {
    static let startDate = Date(timeIntervalSince1970: 1_790_164_800)
    static let homeDirectory = "/Users/tester"
    static let timeZone = TimeZone(secondsFromGMT: 2 * 3600)!

    let clock: TestClock
    let terminalSessionFactory: FakeTerminalSessionFactory
    let notifier = RecordingAttentionNotifier()
    let confirmationPresenter = AnsweringConfirmationPresenter()
    let identifierGenerator = SequentialIdentifierGenerator()
    let claudeSessionReader = FakeClaudeSessionReader()
    let codexSessionReader = FakeCodexSessionReader()
    let snapshotRootDirectory: URL
    let store: InstrumentedSnapshotStore
    let tabController: TabController
    let restorer: TabRestorer
    let workspace: Workspace

    private(set) var sidebarRows: [SidebarRowState] = []
    private(set) var windowTitle = "Feather"
    private(set) var shownTabIds: [UUID] = []

    var isApplicationFocused = true

    init(scenario: String? = nil) {
        let relativePath = scenario ?? "scratch/\(UUID().uuidString)"
        snapshotRootDirectory = Self.outputDirectory.appendingPathComponent(relativePath)
        try? FileManager.default.removeItem(at: snapshotRootDirectory)
        try? FileManager.default.createDirectory(
            at: snapshotRootDirectory,
            withIntermediateDirectories: true
        )

        clock = TestClock(startingAt: Self.startDate)
        terminalSessionFactory = FakeTerminalSessionFactory()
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
            backgroundRunner: ImmediateBackgroundRunner(),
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

    static var outputDirectory: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("output")
    }

    static var fixturesDirectory: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Fixtures")
    }

    func start() {
        workspace.isApplicationFocused = { [weak self] in self?.isApplicationFocused ?? false }
        workspace.onSidebarChanged = { [weak self] rows in self?.sidebarRows = rows }
        workspace.onActiveTabChanged = { [weak self] tab in
            guard let tab else { return }
            self?.shownTabIds.append(tab.id)
        }
        workspace.onWindowTitleChanged = { [weak self] title in self?.windowTitle = title }
        workspace.start()
    }

    func session(ofTabAt index: Int) -> FakeTerminalSession {
        workspace.tabs[index].session as! FakeTerminalSession
    }

    func clickRow(at index: Int) {
        workspace.activateTab(at: index)
    }

    func closeTab(at index: Int) {
        workspace.requestClose(of: workspace.tabs[index])
    }

    func renameTab(at index: Int, to title: String) {
        workspace.renameTab(workspace.tabs[index], to: title)
    }

    func snapshotFilePaths() -> [String] {
        let urls = FixtureComparison.regularFileURLs(under: snapshotRootDirectory)
        let prefix = snapshotRootDirectory.standardizedFileURL.path + "/"
        return urls.map { $0.standardizedFileURL.path.replacingOccurrences(of: prefix, with: "") }.sorted()
    }
}
