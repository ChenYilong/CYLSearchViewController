#!/bin/bash
# Dry run of GitHub CI on this machine: the same commands, in the same order, as the jobs of the workflows under
# .github/workflows (docs/instructions/ci-cd.md, "Local CI before GitHub CI").
#
# Usage: bash scripts/local-ci.sh [--quick] [--base <commit>]
#   --quick        only the Ubuntu jobs (no Xcode build, no simulator); the platform jobs of platforms.yml run in both modes
# A platform job whose tools are missing on this machine (JDK 17, Android SDK, Flutter, Yarn, Node) is reported as "not run"
# with the reason; it never counts as passed. Set JAVA_HOME and ANDROID_HOME to point at them.
#   --base <c>     base commit for the screenshot labels (default: merge base with origin/master; on master, the first parent)
#
# Writes one log per step and build/local-ci/summary.md (an "Item | State" table that can be pasted into the pull request).
# The macOS jobs use a simulator this script creates and deletes; it never touches another simulator.
# Parity: the first step fails when a workflow under .github/workflows calls a script, with its first argument, that no `step`
# command below calls, so a new CI step cannot be missed locally. Scripts with no local equivalent are listed in NOT_LOCAL with the
# reason. Inline `run:` commands that call no script are not checked; keep them in this file by hand.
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
# Python for the table scripts. On Windows `python3` can be the Microsoft Store stub, which only prints a hint and fails:
# take the first of python3, python and the `py -3` launcher that really runs. PYTHONUTF8 keeps Windows off its ANSI code page.
PY=(python3)
for candidate in "python3" "python" "py -3"; do
  # shellcheck disable=SC2086 # "py -3" is a command with an argument
  if $candidate -c 'import sys; sys.exit(sys.version_info < (3, 8))' > /dev/null 2>&1; then
    read -r -a PY <<< "$candidate"
    break
  fi
done
export PYTHONUTF8=1
OUT=build/local-ci
rm -rf "$OUT"
mkdir -p "$OUT"
HEAD_SHA=$(git rev-parse HEAD)
# The summary names HEAD; say so when the working tree differs from it.
DIRTY=""
[ -z "$(git status --porcelain --untracked-files=no)" ] || DIRTY=", uncommitted changes on top"
if [ -z "$BASE" ]; then
  BASE=$(git merge-base origin/master HEAD 2>/dev/null || git rev-list --max-parents=0 HEAD | tail -n 1)
  # On master the merge base is HEAD itself, which would check nothing: take the first parent, as a push run does.
  [ "$BASE" != "$HEAD_SHA" ] || BASE=$(git rev-parse HEAD^ 2>/dev/null || echo "$HEAD_SHA")
fi
# SwiftPM writes a root Package.resolved during the build; a leftover lock would pin versions on the next local run while
# GitHub resolves fresh. Remove it at exit when it was not there at the start.
HAD_RESOLVED=0
[ ! -e Package.resolved ] || HAD_RESOLVED=1
SIM=""
cleanup() {
  [ -z "$SIM" ] || xcrun simctl delete "$SIM" 2>/dev/null
  [ "$HAD_RESOLVED" = 1 ] || rm -f Package.resolved
}
trap cleanup EXIT
ROWS=""
FAILED=0
PASSED=0
NOT_RUN=0

step() { # step <job name> <command...>: runs the command, logs it, records the row
  local name=$1 log
  shift
  log="$OUT/$(printf '%s' "$name" | tr -c 'A-Za-z0-9' '-').log"
  printf '%-45s ' "$name"
  if "$@" > "$log" 2>&1; then
    echo pass; PASSED=$((PASSED + 1)); ROWS="$ROWS| $name | pass |"$'\n'
  else
    echo "FAIL (log: $log)"; FAILED=$((FAILED + 1))
    # Only the log name: the summary is posted on a public pull request, and log lines carry local paths or private values.
    ROWS="$ROWS| $name | **fail** (\`$log\`) |"$'\n'
  fi
}

platform_step() { # platform_step <job name> <missing tools, empty when none> <command...>
  local name=$1 missing=$2
  shift 2
  if [ -n "$missing" ]; then
    printf '%-45s not run (%s)\n' "$name" "$missing"
    NOT_RUN=$((NOT_RUN + 1)); ROWS="$ROWS| $name | not run: $missing |"$'\n'
  else
    step "$name" "$@"
  fi
}

