#!/bin/sh
# Usage: scripts/fetch-cyltabbar.sh     (run once before `yarn`, and again after the pinned commit changes)
#
# Checks out CYLTabBarController at the pinned tag (macOS) or commit into vendor/CYLTabBarController (not committed). Its React
# Native tab bar, CrossPlatform/react-native-cyltabbar, lives inside that repository, which is not a yarn workspace, so
# it cannot be a git dependency; the example depends on it by path (package.json, "portal:"), like android/merged
# builds its sub-repositories from a pinned checkout. The commit is the one every platform of this project pins
# (Podfile, android/merged/gradle.properties: `cyl.tabbar.commit`).
set -eu
cd "$(dirname "$0")/.."
# iOS holds its own pin on macOS (the iOS example is built there): a release TAG (`cyl.tabbar.ios.tag`; AGENTS.md: the tab
# bar is named by release tag, never by commit). Without it, and on every other host, the shared `cyl.tabbar.commit` is
# used. UNVERIFIED (static edit, 2026-12-04): the tag form has not been run; docs/todo/20261204/SPM-Static-Handoff.md, H3.
TAG=
COMMIT=
[ "$(uname)" != Darwin ] || TAG=$(sed -n 's/^cyl.tabbar.ios.tag=//p' ../../../android/merged/gradle.properties)
[ -n "$TAG" ] || COMMIT=$(sed -n 's/^cyl.tabbar.commit=//p' ../../../android/merged/gradle.properties)
[ -n "$TAG$COMMIT" ] || { echo "cyl.tabbar.ios.tag (macOS) or cyl.tabbar.commit not found in android/merged/gradle.properties"; exit 1; }
DIR=vendor/CYLTabBarController
if [ ! -d "$DIR/.git" ]; then
  mkdir -p vendor
  git init -q "$DIR"
  git -C "$DIR" remote add origin https://github.com/ChenYilong/CYLTabBarController.git
fi
# Network git over HTTP/1.1 (docs/instructions/ci-cd.md).
if [ -n "$TAG" ]; then
  if [ "$(git -C "$DIR" describe --tags --exact-match HEAD 2>/dev/null || true)" != "$TAG" ]; then
    git -c http.version=HTTP/1.1 -C "$DIR" fetch -q --depth 1 origin "refs/tags/$TAG:refs/tags/$TAG"
    git -C "$DIR" checkout -q --detach "refs/tags/$TAG"
  fi
  echo "CYLTabBarController tag $TAG in $DIR"
else
  if [ "$(git -C "$DIR" rev-parse HEAD 2>/dev/null || true)" != "$COMMIT" ]; then
    git -c http.version=HTTP/1.1 -C "$DIR" fetch -q --depth 1 origin "$COMMIT"
    git -C "$DIR" checkout -q --detach FETCH_HEAD
  fi
  echo "CYLTabBarController $COMMIT in $DIR"
fi
