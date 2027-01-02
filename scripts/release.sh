#!/bin/bash
# Usage: scripts/release.sh <version> [--apply]                    e.g. scripts/release.sh 0.1.0 --apply
#
# Release of CYLSearchViewController by git tag. Adapted from CYLTabBarController (.github/workflows/release.yml) and its sync-spm-mirror.sh flow. A dry run (default) checks everything and prints what would happen;
# --apply tags BOTH repositories in this one run (owner, 2026-12-06): the source mirror ChenYilong/CYLSearchViewController-Swift first
# (scripts/sync-spm-mirror.sh master --tag <version>), then this repository, then it checks with ls-remote that both have the tag. The mirror
# goes first so that a tag here never exists without its mirror tag; if the mirror fails, nothing is pushed here. The tag push starts
# .github/workflows/release.yml, which creates the GitHub Release (its mirror step is then a no-op). Never `git tag` a release by hand.
#
# Checks (any failure stops before a tag is made):
#   0. The version is at least the version of CYLTabBarController on its master branch (scripts/check-min-release-version.sh; owner, 2026-12-16).
#   1. The checkout is on master, clean, and equal to origin/master.
#   2. CHANGELOG.md has a heading "## <version>" (the version source; Swift Package Manager versions are the tags).
#   3. The Flutter plugin's Package.swift takes the mirror from <version> or older.
#   4. The tag does not exist, locally or on origin.
#   5. The head has a successful iOS workflow run, or only documents changed since the nearest commit that has one (scripts/ci-changes.sh).
# Integrators use Swift Package Manager (the mirror) or the git tag (docs/Release.md).
set -euo pipefail

VERSION="${1:-}"
APPLY=0
shift || true
for arg in "$@"; do
    case "$arg" in
        --apply) APPLY=1 ;;
        *) echo "unknown argument: $arg" >&2; exit 2 ;;
    esac
done
if ! [[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "usage: scripts/release.sh <major.minor.patch> [--apply]" >&2
    exit 2
fi
cd "$(dirname "$0")/.."
GIT=(git -c http.version=HTTP/1.1)
fail() { echo "error: $*" >&2; exit 1; }

# The version floor comes first: a release below CYLTabBarController master's podspec version (every platform shares the tag) is never made.
bash scripts/check-min-release-version.sh "$VERSION" || exit 1

"${GIT[@]}" fetch -q origin master "refs/tags/*:refs/tags/*" 2> /dev/null || fail "cannot fetch origin"
[ "$(git rev-parse --abbrev-ref HEAD)" = "master" ] || fail "not on master"
[ -z "$(git status --porcelain)" ] || fail "the working tree is not clean"
HEAD_SHA="$(git rev-parse HEAD)"
[ "$HEAD_SHA" = "$(git rev-parse origin/master)" ] || fail "master differs from origin/master"

# SwiftPM refuses a version that depends on a commit: a release needs every dependency of Package.swift at a version.
if grep -Eq '^[[:space:]]*\.package\(.*revision:' Package.swift; then fail "Package.swift pins a dependency by revision (a TODO to return to a version)"; fi
grep -q "^## $VERSION" CHANGELOG.md || fail "CHANGELOG.md has no heading \"## $VERSION\""
# The Flutter plugin takes the mirror this script publishes, from a version that exists once this release is out (a text check: its
# manifest cannot resolve outside a Flutter app, which provides ../FlutterFramework).
FLUTTER_MANIFEST=CrossPlatform/flutter_cylsearch/ios/cyl_search_view_controller/Package.swift
FLUTTER_FROM="$(sed -n 's|.*ChenYilong/CYLSearchViewController-Swift\.git", from: "\([0-9.]*\)".*|\1|p' "$FLUTTER_MANIFEST")"
[[ -n "$FLUTTER_FROM" ]] || fail "$FLUTTER_MANIFEST does not take CYLSearchViewController-Swift with from:"
[[ "$(printf '%s\n%s\n' "$FLUTTER_FROM" "$VERSION" | sort -t. -k1,1n -k2,2n -k3,3n | head -n 1)" = "$FLUTTER_FROM" ]] \
    || fail "$FLUTTER_MANIFEST asks for $FLUTTER_FROM, newer than $VERSION"
if git rev-parse -q --verify "refs/tags/$VERSION" > /dev/null || "${GIT[@]}" ls-remote --exit-code --tags origin "$VERSION" > /dev/null 2>&1; then
    fail "the tag $VERSION already exists"
fi

REPO="${GITHUB_REPOSITORY:-ChenYilong/CYLSearchViewController}"
GREEN_ON_HEAD="$(gh api "repos/$REPO/actions/workflows/ios.yml/runs?head_sha=$HEAD_SHA&status=success&per_page=100" --jq '[.workflow_runs[] | select(.display_title | startswith("Screenshots of PR ") | not)] | length' 2> /dev/null || echo 0)"
if [ "$GREEN_ON_HEAD" -gt 0 ]; then
    echo "CI: a successful iOS run on $HEAD_SHA"
elif [ "$(GITHUB_REPOSITORY="$REPO" HEAD_SHA="$HEAD_SHA" GH_TOKEN="${GH_TOKEN:-$(gh auth token 2> /dev/null || true)}" bash scripts/ci-changes.sh ios.yml 2> /dev/null)" = "code=false" ]; then
    echo "CI: documents only since the nearest commit with a successful iOS run"
else
    fail "no successful iOS run on $HEAD_SHA, and code changed since the last one"
fi

MIRROR_URL="${CYL_SPM_MIRROR_URL:-https://github.com/ChenYilong/CYLSearchViewController-Swift.git}"
"${GIT[@]}" ls-remote "$MIRROR_URL" > /dev/null 2>&1 || fail "cannot reach the mirror $MIRROR_URL"
if "${GIT[@]}" ls-remote --exit-code --tags "$MIRROR_URL" "$VERSION" > /dev/null 2>&1; then
    fail "the mirror already has the tag $VERSION"
fi
echo "Mirror: $MIRROR_URL is reachable and has no tag $VERSION"

echo "Ready: tag $VERSION on $HEAD_SHA, mirror first"
if [ "$APPLY" -eq 0 ]; then
    echo "Dry run. Run again with --apply to tag the mirror and this repository."
    exit 0
fi
git tag -a "$VERSION" -m "CYLSearchViewController $VERSION" "$HEAD_SHA"
if ! bash scripts/sync-spm-mirror.sh master --tag "$VERSION"; then
    git tag -d "$VERSION" > /dev/null
    fail "the mirror was not tagged; nothing was tagged in this repository"
fi
"${GIT[@]}" push origin "refs/tags/$VERSION" \
    || fail "the mirror has the tag $VERSION but this repository does not: run git push origin refs/tags/$VERSION"
"${GIT[@]}" ls-remote --exit-code --tags origin "$VERSION" > /dev/null || fail "origin has no tag $VERSION"
"${GIT[@]}" ls-remote --exit-code --tags "$MIRROR_URL" "$VERSION" > /dev/null || fail "the mirror has no tag $VERSION"
echo "Released $VERSION: the tag is in this repository and in its mirror. The Release workflow creates the GitHub Release."
