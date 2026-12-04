import Foundation
import Testing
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
import Execution

struct SnapshotLegacyTests {
    @Test
    func closingATabWritesAWindowSnapshotCoveringEveryTabIncludingTheClosingOne() throws {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()

        // When
        app.closeTab(at: 0)

        // Then
        let references = app.store.listWindowSnapshots()
        #expect(references.count == 1)
        let window = try app.store.readWindowSnapshot(id: references[0].id)
        let names = try window.tabSnapshotIds.map { try app.store.readTabSnapshot(id: $0).name }
        #expect(names == ["Tab 1", "Tab 2"])
    }

    @Test
    func closingATabWritesItsTabSnapshot() throws {
        // Given
        let app = WorkspaceUnderTest(scenario: "closing-a-tab")
        app.start()
        app.workspace.openTab()
        app.session(ofTabAt: 0).workingDirectory = "/Users/tester/projects/feather"

        // When
        app.closeTab(at: 0)

        // Then
        #expect(app.workspace.tabCount == 0)
        #expect(FixtureComparison.differencesAgainstFixture(of: app, scenario: "closing-a-tab") == [])
    }

    @Test
    func quittingWritesOneWindowSnapshotNamingEveryTabInSidebarOrder() throws {
        // Given
        let app = WorkspaceUnderTest(scenario: "quitting-with-three-tabs")
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        app.workspace.openTab()

        // When
        app.workspace.requestQuit { _ in }

        // Then
        let references = app.store.listWindowSnapshots()
        #expect(references.count == 1)
        let window = try app.store.readWindowSnapshot(id: references[0].id)
        let names = try window.tabSnapshotIds.map { try app.store.readTabSnapshot(id: $0).name }
        #expect(names == ["Tab 1", "Tab 2", "Tab 3"])
        #expect(FixtureComparison.differencesAgainstFixture(of: app, scenario: "quitting-with-three-tabs") == [])
    }

