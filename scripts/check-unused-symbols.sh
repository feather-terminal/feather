#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
if ! command -v periphery >/dev/null 2>&1; then
    echo "error: periphery not installed — the unused-symbol check cannot run" >&2
    echo "install it with: brew install periphery" >&2
    exit 1
fi
periphery scan --disable-update-check --quiet "$@"
