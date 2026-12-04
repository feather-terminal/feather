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

struct SessionBrowserPresenterLegacyTests {
    @Test
    func aTabWithNoAgentNeverAppearsAsASession() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.recordWindowSnapshot()

        // When
        app.workspace.sessionBrowserPresenter.loadSessions()

        // Then
        #expect(app.workspace.sessionBrowserPresenter.sessionRows.isEmpty)
        #expect(!app.workspace.sessionBrowserPresenter.canLoadMoreSessions)
    }

    @Test
    func theSameSessionSnapshottedTwiceAppearsOnlyOnce() throws {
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
        app.workspace.recordWindowSnapshot()
        app.clock.advance(by: Tuning.snapshotInterval)
        app.workspace.recordWindowSnapshot()

        // When
        app.workspace.sessionBrowserPresenter.loadSessions()

        // Then
        #expect(app.workspace.sessionBrowserPresenter.sessionRows.count == 1)
        #expect(app.workspace.sessionBrowserPresenter.sessionRows[0].name == "Tab 1")
        #expect(app.workspace.sessionBrowserPresenter.sessionRows[0].agentDisplayName == "Claude")
    }

    @Test
    func theNewestWindowSnapshotDeterminesWhichSessionComesFirst() throws {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.session(ofTabAt: 0).shellProcessIdentifier = 4242
        app.claudeSessionReader.sessionsByShellProcessIdentifier[4242] = ClaudeSession(
            sessionId: "claude-session",
            workingDirectory: "/Users/tester/projects/notes",
            transcriptPath: "/Users/tester/.claude/projects/-tester/claude-session.jsonl"
        )
        app.claudeSessionReader.transcriptPathsThatExist = [
            "/Users/tester/.claude/projects/-tester/claude-session.jsonl"
        ]
        app.workspace.recordWindowSnapshot() // oldest window: Claude only
        app.clock.advance(by: 60)
        app.closeTab(at: 0) // closing re-records the Claude tab in a newer window, then removes it
        app.clock.advance(by: 60)

        app.workspace.openTab()
        app.session(ofTabAt: 0).shellProcessIdentifier = 4343
        app.codexSessionReader.sessionsByShellProcessIdentifier[4343] = CodexSession(
            sessionId: UUID(uuidString: "00000000-0000-0000-0000-000000000099")!,
            workingDirectory: "/Users/tester/projects/newer",
            transcriptPath: "/Users/tester/.codex/sessions/newer.jsonl"
        )
        app.codexSessionReader.transcriptPathsThatExist = ["/Users/tester/.codex/sessions/newer.jsonl"]
        app.workspace.recordWindowSnapshot() // newest window: Codex only

        // When
        app.workspace.sessionBrowserPresenter.loadSessions()

        // Then
        #expect(app.workspace.sessionBrowserPresenter.sessionRows.map(\.agentDisplayName) == ["Codex", "Claude"])
    }

    @Test
    func loadingSessionsStartsWithTenMostRecentAndLoadsMoreOnDemand() throws {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        for index in 0..<15 {
            let processIdentifier = Int32(1000 + index)
            app.session(ofTabAt: 0).shellProcessIdentifier = processIdentifier
            let transcriptPath = "/Users/tester/.claude/projects/-tester/session-\(index).jsonl"
            app.claudeSessionReader.sessionsByShellProcessIdentifier[processIdentifier] = ClaudeSession(
                sessionId: "session-\(index)",
                workingDirectory: "/Users/tester/projects/notes",
                transcriptPath: transcriptPath
            )
            app.claudeSessionReader.transcriptPathsThatExist.insert(transcriptPath)
            app.workspace.recordWindowSnapshot()
            app.clock.advance(by: 1)
        }

        // When
        app.workspace.sessionBrowserPresenter.loadSessions()

        // Then
        #expect(app.workspace.sessionBrowserPresenter.sessionRows.count == 10)
        #expect(app.workspace.sessionBrowserPresenter.canLoadMoreSessions)

        // When
        app.workspace.sessionBrowserPresenter.loadMoreSessions()

        // Then
        let rows = app.workspace.sessionBrowserPresenter.sessionRows
        #expect(rows.count == 15)
        #expect(Set(rows.map(\.tabSnapshotId)).count == 15)
        #expect(!app.workspace.sessionBrowserPresenter.canLoadMoreSessions)
    }

    @Test
    func restoringTheSelectedSessionDelegatesToTheRestorer() throws {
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
        app.workspace.sessionBrowserPresenter.loadSessions()
        app.workspace.sessionBrowserPresenter.selectSession(at: 0)

        // When
        app.workspace.sessionBrowserPresenter.restoreSelectedSession()

        // Then
        #expect(app.workspace.tabCount == 1)
        #expect(app.session(ofTabAt: 0).sentLines == [
            "cd /Users/tester/projects/notes && claude --resume 874c2fd1-6528-4160-8452-d655ecd863cc --fork-session"
        ])
    }

    @Test
    func restoringDoesNothingWhenNoSessionIsSelected() throws {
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
        app.workspace.sessionBrowserPresenter.loadSessions()

        // When
        app.workspace.sessionBrowserPresenter.restoreSelectedSession()

        // Then
        #expect(app.workspace.tabCount == 0)
    }
}
