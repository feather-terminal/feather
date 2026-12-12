import re
import sys
from pathlib import Path

REPOSITORY_ROOT = Path(__file__).resolve().parent.parent
MANIFEST_FILE = REPOSITORY_ROOT / "Package.swift"
STRICT_CONCURRENCY_FLAG = '.unsafeFlags(["-strict-concurrency=complete"])'
WARNINGS_AS_ERRORS_FLAG = '.unsafeFlags(["-warnings-as-errors"])'

ESCAPE_HATCHES = ("@unchecked Sendable", "nonisolated(unsafe)", "MainActor.assumeIsolated")

ALLOWED_ESCAPE_HATCHES = {
    ("Sources/Settings/ShortcutRecorderControl.swift", "nonisolated(unsafe)"),
    ("Sources/Snapshots/Services/SnapshotStore.swift", "@unchecked Sendable"),
    ("Sources/Runtime/Clock.swift", "MainActor.assumeIsolated"),
    ("Sources/Terminal/FeatherTerminalView.swift", "MainActor.assumeIsolated"),
    ("Sources/Feather/AppDelegate.swift", "MainActor.assumeIsolated"),
    ("Sources/Feather/LiveTerminalSession.swift", "MainActor.assumeIsolated"),
    ("Sources/Feather/MainWindowController.swift", "MainActor.assumeIsolated"),
    ("Sources/Feather/TerminalAreaViewController.swift", "MainActor.assumeIsolated"),
    ("Tests/Execution/ExecutionContext.swift", "@unchecked Sendable"),
    ("Tests/Execution/ExecutionContext.swift", "TerminalCallbackThreadRecorder"),
}


def targets_missing_the_strict_concurrency_flag():
    manifest = MANIFEST_FILE.read_text()
    offenders = []
    for match in re.finditer(r'name:\s*"(?P<name>[A-Za-z]+)"', manifest):
        settings = manifest[match.end():match.end() + 900]
        boundary = settings.find('name: "')
        if boundary != -1:
            settings = settings[:boundary]
        if WARNINGS_AS_ERRORS_FLAG not in settings:
            continue
        if STRICT_CONCURRENCY_FLAG not in settings:
            offenders.append(
                f"Package.swift: target '{match.group('name')}' sets {WARNINGS_AS_ERRORS_FLAG} without "
                f"{STRICT_CONCURRENCY_FLAG}. Every target is checked for data races; dropping the flag on one "
                "silently reopens the class of bug that crashed 0.5.0."
            )
    return offenders


def unexpected_escape_hatches():
    offenders = []
    for directory in ("Sources", "Tests"):
        for path in sorted((REPOSITORY_ROOT / directory).rglob("*.swift")):
            relative = str(path.relative_to(REPOSITORY_ROOT))
            source = path.read_text()
            for hatch in ESCAPE_HATCHES:
                if hatch not in source:
                    continue
                if (relative, hatch) in ALLOWED_ESCAPE_HATCHES:
                    continue
                offenders.append(
                    f"{relative} uses {hatch!r}, which is not in the reviewed allowlist in "
                    "scripts/check_strict_concurrency.py. Each one asserts a thread guarantee the compiler "
                    "cannot verify, so adding one means proving it and recording why here."
                )
    return offenders


def main():
    offenders = targets_missing_the_strict_concurrency_flag() + unexpected_escape_hatches()
    if offenders:
        for offender in offenders:
            print(f"error: {offender}", file=sys.stderr)
        sys.exit(1)


main()
