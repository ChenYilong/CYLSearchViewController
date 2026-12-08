#!/bin/sh
# Copies the HarmonyOS libraries of the sub-repositories into harmonyos/vendor at their pinned commits: the shell
# version of sync-sub-repositories.py (same pins, same folders), for machines without Python.
#
# - CYLTabBarController CrossPlatform/harmonyos-cyltabbar/cyltabbar (+ LICENSE)        -> vendor/cyltabbar
# - CYLTableViewPlaceHolder CrossPlatform/harmonyos-cylplaceholder/cylplaceholder (+ LICENSE) -> vendor/cylplaceholder
# - CollectionViewClassifyMenu harmony/classifymenu                                    -> vendor/classifymenu
# - CYLTabBarController CrossPlatform/harmonyos-cyltabbar/cylbadge, cylutils (+ LICENSE) -> vendor/cylbadge, cylutils
#   (CYLBadge, the one badge component, and its base; cyltabbar and cylanimateditem depend on them)
# - CYLTabBarController CrossPlatform/harmonyos-cyltabbar/cylanimateditem             -> vendor/cylanimateditem
#   (from the tab bar commit: cyltabbar imports files that ClassifyMenu's older vendored copy lacks)
# - CYLTabBarController CrossPlatform/harmonyos-cyltabbar/cylanimateditem_lottie      -> vendor/cylanimateditem_lottie
#   (the Lottie engine of CYLAnimatedItemView; cyltabbar depends on it)
# - CYLTabBarController CrossPlatform/harmonyos-cyltabbar/cylanimateditem_pag         -> vendor/cylanimateditem_pag
# - CYLTabBarController CrossPlatform/harmonyos-cyltabbar/cylanimateditem_rive        -> vendor/cylanimateditem_rive
#   (the PAG and Rive engines the example registers)
# - CYLTabBarController CrossPlatform/harmonyos-cyltabbar/cylanimateditemrive (+ LICENSE) -> vendor/cylanimateditemrive
#   (the one shared Rive engine: CYLRiveIcon, loop policies, cylRegisterRiveEngine)
#
# The commits are read from harmonyos/oh-package.json5 (cylTabBarControllerCommit, cylTableViewPlaceHolderCommit,
# collectionViewClassifyMenuCommit). A local clone is used when CYL_TABBAR_DIR, CYL_PLACEHOLDER_DIR or
# CYL_CLASSIFYMENU_DIR points at one that has the commit; otherwise the commit is fetched into a bare cache in $TMPDIR.
#
# Usage: sh harmonyos/scripts/sync-sub-repositories.sh
set -eu
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1  # docs/instructions/git.md: network git over HTTP/1.1
HARMONY=$(cd "$(dirname "$0")/.." && pwd)
VENDOR="$HARMONY/vendor"
PINS="$HARMONY/oh-package.json5"

pin() {
  sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\([0-9a-f]*\)\".*/\1/p" "$PINS" | head -n 1
}

