# Swift Package Manager support of the iOS core

Scope: the root `Package.swift` of this repository (product `CYLSearchViewController`, the iOS core `Sources/CYLSearchBar`) and the
SPM-only app `Examples/CYLTabBarSPM`. English only. The size and rubric method follow
[Swift-Package-Slimming.md](https://github.com/ChenYilong/CYLTabBarController/blob/feat/harmony-animated-item-engines/docs/Swift-Package-Slimming.md)
of CYLTabBarController (read in full on 2026-12-02; rows 4e and 3a of its rubric name this repository).

## DONE (2026-12-09; TODO 2026-12-05): macOS test batch of the static SPM handoff

- Closed (2026-12-09, docs sweep): Result 8 and the handoff say "Closed 2026-12-05: H1 (26.6 waived), H2, H3, H6, H4 (not applicable)"; pull requests 27 and 28 are merged.
- Context: branch `feat/spm-static-handoff` with `feat/example-spm` (`00042d4`) merged; items H1 to H6 of [the handoff](todo/20261204/SPM-Static-Handoff.md). Host: macOS 27.3, Xcode 27.2.
- Requirements: run H1, H2, H3, H6, and H4 only when both upstream tags exist; record command, output, PASS/FAIL and versions here and in the handoff; commit and push; no waiting for CI or other sessions.
- Prompt (verbatim, English original, no translation needed):

```text
macOS test batch for CYLSearchViewController. All code was written statically on Linux and is UNVERIFIED. Do not wait for CI or other sessions. Record every output in docs/Swift-Package-Manager.md and the handoff doc; commit and push.
Where: branch feat/spm-static-handoff (based on feat/example-spm; no PR yet). Read docs/todo/20261204/SPM-Static-Handoff.md in full first; git pull feat/example-spm too. Read docs/instructions/git.md, behavioral.md and AGENTS.md before any git operation. Use your own simulator only; stop the app and the simulator when done.
1. H1 (most valuable): Xcode 26.6 first, then the newest Xcode: `bash scripts/spm-cold-resolve.sh /tmp/cold-26.6` (new empty folder each time). Explain why the FIRST cold resolve fails on Xcode 26.6 with "binary target 'Lottie' could not be mapped to an artifact with expected name 'Lottie'" and the second succeeds (CI run 47420835457 passed on the second try; failing run 47257681133). Run it twice cold, and once reusing the same SourcePackages folder. Send summary.txt and resolve-verbose.log to the CYLTabBarController session.
2. H2: `bash scripts/measure-cocoapods-size.sh master`; paste the du tables beside "CocoaPods side by side (row 4c)" (old git-clone numbers: 899708 KB vs 9208 KB SwiftPM).
3. H3: React Native iOS tab bar by tag 1.100.0 instead of commit ee8ed370 (fetch script, yarn, pod install, xcodebuild for the simulator). On a missing symbol, revert the two edits and report it.
4. H6 (row 5a): `flutter build ios --simulator --debug` in CrossPlatform/flutter_cylsearch/example, then the React Native build.
5. H4 only if tab bar mirror 1.100.3 and CYLSearchViewController-Swift 0.1.1 both exist (git ls-remote --tags): then git apply docs/todo/20261204/after-upstream-tags.patch and run scripts/ci-spm.sh --core remote. Otherwise do not apply.
Report per item: command, output, PASS/FAIL, Xcode and macOS versions. The scripts were never run; fix them in place if wrong and say what you changed. Acceptance 60 = H1 and H2 recorded; 100 = all items. End with TODO (n points) lines. English only in files and commits (git cz style, author line, scripts/check-commit-message.sh).
```

- Repeated owner prompt during the batch (verbatim): "静态编写代码，等符合测试条件时一次性测试。一次性交付合适session进行测试任务。无须等待ci结果，无须等待其他session处理。代码编写优先，测试 CI放最后统一处理。请advisor制定测试条件满足的标准，并请sonnet执行代码编写与测试任务。继续:能做的是把这些平台的代码也静态写出来,但全是标记未验证 静态编写代码完成我手动验证"
- English: "Write the code statically and test it all at once when the test conditions are met. Hand it over once to the right session for testing. Do not wait for CI or other sessions. Code first; tests and CI last. The advisor sets the standard; Sonnet writes and tests. Write the code for these platforms statically too, all marked unverified; I verify by hand."
- Acceptance: 100 = all items; 60 = H1 and H2 recorded.
- Status: STARTED.

## TODO (2026-12-04): static code for the open SPM items, tests left for a macOS session

- Context: the remaining SPM items need Xcode, CocoaPods or Flutter, which the Linux session does not have; the owner ordered code first, tests and CI last, in one handoff.
- Requirements: write the code statically and mark it unverified; gates and commands per item in [docs/todo/20261204/SPM-Static-Handoff.md](todo/20261204/SPM-Static-Handoff.md).
- Prompt (verbatim): "静态编写代码，等符合测试条件时一次性测试。一次性交付合适session进行测试任务。无须等待ci结果，无须等待其他session处理。代码编写优先，测试 CI放最后统一处理。请advisor制定测试条件满足的标准，并请sonnet执行代码编写与测试任务。继续:能做的是把这些平台的代码也静态写出来,但全是标记未验证 静态编写代码完成我手动验证"
- Prompt (English): "Write the code statically and test it all at once when the test conditions are met; tests and CI last. The advisor sets the standard; Sonnet writes and tests. Write the code for these platforms statically too, all marked unverified; the owner verifies by hand."
- Acceptance: 100 = every handoff item's gate met and its expected output seen; 60 = items H1 and H2 run on a Mac and their output recorded here.
- Status: code written (branch `feat/spm-static-handoff`), UNVERIFIED; only the Linux gate G-static is met.

## Task (2026-12-04, owner): finish the CYLTabBarController SPM slimming support

- Prompt (verbatim): "继续完成cyltabbar的spm瘦身支持"
- Prompt (English): "Continue and finish the support for the SPM slimming of CYLTabBarController."
- Context and requirements: this repository's part is the scorecard below (72/100 at the start). Order (advisor): stale text (5d); `--core remote` of `Examples/CYLSearchSPM` by version from the mirror (2b, 5b, removes the last `revision`); 4a scored from the mirror as a dated amendment; engine on/off consumer (3c, the tab bar's row 4e graph); tag list and light/dark shots (3a); Flutter and React Native iOS (5a), CocoaPods side by side (4c) last.
- Status: IN PROGRESS. 94/100 (Result 7 and the 4c measurement). Open: 5a (Flutter and React Native iOS; the React Native iOS example still pins the tab bar by commit `cyl.tabbar.ios.commit`).
- Linux session 2026-12-04 (no Xcode): `scripts/check-podspec-parity.sh` passes; a stray sentence fragment under the engine table is removed. 5a needs a macOS session (Flutter and React Native iOS builds); 4c was measured here with `git clone`. React Native stays on CocoaPods by the owner's order (`cyl-spm-example`, rule 4), so its commit pin is the macOS session's call. TODO: macOS session runs 5a, and 4c through `pod install` (the root Podfile no longer exists).

## Task (2026-12-02, owner)

- Prompt (verbatim): "advisor评估spm目前支持情况。新增或更新spm相关文档重点阅读cyltabbarcontroller spm瘦身文档评估当前完成情况，需要本仓库支持的情况，制定评分标准以及验收标准给出进一步计划，给出建议由sonnet执行代码实现。"
- Prompt (English): "The advisor evaluates the current SPM support. Add or update the SPM documents, read the CYLTabBarController SPM
  slimming document first, assess what is done and what this repository must support, set a scoring rubric and acceptance
  criteria, give the further plan, and give advice that Sonnet executes as code."
- Earlier prompts of the same work are in [task-log.md](task-log.md) (hot tag badge entry, SPM bullets).
- Status: the evaluation, the rubric and the plan are written (this file); the plan is not executed. The code steps are listed below
  for the session that executes them.

## Task (2026-12-02, owner): claim the CYLTabBarController items that belong here

- Prompt (verbatim): "认领并完成下面属于本仓库的任务来自cyltabbar" followed by the status message of the CYLTabBarController session
  (below, as pasted).
- Prompt (English): "Claim and finish the tasks below that belong to this repository; they come from cyltabbar."
- Pasted message (verbatim, English): "SPM slimming score: 42/100, unchanged. I'm keeping it at 42 because nothing new has passed yet. [...]
  Row 4e: the 1.4.0 switch doesn't count yet. That row needs a whole consumer graph to resolve. [...] 5. Row 4e: build a consumer that
  depends on this package, CYLTableViewPlaceHolder and CYLSearchViewController, plus a 5.9-manifest consumer. Send any needed pins to those
  sessions as SHAs; I won't edit their repositories. [...] Constraints I'm keeping: no tag until the PR 824 head is green, and no pushes to
  `feat/spm-core` or to 813. I'll batch code changes into one push." (The rest of the message is about that repository's own rows 1c, 1d, 2b,
  3d, 4b, 4d, PAG, SVGA and the GIF trait, which are not in this repository.)
- What belongs here: this repository is the third package of the row 4e graph (tab bar, CYLTableViewPlaceHolder, CYLSearchViewController),
  and the consumer of that graph is `Examples/CYLSearchSPM`. So: (1) the Dealloc 1.4.0 switch of this repository (CocoaPods done, see below);
  (2) this repository's manifest names the tab bar head that names Dealloc 1.4.0 (`ee8ed370`) and Dealloc `from: "1.4.0"`; (3) the cold
  consumer check with the whole graph and the pins the other two repositories need, sent to their sessions as SHAs.
- Status: IN PROGRESS (started 2026-12-02). Done and measured locally (Xcode 27.2, iPhone 18 Pro simulator 9F762C22): manifest on tab bar
  `ee8ed370`, PlaceHolder `a1bd423a`, Dealloc `from: "1.4.0"`; Podfiles (root, Flutter iOS) and `cyl.tabbar.ios.commit` (React Native iOS) on
  `ee8ed370`; `pod install` x3, example build, analyze, 163 / 163 unit tests, `pod lib lint`, SPM app self-check with the tab bar override.
  `scripts/pod-lint.sh` now reads a `:tag` pin as well as a `:commit` pin (the Dealloc pin is a tag; the CI job `pod lib lint` of `1820803f`
  would have failed on it). Open: CI of the pushed head; ClassifyMenu's move (owner); the cold resolve with no override (row 1a); the
  Android, HarmonyOS, mini program and Flutter pubspec pins (Windows session).

## What is in place (2026-12-02, tree of `34c47074`)

| Item | State | Evidence |
|:---|:---|:---|
| `Package.swift` at the root, product `CYLSearchViewController`, tools 5.9, every dependency by `revision:` | Done | the file; `swift package describe` was run on 2026-12-02 |
| Source guards (`#if canImport(CYLAnimatedItemViews)`, `Bundle.module` under `SWIFT_PACKAGE`) | Done | `Sources/CYLSearchBar/*.swift`; CocoaPods build unchanged (example build, 163 tests passed on the tree before the repin) |
| Dependencies are fetchable | Done | after the history rewrites of 2026-12-02: ClassifyMenu `f92e79e1` (on its `feat/harmony`), CYLDeallocBlockExecutor `d8d1470a`, CYLTableViewPlaceHolder `b485f23c` (`feat/spm-core`), CYLTabBarController `09e923ae` (`feat/harmony-animated-item-engines`) are reachable from branches; the older ids were not (see [task-log.md](task-log.md)) |
| A package that depends on the core builds for the iOS Simulator | Only with a local override | a probe package with a local CYLDeallocBlockExecutor path, 2026-12-02 (before the repin; not repeated) |
| An SPM-only app | Partly | `Examples/CYLTabBarSPM` takes CYLTabBarController only; it does not use `CYLSearchViewController` |
| Cold remote resolve | **Fails** | CYLTabBarController `09e923ae` names CYLDeallocBlockExecutor at its pre-rewrite `4276a6da` (now `1131f555`), the core needs `d8d1470a`; SwiftPM allows one revision. Moving the tab bar's pin is the owner's decision in that repository (open in its `Swift-Package-On-Demand-Engines.md`) |
| Resources (`Bundle.module`) at runtime | Never run | no test or app reads an image or a string through `Bundle.module` |
| Download size | Not measured | see the rules below |
| CI | None | no SPM step in `ios.yml` (owner's decision to add) |

Known risks to check, not yet checked:

1. `Package.swift` is tools 5.9, which cannot pass `traits:`. At the pinned tab bar commit `09e923ae` (and at `7ddef91a`) the
   tab bar's own `Package.swift` has no traits at all: `lottie-spm` is a plain dependency, so every consumer fetches it (93 MB
   repository, 207.6 MB artifacts in the measurement below). The trait (`Lottie`, tools 6.1) exists only on the tab bar's thin
   mirror `CYLTabBarController-Swift`. The core's code uses no engine (the word appears in one comment), so an engine-free
   consumer is possible in principle; it needs the tab bar, ClassifyMenu and PlaceHolder all on tools 6.1 and `traits: []`.
2. CYLTableViewPlaceHolder's `Package.swift` says its dependency on the `CYLTabBarController` product hid the placeholder image and
   animation (the Lottie engine); this core depends on the `CYLTabBarController` product as well. Check the search screen's placeholder.
3. All three packages name the main repository `CYLTabBarController` (about 291 MB mirror clone after its rewrite). The thin mirror
   `CYLTabBarController-Swift` (2.6 MB) is usable only when all three packages move to it together.
4. This repository's own history holds 465 MB of images on the branch; a consumer's mirror clone downloads them until the images are
   removed from the history (the migration in [instructions/assets.md](instructions/assets.md), not done).

### Result 1: the graph with the tab bar head `ee8ed370` (2026-12-02)

