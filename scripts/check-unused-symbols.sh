#!/bin/bash
# Fails if the package declares anything nothing in the package uses: unreferenced
# types, functions, properties and parameters, declarations that are `public` when
# internal would do, and unused imports. Public symbols count — nothing outside
# this repository links against these modules, so there is no API to keep around
# for someone else's benefit.
#
# The compiler can't see any of this (it type-checks a module without knowing who
# calls it), so this check indexes the whole package with Periphery instead. That
# means a full build with an index store attached: expect a couple of minutes, and
# a rebuild afterwards since the index-store flags differ from a plain build.
#
# Retained exceptions, and why each one is legitimate, live in .periphery.yml.
set -euo pipefail
cd "$(dirname "$0")/.."
if ! command -v periphery >/dev/null 2>&1; then
    echo "error: periphery not installed — the unused-symbol check cannot run" >&2
    echo "install it with: brew install periphery" >&2
    exit 1
fi
periphery scan --disable-update-check --quiet "$@"
