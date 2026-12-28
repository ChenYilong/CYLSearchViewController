#!/bin/bash
# Usage: bash scripts/check-merge-conflict.sh <base> <head>
#
# The merge-conflict gate of the CI workflows: merges two commits in memory (`git merge-tree --write-tree`, git 2.38 or later)
# and fails when they conflict. Nothing is written to the working tree or to a branch.
# Needs: both commits and their common history in the clone (checkout with fetch-depth: 0).
# Exit status: 0 when they merge cleanly, 1 on a merge conflict, 2 when the check itself could not run.
set -u

if [ $# -ne 2 ]; then
  echo "usage: bash scripts/check-merge-conflict.sh <base> <head>" >&2
  exit 2
fi

for commit in "$1" "$2"; do
  if ! git rev-parse --verify --quiet "$commit^{commit}" > /dev/null; then
    echo "::error::merge conflict check could not run: unknown commit '$commit'"
    exit 2
  fi
done

status=0
output=$(git merge-tree --write-tree --name-only "$1" "$2") || status=$?

case "$status" in
  0)
    echo "no merge conflict: $2 merges cleanly into $1"
    ;;
  1)
    printf '%s\n' "$output" | sed 1d
    echo "::error::merge conflict with base: CI not started"
    exit 1
    ;;
  *)
    echo "::error::merge conflict check could not run: git merge-tree exit $status"
    exit 2
    ;;
esac
