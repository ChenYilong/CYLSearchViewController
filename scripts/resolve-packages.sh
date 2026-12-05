#!/bin/bash
# Usage: scripts/resolve-packages.sh      (macOS; run from any folder)
#
# Resolves the example project's packages into build/SourcePackages, up to three times: on the CI runner (Xcode 26.6) a cold
# first resolve fails with "binary target 'Lottie' could not be mapped to an artifact" and the next one succeeds
# (docs/Swift-Package-Manager.md). The build that follows reuses the packages and reports any remaining error itself, so
# this script always exits 0. Seen in CI run 47498616617 (2026-12-05): a
# cold first resolve failed, attempt 2 succeeded (docs/Swift-Package-Manager.md).
set -u
cd "$(dirname "$0")/.." || exit 1
mkdir -p build
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1
for ATTEMPT in 1 2 3; do
  if xcodebuild -resolvePackageDependencies \
    -project CYLSearchExample.xcodeproj \
    -scmProvider system \
    -clonedSourcePackagesDirPath "$PWD/build/SourcePackages" \
    -scheme CYLSearchExample > "build/resolve-$ATTEMPT.log" 2>&1; then
    echo "Package resolution ok (attempt $ATTEMPT)"
    exit 0
  fi
  echo "Package resolution failed (attempt $ATTEMPT)"
  tail -n 15 "build/resolve-$ATTEMPT.log"
  # A restored package folder can hold the checkout of an older tab bar version, and Xcode 26.6 then rejects a trait that
  # only the newer version declares (CI run 47530586921). Drop the saved state and checkouts; the next attempt makes them again.
  if grep -q 'is not declared by package' "build/resolve-$ATTEMPT.log"; then
    rm -rf build/SourcePackages/workspace-state.json build/SourcePackages/checkouts
  fi
done
exit 0
