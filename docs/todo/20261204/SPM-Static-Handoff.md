# SPM static handoff: code written on Linux, tests left for a macOS session

Written 2026-12-04 by the Linux session. Everything below is **UNVERIFIED (static, 2026-12-04)**: no Xcode, `pod` or `flutter` was available, and no CI result was awaited (owner's order). Branch `feat/spm-static-handoff`, pull request based on `feat/example-spm`.

## Task (2026-12-04, owner)

- Prompt (verbatim): "静态编写代码，等符合测试条件时一次性测试。一次性交付合适session进行测试任务。无须等待ci结果，无须等待其他session处理。代码编写优先，测试 CI放最后统一处理。请advisor制定测试条件满足的标准，并请sonnet执行代码编写与测试任务。继续:能做的是把这些平台的代码也静态写出来,但全是标记未验证 静态编写代码完成我手动验证"
- Prompt (English): "Write the code statically; test everything at once when the test conditions are met. Hand it over once to the right session for testing. Do not wait for CI results or for other sessions. Code first; tests and CI last, together. The advisor sets the standard for when the test conditions are met, and Sonnet writes the code and runs the tests. Continue: what can be done is to write the code for these platforms statically too, all marked unverified. When the static code is done, I verify by hand."
- Acceptance (100): every item below has its gate met and its expected output seen. Acceptance (60): H1 and H2 run on a Mac and their output is added to `docs/Swift-Package-Manager.md`.
- Status: code written for H1, H2, H3, H4 (patch only). H5 not written (reason below). Nothing run except the Linux gates.

## Gates

| Gate | Meaning | State today |
|:---|:---|:---|
| G-static | Linux checks: `shellcheck`, `bash -n`, `swift package dump-package` on touched manifests, `swiftc -parse` on touched Swift files, `check-podspec-parity.sh`, `check-licenses.sh`, `check-public-api-comments.sh`, `check-commit-message.sh` | **Met 2026-12-04**: `shellcheck` 0.9.0 clean on the three scripts, the tag branch of `fetch-cyltabbar.sh` run on Linux with Darwin emulated (fetched tag 1.100.0, found `CrossPlatform/react-native-cyltabbar`, second run a no-op), the three `check-*.sh` pass; no `.swift` file and no live manifest was touched, so `dump-package` and `swiftc -parse` had nothing to check (the patch below was only checked with `git apply --check`) |
| G-upstream | `git ls-remote --tags` shows the tag the item needs | **Not met**: tab bar mirror `1.100.3`: absent; `CYLSearchViewController-Swift` `0.1.1`: absent (checked 2026-12-04) |
| G-mac | The toolchain of the test is present, with the exact version | Not met on this host. Needs: Xcode 26.6 (CI diagnosis) and 27.2 (parity), `pod`, `flutter`, `node` and `yarn` |

## Ready-to-test standard (2026-12-05, macOS amendment)

An item runs only when all hold; otherwise it is written, marked UNVERIFIED, and the failed gate is recorded:
**G-static** (`bash -n`, `shellcheck`, `actionlint` on touched workflows, commit-message check), **G-tool** (exact toolchain,
versions taken from the run's output), **G-upstream** (tag exists), **G-clean** (new output folder, no shared simulator, no
other download during a cold-resolve attempt that fails), **G-evidence** (command, exit code, kept log, versions).

Results: [Swift-Package-Manager.md](../../Swift-Package-Manager.md), "Result 8". H1 PASS on 27.2, NOT RUN on 26.6 (G-tool);
H2 PASS; H3 PASS; H4 not applied (G-upstream); H5 not written; H6 first not verified (stalled in `pod install`). No simulator was booted.

Later on 2026-12-05: H6 PASS (Flutter iOS built, CocoaPods mode, not launched). Owner decisions: the Xcode 26.6 run of H1 is waived; H4 is not applicable to the published versions; H5 waits for a tab bar tag with the `PAG` and `SVGA` traits (names read, patch extended, UNVERIFIED). Details in `docs/Swift-Package-Manager.md`.

## Order for the macOS session

1. H1 on Xcode 26.6, then on 27.2 (the only way to explain CI run 47257681133).
2. H2, H3, H5, then H4 once G-upstream is met.

## Items

### H1. Cold resolve evidence for the Xcode 26.x binary-target error

- Code: `scripts/spm-cold-resolve.sh` (new). Status: UNVERIFIED (static, 2026-12-04).
- Preconditions: macOS, Xcode 26.6 selected (`xcode-select`), network, a new output folder.
- Command: `bash scripts/spm-cold-resolve.sh /tmp/cold-26.6` (then `/tmp/cold-27.2` with Xcode 27.2).
- Expected: exit 0; `summary.txt` lists the Swift version, the resolved `lottie-spm` (4.6.1) and `rive-ios` versions, `du -sk` of `repositories` and `artifacts`, and whether `Lottie.xcframework` / `RiveRuntime.xcframework` appear in the log. Reproducing the CI failure prints `could not be mapped` under "errors in the log".
- Then: send `summary.txt` and `resolve-verbose.log` to the CYLTabBarController session (it asked for exactly these) and add the numbers to the "Linux check" section of `docs/Swift-Package-Manager.md`.

### H2. CocoaPods side of row 4c with a real `pod install`

- Code: `scripts/measure-cocoapods-size.sh` (new). Status: UNVERIFIED (static, 2026-12-04).
- Preconditions: macOS, CocoaPods installed, a local `master` branch with the Podfile (the root Podfile no longer exists on `feat/example-spm`).
- Command: `bash scripts/measure-cocoapods-size.sh master`.
- Expected: `pod install exit status: 0`; the `du -sk` tables for `Pods/` and for the empty CocoaPods home. Put them next to the table "CocoaPods side by side (row 4c)", which used plain `git clone` (899708 KB against 9208 KB for SwiftPM).
- Known risk: the Podfile of `master` pins `CYLTableViewPlaceHolder` by commit `97b6093b` (full clone); the run needs a few minutes and about 1 GB.

### H3. React Native iOS: tab bar by tag, not by commit

- Code: `android/merged/gradle.properties` (`cyl.tabbar.ios.commit` replaced by `cyl.tabbar.ios.tag=1.100.0`) and `CrossPlatform/react-native-cylsearch/example/scripts/fetch-cyltabbar.sh` (fetches the tag on macOS, the shared commit on every other host). Reason: AGENTS.md (tag `dependencies`): the tab bar is named by release tag, never by commit; the Flutter iOS Podfile already names `1.100.0`. Status: UNVERIFIED (static, 2026-12-04).
- Risk: the commit it replaces (`ee8ed370`) is newer than tag `1.100.0`; the React Native iOS example may use a fix that only the commit has. Android, HarmonyOS, mini program and Flutter pubspec keep their commit pin; moving them is a Windows decision.
- Preconditions: macOS, Xcode 27.2 (or the one the example used), `node`, `yarn`, CocoaPods, a booted simulator of your own.
- Commands (from `CrossPlatform/react-native-cylsearch/example`): `sh scripts/fetch-cyltabbar.sh`, `yarn`, `cd ios && pod install`, then `xcodebuild build -workspace CylsearchExample.xcworkspace -scheme CylsearchExample -destination 'platform=iOS Simulator,name=<your device>' CODE_SIGNING_ALLOWED=NO`.
- Expected: the first command prints `CYLTabBarController tag 1.100.0 in vendor/CYLTabBarController`; `pod install` succeeds; `BUILD SUCCEEDED`. If the build fails on a missing symbol, the tag is too old: revert the two edits and report which symbol.

### H4. Manifest edits that wait for upstream tags (NOT applied)

- Code: `docs/todo/20261204/after-upstream-tags.patch`: Flutter plugin manifest `CYLSearchViewController-Swift` `from: "0.1.1"` and the core's tab bar mirror floor `from: "1.100.3"` (with `traits: []` unchanged). Status: UNVERIFIED (static, 2026-12-04); `git apply --check` passes.
- Precondition (G-upstream): both tags exist (`git ls-remote --tags https://github.com/ChenYilong/CYLTabBarController-Swift.git | grep 1.100.3`, `git ls-remote --tags https://github.com/ChenYilong/CYLSearchViewController-Swift.git | grep 0.1.1`). Applying earlier makes every resolve fail, CI included.
- Commands: `git apply docs/todo/20261204/after-upstream-tags.patch`, then `swift package resolve` (root) and `swift package dump-package` on the Flutter manifest; run `scripts/ci-spm.sh --core remote` as in Result 7.
- Expected: resolves with the new floors; `ci-spm: OK`. Since 2026-12-05 a third hunk (`CYLSearchExample/Packages/ExampleDependencies/Package.swift`) also names the `PAG` and `SVGA` traits; it is UNVERIFIED and needs a tab bar tag that ships them (see H5). Applied in the tree on 2026-12-06 and removed from the patch, which keeps the two manifest hunks.

### H5. SVGA and PAG demos under SwiftPM: NOT written

- Reason: waits for a tab bar tag with the `PAG` and `SVGA` traits; names read at `1bd55fc2` on 2026-12-05 with the owner's authorization (see `docs/Swift-Package-Manager.md`, "Owner decision and answers").
- When unblocked: apply the after-tags patch with that tag as the floor, then guard the demo code with `#if canImport(<module>)` so it compiles out until the trait is on.

### H6. Row 5a: Flutter and React Native iOS builds

- Not code. After H3: React Native as in H3. Flutter: from `CrossPlatform/flutter_cylsearch/example`, `flutter build ios --simulator --debug` (expected: `Built build/ios/iphonesimulator/Runner.app`; the app holds `flutter_cylsearch_privacy.bundle`). Status: PASS 2026-12-05 (`docs/Swift-Package-Manager.md`, "H6 rerun").

### Not written here

- `flutter_cyltabbar` SwiftPM support and anything that restructures the engines (one package per engine, empty default trait): the tab bar repository and the owner decide.

## TODO

- DONE 2026-12-06 (SVGA, tab bar 1.100.3): the example hunk applied with floor 1.100.3 and trait `SVGA`; the existing demos draw (`docs/Swift-Package-Manager.md`).
- TODO (owner): PAG needs a `.pag` file for a demo.
- TODO (after `CYLSearchViewController-Swift` 0.1.1 exists): the Flutter manifest hunk of `after-upstream-tags.patch`.
- TODO (tab bar repository): `flutter_cyltabbar` SwiftPM path dependency breaks Flutter SwiftPM mode (`docs/todo/20261205/Tab-Bar-Request.md`).
- TODO (CI): `consumer link ok` seen in run 47472224197; the resolve retry was proven in CI run 47498616617 (cold cache, attempt 2 succeeded).
- Closed 2026-12-05: H1 (26.6 waived), H2, H3, H6, H4 (not applicable), reading the tab bar manifest.
