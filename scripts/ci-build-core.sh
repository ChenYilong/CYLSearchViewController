#!/bin/sh
# Usage: scripts/ci-build-core.sh
# The Swift Package Manager check of the core (Package.swift at the root), in place of `pod lib lint` (2026-12-04). Into empty folders
# under build/spm-core, for the iOS Simulator:
#   1. the manifest loads and Lottie is not in the graph (the core asks for no animation engine);
#   2. a throwaway consumer package imports the module from Swift and from Objective-C, builds and links (a dynamic library), as lint built an app;
#      The core alone builds no CYLTabBarController and lacks the BottomSearchBar API; its component builds without Lottie;
#   3. the built resource bundle holds the same files as Resources/CYLSearchViewController.bundle (strings, images, LICENSE).
# Warnings do not fail it (lint ran with --allow-warnings).
set -eu
cd "$(dirname "$0")/.."
ROOT="$PWD"
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1
OUT="$ROOT/build/spm-core"
rm -rf "$OUT"
APP="$OUT/consumer"
mkdir -p "$APP/Sources/SwiftUse" "$APP/Sources/ObjCUse/include"

echo "== manifest and graph"
swift package --scratch-path "$OUT/graph" dump-package > /dev/null
GRAPH="$(swift package --scratch-path "$OUT/graph" show-dependencies)"
echo "$GRAPH"
if echo "$GRAPH" | grep -qi lottie; then
  echo "error: the core's package graph contains Lottie" >&2
  exit 1
fi

echo "== consumer build (Swift and Objective-C)"
cat > "$APP/Package.swift" <<MANIFEST
// swift-tools-version:6.1
import PackageDescription

let core = Target.Dependency.product(name: "CYLSearchViewController", package: "$(basename "$ROOT")")
let package = Package(
    name: "CoreConsumer",
    platforms: [.iOS(.v15)],
    products: [.library(name: "CoreConsumer", type: .dynamic, targets: ["SwiftUse", "ObjCUse"])],
    dependencies: [.package(path: "$ROOT")],
    targets: [.target(name: "SwiftUse", dependencies: [core]), .target(name: "ObjCUse", dependencies: [core])]
)
MANIFEST
printf 'import CYLSearchViewController\n\n@MainActor public func cylUse() -> Any { CYLSearchView() }\n' > "$APP/Sources/SwiftUse/Use.swift"
printf '@import CYLSearchViewController;\n\nid CYLUseFromObjC(void) { return [CYLSearchView new]; }\n' > "$APP/Sources/ObjCUse/Use.m"
echo 'id CYLUseFromObjC(void);' > "$APP/Sources/ObjCUse/include/Use.h"
( cd "$APP" && xcodebuild build -scheme CoreConsumer -destination 'generic/platform=iOS Simulator' -derivedDataPath "$OUT/dd" \
    -clonedSourcePackagesDirPath "$OUT/packages" -scmProvider system CODE_SIGNING_ALLOWED=NO > "$OUT/build.log" 2>&1 ) || {
  grep -E "error:" "$OUT/build.log" | sort -u | head -20
  tail -n 30 "$OUT/build.log"
  exit 1
}
echo "consumer build ok"
# The consumer product is dynamic, so its framework binary exists only when the link with the core succeeded.
LINKED="$(find "$OUT/dd/Build/Products" -type f -path '*CoreConsumer.framework/CoreConsumer' | head -n 1)"
[ -n "$LINKED" ] || { echo "error: CoreConsumer.framework was not linked" >&2; exit 1; }
echo "consumer link ok (${LINKED#"$OUT"/})"

echo "== the core alone has no tab bar"
[ -z "$(find "$OUT/dd" -name CYLTabBarController.swiftmodule | head -n 1)" ] || { echo "error: the core built CYLTabBarController" >&2; exit 1; }
build() { # build <log>
  log="$1"
  ( cd "$APP" && xcodebuild build -scheme CoreConsumer -destination 'generic/platform=iOS Simulator' -derivedDataPath "$OUT/dd" \
      -clonedSourcePackagesDirPath "$OUT/packages" -scmProvider system CODE_SIGNING_ALLOWED=NO > "$OUT/$log" 2>&1 )
}
printf 'import CYLSearchViewController\n\n@MainActor public func cylUse() -> Any { CYLSearchBarView.bottomSearchBar(placeholder: nil) }\n' > "$APP/Sources/SwiftUse/Use.swift"
if build without.log; then echo "error: the BottomSearchBar API is available without its component" >&2; exit 1; fi
grep -q "has no member 'bottomSearchBar'" "$OUT/without.log" || { tail -n 30 "$OUT/without.log"; exit 1; }
echo "core alone ok"

echo "== consumer of the BottomSearchBar component (Swift and Objective-C, no Lottie)"
sed -i '' 's/product(name: "CYLSearchViewController"/product(name: "CYLBottomSearchBar"/' "$APP/Package.swift"
printf 'import CYLBottomSearchBar\nimport CYLSearchViewController\n\n@MainActor public func cylUse() -> Any { CYLSearchBarView.bottomSearchBar(placeholder: nil) }\n' > "$APP/Sources/SwiftUse/Use.swift"
printf '@import CYLBottomSearchBar;\n@import CYLSearchViewController;\n\nid CYLUseFromObjC(void) { return [CYLSearchBarView bottomSearchBarWithPlaceholder:nil]; }\n' > "$APP/Sources/ObjCUse/Use.m"
build with.log || { grep -E "error:" "$OUT/with.log" | sort -u | head -20; tail -n 30 "$OUT/with.log"; exit 1; }
[ -n "$(find "$OUT/dd" -name CYLTabBarController.swiftmodule | head -n 1)" ] || { echo "error: CYLTabBarController was not built" >&2; exit 1; }
[ -z "$(find "$OUT/dd/Build/Products" \( -name Lottie.swiftmodule -o -name Lottie.framework -o -name Lottie.o \) | head -n 1)" ] || { echo "error: the component built Lottie" >&2; exit 1; }
echo "component consumer ok"

echo "== resource bundle"
BUILT="$(find "$OUT/dd/Build/Products" -type d -name CYLSearchViewController.bundle | head -n 1)"
[ -n "$BUILT" ] || { echo "error: CYLSearchViewController.bundle was not built" >&2; exit 1; }
diff -r -x '._*' -x .DS_Store -x Info.plist -x '*.strings' Resources/CYLSearchViewController.bundle "$BUILT"
# .strings files are converted to binary property lists by the build: compare their names.
names() { dir="$1"; (cd "$dir" && find . -name '*.strings' ! -name '._*' | sort); }
[ "$(names Resources/CYLSearchViewController.bundle)" = "$(names "$BUILT")" ] || { echo "error: .strings files differ" >&2; exit 1; }
[ -f "$BUILT/LICENSE" ] || { echo "error: the built bundle has no LICENSE" >&2; exit 1; }
echo "resource bundle ok ($(find "$BUILT" -type f | wc -l | tr -d ' ') files)"
