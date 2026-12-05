#!/bin/bash
# Fails if a workflow or Dependabot YAML file carries any comment other than the
# version a pinned action SHA stands for, i.e. `uses: owner/repo@<sha> # v1.2.3`.
#
# Those version comments are the one kind of comment that cannot drift unnoticed:
# Dependabot rewrites them in step with the SHA it bumps, and the pattern below
# also pins down their shape, so a malformed or SHA-less one fails here too.
#
# A `#` inside a block scalar (`run: |`) is shell code rather than YAML commentary,
# so block scalar bodies are skipped. A `#` inside a quoted scalar is data for the
# same reason, so quoted spans are blanked before the line is examined.
set -euo pipefail
cd "$(dirname "$0")/.."

# A `uses:` line pinned to a full 40-character SHA, carrying exactly one trailing
# `# v...` comment and nothing after it.
version_comment='^[[:space:]]*(-[[:space:]]+)?uses:[[:space:]]+[^[:space:]]+@[0-9a-f]{40}[[:space:]]+#[[:space:]]*v[^[:space:]]+[[:space:]]*$'

status=0

for file in .github/dependabot.yml .github/workflows/*.yml; do
    [ -e "$file" ] || continue

    block_indent=-1
    line_number=0

    while IFS= read -r line; do
        line_number=$((line_number + 1))

        # Blank lines carry nothing and do not close a block scalar.
        if [ -z "${line//[[:space:]]/}" ]; then
            continue
        fi

        leading="${line%%[![:space:]]*}"
        indent=${#leading}

        # A block scalar body runs until the first line indented no deeper than the
        # key that opened it.
        if [ "$block_indent" -ge 0 ]; then
            if [ "$indent" -gt "$block_indent" ]; then
                continue
            fi
            block_indent=-1
        fi

        if [[ $line =~ :[[:space:]]*[\|\>][-+]?[0-9]*[[:space:]]*$ ]]; then
            block_indent=$indent
            continue
        fi

        # Blank out quoted spans so a `#` inside a string is not read as a comment.
        scrubbed=$(printf '%s\n' "$line" | sed -E "s/'[^']*'//g; s/\"[^\"]*\"//g")

        # In YAML a `#` opens a comment only at line start or after whitespace.
        if [[ $scrubbed =~ (^|[[:space:]])\# ]]; then
            if [[ ! $line =~ $version_comment ]]; then
                echo "$file:$line_number: comment is not an action version comment" >&2
                echo "  $line" >&2
                status=1
            fi
        fi
    done < "$file"
done

if [ "$status" -ne 0 ]; then
    echo "error: these YAML files may only comment the version a pinned SHA stands for" >&2
    exit 1
fi
