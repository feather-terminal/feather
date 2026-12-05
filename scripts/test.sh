#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
bash scripts/check-workflow-comments.sh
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
bash scripts/check-test-collections-independence.sh
swift run FeatherCoreTestRunner --no-parallel "$@"
