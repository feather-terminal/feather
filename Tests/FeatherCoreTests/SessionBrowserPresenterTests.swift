import Foundation
import Testing
@testable import FeatherCore

struct SessionBrowserPresenterTests {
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
    func sessionsAreOrderedMostRecentlyActiveFirst() throws {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        let olderSession = ClaudeSession(
            sessionId: "older-session",
            workingDirectory: "/Users/tester/projects/older",
            transcriptPath: "/Users/tester/.claude/projects/-older/transcript.jsonl"
        )
        let newerSession = CodexSession(
            sessionId: UUID(uuidString: "00000000-0000-0000-0000-000000000099")!,
            workingDirectory: "/Users/tester/projects/newer",
            transcriptPath: "/Users/tester/.codex/sessions/newer.jsonl"
        )
        app.session(ofTabAt: 0).shellProcessIdentifier = 4242
        app.claudeSessionReader.sessionsByShellProcessIdentifier[4242] = olderSession
        app.claudeSessionReader.transcriptPathsThatExist = [olderSession.transcriptPath]
        app.session(ofTabAt: 1).shellProcessIdentifier = 4343
        app.codexSessionReader.sessionsByShellProcessIdentifier[4343] = newerSession
        app.codexSessionReader.transcriptPathsThatExist = [newerSession.transcriptPath]
        app.workspace.recordWindowSnapshot()
        app.clock.advance(by: 60)
        app.session(ofTabAt: 1).lastOutputAt = app.clock.now()
        app.workspace.recordWindowSnapshot()

        // When
        app.workspace.sessionBrowserPresenter.loadSessions()

        // Then
        #expect(app.workspace.sessionBrowserPresenter.sessionRows.map(\.agentDisplayName) == ["Codex", "Claude"])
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

        // When
        app.workspace.sessionBrowserPresenter.restoreSelectedSession()

        // Then
        #expect(app.workspace.tabCount == 1)
        #expect(app.session(ofTabAt: 0).sentLines == [
            "cd /Users/tester/projects/notes && claude --resume 874c2fd1-6528-4160-8452-d655ecd863cc --fork-session"
        ])
    }
}