need() { # need <tool>...: prints the tools that are not on PATH
  local t out=""
  for t in "$@"; do command -v "$t" > /dev/null 2>&1 || out="$out${out:+, }no $t"; done
  printf '%s' "$out"
}

android_missing() { # JDK 17 and an Android SDK, from the environment or the usual macOS places
  local out=""
  [ -n "${JAVA_HOME:-}" ] || JAVA_HOME=$(/usr/libexec/java_home -v 17 2>/dev/null || true)
  if [ -z "${JAVA_HOME:-}" ] || ! "$JAVA_HOME/bin/java" -version 2>&1 | grep -q 'version "17'; then out="no JDK 17 (set JAVA_HOME)"; fi
  [ -n "${ANDROID_HOME:-}" ] || { [ ! -d "$HOME/Library/Android/sdk" ] || ANDROID_HOME="$HOME/Library/Android/sdk"; }
  [ -n "${ANDROID_HOME:-}" ] && [ -d "$ANDROID_HOME/platforms" ] || out="$out${out:+, }no Android SDK (set ANDROID_HOME)"
  export JAVA_HOME ANDROID_HOME
  printf '%s' "$out"
}

# Workflow scripts with no local equivalent, and why (the parity check accepts them).
# ci-publish-screenshots.sh pushes to the image repository and comments; publish-platforms.sh uploads packages; sync-spm-mirror.sh pushes the mirror;
# check-min-release-version.sh reads CYLTabBarController master over the network at release time (its test runs above).
NOT_LOCAL="scripts/ci-publish-screenshots.sh scripts/publish-platforms.sh scripts/sync-spm-mirror.sh scripts/check-min-release-version.sh"

