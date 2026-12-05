import SwiftTerm

enum SessionEndingCommand {
    static let commands = ["/exit", "/clear"]

    static func isSubmitted(in sentBytes: ArraySlice<UInt8>) -> Bool {
        let bytes = withoutBracketedPasteMarkers(Array(sentBytes))
        guard endsWithALineBreak(bytes) else { return false }
        return matches(lastLine(of: bytes))
    }

    static func matches(_ line: String) -> Bool {
        let trimmedLine = line.trimmingCharacters(in: .whitespaces)
        return commands.contains { command in
            isAStandaloneTrailingToken(command, in: trimmedLine)
        }
    }

    private static let carriageReturn: UInt8 = 0x0d
    private static let lineFeed: UInt8 = 0x0a

    private static func withoutBracketedPasteMarkers(_ bytes: [UInt8]) -> [UInt8] {
        var remaining = bytes
        if remaining.starts(with: EscapeSequences.bracketedPasteStart) {
            remaining.removeFirst(EscapeSequences.bracketedPasteStart.count)
        }
        if remaining.count >= EscapeSequences.bracketedPasteEnd.count,
           remaining.suffix(EscapeSequences.bracketedPasteEnd.count).elementsEqual(EscapeSequences.bracketedPasteEnd) {
            remaining.removeLast(EscapeSequences.bracketedPasteEnd.count)
        }
        return remaining
    }

    private static func endsWithALineBreak(_ bytes: [UInt8]) -> Bool {
        guard let lastByte = bytes.last else { return false }
        return lastByte == carriageReturn || lastByte == lineFeed
    }

    private static func lastLine(of bytes: [UInt8]) -> String {
        let text = String(decoding: bytes, as: UTF8.self)
        return text.split(whereSeparator: { $0 == "\r" || $0 == "\n" }).last.map(String.init) ?? ""
    }

    private static func isAStandaloneTrailingToken(_ command: String, in trimmedLine: String) -> Bool {
        guard trimmedLine.hasSuffix(command) else { return false }
        guard let characterBeforeCommand = trimmedLine.dropLast(command.count).last else { return true }
        return isATokenBoundary(characterBeforeCommand)
    }

    private static func isATokenBoundary(_ character: Character) -> Bool {
        character.isWhitespace || character.isPunctuation || character.isSymbol
    }
}
