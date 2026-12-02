#!/bin/bash
# Prints the newest commit of a list that is a known ancestor of (or equal to) the head: the "last green commit" of a branch
# (docs/instructions/ci-cd.md, "Documents-only pushes"). Used by the job `changes` of .github/workflows/ios.yml.
#   <commit ids, newest first, one per line> | scripts/ci-last-green.sh <head commit>
# The ids are the head commits of the successful runs of the workflow on this branch. A commit that is not in this clone, or not an
# ancestor of the head (rewritten history, another line), is skipped. Prints nothing when none qualifies: CI runs.
set -euo pipefail
HEAD_SHA="${1:-HEAD}"
while IFS= read -r sha; do
  [ -n "$sha" ] || continue
  git cat-file -e "$sha^{commit}" 2> /dev/null || continue
  if git merge-base --is-ancestor "$sha" "$HEAD_SHA" 2> /dev/null; then
    echo "$sha"
    exit 0
  fi
done
exit 0
