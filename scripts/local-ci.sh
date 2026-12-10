#!/bin/bash
# Dry run of GitHub CI on this machine: the same commands, in the same order, as the jobs of
# .github/workflows/ios.yml, api-alignment.yml and screenshot-labels.yml (docs/instructions/ci-cd.md, "Local CI before GitHub CI").
#
# Usage: bash scripts/local-ci.sh [--quick] [--base <commit>]
#   --quick        only the Ubuntu jobs (no Xcode build, no simulator)
#   --base <c>     base commit for the screenshot labels (default: merge base with origin/master)
#
# Writes one log per step and build/local-ci/summary.md (an "Item | State" table that can be pasted into the pull request).
# The macOS jobs use a simulator this script creates and deletes; it never touches another simulator.
# Parity: the script fails when a workflow runs a script that this file does not run (list below), so a new CI step
# cannot be missed locally. Steps with no local equivalent are listed in NOT_LOCAL with the reason.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT" || exit 1
QUICK=0
BASE=""
while [ $# -gt 0 ]; do
  case "$1" in
    --quick) QUICK=1 ;;
    --base) BASE=$2; shift ;;
    *) echo "usage: bash scripts/local-ci.sh [--quick] [--base <commit>]" >&2; exit 2 ;;
  esac
  shift
done
OUT=build/local-ci
rm -rf "$OUT"
mkdir -p "$OUT"
HEAD_SHA=$(git rev-parse HEAD)
[ -n "$BASE" ] || BASE=$(git merge-base origin/master HEAD 2>/dev/null || git rev-list --max-parents=0 HEAD | tail -n 1)
ROWS=""
FAILED=0
PASSED=0

step() { # step <job name> <command...>: runs the command, logs it, records the row
  local name=$1 log
  shift
  log="$OUT/$(printf '%s' "$name" | tr -c 'A-Za-z0-9' '-').log"
  printf '%-45s ' "$name"
  if "$@" > "$log" 2>&1; then
    echo pass; PASSED=$((PASSED + 1)); ROWS="$ROWS| $name | pass |"$'\n'
  else
    echo "FAIL (log: $log)"; FAILED=$((FAILED + 1))
    ROWS="$ROWS| $name | **fail**: $(grep -v '^[[:space:]]*$' "$log" | tail -n 1 | cut -c1-120 | tr '|' '/') |"$'\n'
  fi
}

# Workflow scripts with no local equivalent, and why (the parity check accepts them).
NOT_LOCAL="scripts/publish-screenshots.sh" # pushes the screenshots to the screenshots branch; GitHub only

parity() { # every script a workflow runs is run here or listed in NOT_LOCAL
  local missing=0 s
  while read -r s; do
    case " $NOT_LOCAL " in *" $s "*) continue ;; esac
    grep -q "step .*$s" "$ROOT/scripts/local-ci.sh" || { echo "$s is run by a workflow but not by scripts/local-ci.sh"; missing=1; }
  done < <(grep -hoE '(android/merged/)?scripts/[A-Za-z0-9_.-]+\.(sh|py|mjs)' .github/workflows/ios.yml \
      .github/workflows/api-alignment.yml .github/workflows/screenshot-labels.yml | sort -u)
  return $missing
}

source_warnings() { # ios.yml, job example, step "Fail on warnings in Sources/"
  local found
  found=$( (grep -hE '/Sources/CYLSearchBar/[^:]*\.(swift|m|h):[0-9]*:[0-9]*: warning: ' build/build.log build/analyze.log || true) | sort -u)
  echo "Source warnings: $(printf '%s' "$found" | grep -c .)"
  [ -z "$found" ] || { echo "$found"; return 1; }
}

docs_unchanged() { git diff --exit-code -- docs; }

step "Parity with the workflows" parity
# ios.yml, job changes (informational: the decision GitHub would take for this head)
step "Changes (scripts/ci-changes.sh)" env HEAD_SHA="$HEAD_SHA" bash scripts/ci-changes.sh ios.yml
# ios.yml, job shellcheck
step "shellcheck" sh -c 'shellcheck scripts/*.sh'
step "shellcheck: scripts/test-ci-docs-only.sh" bash scripts/test-ci-docs-only.sh
step "shellcheck: scripts/check-podspec-parity.sh" sh scripts/check-podspec-parity.sh
# ios.yml, job comments
step "Public API comments: scripts/check-public-api-comments.sh" scripts/check-public-api-comments.sh
step "Public API comments: scripts/check-licenses.sh" scripts/check-licenses.sh
# api-alignment.yml, job tables
step "tables: android/merged/scripts/api-alignment.py" python3 -B android/merged/scripts/api-alignment.py
step "tables: scripts/harmonyos-api-alignment.py" python3 -B scripts/harmonyos-api-alignment.py
step "tables: scripts/miniprogram-api-alignment.py" python3 -B scripts/miniprogram-api-alignment.py
step "tables: scripts/flutter-api-alignment.py" python3 -B scripts/flutter-api-alignment.py
step "tables: scripts/react-native-api-alignment.py" python3 -B scripts/react-native-api-alignment.py
step "tables: scripts/wrapper-reverse-alignment.py" python3 -B scripts/wrapper-reverse-alignment.py
step "tables: scripts/harmonyos-scorecard.py" python3 -B scripts/harmonyos-scorecard.py
step "tables: committed tables up to date" docs_unchanged
step "tables: scripts/test_wrapper_api_alignment.py" python3 -B scripts/test_wrapper_api_alignment.py
# screenshot-labels.yml, job labels
step "labels: scripts/check-screenshot-labels.sh" sh scripts/check-screenshot-labels.sh "$BASE" "$HEAD_SHA"

SIM=""
if [ "$QUICK" = 0 ]; then
  SIM="cyl-local-ci-$$"
  xcrun simctl create "$SIM" com.apple.CoreSimulator.SimDeviceType.iPhone-17 com.apple.CoreSimulator.SimRuntime.iOS-26-5 > /dev/null \
    || { echo "cannot create simulator $SIM"; SIM=""; }
  trap '[ -z "$SIM" ] || xcrun simctl delete "$SIM" 2>/dev/null' EXIT
  # ios.yml, jobs core, example, unit-tests, screenshots (macOS)
  step "Swift package core: scripts/ci-build-core.sh" scripts/ci-build-core.sh
  step "Example build: scripts/ci-build-example.sh build" scripts/ci-build-example.sh build
  step "Example analyze: scripts/ci-build-example.sh analyze" scripts/ci-build-example.sh analyze
  step "Example: no warnings in Sources/" source_warnings
  step "Unit tests: scripts/unit-tests.sh" scripts/unit-tests.sh "$SIM"
  step "Example screenshots: scripts/example-screenshots.sh" bash scripts/example-screenshots.sh "$SIM"
fi

{
  echo "Local CI on \`${HEAD_SHA:0:8}\` ($(date '+%Y-%m-%d %H:%M %Z'), $(uname -s)$([ "$QUICK" = 1 ] && echo ', --quick: macOS jobs not run')): $PASSED passed, $FAILED failed."
  echo
  echo "| Item | State |"
  echo "|:---|:---|"
  printf '%s' "$ROWS"
  [ "$QUICK" = 0 ] || echo "| Swift package core, Example build and analyze, Unit tests, Example screenshots | not run (--quick) |"
  echo "| Publish screenshots | GitHub only (pushes to the screenshots branch) |"
} > "$OUT/summary.md"
echo
cat "$OUT/summary.md"
[ "$FAILED" = 0 ]
