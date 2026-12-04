import Foundation
import TabModel
import Runtime

public final class TabController {
    private let terminalSessionFactory: TerminalSessionFactory
    private let identifierGenerator: IdentifierGenerator
    private let clock: Clock
    private let fallbackDirectory: String

    private(set) public var tabs: [TerminalTab] = []
    private(set) public var activeIndex = 0
    private var spawnedCount = 0

    public var onTabSpawned: ((TerminalTab) -> Void)?
    public var onTabsChanged: (() -> Void)?
    public var onActiveTabChanged: (() -> Void)?
    public var snapshotBeforeClosing: ((TerminalTab) -> Bool)?

    public init(
        terminalSessionFactory: TerminalSessionFactory,
        identifierGenerator: IdentifierGenerator,
        clock: Clock,
        fallbackDirectory: String
    ) {
        self.terminalSessionFactory = terminalSessionFactory
        self.identifierGenerator = identifierGenerator
        self.clock = clock
        self.fallbackDirectory = fallbackDirectory
    }

    public var activeTab: TerminalTab? {
        tabs.indices.contains(activeIndex) ? tabs[activeIndex] : nil
    }

    public func addTab() {
        let directory = activeTab?.workingDirectory ?? fallbackDirectory
        spawnedCount += 1
        appendTab(
            id: identifierGenerator.nextIdentifier(),
            title: "Tab \(spawnedCount)",
            directory: directory,
            restoredActivityAt: nil
        )
    }

    @discardableResult
    public func appendRestoredTab(
        id: UUID,
        title: String,
        directory: String?,
        lastActiveAt: Date?
    ) -> TerminalTab {
        let unusedId = tabs.contains(where: { $0.id == id }) ? identifierGenerator.nextIdentifier() : id
        let existingDirectory = directory.flatMap { $0.isEmpty ? nil : $0 } ?? fallbackDirectory
        return appendTab(
            id: unusedId,
            title: title,
            directory: existingDirectory,
            restoredActivityAt: lastActiveAt
        )
    }

    @discardableResult
    private func appendTab(
        id: UUID,
        title: String,
        directory: String,
        restoredActivityAt: Date?
    ) -> TerminalTab {
        let session = terminalSessionFactory.makeTerminalSession()
        let tab = TerminalTab(
            id: id,
            title: title,
            session: session,
            startedAt: clock.now(),
            lastSeenAt: clock.now(),
            restoredActivityAt: restoredActivityAt
        )
        session.startShell(in: directory)
        tabs.append(tab)
        activeIndex = tabs.count - 1
        onTabSpawned?(tab)
        onTabsChanged?()
        onActiveTabChanged?()
        return tab
    }

    public func activateTab(withId id: UUID) {
        guard let index = tabs.firstIndex(where: { $0.id == id }) else { return }
        activateTab(at: index)
    }

    public func activateTab(at index: Int) {
        guard tabs.indices.contains(index), index != activeIndex else { return }
        activeIndex = index
        onActiveTabChanged?()
    }

    /// Reorders tabs — `toIndex` is where the moved tab ends up, using the same semantics as
    /// `Array.insert(at:)` after the element at `fromIndex` has already been removed. Whichever tab
    /// was active stays selected, tracked by identity rather than index, regardless of where the
    /// move leaves it.
    public func moveTab(fromIndex: Int, toIndex: Int) {
        guard tabs.indices.contains(fromIndex), tabs.indices.contains(toIndex), fromIndex != toIndex
        else { return }
        let activeTabBeforeMove = activeTab
        let movedTab = tabs.remove(at: fromIndex)
        tabs.insert(movedTab, at: toIndex)
        if let activeTabBeforeMove,
           let newActiveIndex = tabs.firstIndex(where: { $0 === activeTabBeforeMove }) {
            activeIndex = newActiveIndex
        }
        onTabsChanged?()
    }

    public func flagAttention(_ tab: TerminalTab) {
        guard !tab.needsAttention else { return }
        tab.needsAttention = true
        onTabsChanged?()
    }

    public func markActiveTabSeen() {
        guard let tab = activeTab else { return }
        tab.markSeen(at: clock.now())
        guard tab.needsAttention else { return }
        tab.needsAttention = false
        onTabsChanged?()
    }

    @discardableResult
    public func closeTab(_ tab: TerminalTab) -> Bool {
        guard let index = tabs.firstIndex(where: { $0 === tab }) else { return false }
        if let snapshotBeforeClosing, !snapshotBeforeClosing(tab) { return false }
        tab.terminate()
        tabs.remove(at: index)
        activeIndex = activeIndexAfterRemoving(index)
        onTabsChanged?()
        onActiveTabChanged?()
        return true
    }

    private func activeIndexAfterRemoving(_ removed: Int) -> Int {
        if removed > activeIndex { return activeIndex }
        if removed < activeIndex { return activeIndex - 1 }
        return max(removed - 1, 0)
    }

    @discardableResult
    public func renameTab(_ tab: TerminalTab, to title: String) -> Bool {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        tab.title = trimmed
        onTabsChanged?()
        onActiveTabChanged?()
        return true
    }

    /// Terminates every tab's underlying shell without touching `tabs` or firing change
    /// callbacks — for app-quit, where the window is about to go away rather than being
    /// torn down tab by tab, but every spawned process still needs to die with it.
    public func terminateAllTabs() {
        for tab in tabs {
            tab.terminate()
        }
    }
}
