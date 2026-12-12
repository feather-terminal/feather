#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
if ! command -v python3 >/dev/null 2>&1; then
    echo "error: python3 not installed — the comment policy check cannot run" >&2
    exit 1
fi
python3 scripts/check_comment_policy.py
if ! command -v ast-grep >/dev/null 2>&1; then
    echo "error: ast-grep not installed — dependency/naming/architecture checks cannot run" >&2
    echo "install it with: brew install ast-grep" >&2
    exit 1
fi
ast-grep scan
if ! command -v swiftlint >/dev/null 2>&1; then
    echo "error: swiftlint not installed — lint checks cannot run" >&2
    echo "install it with: brew install swiftlint" >&2
    exit 1
fi
swiftlint lint --quiet
python3 scripts/check_test_collection_independence.py
python3 scripts/check_main_thread_discipline.py
python3 scripts/check_fuzz_emitter_is_never_a_shell.py
