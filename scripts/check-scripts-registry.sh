#!/bin/bash
# Usage: bash scripts/check-scripts-registry.sh
#
# Checks the scripts registry (docs/instructions/scripts.md, tag `scripts`) against the files in scripts/, both ways:
#   - every file in scripts/, and in a helper folder one level down (search-icons/ is one entry), is named in the registry;
#   - every registry row (a table row that starts with a backticked name) names a file or folder that exists.
# Exit status: 0 when both hold, 1 when one does not. Read-only; no network.
# Change it: the helper folders that count as one entry are in ONE_ENTRY_DIRS.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
REGISTRY="$ROOT/docs/instructions/scripts.md"
ONE_ENTRY_DIRS="search-icons"
status=0

[[ -f "$REGISTRY" ]] || { echo "missing $REGISTRY" >&2; exit 1; }

# shellcheck disable=SC2016  # the backticks are literal Markdown, not a command substitution
registered=$(grep -oE '^\| `[^`]+`|^- `[^`]+`' "$REGISTRY" | sed -E 's/^(\| |- )`//; s/`$//')

actual=$(
  cd "$ROOT/scripts"
  for entry in *; do
    if [[ -d "$entry" ]]; then
      if [[ " $ONE_ENTRY_DIRS " == *" $entry "* ]]; then
        echo "$entry/"
      else
        for inner in "$entry"/*; do echo "$inner"; done
      fi
    else
      echo "$entry"
    fi
  done
)

while IFS= read -r name; do
  grep -qxF "$name" <<< "$registered" || { echo "not in the registry: scripts/$name" >&2; status=1; }
done <<< "$actual"

while IFS= read -r name; do
  [[ -e "$ROOT/scripts/$name" ]] || { echo "registry row without a script: $name" >&2; status=1; }
done <<< "$registered"

[[ "$status" -ne 0 ]] || echo "scripts registry: ok ($(grep -c . <<< "$actual") entries)"
exit "$status"