# sync <name> <url> <pin key> <path in repo> <local clone env var> [extra files...]
sync() {
  name=$1 url=$2 key=$3 path=$4 envvar=$5
  shift 5
  commit=$(pin "$key")
  [ -n "$commit" ] || { echo "$key not found in $PINS" >&2; exit 1; }
  eval "local_dir=\${$envvar:-}"
  if [ -n "$local_dir" ] && git -C "$local_dir" cat-file -e "$commit^{commit}" 2>/dev/null; then
    repo=$local_dir
  else
    repo="${TMPDIR:-/tmp}/cyl-harmony-$(basename "$url" .git | tr '[:upper:]' '[:lower:]')-shallow.git"  # -shallow: older caches were partial (blob:none)
    # A cache that is no longer a repository (a temp-folder cleanup can remove its objects and refs) is made again.
    if [ -d "$repo" ] && ! git -C "$repo" rev-parse --git-dir >/dev/null 2>&1; then rm -rf "$repo"; fi
    [ -d "$repo" ] || git init --bare -q "$repo"
    # Only the pinned commit, shallow and whole (docs/instructions/dependencies.md, "Sub-dependencies come from the `-Swift`
    # mirrors"): no mirror carries the HarmonyOS files. Without --depth 1 the fetch takes every commit and tree of the history;
    # with --filter=blob:none every `git archive` below fetched its blobs lazily, one request each (2596 s cold, one failed,
    # 2026-12-09), so one pack with the commit's files is fetched instead.
    git -C "$repo" cat-file -e "$commit^{commit}" 2>/dev/null \
      || git -c http.version=HTTP/1.1 -C "$repo" fetch -q --depth 1 "$url" "$commit"
  fi
  target="$VENDOR/$name"
  rm -rf "$target"
  mkdir -p "$target"
  depth=$(printf '%s' "$path" | awk -F/ '{print NF}')
  # Through a file, not a pipe: sh has no pipefail, so a failed `git archive` used to leave an empty folder and exit 0.
  tarball="$target.tar"
  git -C "$repo" archive --format=tar -o "$tarball" "$commit" "$path"
  tar -x -C "$target" --strip-components="$depth" -f "$tarball"
  rm -f "$tarball"
  for extra in "$@"; do
    git -C "$repo" show "$commit:$extra" > "$target/$extra"
  done
  echo "$name $(printf '%s' "$commit" | cut -c1-9) -> vendor/$name"
}

sync cyltabbar https://github.com/ChenYilong/CYLTabBarController.git cylTabBarControllerCommit \
  CrossPlatform/harmonyos-cyltabbar/cyltabbar CYL_TABBAR_DIR LICENSE
sync cylplaceholder https://github.com/ChenYilong/CYLTableViewPlaceHolder.git cylTableViewPlaceHolderCommit \
  CrossPlatform/harmonyos-cylplaceholder/cylplaceholder CYL_PLACEHOLDER_DIR LICENSE
sync classifymenu https://github.com/ChenYilong/CollectionViewClassifyMenu.git collectionViewClassifyMenuCommit \
  harmony/classifymenu CYL_CLASSIFYMENU_DIR
sync cylbadge https://github.com/ChenYilong/CYLTabBarController.git cylTabBarControllerCommit \
  CrossPlatform/harmonyos-cyltabbar/cylbadge CYL_TABBAR_DIR LICENSE
sync cylutils https://github.com/ChenYilong/CYLTabBarController.git cylTabBarControllerCommit \
  CrossPlatform/harmonyos-cyltabbar/cylutils CYL_TABBAR_DIR LICENSE
sync cylanimateditem https://github.com/ChenYilong/CYLTabBarController.git cylTabBarControllerCommit \
  CrossPlatform/harmonyos-cyltabbar/cylanimateditem CYL_TABBAR_DIR
sync cylanimateditem_lottie https://github.com/ChenYilong/CYLTabBarController.git cylTabBarControllerCommit \
  CrossPlatform/harmonyos-cyltabbar/cylanimateditem_lottie CYL_TABBAR_DIR
sync cylanimateditem_pag https://github.com/ChenYilong/CYLTabBarController.git cylTabBarControllerCommit \
  CrossPlatform/harmonyos-cyltabbar/cylanimateditem_pag CYL_TABBAR_DIR
sync cylanimateditem_rive https://github.com/ChenYilong/CYLTabBarController.git cylTabBarControllerCommit \
  CrossPlatform/harmonyos-cyltabbar/cylanimateditem_rive CYL_TABBAR_DIR
sync cylanimateditemrive https://github.com/ChenYilong/CYLTabBarController.git cylTabBarControllerCommit \
  CrossPlatform/harmonyos-cyltabbar/cylanimateditemrive CYL_TABBAR_DIR LICENSE
sync cyldeallocblockexecutor https://github.com/ChenYilong/CYLTabBarController.git cylTabBarControllerCommit \
  CrossPlatform/harmonyos-cyltabbar/cyldeallocblockexecutor CYL_TABBAR_DIR
