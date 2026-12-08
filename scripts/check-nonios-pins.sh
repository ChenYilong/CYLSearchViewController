#!/bin/sh
# Checks that Android, HarmonyOS, the mini program and the Flutter example name ONE CYLTabBarController commit, that this
# commit is the release tag named by `cyl.tabbar.tag` in android/merged/gradle.properties, and (online) that
# CollectionViewClassifyMenu at the pinned commit bundles the same tab bar commit (merge row P1).
# UNVERIFIED (static, 2026-12-06): written without running a build; the owner runs it.
# Usage: sh scripts/check-nonios-pins.sh [--offline]     (offline: only the four manifests are compared)
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
OFFLINE=0
[ "${1:-}" = --offline ] && OFFLINE=1
fail=0
bad() { echo "FAIL: $*" >&2; fail=1; }

gradle="$ROOT/android/merged/gradle.properties"
prop() { sed -n "s/^$1=//p" "$gradle" | head -n 1 | tr -d '\r'; }
json() { sed -n "s/.*\"$2\"[[:space:]]*:[[:space:]]*\"\([0-9a-f]*\)\".*/\1/p" "$1" | head -n 1; }

android=$(prop cyl.tabbar.commit)
harmony=$(json "$ROOT/harmonyos/oh-package.json5" cylTabBarControllerCommit)
mini=$(json "$ROOT/CrossPlatform/wechat-miniprogram-cylsearch/package.json" cylTabBarControllerCommit)
flutter=$(sed -n 's/^[[:space:]]*ref:[[:space:]]*\([0-9a-f]\{40\}\).*/\1/p' "$ROOT/CrossPlatform/flutter_cylsearch/example/pubspec.yaml" | head -n 1)
tag=$(prop cyl.tabbar.tag)
classify=$(prop cyl.classifymenu.commit)

for pair in "android:$android" "harmonyos:$harmony" "miniprogram:$mini" "flutter:$flutter"; do
  value=${pair#*:}
  printf '%s' "$value" | grep -Eq '^[0-9a-f]{40}$' || bad "${pair%%:*}: tab bar commit not found or not 40 hex digits ('$value')"
done
[ -n "$tag" ] || bad "cyl.tabbar.tag not found in $gradle"
[ "$android" = "$harmony" ] && [ "$android" = "$mini" ] && [ "$android" = "$flutter" ] \
  || bad "tab bar commits differ: android=$android harmonyos=$harmony miniprogram=$mini flutter=$flutter"

if [ "$OFFLINE" = 0 ]; then
  export GIT_TERMINAL_PROMPT=0
  remote=$(git -c http.version=HTTP/1.1 ls-remote https://github.com/ChenYilong/CYLTabBarController.git "refs/tags/$tag^{}" | cut -f1)
  [ -n "$remote" ] || bad "tag $tag not found on CYLTabBarController"
  [ "$remote" = "$android" ] || bad "tag $tag is $remote, the pin is $android"
  bundled=$(curl -fsS "https://raw.githubusercontent.com/ChenYilong/CollectionViewClassifyMenu/$classify/CrossPlatform/wechat-miniprogram/packages/cyl-tag-list-miniprogram/miniprogram_dist/cyl-animated-item/COMMIT" | tr -d '[:space:]') \
    || bad "cannot read ClassifyMenu's bundled COMMIT at $classify"
  [ "${bundled:-}" = "$android" ] || bad "ClassifyMenu $classify bundles tab bar '${bundled:-?}', the pin is $android"
fi

if [ "$fail" = 0 ]; then echo "non-iOS pins: ok (tab bar $tag = $android)"; else exit 1; fi
