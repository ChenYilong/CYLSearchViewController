# Merge readiness: `feat/harmonyos-parity` into `master` (pull request 11)

Assessed 2026-11-30 (NZDT) at `6c153fb` by the Mac iOS session.

**Who judged what.** The `advisor` tool (a stronger review model) proposed the structure of the score: the five areas,
their weights, most rows, and the split between merging and releasing. The session chose the points of each row and
decided "met" or "not met" from the evidence listed here. The score is a judgment aid, not a measurement. Evidence that
only another session reported is marked **reported**. The advisor did not review this written document: the call made
for that was rate limited.

## Verdict

**Not ready to merge. Score: 94 / 100; gates G1, G2 and G4 are still open** (updated 2026-12-02, later: P1 +6 after ClassifyMenu `f92e79e1` replaced `f862e740`; V3 is still 0 until a green `iOS` run on the head. Before that: P1 −6 because ClassifyMenu `f862e740` still bundles `a707c1ff` while every manifest here names `09e923ae`, and V3 −6 until a green `iOS` run on the repin head; before that 100 / 100; earlier, 2026-12-01: V3 +6 after the green iOS run `46579307686` on `e1bded89`; before that 94 / 100: P1 +6 after the React Native iOS repin; before that 88 / 100: P3 +4 after the Flutter iOS build; before that 84 / 100: P1 −6 and P3 −4 after the iOS repin to `a707c1ff`; before that 94 / 100, B6 +5; before that 89 / 100 after the Windows sixth round: P1 +6, B4 +8, B5 +5; before that 70 / 100, B2 +4; before that 66 / 100 after the iOS repin: P1 −6 until the other platforms move, K3 +3; before that 69 / 100: P2 +5 after the Android and HarmonyOS repin; before that 64 / 100, K2 +3, every item fixed or explained; 61 / 100 after P2 −5 after the iOS-only placeholder repin; 66 / 100 after
B3 +5, V4 +5, D3 +4; 52 / 100 with the iOS migration
notes; `pod lib lint` also passed on `c33dcf2`; 45 / 100 after `65fb3c4`, 41 / 100 at the first assessment). Merge needs 100, or the owner's written acceptance of each open row, and all
gates below.

| State at the assessment | Value |
|:---|:---|
| Distance to `master` | 0 behind, 1262 commits ahead; 2249 files, +210331 / -4784 |
| Pull request | `MERGEABLE`, merge state `CLEAN`, 0 reviews; `master` is not branch protected |
| iOS CI | Green: `46579307686` on `e1bded89` (2026-12-01, every job, first attempt), the last commit that changes a file other than documents and images. Before: Green: `46552293658` on `f43b7662` (2026-12-01, every job), the last commit that changes iOS library, example or test code. Since the iOS repin: `46533760475` on `42802378` failed in one unit test of 163 (a fixed 0.8 s wait for focus; fixed in `f43b7662`), and `46543021030` on `061a66f8` passed on its second attempt (on the first, no hosted runner picked up Example screenshots). Before: Last green run seen finished: `46386198851` on `992304e` (2026-11-30, every job). The next run, `46403479362` on `8c7b1d5` (documents only), failed in one unit test of 162: the keyboard test checked the focus 0.3 s after one request. The test now asks until the field has the focus (local run: 162 tests, 0 failures). Runs on `75f39a67`, `bd0670fa` and `6b100ba` failed without a test result: GitHub's hosted macOS runners did not pick up jobs, and on `75f39a67` the unit test job lost the network while fetching dependencies. G1 asks for the merge commit |
| iOS unit tests | 163 / 163, iOS 27.2 simulator, Xcode 27.2: three passing runs in a row on the tree of `ff878571` |
| `pod lib lint` (library) | Passed locally at the tree of `cbb8093e` (2026-12-01) with CollectionViewClassifyMenu `f862e740`, CYLAnimatedItem `a707c1ff` and CYLTableViewPlaceHolder `3c196dd9`, and in run `46552293658`. Before: Passed locally on the tree of `ff878571` (2026-12-01) with CollectionViewClassifyMenu `5d40c0c7`, CYLAnimatedItem `e4647950` and CYLTableViewPlaceHolder `3c196dd9` |

## Gates (all must hold, whatever the score)

| # | Gate | State |
|:--|:---|:---|
| G1 | The `iOS` workflow is green on the commit that will be merged | Not met yet: `46579307686` is green on `e1bded89`, and only documents and images changed after it; the run of the commit that will be merged decides |
| G2 | CollectionViewClassifyMenu is pinned to a commit whose own iOS CI is green | **Not met as written; no failure seen in library code or tests.** The pinned `f862e740` has iOS run 46532745187: 7 of 8 jobs passed (library build and analyze, three unit test jobs, `pod lib lint` and others). Example screenshots failed; its log shows `xcodebuild` found no device for the simulator ID it was given when building `CYLMenuExample`. The later head `c084578e` (13 commits on) passed all 8 jobs in run 46550291918, and its changes outside documents and images are in the Android example and scripts (file list). The next ClassifyMenu pin move (the hot badge) can close this gate. Before, for `5d40c0c7`: met by a local run, as reported, with no GitHub run. ClassifyMenu's macOS session **reported** its iOS checks passed on `d4816d75`; `d4816d75..5d40c0c7` changes four documents only (as reported). Its GitHub run of `5d40c0c7`, 46408830413, was cancelled by later pushes. Basis: ClassifyMenu's `docs/instructions/testing.md`, "Local first, GitHub CI last" |
| G3 | No known defect that breaks an existing iOS public API is open | Met as far as known; there was no API review |
| G4 | The owner accepts the breaking changes listed in the migration notes (row D1) | Not met: the notes are in `CHANGELOG.md`; the owner has not accepted them |

## Acceptance criteria and score

A row scores all its points or none. "Proof" is the one command, test or screenshot that decides it.

