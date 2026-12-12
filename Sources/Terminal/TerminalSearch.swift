import AppKit
import SwiftTerm

public struct TerminalSearchSummary: Equatable, Sendable {
    public let index: Int
    public let total: Int

    public init(index: Int, total: Int) {
        self.index = index
        self.total = total
    }

    public static let none = TerminalSearchSummary(index: 0, total: 0)
}

@MainActor
public final class TerminalSearch {
    private let terminalView: FeatherTerminalView
    private var term: String

    public init(terminalView: FeatherTerminalView) {
        self.terminalView = terminalView
        self.term = ""
    }

    public func resume(_ term: String) -> TerminalSearchSummary {
        self.term = term
        guard !term.isEmpty else { return .none }
        return summary()
    }

    public func look(for term: String) -> TerminalSearchSummary {
        self.term = term
        guard !term.isEmpty else {
            terminalView.clearSearch()
            return .none
        }
        terminalView.findNext(term)
        return summary()
    }

    public func next() -> TerminalSearchSummary {
        guard !term.isEmpty else { return .none }
        terminalView.findNext(term)
        return summary()
    }

    public func previous() -> TerminalSearchSummary {
        guard !term.isEmpty else { return .none }
        terminalView.findPrevious(term)
        return summary()
    }

    public func end() {
        term = ""
        terminalView.clearSearch()
    }

    private func summary() -> TerminalSearchSummary {
        let match = terminalView.searchMatchSummary(term)
        return TerminalSearchSummary(index: match.index, total: match.total)
    }
}
