# Merge readiness: `feat/harmonyos-parity` into `master` (pull request 11)

Assessed 2026-11-30 (NZDT) at `6c153fb` by the Mac iOS session.

**Who judged what.** The `advisor` tool (a stronger review model) proposed the structure of the score: the five areas,
their weights, most rows, and the split between merging and releasing. The session chose the points of each row and
decided "met" or "not met" from the evidence listed here. The score is a judgment aid, not a measurement. Evidence that
only another session reported is marked **reported**. The advisor did not review this written document: the call made
for that was rate limited.

## Verdict

**Not ready to merge. Score: 41 / 100.** Merge needs 100, or the owner's written acceptance of each open row, and all
gates below.

| State at the assessment | Value |
|:---|:---|
| Distance to `master` | 0 behind, 1262 commits ahead; 2249 files, +210331 / -4784 |
| Pull request | `MERGEABLE`, merge state `CLEAN`, 0 reviews; `master` is not branch protected |
| iOS CI | No finished successful run of the head. Run `46327036875` (`478b932`) was pending; later commits `b1a5df6` and `6c153fb` only add documents and screenshots |
| iOS unit tests | 157 / 157, iOS 27.2 simulator, Xcode 27.2: three passing runs in a row on the same app sources (the plus title assertion changed between the first two), the last at `b1a5df6` |
| `pod lib lint` (library) | Passed locally with CYLTableViewPlaceHolder `a96b71e7` and CollectionViewClassifyMenu `fd5b804a` |

## Gates (all must hold, whatever the score)

| # | Gate | State |
|:--|:---|:---|
| G1 | The `iOS` workflow is green on the commit that will be merged | Not met |
| G2 | CollectionViewClassifyMenu is pinned to a commit whose own iOS CI is green | Not met (**reported**: last finished run `6f5c1b2d` failed in the library build/analyze and example screenshot jobs; the CI state of the pinned `fd5b804a` was not checked) |
| G3 | No known defect that breaks an existing iOS public API is open | Met as far as known; there was no API review |
| G4 | The owner accepts the breaking changes listed in the migration notes (row D1) | Not met: the notes do not exist |

## Acceptance criteria and score

A row scores all its points or none. "Proof" is the one command, test or screenshot that decides it.

