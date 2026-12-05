#!/bin/bash
# Usage: scripts/resolve-packages.sh      (macOS; run from any folder)
#
# Resolves the example project's packages into build/SourcePackages, up to three times: on the CI runner (Xcode 26.6) a cold
# first resolve fails with "binary target 'Lottie' could not be mapped to an artifact" and the next one succeeds
# (docs/Swift-Package-Manager.md). The build that follows reuses the packages and reports any remaining error itself, so
# this script always exits 0. Tested 2026-12-05 with a stub xcodebuild
# only; no real failing resolve has been retried yet (docs/Swift-Package-Manager.md).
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
done
exit 0