- Manifest (this repository): tab bar `revision: ee8ed37006111ae8be5422730c719463f0fa9f28`, CYLDeallocBlockExecutor `from: "1.4.0"`
  (the tab bar commit requires Dealloc `from: "1.4.0"` itself, so there is one Dealloc requirement and no override for it).
- `sh scripts/ci-spm.sh --udid 9F762C22-... --tabbar-local ../../../ovr/CYLTabBarController` (new option; a blobless clone of the tab bar at
  `ee8ed370` overrides the tab bar revisions that ClassifyMenu and PlaceHolder name): the app builds with a cold package cache and
  `CYLSPM-SELFCHECK OK images=43 missingImages=[] strings=258 missingStrings=[]`; `ci-spm: OK`. Sizes of the fetched mirrors (KB):
  ClassifyMenu 261412, Dealloc 40244, **PlaceHolder 1143120** (its history still holds the images; its owner's row 4a), lottie-spm 93340.
- Without the override, `swift package resolve` (the same manifest, mirrors from the run above) stops with
  `error: cyltabbarcontroller is required using two different revision-based requirements (ee8ed37006111ae8be5422730c719463f0fa9f28 and
  09e923ae40b684ad41b21622d07c9f3ace01a705), which is not supported`. The second requirement is ClassifyMenu `f92e79e1`; PlaceHolder
  `feat/spm-core` (`25ae62b0`) names `7ddef91a`, a third one.
- So row 1a (a cold consumer with no override) needs exactly two moves in the other repositories, each to the same tab bar commit:
  CollectionViewClassifyMenu's `Package.swift` and CYLTableViewPlaceHolder's `Package.swift` (and the CocoaPods pins there) to
  `ee8ed37006111ae8be5422730c719463f0fa9f28` (or whatever tab bar commit is final; this repository follows it). Both sessions are told by SHA.
  Not edited from here.

- Update (same day, after the PlaceHolder session moved its pin, checked through the GitHub MCP): CYLTableViewPlaceHolder `feat/spm-core`
  is at `a1bd423ae5b268a1973f540a36b215ed354bbb17` and its `Package.swift` names the tab bar `ee8ed370`. This repository's `Package.swift`
  now names that PlaceHolder commit (was `b485f23c`, which names an older tab bar). The same `swift package resolve` still stops with the
  same message, and the only other requirement left is ClassifyMenu's `09e923ae`. So row 1a now waits for one move:
  CollectionViewClassifyMenu's `Package.swift` to `ee8ed37006111ae8be5422730c719463f0fa9f28` (its owner's repository). The tab bar
  PR 824 head has moved on to `543073de` (scripts only, reported by the PlaceHolder session); `ee8ed370` stays the revision for all.

- Row 4a, split of the 1.1 GB PlaceHolder mirror (measured in my cache, a mirror made by SwiftPM at about 06:00 UTC; compressed object bytes,
  `git rev-list --objects --disk-usage`): all refs 1.09 GB; branches and tags only 0.53 GB, so the 31 `refs/pull/*` refs hold about 0.55 GB;
  per branch `ci-screenshots` 439 MB (the largest), `feat/spm-core` 94 MB, `master` 91 MB, other branches 27 to 92 MB (shared history), tags 20 MB.
  The PlaceHolder session reported that its `master` is already rewritten and attributed the size to the pull refs; the numbers show the branch
  `ci-screenshots` is the bigger part. It is not a leftover: that repository's `ci-publish-screenshots.sh` and the `screenshots` job commit CI
  screenshots to it on every run (head `ba64e109`, 304 commits and 5309 objects not in master), so deleting or rewriting it changes CI and is a
  force push. Status: **ci-screenshots: owner decision pending** (PlaceHolder session asks its owner); not recorded as unreducible.

- Two follow-ups of the pin move, found in the review of the change: (1) `Examples/CYLTabBarSPM` (the 3-tab SPM-only tab bar sample, README
  "SPM-only app") still names tab bar `09e923ae` in `generate.rb`, its project and its committed `Package.resolved`; the README line about it
  says `09e923ae` again. That commit names an unreachable Dealloc id, so a cold resolve of that sample fails already; regenerate it at `ee8ed370` and
  build it on the own simulator before changing it (superseded: done in Result 3, then Result 5 and Result 6 moved it to the mirror `from:`). (2) The Flutter iOS Podfile now names `ee8ed370` while
  `flutter_cylsearch/example/pubspec.yaml` (`ref:`, shared with Android, Windows-owned) still names `09e923ae`: between the two tab bar commits the
  Flutter plugin has no code change (`git diff --stat 09e923ae ee8ed370 -- CrossPlatform/flutter_cyltabbar`: three example Podfile pins and
  `docs/Flutter-Component.md`), so the split is harmless; no Flutter build was run, only `pod install`.
- Decision (agent, 2026-12-02; the owner can overrule): this repository stays on `ee8ed370`, not `543073de`, because SwiftPM allows one revision per
  package and PlaceHolder `a1bd423a` names `ee8ed370` (the tab bar session says `543073de` changed only scripts). Sources: this section,
  `memory/cylsearch-pins-move-together.md` (move the tab bar pin only with a ClassifyMenu that bundles it; Windows checks the other platforms).

## Result 2: the graph on the tab bar mirror (2026-12-02)

