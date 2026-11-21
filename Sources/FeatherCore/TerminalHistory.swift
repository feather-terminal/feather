import Foundation

public enum TerminalHistory {
    private static let resetSequence = "\u{1b}[0m"

    public static func ansiText(of lines: [HistoryLine]) -> String {
        var text = ""
        var attribute = HistoryAttribute.plain
        for line in withoutTrailingBlankLines(lines) {
            for cell in significantCells(of: line) {
                if cell.attribute != attribute {
                    text += sequence(for: cell.attribute)
                    attribute = cell.attribute
                }
                text.append(cell.character)
            }
            guard !line.isWrapped else { continue }
            if !attribute.isPlain {
                text += resetSequence
                attribute = .plain
            }
            text += "\n"
        }
        if text.hasSuffix("\n") { text.removeLast() }
        return text
    }

    public static func convertingNewlinesForReplay(_ history: String) -> String {
        history
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { $0.hasSuffix("\r") ? $0.dropLast() : $0 }
            .joined(separator: "\r\n")
    }

    private static func withoutTrailingBlankLines(_ lines: [HistoryLine]) -> ArraySlice<HistoryLine> {
        var end = lines.endIndex
        while end > lines.startIndex {
            let previous = lines.index(before: end)
            guard significantCells(of: lines[previous]).isEmpty else { break }
            end = previous
        }
        return lines[lines.startIndex..<end]
    }

    private static func significantCells(of line: HistoryLine) -> ArraySlice<HistoryCell> {
        guard !line.isWrapped else { return line.cells[...] }
        var end = line.cells.endIndex
        while end > line.cells.startIndex {
            let previous = line.cells.index(before: end)
            guard line.cells[previous].isBlank else { break }
            end = previous
        }
        return line.cells[line.cells.startIndex..<end]
    }

    private static func sequence(for attribute: HistoryAttribute) -> String {
        let parameters = parameters(for: attribute)
        guard !parameters.isEmpty else { return resetSequence }
        return "\u{1b}[\(parameters.joined(separator: ";"))m"
    }

    private static func parameters(for attribute: HistoryAttribute) -> [String] {
        styleParameters(of: attribute.style)
            + colorParameters(of: attribute.foreground, extendedCode: "38", firstBase: 30, brightBase: 90)
            + colorParameters(of: attribute.background, extendedCode: "48", firstBase: 40, brightBase: 100)
    }

    private static func styleParameters(of style: HistoryStyle) -> [String] {
        let codesByStyle: [(HistoryStyle, String)] = [
            (.bold, "1"),
            (.dim, "2"),
            (.italic, "3"),
            (.underline, "4"),
            (.blink, "5"),
            (.inverse, "7"),
            (.invisible, "8"),
            (.crossedOut, "9")
        ]
        return codesByStyle.filter { style.contains($0.0) }.map(\.1)
    }

    private static func colorParameters(
        of color: HistoryColor,
        extendedCode: String,
        firstBase: Int,
        brightBase: Int
    ) -> [String] {
        switch color {
        case .defaultColor:
            return []
        case .palette(let code) where code < 8:
            return ["\(firstBase + Int(code))"]
        case .palette(let code) where code < 16:
            return ["\(brightBase + Int(code) - 8)"]
        case .palette(let code):
            return [extendedCode, "5", "\(code)"]
        case .trueColor(let red, let green, let blue):
            return [extendedCode, "2", "\(red)", "\(green)", "\(blue)"]
        }
    }
}
