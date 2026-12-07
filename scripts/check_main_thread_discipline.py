import re
import sys
from pathlib import Path

REPOSITORY_ROOT = Path(__file__).resolve().parent.parent
TEST_COLLECTION_DIRECTORY = REPOSITORY_ROOT / "Tests" / "TestCollections"
INSTRUCTION_PROTOCOL_FILE = REPOSITORY_ROOT / "Tests" / "Instruction" / "Instruction.swift"
TERMINAL_SOURCE_DIRECTORY = REPOSITORY_ROOT / "Sources" / "Terminal"
SWIFTTERM_SOURCE_DIRECTORY = REPOSITORY_ROOT / ".build" / "checkouts" / "SwiftTerm" / "Sources" / "SwiftTerm"
RECORDED_DELEGATE_SURFACE_FILE = REPOSITORY_ROOT / "scripts" / "swiftterm-off-main-delegate-methods.txt"

ISOLATED_RUN_REQUIREMENT = "@MainActor func run(in context: ExecutionContext) throws"


def violations_of_the_isolated_run_requirement():
    source = INSTRUCTION_PROTOCOL_FILE.read_text()
    if ISOLATED_RUN_REQUIREMENT in source:
        return []
    return [
        f"{INSTRUCTION_PROTOCOL_FILE.relative_to(REPOSITORY_ROOT)}: Instruction.run must be declared "
        f"'{ISOLATED_RUN_REQUIREMENT}'. It drives AppKit through the real SidebarViewController, and "
        "dropping the isolation lets collections run the UI layer off the main thread."
    ]


def violations_of_main_actor_test_collections():
    offenders = []
    for path in sorted(TEST_COLLECTION_DIRECTORY.glob("*.swift")):
        source = path.read_text()
        if re.search(r"(?m)^@MainActor\s*\nstruct \w+ \{", source):
            continue
        offenders.append(
            f"{path.relative_to(REPOSITORY_ROOT)}: the test collection must be annotated @MainActor so it "
            "drives the workspace on the thread the application uses."
        )
    return offenders


def recorded_delegate_methods():
    return {
        line.strip()
        for line in RECORDED_DELEGATE_SURFACE_FILE.read_text().splitlines()
        if line.strip()
    }


def delegate_methods_found_in_the_swiftterm_checkout():
    if not SWIFTTERM_SOURCE_DIRECTORY.is_dir():
        return None
    names = set()
    for path in SWIFTTERM_SOURCE_DIRECTORY.rglob("*.swift"):
        for match in re.finditer(
            r"nonisolated\s+(?:open|public)\s+func\s+(\w+)\s*\(\s*source:\s*Terminal\b",
            path.read_text(),
        ):
            names.add(match.group(1))
    return names


def violations_of_the_recorded_delegate_surface():
    found = delegate_methods_found_in_the_swiftterm_checkout()
    if found is None or found == recorded_delegate_methods():
        return []
    recorded = recorded_delegate_methods()
    return [
        f"{RECORDED_DELEGATE_SURFACE_FILE.relative_to(REPOSITORY_ROOT)} no longer matches SwiftTerm. "
        f"Added in SwiftTerm: {sorted(found - recorded) or 'none'}. "
        f"Gone from SwiftTerm: {sorted(recorded - found) or 'none'}. "
        "Regenerate the file so the override check covers the current delegate surface."
    ]


def violations_of_nonisolated_delegate_overrides(watched_names):
    offenders = []
    for path in sorted(TERMINAL_SOURCE_DIRECTORY.rglob("*.swift")):
        for line in path.read_text().splitlines():
            match = re.match(r"\s*(?P<modifiers>[\w\s]*?)\boverride\b(?P<rest>[\w\s]*?)\bfunc\s+(?P<name>\w+)\s*\(\s*source:\s*Terminal\b", line)
            if match is None:
                continue
            if match.group("name") not in watched_names:
                continue
            if "nonisolated" in match.group("modifiers") + match.group("rest"):
                continue
            offenders.append(
                f"{path.relative_to(REPOSITORY_ROOT)}: override of '{match.group('name')}(source: Terminal)' must "
                "be declared nonisolated. SwiftTerm calls it on its parse thread, and without the keyword the "
                "override silently inherits NSView's @MainActor so the compiler stops reporting off-main AppKit use."
            )
    return offenders


def main():
    offenders = violations_of_the_isolated_run_requirement()
    offenders += violations_of_main_actor_test_collections()
    offenders += violations_of_the_recorded_delegate_surface()
    offenders += violations_of_nonisolated_delegate_overrides(recorded_delegate_methods())
    if offenders:
        for offender in offenders:
            print(f"error: {offender}", file=sys.stderr)
        sys.exit(1)


main()
