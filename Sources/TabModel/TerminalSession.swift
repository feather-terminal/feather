import Foundation

@MainActor
public protocol TerminalSession: AnyObject {
    var workingDirectory: String? { get }
    var shellProcessIdentifier: Int32 { get }
    var isShellRunning: Bool { get }
    var lastOutputAt: Date? { get }
    var lastInputAt: Date? { get }
    var isForegroundCommandRunning: Bool { get }
    var onBell: (@MainActor () -> Void)? { get set }
    var onNotify: (@MainActor (String) -> Void)? { get set }
    var onSessionEndingCommandTyped: (@MainActor () -> Void)? { get set }

    func startShell(in directory: String)
    func sendLine(_ text: String)
    func terminate()
}