- Trigger: ClassifyMenu `feat/harmony` (PR 32, commits `1f18889e`, `c39362ee`) names `https://github.com/ChenYilong/CYLTabBarController-Swift.git` at `65c6160c24d3fe58b4c4ba5645d1471832d9eaca` (mirror commit that syncs tab bar `543073de`, `traits: []`), with the owner's approval as relayed by two peer sessions (not verified by me). `ee8ed370` is an ancestor of `543073de`, so the package sources are the same.
- Change here: `Package.swift` moved to tools version 6.1 (needed for `traits: []`; `swiftLanguageModes: [.v5]`), the tab bar dependency to the mirror URL and `65c6160c`, ClassifyMenu to `1f18889e1a3af59df81a510ef70db8b2bfeab820`. The Podfiles keep the main repository at `ee8ed370` (CocoaPods names a pod by `:git` and `:commit`; same sources).
- Measured: `swift package resolve --disable-sandbox` with cached mirrors (Swift 6.4.2, Xcode 27) resolves: mirror `65c6160c`, ClassifyMenu `1f18889e`, PlaceHolder `a1bd423a`, Dealloc 1.4.0, lottie-spm 4.6.1, **and also the main repository `CYLTabBarController` at `ee8ed370`**. That second tab bar package comes from PlaceHolder `a1bd423a`, which still names the main URL: a graph holds two tab bar packages with the same products until PlaceHolder moves to the mirror URL and `65c6160c` (its session was told earlier that it is not told to move; that is its owner's decision).
- Not measured: a build of the SPM app on this graph (duplicate products of the two tab bar packages may fail at build or link), a cold resolve without the cache (clone time), `Examples/CYLSearchSPM` (its `generate.rb` override folder is named `CYLTabBarController`; the mirror identity is `CYLTabBarController-Swift`), CI.
- Superseded: PlaceHolder moved to its mirror (Results 4 and 5); the app build and the cold resolve (row 1a) are Result 5.

## Result 3: builds on the tab bar mirror (2026-12-02, macOS 27.3, Xcode 27.2, Swift 6.4.2, own simulator iPhone 18 Pro 9F762C22, clean derived data, git over HTTP/1.1)

- **`Examples/CYLSearchSPM` (core + ClassifyMenu `1f18889e` + mirror `65c6160c` with `traits: []` + Dealloc 1.4.0, PlaceHolder as a local override patched to the mirror)**: `sh scripts/ci-spm.sh --udid 9F762C22-1742-487C-A47B-D251A158CE88 --core local --placeholder-local /private/tmp/xpr/ovr/CYLTableViewPlaceHolder` -> build ok, `CYLSPM-SELFCHECK OK images=43 missingImages=[] strings=258 missingStrings=[]`, 36 min 41 s. The graph holds one tab bar package (the mirror). Fetched (`du -sk`): `CollectionViewClassifyMenu` 261 MB (the largest; its old archive tag), `CYLDeallocBlockExecutor` 40 MB, `CYLTabBarController-Swift` 2.6 MB, package cache 304 MB in total, no Lottie. PlaceHolder (local here) is 1.1 GB when fetched from the remote.
- **`Examples/CYLTabBarSPM` (product `CYLTabBarController` and `CYLBadge`, default traits = Lottie)**: moved to the mirror (`generate.rb`, project and the committed `Package.resolved`: identity `cyltabbarcontroller-swift`, `65c6160c`, Dealloc `1.4.0` instead of `4276a6da`). Cold build: BUILD SUCCEEDED in 19 min 37 s; fetched: Dealloc 40 MB, mirror 2.6 MB, `lottie-spm` 93 MB, cache 190 MB. Launched on the simulator: three tabs, the badge `3` on Messages (screenshot not committed: images live in the image repository, tag `assets`, and have not been uploaded yet).
- **Rive trait through the mirror** (`traits: [.trait(name: "Rive")]`, scratch package `/private/tmp/xpr/trait-test`, product `CYLTabBarController`): `swift package resolve` succeeds: `rive-ios` 6.31.0 (repository 26 MB) and the binary target `RiveRuntime.xcframework.zip` (147.6 MB download, 505 MB extracted, 500 s here), plus the mirror 2.6 MB and Dealloc 40 MB. The binary download failed with "A server with the specified hostname could not be found" inside the agent's sandbox and passed with the sandbox off (a sandbox network limit, not an SPM problem). Resolve only: no app was built with the Rive trait (the Xcode project generator cannot set package traits), so Rive animations are not verified; the default-traits (Lottie) demo launches (see above) but its animation was not inspected either.
- **`ci-spm.sh`** has `--placeholder-local` (and `generate.rb` `CYL_PLACEHOLDER_LOCAL`) for a PlaceHolder revision that is not pushed yet; `CYL_TABBAR_LOCAL` is for a folder named `CYLTabBarController-Swift`.
- **Still open**: PlaceHolder must push the mirror pin (its session has the same edit locally; I sent the `swiftLanguageModes: [.v5]` line), then this repository repins PlaceHolder and runs `ci-spm.sh` with no local override (row 1a); ClassifyMenu's 261 MB repository; `swift package resolve` without any cache was not timed.

## Result 4: the graph on three thin mirrors (2026-12-03, macOS 27.3, Xcode 27.2, own simulator, HTTP/1.1)

- Package.swift: ClassifyMenu mirror `CollectionViewClassifyMenu-Swift` (tag 1.0.0, commit fb76ff73, by `revision:`), tab bar mirror 65c6160c, PlaceHolder mirror `CYLTableViewPlaceHolder-Swift` 618e968f, Dealloc main URL `from: "1.4.0"`. One tab bar package, no local override.
- `sh scripts/ci-spm.sh --core local` on a cold cache: build ok, `CYLSPM-SELFCHECK OK images=43 missingImages=[] strings=258 missingStrings=[]`, **9 min 02 s** (16 min 40 s with the main ClassifyMenu; 36 min 41 s with the main PlaceHolder too).
- `repositories/` (`du -sk`): ClassifyMenu mirror 5 MB (was 261 MB), Dealloc 40 MB, tab bar mirror 2.6 MB, PlaceHolder mirror 1 MB; cache 49 MB (was 306 MB).
- Version requirements: SwiftPM refuses `from: "1.0.0"` on the ClassifyMenu mirror ("is required using a stable-version but depends on an unstable-version package cyltabbarcontroller-swift"), because its tag 1.0.0 names the tab bar by revision. So this package keeps `revision:` for ClassifyMenu and PlaceHolder until they publish tags whose manifests use `from:` (waits for the tab bar tag 1.100.1, commit d5c62923, which names `CYLDeallocBlockExecutor-Swift`). Then in one round: tab bar `from: "1.100.1"`, ClassifyMenu mirror and PlaceHolder mirror `from:`, Dealloc `CYLDeallocBlockExecutor-Swift` `from: "1.4.0"`, never both Dealloc URLs.
- Podspec (owner order 2026-12-03: no commit references, always the newest published dependency): no dependency names a version any more (`CYLDeallocBlockExecutor` lost its `~> 1.4`); comments say that Podfiles name `:git` and `:tag` until the pods are on the trunk.

## Result 5: every dependency by version on the four thin mirrors (2026-12-03, macOS 27.3, Xcode 27.2, own simulator, HTTP/1.1, cold cache)

- Package.swift (owner order: no commit references, newest published release): `CollectionViewClassifyMenu-Swift` `from: "1.0.1"`, `CYLTabBarController-Swift` `from: "1.100.1"` with `traits: []`, `CYLTableViewPlaceHolder-Swift` `from: "2.0.0"`, `CYLDeallocBlockExecutor-Swift` `from: "1.4.0"`. No `revision:`, no local override. Resolved (`Package.resolved` of the app): ClassifyMenu-Swift 1.0.1 (23eda4cc), Dealloc-Swift 1.4.0 (99344902), tab bar mirror 1.100.1 (d5c62923), PlaceHolder-Swift 2.0.0 (bcac92be): one tab bar package, no Lottie.
- `sh scripts/ci-spm.sh --core local`: build ok, `CYLSPM-SELFCHECK OK images=43 missingImages=[] strings=258 missingStrings=[]`, **1 min 47 s** in all (36 min 41 s with the main repositories, 9 min 02 s with revision pins on three mirrors).
- `repositories/` (`du -sk`): ClassifyMenu-Swift 5 MB, tab bar mirror 2.6 MB, PlaceHolder-Swift 1 MB, Dealloc-Swift 0.1 MB; cache **8.9 MB** (306 MB before the mirrors). Row 1a is met: a cold resolve of the whole graph, with no local override.
- This supersedes the "keeps `revision:`" text of Result 4: the tags that make `from:` possible exist since 2026-12-03 (ClassifyMenu-Swift 1.0.1, PlaceHolder-Swift 2.0.0, tab bar mirror 1.100.1). An integrator can now require this package by version once it has a tag (0.1.0, which also tags the mirror `CYLSearchViewController-Swift`).
- `Examples/CYLTabBarSPM` (products `CYLTabBarController` and `CYLBadge`, default traits) on `from: "1.100.1"`: BUILD SUCCEEDED, cold, 37 s of build time after the downloads; resolved tab bar mirror 1.100.1, Dealloc-Swift 1.4.0, lottie-spm 4.6.1; `repositories/`: Dealloc-Swift 0.1 MB (was 40 MB), tab bar mirror 2.7 MB, lottie-spm 93 MB.
- Not run: an app that requires `CYLSearchViewController` itself by version from the mirror (needs the 0.1.0 tag first); the default-trait (Lottie) and Rive builds of this core.

## `git grep` of the dependency references (2026-12-03, owner: "write each project's git grep output into the document")

Run at the working tree of `release/0.1.0` (this pull request; `master` still has the old manifests until it is merged). Purpose: show that no manifest of the iOS core names a main repository or a commit where a mirror or a release belongs.

```text
$ git grep -n "CYLDeallocBlockExecutor" -- Package.swift CYLSearchViewController.podspec Podfile Examples ':(glob)CrossPlatform/**/Podfile' ':(glob)**/Package.swift'   (pbxproj and Package.resolved left out)
CYLSearchViewController.podspec:42:  # CYLDeallocBlockExecutor's life cycle events (didEnterScreen of a UIView, and the app becoming active while on s
CYLSearchViewController.podspec:44:  s.dependency 'CYLDeallocBlockExecutor'
CrossPlatform/flutter_cylsearch/example/ios/Podfile:47:  # The badge of CYLTabBarController needs CYLDeallocBlockExecutor 1.4 (1.4.0, on the trunk: a 
CrossPlatform/flutter_cylsearch/example/ios/Podfile:48:  pod 'CYLDeallocBlockExecutor'
CrossPlatform/react-native-cylsearch/example/ios/Podfile:27:  # The badge of CYLTabBarController needs CYLDeallocBlockExecutor 1.4 (1.4.0, on the trun
CrossPlatform/react-native-cylsearch/example/ios/Podfile:28:  pod 'CYLDeallocBlockExecutor'
Examples/CYLSearchSPM/generate.rb:5:#   CYL_DEALLOC_LOCAL=/path/to/CYLDeallocBlockExecutor  a local checkout of that package at the revision the core 
Examples/CYLTabBarSPM/generate.rb:3:# CYLTabBarController-Swift is the source mirror of CYLTabBarController (about 2.7 MB instead of 291 MB); version 
Package.swift:8:// CollectionViewClassifyMenu-Swift, CYLTabBarController-Swift, CYLTableViewPlaceHolder-Swift and CYLDeallocBlockExecutor-Swift, a few
Package.swift:26:        .package(url: "https://github.com/ChenYilong/CYLDeallocBlockExecutor-Swift.git", from: "1.4.0"),
Package.swift:36:                .product(name: "CYLDeallocBlockExecutor", package: "CYLDeallocBlockExecutor-Swift"),
Podfile:29:  # CYLTabBarController's badge needs CYLDeallocBlockExecutor 1.4 (1.4.0, on the trunk: a plain pod, newest release) (as CollectionViewClas
Podfile:30:  pod 'CYLDeallocBlockExecutor'

$ git grep -nE "revision:|:commit|'revision'|branch:" -- Package.swift Podfile 'CrossPlatform/*/example/ios/Podfile' 'Examples/*/generate.rb'
CrossPlatform/flutter_cylsearch/example/ios/Podfile:50:  pod 'CYLTableViewPlaceHolder', :subspecs => ['Core', 'Lottie'], :git => 'https://github.com/C
CrossPlatform/react-native-cylsearch/example/ios/Podfile:30:  pod 'CYLTableViewPlaceHolder', :subspecs => ['Core', 'Lottie'], :git => 'https://github.
Examples/CYLSearchSPM/generate.rb:35:  ref.requirement = { 'kind' => 'revision', 'revision' => ENV.fetch('CYL_CORE_REVISION') }
Podfile:15:  pod 'CYLTableViewPlaceHolder', :subspecs => ['Core', 'Lottie'], :git => 'https://github.com/ChenYilong/CYLTableViewPlaceHolder.git', :com

$ git grep -nE "CYLDeallocBlockExecutor\.git|CollectionViewClassifyMenu\.git|CYLTableViewPlaceHolder\.git|CYLTabBarController\.git" -- Package.swift 'Examples/*/generate.rb'
(no match: `Package.swift` and the generators name no main repository URL)
```

Reading: `Package.swift` names only the four mirrors, all by `from:`; the Dealloc main URL is gone from it (it was `CYLDeallocBlockExecutor.git` `from: "1.4.0"` until `bfa2b6e8`). The three `CYLTableViewPlaceHolder` lines are the one documented exception (docs/instructions/cyl-tabbar.md: tag 1.1.0 has no Core and Lottie subspecs; 2.0.0 will); `Examples/CYLSearchSPM/generate.rb` line 35 pins the revision of THIS core for the `--core remote` test, not a dependency. The other projects (ClassifyMenu, PlaceHolder, tab bar, Dealloc) write their own output in their documents.

## CocoaPods side by side (row 4c)

Linux session, 2026-12-04, HTTP/1.1, `du -sk` of each clone (working tree plus `.git`). The configuration is the root Podfile of `master` (read with `git show master:Podfile`; the file is gone from this branch): `CYLTableViewPlaceHolder` commit `97b6093b` (full clone, then checkout), `CollectionViewClassifyMenu` tag 1.0.0, tab bar main repository tag 1.100.0 (used by four pods), `CYLDeallocBlockExecutor` 1.4.0. `--depth 1 --branch <tag>` for tags, as CocoaPods does. This is what the sources occupy, not a `pod install` run: CocoaPods tools were not available here, and CocoaPods may clone the tab bar once per pod.

| Source | CocoaPods (KB) | SwiftPM mirror (KB) |
|:---|--:|--:|
| CYLTabBarController (4 pods) | 167992 (one clone) | 2688 |
| CYLTableViewPlaceHolder | 625732 | 1064 |
| CollectionViewClassifyMenu | 76480 | 5104 |
| CYLDeallocBlockExecutor | 29504 | 124 |
| This repository (path pod, already local) | 0 | 228 |
| Total | 899708 | 9208 |

The SwiftPM total is about 1 % of the CocoaPods one. TODO: repeat with `pod install` on macOS and keep both numbers.

## Linux check of the manifests (2026-12-04, Linux x86_64, Swift 6.1.3, cold scratch path, HTTP/1.1)

Toolchain: the official `swift:6.1-noble` image layers, unpacked by hand into a chroot (no Docker daemon here; `download.swift.org` is blocked, the registry is not). UIKit does not exist on Linux, so nothing was compiled; this checks manifests and dependency resolution only.

| Check | Result |
|:---|:---|
| `swift package dump-package` and `describe`: root `Package.swift`, `CrossPlatform/flutter_cylsearch/ios/cyl_search_view_controller/Package.swift`, `CYLSearchExample/Packages/ExampleDependencies/Package.swift` | All three parse (tools 6.1.0); ranges as documented above |
| `swift package resolve` of the root manifest, empty scratch path | Resolves: ClassifyMenu-Swift 1.0.1, tab bar mirror 1.100.2, PlaceHolder-Swift 2.0.0, Dealloc-Swift 1.4.0, plus `lottie-spm` 4.6.1 and `rive-ios` 6.31.0; binary artifacts download (Lottie 208 MB, Rive 505 MB extracted) once the proxy CA is in the toolchain's certificate file |
| README consumer (`CYLSearchViewController-Swift` `from: "0.1.0"`, a new empty package) | Resolves the same set at 0.1.0; `repositories/`: this mirror 268 KB, PlaceHolder-Swift 1104 KB, tab bar mirror 2692 KB, ClassifyMenu-Swift 5120 KB, `rive-ios` 26300 KB, `lottie-spm` 93388 KB |

Finding: with Swift 6.1.3 the graph still fetches `rive-ios` and `lottie-spm` (and their binary artifacts) although the core asks for `traits: []`; Result 5 and Result 7 (Xcode 27.2, Swift 6.4) measured no Lottie in the engine-off graph. So the engine-off size win depends on the toolchain. It also explains the cold-cache CI failure of run 47257681133 (Xcode 26.6: `binary target 'Lottie' could not be mapped to an artifact`): a cold CI resolve downloads both binary artifacts. TODO: check on macOS with Xcode 26.6 whether a cold resolve fetches them, and whether `traits: []` should be dropped from the claim for older toolchains. Also seen: `swift package describe` of a checkout without a `build` folder warns `Invalid Exclude '/work/build'` (the root manifest excludes `build`); harmless for consumers.

### Swift 6.2.3 on Linux, same checks (2026-12-04, `swift:6.2-noble` layers in a chroot, cold scratch path, HTTP/1.1)

| Check | Swift 6.1.3 | Swift 6.2.3 |
|:---|:---|:---|
| README consumer (`CYLSearchViewController-Swift` `from: "0.1.0"`): repositories fetched | the five mirrors, `lottie-spm` 93380 KB, `rive-ios` 26240 KB | the same seven, identical sizes |
| Root manifest resolve: binary artifacts downloaded | Lottie 208 MB and Rive 505 MB | none (`artifacts/` empty) |

So on 6.2.3 `traits: []` stops the binary downloads but not the clone of the two repositories (119 MB together); on 6.1.3 it stops neither. Xcode 26.6 is expected to carry Swift 6.2.x (not checked on the runner). If so, the cold-cache CI failure ("binary target 'Lottie' could not be mapped to an artifact", run 47257681133) is NOT explained by a binary download on 6.2; the Lottie package is still resolved, so the failure can still come from the artifact name or a partial cache, which is what the tab bar session's Q6 answer allows. This weakens the earlier guess that the failure is a plain cold download. TODO: a macOS run with Xcode 26.6 (`xcodebuild -resolvePackageDependencies`, empty `-clonedSourcePackagesDirPath`) to see whether the runner downloads `Lottie.xcframework.zip`.

### Integrator reply of the CYLTabBarController session (2026-12-04, pasted by the owner; its write-up: `Swift-Package-On-Demand-Engines.md`, "Consumer troubleshooting")

- RAN on Linux by that session (`scripts/spm-trait-resolve.sh`, mirror exact 1.100.2 by URL, `traits: []`): Swift 6.1.2 fetched `lottie-spm` 93 MB, `rive-ios` 26 MB and both binaries (208 MB, 505 MB); 6.2.3 fetched the `lottie-spm` repository only (no binary, no `rive-ios`); 6.3.1 fetched only the mirror and Dealloc (about 2.8 MB); Xcode 27.2 clean. Resolve-only; nothing built.
- Difference from this repository's 6.2.3 run (above): the README consumer fetched `rive-ios` 26 MB as well. Not explained: this graph goes through the core, ClassifyMenu-Swift and PlaceHolder-Swift, which may ask the tab bar mirror for its default traits; the tab bar's run required the mirror directly. Checked in the next bullet: none does.
- Checked (READ, the checked-out manifests of the 6.2.3 run above, mirror tag 1.100.2): the core, ClassifyMenu-Swift and PlaceHolder-Swift all require the tab bar mirror with `traits: []`; no one enables the `Rive` trait, and no manifest other than the mirror names `rive-ios` or `lottie-spm`. So the extra `rive-ios` clone on 6.2.3 is not asked for by a trait. The mirror's tag 1.100.2 does declare `lottie-spm` (`from: "4.5.1"`) and `rive-ios` (`from: "6.29.0"`) in its top-level `dependencies:`, and gates only the target dependencies (lines 142, 158, 200, 215), which confirms the tab bar session's Q1 for the tag itself. Why 6.2.3 pruned `rive-ios` in its run and not in this graph is open (a graph with several requirements for one package is the only difference known).
- Symptom B (Xcode 26.x "could not be mapped"): not reproduced, not diagnosed by that session; Xcode 26.x never measured there. It asks for `xcrun swift --version`, the resolved `lottie-spm` version, `du -sk repositories artifacts` and the verbose resolve log from the runner. `scripts/unit-tests.sh` now prints the Swift version, and on a failed resolve the last 15 lines and the two sizes (CI evidence for the next cold run; not run on a Mac).
- No re-tag of 1.100.2; a structural fix (one package per engine, empty default trait) is the owner's decision for a future tag.

### Why the cold Unit tests job fails (2026-12-04, CI evidence, Xcode 26.6 runner)

- Run 47257681133 (pull request 26 merge ref, no cache): `Unit tests` failed at package resolution, and again on a re-run of the failed job (attempt 2, 20:37 UTC, same message, 33 s after the job began): the failure is repeatable, not a transient download.
- The same job passed with no cache on `a5f1aafa` (run 47244278994) and with a restored cache later. Between them, commit `9c6a245` turned the `Rive` trait on in `CYLSearchExample/Packages/ExampleDependencies/Package.swift` (traits `["Lottie", "Rive"]`), so a cold resolve now needs both binary packages (`lottie-spm` Lottie and `rive-ios` RiveRuntime). Every green unit-tests run since then had a restored cache. This is a correlation from the logs, not a proven cause. The retry did help, see the result below.
- **Result (run 47420835457, `becb250`, cold cache key `v2`, Xcode 26.6): the retry fixes it.** Attempt 1 of the pre-resolve failed with the same message (`artifacts` folder empty, `repositories` 128628 KB); attempt 2, 25 s later, resolved `RiveRuntime` (rive-ios 6.31.0) and `Lottie` (lottie-spm 4.6.1), and the 163 tests ran with 0 failures. So the first cold resolve on Xcode 26.6 fails and a second one succeeds; the earlier failing runs (47257681133, both attempts) ran code without the pre-resolve step, which is why re-running that job could not pass. Why the first resolve fails is still unknown.
- Next evidence: the unit-tests cache key was bumped to `v2` (a cold run on the next push), and `scripts/unit-tests.sh` now prints the artifacts folder and the filtered verbose log when resolution fails; both logs are uploaded with the `unit-tests-log` artifact. H1 (`scripts/spm-cold-resolve.sh`) gives the same data on a Mac.

### Answers of the CYLTabBarController session (2026-12-04, Linux, read-only; its checkout is branch HEAD `eff05200`, not mirror tag 1.100.2)

- Q1 (READ, working tree): `lottie-spm` `from: "4.5.1"` and `rive-ios` `from: "6.29.0"` are unconditional in the top-level `dependencies:`; traits gate only target dependencies. SwiftPM cannot make a package declaration trait-conditional. The mirror's 1.100.2 file was not read (recalled as the same shape).
- Q2 (RAN, `scripts/spm-trait-resolve.sh` in that repository): Swift 6.1.2 prunes nothing; 6.2.3 prunes, but a remote dependency with `traits: []` still gets the default Lottie trait; 6.3.1 and Xcode 27.2 (6.4.2) are clean. No cold resolve with Xcode 26.x was ever run.
- Q3 (reasoning, not run): on Swift 6.1 to 6.3 the only way is to remove the engines from the base package's `dependencies:`: one mirror package per engine (for example `CYLTabBarController-Lottie`, `-Rive`). An empty default trait also fixes 6.2 but reverses the 2026-12-02 owner decision (D15 there) and makes Lottie opt-in.
- Q4: registration is the `+load` of `CYLLottieTabBarItemAnimator.m:76` and siblings (Rive, PAG, SVGA, GIF); whether `CYLAnimatedItem` alone registers none is not confirmed.
- Q5: PAG and SVGA traits are on `feat/harmony-animated-item-engines` (PR 824, `eff05200`, "not verified yet"); tag 1.100.3 is not published (its CI gate, SonarCloud "Security Rating on New Code", failed on `06ad6e1f` and `c5461dae`; player work needs a Mac).
- Q6 (recalled): the "could not be mapped to an artifact" message is a known SwiftPM artifact-name mismatch, possible with two resolved variants of lottie-spm or a partial cache; not reproduced on Xcode 26.x, no verified workaround.
- Q7: published tags are immutable; a new layout ships as a new tag.
- Reading for this repository: the Xcode 26.6 runner (Swift 6.2 line, inferred, not checked) is in the range where the tab bar's measurement says `traits: []` is not honored for a remote dependency, which fits the CI failure; both 6.1.x results agree. Open for the owner: D15, tag 1.101.0 versus a new package layout, the Sonar gate cause, a Mac to run the Xcode 26.x cold resolve.

## Result 8: macOS test batch (2026-12-05, macOS 27.3, Xcode 27.2 27B52, Swift 6.4.2, CocoaPods 1.17.0)

Xcode 26.6 is not installed on this Mac. A first cold attempt inside the command sandbox failed on a write to
`~/Library/Caches/org.swift.swiftpm` (not a package error) and is not counted. The counted runs share SwiftPM's manifest cache
under `~/Library/Caches`; "cold" means empty `SourcePackages`, package cache and derived data. The H2 and H3 downloads ran at
the same time, so run times are not comparable.

### H1: cold resolve (`bash scripts/spm-cold-resolve.sh <new folder>`): PASS on 27.2, NOT RUN on 26.6

| Run | Exit | `repositories` KB | `artifacts` KB | `checkouts` KB |
|:---|--:|--:|--:|--:|
| cold 1 | 0 | 128636 | 712436 | 523412 |
| cold 2 | 0 | 128636 | 712436 | 523416 |
| `REUSE=1` on cold 1 | 0 | 128636 | 712436 | 523412 |

Resolved: `lottie-spm` 4.6.1, `rive-ios` 6.31.0, tab bar mirror 1.100.2, ClassifyMenu-Swift 1.0.1, PlaceHolder-Swift 2.0.0,
Dealloc-Swift 1.4.0. No "could not be mapped" line. Script fixed before the runs: own `-packageCachePath` and
`-derivedDataPath` (the shared cache would have made the second run warm), `REUSE=1` added (the script refused an existing folder).

Why the first resolve fails on Xcode 26.6 (symptom seen again on a cold cache in CI run 47498616617; the explanation below is a guess, the root cause is unexplained):

- The runner's Swift is **6.3.3** (job 145348957461), not 6.2.x as assumed above.
- Failing attempt 1: `'rive-ios'` unresolved, then `binary target 'Lottie' could not be mapped to an artifact`;
  `repositories` 128628 KB (a full resolve here: 128636 KB) and `artifacts` 0. So every repository was fetched and the failure
  comes before any binary artifact is downloaded. Attempt 2, 25 s later, updates `lottie-spm` and `rive-ios` and succeeds.
- The core alone (job 145348957358, root manifest, `traits: []`) resolved without fetching either repository. The failure is
  therefore specific to the example graph, where `ExampleDependencies` turns the `Lottie` and `Rive` traits on.
- Hypothesis: on the first pass SwiftPM maps a trait-enabled binary target before the artifact of the just-fetched package is
  registered; the second pass finds the fetched repositories. Unproven: no verbose log of a failing first attempt exists.
- Run 47451697477 (commit `5dd8352`): `Example build and analyze` and `Example screenshots` failed this way, because only
  `scripts/unit-tests.sh` retried. Both example scripts now call `scripts/resolve-packages.sh` (UNVERIFIED).
- To capture the failing log: apply `docs/todo/20261204/cold-resolve-job.patch` (needs a push token with `workflow` scope).

### H2: `bash scripts/measure-cocoapods-size.sh master` (`a1e2ee5`): PASS, `pod install` exit 0, 13 dependencies, 12 pods

| `du -sk` (KB) | `Pods/` |
|:---|--:|
| CollectionViewClassifyMenu | 5912 |
| CYLTabBarController | 3144 |
| CYLTableViewPlaceHolder | 3080 |
| lottie-ios | 1880 |
| Protobuf | 1556 |
| CYLUtils | 1544 |
| CYLAnimatedItem | 788 |
| SSZipArchive | 528 |
| CYLBadge | 388 |
| SVGAPlayerLite | 292 |
| CYLDeallocBlockExecutor | 120 |
| **`Pods/` total** (with project files) | **20652** |

CocoaPods home after the install: 23152 KB (`cache` 19500, `repos` 3652). These are disk sizes after CocoaPods removed its git
clones, not downloaded bytes, so they do not replace the clone-based row 4c figures (899708 KB against 9208 KB). Script fixed:
the cache paths are `<CP_HOME_DIR>/cache`.

### H3: React Native iOS with tab bar tag 1.100.0: PASS (build only, app not launched)

`sh scripts/fetch-cyltabbar.sh` ("CYLTabBarController tag 1.100.0"), `yarn install` (Node 22.23.4), `pod install` (103
dependencies, 102 pods), `xcodebuild build ... -destination 'generic/platform=iOS Simulator'`: **BUILD SUCCEEDED**. No missing
symbol; the two edits stay. `Podfile.lock` was behind the Podfile (ClassifyMenu by commit instead of tag 1.0.0) and is updated.

### H4: not applied

`git ls-remote --tags`: tab bar mirror newest 1.100.2, `CYLSearchViewController-Swift` newest 0.1.0.

### H5: not written

Needs the owner's authorization to read the tab bar manifest outside this project, and tag 1.100.3.

### H6: Flutter iOS build: NOT VERIFIED (stalled)

`flutter build ios --simulator --debug` (Flutter 3.47.9, Dart 3.13.7, Xcode 27.2) in `CrossPlatform/flutter_cylsearch/example`:
the log stayed at `Running pod install...` from 14:41 to 14:56 NZDT with no output, and the run was stopped. No `Runner.app`
was built. The cause was not diagnosed then. The React Native half of row 5a is H3 (PASS). DONE: rerun, see "H6 rerun" below.

### H6 rerun: Flutter iOS build: PASS (2026-12-05 16:39 NZDT)

Supersedes the NOT VERIFIED entry above. macOS 27.3, Xcode 27.2 (27B52), Flutter 3.47.9, Dart 3.13.7, CocoaPods 1.17.0, git over HTTP/1.1.
The plugin builds in CocoaPods mode (`enable-swift-package-manager: false` in the example's `pubspec.yaml`), so this proves the CocoaPods path, not SwiftPM.

- `pod install --verbose` in `example/ios`: `Pod installation complete! There are 20 dependencies from the Podfile and 17 total pods installed.`
- `flutter build ios --simulator --debug -v`: `** BUILD SUCCEEDED **`, `Built build/ios/iphonesimulator/Runner.app`; the app holds `flutter_cylsearch_privacy.bundle`. Not launched.
- Measured: under `flutter build -v` nothing was printed for 900 s after `Running pod install...`; the direct `pod install --verbose` then printed steadily and finished in about 12 minutes (16:25 to 16:37). No pod stalled: the guard stopped a working install that Flutter ran silently. Slow first downloads as the reason for the duration is inferred.
- The Flutter SDK sits behind a link to another volume, so `flutter` ran outside the command sandbox. The local SDK rewrites `pubspec.lock`; that change was not committed.

### Owner decision and answers (2026-12-05, later)

- Owner (verbatim): "fix use what we have on this macos , ignore version , just use what we have"; and earlier "i authorize you to read the tab bar manifest, if that session does not answer C."
- **H1:** done on Xcode 27.2; the Xcode 26.6 run is waived by the owner. The 26.6 cause above stays inferred from CI logs.
- **H4:** not applicable by the owner's decision: the floors are already the newest published versions (tab bar mirror 1.100.2, `CYLSearchViewController-Swift` 0.1.0), which Result 7 ran with `ci-spm.sh --core remote`. The patch stays unapplied; applying it breaks every resolve.
- **H5:** read `Package.swift` of CYLTabBarController branch `feat/harmony-animated-item-engines` at `1bd55fc2`. Traits `PAG` and `SVGA` (off by default) exist there only; products `libpag` (package `pag-ios`, from 4.5.106) and `SVGAPlayerLite` (package `SVGAPlayer-Lite`, from 1.0.8). Mirror 1.100.2 has only `Lottie` and `Rive`, so the versions published today cannot carry H5. The after-tags patch now names the four traits (UNVERIFIED); no demo code is written that would compile to nothing.

Task "fix, use what we have" (logged after the work). Acceptance 100 = the four pasted TODOs closed or waived by the owner; 60 = H6 run. Status: DONE except the retry proof: H1 26.6 waived, H6 PASS, link step seen in CI run 47472224197, H4/H5 not applicable until a newer tag; the retry is unproven (`docs/CI-CD.md`). DONE 2026-12-05: retry proven in CI run 47498616617.

## Measurement rules (copied from the tab bar's rubric, fixed before measuring)

- Cold cache: a new `-clonedSourcePackagesDirPath`, a new `-packageCachePath` and no `Package.resolved`; the shared SwiftPM cache is
  not cleared (other sessions use it).
- Sizes are reported separately: `du -sk` of `repositories/`, `artifacts/`, `checkouts/` and the cache folder, per repository.
- The final numbers come from a consumer of a remote URL, never from a local path.
- A row scores only when its command and its output are in a document.
- Always build through a consumer package or an app project; never run an unscoped `xcodebuild` in the repository root (a root
  `Package.swift` beside an xcodeproj and a workspace can take over).

## Scoring rubric (100 points, set 2026-12-02)

| # | Criterion | Pts | Now | Pass condition and what is missing |
|:--|:--|--:|--:|:--|
| 1a | A cold remote-URL consumer resolves with no override | 10 | 10 | cold resolve of the real mirror `CYLSearchViewController-Swift` `from: "0.1.0"` in an empty cache: 5 packages, no override (2026-12-03, Result 5 and the consumer check) |
| 1b | Every pin is fetchable the way its tool fetches (also the example's `Package.resolved`) | 4 | 4 | every manifest names a tag or `from:`; `Examples/CYLTabBarSPM` `Package.resolved` names tab bar mirror 1.100.2 (`Examples/CYLSearchSPM --core remote` takes the mirror by version since 2026-12-04, so no `revision` pin is left in the SwiftPM files) |
| 1c | One tab bar URL and one CYLDeallocBlockExecutor revision across this repository, ClassifyMenu, PlaceHolder (tab bar row 4e) | 6 | 6 | one tab bar mirror package and one Dealloc-Swift package in the cold resolve with ClassifyMenu-Swift 1.0.1 and PlaceHolder-Swift 2.0.0 (Result 5, Result 6) |
| 2a | The product builds for the iOS Simulator through a consumer package | 6 | 6 | the mirror consumer (package scheme) and `Examples/CYLSearchSPM` build for the iOS Simulator with remote dependencies only |
| 2b | An SPM-only Xcode app builds with `CYLSearchViewController` | 6 | 6 | `Examples/CYLSearchSPM` with `--core remote` builds, passes the self-check and launches with the core from the mirror `from: "0.1.0"` and no local package (Result 7) |
| 2c | Every scripted `xcodebuild` is scoped with `-workspace` or `-project` | 3 | 3 | `scripts/ci-build-example.sh` ran green with the root `Package.swift` present (2026-12-02) |
| 3a | The SPM app shows the search screen (bar, tag list, placeholder) in light and dark, with labeled screenshots | 10 | 10 | search bar and tag list in light and dark ([screenshot, iOS Simulator iPhone 18 Pro iOS 27.2, Xcode 27.2 SDK, 2026-12-04 CST, commit ec8612ee](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-sim-iphone18pro-ios272-20261204-spm-mirror-tags-engine-off-on-at-2158c016.png), 2026-12-04); the placeholder in light and dark in the 2026-12-02 shot |
| 3b | A test proves every image and string the core uses resolves through `Bundle.module` | 7 | 7 | `-CYLSelfCheck`: 43 image files and 258 string keys (en, zh-Hans, ja) resolve through `CYLSearchResources` and `Bundle.module` (`ci-spm.sh`, 2026-12-02) |
| 3c | Tags animate with the engine on and stay static without it; both run without a crash | 8 | 4 | engine off (`traits: []`) and engine on (the tab bar mirror with default traits, `lottie-spm` in the graph): both build, pass the self-check, launch and show tags (Result 7). Not scored: the animation half. The core has an engine path (`CYLSearchBarItem` animated icon file: Lottie, PAG, Rive, SVGA, GIF, drawn by a `CYLTagButton`; `Sources/CYLSearchBar/CYLSearchBarView.swift`, `grep -rniE 'CYLAnimatedItemViews|lottie|rive|svga|pag'`), and the demo app does not exercise it, so neither "animates" nor "stays static" was observed |
| 4a | This repository's cold share after the images left its history: at most 10 MB scores 8, at most 50 MB scores 4 | 8 | 8 | 228 KB `repositories/` clone of `CYLSearchViewController-Swift`, the URL a consumer uses (see the 2026-12-04 amendment under this table) |
| 4b | The tab bar comes through the thin mirror, all three packages on one URL | 6 | 6 | the tab bar comes through `CYLTabBarController-Swift` (CYLAnimatedItem, CYLBadge: one URL, one package), also inside ClassifyMenu-Swift and PlaceHolder-Swift |
| 4c | Totals per repository, side by side with CocoaPods for the same configuration | 6 | 5 | `repositories/` of the cold consumer of the real mirror, measured with `du -sk` (2026-12-04): ClassifyMenu-Swift 5104 KB, tab bar mirror 2688 KB, PlaceHolder-Swift 1064 KB, this mirror 228 KB, Dealloc-Swift 124 KB, 9208 KB in all (not the cache, which is `repositories/` plus checkouts). CocoaPods side by side: see "CocoaPods side by side (row 4c)" below, measured with plain `git clone`, not through `pod install` (missing 1 point) |
| 5a | CocoaPods unchanged: lint, build, analyze, 163 tests, Flutter and React Native iOS | 6 | 5 | locally after the repin: example build and analyze exit 0, 163 tests 0 failures; CI of pull request 20 green incl. `pod lib lint`; Flutter and React Native iOS not run |
| 5b | `scripts/ci-spm.sh` passes locally and asserts the size limits (the `ios.yml` step is the owner's call) | 6 | 6 | `scripts/ci-spm.sh --core remote` exits 0 with the size assertion (228 KB, limit 50 MB), engine off and engine on (Result 7) |
| 5c | The README snippet works when pasted into a fresh consumer | 4 | 4 | the README snippet (`from: "0.1.0"`, product `CYLSearchViewController`) was pasted into a fresh consumer package: it resolved from the real mirror and `xcodebuild build` of that consumer for the iOS Simulator gave BUILD SUCCEEDED (2026-12-04, simulator iOS 27.2); the CocoaPods block of the README was not run on its own |
| 5d | Every number has its conditions, measured and untested results are apart, stale claims are fixed | 4 | 4 | Results carry their conditions; the sentences made false by the 0.1.0 release are marked superseded (2026-12-04); open gaps: 3c animation not exercised, 4c, 5a |

**Score on 2026-12-02: 13 / 100 at `de822ba9`; 36 / 100 after the app, the self-check and `ci-spm.sh` (2b +4, 3a +6, 3b +7, 4c +2, 5b +4).**

**Score on 2026-12-04: 94 / 100** (92 plus 4c +2 from the table "CocoaPods side by side")  
**Earlier the same day: 92 / 100** (after Result 7; the earlier step was 72) (rows changed: 1a +10, 1b +2, 1c +6, 2a +3, 2b +1, 4b +6, 4c +1, 5a +2, 5c +4, 5d +1; rows 3a, 3c, 4a, 5b unchanged). Left: 3a (tag list in the SPM app, dark mode), 3c (engine on and off), 4a (this repository's own cold share), 5b (remote mode of `ci-spm.sh` with the size assertion), CocoaPods side by side (4c), Flutter and React Native iOS (5a), the CocoaPods block of the README run on its own (5c). The tab bar session scores its own rubric (row 4e); not re-run here.

Accepted differences (no deduction when documented): no version tags (the owner's call), so consumers use `revision:` or `branch:`;
no Rive, PAG or SVGA under SPM yet; closed pull request references keep old images in a mirror clone because GitHub makes them
read-only.

Amendment 2026-12-04 to row 4a (agent decision, owner may overrule): the row says "after the images left its history", written when the
SPM URL was this repository. The history rewrite did not happen on `master`; consumers now use the source mirror, which holds no images. The
measurement rule "the final numbers come from a consumer of a remote URL" therefore measures the mirror. The main repository is not smaller.

## Measured: a cold consumer, local core (2026-12-02, `scripts/ci-spm.sh`)

Conditions: Xcode 27.2, the app `Examples/CYLSearchSPM` with the core as a local path (`../..`, tree of `fe52454a`) and a local
CYLDeallocBlockExecutor at `d8d1470a`; fresh `-clonedSourcePackagesDirPath` and `-packageCachePath` (the shared cache untouched), no
`Package.resolved`; the network of this Mac; `du -sk`. The core itself is not fetched in this mode, so row 4a is not measured.

| Folder | KB | Note |
|:---|--:|:---|
| `repositories/CYLTableViewPlaceHolder-*` | 1,143,012 | mirror clone, the largest; old pull request references still hold the pre-rewrite history |
| `repositories/CYLTabBarController-*` | 276,760 | main repository (the thin mirror is 2.6 MB) |
| `repositories/CollectionViewClassifyMenu-*` | 254,240 | |
| `repositories/lottie-spm-*` | 93,340 | |
| `artifacts/lottie-spm` | 207,584 | the Lottie XCFramework |
| `checkouts/` (ClassifyMenu 53,700; tab bar 116,900; PlaceHolder 64,612; lottie 288) | 235,500 | |
| `cache` | 1,821,248 | |

Result: the consumer builds and its self-check passes (`CYLSPM-SELFCHECK OK images=43 strings=258`). Download size is far above the
tab bar's own target (at most 50 MB for the library): the three sibling repositories are the cost, not this one. Slimming
CYLTableViewPlaceHolder and ClassifyMenu is those repositories' decision (reported, not done).

## Dealloc 1.4.0 tag (2026-12-02)

CYLDeallocBlockExecutor `1.4.0` exists (`7c636dde`, the merge of its PR #39; it contains `d8d1470a`; library sources differ: the Objective-C
entry points of 1.3.0 are back). The CocoaPods side moved: the root Podfile and the Flutter iOS and React Native iOS Podfiles name
`:tag => '1.4.0'` instead of `:commit => d8d1470a` (`pod install` x3 installs 1.4.0; example build succeeded, 163 / 163 unit tests, 2026-12-02).
The SwiftPM side stays on `revision: d8d1470a...` on purpose: the tab bar (`0e9d4603` is its head now), ClassifyMenu and PlaceHolder still
name that revision, and SwiftPM takes one requirement per package, so `from: "1.4.0"` here would conflict until all of them move to the tag.
That move is each repository owner's decision; then the core's `Package.swift` follows and row 1a can be run with no override.

## Acceptance

Update 2026-12-04: row 1c is met (Result 5), so the sentence below that says 60 points are not reachable is superseded.

- **60 points** (rows 1a, 1b, 1c, 2a, 2b, 2c, 3a, 3b, 5a, 5d = 62): a cold remote consumer resolves with no override; an SPM-only app
  with `CYLSearchViewController` builds and shows the search screen in light and dark; the resource test passes; CocoaPods is unchanged.
  **Not reachable without 1c**, which needs the owner's decision on the tab bar's Dealloc pin.
- **100 points**: every row.

## Plan (for the session that executes it; each step ends with its evidence in this file)

Status 2026-12-04: written on 2026-12-02. Steps 2 and 8 are done (every dependency by version on the thin mirrors, Results 5 and 6); the history
rewrite that step 7 waits for was not done on `master` and is no longer needed for SwiftPM consumers; statements below that consumers must use
`revision:` or `branch:` are superseded since tag 0.1.0.

1. Re-check every pin the way each tool fetches it (CocoaPods: `git ls-remote` plus a plain clone; SwiftPM: `git fetch origin <sha>`);
   a partial clone fetches missing commits on demand, so count commits reachable from branches and tags instead of `cat-file -e`.
2. Dealloc alignment (owner, in the tab bar repository): the tab bar's `Package.swift` moves to `d8d1470a39b78c24d7ecfd068d1457730ecfa833`.
   Until then do not claim 1a or 1c. When a tab bar branch names it, run a cold resolve with no override (row 1a).
3. Tools version and trait: find whether the core's tag lists use an animation engine; if not, move to tools 6.1 and `traits: []` on the
   tab bar, else keep 5.9. Check the placeholder image on the search screen (risk 2).
4. (Done 2026-12-02, local-core variant; the remote variant waits for step 2) `Examples/CYLSearchSPM` (reuse `Examples/CYLTabBarSPM/generate.rb`, the scene lifecycle, a local-path dependency for development and a
   remote revision for acceptance): the core's search bar, a tag list and the placeholder; light and dark screenshots, stitched, labeled,
   in the image repository (tag `assets`).
5. (Done: the self-check `-CYLSelfCheck`; the engine on/off check is not) A unit test that reads every image and string name the core uses through `Bundle.module` (row 3b); a runtime check with the engine on
   and off (row 3c).
6. (Done: `scripts/ci-spm.sh`, local mode run once) `scripts/ci-spm.sh`: builds the consumer, checks sizes against the limits above, scopes `xcodebuild` with `-project`. Local only; the
   `ios.yml` step stays the owner's call.
7. Size: after this repository's history rewrite (the migration in [instructions/assets.md](instructions/assets.md)), a fresh
   `git clone --mirror`, then the cold consumer; fill rows 4a and 4c with the CocoaPods numbers for the same configuration.
8. The thin mirror (row 4b) only when ClassifyMenu, PlaceHolder and this package move to it together (owner).
9. Update the README (install snippet and a link here) and this file's score after each step.

Order: step 1, step 3, step 4 and 5 (they do not need the tab bar's decision for the local-path variant), then 2 and 7, then 6, 8, 9.

## Result 6: tab bar mirror 1.100.2 (2026-12-03, Mac-CYLTabBarController request)

- The tab bar mirror tag `1.100.2` (annotated tag `b620fc94`, commit `4bd4fe7`, source PR 824 `eeb010f9`; mirror-only, the main repository has no such tag) stops `CYLAnimatedItemSwift` from importing `CYLUtilsKit` without declaring it, which caused random "Unable to resolve module dependency: 'CYLUtilsObjC'" in downstream SwiftPM builds.
- `Package.swift` now requires the tab bar mirror `from: "1.100.2"`; `Examples/CYLTabBarSPM` too (`Package.resolved` regenerated: tab bar mirror 1.100.2, Dealloc-Swift 1.4.0, lottie-spm 4.6.1). Podfiles are not changed: CocoaPods names the main repository, tag `1.100.0`.
- Cold `scripts/ci-spm.sh --core local` (HTTP/1.1, empty cache, own simulator): build ok, `CYLSPM-SELFCHECK OK images=43 missingImages=[] strings=258 missingStrings=[]`, 2 min 02 s; resolved ClassifyMenu-Swift 1.0.1, Dealloc-Swift 1.4.0, tab bar mirror 1.100.2, PlaceHolder-Swift 2.0.0.
- The released tag `0.1.0` keeps `from: "1.100.1"`; SwiftPM resolves it to 1.100.2 anyway. The new floor ships with the next version.

## Result 7: remote core, engine off and on (2026-12-04, macOS 27.3, Xcode 27.2, own simulator iPhone 18 Pro iOS 27.2 994F7E0D, HTTP/1.1, cold cache)

`sh scripts/ci-spm.sh --udid 994F7E0D-… --core remote` and the same with `--graph full`. Both: build ok; `CYLSPM-SELFCHECK OK images=43 strings=258`, nothing missing; `ci-spm: OK`.

| `du -sk repositories/` (KB) | engine off | engine on |
|:---|--:|--:|
| CollectionViewClassifyMenu-Swift | 5076 | 5076 |
| CYLTabBarController-Swift | 2648 | 2648 |
| CYLTableViewPlaceHolder-Swift | 1060 | 1060 |
| CYLSearchViewController-Swift | 228 | 228 |
| CYLDeallocBlockExecutor-Swift | 120 | 120 |
| lottie-spm | not fetched | 93340 |
| `cache` | 9132 | 102472 |

![Tag suggestions from the SwiftPM mirrors, iOS Simulator iPhone 18 Pro iOS 27.2, Xcode 27.2 SDK, 2026-12-04 CST, commit ec8612ee](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-sim-iphone18pro-ios272-20261204-spm-mirror-tags-engine-off-on-at-2158c016.png)

2026-12-04: row 5a's CocoaPods lint no longer exists; the library check is `scripts/ci-build-core.sh` (docs/instructions/ci-cd.md).

## Feature parity: the podspecs and their Swift package manifests (2026-12-04)

- Prompt (verbatim): "advisor制作表格，写入spm瘦身文档，对比项目根目录中Package.swift 与项目中所有的podspce文件做表格，评估spm迁移后功能保留的完整性评分。制作评分标准，打分，并执定下一步计划与建议交给sonnet执行"
- Prompt (English): "The advisor makes tables and writes them into the SPM slimming document: compare the root Package.swift with every podspec
  file of the project in tables, and score how completely the features are kept after the SPM migration. Make a rubric, score it,
  and set the next plan and advice for Sonnet to execute."
- Evaluated tree: `a5f1aafa` (branch `feat/example-spm`). Tab bar mirror read: 1.100.2. This score is separate from the slimming
  score above (92/100), which is unchanged.

### Which manifest replaces which podspec

| Podspec | Manifest |
|:---|:---|
| `CYLSearchViewController.podspec` (core) | root `Package.swift` |
| `CrossPlatform/flutter_cylsearch/ios/cyl_search_view_controller.podspec` | `CrossPlatform/flutter_cylsearch/ios/cyl_search_view_controller/Package.swift` |
| `CrossPlatform/react-native-cylsearch/Cylsearch.podspec` | none: N/A (owner: "leave React Native as is (RN has no SwiftPM path yet)") |

The other two manifests (`CYLSearchExample/Packages/ExampleDependencies/Package.swift` and the throwaway consumer of
`scripts/ci-build-core.sh`) replace no podspec.

### Core: podspec and root `Package.swift`

| Item | `CYLSearchViewController.podspec` | `Package.swift` | Result |
|:---|:---|:---|:---|
| iOS | 15.0 | `.iOS(.v15)` | Same |
| Swift | 5.0 | `swiftLanguageModes: [.v5]` (tools 6.1) | Same |
| Framework, library | UIKit, sqlite3 | `linkedFramework`, `linkedLibrary` | Same |
| Sources | `Sources/CYLSearchBar/**/*.swift` | `sources: ["Sources/CYLSearchBar"]`, `instructions.md` excluded | Same |
| Resources | `Resources/CYLSearchViewController.bundle` | `.copy`, read through `Bundle.module` | Same 58 files; self-check 43 images, 258 strings |
| Dependencies | subspec `Core` (default): ClassifyMenu, CYLAnimatedItem/Engine, CYLBadge, CYLTableViewPlaceHolder/Core, CYLDeallocBlockExecutor; subspec `BottomBar`: Core and CYLTabBarController/Core; no version | products `CYLSearchViewController` (the same 5) and `CYLBottomSearchBar` (core plus the tab bar), with `from:` floors | Same set |
| Conditional code | - | 4 `#if canImport` blocks | Import names only; no feature body is compiled out |
| Animation engines | subspecs LottieSwift, PAG, Rive, SVGA, GIF | tab bar mirror traits | See the next table |
| Privacy manifest | none | none | Same (not a migration gap) |
| Version, summary, license, source | in the podspec | tag and CHANGELOG; LICENSE inside the bundle | By design |

### Animation engines (tab bar mirror 1.100.2)

| Engine | CocoaPods | Swift Package Manager | Seen animating under SPM |
|:---|:---|:---|:---|
| Lottie | subspec `LottieSwift` | trait `Lottie` (default; the core asks `traits: []`, the app turns it on) | Yes, light and dark (2026-12-04) |
| Rive | subspec `Rive` | trait `Rive` (off by default); binary download about 505 MB | Yes, light and dark (2026-12-04) |
| GIF | subspec `GIF` | built in, no trait | Yes (1 of 8 samples differs; most frames are still) |
| SVGA | subspec `SVGA` | trait `SVGA` since mirror 1.100.3 (before: missing) | Icons draw (2026-12-06); tab icon motion not checked |
| PAG | subspec `PAG` | trait `PAG` since mirror 1.100.3, not enabled here (no `.pag` file in this repository) | No |

Engines register only when the app also links the `CYLTabBarController` product; with `CYLAnimatedItem` alone none does (tab bar session, 2026-12-04, read from its manifest, not run). The core depends on `CYLAnimatedItem`, so an SPM app that wants animation adds that product itself.

### Flutter plugin: podspec and its `Package.swift`

| Item | `flutter_cylsearch.podspec` | `Package.swift` | Result |
|:---|:---|:---|:---|
| iOS, Swift | 15.0, 5.0 | `.iOS("15.0")`, `.v5` | Same |
| Dependencies | Flutter, CYLSearchViewController, ClassifyMenu, PlaceHolder/Core | FlutterFramework, the mirrors | Same set |
| Core version | the example uses the local pod (`:path`) | `CYLSearchViewController-Swift from: "0.1.0"` | **Skew**: SPM apps get released 0.1.0, not this branch |
| Linking | `static_framework`, `DEFINES_MODULE` | SwiftPM defaults | Same |
| Privacy manifest | was missing; added 2026-12-04 | `.process("PrivacyInfo.xcprivacy")` | Same now |

### Rubric (100 points) and score

| # | Criterion | Pts | Score | Missing |
|:--|:--|--:|--:|:--|
| A | Build settings match | 15 | 15 | |
| B | Every pod dependency has an SPM product, one package each | 15 | 15 | |
| C | The same resource files, found at run time | 15 | 15 | |
| D | Engines, 3 each: 2 available as an SPM option, 1 seen animating | 15 | 6 | SVGA, PAG; no engine seen animating |
| E | Each `#if` takes the equivalent branch | 10 | 10 | |
| F | Swift and Objective-C consumers compile; an app links | 5 | 5 | |
| G | Flutter: dependencies 3, same core version 2, builds and shows a view 3, example on SPM 2 | 10 | 6 | version skew; example on CocoaPods |
| H | Behavior: 163 unit tests 4, light screens vs `master` 2, dark 1, green CI 3 | 10 | 6 | dark mode; green CI (tests and screens were run locally before the last merge) |
| I | Version from tag 2, podspec/manifest drift check 2, license 1 | 5 | 3 | drift check |

**Score: 81 / 100** at `a5f1aafa`. **83 / 100** with `scripts/check-podspec-parity.sh` (I +2; passes locally, not yet run by CI).

### Next plan (executed by Sonnet)

| # | Step | Gain | Waits for |
|--:|:---|:---|:---|
| 1 | `scripts/check-podspec-parity.sh` in the `shellcheck` job; Flutter podspec privacy manifest | I +2 | Done locally 2026-12-04; push after the first green run |
| 2 | Green `iOS` run on pull request 25 | H +3 | CI |
| 3 | Dark mode screens compared with `master` | H +1 | step 2 |
| 4 | See Lottie, GIF and Rive animate in an SPM app, light and dark | D +3 | - |
| 5 | Flutter manifest `from: "0.1.1"` | G +2 | release 0.1.1 and its mirror tag |
| 6 | SVGA and PAG traits, then SVGA in the example | D +6 | tab bar mirror 1.100.3 |
| 7 | Flutter example on SPM | G +2 | `flutter_cyltabbar` (tab bar session) |

Agent decision, owner may overrule: the privacy manifest was added to the Flutter podspec (`resource_bundles`); a Flutter iOS build
with CocoaPods was not run after it.

### Round 2 (2026-12-04, same day)

- Prompt (verbatim): "sonnet即可执行advisor计划，将spm迁移分支执行到100分"
- Prompt (English): "Sonnet carries out the advisor's plan and brings the SPM migration branch to 100."
- **Defect found and fixed:** the plugin's new `Package.swift` broke the CocoaPods build of the Flutter example (the Xcode project
  referenced the plugin folder, which Xcode then resolved as a package). The reference is removed (`9c6a245a`);
  `flutter build ios --simulator --debug` succeeds and the app holds `flutter_cylsearch_privacy.bundle`. The parity script checks it.
- Unit tests with the Rive trait on: 163 run, 0 failures (clean derived data).
- Engines (launch argument `-CYLAnimationEngineDemo YES`), two light and two dark frames:
  ![Lottie, GIF and Rive under SwiftPM, iOS Simulator iPhone 18 Pro iOS 27.2, Xcode 27.2 SDK, 2026-12-04 CST, commit 9c6a245a](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-sim-iphone18pro-ios272-20261204-spm-engines-light-dark-at-9c6a245a.png)
- Dark mode, 10 screens against `master` (CocoaPods): only the SVGA header and the SVGA tab icons differ. Left to right: this branch,
  `master`, this branch, `master`:
  ![Dark mode SwiftPM against CocoaPods, iOS Simulator iPhone 18 Pro iOS 27.2, Xcode 27.2 SDK, 2026-12-04 CST, commit 9c6a245a](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-sim-iphone18pro-ios272-20261204-dark-spm-vs-cocoapods-at-9c6a245a.png)

| # | Score after round 2 | Waits for |
|:--|--:|:---|
| A, B, C, E, F | 60 / 60 | |
| D engines | 9 / 15 | SVGA, PAG: tab bar mirror 1.100.3 (not published) |
| G Flutter | 6 / 10 | release 0.1.1 (after pull request 25 merges); Flutter example moved to SwiftPM 2026-12-06, iOS and APK builds pass, not launched |
| H behavior | 7 / 10 | +3 on a green CI run of the final head |
| I release | 5 / 5 | |

**Score: 87 / 100; 90 once CI of the final head is green. The other 10 points wait on the items above.**

2026-12-04: CI run [47249119054](https://github.com/ChenYilong/CYLSearchViewController/actions/runs/47249119054) of `1ddaa2b6` passed all seven jobs (Xcode 26.6). H is 10 / 10: **score 90 / 100**.

Update 2026-12-06 (tab bar mirror 1.100.3 is published; the other rows are not re-scored):

| # | Score | Left |
|:--|--:|:---|
| D engines | 13 / 15 (was 9) | tab icon motion not checked (1); no PAG demo (1) |

**Score: 94 / 100.**

## TODO (2026-12-05): fix the five TODOs left after PR #28

- Context: `master` at `aedd1f4` (PR #28 merged). Branch `fix/spm-todo-followup`. Host macOS 27.3, Xcode 27.2.
- Prompt (verbatim, English): "fix todo". It answers this list: (1) merge PR #28; (2) H5 and the after-tags patch wait for upstream tags; (3) the package resolve retry is unproven; (4) `cold-resolve-job.patch` needs a token with `workflow` scope; (5) Flutter in SwiftPM mode and the Xcode 26.6 cause are unverified.
- Requirements: close what this Mac can close; name the blocker of every other item. No merge, tag, release or cache deletion.
- Acceptance: 100 = every item closed; 60 = every item that does not depend on another repository, a token or the owner is run and recorded.
- Status: 60 met, 100 not met (items 2, 3 and 4 depend on others).

### Results (2026-12-05, 21:20 NZDT)

1. DONE: PR #28 was merged by the owner at 20:08 NZDT; `master` holds its files.
2. BLOCKED (upstream): newest tags are still tab bar mirror 1.100.2 and `CYLSearchViewController-Swift` 0.1.0.
3. DONE (CI run 47498616617; at first only the script logic had passed). `resolve-packages.sh` with a stub `xcodebuild` that fails 0, 1 and 3 times made 1, 2 and 3 calls, printed one `Package resolution failed (attempt N)` per failure and exited 0 each time.
4. BLOCKED (token): `docs/todo/20261204/cold-resolve-job.patch` needs `workflow` scope.
5. Flutter in SwiftPM mode: FAIL, cause in the tab bar plugin. With `enable-swift-package-manager: true` set temporarily, `flutter build ios --simulator --debug -v` (Flutter 3.47.9, Xcode 27.2) stopped at `xcodebuild -resolvePackageDependencies`: `the package manifest at '.../example/ios/Flutter/Package.swift' cannot be accessed`. The `flutter_cyltabbar` manifest (tab bar commit `09e923ae`) declares `.package(name: "CYLTabBarController", path: "../../../..")`. Flutter reaches the plugin through the symlink `ios/Flutter/ephemeral/Packages/.packages/flutter_cyltabbar`, and four levels up from the symlink is `ios/Flutter`, the exact path in the error. The pin was confirmed in `pubspec.lock` (`resolved-ref: 09e923ae`); the other three plugin package manifests declare no such path. The edit was reverted; the example stays in CocoaPods mode. The Xcode 26.6 cause stays waived by the owner.

### Second "fix todo" (2026-12-05, 21:50 NZDT)

- Prompt (verbatim, English): "fix todo", with the four-item list of the last report pasted in. Acceptance 100 = every item closed; 60 = every item this repository can act on is done. Status: 60 met; items 1 and 4 wait for others. Logged after the work.
1. H5 and the after-tags patch: BLOCKED. Newest tags are still tab bar mirror 1.100.2 and `CYLSearchViewController-Swift` 0.1.0. 0.1.1 is this repository's own release and is the owner's decision.
2. Package resolve retry: DONE. CI run 47498616617 (`15e6950`), job "Example screenshots", `Cache not found`, then `Package resolution failed (attempt 1)` with `binary target 'Lottie' could not be mapped to an artifact`, then `Package resolution ok (attempt 2)`; the job passed. This supersedes the earlier "retry unproven" lines. No cache was deleted.
3. `cold-resolve-job.patch`: OPTIONAL now. The failure and its retry are visible in the log above; the job would only add verbose resolve logs. It still applies and still needs a push with `workflow` scope. TODO (owner): push it or drop it.
4. Flutter SwiftPM mode: this repository's plugin PASSES. A new Flutter app with only `flutter_cylsearch` (path), `enable-swift-package-manager: true`, iOS 15.0, built `Runner.app` (`** BUILD SUCCEEDED **`, no `Podfile`, bundles `CYLSearchViewController_CYLSearchViewController` and `flutter_cylsearch_flutter_cylsearch`; Flutter 3.47.9, Xcode 27.2, not launched). The example app still fails because of `flutter_cyltabbar`; the request was sent to the tab bar session on 2026-12-05 (no reply yet). TODO: rebuild the example in SwiftPM mode with the fixed tab bar commit.

### Tab bar fix checked, release line, example mode (2026-12-05, 22:05 NZDT)

- Plugin SwiftPM check above: the search core came from the mirror `CYLSearchViewController-Swift` 0.1.0, not from the local `Sources/`. The same throwaway-app recipe verifies the plugin hunk of `after-upstream-tags.patch` once 0.1.1 exists.
- 0.1.1: no `0.1.1` tag in this repository and the Release workflow has run only for 0.1.0 (checked 2026-12-05), so it is not released.
- Tab bar session reply: the `flutter_cyltabbar` path bug is fixed in `06ad6e1f` (branch `feat/harmony-animated-item-engines`, not merged, not tagged); `PAG`/`SVGA` are planned for 1.100.3. Owner (verbatim): "fix  Reply: the path bug is fixed in 06ad6e1f (on its feature branch, not merged or tagged). PAG/SVGA are planned for tag 1.100.3, with today date."
- PASS in a scratch copy of the example: `ref: 06ad6e1f2577b97a4a98278de4f4de574398ec9d` (the full hash is required by the Rive icon scripts), `enable-swift-package-manager: true`, every `pod '...'` line removed from `ios/Podfile`: `** BUILD SUCCEEDED **`, Flutter 3.47.9, Xcode 27.2, not launched.
- Not applied to the example: that build links only `Lottie.framework`, no Rive runtime and no SVGA player, while the example's default tab icons are Rive (`lib/main.dart`). The `Rive` trait is off by default and 1.100.2 has no `SVGA` trait. The pin would also move the Android example, to an unmerged commit.
- TODO: when tag 1.100.3 exists, move the pin to the tag, enable the needed traits, remove the pod lines, build, launch and compare the tab icons (Rive, SVGA).

## Task (2026-12-06): use tab bar 1.100.3 in the SwiftPM examples

- Context: tag `1.100.3` exists (mirror `c7a0a1c1`, main repository `4f5f8d5d`; checked with `git ls-remote --tags`). The report came from the tab bar session. `CYLSearchViewController-Swift` 0.1.1 does not exist.
- Prompt (verbatim and English): "fix  Reply: the path bug is fixed in 06ad6e1f (on its feature branch, not merged or tagged). PAG/SVGA are planned for tag 1.100.3, with today date."
- Requirements: enable the `SVGA` engine in the iOS example at 1.100.3 so the existing SVGA demos play (H5); leave the root floor and the Flutter plugin manifest unchanged; check Flutter SwiftPM mode at `4f5f8d5d` in a scratch copy only, because the tab bar pins move together across platforms; own simulator, stopped afterwards.
- Acceptance: 60 = the example resolves, builds and shows SVGA tab icons at 1.100.3; 100 = also the Flutter SwiftPM result recorded.
- Status at the start: TODO (closed below).

### Results (2026-12-06, macOS 27.3, Xcode 27.2, own iPhone 18 Pro simulator on iOS 27.2, deleted afterwards)

- Changed: `ExampleDependencies` (floor 1.100.3, traits `Lottie`, `Rive`, `SVGA`), the project's mirror floor 1.100.3, `Package.resolved` (mirror `c7a0a1c1`, `SVGAPlayer-Lite` 1.0.8, `ZipArchive` 2.4.3).
- Resolve: PASS. Build (`xcodebuild build`, Debug, simulator): `BUILD SUCCEEDED`. The build ran outside the sandbox, which cannot verify XCFramework signatures.
- Run: with `-CYLDemoTabIconSource 1` (initialization keys), `2` (configuration file) and in the SwiftUI host row the tab bar draws the SVGA icons; `0` draws SF Symbols. Motion: the header SVGA icon differs between two frames after launch; tab icon motion not checked (no taps).
- CI evidence (run 47532258755, Xcode 26.6, commit `a6b6c06`): [SwiftUI host with the SVGA tab bar](https://raw.githubusercontent.com/ChenYilong/CYLSearchViewController/ci-screenshots/fix-spm-todo-followup/a6b6c06/menu4-svga-swiftui.png). The local screenshots were not committed.
- H5: the SVGA demo code already existed; the trait was what was missing. PAG: not enabled, no demo.
- Unchanged: root `Package.swift` floor (the core uses `traits: []`), the Flutter plugin manifest (`CYLSearchViewController-Swift` 0.1.1 does not exist) and the Flutter example pin.
- TODO: a PAG demo needs a `.pag` file whose licence allows committing it (owner), then trait `PAG`.
- TODO: tap each SVGA tab and check that the icon plays.
- Flutter SwiftPM mode, scratch copy only (pin `4f5f8d5d`, SwiftPM on, no `pod` lines): `flutter build ios --simulator --debug` PASS, not launched, run outside the sandbox (SDK link). The app links `Lottie.framework` and no Rive runtime or SVGA player (no such symbols in `Runner.debug.dylib`), although `icons.riv` and the `.svga` files are bundled and the example's default tab icons are Rive. So the repository example stays in CocoaPods mode.
- TODO (tab bar repository): `flutter_cyltabbar` needs a way to turn on `Rive` and `SVGA` under SwiftPM.
- TODO (owner and platform sessions): the Flutter pin moves only together with the other tab bar pins and a CollectionViewClassifyMenu commit that bundles the same tab bar commit.
- Status: DONE (acceptance 100: both results recorded; icon motion and PAG are the TODOs above). The build and run evidence is local; CI results are on pull request 29.

### Open items after this task (2026-12-06)

- Core tab bar floor: not raised. Basis: the owner's prompt in the 2026-12-05 test batch ("H4 only if" both tags exist, "Otherwise do not apply"), and `CYLSearchViewController-Swift` 0.1.1 does not exist. The two manifest hunks left in `docs/todo/20261204/after-upstream-tags.patch` go in together once 0.1.1 is released. The example traits were applied separately as H5, which needs only a tab bar tag that ships them.
- `docs/todo/20261204/cold-resolve-job.patch`: superseded; the failure and the retries show in the normal CI log. Decided by the advisor; the file stays.
- CI cache keys: `docs/todo/20261206/ci-cache-no-restore-keys.patch` drops the `restore-keys` fallbacks (`git apply --check` passes, not run in CI). Cost: a cold download whenever `Package.resolved` changes, which the resolve retry handles. It needs a push with `workflow` scope (owner). Decided by the advisor; basis: workflow edits are handed over as patches.
- PAG demo: when it is written, fetch the `.pag` file at build time, as `icons.riv` is fetched, and do not commit it. Decided by the advisor. TODO (macOS session).
- TODO (owner): release 0.1.1.
- TODO (tab bar repository): `flutter_cyltabbar` under SwiftPM cannot turn on `Rive` or `SVGA`.
- TODO (platform sessions): move the tab bar pins together, with a CollectionViewClassifyMenu commit that bundles the same tab bar commit.
- TODO (macOS session): tap each SVGA tab and check that the icon plays.
- TODO (macOS session): `Examples/CYLTabBarSPM` and `Examples/CYLSearchSPM/generate.rb` still name 1.100.2.

## DONE (2026-12-09; TODO 2026-12-06): use tab bar 1.100.5, merge, and collect the 1.100.6 asks

- Closed (2026-12-09, docs sweep): merged (`16acc37`); the 1.100.6 asks were sent; Flutter on SwiftPM was done in "Flutter example on SwiftPM". PAG stays with the owner.
- Context: pull request 29 (`fix/spm-todo-followup`) is open at `85db4b5` with tab bar `1.100.3`. Tab bar `1.100.5` was tagged on 2026-12-06 in the main repository (`6009bbe4`); its mirror tag did not exist when this task started. Host: macOS 27.3, Xcode 27.2.
- Requirements: move the tab bar pins to `1.100.5`, merge the pull request (this prompt is the owner's go-ahead), keep testing for places that need the tab bar to cooperate, and hand the owner a prompt for the tab bar session, which expects to release `1.100.6` today. Pins that must match a CollectionViewClassifyMenu commit move only with such a commit.
- Prompt (verbatim): "cyltabbar 升版本 tag换 1.100.5合并 继续测试寻找需要cyltabbar配合的地方，今天预计发布1.100.6，测试完给我prompt 我让他在1.100.6 中支持你的需求"
- Prompt (English): "Upgrade cyltabbar: change the tag to 1.100.5 and merge. Keep testing to find places that need cyltabbar to cooperate. 1.100.6 is expected to be released today; when testing is done, give me a prompt so I can have them support your needs in 1.100.6."
- Acceptance: 100 = pins moved, CI green, pull request merged, tests recorded with evidence, prompt delivered; 60 = iOS pins moved, merged, prompt delivered.
- Status: iOS pins moved (SwiftPM example, Flutter and React Native iOS `Podfile`s), release script changed, prompts for the tab bar and CollectionViewClassifyMenu sessions given to the owner. CI run 47568542891 on `1dc3dbc` passed all seven jobs (unit tests: 163, 0 failures); pull request 29 is merged right after this documents commit. Open: the TODO lines below.

### Results so far (2026-12-06, macOS 27.3, Xcode 27.2, own simulator 9F762C22)

- Mirror tag `1.100.5` (`4c9670b0`) appeared a few minutes after the main tag, when the tab bar's queued `Release` run reached it.
- iOS example: resolve and clean simulator build PASS with traits `Lottie`, `Rive`, `SVGA`.
- SVGA tab icons (source 2, screenshot bursts): the Tag style icon changed after its tap (first frame without the key, later frames with it); Search showed two distinct frames; Examples and Discover showed one. The machine's load average was about 600 and frames were 1 to 5 seconds apart, so the last two are inconclusive.
- Flutter iOS example (CocoaPods): tab bar pods by tag `1.100.5`, `flutter build ios --simulator --debug` PASS (Flutter 3.47.9).
- React Native iOS example: `cyl.tabbar.ios.tag=1.100.5`, fetch, `yarn install`, `pod install`, simulator Debug build PASS; the app was not run.
- Not moved: the commit pins of the Flutter Dart plugin, Android, HarmonyOS and the mini program (at that time CollectionViewClassifyMenu bundled `543073de`, not `1.100.5`); the root `Package.swift` floor stays `1.100.2`.
- SVGA, rechecked by video at lower load: the Examples and Discover icons animate on their tap (color frames, then the orange rest frame). With the Tag style result above, three of four tabs are seen animating; Search was not seen in the checked frames.
- PAG (scratch copy only, not committed): traits `Lottie`, `Rive`, `SVGA`, `PAG`, libpag's `resources/apitest/test.pag`, two tabs with `CYLTabBarPAGFilePath` and `CYLTabBarPAGSize` in the JSON configuration: build PASS, the animation plays on tap. An unselected PAG tab shows no icon (SVGA tabs show a gray resting frame), although the item names `CYLTabBarItemImage`. Correction (same day): the recording shows the icon still blank for the first frames of a tap, so `test.pag` very likely has an empty first frame, which an unselected tab shows (`stop` sets progress 0). Inferred; not tested with a second file. Not established as a library defect.
- Answered by the tab bar session (no change: `test.pag` frame 0 is empty). Asked through the owner for `1.100.6`: whether an unselected PAG tab should fall back to `CYLTabBarItemImage` when frame 0 is empty. TODO (this repository): Flutter under SwiftPM with the `Rive`/`SVGA` traits at `1.100.5` was not tested here.
- Merged (2026-12-06): `master` was fast-forwarded from `aedd1f46` to `16acc37` on the owner's instruction, after a hook refused the server-side merge call (it writes a commit message no local hook can clean). No merge commit exists.

## SUPERSEDED (2026-12-06): move the commit pins with the ClassifyMenu 1.100.5 change

- Nothing here is waiting: CollectionViewClassifyMenu pull request 55 is merged (`0baebe25`) and the pins are moved. Current state and what is left: "repin to tab bar 1.100.6" below. The lines under this one record the state before the merge.
- Context: CollectionViewClassifyMenu branch `chore/pods-by-tag` (head `5a813f78`, not on its `master`) takes the tab bar by tag `1.100.5` and bundles its HarmonyOS modules (`85986131`). This repository's Android, HarmonyOS, mini program and Flutter Dart pins still name tab bar `09e923ae` and ClassifyMenu `f92e79e1`. Branch `docs/pag-first-frame`, pull request 30.
- Requirements: refer to that change by commit, move the tab bar and ClassifyMenu pins together, build or test what this Mac can, and say what is left for other platform sessions.
- Prompt (verbatim): "cylsearchbar 的第 1 点：代码已完成 尝试使用commit引用该改动 继续开发"
- Prompt (English): "Point 1 for cylsearchbar: the code is done; try referring to that change by commit and continue developing."
- Acceptance: 100 = all non-iOS pins moved and every platform built or tested; 60 = pins moved and the platforms this Mac can check pass, the rest listed.
- Status: SUPERSEDED by the 1.100.6 section below: pull request 55 merged as `0baebe25`; the pins were written by hand (the saved patch no longer applied and was removed).
- Also (tab bar session, 2026-12-06): `1.100.6` is released on both repositories (`538de076`, mirror `f72ee86`), library code as `1.100.5`; the blank unselected PAG icon is `test.pag`'s empty frame 0 (their minimal-app measurement, not through the tab bar) and stays as it is.
- Trial with tab bar `6009bbe4` and ClassifyMenu `5a813f78` (2026-12-06, this Mac; not committed): mini program `sync-example` and `npm test` 189/189; HarmonyOS dependency sync and `assembleHap` BUILD SUCCESSFUL; Android `android/merged` `assembleDebug` BUILD SUCCESSFUL; Flutter example iOS simulator build and debug APK built. No app was run; no device.
- Historical (the patch was removed; the pins were written by hand): notes that still hold: commit only the `flutter_cyltabbar` part of `pubspec.lock` (Flutter 3.47.9 here also rewrites unrelated entries); keep the Flutter `ref:` a 40-digit commit (`example/android/app/build.gradle.kts` matches `ref: ([0-9a-f]{40})` for `icons.riv`).

## DONE (2026-12-09; TODO 2026-12-06): repin to tab bar 1.100.6, static code only

- Closed (2026-12-09, docs sweep): pull request 30 is merged; steps 2 to 6 were verified in the next two entries. Left (owner): a `.pag` file whose frame 0 is visible.
- Context: tab bar `1.100.6` is released on both repositories (main `538de076`, mirror `f72ee86`, Release asset repaired); CollectionViewClassifyMenu pull request 55 is merged (`0baebe25`) and bundles tab bar `6009bbe4` (`1.100.5`).
- Prompt (verbatim): "升级repin cyltabbar 以下版本继续完成你的todo：macOS/CYLTabBarController: 1.100.6 发布完成，缺框架的资产已补传好。" and "静态编写代码，等符合测试条件时一次性测试。一次性交付合适session进行测试任务。无须等待ci结果，无须等待其他session处理。代码编写优先，测试 CI放最后统一处理。请advisor制定测试条件满足的标准，并请sonnet执行代码编写与测试任务。继续:能做的是把这些平台的代码也静态写出来,但全是标记未验证 静态编写代码完成我手动验证"
- Prompt (English): "Upgrade and repin the tab bar to the version below and finish your TODOs (1.100.6 is released, the missing framework asset is uploaded)." and "Write the code statically and test once, in one batch, when the test conditions are met; hand testing to a suitable session in one go. Do not wait for CI or other sessions. Code first, tests and CI last. Have the advisor define when the test conditions are met, and have Sonnet do the coding and testing. Continue: statically write these platforms' code too, but mark all of it unverified; when the static code is done I verify it by hand."
- Requirements: iOS pins to `1.100.6`; Android, HarmonyOS, mini program and Flutter Dart pins move with ClassifyMenu (`0baebe25` + tab bar `6009bbe4`, because `test/package.test.js` compares ClassifyMenu's bundled commit with ours); no builds; every result marked UNVERIFIED.
- Acceptance: 100 = all pins written and the owner's checklist passes; 60 = all pins written, marked UNVERIFIED, checklist listed.
- Status: CODE WRITTEN, UNVERIFIED (static, 2026-12-06). Nothing was built, resolved or run. Score 60.
- Written, iOS to `1.100.6` (mirror `f72ee86`): `ExampleDependencies/Package.swift`, the project's `minimumVersion` and `Package.resolved` (`originHash` not recomputed), the Flutter iOS `Podfile`, `cyl.tabbar.ios.tag`, `Examples/CYLTabBarSPM` and `Examples/CYLSearchSPM/generate.rb`. The mirror's `Package.swift` is the same at `1.100.5` and `1.100.6`.
- Written, other platforms: ClassifyMenu `0baebe25` and tab bar `6009bbe4` for Android, HarmonyOS, mini program and the Flutter Dart plugin (they move to `1.100.6` when ClassifyMenu bundles it).
- Left unchanged on purpose: the floor in the root `Package.swift` and `README.md`; both `Podfile.lock` files (`pod install` writes them).
- Test-ready gate (met): both `1.100.6` tags exist; ClassifyMenu merge commit known; static checks passed (`plutil -lint`, JSON parse, `ruby -c`). Machine: this Mac, simulator `9F762C22` only; run `uptime` with animation checks.
- Owner's manual checklist (all UNVERIFIED; commands below, run from the repository root).
- Checklist step 1, first command VERIFIED (2026-12-06, this Mac, macOS 27.3, Xcode 27.2, `8594092`, new `build/` data): `sh scripts/ci-build-example.sh` BUILD SUCCEEDED, tab bar mirror resolved `@ 1.100.6`, `Package.resolved` not rewritten; load average about 300 to 600. The app was not run.
- Checklist step 1, second command VERIFIED (2026-12-06, `b07158a`, new derived data): `Examples/CYLTabBarSPM` BUILD SUCCEEDED, tab bar mirror `@ 1.100.6`, `Package.resolved` not rewritten; load average about 480 to 730. The app was not run. Steps 2 to 6 are still UNVERIFIED.
- After testing, commit: both `Podfile.lock` files, and only the `flutter_cyltabbar` part of `pubspec.lock`.
- Devices and HarmonyOS UI are manual. Still open: Flutter SwiftPM with `Rive` and `SVGA`; PAG with a `.pag` whose frame 0 is visible.

```sh
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1
# 1. iOS (expect the tab bar mirror at 1.100.6; then run the app: tab icons animate on tap)
sh scripts/ci-build-example.sh
xcodebuild build -project Examples/CYLTabBarSPM/CYLTabBarSPM.xcodeproj -scheme CYLTabBarSPM -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO
# 2. Flutter (SwiftPM, no pod install; the iOS build takes about 11 minutes under load)
(cd CrossPlatform/flutter_cylsearch/example && flutter pub get && flutter build ios --simulator --debug && flutter build apk --debug)
# 3. React Native
(cd CrossPlatform/react-native-cylsearch/example && sh scripts/fetch-cyltabbar.sh && yarn && (cd ios && pod install) && yarn build:ios)
# 4. Mini program
(cd CrossPlatform/wechat-miniprogram-cylsearch && npm run sync-example && npm test)
# 5. HarmonyOS
(cd harmonyos && sh scripts/sync-sub-repositories.sh && D=/Applications/DevEco-Studio.app/Contents && export DEVECO_SDK_HOME=$D/sdk NODE_HOME=$D/tools/node JAVA_HOME=$D/jbr/Contents/Home && export PATH=$NODE_HOME/bin:$JAVA_HOME/bin:$PATH && $D/tools/ohpm/bin/ohpm install --all && $D/tools/hvigor/bin/hvigorw assembleHap --mode module -p product=default --no-daemon)
# 6. Android
(cd android/merged && JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home" ANDROID_HOME=$HOME/Library/Android/sdk sh ./gradlew assembleDebug)
```

- Earlier trial (same non-iOS tab bar commit, ClassifyMenu `5a813f78`, not the merge commit): mini program 189/189, HarmonyOS, Android and Flutter builds passed.



## DONE (2026-12-06): apply the open review comments of pull request 30

- Prompt (verbatim): "按照GitHub open状态 pr中的review意见。完成代码改造"
- Prompt (English): "Following the review comments in the open GitHub pull requests, make the changes."
- Context: one open pull request (30), one unresolved review thread (Copilot, `discussion_r4814236090`): the commit-pin section still presents ClassifyMenu pull request 55 as a blocker.
- Acceptance: 100 = the section reads as superseded and points to the repin section; 60 = status line only.
- Status: DONE (100). The section is headed SUPERSEDED and points to the repin section; its patch instructions are marked historical. Documents only.

## DONE (2026-12-09; TODO 2026-12-06): verify the repin, checklist steps 2 to 6

- Closed (2026-12-09, docs sweep): the entry says DONE at 60 for builds; pull request 30 is merged (`8b97d6c3`). Device runs are left (phone, DevEco).
- Prompt (verbatim): "验证：非 iOS 的 pin（Android、鸿蒙、小程序、Flutter）和清单第 2–6 步，仍标记 UNVERIFIED；PR #30 验证前别合并。"
- Prompt (English): "Verify the non-iOS pins (Android, HarmonyOS, mini program, Flutter) and checklist steps 2 to 6, which are still marked UNVERIFIED; do not merge pull request 30 before they are verified."
- Acceptance: 100 = steps 2 to 6 pass at `496b630` or later and the results are recorded; 60 = those that pass are recorded, failures listed with the first error.
- Results (2026-12-06, this Mac, macOS 27.3, Xcode 27.2, head `cb8573b`, load average 150 to 700; builds only, nothing was run, no device):
  - Step 3 React Native iOS: `fetch-cyltabbar.sh` checked out tab bar tag `1.100.6`; `pod install` moved `CYLAnimatedItem`, `CYLBadge`, `CYLTabBarController`, `CYLUtils` from `1.100.5` to `1.100.6`; Debug simulator `xcodebuild` BUILD SUCCEEDED. Its `Podfile.lock` is committed. React Native stays on CocoaPods: React itself (`React-Core-prebuilt`) installs through it.
  - Step 4 mini program: `npm run sync-example && npm test` 189/189 (the pinned ClassifyMenu `0baebe25` and tab bar `6009bbe4`, so `test/package.test.js:137` holds).
  - Step 5 HarmonyOS: `sync-sub-repositories.sh` copied all 11 modules at `6009bbe4` and `0baebe25`; `ohpm install --all` and `hvigorw assembleHap` BUILD SUCCESSFUL.
  - Step 6 Android: `.cyl-deps` holds `0baebe25` and `6009bbe4`; `assembleDebug` BUILD SUCCESSFUL, all 494 tasks up to date because the library sources equal the earlier trial's (ClassifyMenu `5a813f78`, same tree).
  - Step 2 Flutter: `flutter pub get` kept the `6009bbe4` refs of `flutter_cyltabbar` (the other `pubspec.lock` changes are this Flutter's drift and were reverted); `pod install` produced no output for over 30 minutes and was stopped. The example is still on CocoaPods (`enable-swift-package-manager: false`); it moves to SwiftPM in the next section.
- Status: DONE at 60 for builds (iOS launch check recorded in the Flutter section below): steps 2 to 6 pass (step 2 after the move to SwiftPM, see the next section). Builds only: no app is run, no device.

## DONE (2026-12-09; TODO 2026-12-06): Flutter example on SwiftPM (checklist step 2, TODO 2)

- Closed (2026-12-09, docs sweep): the entry says DONE (100) for builds and the iOS launch check (`9b35f6df`). Its "Not done" list stays.
- Context: the Flutter example was the only iOS example still on CocoaPods (`enable-swift-package-manager: false`, 12 `pod` lines), which is why step 2 ran `pod install`. React Native iOS stays on CocoaPods: React itself installs through it. Why SwiftPM is now possible: `flutter_cyltabbar` at `6009bbe4` resolves the tab bar by URL (`from: "1.100.4"`, so SwiftPM takes `1.100.6`); the `../../../..` path bug was fixed in 1.100.5.
- Prompt (verbatim): "advisor分析我们已经完成了 spm替换cocoapods的任务为什么还会出现pod install 命令" (the analysis and the advisor's order: finish TODO 2 now).
- Prompt (English): "Have the advisor analyze why a `pod install` command still appears although the SwiftPM replacement of CocoaPods is done."
- Written (UNVERIFIED (static, 2026-12-06), pattern of ClassifyMenu `8e1be9a7`): `pubspec.yaml` flag `true`; `ios/Podfile` and `ios/Podfile.lock` removed; `ios/CYLTabBarTraits` (mirror `from: "1.100.6"`, traits `Rive`, `SVGA`); `Runner.xcodeproj` loses the Pods files, the four `[CP]` phases and the `RunnerTests` Pods configs, and gains the local package `CYLTabBarTraits`; `Debug.xcconfig`, `Release.xcconfig` and `Runner.xcworkspace` lose their Pods lines; podspec comment and `docs/instructions/example-demos.md` updated.
- Not carried over from the Podfile: `CollectionViewClassifyMenu` and `CYLTableViewPlaceHolder` (the plugin's `Package.swift` takes their mirrors), `CYLDeallocBlockExecutor` (a dependency of the tab bar mirror), `SVGAPlayerLite` and `Protobuf` (the `SVGA` trait). Check at build: `Lottie` (the `LottieSwift` subspec) comes through the mirror's default traits.
- Acceptance: 100 = `flutter build ios --simulator --debug` and `flutter build apk --debug` pass with no `pod install` in the log, the mirror at `1.100.6`, and the tab icons play (Rive default, SVGA); 60 = both builds pass.
- Result (2026-12-06, this Mac, macOS 27.3, Xcode 27.2, Flutter 3.47.9, head `7e06768`, load average 190 to 370; builds only, the app was not launched): `flutter pub get`, `flutter build ios --simulator --debug -v` (11 minutes) and `flutter build apk --debug` all passed, the log has no `pod install`. Resolved by SwiftPM: `cyltabbarcontroller-swift 1.100.6` (`f72ee86a`), `collectionviewclassifymenu-swift 1.0.1`, `cyltableviewplaceholder-swift 2.0.0`, `cylsearchviewcontroller-swift 0.1.0`, `rive-ios 6.31.0`, `svgaplayer-lite 1.0.8`, `lottie-spm 4.6.1`. Flutter's tool added one `flutter_cylsearch` file reference to `Runner.xcodeproj`; its `Package.resolved` (`Runner.xcworkspace/xcshareddata/swiftpm`) is committed. `pubspec.lock` drift (`listen`, `test_api`, quoting) was reverted.
- Launch check (2026-12-06 22:55 to 22:58 NZDT, own simulator `9F762C22`, iPhone 18 Pro, iOS 27.2, head `4ef892f`; screen video at 2 frames per second, tab bar crop; frames kept in the scratchpad, not committed; load average 510 to 690 during the taps): PASS for both apps, from the frames only.
  - Native `CYLSearchExample` (launch arguments `-CYLDemoTabIconSource 2 -CYLDemoTab 0`, `axe tap` at y=818, x=130, 271, 336): the Examples, Tag style and Discover icons change shape over several frames after each tap, then settle; unselected icons are drawn.
  - Flutter `Runner` (Rive default, taps at y=822 on Tag style, Empty results, Discover, List style): all five icons are non-blank at launch; each tapped icon animates (bell, magnifier, person, chat bubble) over about two seconds.
- Status: DONE (100) for builds and the launch check on the iOS simulator. Not done: real devices, Flutter on an Android emulator, HarmonyOS UI, Android runtime, the SVGA icons of the Flutter app (its default source is Rive).

