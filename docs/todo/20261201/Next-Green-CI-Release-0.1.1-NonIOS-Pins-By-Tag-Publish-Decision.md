# Handover: next, get a green CI and release 0.1.1, then move the non-iOS pins to release tags and decide what to publish

Written 2026-12-04 (week 1 of December 2026) by the Windows session. State read from GitHub and `origin/*` at that time.
This folder holds **one file only**: later notes are appended at the end of this file.

## 1. What you do next, in this order

| # | Task | Done when |
|--:|:---|:---|
| 1 | Get pull request [#25](https://github.com/ChenYilong/CYLSearchViewController/pull/25) green on its head (`af51a407` at the time of writing, four macOS jobs pending), then merge it (owner's go-ahead) | Every job green; PR merged |
| 2 | Release 0.1.1 from `master` with `scripts/release.sh`, including the `-Swift` mirror | The checks in [Release.md](../../Release.md), section "0.1.1", all pass |
| 3 | When the tab bar's `1.100.x` round is announced, move Android, HarmonyOS, mini program and Flutter from commit `09e923ae` to the release tag; rebuild and retest all | One tab bar version in every manifest (merge row P1) |
| 4 | SVGA and PAG under SwiftPM (tab bar mirror `1.100.3`) and the Flutter example (`flutter_cyltabbar`) | [Swift-Package-Manager.md](../../Swift-Package-Manager.md) parity score 100 |
| 5 | Ask the owner whether the non-iOS packages are published or declared unpublished | A written decision |

Read first: [AGENTS.md](../../../AGENTS.md), [behavioral.md](../../instructions/behavioral.md), [git.md](../../instructions/git.md) (in full before any git operation).

## 2. Progress score against release standard (advisor model, a judgment and not a measurement)

**Total: 53 / 100.** For an iOS-only SwiftPM release (R1 to R4 and R8): about 65 / 100. This does not replace or change the
scores in other documents.

| # | Criterion | Points | Now | Missing points |
|:--|:---|--:|--:|:---|
| R1 | iOS installable by version (mirror tag, cold resolve, README snippet) | 15 | 13 | 2: SPM rows 3c, 4c, 5a |
| R2 | CI green on the `master` head and on the release pull request | 10 | 4 | 6: `master` iOS run not green; macOS jobs of #25 pending; SonarCloud project import (owner) |
| R3 | Release shipped, next one unblocked | 10 | 6 | 4: 0.1.1 waits on #25; release script unproven on `master`; CocoaPods trunk blocked |
| R4 | iOS quality | 15 | 10 | 5: bugs I4 and I5; iOS 15, 16 and 18 to 25 unverified; no real-device touch run |
| R5 | One dependency set, by release tag, on all platforms | 10 | 3 | 7: non-iOS on commit `09e923ae`, iOS on mirror `1.100.2`; the rule says by tag |
| R6 | Non-iOS shippable (published or declared unpublished) | 15 | 4 | 11: builds and tests pass, nothing published, no decision |
| R7 | Cross-platform parity and defects | 15 | 9 | 6: dark-mode gaps, missing device checks, the bug list in section 6, two TODO rows in each reverse table |
| R8 | Documents (CHANGELOG, migration, README) | 5 | 3 | 2: README lacks the new API (needs owner approval); CHANGELOG tab bar range unwritten |
| R9 | Device evidence per platform | 5 | 1 | 4: emulator and simulator only |

Other scores, each with its own rubric:

| Score | Value | Source |
|:---|:---|:---|
| Merge assessment of PR #11 (merged anyway on the owner's order) | 88 / 100; gates G1, G2, G4 recorded open | [merge-readiness](../../merge-readiness-feat-harmonyos-parity.md) |
| SwiftPM slimming | 92 / 100 | [Swift-Package-Manager.md](../../Swift-Package-Manager.md) |
| SwiftPM feature parity | 90 / 100 (CI run [47249119054](https://github.com/ChenYilong/CYLSearchViewController/actions/runs/47249119054) on `1ddaa2b6`) | same, "Round 2" |
| Windows repin task | 80 / 100 recorded; later retests are in the log | [task-log.md](../../task-log.md), "bring the Windows repin" |

## 3. Open branches

"Open" = exists on GitHub today. Percentages are this handover's estimate of the work the branch was made for.

| Branch | Progress | TODO |
|:---|:---|:---|
| https://github.com/ChenYilong/CYLSearchViewController/tree/feat/example-spm | 90% (PR #25, the active one) | Green CI on the head; SVGA (tab bar `1.100.3`); Flutter example; merge; release 0.1.1 |
| https://github.com/ChenYilong/CYLSearchViewController/tree/docs/handover-20261201 | This document ([PR #26](https://github.com/ChenYilong/CYLSearchViewController/pull/26)) | Merge its pull request into `feat/example-spm` (or retarget to `master` after #25) |
| https://github.com/ChenYilong/CYLSearchViewController/tree/release/0.1.1 | 100% contained in `feat/example-spm` (PR #24 closed) | None; kept on the owner's order |
| https://github.com/ChenYilong/CYLSearchViewController/tree/docs/spm-score-live-proof | 100% contained in `feat/example-spm` (PR #23 closed) | None; kept |
| https://github.com/ChenYilong/CYLSearchViewController/tree/feat/harmonyos-parity | 100% merged (PR #11) | None; delete only with owner approval |
| https://github.com/ChenYilong/CYLSearchViewController/tree/fix/tabbar-mirror-1-100-2 | 100% merged (PR #22) | same |
| https://github.com/ChenYilong/CYLSearchViewController/tree/feat/readme-screenshots | 100% merged (PR #21) | same |
| https://github.com/ChenYilong/CYLSearchViewController/tree/chore/pods-by-tag | 100% merged (PR #20) | same |
| https://github.com/ChenYilong/CYLSearchViewController/tree/release/0.1.0 | 100% merged (PR #19) | same |
| https://github.com/ChenYilong/CYLSearchViewController/tree/fix/qmui-score-100 | In `master` | same |
| https://github.com/ChenYilong/CYLSearchViewController/tree/fix/i2-i5-offset | In `master` | same |
| https://github.com/ChenYilong/CYLSearchViewController/tree/fix/ios-swift-todos | In `master` | same |
| https://github.com/ChenYilong/CYLSearchViewController/tree/feat/swift-core | In `master` | same |
| https://github.com/ChenYilong/CYLSearchViewController/tree/feat/swift-core-next | In `master` | same |
| https://github.com/ChenYilong/CYLSearchViewController/tree/feat/harmonyos | In `master` | same |
| https://github.com/ChenYilong/CYLSearchViewController/tree/docs/agents-tag-format | No commit beyond `master` (PR #18 closed unmerged) | Delete only with owner approval |
| https://github.com/ChenYilong/CYLSearchViewController/tree/ci-screenshots | Not a work branch (CI screenshot output, no common history) | Keep |

Open issue: [#3](https://github.com/ChenYilong/CYLSearchViewController/issues/3) (2017, search bar overlaps the status bar). Latest release: `0.1.0`.

## 4. Pins today (as on `feat/example-spm`)

| Dependency | Android, HarmonyOS, mini program | iOS |
|:---|:---|:---|
| CYLTabBarController | `09e923ae` | SwiftPM mirror from `1.100.2`; `cyl.tabbar.ios.commit=ee8ed370` still used by the React Native iOS example |
| CollectionViewClassifyMenu | `f92e79e1` | mirror from `1.0.1` |
| CYLTableViewPlaceHolder | Android, HarmonyOS `97b6093b`; mini program `8af9bfcc` (same subject and commit time in the rewritten history) | mirror from `2.0.0` |
| CYLDeallocBlockExecutor | no direct pin (comes through the tab bar) | mirror from `1.4.0` |

Owner rules (2026-12-03): name sibling libraries by release tag, never by commit. Tags existing then: Dealloc `1.4.0`; check the others before moving.

Manifests step 3 must change (`09e923ae`): `android/merged/gradle.properties` (`cyl.tabbar.commit`), `harmonyos/oh-package.json5`,
`CrossPlatform/wechat-miniprogram-cylsearch/package.json`, `CrossPlatform/flutter_cylsearch/example/pubspec.yaml` and its `pubspec.lock`.
`cyl.tabbar.ios.commit=ee8ed370` is a second key in the same `gradle.properties`.

## 5. All open TODO items

State was taken from documents and this week's sessions. Inline `TODO` words in documents were **not** reviewed line by line, and
many `task-log.md` headings say TODO although a later status line closed them: read the status line before you start.

### 5.1 CI, release, repository

- Green iOS run on `master`: run [47195628506](https://github.com/ChenYilong/CYLSearchViewController/actions/runs/47195628506) on `a1e2ee59` shows failure because `pod lib lint` was never taken by a macOS runner (`gh run rerun 47195628506 --failed`).
- Decide whether to change the workflows so a runner queue timeout does not fail the run (owner).
- Live proof that documents-only pushes skip the macOS build steps. On documents-only PR [#26](https://github.com/ChenYilong/CYLSearchViewController/pull/26) (run [47256923276](https://github.com/ChenYilong/CYLSearchViewController/actions/runs/47256923276)) `Changes` passed but four macOS jobs were still queued for a runner: check whether their build steps were skipped; they may compete with #25.
- SonarCloud: the owner imports the project, then read and fix findings.
- Release 0.1.1; CocoaPods trunk is blocked until the dependencies are on trunk.
- HTTP/1.1 rule: no `http.version` setting in `scripts/ci-spm.sh` and `scripts/ci-checkout-dependencies.sh`.
- Accept or reject the breaking changes (gate G4); decide version and publish order for non-iOS packages.

### 5.2 iOS

- SwiftPM: rows 3c (engine animation on and off), 4c, 5a (React Native iOS still pins by commit); SVGA, PAG; Flutter example.
- Compare dark-mode screens with `master`; see Lottie, GIF and Rive animate in an SPM app.
- Flutter and React Native iOS halves of the bridges: [Mac-Flutter-RN-iOS-Bridge-Gaps.md](../20261129/Mac-Flutter-RN-iOS-Bridge-Gaps.md); `goBack` and `searchButtonImage` on React Native iOS.
- iOS 15, 16, 18 to 25 unverified; real-device touch checks; look at the active `CYLSearchController`, styles screen, collection view demo.
- QMUI port leftovers: [qmui-search-controller.md](../../qmui-search-controller.md).
- Technical debt: `CYLSearchBarView.swift` is over 3,000 lines.

### 5.3 Android, HarmonyOS, mini program, Flutter, React Native

- Android: hot tag badge inline, trailing and vertically centred like iOS. ClassifyMenu now bundles a newer tab bar; **ask the owner before editing**. Idea: `CYLMenuStyle.badgePlacement` inline in `CYLSearchDiscoverFragment.kt`; confirm against the ClassifyMenu interface first.
- Android: light "Examples" tab not captured after the last repin; "Search bar (plus)" tab is not a first-level pushing bar; predictive back not run.
- HarmonyOS: Rive and PAG need an arm64 device; edge swipe-back and real-device checks; today's dark-mode screenshot is not stored anywhere (image repository needs owner authorization).
- Mini program: dark mode under a real system theme switch; real pointer tap beside the camera; empty-results placeholder under a real keyboard; npm publish.
- Flutter, React Native: pixel comparison of tags with the earlier pins (old commits are no longer fetchable); glass cannot sample the framework-drawn gradient.
- PlaceHolder `97b6093b` / `8af9bfcc` builds were not checked on a clean machine.
- `focusesOnAppear` not verified with a real soft keyboard.
- Open parity rows: Flutter and React Native reverse tables are at 99 / 100 (2 TODO rows each); `ios-api-alignment.md` has one table at 92 / 100 (31 TODO rows).
- `scripts/release-ram.ps1`: add the newer rules of [Release-RAM.md](../../Release-RAM.md) (macOS section): apps with baidu, OneDrive, Copilot, JetBrains in the name, `llama-server`, emulator lock reset.
- Images: only in `ChenYilong/ChenYilong`, folder `CYLSearchViewController/docs/assets/`; never commit images here.

### 5.4 Recorded in the task log or earlier handover, not re-verified today

[task-log.md](https://github.com/ChenYilong/CYLSearchViewController/blob/af51a407/docs/task-log.md) entries: Rive and PAG arm64 tests; QMUI components merge; `CYL` / `cyl_` prefix code changes; tags as default suggestion style (mini program device test); shared animation engines; tag-list drag holding page scroll (55 / 100); launch screen on iOS; default icon files on the ports; resources pass; placeholder default colour and the static `Empty` icon on HarmonyOS.
[20261104 handover](../20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md), sections 6, 12, 16, with later closures in sections 13 and 18 to 22.

## 6. Bugs and defects

Closed since the 20261104 handover (do not reopen without new evidence): I1, I2 (forwarding, still no containment), I3 (iOS); I6 except React Native iOS; Flutter Discover empty box (code and unit tests, device check not confirmed); mini program `clearIconImage` / `cancelTitle` (not seen in DevTools); React Native `goBack` on Android (code).

| Bug or defect | Why not fixed | Fix plan | Approach | Documents |
|:---|:---|:---|:---|:---|
| `master` iOS run red | No macOS runner took one job | Re-run failed jobs | `gh run rerun <id> --failed`; later consider the workflow change | [CI-CD.md](../../CI-CD.md) |
| Tab bar versions differ between iOS and the rest (P1) | Waits for the `1.100.x` tag round | Move all manifests to one tag | Check ClassifyMenu bundles the same version; mini program test `package.test.js` checks it | [merge-readiness](../../merge-readiness-feat-harmonyos-parity.md) |
| SVGA and PAG missing under SwiftPM | Tab bar mirror lacks them (`1.100.3` pending) | Add traits | See SPM parity plan step 6 | [Swift-Package-Manager.md](../../Swift-Package-Manager.md) |
| CocoaPods trunk publish blocked | Dependencies not on trunk | Publish dependencies first, or stay with tags and SwiftPM | Owner decision | [Release.md](../../Release.md) |
| I4: hard-coded English in the iOS example | Not done | Localize | en, ja, zh-Hans, zh-Hant strings | [accessibility-i18n.md](../../instructions/accessibility-i18n.md) |
| I5: iOS Search tab cannot filter by typing | Page not decided (D4) | Own second-level page | Filtering results page, `pushesOnTap` off | [example-demos.md](../../instructions/example-demos.md) |
| Android hot badge placement differs from iOS | Needed ClassifyMenu support; owner approval | Implement and screenshot | Inline badge placement | [task-log.md](../../task-log.md) |
| Dark tab bar on Android, HarmonyOS, Flutter, React Native (state after the repin not re-checked) | Owner postponed it | Re-measure, then decide | Core default or per-example theme colours | Dark-Mode-Adaptation.md in CYLTabBarController |
| HarmonyOS tab icons did not tint (state not re-checked) | Waited for a repin | Re-measure | One SVG per tab, template mode | [task-log.md](../../task-log.md) |
| Flutter back gesture does not drive the bar (Android) | Route animation not wired | Wire to `setBackButtonProgress` | Measure the per-frame channel cost first | [task-log.md](../../task-log.md) |
| React Native trailing-group gaps uneven (10.3 vs 7.0 dp) | Cause unknown | Compare with the Android frame | Check Lottie scale type and divider insets | [task-log.md](../../task-log.md) |
| React Native contact tag pages white in dark; Flutter labels dim | Not investigated | Dynamic colours | Re-shoot light and dark | [task-log.md](../../task-log.md) |
| Flutter iOS plus button did not respond once (X1) | Not reproduced | Real taps | Check hit testing of the raised button | [task-log.md](../../task-log.md) |
| React Native iOS tap beside camera missed once (X3) | Not reproduced | Repeat taps | Light and dark builds | [task-log.md](../../task-log.md) |
| Liquid Glass partial on Android, Flutter, HarmonyOS, mini program (X5) | Needs ClassifyMenu work | Request upstream, then wire | Backdrop plate or sampling property | [CYLTabBarController-Integration.md](../../CYLTabBarController-Integration.md) |
| Intermittent Android `CYLSearchViewQMUIPortTest` SQLite failures | Order dependent, never baselined | Baseline, isolate | Close SQLite connections between tests | [task-log.md](../../task-log.md) |
| HarmonyOS tests need `-s timeout 40000` | Slow overlay test | Split it | - | skill `cyl-harmonyos-setup` |
| Mini program `beforeCompile` does not refresh components | Only visible in DevTools | Run `node scripts/sync-example.js` by hand | Fix or document the hook | [task-log.md](../../task-log.md) |
| Back button covers the first-level bar text near the end of swipe back | Not fixed | Reproduce | See the Discover demo entry | [task-log.md](../../task-log.md) |
| Static template placeholder icon colour differs (iOS label colour; others accent) | Owner decision | Align | Placeholder repository change | [task-log.md](../../task-log.md) |
| Issue #3: bar overlaps the status bar | Never answered | Verify and close | Run on a notch device | [search-bar-view.md](../../search-bar-view.md) |

## 7. Decisions not made (owner)

1. Merge #25 and release 0.1.1: when.
2. Publish the non-iOS packages, or declare them unpublished; CocoaPods trunk or tags only.
3. Accept the breaking changes (G4).
4. Workflow change for runner queue timeouts.
5. Keep or delete the merged branches.
6. Core default tint for static tab icons; how the tab bar follows dark mode.
7. iOS pushed pages: system back button or the bar's arrow (D1); should the trailing group be a stack view (D2); `pushesOnTap` default and which buttons push (D3).
8. Second-level page of the Search tab (D4); same example look on all platforms (D5); convert the remaining menus to tag lists (D6); Search button on Edit Remarks (D9).
9. Magnifier on the List style and Tag style tabs.
10. HarmonyOS counts `pageDepth` from 1, others from 0.
11. Rive and PAG x86_64 debug guard removal; glass board behind the Discover grid; mini program `CYLSearchController` export; `release-ram.ps1 -Apply`.

Some of these are from 2026-11-26 to 29; confirm each is still open. Decided, do not reopen: no system search bar on any platform;
auto-focus only on second-level or deeper pages; the default search button is the icon style.

## 8. Gotchas

- A red iOS run is often only a missing macOS runner: read the job annotations first.
- Pull git over HTTP/1.1. Several dependency repositories rewrote history: old commit ids cannot be fetched, and local caches hide that.
- Windows builds use short mirror folders (path length); Git ignores `android/merged/.cyl-deps`, `harmonyos/vendor`, mini program `miniprogram_npm`.
- Mini program AppID is private: set it for a run and revert.
- Never push to `master`; every branch has a pull request; commit rules in [git.md](../../instructions/git.md).

## 9. Where things are

Task log [task-log.md](../../task-log.md); rules [AGENTS.md](../../../AGENTS.md) and `docs/instructions/`; skills `.agents/skills/`;
release [Release.md](../../Release.md); images in the [image repository](https://github.com/ChenYilong/ChenYilong/tree/master/CYLSearchViewController/docs/assets).

## 10. Local-only work committed on 2026-12-04 (appended)

The Windows machine's work that was not on GitHub, saved as patches in [docs/archive/20261201](../../archive/20261201/). **None is applied to
the source**: each is older than the current code, and applying it as it is would move code backwards.

| Patch | Where it was | Content | State |
|:---|:---|:---|:---|
| [stash-android-svga-wip.patch](../../archive/20261201/stash-android-svga-wip.patch) | `stash@{0}` on `feat/harmonyos-parity` | Android example SVGA tab icons (work in progress); its note says commit `7158911` superseded it | The three `.svga` files are left out (binary attachments are not committed) |
| [backup-ios-table-93bb682.patch](../../archive/20261201/backup-ios-table-93bb682.patch) | local branch `backup/ios-table-93bb682`, commit `93bb682d` (2026-11-17) | Android to iOS API table | Not found in `master` by patch or subject |
| [worktree-cvcm-repin-flutter-pubspec-lock.patch](../../archive/20261201/worktree-cvcm-repin-flutter-pubspec-lock.patch) | uncommitted in a detached worktree at `567bfa29` (2026-11-25) | Flutter example `pubspec.lock` tab bar ref `9c8cf475` to `09bde3ca` | Obsolete: the pin is `09e923ae` now |

Not committed: the 7 commits of the local branch `backup/feat-harmonyos-parity-local` (`git cherry` finds each already in `master`);
temporary build logs; a HarmonyOS dark-mode screenshot (images go only to the image repository, which needs the owner's authorization).

- TODO: decide whether any archived patch is still wanted; if not, delete `docs/archive/20261201/`.
- TODO: Android SVGA tab icons: confirm on a device that the current code covers what the stash tried (not checked).
- TODO: compare the 2026-11-17 table with `docs/ios-api-alignment.md` before dropping it (not compared).
- TODO: the stash, the backup branches and the extra worktrees stay on the Windows machine until the owner allows removal.

## 11. Appended by the macOS session (iOS), 2026-12-04

**Your next iOS focus: get #25 green, merge it, release 0.1.1, then finish the iOS halves of the Flutter and React Native bridges.**

Links below point at `feat/example-spm`; after pull request #25 is merged, replace it with `master`.

### 11.1 Next actions

| # | Action | Who |
|--:|:---|:---|
| 1 | Wait for iOS run [47255815918](https://github.com/ChenYilong/CYLSearchViewController/actions/runs/47255815918) on `af51a407` (four macOS jobs queued when this was written) | anyone |
| 2 | Mark [#25](https://github.com/ChenYilong/CYLSearchViewController/pull/25) ready and merge it | owner |
| 3 | `scripts/release.sh 0.1.1` dry run, then `--apply`; check the GitHub Release, the `-Swift` mirror tag, a cold consumer with `exact: "0.1.1"` ([Release.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/Release.md)) | owner go-ahead |
| 4 | iOS halves of the bridges: item look keys in the Swift parser first ([bridge gaps](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261129/Mac-Flutter-RN-iOS-Bridge-Gaps.md)) | macOS |
| 5 | Triage the SonarCloud findings on `master` | macOS |

### 11.2 Advisor score against release standard (head `af51a407`): 56 / 100

A second judgment beside section 2 (53 / 100, Windows view). Neither is a measurement. Gate proposed here: R1, R3, R7, R8 full and total at least 80. **Not met.**

| # | Criterion | Points | Now | Missing points |
|:--|:---|--:|--:|:---|
| R1 | #25 head: all CI green | 15 | 10 | Run on `af51a407` not finished; last full green is [47252476727](https://github.com/ChenYilong/CYLSearchViewController/actions/runs/47252476727) on `71edd6fa` |
| R2 | SonarCloud: PR gate OK and `master` triaged | 5 | 3 | `master`: 4 bugs, 43 vulnerabilities untriaged |
| R3 | iOS core verified (163 tests, analyzer, light and dark) | 10 | 10 | none |
| R4 | SwiftPM consumers (parity 90 / 100) | 10 | 9 | SVGA, PAG, Flutter manifest and example |
| R5 | CocoaPods consumers | 10 | 6 | No CocoaPods command checks the podspec any more; parity check is text only; React Native iOS example not rebuilt since the core changes |
| R6 | Flutter and React Native iOS bridges match Android | 15 | 6 | Item look keys, about 38 option keys, events, 4 core members |
| R7 | Release pipeline proven after its edits | 10 | 4 | `release.sh` and `release.yml` changed, no dry run since; mirror publish never ran live |
| R8 | Owner steps: merge, tag, Release, mirror tag, cold consumer | 10 | 0 | All pending |
| R9 | No blocker bug; the rest recorded with a plan | 10 | 6 | No crash known; several bugs upstream or unverified |
| R10 | Documents current; other platforms published or declared unpublished | 5 | 2 | Publishing decision open |

Progress of the active branch `feat/example-spm`: 90 %. Merged branches: 100 %. `ci-screenshots`: not a work branch.

### 11.3 Corrections to the sections above

- SonarCloud: the project **is imported** (`ChenYilong_CYLSearchViewController`). The #25 gate is OK with 0 open issues; `master` has 843 issues (4 bugs, 43 vulnerabilities, 796 code smells).
- The iOS CI jobs already have `timeout-minutes`; do not reopen that item.
- Confirmed in source today: `Sources/` has no `leadingViewMargins`, `trailingAccessoryViewsMargins`, `goBack` or `listsContent`.

### 11.4 Defects found today

| ID | Bug | Why not fixed | Fix plan and approach | Where |
|:--|:---|:---|:---|:---|
| S-1 | React Native podspec names tag `v<version>`; this repository's tags have no `v` | Found while writing this handover | Use `s.version` as the tag, then check an install from the tag | `CrossPlatform/react-native-cylsearch/Cylsearch.podspec:14` |
| S-2 | Sonar bug: identical expressions on both sides of `=` | `master` baseline not triaged | Check whether the assertion is meaningful | `CYLSearchExampleTests/CYLSearchAPIFenceTests.swift:91` |
| S-3 | Sonar bug: sort without compare function | same | Pass a compare function | `android/merged/scripts/ios-alignment.mjs:135` |
| S-4 | Sonar bug: environment variable read without default (check on the #25 head, the file changed there) | same | `ENV.fetch` | `Examples/CYLSearchSPM/generate.rb` |
| S-5 | Sonar bug: page without title | same | Add `<title>` | `CrossPlatform/react-native-cylsearch/example/index.html` |
| S-6 | 43 Sonar vulnerabilities, mostly Android sample manifests (cleartext traffic, backup, exported components), missing lock files, 2 archive or path traversal findings in HarmonyOS scripts | same | Fix the two traversal findings first; then manifests and lock files; mark vendored samples excluded with a reason | [SonarCloud](https://sonarcloud.io/project/issues?id=ChenYilong_CYLSearchViewController&resolved=false&types=VULNERABILITY) |

### 11.5 Decisions the agent made (the owner may overrule)

CocoaPods podspecs kept; React Native stays on CocoaPods; Rive adds about 505 MB to the example and CI; privacy manifest added to the Flutter podspec; two manifests excluded from Sonar.

### 11.6 Waiting on other repositories

- CYLTabBarController mirror `1.100.3` (SVGA, PAG) is not published; then use `from: "1.100.3"` and add the SVGA trait.
- `flutter_cyltabbar` SwiftPM fix is not started; the Flutter example waits for it.
- Linking only `CYLAnimatedItem` registers no animation engine; the app must link the `CYLTabBarController` product.

### 11.7 All bugs recorded in the documents

Collected by a marker search plus targeted reading; **only a few rows were checked in source. Re-verify before acting**, especially entries from November. "not recorded" and "(suggested)" mean the documents give none.

| ID | Platform | Bug | Why not fixed | Fix plan | Fix idea | Doc path |
|---|---|---|---|---|---|---|
| D-B1 | HarmonyOS | Item badge covers the first character of a text-only item | Upstream CYLBadgeView.anchorWidth keeps its creation-time width; fix belongs in CYLTabBarController | New tab bar commit, ClassifyMenu bundles it, then repin | Mark anchorWidth as @Prop (verified in a build mirror) | [merge-readiness-feat-harmonyos-parity.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/merge-readiness-feat-harmonyos-parity.md) |
| D-B2 | WeChat mini program | Title under the tab bar plus button sits about 8 px lower than the others | Upstream cyl-tab-bar wrapper box; sub-repository is read-only for that session | Fix in CYLTabBarController, then repin | .cyl-plus-title-box > .cyl-title { display: block } | [merge-readiness-feat-harmonyos-parity.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/merge-readiness-feat-harmonyos-parity.md) |
| D-B3 | SwiftPM (iOS) | SVGA header and SVGA tab icons show only a placeholder under SwiftPM (differs from CocoaPods) | Tab bar mirror has no SVGA/PAG trait; mirror 1.100.3 not published | Add SVGA and PAG traits, then SVGA in the example | Repin to mirror 1.100.3 | [Swift-Package-Manager.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/Swift-Package-Manager.md); [example-demos.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/instructions/example-demos.md) |
| D-B4 | iOS 17.5 | (K2c) Plus title stays gray when the app launches on its tab | Reported to the tab bar session, not investigated | Owner accepts or closes | Fix in CYLTabBarController (suggested) | [merge-readiness-feat-harmonyos-parity.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/merge-readiness-feat-harmonyos-parity.md) |
| D-B5 | iOS | (K2d) Back button behavior during swipe back (visual defect seen 2026-11-30) | UIKit behavior | Owner accepts, or asks for a design change | No project fix unless design changes | [merge-readiness-feat-harmonyos-parity.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/merge-readiness-feat-harmonyos-parity.md) |
| D-B6 | WeChat mini program | (unverified) Empty-results placeholder may sit under the keyboard | DevTools draws no keyboard; needs a real phone | Owner checks with WeChat preview | Compare with iOS/Android position; center in the visible area | [core-todo.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/core-todo.md) |
| D-B7 | iOS example | (I4) English text hard-coded on the second-level page | Added with example rule 10 | Localize en, ja, zh-Hans, zh-Hant | Move to the example string bundle | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| D-B8 | iOS example | (I5) Search tab list can no longer be filtered by typing | Second-level page for the tab undecided (D4) | Own second-level page | Filtering results page with pushesOnTap off | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| D-B9 | iOS | (X6) GitHub issue #3 (2017): search bar overlaps the status bar | Never answered | Verify, answer, close | Run on a notched device | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| D-B10 | Flutter iOS | (X1) Raised plus button of the Search bar tab did not respond in one run | Cause unknown, seen once | Reproduce first | Check hit testing of the raised button | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| D-B11 | React Native iOS | (X3) One tap 6 pt left of the camera missed once | Not reproduced | Watch in next device pass | Repeat taps on light and dark builds | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| D-B12 | React Native / Flutter | (X2) Contact tag pages stay white in dark mode (RN); "Tags"/"My Tags" labels dim on the dark gradient (Flutter) | Not investigated | Make example pages follow dark mode | Dynamic colors, reshoot | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| D-B13 | Android, HarmonyOS, Flutter, RN | Tab bar background does not follow dark mode (RN: "Search bar" label invisible; Flutter labels unreadable) | Owner: must follow dark mode, "not today" | Implement next | Core dark default, or CYLTabBarBackgroundColor theme pair per example | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| D-B14 | Android, Flutter | (X5) Liquid Glass partial | Needs library work | Re-verify, then close or repin | Check color, border, corners on API 31+ | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| D-B15 | React Native, Flutter, HarmonyOS, mini program | Glass cannot sample the painted gradient / no backdrop sampling or backdrop-filter | ClassifyMenu library gap | Request in ClassifyMenu, then wire bridges | Backdrop plate parameter | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| D-B16 | React Native Android | Trailing-group gaps uneven (10.3 dp vs 7.0 dp) | Cause not found | Find the extra 3.3 dp | Compare camera item frame with the Android example | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| D-B17 | React Native Android | Blank band of about 150 px above the bar on the CylsearchListView search page (wrapper later compensates; core inset listener still wrong) | android/merged owned by another session | Core inset listener should use the page position in the window | Same | [qmui-search-controller.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/qmui-search-controller.md) |
| D-B18 | Android | Tag top and bottom borders clipped by 2-3 px (5 px first/last row cut) | Lives in CollectionViewClassifyMenu | Fix there, then pin | Content box must include borders | [qmui-search-controller.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/qmui-search-controller.md); [tag-view-suggestions.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/tag-view-suggestions.md) |
| D-B19 | Flutter | Flutter back gesture does not drive the bar on Android | Route animation not wired to setBackButtonProgress | Wire secondaryAnimation or keep hide-before-pop | Measure per-frame channel cost first | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| D-B20 | Flutter, RN, Android, HarmonyOS | (X4) Dragging a tag list does not hold page scrolling on every platform (55/100; partly fixed later) | Platform work left | Finish remaining platforms, HarmonyOS device run | Core holds the scroller while drag or smear is active | [CYLTabBarController-Integration.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/CYLTabBarController-Integration.md); [sub-repositories.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/sub-repositories.md) |
| D-B21 | HarmonyOS (GIF only) | selectedIndex changed from outside does not stop the old tab's GIF (found by code reading, not reproduced) | Belongs to CYLTabBarController | Fix upstream | cylOnSelectedIndexChange | [CYLTabBarController-Integration.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/CYLTabBarController-Integration.md) |
| D-B22 | iOS (CYLTabBarController) | More item draws the first overflowed tab's SVGA icon instead of the More icon | Upstream library | Report/fix upstream (suggested) | - | [CYLTabBarController-Integration.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/CYLTabBarController-Integration.md) |
| D-B23 | Mini program, HarmonyOS | Discover cloud draws the hot icon before the title (iOS draws after) | ClassifyMenu repository | Add image placement there | imagePlacement option | [animated-icon-component.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/animated-icon-component.md) |
| D-B24 | HarmonyOS | ClassifyMenu tags never animate: example does not register CYLTagAnimationBuilder (2026-11-24; re-verify) | Waits for ClassifyMenu merge | Merge engine-api-core line there | No builder hack in the example | [animated-icon-component.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/animated-icon-component.md) |
| D-B25 | HarmonyOS | imageNamed does not return the images it ships; magnifier/camera files not yet default icons in the ports | not recorded | Make files the default icons, with screenshots (suggested) | - | [merge-readiness-feat-harmonyos-parity.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/merge-readiness-feat-harmonyos-parity.md) |
| D-B26 | HarmonyOS | Tab icons do not tint (fill SVG) as of 2026-11-26; re-verify after later repins | Example not repinned at the time | Repin, one SVG per tab in template mode | CYLTabBarControllerIconRenderingMode "template" | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| D-B27 | iOS native | "Searching: ..." snack bar not seen 2 s after tap (2026-11-13; old, re-verify) | not recorded | Check whether the floating tab bar covers it (suggested) | - | [android-and-cross-platform.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/android-and-cross-platform.md) |
| D-B28 | iOS example | Switching back to light while running keeps the dark SVGA tab files | CYLTabBarController behavior | Fix upstream (suggested) | Reload on trait change | [CYLTabBarController-Integration.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/CYLTabBarController-Integration.md) |
| D-B29 | React Native iOS | onHistoryChange observes with object:nil, so another screen with the same policy fires it (as of 2026-11-22) | Store type was not public | Compare policy and name (suggested) | - | [qmui-search-controller.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/qmui-search-controller.md) |
| D-B30 | iOS 17.5 | Faint shade step in the gradient in dark mode | not recorded | Tune gradient (suggested) | - | [merge-readiness-feat-harmonyos-parity.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/merge-readiness-feat-harmonyos-parity.md) |
| D-B31 | Mini program | DevTools beforeCompile hook does not refresh synced components (stale copy) | Only observable in DevTools | Make hook run sync-example.js or fail loudly | Run it by hand meanwhile | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| D-B32 | WeChat mini program | DevTools warns "21 listeners of event ThemeChange" after many relaunches (2026-11; re-verify at the current pin) | Upstream cyl-tab-bar; not fixed here | Fix in CYLTabBarController (suggested) | Add the listener once, or confirm detach (suggested) | [miniprogram-api-alignment.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/miniprogram-api-alignment.md) |
| D-B33 | CI / release | Documents-only PR can be skipped although its merge base never passed; that head then counts as green (analysed, not tested) | Documented known limit | Track the tested merge commit (suggested) | Record the tested merge SHA (suggested) | [ci-cd.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/instructions/ci-cd.md) |

### 11.8 All TODO items and gaps in the documents

| ID | Platform | Item | Doc path |
|---|---|---|---|
| G-T1 | iOS / SwiftPM | SPM scorecard 92/100: CocoaPods side-by-side size (4c), Flutter and React Native iOS (5a; RN iOS example still pins the tab bar by commit) | [Swift-Package-Manager.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/Swift-Package-Manager.md) |
| G-T2 | iOS / SwiftPM | Podspec parity 90/100: engines 9/15 (SVGA and PAG wait for tab bar mirror 1.100.3); Flutter 6/10 (release 0.1.1 for from "0.1.1", plus the flutter_cyltabbar SwiftPM fix) | [Swift-Package-Manager.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/Swift-Package-Manager.md) |
| G-T3 | Flutter | Animated items under SwiftPM not verified (core asks for no traits) | [example-demos.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/instructions/example-demos.md) |
| G-T4 | Release | 0.1.1: CHANGELOG has the heading but the release task is still marked TODO and only tag 0.1.0 is in the checkout; verify GitHub Release, mirror push, cold consumer exact 0.1.1 | [Release.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/Release.md) |
| G-T5 | CI | Live check of the documents-only gate; mirror publish by the workflow unverified; HTTP/1.1 rule not applied to all scripts | [ci-cd.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/instructions/ci-cd.md); [Release.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/Release.md) |
| G-T6 | React Native / Flutter iOS | Bar item look keys (selectedImage, colors, badge and inset keys) not parsed by the Swift item parser (confirmed in source) | [Mac-Flutter-RN-iOS-Bridge-Gaps.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261129/Mac-Flutter-RN-iOS-Bridge-Gaps.md) |
| G-T7 | React Native / Flutter iOS | About 38-39 search bar option keys (rows marked "Android only: the iOS bridge does not read": 141 lines in the Flutter table, 160 in the React Native table), 6 events, calls/state/submit question, page settings/list/preset commands not implemented; RN iOS build of the new codegen commands not compiled | [Mac-Flutter-RN-iOS-Bridge-Gaps.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261129/Mac-Flutter-RN-iOS-Bridge-Gaps.md) |
| G-T8 | React Native / Flutter iOS | App-owned history store and CYLSearchResources bridge missing; pre-existing ignored props (RN searchButtonImage, animatesBackButton, hidesSearchBarWhenEmptyViewShowing; Flutter animatesBackButton) | [Mac-Flutter-RN-iOS-Bridge-Gaps.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261129/Mac-Flutter-RN-iOS-Bridge-Gaps.md) |
| G-T9 | iOS core | Flutter leadingViewMargins / trailingAccessoryViewsMargins, RN goBack and listsContent have no iOS member (2 TODO rows per reverse table, 99/100) | [Mac-Flutter-RN-iOS-Bridge-Gaps.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261129/Mac-Flutter-RN-iOS-Bridge-Gaps.md); [flutter-reverse-api-alignment.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/flutter-reverse-api-alignment.md); [react-native-reverse-api-alignment.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/react-native-reverse-api-alignment.md) |
| G-T10 | iOS vs Android | Reverse table: 31 Android-only APIs without iOS counterpart (96/100) | [ios-api-alignment.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/ios-api-alignment.md) |
| G-T11 | iOS | QMUI port: iOS 15, 16, 18-25 never run; dark mode and large Dynamic Type screenshots; no device check of swipe; right-to-left edge strip not mirrored | [qmui-search-controller.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/qmui-search-controller.md) |
| G-T12 | iOS | Merge follow-ups: deprecate duplicate accessory properties; CYLSearchBarAppearance fields; one store mode; Objective-C fence script and negative test; Discover page and port screens still re-implement; isActive mirrors UIKit (re-check after the 2026-11-26 rebuild) | [qmui-search-controller.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/qmui-search-controller.md) |
| G-T13 | iOS | E1-E22 rows not re-marked kept/replaced/dropped after removing the system search bar | [no-system-searchbar.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/no-system-searchbar.md) |
| G-T14 | iOS | Real-device checks: tag tap/drag hides keyboard, camera tap does not, refocus after background; trackpad scroll not covered; drag in Manage on a phone | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md); [core-todo.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/core-todo.md) |
| G-T15 | iOS | Split CYLSearchBarView.swift (over 3,000 lines) | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| G-T16 | All | No real-device check per platform before release | [merge-readiness-feat-harmonyos-parity.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/merge-readiness-feat-harmonyos-parity.md) |
| G-T17 | Android | Placeholder module has no animation (Lottie animator, JSON assets, stack view playback) | [core-todo.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/core-todo.md) |
| G-T18 | Android | Predictive-back swipe and pop animation not run on a real gesture; trailing-group device check partial; native tests, dark, large font | [qmui-search-controller.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/qmui-search-controller.md); [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| G-T19 | Android | Wrappers/examples: deprecated names; unused strings; Discover fragment copies the page; CYLSearchView lacks highlightsResultMatches / noResultsText in Flutter wrapper list (parts closed in phase 5b) | [qmui-search-controller.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/qmui-search-controller.md) |
| G-T20 | Android | "Search bar (plus)" tab not a first-level bar; Search tab bar not full width (OVERLAY action) | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| G-T21 | Android, RN, Flutter | Image badge missing in CYLBadge Android ("hot" is text); hot badge placement/weight/radius parity with iOS | [merge-readiness-feat-harmonyos-parity.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/merge-readiness-feat-harmonyos-parity.md) |
| G-T22 | React Native | QMUI: native tests; dark/large font; supportsSwipeToDismissSearch, setActive, clearHistory never exercised; accessories as React children; page component lacks scrimColor/noResultsText/swipe/setActive/events; iOS snapsHeader device check | [qmui-search-controller.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/qmui-search-controller.md) |
| G-T23 | React Native | Core: textDidChange not sent for programmatic setQuery; Android tag list needs refill after show | [qmui-search-controller.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/qmui-search-controller.md) |
| G-T24 | Flutter | No native bridge unit tests; accessories and launchViewBuilder stay Dart; dark/large type/other OS runs; Android scrim and swipe not run on device | [qmui-search-controller.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/qmui-search-controller.md) |
| G-T25 | HarmonyOS | Rive/PAG not verified (arm64 device needed); x86_64 debug guard; Lottie/PAG/Rive tab icons, real device, system light/dark switch | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md); [harmonyos-cross-platform.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/harmonyos-cross-platform.md) |
| G-T26 | HarmonyOS | CYLSearchUI suite hung, rerun; refresh button accessibility label unverified; wrapped Navigation branch unused; other locales fall back to English; Discover grid hand-built | [tag-view-suggestions.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/tag-view-suggestions.md); [animated-icon-component.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/animated-icon-component.md) |
| G-T27 | HarmonyOS | Tag-drag scroll hold: device run open; 10-suggestion fold not run (also iOS) | [sub-repositories.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/sub-repositories.md); [qmui-search-controller.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/qmui-search-controller.md) |
| G-T28 | HarmonyOS / mini program | No animated component for some paths (README note); engine/wrapper items "written, not run" | [README.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/README.md); [animated-icon-component.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/animated-icon-component.md) |
| G-T29 | Mini program | Device test of QMUI screens, tags default and merge phase (about 15 points; score 85/90 without device) | [qmui-search-controller.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/qmui-search-controller.md); [tag-view-suggestions.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/tag-view-suggestions.md) |
| G-T30 | Mini program | Publish cyl-search-miniprogram to npm (needs npm login) | [android-and-cross-platform.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/android-and-cross-platform.md) |
| G-T31 | Mini program | README lacks cyl-search-refresh-button, cyl-search-navigation-bar and search button API; subtitles empty; dark mode only seen forced; DevTools fold test needs generated components (pretest step) | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md); [animated-icon-component.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/animated-icon-component.md); [merge-readiness-feat-harmonyos-parity.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/merge-readiness-feat-harmonyos-parity.md); [qmui-search-controller.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/qmui-search-controller.md) |
| G-T32 | Android, HarmonyOS, mini program examples | Animation demo rule table: TODO rows for all three (later static work exists; build/test and re-mark) | [animated-icon-component.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/animated-icon-component.md) |
| G-T33 | All | Item animationLoops/speed/restart and Rive contract changes written statically, awaiting build/test (rows 39-42) | [animated-icon-component.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/animated-icon-component.md); [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| G-T34 | All | Animations on screen (Lottie, PAG, Rive, GIF) and other 2026-11-24 hand-over items | [merge-readiness-feat-harmonyos-parity.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/merge-readiness-feat-harmonyos-parity.md) |
| G-T35 | Mini program | Phone retests: one selected tab after a quick switch (95/100); editing bar focuses on every rename | [CYLTabBarController-Integration.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/CYLTabBarController-Integration.md); [core-todo.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/core-todo.md) |
| G-T36 | Flutter | Discover tab root fix (unit-tested): device screenshot light and dark missing | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| G-T37 | Docs | README describes the removed UISearchController page and lacks new APIs; instructions files and ios-api-alignment need the same pass (owner approval needed for README) | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| G-T38 | Docs | Task-log entries still headed TODO without result (Discover layout/header into core, etc.): re-verify | [merge-readiness-feat-harmonyos-parity.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/merge-readiness-feat-harmonyos-parity.md); [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| G-T39 | Cross-platform | Dealloc dependency and focusesOnAppear on non-iOS: real soft keyboard unverified (dependency state as of 2026-11-26; re-verify) | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| G-T40 | Windows tooling | release-ram.ps1 lacks the additions made for macOS | [Release-RAM.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/Release-RAM.md) |
| G-T41 | Resources | Bar icons have no artwork yet (SF Symbols) | [resources.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/instructions/resources.md) |

### 11.9 Open items in the task log

"No record" means no closing entry was found, not that the code was tested. Line numbers are those of `docs/task-log.md` at `af51a407`.

| ID | Platform | Item | Type | Why still open | Evidence (docs/task-log.md:line) | Related doc |
|:--|:--|:--|:--|:--|:--|:--|
| L-T01 | iOS | Tag 0.1.1 here and on the -Swift mirror, then check the GitHub Release, the mirror push and a cold consumer resolve. | todo | Headed TODO; local checkout has only tag 0.1.0 (may be done remotely) | 45-52 (line 51) | [Release.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/Release.md) |
| L-T02 | CI/Release | Release scripts without the podspec are proven only by the first release after that change. | unverified | No release run since | 54-60 | [Release.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/Release.md) |
| L-T03 | CI/Release | Documents-only push fix: live proof on a master push is pending; the rule for a documents-only PR with no green run may be overruled. | unverified | Fixed locally only | 84-99 | [CI-CD.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/CI-CD.md) |
| L-T05 | iOS | SwiftPM has no SVGA or PAG player; SVGA header and tab icons do not animate. | todo | Needs tab bar mirror 1.100.3 | 19-23, 45-52, 62-73 | [Swift-Package-Manager.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/Swift-Package-Manager.md) |
| L-T06 | Flutter | Flutter plugin manifest requires core from 0.1.0 (version skew); example still on CocoaPods. | blocked | Waits for 0.1.1 and flutter_cyltabbar SwiftPM fix | 19-23, 45-52 | [Swift-Package-Manager.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/Swift-Package-Manager.md) |
| L-T07 | iOS | Owner may overrule: podspec kept, Flutter/RN iOS examples on CocoaPods. | undecided | Agent decision, no owner answer seen | 62-73 | [Swift-Package-Manager.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/Swift-Package-Manager.md) |
| L-T08 | All | Release follow-up: integrator notice and publishing (or declaring unpublished) the other platform packages; real-device check per platform. | todo | No closing record found | 399-403 | [Release.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/Release.md); [merge-readiness-feat-harmonyos-parity.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/merge-readiness-feat-harmonyos-parity.md) |
| L-T09 | Mini program | npm publishing of the package. | undecided | Waits for the user | 687 | - |
| L-T10 | React Native | iOS bridge ignores searchButtonImage, animatesBackButton, hidesSearchBarWhenEmptyViewShowing. | bug | No match in the iOS bridge sources | 2996-2998 | [Mac-Flutter-RN-iOS-Bridge-Gaps.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261129/Mac-Flutter-RN-iOS-Bridge-Gaps.md) |
| L-T11 | Flutter | iOS bridge ignores animatesBackButton (an earlier note calls this intentional). | undecided | Still absent in source | 2433, 2996-2998 | [Mac-Flutter-RN-iOS-Bridge-Gaps.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261129/Mac-Flutter-RN-iOS-Bridge-Gaps.md) |
| L-T12 | iOS | Core lacks four package members: leadingViewMargins, trailingAccessoryViewsMargins, goBack, listsContent. | todo | Not found in Sources; both reverse tables at 99 | 4298-4331 | [Mac-Flutter-RN-iOS-Bridge-Gaps.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261129/Mac-Flutter-RN-iOS-Bridge-Gaps.md) section 8 |
| L-T13 | Flutter, React Native | iOS halves of newer wrapper calls (item look keys, search bar settings, events, calls, history store) incomplete; no device runs; READMEs not updated. | todo | Handoff doc has no closing record; not checked row by row | 3047-3051, 3095-3099, 3131-3171 | [Mac-Flutter-RN-iOS-Bridge-Gaps.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261129/Mac-Flutter-RN-iOS-Bridge-Gaps.md) |
| L-T14 | iOS | CYLBadge gaps: badgeSize no effect, partial badgeContentInsets, limited text attributes; placeholder draws its own badge label. | bug | Only the default inset was closed later | 3228-3232 | - |
| L-T15 | Android | No image badge in CYLBadge: the hot tag is a text badge; regular weight, 3dp corner key and Flutter/RN config key missing. | todo | Accepted gap for merge; not implemented | 226-404, 4470-4471 | [merge-readiness-feat-harmonyos-parity.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/merge-readiness-feat-harmonyos-parity.md) |
| L-T16 | Android | This repo's example opt-in to the inline badge (needs repin), 'Hot' vs 'HOT' text, CHANGELOG range lines; mini program draws HOT before the title. | todo | Current ClassifyMenu pin f92e79e1; inline change not pinned | 249, 376-389 | [merge-readiness-feat-harmonyos-parity.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/merge-readiness-feat-harmonyos-parity.md) |
| L-T17 | Mini program | Dark mode only forced in code, not under a real theme switch. | unverified | Owner accepted evidence, points not earned | 101-158 | - |
| L-T18 | Flutter, React Native | Tags after the repin not pixel-compared; tab bar on screen not checked on every Android host. | unverified | No later record | 101-158, 4414 | - |
| L-T19 | Windows ports | New PlaceHolder ids not run on a clean machine; four old pictures still in docs/assets; light Android Examples tab not captured. | todo | Recorded as left | 101-158 | - |
| L-T20 | Tooling | Release-RAM: not verified closing the four apps for real; emulator disappearances unexplained; macOS part open. | unverified | No later record | 192-197 | [Release-RAM.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/Release-RAM.md) |
| L-T21 | Flutter, React Native | React Native and Flutter iOS examples seen only as builds after core changes; React Native launch screen not seen. | unverified | Not launched since | 4116-4119, 4371 | [merge-readiness-feat-harmonyos-parity.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/merge-readiness-feat-harmonyos-parity.md) |
| L-T22 | Mini program | scripts/devtools-screenshots.js stops after its first step (#reproduction not found). | bug | No fix recorded | 3355-3359, 3380-3382 | - |
| L-T23 | React Native | Android example center tab title is black while others are gray (example passes titleColor). | undecided | Needs owner OK | 3377-3379 | - |
| L-T24 | Android, HarmonyOS | Default color of static placeholder template icons is accent, iOS uses label color. | bug | Marked open; belongs to CYLTableViewPlaceHolder | 3433 | - |
| L-T25 | HarmonyOS | Empty cache shows the untinted static Empty icon instead of the cactus animation. | bug | Marked open | 3434 | - |
| L-T26 | Android, HarmonyOS, Mini program, Flutter, React Native | Ports draw their own magnifier/camera icons; copied iOS files are not the default; HarmonyOS imageNamed lacks the 41 images; iOS mic/back still SF Symbols. | todo | Only files copied (3170a05) | 3677-3720, 4037-4039 | [merge-readiness-feat-harmonyos-parity.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/merge-readiness-feat-harmonyos-parity.md) rows 30-31 |
| L-T27 | HarmonyOS, Mini program | CYLSearchBar compatibility class keeps a gray look: keep or drop. | undecided | Owner decision | 3762-3766 | - |
| L-T28 | All | Launch screen: dark mode, Android below 12 and real devices unchecked; mini program launch page ignores launch params. | unverified | No later record | 3560-3563 | - |
| L-T29 | iOS | On iOS 17.5 the plus tab title is not blue when selected by launch argument (cause in CYLTabBarController). | bug | Reported upstream, no fix recorded | 3979-3981, 4187-4190 | - |
| L-T30 | iOS | Discover: keep or remove the extra row; back button covers bar text at end of swipe back; bar width does not change in place during push. | undecided | Owner decision and unfixed defects | 4146-4149 | - |
| L-T31 | iOS | SVGA unselected tab icons look faint. | bug | Seen, not changed | 4252 | [svga-tab-icons.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/svga-tab-icons.md) |
| L-T32 | iOS | Static placeholder line icons use a fixed gray. | undecided | Owner decision | 4129 | - |
| L-T33 | All except iOS | Example look rules 11-14 (gradient, waves) on remaining platforms incl. Flutter/RN iOS; Reduce Motion on device; faint step on iOS 17.5. | todo | Wave entry still TODO; Windows may have ported 11-13  | 4253, 4295-4296 | [example-demos.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/instructions/example-demos.md) |
| L-T34 | iOS | QMUI leftovers: tag 69 pt minimum width and tag tap does nothing, E21 trigger untested, iOS 15, 16, 18-25 unverified. | todo | Entry still TODO; no runtime for 15/16 | 1121-1147, 3793-3813 | [qmui-search-controller.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/qmui-search-controller.md) |
| L-T35 | Android | CollectionViewClassifyMenu cuts the first/last tag row by 5 px; tag border clip. | bug | No fix recorded | 1221-1253, 1319-1340 | - |
| L-T36 | Android | Trailing-group gaps uneven (10.3 vs 7.0 dp). | bug | DEFECT 2 marked open, no later fix seen | 2531-2535 | - |
| L-T37 | Android, React Native | Dark mode tab bar stays light and plus label invisible. | undecided | Owner decision; later pins not re-verified | 2531-2535, 2576-2583 | docs/todo handover section 8 |
| L-T38 | CI/Release | No CI for the React Native Android build or vendor/pin mismatch; release and arm64 builds unverified. | todo | Workflows list has no such job | 2531-2535 | [CI-CD.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/CI-CD.md) |
| L-T40 | HarmonyOS | Edge swipe-back, tap beside camera, TalkBack-equivalent and pageDepth semantics (first level is 1, others 0). | unverified | pageDepth still 1 in source; others no record | 2485-2507, 2962-2966 | - |
| L-T41 | Mini program | Device checks: back gesture on a non-tab page, keyboard placeholder and tab switch, dark mode, real taps. | blocked | Need the owner's phone | 674-685, 950-955, 1850-1868, 2519-2524 | - |
| L-T42 | Mini program | PAG and Rive bindings need wasm and a subpackage wrapper. | todo | No closing record found | 1700-1702 | [animated-icon-component.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/animated-icon-component.md) |
| L-T43 | HarmonyOS, Mini program, Android | Animations never exercised on screen (Lottie/PAG/Rive/GIF; no .riv asset); arm64 guard removal needs approval. | unverified | No later record | 1302-1317, 1587-1596, 1850-1868 | [animated-icon-component.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/animated-icon-component.md) |
| L-T44 | Android, HarmonyOS, Mini program | Discover port leftovers: camera animation demo, refresh icon, nav-bar embedding, localization and topic grid (partly done). | unverified | Headed PARTLY/TODO; later work may cover part | 1768-1836 | [animated-icon-component.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/animated-icon-component.md) |
| L-T45 | React Native, Flutter | Some tab page texts, buttons and tab titles are English only; dark mode: RN contact tag pages white, Flutter labels dim. | bug | No later fix seen | 1822, 1949-1950, 2054-2055 | - |
| L-T46 | Flutter, React Native, HarmonyOS, Mini program | Glass has no backdrop source (platform views not covered); no icon color parameter in bridges. | todo | Only Android core gained backdropSource | 1920-1958, 2166-2193 | - |
| L-T47 | Android, HarmonyOS, Mini program | Focus-on-appear does not use CYLDeallocBlockExecutor. | todo | Deferred | 2325, 2341 | - |
| L-T48 | iOS | Keyboard dismissal with real touches, refocus after background, device rotation, goBack reverse animation not checked on device. | unverified | No device record | 2353-2354, 2432, 2636, 2654 | - |
| L-T49 | Android | System search widget facades and reveal looks work list. | unverified | Completion not confirmed | 2283, 2300 | [no-system-searchbar.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/no-system-searchbar.md) |

### 11.10 Undecided questions

| ID | Question | Options | Doc path |
|---|---|---|---|
| U-U1 | Tab bar pin still split: Android, HarmonyOS, mini program and Flutter pubspec name 09e923ae; the iOS-side React Native pin names ee8ed370 and the iOS core uses the SPM mirror from 1.100.2 (checked in manifests). When do the others move? | repin ClassifyMenu and Windows / leave | [merge-readiness-feat-harmonyos-parity.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/merge-readiness-feat-harmonyos-parity.md); [Swift-Package-Manager.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/Swift-Package-Manager.md) |
| U-U2 | Release a tag after 0.1.1 / when to ship the next version with Flutter from "0.1.1" | per-fix tag / wait for PlaceHolder main tag 2.0.0 | [Release.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/Release.md) |
| U-U3 | Add an SPM step (ci-spm.sh size assertion) to ios.yml | add / keep local | [Swift-Package-Manager.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/Swift-Package-Manager.md) |
| U-U4 | CYLTableViewPlaceHolder ci-screenshots branch (439 MB) | change CI and force push / keep | [Swift-Package-Manager.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/Swift-Package-Manager.md) |
| U-U5 | PlaceHolder to move to the tab bar mirror / ClassifyMenu size (other owners) | move / stay | [Swift-Package-Manager.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/Swift-Package-Manager.md) |
| U-U6 | Accept the breaking iOS API changes (gate G4; PR was merged on owner order, acceptance not recorded) | accept / revise | [merge-readiness-feat-harmonyos-parity.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/merge-readiness-feat-harmonyos-parity.md) |
| U-U7 | Accept or close K2 (c) and (d) visual defects | accept / fix | [merge-readiness-feat-harmonyos-parity.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/merge-readiness-feat-harmonyos-parity.md) |
| U-U8 | Publish other platforms' packages or declare them unpublished; version/release plan (D7) | publish / declare unpublished | [merge-readiness-feat-harmonyos-parity.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/merge-readiness-feat-harmonyos-parity.md); [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| U-U9 | Should the core tint static tab icons by default | always / only one-colour icons / opt-in | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| U-U10 | How the tab bar background follows dark mode | core default / configuration | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| U-U11 | Keep the magnifier on List style and Tag style tabs | keep / remove | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| U-U12 | What was wrong with release-ram.ps1 -Apply; Chinese file name for Dark-Mode-Adaptation.md | keep -Apply / use -WhatIf | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md); [Release-RAM.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/Release-RAM.md) |
| U-U13 | Remove x86_64 debug guard for Rive and PAG | remove / keep | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md); [example-demos.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/instructions/example-demos.md) |
| U-U14 | Glass board behind the Discover topic grid | add on all platforms / not | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| U-U15 | Maven coordinates of CYLTableViewPlaceHolder Android modules | library owner's choice | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| U-U16 | Keep or merge back the mini program CYLSearchController export | keep / merge | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| U-U17 | Fold control when all tags fit in 2 rows | add ClassifyMenu option / none | [qmui-search-controller.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/qmui-search-controller.md); [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| U-U18 | Confirm focusesOnAppear depth rule (second level or deeper) and outside-touch default on Windows platforms; external monitor dimming | confirm / revert | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| U-U19 | D1 iOS pushed pages: system back button or the bar's arrow | system (keeps swipe back) / own arrow | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| U-U20 | D2 Field plus trailing group as a stack view | yes / current layout | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| U-U21 | D3 pushesOnTap on by default; camera/search of first-level bar push too | on / off | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| U-U22 | D4 Second-level page of the Search tab | filtering page / generic tag page | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| U-U23 | D5 Match native, Flutter, RN example looks | match / differ | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| U-U24 | D6 Convert examples menu, styles screen, MaterialSearchView samples to tag lists | convert / not | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| U-U25 | D9 Keep Search button on Edit Remarks name field | keep / remove | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| U-U26 | Selected Liquid Glass tag look | glass / flat | [animated-icon-component.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/animated-icon-component.md) |
| U-U27 | Which "style" property to rename (CYLAnimatedItemView vs CYLTagButton; ClassifyMenu owner) - check whether still blocking, Android patch later landed | itemStyle upstream / qualify | [CYLTabBarController-Integration.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/CYLTabBarController-Integration.md) |
| U-U28 | README update for new APIs | approve / not | [Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) |
| U-U29 | Remove the extra one-row Discover cell in the iOS example | remove / keep | [example-demos.md](https://github.com/ChenYilong/CYLSearchViewController/blob/feat/example-spm/docs/instructions/example-demos.md) |

## 11. Static code for the Windows platforms, 2026-12-06 (appended; everything below is UNVERIFIED unless a line says otherwise)

Owner's order (2026-12-06, verbatim): "静态编写代码，等符合测试条件时一次性测试。一次性交付合适session进行测试任务。无须等待ci结果，无须等待其他session处理。代码编写优先，测试 CI放最后统一处理。请advisor制定测试条件满足的标准，并请sonnet执行代码编写与测试任务。继续:能做的是把这些平台的代码也静态写出来,但全是标记未验证 静态编写代码完成我手动验证". The advisor was rate-limited, so the standard below is the Sonnet session's own, not the advisor's.

**State.** Android, HarmonyOS, the mini program and the Flutter example already name tab bar `6009bbe4` (release tag `1.100.5`) and ClassifyMenu `0baebe25`, which bundles that same tab bar. They cannot move to `1.100.6` (`538de076`) until ClassifyMenu bundles it (the mini program test compares the bundled `COMMIT` with `cylTabBarControllerCommit`).

**Written:**
- `scripts/check-nonios-pins.sh` (new): the four tab bar commits are equal; the commit is the tag in `cyl.tabbar.tag`; ClassifyMenu at its pinned commit bundles the same tab bar commit. `--offline` compares the manifests only.
- `android/merged/gradle.properties`: `cyl.tabbar.tag=1.100.5` (the tag name, kept next to the commit that the resolvers read).
- No build code changed: Gradle (`settings.gradle.kts`), `sync-sub-repositories.sh`, `sync-example.js` and the Flutter `build.gradle.kts` still read 40 hex digits.

**Test-ready standard (Sonnet's):** G-static: `sh -n` and `shellcheck` clean on the script; G-upstream: the tag exists and equals the pin; G-consistent: the script prints `non-iOS pins: ok`; G-clean: a new output folder per build, own emulator, no shared Metro port; G-evidence: command, exit code, log kept.

| Gate | State on 2026-12-06 |
|:---|:---|
| G-static | MET: `sh -n` and `shellcheck` clean |
| G-upstream, G-consistent | MET: `sh scripts/check-nonios-pins.sh` printed `non-iOS pins: ok (tab bar 1.100.5 = 6009bbe4...)`; with a wrong tag, or a wrong commit, it fails as intended (run once each) |
| G-clean, G-evidence | Left to the owner's run |

**Owner's manual run** (from the repository root; the Windows host that holds the emulators; none of these was run by this session):
1. `sh scripts/check-nonios-pins.sh` (expect `non-iOS pins: ok`).
2. Mini program: `(cd CrossPlatform/wechat-miniprogram-cylsearch && node scripts/sync-example.js && npm test)` (expect 189 passed).
3. Android: `(cd android/merged && ./gradlew :app:assembleDebug :cylsearch:testDebugUnitTest)` with `JAVA_HOME` set.
4. HarmonyOS: `sh harmonyos/scripts/sync-sub-repositories.sh`, then `ohpm install --all` and `hvigorw` for `entry@emulator` and `entry@ohosTest`, then the hypium run (expect 57 of 57 as on 2026-12-02; the count may differ at this pin).
5. Flutter and React Native Android: `flutter build apk --debug` in the Flutter example; fetch the tab bar with `sh scripts/fetch-cyltabbar.sh` and build the Android app in the React Native example.

- TODO (owner): run steps 2 to 5; nothing was built, resolved or launched for this pin on Windows (the 2026-12-02 results were at `09e923ae`).
- TODO (owner decision): name the tab bar by tag in the resolvers too (Gradle fetch by tag, ohpm sync, `sync-example.js`, Flutter `ref:` and the 40-digit regex of its `build.gradle.kts`, the mini program test). Not written: it touches four build paths that cannot be tried here.
- TODO: move to `1.100.6` when ClassifyMenu bundles it; then change the commit and `cyl.tabbar.tag` together (the script fails if they disagree).
- TODO: run `scripts/check-nonios-pins.sh` in a CI workflow (not added: the owner said not to wait for CI, and a workflow edit is the owner's call).
- TODO: the old `3c196dd9` and `f4cf9785` PlaceHolder ids showed that a pin can stop being fetchable after a history rewrite; the script does not check PlaceHolder (its tags are only up to `1.1.0`).