| Row | Points | Earned | Owner | Criterion | Proof and current state |
|:--|--:|--:|:--|:---|:---|
| **B. CYLBadge repin** | **35** | **35** | | | |
| B1 | 8 | 8 | Mac | iOS library code draws item and placeholder badges only through CYLBadge | `CYLSearchBarView.swift` (item badge) and PlaceHolder `a96b71e7` (`CYLPlaceholderView`); unit tests pass |
| B2 | 4 | 4 | Mac | `badgeSize`, all four `badgeContentInsets`, text attributes and the VoiceOver wording take effect on iOS | Met at `ff878571`: they are passed to CYLBadge (`cylBadgeMinimumSize`, `cylBadgeContentInsets`, `cylBadgeTextAttributes`) and take effect while the badge shows (`testSearchBarItemBadgeSettingsTakeEffect`, which also checks that the default badge keeps its former size: the default insets are now 4 on every edge). The wording is CYLBadge's `cylBadgeAccessibilityDescription` on `itemView.badgeAnchorView`, which the item view now reads; no new API in this library. Seen in the running app: values "3 new messages" and "12 updates waiting". [screenshot](assets/ios-sim-iphone18pro-ios272-20261201-item-badge-settings-at-ff878571.png) (iOS Simulator, iPhone 18 Pro, iOS 27.2, 2026-12-01, `ff878571`) |
| B3 | 5 | 5 | Mac | An iOS example shows a search bar item badge, with a labeled screenshot | Met at `8404227`: the Search bar demo's item badge `3`, light and dark, not clipped, not over the divider or the button; a tap clears it ([screenshot](assets/ios-sim-iphone18pro-ios272-20261130-search-bar-item-badge-at-8404227.png), 2026-11-30, `8404227`) |
| B4 | 8 | 8 | Windows | Android search bar and tag badges are drawn by CYLBadge, including the Flutter and React Native Android hosts | Met on 2026-12-01 (criterion and "Done when"). ClassifyMenu `5d40c0c7` contains its badge change `c5634164` (GitHub compare: 101 ahead, 0 behind). A Mac search finds no `tagBadgeValue`, `CYLBadgeDrawable` or `cyl-tag-cloud` outside `docs`. Tests **reported** by the Windows session: app 19 / 19, `:cylsearch` 166 / 166 at `0c5b6fc`; `flutter test` 70, React Native `jest` 48 / 48 and both debug APKs at `f6490bb` (not rebuilt after `0c5b6fc`). Screenshots seen: [item badge](assets/android-emu-api37-20261201-item-badge-cylbadge-at-0c5b6fc.png) (Android emulator, API 37, compileSdk 35, 2026-12-01, `0c5b6fc`), [tag badge, native, Flutter, React Native](assets/android-emu-api37-20261201-hot-text-badge-native-flutter-rn.png) (Android emulator, API 37, compileSdk 35, 2026-12-01, `0c5b6fc` and `f6490bb`). The "hot" picture shows as a text badge: CYLBadge draws it, and `CHANGELOG.md` lists the change, so gate G4 covers the owner's acceptance. Rechecked at `a707c1ff` / `f862e740` (`01c1aace`): app 19 / 19 and `:cylsearch` 166 / 166 (**reported**); [item badge at the new pair](assets/windows-20261201-item-badge-repin-a707c1ff-at-01c1aace.png) (Android emulator, API 37, compileSdk 35; HarmonyOS emulator Mate 70 Pro, API 21, DevEco Studio 6.0.1; WeChat DevTools 2.02.2609250 simulator, iPhone 12/13 Pro as simulated; host Windows 11, `01c1aace`, 2026-12-01 NZDT), Android light and dark seen on the Mac. Not retaken: the "hot" tag picture; the Flutter and React Native Android apps were built, not launched |
| B5 | 5 | 5 | Windows | HarmonyOS badges are drawn by CYLBadge | Met on 2026-12-01: CYLBadge draws the badge and a tap clears it; `ohosTest` 57 / 57 at `bd02d07` (**reported**); [screenshot](assets/harmonyos-mate70pro-api21-20261201-item-badge-cylbadge-at-bd02d07.png) (HarmonyOS emulator Mate 70 Pro, API 21, DevEco Studio 6.0.1, 2026-12-01, `bd02d07`), seen on the Mac. Rechecked at `a707c1ff` / `f862e740` (`01c1aace`): CYLBadge draws the badge, `ohosTest` 57 / 57 (**reported**), [item badge at the new pair](assets/windows-20261201-item-badge-repin-a707c1ff-at-01c1aace.png) (Android emulator, API 37, compileSdk 35; HarmonyOS emulator Mate 70 Pro, API 21, DevEco Studio 6.0.1; WeChat DevTools 2.02.2609250 simulator, iPhone 12/13 Pro as simulated; host Windows 11, `01c1aace`, 2026-12-01 NZDT), seen on the Mac; the tap that clears it was not run again. **Open defect, outside this criterion and outside K2 (defects seen on 2026-11-30):** on a text-only item the badge covers the first character, at both pairs. CYLTabBarController `c262d60a` was expected to fix it and is in the new pin, but the overlap remains. Cause, as **reported** by the Windows session ("Windows evidence, eighth round"; not verified on the Mac): `CYLBadgeView.anchorWidth` in CYLTabBarController's `cylbadge` is not `@Prop`; a diagnostic build with `@Prop` fixed it. The fix is not made |
| B6 | 5 | 5 | Windows | Mini program badges use `cyl-badge` for the search bar and the tags | Met on 2026-12-01 (`b565ced`, `d0a59e0`): `cyl-badge` draws the search bar item badge and a tag badge; a Mac search of the mini program finds no `cyl-tag-cloud` or `tagBadgeValue` outside Markdown; `npm run sync-example` and `npm test` on the Mac at `d0a59e0`: 189 / 189. [screenshot](assets/miniprogram-devtools-20261201-cyl-badge-search-bar-and-tag-at-d8cd98f.png) (WeChat DevTools 2.02.2609250 simulator, iPhone 12/13 Pro as simulated, base library 3.6.6, 2026-12-01, `d8cd98f`), seen on the Mac. Limits: no demo tag has a badge value, so DevTools automation set it at run time (no code changed); the tap that clears the item badge was not run in DevTools. Rechecked at `a707c1ff` / `f862e740` (`01c1aace`): `npm test` 189 / 189 (**reported**); [item badge at the new pair](assets/windows-20261201-item-badge-repin-a707c1ff-at-01c1aace.png) (Android emulator, API 37, compileSdk 35; HarmonyOS emulator Mate 70 Pro, API 21, DevEco Studio 6.0.1; WeChat DevTools 2.02.2609250 simulator, iPhone 12/13 Pro as simulated; host Windows 11, `01c1aace`, 2026-12-01 NZDT), mini program light, search bar item only; the tag badge picture was not retaken |
| **P. Pins** | **15** | **15** | | | |
| P1 | 6 | 6 | Both | Every manifest pins the CYLTabBarController commit that the pinned ClassifyMenu bundles | Met on 2026-12-01: every manifest of this repository names `a707c1ff` with ClassifyMenu `f862e740` (Android, HarmonyOS and the mini program in `01c1aace`; the React Native iOS Podfile in the commit that adds this text). `git grep -n -e e4647950 -e 5d40c0c7 -- . ':!docs' ':!CHANGELOG.md'` finds nothing. `f862e740` itself names `a707c1ff` in its `Podfile`, `android/merged/gradle.properties`, `harmony/cyltabbar/VENDORED.md`, `harmony/cylbadge/VENDORED.md`, `harmony/cylanimateditem/VENDORED.md` and the mini program's `scripts/fetch-cyltabbar.js`. 2026-12-02: the tab bar history was rewritten (no temporary tags), so `a707c1ff` and `d36c7080` can no longer be fetched; every manifest of this branch now names the head of tab bar `feat/harmony-animated-item-engines`, `09e923ae40b6` (the owner asked for it). ClassifyMenu `f862e740` still bundles `a707c1ff` until it re-bundles, so the pair was not matched until ClassifyMenu `f92e79e1` (below). 2026-12-02, later: ClassifyMenu `f92e79e1` (which names `09e923ae`, **reported** by its session) replaces `f862e740` in every manifest; the Windows platforms are not retested with it. |
| P2 | 5 | 5 | Both | One CYLTableViewPlaceHolder commit, with documented exceptions | Open since `49464b7`: iOS `3c196dd9`, Android and HarmonyOS still `a96b71e7` (`docs/instructions/dependencies.md`). Was met before that repin. The mini program stays at `f4cf978` (documented exception) **2026-11-30, Windows, to be scored by the Mac**: Android and HarmonyOS now pin `3c196dd9` too; Android 15 / 15 and 165 / 165 unit tests, HarmonyOS 57 / 57 on the emulator, light and dark screenshots (task log, fourth round). Open exception: both ports still default static template icons to the accent color (iOS: label color). Also older than the repin: HarmonyOS shows a static icon where Android plays the cactus. **Scored by the Mac, 2026-11-30 at `20290bb`**: a search of the manifests and lockfiles finds `3c196dd9` in the root, Flutter iOS and React Native iOS Podfiles and lockfiles, `gradle.properties` and `oh-package.json5`; only the mini program keeps `f4cf978` (documented exception). The row asks for one commit, so it is met. The default color difference of the two ports stays open as library work (0 points); the unit counts are **reported** | 2026-12-02, later: the pin is `97b6093b` (was `3c196dd9`; CYLTableViewPlaceHolder rewrote its history; it is an ancestor of its `master`).
| P3 | 4 | 4 | Mac | The Flutter and React Native example `Podfile.lock` files match their Podfiles | Met on 2026-12-01 with the commit that adds this text: React Native `pod install` at the new pair changed only the ClassifyMenu commit lines and the Podfile checksum in `Podfile.lock`, and the Release simulator build succeeded (Xcode 27.2; Metro run with Watchman off through a temporary config, because `watch-project` did not return). Flutter, at the tree of `732a8dcc`: `flutter build ios --simulator --debug`, which runs `pod install`, built the app and left the Flutter lock files unchanged. Before: At `75f39a67` (2026-12-01), `pod install` (React Native) and `flutter build ios --simulator --debug` (Flutter, which also runs it) left both lock files unchanged, and both apps built. `pub get` on this Mac changes unrelated entries of `pubspec.lock`; the committed file was kept |
| **V. Verification** | **25** | **25** | | | |
| V1 | 5 | 5 | Mac | iOS unit tests pass three times in a row | Met again at the tree of `cbb8093e` (2026-12-01, tab bar `a707c1ff`, ClassifyMenu `f862e740`): 163 / 163 three times in a row. Again 163 / 163 three times in a row after the focus test fix of `CYLSearchExampleSearchBarTests` (it waits for the focus; the cause of the earlier single failures). Before: Met at `ff878571`: 163 / 163 three times in a row (2026-12-01); also 162 / 162 three times at the iOS repin. Earlier: 158 / 158, also after the fix `65fb3c4` (the last run at `63218d0`). One earlier run failed `testFirstLevelPageInstallsAPushingBar` once ("the second-level bar focuses itself"); cause unknown |
| V2 | 5 | 5 | Mac | `pod lib lint` passes at the final pins | Met again at the tree of `cbb8093e` (2026-12-01): `pod lib lint` passed. Before: Met at `ff878571` (2026-12-01); must be repeated after any later repin or core change. Earlier: `49464b7` |
| V3 | 6 | 0 | Mac | A green `iOS` run on the merge commit, with its run ID | Met on 2026-12-01: run `46579307686` on `e1bded89` (unit tests, example build and analyze, example screenshots, `pod lib lint`, public API comments, shellcheck; all passed, first attempt). The merge commit does not exist yet. Commits after `e1bded89` up to the one that adds this text change documents and images only (`git diff --name-only e1bded89` lists no other file); gate G1 asks again for the commit that is merged |
| V4 | 5 | 5 | Windows | Unit tests pass on Android, HarmonyOS and the mini program | Met at the new pair (`01c1aace`), **reported** by the Windows session: app 19 / 19, `:cylsearch` 166 / 166, HarmonyOS 57 / 57, mini program 189 / 189. Before, **reported**: on 2026-12-01 app 19 / 19 and `:cylsearch` 166 / 166 at `0c5b6fc`, HarmonyOS 57 / 57 at `bd02d07`, mini program 189 / 189. Earlier, at the code of `cd6d18c` (no Android, HarmonyOS or mini program code changed up to `01aca73`): Android app 15 / 15 and `:cylsearch` 165 / 165 four runs in a row, HarmonyOS `ohosTest` 57 / 57, mini program 186 / 186. Limits: HarmonyOS ran on x86_64 without Rive and PAG. Same scope as V1 (this repository's tests): the pinned CYLTabBarController module `:cyltabbar` fails 2 of 159 (`CYLConfigurationThemesTest`, `CYLTabBarControllerTest`), so the whole Gradle command does not exit 0 |
| V5 | 4 | 4 | Both | A labeled screenshot of the default search bar on iOS, Android, HarmonyOS, mini program, Flutter and React Native | Files are committed and the label check passes. The Mac session did not review the Windows pictures; they are from different commits. Flutter and React Native are shown on Android only. At the new pair, the HarmonyOS default search bar was seen again, and the Windows session **reported** later that it launched the Flutter and React Native Android apps and saw their default search bar in light and dark ("Windows evidence, eighth round"; not reviewed on the Mac). First recheck ([picture](assets/windows-20261201-tags-searchbar-repin-a707c1ff-at-01c1aace.png): Android emulator, API 37, compileSdk 35; HarmonyOS emulator Mate 70 Pro, API 21; WeChat DevTools 2.02.2609250 simulator; host Windows 11, `01c1aace`, 2026-12-01 NZDT); the criterion does not name a pin |
| **D. API and documents** | **15** | **15** | | | |
| D1 | 7 | 7 | Mac (iOS), Windows (others) | Migration notes list every public API that is removed, renamed or changes behavior against `master` | `CHANGELOG.md`. iOS: every `master` class, protocol, enum, property and selector looked up in the built Objective-C interface; behavior compared by reading the code for the two classes kept by name. Limits: method parameter and return types, and Swift spellings except those of `CYLSearchResources` (two changed, listed), were not compared, and no old caller was ported. Other platforms are new against `master` (Windows section) |
| D2 | 4 | 4 | Mac | The known stale statements are corrected | The `alignsTitle: false` advice and the 84 / 52 attribution are marked (`478b932`). This covers the known ones only |
| D3 | 4 | 4 | Both | Every task log entry of this branch is `DONE` with evidence, or its open items are listed here | Met on 2026-11-30: every entry headed `TODO` is listed below with its open items (headings compared by script). Check again at the freeze (step 13): new entries keep arriving |
| **K. Known defects** | **10** | **10** | | | |
| K1 | 4 | 4 | Mac | A pop or dismiss during a search removes the overlay page | `CYLSearchControllerLifecycleTests` (the I1 tests) pass |
| K2 | 3 | 3 | Mac | The visual defects seen on 2026-11-30 are fixed or explained | (a) fixed on iOS at `49464b7` ([before and after](assets/ios-sim-iphone18pro-ios272-20261130-dark-placeholder-fixed-at-49464b7.png), 2026-11-30, `49464b7`). Cause: `CYLPlaceholderEmpty.json` has two dark colors, so the automatic tint skips it, and `CYLPlaceholderView` replaces the default label color with the app tint; both change in CYLTableViewPlaceHolder ([dark mode](instructions/dark-mode.md)); (b) explained, not fixed: iOS 17.5 shows black behind the first tab's search bar on every launch; the example page stays below the transparent navigation bar and nothing paints behind it (a trial background removes it); (c) explained, not fixed: on iOS 17.5 the plus title stays gray when the app launches on its tab, and turns blue when selected later; likely CYLTabBarController's selected color fallback (read in its code, reported to its session) ([both](assets/ios-sim-iphone15-ios175-20261130-two-defect-causes-at-d8d0081.png), 2026-11-30, `d8d0081`); (d) iOS 27.2: near the end of the swipe back from Discover the back button covers the first-level bar's text: explained, it is the system navigation bar's button, held in place until the transition ends ([frames](assets/ios-sim-iphone18pro-ios272-20261130-swipe-back-system-back-button-at-0eb83b6.png), 2026-11-30, `0eb83b6`). Explained is not fixed: (b), (c) and (d) still show. **Update, 2026-11-30 at `5ae281a`**: (b) is fixed by the owner's two color gradient, which now paints behind the transparent navigation bar ([iOS 17.5](assets/ios-sim-iphone15-ios175-20261130-gradient-behind-search-bar-at-5ae281a.png), 2026-11-30, `5ae281a`) |
| K3 | 3 | 3 | Mac (iOS), Windows (Android) | The React Native TypeScript change `1e21aaf` is type checked and built | `tsc` exits 0 on the Mac at `39b4ede`. At `75f39a67` the React Native iOS example builds (Release, CYLTabBarController `e4647950`, ClassifyMenu `5d40c0c7`) and launches, light and dark: [screenshot](assets/ios-sim-iphone18pro-ios272-20261201-rn-example-new-pins-at-75f39a67.png) (iOS Simulator, iPhone 18 Pro, iOS 27.2, 2026-12-01, `75f39a67`). At `e7bb672e` it failed on `CYLBadgeHosting`. Android: the release APK built and ran at `1879ef8` (below) |

Total: 13 + 15 + 19 + 15 + 7 = **69**.

## CYLBadge repin: what is adapted and what is not

| Platform | Pinned today | Badge drawing at the pin | Gap |
|:---|:---|:---|:---|
| iOS | tab bar `a707c1ff`, ClassifyMenu `f862e740`, PlaceHolder `3c196dd9` | CYLBadge only | None open on iOS: B2 and B3 are met. VoiceOver reads CYLBadge's description unless the app sets its own |
| Android, Flutter and React Native Android | same pair | CYLBadge (search bar and tags) | CYLBadge has no Android image badge: "hot" is a text badge |
| HarmonyOS | same pair | CYLBadge | The badge covers the first character of a text-only item (row B5) |
| Mini program | tab bar `a707c1ff`, ClassifyMenu `f862e740` | `cyl-badge` | None open: B6 is met (limits in its row) |

### The pin pair

- **2026-12-01: the target pair is CYLTabBarController `e4647950` with CollectionViewClassifyMenu
  `5d40c0c7740d127c406ef94366faaa54f893dba0`. Every platform has moved (`75f39a67`, `f6490bb`).** Decided with the `advisor`
  tool from the "Target" paragraph below and ClassifyMenu's "Local first, GitHub CI last" rule; the owner can overrule
  it. Checked: `5d40c0c7` contains `612249f1` and `1928ddfa`; `e4647950` contains `a2bb8681`, `b4be370c` and `56178042`;
  the mini program and HarmonyOS copies at `5d40c0c7` that come from the tab bar name `e4647950` (its
  `harmony/cylliquidglass` is an unused leftover, **reported**, and is not counted). Condition (1) rests on its session's
  report, condition (2) on its reported local run (gate G2).
- Local iOS checks of the pair here: unit tests 162 / 162 three times, `pod lib lint`, React Native and Flutter iOS
  simulator builds (neither app was launched). Unit test warnings: 11 distinct lines before and after.
- ClassifyMenu's session **reported** on 2026-12-01 that a move to a tab bar crash fix (`90e0da22`, not pushed) waits
  for its owner. If it moves, every platform may need one more repin.
- Pin tags: `e4647950` and `5d40c0c7` are on unmerged pull requests (step 12).
- History (2026-11-30): keep CYLTabBarController `e7bb672e` with CollectionViewClassifyMenu `fd5b804a`.
- ClassifyMenu's newest `feat/harmony` seen here is `c5634164`; its `Podfile` still bundles `e7bb672e`. It is not the
  target yet (**reported**: `CYLTag.badgeText` keeps the old image path until an iOS change lands, and its iOS CI is not
  green).
- **Target:** the first ClassifyMenu commit that (1) draws badges through CYLBadge on all four platforms, (2) has green
  iOS CI, and (3) bundles a CYLTabBarController commit at or after `a2bb8681` (branch
  `feat/harmony-animated-item-engines`; it contains `b4be370c` for B2 and the React Native iOS fix for K3). The tab bar
  pin is then exactly the commit that ClassifyMenu bundles.
- Checked 2026-11-30: ClassifyMenu `c3cc304c` bundles `a5cba35c`, which contains `b4be370c` but is two commits behind
  `a2bb8681`; its `iOS` run 46342954234 was queued (the three runs before it were cancelled). Not the target yet. Later (**reported** by
  its macOS session): a repin to `8ef055f0` (contains `a2bb8681`) is in local testing, not pushed.
- B4, 2026-11-30 (**reported** by the Windows session as its user's decision): a picture drawn as a tag icon is not
  accepted for the Android image badge; B4 waits for CYLBadge Android's image badge.
- Checked again 2026-11-30, later: run 46342954234 on `c3cc304c` passed, but that commit bundles `a5cba35c`. The branch
  head `34b6cd45` pins the tab bar at `8ef055f0`; its CI was not checked, and its macOS session reported condition (1)
  open. Not the target yet.
- **Checked 2026-11-30, late: no commit meets all three yet; the newest candidate waits for its iOS run.**
  - ClassifyMenu `7f226175`: `iOS` run 46379212617, success; it bundles `8ef055f0` (checked: contains `a2bb8681` and
    `b4be370c`), so (2) and (3) hold there. Condition (1) does not: its macOS session **reported** that HarmonyOS still
    draws `badgeText` and the dot itself until `612249f1`, and that Android needs `1928ddfa` or later (before it, a
    badge on an icon is cut off). It found no own tag badge drawing on iOS and the mini program at `7f226175`, or on any
    of the four at `3864d929` (read from code; the mini program badge not seen running).
  - The head `b886d532` contains `612249f1` and bundles `8ef055f0`; its `iOS` run 46395335526 had not finished. The runs
    of four earlier commits were cancelled by later pushes. Its session said it will not push before this run ends,
    unless its user asks.
  - B4's image badge: the Windows session **reported** no image badge API in CYLBadge Android at `8ef055f0`. How
    ClassifyMenu's newer code replaces the old image badge there was not checked.
  - The Windows session **reported** that the HarmonyOS tab icon tint fix `56178042` is not in `8ef055f0` (checked here:
    the two have diverged) and that its user asked to "sync the tab bar fix". It prepared `e4647950` (head of tab bar
    pull request 824; checked: contains `a2bb8681` and `56178042`) locally and holds it unpushed: ClassifyMenu does not
    bundle it, so pushing it would break row P1. ClassifyMenu's session said a move to it is its user's decision.
  - Later the same day: ClassifyMenu moved to `e4647950` in `5d40c0c7` (checked: it contains `612249f1`, and its
    `Podfile` pins `e4647950`). Its macOS session **reported** that its owner approved the move and that the iOS checks
    passed on the Mac. The GitHub `iOS` run of `5d40c0c7`, 46408830413, was cancelled by later pushes; the runs of the
    two newest commits seen, `7d31166a` and `f642cf5b`, were not finished. `5d40c0c7` is therefore the first commit
    seen that meets (1), as reported, and (3); (2) has no finished GitHub run. A repin to it would also bring
    `56178042` without breaking row P1.
  - Superseded on 2026-12-01 by the first item of this section.
- The plus title fix needed no repin: the cause was this example's `CYLPlusButtonAlignsTitle` false (`423375d`).

## Missing points and fix suggestions

Rewritten 2026-11-30 with the `advisor` tool's plan. The owner's list showed 39 points: K2's 3 were scored after it
(36), and P2's 5 after the Windows repin. On 2026-12-01 K3's 3 were scored and P1's 6 reopened by the iOS repin.
B2's 4 were scored later that day.
After the Windows sixth round P1, B4 and B5 were scored.
B6 was scored after its screenshot.
**No point is open** after V3's 6 were scored on 2026-12-01. The gates below the score are separate. Open outside the score: the two defects of "Windows evidence, eighth round" (HarmonyOS text item badge; mini program plus button title).
Owner request, not scored: the Android hot badge placed as on iOS (D3 row 54); it changes both library pins, so V1, V2
and V3 repeat after it.

| Gap | Rows | Points | Fix suggestion | Done when |
|:---|:---|--:|:---|:---|
| Defects explained, not fixed | K2 | 0 | Step 11 | The owner accepts or closes each |

Follow-ups outside the score: an Android image badge in CYLBadge (steps 1-2), and the HarmonyOS text item badge overlap (row B5). `3c196dd9` is now on CYLTableViewPlaceHolder's `master` (GitHub compare on 2026-12-01: `master` 66 ahead, 0 behind).
Risk: `a707c1ff` and `f862e740` come from tab bar pull request 824 and ClassifyMenu pull request 32, both open on
2026-12-01: a squash or rebase merge there would leave a pin unreachable from any branch (step 12).

## Steps

Do them in this order within each row. "Done when" is the acceptance check.

| # | Owner | Step | Done when |
|--:|:--|:---|:---|
| 1 | Windows CYLTabBarController session | Follow-up, not scored: add an image badge to CYLBadge on Android (the "hot" tag shows a text badge meanwhile) | A pushed commit that draws the "hot" image badge |
| 2 | ClassifyMenu sessions | Draw every badge through CYLBadge on iOS, Android, HarmonyOS and the mini program, including the `CYLTag.badgeText` image path | Their tests and screenshots per platform |
| 3 | ClassifyMenu sessions | Publish the target commit: step 2, a green iOS run, and a bundled CYLTabBarController at or after `a2bb8681` | Commit SHA and run ID |
| 4 | Both | Repin: done on 2026-12-01 (iOS `75f39a67`, others `f6490bb`) | One search finds no old SHA (P1) |
| 5 | Windows | B4-B6: done on 2026-12-01 (sixth round, screenshot `d0a59e0`) | Rows met |
| 6 | Mac | V3: after the last change, stop committing, push once and wait for the run. Never skip CI in a commit message ([git](instructions/git.md)) | Run ID recorded |
| 7 | Mac | V3: if a job fails, fix it and push once. If the keyboard test fails again despite its 15 s wait, the wait was not the cause: print the key window and first responder in that assertion | Green run |
| 8 | Both | Push only after the running run ends, or while all its macOS jobs are still queued: otherwise the new head shows no iOS checks | The pull request lists the head's checks |
| 9 | Mac | B2: done on 2026-12-01 (`ff878571`) | Tests pass; labeled screenshot |
| 10 | Mac | K3: done on 2026-12-01 (type check, build, launch, screenshot) | Build log and screenshot |
| 11 | Mac, CYLTabBarController session, owner | K2: (b) fixed by the gradient (`5ae281a`); (c) gray plus title on iOS 17.5: reported to that session, which has not investigated it and said it will ask its user; (d) back button during swipe back: UIKit's own, no project fix unless the owner wants a design change | Owner accepts or closes (c) and (d) |
| 12 | PlaceHolder session | (2026-12-01: `3c196dd9` is on its `master`.) Keep `3c196dd9` reachable: a pin tag, or a merge of pull request 31 that keeps the commit. If the ports' default color change lands, move all platforms once more and add a `CHANGELOG.md` line. The next pin pair has the same risk: `8ef055f0` is the head of unmerged tab bar pull request 813 (not an ancestor of pull request 824's `b611aaf2`), and ClassifyMenu's commits are on its unmerged pull request 32: ask both for pin tags. **History rewrite planned (2026-12-02):** the macOS tab bar session reports that its owner chose to rewrite CYLTabBarController history (its issue 826); nothing is rewritten or force-pushed yet, one more confirmation follows a dry run. It would change the SHAs pinned on `master` (`d36c7080`) and here (`a707c1ff`, also bundled by ClassifyMenu `f862e740` / `b2cbdc27`). Asked for kept tags or the old to new map before the force push; tab bar repins are held. Dry run (**reported**, nothing rewritten): `d36c7080` to `9337abf1`, `a707c1ff` to `919d9d27`, `30d2b6f0` to `e1bf070c`; old `a707c1ff` not fetchable after a hard cut, old `d36c7080` kept by closed pull request refs. CocoaPods clones plainly and then checks out the commit, which does not fetch those refs, so both old pins need a tag or branch until repinned (from the `cocoapods-downloader` source, not tried). 2026-12-02 final map (**reported**, the push is done, master and the 192 release tags unchanged): `a707c1ff` to `919d9d27`, `30d2b6f0` to `e1bf070c`, `d36c7080` to `9337abf1`; the old three are unreachable; a fresh plain clone checks out `09e923ae` and fails on `a707c1ff` (checked here). `origin/master` still names `d36c7080` and fails `pod install` until this pull request is merged | Tag or merge commit seen on the remote |
| 13 | Mac | Done on 2026-12-01: V1 and V2 at `ff878571` (no iOS source, test, example, Podfile, workflow or script change up to the freeze); the example build and analyze job passed locally at `9677cc6` (0 warnings in `Sources/`); D3 rows match the headings | Three passing runs, lint passes, no unlisted `TODO` |
| 14 | Mac | Freeze (lifted on 2026-12-01 for the owner's hot badge request, D3 row 54; it moves to that task's last commit): the last commit. Its `iOS` run must be green; the run ID goes in the reply and is read from the pull request's checks, not written in another commit (that commit would need a run of its own). If a hosted runner does not pick up a job, rerun the failed jobs without a push. Then ask for a review | G1 met; V3 +6, 100 / 100 |
| 15 | Owner | Accept the breaking changes (G4) and merge | Merge commit on `master` |

## Not part of the merge score: release

Merging does not publish. A release also needs, each with the owner's decision because publishing cannot be undone:

| Item | State |
|:---|:---|
| The podspec's dependencies (CYLBadge, CYLUtils, CYLAnimatedItem, CYLDeallocBlockExecutor 1.4) are on CocoaPods trunk | They are not |
| A version above the placeholder `0.1.0` and a matching tag | Not done |
| Packages for the other platforms published or declared unpublished | Not decided |
| A check on a real device per platform | Not recorded |

## Limits of this assessment

- No line by line code review of the 2249 changed files was done.
- The earlier scores in `docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md` use
  other rubrics; its 84 / 100 and 52 / 100 are that session's own estimates (see the correction there).
- V3 needs a green GitHub run on the last commit (step 14).

## Windows evidence, second round (2026-11-30)

For step 14. No score in the table above was changed by the Windows session.

| Rows | Evidence |
|:---|:---|
| B4-B6 | The pins stay. ClassifyMenu `d2250cde` has a green `iOS` run (46328449073) and bundles `e7bb672e`, but it does not meet target condition 1: Android `badgeText` still used its own `CYLBadgeDrawable` (removed later, in `a083bb56`), and by the message of the later fix `2bae64e3` the iOS classify menu showed no badge. `630058d7`, which has both, had its `iOS` run 46335609147 queued |
| B4-B6, third round | `630058d7` is still the head of `feat/harmony`; its `iOS` run 46335609147 was still queued. Read at that commit: `CYLTag.kt` and `CYLTagButton.kt` draw value and dot badges through CYLBadge (`cylBadge`) and no longer use `CYLBadgeDrawable`; they have no image badge through CYLBadge: a picture such as "hot" can only be a tag icon kept in its colors (`CYLOriginalImageDrawable`). Whether that meets "the Android image badge" of step 8 is for the macOS and ClassifyMenu sessions. The repin is step 10 (both sessions, one batch; the macOS session owns the Podfiles). Later the same day: run 46335609147 was `in_progress`, and the head had moved to `787b90b3` (`iOS` run 46342448749 pending), which pins CYLTabBarController `a5cba35c` on its platforms; whether that contains `b4be370c` (target condition 3) was not checked, and these three commits change neither `CYLTag.kt` nor `CYLTagButton.kt`; the CYLBadge copies they vendor for HarmonyOS and the mini program moved with the pin |
| D1 (outside iOS) | `git ls-tree -r --name-only origin/master -- android harmonyos CrossPlatform` prints nothing, which supports the section of `CHANGELOG.md` for the other platforms. The pending repin renames `tagBadgeValue` to `badgeValue` and `badgeColor` to badge attributes on Android: not a change against `master`, but one for anyone pinned to this branch |
| K3 (Android) | The React Native Android release APK built and ran at `1879ef8` (task log, the launch screen entry) |
| Resources | The six iOS search icon files are in the Android, HarmonyOS and mini program cores (`3170a05`); the ports do not draw them by default yet |
| V4 | At the code of `cd6d18c`: Android app 15 / 15 and `:cylsearch` 165 / 165 (four runs in a row after a test isolation fix; before it the same code failed 10 `CYLSearchViewQMUIPortTest` tests in some runs), HarmonyOS `ohosTest` 57 / 57 (API 21 x86_64 emulator, without Rive and PAG), mini program 186 / 186. The pinned dependency module `:cyltabbar` has 2 failing tests of 159. Details: task log, "the Windows rows of the merge assessment, second round" |

## Windows evidence, sixth round (2026-12-01)

For the Mac to score. The Windows session changed no score in the tables above. It moved Android, HarmonyOS, the mini
program and the Flutter and React Native Android hosts to CYLTabBarController `e4647950` with CollectionViewClassifyMenu
`5d40c0c7` (`f6490bb`).

| Rows | Evidence |
|:---|:---|
| P1 | The Windows manifests (`android/merged/gradle.properties`, `harmonyos/oh-package.json5`, the mini program `package.json`, the React Native example's `scripts/fetch-cyltabbar.sh`) name the pair |
| B4-B6, drawing | The search bar item badge goes to CYLBadge on Android (`badgeValue`, `badgeAttributes`), HarmonyOS (`CYLTagButton.badge`) and the mini program (`cyl-tag-button`, which uses `cyl-badge`). A search of the Android, HarmonyOS, Flutter, React Native and mini program sources and example pages finds no `tagBadgeValue`, own badge label, `CYLBadgeDrawable`, `cyl-tag-cloud` or own badge view. `CYLSearchBarItem.badgeColor` stays: it is the item's setting and only its value goes to CYLBadge. API removals and behavior changes: `CHANGELOG.md` |
| B4, "hot" | **Gap:** CYLBadge has no image badge on Android. By the owner's answer of this round, a tag image with a label is a CYLBadge text badge for now ("Hot" in the English example) on Android, Flutter Android and React Native Android; the picture is not shown. Whether this meets B4 is the Mac's decision. [screenshot](assets/android-emu-api37-20261201-hot-text-badge-native-flutter-rn.png) (Android emulator, Android 17 (API 37), 1080x2400, Android SDK compileSdk 35, Flutter 3.50.0, React Native 0.88.0, host Windows 11, native build `0c5b6fc`, Flutter and React Native builds `f6490bb`, 2026-12-01 NZDT) |
| B4, search bar | The first run at the pair cut off the top of the badge (the field caps the item at 36 dp); fixed in the core with a unit test (`0c5b6fc`). [screenshot](assets/android-emu-api37-20261201-item-badge-cylbadge-at-0c5b6fc.png) (Android emulator, Android 17 (API 37), 1080x2400, Android SDK compileSdk 35, host Windows 11, `0c5b6fc`, 2026-12-01 NZDT) |
| B5 | CYLBadge draws the badge and a tap clears it. **Open defect:** on an item with text only, the badge covers the first character. The Windows CYLTabBarController session **reported** that it reproduced this for a title with a badge value, that its cause is not confirmed, and that it recorded it as open in its own merge document (`c663c31c`, not read here); no fix date. [screenshot](assets/harmonyos-mate70pro-api21-20261201-item-badge-cylbadge-at-bd02d07.png) (HarmonyOS emulator Mate 70 Pro, 6.0.0.112 (API 21), DevEco Studio 6.0.1, host Windows 11, `bd02d07`, 2026-12-01 NZDT) |
| B6 | `cyl-badge` draws the search bar item badge and a tag badge. No demo tag has a badge value, so for the tag picture the value 3 was set at run time by DevTools automation (`setData`); no code was changed for it. The "HOT" picture is the tag's image, not a badge. The tap that clears the item badge was not run in DevTools (the automation selector did not reach the item). [screenshot](assets/miniprogram-devtools-20261201-cyl-badge-search-bar-and-tag-at-d8cd98f.png) (WeChat DevTools 2.02.2609250 simulator, iPhone 12/13 (Pro) 390x844, iOS 10.0.1 as simulated, base library 3.6.6, host Windows 11, `d8cd98f`, 2026-12-01 NZDT) |
| B4-B6, demo | The Android, HarmonyOS and mini program Search bar demos have a text item "Messages" with the badge 3 (`bd02d07`). It is a text item because the cores have no bell image. The Flutter and React Native demos have no badged search bar item |
| Layout | CYLBadge at this pair keeps room for the badge: an item with a badge can be wider and taller; on HarmonyOS an item without a badge grew from 20 x 36 to 32 x 40 |
| V4 | Android app 19 / 19 and `:cylsearch` 166 / 166 at `0c5b6fc`; HarmonyOS `ohosTest` 57 / 57 on the emulator (x86_64, without Rive and PAG) with the content of `bd02d07`; mini program `npm test` 189 / 189 |
| K3 (Android) and the hosts | At the content of `f6490bb`: `flutter test` 70 passed and the debug APK built; React Native `jest` 48 / 48, `tsc` exit 0 and the x86_64 debug APK built from a short path copy. Both ran on the emulator. They were not rebuilt after `0c5b6fc` |

## Windows evidence, seventh round (2026-12-01)

Pins: tab bar `a707c1ff`, ClassifyMenu `f862e740` (the iOS pair), commit `01c1aace`. No score is changed here.

| Check | Result (local runs, host Windows 11) |
|:---|:---|
| P1 manifests | `android/merged/gradle.properties`, `harmonyos/oh-package.json5` and the mini program `package.json` name the pair; the React Native `scripts/fetch-cyltabbar.sh` reads it and checked out `a707c1ff` |
| Android | `:app` 19 / 19 and `:cylsearch` 166 / 166 unit tests, `:app:assembleDebug`; the checkouts were at `a707c1ff6` and `f862e7407` |
| Flutter | plugin 70 / 70, example 13 / 13, `flutter build apk --debug`; pub resolved `flutter_cyltabbar` at `a707c1ff` and the included `android/merged` used the same pair (no mixed versions). The APK was not launched |
| React Native | `tsc` ok, jest 48 / 48, Android `:app:assembleDebug` (x86_64) from a short-path copy with the same pair. The APK was not launched |
| HarmonyOS | clean build in the ASCII mirror after refreshing its manifest and `vendor`; `ohosTest` 57 / 57 on the emulator (x86_64, without Rive and PAG) |
| Mini program | `sync-example` from the pins, `npm test` 189 / 189; two pages seen in DevTools |
| B4-B6 | Search bar demo, text item with the badge 3: at the top trailing corner on Android (light, dark) and the mini program (light). **HarmonyOS: still over the first character** |
| V5 | Default search bar seen on HarmonyOS only (Discover tab); Flutter and React Native pictures not taken again |
| Tags | Android Liquid Glass tags readable in light and dark; HarmonyOS glass and flat, mini program Discover, light only. No pixel comparison with the old pins |

- [Item badge](assets/windows-20261201-item-badge-repin-a707c1ff-at-01c1aace.png): Android emulator (Android 17, API 37, Android SDK compileSdk 35), HarmonyOS emulator Mate 70 Pro (API 21, DevEco Studio 6.0.1), WeChat DevTools 2.02.2609250 simulator (iPhone 12/13 (Pro), iOS 10.0.1 as simulated, base library 3.6.6), host Windows 11, `01c1aace`, 2026-12-01 NZDT.
- [Tags and default search bar](assets/windows-20261201-tags-searchbar-repin-a707c1ff-at-01c1aace.png): Android emulator (Android 17, API 37, Android SDK compileSdk 35), HarmonyOS emulator Mate 70 Pro (API 21, DevEco Studio 6.0.1), WeChat DevTools 2.02.2609250 simulator (iPhone 12/13 (Pro), iOS 10.0.1 as simulated, base library 3.6.6), host Windows 11, `01c1aace`, 2026-12-01 NZDT.
- HarmonyOS badge: the pin now holds tab bar `c262d60a`, which changes `CYLAnimatedItemView`'s title badge and
  `CYLBadgeView`'s own size. The search bar item is placed by ClassifyMenu's `CYLTagButton.ets` (`layOutBadge`), which
  that commit does not touch; this repository's `badgePositionAdjustment` is not set by the demo. The cause is not
  verified; nothing was changed in the vendored copies.

## Windows evidence, eighth round (2026-12-01)

Same pair as the seventh round. Old means the pair before it (tab bar `e4647950`, ClassifyMenu `5d40c0c7`; Android and
HarmonyOS built from an export of `f43b7662`, the mini program with the old libraries synced into the same example).
New means the builds of the `01c1aace` code. No score is changed here.

| Check | Result |
|:---|:---|
| V5 | Flutter and React Native Android apps launched on the emulator; the default search bar seen in light and dark |
| Tags, Android | Examples tab and search bar page, light and dark: 0 differing pixels below the status bar, with a limit of 0 |
| Tags, HarmonyOS | Examples tab light and dark, search bar page dark: 0 pixels differ by more than 8 per channel (JPEG captures, waves still). Control: old light against old dark, 98.41 % |
| Tags, mini program | Examples tab, light: 0 differing pixels (limit 8) in the tag card and in the search field. Elsewhere the moving waves and the plus title below. Two captures of the same build differ more (3.57 %) than old and new (0.74 %) |
| Not compared | Flutter and React Native tags against the old pins; iOS |
| Mini program dark | **No system theme switch was found in the CLI.** Seen with dark forced in code: every `prefers-color-scheme` query always on and every `theme === 'dark'` test true, in the example and the synced libraries, restored afterwards (file hashes and `git status`). Search field, tags, tab bar and search bar page turned dark. Forcing the CSS alone gave a half light page |
| B5, HarmonyOS | **Still open; cause found.** `CYLBadgeView.anchorWidth` (tab bar's `cylbadge`) is a plain member, so the badge keeps the width it was created with (the room inside the title while the title width was still 0) when ClassifyMenu's `CYLTagButton` passes the measured width later. With `@Prop` on that line in the build mirror only, the badge moved from `[662,318][727,384]` to `[780,318][846,384]`, the title's top trailing corner. The old pair puts it at the same wrong place, so the repin did not cause it. Update: the fix is pushed to the tab bar as `d6e06b78` (head `30d2b6f0`, **reported** `ohosTest` 84 / 84); not pinned here yet |
| **New: mini program plus title** | With `a707c1ff` the title under the plus button sits lower than the other tab titles (about 8 px in the 324 px wide capture); with the old pin it was level. The seventh round missed it. The pinned `cyl-tab-bar` wraps the title in a new `.cyl-plus-title-box`. With `.cyl-plus-title-box > .cyl-title { display: block; }` added to the ignored copy, the title strip showed 0 differing pixels against the old capture |

Both fixes belong in CYLTabBarController; the branches read on 2026-12-01 (`feat/harmony-animated-item-engines` at
`4b33e64d`) still have both lines. This session may only read that repository. A fix there needs a new tab bar commit,
which ClassifyMenu must bundle before this repository can move its pins. Nothing was changed in a sub-repository or
committed in a vendored copy.

- [Flutter and React Native search bar](assets/windows-20261201-flutter-rn-searchbar-repin-at-01c1aace.png): Android emulator (Android 17, API 37, Android SDK compileSdk 35), host Windows 11, new = `01c1aace` code, 2026-12-01 NZDT.
- [Android old and new pins](assets/windows-20261201-android-old-vs-new-pins-01c1aace.png): Android emulator (Android 17, API 37, Android SDK compileSdk 35), host Windows 11, new = `01c1aace` code, 2026-12-01 NZDT, old = `f43b7662`.
- [HarmonyOS old and new pins](assets/windows-20261201-harmonyos-old-vs-new-pins-01c1aace.png): HarmonyOS emulator Mate 70 Pro (API 21, DevEco Studio 6.0.1), host Windows 11, new = `01c1aace` code, 2026-12-01 NZDT, old = `f43b7662`.
- [HarmonyOS badge diagnostic](assets/windows-20261201-harmonyos-badge-probe-01c1aace.png): HarmonyOS emulator Mate 70 Pro (API 21, DevEco Studio 6.0.1), host Windows 11, new = `01c1aace` code, 2026-12-01 NZDT.
- [Mini program plus title](assets/windows-20261201-miniprogram-plus-title-01c1aace.png): WeChat DevTools 2.02.2609250 simulator (iPhone 12/13 (Pro), iOS 10.0.1 as simulated, base library 3.6.6), host Windows 11, new = `01c1aace` code, 2026-12-01 NZDT, old = `f43b7662`.
- [Mini program, dark forced in code](assets/windows-20261201-miniprogram-forced-dark-01c1aace.png): WeChat DevTools 2.02.2609250 simulator (iPhone 12/13 (Pro), iOS 10.0.1 as simulated, base library 3.6.6), host Windows 11, new = `01c1aace` code, 2026-12-01 NZDT.

## Task log entries still headed TODO (row D3)

What each entry of [task-log.md](task-log.md) still leaves open. Column 3 is the entry's last status line (an
excerpt; rows 29 to 31 were rewritten). Column 4 was written on 2026-11-30 from the whole entry or from all of its
`TODO` lines. It states **what the entry records, not the state of the code today**, except where it cites a later
commit or run (rows 5, 8, 23, 26 and 28 to 31). Rows 39 to 44 were added later on 2026-11-30. Nine entries whose status already said done with nothing left open
were headed `DONE` on 2026-11-30, and row 29 later the same day.

| # | Entry | State written in the entry | Open items it marks |
|--:|:---|:---|:---|
| 1 | (2026-11-21): fix every open TODO in docs/ | Status (2026-11-21, end of session): score 85/100, a pass. Done: | Mini program back gesture on a non-tab page with `<cyl-search>` (7 points, needs a real tap); macOS: the iOS raised plus button, Swift migration steps 2 to 4, Flutter and React Native iOS tag drag, iOS More tab check; the owner's phone: keyboard placeholder, tab switch retest; Maven coordinates of the placeholder's Android modules |
| 2 | (2026-11-22): the open items of the QMUI search port (iOS versions, launch view refresh, other platforms) | Status (2026-11-22): DONE, 90/100. iOS: 123 → 185 tests green on 17.5, 26.5 and 27.2 (fixes `f94d2c4`, `15a5876`; iOS 15 / 16 cannot run on this host). Launch view … | iOS 15 and 16, 18 to 25 not verified; mini program device test; dark mode and large type screenshots |
| 3 | (2026-11-22): merge the QMUI search components with ours (one implementation each) | Status (2026-11-22): phases 0–5b DONE (`faf68da` … `4f8e22f`, logs in `docs/qmui-search-controller.md`): iOS merge 88/100 (185 tests green on 17.5 / 26.5 / 27.2), … | Phase 6 in CollectionViewClassifyMenu (69 x 29 minimum tag size, Android tag border clip, the owner's decision on a fold control when the tags fit); mini program device test |
| 4 | (2026-11-22): Rive and PAG tests that need arm64: plan 1 (x86_64 builds in cylanimateditem), else plan 2 (macOS) | Status: rule written (`AGENTS.md`, `instructions.md`, `cyl-harmonyos-setup`, `cyl-verify`); plan 1 sent to the CYLTabBarController session (2026-11-22). Score 60/100. | Neither Rive and PAG playing on the x86_64 emulator (plan 1) nor the arm64 result (plan 2) is recorded |
| 5 | (2026-11-22): tags as the default suggestion style, folded, with the trailing fold tag | Status (2026-11-22, DONE except the TODOs): score 94/100 (after the review: iOS blur fixed, header fixed, three iOS sims, React Native jest). Defaults changed on iOS, … | Mini program device test; the Android 5 px cut of the first and last tag row (ClassifyMenu). The HarmonyOS `CYLSearchUI` rerun it asks for: the 57 / 57 HarmonyOS run of `cd6d18c` includes all 10 `CYLSearchUI` tests |
| 6 | (2026-11-22): move the CYLTableViewPlaceHolder pin past its Swift rename | Status: TODO (after the merge refactor phases). | No closing record. The placeholder pins moved later (`a96b71e7`, mini program `f4cf978`); whether they contain the rename `0c8961f`, and the call sites, were not checked |
| 7 | (2026-11-23): animation players from CYLTabBarController's CYLAnimatedItemView, not the example | Status: DONE for HarmonyOS (6d3f2a8, 2026-11-23); see "HarmonyOS example plays through CYLTabBarController's engine views (PR #824), own players deleted". Not scored 100 … | Only SVGA was seen playing on HarmonyOS; the example has no Lottie, PAG, Rive or GIF asset |
| 8 | (2026-11-23): one shared Rive engine: cylanimateditemrive from CYLTabBarController | Status: DONE (2026-11-23), score 100/100 for the HarmonyOS part (the other platforms are surveyed only, as asked). | A Rive file playing and the motion of Lottie, PAG, GIF and SVGA not verified. The 7 failing UI tests it names: the 57 / 57 HarmonyOS run of `cd6d18c` includes all 10 `CYLSearchUI` tests |
| 9 | (2026-11-23): switch to the shared animation engines of CYLTabBarController PR #824 | No status line | Mini program: no engine component of its own, PAG and Rive bind the placeholder; the entry assigns iOS to the macOS session and names no Android emulator run |
| 10 | (2026-11-23): iOS check of the animated-item changes (board rows 38 to 42), tasks A to E | Status: PARTLY DONE (2026-11-24), score 85 of 100. | Marked `TODO (15 points)`: move the pins to the newest PR 824 commit, local analyze, no-reload check, `CYLTagButton` speed test. The entry "tasks claimed from other sessions' messages" records the last three as done; pins were moved again later |
| 11 | (2026-11-24): move the Discover page's layout into the core components, so Flutter and React Native need almost no … | No status line | A plan only: no status or result recorded |
| 12 | (2026-11-24): the "Discover" section header and its refresh button move into the core (icon first, the default) | No status line | A plan only: no status or result recorded |
| 13 | (2026-11-24, chen-yilong-a4, Windows): hand-over to the macOS sessions: points missing from 100 and open TODOs | Status: DONE (2026-11-24), 100/100: listed and pushed. The items above stay open. | Lottie, PAG, Rive and GIF on screen; macOS: iOS suite at the moved pins, board rows 38 to 42, `pod install`, placeholder pin; the owner: approval of removing the x86_64 debug guard (not seen), mini program back arrow, phone tab switch, keyboard placeholder |
| 14 | (2026-11-24, `feat/harmonyos-parity`, chenyilong-3e): all-platform interface score, advisor review, Sonnet implements, … | No status line | Marked "TODO rows by class" for HarmonyOS and the mini program; the parity entries of 2026-11-27 and 2026-11-29 record later tables |
| 15 | (2026-11-24, `feat/harmonyos-parity`, chenyilong-3e): tasks claimed from other sessions' messages | No status line | Scored 90: the iOS suite was not rerun after four warning fixes; Liquid Glass nearly invisible on React Native and Flutter iOS (sent to the iOS owner) |
| 16 | (2026-11-25, `feat/harmonyos-parity`, chenyilong-3e): Liquid Glass tags and the search bar lose their color, border and … | Status: TODO. | Judged from the end of each batch request marked `TODO`: each records a result (a camera touch area found failing is fixed in the next one). Left as notes there: a glass board on the grid waits for the owner; Flutter labels dim on the dark gradient; the Flutter "Search bar" tab's plus button did not respond in one run (cause unknown). The entry's own status is `TODO` (glass tags and bar tint on Android and Flutter Android): no closing record |
| 17 | (2026-11-26): one search bar component for the navigation bar's field (Discover look in the core) | No status line | A finding and a plan only: no result recorded |
| 18 | (2026-11-26): no system search bar on any platform; the navigation field preset on every platform | Status: rules written; platform work below in this entry as it lands. | HarmonyOS build and emulator run and WeChat DevTools rendering marked not verified there; later entries record HarmonyOS builds and DevTools screenshots, not these screens one by one |
| 19 | (2026-11-26): CYLSearchBarView focuses its field whenever it appears (viewDidAppear-like), through … | Status: spec sent to the Dealloc session; iOS side in progress. | Status "iOS side in progress": focus after return from the background, the CYLDeallocBlockExecutor events on the other platforms (deferred), no device, emulator or DevTools run of the behavior |
| 20 | (2026-11-26): first-level search bar as the whole bar in the navigation bar, back button in and out (Android core, … | No status line | No device or emulator run of the back button transition; the Flutter route back gesture does not drive the bar; React Native hardware back skips the reverse animation |
| 21 | (2026-11-27, `feat/harmonyos-parity`, Mac iOS session): one pin pair on every platform, and the RN iOS build of `goBack` | Status: waiting for the ClassifyMenu SHA. | Status "waiting for the ClassifyMenu SHA" (one pin pair is in place since, row P1); the React Native iOS Debug link failure, not investigated |
| 22 | (2026-11-27, `feat/harmonyos-parity`, Windows session): first-level bar not full width on Android; parity scores to 100 | Status: started 2026-11-27. | The reverse Android-to-iOS parity table (31 `TODO` rows when last generated, macOS); no device runs |
| 23 | (2026-11-29, `feat/harmonyos-parity`, Windows session): the open parity items, then the Flutter and React Native rows | Status: PARTLY (2026-11-29). The 60 bar is met; 100 is not: the Flutter table is at 78 and React Native at 73. | Open parity rows, then the reverse tables; the macOS list; READMEs. The failing `CYLSearchViewQMUIPortTest` it names was fixed in the test class (`cd6d18c`). Update 2026-11-30: later entries closed the forward rows (`129c0b6`, `a45f119`: both tables 100, many rows Android only) and filled the reverse tables to 99 (`9dca319`, row 48) |
| 24 | (2026-11-29, `feat/harmonyos-parity`, Windows session): the open `CYLSearchBarView` and `CYLSearchBarAppearance` rows | Status: DONE (2026-11-29). | Status `DONE`; the entry says nothing was run on a device or emulator |
| 25 | (2026-11-29, `feat/harmonyos-parity`, Windows session): the remaining Flutter and React Native rows | Status: PARTLY (2026-11-29). Acceptance 60 is met; 100 is not: 7 rows are open in each table. | Scored 60 bar only: 7 rows open in each of the Flutter and React Native tables. Update 2026-11-30: the 7 rows are filled, Android only (`129c0b6`, `a45f119`); the reverse tables are row 48 |
| 26 | (2026-11-29): repin CYLTabBarController `e7bb672`; badges only through CYLBadge | Status: started. | The iOS CYLBadge gaps closed on 2026-12-01 (`ff878571`, row B2). Open: the badge work and pin notes of the ports (B4-B6); the mini program screenshot script did not launch DevTools; the check of React Native `fieldShadowOpacity` is not recorded; an owner question on the plus button title color in the React Native example. Its placeholder badge item is covered by pin `a96b71e7` (row B1); its screenshot items were not matched one by one with later pictures |
| 27 | (2026-11-30): the Windows rows of the merge assessment, second round | Status: started. | B4-B6; the ports' default magnifier and camera |
| 28 | (2026-11-30): one launch screen with the 2016 image on every platform, never blank | Status (2026-11-30): score 80: acceptance 60 met, 100 not (iOS is neither built nor seen). | iOS at `f209be5`: seen in light and dark on the root and Flutter examples; the React Native storyboard compiles, not seen (K3) |
| 29 | (2026-11-30): the same launch screen as iOS, and the Windows rows of the merge assessment | Headed `DONE` on 2026-11-30: replaced by row 28; the work it names was done later | None: React Native Android and HarmonyOS builds and the launch sheets (`1879ef8`), HarmonyOS unit tests (`cd6d18c`), the D3 list (`f9b0697`) |
| 30 | (2026-11-30): a `resources` tag for resource files, and one pass over every core | Acceptance 60 met, score 65; the magnifier and camera files are in the three cores (`3170a05`) | TODO: make them the default icons of the ports; HarmonyOS `imageNamed` does not return the images it ships |
| 31 | (2026-11-30): the same search bar icon files on every platform | Files copied (`3170a05`); the ports still draw their own | TODO: make the files the default icons, with screenshots |
| 32 | (2026-11-30): one default look for CYLSearchBarView (the Discover bar), one search affordance, iOS CI | Status update (2026-11-30, Windows session): Android and HarmonyOS compile (at `cf485ea` and again after the repin), as do the React Native and Flutter Android hosts. … | Marked `TODO`: rerun `pod lib lint` at that pin (a later entry records a passing lint at `fd5b804a`) |
| 33 | (2026-11-23): the open items of "Remaining TODO" in docs/qmui-search-controller.md, score to 100 | Status: #6 passed CI (6/6 jobs, run 43112176663) and was merged into `feat/search-bar-view` (merge commit `51a0e39`). #5 is merged too (`gh pr view` 2026-11-29: #6 … | Whether the two lost points (69 pt tag width and tag tap; automated E21 trigger), iOS 18 and the iOS 17.5 touch check were earned is not recorded; PR 6 was merged |
| 34 | (2026-11-29): merge PR #11 first, then bring PR #18 up to date | Status (checked 2026-11-29): #11 is mergeable with `master` (clean); its iOS run on `4998019` was still pending. A trial merge of this branch onto … | After PR 11 is merged: merge `master` into the PR 18 branch and resolve four files |
| 35 | (2026-11-29): merge PR #11 (go-ahead given) | Status: started. | PR 11 is not merged (this assessment) |
| 36 | (2026-11-29): retest the read-scope hooks | Status: done; the hooks were not changed (SHA-1 prefixes `a03785dc` `file_scope.py`, `be036463` `instructions_hook.py`). | The hook retest is done. A note added under it: the search bar item badge not seen on screen on iOS; dark mode, the bar inside `CYLSearchView`, CI, Flutter and React Native iOS builds |
| 37 | (2026-11-30): follow the advisor's fix steps until the merge score is 100 | Status: in progress. Baseline 41 / 100 (`ef0bfa5`); the document lists each open row and its owner. | Score 100 not reached: the open rows above |
| 38 | (2026-11-30): tint the placeholder in dark mode, a dark mode tag, and the merge score's missing points | Status: started. | Pin the fixed placeholder file when its owner ships it and take the screenshot again; the open rows above |
| 39 | (2026-11-30): fix the CI errors and watch CI for an hour | Status: started (Windows session). | The watch runs until about 17:05 NZDT; no result recorded yet |
| 40 | (2026-11-30): the Windows rows of the merge assessment, third round | Status (2026-11-30): score 65: acceptance 60 met, 100 not (B4-B6). | B4-B6; no build, emulator or DevTools run in that round |
| 41 | (2026-11-30): fix the overlay placeholder that is invisible in dark mode | Status: DONE on iOS (`49464b7`). | Android and HarmonyOS keep `a96b71e7` (Windows) |
| 42 | (2026-11-30): the Discover camera icon, the iOS launch screens, and the placeholder's default colors | Status: DONE on iOS (`49464b7`). | The React Native launch screen not seen (K3); the fixed gray of the line icons (that library's owner) |
| 43 | (2026-11-30): write how the Discover demo is entered into the example-demos tag | Status: DONE (documents). | Owner: remove or keep the extra "Discover" row; two animation defects (K2(d) and no in-place width change) not fixed |
| 44 | (2026-11-30): restore the pull request's CI checks and keep closing the merge score's missing points | Status: in progress. | A green `iOS` run (V3); B2, B4-B6, K2, K3; the owner's acceptance for G4 |
| 45 | (2026-11-30): close the merge score's remaining defect row (K2) | Status: in progress. | A green iOS run (V3); the owner's OK for the (b) example fix; the (c) fix upstream |
| 46 | (2026-11-30): fix steps for the missing points, and Liquid Glass first examples with a two color gradient | Status (2026-11-30): iOS done and the steps written (this document). | The Windows platforms' ports of rules 11-13; Flutter and React Native iOS |
| 47 | (2026-11-30): moving wave gradient; the owner's light and dark backgrounds | Status (2026-11-30): iOS done. | Rules 11-14 on the other platforms; Reduce Motion on a device; a faint shade step on iOS 17.5 in dark mode |
| 48 | (2026-11-30): the open rows of the Flutter and React Native reverse tables | Status: PARTLY: 60 met, 100 not. | 2 open rows in each reverse table: members the iOS code lacks (handoff section 8) |
| 49 | (2026-11-30): the Windows rows of the merge assessment, fourth round | Status: P2 part done, 90 / 100 (2026-11-30). Not marked DONE: B4-B6 have no target yet. | B4-B6 (waiting for an image badge in CYLBadge Android); the two ports' default color of static template icons (CYLTableViewPlaceHolder's); HarmonyOS shows a static icon for an empty cache where Android plays the cactus |
| 50 | (2026-11-30): the Windows rows of the merge assessment, fifth round, with the example look ports | Status: started. | No result recorded when this row was written: B4-B6, and example rules 11-13 on the Windows platforms |
| 51 | (2026-11-30): merge readiness, recheck the pin target and the gates | Status: PARTLY (2026-12-01): every platform repinned, B6 met, 94 / 100. | V3 |
| 52 | (2026-11-30): sync the tab bar fix to the Windows platforms | Status: pins built and tested locally, not pushed; 60 / 100. | The Windows manifests' move to the pair (row P1); the tab bar on screen on Android, Flutter and React Native; CI |
| 53 | (2026-12-01): the Windows rows of the merge assessment, sixth round, move to the new pin pair | Status (2026-12-01): PARTLY, 92 / 100. | The HarmonyOS text item badge position (upstream; row B5); a green iOS run (V3); follow-up outside the score: the Android image badge |
| 54 | (2026-12-01): hot tag badge on Android, trailing and vertically centered, like iOS | Status (2026-12-01): started; inline badge pushed in ClassifyMenu (`2257521b`), not pinned here; text weight, corner radius and a Flutter / React Native key missing. | CYLBadge placement; ClassifyMenu tag button; Android example; repin; comparison; V3 |
| 55 | (2026-12-01): bring the Windows repin from 90 to 100 | Status (2026-12-01): PARTLY, 80 / 100. | HarmonyOS text item badge position (row B5, cause found, upstream); mini program plus title (upstream); mini program dark under a real theme switch; Flutter and React Native tags not compared with the old pins |
