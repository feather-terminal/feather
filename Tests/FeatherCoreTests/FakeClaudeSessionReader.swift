import Foundation
@testable import FeatherCore

final class FakeClaudeSessionReader: ClaudeSessionReading {
    var sessionsByShellProcessIdentifier: [Int32: ClaudeSession] = [:]
    var transcriptPathsThatExist: Set<String> = []

    func readClaudeSession(
        belowShellProcessIdentifier processIdentifier: Int32,
        workingDirectory: String
    ) -> ClaudeSession? {
        sessionsByShellProcessIdentifier[processIdentifier]
    }

    func hasTranscript(for session: ClaudeSession) -> Bool {
        transcriptPathsThatExist.contains(session.transcriptPath)
    }
}
