import AppKit

private struct SettingsTab {
    let title: String
    let makeContent: () -> NSViewController
}

/// Settings window chrome: a vertical, alphabetically-ordered list of tabs on the left, the
/// selected tab's content on the right, and a shared Close button. The window is a fixed size —
/// content wraps or gets clipped to fit it, rather than the window growing to fit content.
public final class SettingsViewController: NSViewController, NSTableViewDataSource, NSTableViewDelegate {
    private static let tabIdentifier = NSUserInterfaceItemIdentifier("tab")
    private static let tabRowInset: CGFloat = 8

    /// Called after the UI font changes, so the owner can refresh anything outside this window
    /// that also uses it (the main window's sidebar tab names).
    public var onAppearanceChanged: (() -> Void)?

    private lazy var tabs: [SettingsTab] = [
        SettingsTab(title: "Appearance", makeContent: { [weak self] in
            let controller = AppearanceSettingsViewController()
            controller.onFontChanged = { [weak self] in self?.handleAppearanceChanged() }
            return controller
        }),
        SettingsTab(title: "Keyboard Shortcuts", makeContent: { KeyboardShortcutsSettingsViewController() }),
        SettingsTab(title: "Snapshots", makeContent: { SnapshotsSettingsViewController() })
    ].sorted { $0.title < $1.title }

    private let tabList = NSTableView()
    private let contentContainer = NSView()
    private var currentContent: NSViewController?

    override public func loadView() {
        view = NSView(frame: NSRect(origin: .zero, size: Theme.settingsSize))
        preferredContentSize = Theme.settingsSize
        view.widthAnchor.constraint(equalToConstant: Theme.settingsSize.width).isActive = true
        view.heightAnchor.constraint(equalToConstant: Theme.settingsSize.height).isActive = true

        tabList.headerView = nil
        tabList.rowHeight = Theme.settingsTabRowHeight
        tabList.usesAutomaticRowHeights = true
        tabList.backgroundColor = .clear
        tabList.selectionHighlightStyle = .regular
        tabList.dataSource = self
        tabList.delegate = self
        tabList.target = self
        tabList.action = #selector(tabSelectionChanged)
        let column = NSTableColumn(identifier: Self.tabIdentifier)
        column.width = Theme.settingsSidebarWidth
        column.resizingMask = []
        tabList.addTableColumn(column)

        let sidebarScroll = NSScrollView()
        sidebarScroll.documentView = tabList
        sidebarScroll.hasVerticalScroller = false
        sidebarScroll.drawsBackground = false
        sidebarScroll.translatesAutoresizingMaskIntoConstraints = false

        contentContainer.translatesAutoresizingMaskIntoConstraints = false

        let close = NSButton(title: "Close", target: self, action: #selector(closeSettings))
        close.keyEquivalent = "\u{1b}"
        close.font = Theme.uiFont
        close.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(sidebarScroll)
        view.addSubview(contentContainer)
        view.addSubview(close)

        NSLayoutConstraint.activate([
            sidebarScroll.topAnchor.constraint(equalTo: view.topAnchor, constant: Theme.settingsSpacing),
            sidebarScroll.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Theme.settingsSpacing),
            sidebarScroll.bottomAnchor.constraint(equalTo: close.topAnchor, constant: -Theme.settingsSpacing),
            sidebarScroll.widthAnchor.constraint(equalToConstant: Theme.settingsSidebarWidth),

            contentContainer.topAnchor.constraint(equalTo: view.topAnchor, constant: Theme.settingsSpacing),
            contentContainer.leadingAnchor.constraint(
                equalTo: sidebarScroll.trailingAnchor, constant: Theme.settingsSpacing
            ),
            contentContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Theme.settingsSpacing),
            contentContainer.bottomAnchor.constraint(equalTo: close.topAnchor, constant: -Theme.settingsSpacing),

            close.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Theme.settingsSpacing),
            close.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -Theme.settingsSpacing)
        ])
    }

    override public func viewWillAppear() {
        super.viewWillAppear()
        if tabList.selectedRow == -1, !tabs.isEmpty {
            tabList.selectRowIndexes([0], byExtendingSelection: false)
        }
        showContent(for: tabList.selectedRow)
        // Pinning min/max to the same size blocks dragging to resize without touching styleMask —
        // mutating styleMask on an already-presented sheet broke its interactivity entirely.
        view.window?.minSize = Theme.settingsSize
        view.window?.maxSize = Theme.settingsSize
    }

    @objc private func tabSelectionChanged() {
        showContent(for: tabList.selectedRow)
    }

    private func showContent(for row: Int) {
        guard tabs.indices.contains(row) else { return }

        if let currentContent {
            currentContent.view.removeFromSuperview()
            currentContent.removeFromParent()
        }

        let controller = tabs[row].makeContent()
        addChild(controller)
        controller.view.translatesAutoresizingMaskIntoConstraints = false
        contentContainer.addSubview(controller.view)
        NSLayoutConstraint.activate([
            controller.view.topAnchor.constraint(equalTo: contentContainer.topAnchor),
            controller.view.leadingAnchor.constraint(equalTo: contentContainer.leadingAnchor),
            controller.view.trailingAnchor.constraint(equalTo: contentContainer.trailingAnchor),
            controller.view.bottomAnchor.constraint(lessThanOrEqualTo: contentContainer.bottomAnchor)
        ])
        currentContent = controller
    }

    public func numberOfRows(in tableView: NSTableView) -> Int {
        tabs.count
    }

    public func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        let label = NSTextField(wrappingLabelWithString: tabs[row].title)
        label.font = Theme.uiFont
        label.preferredMaxLayoutWidth = Theme.settingsSidebarWidth - 2 * Self.tabRowInset

        let container = NSView()
        container.translatesAutoresizingMaskIntoConstraints = false
        label.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(label)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: container.topAnchor, constant: Self.tabRowInset / 2),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -Self.tabRowInset / 2),
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: Self.tabRowInset),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -Self.tabRowInset)
        ])
        return container
    }

    @objc private func closeSettings() {
        presentingViewController?.dismiss(self)
    }

    private func handleAppearanceChanged() {
        tabList.reloadData()
        onAppearanceChanged?()
    }
}
