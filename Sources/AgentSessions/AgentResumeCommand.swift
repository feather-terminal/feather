import Foundation
import AgentModel

extension AgentSession {
    public var resumeCommand: String {
        switch self {
        case .claude(let session):
            "cd \(Self.shellArgument(session.workingDirectory)) && claude --resume \(Self.shellArgument(session.sessionId)) --fork-session"
        case .codex(let session):
            "cd \(Self.shellArgument(session.workingDirectory)) && codex fork --no-daemon \(session.sessionId.uuidString.lowercased())"
        }
    }

    private static func shellArgument(_ value: String) -> String {
        let safeCharacters = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789/_-.")
        if !value.isEmpty, value.unicodeScalars.allSatisfy({ safeCharacters.contains($0) }) {
            return value
        }
        return "'" + value.replacingOccurrences(of: "'", with: "'\"'\"'") + "'"
    }
}
