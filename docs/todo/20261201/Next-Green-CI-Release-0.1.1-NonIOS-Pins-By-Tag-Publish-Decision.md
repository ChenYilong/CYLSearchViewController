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
