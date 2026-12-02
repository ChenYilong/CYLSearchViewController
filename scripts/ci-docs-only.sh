#!/bin/bash
# Decides whether a push changed only documents, so that CI needs no new run (owner, 2026-12-02; the approach of
# CYLDeallocBlockExecutor's Tests/ci-docs-only.sh). Used by the job `changes` of .github/workflows/ios.yml; docs/instructions/ci-cd.md.
#   scripts/ci-docs-only.sh <before commit> <head commit>
# Prints `docs_only=true` when every file changed between the two commits is a document, otherwise `docs_only=false`.
# A document is: any Markdown file (README, AGENTS.md, CLAUDE.md, instructions.md, every SKILL.md, CHANGELOG.md), anything under docs/,
# and LICENSE. Workflows, scripts, sources, resources, build files and lock files are code.
# A missing, all-zero, unknown or equal <before> (first push, force push, manual run, nothing changed) means `false`: CI runs.
set -euo pipefail
BEFORE="${1:-}"
HEAD_SHA="${2:-HEAD}"
if [ -z "$BEFORE" ] || [ "$BEFORE" = "0000000000000000000000000000000000000000" ] || ! git cat-file -e "$BEFORE^{commit}" 2> /dev/null; then
  echo "docs_only=false"
  exit 0
fi
CHANGED="$(git diff --name-only "$BEFORE" "$HEAD_SHA")"
CODE="$(printf '%s\n' "$CHANGED" | grep -v -E '(\.md$|^docs/|^LICENSE$|^$)' || true)"
if [ -z "$CODE" ] && [ -n "$CHANGED" ]; then
  echo "docs_only=true"
else
  echo "docs_only=false"
fi
