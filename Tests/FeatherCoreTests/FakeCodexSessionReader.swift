import Foundation
@testable import FeatherCore

final class FakeCodexSessionReader: CodexSessionReading {
    var sessionsByShellProcessIdentifier: [Int32: CodexSession] = [:]
    var transcriptPathsThatExist: Set<String> = []

    func readCodexSession(belowShellProcessIdentifier processIdentifier: Int32, workingDirectory: String) -> CodexSession? {
        sessionsByShellProcessIdentifier[processIdentifier]
    }

    func hasTranscript(for session: CodexSession) -> Bool {
        transcriptPathsThatExist.contains(session.transcriptPath)
    }
}
