#!/bin/sh
# Usage: scripts/unit-tests.sh [simulator name]     e.g. scripts/unit-tests.sh "iPhone 17"
#
# Adapted from CYLTabBarController/scripts/unit-tests.sh.
# Runs the test action of the shared CYLSearchExample scheme (CYLSearchExampleTests) on an iOS simulator, on a Mac with
# Xcode. Without a name, "iPhone 17" of the newest runtime (the device CI uses), else the first available iPhone. Builds into a new, empty derived data folder
# (AGENTS.md, "Clean builds"). Exits with xcodebuild's status; the log is build/unit-tests.log.
set -eu
cd "$(dirname "$0")/.."
DEVICE_NAME="${1:-}"
mkdir -p build

DEVICE_ID=$(xcrun simctl list devices available -j | python3 -c '
import json, sys
name = sys.argv[1]
devices = json.load(sys.stdin)["devices"]
# Without a name: "iPhone 17" (the device CI uses) so local runs are comparable, else the first iPhone.
for wanted in ([name] if name else ["iPhone 17", ""]):
    for runtime in sorted(devices, reverse=True):
        if "iOS" not in runtime:
            continue
        for device in devices[runtime]:
            if (wanted and device["name"] == wanted) or (not wanted and device["name"].startswith("iPhone")):
                print(device["udid"]); sys.exit(0)
sys.exit(1)' "$DEVICE_NAME") || { echo "No iPhone simulator${DEVICE_NAME:+ named $DEVICE_NAME}"; xcrun simctl list devices available; exit 1; }
echo "Simulator: $DEVICE_ID"
xcodebuild -version
xcrun swift --version 2>&1 | head -n 1

# SwiftPM clones over HTTP/1.1 with the system git (docs/instructions/ci-cd.md).
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1

DERIVED_DATA=$(mktemp -d "${TMPDIR:-/tmp}/cyl-search-unit-tests.XXXXXX")
trap 'rm -rf "$DERIVED_DATA"' EXIT

# A cold cache can fail the first resolve ("binary target 'Lottie' could not be mapped to an artifact", CI run 47257681133):
# resolve up to three times before the test action, which then reuses the packages.
for ATTEMPT in 1 2 3; do
  if xcodebuild -resolvePackageDependencies \
    -project CYLSearchExample.xcodeproj \
    -scmProvider system \
    -clonedSourcePackagesDirPath "$PWD/build/SourcePackages" \
    -scheme CYLSearchExample > build/resolve.log 2>&1; then
    break
  fi
  echo "Package resolution failed (attempt $ATTEMPT)"
  tail -n 15 build/resolve.log
  du -sk build/SourcePackages/repositories build/SourcePackages/artifacts 2>&1 | head -n 4
  # Evidence for the Xcode 26.x error (cold cache, Rive and Lottie binary artifacts): the artifacts folder and the verbose log.
  find build/SourcePackages/artifacts -maxdepth 1 2>&1 | head -n 10
  xcodebuild -resolvePackageDependencies -project CYLSearchExample.xcodeproj -scmProvider system \
    -clonedSourcePackagesDirPath "$PWD/build/SourcePackages" -scheme CYLSearchExample -verbose > build/resolve-verbose.log 2>&1 || true
  grep -iE 'artifact|binary|xcframework|lottie|rive' build/resolve-verbose.log | head -n 40
  # A restored package folder can hold the checkout of an older tab bar version, and Xcode 26.6 then rejects a trait that
  # only the newer version declares (CI run 47530586921). Drop the saved state and checkouts; the next attempt makes them again.
  if grep -q 'is not declared by package' build/resolve.log; then
    rm -rf build/SourcePackages/workspace-state.json build/SourcePackages/checkouts
  fi
done

set +e
xcodebuild test \
  -project CYLSearchExample.xcodeproj \
  -scmProvider system \
  -clonedSourcePackagesDirPath "$PWD/build/SourcePackages" \
  -scheme CYLSearchExample \
  -destination "id=$DEVICE_ID" \
  -derivedDataPath "$DERIVED_DATA" \
  CODE_SIGNING_ALLOWED=NO > build/unit-tests.log 2>&1
STATUS=$?
set -e
grep -E "^Test Case .*(passed|failed|skipped)|error: -\[|Executed [0-9]+ tests" build/unit-tests.log || true
if [ "$STATUS" -ne 0 ]; then
  echo "xcodebuild test failed ($STATUS). Last lines:"
  tail -n 40 build/unit-tests.log
fi
exit "$STATUS"
