#!/bin/bash
# Each file in Tests/TestCollections must be self-contained: no test file may
# reference another test file's top-level type. ast-grep can't parameterize a
# rule by "the current file's own name" across many files, so this check is a
# small dedicated script instead of an ast-grep rule.
set -euo pipefail
cd "$(dirname "$0")/.."

violations=0
names=()
for f in Tests/TestCollections/*.swift; do
    names+=("$(basename "$f" .swift)")
done

for f in Tests/TestCollections/*.swift; do
    own="$(basename "$f" .swift)"
    code="$(grep -v '^\s*///\?' "$f")"
    for other in "${names[@]}"; do
        if [ "$other" != "$own" ] && grep -qw "$other" <<<"$code"; then
            echo "error: Tests/TestCollections/$own.swift references $other — TestCollections files must not depend on each other" >&2
            violations=1
        fi
    done
done

exit $violations