    @Test
    func askingForASnapshotWritesOneOnlyWhenTheConfirmationIsAccepted() throws {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        app.confirmationPresenter.answer = false

        // When
        app.workspace.requestWindowSnapshot()
        let promptsAfterCancelling = app.confirmationPresenter.prompts
        app.confirmationPresenter.answer = true
        app.workspace.requestWindowSnapshot()

        // Then
        #expect(promptsAfterCancelling == [
            LegacyAnsweringConfirmationPresenter.Prompt(
                message: "Snapshot this window?",
                detail: "2 tabs will be saved."
            )
        ])
        let references = app.store.listWindowSnapshots()
        #expect(references.count == 1)
        let window = try app.store.readWindowSnapshot(id: references[0].id)
        let names = try window.tabSnapshotIds.map { try app.store.readTabSnapshot(id: $0).name }
        #expect(names == ["Tab 1", "Tab 2"])
    }

    @Test
    func askingForASnapshotWithNoTabsOpenAsksNothing() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()

        // When
        app.workspace.requestWindowSnapshot()

        // Then
        #expect(app.confirmationPresenter.prompts.isEmpty)
        #expect(app.store.listWindowSnapshots().isEmpty)
    }

    @Test
    func everyHourlySnapshotNamesEveryTabInSidebarOrder() throws {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        app.workspace.openTab()

        // When
        app.clock.advance(by: Tuning.snapshotInterval * 2)

        // Then
        let references = app.store.listWindowSnapshots()
        #expect(references.count == 2)
        for reference in references {
            let window = try app.store.readWindowSnapshot(id: reference.id)
            let names = try window.tabSnapshotIds.map { try app.store.readTabSnapshot(id: $0).name }
            #expect(names == ["Tab 1", "Tab 2", "Tab 3"])
        }
    }

    @Test
    func aTabThatStartedClaudeIsRecordedOnTheNextHourlySnapshot() throws {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.clock.advance(by: Tuning.snapshotInterval)
        let session = ClaudeSession(
            sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc",
            workingDirectory: "/Users/tester/projects/notes",
            transcriptPath: "/Users/tester/.claude/projects/-Users-tester/874c2fd1.jsonl"
        )

        // When
        app.session(ofTabAt: 0).shellProcessIdentifier = 4242
        app.claudeSessionReader.sessionsByShellProcessIdentifier[4242] = session
        app.claudeSessionReader.transcriptPathsThatExist = [session.transcriptPath]
        app.clock.advance(by: Tuning.snapshotInterval)

        // Then
        let tabSnapshots = try app.store.listTabSnapshots().map { try app.store.readTabSnapshot(id: $0.id) }
        #expect(tabSnapshots.map(\.claudeSession?.sessionId) == [nil, session.sessionId])
    }

    @Test
    func aTabWithNoAgentHasNoLastActiveTime() throws {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()

        // When
        app.clock.advance(by: Tuning.snapshotInterval)

        // Then
        let tabSnapshots = try app.store.listTabSnapshots().map { try app.store.readTabSnapshot(id: $0.id) }
        #expect(tabSnapshots.map(\.lastActiveAt) == [nil])
    }

    @Test
    func aTabWithAnAgentKeepsTheTimeItWasOpenedAsItsLastActiveTime() throws {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        let openedAt = app.clock.now()
        app.session(ofTabAt: 0).shellProcessIdentifier = 4242
        app.claudeSessionReader.sessionsByShellProcessIdentifier[4242] = ClaudeSession(
            sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc",
            workingDirectory: "/Users/tester/projects/notes",
            transcriptPath: "/Users/tester/.claude/projects/-Users-tester/874c2fd1.jsonl"
        )
        app.claudeSessionReader.transcriptPathsThatExist = [
            "/Users/tester/.claude/projects/-Users-tester/874c2fd1.jsonl"
        ]

        // When
        app.clock.advance(by: Tuning.snapshotInterval * 2)

        // Then
        let tabSnapshots = try app.store.listTabSnapshots().map { try app.store.readTabSnapshot(id: $0.id) }
        #expect(tabSnapshots.map(\.lastActiveAt) == [openedAt, openedAt])
    }

    @Test
    func aTabWithAnAgentThatWentQuietLongBeforeTheSnapshotIsLastActiveWhenItWentQuiet() throws {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.session(ofTabAt: 0).shellProcessIdentifier = 4242
        app.claudeSessionReader.sessionsByShellProcessIdentifier[4242] = ClaudeSession(
            sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc",
            workingDirectory: "/Users/tester/projects/notes",
            transcriptPath: "/Users/tester/.claude/projects/-Users-tester/874c2fd1.jsonl"
        )
        app.claudeSessionReader.transcriptPathsThatExist = [
            "/Users/tester/.claude/projects/-Users-tester/874c2fd1.jsonl"
        ]
        app.clock.advance(by: 60)
        let wentQuietAt = app.clock.now()
        app.session(ofTabAt: 0).lastOutputAt = wentQuietAt

        // When
        app.clock.advance(by: Tuning.snapshotInterval)

        // Then
        let tabSnapshots = try app.store.listTabSnapshots().map { try app.store.readTabSnapshot(id: $0.id) }
        #expect(tabSnapshots.map(\.lastActiveAt) == [wentQuietAt])
    }

    @Test
    func theOutputAShellPrintsWhenItStartsIsNotActivity() throws {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        let openedAt = app.clock.now()
        app.session(ofTabAt: 0).shellProcessIdentifier = 4242
        app.claudeSessionReader.sessionsByShellProcessIdentifier[4242] = ClaudeSession(
            sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc",
            workingDirectory: "/Users/tester/projects/notes",
            transcriptPath: "/Users/tester/.claude/projects/-Users-tester/874c2fd1.jsonl"
        )
        app.claudeSessionReader.transcriptPathsThatExist = [
            "/Users/tester/.claude/projects/-Users-tester/874c2fd1.jsonl"
        ]

        // When
        app.clock.advance(by: Tuning.startupQuietPeriod)
        app.session(ofTabAt: 0).lastOutputAt = app.clock.now()
        app.clock.advance(by: Tuning.snapshotInterval)

        // Then
        let tabSnapshots = try app.store.listTabSnapshots().map { try app.store.readTabSnapshot(id: $0.id) }
        #expect(tabSnapshots.map(\.lastActiveAt) == [openedAt])
    }

    @Test
    func aStoreThatRefusesToWriteRefusesTheClose() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        let session = app.session(ofTabAt: 0)

        // When
        app.store.refusesWrites = true
        app.closeTab(at: 0)

        // Then
        #expect(app.workspace.tabCount == 1)
        #expect(session.isTerminated == false)
        #expect(app.confirmationPresenter.failures.map(\.message) == [
            "Could not save a snapshot of tab “Tab 1”."
        ])
    }

    @Test
    func restoringATabBringsBackItsNameIdentifierAndDirectory() throws {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        let originalTabId = app.workspace.tabs[0].id
        app.renameTab(at: 0, to: "notes")
        app.session(ofTabAt: 0).workingDirectory = "/Users/tester/projects/notes"
        app.closeTab(at: 0)

        // When
        try app.restorer.restoreTab(tabSnapshotId: app.store.listTabSnapshots()[0].id)

        // Then
        #expect(app.workspace.tabs.map(\.id) == [originalTabId])
        #expect(app.workspace.tabs.map(\.title) == ["notes"])
        #expect(app.session(ofTabAt: 0).sentLines == [])
        #expect(app.session(ofTabAt: 0).startedDirectories == ["/Users/tester/projects/notes"])
    }

    @Test
    func restoringAWindowBringsBackEveryTabInOrder() throws {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        app.workspace.openTab()
        app.workspace.recordWindowSnapshot()
        for tab in app.workspace.tabs.reversed() {
            app.workspace.requestClose(of: tab)
        }

        // When
        try app.restorer.restoreWindow(windowSnapshotId: app.store.listWindowSnapshots()[0].id)

        // Then
        #expect(app.workspace.tabs.map(\.title) == ["Tab 1", "Tab 2", "Tab 3"])
    }

    @Test
    func theBrowserRestoresTheSelectedWindowOnlyAfterOneIsSelected() throws {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        app.workspace.recordWindowSnapshot()
        for tab in app.workspace.tabs.reversed() {
            app.workspace.requestClose(of: tab)
        }
        app.workspace.snapshotBrowserPresenter.loadWindowSnapshots()

        // When
        app.workspace.snapshotBrowserPresenter.restoreSelectedWindow()

        // Then
        #expect(app.workspace.tabCount == 0)

        // When
        app.workspace.snapshotBrowserPresenter.selectWindowSnapshot(at: 0)
        app.workspace.snapshotBrowserPresenter.restoreSelectedWindow()

        // Then
        #expect(app.workspace.tabs.map(\.title) == ["Tab 1", "Tab 2"])
    }

    @Test
    func restoringTheSameTabTwiceGivesTheSecondCopyItsOwnIdentifier() throws {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        let originalTabId = app.workspace.tabs[0].id
        app.closeTab(at: 0)
        let tabSnapshotId = app.store.listTabSnapshots()[0].id

        // When
        try app.restorer.restoreTab(tabSnapshotId: tabSnapshotId)
        try app.restorer.restoreTab(tabSnapshotId: tabSnapshotId)

        // Then
        #expect(app.workspace.tabs[0].id == originalTabId)
        #expect(app.workspace.tabs[1].id != originalTabId)

        // When
        app.workspace.recordWindowSnapshot()

        // Then
        #expect(Set(app.store.listTabSnapshots().compactMap(\.tabId)).count == 2)
    }

    @Test
    func restoringATabWithALiveClaudeSessionResumesItForked() throws {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        let session = ClaudeSession(
            sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc",
            workingDirectory: "/Users/tester/projects/notes",
            transcriptPath: "/Users/tester/.claude/projects/-Users-tester/874c2fd1.jsonl"
        )
        app.session(ofTabAt: 0).shellProcessIdentifier = 4242
        app.claudeSessionReader.sessionsByShellProcessIdentifier[4242] = session
        app.claudeSessionReader.transcriptPathsThatExist = [session.transcriptPath]
        app.closeTab(at: 0)

        // When
        try app.restorer.restoreTab(tabSnapshotId: app.store.listTabSnapshots()[0].id)

        // Then
        #expect(app.session(ofTabAt: 0).sentLines == [
            "cd /Users/tester/projects/notes && claude --resume 874c2fd1-6528-4160-8452-d655ecd863cc --fork-session"
        ])
    }

    @Test
    func restoringATabWhoseTranscriptIsGoneSaysSoAndLaunchesNothing() throws {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.session(ofTabAt: 0).shellProcessIdentifier = 4242
        app.claudeSessionReader.sessionsByShellProcessIdentifier[4242] = ClaudeSession(
            sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc",
            workingDirectory: "/Users/tester/projects/notes",
            transcriptPath: "/Users/tester/.claude/projects/-Users-tester/874c2fd1.jsonl"
        )
        app.closeTab(at: 0)

        // When
        try app.restorer.restoreTab(tabSnapshotId: app.store.listTabSnapshots()[0].id)

        // Then
        #expect(app.session(ofTabAt: 0).sentLines == [
            "echo \"The Claude session in this tab is gone — its transcript no longer exists.\""
        ])
    }

    @Test
    func aResumedClaudeThatWroteNoTranscriptYetKeepsTheSessionTheTabWasRestoredFrom() throws {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        let session = ClaudeSession(
            sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc",
            workingDirectory: "/Users/tester/projects/notes",
            transcriptPath: "/Users/tester/.claude/projects/-Users-tester/874c2fd1.jsonl"
        )
        app.session(ofTabAt: 0).shellProcessIdentifier = 4242
        app.claudeSessionReader.sessionsByShellProcessIdentifier[4242] = session
        app.claudeSessionReader.transcriptPathsThatExist = [session.transcriptPath]
        app.closeTab(at: 0)
        try app.restorer.restoreTab(tabSnapshotId: app.store.listTabSnapshots()[0].id)
        app.session(ofTabAt: 0).shellProcessIdentifier = 4343
        app.claudeSessionReader.sessionsByShellProcessIdentifier[4343] = ClaudeSession(
            sessionId: "1a0b0f2e-0000-4000-8000-000000000001",
            workingDirectory: "/Users/tester/projects/notes",
            transcriptPath: "/Users/tester/.claude/projects/-Users-tester/1a0b0f2e.jsonl"
        )
        app.clock.advance(by: 60)
        app.session(ofTabAt: 0).lastOutputAt = app.clock.now()

        // When
        app.workspace.recordWindowSnapshot()

        // Then
        let windowReferences = app.store.listWindowSnapshots()
        let window = try app.store.readWindowSnapshot(id: windowReferences[windowReferences.count - 1].id)
        let tabSnapshot = try app.store.readTabSnapshot(id: window.tabSnapshotIds[0])
        #expect(tabSnapshot.claudeSession?.sessionId == "874c2fd1-6528-4160-8452-d655ecd863cc")
    }

    @Test
    func collectingDropsExpiredSnapshots() throws {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.stop()
        app.workspace.recordWindowSnapshot()
        app.clock.advance(by: Tuning.snapshotRetention + Tuning.snapshotInterval)
        app.workspace.recordWindowSnapshot()

        // When
        SnapshotCollector(store: app.store, clock: app.clock).collect()

        // Then
        #expect(app.store.listWindowSnapshots().count == 1)
        #expect(app.store.listTabSnapshots().count == 1)
    }

    @Test
    func startingDeletesAnyLegacyScrollbackLeftOverFromAnOlderVersion() throws {
        // Given
        let app = WorkspaceUnderTest()
        let legacyDirectory = app.snapshotRootDirectory.appendingPathComponent("tab_content_snapshots")
        try FileManager.default.createDirectory(at: legacyDirectory, withIntermediateDirectories: true)
        try Data("old scrollback".utf8).write(to: legacyDirectory.appendingPathComponent("leftover.txt"))

        // When
        app.start()

        // Then
        #expect(!FileManager.default.fileExists(atPath: legacyDirectory.path))
    }

    @Test
    func reorderingTabsWritesNoSnapshot() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        app.workspace.openTab()

        // When
        app.workspace.moveTab(fromIndex: 0, toIndex: 2)

        // Then
        #expect(app.store.listWindowSnapshots().isEmpty)
        #expect(app.store.listTabSnapshots().isEmpty)
    }

    @Test
    func aSnapshotTakenAfterReorderingTabsReflectsTheNewOrder() throws {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        app.workspace.openTab()

        // When
        app.workspace.moveTab(fromIndex: 0, toIndex: 2)
        app.workspace.recordWindowSnapshot()

        // Then
        let references = app.store.listWindowSnapshots()
        #expect(references.count == 1)
        let window = try app.store.readWindowSnapshot(id: references[0].id)
        let names = try window.tabSnapshotIds.map { try app.store.readTabSnapshot(id: $0).name }
        #expect(names == ["Tab 2", "Tab 3", "Tab 1"])
    }
}
