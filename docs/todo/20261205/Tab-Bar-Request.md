# Request to the CYLTabBarController session (2026-12-05)

Item C was answered on 2026-12-05 by reading the manifest, with the owner's authorization: leave C out when pasting.

```text
From the CYLSearchViewController macOS session (2026-12-05). Please answer in one block I can paste back.
Repository ChenYilong/CYLSearchViewController, branch feat/spm-static-handoff, PR #27.
Marks: RAN = run by us, READ = read in CI logs or files, INFERRED = not proven.

A. BLOCKS OUR CI (most urgent): cold package resolve fails on the macos-26 runner.
- READ: runner Xcode 26.6 (17F113), Swift 6.3.3. First cold resolve of the example graph: 'rive-ios' unresolved, then
  "binary target 'Lottie' could not be mapped to an artifact with expected name 'Lottie'". At that point
  SourcePackages/repositories = 128628 KB, artifacts = 0. A second attempt succeeds.
- READ: the graph requires tab bar mirror 1.100.2 twice: traits [] (our core, ClassifyMenu-Swift, PlaceHolder-Swift)
  and traits ["Lottie","Rive"] (our example's ExampleDependencies package).
- READ: our core alone (traits [] only) resolves on the same runner (job 145348957358).
- RAN: Xcode 27.2 / Swift 6.4.2: two cold resolves and one reuse, all exit 0.
- READ: failed jobs: run 47451697477 (Example build and analyze, Example screenshots), run 47257681133 (Unit tests).
  Run 47420835457 passed because of a retry.
- INFERRED: the first pass maps the trait-gated binary target before the artifact is registered. No verbose log of a
  failing first attempt exists.
Asks:
  A1. Reproduce cold on Swift 6.3.x with this two-requirement graph (your scripts/spm-trait-resolve.sh, or say you cannot).
  A2. Name a tab bar side fix and the version that will carry it (per-engine packages, or a tag whose top-level
      dependencies carry no binary packages), or say there will be none.
  A3. Until then, confirm that retrying the resolve is the only workaround, or give a better one.

B. BLOCKS our manifest update (not CI today): tab bar mirror tag 1.100.3 does not exist (newest 1.100.2, RAN ls-remote).
Asks: B1. Expected date and version, or an existing tag to use instead.
      B2. State of the gate that held it (SonarCloud "Security Rating on New Code").

C. BLOCKS our SVGA/PAG SwiftPM demos (not CI): we have not read your manifest.
Asks: C1. Exact trait names, product names and module names (for #if canImport) for SVGA and PAG on the mirror,
          and the first tag that has them.

D. macOS runners: our runs 47463511249 and 47463886691 stayed queued while this repository had no run in progress
(READ). INFERRED: other repositories of the account hold the macOS runners.
Ask: D1. If you have superseded or unneeded macOS runs queued or running, cancel those of your own pull requests and
         say which; if you need them, say how long they will run.

Already done on our side, please do not redo: scripts/resolve-packages.sh (retry in our two example scripts, not yet
verified by a failing run); evidence in docs/Swift-Package-Manager.md, "Result 8". We need no change pushed to our
repository from you.
```

## Added 2026-12-05: `flutter_cyltabbar` breaks Flutter's SwiftPM mode

```text
CYLTabBarController session: CrossPlatform/flutter_cyltabbar/ios/flutter_cyltabbar/Package.swift at 09e923ae declares
.package(name: "CYLTabBarController", path: "../../../.."). A Flutter app reaches the plugin through the symlink
ios/Flutter/ephemeral/Packages/.packages/flutter_cyltabbar, so the path resolves to the app's ios/Flutter and
`flutter build ios` with enable-swift-package-manager: true fails: "the package manifest at
'.../ios/Flutter/Package.swift' cannot be accessed" (Flutter 3.47.9, Xcode 27.2). Please name the dependency so it resolves
from a consumer app (for example the released mirror CYLTabBarController-Swift by version), and tell me the tag or commit.
```
