import Foundation

public enum Tuning {
    public static let scrollbackLines = 2000

    public static let commandPollInterval: TimeInterval = 10
    public static let commandNotifyThreshold: TimeInterval = 5
    public static let idleQuietPeriod: TimeInterval = 15
    public static let attentionDebounce: TimeInterval = 2
    public static let startupQuietPeriod: TimeInterval = 2

    public static let snapshotInterval: TimeInterval = 3600
    public static let snapshotRetention: TimeInterval = 30 * 24 * 3600
    public static let windowSnapshotPageSize = 10

    public static var defaultSnapshotRoot: URL {
        FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("feather_sessions")
    }

    private static let snapshotRootOverrideKey = "FeatherSnapshotRootOverride"

    /// User-chosen override from Settings, or `nil` to use `defaultSnapshotRoot`. Read once at
    /// launch when `MainWindowController` builds its `SnapshotStore`, so a change here only takes
    /// effect the next time Feather starts.
    public static var snapshotRootOverride: URL? {
        get {
            guard let path = UserDefaults.standard.string(forKey: snapshotRootOverrideKey),
                  !path.isEmpty
            else { return nil }
            return URL(fileURLWithPath: path)
        }
        set {
            if let newValue {
                UserDefaults.standard.set(newValue.path, forKey: snapshotRootOverrideKey)
            } else {
                UserDefaults.standard.removeObject(forKey: snapshotRootOverrideKey)
            }
        }
    }

    public static var snapshotRoot: URL {
        snapshotRootOverride ?? defaultSnapshotRoot
    }
}
