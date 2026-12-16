#!/bin/bash
# Usage: scripts/check-min-release-version.sh <major.minor.patch>          e.g. scripts/check-min-release-version.sh 1.101.2
#
# The version of a release of this project (the tag, and so the version of every platform package: SwiftPM mirror, Maven, npm, pub.dev,
# ohpm, Mini Program, React Native) must be greater than or equal to the version of CYLTabBarController on its master branch: line 3 of
# https://github.com/ChenYilong/CYLTabBarController/blob/master/CYLTabBarController.podspec, `s.version = "x.y.z"` (owner, 2026-12-16).
# Called by scripts/release.sh (before any tag), by the Release workflow and by scripts/publish-platforms.sh. Stops (exit 1) when the version
# is lower, and also when the tab bar's version cannot be read: a release is never made on a guess.
# CYL_TABBAR_PODSPEC_FILE reads a local file instead of the network (tests: scripts/test-min-release-version.sh).
set -euo pipefail

VERSION="${1:-}"
if ! [[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "usage: scripts/check-min-release-version.sh <major.minor.patch>" >&2
    exit 2
fi
URL="https://raw.githubusercontent.com/ChenYilong/CYLTabBarController/master/CYLTabBarController.podspec"
fail() { echo "error: $*" >&2; exit 1; }

if [ -n "${CYL_TABBAR_PODSPEC_FILE:-}" ]; then
    SPEC="$(cat "$CYL_TABBAR_PODSPEC_FILE")" || fail "cannot read $CYL_TABBAR_PODSPEC_FILE"
else
    SPEC="$(curl -fsS --retry 3 --retry-delay 2 -m 30 "$URL")" || fail "cannot read $URL (the release version floor cannot be checked)"
fi

# Line 3 of the podspec holds the version; if the file was reshuffled, take the first s.version line instead and say so.
VERSION_LINE_RE='^[[:space:]]*s\.version[[:space:]]*=[[:space:]]*"([0-9]+\.[0-9]+\.[0-9]+)"'
LINE3="$(printf '%s\n' "$SPEC" | sed -n '3p')"
if [[ "$LINE3" =~ $VERSION_LINE_RE ]]; then
    FLOOR="${BASH_REMATCH[1]}"
else
    FIRST="$(printf '%s\n' "$SPEC" | grep -E -m 1 "$VERSION_LINE_RE" || true)"
    [[ "$FIRST" =~ $VERSION_LINE_RE ]] || fail "no s.version = \"x.y.z\" line in the CYLTabBarController podspec"
    FLOOR="${BASH_REMATCH[1]}"
    echo "warning: line 3 of the CYLTabBarController podspec is not the version line; using the first s.version line ($FLOOR)" >&2
fi

LOWEST="$(printf '%s\n%s\n' "$FLOOR" "$VERSION" | sort -t. -k1,1n -k2,2n -k3,3n | head -n 1)"
if [ "$LOWEST" != "$FLOOR" ]; then
    fail "the release version $VERSION is lower than CYLTabBarController master ($FLOOR); a release must be $FLOOR or higher"
fi
echo "Version floor: $VERSION >= $FLOOR (CYLTabBarController master)"
