import Foundation

public protocol TerminalSession: AnyObject {
    var workingDirectory: String? { get }
    var shellProcessIdentifier: Int32 { get }
    var isShellRunning: Bool { get }
    var lastOutputAt: Date? { get }
    var lastInputAt: Date? { get }
    var isForegroundCommandRunning: Bool { get }
    var onBell: (() -> Void)? { get set }
    var onNotify: ((String) -> Void)? { get set }

    func replayHistory(_ text: String)
    func startShell(in directory: String)
    func readHistory() -> [HistoryLine]
    func sendLine(_ text: String)
    func terminate()
}

public protocol TerminalSessionFactory {
    func makeTerminalSession() -> TerminalSession
}
