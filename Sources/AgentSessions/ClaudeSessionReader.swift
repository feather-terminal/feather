import Foundation
import AgentModel

public protocol ClaudeSessionReading {
    func readClaudeSession(
        belowShellProcessIdentifier processIdentifier: Int32,
        workingDirectory: String
    ) -> ClaudeSession?
    func hasTranscript(for session: ClaudeSession) -> Bool
}

public final class ClaudeSessionReader: ClaudeSessionReading {
    private struct RegistryEntry: Decodable {
        let sessionId: String
        let cwd: String
        let procStart: String?
    }

    private static let processStartTolerance: TimeInterval = 2
    private static let sessionEnvironmentBirthWindow: TimeInterval = 120

    private let claudeRootDirectory: URL
    private let processTreeReader: ProcessTreeReading
    private let fileManager = FileManager.default
    private let processStartFormatter: DateFormatter

    public init(claudeRootDirectory: URL, processTreeReader: ProcessTreeReading) {
        self.claudeRootDirectory = claudeRootDirectory
        self.processTreeReader = processTreeReader
        processStartFormatter = DateFormatter()
        processStartFormatter.dateFormat = "EEE MMM d HH:mm:ss yyyy"
        processStartFormatter.locale = Locale(identifier: "en_US_POSIX")
        processStartFormatter.timeZone = TimeZone(identifier: "UTC")
    }

    public func readClaudeSession(
        belowShellProcessIdentifier processIdentifier: Int32,
        workingDirectory: String
    ) -> ClaudeSession? {
        let descendants = processTreeReader.descendantProcessIdentifiers(of: processIdentifier)
        for descendant in descendants {
            if let session = readRegisteredSession(ofProcessIdentifier: descendant),
               hasTranscript(for: session) {
                return session
            }
        }
        for descendant in descendants {
            if let session = readSessionByEnvironmentBirthDate(
                ofProcessIdentifier: descendant,
                workingDirectory: workingDirectory
            ) {
                return session
            }
        }
        for descendant in descendants {
            if let session = readRegisteredSession(ofProcessIdentifier: descendant) {
                return session
            }
        }
        return nil
    }

    public func hasTranscript(for session: ClaudeSession) -> Bool {
        fileManager.fileExists(atPath: session.transcriptPath)
    }

    private func readRegisteredSession(ofProcessIdentifier processIdentifier: Int32) -> ClaudeSession? {
        let registryFile = claudeRootDirectory
            .appendingPathComponent("sessions")
            .appendingPathComponent("\(processIdentifier).json")
        guard let data = fileManager.contents(atPath: registryFile.path),
              let entry = try? JSONDecoder().decode(RegistryEntry.self, from: data),
              startsWhenTheRegistrySays(entry, processIdentifier: processIdentifier) else { return nil }
        return makeSession(sessionId: entry.sessionId, workingDirectory: entry.cwd)
    }

    private func startsWhenTheRegistrySays(_ entry: RegistryEntry, processIdentifier: Int32) -> Bool {
        guard let recorded = entry.procStart.flatMap({ processStartFormatter.date(from: $0) }),
              let actual = processTreeReader.startDate(ofProcessIdentifier: processIdentifier) else { return true }
        return abs(actual.timeIntervalSince(recorded)) <= Self.processStartTolerance
    }

    private func readSessionByEnvironmentBirthDate(
        ofProcessIdentifier processIdentifier: Int32,
        workingDirectory: String
    ) -> ClaudeSession? {
        guard let startDate = processTreeReader.startDate(ofProcessIdentifier: processIdentifier) else { return nil }
        let environmentRoot = claudeRootDirectory.appendingPathComponent("session-env")
        let candidates = (try? fileManager.contentsOfDirectory(
            at: environmentRoot,
            includingPropertiesForKeys: [.creationDateKey],
            options: [.skipsHiddenFiles]
        ))?.filter { candidate in
            guard let birthDate = try? candidate.resourceValues(forKeys: [.creationDateKey]).creationDate else {
                return false
            }
            return abs(birthDate.timeIntervalSince(startDate)) <= Self.sessionEnvironmentBirthWindow
        } ?? []

        guard candidates.count == 1, let candidate = candidates.first else { return nil }
        let session = makeSession(sessionId: candidate.lastPathComponent, workingDirectory: workingDirectory)
        return hasTranscript(for: session) ? session : nil
    }

    private func makeSession(sessionId: String, workingDirectory: String) -> ClaudeSession {
        let slugged = projectsDirectory
            .appendingPathComponent(slug(ofWorkingDirectory: workingDirectory))
            .appendingPathComponent("\(sessionId).jsonl")
        if fileManager.fileExists(atPath: slugged.path) {
            return ClaudeSession(
                sessionId: sessionId,
                workingDirectory: workingDirectory,
                transcriptPath: slugged.path
            )
        }
        return ClaudeSession(
            sessionId: sessionId,
            workingDirectory: workingDirectory,
            transcriptPath: findTranscript(ofSessionId: sessionId) ?? slugged.path
        )
    }

    private func findTranscript(ofSessionId sessionId: String) -> String? {
        let projects = (try? fileManager.contentsOfDirectory(
            at: projectsDirectory,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        )) ?? []
        for project in projects.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
            let transcript = project.appendingPathComponent("\(sessionId).jsonl")
            if fileManager.fileExists(atPath: transcript.path) {
                return transcript.path
            }
        }
        return nil
    }

    private var projectsDirectory: URL {
        claudeRootDirectory.appendingPathComponent("projects")
    }

    private func slug(ofWorkingDirectory workingDirectory: String) -> String {
        String(workingDirectory.map { $0.isLetter || $0.isNumber ? $0 : "-" })
    }
}
