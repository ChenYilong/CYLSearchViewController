#!/bin/bash
# Usage: scripts/measure-cocoapods-size.sh [git ref of the CocoaPods tree, default master]      (macOS with CocoaPods only)
#
# UNVERIFIED (written statically on Linux, 2026-12-04; never run). Handoff: docs/todo/20261204/SPM-Static-Handoff.md, item H2.
# Row 4c of docs/Swift-Package-Manager.md: the CocoaPods side of the side-by-side size table, measured with a real
# `pod install` (the table in the document used plain `git clone` instead). The root Podfile exists only before the
# SwiftPM migration, so it is read from a git ref (default `master`) in a temporary worktree. CocoaPods uses a new,
# empty home folder (CP_HOME_DIR), so its download cache starts cold. Prints `du -sk` of the cache and of `Pods/`.
set -u
[ "$(uname)" = Darwin ] || { echo "measure-cocoapods-size.sh needs macOS with CocoaPods"; exit 2; }
command -v pod >/dev/null 2>&1 || { echo "pod not found"; exit 2; }
cd "$(dirname "$0")/.." || exit 1
REF="${1:-master}"
TMP=$(mktemp -d "${TMPDIR:-/tmp}/cyl-pod-size.XXXXXX")
WORKTREE="$TMP/tree"
# shellcheck disable=SC2317,SC2329  # called through the EXIT trap
cleanup() {
  git worktree remove --force "$WORKTREE" >/dev/null 2>&1 || true
  case "$TMP" in "${TMPDIR:-/tmp}"/cyl-pod-size.*) rm -rf "$TMP" ;; esac
}
trap cleanup EXIT

git worktree add --detach "$WORKTREE" "$REF" >/dev/null || exit 1
[ -f "$WORKTREE/Podfile" ] || { echo "no Podfile at $REF"; exit 1; }

# CocoaPods clones over HTTP/1.1 (docs/instructions/ci-cd.md).
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1
export CP_HOME_DIR="$TMP/cocoapods-home"
mkdir -p "$CP_HOME_DIR"

( cd "$WORKTREE" && pod install --repo-update ) > "$TMP/pod-install.log" 2>&1
STATUS=$?
tail -n 5 "$TMP/pod-install.log"
echo "pod install exit status: $STATUS"
echo "date: $(date -u +%Y-%m-%dT%H:%M:%SZ), pod $(pod --version), $(xcodebuild -version | tr '\n' ' ')"
echo "-- du -sk (KB), Pods/ (what the build sees)"
du -sk "$WORKTREE"/Pods/* 2>/dev/null | sort -n
du -sk "$WORKTREE/Pods"
echo "-- du -sk (KB), CocoaPods download cache (what was downloaded)"
du -sk "$CP_HOME_DIR"
# With CP_HOME_DIR set, CocoaPods keeps its download cache in <home>/cache and the spec repos in <home>/repos.
du -sk "$CP_HOME_DIR"/cache/Pods/External/* "$CP_HOME_DIR"/cache/Pods/Release/* 2>/dev/null
du -sk "$CP_HOME_DIR"/cache "$CP_HOME_DIR"/repos 2>/dev/null
exit "$STATUS"
