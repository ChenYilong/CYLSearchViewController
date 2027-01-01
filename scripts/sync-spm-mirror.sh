#!/bin/bash
# Usage: scripts/sync-spm-mirror.sh [<branch>] [--tag <version>]     e.g. scripts/sync-spm-mirror.sh master --tag 0.1.0
#
# Copies Package.swift, Sources/CYLSearchBar, Sources/CYLBottomSearchBar, Resources/CYLSearchViewController.bundle and LICENSE of a PUSHED branch of this repository (and,
# when that commit has them, the agent skills, published as .agents/skills and docs/skills, and the Claude plugin manifests in .claude-plugin) into
# the same-named branch of the source mirror ChenYilong/CYLSearchViewController-Swift, so a project that depends on the mirror clones a few
# megabytes, not the whole repository (Android, HarmonyOS, Flutter, React Native and the screenshot history are not in it). Adapted from
# CYLTabBarController/scripts/sync-spm-mirror.sh. Never forces a push; the branch must be on origin, so the mirror never holds a commit that
# the source does not. Everything in the mirror is replaced by the archive, so a file pushed to the mirror by hand is deleted by the next sync
# and by every release; its README.md is written from scripts/spm-mirror-README.md (@SHA@, @BRANCH@ and @TAG@ are filled in).
# --tag <version> also creates the annotated tag <version> on the mirror commit (the same version as the tag of this repository) and pushes it.
# The mirror repository is created by the owner (2026-12-03); CYL_SPM_MIRROR_URL replaces its URL (a URL with a token, in CI).
set -euo pipefail

BRANCH=""
TAG=""
while [ "$#" -gt 0 ]; do
    case "$1" in
        --tag) shift; TAG="${1:?--tag needs a version}" ;;
        -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
        *) BRANCH="$1" ;;
    esac
    shift
done
cd "$(dirname "$0")/.."
SRC="$PWD"
BRANCH="${BRANCH:-$(git rev-parse --abbrev-ref HEAD)}"
MIRROR_URL="${CYL_SPM_MIRROR_URL:-https://github.com/ChenYilong/CYLSearchViewController-Swift.git}"
GIT=(git -c http.version=HTTP/1.1)

"${GIT[@]}" fetch -q origin "$BRANCH"
SHA="$(git rev-parse "origin/$BRANCH")"
if [ -n "$TAG" ] && [ "$(git rev-parse "$TAG^{commit}" 2> /dev/null || true)" != "$SHA" ]; then
    echo "error: the tag $TAG does not point at origin/$BRANCH ($SHA)" >&2
    exit 1
fi

WORK="$(mktemp -d "${TMPDIR:-/tmp}/cyl-search-spm-mirror.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
mkdir "$WORK/archive" "$WORK/mirror"
ARCHIVE_PATHS=(Package.swift Sources/CYLSearchBar Resources/CYLSearchViewController.bundle LICENSE)
# [EN] Only the paths the commit has, so a commit from before the skills and the plugin existed still syncs.
for optional in Sources/CYLBottomSearchBar .agents/skills docs/skills docs/instructions/skills docs/instructions/integrator-skills .claude-plugin; do
    if git cat-file -e "$SHA:$optional" 2> /dev/null; then
        ARCHIVE_PATHS+=("$optional")
    fi
done
git archive "$SHA" "${ARCHIVE_PATHS[@]}" | tar -x -C "$WORK/archive"
# [EN] Since 2026-12-27 the skills live under docs/instructions and the old paths are symlinks. The mirror keeps the old layout with real
# files: its install commands and plugin.json name those paths.
for pair in docs/instructions/skills:.agents/skills docs/instructions/integrator-skills:docs/skills; do
    from="$WORK/archive/${pair%%:*}"
    to="$WORK/archive/${pair#*:}"
    [ -d "$from" ] || continue
    rm -rf "$to"
    mkdir -p "$(dirname "$to")"
    mv "$from" "$to"
done
rmdir "$WORK/archive/docs/instructions" 2> /dev/null || true

if "${GIT[@]}" ls-remote --exit-code --heads "$MIRROR_URL" "$BRANCH" > /dev/null 2>&1; then
    "${GIT[@]}" clone -q --depth 1 --branch "$BRANCH" "$MIRROR_URL" "$WORK/mirror"
else
    git -C "$WORK/mirror" init -q
    git -C "$WORK/mirror" checkout -q -B "$BRANCH"
fi
rsync -a --delete --exclude '.git' "$WORK/archive/" "$WORK/mirror/"
sed -e "s|@SHA@|$SHA|g" -e "s|@BRANCH@|$BRANCH|g" -e "s|@TAG@|${TAG:-no tag in this sync}|g" "$SRC/scripts/spm-mirror-README.md" > "$WORK/mirror/README.md"
cd "$WORK/mirror"
git add -A
if git diff --cached --quiet; then
    echo "Mirror branch $BRANCH is already at $SHA."
else
    git commit -q -m "Sync from ChenYilong/CYLSearchViewController@$SHA ($BRANCH)"
    git remote get-url origin > /dev/null 2>&1 || git remote add origin "$MIRROR_URL"
    "${GIT[@]}" push -q origin "HEAD:refs/heads/$BRANCH"
    echo "Mirror branch $BRANCH is now at $(git rev-parse --short HEAD) (source $SHA)."
fi
if [ -n "$TAG" ] && "${GIT[@]}" ls-remote --exit-code --tags "$MIRROR_URL" "$TAG" > /dev/null 2>&1; then
    echo "Mirror tag $TAG already exists: nothing to do."
elif [ -n "$TAG" ]; then
    git remote get-url origin > /dev/null 2>&1 || git remote add origin "$MIRROR_URL"
    git tag -a "$TAG" -m "CYLSearchViewController $TAG (source $SHA)" HEAD
    "${GIT[@]}" push -q origin "refs/tags/$TAG"
    echo "Mirror tag $TAG is on $(git rev-parse --short HEAD)."
fi
