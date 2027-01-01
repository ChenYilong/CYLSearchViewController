#!/bin/bash
# Usage (in a workflow's `changes` job): scripts/ci-changes.sh <workflow file>
#   env: GH_TOKEN, GITHUB_REPOSITORY, HEAD_SHA (pull_request.head.sha || sha), BEFORE (github.event.before, optional),
#        BASE_SHA (github.event.pull_request.base.sha, empty on push), GITHUB_EVENT_NAME
#        GREEN_SHAS (tests only): a list of commit ids with a successful run, one per line; replaces the GitHub API query.
# Prints `code=true` or `code=false` (append it to $GITHUB_OUTPUT); the reason goes to stderr.
#
# Decides whether the CI jobs run (docs/instructions/ci-cd.md, "Documents-only pushes skip the CI jobs"): `code=false` only when
# some commit of the head's history (any parent, the head itself, the previous push `before` and a pull request's base included) has a
# successful completed run of the same workflow and the head differs from it in documents only (scripts/ci-docs-only.sh) or not at all.
# So a documents commit never turns untested code green. No such commit within the last REFERENCE_DEPTH commits: CI runs. A manual run
# (workflow_dispatch) always runs the CI.
# Copied from CollectionViewClassifyMenu (branch feat/harmony, scripts/ci-changes.sh) on 2026-12-02, adapted to English, with the
# GREEN_SHAS override added.
set -uo pipefail

WORKFLOW="${1:?usage: scripts/ci-changes.sh <workflow file>}"
REFERENCE_DEPTH="${REFERENCE_DEPTH:-50}"
cd "$(dirname "$0")/.." || exit 1
if [ "${GITHUB_EVENT_NAME:-}" = "workflow_dispatch" ]; then
    echo "Run the CI jobs: true (manual run)" >&2
    echo "code=true"
    exit 0
fi
HEAD_SHA="$(git rev-parse "${HEAD_SHA:-HEAD}^{commit}" 2> /dev/null)" || { echo "Run the CI jobs: true (head not found)" >&2; echo "code=true"; exit 0; }

# Commits with a successful completed run of this workflow (the newest 100 such runs).
if [ -n "${GREEN_SHAS+x}" ]; then
    GREEN="$(printf '%s\n' "$GREEN_SHAS" | sort -u)"
else
    GREEN="$(gh api "repos/$GITHUB_REPOSITORY/actions/workflows/$WORKFLOW/runs?status=success&per_page=100" \
        --jq '.workflow_runs[] | select(.display_title | startswith("Screenshots of PR ") | not) | .head_sha' 2> /dev/null | sort -u)"
fi

# Candidates, nearest first: `before`, the pull request's base, then the head's history through every parent (a merge's second parent
# is where a pull request's own green run is; walking first parents only missed it, run 1044, 2026-12-03).
CANDIDATES="$( { for c in "${BEFORE:-}" "${BASE_SHA:-}"; do
        [ -n "$c" ] && git cat-file -e "$c^{commit}" 2> /dev/null && git merge-base --is-ancestor "$c" "$HEAD_SHA" 2> /dev/null && echo "$c"
    done
    git rev-list --date-order --max-count="$REFERENCE_DEPTH" "$HEAD_SHA" 2> /dev/null; } | awk '!seen[$0]++')"

# True when HEAD differs from $1 in documents only, or not at all (the same files as a commit whose run passed).
untested_code_free() {
    local ref="$1"
    git diff --no-renames --quiet "$ref" "$HEAD_SHA" 2> /dev/null && return 0
    [[ "$(bash scripts/ci-docs-only.sh "$ref" "$HEAD_SHA")" = "docs_only=true" ]]
}

REF=""
RUN_SHA=""
NEAREST=""
# The base moved on since the branch started: compare from the merge base, but require the base's own run to be green.
if [[ -n "${BASE_SHA:-}" ]] && git cat-file -e "$BASE_SHA^{commit}" 2> /dev/null && ! git merge-base --is-ancestor "$BASE_SHA" "$HEAD_SHA" 2> /dev/null; then
    MERGE_BASE="$(git merge-base "$BASE_SHA" "$HEAD_SHA" 2> /dev/null || true)"
    if [[ -n "$MERGE_BASE" ]] && printf '%s\n' "$GREEN" | grep -qx "$BASE_SHA" && untested_code_free "$MERGE_BASE"; then
        REF="$MERGE_BASE"; RUN_SHA="$BASE_SHA"
    fi
fi
if [[ -z "$REF" ]]; then
    # Every green candidate is tried, not only the nearest one.
    for c in $CANDIDATES; do
        printf '%s\n' "$GREEN" | grep -qx "$c" || continue
        [[ -n "$NEAREST" ]] || NEAREST="$c"
        if untested_code_free "$c"; then REF="$c"; RUN_SHA="$c"; break; fi
    done
fi

CODE=true
if [[ -n "$REF" ]]; then
    CODE=false
    REASON="documents only since $REF, whose $WORKFLOW run (on $RUN_SHA) succeeded"
elif [[ -n "$NEAREST" ]]; then
    REASON="code changed since every commit with a successful $WORKFLOW run, the nearest is $NEAREST"
else
    REASON="no commit with a successful $WORKFLOW run among the last $REFERENCE_DEPTH"
fi
echo "Run the CI jobs: $CODE ($REASON; head $HEAD_SHA)" >&2
echo "code=$CODE"