| Row | Points | Earned | Owner | Criterion | Proof and current state |
|:--|--:|--:|:--|:---|:---|
| **B. CYLBadge repin** | **35** | **8** | | | |
| B1 | 8 | 8 | Mac | iOS library code draws item and placeholder badges only through CYLBadge | `CYLSearchBarView.swift` (item badge) and PlaceHolder `a96b71e7` (`CYLPlaceholderView`); unit tests pass |
| B2 | 4 | 0 | Mac | `badgeSize`, all four `badgeContentInsets`, text attributes and the VoiceOver wording take effect on iOS | CYLTabBarController `b4be370c` adds CYLBadge options for these; no pinned ClassifyMenu bundles it, and this repository does not use them. `badgeSize` still has no effect |
| B3 | 5 | 0 | Mac | An iOS example shows a search bar item badge, with a labeled screenshot | No iOS example shows one. The clipping fix `96b3ef1` was checked by a unit test only |
| B4 | 8 | 0 | Windows | Android search bar and tag badges are drawn by CYLBadge, including the Flutter and React Native Android hosts | At the pin the search bar lays out its own badge (`tagBadgeValue`). **Reported**: the ClassifyMenu part is in `c5634164` (local tests, not seen on screen); this repository has not moved to it. The image badge ("hot") has no CYLBadge equivalent on Android |
| B5 | 5 | 0 | Windows | HarmonyOS badges are drawn by CYLBadge | Same state as B4 |
| B6 | 5 | 0 | Windows | Mini program badges use `cyl-badge` for the search bar and the tags | Same state as B4 |
| **P. Pins** | **15** | **11** | | | |
| P1 | 6 | 6 | Both | Every manifest pins the CYLTabBarController commit that the pinned ClassifyMenu bundles | `e7bb672e` everywhere; ClassifyMenu `fd5b804a` bundles it |
| P2 | 5 | 5 | Both | One CYLTableViewPlaceHolder commit, with documented exceptions | `a96b71e7` on iOS (`8481586`), Android and HarmonyOS; the mini program stays at `f4cf978` (documented) |
| P3 | 4 | 0 | Mac | The Flutter and React Native example `Podfile.lock` files match their Podfiles | Stale; the Flutter one still resolves PlaceHolder `f4cf978` |
| **V. Verification** | **25** | **14** | | | |
| V1 | 5 | 5 | Mac | iOS unit tests pass three times in a row | Met. One earlier run failed `testFirstLevelPageInstallsAPushingBar` once ("the second-level bar focuses itself"); cause unknown |
| V2 | 5 | 5 | Mac | `pod lib lint` passes at the final pins | Met at the current pins; must be repeated after any repin |
| V3 | 6 | 0 | Mac | A green `iOS` run on the merge commit, with its run ID | Not met (G1) |
| V4 | 5 | 0 | Windows | Unit tests pass on Android, HarmonyOS and the mini program | **Reported**: mini program 183 / 183. No Android or HarmonyOS unit test run of this repository is recorded |
| V5 | 4 | 4 | Both | A labeled screenshot of the default search bar on iOS, Android, HarmonyOS, mini program, Flutter and React Native | Files are committed and the label check passes. The Mac session did not review the Windows pictures; they are from different commits. Flutter and React Native are shown on Android only |
| **D. API and documents** | **15** | **4** | | | |
| D1 | 7 | 0 | Mac (iOS), Windows (others) | Migration notes list every public API that is removed, renamed or changes behavior against `master` | None exist, and there is no `CHANGELOG.md`. Include the new default field look and the deprecated `badgeLabel` / `placeholderBadgeValue` of PlaceHolder |
| D2 | 4 | 4 | Mac | The known stale statements are corrected | The `alignsTitle: false` advice and the 84 / 52 attribution are marked (`478b932`). This covers the known ones only |
| D3 | 4 | 0 | Both | Every task log entry of this branch is `DONE` with evidence, or its open items are listed here | Several entries are still `TODO` |
| **K. Known defects** | **10** | **4** | | | |
| K1 | 4 | 4 | Mac | A pop or dismiss during a search removes the overlay page | `CYLSearchControllerLifecycleTests` (the I1 tests) pass |
| K2 | 3 | 0 | Mac | The visual defects seen on 2026-11-30 are fixed or explained | (a) dark mode: the `CYLSearchView` empty placeholder image is nearly invisible; (b) iOS 17.5 light mode: one first capture shows black behind the first tab's search bar; (c) iOS 17.5: a plus page selected by launch argument does not tint its title (a tap does). Causes not investigated |
| K3 | 3 | 0 | Mac (iOS), Windows (Android) | The React Native TypeScript change `1e21aaf` is type checked and built | Not type checked or built on the Mac (no `node_modules`) |

Total: 8 + 11 + 14 + 4 + 4 = **41**.

## CYLBadge repin: what is adapted and what is not

| Platform | Pinned today | Badge drawing at the pin | Gap |
|:---|:---|:---|:---|
| iOS | tab bar `e7bb672e`, ClassifyMenu `fd5b804a`, PlaceHolder `a96b71e7` | CYLBadge only | B2 (ignored settings), B3 (never seen on screen). VoiceOver reads CYLBadge's own description |
| Android, Flutter and React Native Android | same pair | Own search bar badge; ClassifyMenu's `CYLBadgeDrawable` for tags | B4; image badge missing in CYLBadge Android at `e7bb672e` (**reported**) |
| HarmonyOS | same pair | ClassifyMenu `CYLTagButton` draws its own | B5 |
| Mini program | tab bar `e7bb672e`, PlaceHolder `f4cf978` | `cyl-tag-button`'s own `cyl-badge` element | B6 |

### The pin pair

- **Keep today: CYLTabBarController `e7bb672e` with CollectionViewClassifyMenu `fd5b804a`. Do not move either pin yet.**
- ClassifyMenu's newest `feat/harmony` seen here is `c5634164`; its `Podfile` still bundles `e7bb672e`. It is not the
  target yet (**reported**: `CYLTag.badgeText` keeps the old image path until an iOS change lands, and its iOS CI is not
  green).
- **Target:** the first ClassifyMenu commit that (1) draws badges through CYLBadge on all four platforms, (2) has green
  iOS CI, and (3) for B2, bundles a CYLTabBarController commit containing `b4be370c`. The tab bar pin is then exactly
  the commit that ClassifyMenu bundles.
