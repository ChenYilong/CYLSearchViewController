#!/bin/bash
# Tests scripts/ci-docs-only.sh on a throwaway repository with real commits: documents only -> true; a workflow, a script, a source,
# a resource, a lock file, or a mix of documents and code -> false; empty, all-zero, unknown and equal before commits -> false.
set -euo pipefail
SCRIPT="$(cd "$(dirname "$0")" && pwd)/ci-docs-only.sh"
DIR="$(mktemp -d)"
trap 'rm -rf "$DIR"' EXIT
cd "$DIR"
git init -q .
git config user.email test@example.com
git config user.name test
mkdir -p docs/sub .github/workflows scripts Sources/Core .agents/skills/x
printf 'a\n' > README.md; printf 'a\n' > LICENSE; printf 'a\n' > docs/a.md
printf 'a\n' > .github/workflows/ci.yml; printf 'a\n' > scripts/run.sh; printf 'a\n' > Sources/Core/A.swift
git add -A; git commit -q -m base
BASE="$(git rev-parse HEAD)"
fail=0
expect() { # expect <label> <expected> <before> <head>
  got="$(bash "$SCRIPT" "$3" "$4")"
  if [ "$got" = "docs_only=$2" ]; then echo "ok   $1 -> $got"; else echo "FAIL $1 -> $got (expected docs_only=$2)"; fail=1; fi
}
commit() { git add -A; git commit -q -m "$1"; }

printf 'b\n' >> README.md; printf 'b\n' >> docs/a.md; printf 'b\n' > docs/sub/new.png; printf 'b\n' >> LICENSE
printf 'b\n' > .agents/skills/x/SKILL.md; printf 'b\n' > AGENTS.md; commit docs
DOCS="$(git rev-parse HEAD)"
expect "documents only (md, docs/, image under docs/, LICENSE, SKILL.md)" true "$BASE" "$DOCS"

printf 'b\n' >> .github/workflows/ci.yml; commit workflow
expect "workflow changed" false "$DOCS" "$(git rev-parse HEAD)"
printf 'b\n' >> scripts/run.sh; commit script
expect "script changed" false "$(git rev-parse HEAD~1)" "$(git rev-parse HEAD)"
printf 'b\n' >> Sources/Core/A.swift; commit source
expect "source changed" false "$(git rev-parse HEAD~1)" "$(git rev-parse HEAD)"
printf 'b\n' > Podfile.lock; commit lock
expect "lock file changed" false "$(git rev-parse HEAD~1)" "$(git rev-parse HEAD)"
printf 'b\n' >> README.md; printf 'b\n' >> scripts/run.sh; commit mixed
expect "documents and a script together" false "$(git rev-parse HEAD~1)" "$(git rev-parse HEAD)"
expect "a range with one code commit between documents" false "$BASE" "$(git rev-parse HEAD)"

HEAD_NOW="$(git rev-parse HEAD)"
expect "empty before" false "" "$HEAD_NOW"
expect "all-zero before" false "0000000000000000000000000000000000000000" "$HEAD_NOW"
expect "unknown before" false "1234567890123456789012345678901234567890" "$HEAD_NOW"
expect "equal before and head" false "$HEAD_NOW" "$HEAD_NOW"

# The last green commit (scripts/ci-last-green.sh): the newest listed commit that is an ancestor of the head.
LG="$(cd "$(dirname "$SCRIPT")" && pwd)/ci-last-green.sh"
last() { # last <label> <expected> <head> <ids...>
  label="$1"; want="$2"; head="$3"; shift 3
  got="$(printf '%s\n' "$@" | bash "$LG" "$head")"
  if [ "$got" = "$want" ]; then echo "ok   $label -> ${got:-none}"; else echo "FAIL $label -> ${got:-none} (expected ${want:-none})"; fail=1; fi
}
last "newest ancestor wins" "$BASE" "$HEAD_NOW" "1234567890123456789012345678901234567890" "$BASE" "$DOCS"
last "documents commit as green base" "$DOCS" "$HEAD_NOW" "$DOCS" "$BASE"
last "nothing listed" "" "$HEAD_NOW"
last "only unknown ids" "" "$HEAD_NOW" "1234567890123456789012345678901234567890"
git checkout -q -b side "$BASE"; printf 'c\n' > Other.txt; commit side
last "a commit of another line is skipped" "$BASE" "$(git rev-parse HEAD)" "$HEAD_NOW" "$BASE"
# A documents commit on top of a never-green code commit: the base is the older green one, and the range holds code.
expect "range from the last green commit holds code" false "$BASE" "$HEAD_NOW"
exit "$fail"
