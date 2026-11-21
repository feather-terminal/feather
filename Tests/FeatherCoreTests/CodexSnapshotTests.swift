import Foundation
import Testing
@testable import FeatherCore

struct CodexSnapshotTests {
    private static let session = CodexSession(
        sessionId: UUID(uuidString: "874c2fd1-6528-4160-8452-d655ecd863cc")!,
        workingDirectory: "/Users/tester/projects/feather",
        transcriptPath: "/Users/tester/.codex/sessions/2026/10/07/rollout-test.jsonl"
    )

    @Test
    func restoreCodexTabHistoryAndForkSession() throws {
        let app = makeWorkspace()
        app.session(ofTabAt: 0).history = "saved terminal output"
        app.closeTab(at: 0)
        let snapshot = try app.store.readTabSnapshot(id: app.store.listTabSnapshots()[0].id)
        #expect(snapshot.codexSession == Self.session)
        #expect(snapshot.claudeSession == nil)
        let tab = try app.restorer.restoreTab(tabSnapshotId: snapshot.id)
        #expect(tab.resumableAgentSession == .codex(Self.session))
        #expect(tab.isAwaitingFirstVisit)
        #expect(app.session(ofTabAt: 0).replayedHistory[0].contains("saved terminal output"))
        #expect(app.session(ofTabAt: 0).sentLines == [
            "cd /Users/tester/projects/feather && codex fork --no-daemon 874c2fd1-6528-4160-8452-d655ecd863cc"
        ])
    }

    @Test
    func restoreWindowWithProviderCommands() throws {
        let app = makeWorkspace()
        app.workspace.openTab()
        let claude = ClaudeSession(sessionId: "claude-id", workingDirectory: "/claude", transcriptPath: "/claude.jsonl")
        app.session(ofTabAt: 1).shellProcessIdentifier = 4243
        app.claudeSessionReader.sessionsByShellProcessIdentifier[4243] = claude
        app.claudeSessionReader.transcriptPathsThatExist = [claude.transcriptPath]
        app.workspace.recordWindowSnapshot()
        let windowId = app.store.listWindowSnapshots()[0].id
        app.closeTab(at: 1)
        app.closeTab(at: 0)
        try app.restorer.restoreWindow(windowSnapshotId: windowId)
        #expect(app.session(ofTabAt: 0).sentLines.first?.contains("codex fork") == true)
        #expect(app.session(ofTabAt: 1).sentLines == ["cd /claude && claude --resume claude-id --fork-session"])
    }

    @Test
    func displayMissingTranscriptWithoutLaunchingCodex() throws {
        let app = makeWorkspace()
        app.closeTab(at: 0)
        app.codexSessionReader.transcriptPathsThatExist = []
        try app.restorer.restoreTab(tabSnapshotId: app.store.listTabSnapshots()[0].id)
        #expect(app.session(ofTabAt: 0).sentLines.isEmpty)
        #expect(app.session(ofTabAt: 0).replayedHistory[0].contains(
            "The Codex session in this tab is gone — its transcript no longer exists."
        ))
    }

    @Test
    func recordCodexSessionWithoutHistoryChanges() throws {
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.recordWindowSnapshot()
        app.session(ofTabAt: 0).shellProcessIdentifier = 4242
        app.codexSessionReader.sessionsByShellProcessIdentifier[4242] = Self.session
        app.codexSessionReader.transcriptPathsThatExist = [Self.session.transcriptPath]
        app.workspace.recordWindowSnapshot()
        let snapshots = try app.store.listTabSnapshots().map { try app.store.readTabSnapshot(id: $0.id) }
        #expect(snapshots.map(\.codexSession) == [nil, Self.session])
        #expect(snapshots[0].contentSnapshotId == snapshots[1].contentSnapshotId)
    }

    @Test
    func retainSavedSessionUntilForkTranscriptExists() throws {
        let app = makeWorkspace()
        app.closeTab(at: 0)
        try app.restorer.restoreTab(tabSnapshotId: app.store.listTabSnapshots()[0].id)
        let fork = CodexSession(sessionId: UUID(), workingDirectory: "/fork", transcriptPath: "/fork.jsonl")
        app.session(ofTabAt: 0).shellProcessIdentifier = 4343
        app.codexSessionReader.sessionsByShellProcessIdentifier[4343] = fork
        app.workspace.recordWindowSnapshot()
        let pendingWindow = try app.store.readWindowSnapshot(id: app.store.listWindowSnapshots().last!.id)
        #expect(try app.store.readTabSnapshot(id: pendingWindow.tabSnapshotIds[0]).codexSession == Self.session)
        app.codexSessionReader.transcriptPathsThatExist.insert(fork.transcriptPath)
        app.workspace.recordWindowSnapshot()
        let readyWindow = try app.store.readWindowSnapshot(id: app.store.listWindowSnapshots().last!.id)
        #expect(try app.store.readTabSnapshot(id: readyWindow.tabSnapshotIds[0]).codexSession == fork)
    }

    @Test
    func decodeSnapshotWithoutCodexMetadata() throws {
        let app = makeWorkspace()
        app.workspace.recordWindowSnapshot()
        let snapshot = try app.store.readTabSnapshot(id: app.store.listTabSnapshots()[0].id)
        let data = try JSONEncoder().encode(snapshot)
        var object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        object.removeValue(forKey: "codexSession")

        let decoded = try JSONDecoder().decode(TabSnapshot.self, from: JSONSerialization.data(withJSONObject: object))

        #expect(decoded.codexSession == nil)
        #expect(decoded.tabId == snapshot.tabId)
        #expect(decoded.contentSnapshotId == snapshot.contentSnapshotId)
    }

    @Test
    func restoreCommandsQuoteDirectoriesAndClaudeIdentifiers() {
        let codex = CodexSession(
            sessionId: Self.session.sessionId, workingDirectory: "/tmp/Bart's projects; echo unsafe", transcriptPath: "/session"
        )
        #expect(AgentSession.codex(codex).resumeCommand ==
            "cd '/tmp/Bart'\"'\"'s projects; echo unsafe' && codex fork --no-daemon 874c2fd1-6528-4160-8452-d655ecd863cc")
        let claude = ClaudeSession(sessionId: "id; echo unsafe", workingDirectory: "/tmp/a b", transcriptPath: "/session")
        #expect(AgentSession.claude(claude).resumeCommand ==
            "cd '/tmp/a b' && claude --resume 'id; echo unsafe' --fork-session")
    }

    private func makeWorkspace() -> WorkspaceUnderTest {
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.session(ofTabAt: 0).shellProcessIdentifier = 4242
        app.codexSessionReader.sessionsByShellProcessIdentifier[4242] = Self.session
        app.codexSessionReader.transcriptPathsThatExist = [Self.session.transcriptPath]
        return app
    }
}
