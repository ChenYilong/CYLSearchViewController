#!/bin/sh
# Usage: scripts/check-podspec-parity.sh
# Fails when a podspec and the Package.swift that replaces it drift apart (docs/Swift-Package-Manager.md, "Feature parity").
# Text comparison only, no CocoaPods command. The React Native podspec has no manifest and is not checked.
set -eu
cd "$(dirname "$0")/.."
fail=0
need() { # need <file> <fixed text> <what>
  file="$1" text="$2" what="$3"
  grep -qF -- "$text" "$file" || { echo "parity: $file lacks $what ($text)" >&2; fail=1; }
}
# Pod names a podspec depends on, subspec removed.
pods() { file="$1"; sed -n "s/^ *[a-z]*\.dependency *['\"]\([^'\"/]*\).*/\1/p" "$file" | sort -u; }
# Product names the manifest's targets depend on.
products() { file="$1"; sed -n 's/.*\.product(name: "\([^"]*\)".*/\1/p' "$file" | sort -u; }

same_deps() { # same_deps <podspec> <manifest> <ignored pod> <ignored product>
  a="$(pods "$1" | grep -vx "$3" || true)"
  b="$(products "$2" | grep -vx "$4" || true)"
  [ "$a" = "$b" ] || { printf 'parity: dependencies differ\n%s:\n%s\n%s:\n%s\n' "$1" "$a" "$2" "$b" >&2; fail=1; }
}

CORE=CYLSearchViewController.podspec
need $CORE "s.platform = :ios, '15.0'" "the iOS version"
need Package.swift ".iOS(.v15)" "the iOS version"
need $CORE "s.swift_version = '5.0'" "the Swift version"
need Package.swift "swiftLanguageModes: [.v5]" "the Swift version"
need $CORE "s.frameworks = 'UIKit'" "the framework"
need Package.swift '.linkedFramework("UIKit")' "the framework"
need $CORE "s.libraries = 'sqlite3'" "the library"
need Package.swift '.linkedLibrary("sqlite3")' "the library"
need $CORE "core.source_files = 'Sources/CYLSearchBar/**/*.swift'" "the sources"
need Package.swift 'sources: ["Sources/CYLSearchBar"]' "the sources"
need $CORE "core.resources = 'Resources/CYLSearchViewController.bundle'" "the resources"
need Package.swift '.copy("Resources/CYLSearchViewController.bundle")' "the resources"
need $CORE "s.default_subspec = 'Core'" "the core as the default subspec"
need $CORE "bar.source_files = 'Sources/CYLBottomSearchBar/**/*.swift'" "the BottomSearchBar sources"
need Package.swift 'path: "Sources/CYLBottomSearchBar"' "the BottomSearchBar target"
# Which subspec holds the tab bar: the names alone (below) do not say, and the core must not bring one.
block() { name="$1"; sed -n "/s\.subspec '$name'/,/^  end/p" $CORE; }
[ -n "$(block Core)" ] || { echo "parity: $CORE has no Core subspec block" >&2; fail=1; }
if grep -E '^ *s\.dependency' $CORE | grep -q CYLTabBarController; then
  echo "parity: $CORE root depends on the tab bar" >&2; fail=1
fi
if block Core | grep -v '^ *#' | grep -q CYLTabBarController; then
  echo "parity: $CORE Core subspec depends on the tab bar" >&2; fail=1
fi
# The subspec names same_deps drops: the engine of the animated item (the core does not compile without it) and the pod's own Core.
block Core | grep -qE "^ *core\.dependency 'CYLAnimatedItem/Engine'" || { echo "parity: $CORE Core lacks CYLAnimatedItem/Engine" >&2; fail=1; }
block BottomBar | grep -qE "^ *bar\.dependency 'CYLSearchViewController/Core'" || { echo "parity: $CORE BottomBar lacks the pod's Core" >&2; fail=1; }
block BottomBar | grep -qF "bar.dependency 'CYLTabBarController/Core'" || { echo "parity: $CORE BottomBar lacks the tab bar" >&2; fail=1; }
# Ignored: the subspec's dependency on the pod's own Core; CYLUtilsKit, which CocoaPods gets through CYLTabBarController/Core.
same_deps $CORE Package.swift CYLSearchViewController CYLUtilsKit

FSPEC=CrossPlatform/flutter_cylsearch/ios/cyl_search_view_controller.podspec
FPKG=CrossPlatform/flutter_cylsearch/ios/cyl_search_view_controller/Package.swift
need $FSPEC "s.platform = :ios, '15.0'" "the iOS version"
need $FPKG '.iOS("15.0")' "the iOS version"
need $FSPEC "s.swift_version = '5.0'" "the Swift version"
need $FPKG "swiftLanguageModes: [.v5]" "the Swift version"
need $FSPEC "PrivacyInfo.xcprivacy" "the privacy manifest"
need $FPKG '.process("PrivacyInfo.xcprivacy")' "the privacy manifest"
same_deps $FSPEC $FPKG Flutter FlutterFramework

# A file reference to the plugin's package folder makes Xcode resolve it as a local package, and the CocoaPods build of the
# Flutter example fails (../FlutterFramework does not exist there; 2026-12-04). Only an example that still has a Podfile
# builds with CocoaPods; the example moved to SwiftPM on 2026-12-06 (no Podfile) and may reference the folder.
FPROJ=CrossPlatform/flutter_cylsearch/example/ios/Runner.xcodeproj/project.pbxproj
if [ -f CrossPlatform/flutter_cylsearch/example/ios/Podfile ] && grep -q 'path = ../../ios/cyl_search_view_controller;' $FPROJ; then
  echo "parity: $FPROJ references the plugin's Swift package folder" >&2; fail=1
fi

[ "$fail" = 0 ] && echo "podspec parity ok"
exit "$fail"
