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

    private static let automaticSnapshotsEnabledKey = "FeatherAutomaticSnapshotsEnabled"

    /// Whether `Workspace` schedules a window snapshot every `snapshotInterval`. Defaults to `true`
    /// (the original, always-on behaviour) when never explicitly set. Read once at launch, so a
    /// change here only takes effect the next time Feather starts.
    public static var automaticSnapshotsEnabled: Bool {
        get {
            guard UserDefaults.standard.object(forKey: automaticSnapshotsEnabledKey) != nil else {
                return true
            }
            return UserDefaults.standard.bool(forKey: automaticSnapshotsEnabledKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: automaticSnapshotsEnabledKey)
        }
    }
}
