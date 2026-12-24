#!/bin/sh
# Checks that Android, the mini program, the Flutter example and the Flutter add-on (flutter_cylsearch_bottombar) name ONE CYLTabBarController commit, that this commit is the
# release tag named by `cyl.tabbar.tag` in android/merged/gradle.properties, that HarmonyOS names the same commit or, when
# `cyl.tabbar.harmony.tag` is set there, the commit of that tag, and (online) that
# CollectionViewClassifyMenu at the pinned commit bundles the same tab bar commit (merge row P1).
# UNVERIFIED (static, 2026-12-06): written without running a build; the owner runs it.
# Usage: sh scripts/check-nonios-pins.sh [--offline]     (offline: only the five manifests are compared)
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
flutter_bar=$(sed -n 's/^[[:space:]]*ref:[[:space:]]*\([0-9a-f]\{40\}\).*/\1/p' "$ROOT/CrossPlatform/flutter_cylsearch_bottombar/pubspec.yaml" | head -n 1)
tag=$(prop cyl.tabbar.tag)
harmony_tag=$(prop cyl.tabbar.harmony.tag)
classify=$(prop cyl.classifymenu.commit)

for pair in "android:$android" "harmonyos:$harmony" "miniprogram:$mini" "flutter:$flutter" "flutter-bottombar:$flutter_bar"; do
  value=${pair#*:}
  printf '%s' "$value" | grep -Eq '^[0-9a-f]{40}$' || bad "${pair%%:*}: tab bar commit not found or not 40 hex digits ('$value')"
done
[ -n "$tag" ] || bad "cyl.tabbar.tag not found in $gradle"
[ "$android" = "$mini" ] && [ "$android" = "$flutter" ] && [ "$android" = "$flutter_bar" ] \
  || bad "tab bar commits differ: android=$android miniprogram=$mini flutter=$flutter flutter-bottombar=$flutter_bar"
[ -n "$harmony_tag" ] || [ "$harmony" = "$android" ] \
  || bad "tab bar commits differ: android=$android harmonyos=$harmony (no cyl.tabbar.harmony.tag)"

if [ "$OFFLINE" = 0 ]; then
  export GIT_TERMINAL_PROMPT=0
  tag_commit() {
    ref="refs/tags/$1^{}"
    git -c http.version=HTTP/1.1 ls-remote https://github.com/ChenYilong/CYLTabBarController.git "$ref" | cut -f1
  }
  remote=$(tag_commit "$tag")
  [ -n "$remote" ] || bad "tag $tag not found on CYLTabBarController"
  [ "$remote" = "$android" ] || bad "tag $tag is $remote, the pin is $android"
  if [ -n "$harmony_tag" ]; then
    remote=$(tag_commit "$harmony_tag")
    [ -n "$remote" ] || bad "tag $harmony_tag not found on CYLTabBarController"
    [ "$remote" = "$harmony" ] || bad "tag $harmony_tag is $remote, the HarmonyOS pin is $harmony"
  fi
  bundled=$(curl -fsS "https://raw.githubusercontent.com/ChenYilong/CollectionViewClassifyMenu/$classify/CrossPlatform/wechat-miniprogram/packages/cyl-tag-list-miniprogram/miniprogram_dist/cyl-animated-item/COMMIT" | tr -d '[:space:]') \
    || bad "cannot read ClassifyMenu's bundled COMMIT at $classify"
  [ "${bundled:-}" = "$android" ] || bad "ClassifyMenu $classify bundles tab bar '${bundled:-?}', the pin is $android"
fi

if [ "$fail" = 0 ]; then echo "non-iOS pins: ok (tab bar $tag = $android${harmony_tag:+, HarmonyOS $harmony_tag = $harmony})"; else exit 1; fi
