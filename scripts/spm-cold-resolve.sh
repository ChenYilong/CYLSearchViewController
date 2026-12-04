#!/bin/bash
# Usage: scripts/spm-cold-resolve.sh [output folder]      (macOS with Xcode only)
#
# UNVERIFIED (written statically on Linux, 2026-12-04; never run). Handoff: docs/todo/20261204/SPM-Static-Handoff.md, item H1.
# Cold package resolution of the example project, with the evidence the CYLTabBarController session asked for to diagnose
# "binary target 'Lottie' could not be mapped to an artifact" (CI run 47257681133, Xcode 26.6): the runner's Swift version,
# the resolved lottie-spm version, `du -sk repositories artifacts` and the full verbose log, plus whether the Lottie and Rive
# binary artifacts were downloaded. Run it with the Xcode that CI uses (26.6) first, then with the newest Xcode.
# Exits with xcodebuild's status; the summary is OUT/summary.txt.
set -u
[ "$(uname)" = Darwin ] || { echo "spm-cold-resolve.sh needs macOS with Xcode"; exit 2; }
cd "$(dirname "$0")/.." || exit 1
OUT="${1:-$(mktemp -d "${TMPDIR:-/tmp}/cyl-cold-resolve.XXXXXX")}"
mkdir -p "$OUT"
PACKAGES="$OUT/SourcePackages"   # always new: a cold cache is the point of this run
[ ! -e "$PACKAGES" ] || { echo "$PACKAGES exists; pass a new output folder"; exit 2; }

# SwiftPM clones over HTTP/1.1 with the system git (docs/instructions/ci-cd.md).
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1

xcodebuild \
  -resolvePackageDependencies \
  -project CYLSearchExample.xcodeproj \
  -scmProvider system \
  -clonedSourcePackagesDirPath "$PACKAGES" \
  -scheme CYLSearchExample \
  -verbose > "$OUT/resolve-verbose.log" 2>&1
STATUS=$?

{
  echo "exit status: $STATUS"
  echo "date: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  xcodebuild -version | tr '\n' ' '; echo
  echo "swift: $(xcrun swift --version 2>&1 | head -n 1)"
  echo "macOS: $(sw_vers -productVersion)"
  # The resolved lottie-spm and rive-ios versions, from the scratch workspace and from the committed file.
  for FILE in "$PACKAGES/workspace-state.json" \
    CYLSearchExample.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved; do
    [ -f "$FILE" ] || continue
    echo "-- $FILE"
    grep -A12 -E '"(lottie-spm|rive-ios)"' "$FILE" | grep -E 'identity|"version"|"revision"|"location"' | head -n 12
  done
  echo "-- du -sk (KB)"
  du -sk "$PACKAGES/repositories" "$PACKAGES/artifacts" "$PACKAGES/checkouts" 2>&1
  echo "-- artifacts"
  ls -1 "$PACKAGES/artifacts" 2>&1
  echo "-- binary downloads named in the log"
  grep -iE 'Lottie\.xcframework|RiveRuntime\.xcframework' "$OUT/resolve-verbose.log" | head -n 10
  echo "-- errors in the log"
  grep -iE 'error|could not be mapped' "$OUT/resolve-verbose.log" | head -n 10
} > "$OUT/summary.txt" 2>&1

cat "$OUT/summary.txt"
echo "full log: $OUT/resolve-verbose.log"
exit "$STATUS"
