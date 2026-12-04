#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
if command -v ast-grep >/dev/null 2>&1; then
    ast-grep scan
else
    echo "warning: ast-grep not installed — skipping dependency/naming checks" >&2
fi
bash scripts/check-test-collections-independence.sh
swift run FeatherCoreTestRunner --no-parallel "$@"
