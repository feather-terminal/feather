public struct CodexSessionExpectation: Equatable {
    public let sessionId: String
    public let workingDirectory: String
    public let transcriptPath: String

    public init(sessionId: String, workingDirectory: String, transcriptPath: String) {
        self.sessionId = sessionId
        self.workingDirectory = workingDirectory
        self.transcriptPath = transcriptPath
    }
}