parity() { # every script call (script and first argument) of every workflow is a step command here, or in NOT_LOCAL
  local missing=0 call commands
  commands=$(sed -n -E 's/^ *(platform_)?step "[^"]*" //p' "$ROOT/scripts/local-ci.sh")
  while read -r call; do
    case " $NOT_LOCAL " in *" ${call%% *} "*) continue ;; esac
    printf '%s\n' "$commands" | grep -qF -- "$call" \
      || { echo "a workflow runs '$call', no step of scripts/local-ci.sh does"; missing=1; }
  done < <(grep -vhE '^[[:space:]]*#' .github/workflows/*.yml \
      | grep -oE '(android/merged/)?scripts/[A-Za-z0-9_.-]+\.(sh|py|mjs)( [a-z][a-z0-9.-]*)?' | sort -u)
  return $missing
}

no_simulator() { echo "simulator $SIM could not be created; the step did not run"; return 1; }

source_warnings() { # ios.yml, job example, step "Fail on warnings in Sources/"
  local found
  found=$( (grep -hE '/Sources/CYL(SearchBar|BottomSearchBar)/[^:]*\.(swift|m|h):[0-9]*:[0-9]*: warning: ' build/build.log build/analyze.log || true) | sort -u)
  echo "Source warnings: $(printf '%s' "$found" | grep -c .)"
  [ -z "$found" ] || { echo "$found"; return 1; }
}

docs_unchanged() { git diff --exit-code -- docs; }

step "Parity with the workflows" parity
# every pull_request workflow, job merge-conflict (the base of the pull request there; origin/master here)
step "Merge conflicts: scripts/check-merge-conflict.sh" bash scripts/check-merge-conflict.sh origin/master "$HEAD_SHA"
# ios.yml, job changes (informational: the decision GitHub would take for this head)
step "Changes (scripts/ci-changes.sh)" env HEAD_SHA="$HEAD_SHA" bash scripts/ci-changes.sh ios.yml
# ios.yml, job shellcheck
step "shellcheck" sh -c 'shellcheck scripts/*.sh'
step "shellcheck: scripts/test-ci-docs-only.sh" bash scripts/test-ci-docs-only.sh
step "shellcheck: scripts/test-min-release-version.sh" bash scripts/test-min-release-version.sh
step "shellcheck: scripts/check-podspec-parity.sh" sh scripts/check-podspec-parity.sh
step "shellcheck: scripts/check-scripts-registry.sh" bash scripts/check-scripts-registry.sh
# ios.yml, job comments
step "Public API comments: scripts/check-public-api-comments.sh" scripts/check-public-api-comments.sh
step "Public API comments: scripts/check-licenses.sh" scripts/check-licenses.sh
# lint.yml: job lint-changes, then job lint (one target each); arkts has no runner, so it runs only here
step "Lint changes (scripts/ci-changes.sh)" env HEAD_SHA="$HEAD_SHA" bash scripts/ci-changes.sh lint.yml
platform_step "Lint shell: scripts/lint.sh shell" "$(need shellcheck)" bash scripts/lint.sh shell
platform_step "Lint yaml: scripts/lint.sh yaml" "$(need python3)" bash scripts/lint.sh yaml
platform_step "Lint python: scripts/lint.sh python" "$(need python3)" bash scripts/lint.sh python
platform_step "Lint javascript: scripts/lint.sh javascript" "$(need node npm)" bash scripts/lint.sh javascript
platform_step "Lint swift: scripts/lint.sh swift" "$([[ "$(uname -s)" = Darwin ]] || need docker)" bash scripts/lint.sh swift
# JDK 17 first: lint.sh kotlin takes JAVA_HOME's java, and the java on PATH can be the macOS stub without a JDK.
[ -n "${JAVA_HOME:-}" ] || JAVA_HOME=$(/usr/libexec/java_home -v 17 2>/dev/null || true)
export JAVA_HOME
JDK_MISSING=""
"${JAVA_HOME:+$JAVA_HOME/bin/}java" -version > /dev/null 2>&1 || JDK_MISSING="no JDK (set JAVA_HOME)"
platform_step "Lint kotlin: scripts/lint.sh kotlin" "$JDK_MISSING" bash scripts/lint.sh kotlin
platform_step "Lint powershell: scripts/lint.sh powershell" "$(need pwsh)" bash scripts/lint.sh powershell
DEVECO_MISSING=""
[[ -d "${DEVECO_HOME:-/Applications/DevEco-Studio.app/Contents}/plugins/codelinter" ]] || DEVECO_MISSING="no DevEco Studio"
platform_step "Lint arkts: scripts/lint.sh arkts" "$DEVECO_MISSING" bash scripts/lint.sh arkts
# api-alignment.yml, job tables
step "tables: android/merged/scripts/api-alignment.py" "${PY[@]}" -B android/merged/scripts/api-alignment.py
step "tables: scripts/harmonyos-api-alignment.py" "${PY[@]}" -B scripts/harmonyos-api-alignment.py
step "tables: scripts/miniprogram-api-alignment.py" "${PY[@]}" -B scripts/miniprogram-api-alignment.py
step "tables: scripts/flutter-api-alignment.py" "${PY[@]}" -B scripts/flutter-api-alignment.py
step "tables: scripts/react-native-api-alignment.py" "${PY[@]}" -B scripts/react-native-api-alignment.py
step "tables: scripts/wrapper-reverse-alignment.py" "${PY[@]}" -B scripts/wrapper-reverse-alignment.py
step "tables: scripts/harmonyos-scorecard.py" "${PY[@]}" -B scripts/harmonyos-scorecard.py
step "tables: committed tables up to date" docs_unchanged
step "tables: scripts/test_wrapper_api_alignment.py" "${PY[@]}" -B scripts/test_wrapper_api_alignment.py
# screenshot-labels.yml, job labels
step "labels: scripts/check-screenshot-labels.sh" sh scripts/check-screenshot-labels.sh "$BASE" "$HEAD_SHA"

# platforms.yml: job platform-changes, then one job per platform (the same command as the workflow)
step "Platform changes (scripts/ci-changes.sh)" env HEAD_SHA="$HEAD_SHA" bash scripts/ci-changes.sh platforms.yml
platform_step "HarmonyOS logic and text checks" "$(need node)" bash scripts/ci-platforms.sh harmonyos
ANDROID_MISSING=$(android_missing)
[ -n "${ANDROID_HOME:-}" ] || { [ ! -d "$HOME/Library/Android/sdk" ] || ANDROID_HOME="$HOME/Library/Android/sdk"; }
export JAVA_HOME ANDROID_HOME
platform_step "Android build and unit tests" "$ANDROID_MISSING" bash scripts/ci-platforms.sh android
# The Flutter job also runs the plugin's Gradle test, so it needs what the Android job needs.
FLUTTER_MISSING=$(need flutter)
[[ -z "$ANDROID_MISSING" ]] || FLUTTER_MISSING="${FLUTTER_MISSING:+$FLUTTER_MISSING, }$ANDROID_MISSING"
platform_step "Flutter analyze and tests" "$FLUTTER_MISSING" bash scripts/ci-platforms.sh flutter
platform_step "React Native lint and tests" "$(need node yarn)" bash scripts/ci-platforms.sh react-native
platform_step "Mini program tests" "$(need node npm)" bash scripts/ci-platforms.sh miniprogram

if [ "$QUICK" = 0 ]; then
  SIM="cyl-local-ci-$$"
  SIM_OK=1
  SIM_UDID=$(xcrun simctl create "$SIM" com.apple.CoreSimulator.SimDeviceType.iPhone-17 com.apple.CoreSimulator.SimRuntime.iOS-26-5) \
    || SIM_OK=0
  # simslim (brew install mobai-app/tap/simslim) turns off the background services a simulator does not need, so more simulators run on one
  # Mac. It touches only this run's own simulator (deleted at exit); a failure leaves it stock and never fails the run. Screenshots stay
  # `xcrun simctl io`. Skipped, with the reason in the summary, when simslim is not installed.
  SLIM_NOTE="simslim not installed (brew install mobai-app/tap/simslim): stock simulator"
  if [ "$SIM_OK" = 1 ] && command -v simslim > /dev/null 2>&1; then
    if simslim on "$SIM_UDID" --preserve-boot-state > "$OUT/simslim.log" 2>&1; then
      SLIM_NOTE="slimmed with simslim"
    else
      SLIM_NOTE="simslim failed (see $OUT/simslim.log): stock simulator"
    fi
  fi
  echo "Simulator: $SLIM_NOTE"
  # ios.yml, jobs core, example, unit-tests, screenshots (macOS)
  step "Swift package core: scripts/ci-build-core.sh" scripts/ci-build-core.sh
  step "Example build: scripts/ci-build-example.sh build" scripts/ci-build-example.sh build
  step "Example analyze: scripts/ci-build-example.sh analyze" scripts/ci-build-example.sh analyze
  step "Example: no warnings in Sources/" source_warnings
  if [ "$SIM_OK" = 1 ]; then
    # No workflow has this job: the iOS code of the Flutter and React Native packages is checked here only.
    platform_step "Wrappers on iOS: scripts/ci-ios-wrappers.sh" "$(need flutter pod node python3)" \
      bash scripts/ci-ios-wrappers.sh "$SIM_UDID"
    step "Unit tests: scripts/unit-tests.sh" scripts/unit-tests.sh "$SIM"
    step "Example screenshots: scripts/example-screenshots.sh" bash scripts/example-screenshots.sh "$SIM"
  else
    # Never fall back to an empty name: unit-tests.sh would then take any iPhone, possibly another session's.
    SIM=""
    step "Unit tests (no simulator)" no_simulator
    step "Example screenshots (no simulator)" no_simulator
  fi
fi

{
  echo "Local CI on \`${HEAD_SHA:0:8}\` ($(date '+%Y-%m-%d %H:%M %Z'), $(uname -s)$DIRTY$([ "$QUICK" = 1 ] && echo ', --quick: macOS jobs not run')): $PASSED passed, $FAILED failed, $NOT_RUN not run."
  echo
  echo "| Item | State |"
  echo "|:---|:---|"
  printf '%s' "$ROWS"
  [ "$QUICK" = 0 ] || echo "| Swift package core, Example build and analyze, Unit tests, Example screenshots | not run (--quick) |"
  [ "$QUICK" = 1 ] || echo "| Simulator | ${SLIM_NOTE%% (*} |"
  echo "| Publish screenshots | GitHub only (pushes to the image repository, comments) |"
} > "$OUT/summary.md"
echo
cat "$OUT/summary.md"
[ "$FAILED" = 0 ]
