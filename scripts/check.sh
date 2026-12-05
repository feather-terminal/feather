#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
bash scripts/lint.sh
bash scripts/test.sh "$@"
