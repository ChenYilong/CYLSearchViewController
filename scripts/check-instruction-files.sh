#!/usr/bin/env bash
# Checks the instruction files against the tag rules (docs/instructions/meta.md, rules 1 to 6; docs/instructions/scripts.md).
#
# Usage: bash scripts/check-instruction-files.sh      (from any folder; no arguments, no network, no changes to files)
#
# Fails (exit 1) when:
#   - AGENTS.md, instructions.md or CLAUDE.md has more than 200 lines;
#   - AGENTS.md and instructions.md do not list the same `## <Category> (tag: `tag`)` headings in the same order;
#   - a tag heading has no docs/instructions/<tag>.md (the tag file) next to it;
#   - the first tag is not `behavioral`;
#   - a relative link of AGENTS.md or instructions.md to docs/ or scripts/ points to a file that does not exist.
# To change a rule: edit the matching block below and the same rule in docs/instructions/meta.md.
set -euo pipefail
cd "$(dirname "$0")/.."

status=0
fail() { echo "FAIL: $*"; status=1; }

for file in AGENTS.md instructions.md CLAUDE.md; do
  lines=$(wc -l < "$file")
  [ "$lines" -le 200 ] || fail "$file has $lines lines (limit 200)"
done

tags() { grep -oE '^## .*\(tag: `[a-z0-9-]+`\)' "$1" | sed -E 's/.*\(tag: `([a-z0-9-]+)`\)/\1/'; }
tags AGENTS.md > "${TMPDIR:-/tmp}/cyl-tags-agents.$$"
tags instructions.md > "${TMPDIR:-/tmp}/cyl-tags-instructions.$$"
trap 'rm -f "${TMPDIR:-/tmp}/cyl-tags-agents.$$" "${TMPDIR:-/tmp}/cyl-tags-instructions.$$"' EXIT
cmp -s "${TMPDIR:-/tmp}/cyl-tags-agents.$$" "${TMPDIR:-/tmp}/cyl-tags-instructions.$$" \
  || fail "AGENTS.md and instructions.md list different tags"
[ "$(head -n 1 "${TMPDIR:-/tmp}/cyl-tags-agents.$$")" = "behavioral" ] || fail "the first tag is not behavioral"

while read -r tag; do
  [ -f "docs/instructions/$tag.md" ] || fail "tag '$tag' has no docs/instructions/$tag.md"
done < "${TMPDIR:-/tmp}/cyl-tags-agents.$$"

for file in AGENTS.md instructions.md; do
  while read -r target; do
    [ -e "$target" ] || fail "$file links to a missing file: $target"
  done < <(grep -oE '\]\((docs|scripts)/[^)#]+' "$file" | sed 's/^](//' | sort -u)
done

[ "$status" -eq 0 ] && echo "Instruction files: OK ($(wc -l < "${TMPDIR:-/tmp}/cyl-tags-agents.$$") tags)"
exit "$status"
