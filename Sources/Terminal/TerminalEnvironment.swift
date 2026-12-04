import SwiftTerm

public enum TerminalEnvironment {
    public static let termName = "xterm-256color"
    public static let termProgram = "ghostty"

    public static func variables() -> [String] {
        Terminal.getEnvironmentVariables(termName: termName) + ["TERM_PROGRAM=\(termProgram)"]
    }
}
