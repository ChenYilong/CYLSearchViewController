---
name: cyl-spm-example
description: "Use when changing dependencies, the iOS example project, ios.yml or README install steps: the iOS example and CI use Swift Package Manager by version, never CocoaPods."
---

# The iOS example and CI use Swift Package Manager

Full rule: [docs/instructions/example-demos.md](../../../docs/instructions/example-demos.md), "The iOS example and CI use SwiftPM".

1. Add or move a dependency as a package reference with `from:` in `CYLSearchExample.xcodeproj`, on the app target only.
   At e2b43c20 the project holds two local package references (`.` for the core, and `CYLSearchExample/Packages/ExampleDependencies`, which names
   the tab bar mirror with `traits: ["Lottie", "Rive", "SVGA"]`) and remote ones (tab bar mirror from 1.100.6, CollectionViewClassifyMenu-Swift from 1.0.1,
   CYLTableViewPlaceHolder-Swift from 2.0.4). Traits go in the local package, because an Xcode package reference cannot name them.
2. Commit `Package.resolved` (`CYLSearchExample.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`).
3. Build and test with `-project`; no `pod install`, no workspace. Older CocoaPods steps in other skills apply only to the podspec lint and
   to the Flutter and React Native iOS examples.
4. Try SwiftPM for the Flutter iOS example; leave React Native on CocoaPods. A dependency without a SwiftPM package: advisor first, then
   a new repository if needed (docs/instructions/example-demos.md, rules 7 to 9).
5. 2026-12-04: the podspec lint is no longer part of CI or releases; CI checks the core with `scripts/ci-build-core.sh`
   (docs/instructions/ci-cd.md). This replaces "podspec lint" in rule 3.
6. 2026-12-09: read docs/instructions/example-demos.md IN FULL before any example operation. Every sibling library comes from its
   `<Library>-Swift` mirror by version, never the main repository URL; this also moves the React Native iOS example off its `:git`
   pods (rules 17 to 20 there; dependencies.md, "Sub-dependencies come from the `-Swift` mirrors"). This replaces "leave React
   Native on CocoaPods" in step 4.

Checked against commit e2b43c20 (2026-12-16): the project file, `Package.swift`, `scripts/ci-build-core.sh` exists. Steps 4 and 6 (Flutter and React Native iOS examples) were not checked.
