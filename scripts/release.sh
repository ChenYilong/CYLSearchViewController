#!/bin/bash
# Usage: scripts/release.sh <version> [--apply] [--no-mirror]      e.g. scripts/release.sh 0.1.0 --apply
#
# Release of CYLSearchViewController by git tag. Adapted from CYLTabBarController (.github/workflows/release.yml) and its sync-spm-mirror.sh flow. A dry run (default) checks everything and prints what would happen;
# --apply creates the annotated tag and pushes it; the linked source mirror ChenYilong/CYLSearchViewController-Swift is then published by the
# Release workflow, which this script waits for (5 minutes), or by this script itself (scripts/sync-spm-mirror.sh master --tag <version>). The tag push also starts
# .github/workflows/release.yml, which creates the GitHub Release (and syncs the mirror when it has not been, with the secret SWIFT_MIRROR_TOKEN;
# an existing mirror tag makes that step a no-op). --no-mirror skips the mirror (never the normal case).
#
# Checks (any failure stops before a tag is made):
#   1. The checkout is on master, clean, and equal to origin/master.
#   2. CHANGELOG.md has a heading "## <version>" (the version source; Swift Package Manager versions are the tags).
#   3. The Flutter plugin's Package.swift takes the mirror from <version> or older.
#   4. The tag does not exist, locally or on origin.
#   5. The head has a successful iOS workflow run, or only documents changed since the nearest commit that has one (scripts/ci-changes.sh).
# Integrators use Swift Package Manager (the mirror) or the git tag (docs/Release.md).
set -euo pipefail

VERSION="${1:-}"
APPLY=0
MIRROR=1
shift || true
for arg in "$@"; do
    case "$arg" in
        --apply) APPLY=1 ;;
        --no-mirror) MIRROR=0 ;;
        *) echo "unknown argument: $arg" >&2; exit 2 ;;
    esac
done
if ! [[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "usage: scripts/release.sh <major.minor.patch> [--apply] [--no-mirror]" >&2
    exit 2
fi
cd "$(dirname "$0")/.."
GIT=(git -c http.version=HTTP/1.1)
fail() { echo "error: $*" >&2; exit 1; }

"${GIT[@]}" fetch -q origin master "refs/tags/*:refs/tags/*" 2> /dev/null || fail "cannot fetch origin"
[ "$(git rev-parse --abbrev-ref HEAD)" = "master" ] || fail "not on master"
[ -z "$(git status --porcelain)" ] || fail "the working tree is not clean"
HEAD_SHA="$(git rev-parse HEAD)"
[ "$HEAD_SHA" = "$(git rev-parse origin/master)" ] || fail "master differs from origin/master"

grep -q "^## $VERSION" CHANGELOG.md || fail "CHANGELOG.md has no heading \"## $VERSION\""
# The Flutter plugin takes the mirror this script publishes, from a version that exists once this release is out (a text check: its
# manifest cannot resolve outside a Flutter app, which provides ../FlutterFramework).
FLUTTER_MANIFEST=CrossPlatform/flutter_cylsearch/ios/flutter_cylsearch/Package.swift
FLUTTER_FROM="$(sed -n 's|.*ChenYilong/CYLSearchViewController-Swift\.git", from: "\([0-9.]*\)".*|\1|p' "$FLUTTER_MANIFEST")"
[[ -n "$FLUTTER_FROM" ]] || fail "$FLUTTER_MANIFEST does not take CYLSearchViewController-Swift with from:"
[[ "$(printf '%s\n%s\n' "$FLUTTER_FROM" "$VERSION" | sort -t. -k1,1n -k2,2n -k3,3n | head -n 1)" = "$FLUTTER_FROM" ]] \
    || fail "$FLUTTER_MANIFEST asks for $FLUTTER_FROM, newer than $VERSION"
if git rev-parse -q --verify "refs/tags/$VERSION" > /dev/null || "${GIT[@]}" ls-remote --exit-code --tags origin "$VERSION" > /dev/null 2>&1; then
    fail "the tag $VERSION already exists"
fi

REPO="${GITHUB_REPOSITORY:-ChenYilong/CYLSearchViewController}"
GREEN_ON_HEAD="$(gh api "repos/$REPO/actions/workflows/ios.yml/runs?head_sha=$HEAD_SHA&status=success&per_page=1" --jq '.total_count' 2> /dev/null || echo 0)"
if [ "$GREEN_ON_HEAD" -gt 0 ]; then
    echo "CI: a successful iOS run on $HEAD_SHA"
elif [ "$(GITHUB_REPOSITORY="$REPO" HEAD_SHA="$HEAD_SHA" GH_TOKEN="${GH_TOKEN:-$(gh auth token 2> /dev/null || true)}" bash scripts/ci-changes.sh ios.yml 2> /dev/null)" = "code=false" ]; then
    echo "CI: documents only since the nearest commit with a successful iOS run"
else
    fail "no successful iOS run on $HEAD_SHA, and code changed since the last one"
fi

if [ "$MIRROR" -eq 1 ]; then
    MIRROR_URL="${CYL_SPM_MIRROR_URL:-https://github.com/ChenYilong/CYLSearchViewController-Swift.git}"
    "${GIT[@]}" ls-remote --exit-code "$MIRROR_URL" > /dev/null 2>&1 || [ "$("${GIT[@]}" ls-remote "$MIRROR_URL" 2>&1 | wc -l)" -eq 0 ] || fail "cannot reach the mirror $MIRROR_URL"
    if "${GIT[@]}" ls-remote --exit-code --tags "$MIRROR_URL" "$VERSION" > /dev/null 2>&1; then
        fail "the mirror already has the tag $VERSION"
    fi
    echo "Mirror: $MIRROR_URL is reachable and has no tag $VERSION"
fi

echo "Ready: tag $VERSION on $HEAD_SHA"
if [ "$APPLY" -eq 0 ]; then
    echo "Dry run. Run again with --apply to create and push the tag."
    exit 0
fi
git tag -a "$VERSION" -m "CYLSearchViewController $VERSION" "$HEAD_SHA"
"${GIT[@]}" push origin "refs/tags/$VERSION"
echo "Tag $VERSION pushed. The Release workflow creates the GitHub Release."
if [ "$MIRROR" -eq 1 ]; then
    # The Release workflow publishes the mirror with its secret. Wait for it, so that two processes never push the same tag.
    echo "Waiting up to 5 minutes for the Release workflow to publish the mirror tag $VERSION..."
    for _ in $(seq "${CYL_MIRROR_WAIT_TRIES:-30}"); do
        if "${GIT[@]}" ls-remote --exit-code --tags "$MIRROR_URL" "$VERSION" > /dev/null 2>&1; then
            echo "Released $VERSION: this repository, and its mirror by the Release workflow."
            exit 0
        fi
        sleep 10
    done
    echo "The mirror has no tag $VERSION yet: publishing it from here."
    bash scripts/sync-spm-mirror.sh master --tag "$VERSION"
    echo "Released $VERSION: this repository and its mirror (published from this machine)."
fi
