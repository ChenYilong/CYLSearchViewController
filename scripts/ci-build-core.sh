#!/bin/sh
# Usage: scripts/ci-build-core.sh
# Builds the core (Package.swift at the root) alone for the iOS Simulator, into an empty scratch folder (build/spm-core).
# Fails when the build fails or when Lottie enters the graph: the core asks for no animation engine.
set -eu
cd "$(dirname "$0")/.."
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1
SCRATCH=build/spm-core
rm -rf "$SCRATCH"
swift build --scratch-path "$SCRATCH" --sdk "$(xcrun --sdk iphonesimulator --show-sdk-path)" --triple arm64-apple-ios15.0-simulator
GRAPH="$(swift package --scratch-path "$SCRATCH" show-dependencies)"
echo "$GRAPH"
if echo "$GRAPH" | grep -qi lottie; then
  echo "error: the core's package graph contains Lottie" >&2
  exit 1
fi
