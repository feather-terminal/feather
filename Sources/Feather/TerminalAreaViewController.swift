import AppKit
import Settings
import TabModel
import Terminal

final class TerminalAreaViewController: NSViewController {
    private var shownTerminalView: NSView?
    private var resizeTimer: Timer?
    private let searchBar = TerminalSearchBar(frame: NSRect(origin: .zero, size: Theme.searchBarSize))
    private var search: TerminalSearch?
    private var shownTabId: UUID?
    private var openSearchTerms: [UUID: String] = [:]

    override func loadView() {
        let container = NSView()
        container.wantsLayer = true
        container.layer?.backgroundColor = Theme.terminalBackground.cgColor
        view = container
        installSearchBar()
    }

    override func viewDidLayout() {
        super.viewDidLayout()
        resizeTimer?.invalidate()
        resizeTimer = Timer.scheduledTimer(withTimeInterval: Theme.resizeSettleDelay, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { self?.applyTerminalFrame() }
        }
    }

    func show(_ tab: TerminalTab?) {
        let terminalView = (tab?.session as? TerminalViewProviding)?.terminalView
        guard shownTerminalView !== terminalView else { return }
        shownTerminalView?.removeFromSuperview()
        shownTerminalView = terminalView
        shownTabId = tab?.id
        search = (terminalView as? FeatherTerminalView).map(TerminalSearch.init(terminalView:))
        restoreSearchBar()
        guard let terminalView else { return }

        terminalView.translatesAutoresizingMaskIntoConstraints = true
        terminalView.autoresizingMask = []
        view.addSubview(terminalView, positioned: .below, relativeTo: searchBar)
        applyTerminalFrame()
    }

    func focusTerminal() {
        RunLoop.main.perform(inModes: [.default]) { [weak self] in
            MainActor.assumeIsolated {
                guard let self, let terminalView = self.shownTerminalView else { return }
                self.view.window?.makeFirstResponder(terminalView)
            }
        }
    }

    func beginSearch() {
        guard let shownTabId, let search else { return }
        let term = openSearchTerms[shownTabId] ?? ""
        openSearchTerms[shownTabId] = term
        searchBar.restore(term)
        searchBar.show(search.resume(term))
        searchBar.isHidden = false
        searchBar.takeFocus()
    }

    private func restoreSearchBar() {
        guard let shownTabId, let search, let term = openSearchTerms[shownTabId] else {
            searchBar.reset()
            searchBar.isHidden = true
            return
        }
        searchBar.restore(term)
        searchBar.show(search.resume(term))
        searchBar.isHidden = false
    }

    private func endSearch() {
        if let shownTabId {
            openSearchTerms.removeValue(forKey: shownTabId)
        }
        search?.end()
        searchBar.reset()
        searchBar.isHidden = true
    }

    private func installSearchBar() {
        searchBar.isHidden = true
        searchBar.autoresizingMask = [.minXMargin, .minYMargin]
        view.addSubview(searchBar)
        positionSearchBar()

        searchBar.onTermChanged = { [weak self] term in
            guard let self, let search else { return }
            if let shownTabId {
                openSearchTerms[shownTabId] = term
            }
            searchBar.show(search.look(for: term))
        }
        searchBar.onNext = { [weak self] in
            guard let self, let search else { return }
            searchBar.show(search.next())
        }
        searchBar.onPrevious = { [weak self] in
            guard let self, let search else { return }
            searchBar.show(search.previous())
        }
        searchBar.onClose = { [weak self] in
            guard let self else { return }
            endSearch()
            focusTerminal()
        }
    }

    private func positionSearchBar() {
        searchBar.frame = NSRect(
            x: view.bounds.width - Theme.searchBarSize.width - Theme.searchBarMargin,
            y: view.bounds.height - Theme.searchBarSize.height - Theme.searchBarMargin,
            width: Theme.searchBarSize.width,
            height: Theme.searchBarSize.height
        )
    }

    private func applyTerminalFrame() {
        resizeTimer?.invalidate()
        resizeTimer = nil
        positionSearchBar()
        guard let terminalView = shownTerminalView, terminalView.frame != view.bounds else { return }
        terminalView.frame = view.bounds
    }
}
