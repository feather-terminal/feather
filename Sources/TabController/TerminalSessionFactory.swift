import TabModel

@MainActor
public protocol TerminalSessionFactory {
    func makeTerminalSession() -> TerminalSession
}
