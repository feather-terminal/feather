import TabModel

public protocol TerminalSessionFactory {
    func makeTerminalSession() -> TerminalSession
}
