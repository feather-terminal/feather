import re
import sys
from pathlib import Path

REPOSITORY_ROOT = Path(__file__).resolve().parent.parent
TEST_COLLECTION_DIRECTORY = REPOSITORY_ROOT / "Tests" / "TestCollections"

CROSS_REFERENCE_IS_FORBIDDEN = (
    "TestCollections files must be self-contained and must not reference each other"
)


def test_collection_files():
    return sorted(TEST_COLLECTION_DIRECTORY.glob("*.swift"))


def top_level_type_name_of(swift_path):
    return swift_path.stem


def whole_word_occurs_in(word, text):
    return re.search(rf"\b{re.escape(word)}\b", text) is not None


def other_collections_referenced_by(swift_path, every_collection_name):
    own_name = top_level_type_name_of(swift_path)
    source = swift_path.read_text()
    return [
        other_name
        for other_name in every_collection_name
        if other_name != own_name and whole_word_occurs_in(other_name, source)
    ]


def collect_violations():
    every_collection_name = [top_level_type_name_of(path) for path in test_collection_files()]
    violations = []
    for swift_path in test_collection_files():
        for referenced_name in other_collections_referenced_by(swift_path, every_collection_name):
            violations.append((swift_path, top_level_type_name_of(swift_path), referenced_name))
    return violations


def main():
    violations = collect_violations()
    for swift_path, own_name, referenced_name in violations:
        relative_path = swift_path.relative_to(REPOSITORY_ROOT)
        print(
            f"{relative_path}: {own_name} references {referenced_name} — "
            f"{CROSS_REFERENCE_IS_FORBIDDEN}",
            file=sys.stderr,
        )
    if violations:
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
