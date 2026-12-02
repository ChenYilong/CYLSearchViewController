#!/bin/bash
# Usage: scripts/ci-docs-only.sh <reference commit> <head commit>
#
# Decides whether the change between two commits is documents only, so that the CI jobs need no run. Prints `docs_only=true` when
# every file changed between the two commits is a document, otherwise `docs_only=false`. A document is: any Markdown file, anything
# under docs/, and LICENSE. Workflows, scripts, sources, resources, build files and lock files are code. An empty, all-zero or
# unknown <reference> (first push, force push, manual run), or no change at all, means `false`: CI runs.
# scripts/ci-changes.sh calls it with the nearest earlier commit that has a successful run of the workflow.
# Copied from CollectionViewClassifyMenu (branch feat/harmony, docs/prompts/ci-documents-only.md) on 2026-12-02 and adapted to English.
set -euo pipefail
BEFORE="${1:-}"
HEAD_SHA="${2:-HEAD}"
if [ -z "$BEFORE" ] || [ "$BEFORE" = "0000000000000000000000000000000000000000" ] || ! git cat-file -e "$BEFORE^{commit}" 2> /dev/null; then
  echo "docs_only=false"
  exit 0
fi
# --no-renames: a rename lists both paths, so moving code into docs/ or renaming it to .md still counts as code.
CHANGED="$(git diff --no-renames --name-only "$BEFORE" "$HEAD_SHA")"
CODE="$(printf '%s\n' "$CHANGED" | grep -v -E '(\.md$|^docs/|^LICENSE$)' || true)"
if [ -n "$CHANGED" ] && [ -z "$CODE" ]; then
  echo "docs_only=true"
else
  echo "docs_only=false"
fi
