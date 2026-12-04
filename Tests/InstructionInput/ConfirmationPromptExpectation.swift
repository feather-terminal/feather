public struct ConfirmationPromptExpectation: Equatable {
    public let message: String
    public let detail: String

    public init(message: String, detail: String) {
        self.message = message
        self.detail = detail
    }
}