- The plus title fix needed no repin: the cause was this example's `CYLPlusButtonAlignsTitle` false (`423375d`).

## Missing points and fix suggestions

| Gap | Rows | Points | Fix suggestion | Risk or constraint |
|:---|:---|--:|:---|:---|
| Badges outside iOS | B4-B6 | 18 | ClassifyMenu finishes CYLBadge drawing and adds the Android image badge in CYLBadge; this repository then repins and removes its own badge code | Removing `tagBadgeValue` / `badgeColor` breaks the Android API: list it in D1 |
| iOS badge settings and demo | B2, B3 | 9 | After the repin, pass `badgeSize`, the insets, the text attributes and the wording to CYLBadge; add one badged item to a demo | B2 depends on an upstream pin that is not available yet |
| CI | V3 (G1) | 6 | Batch commits, mark documents-only commits `[skip ci]`, then stop pushing until the run ends; or add `paths-ignore` for `docs/**` to the `iOS` workflow | The concurrency group keeps one pending run: each new push cancels it |
| Tests on other platforms | V4 | 5 | Run the Android and HarmonyOS unit tests and record command, count and commit | Windows session |
| Lockfiles | P3 | 4 | Run `pod install` in both examples with their prerequisites (`flutter pub get`, `yarn`) and build them | Needs the toolchains and downloads |
| Migration notes, task log | D1, D3 | 11 | Compare the public headers and exports with `master` per platform; close or list each `TODO` entry | A large diff: use the API alignment tables as the index |
| Defects, type check | K2, K3 | 6 | Reproduce each defect on an own simulator, compare with PlaceHolder `6ae1c6e2` for (a); run `tsc` and an iOS build of the React Native example | (a) may be a repin regression |

## Steps

Do them in this order. "Done when" is the acceptance check.

| # | Owner | Step | Done when |
|--:|:--|:---|:---|
| 1 | Mac | Get one finished `iOS` run of a current head and fix what it reports; repeat it as the last step (step 14) | Run ID and conclusion recorded |
| 2 | Mac | K2(a): compare the dark placeholder at PlaceHolder `6ae1c6e2` and `a96b71e7`; fix it in the owning repository | Labeled dark screenshot |
| 3 | Mac | K2(b), (c): reproduce on iOS 17.5; fix, or record the cause | Screenshot or test per item |
| 4 | Mac | D1 (iOS): write the iOS migration notes in `CHANGELOG.md` | Every removed, renamed or changed iOS public symbol is listed |
| 5 | Windows | D1 (other platforms): add their sections | Same check per platform |
| 6 | Mac | K3 and P3: install the React Native and Flutter example dependencies, type check, build, commit the lockfiles | `tsc` exits 0; both iOS builds succeed; the lockfiles show the current pins |
| 7 | Windows | V4: run the Android, HarmonyOS and mini program unit tests | Counts and commit in the task log |
| 8 | ClassifyMenu sessions | Finish CYLBadge drawing (including the iOS `CYLTag.badgeText` path and the Android image badge) and get green CI | A commit SHA with a green run ID; satisfies target conditions (1) and (2) |
| 9 | ClassifyMenu and CYLTabBarController sessions | Bundle a tab bar commit that contains `b4be370c` | The bundled SHA is recorded (target condition 3) |
| 10 | Both | Repin every platform to that pair in one batch; Mac owns the Podfiles | One search finds no old SHA in manifests or lockfiles (G2, P1) |
| 11 | Windows | Remove this repository's own badge drawing on Android, HarmonyOS and the mini program | B4-B6 proofs, with screenshots |
| 12 | Mac | B2 and B3: wire the iOS badge settings, add a badge demo, add tests | Tests pass; labeled screenshot shows an unclipped badge |
| 13 | Mac | Repeat V1 and V2 at the final pins; D3: close or list every `TODO` | Three passing runs, lint passes, no unlisted `TODO` |
| 14 | Mac | Freeze the branch, wait for CI, update this score, ask for a review | G1 met; score 100 |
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
- On their own, the Mac rows can raise the score by at most the Mac points of open rows. Rows B4-B6 and V4 (23 points)
  belong to other sessions, and B2 also waits for an upstream pin. This session alone cannot reach 100.
