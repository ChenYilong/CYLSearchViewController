#!/bin/bash
# The iOS code of the Flutter and React Native packages, on macOS (docs/bottom-search-bar.md, "Check the wrappers on iOS"):
# builds the React Native example and runs the Flutter example's RunnerTests, both against the Sources of this checkout,
# with the BottomSearchBar component linked. Works in a copy, so no tracked file changes.
#
#   bash scripts/ci-ios-wrappers.sh <simulator udid>
#
# env CYL_IOS_WORK: the copy and the build output (default build/ios-wrappers).
# Needs Xcode, Flutter, CocoaPods and Node; React Native runs no test here (the package has no native iOS test).
set -euo pipefail
SIM="${1:?usage: scripts/ci-ios-wrappers.sh <simulator udid>}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="${CYL_IOS_WORK:-$ROOT/build/ios-wrappers}"
export COPYFILE_DISABLE=1 LANG=en_US.UTF-8
# Network git over HTTP/1.1, also for the git commands of the build tools (docs/instructions/git.md).
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1

# The folder name is the Swift package identity the plugin's manifest asks for.
REPO="$WORK/CYLSearchViewController-Swift"
rm -rf "$REPO"
mkdir -p "$REPO/android/merged"
(cd "$ROOT" && rsync -a --exclude='._*' --exclude=node_modules --exclude=build --exclude=.build --exclude=.dart_tool \
  --exclude=Pods --exclude=vendor --exclude=lib/typescript --exclude=.gradle \
  Sources Resources CYLSearchExample CrossPlatform CYLSearchViewController.podspec Package.swift LICENSE* scripts "$REPO/")
cp "$ROOT/android/merged/gradle.properties" "$REPO/android/merged/"

echo "== React Native example: build"
cd "$REPO/CrossPlatform/react-native-cylsearch"
(cd example && bash scripts/fetch-cyltabbar.sh)
git init -q .
node "$(sed -n 's/^yarnPath:[[:space:]]*//p' .yarnrc.yml | tr -d '\r')" install --immutable
(cd example/ios && pod install)
(cd example/ios && xcodebuild build -workspace CylsearchExample.xcworkspace -scheme CylsearchExample -configuration Release \
  -destination "id=$SIM" -derivedDataPath "$WORK/dd-rn" CODE_SIGNING_ALLOWED=NO COMPILER_INDEX_STORE_ENABLE=NO)

echo "== Flutter example: RunnerTests"
# SwiftPM names a local package after its folder, and Flutter expects the plugin's name there.
cd "$REPO/CrossPlatform"
mv flutter_cylsearch cyl_search_view_controller
sed -i '' 's#path: \.\./flutter_cylsearch$#path: ../cyl_search_view_controller#' flutter_cylsearch_bottombar/pubspec.yaml
cd cyl_search_view_controller
# The plugin's manifest names a released library; point it at this copy and link the optional component.
python3 - ios/cyl_search_view_controller/Package.swift "$REPO" <<'PY'
import re
import sys

path, repo = sys.argv[1:]
text = open(path).read()
text, replaced = re.subn(r'\.package\(url: "https://github\.com/ChenYilong/CYLSearchViewController-Swift\.git", [^)]*\),',
                         '.package(path: "%s"),' % repo, text)
product = '.product(name: "CYLSearchViewController", package: "CYLSearchViewController-Swift"),'
assert replaced == 1 and product in text, "the plugin's Package.swift changed: edit scripts/ci-ios-wrappers.sh"
open(path, "w").write(text.replace(product, product + product.replace('name: "CYLSearchViewController"', 'name: "CYLBottomSearchBar"')))
PY
cd example
# pub clones a git dependency with its full history, so the example takes the pinned tab bar from a shallow checkout.
commit="$(sed -n 's/^[[:space:]]*ref:[[:space:]]*\([0-9a-f]\{40\}\).*/\1/p' pubspec.yaml)"
[[ -n "$commit" ]] || { echo "no 40-digit tab bar commit in $PWD/pubspec.yaml" >&2; exit 1; }
vendor="$WORK/CYLTabBarController"
if [[ "$(git -C "$vendor" rev-parse HEAD 2> /dev/null)" != "$commit" ]]; then
  rm -rf "$vendor"
  git init -q "$vendor"
  git -C "$vendor" remote add origin https://github.com/ChenYilong/CYLTabBarController.git
  git -C "$vendor" sparse-checkout set CrossPlatform/flutter_cyltabbar
  git -C "$vendor" fetch -q --depth 1 --filter=blob:none origin "$commit"
  git -C "$vendor" checkout -q --detach FETCH_HEAD
fi
printf 'dependency_overrides:\n  cyl_tab_bar_controller:\n    path: %s/CrossPlatform/flutter_cyltabbar\n' "$vendor" > pubspec_overrides.yaml
flutter pub get
flutter build ios --config-only --simulator --debug --no-codesign
(cd ios && xcodebuild test -workspace Runner.xcworkspace -scheme Runner -configuration Debug -destination "id=$SIM" \
  -derivedDataPath "$WORK/dd-fl" -parallel-testing-enabled NO CODE_SIGNING_ALLOWED=NO COMPILER_INDEX_STORE_ENABLE=NO) | tee "$WORK/runnertests.log"
# With the component linked this test must run, not skip.
grep -Eq "testBottomBarKeepsItsLookThroughAnUpdate(\]|\(\))' passed" "$WORK/runnertests.log" ||
  { echo "the BottomSearchBar test did not run" >&2; exit 1; }
