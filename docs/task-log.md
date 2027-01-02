# Task Log

Tasks that have no better home in `docs/` are logged here (`AGENTS.md`,
"Task log before every task"). A task that belongs to a feature is logged in
that feature's document instead. Each entry starts as `TODO` before the work
begins and becomes `DONE` when it ends.

## TODO (2027-01-02): merge master (pull requests 121 and 122) into the PR 112 tracker (branch `chore/todo-after-merges-27-dec`)

- Context: master moved to `c4cebc7c` (pull requests 121 and 122), so pull request 112 is CONFLICTING and DIRTY. One file conflicts: `docs/task-log.md`.
- Requirements: one merge commit, no rebase, no force push; keep this branch's tracker entries and master's changes; keep pull request 112 a draft; no merge, tag, release or CI rerun.
- Prompt (verbatim; the original is English):
  > Owner standing order: fix merge conflicts on open PRs we work on. Master moved: PR 121 merged (d20f7525, 2027-01-01 22:17Z) and PR 122 Dependabot group (c4cebc7c, 2027-01-02 00:15Z). PR 112 (ChenYilong/CYLSearchViewController, branch chore/todo-after-merges-27-dec, head afc1d668) is now CONFLICTING / DIRTY. Do this: 1) Fetch origin. Check out the branch at its current remote head. 2) Merge origin/master into it (merge, not rebase; no force push). Resolve conflicts keeping the tracker content of this branch (the TODO work list) and master changes. One merge commit. 3) Push normally (no force). 4) Check gh pr view 112 shows mergeable MERGEABLE. Keep the PR draft. Do NOT merge PR 112, do not tag or release, do not rerun any CI job, do not touch other branches or PRs. Never print secret values. Report: new head sha, mergeable state, and the files you had to resolve.
- Acceptance: 100 = pull request 112 is MERGEABLE and a draft, with both sides' entries present; 60 = the merge commit is pushed.
- Status (2027-01-02): merge resolved; push and `gh` check pending at commit time. UNVERIFIED: builds and tests (static checks only).

## DONE (2027-01-02): Dependabot schedule monthly instead of weekly (item 200, draft pull request 122)

- Branch: `ChenYilong/dependabot-group-github-actions` (the branch of pull request 122, still a draft).
- Context: pull request 122 adds `.github/dependabot.yml` with a weekly schedule. The owner asked for a monthly interval to match the config of CYLTableViewPlaceHolder; that repository is not read for this change.
- Requirements:
  - Change the `schedule.interval` of the `github-actions` update from `weekly` to `monthly`.
  - Keep everything else in the file as specified: the ecosystem, the directory, and the `actions` group with the pattern `"*"`.
  - The pull request stays a draft; no merge, no force-push, no other repository.
  - Update the pull request body so it names the monthly schedule.
- Prompt (verbatim; the original is English): "Change the schedule interval in .github/dependabot.yml from weekly to monthly, to match the config of CYLTableViewPlaceHolder. Keep everything else as in the spec. The PR stays a draft. Report the PR link and the commit when it is pushed."
- Acceptance:
  - 100: the file on the branch has `interval: monthly` and nothing else changed; the pull request body names the monthly schedule; the change is pushed; this entry is `DONE` with the commit hash.
  - 60: the change is committed and pushed on the pull request's branch, and the pull request stays a draft.
- Status (2027-01-02): DONE. Evidence: commit `ade25cca` on the branch of pull request 122 changes the only interval line from `weekly` to `monthly` (`git diff` shows one line); the pull request body names the monthly schedule; the pull request stays a draft, not merged.

## TODO (2027-01-02): Dependabot updates for GitHub Actions, one group (item 200)

- Branch: `ChenYilong/dependabot-group-github-actions` (from origin/master `d20f7525`).
- Context: the workflows under `.github/workflows/` have no `.github/dependabot.yml`, and no document mentions Dependabot. One Dependabot entry for the `github-actions` ecosystem, with all actions in one group, gives one grouped update pull request per cycle. No action is bumped by hand: Dependabot opens its own grouped update after the config lands. Open pull requests at the start: 111 (ready) and 112 (draft).
- Requirements:
  - Add `.github/dependabot.yml`: `version: 2`, the `github-actions` ecosystem at `/`, a weekly schedule, one group named `actions` with the pattern `"*"`.
  - Do not bump any action by hand.
  - Docs: this entry only; no CHANGELOG entry.
  - Validate the YAML with a parser that is already installed; if none is, mark the check UNVERIFIED.
  - No test suite and no CI run for this change; the pull request is a draft, and drafts run no CI.
  - A draft pull request against `master`: not marked ready, not merged, no `--admin`, no force-push.
  - Do not touch the workflow files, other repositories or other pull request branches.
  - Commit messages in English, Commitizen style. No user name or email in the commit messages or the pull request body, so the project's author line is left out for this task.
- Prompt (verbatim; the original is English): "Yes, add dependabot.yml with an actions group"
- Acceptance:
  - 100: the file is on `master`; a YAML parser confirms `groups.actions.patterns` is `["*"]`; Dependabot opens its grouped `github-actions` update on a monthly run; this entry is `DONE`.
  - 60: the file and this entry are committed and pushed on the branch; the draft pull request against `master` is open; the YAML check is passed or marked UNVERIFIED with its reason.
- Status (2027-01-02): 60 reached. Committed and pushed: log entry `41deec64`, config `5c63850d`; draft pull request 122 against `master` (not ready, not merged). The YAML parse check is UNVERIFIED: no YAML parser is installed in the working environment. Remaining for 100: the owner's approval and merge; the YAML parse check with a parser; Dependabot's first grouped `github-actions` update after a weekly run.
- TODO (20 points): merge of pull request 122 by the owner (not done here).
- TODO (10 points): parse `.github/dependabot.yml` with an installed YAML parser and confirm `groups.actions.patterns` is `["*"]`.
- TODO (10 points): Dependabot opens its grouped `github-actions` update on a monthly run after the merge (the interval changed from weekly to monthly, see the entry above).
- TODO (open, no points): commit `93c02991` has a 66-character subject (the limit is 64) and was pushed before the check was read. A fix needs a force-push, which this task forbids; the owner decides.

## TODO (2027-01-01): merge master into the PR 112 tracker (branch `chore/todo-after-merges-27-dec`)

- Branch: `chore/todo-after-merges-27-dec`, pull request 112 (draft, not to be merged).
- Context: master moved to `b9dbb1b3` (pull request 118 merged on 2026-12-31), so pull request 112 is CONFLICTING and DIRTY against master. Its merge base is `1d1c6b3a`. Two files conflict: `CHANGELOG.md` and `docs/task-log.md`. Three files changed on both sides and merged without conflict: `CYLSearchExample.xcodeproj/project.pbxproj`, `docs/instructions/scripts.md` and `scripts/local-ci.sh`; they were checked by hand against master.
- Requirements:
  - Merge `origin/master` into the branch as one merge commit: no rebase, no force push, no change to master or to other branches.
  - Resolve each conflict with master's side for version numbers and paths master changed (the `docs/instructions` move, the 1.120.0 bump); keep the pull request 112 TODO items that are still open.
  - Push the branch normally. Check with `gh pr view 112`: `mergeable` MERGEABLE, still a draft.
  - Do not change the pull request title or body, do not mark it ready, merge nothing, do not use `--admin`.
  - Run only cheap static checks; anything not run is UNVERIFIED.
- Prompt (verbatim; the original is English):
  > Task: fix the merge conflicts on PR 112 in ChenYilong/CYLSearchViewController.
  >
  > PR 112 is "chore: track the work left after merges, bump 1.110.1". Its head branch is chore/todo-after-merges-27-dec. It is a draft tracker, not to be merged. Since master moved (PR 118 merged at 2026-12-31 18:21 UTC, master head b9dbb1b3), GitHub reports it CONFLICTING/DIRTY against master.
  >
  > Steps: 1. Fetch origin. Check out chore/todo-after-merges-27-dec in your worktree. 2. Merge origin/master into it with git merge origin/master. Do not rebase and do not force-push. Resolve each conflict by keeping the master side for version numbers and paths that master changed (for example the docs/instructions move and the 1.120.0 bump), and keep the PR 112 TODO items that are still open. List every conflicted file you resolved in your report. 3. Make one merge commit, in cyl-commit style. 4. Push to origin chore/todo-after-merges-27-dec (normal push, no force). 5. Check with gh: gh pr view 112 --repo ChenYilong/CYLSearchViewController --json mergeable,mergeStateStatus,isDraft,headRefOid. It must show MERGEABLE and still be a draft.
  >
  > Do not: change the PR title or body; mark the PR ready for review; merge anything, or use --admin; touch any other branch or PR, or master; touch the CYLTabBarController repo; run builds or tests beyond cheap static checks (anything not run is marked UNVERIFIED). Skills to follow: cyl-task-start and cyl-commit.
- Prompt (English): the same text; it is already English.
- Acceptance: 100 = pull request 112 shows `MERGEABLE` and `isDraft: true` on the pushed merge commit; both conflicts resolved with master's versions plus the open pull request 112 items; the auto-merged files audited for stale content; the static checks (no conflict markers, `check-scripts-registry.sh`, `bash -n` of the changed scripts) pass. 60 = the merge commit is pushed with no conflict markers and the `gh` state is reported.
- Status (2027-01-01): the merge of `origin/master` (`b9dbb1b3`) is one merge commit; the resolved files are `CHANGELOG.md` and `docs/task-log.md`. At commit time the push and the `gh` check (`mergeable`, `isDraft`) are pending. UNVERIFIED: builds, tests, opening the Xcode project, and the Android, HarmonyOS, Flutter and React Native builds (static checks only). The entry stays `TODO` until the pushed state is checked; marking it `DONE` needs its own commit.

## TODO (2026-12-29): prepare release 1.120.0 (branch `release/1.120.0`)

- Context: 1.110.0 was merged (pull request 115) but never tagged. Pull request 112 only tracks open work: it is never merged and changes no version file.
- Requirements: version and CHANGELOG at 1.120.0, the 1.110.0 section unchanged, README unchanged; no tag, no publish, no push to master; the owner says when to tag.
- Prompt (verbatim; the original is English): "Item 234, owner answer: Skip 1.110.0. Release 1.110.1." Then, after the release floor refused 1.110.1: "Use 1.120.0 for the release PR." and "Set PUB_DEV_ENABLED to false."
- Acceptance: 100 = the bump is merged into master, the iOS run on the merged head is green and the tag 1.120.0 is on this repository and on the mirror; 60 = the bump is committed, the local release checks pass and the pull request is open.
- Status (2026-12-30): 60 reached. Left: merge on green CI, then the tag on the owner's go-ahead. `PUB_DEV_ENABLED` is `false`.

## TODO (2026-12-27): track the work left after merged pull requests (branch `chore/todo-after-merges-27-dec`)

- Context: pull request 108 was merged on 2026-12-27 (`6b5a386`). Pull request 109 and CollectionViewClassifyMenu pull request 99 are to be added when merged. The checklist is the description of the draft pull request of this branch.
- Requirements: read the description, comments and unresolved review threads of each merged pull request; list every missing point as a numbered checkbox with its source; one new branch and one draft pull request; do not merge; do not start an item before the owner confirms the list; do not touch pull requests 107, 110 and 111.
- Prompt (verbatim, relayed by the coordinator; the original is English): "Owner instruction (room message 9b20968f): for each open PR that gets merged, read its description and its comments; find reviewed-but-unresolved comments; identify every missing point as \"## TODO\" with \"- [ ] task number\" lines; move all pending tasks into the description of ONE new branch and ONE draft PR that tracks what is left. Then read that PR's description and start on its to-do items. Mark it as draft, not ready for review. Do not merge it."
- Prompt (English): the original is English.
- Acceptance: 100 = every merged pull request named above is covered and every item is done or signed off by the owner; 60 = the draft pull request lists the points of pull request 108.
- Status (2026-12-27): list of pull request 108 written; items not started, waiting for the owner's confirmation.

## TODO (2026-12-27): release 1.110.0 (branch `release/1.110.0`)

- Context: a release version is at least the version of CYLTabBarController's master podspec
  (`scripts/check-min-release-version.sh`), which is 1.110.0, so 1.101.2 and 1.102.0 can no longer be tagged. The owner's answer
  covers two packages, each in its own repository; this entry is about CYLSearchViewController. The release takes the changes
  since tag 0.1.5 (`CHANGELOG.md`); the open pull requests 109 to 114 are not part of it.
- Requirements:
  - Release 1.110.0; no new CYLTabBarController release.
  - The pub.dev upload is switched off for this tag.
- Prompt (verbatim; the original is English): "Yes, release both (their own repos, no CYLTabBarController release)" and
  "Yes, with pub.dev publish switched off for this tag"
- Acceptance: 100 = the tag 1.110.0 is on this repository and on the mirror, and the Release run shows `publish` succeeded and
  `pub.dev` skipped, after a green iOS run on the merged head; 60 = the version bump and CHANGELOG are committed and the commit
  message, podspec parity, licence, resolve and mirror checks pass.
- Status (2026-12-28): 60 reached. Left: the Xcode part of local CI, the pull request and merge, the iOS run on the merged head,
  the tag.
- TODO (after the tag): update `CrossPlatform/flutter_cylsearch/README.md` line 71 ("none does yet") and `docs/bottom-search-bar.md` line 163, which become false with the tag (the plugin still asks from "0.1.5"; neither file is in the mirror).

## TODO (2026-12-27): Android and Flutter dependency pins, pub.dev login (branch `release/1.110.0`)

- Context: found while preparing release 1.110.0; not fixed in that release. (1) The Android core does not compile against
  Maven `io.github.chenyilong:cyltableviewplaceholder:0.1.0` (`cyl.placeholder.maven` in `android/merged/gradle.properties`,
  the only version under that name): `bash scripts/publish-platforms.sh android 1.110.0` (dry run, no upload) ends at
  `:cylsearch:compileReleaseKotlin FAILED` with `CYLPlaceholderHUDProgressStyle`, `progressStyle`,
  `componentsForPageLoadFailed`, `setBackgroundColor` and `isClickable` unresolved. (2) The Android sides of
  `CrossPlatform/flutter_cylsearch` and `CrossPlatform/react-native-cylsearch` ask for
  `cyl-search-view-controller:0.1.3`, whose AAR (and that of 0.1.4) lacks `CYLSearchBarBackForwardButtonStyle`,
  `CYLSearchBarCancelButtonStyle`, `CYLSearchIconEngines` and `CYLSearchURLCompletion` (compared by class list; the
  wrappers were not built). (3) The pub.dev upload of 0.1.5 ended `Authentication failed!` (run 49169298906).
- Requirements: the Android core compiles against published Maven artifacts; the two wrappers ask for a core version that
  has the classes they import; the pub.dev automated publishing login works. Constraints: moving to
  `cyl-table-view-place-holder` also moves placeholder-refresh and classifymenu (`scripts/publish-android.sh` rejects a POM
  with old and new sibling names mixed), and `android_prerequisites` in `scripts/publish-platforms.sh` names the old ones.
  `cyl-table-view-place-holder` 1.101.2 has the class `CYLPlaceholderHUDProgressStyle` and the name
  `componentsForPageLoadFailed`; no compile against it was tried. A published pub.dev version cannot be replaced.
  `cyl-collection-view-classify-menu` is not on Maven Central yet (404 on 2026-12-28; `bash scripts/check-maven-gate.sh`), so it
  has to be published before the pins can move.
- Request (2026-12-27, summarized): record the Android and Flutter pin problem as one TODO entry; not fixed in this release.
- Acceptance: 100 = the Android publish dry run succeeds, both wrappers build their Android side against the published core,
  and a release publishes to pub.dev; 60 = the Android publish dry run succeeds.
- Status (2026-12-28): open. For 1.110.0, `PUB_DEV_ENABLED` is set to `false` before the tag and the Maven Central job stays
  unapproved (owner's decision). The variable stays `false` after the tag; restoring it is the owner's decision once this entry
  is closed.

## TODO (2026-12-26): lint for every platform and language (branch `ci/platform-lint`)

- Context: the research is `docs/Lint-Rules-Research.md` of ChenYilong/CYLDeallocBlockExecutor (version 10, read in full). Today only ShellCheck on `scripts/*.sh`, `flutter analyze` (plugin and bottom bar) and ESLint of the React Native package run in CI. SonarCloud already analyses with "Sonar way comprehensive" for every language and the "Sonar way" gate (public API, 2026-12-26).
- Requirements: lint for every platform and code language; follow the research (SonarCloud quality profiles and gates as far as it says they can go); same profile and gate where allowed; list in the pull request which languages have which tool and which have none; do not change CYLDeallocBlockExecutor or CYLTabBarController (report instead); run each new lint locally and report counts; new gates do not fail existing code; report findings not fixed; one draft pull request, never merged or marked ready; heavy jobs take the lock `cyl-heavy.lock`; no tests on the Windows emulator.
- Prompt (verbatim; the original is English): "Owner request: read https://github.com/ChenYilong/CYLDeallocBlockExecutor/blob/master/docs/Lint-Rules-Research.md first. Then add lint for every platform and code language in this repo, following that research: SonarCloud Quality Profiles and Quality Gates as far as the doc says they can do. Languages in the repo include Objective-C and Swift (iOS), Kotlin (Android), ArkTS (HarmonyOS), TypeScript/React Native, Dart (Flutter), WeChat mini program JS/WXML, and shell and YAML. Use the same profile and gate for each language where the doc allows it, and list in the PR body which languages have which lint tool and which have none."
- Acceptance: 100 = every code language has a linter or a stated reason for none, each runs locally with counts, CI runs those a runner can run, the draft pull request is green; 60 = configs, script and counts exist and the draft pull request is open.
- Status (2026-12-26): 60 reached, 100 not. Draft pull request 108; counts and tools in `lint/README.md`. On `68f6833b` GitHub passes the seven lint jobs, the platform jobs, `shellcheck` and SonarCloud (0 open issues); the iOS macOS jobs were still queued. All `lint.sh` targets pass locally, `arkts` included.
- Left: the iOS jobs' result; a full local `--quick` run (Android stopped unfinished at a load average of about 790); the review after a green local run (tag `ci-cd`); Objective-C, WXML and WXSS have no linter; no ast-grep rule; ArkTS lint does not run in CI.

## TODO (2026-12-22): pending work after pull requests 95, 93 and 96 (branch `chore/pending-tasks-after-pr93`)

- Context: pull requests 95 (`5417f1a7`), 93 (`f0578ab5`) and 96 (`5159ae91`) were squash-merged into `master`; 90 was merged before (`fff97f63`). This branch is the only one that tracks what they left open; the checklist is the description of its draft pull request.
- Requirements: read every description, comment and review thread; carry over each missing point; then do what can be done and verified on this Mac.
- Prompt (verbatim): "Merge all open PRs into the master/main branch.after ci is green. fix merge conflict . For each open PR you merge, perform the following steps: Read the descriptions and comment sections of all PRs ready for merging; pay attention to comments that have been reviewed but not marked as resolved; identify any missing points; and move all pending tasks to the comment section of a new branch you create. In the PR description, ensure that this operation creates only a single branch to track the remaining tasks. Once all merges are complete, begin reading the description section of the newly created PR and start working on the to-do items, and mark as draft , not ready to review."
- Prompt (English): the original is English.
- Acceptance: 100 = every item of the checklist is done or signed off by the owner; 60 = the checklist exists and every item that needs only this Mac is done.
- Done here: the `ios-alignment:begin` marker is back and `docs/ios-api-alignment.md` is regenerated with the ClassifyMenu checkout; the Flutter table generators no longer report a member named after a type (`CYLSearchPageLifecycle.Function`); the `UNVERIFIED` markers are gone from the Android and Flutter error page and lifecycle code, which is compiled and unit tested (not run on a device); the full local CI dry run owed by pull request 96 ran (entry below).
- Also done: `isShowing` maps to `CYLSearchPageLoadState.showsFailure` in the Flutter and React Native tables; a mini program test collects a page and sees its teardown run.
- Status (2026-12-22): 60 reached, 100 not. `bash scripts/local-ci.sh` at `123dae44`: 31 passed, 0 failed, 0 not run. Wrapper example builds at `123dae44` (arm64 Mac, Xcode 27.2): Flutter Android passes. Three fail, none from a file changed here: React Native Android (`libs.json` unresolved in the tab bar's `Example-Android/tabpages/build.gradle.kts` line 34, the same line at the old pin `ca4caa27`); Flutter iOS (Swift Package Manager: identity `flutter_cylsearch` does not match the package `cyl_search_view_controller`); React Native iOS (the example `Podfile` pins CYLTableViewPlaceHolder `97b6093b`, 1.1.0, which has no `progressStyle`).
- Second prompt (verbatim, owner: "continue", relayed by the coordinator): "First re-read PR #100 description and state with gh. Then work what can be done and verified on this Mac, on the #100 branch: (1) the three failing example builds: React Native Android, React Native iOS, Flutter iOS; (2) the two Small items; (3) for draft #99, compare its CYLSearchPageLoadCoordinator with the one #93 put on master and recommend what to keep. Do not merge or close #99 or push to it. Leave Windows, WeChat DevTools, device and owner-decision items unchecked. If a fix belongs in another repository (tab bar, placeholder library), record it on #100 instead of changing that repo."
- Continued (2026-12-22, built in a clean `/private/tmp` worktree: the vault volume writes `._*` files that break Android and ESLint): React Native iOS now builds (`xcodebuild` Debug, iphonesimulator, BUILD SUCCEEDED): the example `Podfile` takes CYLTableViewPlaceHolder by tag `2.0.4`, the version the core's `Package.swift` names for the `-Swift` mirror, and `Podfile.lock` is refreshed (it still held 1.100.6). React Native Android builds (`./gradlew :app:assembleDebug`, BUILD SUCCESSFUL in 24 minutes): the `libs.json` failure did not come back in a clean worktree, so it was stale build state, not the pin. Flutter iOS still fails on Flutter 3.47 (corrected 2026-12-23, below): Flutter 3.47 (`swift_package_manager.dart`) names a path plugin's symlink after its folder but its SwiftPM package after the plugin name, so the folder must be called like the package; `CrossPlatform/flutter_cylsearch` (plugin `cyl_search_view_controller`) and the tab bar's `CrossPlatform/flutter_cyltabbar` (plugin `cyl_tab_bar_controller`, repository CYLTabBarController) both differ. The `UNVERIFIED` notes of the Flutter and React Native forward rows are gone (each claim was read in the source or a test; Hermes support of `FinalizationRegistry` stays for the owner), and the simulator skill no longer names a Homebrew path.
- Third prompt (verbatim, the coordinator's message): "Continue: port the three fixes from PR 99 … on the PR #100 branch: failure text set before the Failed phase, Flutter address handed once, Flutter editing check. Keep the master coordinator API; do not merge, close or push to #99. Add or update tests, run local CI, wait for GitHub checks. Also for Flutter iOS: rename our plugin folder CrossPlatform/flutter_cylsearch to the plugin name only if that is self-contained and verifiable here; do not change the CYLTabBarController repo, and record what stays blocked on it."
- Continued (2026-12-22, ports from PR 99, master's coordinator API kept): (1) the failure description is set before the phase changes to Failed on Flutter, React Native and HarmonyOS (the mini program already did), so an observer called by the phase change reads it; tests on Flutter, React Native and the HarmonyOS host logic. (2) Flutter hands an address to the field once: master's coordinator calls `setText` only when the address differs from the one shown, so there was nothing to port (a test pins it). (3) Flutter editing check: `editingBegan()`, `editingEnded()` and `isEditing` on the coordinator (pass them to `CYLSearchBarView.onBeginEditing` and `onEndEditing`); a new address waits while the person edits and shows when editing ends, like Android's `bar.isActive`. The doc comments of the Flutter coordinator say "Compiled and unit tested, not run on a device" instead of `UNVERIFIED`.
- Fourth prompt (the coordinator's message, summarized): refresh the tracked Flutter example `Package.resolved` that pins `CYLSearchViewController-Swift` 0.1.0 to a released tag that has the members the plugin uses; verify without the folder rename or a CYLTabBarController change; tag and release nothing.
- Continued (2026-12-22, Flutter example pins): tag 0.1.5 of `CYLSearchViewController-Swift` has `embedsInNavigationBar`, `showsBackForwardButtons`, `canGoBack`, `canGoForward`, `backForwardButtonStyle` and `liquidGlass`; the file now pins it, with ClassifyMenu 1.0.5, DeallocBlockExecutor 1.5.3, tab bar 1.101.2, placeholder 2.0.4 and Rive 6.32.1 (generated by SwiftPM in a temporary worktree). Check there, with both plugin folders renamed and the tab bar plugin taken from a local copy: `flutter build ios --simulator --debug` shows 0 Swift compiler errors; it then stops at the step `flutter_cyltabbar ref not found in pubspec.yaml`, which is this repository's own build phase `Fetch Rive tab icons` (it needs the `ref:` line a local copy does not have). Not verified in this repository's own layout then.
- Fifth prompt (owner, verbatim, 2026-12-23): "continue fix all pr to 100 scores" (the coordinator passed on the review of `215f0e61`, comment 7980799584, and the pieces of pull request 99, comment 7980799667).
- Continued (2026-12-23): Flutter 3.50.4 (a separate copy) builds the iOS example in this repository's own layout with the committed pubspec: `BUILD SUCCEEDED`, `CYLSearchViewController-Swift` 0.1.5. No folder rename is needed; Flutter 3.47 and older still fail. Fixed: the Flutter iOS bridge (`setText`, editing events), the two Flutter coordinator defects, the React Native iOS text prop, the error page texts in four languages, and the ports from pull request 99. Left: a second failure while the error page shows keeps the first text on iOS, HarmonyOS, the mini program and React Native; the owner decisions.

## DONE (2026-12-18): simslim steps in the simulator skills and example rule 21 (branch `docs/read-tag-before-example-and-ci`)

- Branch: `docs/read-tag-before-example-and-ci`; pull request base: `master`. The rule itself (tag `ci-cd`, `docs/instructions/ci-cd.md`, "Simulators in a local CI dry run") came with #97; see the next entry. This entry covers only what this pull request adds: the steps in the skills `cyl-ci-wait` and `cyl-simulator-run` and rule 21 of `docs/instructions/example-demos.md`, each one line plus a link, so the rule has one home.
- Prompt (verbatim):

```text
找到本项目instructions 相关文件（可能包含根目录的agent Claude文件instructions 文件， 首先确认下面内容的归类。如果agent Claude文件文件超出每个文件200行限制，则优先放入docs 里的instructions文件夹合适文件，）以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入，并且在本次任务中就执行一次下面的指令：

执行example 操作前，必须全文阅读example 对应的tag文件。

执行ci cd 操作前，必须全文阅读ci cd 对应的tag文件。再进行ci cd操作。 进行dry run local ci的时候，优先使用mobai 进行模拟器操作，如果本地机器没有安装就安装并优先使用以此完成模拟器调试截图等行为：brew install mobai-app/tap/simslim
```

- Translation: find the instruction files (root agent, Claude and instructions files; decide where the text belongs; when a root file would pass 200 lines, put it into a fitting file of `docs/instructions`) and the skill files; create files when missing; write in English; carry out the instruction once in this task: read the example tag file in full before any example operation; read the ci-cd tag file in full before any CI/CD operation; during a local CI dry run use mobai first for simulator work (the tool is `simslim`), and when it is not installed on this machine install it and use it for simulator debugging, screenshots and so on: `brew install mobai-app/tap/simslim`.
- Acceptance: 100 = the rule is in the tag file, both skills and the example rule, and one full local CI dry run slimmed its own simulator; 60 = the rule and the skill steps are written. Status: DONE (60 reached; the 40 missing points are the TODO below).
- Evidence: `simslim 0.18.0` (arm64) slimmed a throwaway simulator (173 of 173 services disabled), booted it and took an `xcrun simctl io` screenshot; the simulator was deleted. `bash scripts/local-ci.sh --quick`: 21 passed, 1 failed ("committed tables up to date", only because the tree was uncommitted), 2 not run (no JDK 17, no Flutter). GitHub CI is green at the head of the pull request.
- TODO (40 points): run the full `bash scripts/local-ci.sh` (without `--quick`) on an arm64 Mac with `simslim` installed, and record the `Simulator` row of its summary.
- DONE (2026-12-21, the 40 points): the full `bash scripts/local-ci.sh` ran on an arm64 Mac (Xcode 27.2) at `4206fb4f`: 31 passed, 0 failed, 0 not run; `Simulator` row: "slimmed with simslim" (pull request 93, comment 7904472551).

## TODO (2026-12-18): close the HarmonyOS parity rows of PR #69 (branch `claude/keen-turing-qhxdfg`)

- Context: the HarmonyOS table had 59 rows marked TODO; ten were open work (`CYLSearchLoadErrorPage`, `loadRetryHandler`, `CYLSearchPageLifecycle`). The N/A rows (UIKit-only) are the owner's to sign off.
- Requirements: port the error-page model and `loadRetryHandler` to ArkTS from iOS; Node tests; regenerate the tables.
- Prompt (verbatim): "go ahead and open the HarmonyOS parity PR"
- Prompt (English): same.
- Acceptance: 100 = every open row filled and a DevEco build passes; 60 = model and bar property filled, Node tests pass, tables regenerated.
- Status (2026-12-18, static first): HarmonyOS, React Native, mini program, Flutter and Android now carry `CYLSearchLoadErrorPage`, `loadRetryHandler` and `CYLSearchPageLifecycle`; every new symbol is marked `UNVERIFIED (static, not built)`. Tables: HarmonyOS 588/0 TODO, mini program 588/0, Android 588/0, Flutter 588/0, RN 588/0. Linux checks: HarmonyOS host tests 186 pass, RN jest 108 pass, mini program 264 pass, `local-ci.sh --quick` only the known SC2015 note and the jobs needing JDK/Flutter. Not done: iOS rows of `docs/ios-api-alignment.md` (34) and the reverse-table extras (14 each) go to the Mac session; builds and emulator runs go to the Windows session. Score now: 75/100 (100 needs the hand-off tests passing; 60 met).

## TODO (2026-12-18): all-platform interface score to 100: iOS rows on this Mac, hand-off of the rest

- Branch: `feat/ios-parity-100` (from `master` at `861be0a8`); pull request base: `master`; draft until the checks pass.
- Prompts (verbatim):

```text
continue TODO (missing points): advisor opus
advisor点评目前全平台接口实现得分 以及下一步计划与建议。并立即让默认模型sonnet按照建议去实现。将得分优化到100转发合适任务给其他session 直接
dry-run the release script for
使用本机环境进行测试，iOS在macos机器，其余在windows机器。转发任务给相应session无需等待ci结果。集成方自己测试，只保留编译检查，不跑上面这完整套件
```

- Translation: the advisor reviews the current all-platform interface scores with a plan; the default model implements the advice right away; raise the scores to 100 and forward fitting tasks to other sessions directly; dry-run the release script; test on the local machine (iOS on the Mac, the rest on the Windows machine); forward tasks without waiting for CI; integrators run their own tests, so only compile checks, not the full suites.
- Scores on `master` 861be0a8: Flutter, React Native, HarmonyOS, mini program forward tables 98 each (10 rows: `loadRetryHandler`, `CYLSearchLoadErrorPage`, `CYLSearchPageLifecycle`; PR 93 carries them); reverse tables Flutter and React Native 97 (11 rows each); Android table 98 (7 rows); iOS table 96, section A 92 (34 rows, probably stale).
- Release dry run `scripts/release.sh 1.101.2` on `861be0a8`: the version floor passes, then "no successful iOS run" (run 50188051511 queued). No `--apply`.
- Plan: (1) find which iOS TODO rows already exist in `Sources/CYLSearchBar`; regenerate the table; (2) implement the rows that are still missing in the Swift core, compile check only; (3) hand the Windows rows to the Windows session.
- Acceptance: 100 = the iOS tables at 100 with a compile check, the Windows rows handed off; 60 = the iOS table regenerated and the missing rows listed. Status: TODO.

## DONE (2026-12-18): slim the simulator in a local CI dry run with simslim; read the example and ci-cd tags first (branch `feat/ios-url-field-launch-view`)

- Prompt (verbatim, the instruction part): "执行example 操作前，必须全文阅读example 对应的tag文件。 执行ci cd 操作前，必须全文阅读ci cd 对应的tag文件。再进行ci cd操作。 进行dry run local ci的时候，优先使用mobai 进行模拟器操作，如果本地机器没有安装就安装并优先使用以此完成模拟器调试截图等行为：brew install mobai-app/tap/simslim"
- Prompt (English): before any example operation read the example tag file in full; before any CI/CD operation read the ci-cd tag file in full; when dry-running local CI prefer mobai for simulator operations, install it when missing (`brew install mobai-app/tap/simslim`) and prefer it for simulator debugging, screenshots and the like.
- Classification: tag `ci-cd`, pointer from `example-demos`; the text is in `docs/instructions/ci-cd.md` ("Simulators in a local CI dry run"), one clause in `AGENTS.md` and `instructions.md` (180 lines each), skills `cyl-ci-wait` and `cyl-simulator-run`.
- Done: `simslim 0.18.0` installed (arm64); both tag files read in full; `scripts/local-ci.sh` slims its own simulator. Finding: simslim only turns off simulator background services (173 of 173 on a probe simulator, first slimming about 2 minutes); it takes no screenshots, so screenshots stay `xcrun simctl io`.
- Local dry run, full (`bash scripts/local-ci.sh`, simulator "slimmed with simslim"): Swift package core, Example build, analyze, no warnings in Sources/, Unit tests and Example screenshots pass. Two rows failed and were fixed in this branch: the committed tables (they reference the iOS sources, regenerated) and the HarmonyOS string parity (the Japanese `search.stop` differed from Android). On the final commit `6c7e33a4`: `bash scripts/local-ci.sh --quick` 22 passed, 0 failed, 2 not run (no JDK 17, no Flutter on this Mac); the macOS jobs were not repeated after the last two commits (a strings file and regenerated tables).
- Effect on the tables: the reverse tables of Flutter and React Native went from 97 to 98 (11 to 5 TODO rows); the forward tables lost one point (Flutter 97, React Native 97, mini program 97, HarmonyOS 98) because iOS gained 10 rows the other platforms must port.
- Status: DONE.

## DONE (2026-12-18): close the real iOS gaps of section A of docs/ios-api-alignment.md

- Branch: `feat/ios-url-field-launch-view` (from `master` at `861be0a8`).
- Request (owner): regenerate section A (about 24 of 34 `TODO` rows are stale), then implement the real gaps:
  `CYLSearchBarView.isLoading`, `isURLField`, `applyURLFieldInput`, `selectsAllOnFocus`, the delegate callback
  `searchBarViewStopButtonClicked`, and the `CYLSearchView` launch view members `launchTagView`,
  `showsHistoryAndSuggestionsLaunchView`, `suggestionsSectionTitle`, `showsLaunchViewUntilTextChanges`.
  `CYLSearchPageLoadCoordinator` stays `TODO` (owner decision pending).
- Translation: bring the iOS core to parity with the Android core for these members; a row is done only because the code exists.
- Acceptance: 100 = all nine members exist, the table regenerated, the library compiles, the public API comment check passes;
  60 = the table regenerated and the bar members exist.
- Status: DONE (2026-12-18). Section A 98 -> 99 (470 of 471 rows); the library builds (`BUILD SUCCEEDED`) and
  `scripts/check-public-api-comments.sh` passes. `CYLSearchController` keeps its own launch view (not forwarded). Left `TODO`:
  `CYLSearchPageLoadCoordinator` (owner decision). Not verified: runtime behaviour (no simulator run, no tests, by request).

## TODO (2026-12-18): merge all open pull requests, then release the bumped version 1.101.2

- Branch: `chore/release-1.101.2` (from `master` at `5645d0eb`); pull request base: `master`.
- Request (owner): 
```text
releaee new  bump version , merge all open pr first
```
- Translation: release a new version with a version bump; merge all open pull requests first.
- State: #85 and #89 merged with green CI. #90 is open: its CI is red until CollectionViewClassifyMenu bundles CYLTabBarController 1.101.2, and it conflicts with `master`; the owner decides. `release.sh 1.101.2` dry run passed on `091eadc3`.
- Plan: podspec `s.version` 0.1.4 to 1.101.2; merge when green; dry run again; `--apply` once #90 is decided.
- Acceptance: 100 = the tag 1.101.2 is on this repository and the mirror and the release workflows pass; 60 = the bump is on `master` and the dry run passes. Status: superseded, see the next line.
- Superseded (2026-12-28): 1.101.2 was never tagged and is now below the release floor; #90 has since merged. Its changes ship
  in 1.110.0 (see "release 1.110.0" above).

## TODO (2026-12-17): merge all open PRs, one draft tracking PR, work its to-do list

- Branch: `chore/tracking-after-pr80` (from `master` at `6bfb4909`); pull request base: `master` (no other pull request is open); the pull request is a draft, not ready for review.
- Context: every earlier pull request is merged (#73, #75, #76, #78 to #84; #77 closed); none is open. So nothing is left to merge and no review thread is unresolved. The work left over from #76 and the later sessions is tracked here, in this single branch.
- Requirements: merge all open pull requests after CI is green and fix conflicts; read their descriptions and comments; move pending items to the comment section of ONE new branch; then work the items in that pull request; mark it as draft.
- Prompt (verbatim):

```text
Merge all open PRs into the master/main branch.after ci is green. fix merge conflict . For each open PR you merge, perform the following steps: Read the descriptions and comment sections of all PRs ready for merging; pay attention to comments that have been reviewed but not marked as resolved; identify any missing points; and move all pending tasks to the comment section of a new branch you create. In the PR description, ensure that this operation creates only a single branch to track the remaining tasks. Once all merges are complete, begin reading the description section of the newly created PR and start working on the to-do items, and mark as draft , not ready to review.
```

- Acceptance: 100 = every item in the first comment is done or handed to the owner with a reason, and the pull request stays a draft; 60 = the pull request exists as a draft with the items in its first comment.
- Status: in progress (2026-12-17). Done: SonarCloud gate on master OK; the #79 workflow edits are on master; the mirror was checked read-only; the release dry run of `scripts/release.sh 1.101.2` passes the version floor and stops at the CI gate, because master's own iOS run 49794566470 failed on one timing assertion (`testI1BarDoesNotJumpOnActivation`, 5 samples where it needs more than 10); the failed job was re-run. Handed to the Mac and Windows sessions with the row lists and compile checks only (2026-12-17): the iOS and wrapper parity rows, the iOS flaky-test fix, the Gradle, hvigor and DevTools compile checks. Owner decisions stay in the first comment of the pull request.

## DONE (2026-12-17): make the I1 activation frame sampler elapsed-time based (branch `fix/i1-sampler`)

- Request (owner, 2026-12-17): read the comments of the open pull requests, take out the to-do items and do them.
- Cause: `testI1BarDoesNotJumpOnActivation` needs more than 10 frame samples; a loaded runner drew 5 in the fixed 1.2 s wait (master run 49794566470).
- Plan: after the 1.2 s wait keep sampling until there are more than 10 frames, 5 s at most. The threshold and the 0.5 pt check stay. Verified: the 8 tests of `CYLSearchIssueScenarioTests` pass on an iOS 26.5 simulator (not on a loaded runner). Status: DONE.

## TODO (2026-12-16): release version floor, not below CYLTabBarController master (branch `ci/release-min-version`)

- Prompt (verbatim): see docs/instructions/ci-cd.md, "Release version floor" (an English prompt, quoted there in full).
- Requirements: before a release, read line 3 of CYLTabBarController's master podspec; the release version must be greater than or equal to it, on every platform; in the release script and the CI/CD workflows.
- Done: `scripts/check-min-release-version.sh` (+ `scripts/test-min-release-version.sh`, 15 cases pass; the script ran against the real file: 1.101.2 passes, 0.1.6 fails), called from `scripts/release.sh` (check 0) and `scripts/publish-platforms.sh`; the test runs in `scripts/local-ci.sh`; rule in ci-cd.md, summary in `AGENTS.md` and `instructions.md`, skill `cyl-ci-wait`, docs/Release.md. shellcheck clean.
- TODO: (0) push the two workflow edits (a first step in the `publish` job of `release.yml`, the test step in the `shellcheck` job of `ios.yml`): GitHub refused them, the session's token has no `workflow` scope; they are kept as a patch and apply with `git apply`; (1) the pending release can no longer be `0.1.6`: the owner picks the next version (1.101.2 or higher), then the CHANGELOG heading is renamed and `bash scripts/release.sh <version>` is dry-run again; (2) a real tag run of `release.yml` with the new step (not run); (3) the floor is read from the tab bar's master, so a tab bar release changes the minimum for the next release of this project.
- Rubric: 100 = a tag run shows the step passing and a lower tag refused; 60 = this change merged. Status: TODO.

## TODO (2026-12-16): learn-codebase run at e2b43c20, skills refresh, README and integrator steps

- Branch: `docs/learn-codebase-2026-12-16` (from `master` at `e2b43c20`); pull request base: `master`.
- Request (owner, 2026-12-16, paraphrased; paths left out): stay on master; follow `docs/learn-codebase/README.md` to run learn-codebase and write the outputs to the directory it names; then update the skills files in the mirror ("image repository" read as `ChenYilong/CYLSearchViewController-Swift`; owner confirmed the sync after merge), update the repository README, and give integrators detailed steps for using the skills.
- Plan: ten read-only agents by area, drafts outside the repository, scan, skills edited only for verified facts, README and `scripts/spm-mirror-README.md` refreshed. The notes in `docs/learn-codebase/notes/` stay uncommitted until the owner approves (guide section 5).
- Left for later: move or delete the 2026-11-29 snapshot; apply the hand-offs listed in `docs/learn-codebase/notes/CHANGES.md`; sync the mirror after the merge and record the mirror commit.

## TODO (2026-12-16): first learn-codebase run with the new guide, skills and integrator steps

- Branch: `docs/learn-codebase-first-run` (child of `docs/learn-codebase-single-notes`, pull request 78; base of this pull request is that branch, as `docs/instructions/git.md` requires, so pull request 78's pending CI queue is not reset; retarget to `master` after 78 merges). Mode: first full run. `OUTPUT_DIR`: `docs/learn-codebase/notes/`; `SKILLS_DIR`: `.agents/skills/`.
- Context: the guide of pull request 78 defines the run (one stable notes set, skills updated while reading, mirror README refreshed from the verified skills, plugin). The "image repository" of the prompt is read as the Swift mirror `CYLSearchViewController-Swift`: its skills reach it only through `scripts/sync-spm-mirror.sh`, so this task edits the skills and the mirror README template in this repository and does not push to the mirror.
- Preflight (guide section 0): MISSING for this checkout. The only same-project watch root points at another checkout of this repository; the main checkout has no `docs/learn-codebase` folder (it is on an older branch), so `add_watch_root.py` cannot run there. Shared claude-mem settings were not changed and the worker was not restarted (owner decision). The notes reach claude-mem when a watched checkout pulls them.
- Requirements: stay on the current branch; run the guide on this branch's code; write the outputs in `OUTPUT_DIR`; update the skills; update the repository README; write detailed integrator steps for using the skills to integrate this project.
- Prompt (verbatim):

```text
Keep on master / main branch.  Keep on current branch. Follow the
  instructions in the project documentation
  (docs/learn-codebase/README.md) to run the learn-codebase command
  on current branch. read code of current branch.. In accordance
  with this documentation, generate the learning outputs in the
  specified directory. Once generation is complete, update the
  files relating to ‘skills’ in the image repository, update the
  repository’s README, and provide detailed steps for integrators
  on how to use the ‘skills’ to integrate this project; the more
  detailed, the better.
```

- Prompt (English): the original is English.
- Acceptance (100): notes for every area in `notes/` (header: commit read, date, unverified; each file under 64 KB), `report.md` and `CHANGES.md`; every skill change verified in code and logged; `README.md` has a section for integrators; the integrator guide (`docs/skills/cyl-search-integration`) has detailed, step-by-step instructions including the plugin route; mirror README template refreshed; scan for private data clean; checks pass.
- Acceptance (60): notes for all areas, report and CHANGES written, README section and skill steps updated; verification items listed as TODO.
- Status: started.

## TODO (2026-12-16): learn-codebase guide, skills in the mirror and a Claude plugin (port of CYLTableViewPlaceHolder PR 91)

- Branch: `docs/learn-codebase-single-notes` (from `master` at `cf6dcc1a`); pull request base: `master`. Project `CYLSearchViewController`, owner `ChenYilong`, mirror `ChenYilong/CYLSearchViewController-Swift` (exists; synced by `scripts/sync-spm-mirror.sh`, secret `SWIFT_MIRROR_TOKEN` in `release.yml`).
- Context: the guide `docs/learn-codebase/README.md` still prescribes one dated folder per run and has no preflight, request format, skills-while-reading or plugin sections. `scripts/sync-spm-mirror.sh` replaces everything in the mirror except `.git` from a fixed path list, so skills pushed by hand would be deleted by the next sync and by every release (`scripts/release.sh` and `.github/workflows/release.yml` both call it). `docs/skills/cyl-search-integration` is the existing third-party integration skill (outside `.agents/skills`). `.agents/skills` is 2.9 MB; `uikit` alone is 2.5 MB (third party, MIT) and five `swift-*` skills are PolyForm-Perimeter-1.0.0 (each folder carries `UPSTREAM-LICENSE`).
- Requirements: the six steps and the VERIFY and HARD RULES blocks of the prompt below; one branch and one pull request; the pull request changes what every release pushes to the mirror, and says so.
- Prompt (verbatim; the owner pasted it in the session of 2026-12-16, with the VALUES left as the placeholders shown; they resolve to PROJECT `CYLSearchViewController`, OWNER `ChenYilong`, MIRROR `CYLSearchViewController-Swift`, SOURCE_BRANCH `master`):

```text
Port the "learn-codebase guide + skills mirror + claude plugin" setup from ChenYilong/CYLTableViewPlaceHolder PR #91 to this project. Read that PR (gh pr view 91 --repo ChenYilong/CYLTableViewPlaceHolder, its diff and its comments) first, then adapt it. Follow this project's own AGENTS.md, CLAUDE.md and instructions.md (branch, pull request, commit rules, bilingual docs, file-size limits) before anything else.

VALUES (fill in; derive what you can from the repository, and ask only if you cannot)
  PROJECT       = <project name, the git repository's root folder name>
  OWNER         = <GitHub owner>
  MIRROR        = <PROJECT>-Swift   (the mirror repository OWNER/<PROJECT>-Swift; it already exists and you can write to it; if this project's mirror has another name or purpose, say so and use it)
  SOURCE_BRANCH = <the branch pull requests merge into, master or main>
  INTEGRATOR_SKILLS = <the skills an integrator needs; decide in step 5>

GOAL
After every learn-codebase run, the notes live in one stable place, the skills in .agents/skills/ are updated while reading, the skills reach the mirror repository, the mirror's README shows how to integrate the component with them, and integrators install them with "claude plugin".

STEPS (do them in this order; one branch from SOURCE_BRANCH and one pull request for all of it)

1. Guide: docs/learn-codebase/README.md (English only; create it if the project has none, otherwise update it and keep its project-specific facts). It must contain:
   - Section 0, preflight: before a run, check that ~/.claude-mem/settings.json field CLAUDE_MEM_MEMORY_WATCH_ROOTS (a string holding a JSON array) has an entry whose path is <repo>/docs/learn-codebase (or contains OUTPUT_DIR) and whose project is PROJECT. Include a read-only Python script that prints OK or MISSING. On MISSING: stop, append the entry with a backup, restart the claude-mem worker, verify, check again; never create or repair settings.json yourself; never print other projects' paths into notes, commits or pull requests.
   - One stable set of notes, not one folder per run: OUTPUT_DIR default docs/learn-codebase/notes/ with stable file names (report.md, notes-<area>-<n>.md, CHANGES.md as an append-only log of runs). No dates in folder or file names. Each note starts with a header: commit read, date, "unverified". Keep each file under 64 KB. Migrate an existing dated folder with git mv.
   - Request format: every request carries OUTPUT_DIR and SKILLS_DIR (default .agents/skills/) plus a mode (weekly, or release <tag>); the learn-codebase skill has no output option, so give both values verbatim to every agent. Check OUTPUT_DIR is inside the repository, not git-ignored, not ~/.claude-mem/deliverables.
   - Routine: weekly = incremental (git diff --stat <last commit read>..HEAD, re-read only changed areas, skip when nothing changed); before each release = full pass on the release commit plus every area changed since the previous release tag, done before the tag is created.
   - Evaluation table of "dated folder per run" versus "one set updated in place" (size per year, claude-mem revisions pile up, staleness, review cost) and the recommendation: one set.
   - Skills are updated WHILE READING, one area at a time: read the area, write its note, verify each fact that changes an integrator's view in the code or by running the check, edit the matching skill at once, log it in CHANGES.md. Unverified leads never go into a skill. One owning agent per skill (conflicts); hand-off lines for other areas' skills. If SKILLS_DIR is write-protected, write a patch file into OUTPUT_DIR and ask the owner; do not work around it.
   - Table: changed area -> skill to update (build it from this project's real skills and areas).
   - Privacy/commit rules of the existing guide stay (public repository: clean paths, scan, owner approval before committing notes).
   - Checklist covering every item above.

2. Mirror sync. READ the project's sync script (for example scripts/sync-spm-mirror.sh) before changing anything: in the original project it REPLACES everything in the mirror except .git from a fixed list of paths, so files pushed by hand are deleted by the next sync and by every release. Extend its archive list with .agents/skills and .claude-plugin, each only when the commit has it (git cat-file -e "$SHA:<path>"), so old commits still work. Run shellcheck. Document in the guide (section 9): mirror name rule <PROJECT>-Swift; skills are edited in the source repository and published from the mirror; every integrator-facing link points at the mirror; after a run: merge the skill pull request first, then run the sync script from the repository root with the mirror token (the project's secret name, never printed), verify with gh api repos/OWNER/MIRROR/contents/.agents/skills, record the mirror commit in CHANGES.md. Never edit the mirror by hand. If no sync script exists, build the smallest one with the same rules (never force-push, only sync a pushed branch, record the source commit in the mirror commit message).

3. Mirror README. The mirror's README.md is generated at each sync from a template in the source repository (for example scripts/spm-mirror-README.md with @SHA@ and @BRANCH@ placeholders). Add an "Integrate with the agent skills" section to that template: install commands pinned to a tag, add the package at the same tag, minimum platform and tool versions read from the manifests, a table of the integrator skills with one example request each (taken from the skill's current SKILL.md), and the update commands. Make "refresh this section from the verified skills" a step of every run in the guide, with four rules: table equals plugin.json skills; versions match the manifests read in this run; no unverified leads; same pull request as the skill edits, then open the mirror front page after the sync and check it.

4. Claude plugin. Create .claude-plugin/plugin.json (name <project-lowercase>-skills, version, description, author, skills = an ARRAY of ./.agents/skills/<name> paths, one per integrator skill; each entry is a directory) and .claude-plugin/marketplace.json (name <project-lowercase>, owner, plugins: [{name, source "./", description, author}]). Run claude plugin validate . and confirm it lists exactly the intended skills. Guide section 10 for integrators: claude plugin marketplace add OWNER/MIRROR#<tag>; claude plugin install <plugin>@<marketplace>; claude plugin list; claude plugin marketplace update; claude plugin update; claude plugin uninstall; skills appear as /<plugin>:<skill>; without the plugin copy .agents/skills from the same tag. A new integrator skill is not exposed until its path is added to plugin.json: write that rule in the guide.

5. Decide INTEGRATOR_SKILLS. Open every SKILL.md description. Skills about this repository's own process (git and commit rules, CI waiting, session roles, scripts, docs upkeep, release, demo or setup of a toolchain) are maintainer skills: they still sync to the mirror but are not listed in plugin.json. Skills about using or integrating the component, its API map, project/deployment settings, accessibility and localization are integrator skills. Record the split and why in the task log; the owner can change it.

6. Task log and docs. Follow this project's rule for tracking work (a TODO entry with date, branch, the verbatim user prompt, requirements, rubric 100/60). Update the docs navigation check if the project has one. Mark what is UNVERIFIED (first real sync, install from the mirror, the #<tag> pin) as TODO with how it will be verified.

VERIFY BEFORE CALLING IT DONE (do not skip; do not push to the real mirror in this pull request)
  - shellcheck on the changed script.
  - Dry run against a LOCAL bare repository: git init --bare <tmp>/mirror.git; push the branch to origin; run the sync script with the mirror URL variable pointing at that path (set it inline in the same command so it can never fall back to the real mirror); clone the result; confirm .agents/skills and .claude-plugin sit next to the package files; run claude plugin validate . in the clone.
  - The project's docs checks (navigation, localization, bilingual rules).
  - Commit message check for forbidden characters, using perl, because macOS grep has no -P.
  - PR title and body describe ALL of it, including that it changes what every release pushes to the mirror, and say the source branch.

HARD RULES (each one caused a real problem in the original run)
  - Work in a git worktree from origin/<SOURCE_BRANCH>; leave the user's checkout and its branch alone.
  - Never put backticks inside a double-quoted shell string; write file contents and commit messages to files (commit with git commit -F <file>, PR text with --body-file) so nothing is executed by accident.
  - Never delete a remote branch of an open pull request; never run "git push --delete" in a cleanup line.
  - gh pr merge cannot take --subject or --body here; merge with the default message, and only when the owner asked and CI is green.
  - Do not merge, publish to a package registry, push to the mirror, or change repository settings (default branch, description, secrets) without the owner's explicit say-so; list those as owner items.
  - Public repository: no home paths, user names, machine names, tokens or other projects' names and paths in files, commits or PR text.
  - English commit messages in the project's commit format, with the project's author line if it has one.
  - Report faithfully: what was verified, what was not, what needs the owner.
```
- Prompt (English): the original is English.
- Acceptance (100): guide rewritten (sections 0 to 10, migrated notes folder, this repository's facts kept, under 64 KB); sync script archives `.agents/skills`, `docs/skills` and `.claude-plugin` only when the commit has them, shellcheck clean, dry run against a local bare repository shows them next to the package files; mirror README template has the new section and a correct first paragraph; `claude plugin validate .` passes in the clone and lists exactly the integrator skills; `docs/instructions/skills.md`, `memory.md`, `AGENTS.md`, `instructions.md` updated within 200 lines; commit messages pass `scripts/check-commit-message.sh` and the perl check; PR text describes all of it.
- Acceptance (60): guide, sync script and plugin manifests written, shellcheck clean, dry run passes; the rest listed below as TODOs.
- Integrator versus maintainer skills (decided 2026-12-16 from the full `SKILL.md` bodies; the owner can change it): integrator = `cyl-search-integration` (the third-party guide for an app that adds the mirror by SwiftPM; kept in `docs/skills/`, so the sync also archives `docs/skills`), `cyl-api-map` (public API of the core), `cyl-accessibility-i18n` (screen readers and localization). Maintainer only (still synced, not in `plugin.json`): `cyl-commit`, `cyl-task-start`, `cyl-ci-wait`, `cyl-docs`, `cyl-verify`, `cyl-simulator-run`, `cyl-harmonyos-setup` (process and toolchain); `cyl-xcode-compat`, `cyl-new-project`, `cyl-spm-example`, `cyl-tabbar-integration`, `cyl-plus-button`, `cyl-example-taglist` (written for the example app's CocoaPods project and configuration, which a SwiftPM user of the mirror does not have); `cyl-sub-repositories`, `cyl-license`, `cyl-resources`, `cyl-fix-in-core`, `cyl-naming`, `cyl-search-field`, `cyl-dark-mode`, `cyl-api-parity` (rules for editing this repository); the third-party `swift-*` and `uikit*` skills (not ours to advertise).
- Status (2026-12-16): written and pushed, CI pending; score so far 90/100 until CI and the owner items below are done. Nothing was pushed to the real mirror, nothing was merged.
- Done: guide `docs/learn-codebase/README.md` (sections 0 to 11, 45 KB; the reference guide of the other repository has a truncated section 7 and a duplicated section 8, so sections 7 to 10 were written fresh); sync script (3 optional paths, `@TAG@` in the README template, `-h` range fixed, shellcheck clean); `.claude-plugin/plugin.json` and `marketplace.json` (`claude plugin validate .` lists exactly `cyl-search-integration`, `cyl-api-map`, `cyl-accessibility-i18n`); `AGENTS.md`, `instructions.md` (199 lines each), `docs/instructions/memory.md`, `docs/instructions/skills.md`, `docs/Release.md`.
- Verified: dry run against a local bare repository (mirror URL set inline): the mirror branch holds `.agents/skills` (30 skills), `docs/skills`, `.claude-plugin` next to `Package.swift`; clone is 4.5 MB; `claude plugin validate .` in the clone passes.
- TODO (owner): merge this pull request; then tag the next release (`0.1.6` or later) so the first mirror tag has `.claude-plugin`; `vars`/secret `SWIFT_MIRROR_TOKEN` must exist for the release workflow; update the mirror's GitHub description (it says "Package.swift, sources, resource bundle only"); decide whether the third-party skills (five `swift-*` under PolyForm-Perimeter-1.0.0, `uikit*` under MIT) may be redistributed by the mirror or must be excluded from the sync.
- TODO (UNVERIFIED): the first real sync with skills, `claude plugin marketplace add ChenYilong/CYLSearchViewController-Swift#<tag>` and install from the real mirror, the `#<tag>` pin, the mirror front page rendering; verify by running guide section 10 against the first tag that has `.claude-plugin`. Also not done: the `git mv` of `learn-codebase-2026-11-29/` into `notes/` (it needs a real run, and claude-mem re-imports moved files as new revisions); the `cyl-api-map` and `cyl-accessibility-i18n` example requests in the mirror README are derived from their tables and rules, not quoted from an example sentence; `cyl-api-map` still mentions CocoaPods placeholders.

## DONE (2026-12-15): Android search button always at the end of the field

- Branch: `fix/android-search-button-last`.
- Prompt (verbatim): "调整cylsearch 搜索按钮总是布局在最末端修复"
- Prompt (English): Adjust CYLSearch so the search button is always laid out at the very end; fix it.
- Acceptance (100): the clear button is before the search button in the field while editing; unit test; seen on the emulator; changelog.
- Status: DONE, 100. `CYLSearchBarSearchButtonLastTest`; 240 Android unit tests pass; seen on the API 37 emulator in CYLWebViewController's browser (tab bar style, editing): clear button, then the search button at the end. Not run: iOS (not affected), Flutter and React Native hosts.

## DONE (2026-12-15): Android navigation bar under the status bar, fixed in the core

- Branch: `fix/android-navigation-bar-status-inset`.
- Context: CYLWebViewController's Android browser drew the address field under the status bar in an edge-to-edge window; the owner wants the core to handle it, with nothing for the host to do.
- Prompt (verbatim): "导航栏安全区应在cylsearch core中修复 无须集成方调整"
- Prompt (English): The navigation bar's safe area is to be fixed in the CYLSearch core, the integrator does not adjust anything.
- Acceptance (100): `CYLSearchNavigationBar` pads its content by the status bar at the top of the window, also when it holds the search bar through `embedInToolbar`; a bar lower in the window adds nothing; unit tests; seen on the emulator in a host with no inset code; changelog.
- Status: DONE, 100. 3 new unit tests (`CYLSearchNavigationBarInsetTest`), seen on the API 37 emulator in CYLWebViewController's browser (both styles), with no inset code in the host. Not run: iOS (not affected), Flutter and React Native hosts on a device.

## TODO (2026-12-12): an integration skill for third parties

- Context: this repository is the integration point of four libraries (CYLTabBarController, CollectionViewClassifyMenu, CYLTableViewPlaceHolder and the CYLSearchViewController core). Its own skills (`.agents/skills/cyl-*`) are written for contributors to this repository; an app developer who only wants to use the libraries has no skill.
- Requirements: study how this project applies the four libraries; write a skill file for third parties into `docs/`; update `README.md` so integrators know how to use it.
- Prompt (verbatim): "学习 本项目如何应用在CYLTabBar cvcm cylplaceholder cylsearchviewController 生成人供第三方使用的skills 文件，生成新的skills文件到docs文件夹，并更新readme告知集成方如何使用该skills来集成本仓库。"
- Prompt (English): Study how this project uses CYLTabBarController, CollectionViewClassifyMenu, CYLTableViewPlaceHolder and CYLSearchViewController; generate a skills file for third parties to use, put the new skill into the `docs` folder, and update the README to tell integrators how to use that skill to integrate this repository.
- Acceptance (100): the skill is in `docs/skills/cyl-search-integration/SKILL.md` with valid front matter; every API name, product name, trait and tag it states is taken from this repository's files or from `git ls-remote`, and what could not be run is marked; the README says where it is and how to install it; `docs/instructions/skills.md` lists it; `scripts/check-*.sh` that apply pass. Acceptance (60): the skill and the README section exist.
- Status: DONE (2026-12-12), score 90/100 (60 passes), commits 37cff4ae and 457ee0c5 plus the size and resolve-check corrections. Written on Linux (no Xcode): nothing in the skill was built or run on a simulator; the missing 10 points are a run of the skill in a fresh app on macOS.

## DONE (2026-12-04, macOS session): append the iOS part to the week 20261201 handover

- Context: the week folder takes one file; another session had created it (pull request 26).
- Requirements: all TODOs, major defects, open decisions, advisor score with missing points, branch and bug tables, push, link.
- Prompt (paraphrased in English, personal content left out): write an English handover document for the next developer under `docs/todo/<week>/`, one file per folder, append if it exists; include every TODO, defect and undecided question, an advisor score out of 100 against the release standard, a branch table and a bug table; push and give the link. Follow-up (verbatim): "提交所有本地未提交的内容，提交pr，并加入交接文档。标注todo" (commit everything uncommitted, open the pull request, add the handover document, mark the TODOs).
- Result: section 11 appended to the handover file. No source change.

## DONE (2026-12-09; TODO 2026-12-04): SonarCloud static analysis

- Closed (2026-12-09, docs sweep): SonarCloud analyses every pull request: its check ran on #43 and #44, and the S3776 finding of #43 was fixed in #44.
- Prompt (verbatim): "模仿cyltabbar项目给本项目加SonarCloud 静态分析"
- Prompt (English): Add SonarCloud static analysis, following the CYLTabBarController project.
- Done: `.sonarcloud.properties`, rule in docs/instructions/ci-cd.md. Left: the owner imports the project; then read and fix findings.

## DONE (2026-12-04): check for equally named targets (`Multiple commands produce`)

- Prompt and result: docs/instructions/example-demos.md, "Target names against package targets". No clash; rule added; nothing renamed.
- Also: CI of `1ddaa2b6` is green, which closes the `pod lib lint` replacement task and raises feature parity to 90.

## TODO (2026-12-04): bring the SPM migration branch to 100 (feature parity)

- Sweep (2026-12-09): green CI, release 0.1.1 (and 0.1.2 to 0.1.4) and the tab bar plugin are done. Pending: the Flutter plugin manifest floor `from: "0.1.1"` (the Flutter example's iOS build failed while updating packages, exit 128; under investigation in this sweep). Left: the PAG demo (needs a `.pag` file, owner) and seeing the tab icons move under SwiftPM (this Mac).
- Prompt (verbatim): "sonnet即可执行advisor计划，将spm迁移分支执行到100分"
- Prompt (English): Sonnet carries out the advisor's plan and brings the SPM migration branch to 100.
- Done: 87/100 (docs/Swift-Package-Manager.md, "Round 2"). Left: green CI (+3); SVGA/PAG, release 0.1.1, flutter_cyltabbar (+10).

## TODO (2026-12-04): feature parity of the podspecs and the Swift package manifests

- Sweep (2026-12-09): plan steps 2, 3, 4, 6 and 7 are done (green run 47249119054, SVGA through the tab bar mirror 1.100.3, the Flutter example on SwiftPM). Pending: step 5, the Flutter manifest `from: "0.1.1"` (see the entry above). Left: PAG (owner, a `.pag` file).
- Prompt (verbatim): "advisor制作表格，写入spm瘦身文档，对比项目根目录中Package.swift 与项目中所有的podspce文件做表格，评估spm迁移后功能保留的完整性评分。制作评分标准，打分，并执定下一步计划与建议交给sonnet执行"
- Prompt (English): The advisor makes comparison tables of Package.swift and all podspecs in the SPM slimming document, scores how complete
  the features are after the SPM migration with a rubric, and sets the next plan for Sonnet to execute.
- Done: tables, rubric, 83/100 and plan in docs/Swift-Package-Manager.md ("Feature parity"); plan step 1. Left: plan steps 2-7.

## DONE (2026-12-09; TODO 2026-12-04): replace `pod lib lint` with a Swift Package Manager check of the same effect

- Closed (2026-12-09, docs sweep): `a5f1aafa` is on `master`; the "Swift package core" job is green (run 48032271811, pull request 44).
- Prompt (verbatim): "移除pod lib lint 完成spm版本同等效果的指令"
- Prompt (English): Remove `pod lib lint` and complete the Swift Package Manager command with the same effect.
- Done in `a5f1aafa`: `scripts/ci-build-core.sh` (docs/instructions/ci-cd.md); passed locally. Left: a green CI run.

## DONE (2026-12-04): stop useless CI runs at every commit

- Prompt (verbatim): "更新agent 文档中的ci cd tag ，要求在每次commit时，总是检查所有处于open状态的pr的ci流程是否还还需继续运行，如果本次commit已经导致相关pr的ci流程无任何实际意义，则需要提醒我，给我提示，让我运行类似的指令，以提高ci的效率，重点检查本commit的同一个pr 里的正在运行的ci，可以提醒我，你也可以自行执行停止无用任务的指令：相关指令：执行 ! gh run cancel 47236582633; gh run cancel 47218719402; gh run cancel 47239357324"
- Prompt (English): Update the ci-cd tag of the agent documents: at every commit, check whether the CI runs of all open pull requests still need to run. If this commit makes a related run meaningless, remind me and give me a command to run, to make CI more efficient; look first at the running CI of this commit's own pull request. You may remind me, or stop the useless runs yourself. Example: ! gh run cancel 47236582633; gh run cancel 47218719402; gh run cancel 47239357324
- Done: rule in docs/instructions/ci-cd.md, a summary in AGENTS.md and instructions.md, a note in skill `cyl-ci-wait`; applied once
  after the commit that adds it.

## DONE (2026-12-09; TODO 2026-12-04): one open pull request, then continue the SwiftPM move

- Closed (2026-12-09, docs sweep): pull request 25 is merged (`5d25f35d`); green CI; SVGA under SwiftPM through the tab bar mirror 1.100.3 and later; the Flutter example is on SwiftPM (docs/Swift-Package-Manager.md, "Flutter example on SwiftPM").
- Prompt (verbatim): "合并所有open pr 到本pr仅仅保留一个pr 继续spm迁移任务a"
- Prompt (English): "Merge all open pull requests into this one, keep only one pull request, and continue the SwiftPM migration." (The trailing "a" is a typo.)
- Done: pull requests 23 and 24 are merged into the branch of pull request 25, which now targets `master`. The entry "Not started:
  remove CocoaPods from the iOS CI" below is superseded: the owner ordered it and it is done on this branch.
- Consequence: 0.1.1 is released from `master` after pull request 25 is merged, with the release script of this branch.
- TODO: a green CI run; SVGA (tab bar 1.100.3); the Flutter example (tab bar plugin).

## DONE (2026-12-09; TODO 2026-12-04): CI and release scripts without CocoaPods

- Closed (2026-12-09, docs sweep): CI has no CocoaPods command and is green; the release script ran on `master` for 0.1.1 to 0.1.4.
- Prompt (verbatim): "修改本仓库发布脚本，请完成iOS 由cocoapods迁移spm后，继续flutter的类似发布脚本spm迁移。 CI 的 pod lib lint 任务会失败。先修它。应该改为spm对应的指令，而ci不应该保留任何cocoapods相关指令。"
- Prompt (English): Change this repository's release script: finish the iOS move from CocoaPods to SwiftPM, then do the same release-script move for Flutter. The CI job `pod lib lint` would fail; fix it first. It should become the SwiftPM equivalent, and CI must keep no CocoaPods command.
- Done locally: `ios.yml` job "pod lib lint" replaced by "Swift package core" (`scripts/ci-build-core.sh`); release script and workflow take
  the version from `CHANGELOG.md` and the tag; the Flutter manifest is checked by the release script.
- TODO: a green CI run of this branch; the release script's checks run for real only on master at the next release.

## DONE (2026-12-09; TODO 2026-12-04): iOS example, CI and README on SwiftPM, no CocoaPods

- Closed (2026-12-09, docs sweep): pull request 25 is merged: no CocoaPods in CI, the iOS example or the README; the Flutter example uses SwiftPM; the SVGA gap is closed by the SVGA trait of the tab bar mirror.
- Prompt (verbatim): "找到本项目instructions 相关文件（可能包含根目录的agent Claude文件instructions 文件， 首先确认下面内容的归类。如果agent Claude文件文件超出每个文件200行限制，则优先放入docs 里的instructions文件夹合适文件，）以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入，并且在本次任务中就执行一次下面的指令：更新或新增example 的tag，要求iOS example 以及CI 使用SPM 替换cocoa pods 防止进行版本管理。CI和example 以及readme 需要移除cocoa pods 演示。改用spm"
- Prompt (English): find the instruction and skill files, classify the rule, write it in English (docs/instructions when the root files
  would pass 200 lines), and carry it out once in this task. Update or add the `example` tag: the iOS example and CI use SwiftPM instead of CocoaPods for version management. CI, the example and the README drop the CocoaPods demonstration and use SwiftPM.
- This replaces the earlier "relayed request, not started" entry: the owner now orders it in this session.
- Decisions (agent, owner may overrule): `pod lib lint` and the podspec stay (the order removes CocoaPods demonstrations; releases still
  ship the podspec); the Flutter and React Native iOS examples stay on CocoaPods (their iOS builds need it; not in ios.yml).
- Known gap: under SwiftPM the tab bar's SVGA animator finds no `SVGAPlayer` library, so the SVGA demos are expected not to animate.
- Requirements: unit tests 163 run, 0 failures; CI job names unchanged; build, analyze, screenshots from the SwiftPM project.
- Added 2026-12-04 (verbatim): "example tag 再追加Try Flutter's Swift Package Manager support and leave React Native as is (RN has no SwiftPM path yet). 在做cocoapods迁移过程中如果有任何依赖问题，询问advisor建议后如有必要可以新建仓库支持spm。比如：SVGA 演示在 SPM 下不会动，因为镜像缺 SVGAPlayer 依赖，找不到支持spm的版本，就新建仓库支持spm SVGAPlayer版本。"
- English: Add to the `example` tag: try Flutter's Swift Package Manager support and leave React Native as is (it has no SwiftPM path yet). If any dependency problem appears while moving off CocoaPods, ask the advisor and, if needed, create a new repository that supports SwiftPM; for example, when no SwiftPM version of SVGAPlayer exists, create one.

## Not started (2026-12-04): remove CocoaPods from the iOS CI

- Relayed text (verbatim, sent by the CYLTabBarController session as an owner instruction to all macOS sessions): "iOS 的yaml 文件中，ci 移除 cocoapods 方式，使用spm方式进行版本依赖。"
- English: "In the iOS yaml file, remove the CocoaPods way from CI and use SwiftPM for the versioned dependencies."
- Decision (agent, owner may overrule): not started. It reached this session only as a peer relay, and `Package.swift` says the CocoaPods
  podspec stays the main distribution; docs/instructions/ci-cd.md names the job `pod lib lint`.
- Plan if the owner confirms in this session: after the tag 0.1.1, move `Example build and analyze`, `Unit tests` and `Example screenshots`
  to SwiftPM; keep `pod lib lint` while the podspec is the main distribution.

## DONE (2026-12-09; TODO 2026-12-04): documents-only pushes still run the full CI

- Closed (2026-12-09, docs sweep): live proof: the documents-only pull request 41 skipped every macOS job (2026-12-08).
- Context: run 1044 (documents-only commit `3d4728c9`) ran all four macOS jobs. The base `a1e2ee59` (merge of pull request 22) had no
  successful run, `scripts/ci-changes.sh` walked first parents only, so it never saw the green pull request head `3bb5af0a` (run 1042)
  and compared with `eb4f3927`, whose diff holds code.
- Prompt (verbatim): "经过观察，目前ci yaml文件依然存在缺陷，之前修复的结果并未生效。造成了仅仅修改文档，依然需要全量ci检测。请advisor检查相关commit记录，查看逻辑漏洞，修复该问题。"
- Prompt (English): "The CI yaml still has a defect, the earlier fix did not take effect: a change of documents only still needs the full CI.
  Have the advisor check the related commits, find the logic hole and fix it."
- Requirements: a documents-only change is skipped when its other files equal those of a commit with a successful run; code that no run
  tested is never skipped; tests for the failing shape.
- Status 2026-12-04: fixed locally (25 test cases; replay of four real commits). Live proof pending: the `Changes` log of the `master`
  push run on the merge of pull request 24 should name that pull request's head and skip every macOS job.
- Limit: a pull request's green run tested its head merged with the base of that moment. If `master` gains code later and the pull
  request then gets a documents push, the jobs are skipped; the `master` push run after the merge tests the combination.
- Decision 2026-12-04 (agent, owner may overrule): keep the rule "no green run, a documents-only pull request runs CI" (docs/instructions/ci-cd.md,
  item 3; ios.yml comment), although the tab bar repository now skips in that case. Skipping would show untested or red code as green.

## DONE (2026-12-09, superseded; TODO 2026-12-01): bring the Windows repin from 90 to 100

- Closed (2026-12-09, docs sweep): the pins moved on to tab bar `6009bbe4` and ClassifyMenu `0baebe25`; the defects were closed on screen at `09e923ae`. Left (Windows session, WeChat DevTools): the mini program dark look under a real theme switch.
- Context: the "move the non-iOS pins" entry below ended at 90 / 100 with three open points.
- Requirements: (5) HarmonyOS, the badge of a text-only search bar item must not cover its title; (3) launch the
  Flutter and React Native Android apps at the new pins and take their V5 pictures; (2) compare the tags between the old
  and the new pins by pixels and see dark mode on HarmonyOS and the mini program.
- Prompt (verbatim): "fix to 100"
- Prompt (English): the same.
- Authorizations: those of the repin task (ClassifyMenu and CYLTabBarController read only; the build tools outside the
  repository; push after the tests pass, no force). A change in a sub-repository is not covered: ask the owner first.
- Acceptance: 100 = all three requirements met with evidence; 60 = two of them met and the third explained with its
  cause.
- Status (2026-12-01): PARTLY, 80 / 100.
  - (3) met: both apps launched, default search bar seen in light and dark.
  - (2) mostly met: Android, HarmonyOS and mini program tags show no pixel difference from the old pins; HarmonyOS dark
    seen. Mini program dark was seen only with dark forced in code; Flutter and React Native tags were not compared.
  - (5) not met, cause verified by a diagnostic build: `CYLBadgeView.anchorWidth` is not `@Prop`. It also happens with the
    old pins. The fix belongs in CYLTabBarController, which this task may only read.
  - Found: with `a707c1ff` the mini program's plus button title sits lower than the other titles (a regression the
    repin brought in; diagnostic fix: `display: block` on the title in `.cyl-plus-title-box`).
  - Evidence: [merge assessment](merge-readiness-feat-harmonyos-parity.md), "Windows evidence, eighth round".
  - Owner decisions (2026-12-01, answers to two questions, option labels verbatim): "转给标签栏会话 (Recommended)" (hand
    the two upstream fixes to the Windows CYLTabBarController session; sent the same day, no reply yet) and "接受现有证据
    (Recommended)" (keep the mini program dark picture taken with dark forced in code, labeled so, 3 points open).
  - Retest at tab bar `09e923ae` (2026-12-02, Windows, request of the macOS session after its repin `e81181fc`; the
    macOS session had built none of these). Both upstream fixes are in that commit (read there: `@Prop anchorWidth` in
    `CYLBadge.ets`, `display: block` in `.cyl-plus-title-box > .cyl-title`). The copy that reaches each build is the new
    pin: Android builds the tab bar from `cyl.tabbar.commit`; the HarmonyOS vendor `cylbadge` and the mini program
    `cyl-tab-bar` come from the tab bar pin (checked in the built sources). Builds passed: Android native, Flutter and
    React Native (Android), HarmonyOS emulator HAP; the mini program synced. Seen on the emulators and DevTools:
    - HarmonyOS: the badge of the text-only item "Messages" sits at the title's top trailing corner and the first
      character is visible, so the (5) defect is closed on screen. [Picture](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/windows-20261202-harmonyos-badge-at-09e923ae.png): HarmonyOS emulator Mate 70 Pro, 6.0.0.112 (API 21), DevEco Studio 6.0.1, host Windows 11, `e81181fc` code with tab bar `09e923ae` and ClassifyMenu `f862e740`, 2026-12-02 about 11:33 NZDT.
    - Mini program: the plus title is within about 1 px of the other tab titles. [Picture](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/windows-20261202-miniprogram-plus-title-at-09e923ae.png): WeChat DevTools 2.02.2609250 simulator (iPhone 12/13 (Pro), base library 3.6.6), host Windows 11, `e81181fc` code with tab bar `09e923ae` and ClassifyMenu `f862e740`, 2026-12-02 11:35 NZDT.
    - Android native: launch, no clipping or overlap with the 64 dp default. [Picture](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/windows-20261202-android-at-09e923ae.png): Android emulator CYL_Second_API_37 (Android 17, API 37), Gradle debug build, host Windows 11, `e81181fc` code with tab bar `09e923ae` and ClassifyMenu `f862e740`, 2026-12-02 11:31 NZDT.
    - Flutter and React Native (Android): launch. [Picture](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/windows-20261202-flutter-rn-at-09e923ae.png): Android emulator CYL_Second_API_37 (Android 17, API 37), Flutter and React Native debug builds, host Windows 11, `e81181fc` code with tab bar `09e923ae` and ClassifyMenu `f862e740`, 2026-12-02 11:41 and 11:56 NZDT.
    - Not compared pixel by pixel with the old pins (the tab bar default changed on purpose); the light Examples tab of
      Android was not captured (a tap missed).
    - Superseded at `de822ba9` (the macOS session's repin of ClassifyMenu `f92e79e1`, after the history rewrites of
      ClassifyMenu, PlaceHolder and Dealloc): the synced ClassifyMenu package now has `cyl-animated-item` at tab bar
      `09e923ae` (the mini program test that failed with `f862e740`, "has cyl-animated-item at the pinned
      CYLTabBarController commit", passes), so P1 holds for the mini program.
  - Retest 2 (2026-12-02, Windows, request of the macOS session): tab bar `09e923ae`, ClassifyMenu `f92e79e1`.
    - Found: that repin left PlaceHolder at `3c196dd9` in `android/merged/gradle.properties` and
      `harmonyos/oh-package.json5`, and at `f4cf9785` in the mini program `package.json`. Both old commits can no longer
      be fetched from GitHub (`fatal: fetch-pack: invalid index-pack output`), so a clean checkout or CI would fail
      there; the local builds above passed only from cached copies. Moved to `97b6093b` (the macOS session's id for
      `3c196dd9`) and `8af9bfcc` (same subject and commit time as `f4cf9785` in the rewritten history).
    - Results at the new pins: Android native `:app:assembleDebug` and `:cylsearch:testDebugUnitTest` pass; Flutter
      `flutter test` 70 passed (run before the ClassifyMenu repin; Dart tests, not rerun) and the debug APK builds; React Native `jest` 48 passed and the Android APK builds;
      mini program `npm test` 189 passed, 0 failed; HarmonyOS app and test HAPs build and the hypium run on the
      emulator is 57 of 57 passed. HarmonyOS dark (system setting, then set back to light): the Examples tab and the
      search bar demo are readable and the badge stays at the title's trailing corner; the picture is not committed
      (images now belong in the image repository, tag `assets`, which this task has no authorization to write to).
    - Not done: mini program dark under a real theme switch; pixel comparison of Flutter and React Native tags with the
      old pins (the old ids no longer fetch, and the tab bar default changed on purpose); the new PlaceHolder ids were
      not run on a clean machine (the local checkouts were refreshed to them and the builds passed).
    - Open: the four pictures added in `99fd38ce` still sit in `docs/assets` (the image migration is the macOS
      session's); the score of this entry and the merge assessment are left to their owners.

## DONE (2026-12-01): move the non-iOS pins to tab bar a707c1ff and ClassifyMenu f862e740 (Windows)

- Prompt (verbatim): "下一步：有空时在 windows/CYLSearchBarView 会话里回复它，能否继续升级版本。升"
- Prompt (English): "Next step: when free, answer the windows/CYLSearchBarView session whether it may continue the version
  update. Upgrade." This resumes the paired repin paused for the Release RAM task; the owner had approved it with
  "move now, push after the tests pass".
- Scope: Android, HarmonyOS, the mini program and the Flutter and React Native Android hosts. iOS manifests belong to
  the macOS session.
- Pair: CYLTabBarController `a707c1ff6a1de085c3288a83ee9be5234c5bcdc2`, CollectionViewClassifyMenu
  `f862e7407a046cbb7619bdcc004f35ddab450f48` (the iOS pair). ClassifyMenu `feat/harmony` was 13 commits further
  (`c084578e`); by the file list they change documents, images, the Android example and scripts, no library module, so
  the approved pair stays.
- Status (2026-12-01): DONE (90 / 100).
- Result (2026-12-01): the pins moved in `01c1aace`; builds and tests passed on Android, Flutter, React Native
  (Android), HarmonyOS and the mini program (numbers and screenshots: [merge assessment](merge-readiness-feat-harmonyos-parity.md),
  "Windows evidence, seventh round"). The entry was committed with the work, not before it.
- TODO (5 points): HarmonyOS, the search bar item badge still covers the first character of a text-only item
  (ClassifyMenu's tag button places it; cause not verified).
- TODO (3 points): Flutter and React Native on Android were built, not launched; their V5 pictures are from the old pair.
- TODO (2 points): tags were not compared pixel by pixel with the old pins; dark mode seen on Android only.
- Score (2026-12-01): 90 / 100.

## DONE (2026-12-01): Release RAM on Windows, run the manual and test a forced restart

- Owner order (English summary, handle the task in English): find or create the Release RAM document in `docs/`; when
  its section for this machine has content, run that section. Windows: close Obsidian, Android Studio, Chrome and Edge,
  restart File Explorer and close its windows, close the inactive emulators (no session debugs on them), restart the
  emulators this task needs. Test above all that an emulator in use can still be forced to restart.
- Document: [Release-RAM.md](Release-RAM.md) (exists, Windows section written 2026-11-26).
- Found before any `-Apply` emulator run: `restart-emulators.ps1` matched Android processes by AVD name or port, so
  instances of one AVD on other ports (other sessions') would be killed, `-Keep` did not protect them, and their lock
  files would be removed. It also failed to read `C:/w/heavy.lock`, which is a directory with an `owner` file.
- Status (2026-12-01): DONE for Windows. Windows section run (apps not running; `explorer.exe` restarted;
  `emulator-5556` closed on the owner's decision; Android `emulator-5558` and HarmonyOS `Mate 70 Pro` restarted);
  four script problems fixed (the last: the emulator did not stay up); results in the test record of the document. Not
  verified: closing the four apps for real;
  the cause of the two disappearances (with the new flags it stayed up 10 min and 4 min). The macOS section is for a
  macOS session. The repin task below is
  paused for this.

## DONE (2026-12-01): fix the CI errors of pull request 11

- Prompt (verbatim): "修复ci错误"
- Prompt (English): "Fix the CI errors."
- Logged together with the fix, not before it.
- Run 46543021030 on `061a66f8`: only `Example screenshots` did not pass. GitHub's annotation: "The job was not
  acquired by Runner of type hosted even after multiple attempts" (no step ran). Not a code error; the failed job was
  queued again with "re-run failed jobs".
- Run 46533760475 on `42802378`: `CYLSearchExampleSearchBarTests.swift:1257`, "the second-level bar focuses itself".
  The test checked the focus after a fixed 0.8 s, and the bar focuses only after the push transition ends. The same
  assertion failed once before. Fix: the test waits up to 5 s for the focus and still never asks for it. No library
  change. Reproduced locally by cutting the first wait to 0.05 s: the old test failed with the same message, the new one
  passed. Then the whole suite passed three times in a row, 163 / 163 (iPhone 18 Pro simulator, iOS 27.2,
  Xcode 27.2).

## DONE (2026-12-01): replace every `home_select_cover` icon with this app's icon (nothing to replace here)

- Prompt (verbatim): "遍历项目中所有名字叫home_select_cover的资源进行如下操作：同时移除 本资源库中旧有的“淘”字样的icon 名为 home_select_cover 复制本app 的icon创建同名home_select_cover 资源覆盖它。"
- Prompt (English): "Go through every resource named home_select_cover in the project: remove this repository's old home_select_cover
  icon with the character for Tao on it, copy this app's icon and create a resource of the same name that replaces it."
- Result: no file or asset folder with that name in this project (the work tree and the main checkout, ignored folders
  included; no such file name in the git history), so nothing was changed. The name appears only as text in a
  git-ignored, fetched copy of CYLTabBarController's mini program example under
  `CrossPlatform/wechat-miniprogram-cylsearch/example/vendor/`. This project's own mini program does not refer to it.
  Not searched: the CYLTabBarController repository itself (outside this project).

## TODO (2026-12-01): hot tag badge on Android, trailing and vertically centered, like iOS

- Sweep (2026-12-09): not done: `CYLSearchDiscoverFragment.kt` still draws a corner text badge. The pinned ClassifyMenu `0baebe25` has `badgePlacement` (inline), so the Android opt-in and an emulator comparison with iOS can be done on this Mac. Blocked: the badge font weight and corner (CYLTabBarController, owner) and a Flutter / React Native key (ClassifyMenu, owner).
- Context: owner request after the freeze at `8e554273`. Screenshot named by the owner:
  [Android, Flutter, React Native "Hot" badge](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emu-api37-20261201-hot-text-badge-native-flutter-rn.png), where
  CYLBadge sits on the tag's top corner.
- Prompt (verbatim): "badge 采用 cylbadge 右侧，水平方向中心线对齐，上下间距对齐的badge样式，如果实现不了。给cylbadge增加样式。实现该效果，对比iOS端效果。与iOS版保持一致/private/tmp/xpr/csvc-badge/docs/assets/android-emu-api37-20261201-hot-text-badge-native-flutter-rn.png"
- Prompt (English): "Make the badge a CYLBadge style at the right side, centered on the horizontal center line, with equal
  space above and below. If that cannot be done, add a style to CYLBadge. Produce that effect, compare it with iOS, and
  keep it the same as the iOS version."
- iOS reference (iOS Simulator, iPhone 18 Pro, iOS 27.2, tree of `ff878571`, measured from the screen pixels,
  2026-12-01): the hot picture is 30 x 18 pt, 14 pt from the tag's right edge (the same as the title's left inset),
  9 pt above and 9 pt below in a 36 pt tag; a badged and a plain tag are equally tall; the title truncates before it.
  From `discover-hot@3x.png`: corner radius about 3 pt, white regular text with a cap height of 6.7 pt (about 10 pt
  font), background RGB 240, 61, 61. The picture says "HOT"; the Android string says "Hot".
- Requirement: CYLBadge placement "trailing, vertically centered" (leading edge after the anchor's trailing edge plus
  the gap, centers aligned, `centerOffset` added on top, mirrored right to left); ClassifyMenu's tag button reserves
  gap + badge width after the title and no room above; this repository's Android example asks for it on the hot topic.
- Found at the pins: no placement option in CYLBadge iOS or Android, or in this repository's HarmonyOS and mini
  program code. Android offers only `centerOffset` from the anchor's top corner, which is the app's own setting, so the
  tag must not overwrite it. Newer heads (tab bar `985e7523`, ClassifyMenu `bb484d1b`): no such option found in the
  badge commits and diffs searched.
- Owners: CYLBadge (CYLTabBarController) and the tag button (CollectionViewClassifyMenu) belong to their sessions;
  this repository's Android side to the Windows session; iOS repin, checks and the comparison to the macOS session.
  Noted, not part of this request: the mini program draws its "HOT" picture before the title.
- Status (2026-12-01): started.
- Update (2026-12-01), no new CYLBadge API needed (replaces the "Requirement" line above): CYLBadge on Android places the
  badge from the anchor view's trailing top corner, so the tag button can place its invisible anchor to put the badge
  trailing and vertically centered. From reading the code at `e4647950`, not built. If it fails, the CYLBadge style the
  owner asked for is added. Asked of the ClassifyMenu session: Android only, opt-in, default unchanged; not started
  (its owner's choice between PR 32 and a new pull request). The HarmonyOS hot tag was not compared with iOS.
- Update (2026-12-01), repin: Windows/CYLTabBarController relayed its user's request to move to CYLTabBarController
  `a707c1ff6a1de085c3288a83ee9be5234c5bcdc2` (a relayed request, not this session's owner's own words). Its six
  workflow runs passed (seen on GitHub). ClassifyMenu `f862e7407a046cbb7619bdcc004f35ddab450f48` (`feat/harmony`,
  PR 32, not merged) pins it and was seen 54 commits ahead of and 0 behind the pinned `5d40c0c7`; its iOS run
  46532745187 had not finished. Decided by the advisor, the owner can overrule: move both pins together, the rule
  CYLSearch already follows for these two pins (merge row P1). iOS manifests and lock files: macOS session; Android,
  HarmonyOS and mini program manifests: Windows session. The range also draws clearer Liquid Glass by default
  (`1e1b0963`), so tags look different; compare light and dark. Baseline before the move: iOS run 46485907255 on
  `e5c828d5` passed.
- Result (2026-12-01), iOS repin at `cbb8093e`: root and Flutter iOS Podfiles and locks, Flutter example pubspec and
  lock. Local at that tree: unit tests 163 / 163 three times (iPhone 18 Pro simulator, iOS 27.2, Xcode 27.2),
  `pod lib lint` passed, example build and analyze passed with no warning from `Sources/`. Merge score 94 to 84: P1 and
  P3 reopened ([merge readiness](merge-readiness-feat-harmonyos-parity.md); its section subtotals for B, P and K were
  stale and now equal their rows).
  - iOS Simulator iPhone 18 Pro, iOS 27.2, Xcode 27.2, `cbb8093e` (before: tree of `ff878571`), 2026-12-01 13:03 NZDT: [Discover before and after, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-sim-iphone18pro-ios272-20261201-discover-repin-a707c1ff-at-cbb8093e.png).
  Seen: the "HOT" picture stays in place; the glass tags have brighter edges. Only the Discover page was compared.
- CI on `42802378` (documents only, old pins): run 46533760475 failed in one unit test of 163,
  `testFirstLevelPageInstallsAPushingBar`, which failed once before (the pushed bar had not focused) and passed in the
  three local runs. Cause not confirmed.
- Update (2026-12-01): `flutter build ios --simulator --debug` at `732a8dcc` built and left the lock files unchanged;
  P3 is met again (the React Native pair of files is untouched), score 88.
- Update (2026-12-01): the Windows manifests moved in `01c1aace`. React Native iOS: Podfile and lock moved to the new
  pair; `pod install` changed only the ClassifyMenu lines and the Podfile checksum; the Release simulator build
  succeeded (Xcode 27.2). The first build hung more than 11 minutes in Metro's Watchman `watch-project`; the second ran
  with `resolver.useWatchman = false` in a temporary, uncommitted config (`BUNDLE_CONFIG`). P1 met again, score 94.
- Prompt (verbatim): "fix to 100"
- Prompt (English): same. The 6 open points are V3: a green `iOS` run for the pushed commit.
- Update (2026-12-01): iOS run `46579307686` on `e1bded89` passed every job on its first attempt. V3 scored; the merge
  score is 100 / 100. Gates G1 (run of the merged commit), G2 and G4 stay open. This commit changes documents only.
- TODO: the hot badge itself (waits for the ClassifyMenu session; V1 to V3 repeat when it lands); iOS item badge
  screenshot at the new pin.
- Prompt (verbatim): "再次确认修复进展 并推进两处缺陷等上游修复，Android“Hot”角标等菜单库。"
- Prompt (English): "Confirm the progress of the fixes again, and move forward: the two defects that wait for upstream
  fixes, and the Android \"Hot\" badge that waits for the menu library."
- Update (2026-12-01, about 19:30 NZDT), checked on GitHub: since 04:00Z, CYLTabBarController had one push, to pull
  request 824 (head `eda4275a`); its changes since `a707c1ff` touch no `cylbadge` file and no `.wxss` file, so neither
  the HarmonyOS item badge fix nor the mini program plus title fix is pushed. CollectionViewClassifyMenu had no push;
  pull request 32 (head `c084578e`) has no change to `CYLTagButton.kt` or `CYLTagListView.kt` since `f862e740`, so the
  badge placement is not started as far as GitHub shows. Sent a status question to `Windows/CYLTabBarController` and a
  status question to `windows/CollectionViewClassifyMenu` (offline; delivery not confirmed). Correction sent to the
  latter: bundle the tab bar commit that carries both fixes if they are pushed first, so this repository repins once.
- Update (2026-12-01), **reported** by `Windows/CYLTabBarController` (not verified; nothing of it is on GitHub yet): the
  mini program plus title is fixed in its local commit `70916f9d` on top of `eda4275a`, to be pushed after the CI runs
  of `eda4275a`; the HarmonyOS `CYLBadgeView.anchorWidth` fix is not made and waits for that session's user.
- iOS run `46589684540` on `b7af2174` passed.
- Prompt (verbatim): "fix 两处缺陷和“Hot”角标等上游推送。"
- Prompt (English): "Fix the two defects and the \"Hot\" badge that wait for upstream pushes."
- Update (2026-12-01): this session does not edit or push the sibling repositories (outside this task's file scope; the
  owner's earlier answer sends a sibling library change to that library's session; `Windows/CYLTabBarController` holds
  an unpushed fix on the same branch). On GitHub, the iOS and plus child theme runs of tab bar `eda4275a` are still
  queued, so its mini program fix is not pushed. The badge request now goes to the online macOS ClassifyMenu session
  (this session had chosen the Windows one, which is offline; no owner assignment is recorded); the Windows one was
  asked not to start. No pin moves until the upstream commits exist.
- Update (2026-12-01): the macOS ClassifyMenu session replied that it has not started: its owner has not assigned the
  task to it, and `feat/harmony` had native Android commits today, so work there could collide. It waits for the owner
  and says it will tell them, with the spec. No session owns the badge placement now; the Windows one was told so.

- Update (2026-12-01, replaces the "no session owns" line above): ClassifyMenu `feat/harmony` `80bdbca2` records the
  owner's assignment there ("Android 角标由 Mac 做": the Mac does the Android badge), with an opt-in specification and
  its done criteria. The commit is a task log only; no badge code is pushed. The macOS ClassifyMenu session was asked
  to bundle tab bar `30d2b6f0` in the same push as the badge.
- Update (2026-12-01): `Windows/CYLTabBarController` pushed tab bar `30d2b6f0` (PR 824 head, confirmed on GitHub). It
  holds `70916f9d` (mini program plus title) and `d6e06b78` (HarmonyOS `CYLBadgeView.anchorWidth` as `@Prop`; the
  session **reports** `ohosTest` 84 / 84 and that the new test fails without `@Prop`). Its GitHub runs were queued or in
  progress when checked. Not pinned here: a tab bar pin alone would differ from the commit the pinned ClassifyMenu
  bundles (row P1). One repin follows the badge commit.
- To check at that repin: `a707c1ff...30d2b6f0` is 41 commits ahead, 0 behind, 129 files, more than the two fixes.
  1. CHANGELOG "Changes through the pinned libraries" lines for the whole range.
  2. iOS: the theme API added in `CYLTabBarController.h` and the glass commits (`49a07c20`, `0897fcc2`).
  3. Windows: the 64 dp Android tab bar default (`659b33da`) against the never-covers and full-screen rules.
- Update (2026-12-01): the macOS ClassifyMenu session replied that the badge is in progress on tab bar `a707c1ff`
  (it needs no new CYLBadge API). The repin to `30d2b6f0` is not included: its owner assigned only the badge, a repin
  changes every platform and needs that owner's say, and the session is telling the owner about the request. So the
  badge commit alone does not bring the two tab bar fixes to this repository.
- Update (2026-12-01), reference sent to the macOS ClassifyMenu session on its question: the iOS "HOT" is not CYLBadge.
  It is an app picture (`discover-hot.png`, 30 x 18 pt) that `menuImageForItem(at:)` gives the tag as its icon. The code
  sets the 36 pt tag height and `imageSize = .zero`; the 14 pt trailing and 9 pt above and below were measured from the
  screen, not set there. So the Android comparison puts a CYLBadge next to an iOS picture. Screenshot named to that
  session: [Discover, right column](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-sim-iphone18pro-ios272-20261201-discover-repin-a707c1ff-at-cbb8093e.png).
- CI (2026-12-01): iOS run 46598722048 on `51203c8a` succeeded.
- Update (2026-12-01): ClassifyMenu pushed the Android inline badge: `2257521b`, head `b2cbdc27` (PR 32, open). The
  head still bundles tab bar `a707c1ff` (Podfile and `android/merged/gradle.properties` read on GitHub). Opt-in:
  `CYLMenuStyle.badgePlacement = CYLTagBadgePlacement.CYLTagBadgePlacementInline`; for 30 x 18, badge attributes
  `minimumSize` 30 x 18 and zero `contentInsets`. Its checks (emulator, API 35) are **reported**; right to left is unit
  tested only; its iOS run was not finished when checked. Gaps reported: (1) no regular text weight (`font` is a bold
  size); (2) no 3 dp corner key; (3) no configuration key, so Flutter and React Native cannot opt in. iOS CYLBadge has
  `cyl_badgeCornerRadius` but no attribute key for it; its `font` key takes a `UIFont` or a bold size.
- Decision (macOS session, 2026-12-01): the owner's prompt "如果实现不了。给cylbadge增加样式" covers asking for the
  missing CYLBadge style; text weight and corner radius were requested from `Windows/CYLTabBarController` (after
  `30d2b6f0`). The ClassifyMenu session was asked about the configuration key. No repin to `b2cbdc27` yet: it would not
  match iOS, and a second repin and V1 to V3 rerun would follow. The owner can overrule.
- For the repin: Android sets the opt-in in `CYLSearchDiscoverFragment.kt`; the English text is "HOT" as on iOS (the
  Android string says "Hot").
- Update (2026-12-01): the ClassifyMenu session replied that the Flutter / React Native configuration key is outside
  its assignment (native Android only), not started, and needs its owner. It adds that the iOS core has no inline
  placement, so a cross-platform key also needs a decision for iOS.
- Checked (2026-12-01, source read): on iOS the Flutter and React Native Discover examples pass the same
  `discover-hot.png` through `tagImages` to `menuImageForItem`, as the native example does. So a configuration key for
  the inline badge needs to act on Android only; iOS needs no inline placement. Asked of the owner: one instruction for
  the ClassifyMenu session (the key, and bundling the tab bar commit with the badge style once it exists). It replaces
  the earlier suggestion to bundle `30d2b6f0`.
- CI (2026-12-01): iOS run 46613171626 on `73e0d612` failed. Job `pod lib lint` was cancelled with GitHub's message "The
  job was not acquired by Runner of type hosted even after multiple attempts", with no step results. Unit tests, Example
  build and analyze, and Example screenshots passed. `51203c8a..73e0d612` changes only documents, and run 46598722048 on
  `51203c8a` passed. The next push starts a new full run; its result is not known here.
- Update (2026-12-02): `Mac-CYLTabBarController` reports a planned history rewrite of CYLTabBarController (its issue
  826), not done; its owner confirms once more after a dry run. Pins by SHA here: `master` has `d36c7080` (`Podfile`,
  `Podfile.lock`); this branch has `a707c1ff` (`Podfile`, `Podfile.lock`, `android/merged/gradle.properties`,
  `harmonyos/oh-package.json5`, the mini program `package.json`, and the Flutter example's `Podfile`, `Podfile.lock`,
  `pubspec.yaml`, `pubspec.lock`; React Native's fetch script reads `gradle.properties`). Asked that session to keep the
  pinned commits fetchable or to send the old to new map before the force push; told `windows/CYLSearchBarView`. Tab bar
  repins are held until the rewrite is done or dropped.
- CI (2026-12-02): iOS run 46630779276 on `d789de48` succeeded.
- Update (2026-12-02), tab bar dry run (**reported**, nothing rewritten): `d36c7080` to `9337abf1`, and the old commit
  stays fetchable through closed pull request refs; `a707c1ff` to `919d9d27`, and the old commit is not fetchable after a
  hard cut; `30d2b6f0` to `e1bf070c`. Its owner decides on temporary tags. Without one, this branch, ClassifyMenu
  `f862e740` / `b2cbdc27`, and CI (G1) cannot fetch `a707c1ff`. Read in `cocoapods-downloader`'s `git.rb` on GitHub (not
  the installed copy, not tried): a `:commit` pin is a plain `git clone`, then `git checkout`; that does not fetch pull
  request refs, so `master`'s `d36c7080` would need a tag or branch too. The map was passed to `windows/CYLSearchBarView`;
  the Windows tab bar and macOS ClassifyMenu sessions were told. No repin before the real push is confirmed.
- Update (2026-12-02): `Windows/CYLTabBarController` replied that the Android CYLBadge corner radius and regular weight
  change is not started and waits for its owner's decision; it has nothing pending to push, and would coordinate with the
  history rewrite first.
- Update (2026-12-02), repin after the tab bar history rewrite: the push is done (reported); no temporary tags; the
  old `a707c1ff` and `d36c7080` are unreachable. Owner prompt (verbatim): "repin cyltabbarcontroller 对应分支feat/harmony-animated-item-engines最新commit修复本pr的ci错误".
  English: "Repin CYLTabBarController to the latest commit of its branch feat/harmony-animated-item-engines and fix this
  pull request's CI errors." Head at the time: `09e923ae40b684ad41b21622d07c9f3ace01a705` (the peer had reported `ba088642`
  earlier). All manifests changed (Podfile, Podfile.lock, Flutter example Podfile / Podfile.lock / pubspec, harmonyos,
  mini program, android gradle.properties). Checked here: a fresh plain clone checks out `09e923ae` and fails on
  `a707c1ff`; `pod install` works for the Podfile and the Flutter iOS example; `scripts/ci-build-example.sh build` succeeded.
  ClassifyMenu `f862e740` still bundles `a707c1ff`: its re-bundle is open, so P1 holds only for this repository's
  manifests. Not done yet: the CHANGELOG lines for the tab bar range after `a707c1ff` (41 commits to `30d2b6f0`, then up to
  `09e923ae`), the iOS check of the theme API and glass changes, the Windows check of the 64 dp Android tab bar
  default, the React Native iOS example, and the hot badge steps.
- Update (2026-12-02), checks at the repin: iOS unit tests 163 / 163, 0 failures (`scripts/unit-tests.sh`, one run).
  Owner prompt (verbatim): "重点测试iOS的example swift package manager集成方式是否编译通过。" English: "Focus on testing
  whether the iOS example's Swift Package Manager integration compiles." This repository's iOS example has no Swift
  Package Manager integration (no `Package.swift`; blocked, see `docs/android-and-cross-platform.md`), so what was
  built is the package it would depend on: CYLTabBarController `09e923ae` with its `Package.swift`, products
  `CYLTabBarController`, `CYLAnimatedItem`, `CYLBadge` and `CYLUtilsKit`, `xcodebuild build` for the generic iOS
  Simulator (Xcode 27.2): all four BUILD SUCCEEDED. Not done: a CYLSearchViewController `Package.swift` and an example that
  uses it.
- Update (2026-12-02), Swift Package Manager. Owner prompts (verbatim): "如果iOS example不支持swift package manager集成方式，改造example 集成 cyltabbarcontroller的集成方式，并测试是否集成成功" and "请为本仓库iOS core 核心代码支持spm依赖 并更新readme增加spm导入本库core接入方式" (after the questions whether SwiftPM supports sub-components, whether the sub-components of the tab bar core are SwiftPM-compatible and whether their iOS cores must support it). English: "If the iOS example does not support Swift Package Manager, change the example to integrate CYLTabBarController that way and test whether it integrates" and "Make this repository's iOS core support SwiftPM and add the SwiftPM way of importing the core to the README." Answers: SwiftPM supports sub-components as package dependencies, deduplicated by repository, so the pod / package duplicates disappear once every piece is a package; each sub-component's iOS core must be a Swift package; one revision per package.
  - Done: `Package.swift` at the root (product `CYLSearchViewController`, all dependencies by `revision:`, as the Podfile pins by `:commit`; CYLTableViewPlaceHolder at its branch commit `db7098f2`, see below); `import` guards for module `CYLAnimatedItemViews` and `Bundle.module` for the resource bundle under SwiftPM; README section "Swift Package Manager". Checked here: `swift package dump-package` valid; CocoaPods path unchanged (example build, `pod lib lint`, `analyze`, unit tests 163 / 163, `check-public-api-comments`, `check-licenses`).
  - SPM-only app `Examples/CYLTabBarSPM` (decision, the owner may overrule: a separate app, because the main example's pods duplicate the package's copies): products `CYLTabBarController` and `CYLBadge` at revision `09e923ae`, fresh `-clonedSourcePackagesDirPath` (SwiftPM's global repository cache was warm, so an unreachable commit could still hide), launched on iOS 27.2: a CYLTabBarController with 3 tabs and a CYLBadge "3" on Messages, no SVGA engine (not in the package). First launch trapped (`UIApplicationEvaluateRuntimeIssueForNoSceneLifecycleAdoption`, SIGTRAP): iOS 27 needs the scene life cycle, fixed with a `SceneDelegate`. [Screenshot](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-sim-iphone18pro-ios272-20261202-spm-only-tabbar-at-e81181fc.png): iOS Simulator iPhone 18 Pro, iOS 27.2, Xcode 27.2, tree of `e81181fc` plus the app, 2026-12-02 12:10 NZDT.
  - NOT working: `swift package resolve` of the core stops with "cyltabbarcontroller is required using two different revision-based requirements (09e923ae and a707c1ff)": CollectionViewClassifyMenu's `Package.swift` pins the removed `a707c1ff` (FYI sent to its session; its user decides). Next would be CYLTabBarController's `Package.swift`, which pins CYLDeallocBlockExecutor `4276a6da` against `eab21d10` here (its session: the owner decides, not made). CYLTableViewPlaceHolder's session pushed `Package.swift` on branch `feat/spm-core` (pull request 43, `db7098f2`, reported: builds, UI tests, zh-Hans localization; not merged; the variadic ObjC categories `-isInPhases:` and `-inStatus:` are unavailable under SwiftPM). The core's SwiftPM build is therefore **unverified**. TODO (owner only): release tags for a version-based requirement; an SPM build step in `ios.yml` (not added).
- Update (2026-12-02), feedback from the ClassifyMenu session (pasted by the owner, verbatim of its advice: "Pin ClassifyMenu at 747505230a167bdfca41f4c6a4c78cdd9f553cd4 (master, c4a1f8fd, is older). ClassifyMenu doesn't depend on CYLDeallocBlockExecutor directly; it comes only through CYLTabBarController 09e923ae (4276a6da), so the eab21d10 side is CYLTableViewPlaceHolder's or yours."): done. Every manifest now names ClassifyMenu `74750523` (Podfile, Flutter and React Native iOS Podfiles, `android/merged/gradle.properties`, `harmonyos/oh-package.json5`, the mini program `package.json`, `Package.swift`); P1 holds again for the manifests (reported by that session: it names `09e923ae`). `swift package resolve` now fails only on CYLDeallocBlockExecutor (`4276a6da` from the tab bar package against `eab21d10` here); with a local override of that package a probe package that depends on this core built for the iOS Simulator. The core uses `eab21d10` itself (the focus-on-appear event), so the tab bar package would have to move; its session says that is the owner's decision. The Windows platforms (20 ClassifyMenu commits, 31 Android files) are not retested with `74750523`. The tab bar session announced a thin mirror `CYLTabBarController-Swift` (trait `Lottie`, source `b091e8bd`); ClassifyMenu and CYLTableViewPlaceHolder still name the main repository, so this package keeps it (one URL everywhere) until they move too.
- Update (2026-12-02, after the history rewrites of the dependencies): the pins `747505230a…` (ClassifyMenu), `eab21d10f8…` (CYLDeallocBlockExecutor) and `3c196dd919…` (CYLTableViewPlaceHolder) were no longer on any branch or tag, so a plain clone (CocoaPods) could not fetch them. Checked by listing each repository's commits reachable from branches and tags (a partial clone fetches any missing commit on demand, so a plain `cat-file` check gives a false yes). Same commits, new ids (same subject; code identical, only `docs` links and `assets/` images differ): ClassifyMenu `f92e79e1f2917b294e83c6a8ffc38eebb52a487f` (on `feat/harmony`), CYLDeallocBlockExecutor `d8d1470a39b78c24d7ecfd068d1457730ecfa833`, CYLTableViewPlaceHolder `97b6093b59ca12749696f5cdc84a003628ecf4e0` (ancestor of its `master`, verified through the compare API; reported by its session). CYLTabBarController's `09e923ae` is still on `feat/harmony-animated-item-engines`. The tab bar's own pin of CYLDeallocBlockExecutor `4276a6da` is now `1131f555e1d15917b25ce465eaaf35db1f4ed58b` (code identical). `Package.swift` PlaceHolder `b485f23c` stays (ancestor of the head of `feat/spm-core`). The pushes `5a641fbf` and `ec1027f8` carried the dead pins; their iOS runs are expected to fail at `pod install`.

## DONE (2026-11-12): log every task in docs/ before starting it

- Context: the user runs several Claude sessions on this repository at once,
  and a session can stop mid-task (context limits, restarts, another session
  taking over a branch or the simulator). The next session needs to find
  what was asked and how far it got.
- Requirements:
  - Write the rule into the instruction files (`AGENTS.md`,
    `instructions.md`, folder `instructions.md` files) and the skills, in
    English.
  - Before any task: find the most suitable document in `docs/`, add the
    task there marked `TODO`, with the detailed context, the user's
    requirements and the user's prompt; then start the task.
  - When the task ends, mark it done.
  - Purpose: no context is lost when a task is interrupted.
- Prompt (verbatim): "写入instructions相关文件，skills相关文件，开始任何任务前总是找到docs里的合适文档，现将任务标记为TODO ，给出任务详细上下文以及我的要求，我的提示词，再开始任务，目的是防止任务中断后，丢失上下文，无法找到上下文。任务结束后再标记TODO为已完成。"
- Prompt (English): "Write into the instruction files and the skill files:
  before starting any task, always find a suitable document in docs/, first
  mark the task as TODO with the task's detailed context, my requirements
  and my prompt, then start the task. The purpose is to avoid losing the
  context when a task is interrupted. When the task ends, mark the TODO as
  done."
- Result: the rule is in `AGENTS.md` ("Task log before every task"),
  `instructions.md`, `docs/instructions.md`, the folder `instructions.md`
  files (`CYLSearchExample/`, `CYLSearchExampleTests/`,
  `Sources/CYLSearchViewController/`, `scripts/`) and all seven `cyl-*`
  skills; `cyl-docs` adds how to pick the document. This entry was logged
  first (commit `eb0ce70`), as the rule requires. Branch
  `feat/search-bar-view`.

## DONE (2026-11-12): merge PR #6, then PR #5, after CI

## DONE (2026-11-29): merge PR #6, then PR #5, after CI (merged 2026-11-11 UTC)

- Context: PR #6 (`docs/todo-sweep` → `feat/search-bar-view`) holds one
  commit, `29fdf24`: the scene life cycle (the example did not launch when
  built with the iOS 27 SDK), page titles that renamed their tabs, and
  `scripts/public-api-doc-coverage.sh`. PR #5 (`feat/search-bar-view` →
  `master`) holds CYLSearchBarView, the CYLTabBarController example and the
  search bar placement rule. The duplicate tab bar integration that was on
  `docs/todo-sweep` was dropped (local tag `backup/todo-sweep-935da41`).
- Requirements: wait until CI has finished, merge #6 into
  `feat/search-bar-view`, then wait for #5's CI and merge #5 into `master`.
- Prompt (verbatim): "CI结束后，合并分支，以下分支 #5 feat/search-bar-view → master … #6 docs/todo-sweep → feat/search-bar-view (its source)"
- Prompt (English): "After CI finishes, merge these branches: #5
  feat/search-bar-view → master, and #6 docs/todo-sweep →
  feat/search-bar-view."
- Result: #6 passed CI (6/6 jobs, run 43112176663) and was merged into
  `feat/search-bar-view` (merge commit `51a0e39`). #5 passed CI on
  `ac03541` (6/6 jobs) and was merged into `master` (merge commit
  `55022ba`).

## DONE (2026-11-12): retarget every open PR to the current branch, merge, keep only it

- Context: current branch `feat/swift-core` (PR #8 → `feat/search-api-parity`). Open PRs: #7
  (`feat/search-api-parity` → `master`), #8, and #2 from a fork (`master` → `master`, "Fix broken headings in
  Markdown files"). Remote branches `claude/youthful-mendel-pn01ru`, `docs/todo-sweep`, `feat/search-api-parity`
  and `feat/search-bar-view` have no commit that `feat/swift-core` lacks.
- Requirements: point every open PR at `feat/swift-core`; merge them all into it, resolving conflicts; keep only
  the current branch (delete the others; `master` stays as the default branch); then continue the unfinished tasks.
- Prompt (verbatim): "将所有处于open状态的分支的target branch指向本分支，当前分支，全部合并仅仅保留当前分支，处理冲突后合并，继续以上未完成的任务。"
- Prompt (English): "Point the target branch of every open branch at this branch, the current branch; merge them
  all and keep only the current branch; merge after resolving conflicts; continue the unfinished tasks above."
- Result: #2 (fork, README heading fix) retargeted to `feat/swift-core` and merged (`e9ca91e`). #7 could not be
  retargeted (GitHub: no new commits; all of `feat/search-api-parity` is in `feat/swift-core`), so it was closed
  with a note. #8 (`feat/swift-core`) now targets `master`. Remote branches `claude/youthful-mendel-pn01ru`,
  `docs/todo-sweep`, `feat/search-api-parity` and `feat/search-bar-view` (each with 0 commits missing from
  `feat/swift-core`) were deleted; `feat/swift-core` and `master` (the default branch, which cannot be deleted)
  remain. Local branches and worktrees of this session were removed. The shared working folder is still on the
  local `feat/search-bar-view` of another session and was not touched.

## DONE (2026-11-14; TODO 2026-11-12): pull request for the clean sibling checkout

- Context: while building, the sibling `CYLTableViewPlaceHolder` had another session's uncommitted, half-finished
  `CYLRefresh/Custom/Drawn/` folder, so this session built against a clean detached checkout of its last commit
  (`18971fe`) in its own scratch folder. That checkout has no changes of this session.
- Requirement: "then create a PR that merges into the current branch".
- Prompt (verbatim): "found an uncommitted, half-finished Drawn/ folder in the sibling's working tree, so I'm building from a clean checkout of their last commit in my own folder instead. then create pr merge to current branch"
- Status: logged; to check what can be put in a PR (this session changed nothing in the sibling).
- Status: DONE (2026-11-14): nothing to put in a pull request: the clean checkout had no changes of this session.
  The work built against it went in through this repository's own pull requests (#6 merged, then #8).

## DONE (2026-11-12): rule for open PRs and issues of projects we translate

- Context: `android/` holds Kotlin transcriptions of five GitHub projects, made from their default branches without
  their open pull requests and issues (`docs/android-and-cross-platform.md`).
- Requirements: write a rule (English) into the instruction files and the skills: when a document of this project
  links to another project's GitHub repository for translation or similar work, merge that project's open PRs
  (before translating; or, when the translation is done, translate the open PRs and merge them in); list its open
  issues in a `docs/` table (issue link, description, fix status, default `TODO`); find each issue's counterpart in
  our code and fix it; score after each fix until 100. Translation may start once the issues reach 60. The same rule
  applies on every platform.
- Prompt (verbatim): "写入一条规则到。instructions相关文件和skills文件中，全英文写入以下规则：如果本项目文档中出现了 非本项目的 GitHub 链接，切该链接是用来 做代码翻译等任务的，那么在翻译过程前，或者翻译过程后，需要 访问该GitHub 的 pr 链接，将处于open状态的pr合并进来。并且为该项目的issues页面，中处于open状态的issues在docs文件夹下相关文档，如果没有就新建文档中制作表格，第一列为issue地址 第二列为issue描述，第三列为修复状态，默认填TODO。你需要找到这些issue在我们项目代码中的对应项，尝试修复。issues修复完为满分，每修复一个issue打一次分，一直到满分为止。 举例说明：比如：本项目的android文件夹内，存在多个其他项目翻译为kotlin的任务，这些任务均默认翻译master分支代码，忽略了pr与issues内容，如果翻译任务还未开启那么就先 merge 该项目处于open状态的pr，再尝试解决open issues，只要issues处理状态达到60分，就可以开始翻译工作，翻译完成后，再开始尝试解决剩余的issues到满分。如果翻译工作已经完成，那么就单独对open pr内容进行翻译后，再merge到我们的项目中。基于翻译过的代码还是要处理issues。一直到满分。其他平台同样规则执行。"
- Prompt (English): "Write a rule into the instruction files and the skill files, all in English: if this project's
  documents contain a GitHub link that is not this project's, and the link is used for code translation or similar
  tasks, then before or after translating, visit that GitHub project's PRs and merge the open ones in. For the open
  issues on its issues page, make a table in a related document in docs (create one if none): first column the issue
  link, second the issue description, third the fix status, TODO by default. Find each issue's counterpart in our
  code and try to fix it. All issues fixed is full marks; score after each fixed issue until full marks. Example: the
  android folder has several projects translated to Kotlin, all from the master branch, ignoring PRs and issues. If a
  translation has not started, first merge the project's open PRs, then try to solve the open issues; once the issue
  status reaches 60 the translation may start, and after it, solve the remaining issues to full marks. If the
  translation is already done, translate the open PRs' content separately and merge it into our project, and still
  handle the issues on the translated code, until full marks. Other platforms follow the same rule."
- Result: the rule is in `AGENTS.md` ("Open pull requests and issues of projects we translate"), `instructions.md`,
  `docs/instructions.md`, `android/README.md` and every `cyl-*` skill. Applying it to the five projects in `android/`
  (their translation is done: translate and merge their open PRs, then the issue tables and fixes) is a follow-up
  recorded in `docs/android-and-cross-platform.md`.

## DONE (2026-11-16; TODO 2026-11-12): CYLTableViewPlaceHolder as a sub-repository on every platform

- Logged in [sub-repositories.md](sub-repositories.md) (context, requirements, prompt verbatim and in English).
  Done on every platform (2026-11-16): see the DONE entry in [sub-repositories.md](sub-repositories.md).

## DONE (2026-11-16; TODO 2026-11-14): finish the unfinished CYLSearchViewController tasks, then every `TODO` in the documents

- Context: after the search bar items work (`7d254d6` to `6a9b5d9`), several entries in `docs/` still say `TODO`:
  some are done but their status line is stale, some are open (the native iOS Discover screenshot, the "iPhone Duo"
  overlap, the iOS example's raised plus button, React Native touch checks and tab bar, the sibling-checkout pull
  request, Android's animated placeholder, HarmonyOS, mini programs).
- Requirements: 1) from the memory files and the local memory documents, continue and finish the unfinished tasks
  of CYLSearchViewController; 2) go through every document, find the keyword `TODO`, and complete all `TODO` work.
- Prompt (verbatim): "根据Memory 以及本地Memory文档，尝试继续完成对于 CYLSearchViewController 我们未结束的任务，然后遍历所有文档，找到关键词TODO 完成所有TODO工作。"
- Prompt (English): "From Memory and the local Memory documents, try to continue and finish our unfinished tasks for
  CYLSearchViewController, then go through all documents, find the keyword TODO and complete all TODO work."
- Order (oldest instruction first): the sibling-checkout pull request (2026-11-12); the "iPhone Duo" overlap; the
  iOS raised plus button; the tag-style, placeholder, cache and focus entries (status lines against what is done);
  React Native; the search bar items' last screenshot; HarmonyOS; mini programs.
- Status: DONE (2026-11-16). Every item of the order is done: the sibling-checkout pull request; the "iPhone Duo"
  overlap (`search-bar-view.md`); the iOS raised plus button; the tag-style, placeholder, cache and focus entries; React
  Native (touch checks and tab bar, `android-and-cross-platform.md`, Open TODOs 5/5); the native iOS Discover screenshot
  (`assets/ios-discover-tab.png`); Android's animated placeholder (CYLTableViewPlaceHolder PR #28, pin `6d8b264`); (commit eb4fcd5, 2026-11-12)
  HarmonyOS (Scorecards 1 to 3 at 100, the last screenshot checks listed in `harmonyos-cross-platform.md`); mini programs.
  Left outside this entry: SVGA tab icons in the React Native example (`CYLTabBarController-Integration.md`).
- Progress (2026-11-14, usage limit reached mid-task):
  - Sibling-checkout pull request: DONE (entry above).
  - Android animated placeholder: not started here on purpose. CYLTableViewPlaceHolder's Android port is in progress
    in another session (its PR #28, `6ef5000`: the full scenario catalog and `CYLPlaceholderView` with
    `CYLPlaceholderAnimationPlayer` / `registerAnimationFactory`); `CYLPlaceholderStackView` does not play the
    scenarios' animations yet. When it does, `cylsearch` registers a Lottie factory and pins that commit.
  - iOS raised plus button: the iOS configuration file has no keys for it (Android has `CYLPlusButtonSize`,
    `CYLPlusButtonCenterYMultiplier`); on iOS it needs a `CYLPlusButton` subclass (`+multiplierOfTabBarHeight:`), and
    on iOS 26 the plus button is drawn by its tab item in the glass bar. A CYLTabBarController feature gap: open.
  - Native iOS Discover screenshot: `-CYLDemoTab 4` is Discover (2 is the plus page); the retake was running.
  - Not started: the "iPhone Duo" overlap, stale status lines (cache, focus, tag style, placeholder sub-repository),
    React Native touch checks and tab bar, HarmonyOS (0/323), mini programs. The React Native example's
    `Podfile.lock` still names `a96e9d2`; `pod install` updates it to `bdd78c7`.
- Progress (2026-11-14, later):
  - "iPhone Duo" overlap: DONE (`c9d1da3`): core fix in both search screens; iPhone 17 26/26, iPhone Duo 26/26.
  - Status lines of the cache, focus, tag style and placeholder entries: updated (`b073588`).
  - Search bar items: DONE (all four Discover pages screenshotted).
  - HarmonyOS: API table 397/397, 100/100 by the script (`db5481f`), library compiles; not run (no emulator device),
    no example app or tests yet.
  - React Native tab bar: wiring works for yarn, Metro, TypeScript and `pod install`; blocked on iOS by a
    CYLTabBarController header bug (details in `docs/android-and-cross-platform.md`); fix goes in that repository first.
  - Still open: mini programs; Android animated placeholder (waits for CYLTableViewPlaceHolder PR #28); iOS raised
    plus button (CYLTabBarController gap); React Native touch checks (no tap tool: `axe` is gone); HarmonyOS example
    app and tests.
- Progress (2026-11-15): React Native tab bar DONE (`94b6621`, CYLTabBarController `2a12582`); CYLTableViewPlaceHolder
  pinned at `c202b8c` (`04611dc`); mini program package, first increment (`c3f82f9`); HarmonyOS example app (`2da246e`);
  raised plus button on iOS 26: the config keys have no effect, see `docs/CYLTabBarController-Integration.md`.
  What remains needs something this machine lacks or another repository's decision: WeChat DevTools (mini program
  components, an example), a HarmonyOS device and hypium (tests, screenshots), a tap tool (React Native touch checks),
  CYLTableViewPlaceHolder's Android port (animated placeholder), CYLTabBarController (raised plus with a title on
  Liquid Glass). The headings above say IN PROGRESS where part is done.

- Progress (2026-11-15, later): React Native touch checks DONE (`a3f48b0`): the tap tool is xcodebuildmcp's bundled
  `axe` (`/opt/homebrew/Cellar/xcodebuildmcp/2.7.0/libexec/bundled/axe`); typing filters to "Swift", "More" unfolds.
  Still blocked: WeChat DevTools, a HarmonyOS device with hypium, CYLTableViewPlaceHolder PR #28, CYLTabBarController
  raised plus on Liquid Glass.
- Progress (2026-11-15, Android animated placeholder): DONE. The user set the order of what remains: the Android
  animated placeholder, then the raised plus button, then the mini program components, then HarmonyOS.
  CYLTableViewPlaceHolder PR #30 → PR #28's branch (`af23ea0`); Android pin moved; details and screenshot in
  `docs/core-todo.md`. Prompt: "Android animated placeholder: CYLTableViewPlaceHolder PR #28 merged with a Lottie
  animator. order is 3。4 1 2。"
- Progress (2026-11-15, raised plus button): skipped by the user's choice; stays TODO in
  `docs/CYLTabBarController-Integration.md`.
- Progress (2026-11-15, mini program): WeChat DevTools is installed and logged in. Added the example
  (`CrossPlatform/wechat-miniprogram-cylsearch/example`, `scripts/sync-example.js`) and a DevTools screenshot script
  (`scripts/devtools-screenshots.js`, miniprogram-automator). Not run: auto mode refused to launch the logged-in
  DevTools from this session; the user runs the script. Component rendering is still unverified.
- Progress (2026-11-15, HarmonyOS): an emulator is deployed (Mate 70 Pro, HarmonyOS 6.0.1, API 21), but there is no
  signing material (`build-profile.json5` `signingConfigs` is empty; no `.p12`/`.cer`/`.p7b` under `~/.ohos` or
  DevEco's support folder). A HarmonyOS emulator installs only signed HAPs, so the example run, the hypium tests and the
  screenshots wait for automatic signing in DevEco Studio (Huawei ID sign-in, then Project Structure > Signing Configs >
  "Automatically generate signature").
- Progress (2026-11-15, mini program, run by the user's go-ahead "item1自行执行 脚本"): the example runs in WeChat
  DevTools through `scripts/devtools-screenshots.js`. Fixed on the way: `cyl-search` recursed without end (its
  `sync()` wrote the `suggestions` property, whose observer calls `sync()`; the drawn list is now `shownSuggestions`);
  the example uses the AppID of CYLTabBarController's mini program example, since the tourist AppID cannot be automated.
  Verified: bar with items, search page with the empty-cache placeholder and the keyboard down, `submit: Swift`;
  screenshot `docs/assets/miniprogram-search-devtools.png`. Node tests 8/8. Still open: a search icon image in the (commit 918a194, 2026-11-15)
  field; Lottie in the mini program placeholders.
- Progress (2026-11-15, mini program core and example): DONE, see `docs/miniprogram-api-alignment.md` (397/397, the
  tab bar example, screenshot). The HarmonyOS project moved to `~/develop/CYLSearchViewController-swift-core/harmonyos`
  (the `feat/swift-core` worktree) for the user to open in DevEco Studio.
- Progress (2026-11-15, mini program playback controls and DevTools Skills, branch `feat/swift-core-next`): DONE, see
  `docs/miniprogram-api-alignment.md` ("playback controls on the animated placeholders"); verified in WeChat DevTools
  through `wechatide-skill`, Node tests 17/17.
- Progress (2026-11-15, mini program AppID): the example's AppID is local only, as the user chose: `project.config.json`
  keeps `touristappid` (DevTools refuses it), the real one is in the git-ignored `example/project.private.config.json`.
  Verified in DevTools: `wx.getAccountInfoSync()` reports the private AppID, the example renders, no console error.

- 2026-11-15 DONE: CYLTableViewPlaceHolder PR #28 merged into master (merge commit `7bc27a1`) at the user's
  go-ahead ("Merge PR #28 to master"). The Android pin `6d8b264` is now on master. HarmonyOS run still waits for
  DevEco signing (`signingConfigs: []`).

- 2026-11-15 DONE: HarmonyOS example on the emulator without signing. Prompt: "请使用模拟器 开发鸿蒙 忽略签名 继续开发"
  (use the emulator for HarmonyOS, ignore signing, keep developing). hvigor `assembleHap` skips signing and builds
  `entry-default-unsigned.hap`; `hdc install` accepts it on the Mate 70 Pro emulator (HarmonyOS 6.0.1, API 21),
  and `aa start` opens it. Screenshots (commit `ca56d68`, original 1316×2832), top to bottom:
  1. ![Discover](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-discover-emulator-unsigned.png) (commit f9cf929, 2026-11-15)
  2. ![Search, empty cache](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-search-empty-cache-emulator-unsigned.png) (commit f9cf929, 2026-11-15)
- Progress (2026-11-15, "小程序example层要一比一复刻", branch `feat/swift-core-next`): DONE. The mini program example is a
  1:1 copy of the iOS example (tabs, pages, texts in four languages, data, images, interactions), with the core
  components it needed (`d19e0bb`); see `docs/miniprogram-api-alignment.md`. Verified in WeChat DevTools: 18 pages,
  11 interactions, no console error; Node tests 26/26.
- Progress (2026-11-15, "将searchviewcontroller封装为一个小程序库", branch `feat/swift-core-next`): DONE, modeled on
  CYLTableViewPlaceHolder's `wechat-miniprogram-cylplaceholder`: the DevTools project and the sync hooks at the package
  root (the AppID moved to the package's git-ignored `project.private.config.json`), `package.json` entry and files,
  MIT `LICENSE`, README; checked with `npm pack` in a new mini program (Build npm), which found and fixed three
  library-only faults. See `docs/miniprogram-api-alignment.md`. Node tests 30/30.
- Progress (2026-11-15, iOS CI, branch `feat/swift-core-next`): the example build failed in CYLTabBarController's
  `CYLTabBarManifest.swift:812` (`remote ?? dictionary`, two optionals of different types) at the pinned `2a12582`.
  The newest commit on any branch (`scripts/latest-cyl-commit.sh`), `c006143` on `feat/cross-platform-components`,
  fixes that line; its own `pod lib lint` and unit tests pass. Podfile and Podfile.lock now pin `c006143` (same version
  1.100.0 and subspecs; the lock's spec checksum is refreshed by the next `pod install`, which CI runs). The 4 commits
  of `fix/flutter-plus-title-hidden` that `c006143` lacks are Flutter/React Native work; the Flutter and Android pins
  stay on `2a12582`.
  Fixed ("fix 1"): the emulator runs in zh-CN; the library was localized ("暂无数据" is its zh_CN string) but the
  example hard-coded English. The example strings are now resources (`entry/.../base` and `zh_CN/element/string.json`),
  read with `getStringByNameSync`; the screenshots above are retaken in Chinese. Open: hypium tests not run yet.

- 2026-11-15 DONE: HarmonyOS hypium tests on the emulator. Prompt: "Run tests". There were none, so this adds
  `harmonyos/entry/src/ohosTest` (TestAbility, OpenHarmonyTestRunner, `CYLSearchCore.test.ets`: cache order and
  duplicates, maximum count and blanks, `none` policy, localized strings, placeholder kinds, search bar items),
  the `ohosTest` target in `entry/build-profile.json5` and `@ohos/hypium` 1.0.21. Run (unsigned):
  `hvigorw -p module=entry@ohosTest -p isOhosTest=true -p buildMode=test assembleHap`, `hdc install` both HAPs,
  `hdc shell aa test -b com.cyl.search.harmonyos -m entry_test -s unittest /ets/testrunner/OpenHarmonyTestRunner`.
  Result on the Mate 70 Pro emulator (HarmonyOS 6.0.1, API 21): Tests run: 6, Failure: 0, Error: 0, Pass: 6.

- 2026-11-15 DONE: HarmonyOS UI tests. Prompt: "ui tests". `entry/src/ohosTest/ets/test/CYLSearchUI.test.ets` drives
  the example with `@kit.TestKit` `Driver` (strings read from resources, so it passes in any system language):
  Discover shows its title and search bar; "Open search" (id `CYLSearchDiscoverOpenSearch`) shows the empty
  placeholder; typing "Kot" lists Kotlin and hides Flutter; Back returns to Discover.
  Bug found and fixed: the system Back gesture never closed the search page (the second press left the app). New core
  API `CYLSearchView.handleBackPress()` closes an open search view and returns true; the example page's
  `onBackPress()` returns it. Core test `handleBackPressOnlyWhenOpen` added.
  Result on the Mate 70 Pro emulator: Tests run: 11, Failure: 0, Error: 0, Pass: 11.

- 2026-11-15 DONE: Back gesture on the other HarmonyOS search views. Prompt: "check others". Same gap in
  `CYLSearchController` (the overlay stayed on Back) and `CYLMultiSearchView` (typing never ended on Back); neither
  is in the example, so they are covered by core tests. New API: `CYLSearchController.handleBackPress()` hides the
  presented overlay like its Cancel button (calls `searchControllerDidCancel`); `CYLMultiSearchView.handleBackPress()`
  ends the search being typed like `completeSearch`. `CYLSearchResultsViewController` is shown inside
  `CYLSearchController`, so it needs nothing. Tests `controllerHandleBackPressOnlyWhenPresented` and
  `multiSearchHandleBackPressCompletesTyping`; result on the emulator: Tests run: 13, Pass: 13.

- 2026-11-15 Screenshot: Back closes the search page (Mate 70 Pro emulator, HarmonyOS 6.0.1, API 21, unsigned,
  commit `82797a4`, originals 1316×2832 stacked top to bottom): the search page with "Kot" typed, then Discover after
  one Back press (the keyboard was already hidden).
  ![Back closes the search page](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-back-closes-search-emulator.png) (commit 2a7ee21, 2026-11-15)

- 2026-11-15 Back gesture parity on Android and mini programs. Prompt: "screenshot back continue" (the screenshot was
  already in; continued with the parity check offered next).
  - Android: `CYLSearchView` and `CYLSearchController` already close on Back (`OnBackPressedCallback`).
    `CYLMultiSearchView` did not: Back only hid the keyboard. DONE: a callback enabled while `isInSearchMode` ends
    the typed search like `completeSearch`; Robolectric test `CYLMultiSearchBackTest`; `:cylsearch` tests 17/17.
  - Mini program: the back button or gesture left the page with the search page open. `cyl-search` now holds a
    `page-container` while open, so back closes the search page (`onBackLeave`). The example's plus page (the only
    non-tab page) gets an "Open search" button to show it. Verify in WeChat DevTools (2026-11-21: still open, but not by
    automation: `page-container` intercepts the user's back gesture and the navigation bar's back button, and the automator
    can only call `wx.navigateBack`, which `page-container` does not intercept, so an automated run proves nothing; the plus
    page is a tab page now, so the check needs a non-tab page with `<cyl-search>` and a real back tap in DevTools or on a
    phone; listed as a user check in "fix every open TODO in docs"; 2026-11-22: WeChat DevTools' automation tools have no
    native back action either (`automation_navigate` `navigateBack` is the same API). Manual steps: open
    `CrossPlatform/wechat-miniprogram-cylsearch/example` in DevTools, Examples, "MiguelCatalan" (`pages/materialSample`, a
    non-tab page with `<cyl-search>`), open the search, tap the navigation bar's back arrow (or a phone's back gesture):
    expected, the search closes and `materialSample` stays; a second back leaves the page) — the run stopped at
    "Login is required" (APPID_ERROR); the check script is `back-test.js` (navigateTo plus, open, navigateBack,
    expect plus still shown with the search page closed).
- Progress (2026-11-15, "先把本项目的example 丰富到与iOS端保持一致再考虑发布npm", branch `feat/swift-core-next`): DONE.
  The mini program example now shows CYLTableViewPlaceHolder's scenario placeholders and CYLRefreshNormalHeader, as
  iOS, and follows dark mode; see `docs/miniprogram-api-alignment.md`. Publishing to npm waits for the user.

- 2026-11-16 DONE: Android / React Native / Flutter TODO table in `docs/android-and-cross-platform.md` ("Open TODOs").
  4 of 5 rows done (two stale status lines fixed); the raised plus button stays TODO (user skipped it 2026-11-15).
  Prompt (verbatim): "找到跨端，相关文档，找到以下android端 rn端 flutter端，的TODO事项，汇总成表格第一列为找到的内容，第二列默认TODO，每每完成一项就删除一个TODO 没有TODO视为满分一直完成到满分。"
  Prompt (English): "Find the cross-platform docs, collect the Android, RN and Flutter TODOs into a table (first column:
  what was found; second column: TODO by default); remove a TODO each time one is done; no TODO = full score; keep going
  until full score."
- 2026-11-16 DONE: raised plus button in the React Native example (`alignsTitle: false`); Android/RN/Flutter table 100/100. Prompt: "continue do plus".
- 2026-11-16 DONE: RN raised plus icon green again (52 pt PNG instead of `imageSize`, which drew the SF Symbol black). Prompt: "green".
- 2026-11-16 DONE: RN plus title color follows the text color (black / white in dark mode). Prompt: "title black".
- 2026-11-16 TODO logged: SVGA animations + one SVGA demo per Rive demo, `docs/CYLTabBarController-Integration.md`.
- 2026-11-16 IN PROGRESS: SVGA TODO, 12 Rive scenes listed (0/12). Prompt: "start svga".
- 2026-11-16 DONE: SVGA rows 1-2 (iOS tab icons from keys and from a config file), 2/12. Prompt: "go ios svga".
- 2026-11-16 DONE: SVGA row 3 (FlatDesign on iOS 26.3, classic on iOS 17.5), 3/12. Prompt: "go flat classic".
- 2026-11-16 DONE: SVGA rows 4-5 (dark files, plus page), 5/12. Found: light after dark keeps dark SVGA files. Prompt: "go dark plus".
- 2026-11-16 DONE (no simulator, compiled only): HarmonyOS score table 397/397 = 100, the 67 UIKit-only rows now read
  `TODO: N/A on HarmonyOS: <reason>`; accessibility labels/ids on suggestions, tags, results, cancel, fold control,
  multi-search field; `cancelButtonTitle` / `navigationAccessibilityLabel` default to localized resources; "More/Less"
  localized; 5 shared strings (OK, Cancel, Default, No data, Hot) copied from CYLTabBarController into 30 new locales;
  rule "accessibility + localization everywhere, UI tests locate through them" in AGENTS.md, instructions.md,
  `cyl-verify` skill. App and test HAPs build.
  Prompt (verbatim): "在不需要模拟器的前提下开始代码开发。继续完成鸿蒙评分表。marking the rest "TODO: N/A on HarmonyOS" with a reason. 适配视觉辅助 盲人辅助 为鸿蒙代码 。 适配国际化本地化，本地化文件可以从CYLTabBarController中复制一份过来。筛选本项目用到的文字。并将下面的内容规则写入instructions相关文件并写入skills相关文件，如果相关文件不存在就新建文件确保成功。全英文写入：本项目全部代码已经支持适配视觉辅助 盲人辅助 为鸿蒙代码 。 适配国际化本地化，本地化文件。如果发现不支持请先支持，然后在自动化UI测试过程中，优先使用刚刚提到的功能进行UI控件定位。触发点击事件，或者触发复杂流程，连续操作等。"
  Prompt (English): "Without a simulator, develop code: finish the HarmonyOS score table, marking the rest "TODO: N/A on
  HarmonyOS" with a reason; add visual accessibility / screen reader support to the HarmonyOS code; internationalize and
  localize, copying the localization files from CYLTabBarController and keeping only the texts this project uses; write
  the rule (all code supports accessibility and localization; add it where missing; UI tests locate controls through
  these features first, for taps, complex flows and series of actions) in English into the instruction files and the
  skills, creating them if missing."
- 2026-11-16 DONE: SVGA rows 6-7 (SVGA animation above the Examples list; tab icon source switch), 7/12. Prompt: "go menu switch".
- 2026-11-16 DONE: SVGA Android row (pin 5682b9e, SVGAPlayer-Android, SVGA config file), 8/12. Prompt: "go android svga".
- 2026-11-16 PARTLY DONE: HarmonyOS run on the emulator (installs, starts, Examples screenshot); UI tests 10-11/13, blocked by another session using the same emulator. Prompt: "run our HarmonyOS version code on an emulator and update screenshot in docs".
- 2026-11-16 DONE: SVGA SwiftUI row (SwiftUI screen hosting the SVGA tab bar), 9/12. Prompt: "go swiftui svga".
- 2026-11-16 DONE: commit rule "git cz style, English-only commit messages, no Chinese" appended to the Commitizen
  sections of AGENTS.md and instructions.md; new skill `.agents/skills/cyl-commit` (listed in AGENTS.md). Last 30
  commits checked: no Chinese.
  Prompt (verbatim): "写入instructions相关文件以及skills，找到commit规范，如果没找到就新建，寻找关键字 git cz，如果没有就新建，如果有就追加以下规则：全英文写入： git cz 风格提交，全英文commit 不允许出现中午。 continue"
  Prompt (English): "Write into the instruction files and the skills: find the commit conventions (create them if missing),
  look for the keyword git cz (create if missing, append if present), and add in English: commit in git cz style,
  English-only commit messages, no Chinese allowed. continue"
- 2026-11-16 DONE (iOS): SVGA Flutter row, 10/12; plugin platform views made @MainActor for the new pin. Prompt: "go flutter svga".
- 2026-11-16 PARTLY DONE: HarmonyOS re-run with the new tab bar: builds (after sync-sub-repositories + ohpm install), runs, Search screenshot; taps did not reach the app, other tabs not captured. Prompt: "run our HarmonyOS version code on an emulator and update more screenshot in docs".
- 2026-11-16 DONE: rule "prefer bash for scripts (zsh does not split unquoted variables)" in a new section of
  AGENTS.md, instructions.md and the `cyl-verify` skill.
  Prompt (verbatim): "写入instructions相关文件，skills相关指令，找到脚本执行的相关章节，没有的话就新建，保证写入成功：全英文写入：优先使用bash 执行脚本 避免以下错误zsh doesn't split $box into words either. Running the same measurement as a bash script."
  Prompt (English): "Write into the instruction files and the skills, in the script-running section (create it if
  missing), in English: prefer running scripts with bash, to avoid this error: zsh doesn't split $box into words
  either. Running the same measurement as a bash script."
- 2026-11-16 DONE: open PRs #11 (feat/harmonyos-parity -> feat/swift-core) and #8 (feat/swift-core -> master) checked
  for sync: both branches had the same tree (3f4981e), so nothing was cherry-picked; this entry is committed on both.
  Prompt (verbatim): "将所有处于open状态的pr 互相cherry pick 保持所有pr保持代码同步" / "log both"
  Prompt (English): "Cherry-pick all open PRs into each other so every PR keeps the same code." / "log both"
- 2026-11-16 BLOCKED: HarmonyOS next-page screenshots: the current build ignores all touches and the CYLDemoTab launch parameter (BUG TODO in docs/android-and-cross-platform.md). Prompt: "run our HarmonyOS version code on an emulator and push next page update more screenshot in docs".
- 2026-11-16 DONE: HarmonyOS pushed-page screenshots (Examples + 4 pages, Tag style, Discover, plus page); the "ignores touches" BUG TODO was wrong (stale uitest dumpLayout), corrected. Prompt: "continue "fix harmony touch".
- 2026-11-16 DONE: rule "every branch with commits has an open pull request; check before each commit; base = the
  previously active pull request's branch, else master; ask the user when more than two pull requests are open" in
  AGENTS.md ("Commit readiness"), instructions.md ("Pull requests for new branches") and the `cyl-commit` skill.
  Applied: PR #8 (feat/swift-core) was closed unmerged, so feat/swift-core got a new pull request to
  feat/harmonyos-parity (PR #11, the active one).
  Prompt (verbatim): "写入instructions相关文件，skills相关指令，找到commit 的相关章节，没有的话就新建，保证写入成功：全英文写入：创建分支后有任何commit必须提交pr。不允许只新建分支，持续向该分支commit代码，但不创建pr。因为不创建pr会导致该分支上的所有commit代码全部被忽略。 commit前必须检查该分支pr是否处于open状态，如果不处于open状态必须新建pr。target 目标优先设置为 在创建pr前的活跃pr，如果没有才设置为master分支。如果open状态的pr已经超过两个，那么就要慎重，你需要询问我，是否新建分支创建pr还是保持在本分支继续提交。因为超过两个分支会导致代码合并困难，无法合理分配分支的目标分支。"
  Prompt (English): "Write into the instruction files and skills, in the commit section (create it if missing), in
  English: any branch with commits must have a pull request; never keep committing to a branch without one, because
  its commits are ignored. Before committing, check that the branch's pull request is open; if not, open one. Target:
  the active pull request from before, else master. When more than two pull requests are open, be careful and ask me
  whether to create a new branch with a pull request or keep committing on this branch, because more branches make
  merging hard and leave no sensible target."
- 2026-11-16 DONE: rule extended: at the end of every exchange, on any branch other than master / main, commit and push
  without asking (AGENTS.md, instructions.md, `cyl-commit` skill, under the pull request rule). PR #12 is open for
  feat/swift-core.
  Prompt (verbatim, new part): "一次问答结束后，只要当前分支不是master main，则必须commit 必须push ，无须询问，因为代码总是在分支上，并不会push 到master main分支。非常安全。无须担心push后的任何风险。"
  Prompt (English): "After every exchange, as long as the current branch is not master / main, commit and push without
  asking: the code is always on a branch and never pushed to master / main, so it is safe; no need to worry about any
  risk after pushing."
- 2026-11-16 DONE: HarmonyOS Rive crash fix via pins (CYLTableViewPlaceHolder 76762c6, CYLTabBarController c795d08); every platform checked. Prompt: "...learn from it update our 鸿蒙os core component library to fix crash..."

## DONE (2026-11-18; TODO 2026-11-18): rules for starting a task, scoring it, other sessions and hung emulators

- **Branch**: `feat/harmonyos-parity`.
- **Context**: `AGENTS.md` and `instructions.md` already have "Task log before every task", and four skills point to it
  (`cyl-api-map`, `cyl-docs`, `cyl-new-project`, `cyl-plus-button`). No rule yet for the session's TODO header,
  acceptance scores, checking other sessions or restarting hung emulators.
- **Requirements**:
  1. Before a task: mark `TODO` and the current branch at the top of the session; write the task into the most
     suitable `docs/` document with acceptance criteria (what full marks are, what a pass is).
  2. Score the work; do not stop before a pass; keep scoring until it passes. Say why it is not full marks, print the
     missing points as `TODO`s at the end of the session, and update the document written at the start.
  3. Check other sessions first (read their tasks, usually marked `TODO` at the top of their session): if none is
     editing the same branch, go on; if one is, check whether the task is a duplicate.
  4. An emulator that stays hung until restarted: tell the other sessions first, then restart it. An emulator that
     does not open: restart first. Restart from the command line without asking.
  5. Written in English, in the instructions files and the skills; create files where none exist.
- **Acceptance**: full marks (100) = the rules in `AGENTS.md`, `instructions.md`, a skill of their own, the skills
  table and the four skills' task-log sections, all consistent, committed and pushed. Pass (60) = the rules in
  `AGENTS.md`, `instructions.md` and a skill, committed and pushed.
- **Prompt** (verbatim): 找到本项目instructions 相关文件以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入：找到开始任务先标注todo写入文档的相关描述没有就新建该规则，如果有就插入以下规则：开始任务前总是在任务顶部标注TODO 以及当前分支，并找到合适的文档将任务写进docs文档以及验收评分标准什么是满分，什么什么是及格，不达到及格不允许中断任务，一直打分到及格为止。并标注为什么打不到满分，并将缺失的分数以TODO的形式打印在会话结束末端。并更新任务开始时写入的文档。看看 check other sessions first read their task ，第一步看看有没有session在编辑相同分支，如果没有就继续，如果有继续坚持任务是否重复。usually marked as TODO at top of 会话， 遇到 emulator stays hung until it's restarted,  please tell the other sessions first, then restart it. 遇到模拟器打不开的情况优先使用重启策略。无须询问是否重启直接命令行执行重启。
- **Prompt** (English): Find this project's instructions files and skills files; create them if missing so the write
  succeeds; write in English. Find the rule about marking a task TODO in a document before starting; create it if
  missing, else insert: before a task, always mark TODO and the current branch at the top; write the task into a
  suitable docs document with acceptance criteria (what is full marks, what is a pass); do not stop before a pass,
  keep scoring until it passes; say why it is not full marks and print the missing points as TODOs at the end of the
  session; update the document written at the start. Check other sessions first and read their tasks: first see
  whether a session edits the same branch; if not, go on; if so, check whether the task is a duplicate (usually
  marked TODO at the top of a session). An emulator that stays hung until restarted: tell the other sessions first,
  then restart it. An emulator that will not open: prefer restarting. Restart from the command line without asking.
- **Status**: done. Other sessions checked (none busy on this repository). Written: `AGENTS.md` ("Start, score and
  finish every task" under "Task log before every task"; "Emulators and simulators: restart when hung"; the skills
  table), `instructions.md` (both rules), the new skill `.agents/skills/cyl-task-start/SKILL.md` (also seen through
  `.claude/skills`), and a pointer in `cyl-docs`, `cyl-api-map`, `cyl-new-project` and `cyl-plus-button`.
- **Score**: 100 of 100 (every acceptance item done, committed and pushed); pass mark 60.

## DONE (2026-11-18; TODO 2026-11-18): stitched screenshot layout, header and footer

- **Context**: the user attached a stitched screenshot (red header "iOS 27.2, iPhone 17 Pro sim, Xcode 27.2,
  CYLTabBarController dcbfdec6 (ef1d0313), feat/harmony, 2026-11-18. Rive tags at rest (no play)"; one caption above
  each panel: "launch, no play", "11 s later, 0 changed pixels") as the example of the style to follow.
- **Prompt, verbatim**: "找到本项目instructions 相关文件以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入：找到截图相关规范，如果没有就新建保证写入成功，截图除了 优先选用竖版排列风格。优先两列，多行。且给拼接好的图增加header，footer，header，footer不能与截图区域重叠 覆盖，标注关键信息：关键信息也是英文，测试模拟器平台，模拟器系统版本，操作系统版本，ide 版本，以及测试目的等等。以附带的截图为例。提取截图的附带信息以及风格 完善我的描述规则。 更新截图规则，优选一列多行 如果一列拼接后长度超过普通手机的一屏幕 则两列多行"
- **Prompt, English**: find this project's instruction files and skill files (create them if missing, make sure the
  write succeeds), all in English: find the screenshot rules (create them if missing). Stitched screenshots use a
  vertical layout; give the stitched image a header and a footer that never overlap or cover the screenshots, with the
  key information in English: simulator platform, simulator OS version, host OS version, IDE version, the purpose of
  the test, and so on. Take the attached screenshot as the example: extract its information and style and refine the
  rule. Update: prefer one column over several rows; if the one-column image is taller than one screen of an ordinary
  phone, use two columns over several rows.
- **Acceptance**: the rule in `AGENTS.md`, `instructions.md`, `cyl-verify` and `cyl-docs`; `scripts/stitch-screenshots.swift`
  draws the header, the captions and the footer outside the screenshots and picks one or two columns by that height.
- **Status**: done. Written (appended, nothing removed): `AGENTS.md` ("Stitched screenshots: layout, header and
  footer", under "Screenshots of builds and CI/CD", with the user's example image
  `docs/assets/screenshot-style-example-ios27.2-rive-tags-20261118.png`), `instructions.md`, `.agents/skills/cyl-verify`
  and `.agents/skills/cyl-docs` (also seen through `.claude/skills`). `scripts/stitch-screenshots.swift` now takes
  `--header`, `--footer`, `IN.png=caption` and `--columns auto` (default; `--screen-height`). Checked on macOS 27.3:
  two full iPhone 18 Pro screenshots give 2 columns (2460 x 2869 px), three tab bar crops give 1 column; no text
  touches a screenshot.
- **Score**: 100 of 100 (rule in all four files, tool and check done, committed and pushed); pass mark 60.

## DONE (2026-11-18; TODO 2026-11-18): why the screenshot label rule was not applied; make it impossible to skip

- **Branch**: `feat/harmonyos-parity`.
- **Context**: the label rule ("Labels" in "Screenshots of builds and CI/CD", 2026-11-12) and the header / footer rule
  ("Stitched screenshots: layout, header and footer", `a8450f7`, 2026-11-18 11:12 +13:00, from the Mac session) exist,
  but the Windows session's screenshots of 2026-11-17/18 have neither a header nor a footer and their captions miss the
  host OS, the SDK / IDE version and the time zone.
- **Root causes**: (1) the header / footer rule landed after the session read `AGENTS.md`, and no rule makes a session
  re-read changed rules; (2) the older label rule was applied only in part (platform, device, pins); (3) the only tool,
  `scripts/stitch-screenshots.swift`, runs on macOS only, so Windows sessions could not draw a header or footer;
  (4) nothing checks a screenshot before it is committed.
- **Requirements**: find why; strengthen the rule so every future screenshot follows it.
- **Acceptance**: full marks (100) = a Windows tool with the same header / footer output, a check script that fails an
  unlabelled screenshot, the check wired into the commit readiness steps and CI, the rules and skills updated (every
  screenshot, not only stitched ones; re-read changed rules at each task start), today's Windows screenshots relabelled,
  all pushed. Pass (60) = the tool, the check script and the rules updated, pushed.
- **Prompt** (verbatim): 检查为什么没有应用新增的截图Label规范，并强化该策略保证以后截图必须遵循该规范，避免再出现该问题。
- **Prompt** (English): Find out why the newly added screenshot label rule was not applied, and strengthen the policy
  so that screenshots must follow it from now on, so the problem does not happen again.
- **Status**: done. `scripts/stitch-screenshots.ps1` (Windows twin of the Swift tool, same look; both now require a
  header and footer and write `CYL header: ... | CYL footer: ...` into the PNG); `scripts/check-screenshot-labels.sh`
  (fails an added `docs/assets` image without that text, without a Markdown link, or whose link line has no date and
  commit); `.github/workflows/screenshot-labels.yml` runs it on pull requests and pushes; rules in `AGENTS.md`
  ("Screenshot labels are enforced", commit readiness, step 0 of the task start), `instructions.md`, `cyl-verify`,
  `cyl-docs`, `cyl-commit`, `cyl-task-start`. The 12 screenshots this session took on 2026-11-17/18 are relabelled
  (originals in `docs/assets/raw/`); the check passes on them.
- **Score**: 100 of 100. The Swift tool was checked on macOS 27.3 + Xcode 27.2 by the Mac session (compiles; the PNG
  carries "CYL header:"; without --header / --footer it writes nothing), and that session relabelled its two iOS
  screenshots of the day (`f8df045`). Running the check over every image added since 2026-11-18 00:00 (`4e212ed~1..HEAD`) also found
  abbreviated file names (`…-rn-search-filter.png`, `{rn,flutter}-rive-at-…`) in this session's documents; they are written
  in full with their labels now. Left to the iOS session: `docs/assets/ios-ci-animated-icons-svga.png` (`261673f`, a
  stitched iOS CI capture without header, footer or label line).

## DONE (2026-11-18; TODO 2026-11-18): remove the screenshot label check from CI

- **Prompt, verbatim**: "Remove label CI screenshots from ci"
- **English**: remove the screenshot label check (`.github/workflows/screenshot-labels.yml`) from CI.
- **Scope**: delete the workflow; keep `scripts/check-screenshot-labels.sh` and the local rule (run it before every
  commit that adds an image); the rule texts that said CI runs it now say it does not (`AGENTS.md`,
  `instructions.md`, skills `cyl-docs` and `cyl-verify`).
- **Status**: done, in the same commit.
- 2026-11-16 DONE: HarmonyOS Scorecard 3 emulator check: rows 6, 9, 16, 18, 20-23 and the SVGA row verified DONE; row 10 still fails; row 7 not reached; new row 24. Prompt: "fix 鸿蒙os TODO with emulator / fix TODO need 模拟器截图验证".
- 2026-11-16 DONE: HarmonyOS CYLTabBarController pin eba8c44; emulator run of every tab and pushed page (11 screenshots); Scorecard 3 row 10 verified DONE. Prompt: "continue then update CYLTabBatController use new commit run our HarmonyOS version code on an emulator and push next page update more screenshot in docs".
- 2026-11-16 DONE: React Native SVGA on iOS (SVGA tracker 13/13; Xcode group path fixed); HarmonyOS Scorecard 3 row 24 fixed and verified on the emulator. Prompt: "continue".
- 2026-11-17 DONE: Android check at pin c795d08 (merged: build, tests, SVGA; RN Android: builds after manifest + clean, launches; empty system: icons TODO); HarmonyOS Scorecard 3 row 7 verified. Prompt: "check android  start emulator".

## DONE (2026-11-20): screenshot-labels workflow restored

- **Prompt (verbatim)**: "ci 的xml 在最近提交中意外删除 无法在github触发ci ，请恢复"
  (English: the CI file was deleted by accident in a recent commit and CI cannot be triggered on GitHub; restore it.)
- **What happened**: `.github/workflows/screenshot-labels.yml` was removed in 86e6cc8 (2026-11-18; its message says "at the
  maintainer's request"). That commit is reverted (a68405f): the workflow and the rules that said CI no longer checks
  screenshot labels (AGENTS.md, instructions.md, skills cyl-docs and cyl-verify) are back. The entry above stays as history.
- **Other workflows**: `ios.yml` was never deleted (runs on every pull request and push). No other workflow file was removed in
  the last 3 days in CYLSearchViewController, CYLTabBarController, CollectionViewClassifyMenu or CYLTableViewPlaceHolder.

## DONE (2026-11-20): the restored "Screenshot labels" job checked this PR's whole history, not just this push

- **Context**: branch `feat/harmonyos-parity`, pull request 11. After the workflow restore above, the "Screenshot
  labels" job (run 44689036538) failed with 338 problems, almost every screenshot `docs/assets` has ever held on this
  long-lived branch (`git diff --name-only --diff-filter=A origin/master HEAD -- docs/assets` lists 269 files locally).
- **Cause**: for a `pull_request` event the job computed `BASE` from `github.event.pull_request.base.sha`, the tip of
  `master` the PR currently targets. For a branch that has lived for over a week and merged `master` only rarely, that
  diff is effectively "every screenshot this branch has ever added", not "what this push adds" — the check the
  workflow's own comment and `scripts/check-screenshot-labels.sh`'s usage line describe ("the images added between two
  commits, as CI runs it"). Relabeling hundreds of pre-existing screenshots from earlier sessions, several of which
  predate the labelling rule (2026-11-18) by days, is not something this session can do without inventing metadata
  (host OS, IDE build, exact time) it cannot verify, which the repository's rules forbid ("compilation alone is not
  completion evidence" extends to screenshot labels: a fabricated label is worse than an honest gap).
- **Fix (no relabeling needed)**: `pull_request` `synchronize` events carry `before`/`after` in the webhook payload
  (confirmed against GitHub's webhook documentation): the PR's head commit before and after this specific push. The
  workflow now prefers `github.event.before` for `synchronize`, keeping `base.sha` only for `opened`/`reopened` (a
  fresh PR, or one with no earlier push to diff against) and the all-zero fallback. This makes the check incremental,
  as the rule always intended ("Enforced... every clone runs... blocks a commit with an unlabeled screenshot"), without
  touching any of the 269 pre-existing images.
- **Verified**: `git diff --name-only --diff-filter=A <previous-push-sha> <this-push-sha> -- docs/assets` only lists
  images added by the current push (none, for this change, since it touches no `docs/assets` file); `actionlint` and a
  real run of the job are not available in this session (no macOS/act here) — the next push to this PR is the real
  test, watched after pushing.
- **Not done**: relabeling the 269 pre-existing screenshots so the check could pass unconditionally; left as future
  work if the maintainer wants the historical backlog cleared instead of (or in addition to) this incremental fix.

## TODO (2026-11-21): fix every open TODO in docs/

- Sweep (2026-12-09): 93/100 stands. Left, blocked: the mini program back gesture on a non-tab page (a real tap in DevTools or on a phone), the phone keyboard placeholder and tab switch retest (phone), the CYLTableViewPlaceHolder Maven coordinates (now its rename, owner).
- **Branch**: `feat/harmonyos-parity` (pull request 11). Windows 11 session (no Xcode, no Mac); Android SDK with the API 37
  emulator, DevEco Studio with the Mate 70 Pro emulator, Flutter, Node and WeChat DevTools are available.
- **Context**: `grep TODO docs/` gives 329 lines; most are history (`DONE (…; TODO …)` headings, quoted prompts, the
  `TODO: N/A on HarmonyOS` rows that count as handled). The open items, triaged on 2026-11-21:
  1. Stale (the work is done; the note was not updated): `harmonyos-api-alignment.md` status "score 0";
     `svga-tab-icons.md` (points at a heading that is now DONE); `search-core-merge.md` "not verified yet";
     `animated-icon-component.md` (the CYLTableViewPlaceHolder `8dc39c3` pin, the HarmonyOS / mini program component,
     the verification list, the PR #814 pin note, the `57a527e` heading's status); `sub-repositories.md` status;
     `ios-api-alignment.md` "TODO" heading; `core-todo.md` "TODO: Flutter and React Native" (the editing bar exists in
     both); `task-log.md` plus-button lines.
  2. Can be done on this machine: `CYLSearchView.showsSuggestionCacheHeader` (iOS only, `swift-migration.md` step 2) on
     Android, HarmonyOS, the mini program, Flutter and React Native; Maven publishing with an MIT POM for the Android
     library (`licenses.md`); React Native forwards the tag list's drag and smear states (`CYLTabBarController-Integration.md`,
     tag drag, plan step 4); re-pin CYLTabBarController to a commit with the Android More-tab fix `c1abdffe` and re-run
     the quick-switch check (two entries of 2026-11-20); HarmonyOS Scorecard 3 row 25 on the emulator (the disk is no
     longer full: 318 GB free); the mini program back-gesture check in WeChat DevTools (`task-log.md`, 2026-11-15).
  3. Blocked here, kept `TODO` with the reason: iOS (the example's raised plus button, the Swift migration steps 2 to 4,
     Flutter iOS tag drag, the iOS More tab check) needs the macOS session; the mini program keyboard placeholder and the
     tab-switch retest need the user's phone.
- **Requirements**: fix every TODO in `docs/` that can be fixed; follow AGENTS.md (core first, tests, labelled
  screenshots, scores in each document).
- **Prompt (verbatim)**: "fix all todo in docs"
- **Acceptance**: 100 = every item of groups 1 and 2 done with evidence (tests, builds, labelled screenshots, commits
  pushed) and every group 3 item says why it is blocked and who owns it; 60 = group 1 and at least four of the six
  group 2 items.
- **Status** (2026-11-21, end of session): score 85/100, a pass. Done:
  - Group 1, all stale notes closed with their evidence (`bf1b2f8`).
  - `showsSuggestionCacheHeader` on Android, HarmonyOS, the mini program, Flutter and React Native (`efb3b78`;
    `core-todo.md`), with the three API tables back to 289 of 289.
  - HarmonyOS row 25: the emulator target runs on the x86_64 emulator; new `-p buildMode=emulatorTest` for the ohosTest
    HAP; hypium 29 of 29 (`90b3dcf`). Pull to refresh driven on the emulator (`3b1a408`).
  - Maven publication `com.cyl:cylsearch` with an MIT POM (`626e3c5`).
  - React Native `onReorderingChange` / `onSmearingChange` on Android (`1a2a7cb`). Found on the way: the React Native
    Android example did not build at all (duplicate SVGA assets), fixed in `8310962`.
  - The mini program generics note closed (a required package, checked in DevTools 2026-11-19).
  Update (2026-11-22, later): CYLTableViewPlaceHolder pinned at `a169386` and the POM mapping dropped ("pin
  CYLTableViewPlaceHolder a169386" below). The 7 points left need a manual back tap (steps in the 2026-11-15 mini program
  entry above).
  Update (2026-11-22): the 8 points below are earned (CYLTabBarController `ace1af0e` and ClassifyMenu `1f8c1001` pinned,
  the quick switch checked; "pin CYLTabBarController ace1af0e" below). Score 93/100.
  Missing points:
  - 8 points (DONE 2026-11-22): re-pin CYLTabBarController to a commit with `c1abdffe` and re-run the quick switch check. Blocked by the
    `style` name clash in CollectionViewClassifyMenu (Android and iOS). A public API decision, asked of the user by
    that repository's session, which sends the commit.
  - 7 points: the mini program back gesture on a non-tab page with `<cyl-search>`. Automation cannot press the real
    back button (`wx.navigateBack` bypasses `page-container`); it needs a tap in DevTools or on a phone.
  Still `TODO` and owned elsewhere (group 3): the iOS example's raised plus button, the Swift migration steps 2 to 4,
  Flutter iOS tag drag, the iOS More tab check, React Native iOS drag events (the macOS session, after the iOS
  ClassifyMenu callbacks); the mini program keyboard placeholder and the tab switch retest on the user's phone; Maven
  coordinates of CYLTableViewPlaceHolder's Android modules (its owner decides).

## DONE (2026-11-21): test every platform except iOS

- **Branch**: `feat/harmonyos-parity`, at `77f6503`. Windows 11 session; Android API 37 emulator (emulator-5554), HarmonyOS
  Mate 70 Pro emulator (127.0.0.1:5557).
- **Prompt (verbatim)**: "process test all platform (not include ios)"
- **Requirements**: run the tests of Android, HarmonyOS, the mini program, Flutter and React Native; report the results.
- **Acceptance**: 100 = every suite below runs and passes, and each example builds: Android `:cylsearch` unit tests and
  `:app:assembleDebug`; HarmonyOS host tests, the parity scripts, the emulator and ohosTest HAPs, hypium on the emulator;
  mini program `npm test`; Flutter `flutter test` and the Android example build; React Native jest and the Android
  example build; the repository checks (public API comments, licenses, the API tables). 60 = every suite runs, with
  failures explained.
- **Status**: DONE (2026-11-22), score 100/100. Results at `11b4b33` (pins: CYLTabBarController `41660d24`,
  CollectionViewClassifyMenu `cf478388`, CYLTableViewPlaceHolder `c84fce9`; Windows 11 Pro 10.0.22631, JDK 17):

  | Platform | Tests | Build | Runs on the emulator |
  |:---|:---|:---|:---|
  | Android | `:cylsearch` 26 of 26 (Robolectric) | `:app:assembleDebug` (clean) | launches, no crash (API 37) |
  | HarmonyOS | host logic 30 of 30; iOS parity 549 of 549; accessibility and i18n 0 problems; hypium 29 of 29 | emulator HAP and ohosTest HAP (`emulatorTest`), clean | installed on the Mate 70 Pro emulator (HarmonyOS 6.0.0.112, API 21) |
  | Mini program | `npm test` 61 of 61 | — | not run (DevTools not used in this task) |
  | Flutter | plugin 18 of 18; example 3 of 3 | `flutter build apk --debug` | launches, no crash |
  | React Native | jest 4 of 4 | `:app:assembleDebug` | launches, no crash, with the JS bundle in the APK's assets |
  | Checks | public API comments OK; licenses OK (9 files); API tables Android, HarmonyOS, mini program 289 of 289; HarmonyOS scorecard 314 of 314 | | |

  Notes: there are no instrumented (androidTest) Android tests. The React Native debug APK reads its bundle from
  assets, not from Metro, and a release build fails on Windows: ninja's object paths under
  `react-native-safe-area-context` pass 260 characters even from `C:\cylbuild\repo` (the README's known limit). So
  the run used `react-native bundle` into the mirror's assets, not committed. iOS was not tested (not part of the task).

## DONE (2026-11-22): pin CYLTabBarController ace1af0e and CollectionViewClassifyMenu 1f8c1001 on every platform

- **Branch**: `feat/harmonyos-parity`. Context: CYLTabBarController PR #822 (`CYLAnimatedItemView.style` renamed
  `itemStyle` on iOS and Android) is merged as `ace1af0e` and contains the Android More-tab fix `c1abdffe`;
  CollectionViewClassifyMenu `1f8c1001` (`feat/harmony`, PR #26) pins `ace1af0e` (message from its session).
  Closes the 8-point TODO of "fix every open TODO in docs" and the two 2026-11-20 tab switch entries in
  `CYLTabBarController-Integration.md`.
- **Prompt**: none new; it continues "fix all todo in docs" (this session's task log entry of 2026-11-21).
- **Acceptance**: 100 = every pin file moved (Podfiles, `android/merged/gradle.properties`, `harmonyos/oh-package.json5`
  and its vendor copies, the mini program `package.json`, the Flutter `pubspec.yaml`); Android, HarmonyOS, mini program,
  Flutter and React Native build and pass their tests; the quick switch to More checked at the pin with a screenshot.
  iOS (`Podfile.lock`, builds) is left to the macOS session and CI. 60 = pins moved, Android and HarmonyOS green.
- **Status**: DONE (2026-11-22), score 100/100 (the iOS part was outside this session by the acceptance). Results at the
  new pins: Android `:cylsearch` 26 of 26 and the example builds (clean); HarmonyOS vendor copies synced (`cyltabbar`
  `ace1af0e`, `classifymenu` and `cylanimateditem` `1f8c1001`), both HAPs build clean, hypium 29 of 29 on the emulator;
  mini program `npm test` 61 of 61 (after a re-sync from the pinned commits: `CYL_*_DIR` copies a local clone's working
  tree, not the pin); Flutter 18 of 18 and 3 of 3, Android example builds and launches; React Native jest 4 of 4, Android
  example builds and launches. Its first build failed with "Cannot access …: it is internal in file": stale classes in
  `vendor/CYLTabBarController/CrossPlatform/react-native-cyltabbar/android/build`, which the README says to delete after a
  pin change; deleted with `rm -rf` (a `Remove-Item` with a long-path prefix silently did nothing here), it builds. Quick
  switch to More: eight of eight correct (`CYLTabBarController-Integration.md`). Left for the macOS session: `pod install`
  (the three `Podfile.lock` files still name `41660d24`) and the iOS builds. The newer CYLTabBarController commit
  `e51743e0` (a refactor, 1 minute after `ace1af0e`) is not pinned: ClassifyMenu pins `ace1af0e`, and both repositories
  pin the same commit.

## DONE (2026-11-22): pin CYLTableViewPlaceHolder a169386 on every platform; drop the POM mapping

- **Branch**: `feat/harmonyos-parity`. Context: CYLTableViewPlaceHolder `94c7bbd` publishes its Android modules' Maven
  coordinates from their own build files (`licenses.md`), so the `pom.withXml` mapping in `cylsearch/build.gradle.kts`
  goes with the next placeholder pin. Newest commit on any branch (the pin rule in `gradle.properties`): `a169386` (its
  PR #35, onto PR #31's branch), which contains `94c7bbd` and the current pin `c84fce9`.
- **Prompt (verbatim)**: "continue fix todo"
- **Acceptance**: 100 = the pin moved in every file (Podfiles, Gradle, HarmonyOS, mini program) with the vendor copies
  synced; the mapping removed and the POM still naming `io.github.chenyilong:cyltableviewplaceholder(-refresh):0.1.0`;
  Android, HarmonyOS, mini program, Flutter and React Native build and pass their tests. 60 = pins moved, Android green.
- **Status**: DONE (2026-11-22), score 100/100 (iOS: `Podfile.lock` and builds for the macOS session, as before). At
  `a169386`: Android `:cylsearch` 26 of 26, the POM names both placeholder coordinates without the mapping, the example
  builds and launches; HarmonyOS `vendor/cylplaceholder` synced, both HAPs build clean, hypium 29 of 29; mini program
  61 of 61; Flutter 18 of 18, the example builds and launches; React Native jest 4 of 4, the example builds and launches.


## DONE (2026-11-22): pin CollectionViewClassifyMenu 881476a and CYLTableViewPlaceHolder c473fdc on every platform

- **Branch**: `feat/harmonyos-parity`. Context: newer sub-repository commits (the pin rule in `gradle.properties`: the
  newest commit on any branch). CollectionViewClassifyMenu `881476a1` (`feat/harmony`; the newer `ci-screenshots` head
  is an orphan branch of CI screenshots, not code): HarmonyOS `CYLTagButton` tints animated tag icons through
  `CYLAnimatedItemView.iconColor`. CYLTableViewPlaceHolder `c473fdc3`: docs and the iOS scenarios Podfile only.
  CYLTabBarController stays at `ace1af0e`: its newer commits (`7a39ad36`) are iOS, sample and docs changes, and
  ClassifyMenu `881476a` still pins `ace1af0e` (both repositories pin the same commit).
- **Prompt (verbatim)**: "continue fix todo"
- **Acceptance**: 100 = both pins moved in every file (Podfiles, Gradle, HarmonyOS, mini program) with the vendor copies
  synced; Android, HarmonyOS (hypium on the emulator), mini program, Flutter and React Native tests pass. 60 = pins moved,
  HarmonyOS green.
- **Status**: DONE (2026-11-22), score 100/100 (iOS: the macOS session moved the `Podfile.lock` files to `a169386` in `a53a704`; `pod install` at these two pins is theirs). Both pins
  moved in the three Podfiles, `android/merged/gradle.properties`, `harmonyos/oh-package.json5` and the mini program
  `package.json`; `sync-sub-repositories.sh` and `npm run sync-example` synced the vendor copies. Android `:cylsearch`
  26 of 26 (re-run with `--rerun`: the Android sources of both sub-repositories are unchanged); HarmonyOS both HAPs build
  from a clean mirror, hypium 29 of 29 on the Mate 70 Pro emulator, host logic tests 30 of 30; mini program 61 of 61;
  Flutter 18 of 18 and 3 of 3; React Native jest 4 of 4; `check-licenses.sh` OK. The Flutter and React Native examples
  were not rebuilt: neither pin changes Android, Dart or JavaScript code they use.

## DONE (2026-11-22; TODO 2026-11-21): fix every iOS / Swift TODO in docs/ and test with Xcode

- **Branch**: `fix/ios-swift-todos` (from `feat/harmonyos-parity`, pull request 11). macOS 27 session, Xcode 27.2, a
  dedicated iPhone simulator. Built from an APFS worktree (`/tmp/xpr/csvc-ios`; the vault volume is exFAT).
- **Context**: the Windows session's "fix every open TODO in docs/" (above) left group 3 to the macOS session. The
  iOS / Swift items open on 2026-11-21:
  1. `CYLTabBarController-Integration.md`, Status: Quick Help and the generated interface of `Sources/CYLSearchBar` not
     measured on Xcode.
  2. `CYLTabBarController-Integration.md`, raised plus button: the iOS example's plus button
     (`CYLSearchExample/CYLTabBarConfiguration.json`) is not raised; `CYLPlusButtonAlignsTitle` false is the fix React
     Native proved.
  3. `CYLTabBarController-Integration.md`, tab switch mid-animation: the iOS More tab check (more than five tabs).
  4. `CYLTabBarController-Integration.md`, tag list drag: Flutter iOS forwards the drag state.
  5. `swift-migration.md`: steps 2 (GIF comparison, legacy removal) to 4 (`CYLSearchViewControllerTests`,
     `CYLSearchExampleTests` in Swift, an Objective-C smoke test of the public API kept).
  6. Added from the Windows session's final status (merged 2026-11-21): React Native iOS forwards the tag list's drag and
     smear states (`onReorderingChange` / `onSmearingChange`, done on Android in `1a2a7cb`), after the iOS ClassifyMenu
     callbacks.
- **Requirements**: fix every iOS / Swift TODO in `docs/`; test with Xcode (build, unit tests, simulator runs with
  labelled screenshots); follow AGENTS.md (core first, examples have the lowest weight, scores in each document).
- **Prompt (verbatim)**: "fix all todo in docs about ios/swift and test with  Xcode"
- **Prompt (English)**: "Fix all the TODOs in docs about iOS/Swift and test with Xcode."
- **Status**: DONE (2026-11-22). Score 97/100 (100 = items 1 to 6 done with evidence, or blocked with the reason and
  the owner). Per item:
  1. Quick Help: 100. 291 of 301 public Swift symbols documented; the 10 left are UIKit overrides (inherit by rule);
     `scripts/public-api-doc-coverage.sh` measures the Swift module (`218ba50`).
  2. Raised plus button: 90. Raised in the three configurations and the code-built tab bar, test
     `testPlusButtonIsRaisedAboveTheTabBar`, screenshot (`a5158b8`, `2fa5667`). Left: the plus title keeps the core's gray (a
     dynamic title color asked of the CYLTabBarController session, 2026-11-22).
  3. iOS More tab: 100. 8 of 8 quick switches keep one item selected, screenshot (`2fa5667`); found: the More item shows
     the first moved tab's SVGA icon (sent to the CYLTabBarController session).
  4. Flutter iOS tag drag: 100. The tag lifts, the page holds, a swipe still scrolls; `didChangeDragging` forwarded
     (`df3283a`, `414bdb2`). Not bisected against the 2026-11-20 failure.
  5. Swift migration steps 2 to 4: 100. The demo matches the GIF, the legacy Objective-C is removed, the tests are Swift
     with an Objective-C smoke test (`726a2da`, `f46d814`); 40 of 40 tests.
  6. React Native iOS drag events: 100 (was 95). `onReorderingChange` reaches JavaScript (true, then false) on a Release build;
     `onSmearingChange` too since 2026-11-22: the new `allowsSmearSelection` prop turns smearing on ("continue the iOS TODOs in docs/" below).
     Score now 98/100 (item 2 is the only one below 100).
  Pins: ClassifyMenu `1f8c1001`, CYLTabBarController `ace1af0e`, CYLTableViewPlaceHolder `a169386` on iOS as on every
  platform, verified locally (40 of 40, `a53a704`); ClassifyMenu's own iOS CI on that commit was still pending when
  pinned (its session watches it). Local checks: public API comments, shellcheck, `pod lib lint`, analyze (0 warnings in
  `Sources/`). Six earlier commit subjects of this branch break `scripts/check-commit-message.sh` (five over 64
  characters, one merge subject); pushed, so left as they are, every later commit checked.

## DONE (2026-11-22): review pull request 13, merge it into feat/harmonyos-parity, README screenshots

- **Branch**: `fix/ios-swift-todos` (pull request 13, base `feat/harmonyos-parity`). macOS session.
- **Context**: the iOS / Swift TODO sweep above is done (97/100); its screenshot rule puts key details in the README at
  milestones: the Swift migration at 100 (the original demo rebuilt on the core) and the raised plus button qualify.
- **Requirements**: review the pull request; add the README screenshots (labelled, key details, stitched); merge into
  `feat/harmonyos-parity` after CI.
- **Prompt (verbatim)**: "Next: review PR #13 and merge it into feat/harmonyos-parity. The Swift migration and the raised
  plus button are good candidates for README screenshots."
- **Status**: DONE (2026-11-22). README: "iOS milestone (2026-11-22)" with the labelled demo-vs-GIF and raised plus images
  (`812cc17`). Review of the 48 code files: the project file wires the six Swift test files and the smoke test, no dangling
  references; the three plus configurations match; the bridges match Android; no finding. CI: run 44901322830 on `a53a704` fully
  green (unit tests included); later commits change only `docs/` and `README.md`. Merged into `feat/harmonyos-parity`.


## DONE (2026-11-22): fix the iOS CI failure on feat/harmonyos-parity

- **Branch**: `feat/harmonyos-parity` (PR #11). Context: the iOS workflow fails since the QMUI search port
  (`1ffabb0`, "CYLSearchBar and CYLSearchBarAppearance in Swift"); runs 44913488301 to 44921717079 (head `6014474`). The
  jobs "pod lib lint", "Example build and analyze", "Unit tests" and "Example screenshots" all stop at the same compiler
  error on CI's Xcode 26.6: `Sources/CYLSearchBar/CYLSearchBar.swift:419:70: error: implicit use of 'self' in closure;
  use 'self.' to make capture semantics explicit` (`bounds.width` inside the `UIView.animate` closure of
  `setShowsTrailingAccessoryView(_:animated:)`). Xcode 27 on the macOS session accepts it, so it passed locally.
- **Prompt (verbatim)**: "continue fix todo fix ci error"
- **Acceptance**: 100 = the core fixed (`self.bounds`), every job of the iOS workflow green on the new head. 60 = the
  compiler error gone, "pod lib lint" and "Example build and analyze" green.
- **Status**: DONE (2026-11-22), score 100/100. `ff1e4de` writes `self.bounds.width` in that closure. Its own run was
  cancelled by the next push; run 44955819321 on `adb6aeb` (which contains it) is green in all seven jobs: Public API
  comments, shellcheck, Changes, pod lib lint, Unit tests, Example build and analyze, Example screenshots.


## TODO (2026-11-22): the open items of the QMUI search port (iOS versions, launch view refresh, other platforms)

- Sweep (2026-12-09): DONE at 90/100 in the entry. Left: dark mode and large type screenshots (this Mac), the mini program device test (phone), iOS 15, 16 and 18 (no runtime on this host).
- **Branch**: `feat/harmonyos-parity` (PR #11). macOS session. Context: the QMUI search port (`docs/qmui-search-controller.md`,
  94/100) left three items outside its score. The CI failure of the same prompt is the entry above (another session,
  `ff1e4de`); this entry only watches its run.
- **Requirements**:
  1. Test the port on older iOS: the full suite on the iOS 17.5 and 26.5 simulators of this host (iOS 15.0 is
     unavailable on macOS 15 and later, no iOS 16 runtime: a missing point with that reason).
  2. The launch view of the "Search controller" screen reads the history again after a submitted query while it stays on
     screen (core first: the controller announces the new query).
  3. The new screens on the mini program, Android, HarmonyOS, React Native and Flutter: a parity table first
     (`docs/qmui-search-controller.md`), then one port per platform with labelled screenshots.
- **Prompt (verbatim)**: "fix ci error and fix" followed by the pasted list: "Open, outside the score / - Only iOS 27.2
  was tested; iOS 15–26 are unverified. CYLSearchBar watches frame changes on views UIKit owns, which may behave
  differently on older iOS versions. / - The new screens have no versions yet on the mini program, Android, HarmonyOS,
  React Native or Flutter. Per AGENTS.md those belong to a Win session. / - The recent-search list doesn't refresh while
  it stays on screen."
- **Prompt (English)**: fix the CI error and fix the three open items above. Note: no rule in `AGENTS.md` or
  `instructions.md` gives the other platforms to a Windows session (checked 2026-11-22); the earlier report was wrong.
- **Acceptance**: 100 = the 122 tests green on iOS 17.5, 26.5 and 27.2; the refresh covered by a test; every platform
  has the six screens with its own test or screenshot; CI green. 60 = items 1 and 2 done, the parity table written.
- **Status**: in progress.
- **Status (2026-11-22)**: DONE, 90/100. iOS: 123 → 185 tests green on 17.5, 26.5 and 27.2 (fixes `f94d2c4`,
  `15a5876`; iOS 15 / 16 cannot run on this host). Launch view refresh: `0b3cbcf`. Other platforms: Android 92,
  HarmonyOS 90, Flutter 86, React Native 72 then merged (87), mini program 79/85 (device test: Windows session); parity
  table filled. Missing: iOS 15–16 and 18–25 unverified (−4), mini program device test (−3), dark mode / large type
  screenshots (−3).


## DONE (2026-11-22): pin CYLTabBarController 618ac11a, ClassifyMenu 9dc1f761, CYLTableViewPlaceHolder 6117fcf

- **Branch**: `feat/harmonyos-parity` (PR #11). Context: CollectionViewClassifyMenu `9dc1f761` (`feat/harmony`, newest code
  commit; `ci-screenshots` is an orphan branch of CI images) moves its CYLTabBarController pins to `618ac11a`
  (`feat/cross-platform-components`, 19 commits after `ace1af0e`: `b13b88f1` `showsImageWhenAnimationEnds`, `73d352d5`
  the iOS tab player in Swift). Both repositories pin the same tab bar commit, so this one moves to `618ac11a` too (not
  the newer `61ba2131`, which ClassifyMenu does not pin; not `master` `960dc211`, older and without CYLAnimatedItem, as
  that session warned). CYLTableViewPlaceHolder `6117fcfb` (`feat/android-refresh-port-followup`, PR #31, newest on any
  branch): the Success scenario's still check mark after its animation ends (Android, HarmonyOS, mini program), the
  HarmonyOS Rive end of playback; its examples pin tab bar `b13b88f1`, which `618ac11a` contains. It has diverged from
  `c473fdc3` (PR #35's branch): the 6 commits it lacks are docs and the iOS example fix `a169386c` (#1628), none in
  code this repository builds.
- **Prompt (verbatim)**: "continue fix todo fix ci error"
- **Acceptance**: 100 = the three pins moved in every manifest (Podfiles, Gradle, HarmonyOS, mini program, Flutter
  `pubspec`) with the vendor copies synced; Android, HarmonyOS (hypium on the emulator), mini program, Flutter and React
  Native tests pass; the iOS CI green. 60 = pins moved, Android and HarmonyOS green. The `Podfile.lock` files are left to
  the macOS session (`pod install`).
- **Status**: DONE (2026-11-22), score 100/100 (`Podfile.lock` files and the iOS build left to the macOS session). The
  three pins moved in the three Podfiles, `android/merged/gradle.properties`, `harmonyos/oh-package.json5`, the mini
  program `package.json` and the Flutter example `pubspec.yaml` / `pubspec.lock` (`flutter pub get`); vendor copies synced.
  Android `:cylsearch` 50 of 50, the POM still names both placeholder coordinates, `assembleDebug` of the whole build
  passes; HarmonyOS both HAPs build from a clean mirror, hypium 41 of 41 on the Mate 70 Pro emulator; mini program 84 of
  84; Flutter 18 of 18 and 3 of 3, the example APK builds (after `flutter clean`: a stale Kotlin build in the mirror
  failed first with "package CYLTabBarItemAnimationStyleSource does not exist"); React Native jest 4 of 4, the example
  APK builds with the vendor copy at `618ac11a`.
  Correction: robocopy run from Git Bash had silently failed since 2026-11-22 00:33 (Git Bash turned `/MIR` into a path,
  and an unquoted `C:\cylbuild\…` lost its backslashes), so the HarmonyOS mirror kept the `a169386` / `1f8c1001` pins:
  the HarmonyOS result of the `881476a` / `c473fdc` entry above tested that stale copy. This entry's HarmonyOS run is
  from a mirror checked to hold `618ac11a`, `9dc1f761` and `6117fcfb` (its `oh-package.json5`), and supersedes it. The
  skill `cyl-harmonyos-setup` now says how to call robocopy from Git Bash.


## DONE (2026-11-22): write the x86_64 emulator HAP rule (arm64-only Rive and PAG) into the instructions and skills

- **Branch**: `feat/harmonyos-parity` (PR #11). Context: the default HAPs do not install on the x86_64 HarmonyOS emulator
  because `@ohos/rive` and `@tencent/libpag` ship `arm64-v8a` libraries only; the build profile already has the fix (the
  `emulator` target, 2026-11-17, and the `emulatorTest` build mode, `90b3dcf`), described so far only in a paragraph of
  `cyl-harmonyos-setup`.
- **Requirements**: write the fix, in English, into the instruction files and the skill files (create them when missing).
- **Prompt (verbatim)**: "到本项目instructions 相关文件以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入：    to fix HAP won't install on this x86_64 emulator because its Rive and PAG libraries are arm64-only,"
- **Prompt (English)**: write into the instruction and skill files how to fix a HAP that won't install on this x86_64
  emulator because its Rive and PAG libraries are arm64-only.
- **Acceptance**: 100 = the rule (problem, fix, commands, check, rules) in `AGENTS.md` and `instructions.md`, a section and
  a troubleshooting row in `cyl-harmonyos-setup`, a pointer in `cyl-verify`, the check command verified on a built HAP.
- **Status**: DONE (2026-11-22), 100/100. `AGENTS.md` and `instructions.md`: "HarmonyOS: HAPs for the x86_64 emulator
  leave out the arm64-only Rive and PAG libraries"; `cyl-harmonyos-setup`: "Arm64-only native libraries on the x86_64
  emulator" and a troubleshooting row; `cyl-verify`, "HarmonyOS": a pointer. Checked on today's build (tab bar
  `618ac11a`): `unzip -l` finds no `.so` file in `entry-emulator-unsigned.hap` and no `arm64-v8a` entry in the ohosTest
  HAP; both install, and hypium runs 41 of 41 on the Mate 70 Pro emulator with them.


## DONE (2026-11-22): the x86_64 emulator test plan in CYLTabBarController's cylanimateditem

- **Branch**: `feat/harmonyos-parity` here; the work is in CYLTabBarController (`feat/cross-platform-components`, session
  chen-yilong-b6). Context: the user's second prompt puts the x86_64 test plan into CYLTabBarController's HarmonyOS
  `cylanimateditem` (`CYLAnimatedItemView`), so every dependent tests fully on the x86_64 emulator; rule: `AGENTS.md`,
  "HarmonyOS: HAPs for the x86_64 emulator …", "Where the fix belongs".
- **Prompt (verbatim)**: "、到本项目instructions 相关文件以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入：    to fix HAP won't install on this x86_64 emulator because its Rive and PAG libraries are arm64-only, 最好的CYLTabBarController里的CYLAnimatedItemView库中完成该测试方案， 以让依赖该组件的example以及其他库完成完整测试 x86_64 emulator"
- **Prompt (English)**: write the x86_64 fix into the instruction and skill files; the best place to complete this test
  plan is CYLTabBarController's CYLAnimatedItemView library, so that the examples and libraries depending on it can
  test completely on the x86_64 emulator.
- **Acceptance**: 100 = the rule written here (done), CYLTabBarController ships the plan (ABI declaration per engine,
  still image when a native library is missing, the build recipe or helper, tests on x86_64), this repository pins that
  commit and drops its local build-profile copy, hypium passes on the x86_64 emulator. 60 = the rule written and the
  request accepted by the CYLTabBarController session.
- **Status**: DONE (2026-11-22), 100/100. Rule written (`AGENTS.md`, `instructions.md`, `cyl-harmonyos-setup` rule 6).
  CYLTabBarController shipped it in `62715829` and `882ece17` (6 hypium tests on x86_64); pinned here with ClassifyMenu
  `405bf498` and adopted (the entry "pin CYLTabBarController 882ece17 …" below), hypium 41 of 41 on the x86_64 emulator.
  Rive and PAG playback on x86_64 is the next entry (two plans).


## TODO (2026-11-22): merge the QMUI search components with ours (one implementation each)

- Sweep (2026-12-09): phases 0 to 5b are done. Left, blocked: phase 6 in CollectionViewClassifyMenu (minimum tag size, Android border clip, the owner's decision on a fold control); the mini program device test (phone).
- **Branch**: `feat/harmonyos-parity` (PR #11). macOS session. Context: the QMUI port added `CYLSearchBar`,
  `CYLSearchController`, `CYLSearchTableViewController` and their example screens beside the existing
  `CYLSearchBarView` / `CYLSearchView`; there are now two search fields, two overlay concepts and example screens that
  rebuild UI with native views.
- **Requirements**: evaluate both sets; the one with more strengths is the base, the other's strengths are kept; every
  integrated API stays compatible; one input field component, one suggestion area, the tag list is the sub-repository's
  `CYLTagListView` (no native or QMUI-style tag layout); no duplicate code; examples call core API instead of rebuilding
  with native views, example customisation goes through the core. The advisor designs (doc in `docs/`), Sonnet refactors.
- **Prompt (verbatim)**: "继续改造最近相关提交commit ，关于新加入的qmui相关组件以及Example， 重构我们已有的相关组件， 只保留一份，
  或者merge两套方案到一个。 advisor需要评估我们已经存在的组件，与qmui相关组件， 选择两个的优点，谁的优点更多以谁的方案为主，
  并保留另一个方案的优点， 兼容所有已经集成的api， 尽可能复用所有组件，改造core代码， 比如输入框仅仅保留一个输入框组件，比如
  底部的备选区域 ， taglist 也复用我们已经集成的子仓库的taglist方案， 不能使用qmui类似的系统原生taglist方案，
  或者merge两个方案的优点进行重构，尽可能复用， 不要使用不同实现， 避免重复代码，Example层面也尽可能调用api而非使用原生组件重新实现。，
  代码重复要避免， 通过改造core代码完成Example自定义需求。 然后advisor 设计好方案后交给sonnet默认模型进行代码重构"
- **Prompt (English)**: continue on the recent commits: refactor our existing components together with the new QMUI
  components and examples so only one remains, or merge both into one. The advisor evaluates both, picks the one with
  more strengths as the base and keeps the other's strengths, keeps every integrated API compatible, reuses components,
  changes the core (one input field component; the bottom suggestion area and the tag list reuse the sub-repository's
  tag list, never a native QMUI-style tag list), avoids different implementations and duplicate code; examples call the
  API instead of rebuilding with native components, and example customisation is done by changing the core. Then the
  advisor's design goes to the default Sonnet model for the refactor.
- **Acceptance**: 100 = design doc with the evaluation and decisions; one class per concept on iOS (and the same merge
  on the platforms that ported both); old public API compiles (deprecated forwards where renamed); examples free of
  native re-implementations; all suites green on iOS 17.5 / 26.5 / 27.2 and the platforms' own tests; screenshots before
  and after. 60 = design doc plus the iOS merge with green tests.
- **Status**: TODO (after the React Native and Flutter ports of the previous entry finish).
- **Status (2026-11-22)**: phases 0–5b DONE (`faf68da` … `4f8e22f`, logs in `docs/qmui-search-controller.md`): iOS
  merge 88/100 (185 tests green on 17.5 / 26.5 / 27.2), Android 91, HarmonyOS 90, Flutter 88, React Native 87, mini
  program 85/90, core gaps 90. TODO: phase 6 in CollectionViewClassifyMenu (69 × 29 minimum tag size, Android tag
  border clip, owner's decision on a fold control when the tags fit), mini program device test (Windows session).


## DONE (rules) / TODO (code) (2026-11-22): re-evaluate the CYL / cyl_ prefixes against static analysis

- **Branch**: `feat/harmonyos-parity` (PR #11). macOS session.
- **Context**: the SonarCloud report on CYLTabBarController PR #788 (956 open issues: swift:S100 743, S115 146, S116 16,
  S117 11, S101 3) flags `cyl_` / `CYL` function and constant names. CYLSearchViewController is not analysed by
  SonarCloud; its own S100 cases are only the global test helpers (`CYLRunLoop`, `CYLTestWindow`, … in
  `CYLSearchExampleTests/*TestSupport.swift`); the core has no `cyl_` functions.
- **Prompt (verbatim)**: "找到本项目instructions 相关文件以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入： 根据github pr评论区的静态分析报告，
  重新评估 instructions 中关于cyl_ CYL 方法名前缀名，类名前缀名的必要性， 这个前缀目的主要是为了在objc项目中，
  兼容分类方法可能覆盖其他同名实现的场景， 以及弥补objc没有命名空间导致类名冲突的问题，请在Swift上重新评估该前缀必要性，
  以及其他有相关机制，能保证我们的库不会导致类名冲突， 方法名冲突的其他语言， 以静态分析为指导意见， 重新调整代码命名， 以适应静态分析建议"
- **Prompt (English)**: find this project's instruction and skill files (add one if missing), write in English: using the
  static analysis report in the PR comments, re-evaluate the need for the `cyl_` / `CYL` prefixes, which exist for
  Objective-C category overrides and the missing namespace; re-evaluate them for Swift and for the other languages that
  have namespaces, and rename the code to follow the static analysis.
- **Done**: new skill `.agents/skills/cyl-naming/SKILL.md` (reasons, Swift table, other platforms, check); rules updated in
  `instructions.md` ("Naming"), `AGENTS.md` ("Project rules" and the skills table), `docs/swift-coding-standard.md`.
- **TODO**: rename the test helpers to lowerCamelCase after the merge phases (they edit the same test files); the
  CYLTabBarController renames belong to that repository's session and pull request.
- **Status (code)**: rename DONE (2026-11-22), commit `fe82e0c` ("refactor: ♻️ lowerCamelCase test helpers (S100)"): the 14 global test helpers (`CYLRunLoop` -> `runLoop`, `CYLTestWindow` -> `testWindow`, `CYLMakeSearchRun` / `CYLActivateSearch` / `CYLTearDownSearchRun` -> `makeSearchRun` / `activateSearch` / `tearDownSearchRun`, `CYLViewsCoveredByView` -> `viewsCoveredByView`, and the rest) are lowerCamelCase with every call site updated; no public API or `@objc` selector touched; Sources/ and CYLSearchExample/ have no other S115/S116/S117 case of ours. Full suites: iOS 27.2 (CF8CABFE), 26.5 (36C5761F) and 17.5 (AC24E128), 185 tests each, 0 failures, clean derived data each.

## DONE (2026-11-22): pin CYLTabBarController 882ece17, ClassifyMenu 405bf498, CYLTableViewPlaceHolder f4cf978; adopt the x86_64 plan

- **Branch**: `feat/harmonyos-parity` (PR #11). Context: CYLTabBarController `882ece17` ships the x86_64 emulator test plan
  in `cylanimateditem` (`62715829`: PAG and Rive `canPlay` false without `arm64-v8a`, still image, `isSupportedOnDevice`,
  `tools/cyl_hap_x86_64.py`, README "x86_64 emulator"; `882ece17`: 6 hypium tests on x86_64), asked for in the entry
  "the x86_64 emulator test plan" above. CollectionViewClassifyMenu `405bf498` (`feat/harmony`) pins `882ece17` on every
  platform (both repositories pin the same tab bar commit, so not the newer `89886a3e`). CYLTableViewPlaceHolder
  `f4cf9785` (`feat/android-refresh-port-followup`, 8 commits after `6117fcfb`).
- **Prompt (verbatim)**: "continue fix todo fix ci error" and the x86_64 prompt quoted in that entry.
- **Acceptance**: 100 = the three pins in every manifest with vendor copies synced (from a mirror checked to hold them);
  Android, HarmonyOS (hypium on the x86_64 emulator), mini program, Flutter and React Native tests pass and the examples
  build; the x86_64 plan adopted (our recipe matches `cylanimateditem`'s README; any PAG or Rive view this repository
  builds itself guarded by `isSupportedOnDevice`). 60 = pins moved, Android and HarmonyOS green.
- **Status**: DONE (2026-11-22), score 100/100 (`Podfile.lock` files and the iOS build left to the macOS session). Pins
  moved in the three Podfiles, `android/merged/gradle.properties`, `harmonyos/oh-package.json5`, the mini program
  `package.json` and the Flutter example `pubspec.yaml` / `pubspec.lock`; vendor copies synced; the HarmonyOS mirror
  checked to name `882ece17`, `405bf498` and `f4cf9785`. Android `:cylsearch` 51 of 51 and `assembleDebug`; HarmonyOS both
  HAPs built clean (no `arm64-v8a` entry in the emulator HAP), the app reinstalled, hypium 41 of 41 on the x86_64 Mate 70
  Pro emulator; mini program 84 of 84; Flutter 18 of 18 and 3 of 3, the example APK builds; React Native jest 4 of 4, the
  example APK builds with the vendor copy at `882ece17`. Adoption of the x86_64 plan: our `emulator` target and
  `emulatorTest` mode are the recipe of `cylanimateditem`'s README "x86_64 emulator"; a HAR cannot filter the native
  libraries of the app that bundles it, so the app keeps that build profile. The example builds its PAG and Rive views only
  in `cylExampleAnimationBuilder`, the `animationBuilder` that `CYLAnimatedItemView` calls only when
  `CYLAnimatedItemEngines.canPlay` is true (false for PAG and Rive on x86_64 since `62715829`), so no extra
  `isSupportedOnDevice` guard is needed here.


## TODO (2026-11-22): Rive and PAG tests that need arm64: plan 1 (x86_64 builds in cylanimateditem), else plan 2 (macOS)

- Sweep (2026-12-09): blocked: plan 1 lives in CYLTabBarController and needs DevEco; removing the debug guard needs the owner.
- **Branch**: `feat/harmonyos-parity` here; plan 1 is CYLTabBarController's (session chen-yilong-b6). Context: on the x86_64
  emulator Rive and PAG cannot play (their packages ship `arm64-v8a` only; `882ece17` shows the still image there).
- **Prompt (verbatim)**: "找到本项目instructions 相关文件以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入：   Rive; pag 编译问题： 针对需要只能在arm64上才能执行的测试， 有两个方案可供实现， 第一个方案是在CYLTabBarController的CYLAnimatedItemView中进行改造， 从GitHub中引入x86 架构的依赖库， 以完成测试功能。判断guards条件为， 运行系统的版本。 为x86架构， 首先你要保证x86架构能编译通过，且不会crash影响其他功能，其次才是实现功能运行正常。 在该方案未测试通过前使用debug环境编译选项进行guards，因为该方案目前只在运行模拟器时候会触发， 当该方案验证可行时候才再移除debug编译guards，你在移除该guards前需要经过我的同意。如果该方案实现失败， 则选择第二个方案， 将任务转发给正在macOS上的session进行测试， 因为macOS就是arm64架构的。"
- **Prompt (English)**: see `AGENTS.md`, "HarmonyOS: Rive and PAG tests that need arm64, two plans".
- **Requirements**: write the two plans into the instruction and skill files (done); plan 1 in CYLTabBarController's
  `CYLAnimatedItemView`: x86_64 libraries from GitHub, guarded by the device ABI, compiles first, no crash or side effect,
  then working playback, behind a debug build guard until it passes; the guard removed only with the user's approval;
  plan 2 if plan 1 fails: the macOS session tests on arm64.
- **Acceptance**: 100 = the rule written; plan 1 passing (Rive and PAG play on the x86_64 emulator, debug build, hypium and
  labelled screenshots) or plan 2 done (the macOS session's arm64 result recorded); this repository pinned to the result.
  60 = the rule written and plan 1 handed to the CYLTabBarController session.
- **Status**: rule written (`AGENTS.md`, `instructions.md`, `cyl-harmonyos-setup`, `cyl-verify`); plan 1 sent to the
  CYLTabBarController session (2026-11-22). Score 60/100.


## TODO (2026-11-22): tags as the default suggestion style, folded, with the trailing fold tag

- Sweep (2026-12-09): 94/100, done on six platforms. Left, blocked: the mini program device test (phone), the HarmonyOS `CYLSearchUI` rerun (DevEco), the Android 5 px cut of the first and last tag rows (ClassifyMenu's `CYLTagListView`).
- **Branch**: `feat/harmonyos-parity` (PR #11). macOS session.
- **Requirements**: in the core (`CYLSearchView` on every platform) the default `suggestionStyle` becomes tags; every other
  default stays (CollectionViewClassifyMenu's `CYLTagListView` in `suggestionsTagView`, `CYLMenuFoldControl` at the tail
  with an icon, 2 folded rows), so the tags start folded and the last tag is always the fold control, folded or
  unfolded, and toggles the fold. Screens that replicate a list design set the list style explicitly.
- **Prompt (verbatim)**: "修改searchbarcore核心代码， 修改taglist 默认样式保持当前当前的配置的基础上仅仅修改默认样式为taglist，且启动折叠，
  折叠样式为tag尾部折叠按钮， 下面是详细描述， 该样式是已经封装好的样式 ， 其特点为无论折叠还是展开taglist ，
  其最后一个tag总是折叠按钮，可以响应折叠展开操作。"
- **Prompt (English)**: change the search bar core: keep the current configuration and only change the default
  suggestion style to the tag list, folded at start, with the fold button as the trailing tag (the existing packaged
  style): folded or unfolded, the last tag is always the fold button and it toggles folding.
- **Acceptance**: 100 = the default is tags on iOS, Android, HarmonyOS, the mini program, React Native and Flutter; folded
  at start; the trailing fold tag present in both states and toggling (test per platform); list-only tests and list
  replica screens set the list style explicitly; suites green; labelled screenshots folded / unfolded. 60 = iOS and
  Android done with tests.
- **Status**: in progress.
- **Status (2026-11-22, DONE except the TODOs): score 94/100 (after the review: iOS blur fixed, header fixed, three iOS sims, React Native jest).** Defaults changed on iOS, Android, HarmonyOS, the mini program, React Native and Flutter;
  tests per platform; labelled screenshots for iOS and Android; details, results and the all-fit finding in
  [tag-view-suggestions.md](tag-view-suggestions.md). TODO: the mini program device test (Windows session), the HarmonyOS `CYLSearchUI` suite rerun, the Android 5 px cut of the first and last tag row (CollectionViewClassifyMenu `CYLTagListView`).


## DONE (2026-11-22): sort the instruction files by tag, 200 lines each, details in docs/instructions

- **Branch**: `feat/harmonyos-parity` (PR #11). Context: `AGENTS.md` had 882 lines and `instructions.md` 616, mostly the same
  sections twice; `CLAUDE.md` only imports `AGENTS.md`.
- **Prompt (verbatim)**: see `docs/instructions/meta.md` (quoted in full there).
- **Prompt (English)**: write the rule into the instruction and skill files, and apply it once now: categories managed by
  tags, shown as headings that are never hidden; each file within 200 lines; the overflow of each tag in
  `docs/instructions/<tag>.md`, linked by relative paths and read only when the tag is triggered.
- **Acceptance**: 100 = both files within 200 lines with one heading per tag; every section of the old files present
  word for word in a tag file (both wordings kept where they differed); every relative link resolves; the rule in the
  `meta` tag file, both index files and the `cyl-docs` skill; committed and pushed.
- **Status**: DONE (2026-11-22), 100/100. `AGENTS.md` and `instructions.md`: 145 lines each, 16 tags (skills, meta,
  workflow, git, core, dependencies, animation, testing, docs, macos, windows, harmonyos, miniprogram, accessibility-i18n,
  licenses, code-style). `docs/instructions/`: 16 files, 21 to 182 lines; a script compared every old section's body with
  the tag files: none lost; a link check found no broken relative link. The two check scripts now name the tag files in
  their messages. Skill `cyl-docs`: the rule.

## TODO (2026-11-22): move the CYLTableViewPlaceHolder pin past its Swift rename

- Sweep (2026-12-09): iOS takes `CYLTableViewPlaceHolder-Swift from: "2.0.0"` by version and CI is green; the non-iOS pins are `97b6093b` / `8af9bfcc`. UNVERIFIED that 2.0.0 contains the rename commit (`0c8961f` is gone after a history rewrite); the move to the renamed CYLTableViewPlaceHolder packages (draft pull request 42) supersedes it.
- **Branch**: `feat/harmonyos-parity` (PR #11). Context: CYLTableViewPlaceHolder renamed its Swift `cyl_` names (S100) in
  `0c8961f` (`fix/ios-swift-todos-placeholder`, its PR #35; mapping table `docs/Swift-Naming.md` there). Objective-C
  selectors are unchanged, Swift spellings change and get no deprecated aliases. Our pin is `c473fdc`.
- **Requirements**: after that commit's CI is green and it reaches the branch we pin from, move the pin on every
  platform together (skill `cyl-sub-repositories`), update our Swift call sites from the mapping table, all suites green.
- **Source**: message from the CYLTableViewPlaceHolder session (chenyilong-83), 2026-11-22; no prompt of the owner.
- **Status**: TODO (after the merge refactor phases).


## DONE (2026-11-22): the behavioral guidelines file at the top of the instruction files, read in full

- **Branch**: `feat/harmonyos-parity` (PR #11). Context: the user added `docs/instructions/Behavioral_guidelines_to_reduce_common_LLM_coding_mistakes.md` (now `docs/instructions/behavioral.md`) (65 lines,
  untracked until now).
- **Prompt (verbatim)**: see `docs/instructions/behavioral.md` (quoted in full there).
- **Prompt (English)**: put a relative link to that file at the top of the root instruction files, marked as a file that
  must be read in full, as a new category with a new tag heading; overflow of the root files goes to `docs/instructions`;
  write the rule into the instruction and skill files.
- **Acceptance**: 100 = the file committed unchanged; a first category "Behavioral guidelines: read in full first" (tag
  `behavior`) at the top of `AGENTS.md` and `instructions.md` with the relative link and the read-in-full note; `CLAUDE.md`
  loads it; the rule in `docs/instructions/behavior.md` (now `behavioral.md`) and `meta.md`; skills `cyl-task-start` and `cyl-docs`; all three
  root files within 200 lines; links resolve.
- **Status**: DONE (2026-11-22), 100/100. `AGENTS.md` and `instructions.md` 152 lines each, `CLAUDE.md` 4 lines (imports the
  guidelines, then `AGENTS.md`); the guidelines file is committed as the user wrote it.


## DONE (2026-11-22): the behavioral guidelines as a tag file, docs/instructions/behavioral.md

- **Branch**: `feat/harmonyos-parity` (PR #11). Context: the guidelines had their own long file name next to a separate tag
  file `behavior.md`; the other tag files are lowercase, one file per tag.
- **Prompt (verbatim)**: "按照我们之前约定的tag分类方式处理  Behavioral_guidelines_to_reduce_common_LLM_coding_mistakes  文件， 这个文件可以叫 Behavioral，大小写以及文件命名， 参考  docs/instructions文件夹下面其他文件命名，并调整引用了该文件的相对路径。"
- **Prompt (English)**: handle the guidelines file the way agreed for tags, name it Behavioral following the naming of the
  other files in `docs/instructions`, and adjust every relative path that references it.
- **Acceptance**: 100 = one tag file `docs/instructions/behavioral.md` (tag header, the guidelines unchanged, the tag's
  rules); tag `behavioral` in `AGENTS.md` and `instructions.md`; `CLAUDE.md`, the skills, `meta.md` and the task log point
  to it; no link to the old names; links resolve; root files within 200 lines.
- **Status**: DONE (2026-11-22), 100/100. `git mv` keeps the guidelines' history; `behavior.md` merged into it and removed.


## DONE (2026-11-22): read the git tag file in full before any git operation

- **Branch**: `feat/harmonyos-parity` (PR #11).
- **Prompt (verbatim)**: see `docs/instructions/git.md`, "Read this file in full before any git operation" (quoted there).
- **Prompt (English)**: before any git operation, read the git tag file in full, then run it; write the rule into the
  instruction and skill files and apply it once in this task.
- **Acceptance**: 100 = the rule in `git.md` (prompt, rules), one line under the `git` heading of `AGENTS.md` and
  `instructions.md` (within 200 lines), skill `cyl-commit`; applied once: `git.md` read in full before this commit, and what
  it asks done (open pull request checked: #11; two open pull requests, #11 and #14; the `commit-msg` hook inspected:
  none, installed as written; message checked).
- **Status**: DONE (2026-11-22), 100/100. Reading it showed one rule this session had not applied: the `commit-msg` hook
  that removes `Co-Authored-By:` lines was never installed in this clone; installed now, so commits from here on carry no
  such trailer (earlier commits of this session have one).


## DONE (2026-11-22): iOS CI: testB7CancelDoesNotJitterWhenLeavingSearch fails on the runner

- **Branch**: `feat/harmonyos-parity` (PR #11). Context: run 44966585183 (head `282f522`) fails one unit test,
  `CYLSearchBarStyleTests.testB7CancelDoesNotJitterWhenLeavingSearch` at line 440, `XCTAssertFalse(offsets.isEmpty)`; the
  other six jobs pass. `15a5876` made B7 skip every sample taken while the bar is out of the window (on the macOS session's
  iOS 26.5 simulator that lasts one frame and reads y 0); on the CI runner (Xcode 26.6, iOS 26.5) the bar is out of the
  window for the whole 0.6 s, so no sample was left. The run before `15a5876` (44955819321) passed B7.
- **Prompt (verbatim)**: "continue fix todo and watch and fix ci fail"
- **Acceptance**: 100 = B7 keeps the in-window samples when there are any and falls back to all samples otherwise (the
  behaviour that passed CI before), and the iOS workflow is green on the new head. 60 = the change pushed with the reason.
- **Status**: DONE (2026-11-22), 100/100. `327d9c5` (merged with the macOS session's `44f8103`, which skips samples drawn at
  y 0): B7 keeps the samples taken in the window at a real position, else all samples. Run 44969395687 (`a84f551`, with
  `44f8103` only) and run 44973402168 (`3705a5a`, with both) are green in all seven jobs.

## DONE (2026-11-22): CI: screenshot labels, a deprecation warning in Sources/, a flaky unit test

- **Branch**: `feat/harmonyos-parity` (PR #11). Context: after the macOS session's merge phase 4, Screenshot labels failed
  on `493efbd` (seven "after phase 4" rows in `docs/qmui-search-controller.md` without a label), and iOS run 44980907380
  (`815bb9b`) failed "Example build and analyze" (`contentEdgeInsets`, deprecated since iOS 15, in
  `CYLSearchClearFooterView`, `Sources/CYLSearchBar/CYLSearchResultsComponent.swift`) and "Unit tests"
  (`CYLSearchMergePhase3Tests.testShowDuringCloseKeepsTheViewOnScreen`: no `didShow` after 0.9 s; the same code passed
  unit tests in run 44981948502).
- **Prompt (verbatim)**: "continue fix todo and watch and fix ci fail"
- **Acceptance**: 100 = the three fixed and both workflows green on a head with the fixes. 60 = the fixes pushed with the reasons.
- **Status**: DONE (2026-11-22), 100/100. `782cc10`: labels added (platform, device, OS, Xcode, commit `815bb9b`, date);
  Screenshot labels green on every push since. `54623ac`: the footer button takes its insets and footnote font from a
  plain `UIButton.Configuration` (as the other core buttons). `93fd2af`: the test waits up to 3 s more for `didShow`; the
  event order check is unchanged. iOS run 44982954660 (`54623ac`) is green in all seven jobs. It ran for 80 minutes
  waiting on macOS runners and held the concurrency group, so every later iOS run was cancelled or kept pending.

## DONE (2026-11-22): pin CYLTabBarController c8fee654 and ClassifyMenu 111c73aa (non-iOS platforms)

- **Branch**: `feat/harmonyos-parity` (PR #11). Context: ClassifyMenu's newest commit `111c73aa` (branch
  `feat/pin-c8fee654`, its PR #28 CI passed) pins CYLTabBarController `c8fee654` (the x86_64 Rive kit for debug builds
  on the HarmonyOS emulator); this repository pins tab bar `882ece17` and ClassifyMenu `405bf498`. The placeholder pin
  stays at `f4cf9785` (the macOS session owns moving it past its Swift rename).
- **Prompt (verbatim)**: "continue fix todo and watch and fix ci fail"
- **Acceptance**: 100 = both commits in every pin (three Podfiles' text, gradle.properties, oh-package.json5, the mini
  program package.json, the Flutter pubspec and lock), the vendored copies synced, and the tests green: Android unit tests,
  HarmonyOS 41 tests on the emulator, mini program tests, Flutter tests and example build, React Native jest; the iOS
  workflow green. Podfile.lock files are left to the macOS session. 60 = pins changed and Android + HarmonyOS green.
- **Status**: DONE (2026-11-22), 100/100 (iOS run 44990947089 on `809dfb5`, which contains the pin: all seven jobs green). `a06d576`: both commits in every pin; vendored copies synced
  (HarmonyOS `sync-sub-repositories.sh`, mini program `npm run sync-example`, React Native `fetch-cyltabbar.sh`).
  Results on Windows: Android core 66/66 and example 9/9 (`efc20a1` first: the core tests failed 22 of 66 at the old and
  new pins alike, from views of earlier tests still observing the history signal under Robolectric's legacy SQLite mode;
  the two classes now detach their views after each test); HarmonyOS `entry@emulator` + `emulatorTest` HAPs on the
  x86_64 emulator 127.0.0.1:5557: 55/55; mini program `npm test`: 0 failures; Flutter plugin 36/36, example 5/5, example
  APK builds; React Native jest 15/15. Left to the macOS session: `pod install` for the Podfile.lock files.

## DONE (2026-11-22): pin CYLTabBarController c4a1f8fd and ClassifyMenu 04b39e26 (non-iOS platforms)

- **Branch**: `feat/harmonyos-parity` (PR #11). Context: ClassifyMenu's newest pin branch `feat/pin-c4a1f8fd` (`04b39e26`)
  pins CYLTabBarController `c4a1f8fd` (adds the PAG 4.5.102 x86_64 kit beside the Rive one); this repository pins tab bar
  `c8fee654` and ClassifyMenu `111c73aa`. chen-yilong-b6 reports Rive and PAG OK on the x86_64 HarmonyOS emulator with a
  `04b39e26` build. The pin is committed only after ClassifyMenu's iOS run on `04b39e26` passes (queued at the time of
  writing); the placeholder pin stays at `f4cf9785`.
- **Prompt (verbatim)**: "continue fix todo and watch and fix ci fail"
- **Acceptance**: 100 = as the `c8fee654` pin entry: every pin file, vendored copies synced, Android, HarmonyOS, mini
  program, Flutter and React Native tests green, the iOS workflow green on a head with the pin. 60 = local tests green.
- **Status**: DONE (2026-11-22), 100/100 (iOS run 45009692484 on `d7a7534`, the pin commit: all seven jobs green). ClassifyMenu's iOS run 45000436248 on `04b39e26`
  passed; the pin is committed from the stash, no commits landed in between. Results with the pin on Windows: Android core 76/76 (after `2d4ffb8`: the new
  `CYLSearchFoldControlTest` also left views attached, 10 failures before) and example 9/9; HarmonyOS 55/55 on the x86_64
  emulator; mini program 96/96; Flutter 36/36 and 5/5, example APK builds; React Native 15/15.

## DONE (2026-11-22): continue the iOS TODOs in docs/ (QMUI port leftovers, React Native smear)

- **Branch**: `fix/ios-todos-qmui` (from `feat/harmonyos-parity`, pull request 11). macOS 27 session, Xcode 27.2, the
  dedicated simulator "iPhone 18 Pro (CYLSearch iOS TODOs)" (iOS 27.2); APFS worktree `/tmp/xpr/csvc-ios`.
- **Context**: after "fix every iOS / Swift TODO in docs/" (97/100, above) the iOS items still open in `docs/` are:
  1. `qmui-search-controller.md`, "Remaining TODO": items 1 (iOS versions), 5 (E21 on older iOS) and 6 (history refresh)
     are stale: 17.5 and 26.5 ran green (123 tests) and `0b3cbcf` refreshes the launch view.
  2. Same list, item 3: the black band behind the bar while searching on the "Navigation item" screen (row I3).
  3. Same list, item 2: the 116 pt offset of a bar in a plain subview or container (rows I2, I5). A core change in
     `CYLSearchController`'s presentation, the area the running merge refactor ("merge the QMUI search components",
     phases 1 to 3; phase 0 is in progress in another session) rewrites: recorded there, not changed here.
  4. Same list, item 7: `Podfile.lock` not committed. Three pin moves are still open, each rewrites the lock.
  5. The 97/100 entry, item 6: React Native iOS `onSmearingChange` is wired but never exercised.
  Owned elsewhere and not touched: the E21 touch check on iOS 17.5 (merge phase 0), the plus title color and the More
  item icon (CYLTabBarController session), the React Native / Flutter / mini program ports (their sessions).
- **Requirements**: fix what can be fixed without colliding with the merge refactor (examples and docs; no
  `CYLSearchController` changes); test with Xcode; labelled screenshots; follow AGENTS.md.
- **Prompt (verbatim)**: "continue fix todo"
- **Prompt (English)**: "Continue fixing the TODOs."
- **Acceptance**: 100 = item 1 updated with its evidence; item 2 explained with a screenshot and fixed if the cause is in
  the example (or handed to the merge with the cause); items 3 and 4 recorded with the reason and owner; item 5
  exercised on a simulator with the event reaching JavaScript. 60 = items 1, 3, 4 and either 2 or 5.
- **Status** (2026-11-22): DONE, score 100/100 (85 before the smear).
  1. Stale notes: "Remaining TODO" rewritten with its evidence (items 1, 5, 6).
  2. I3 black band: fixed in the core (`bfbee55`): a bar installed on a navigation item draws `systemBackground` when the
     style hides the background. Two tests (the band read RGB 10, 10, 10 before the fix), 125 tests with 0 failures on
     iOS 27.2 (clean derived data), labelled before / after screenshot in light and dark mode.
  3. I2 / I5: moved into phase 3 of the merge design, with the options to try.
  4. `Podfile.lock`: kept uncommitted with the reason (open pin moves).
  5. React Native smear (done later the same day): `onSmearingChange` could not fire because the component had no way to
     turn smearing on. New prop `allowsSmearSelection` (spec, iOS `.mm`, Android manager; both ClassifyMenu cores have it at
     `9dc1f76`). One swipe on the React Native iOS Release build selected three tags and JavaScript logged `true` then
     `false` (labelled screenshot in `CYLTabBarController-Integration.md`); the Android module compiles; `tsc` clean.
  Score: 100/100.
  Follow-up prompt (verbatim): "修复ci错误 then \"smear\"" (English: "Fix the CI error, then do the smear"). CI had no failing
  run in this repository at that time (the last failures, 2026-11-21 on `feat/harmonyos-parity`, were fixed by `ff1e4de`);
  pull request 14's iOS run on `8bd7255` is green in all jobs.
  CI on `56374a5` (merge of `feat/harmonyos-parity`) then failed twice: "Screenshot labels" (two `tags-default-*` captions
  of `3382ebc` sat on the line after their image; joined onto the image line) and "Unit tests" (`testDelegateLifecycleOrder`
  missed `didDismiss` after a fixed 0.9 s on a slow runner; now waits up to 5 s for it). Lifecycle suite 29 of 29 locally.


## DONE (2026-11-23, `feat/harmonyos-parity`, chenyilong-e4): Rive on HarmonyOS in CYLSearchViewController

- **Request (verbatim):** "fix" (answer to: "CYLSearch's HarmonyOS build probably uses the same old component copy, so Rive
  is likely broken there too. Should I check it and move its pin?")
- **Context:** ClassifyMenu `feat/harmony` lacked CYLTabBarController's Rive fixes (`c5ef58d4`, x86_64 kit, in `c4a1f8fd`)
  and its own `03de656d`; fixed there by merging its master (`ea988cff`).
- **Result (no change needed here):** `harmonyos/oh-package.json5` already pins CYLTabBarController `c4a1f8fd` and
  ClassifyMenu `04b39e26` (`d7a7534`, another session), which contain all three fixes, and the tab bar pin matches the
  commit ClassifyMenu `04b39e26` vendors. The example plays Rive through CYLTabBarController's `CYLRiveIcon`. No
  screen of this repository ships a `.riv` file on any platform (only Lottie, PAG, SVGA, GIF), so there is no Rive item
  to check on the emulator.

## TODO (2026-11-23): animation players from CYLTabBarController's CYLAnimatedItemView, not the example

- Sweep (2026-12-09): DONE for HarmonyOS (`6d3f2a8`, on `master`). Left (DevEco): see Lottie, PAG, Rive and GIF play; the example has only SVGA assets.
- **Branch**: `feat/harmonyos-parity` (PR #11). Context: the HarmonyOS example carries its own animation players and views
  (`harmonyos/entry/src/main/ets/animation/`: Lottie, PAG, Rive through cyltabbar's `CYLRiveIcon`, GIF, SVGA; about 1600
  lines, an unchanged port of CollectionViewClassifyMenu's example at `71562ca`). The other platforms already configure
  CYLTabBarController / `CYLAnimatedItemView` and only add the player libraries.
- **Prompt (verbatim)**: "你应该将CYLRiveIcon 和CYLPagIcon封装进 CYLTabBarController 的CYLAnimatedItemView中， 然后调用的CYLAnimatedItemView中接口来完成example实现。你在 CYLRiveIcon 和CYLPagIcon 修复的bug，其他项目也遇到了， 现在要让你帮忙修复后，他们直接更新  CYLTabBarController 的CYLAnimatedItemView，来共共享你的成果。"
- **Prompt (English)**: "Wrap CYLRiveIcon and CYLPagIcon into CYLTabBarController's CYLAnimatedItemView, then build the example by
  calling CYLAnimatedItemView's API. The bugs you fixed in CYLRiveIcon and CYLPagIcon hit other projects too: once fixed
  there, they update CYLTabBarController's CYLAnimatedItemView and share the result."
- **Who does what**: the owner gave the move itself, on all platforms, to the CollectionViewClassifyMenu session
  (chen-yilong-a8): CYLTabBarController branch `feat/harmony-animated-item-engines` (pull request into
  `feat/cross-platform-components`), one HarmonyOS module per library engine (`cylanimateditem-lottie`, `-pag`,
  `-rive`), GIF and SVGA inside `cylanimateditem`. This repository sent it the inventory of its animation code
  (2026-11-23) and does not edit those paths. No `CYLPagIcon` exists in any repository; the PAG view is the examples'
  `CYLPAGIconView`.
- **Acceptance**: 100 = the HarmonyOS example's own players and views deleted, the example registers the
  `cylanimateditem` engine modules and plays every tag and the SVGA header through `CYLAnimatedItemView`; the tab bar
  and ClassifyMenu pins moved to the commits with the API; HarmonyOS tests green on the x86_64 emulator; screenshots of
  the animated tags. 60 = the example builds and runs on the new API.
- **Audit against PR #824 (2026-11-23)**: prompt (verbatim): "学习这个pr的做法， 排查我们的项目中是否可以向该pr贡献代码的相关代码，尤其是修复了动效相关的bug issue，但是没有将修复的代码提交给这个pr贡献给CYLAnimatedItemView。而是将修复代码保留在了我们项目中。https://github.com/ChenYilong/CYLTabBarController/pull/824" (English: learn how this pull request works, and find code in our project that could go into it, especially animation bug fixes kept here instead of contributed to CYLAnimatedItemView). Found and sent to a8: (1) the Rive tags play through cyltabbar's `CYLRiveIcon` since `615fc30` (fixes a trigger fired at once after `reset()`, which did not restart the state machine); `cylanimateditem-rive` should reuse that one implementation rather than ClassifyMenu's player; (2) Android has no `interactive` option, so `012343f` sets `isClickable = false` on the SVGA demo tag; (3) the x86_64 emulator HAP recipe (`4885f35`, `90b3dcf`) for the `cylanimateditem` README. Otherwise, the HarmonyOS copy differs from ClassifyMenu's only in comment style; the other platforms already use the upstream players.
- **Status**: DONE for HarmonyOS (6d3f2a8, 2026-11-23); see "HarmonyOS example plays through CYLTabBarController's engine views (PR #824), own players deleted". Not scored 100 there: only SVGA was seen playing (the example has no Lottie, PAG, Rive or GIF asset).

## DONE (2026-12-09; TODO 2026-11-23): one shared Rive engine: cylanimateditemrive from CYLTabBarController

- Closed (2026-12-09, docs sweep): the entry says DONE (2026-11-23), 100/100 for the HarmonyOS part; the 7 failing UI tests later passed 55 of 55.
- **Branch**: `feat/harmonyos-parity`. Context: CYLTabBarController `3074c51d` moved `CYLRiveIcon` (loop policies, builder,
  `cylRegisterRiveEngine`) into the HarmonyOS module `cylanimateditemrive`; ClassifyMenu `feat/harmony` vendors it
  (`669ab5e5`, `653452e6`). This repository's HarmonyOS example still has its own `CYLRiveIconView` / `CYLRiveIconHost` /
  `CYLRivePlayer` glue.
- **Prompt (verbatim)**: "你应该通知 CYLSearch's CYLRiveIcon， 让他把 CYLRiveIcon，封装进 CYLTabBarController 里的CYLAnimatedItemView中， 这样所有引用rive的库都能共享修复好的rive动画， 并且其他端也应该这样，统一使用CYLTabBarController 里的CYLAnimatedItemView。 请通知 CYLSearch来重构， 或者你自己修复，通知相关session。"
- **Prompt (English)**: "Notify CYLSearch's CYLRiveIcon owner to wrap CYLRiveIcon into CYLTabBarController's CYLAnimatedItemView, so
  every library that uses Rive shares the fixed Rive animation; the other platforms should do the same and use
  CYLTabBarController's CYLAnimatedItemView. Tell CYLSearch to refactor, or fix it yourself and tell the related sessions."
  (Every library plays Rive through CYLTabBarController's CYLAnimatedItemView / its shared Rive engine; no own copies.)
- **Requirements**: (1) pins at the newest CYLTabBarController and ClassifyMenu commits; `sync-sub-repositories.sh` also
  copies `cylanimateditemrive`; (2) the example's Rive glue replaced by the shared engine as ClassifyMenu `653452e6`;
  (3) build and tests; (4) emulator 127.0.0.1:5555 only; (5) survey of the other platforms (report only).
- **Acceptance**: 100 = 1 to 5 done with numbers; 60 = 1 and 2 build and the app starts.
- **Status**: DONE (2026-11-23), score 100/100 for the HarmonyOS part (the other platforms are surveyed only, as asked).
  - **Pins** (`harmonyos/oh-package.json5`): `cylTabBarControllerCommit` `c4a1f8fd` -> `f51057a7` (newest on `feat/cross-platform-components`,
    contains `3074c51d`); `collectionViewClassifyMenuCommit` `04b39e26` -> `e474f469` (newest on `feat/harmony`, contains
    `653452e6`). Agreement check: `diff -r` of CYLTabBarController `f51057a7` `cylanimateditem` against ClassifyMenu `e474f469`
    `harmony/cylanimateditem` (VENDORED.md says `3074c51d`): identical except ClassifyMenu's own `VENDORED.md`; the
    `harmonyos-cyltabbar` tree did not change between `3074c51d` and `f51057a7`.
  - **Sync**: `sync-sub-repositories.sh` (and the `.py` twin) also copy `cylanimateditemrive` (+ `LICENSE`) from the tab bar pin into
    `vendor/cylanimateditemrive` (git-ignored); registered in `harmonyos/build-profile.json5`; `entry` depends on it.
  - **Example**: `CYLRiveIconView` passes `loopPolicy: CYLRiveLoopPolicy.WhilePlaying` to `CYLRiveIcon` imported from
    `cylanimateditemrive`; `cylRegisterExampleAnimationEngines(context)` calls `cylRegisterRiveEngine(context)` (EntryAbility passes
    `this.context`), exactly as ClassifyMenu `653452e6`. `CYLRivePlayer` / `CYLRiveIconHost` stay as the thin adapter between the
    tag button's player API and `CYLRiveIcon` (ClassifyMenu keeps the same adapter); no @ohos/rive call and no Rive
    renderer / init code is left in the example, and `cylsearch` has no Rive reference.
  - **Build and tests** (DevEco Studio 6.0.1, macOS, arm64 emulator 127.0.0.1:5555 only): `ohpm install --all` ok; `hvigorw
    assembleHap` `entry@default` and `entry@ohosTest` BUILD SUCCESSFUL (no warning in changed files); host: `host-logic-test.mjs` 39 / 39,
    `check-ios-parity.mjs` 657 match, 0 problems, `check-accessibility-i18n.mjs` 0 problems; hypium `aa test` 55 run, 48 pass, 7 errors:
    the same 7 UI tests (`overlayShowsResultsOfTheDataSource` first, then six that no longer find their tab labels) fail on the
    unchanged previous commit rebuilt with its own pins (55 run, 48 pass, 7 errors), so they are not caused by this change; open.
  - **Device**: installed, `com.cyl.search.harmonyos` starts, tab bar with plus button and the Examples page (SVGA header "tap to
    play again") render, `libohos_rive.so` loads through the shared engine, no crash in hilog; tab icon sources 0/1/2 launch.
    No `.riv` file ships in this repository's screens (only the placeholder library's own), so Rive here is code-path only.
  - **Not verified**: a Rive file playing (no .riv tag); frame-by-frame motion of Lottie / PAG / GIF / SVGA (only that they render and
    nothing crashes); the 7 failing UI tests' cause; other platforms' pins (still `c4a1f8fd` / `04b39e26`).
  - **Survey of other platforms**: see the report in the commit's pull request thread; Android (`android/merged`): CYLAnimatedItemView
    through `cyltabbarcontroller-animateditem`, Lottie and SVGA only, no Rive player; RN and Flutter: tab bars from
    CYLTabBarController's `react-native-cyltabbar` / `flutter_cyltabbar`, iOS side CYLAnimatedItem pods (Flutter iOS with the
    `Rive` subspec), no Rive player of their own in this repository; mini program: `cyl-tab-bar` of CYLTabBarController's package, SVGA
    only, no Rive; iOS: `CYLAnimatedItem` pod (Core, SVGA, LottieSwift).

## DONE (2026-11-23): rows I2 / I5 (the 116 pt offset while searching) and the uncommitted Podfile.lock

- **Branch**: `fix/i2-i5-offset` (from `feat/harmonyos-parity` at `052919a`, pull request 11 is its base). macOS 27
  session, Xcode 27.2, the dedicated simulator "iPhone 18 Pro (CYLSearch iOS TODOs)" (iOS 27.2); APFS worktree
  `/tmp/xpr/csvc-ios`. `fix/ios-todos-qmui` (pull request 14, merged as `9de476f`) deleted at the owner's request.
- **Context**: `docs/qmui-search-controller.md`, "Remaining TODO":
  1. Item 2, rows I2 / I5: a `CYLSearchBar` in a plain subview ("Bar in a view", #1251) or in a container we own
     ("Collection view", #1313) sits 116 pt (one navigation bar height) below its rest position while searching: UIKit
     puts its own container at the bar's y plus the presentation's safe area top. It was parked for phase 3 of "Merge
     design"; phases 0 to 4 are done and did not take it, so it is free now. Fix in the core (`CYLSearchController`).
  2. Item 7: `Podfile.lock` not committed "until the last pin move". All pin moves in this log are DONE (the latest,
     CYLTabBarController `c4a1f8fd` / ClassifyMenu `04b39e26`, in `d7a7534`), so the lock can be committed.
- **Requirements**: fix in the core first (AGENTS.md); tests that check the absolute position while searching (not only
  "did not move"); real-touch check and a labelled before / after screenshot; full iOS suite green; follow AGENTS.md.
- **Prompt (verbatim)**: "fix/ios-todos-qmui can be deleted。and fix" followed by the pasted "Still open, owned
  elsewhere" list (I2 / I5 offset; `Podfile.lock` uncommitted).
- **Prompt (English)**: "fix/ios-todos-qmui can be deleted, and fix: the 116 pt offset of rows I2 / I5 and the
  uncommitted Podfile.lock."
- **Acceptance**: 100 = the bar of "Bar in a view" and "Collection view" stays at its rest position while searching
  (tests with the absolute frame, a touch run, screenshot), `Podfile.lock` committed in sync with the Podfile, suite and
  CI green. 60 = `Podfile.lock` committed and the offset fixed on one of the two screens.
- **Status** (2026-11-23): DONE, score 100/100.
  1. `Podfile.lock` committed in sync with the Podfile (`b0096d9`); "Remaining TODO" item 7 marked done.
  2. I2 / I5 fixed in the core (`0a7deab`): UIKit placed the bar's container at the bar's window y inside a presentation
     that starts at the contents view (bar at 232 instead of 116); `CYLSearchController` keeps the rest frame and the
     system controller moves the container back by the measured difference before the results read `searchBarMaxY`.
     Three tests check the absolute position while entering and leaving the search (all read 116 pt without the fix); 188
     tests, 0 failures on iOS 27.2, 26.5 and 17.5 (clean derived data); real taps on both screens, labelled before / after
     screenshot `qmui-search-i2-i5-offset-fix-ios27.2-20261123.png`.
  3. CI: a CocoaPods CDN DNS failure on the runner (rerun), then `testB7WithCYLSearchControllerCancelDoesNotJitter` read the
     tail of a slow presentation as a jitter (a header bar: the I2 / I5 correction is off there); it now waits for
     `didPresent`.

## DONE (2026-11-23): label the 338 old screenshots that fail the CI label check on PR #11

- **Prompt (verbatim)**: "PR #11 的 label check： 报 338 个旧截图问题 为截图增加label"
  (English: the label check on PR #11 reports 338 old-screenshot problems; add labels to the screenshots.)
- **Context**: `screenshot-labels.yml` (restored 2026-11-20) checks every image added since the merge base with master. Problems:
  50 images are not PNG, 152 PNGs have no header and footer, 8 are shown by no Markdown file, 128 are shown on a line
  without a date and a commit.
- **Plan**: (1) convert the 50 jpg/gif/webp to PNG; (2) give each unlabeled PNG a header and footer with
  `scripts/stitch-screenshots.swift`, original pixels, using only facts that can be proven: the commit and time of the commit that
  added the file, the platform the file name or the document shows; anything else is written "not recorded", never guessed;
  (3) put date and commit on the Markdown line that shows each image; (4) link the 8 unshown images from their document;
  (5) run `sh scripts/check-screenshot-labels.sh BASE HEAD` until it says ok, then check the PR #11 checks.
- **Status**: DONE (2026-11-23): `sh scripts/check-screenshot-labels.sh BASE HEAD` says ok. 202 images changed: 50 converted to PNG,
  152 given a header and footer (original pixels; facts only: platform, commit and time of the adding commit, file-name tokens;
  device, OS and SDK say "not recorded"), date and commit added to the Markdown lines, 14 images with no Markdown line listed in
  `docs/screenshot-index.md`. Left: the real device, OS and SDK of the old images are still unknown.

## DONE (2026-11-23): CI "Screenshot labels" failed on a push to a new branch (64 problems)

- **Prompt (verbatim)**: "修复 ci 错误 为截图加label https://github.com/ChenYilong/CYLSearchViewController/actions/runs/45083899475/job/137397989818"
  (English: fix the CI error, add labels to the screenshots.)
- **Context**: the run is the `push` of the new branch `tmp/label-upload-0cc1` (commit `71d9ebb`). A first push has no earlier
  commit (`github.event.before` is all zeros), and `.github/workflows/screenshot-labels.yml` then compared with the very
  first commit of the repository, so every screenshot ever added (the 64 old ones under `docs/assets`) counted as new. The
  same commit passes on the pull request (PR #11, run 232).
- **Fix**: for an all-zero or empty `before`, the base is the merge base with the default branch (`DEFAULT_BRANCH`, the
  root commit only when there is no merge base). Checked on `71d9ebb`: base = root commit gives 64 problems as in the log;
  base = merge base with `master` (`55022ba`) gives `screenshot labels: ok`. `actionlint` passes.
- **Labels**: the 64 images are not added by this branch against `master`, so they need no new label; the label check of
  the pull requests (new images only) stays as it is.
- **Status**: DONE; the next push of a new branch is the check.

## DONE (2026-11-23): the HarmonyOS example does not build at tab bar f66e85d5 and ClassifyMenu 325c7a31

- Context: 8042e92 moved the tab bar pin to `f66e85d5` and e35b74e moved the HarmonyOS ClassifyMenu pin to `325c7a31`,
  both checked statically only. The build at e35b74e/a6f27b7 fails: `cyltabbar` at f66e85d5 depends on
  `file:../cylanimateditem_lottie`, which the sync scripts do not vendor, and imports
  `cylanimateditem/src/main/ets/CYLAnimatedItemGIFTiming`, which ClassifyMenu's vendored copy of cylanimateditem (tab bar
  `3074c51d`) lacks. Once those resolve, `entry/src/main/ets/demos/Discover.ets` (aa6e60c) calls
  `accessibilityValue` on a Slider, which API 21 does not have.
- Requirements: the sync scripts take `cylanimateditem` and `cylanimateditem_lottie` from the tab bar commit;
  `build-profile.json5` registers `cylanimateditem_lottie`; the speed slider reads its value another way; both HAPs
  build; the host tests and the emulator unit tests pass.
- Prompt (verbatim): "continue fix todo and watch and fix ci fail"
- Prompt (English): the same.
- Acceptance (100): both HAPs build in the mirror, host logic tests pass, `aa test` passes on 127.0.0.1:5557, pushed.
  (60): both HAPs build and the host tests pass; the emulator run is a TODO.
- Status: DONE, score 100. 72197dd: both HAPs build in `C:\cylbuild\harmonyos` (DevEco Studio 6.0.1, API 21; `jbr/bin`
  must be on PATH for PackageHap); `node scripts/host-logic-test.mjs` passes; `aa test` on the Mate 70 Pro emulator
  (127.0.0.1:5555 after 3a's restart): Tests run: 55, Failure: 0, Pass: 55.

## TODO (2026-11-23): switch to the shared animation engines of CYLTabBarController PR #824

- Sweep (2026-12-09): Android and HarmonyOS done (`6d3f2a8`); iOS by the 2026-11-23 iOS check; the pins are superseded by `6009bbe4` / `0baebe25`. Left (Windows session, DevTools): the mini program PAG and Rive bindings need their wasm files and a subpackage wrapper.
- Context: a request from the CollectionViewClassifyMenu session (user approved): delete own animation players and
  engine views on every platform and call the `CYLAnimatedItemView` / `cylanimateditem` engine API of CYLTabBarController
  `feat/harmony-animated-item-engines`.
- Done: Android. The example has no player of its own (it builds `:cylanimateditem` from the pinned checkout), so only
  `cyl.tabbar.commit` moved from f66e85d5 to 9c8cf475; `:cylsearch:testDebugUnitTest` (`CYLSearchBarItemTest`) passes.
- DONE, HarmonyOS (6d3f2a8, 2026-11-23: own players deleted, five engines registered, 55/55 hypium). Was: `harmonyos/entry/.../animation` (`CYLExampleAnimationPlayers.ets`, `CYLExampleAnimationViews.ets`,
  `svga/CYLInflate.ets`, `svga/CYLSVGAMovie.ets`) stay until CollectionViewClassifyMenu has a commit whose
  `harmony/classifymenu` plays through engine views; the pinned 325c7a3 still needs a host-registered
  `CYLTagAnimationBuilder`. Then pin CYLTabBarController 9c8cf475 or newer, add `cylanimateditem_pag` and
  `cylanimateditem_rive` to the vendor sync, register `CYLAnimatedItemGIF/SVGA/Lottie/PAG/Rive`, delete the copies,
  build with hvigor and run the hypium tests.
- TODO, mini program: it has no engine component of its own (`cyl-lottie` / `cyl-svga` come from CYLTabBarController;
  PAG and Rive bind the placeholder). Raising `cylTabBarControllerCommit` needs CollectionViewClassifyMenu's
  `cyl-tag-list-miniprogram` at the same commit: `test/package.test.js` ("cyl-animated-item at the pinned
  CYLTabBarController commit") already fails before any change (the synced package carries c4a1f8fd, the pin is f66e85d5).
  Binding PAG and Rive needs their wasm files in the code package and a subpackage wrapper component (generics bound to
  an async subpackage show "no animation component").
- TODO, iOS: assigned to the Mac session. Not verified here: Android emulator run and screenshot.

## DONE (2026-12-09; TODO 2026-11-23): iOS check of the animated-item changes (board rows 38 to 42), tasks A to E

- Closed (2026-12-09, docs sweep): the 2026-11-25 entry "tasks claimed from other sessions' messages" added the missing tests (`testTagListStyleSpeedSurvivesBarItemsAtSpeedOne`, `testSpeedOnlyChangeKeepsTheLoadedAnimationView`); the pin item is superseded by the master pins.
- **Prompt (verbatim)**: "continue" (after the cloud CYLSearchViewController session's message: "Owner's order: you (Mac) take every iOS task; the Windows session takes everything else.")
  Its tasks, in English: A pod install, clean build, analyzer, unit tests, fix what breaks (core first; a bug in CYLAnimatedItem goes to CYLTabBarController);
  B run the Discover page on the simulator: loop switch, speed slider and Play again work live without the SVGA reloading, and
  `animationSpeed = 1` on every item must not override `CYLTagButton`'s `style.animationSpeed`; C fix UI tests that count items or assume the scroll view top;
  D iOS halves of Flutter (`CrossPlatform/flutter_cylsearch`) and React Native (`CrossPlatform/react-native-cylsearch`): pod install, build, run the Discover demos;
  E labeled screenshots in `docs/assets`, shown in `docs/animated-icon-component.md` row 41.
- **Rubric**: 100 = A to E done and verified on the simulator with labeled screenshots; 60 = A done (build, analyzer, unit tests green) and B checked.
- **Status**: PARTLY DONE (2026-11-24), score 85 of 100.
  - A done: clean build and `scripts/unit-tests.sh` on the own simulator: 188 tests, 0 failures (then 2 new tests for `animationLoops`, `animationSpeed` and
    `setItems(dictionaries:)`, both pass); 15 deprecated tab bar constants in the example app delegate renamed (own-source warnings 2).
  - B done: the Discover page on the iOS 27.2 simulator: loop switch, speed slider and Play again work live, the item keeps playing and repeating, the speed label follows
    the slider; the same-URL guard in upstream's `animationURL` means no reload. `animationSpeed = 1` on bar items does not touch `CYLTagButton`: the tag list's own
    `animationSpeed` is `nil` by default and nothing here sets it (read from the code, no test).
  - C done: there are no UI tests; the unit tests pass.
  - D done: Flutter (`flutter build ios --simulator`, Discover tab) and React Native (Release build, Discover tab) build and run on the simulator; React Native needed
    `CYLRNSearchSupport.h` to import SVGAPlayerLite first; two other causes were fixed upstream in PR #824 (`6285ccc9`).
  - E done: labeled screenshots for iOS, Flutter and React Native in `docs/assets`, shown in `docs/animated-icon-component.md` row 41.
  - TODO (15 points): move every pin to the newest PR #824 commit (the React Native example does not build at `f66e85d5`; the tab bar pin must match ClassifyMenu's
    bundled commit, so this waits for ClassifyMenu PR #26) (5); run `scripts/ci-build-example.sh analyze` locally (3); a measured check that a speed or loop change does not
    reload the SVGA (3); a test that `CYLTagButton` keeps its `style.animationSpeed` next to bar items with speed 1 (4).
  - How the builds ran: GitHub transfers of the 278 MB CYLTabBarController repository stalled, so pods were installed from local blobless checkouts (`/tmp/xpr/cyltab`, `cyltph`,
    `cvcm`, `cyltab9c`) through temporary, uncommitted `:path` overrides in the Podfiles and the Flutter pubspec; all restored.

## DONE (2026-11-23): HarmonyOS example plays through CYLTabBarController's engine views (PR #824), own players deleted

- Context: CYLTabBarController PR #824 ships one engine per format for `CYLAnimatedItemView` (`cylanimateditem` GIF and
  SVGA, `cylanimateditem_lottie`, `cylanimateditem_pag`, `cylanimateditem_rive`). CollectionViewClassifyMenu PR #31
  (`f10279f0`) deleted its example players and registers those engines (`cylRegisterExampleAnimationEngines`). Our
  `harmonyos/entry/src/main/ets/animation` still carries a copy of the old players (about 1470 lines: Lottie, PAG, GIF,
  SVGA, the SVGA parser and inflate). Agreed with a8 and the winsCYLSearchViewController session: this session takes
  HarmonyOS.
- Requirements: pin ClassifyMenu `14b6b955` (feat/engine-api-core; green iOS run; its `harmony/classifymenu` and
  `harmony/cylanimateditem` are identical to PR #31's `f10279f0`) and the tab bar commit it pins, `a5e4434c`, in
  `harmonyos/oh-package.json5`; vendor `cylanimateditem_pag` and `cylanimateditem_rive`; the example registers the five
  engines and nothing else; delete `CYLExampleAnimationPlayers.ets` and `svga/`; both HAPs build; host tests and
  `aa test` pass; the Discover page's animated items play on the emulator (screenshot).
- Prompt (verbatim): "continue fix todo and watch and fix ci fail"
- Prompt (English): the same. The switch itself is the earlier request: "你应该将CYLRiveIcon 和CYLPagIcon封装进
  CYLTabBarController 的CYLAnimatedItemView中， 然后调用的CYLAnimatedItemView中接口来完成example实现。" (wrap them into
  CYLAnimatedItemView and have the example call its API).
- Acceptance (100): builds, 55/55 hypium on the emulator, the animated items play (labeled screenshot), ClassifyMenu
  `14b6b955` has a green iOS run, pushed. (60): builds and the hypium tests pass.
- Status: DONE, score 100. 6d3f2a8: both HAPs build in `C:\cylbuild\harmonyos`, `node scripts/host-logic-test.mjs` 39/39,
  `aa test` 55/55 on the Mate 70 Pro emulator (127.0.0.1:5555). ClassifyMenu `14b6b955` was pinned instead of
  `f10279f0`: its iOS run is green (`f10279f0`'s was still queued) and `git diff 14b6b955 f10279f0 -- harmony/classifymenu
  harmony/cylanimateditem` is empty. The example only plays SVGA (Discover and Examples); it plays through
  `CYLAnimatedItemSVGA`. Not aligned yet: Android pins tab bar `9c8cf475` (9429b9a), which is not an ancestor of
  `a5e4434c`; the other platforms still pin `f66e85d5` and ClassifyMenu `04b39e26`.
- Screenshot (HarmonyOS, Mate 70 Pro emulator, HarmonyOS 6.0.0.112, API 21, x86_64, DevEco Studio 6.0.1, Windows 11 Pro 10.0.22631):
  ![Discover item playing SVGA through CYLAnimatedItemSVGA](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-shared-engines-svga-discover-20261123.png) HarmonyOS, Mate 70 Pro emulator (HarmonyOS 6.0.0.112, API 21), DevEco Studio 6.0.1, Windows 11 Pro 10.0.22631, CYLSearchViewController 6d3f2a8, 2026-11-23 23:17 NZDT

## DONE (2026-11-23): Flutter and React Native pins at CYLTabBarController 9c8cf475

- Part of "switch to the shared animation engines of CYLTabBarController PR #824" above. Decision (user): Android, Flutter
  and React Native stay at 9c8cf475 (a5e4434c, pinned by HarmonyOS, is its ancestor).
- Flutter: `flutter_cylsearch/example/pubspec.yaml` ref and `pubspec.lock` moved to 9c8cf475; `flutter pub get` ok,
  `flutter analyze` 0 errors (6 info: `package:flutter/material.dart` deprecated).
- React Native: no file to change (`example/scripts/fetch-cyltabbar.sh` reads `cyl.tabbar.commit` from
  `android/merged/gradle.properties`); vendor refreshed to 9c8cf475; `yarn typecheck` ok, `yarn test` 16/16.
- TODO: no emulator run of the Flutter or React Native example Android builds and no screenshots yet; the mini program
  pin still waits for CollectionViewClassifyMenu (entry above).

## PARTLY DONE (2026-11-24): Discover page animation demo: animate the camera button, move the controls out of the bar (iOS done a746489; Android, HarmonyOS, mini program, Flutter, RN handed to the Windows session)

- **Prompt (verbatim)**: "searchbar页面。你如果想在搜索seachbar加动效演示，你应该替换静态图片为对应的东西版本，应该是搜索相关的。比如上面的静态的图片拍照按钮，可以换成拍照的动效版本。并且loop 这一行的example操作应放在seachbar视图之外，比如页面搜索选项的最下面。或者固定在tabbar顶端。不要像下载这样打乱seachbar的演示布局。写入本次迁移的文档应用到所有example中"
- **English**: on the search bar page, to demonstrate the animation in the search bar, replace a static image with its animated version, one related to search; for example the static camera button becomes an animated camera. The Loop row of example controls goes outside the search bar view, for example at the very bottom of the page's search options, or pinned just above the tab bar. Do not disturb the search bar's demo layout the way the extra item does. Write this into the migration's document and apply it to all examples.
- **Context**: the first version (rows 41 and 42) added a third bar item (a hexagon SVGA, "Animated icon") and put the Loop / speed / Play again row between the bar and "Recent searches".
- **Plan**: (1) iOS: the camera button itself plays the animation (a search-camera Lottie, `search_camera.json`, loops / speed / restart on that item), no extra item, the bar layout is the original; the controls row moves below the Discover tags, outside the bar; (2) write the rule in `docs/animated-icon-component.md` ("Animation demo rule"); (3) Android, HarmonyOS, mini program, Flutter and React Native Discover examples follow the same rule (the Windows session, by message; the Dart and TypeScript pages are shared with iOS, so they are changed once); (4) labeled screenshots.
- **Rubric**: 100 = every example follows the rule, verified with a labeled screenshot per platform and the document updated; 60 = iOS done and verified, the rule documented, the other platforms handed over.
- **Status**: TODO.


## IN PROGRESS (2026-11-24): move every CYLTabBarController / CYLAnimatedItem pin to PR #824's newest commit `f45a8f1d`

- **Branch**: `feat/harmonyos-parity` (PR #11). **Prompt (owner, via /advisor)**: "advisor点评目前全平台接口实现得分 以及下一步计划与建议。并立即让默认模型sonnet按照建议去实现。将得分优化到100" / EN: have the advisor review the cross-platform interface score and next steps, then implement its advice, raising the score to 100. The owner approved merging ClassifyMenu PR #26 (it was already merged on 2026-11-22, merge `1fc954a4`; master is `e981de01`).
- **Done**: iOS Podfile and Podfile.lock, the Flutter example Podfile and the mini program `package.json` now pin `f45a8f1d` (was `f66e85d5` / `c4a1f8fd`).
- **Open**: CI must pass with the new pin (Podfile.lock was edited by text, not by `pod install`); ClassifyMenu's own Podfile still bundles `c4a1f8fd`, so its pin must move in a ClassifyMenu PR to keep "pins move together"; HarmonyOS and Android pins and the Discover rule for Flutter, RN, Android, HarmonyOS and the mini program are still with the Windows session.

## DONE (2026-11-24): React Native Discover page differs from the iOS and Flutter pages: layout, spacing, corner radius, missing HOT badge

- **Branch**: `feat/harmonyos-parity` (PR #11). **Prompt (owner, verbatim)**: "记录TODO flutter效果符合预期，RN效果不符合预期。布局差异很大，间距，圆角，HOT icon缺失。修复。" / EN: log a TODO: the Flutter result is as expected, the React Native result is not; the layout differs a lot, the spacing, the corner radius, the HOT icon is missing; fix it.
- **Context**: labeled screenshots `assets/rn-ios-27.2-iphone18pro-20261124-discover-animated-camera.png` (React Native) and `assets/flutter-ios-27.2-iphone18pro-20261124-discover-animated-camera.png` (Flutter), both at `2e1c665`. In React Native the recent-search tags are indented and square, the topic rows have no HOT badge, the spacing differs.
- **Plan**: (1) read `react-native-cylsearch/example/src/App.tsx` (Discover) against `flutter_cylsearch/example/lib/discover_page.dart` and the iOS `CYLSearchDiscoverViewController.swift`; (2) fix the page (and the bridge if a prop is missing) so spacing, tag shape and the HOT badge match; (3) rebuild on the iOS simulator, labeled before / after screenshot; (4) update the table in `docs/animated-icon-component.md`.
- **Result (2026-11-24)**: fixed in `react-native-cylsearch/example/src/App.tsx` (page metrics as the Flutter page, the HOT icon by language, `discover.hot` strings in `search-discover.json`); the corner radius of tags and bar was already the same as Flutter's (pixel crops compared), so only spacing and the HOT icon changed. Before / after: `assets/rn-ios-27.2-iphone18pro-20261124-discover-layout-before-after.png`.

## DONE (2026-12-09; TODO 2026-11-24): move the Discover page's layout into the core components, so Flutter and React Native need almost no custom layout

- Closed (2026-12-09, docs sweep): items 1 to 9 of the default layout contract (docs/animated-icon-component.md) are in the cores; merged with pull request 11.
- **Branch**: `feat/harmonyos-parity` (PR #11). **Prompt (owner, verbatim)**: "advisor介入，我在想为什么同样是调用iOS android的components，为什么rn与flutter效果差异如此巨大。我认为是因为iOS android的components默认样式 实现不够高内聚。导致example需要写大量自定义实现，所以我想把本次example中的样式尽可能多地内聚到iOS android的components中，让rn 与flutter在example中使用尽可能少的自定义实现就能完成一样的效果。有一些布局逻辑是可以高内聚的，比如seachbar 左侧与右侧总是应该与搜索备选区域的左右侧对齐。taglist的默认样式右上角总是删除图标，这个图标合适内置资源， taglist的header的左侧标题应该总是和taglist左侧对齐。taglist默认宽度应该与seachbar对齐。以上为我根据视觉预期效果描述，可能与代码实现有差别，请advisor注意区分。advisor制定默认策略。修改core核心代码，sonnet完成rn与flutter视觉效果一致。sonnet修复完成后，完做 Android。" / EN: why do RN and Flutter differ so much when both call the same iOS / Android components? The owner thinks the components' default styling is not cohesive enough, so each example writes much custom code; move as much of the example styling as possible into the iOS and Android components so RN and Flutter need as little custom code as possible. Layout rules that belong in the components: the search bar's left and right edges always align with the suggestion area; the tag list's default style always has a delete icon at the top right (built-in asset); the tag list header's left title always aligns with the tag list's left; the tag list's default width aligns with the search bar. These are the owner's visual expectations and may differ from the code; the advisor separates them and sets the default strategy; Sonnet changes the core, makes RN and Flutter look the same, then does Android.
- **Plan (advisor, 2026-11-24)**: (1) task log, CI on `45c1eb0` first, Windows session holds Android Discover edits; (2) map each visual rule to code by measurement (frames of native iOS, Flutter, RN); (3) a "Default layout contract" in `docs/`: one horizontal content inset in the core (16 pt, 16 dp), the same for the bar's capsule, the header title and the tag list; a new core header view (title and an optional trailing icon button with built-in trash and refresh icons, localized labels); explicit insets still win; ClassifyMenu is not changed; (4) iOS core with unit tests for the alignment, bridges (Flutter, RN), examples drop their custom padding and headers, frames of Flutter and RN match within 1 pt at four points; (5) Android core, bridges and examples, verified on an emulator.

## DONE (2026-12-09; TODO 2026-11-24): the "Discover" section header and its refresh button move into the core (icon first, the default)

- Closed (2026-12-09, docs sweep): contract item 5: `showsRefreshButton`, `CYLSearchTagListHeader`, built-in refresh icons on Android, HarmonyOS and the mini program, the Flutter and React Native props; merged with pull request 11.
- **Branch**: `feat/harmonyos-parity` (PR #11). **Prompt (owner, verbatim)**: "需要进核心的部分 • “Discover”区块的标题和“刷新”按钮（RN 是文字，Flutter 是图标）。图标优先，改默认。" / EN: the part that should go into the core: the "Discover" section's title and its "refresh" button (React Native shows text, Flutter an icon); icon first, make it the default.
- **Context**: after `7cbb86e` the "Recent searches" header comes from the native tag list (title and built-in trash icon); the "Discover" header is still written by each example (Flutter `_header` with `Icons.refresh`, React Native `Text` "Refresh").
- **Plan**: ask the advisor for the design (a header-only tag list, a refresh accessory on the tag list, or a standalone header view); implement in the iOS core / bridges, remove the example headers, icon by default for both Clear and Refresh; labeled screenshot; Android by the Windows session.

## DONE on iOS (2026-11-24; Android, HarmonyOS, mini program TODO): localize the new Flutter and React Native texts to the project standard; the tag style (corner radius and look) becomes a default of the search bar core

- **Branch**: `feat/harmonyos-parity` (PR #11). **Prompt (owner, verbatim)**: "进核心的意思是文字版本进行国际化 本地化，如果是icon则资源内置。对近期新增的flutter与rn，按照已经完成的本项目本地化与国际化的其他端的标准，并阅读instructions中关于本地化国际化的要求，完成。将现在正在做的taglist的tag的圆角也内置进core，注意进入的是searchbar的core，不是改taglist，只调用taglist对外的API在seachbar 的core内进行默认设置。并允许用户自定义。圆角效果与iOS example里的相对应页面保持一致。" / EN: "into the core" means texts are internationalized and localized, and icons are built-in resources. For the recently added Flutter and React Native work, follow the standard of the other, finished platforms and read the localization requirements in the instructions. Put the tag corner radius of the tag list now being worked on into the core too: into the search bar's core, not by changing the tag list, only calling the tag list's public API inside the search bar core to set defaults, and allow users to customize them. The corner radius must match the corresponding page of the iOS example.
- **Rules read**: `docs/instructions/accessibility-i18n.md` (every user-facing text from a localization file, en, ja, zh-Hans, zh-Hant from iOS; screen-reader labels; a gap is fixed first), `behavioral.md` (state assumptions).
- **Assumption (stated to the owner)**: the corresponding iOS page is `CYLSearchDiscoverViewController`; its recent-searches tag list (`recentStyle()`) has `cornerRadius = 0`, a 1 pt separator border, margin 14, font 17, item height 36, spacing 12, section insets 16, and a bold 20 pt header (`applyHeaderLook`). The core default copies that whole look (the radius is the owner's ask, the rest keeps one look), each value customizable.
- **Plan**: (1) core: `CYLSearchTagListStyle` default style, built by calling `CYLMenuStyle`'s public API only, with a customizer hook; bridges (Flutter, RN) apply it; a unit test compares it with the iOS example's `recentStyle()`; (2) React Native Discover texts (title, search, camera, recent, messages) read from `search-discover.json` in en, ja, zh-Hans, zh-Hant (copied from iOS `CYLSearchDiscover.strings`); Flutter already reads its strings files; (3) the new core key `tagList.refresh` for Android, HarmonyOS and the mini program (Windows session); (4) labeled screenshots.
- **Result (2026-11-24)**: iOS core `CYLSearchTagListStyle` (capsule tags: ClassifyMenu treats radius 0 as a capsule, the iOS example's value, while the bridges' default was square), applied by both bridges; React Native texts and data from the iOS files per language (zh-Hans checked on the simulator), Flutter was already to the standard (its strings files equal the iOS ones). Screenshot: `assets/flutter-and-rn-ios-27.2-iphone18pro-20261124-discover-zh-hans-core-tag-style.png`; documented in `docs/animated-icon-component.md`, "Default layout contract" item 6. Open: other platforms; the trash icon is dark and the refresh icon gray (the iOS example tints the trash `secondaryLabel`).

## DONE on iOS (2026-11-24; Android, HarmonyOS, mini program TODO): the "Discover" topic section is built in every example from CollectionViewClassifyMenu's tag list (grid), not by hand; effect as the iOS example

- **Branch**: `feat/harmonyos-parity` (PR #11). **Prompt (owner, verbatim)**: "我们正在做的页面，第二个section不需要进core，但是在example层也应复用collectionmenu那个项目的核心组件完成。完成与现在一致的效果。效果以iOS端example为准。此要求适用于所有平台的example层要求" / EN: on the page we are working on, the second section does not go into the core, but the example layer must reuse the core component of the CollectionViewClassifyMenu project for it, with the same effect as now; the effect follows the iOS example; this applies to the example layer of every platform.
- **Context**: iOS builds the topics as a `CYLTagListView` (`CYLMenuStyle.gridStyle(itemsPerRow: 2)`, `menuImageForItem` for the hot icon, the More button); Flutter and React Native write their own rows (`_topic`, `styles.topic`) under a header-only tag list.
- **Assumptions (surfaced to the owner)**: (1) the effect stays what the pages show now (two columns, HOT icon after a hot topic, truncated titles, the refresh icon in the header the owner chose; the iOS example still shows the three-dot More icon there); (2) the grid and the per-tag image are bridge props (`columns`, `tagImages`) because `gridStyle` and `menuImageForItem` are Swift-only; no default of the search bar core changes.
- **Plan**: bridges (Flutter, React Native; iOS first) get `columns` and `tagImages`; the example pages replace the hand-written rows by the grid tag list; verify on the simulator against the iOS example; Android, HarmonyOS and the mini program by the Windows session (their examples use their ClassifyMenu tag list too).
- **Result (2026-11-24)**: Flutter and React Native (iOS) build the topics from the ClassifyMenu tag list as a grid (`columns`, `tagImages`, `foldedRowCount: 0`), identical to the iOS example's rows on the simulator; `docs/animated-icon-component.md` "Default layout contract" item 7, screenshot `assets/flutter-and-rn-ios-27.2-iphone18pro-20261124-discover-topics-grid-tag-list.png`. The bridges' `foldedRowCount` default differs (Flutter 2, React Native from codegen) and a grid without `foldedRowCount: 0` folds behind a chevron: noted, not changed.

## IN PROGRESS (2026-11-24): the tag corner radius is a plain number in CollectionViewClassifyMenu; localize the React Native tab bar titles

- **Branch**: `feat/harmonyos-parity` (PR #11); ClassifyMenu `feat/corner-radius-numeric` (PR #35). **Prompt (owner, verbatim)**: "collectionmenu的core 这个逻辑要改，不要新建概念CYLTagCornerRadiusSquare。统一通过参数解决，移除0的特殊含义，以cornerRadius常规数值为准。半径 0”的含义： 代码里写的是 cornerRadius = 0，在 ClassifyMenu 里 0 表示胶囊，方形要用 CYLTagCornerRadiusSquare。修复	没本地化的： RN 示例底部的标签栏标题（“List style” 等）还是写死的英文，它们不在 Discover 页面里。完成国际化" / EN: change CollectionViewClassifyMenu's core logic: do not create the concept `CYLTagCornerRadiusSquare`; solve it through one parameter, remove the special meaning of 0, the plain cornerRadius number decides. (Quoted: the meaning of "radius 0": in code cornerRadius = 0, in ClassifyMenu 0 means a capsule, square needs CYLTagCornerRadiusSquare.) Fix: the not localized React Native example tab bar titles ("List style" and others) are hard-coded English, they are not on the Discover page; finish the internationalization.
- **Done (iOS)**: ClassifyMenu PR #35 (constant removed, `min(radius, height / 2)`, 0 square, 1000 capsule, presets, examples, tests, docs, API baseline; 31 tests pass on the simulator); this repository works with both meanings of 0 (1000 for capsules, a private 0.001 for square) until the pins move; React Native tab bar titles and tab page titles localized (zh-Hans checked on the simulator).
- **Open**: ClassifyMenu Android, HarmonyOS, mini program (same change, same branch; Windows session); this repository's Android, HarmonyOS and mini program uses of the constant; the pin move after PR #35 merges (owner OK needed); React Native tab pages' descriptions and demo buttons and the Flutter tab titles are still English.

## PARTLY DONE (2026-11-24; iOS, Flutter and React Native iOS done, Android in progress, HarmonyOS and the mini program not started): refresh icon in every example; a larger refresh data set with the hot tag in the same record at a different position each time; the search bar always embedded in a navigation bar (core)

- **Branch**: `feat/harmonyos-parity` (PR #11). **Prompt (owner, verbatim)**: "iOS 示例也改用内置的刷新图标 没有内置资源就新建 iOS android示例也改用刷新图标 全部鸿蒙 小程序 示例也改用内置的刷新图标 没有内置资源就新建 并在example层新增成倍数量的数据 以实现刷新效果 同时备选数据至少有一个需要有hot标，且需要从数据库中决定显示为止位置，hot标与显示的tag应该在一个数据结构中，每次刷新带有hot标的tag位置都不一样。注意目前windows上只有两个活跃session winsCYLSearchViewController repository与winsCYLTableViewPlaceHolder directory。虽然不是本session配套的仓库，但基于该限制，你可以将需要windows完成的任务转发给其中一个，帮忙完成。这两个session可以访问本项目的本地git仓库。 advisor帮忙设计接口方案 sonnet完成全平台core核心代码实现。以及example实现：注意我们正在开发的页面seachbar总应该潜入当前视图的导航栏，如果当前视图没有导航栏就新建导航栏。优先在aeachbar core核心代码完成该嵌入。总是想办法确保导航栏存在，可以是协议，也可以是初始化是限制，总之需要确保导航栏存在的前提下完成seachbar嵌入" / EN: the iOS example also uses the built-in refresh icon (create the resource when none is built in); the iOS and Android examples, and all HarmonyOS and mini program examples, also use the built-in refresh icon; in the example layer add a multiple of the data to make the refresh visible; at least one candidate must carry the hot mark, and the position it shows at is decided from the data ("database"); the hot mark and the displayed tag are in one data structure; the hot tag shows at a different position on every refresh. Only two Windows sessions are active (winsCYLSearchViewController repository and winsCYLTableViewPlaceHolder directory); they are not this session's repositories but can reach this project's local git repositories, so Windows work may be forwarded to either. The advisor designs the interface; Sonnet implements the core of every platform and the examples. The page's search bar must always be embedded in the current view's navigation bar, and a navigation bar is created when the view has none; the embedding goes first into the search bar core; a navigation bar must always exist, by a protocol or an initialization constraint, whatever it takes.
- **Context**: iOS Discover keeps ClassifyMenu's three-dot More icon (`CYLSearchDiscoverViewController`); Flutter and React Native use the refresh icon of `CYLSearchTagListHeader`. The topic pool has 12 entries per language, `discoverCount` 6, one hot entry; refresh moves a window by 6, so the hot tag is at position 0 or never. The search bar sits in the page body (a constraint under the guide), not in a navigation bar.
- **Plan**: (1) advisor designs the interface (refresh icon API on every platform, data model with hot in the record, the navigation bar embedding of the core); (2) iOS core and examples (Mac); (3) Android, HarmonyOS, mini program core and examples by the two Windows sessions; (4) labeled screenshots; docs.
- **Result on iOS (2026-11-24)**: see `docs/animated-icon-component.md`, "Refresh, hot data and navigation bar contract", "Status on iOS". Open: Android (partly pushed by the Windows session), HarmonyOS and the mini program (`winsCYLTableViewPlaceHolder directory` answered that it needs its owner's explicit yes), RN Android ViewManager setters for `showsRefreshButton`, `columns`, `tagImages`, `embedsInNavigationBar`; iOS CI has not finished a run since `3114d89` (runs are cancelled by newer pushes).

## PARTLY DONE (2026-11-24; iOS, Flutter, React Native iOS done, Windows platforms in progress): the Discover page in every example is always a second-level page whose navigation bar has a back button on the left

- **Branch**: `feat/harmonyos-parity` (PR #11). **Prompt (owner, verbatim)**: "我们正在做的页面在example层应总是设置导航栏包含左侧返回按钮。此要求适用于所有平台的example层修改。" / EN: in the example layer the page we are working on must always have a navigation bar with a back button on the left; this applies to the example-layer changes of every platform.
- **Context**: the iOS Discover tab is the root of its navigation controller (no back button; a second-level page only with `-CYLDemoPushDiscover 1`); the Flutter and React Native Discover pages are root pages of their tabs, and the core navigation bar (`CYLSearchNavigationBar`) has no back item.
- **Plan**: (1) iOS example: the Discover tab's root is a small entry page, the Discover page is pushed on it (also at once, the first time), so the system back button is always there; (2) core: `CYLSearchNavigationBar` can show a back button (`holding(_:hasBackButton:backHandler:)`) for the bridges; Flutter (`showsBackButton`, `onBackPressed`) and React Native (`showsBackButton`, `onBackButtonTap`) pass it; their pages are second-level pages (Navigator route, a state of the tab screen); (3) Android (Toolbar navigation icon), HarmonyOS (NavDestination back) and the mini program (custom navigation bar back) by the Windows sessions; (4) measure the bar beside the back button, labeled screenshots, docs.
- **Result on iOS (2026-11-24)**: see `docs/animated-icon-component.md`, "Status on iOS", "Always a second-level page with a back button". Open: Android, HarmonyOS and the mini program (the Windows sessions).

## 2026-11-24 - Pins moved together (owner: "现在移动pin")
- CollectionViewClassifyMenu 04b39e26 -> 4be6cda (PR #36 head, numeric corner radius + Liquid Glass tags); CYLTabBarController/CYLAnimatedItem f45a8f1d -> c6b3e976. iOS, Flutter and RN Podfiles, Android `cyl.tabbar.commit` (also RN vendor checkout) moved in this commit.
- iOS core: `CYLSearchTagListStyle.capsuleCornerRadius` removed, `CYLAnimatedItemCornerRadiusCapsule` used; bar item square is 0 (was 0.001); `tagBackgroundStyle` (default flat) injected into `CYLMenuStyle.backgroundStyle` in `applyDefaults`.
- Not run yet (static, one batch): iOS unit tests + simulator batch.
- Hand-over: Android (`CAPSULE_CORNER_RADIUS` -> `com.cyl.animateditem` constant, 0.001 -> 0, `backgroundStyle`), HarmonyOS and mini program (pins, repo-local capsule constants, 0.001 squares) go to the Windows sessions.

## 2026-11-24 - Liquid Glass tags in every example (owner request via the ClassifyMenu session)
- Pins moved again to ClassifyMenu 551072a + CYLTabBarController b4299707 (Podfiles, Podfile.lock, android/merged/gradle.properties).
- One parameter per tag list: iOS `style.backgroundStyle = .liquidGlass` (Discover recent + grid, contact tag editor); RN/Flutter `backgroundStyle="liquidGlass"` on every tag list (new bridge prop, iOS implemented through `CYLSearchTagListStyle.applyBackgroundStyle(named:to:)`).
- Finding: glass with no tint on a white page is invisible; examples tint normal tags with systemGray5 and selected ones with the tint color at 30% (a glass tint keeps 75% of its alpha). Core `applyDefaults` does the same when `tagBackgroundStyle == .liquidGlass`; flat keeps white + border.
- iOS unit tests: 200, 0 failures (one earlier full run had testI2PlainBarInAnExtendedViewStaysInPlace fail once at 116 pt, passed alone and in the next full runs: flaky, not investigated). Selected-state screenshot on the contact tag editor and the labeled docs/ screenshots are not done yet.

## DONE (2026-12-09; TODO 2026-11-24, chen-yilong-a4, Windows): hand-over to the macOS sessions: points missing from 100 and open TODOs

- Closed (2026-12-09, docs sweep): the entry says DONE (2026-11-24), 100/100; its listed items are closed or superseded by later pins.
- **Context**: no macOS session is reachable by cross-session message from the Windows machine, so this entry is the hand-over.
- **Prompt (verbatim)**: "把你的不到100分的Miss point 以及todo 转发给所有活跃的macos系统上的session，macos有需要了解这些信息。"
- **Prompt (English)**: "Forward your missing points (below 100) and your TODOs to every active session on macOS; macOS needs to know them."
- **Acceptance**: 100 = every missing point and TODO of this session listed with commits, and pushed. 60 = listed, not pushed.
- **Points missing from 100 (HarmonyOS, this session)**:
  1. Engine switch (6d3f2a8, logged as 100). Only SVGA was seen playing on the emulator (`CYLAnimatedItemSVGA`, Discover and Examples). Lottie, PAG, Rive and GIF are registered but the example has no asset for them, so they were not exercised on screen: -5 if scored strictly.
  2. HarmonyOS pins are tab bar `a5e4434c` and ClassifyMenu `14b6b955`, not the owner's moved pins `c6b3e976` / `4be6cda` (788fda1). winsCYLTableViewPlaceHolder has the move in `C:/w/search-parity` (6865657, not pushed). A hypium run at 2026-11-24 15:11 crashed at launch: `cylanimateditem` did not export `CYLLiquidGlass`, which the new `cyltabbar` imports. Cause: that build mixed module versions. All `cylanimateditem*` modules must come from the same `cylTabBarControllerCommit` (the sync script does this since 6d3f2a8).
  3. Mini program `npm test` 95/96: test 63 (cyl-animated-item at the pinned tab bar commit) fails until the mini program pin moves with ClassifyMenu (owner: winsCYLSearchViewController).
- **CI (iOS, for the Mac side)**: the run on 91dcbd5 had been queued for a macOS runner since 05:55 UTC (Linux jobs green). The last finished iOS run (077541a, run 45304629377) failed `testSearchBarsCoverNoView` (`CYLSearchExampleSearchBarTests.swift:357`, XCTAssertNotNil). 788fda1 rewrote that test for the Discover bar in the navigation bar. The rewrite has not run on CI yet. This docs-only push replaces the queued run, and the new run tests the same code.
- **TODOs for the macOS sessions**:
  - iOS: run the whole unit suite at the moved pins (4be6cda / c6b3e976), especially the rewritten `testSearchBarsCoverNoView` and `tagBackgroundStyle` / `CYLAnimatedItemCornerRadiusCapsule` (788fda1 says "Not run yet").
  - iOS: the board rows 38 to 42 check (entry "iOS check of the animated-item changes", tasks A to E) and the iOS part of "switch to the shared animation engines of CYLTabBarController PR #824".
  - `pod install` / `Podfile.lock` for the Flutter and React Native examples at the moved pins, if 91dcbd5 did not cover them.
  - The CYLTableViewPlaceHolder pin past `f4cf9785` (owned by the Mac session).
  - Plan 1 (remove the x86_64 debug guard, tab bar 269eff24): a peer reported the owner approved it. This session has not seen that approval from the owner.
- **TODOs that need the owner (7 points)**: the mini program back-arrow check in WeChat DevTools, the phone tab-switch retest, the keyboard placeholder.
- **Status**: DONE (2026-11-24), 100/100: listed and pushed. The items above stay open.

## Owner decision on the final pin pair (2026-11-25, Mac session)

- **Prompt (verbatim)**: "advisor帮我决定" (advisor decides for me). English: "Let the advisor decide for me."
- **Decision (advisor, delegated by the owner)**: (1) merge `feat/harmony` into `feat/tag-liquid-glass` (PR #36), pins resolved to CYLTabBarController >= `a4fcb998` and CYLDeallocBlockExecutor `4276a6da`; (2) the selected tag look stays Liquid Glass at tint 1 (not flat).
- **Why**: the owner asked for every example tag to be glass from one parameter; 30% tint x 0.75 alpha is the cause of the faint selected look and the dark-mode contrast defect.
- **Next**: ClassifyMenu merges, reruns four iOS suites, sends `FINAL`; then one pin batch here. In the batch: `.clear` normal fill in `applyDefaults` instead of `systemGray5`, dark-mode screenshot of a selected contact tag, raise the contact editor selected tint if contrast is poor.
- **Status**: TODO.

## TODO (2026-11-24, `feat/harmonyos-parity`, chenyilong-3e): all-platform interface score, advisor review, Sonnet implements, score to 100

- Sweep (2026-12-09): the static part is done (three alignment scripts at 100). Left: the Android unit tests and the mini program tests (this Mac); HarmonyOS `hvigorw` and `aa test` (DevEco); DevTools screenshots (Windows session); the mini program `CYLSearchController` export (owner).
- **Prompt (verbatim)**: "continue TODO (missing points): advisor opus advisor点评目前全平台接口实现得分 以及下一步计划与建议。并立即让默认模型sonnet按照建议去实现。将得分优化到100转发合适任务给其他session 直接使用本机环境进行测试，iOS在macos机器，其余在windows机器。转发任务给相应session无需等待ci结果。"
- **Prompt (English)**: continue the TODOs that miss points: the advisor (Opus) reviews the current interface score of every platform and gives the next plan; Sonnet implements it at once; raise the score to 100; forward fitting tasks to other sessions, which test on their own machine (iOS on macOS, the rest on Windows); do not wait for CI when forwarding.
- **Scores re-run at `fdaa37f` (2026-11-24, Mac)**: the alignment tables were last scored before the QMUI port and the 11-24 contract added public Swift API (443 rows now):
  | Script | Score |
  |---|---|
  | `android/merged/scripts/api-alignment.py` | 83/100 (350 done, 22 N/A, 71 TODO) |
  | `android/merged/scripts/ios-alignment.mjs` | 93/100 (309 of 332) |
  | `scripts/harmonyos-api-alignment.py` | 74/100 (330 of 443, 113 TODO) |
  | `scripts/miniprogram-api-alignment.py` | 69/100 (308 of 443, 135 TODO) |
  | `scripts/harmonyos-scorecard.py` | 100/100 |
  | `harmonyos/scripts/check-ios-parity.mjs` | 677 match, 0 problems |
  | `sync-discover-data.py --check` | OK |
  TODO rows by class (HarmonyOS / mini program): CYLSearchController 42/42, CYLSearchBar 25/25, CYLSearchBarAppearance 0/16, CYLSearchTableViewController 11/11, CYLSearchNavigationBar 8/8, CYLSearchTagListStyle 7/7, CYLSearchView 4/5, CYLSearchTagListHeader 3/3, CYLSearchControllerDelegate 3/3, CYLSearchBarView 2/3.
- **Plan**: (1) three Sonnet agents write the missing counterparts statically (Android, HarmonyOS, mini program), each re-runs its script until 100 and runs the tests this Mac can run (node tests, host logic tests; Android needs JDK 17, absent here); (2) the iOS owner session (Mac-CYLSearchViewController文件夹) keeps the iOS items and the pin move; (3) device batches by the Windows sessions.
- **Forwarding**: the Windows sessions (`winsCYLSearchViewController repository`, `winsCYLTableViewPlaceHolder directory`) are not reachable from this Mac (SendMessage: no such agent); their batch is written here for them to pick up.
- **Push**: held until the pending iOS CI run of `fdaa37f` ends (the iOS owner's request: every push cancels it).
- **Acceptance**: 100 = the three scripts print 100 with real counterparts (no N/A without a UIKit-only reason), node / host tests green, Windows batch run with labeled screenshots; 60 = the scripts at 100 statically.
- **Result (2026-11-24, static, chenyilong-3e)**: the three alignment scripts print 100/100 (Android 412 done + 31 N/A of 443; HarmonyOS 443 of 443; mini program 443 of 443), each N/A with its platform reason in the script; `harmonyos-scorecard.py` 100 (468 of 468); `check-ios-parity.mjs` 677 match; host logic tests 72 pass (32 new); mini program `npm test` 119 pass, 5 fail, 3 skipped (the 5 failed before this change too: they need the git-ignored `npm run sync-example` output), 10 new tests pass; `check-public-api-comments.sh`, `check-licenses.sh`, `sync-discover-data.py --check` OK.
  - New core classes: Android `CYLSearchNavigationBar.kt`, `CYLSearchHeaderSnapper.kt` (plus members on `CYLSearchBarAppearance`, `CYLSearchBarView`, `CYLSearchView`, `CYLSearchListView`); HarmonyOS `CYLSearchBar.ets`, `CYLSearchController.ets`, `CYLSearchNavigationBar.ets`, `CYLSearchTableViewController.ets`, `CYLSearchTagListStyle.ets`; mini program `src/core/CYLSearchBar.js`, `CYLSearchController.js`, `CYLSearchNavigationBar.js`, `CYLSearchTableViewController.js`, `CYLSearchTagListStyle.js`.
  - Score of this task: 60/100 (the scripts at 100 statically). Missing for 100, the Windows batch below.
  - `docs/ios-api-alignment.md` (Android reverse table) not regenerated in this commit: the only ClassifyMenu checkout on this Mac is at a newer commit than the pin; regenerate with `.cyl-deps` at the pin (8 Android-only reverse rows stay TODO).
- **Windows batch (TODO, for `winsCYLSearchViewController repository` / `winsCYLTableViewPlaceHolder directory`; not reachable from the Mac, so written here)**:
  1. Android (JDK 17): `./gradlew :cylsearch:compileDebugKotlin :cylsearch:testDebugUnitTest`; new `CYLSearchControllerAlignmentTest` (16 tests); compile-risk spots: `CYLSearchBarView.kt` `rebuildScopeBar`, `CYLSearchView.kt` `installSearchBar` (ConcatAdapter) and `applySystemBars`; then the example on the emulator (Discover, the search screens) for regressions.
  2. HarmonyOS: sync the vendor folder, `hvigorw assembleHap` entry and ohosTest, `aa test`; check first `CYLSearchTagListStyle.ets` (`CYLMenuStyle`, `list.style`, `appearance.contentInsets` names from `@cyl/classifymenu`); `CYLSearchController.searchBarLayoutChanged` is not called by `CYLSearchComponent` yet.
  3. Mini program: `npm run sync-example`, `npm test` (expect 0 failures), DevTools run of the search pages; `cyl-search-bar` does not draw the appearance's `clearIconImage` / `cancelTitle` yet; `CYLSearchTagListStyle.js` header keys unchecked against the pinned `cyl-tag-list`; `CYLSearchController` is exported again (it was listed as removed in `package.test.js`): keep or merge back is an owner decision.
  4. Each with labeled screenshots at the real pin hashes; then this entry is DONE at 100.

## TODO (2026-11-24, `feat/harmonyos-parity`, chenyilong-3e): tasks claimed from other sessions' messages

- Sweep (2026-12-09): 90/100; the tests are on `master` and the glass fix is closed (`8684790`, `e0d490c`). Left (this Mac): the deprecated `contentEdgeInsets` in `CYLContactTagEditorViewController.swift`.
- **Prompt (verbatim)**: "处理你接受到的从其他session中传来的消息， 从找找到跟本项目相关的任务，认领后，开始修复。"
- **Prompt (English)**: "Go through the messages received from other sessions, find the tasks that belong to this project, claim them, then start fixing."
- **Messages read**: chenyilong-d4 (CYLTableViewPlaceHolder, not this project), chenyilong-d9 (simulators shut down, no task), Mac-CYLSearchViewController文件夹 (iOS owner of PR #11: items 1 to 8; item 6 offered), chen-yilong-a4 via `ed28576` (macOS hand-over; its iOS items are the iOS owner's batch).
- **Claimed** (told the iOS owner session; its pin move, tint change, contact tag editor and Podfiles stay with it):
  1. Item 6: the React Native and Flutter `backgroundStyle="liquidGlass"` prop on iOS, run on the simulator (it was type-checked only).
  2. The open 10 points of "iOS check of the animated-item changes (board rows 38 to 42)": `scripts/ci-build-example.sh analyze` locally (3); a measured check that a speed or loop change does not reload the SVGA (3); a unit test that `CYLTagButton` keeps `style.animationSpeed` next to bar items with speed 1 (4).
- **Setup**: own simulator (not 9F762C22, which is the iOS owner's), worktree `/tmp/xpr/csvc-score`; static code first, then one batch.
- **Acceptance**: 100 = the test written and green, analyze clean, the no-reload check measured, RN and Flutter Discover / contact tags on iOS drawing glass with labeled screenshots; 60 = the test and analyze.

- **Result (2026-11-25, own simulator "iPhone 18 Pro (CYLSearch 3e)" 9789E216, iOS 27.2, Xcode 27.2; pins ClassifyMenu 551072a, CYLTabBarController b4299707, Dealloc c85c10c0, PlaceHolder f4cf9785)**: score 90/100.
  - Test (4/4): `testTagListStyleSpeedSurvivesBarItemsAtSpeedOne` (`CYLSearchExampleSearchBarTests.swift:684`): a `CYLTagButton` with style speed 3 keeps 3 next to bar items at speed 1, also with loops, and `resetAnimationSpeed()` returns to 3. No reload (3/3): `testSpeedOnlyChangeKeepsTheLoadedAnimationView` (line 629) extended: speed back to 1 without loop keeps the same `animationView` instance.
  - Suite: 201 tests, 0 failures (before four warning fixes in tests and the app delegate; `build-for-testing` passes after them, the suite was not re-run). Analyze (3/3): exit 0, no warnings in `Sources/`, 49 elsewhere; `CYLContactTagEditorViewController.swift:259` (`contentEdgeInsets`) left to the iOS owner.
  - Item 6, React Native (Release) and Flutter (debug) on iOS at these pins: both build and run. Discover topics draw Liquid Glass but are nearly invisible on the white page (a faint halo, no tint); recent searches and the contact tag editor are flat white with a light border; no selected tag could be reached. Sent to the iOS owner as text. Cause (code reading): the bridges call `CYLSearchTagListStyle.applyBackgroundStyle(named:to:)`, which only switches `backgroundStyle` and keeps the flat white appearance, so the glass tint is white at 75% on white; `CYLAnimatedItemView`'s default frosted tint (`dea0951e`) applies only when the host sets no color. Missing 10: the suite re-run after the warning fixes and the glass fix (next entry).

## TODO (2026-11-25, `feat/harmonyos-parity`, chenyilong-3e): Liquid Glass tags and the search bar lose their color, border and corners in Flutter on Android; the hot icon of Discover is too small

- Sweep (2026-12-09): the hot icon (`FlutterCylsearchPlugin.kt`) and the Android glass background are fixed. Left (this Mac): the React Native contact tags pages stay white in dark mode (`ContactTagsDemo.tsx`), the Flutter secondary text color is unreadable on dark (`contact_tags_page.dart`).
- **Prompt (verbatim)**: "经测试发现液态玻璃的cylanimateditemview 在 flutter 丢失了背景颜色， 丢失了边框，圆角不可见。 searchbar 也存在相同问题。" / "seachbar 该问题测试页面为 discover页面。 经测试发现taglist 液态玻璃的tag 也就是 cylanimateditemview 在 flutter 丢失了背景颜色， 丢失了边框，圆角不可见。 searchbar 也存在相同问题。请修改cylanimateditemview默认样式解决该液态玻璃问题。 文档记录todo" / "还是该页面，底部 discover session里的 hot 图 icon太小， 无法识别。" / "flutter上使用的是Android端液态玻璃渲染， 可以看看Android是不是也有这样的问题。"
- **Prompt (English)**: testing found that the Liquid Glass `CYLAnimatedItemView` (the tags of the tag list) in Flutter lost its background color and its border, and its corners cannot be seen; the search bar has the same problem; the page is Discover. Change the default style of `CYLAnimatedItemView` to fix the Liquid Glass problem; record a TODO. On the same page the hot icon of the Discover topics is too small to recognize. Flutter uses the Android Liquid Glass renderer: check whether native Android has the same problem.
- **Reading so far (static, 2026-11-25)**:
  1. Android glass (CYLTabBarController `Example-Android/cylanimateditem`, `CYLAnimatedItemBackgroundRenderer.kt`, `CYLLiquidGlassView.kt` at `dea0951e`): when the glass is drawn the flat fill is made transparent and the tint is the host color at 75% alpha. The tags' host color is the flat default (white), so on a white page the tint is white on white. The glass blurs `rootView` as its backdrop; inside a Flutter platform view that root is the platform view's own container, not the Flutter page, so the blur shows nothing and the glass highlight is drawn only when the backdrop was drawn: no visible edge, so the capsule corners disappear.
  2. The default frosted tint of `dea0951e` applies only when the host sets no color, so it does not help a host that keeps the flat white.
  3. This repository's Android search core: `CYLSearchTagListStyle.applyBackgroundStyle` (android/merged/cylsearch, `CYLSearchTagListStyle.kt`) still says "Android has no glass material" and sets nothing; the Flutter Android plugin does not read `backgroundStyle`; the pins are tab bar `b4299707` (before `dea0951e`).
  4. Hot icon: `applyGrid` sets `imageSize` 0 (the image at its own size); the Flutter Android plugin decodes `discover-hot.png` without a density suffix, so the bitmap is drawn at its pixel size scaled from 160 dpi: small.
- **Measured (2026-11-25, Android emulator, Flutter example)**: no glass is drawn on Android at all (the Flutter Android plugin ignores `backgroundStyle`; `applyBackgroundStyle` is a no-op; ClassifyMenu Android `04b39e26` has no `backgroundStyle`), so glass and flat look the same: topic grid tags have no fill, border or capsule; recent tags are white on the near-white page; the search field has no fill and only its two end arcs show; the hot icon is about 11 x 7 dp. The static reading above about the glass tint and the platform-view backdrop is unproven (no glass path runs).
- **Agreed order (with the iOS owner session, 2026-11-25)**: (1) this session fixes the flat defects in `android/merged/cylsearch` and the Flutter Android plugin, no pin change; (2) when ClassifyMenu calls its pair FINAL, the iOS owner moves the iOS pins and `cyl.tabbar.commit` in one push and tells this session; (3) this session then moves the Android ClassifyMenu pin and the `cyldeallocblockexecutor` (1.4.0) entry of `libs.versions.toml` with the Android `backgroundStyle` wiring, in one push after it. ClassifyMenu's Android list glass is a tint, a 1 dp rim and a default frosted fill (no sampled blur), so a `CYLAnimatedItemView` default change is decided only after that is seen on the emulator.
- **Example toggle (owner request)**: Flutter Discover has a Liquid Glass / Flat switch below the loop row showing "Style: ..." (four languages); native Android Discover has the same switch (not run: the native example fails on `style/AppTheme` of `sample-materialsearchview`, unrelated).
- **Flat look fixed on Android (2026-11-25, Flutter example on the API 35 emulator, debug build)**: the search field's border was clipped because the bar embedded in the Flutter plugin's Toolbar kept 6 dp vertical insets (48 dp in a 44 dp slot); `embedInToolbar` now uses 4 dp, and the bordered field takes the iOS `.systemBackground` fill and `.separator` border (not caused by `e3b4686`: the plugin never uses `CYLSearchNavigationBar`). Recent tags: the iOS separator border. Hot icon: the Flutter Android plugin loads the `2.0x/` and `3.0x/` asset variants by density, so the badge is 30 x 18 dp as on iOS (was about 11 x 7). Kept as on iOS: the Discover grid topics are plain titles (no fill, border or capsule in the flat look), no 20 dp default image size (it would distort the badge). Tests: `:cylsearch:testDebugUnitTest` 102 run, 1 failure (`CYLSearchBarEmbedInToolbarTest.embeddedBarAsksForTheWholeWidthLeftBesideTheBackArrow`, 1008 of 1024, fails the same without this change: TODO), the 16 tests of `e3b4686` compile and pass, 3 new tests pass (Robolectric needs JDK 17 from `~/.gradle/jdks`; Android Studio's JDK 25 fails it). Glass is still not drawn on Android (step 3 of the agreed order). Screenshots not committed (the owner's batch takes the labeled ones).
- **CYLAnimatedItemView default (2026-11-25)**: the iOS owner made `applyBackgroundStyle(named:to:)` give glass tags a `.clear` fill (local, not pushed). Checked: at tab bar `55cb498d` `CYLAnimatedItemBackgroundRenderer.glassTint(_:)` defaults only on `nil`, and ClassifyMenu `0b25256` passes the non-optional `appearance.backgroundColor` (`CYLTagButton.swift:1067`), so `.clear` gives no tint at all. Spec sent to the PR #824 owners (both `Mac-CollectionViewClassifyMenu文件夹` sessions): a fully transparent host color draws the default frosted tint like `nil`, on every platform, with tests, in the FINAL pin pair. TODO: verify at the final pins on iOS (RN, Flutter) and Android.
- **Upstream done (2026-11-25)**: CYLTabBarController `4980ef65` (`feat/harmony-animated-item-engines`, by a ClassifyMenu session): a Liquid Glass item whose host color is nil or fully transparent draws the default frosted tint (225, 222, 220 at 0.5; white 0.14 in dark mode) on iOS, Android, HarmonyOS and the mini program; tests: iOS `testAClearColorMeansNoColorAndGetsTheDefaultFrostedTint` (10 pass), mini program 172/172, Android and HarmonyOS static. It rides in the FINAL pin pair. Update: the PR #824 coordinator added the HarmonyOS rule `cylAnimatedItemGlassTintColor` (node 61/61) and doc comments in `a4fcb998`; iOS framework suite 264 tests, 0 failures; mini program 172/172; Android static. Minimum tab bar pin: `a4fcb998`. TODO: after the pin move, check the glass tags on iOS (RN, Flutter) and Android.
- **Pin move, Android part (2026-11-25)**: FINAL pair ClassifyMenu `8cd4efa` + CYLTabBarController `235f6e96` (contains `a4fcb998`), Dealloc `4276a6da`. The iOS owner pushed the iOS pins and `cyl.tabbar.commit` in `85f5d44`. This commit: `cyl.classifymenu.commit`; `libs.versions.toml` `cyldeallocblockexecutor` (the commit CYLTabBarController's own catalog uses, `c85c10c0`) and the JitPack group for it; the HarmonyOS and mini program tab bar and ClassifyMenu pins. Android `CYLSearchTagListStyle` gains `tagBackgroundStyle` and `applyBackgroundStyle(name, style)`; as iOS at `85f5d44`, glass tags get a clear fill (the library's default frosted tint draws), a selected tint at 30% and no border, and `applyBackgroundStyle` sets `CYLMenuStyle.backgroundStyle`; the Flutter Android plugin reads `backgroundStyle`. ClassifyMenu `8cd4efa` deleted `CYLTagCornerRadiusSquare` on Android (0 is square now): `CYLSearchBarView` uses 0. The Android example was missing two imports and did not compile: fixed. Tests (Mac, JDK 17): Android `:cylsearch:testDebugUnitTest` 105 run, 1 failure (the known `embeddedBarAsksForTheWholeWidthLeftBesideTheBackArrow`), `:app:assembleDebug` builds; mini program sync + `npm test` 130/0; HarmonyOS host logic 72/0; alignment Android 100/100. TODO: HarmonyOS `sync-sub-repositories.py` fails here when it fetches a commit into its temp repos (git exit 128): Windows batch; glass check on the iOS simulator (RN, Flutter) and the Android emulator.
- **Pin move to the newer pair (2026-11-25)**: ClassifyMenu `755aa30` + CYLTabBarController `11fc94be` (Dealloc `4276a6da`) supersede `8cd4efa` + `235f6e96`, after the owner's content-inset request (a Liquid Glass tag has 14 between its border and title; flat unchanged). Prompt (ClassifyMenu session, verbatim): "New pair for the CYLSearchViewController pins: ClassifyMenu 755aa30 + CYLTabBarController 11fc94be (Dealloc 4276a6da)". Same order: the iOS owner moves the iOS pins and `cyl.tabbar.commit`, this session the Android ClassifyMenu pin and the HarmonyOS and mini program pins. Tests (Mac, JDK 17, clean build: a stale Kotlin incremental cache gave false "unresolved reference" errors in ClassifyMenu's library after the checkout moved): Android unit 105 run, 1 failure (the known `embeddedBarAsksForTheWholeWidthLeftBesideTheBackArrow`), `:app:assembleDebug` builds; mini program sync + `npm test` 130/0; HarmonyOS host logic 72/0. No Android API change needed (ClassifyMenu changed only `CYLTagButton.kt`).
- **ClassifyMenu `ca04a77` (2026-11-25)**: the iOS owner moved the iOS pins and `cyl.classifymenu.commit` in `1e411ad` (tab bar stays `11fc94be`); this session moves the HarmonyOS and mini program `collectionViewClassifyMenuCommit`. The library change is iOS-only (header, fold, More and clear icons default to `.label` with vector icons) plus the Windows session's Android header arrow PNGs (`c99a4447`). Tests (Mac, clean Android build): Android unit 107 run, 0 failures (`embeddedBarAsksForTheWholeWidthLeftBesideTheBackArrow` passes now), `:app:assembleDebug` builds; mini program sync + `npm test` 130/0; HarmonyOS host logic 72/0.
- **SHA2 pair (2026-11-25)**: ClassifyMenu `603592b` + CYLTabBarController `230b5266` (built-in default tint, resettable colors, stack divider). The iOS owner moved the iOS pins and both gradle pins in `29c9529`; this session moves the HarmonyOS and mini program pins. Tests (Mac, clean Android build): Android unit 107/0, `:app:assembleDebug` builds; mini program sync + `npm test` 130/0; HarmonyOS host logic 72/0.
- **TODO: RN and Flutter iOS Discover bars, light and dark (2026-11-25)**: owner directive via the iOS owner session (verbatim): "将该searchbar修改应用到所有平台iOS android 鸿蒙 rn flutter 小程序" (EN: apply this search bar change to every platform: iOS, Android, HarmonyOS, RN, Flutter, mini program). iOS is done (`2e7b935`). This session: run the RN and Flutter examples on iOS at ClassifyMenu `603592b` + tab bar `230b5266`, light and dark, and screenshot the Discover bars (camera icon visible in dark, divider visible, placeholder readable, glass tags visible); this also closes the open RN/Flutter iOS glass check. Then the Android unit tests on the Mac after the Windows session's push. First run (Sonnet subagent, own simulator FC87AF29, RN Release and Flutter Debug at `480ae3a`): glass tags, camera icon (dark), divider and HOT icon pass in RN light/dark and Flutter light. Gaps found and fixed here: the RN and Flutter Discover bars had no placeholder (iOS: the first topic, also searched when Search is tapped with an empty field): added; the Flutter example had only a light theme, so its native views never went dark: `darkTheme` added. The iOS owner then pinned `CYLDeallocBlockExecutor` 4276a6da in both example Podfiles (a clean `pod install` failed without it). DONE (second run at `8684790`): RN Release and Flutter Debug, light and dark, all pass: camera icon, divider, placeholder (the first topic, grey and legible), glass tags (fill, edge, rounded), HOT icon; the Flutter example now really goes dark. Screenshot: [RN and Flutter Discover, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261125-rn-flutter-discover-light-dark-at-8684790.png). Still open: the Android unit tests on the Mac after the Windows session's push.
- **TODO: pin ClassifyMenu `05ba8abb` (2026-11-25)**: the iOS owner session pushed `35bb62a` with the new pair ClassifyMenu `05ba8abbe49e53f2e3eebc4c7ca7d89bc83cf53d` + tab bar `230b5266` + Dealloc `4276a6da` (iOS Podfiles, gradle.properties). Request (verbatim): "Please, when idle and in one batch: RN + Flutter iOS pod install at the pin and a light/dark Discover check (CYLSearchTagListStyle.applyDefaults now sets the list background clear), plus the Android unit tests on the Mac for the Windows push if it is there." This session: move the HarmonyOS and mini program ClassifyMenu pins to `05ba8abb` (its bundled tab bar is still `230b5266`); Android clean build, unit tests and `:app:assembleDebug` (includes the Windows push `c306e74`); mini program sync + tests; HarmonyOS host logic; RN Release and Flutter Debug on iOS, light and dark, with a screenshot. Results so far (Mac): Android clean build, `:cylsearch:testDebugUnitTest` 112/0 and `:app:assembleDebug` builds (includes `c306e74`); mini program sync at `05ba8abb` + `npm test` 132/0. HarmonyOS host logic first failed after `b4e7db6`: the pure logic part of `CYLSearchBarView.ets` now holds a `$r(...)` colour constant (no host `$r`), and the divider item now pads 8 vp (as Android `DIVIDER_GAP`) while the host test still expected 0. Fixed in the harness (a `$r` stub, the divider expectation 8) and the stale doc comment; host logic 72/0. DONE: RN Release and Flutter Debug on iOS at `e0d490c` (clean `pod install`, Podfile.lock ClassifyMenu `05ba8abb`), light and dark, all pass: camera icon, divider, placeholder, glass tags, HOT icon, Flutter dark; the clear list background leaves no opaque block behind either tag list. Screenshot: [RN and Flutter Discover at e0d490c, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261125-rn-flutter-discover-light-dark-at-e0d490c.png).
- **TODO: unified repin ClassifyMenu `0de4546b` + tab bar `09bde3ca` (2026-11-25)**: the iOS owner session pushed `82d7fe2`. Request (verbatim): "Please, one batch when idle: RN (Release) + Flutter (Debug) iOS clean pod install at this pin, light/dark Discover check (new default section card style + tail icon default), and Android on the Mac (:cylsearch:testDebugUnitTest + :app:assembleDebug) at 82d7fe2. Commit regenerated Podfile.lock files of the Flutter/RN examples if they are tracked. No CI wait." This session: also move the HarmonyOS and mini program pins (still at `05ba8abb` + `230b5266`), checking which tab bar commit ClassifyMenu `0de4546b` bundles; Android clean build + tests; mini program sync + tests; HarmonyOS host logic; RN/Flutter iOS light and dark with a screenshot; commit the example Podfile.lock files. Results (Mac): Android clean build at `0de4546b` + `09bde3ca`: `:cylsearch:testDebugUnitTest` 114/0, `:app:assembleDebug` builds. Mini program: with tab bar `09bde3ca` the pin guard test fails ("the synced CollectionViewClassifyMenu package has cyl-animated-item at the pinned CYLTabBarController commit": `0de4546b` bundles `230b5266`), so HarmonyOS and the mini program stay on the matched pair `0de4546b` + `230b5266` (ClassifyMenu's own pin); mini program 133/0, HarmonyOS host logic 72/0. A single tab bar pin on every platform needs a ClassifyMenu commit that re-vendors `cyl-animated-item` at `09bde3ca`. DONE: RN Release and Flutter Debug on iOS at `130eca8`, clean `pod install --repo-update` (Podfile.lock: ClassifyMenu `0de4546b`, tab bar `09bde3ca`, Dealloc `4276a6da`; both example locks committed), light and dark: camera icon, divider, placeholder, glass tags, HOT icon, icon-only chevron tail control, Flutter dark all pass. Design notes for the owner (not defects): the new default section card (Recent searches) is opaque (white / about #1C1C1E, about 8 pt corners, no edge), so it sits as a block behind the glass tags, and in Flutter dark it barely separates from the #121218 page; Discover has no card; RN shows the gradient page, Flutter a flat page. Corrections from the iOS owner session: the opaque card predates `374b218`/`567bfa2`/`e1ae73e`, where `applyDefaults` and `applyBackgroundStyle(named: "liquidGlass")` set `sectionBackgroundStyle = .liquidGlass` (the glass board), so the next RN/Flutter iOS batch (with the next change) should show a glass card; the Flutter gradient page is the Windows session's example. The Windows session's `47ad3ad` (merged in `6d9f059`) moved HarmonyOS and the mini program to `0de4546b` + `09bde3ca`, superseding `1879627`; at that pin the mini program is 132/1, the one failure being the pin guard (ClassifyMenu's shipped `miniprogram_dist/cyl-animated-item/COMMIT` is still `230b5266`), which the ClassifyMenu sessions fix. Simulator FC87AF29 shut down after the runs (rule `041477e`). Screenshot: [RN and Flutter Discover at 130eca8, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261125-rn-flutter-discover-light-dark-at-130eca8.png).
- **TODO: final pin pair ClassifyMenu `22c9f5ca` + tab bar `6f563ef4` (2026-11-25)**: the iOS owner session pushed `69fa922` (all platforms on ClassifyMenu `22c9f5caaa7e89c7a098c7f4286ed48b0e9829aa` + CYLTabBarController `6f563ef4f34bcde96f10022d3f0d5f949a7c3a62` + Dealloc `4276a6da`). Request (verbatim): "Please, one batch when idle, at 69fa922: RN (Release) + Flutter (Debug) iOS clean pod install, light/dark Discover (glass board card, gradient, icon lift in dark), Android on the Mac (:cylsearch:testDebugUnitTest + :app:assembleDebug); commit the example Podfile.lock files; stop the simulator and app afterwards." This session also runs the mini program and HarmonyOS host tests at the pin. DONE (Mac): Android clean build `:cylsearch:testDebugUnitTest` 114/0, `:app:assembleDebug` builds; mini program 133/0 (the pin guard passes now); HarmonyOS host logic 72/0. RN Release and Flutter Debug on iOS at `fd4df62`, clean `pod install --repo-update` (Podfile.lock: ClassifyMenu `22c9f5ca`, tab bar `6f563ef4`, Dealloc `4276a6da`; both example locks committed), light and dark: camera icon, divider, placeholder, glass tags, HOT, glass board behind Recent searches (translucent, light edge), gradient page in both apps, icons lifted to white in dark, Flutter dark: all pass. The Discover tag list has no board in either app: by design, the same on iOS (the iOS owner session): the topic grid is `CYLMenuStyle.gridStyle(itemsPerRow:)`, a `.plain` section preset; a glass board there (`sectionStyle .insetGrouped` + `sectionBackgroundStyle .liquidGlass`, every platform in one change) waits for an owner decision. Apps terminated and simulator FC87AF29 shut down. Screenshot: [RN and Flutter Discover at fd4df62, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261125-rn-flutter-discover-light-dark-at-fd4df62.png).
- **TODO: pin pair ClassifyMenu `6a2fbf25` + tab bar `08343e9f` (2026-11-26)**: the iOS owner session pushed `82d77da` (all platforms on ClassifyMenu `6a2fbf2589393d8e563ab7775a934db97167f39d` + CYLTabBarController `08343e9f76d609e1a8c0b45c01fd31a0b7a1e5bc` + Dealloc `4276a6da`). Request (verbatim): "One batch when idle at 82d77da: RN (Release) + Flutter (Debug) iOS clean pod install, light/dark Discover, Android on the Mac (:cylsearch:testDebugUnitTest + :app:assembleDebug incl. the new backdropSource plate); commit the example Podfile.lock files; stop the simulator and app afterwards." This session also runs the mini program and HarmonyOS host tests. DONE (Mac): Android clean build `:cylsearch:testDebugUnitTest` 114/0, `:app:testDebugUnitTest` 15/0 (incl. 2 `CYLBackdropSourceTest`), `:app:assembleDebug` builds with the backdropSource plate; mini program 133/0; HarmonyOS host logic 72/0. RN Release and Flutter Debug on iOS at `eba8603`, clean `pod install` (Podfile.lock: ClassifyMenu `6a2fbf25`, Flutter tab bar `08343e9f`, RN vendor checkout `08343e9f`, Dealloc `4276a6da`; both example locks committed), light and dark: camera icon, divider, placeholder, glass tags, glass board behind Recent searches, gradient page, white icons in dark, HOT, Flutter dark: all pass. Apps terminated, simulator FC87AF29 shut down. Screenshot: [RN and Flutter Discover at eba8603, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261126-rn-flutter-discover-light-dark-at-eba8603.png).
- **TODO: ClassifyMenu `1207883c` + tab bar `08343e9f` (2026-11-26)**: the iOS owner session pushed `a5fa93f` (all platforms on ClassifyMenu `1207883c146511a0a4ab5fd0b2280656e22aee5f` + CYLTabBarController `08343e9f` + Dealloc `4276a6da`). Request (verbatim): "When idle, one batch at a5fa93f: RN (Release) + Flutter (Debug) iOS clean pod install, light/dark Discover, Android on the Mac (:cylsearch:testDebugUnitTest, :app:testDebugUnitTest, :app:assembleDebug), mini program npm test; commit the example Podfile.lock files; stop the app and the simulator after." This session also runs the HarmonyOS host tests. DONE (Mac): Android clean build `:cylsearch:testDebugUnitTest` 114/0, `:app:testDebugUnitTest` 15/0, `:app:assembleDebug` builds; mini program 133/0; HarmonyOS host logic 72/0. RN Release and Flutter Debug on iOS at `64d1500`, clean `pod install --repo-update` (Podfile.lock: ClassifyMenu `1207883c`, Flutter tab bar `08343e9f`, RN vendor checkout `08343e9f`, Dealloc `4276a6da`; both example locks committed), light and dark: camera icon, divider, placeholder, glass tags, glass board, gradient page, icons, HOT, Flutter dark all pass. Bug found (Flutter example, seen in the last three runs): when Discover first opens, the back button sits flush with the left edge, clipped, and the search bar starts about 47 px early; the next layout pass (an appearance change) corrects it; RN does not show it (fifth panel of the screenshot); file and line not found. Minor: Flutter light shows a white status bar on the pale gradient. Apps terminated, simulator FC87AF29 shut down. Screenshot: [RN and Flutter Discover at 64d1500, light and dark, Flutter first layout](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261126-rn-flutter-discover-light-dark-at-64d1500.png).
- **TODO: verify the Flutter iOS first-layout and status bar fix `316a2cd` (2026-11-26)**: the Windows session (forwarded by the iOS owner session) pushed `316a2cd`. Request (verbatim): "Please verify on the iOS simulator in your next RN/Flutter iOS batch (pull first, Flutter Debug, clean build): 1) Discover first open, FRESH launch, light and dark: back button inset from the left edge, search bar at the same x as after an appearance change, no second layout pass (fix: new CYLFlutterNavigationBarContainer in ios/.../FlutterCylsearchPlugin.swift wraps the core nav bar, re-sets its items once it has a window, lays out again on window/safe-area/next-turn changes). If it still fails, send them the first-open nav bar layoutMargins and safeAreaInsets. 2) Status bar: dark text over the pale light gradient, light text over the dark gradient, on the Flutter tabs and on Discover (cylStatusBarStyle in example/lib/main.dart). Report to winsCYLSearchViewController with a labelled screenshot; stop the app and simulator afterwards. No CI wait." Run now as a Flutter-only check. Result at `aa6b813` (clean Flutter Debug build, fresh launches): status bar PASS (dark text on the light gradient, light text on the dark one, on the List and Tag style tabs and on Discover); first open FAIL in light (twice) and dark: back button at x 0 (clipped), search field 48 px left of its position after an appearance change. Diagnosis (temporary logging on the Mac, not committed): the bar's layout margins (8), safe area (0) and width (402 pt) are the same before and after the appearance change, and `setItems(items)` with the same array is a no-op; the bar enters the window while Flutter's route transition still moves it (window x 20.8 to 26.9 pt, 0 after about 200 ms) and lays its items out from that position once. Fix in `CYLFlutterNavigationBarContainer` (FlutterCylsearchPlugin.swift): a display link watches the view's window x after `didMoveToWindow` until it is steady for 3 frames (at most 120), then sets the items again (empty, then the items) and lays out; the no-op re-set is removed. Verified: three fresh launches (light, dark, light) put the back button at 16 pt, the same as after an appearance change. Simulator FC87AF29 shut down. Screenshot: [Flutter Discover first open, before and after](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261126-flutter-discover-first-open-nav-bar-fix.png).
- **TODO: ClassifyMenu `c0b183de` batch (2026-11-26)**: the iOS owner session pushed `7a79dca` (all platforms on ClassifyMenu `c0b183de12c62c8b0b575b5a9ff0613f9a970468` + tab bar `08343e9f` + Dealloc `4276a6da`). Request (verbatim): "When idle, one batch at 7a79dca: RN (Release) + Flutter (Debug) iOS clean pod install, light/dark Discover (headers now 17 pt semibold, untinted board; also the Flutter first-open nav bar fix), Android on the Mac (:cylsearch:testDebugUnitTest, :app:testDebugUnitTest, :app:assembleDebug), mini program npm test; commit the example Podfile.lock files; stop the app and the simulator after." This session also runs the HarmonyOS host tests. DONE (Mac): Android clean build `:cylsearch:testDebugUnitTest` 114/0, `:app:testDebugUnitTest` 15/0, `:app:assembleDebug` builds; mini program 133/0; HarmonyOS host logic 74/0. RN Release and Flutter Debug on iOS at `bdb7c58`, clean `pod install --repo-update` (Podfile.lock: ClassifyMenu `c0b183de`, tab bar `08343e9f` (Flutter lock, RN vendor checkout), Dealloc `4276a6da`; both example locks committed), light and dark: camera icon, divider, placeholder, glass tags, semibold section headers at tag-text size, board translucent with no tint of its own (judged by eye), gradient page, icons, HOT, Flutter dark: all pass. Flutter first open after a fresh launch: back button left edge 66 px (light) and 67 px (dark), the same as after an appearance change, so the `852c5f3` fix holds. Apps terminated, simulator FC87AF29 shut down. Screenshot: [RN and Flutter Discover at bdb7c58, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261126-rn-flutter-discover-light-dark-at-bdb7c58.png).
- **TODO: navigation field preset on RN and Flutter iOS (2026-11-26)**: owner order via the iOS owner session: no system search bar; every search or text field is CYLSearchBarView with the navigation field preset (Discover look: bordered capsule radius 18, soft shadow, no magnifier, opaque white/black fill). iOS bridges `3663529`, Windows examples `efc8fe1`. Request (verbatim): "Please run your ONE batch on RN (Release) and Flutter (Debug) iOS, light and dark: contact tags remark screen name field and Edit Tags search must look like the iOS Discover bar (capsule, opaque fill, no magnifier); also Android-on-Mac/mini program/Harmony host tests if you run them anyway. Report failures with the screen; no CI wait, stop your simulator after." DONE (Mac, at `c15c178`): Android clean build `:cylsearch:testDebugUnitTest` 115/0, `:app:testDebugUnitTest` 15/0, `:app:assembleDebug` builds; mini program 138/0; HarmonyOS host logic 78/0. RN Release and Flutter Debug on iOS, clean `pod install --repo-update` (Podfile.lock unchanged: ClassifyMenu `c0b183de`, tab bar `08343e9f`), light and dark: the remark name field, the Edit Tags search and the editing bar ("Tag name" + Add) all have the Discover look (capsule, border, opaque white/black fill, soft shadow, no magnifier). Bug found and fixed (RN only): after Discover had been shown, Fabric recycled the Discover bar's native view and the other fields showed Discover's round back button and were narrower; `CylsearchBarView.mm` `updateProps` created the navigation bar but never removed it. Fix: when `embedsInNavigationBar` turns off or `showsBackButton` changes, drop the navigation bar and start from a plain bar (as at init). Verified in RN Release, dark and light: no stray back button (fields at x 36 pt, editing bar at 28 pt), Discover keeps its back button both times. Example notes, not field defects: the RN contact tags pages stay white in dark mode (dim "Recent" header), Flutter's "Tags" and "My Tags" labels are dim on the dark gradient, and the remark field starts at x 44 pt in Flutter vs 36 pt in RN. Simulator FC87AF29 shut down. Screenshot: [navigation field preset, RN and Flutter, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261126-rn-flutter-navigation-field-preset-light-dark.png).
- **TODO: default search button, focus rule, keyboard, Dealloc `eab21d10` on RN and Flutter iOS (2026-11-26)**: the iOS owner session pushed `8a0bfc7` (owner-ordered). Request (verbatim, summary of the message): "for your next RN (Release) + Flutter (Debug) iOS batch, light and dark: (1) CYLSearchBarView default search button ... Expect every field in the contact tags examples (remark name, Edit Tags search) to show a \"Search\" text button now. (2) Auto-focus rule: `focusesOnAppear` focuses only on a second-level or deeper page ... (3) Keyboard: the bar hides the keyboard for any touch outside it while editing ... (4) Pins: the three iOS Podfiles ... now pin CYLDeallocBlockExecutor eab21d10f8e80ccee67e6e74271cd5bc6ff9a50e ... Please check in the batch: the RN/Flutter bar still renders (no crash from the new dependency), the default button shows, and tapping outside while the keyboard is up hides it (use axe if you can). Report failures with the screen; stop your simulator after." This session also runs Android on the Mac, the mini program and HarmonyOS host tests, and commits the example Podfile.lock files. DONE (Mac, at `39d7895`): Android clean build `:cylsearch:testDebugUnitTest` 129/0, `:app:testDebugUnitTest` 15/0, `:app:assembleDebug` builds; mini program 154/0; HarmonyOS host logic 90/0. RN Release and Flutter Debug on iOS, clean `pod install --repo-update` (Podfile.lock: Dealloc `eab21d10`, ClassifyMenu `c0b183de`; both example locks committed), light and dark: no crash with the new dependency; the remark name field and the Edit Tags search show the built-in "Search" button; auto-focus only on the second-level Discover page (the only page passing `focusesOnAppear`), not on the first-level tabs; a tap outside the bar hides the keyboard (first- and second-level Discover, remark name, Edit Tags search); the return key is the search key. Not tried: the editing bar keeping the keyboard. Defect (both apps, light and dark): first-level bars (List style and Discover tabs) and the second-level Discover bar show two "Search" buttons, the example's own item and the built-in one; on the RN Discover tab the example's is squeezed to about 13 pt (a clipped "S"); the examples should drop their own Search item, or the built-in button should step aside when the host adds one. Example notes: the RN contact tags page stays white in dark, Flutter's "Tags ›" label is nearly invisible in dark. Simulator FC87AF29 shut down. Screenshot: [built-in Search button, auto-focus, keyboard](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261126-rn-flutter-default-search-button-keyboard.png).
- **TODO: rerun after the examples drop their own Search item (2026-11-26)**: decision (owner rule, example-demos.md rule 9): the examples drop their own item, the built-in button stays; Windows `489c27c`, iOS wiring `5eaf047`. Request (verbatim): "Please rerun the RN (Release) + Flutter (Debug) iOS batch on the current head (e1b747e or later): expect ONE button per bar, no squeezed \"S\", and the new iOS wiring from 5eaf047 (Flutter showsSearchButton/searchButtonStyle/searchButtonTitle/hasSearchButtonHandler with the native->Dart call didTapSearchButton; RN props of the same names and event onSearchButtonTap): the icon style shows a black capsule with an equal 4 pt gap above/below/right; tap with a handler sends the event to JS/Dart. Also check the editing bar keeps the keyboard after a name is added (not tried last time). Stop your simulator after." DONE (Mac, at `67baba5`): Android clean build `:cylsearch:testDebugUnitTest` 137/0, `:app:testDebugUnitTest` 15/0, `:app:assembleDebug` builds; mini program 162/0; HarmonyOS host logic 102/0. RN Release and Flutter Debug on iOS, clean `pod install` (example Podfile.lock files unchanged), light and dark: exactly one search button on every bar (List style, Tag style, Empty results, Discover tab, second-level Discover, remark name, Edit Tags search; RN also the Search bar tab), no clipped "S"; icon style on the Discover bars: capsule 28 pt high, black with a white magnifier in light, white with a black magnifier in dark, gaps above, below and right equal: 12 px (4 pt) from the border's outer edge, 9 px (3 pt) from its inner edge; tapping it runs the example handler (first level pushes the second-level page with the text; second level runs the search, RN adds it to Recent, Flutter also shows a "Searching" snackbar); editing bar: after Add the tag is added, the field clears and keeps focus (the soft keyboard is hidden in this run because `axe type` sends hardware keys, so focus was the check), and an outside tap does not end editing. Not checked: the Flutter "Search bar" tab (the raised plus button did not respond to taps in this run; cause unknown), the text-style button taps. Notes: the RN Discover tab bar has no camera while Flutter's has one; RN contact tags pages stay white in dark. Simulator FC87AF29 shut down. Screenshots: [one search button per bar](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261126-rn-flutter-one-search-button-light-dark.png), [icon button close-up](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261126-rn-flutter-icon-search-button-closeup.png).
- **TODO: rule 10, first-level search bar push, on RN and Flutter iOS (2026-11-26)**: the iOS owner session pushed `24a58bd` (core + examples) and `fd5745d` (bridges, not compiled by them). Request (summary of the message, verbatim parts quoted): "For your next RN (Release) + Flutter (Debug) iOS batch, light + dark ... Expected on a Flutter/RN tab root with pushesOnTap: a tap on the field does NOT focus; Dart/JS pushes the second-level page; on that page the bar focuses itself (pageDepth 1) with the Search key; the first-level bar never takes focus ... Please also pod install on both examples after pulling ... Report failures with the screen; stop your simulator after." Reference: the native iOS example screenshot `docs/assets/ios-iphone18pro-sim-ios27.2-20261126-first-level-search-bars-stitched.png`. DONE (Mac, at `2bff405`): Android clean build `:cylsearch:testDebugUnitTest` 142/0, `:app:testDebugUnitTest` 15/0, `:app:assembleDebug` builds; mini program 163/0; HarmonyOS host logic 105/0. RN Release and Flutter Debug on iOS: both bridges compile, clean `pod install` (example Podfile.lock files unchanged); light and dark, on the List style, Tag style, Empty results and Discover tabs: a tap on the first-level field pushes the second-level page and the first-level field never takes focus (it stays a button in the accessibility tree); the second-level page focuses its bar by itself with the Search return key (keyboard seen in the accessibility tree; the headless simulator has a hardware keyboard attached, so the soft keyboard is not drawn); back returns to an unfocused first-level bar; the built-in search button on a first-level bar pushes as well. Defect (RN only, light and dark): on first display the Discover tab's first-level bar has no camera item (field 282 pt wide); it appears after a push and back (241 pt), Flutter always shows it. Differences from the native reference (example choices): the native first tab is a "Filter results" pill with an icon button, RN and Flutter use a text "Search" button; the native Discover bar uses a text button, RN and Flutter an icon button. Simulator FC87AF29 shut down. Screenshot: [first-level push, RN and Flutter, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261126-rn-flutter-first-level-push-light-dark.png).
- **TODO: fix the RN first-display camera defect (2026-11-26)**: the iOS owner session asked (verbatim): "Yes, please fix the RN first-display camera defect (items missing on the first props pass: look at the itemsJSON handling in CylsearchBarView.mm updateProps and whether the example passes items late; also check the same for the default search button group, since rebuildItemStack runs at init). You own that block, go ahead; keep the change small, push, and tell me the SHA." DONE: not a bridge or example issue. Temporary logging (not committed) showed the example sends the camera from its first render; the bridge's first props pass has no items (the bar is 0 wide), the second adds the camera to a bar already laid out at 370 pt; the camera button's width constraints are right (36), but the bar measured the item stack with `fittingSize(of:)`, whose `sizeThatFits` is UIView's default (the current bounds), so the stack kept its old width and squeezed the camera to 0 until a trait change (push and back) re-laid it out. Fix in the core (`CYLSearchBarView.swift`, accessory layout): the item stack is measured by its intrinsic size (computed from its items); other accessory views keep `fittingSize`. Verified, RN Release clean build: camera on first display in light and dark (field 241 pt, as after push and back); Flutter unchanged. Simulator FC87AF29 shut down. Screenshot: [RN Discover first display, before and after](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261126-rn-discover-first-display-camera-fix.png).
- **TODO: icon default and even divider gaps on RN and Flutter iOS (2026-11-26)**: Windows `83e1343` (Dart/TS defaults, examples), iOS `77a5193` (icon default) and `f778fd1` (even gaps beside the divider; native Discover: gaps 8/8/8). Request (verbatim): "For your next RN (Release) + Flutter (Debug) iOS batch, light + dark, please check: default search button is the black icon capsule everywhere except the remark name field (text); visible gaps camera | divider | capsule equal (RN/Flutter Discover bars); camera touch area still taps (36 pt); the RN first-display camera fix f3fd6a4 still holds with the hugging items. Report with screenshots; stop your simulator after." Result (Mac, at `b51cfac`): Android clean build `:cylsearch:testDebugUnitTest` 146/0, `:app:testDebugUnitTest` 15/0, `:app:assembleDebug` builds; mini program 168/0; HarmonyOS host logic 105/0. RN Release and Flutter Debug on iOS (example Podfile.lock files unchanged), light and dark: PASS: the icon capsule is the default on every bar (List, Tag, Empty, Discover, second-level Discover, Edit Tags, RN Search bar tab) and the remark name field keeps the text button; the RN first-display camera holds (`f3fd6a4`). FAIL: the Discover trailing gaps are unequal in both apps and modes: camera glyph to divider 32 px (10.7 pt), divider to capsule 25 px (8.3 pt); divider at 321 pt and capsule at 330 pt match the native numbers, but the camera item frame is 291 to 313 pt (22 pt, native 293 to 313) with the Lottie glyph about 17 pt wide inside it, so the visible gap on the camera side is about 2.7 pt wider. FAIL: the camera's touch area spans about 291 to 320 pt: it grows to the right only, not to the left, and does not reach 36 pt (a tap 6 pt left of the glyph does nothing). Simulator FC87AF29 shut down. Screenshots: [icon default](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261126-rn-flutter-icon-default-divider-gaps.png), [trailing group gaps](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261126-rn-flutter-discover-trailing-group-gaps.png).
- **TODO: rerun the Discover trailing group and camera tap (2026-11-26)**: the iOS owner session fixed the camera touch area in the core (CYLSearchBarItemStack widens the row hit area by 8 pt each side) and assigned the unequal visible gap to the examples (camera item 22 pt with a ~17 pt glyph; Windows to size it). Request (verbatim): "Please rerun just the Discover trailing group + camera tap on RN and Flutter iOS when convenient (also pod install not needed)." Result at `669da7d` (clean builds, both apps, light and dark, both Discover bars): camera touch area fixed (taps 6 pt and 2 pt left of the glyph, at its centre and 6 pt right fire the camera; a field tap does not); gaps unchanged (camera glyph to divider 10.7 pt, divider to capsule 8.3 pt; glyph 17 pt in the 22 pt frame). Then Windows trimmed search_camera.json (`784aea4`) and the iOS owner copied it into the iOS bundle; request (verbatim): "Please rerun the Discover trailing-group check on RN (Release) and Flutter (Debug) iOS, light + dark, after a clean build so the new Lottie is bundled: expect camera glyph to divider within ~0.5 pt of divider to capsule, the camera tap area centred (6 pt left of the glyph hits it; my core fix 80d437a), and no regression of the first-display camera. Stop your simulator after." DONE (clean builds at `70930ca`, the trimmed search_camera.json (w = h = 36) bundled in both apps; both Discover bars, light and dark): camera glyph 21 pt; glyph to divider 26 px (8.7 pt), divider to capsule 25 px (8.3 pt): within 1 px; camera taps 6 pt and 2 pt left of the glyph, at its centre and 6 pt right fire the camera (the hit area starts about 7 pt left of the glyph), a field tap does not; one RN light tap 6 pt left missed once and fired on six reruns (not reproduced); the camera shows on first display in RN and Flutter. Simulator FC87AF29 shut down. Screenshot: [trimmed camera, trailing group](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261126-rn-flutter-trimmed-camera-trailing-group.png).
- **Plan**: (1) reproduce on the Android emulator: native Android example Discover and the Flutter example Discover (light page, glass on); (2) `CYLAnimatedItemView` default (CYLTabBarController, all platforms where it applies): a glass whose tint would be invisible on its page (no color, clear, or the flat white of the page) uses the default frosted tint, and the glass always draws its edge (the hairline highlight or the host border) so the shape and corners stay visible, also when the backdrop cannot be read (a platform view); (3) this repository: Android `applyBackgroundStyle` sets the glass style, the Flutter Android plugin passes `backgroundStyle`, the search bar field on Discover gets the same treatment; (4) hot icon: a default image size for tag images in the tag list style (the font's line height, about 20 dp / pt) on every platform, or the Flutter plugin decodes the asset at its real density; (5) pins moved together with ClassifyMenu (ClassifyMenu bundles the tab bar commit); (6) Android and Flutter Android screenshots before / after.
- **Acceptance**: 100 = on the Android emulator, native Android and Flutter Android Discover show glass tags and the search bar with a visible tint, border and capsule corners in light and dark, the hot icon at about 20 dp, tests for the tint and edge rules, labeled screenshots; 60 = the default style fixed in `CYLAnimatedItemView` with tests, and the Flutter Android glass visible.
- **Status**: TODO.

## Liquid Glass tags at the final pins: screenshots (2026-11-25, Mac session)

- ![Liquid Glass tags: Discover (light) and Edit Tags (dark)](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone-sim-ios27.2-20261125-glass-tags-light-dark.png) iOS, iPhone simulator, iOS 27.2, Xcode 27.2; commit 99a664d, 2026-11-25. ClassifyMenu 755aa30, CYLTabBarController 11fc94b. Discover tags (recent and topics) draw frosted glass from the one `backgroundStyle` parameter. In the contact tag editor the selected tags (Family, College Classmates) were green text on green glass with low contrast in dark mode; they now use label text.
- iOS suite at these pins: all green except one margin assertion that I fixed (passes alone); no full rerun after the contact editor text color change (a one-line example change).
- Not captured: a selected tag on Discover (no selection state reachable in that screen); RN and Flutter iOS at the new pins (chenyilong-3e).
- **Status**: DONE for iOS native; RN/Flutter check with chenyilong-3e.

## Tag list tint in dark mode (2026-11-25, Mac session)

- **Prompt (verbatim)**: "考虑复用 应用与tag相同的tint 处理折叠展开按钮，现在图片暗黑模式下 这个icon不可见/tmp/xpr/s-editor-dark-fixed.png 。且应用相同tint color在taglist的所有组件上。刷新删除按钮暗黑模式下下载的清晰度很低。你应该修改taglist核心代码完成暗黑模式tint相关逻辑处理，主要借助tint". English: reuse the tags' tint for the fold/expand button (its icon is invisible in dark mode), apply the same tint to every tag list component, the refresh and delete icons are blurry in dark mode; change the tag list core, mainly through tint.
- ![Tag list tint in dark mode: Discover and Edit Tags](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone-sim-ios27.2-20261125-taglist-tint-dark.png) iOS, iPhone simulator, iOS 27.2, Xcode 27.2; commit 0126fd5, 2026-11-25.
- **Done**: `CYLSearchTagListStyle.tagListTintColor` (.label, dynamic) and `applyTint(to:)` set the header title, clear button (vector SF Symbol "trash", template), refresh/More icon and fold chevron colors; the core defaults, the grid and the three iOS examples use it. The fold chevron, trash and refresh icons are visible and sharp in dark mode.
- **Not done**: the library (ClassifyMenu) still defaults to gray for the fold chevron and secondaryLabel for the More icon when a host does not set them; a library default that follows the view's `tintColor` is a ClassifyMenu change (message sent). The example's own sync button and the search field's camera icon in dark mode are not tag list parts.
- **Status**: DONE for iOS core + examples (full suite not rerun after this change).

- **Pin move to ClassifyMenu 570fc657 + CYLTabBarController 5a212de9 (2026-11-25)**: after the owner's "repin", for the long-press subtitle bubble, title wrapping and sections (`docs/instructions/example-demos.md`). Done here: Android (`cyl.classifymenu.commit`, `cyl.tabbar.commit`), HarmonyOS and mini program pins. PR #37 is not merged and iOS was never compiled, so repin again to its final hash. Tests: Android `:cylsearch` unit 107 run, the 10 known `CYLSearchViewQMUIPortTest` failures; HarmonyOS host logic 72/0; mini program `npm test` 130/0. HarmonyOS vendor sync now also copies `cyldeallocblockexecutor` (a stray `\r` in `sync-sub-repositories.sh` had broken the line). `TODO`: iOS Podfiles and the three `Podfile.lock` files (Mac session, `pod install`); the Flutter bridge for long press, wrapping titles and several sections.

- **Update (2026-11-25, Mac session)**: ClassifyMenu ca04a77 now defaults the header title, fold chevron, More icon and clear button to one dynamic tint (.label) with vector icons, so the core and the examples dropped their overrides (`applyTint`, `tagListTintColor`); same dark-mode result, screenshot replaced (commit 1e411ad). Pins: ClassifyMenu ca04a77 + tab bar 11fc94be; iOS suite 201/0. Android, HarmonyOS and the mini program defaults are still fixed grays (Windows follow-up).

## Search bar placeholder in dark mode (2026-11-25, Mac session)

- **Prompt (verbatim)**: "按照同样要求处理searchbar的core核心代码，应用tint处理暗黑模式下字看不清的问题 … 预期是无须example新增代码 seachbar core核心代码完成tint 的暗黑适配。更新searchbar后repin，并在本项目中在不改example的前提下重新测试这两个页面的显示效果。" English: do the same in the search bar core, tint for text that is hard to read in dark mode, no example code, repin after the update and re-test the two pages without changing the example.
- ![Search bar placeholder in dark mode: Discover and Edit Tags](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone-sim-ios27.2-20261125-searchbar-placeholder-dark.png) iOS, iPhone simulator, iOS 27.2, Xcode 27.2; commit 1003f9f, 2026-11-25.
- **Done**: the bar's default placeholder color is `.secondaryLabel` (was `.placeholderText`); a placeholder assigned to the bar's text field directly (the Discover example does) is forwarded to the bar's label (`CYLSearchBarTextField`), so the system's dim placeholder is not drawn: Discover's brightest placeholder pixel 70 -> 141. iOS suite 201/0.
- **Not done**: the animated camera icon of the Discover bar keeps the Lottie file's fixed near-black (28): `#tint=title` on the item's animationURL had no effect (tried and reverted); a CYLAnimatedItem default needs the ClassifyMenu/CYLTabBarController owner's decision (asked). The plus button title is dim gray (CYLTabBarController default, reported). The example's own sync button and "Manage" link are not search bar parts. Repin: none (the search bar core is this repository).
- **Status**: DONE for the placeholder; camera icon open.

## Search bar icon in dark mode, repin CYLTabBarController (2026-11-25, Mac session)

- **Prompt (verbatim)**: "repin cyltabbar test this page in dark mode /tmp/xpr/s-discover-dark-v2.png to look at icon in searchbar". 
- ![Discover in dark mode, before and after: the search bar camera icon](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone-sim-ios27.2-20261125-discover-dark-searchbar-icon.png) iOS, iPhone simulator, iOS 27.2, Xcode 27.2; commit 41f2d98, 2026-11-25.
- **Done**: CYLTabBarController pinned to ff33eb85 (Podfiles, `cyl.tabbar.commit`; ClassifyMenu stays ca04a77); the search bar core sets `animationTint` and `animationDarkTint` (fixed #RRGGBBAA per appearance, from the item's dynamic tint) on every item, no example change. Fresh launch dark: the camera icon is white (was near-black 28); fresh launch light: black. iOS suite 201/0.
- **Found, for the library**: `animationTint = "title"` did NOT recolor an item's Lottie (icon stayed near-black), a fixed "#FF0000" did; switching light/dark while the app runs leaves the icon in the old appearance's color (white on white after dark to light), and re-setting the tint in the core on a trait change removed the icon, so it was dropped.
- **Status**: DONE for fresh launches; live appearance switching open (library).

## Search bar icon survives live light/dark switches (2026-11-25, Mac session)

- ![Search bar camera icon through live light/dark switches](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone-sim-ios27.2-20261125-searchbar-icon-live-switch.png) iOS, iPhone simulator, iOS 27.2, Xcode 27.2; commit cd3f19b, 2026-11-25.
- **Done**: pins ClassifyMenu 3ed13b9 + CYLTabBarController 5a212de9 (Podfiles, `cyl.tabbar.commit`); the hex workaround is deleted, the core sets `animationTint = "title"` and the item icon color only. Fresh dark: white camera; fresh light: black; dark, light, dark live switches keep the icon (the library resolves the item's own trait; CYLTagButton hands its icon color to CYLAnimatedItemView). iOS suite 201/0.
- **Owner follow-up, open**: the divider item (the thin line) and a stack-level tint: `CYLAnimatedItemStackView` should take the tint once and pass it to every `CYLAnimatedItemView` it holds, and the search bar should use it instead of tinting each item (library work asked of the ClassifyMenu/CYLTabBarController session; the bar's items are laid out by CYLSearchBarView, not by that stack view yet).
- **Status**: DONE for the icon; stack view tint open.

## Built-in default tint for CYLAnimatedItemView and the stack view (2026-11-25, Mac session)

- **Prompt (verbatim)**: "advisor模仿iOS上的系统API默认tint逻辑。 为cylanimateditemview 内置 tint默认逻辑，用户就算不设置tint也可以自适应暗黑白天模式，且能实现选中后tint变化。stackview  同理。举例说明：stackview里的分割线要内置tint逻辑自适应暗黑与白天模式。以上默认tint 仅在用户自定义tint后才覆盖原有内置逻辑。" English: following the advisor, mimic the iOS system API default tint logic: build a default tint into CYLAnimatedItemView so it adapts to dark/light without any host tint and changes when selected; the stack view likewise (its divider adapts to dark/light by itself); the built-in default is overridden only by a host-set tint.
- **Spec sent to the ClassifyMenu/CYLTabBarController session**: unset means built-in default (UIView.tintColor semantics: per-item over stack over built-in); normal icon/title `.label`, selected = inherited `tintColor`, disabled dimmed, `tintAdjustmentMode == .dimmed` honoured; re-resolve in `tintColorDidChange` and on trait changes against the item's own trait collection; animations follow the rendering mode (automatic tints one-colour files and keeps multi-colour ones, explicit template/original overrides); stack-level values act like an inherited tint; the divider default adapts and is at least as strong as `.secondaryLabel`; non-optional style colours (`CYLTagAppearance.textColor/backgroundColor`, `CYLMenuStyle` colours) need a real unset state, otherwise a tag always counts as custom.
- **Search bar, after their SHA (one repin with the stack move)**: delete `appearance.iconColor = tint` and `animationTint = "title"` and the `.label` fallback; keep a host's per-item `tintColor`; verify fresh dark, fresh light, live switch with the divider, a selected item, and a multi-colour icon that stays multi-colour.
- **Status**: TODO (waiting for the library SHA).

- **Update (2026-11-25, Mac session)**: pins ClassifyMenu 603592b + CYLTabBarController 230b5266 (library SHA2: built-in default tint, resettable colours, stack divider). The search bar no longer sets `animationTint`, `appearance.iconColor` or the `.label` fallback (only a host's own tint is passed on). Fresh dark, live light and live dark keep the camera icon visible with no tint code in the bar (docs/assets/ios-iphone-sim-ios27.2-20261125-searchbar-default-tint.png, commit 021a742). Test updated: the component holds the item tint resolved with the item's own traits. iOS suite 201/0 after the test fix (single class rerun 11/0). Open: the divider line is still dim in dark (move the item row onto CYLAnimatedItemStackView with appendDivider; rewrites the item tests that assume items are field subviews), a multi-colour icon check, the plus title (tab bar).

- **Update (2026-11-25, Mac session): search bar row in the stack view.** `CYLSearchBarView` holds its items in one `CYLAnimatedItemStackView` (axis horizontal, contentMargin 0, spacing 8, dispatchesItemTaps false); a divider item becomes the stack's built-in divider after the item before it (8 + 1 + 8 pt gap), so the divider adapts to dark/light and live switches in the component. The bar sets no tint. ![Search bar row in the stack view](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone-sim-ios27.2-20261125-searchbar-stack-divider.png) iOS, iPhone simulator, iOS 27.2, Xcode 27.2; commit 76618c0, 2026-11-25. A multi-colour SVGA icon (Examples tab) stays multi-colour in dark. Test rewritten: items are descendants of the field, the camera-to-Search gap is at least 17 pt. iOS suite 201/0. Open: the plus button title is a dim gray (tab bar default).
- **Status**: DONE for iOS.

## Search bar defaults and dark verification on Android, HarmonyOS, mini program (2026-11-25, Windows session)

- **Prompt (English)**: placeholder is the secondary label (light rgba(60,60,67,0.60), dark rgba(235,235,245,0.60)); bar items set no tint (normal label, selected accent, disabled dimmed, a host tint overrides); built-in divider 1x20 with an 8 gap each side; live light/dark re-resolve; the bordered style's border stays.
- **Android** (core `CYLSearchBarView.kt`, `CYLSearchBarDefaultColorsTest`): full `:cylsearch` unit run on ClassifyMenu 603592b + CYLTabBarController 230b526: all classes pass except `CYLSearchViewQMUIPortTest`, 10 failures `Illegal connection pointer` (Robolectric SQLite) only in the full run; the class passes alone (10/10) and fails identically on origin's `CYLSearchBarView.kt`, so it is the open order-dependent failure already noted for the 16 dp inset, not this change. Example theme is DayNight (theme-only commit ab0e828). Screenshots: ![Android dark and light, Search tab, fresh and live switch](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emu5558-20261125-dark-light-search-tab.png) Android emulator-5558, API 37 x86_64, Windows host, ClassifyMenu 603592b, CYLTabBarController 230b526, commit ab0e828, 2026-11-25 NZDT. ![Android Discover dark and light](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emu5558-20261125-discover-dark-light.png) same device, commit ab0e828, 2026-11-25 NZDT.
- **Android defects found in dark (TODO)**: the tag list headers and topic titles stay dark on the dark page (`CYLSearchTagListStyle` Android defaults are not dark-aware, iOS has the dynamic tint); the More page icons are black; the bottom tab bar stays light; a theme change recreates the activity and returns to the first tab.
- **HarmonyOS** (`CYLSearchBarView.ets`): code and unit tests in `CYLSearchCore.test.ets` written; NOT run (no HarmonyOS test runner or previewer started), so unverified. Placeholder and divider use `app.color.cyl_search_secondary_label` (base and dark qualifier), item tint is `CYLSearchBarItem.resolvedTint`, divider 1x20 with gap 8.
- **Mini program** (`cyl-search-bar`, `CYLSearchBarColors`): CSS follows `prefers-color-scheme`, `placeholder-style` and the tag-button tint are recomputed on `wx.onThemeChange`; `npm test` 131 pass, 1 fail (package.test.js: the vendored ClassifyMenu package is still at CYLTabBarController 5a212de9, the pin is 230b5266; not synced here). No simulator screenshot taken.
- **Held, not pushed**: Flutter tag-list bridge (`tagSubtitles`, `titleMaxLines`, example grouped-list conversion) and any React Native equivalent: ClassifyMenu 603592b has no `longPressAction`, `menuSubtitleForItemAtIndexPath` or `titleMaxLines` on Android (PR #37), so the Flutter Android plugin does not compile against it. Not done: RN bridge, converting the other grouped demo lists (Android Examples list, HarmonyOS, mini program, RN), Flutter emulator run.

## 2026-11-25 iOS example: grouped demo lists as Liquid Glass tag lists (`example-demos`)

- Prompt (verbatim, owner): "静态编写代码，代码编写完成统一测试"
  Prompt (English): "Write the code statically; test everything together once the code is written."
- Request (from the Windows search session, rule `docs/instructions/example-demos.md`): grouped table-view-like demo lists become CollectionViewClassifyMenu tag lists, Liquid Glass, sections with titled headers, wrapping titles, 3 rows then the core's more/less fold, tap = cell tap, long press = subtitle bubble.
- Static code written (not built, not run): `CYLDemoTagListViewController` (sectioned `CYLTagListView`, glass through `CYLSearchTagListStyle.applyBackgroundStyle(named:)`, `titleWraps`, `defaultVisibleRows = 3`, fold `.iconAndTitle`) in `CYLSearchDemoMenuViewController.swift`; the placeholder gallery and the ports list use it; `testPlaceholderGalleryNavigation` rewritten for it.
- Not converted: the examples menu itself (one section, drives navigation) and the search bar styles screen (controls, not a list).
- Held: the long-press subtitle bubble needs ClassifyMenu `menuSubtitleForItem` / `longPressAction` (PR #37 line; pinned 603592b has no such API, rule 5 forbids an example workaround). The subtitle is the VoiceOver hint until then. Waiting for the #37-line SHA that also has the glass fix; then repin all platforms together, add the bubble call, run ONE iOS test batch (light, dark, live switch screenshots), push once.
- **DONE (iOS, 2026-11-25)**: pins moved to ClassifyMenu `05ba8abbe49e53f2e3eebc4c7ca7d89bc83cf53d` (`feat/tag-liquid-glass-on-37`, 23 commits ahead of 603592b, glass fix + long press callout + titleMaxLines) with CYLTabBarController `230b52662cea3b584a5c0da704e55fe3f4758ae8` and Dealloc `4276a6da`, in `Podfile`, the Flutter and RN example Podfiles, `android/merged/gradle.properties`, `Podfile.lock`. Demo lists: long press = `CYLTagLongPressActions.callout` + `menuSubtitleForItem`, titles up to 3 lines (`titleMaxLines`). Core fix found in the dark check: `CYLSearchTagListStyle.applyDefaults` now sets the list background `.clear` (white list hid header and title in dark). One batch: 201 tests, 0 failures; screenshot `docs/assets/ios-iphone18pro-sim-ios27.2-20261125-example-demos-glass-taglist.png` (light gallery, light ports with More after 3 rows, dark long-press callout).

## 2026-11-25 Cross-platform score and plan to 100 (advisor review)

- Prompt (verbatim, owner): "advisor点评目前全平台接口实现得分 以及下一步计划与建议。并立即让默认模型sonnet按照建议去实现。将得分优化到100转发合适任务给其他session 直接使用本机环境进行测试，iOS在macos机器，其余在windows机器。转发任务给相应session无需等待ci结果。"
  Prompt (English): "Have the advisor review the interface score of every platform now, the next plan and suggestions; have the default model (Sonnet) implement the advice at once; raise the score to 100 and forward fitting tasks to the other sessions, who test directly on the local machines: iOS on the Mac, the others on the Windows machine; do not wait for CI."
- Correction: the earlier line "201 tests pass" for 35bb62a was measured before the `applyDefaults` clear-background edit. Re-run on the final code (light simulator, clean derived data, ClassifyMenu 05ba8abb + tab bar 230b5266): 201 tests, 0 failures.
- Scorecard (the API generators measure API rows only, not runtime behaviour). API rows: `harmonyos-scorecard.py` 100/100 (468/468), `harmonyos-api-alignment.py` 100, `miniprogram-api-alignment.py` 100, `android/merged/scripts/api-alignment.py` 100 (413 done, 30 N/A), `check-ios-parity.mjs` 677/677, public API comments OK. Runtime (tests run on the local machines): iOS 201/0; Android on the Mac 112/0 + assembleDebug OK (chenyilong-3e, with Windows push c306e74); mini program 132/0; HarmonyOS host logic 72/0 (not on an emulator). Open to reach 100 on runtime: Android dark defects (tag list headers/topic titles stay dark, More icons black, tab bar light, theme change recreates the activity), HarmonyOS search bar on the emulator, mini program vendored package at the new pins, RN/Flutter iOS at 05ba8abb (chenyilong-3e running).
- Library note: a white list background in dark mode is ClassifyMenu's `CYLMenuStyle` default; the search core now clears it in `CYLSearchTagListStyle.applyDefaults`.

## 2026-11-25 Tag list tail fold control: icon only by default, on every platform

- Prompt (verbatim, owner): ".iconAndTitle 这个taglist接口在其他平台有吗？是taglist的core核心代码对外接口吗？如果其他平台没有，给其他平台补上该接口。并确保不设置的话 默认就是.icon 。本example删除.iconAndTitle就可以达到和.icon一样的效果"
  Prompt (English): "Does the .iconAndTitle tag list API exist on the other platforms? Is it a public API of the tag list core? If another platform lacks it, add it there. Make sure the default, when unset, is .icon. In this example, deleting .iconAndTitle must give the same result as .icon."
- Cause of the "More" text: the iOS demo list set `CYLMenuFoldControl(position: .tail, content: .iconAndTitle)` (following rule 3 of example-demos.md as first written). The core default was already `.icon`.
- Audit at ClassifyMenu 05ba8abb: `iconAndTitle` is public core API (iOS `CYLMenuFoldControlContent`, Android `CYLMenuFoldControlContentIconAndTitle`, HarmonyOS `iconAndTitle`, RN/Flutter bridge strings). Default `.icon`: iOS yes, HarmonyOS yes, RN/Flutter bridges yes; Android NO (`CYLMenuFoldControl.kt` line 28 defaults to IconAndTitle: ClassifyMenu Windows session asked to change it); mini program lacked `iconAndTitle` (Windows search session added it at 851c233, default icon).
- iOS done: the example sets no content (`CYLMenuFoldControl(position: .tail)`), test asserts position `.tail` and content `.icon`; rule 3 of `docs/instructions/example-demos.md` corrected. 201 tests, 0 failures; screenshot `docs/assets/ios-iphone18pro-sim-ios27.2-20261125-taglist-fold-icon-only.png` (iOS, iPhone 18 Pro simulator, iOS 27.2, Xcode 27.2, macOS 27, at `6c765d8`, 2026-11-25, +13:00).

## DONE (2026-12-09, superseded): Remaining TODOs of the search bar task: results per platform (2026-11-25, Windows session, second pass)

- Closed (2026-12-09, docs sweep): the pins `05ba8abb` / `230b5266` were replaced by the master pins. Left with CYLTabBarController (carried forward in the 2026-12-09 sweep entry): the Android tab bar light in dark mode, FLAT white icons, the HarmonyOS `cylanimateditem` patch.
- **Pins**: ClassifyMenu 05ba8abb + CYLTabBarController 230b5266 + Dealloc 4276a6da (Android and iOS from origin; HarmonyOS and the mini program repinned here). Local checkouts at those commits were used for every build.
- **Android** (commits 4671694 and earlier): `CYLSearchTagListStyle` is dark-aware (optional `Context`: label colour, dark fill and separator) and sets the list background transparent (iOS parity); the example keeps its tab across a theme change; the grouped lists of the example (Examples, placeholder gallery, ports, MaterialSearchView samples = the Android counterpart of `CYLMaterialSearchMenuViewController`, original samples) are one tag-list helper (`cylMenuList`): titled sections, Liquid Glass, wrapping titles, 3-row fold with more/less and icon, long-press subtitle callout. Unit tests: `:cylsearch:testDebugUnitTest` run alone, 114 tests, 0 failures (includes dark and light tag-list tests). When run in the same Gradle invocation as `:app:installDebug`, or incrementally, `CYLSearchViewQMUIPortTest` has failed 10 of 10 (Robolectric SQLite `Illegal connection pointer`); it passes with `--rerun-tasks` alone. Order dependent, open.
  ![Android Examples menu as a tag list](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emu5558-20261125-examples-taglist.png) Android emulator-5558, API 37 x86_64, ClassifyMenu 05ba8ab, CYLTabBarController 230b526, commit 4671694, 2026-11-25 NZDT. ![Android Discover and tab kept across a theme change](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emu5558-20261125-discover-tab-kept-dark-light.png) same device, commit a135c84, 2026-11-25 NZDT.
- **Android open items (library, not patched here)**: the bottom tab bar stays light in dark mode and the More page icons are black (CYLTabBarController: hard-coded bar colour); the owner reports that the FLAT tab bar style shows icons on a white background that merges with the white bar (a lost tint in pin 230b526, reported to the CYLTabBarController session). That style was not captured in this pass (the default style was), so there is no screenshot of it here; awaiting the TabBar fix.
- **Flutter**: the bridge (`tagSubtitles`, `titleMaxLines`) and the example conversion compile against 05ba8ab (`flutter build apk --debug`), run on emulator-5558, and `flutter test` passes 37 (two stale parameter-map tests updated). ![Flutter tag list demos](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-android-emu5558-20261125-taglist-demos.png) Android emulator-5558, API 37, Flutter debug APK, commit 4671694, 2026-11-25 NZDT. Open: the example's own tab bar labels are unreadable in dark.
- **React Native**: the same two props in the spec, the Android view and manager, helpers with jest tests (`jest` 18 pass, `tsc` clean). The Android Kotlin was not compiled (no RN Android build was run); not exercised on a device. The RN example grouped lists are not converted.
- **HarmonyOS**: `CYLSearchBarView.ets` changes plus tests built and run on the emulator (127.0.0.1:5555, emulator HAPs): 57 of 57 pass (`CYLSearchCore`, `CYLSearchUI`, `CYLSearchMerge`, ...), host logic `node scripts/host-logic-test.mjs` 72 pass. The Examples menu is a tag list; the UI tests find its rows by tag id and expand the fold. The pinned CYLTabBarController `cylanimateditem` (`CYLAnimatedItemColorCount.ts`) does not compile with this DevEco SDK (`object` compared with string); it was patched in the scratch mirror only (not committed): open item for CYLTabBarController. The placeholder Discover page and the placeholder gallery are not converted. ![HarmonyOS Examples tag list](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-emu-20261125-examples-taglist.png) HarmonyOS emulator Mate 70 Pro x86_64, HarmonyOS 6.0.1, commit 4671694, 2026-11-25 NZDT (light only).
- **Mini program**: package re-synced to the pinned pair, `npm test` 133 pass, 0 fail (new: `CYLMenuFoldControlContent.iconAndTitle`, default icon). The pinned `cyl-tag-list` has no subtitle callout or title wrapping, so the example's grouped lists are not converted (waiting for the published cyl-tag-list 0.2.0; not migrated by instruction). Screenshots: WeChat DevTools opens with the logged-in account but rejects the project's AppID ("There is no such AppID", also with `touristappid` in a copy), so no simulator screenshot was taken.

## DONE (2026-11-25): example tag lists fold with the tail control, icon only

- Context: owner directive (latest, supersedes all earlier fold wording): the example tag lists use the TAIL CONTROL as the expand/collapse button; the last tag shows ONLY the chevron icon (no text, no more / less labels, no header trailing button; the header-trailing icon-and-title idea is dropped).
- Prompt (English): "Update the example instructions: example tag lists must use the tail control as the expand/collapse button: the last tag acts as the expand button and shows only the icon (chevron, no text). Execute it now in the examples."
- Done: rule 3 of `docs/instructions/example-demos.md`, `AGENTS.md`, `instructions.md`, `docs/instructions/skills.md` and `.agents/skills/cyl-example-taglist/SKILL.md` reworded; the old more / less prompt is kept as history marked superseded. Examples audited on all five platforms: Android `CYLSearchDemoMenuFragment` (was `CYLMenuFoldControlContentIconAndTitle`) and HarmonyOS `ExamplesMenu.ets` (was `iconAndTitle`) and Flutter `main.dart` Examples list (was `iconAndTitle`, now `inline` + `icon` explicitly) fixed; every other folding list (Android Discover and contact tags, HarmonyOS contact tags, Flutter and React Native Discover and contact tags, mini program contact tag editor) already set tail/inline + icon. Static check: `sh scripts/check-example-fold.sh` (fails on any title fold content, or a fold without an explicit icon).
- Not expressible / not in scope: the mini program core has no position property (its chevron is always the last tag, `foldControlContent="icon"` is set); Flutter and React Native name the tail position `inline`. The React Native and mini program Examples tabs are plain cell lists, not tag lists (older gap of rule 1, not changed here).
- Tests (one batch): Android `:cylsearch:assembleDebug :app:assembleDebug` ok; Flutter `flutter test` 6 passed, `flutter analyze` 6 infos (deprecated `material.dart` imports, no errors); React Native `tsc` ok, `jest` 18 passed; mini program `npm test` 133 passed. HarmonyOS host tests not run (DevEco build is heavy; the change is one enum value).
- Screenshot: ![Android Examples tag list, tail control icon only](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emu5558-20261125-taglist-tail-icon-only.png) Android emulator-5558, API 37 x86_64, ClassifyMenu 05ba8ab, base commit cac1819, 2026-11-25 NZDT; folded (chevron down) and expanded (chevron up), no text on the tail tag.

## 2026-11-25 Unified repin: ClassifyMenu 0de4546b + CYLTabBarController 09bde3ca

- Owner instruction (relayed by winsCYLSearchViewController, typed there): "更新taglist所在库的commit采用新的默认样式 repin". ClassifyMenu session built the one SHA `0de4546b3413512b1794fc52d62fd10ba73ce106` (`feat/tag-final-merge` = `feat/tag-section-style` 8cd01cc9 + `feat/fold-tail-default-icon` 0920c9e4, not #38). Tab bar: tip of `feat/harmony-animated-item-engines` `09bde3ca4a965e19be916f216df99b3d1a8c5d17` (40 commits ahead of 230b5266, contains the Rive tint fix 93eca81f). Dealloc unchanged `4276a6da`.
- Moved in `Podfile`, the Flutter and RN example Podfiles, `android/merged/gradle.properties`, `Podfile.lock`. iOS suite on the new pair (light simulator, clean derived data): 201 tests, 0 failures.

## DONE (2026-11-25): example pages put a gradient behind the glass tag list; honest per-platform result and core gaps

- Context: owner directive (latest): the tag list's background board uses the Liquid Glass style and the main page background of the demo is a GRADIENT, so the glass's see-through (blur/refraction of the backdrop) can be tested; if the example cannot do it, do not hack, list what the core lacks.
- Prompt (English): "In the examples, the tag list's background board uses the Liquid Glass style, and the main page background of the whole demo is a gradient colour so that the glass's liquid see-through can be tested. If it cannot be implemented in the example, do not hack around it: list exactly what the core lacks, so the taglist library session can change its core."
- Done: rule 7 in `docs/instructions/example-demos.md` (plus `AGENTS.md`, `instructions.md`, skill `cyl-example-taglist`). Pins unchanged (ClassifyMenu 05ba8abb).
- Tests (one batch): Android `:app:assembleDebug :cylsearch:testDebugUnitTest` ok; Flutter `flutter analyze` 6 pre-existing infos, `flutter test` 6 passed, `flutter build apk --debug` ok; React Native `tsc` ok, `jest` 18 passed; mini program `npm test` 0 fail. HarmonyOS not built (DevEco not run in this pass).

| Platform | Gradient page + clear list | Glass tags sample the gradient | Glass board | Status |
|:---|:---|:---|:---|:---|
| Android | done: `CYLExamplePage` root and Discover use `cylGradientPageBackground` (light, dark); list background already transparent | NO: tint plus rim only | not in pin | PARTIAL |
| Flutter | done: `DecoratedBox` gradient + transparent Scaffold/AppBar (demo tab pages) | NO (same Android core view) | not in pin | PARTIAL |
| HarmonyOS | code only: Examples menu `linearGradient`, transparent nav bar; not built or run | unverified | not in pin | PARTIAL, UNTESTED |
| React Native | code only: `backgroundImage: linear-gradient(...)` on the root and Discover `SafeAreaView`s; `tsc` ok, not run on a device | unverified; Examples tab is not a tag list | not in pin | PARTIAL, UNTESTED |
| Mini program | code only: `discoverSearch` page CSS gradient (light, dark); not run in the IDE | NO: Discover tags are hand-written flat CSS, Examples tab is a cell list | not in pin | MISSING |

- Screenshots: ![Android Examples tag list over the gradient, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emu5558-20261125-glass-gradient-light-dark.png) Android emulator-5558, API 37 x86_64, ClassifyMenu 05ba8ab, base commit bd758e9 plus working tree, 2026-11-25 NZDT; the gradient shows through, the tags are a frosted tint with a hairline rim, with no blur or refraction of the gradient.
  ![Flutter List style tag list over the gradient, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-android-emu5558-20261125-glass-gradient-light-dark.png) Flutter on Android emulator-5558, API 37 x86_64, ClassifyMenu 05ba8ab, base commit bd758e9 plus working tree, 2026-11-25 NZDT; same result.
- Core-gap list (CollectionViewClassifyMenu must change the core; nothing is hacked in the examples):
  1. Android (and the Flutter/RN bridges on Android): `CYLTagButton` never sets `CYLLiquidGlassView.backdropSource`; the default source is the window root, which contains the tag, so `CYLLiquidGlassView.isInside(source)` is true and `onDraw` draws only the tint and a rim (no `backdrop.draw`). Needed: a `backdropSource` property on `CYLTagListView` / `CYLMenuStyle` (a view outside the list, e.g. the gradient page) handed to every tag's glass view, a re-sample on scroll, and a default that picks the nearest ancestor sibling background instead of the window root.
  2. Glass board (section card) behind a section's tags: only on `feat/tag-section-style` 8cd01cc9, not in pin 05ba8abb on any platform; needs pinning and a `backdropSource` for the board as well.
  3. Flutter and React Native bridges: no `backdropSource` / backdrop parameter (platform view sits in the Flutter/RN view tree; the native glass cannot see the Flutter-drawn gradient behind a platform view, so the bridge must pass the gradient as a native backdrop or use hybrid composition with a transparent texture). Missing API on both bridges.
  4. HarmonyOS: core `CYLTagBackgroundStyle.liquidGlass` has no backdrop-sampling property (ArkUI `backgroundBlurStyle`/`foregroundBlurStyle` with a backdrop is not exposed by `CYLMenuStyle`); not verified on device here.
  5. Mini program: `cyl-tag-list` supports `backgroundStyle: liquidGlass` (CSS tint), but it has no backdrop blur (`backdrop-filter`) property, and the example's Discover/Examples lists do not use `cyl-tag-list` (no subtitle callout or title wrapping), so no glass is shown over the gradient.
  6. Below Android 12 the flat fallback is expected (no glass drawn).
- iOS (Mac session): apply the same on the iOS example (gradient page background, clear list background, glass board and tags sampling it); verify that `CYLTagBackgroundStyleLiquidGlass` refracts the gradient.

## Repin to the unified pair, Windows side (2026-11-25, `android-static`, merged 82d7fe2)

- **Pins moved** to ClassifyMenu `0de4546b3413512b1794fc52d62fd10ba73ce106` + CYLTabBarController `09bde3ca4a965e19be916f216df99b3d1a8c5d17`
  (CYLDeallocBlockExecutor `4276a6dab` unchanged): `harmonyos/oh-package.json5`, the mini program `package.json`, the Flutter example
  `pubspec.yaml` `flutter_cyltabbar` ref (the lock stays out of the commit: another agent owns it). `android/merged/gradle.properties`
  already held the pair (Mac). RN example `vendor/CYLTabBarController` is untracked and left alone. No file besides docs held the
  old SHAs. `harmonyos/scripts/sync-sub-repositories.sh` and the mini program `sync-example` ran with `CYL_*_DIR` local checkouts.
- **Code adapted** (core exposes `sectionBackgroundStyle`, mirrors iOS applyDefaults / applyBackgroundStyle): `liquidGlass` now sets the
  glass board with the glass tags in Android `CYLSearchTagListStyle.kt` (the Flutter and RN Android bridges go through it), HarmonyOS
  `CYLSearchTagListStyle.ets` and the mini program `CYLSearchTagListStyle.js`. No API of the examples or bridges broke: the fold
  control names, `titleMaxLines` and the `plain` opt-out compile unchanged; the examples keep their explicit fold settings (tail, icon).
- **Flutter PNG tab icons**: `cyl_tabbar_configuration.json` gets `CYLTabBarItemIconRenderingMode: template` on the four tabs (patch from the
  tint bisect; static PNG icons otherwise stay black when selected). Checked the others: Android and HarmonyOS configs use vector or
  system icons (no PNG), the Rive config has `tint: title`, the Flutter `_svga` config lists PNGs next to SVGA files (animated, not changed,
  unverified). RN and mini program examples have no tab configuration file.
- **Tests (one batch, in worktree `C:/w/cvcm-repin`)**: Android `:app:assembleDebug` OK; `:cylsearch` unit tests 114 run, the same 10
  `CYLSearchViewQMUIPortTest` failures (Robolectric `Illegal connection pointer`, history SQLite) that fail identically in runs before this
  repin (`b2.log`, `r12.log`, `r28.log`); the class passes alone; the style test with the new assertions passes. Flutter `flutter test` 37 pass,
  analyze infos only, `build apk --debug` OK. RN `tsc` clean, jest 18 pass. HarmonyOS sync OK, `host-logic-test.mjs` 72 pass (no hvigor
  build or device run). `scripts/check-example-fold.sh` ok. Mini program `npm test` 132 of 133: FAIL `the synced ... package has cyl-animated-item at
  the pinned CYLTabBarController commit`: ClassifyMenu `0de4546b` ships `cyl-animated-item/COMMIT` = `230b5266` (its own mini program
  package was not refreshed to `09bde3ca`).
- **Screenshots / glass**: NOT taken: `C:/w/heavy.lock` was held by winsCollectionViewClassifyMenu (repin android test) when this ran.
  By code: Android core still never sets `backdropSource` (no such symbol in `0de4546b` `android/merged/library`), so the glass draws
  tint and rim only: PARTIAL (gradient shows through the clear list, board and tags are tinted, no blur or refraction); HarmonyOS, Flutter, RN
  and mini program: not run.

TODO (this repin):
- Android: screenshots folded/expanded, light and dark, on `0de4546b` once the lock is free; core: `backdropSource` for glass tags and board.
- Mini program: ClassifyMenu must refresh `miniprogram_dist/cyl-animated-item/COMMIT` (and `fetch-cyltabbar.js`, Podfiles, Package.swift) to `09bde3ca`.
- HarmonyOS: hvigor build and ohosTest on the emulator with the new core.

## 2026-11-25 iOS: gradient page + glass board and tags (`example-demos` rule 7)

- Request (relayed by winsCYLSearchViewController, owner directive typed there): gradient page background (light and dark) behind every example glass tag list, clear list background, Liquid Glass board and tags that sample the backdrop; record WORKS, PARTIAL or MISSING with a labelled screenshot; list missing core capabilities instead of hacking around them.
- iOS result: **WORKS** at ClassifyMenu 0de4546b. `CYLDemoGradientView` (CAGradientLayer, light and dark colours, follows the trait) is the page; the list background is clear; the glass section board (`CYLMenuStyle.sectionBackgroundStyle = .liquidGlass`, in 8cd01cc9, now in the pin) and the glass tags show the gradient through blur, tint and rim. Core change: `CYLSearchTagListStyle.applyDefaults` and `applyBackgroundStyle(named:)` set the glass board together with the glass tags and the clear list background (one glass parameter). No core gap on iOS. Screenshot `docs/assets/ios-iphone18pro-sim-ios27.2-20261125-glass-board-gradient-page.png` (iOS, iPhone 18 Pro simulator, iOS 27.2, Xcode 27.2, macOS 27, at `4860804`, 2026-11-25, +13:00). 201 tests, 0 failures (the test also asserts the board, the clear background and the gradient page).

## 2026-11-25 Run the iOS example and apply the example-demos rules to it

- Prompt (verbatim, owner): "运行本example 截图看效果 应用新的example 要求在instuctions相关文件中"
  Prompt (English): "Run this example, take screenshots to see the result, and apply the new example requirements from the instructions files."
- Ran every example screen on the iPhone 18 Pro simulator and checked it against `docs/instructions/example-demos.md`. Already compliant: placeholder gallery and ports list (rules 1-7). Fixed now (rules 6 and 7): Discover and Edit Remarks / Edit Tags get the gradient page (`cylInstallDemoGradient`), a clear list background and a glass board under the tags (`sectionBackgroundStyle = .liquidGlass`). Screenshot `docs/assets/ios-iphone18pro-sim-ios27.2-20261125-discover-contacts-gradient-glass.png` (iOS, iPhone 18 Pro simulator, iOS 27.2, Xcode 27.2, macOS 27, at `e1ae73e`, 2026-11-25, +13:00); 201 tests, 0 failures.
- Not converted (rule 1, tests and controls depend on them): the examples menu (13 navigation rows plus the SVGA header, `CYLDemoRow` launch argument and tests use its table), the search bar styles screen (sections of switches and actions), the MaterialSearchView samples list (`testSwiftPortsOfOtherLibrariesLoad` and the Tag style tab use its table API). Convert them only on the owner's word. Discover's topic grid is a plain preset without a board. The "Hold to ask" bottom area is an opaque white curve over the gradient.

## 2026-11-25 Rule: stop the app and the simulator after every run

- Prompt (verbatim, owner): "找到本项目instructions 相关文件（可能包含根目录的agent Claude文件instructions 文件， 首先确认下面内容的归类。如果agent Claude文件文件超出每个文件200行限制，则优先放入docs 里的instructions文件夹合适文件，）以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入，并且在本次任务中就执行一次下面的指令：根目录文件加上文字必须提示，运行模拟器前必须阅读模拟器运行规则该文档或下面这段文字 运行模拟器 测试截图结束后 ，立即杀掉终止app，以及模拟器进程。使用时在重新启动。避免运行后，任务完毕也不关掉app ，也不关闭模拟器进程。"
  Prompt (English): "Find this project's instructions files (the root agent / Claude instruction files, if any; first confirm the category of the content below; if a root file would exceed the 200-line limit, put it in a suitable file of docs/instructions first) and the skills files, creating a file when none exists so the write succeeds; write everything in English; and in this task also carry out the instruction once: the root files must prompt that before running a simulator the simulator run rules (that document) or the following text must be read: after a simulator test or screenshot run ends, immediately kill the app and the simulator process; start them again when needed; do not leave the app and the simulator process running after the task is done."
- Category: tag `testing` (macOS/simulator scenario). Root `AGENTS.md` and `instructions.md` were 161 lines each (limit 200), so they got a mandatory prompt under the behavioral heading plus a bullet in the testing section (168 lines each). The full rule is the new section "Simulator and emulator runs: read the rules first, stop everything afterwards" in `docs/instructions/testing.md`. New skill `.agents/skills/cyl-simulator-run/SKILL.md` (listed in `AGENTS.md`, `instructions.md`, `docs/instructions/skills.md`); `cyl-verify` points to it.
- Carried out once in this task: the example app was terminated and the simulator `9F762C22` shut down (only the device this session started); `xcrun simctl list devices booted` checked afterwards.

## 2026-11-25 Windows: every example list as glass tag list (`example-demos` rules 1 to 7), pin ClassifyMenu 0de4546b

- Prompt (owner, English): convert ALL examples now to the new taglist style: (a) Liquid Glass board, (b) glass tags, (c) tail control (last tag, icon only, set explicitly), (d) gradient page with clear list background, titled sections, wrapping titles, 3-row fold, tap = cell tap, long-press subtitle callout. If a platform cannot do it, list the exact missing core capability; do not hack.
- Converted now: HarmonyOS Examples menu, Placeholder styles gallery (42 sections, tag per message with the style image), Ports and the MaterialSearchView menu (new `common/DemoTagMenu.ets`: shared style + glass + tail icon + 3 rows + callout); React Native Examples tabs (list, tags, empty) and the Discover entry (`CYLTagListView`, `tagSubtitles`, `titleMaxLines` 0, inline icon fold, 3 rows); Flutter Discover entry; mini program Examples tab, Ports, Placeholder styles and MaterialSearchView menu (`utils/cyl_demo_tag_list.js`, `cyl-tag-list` with `sectionBackgroundStyle` glass via `CYLSearchTagListStyle`, `foldControl {tail, icon}`, `longPressAction callout`, gradient page). Android and Flutter Examples tabs were already converted. New check: `scripts/check-example-taglist.sh` (plus `check-example-fold.sh`), both ok.
- Tests (one batch): `check-example-*` ok; RN `tsc` clean (after one fix), jest 18 pass; mini program `npm test` 132 of 133 (the known `cyl-animated-item` COMMIT mismatch: ClassifyMenu 0de4546b ships `230b5266`, pin pair wants `09bde3ca`); HarmonyOS `host-logic-test.mjs` 72 pass (NO hvigor build, ArkTS of the new files is NOT compiled); Flutter test 6 pass, analyze 6 infos (deprecated material import), `build apk --debug` OK; Android `:app:assembleDebug` OK, `:cylsearch:testDebugUnitTest` 114 run, the same 10 `CYLSearchViewQMUIPortTest` failures (Robolectric) as before. Android example change this round: a stale KDoc only.
- Screenshots: NOT taken this round (lock was free, but the batch ran long; no emulator run). Glass blur or refraction of the gradient is NOT verified on any platform.

| Platform | Board (a) | Tags (b) | Tail icon (c) | Gradient, titled, wrap, 3 rows, callout (d) | Status |
|:---|:---|:---|:---|:---|:---|
| Android | glass via shared style | glass | explicit TAIL + icon | yes (Examples, Ports, Discover); Search bar styles, short list and contact tags editor stay real controls/results lists | PARTIAL: no backdrop blur (gap 1, 2) |
| Flutter | glass (`backgroundStyle`) | glass | inline + icon | yes; Discover entry now a tag | PARTIAL: gaps 1, 3 |
| React Native | glass | glass | inline + icon | Examples tabs and Discover entry converted; subtitles are the tab description, no tag icons | PARTIAL: gaps 1, 3, 5 |
| HarmonyOS | glass (shared style) | glass | tail + icon | converted, gradient is light only (no dark variant), Examples and Ports/Material rows have no subtitle for most rows; not compiled or run | PARTIAL: gaps 4, 6 |
| Mini program | glass board config | glass | tail + icon | converted; subtitles empty (no localized subtitle strings), dark gradient via media query; not run in DevTools | PARTIAL: gaps 5, 7 |

Core gaps (CollectionViewClassifyMenu must implement; nothing is hacked in the examples):
1. Android core (also Flutter and RN on Android): no `backdropSource` for `CYLTagButton` / board; glass draws tint and rim only. Needs a `backdropSource` view property on `CYLTagListView` / `CYLMenuStyle` handed to the glass views, re-sampled on scroll.
2. Android: glass board (`sectionBackgroundStyle`) needs the same `backdropSource`.
3. Flutter and React Native bridges: no backdrop parameter; the native glass cannot see the Flutter or RN drawn gradient behind the platform view (needs a native backdrop view or a transparent texture API).
4. HarmonyOS: `CYLMenuStyle` has no backdrop-sampling property for `CYLTagBackgroundStyle.liquidGlass` (ArkUI `backgroundBlurStyle` over the page gradient); unverified on device.
5. Mini program: `cyl-tag-list` glass has no `backdrop-filter` blur property; RN and mini program tag lists have no per-item icon API used by the demos beyond `tagImages` / `image`, and the mini program list has one section per call only through `sections` (works) but no wrapping check on device.
6. HarmonyOS: no dark-mode aware gradient helper in the core style (example would need `ColorMode` branching; not a core gap, example TODO).
7. Mini program: `cyl-animated-item/COMMIT` in ClassifyMenu 0de4546b is `230b5266`, not `09bde3ca` (test failure).
TODO: compile HarmonyOS (hvigor), run Android/Flutter screenshots (light, dark) with labels, DevTools run of the mini program, RN iOS/Android run; add subtitles for Examples rows.
- Flutter gradient on every page (Mac note, 2026-11-25): the gradient is now the app's `MaterialApp.builder` background (Dart, no platform condition, so iOS and Android alike) with a clear scaffold and app bar theme; the contact tags pages' white and grey scaffolds are clear too. Flutter test 6 pass, analyze unchanged (6 infos). Not run on a device. The emulator-5558 session: no screenshot run was made by this session; the emulator was force-stopped and shut down (`emu kill`) as the new rule asks, and `C:/w/heavy.lock` is released.

## 2026-11-25 Final repin: ClassifyMenu 22c9f5ca + CYLTabBarController 6f563ef4

- ClassifyMenu session announced the final SHA `22c9f5caaa7e89c7a098c7f4286ed48b0e9829aa` (`feat/tag-final-merge`, fast-forward from 0de4546b; ClassifyMenu ran NO unit suites on it, build and warnings only) with CYLTabBarController `6f563ef4f34bcde96f10022d3f0d5f949a7c3a62` (frozen for the round) and Dealloc `4276a6da`. iOS side (Podfile, Flutter and RN example Podfiles, Podfile.lock) moved by the Mac session; Windows moved Android, HarmonyOS, mini program and the Flutter pubspec (435ef91).
- iOS suite on this pair (light simulator, clean build): 201 tests, 0 failures; no `.alwaysOriginal` icon in the example. Screenshot `docs/assets/ios-iphone18pro-sim-ios27.2-20261125-final-pin-22c9f5ca-glass-dark.png` (iOS, iPhone 18 Pro simulator, iOS 27.2, Xcode 27.2, macOS 27, at `09f9f95`, 2026-11-25, +13:00). Simulator `9F762C22` and the app stopped after the run (simulator rule).

## DONE (2026-11-25): final repin ClassifyMenu 22c9f5ca + CYLTabBarController 6f563ef4 (Win platforms)

- Pins: ClassifyMenu `22c9f5caaa7e89c7a098c7f4286ed48b0e9829aa` (`feat/tag-final-merge`), CYLTabBarController `6f563ef4f34bcde96f10022d3f0d5f949a7c3a62` (frozen; `af81fb41` / `f56b337a` not adopted), CYLDeallocBlockExecutor `4276a6da` (unchanged). Moved: `android/merged/gradle.properties`, `harmonyos/oh-package.json5` (+ `sync-sub-repositories.sh`, vendor refreshed), mini program `package.json` (+ `sync-example`), Flutter example `pubspec.yaml` ref. iOS Podfiles are the Mac session's.
- Dark-glass icon lift (CYLIconContrast) is iOS-only in the pinned core (no Android, HarmonyOS, mini program, Flutter or RN counterpart). Adapted statically: Android shared tag style and HarmonyOS shared tag style plus the Discover style set an explicit static `iconColor` (the cores already draw tag icons as template images tinted by it). Gaps: Flutter and RN bridges and the mini program pass `tagImages` / `image` with no icon colour or template parameter (the hot icon keeps its own colours on glass); HarmonyOS `Image.fillColor` does not recolour PNG tag images, and the core has no lift.
- Tests (one batch, ClassifyMenu ran no suites at this SHA): Android `:cylsearch:testDebugUnitTest` 114 run, 0 failed (the 10 `CYLSearchViewQMUIPortTest` failures did not occur), `:cylsearch:assembleDebug` and `:app:assembleDebug` ok; Flutter test 6 pass, analyze 6 infos, `build apk --debug` ok; RN `tsc` ok, jest 18 pass; mini program `npm test` 133 pass (the COMMIT guard passes); HarmonyOS sync ok, host logic 72 pass, accessibility check 0 problems (not compiled with hvigor); `check-example-fold.sh` and `check-example-taglist.sh` ok.
- Screenshot: [Android Examples, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261125-examples-glass-light-dark-at-22c9f5ca.png) (Android emulator API 37, CYL_Second_API_37, Windows 11 host, ClassifyMenu 22c9f5ca, 2026-11-25 NZDT). Glass board and tags show tint and rim over the gradient; no backdrop blur or refraction is visible (core gap 1, 2 above still open). Flutter was not run on the emulator. Emulator-5558 force-stopped and killed; `C:/w/heavy.lock` released.

## DONE (2026-11-25): repin ClassifyMenu 6a2fbf25 + CYLTabBarController 08343e9f, Android `backdropSource` plate (Win platforms)

- Pins: ClassifyMenu `6a2fbf2589393d8e563ab7775a934db97167f39d` (`feat/glass-backdrop`), CYLTabBarController `08343e9f76d609e1a8c0b45c01fd31a0b7a1e5b` (`feat/glass-backdrop-source`; not `97878b67` / `af81fb41` / `f56b337a`), CYLDeallocBlockExecutor `4276a6da` unchanged. Moved: `android/merged/gradle.properties`, `harmonyos/oh-package.json5` (+ `sync-sub-repositories.sh` from local worktrees, vendor refreshed), mini program `package.json` (+ `sync-example`), Flutter example `pubspec.yaml`. RN reads the Android pin (`fetch-cyltabbar.sh`). iOS Podfiles untouched (Mac).
- Android example: the gradient is no longer the background of an ancestor of the lists. `CYLExamplePage` and Discover put a gradient plate view (`CYLBackdropPlate.kt`) behind the content as its sibling, the list background is clear (Discover's two list styles no longer set the opaque page colour), and every `CYLTagListView` gets `backdropSource = plate`. Check: `CYLBackdropSourceTest` (plate is a sibling and not an ancestor, nested lists get it, source of both pages sets it, no page view carries the gradient itself).
- Tests (one batch): Android `:cylsearch:testDebugUnitTest` 114 run, 10 `CYLSearchViewQMUIPortTest` SQLite failures in the full run, 0 failed when run alone; `:app:testDebugUnitTest` incl. 2 new pass; `:app:assembleDebug` ok. Flutter test 37 pass, analyze 9 infos (deprecations only), `build apk --debug` ok (first try hit a stale Kotlin task cache, fixed by `--rerun` of `compileDebugKotlin`, not code). RN tsc clean, jest 18 pass. Mini program `npm test` 133 pass. HarmonyOS sync ok, host logic 72 pass (no hvigor build). `check-example-fold`, `check-example-taglist`, `check-screenshot-labels` ok.
- Glass result, PARTIAL: [Android Examples, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261125-examples-glass-backdrop-source-light-dark-at-6a2fbf25.png) (Android emulator API 37, CYL_Second_API_37, Windows 11 host, ClassifyMenu 6a2fbf25, 2026-11-25 NZDT) vs the tint-and-rim screenshot at 22c9f5ca. The board and tags now take the gradient's colour and saturate it (the dark board is a vivid purple instead of flat grey-lavender), so sampling is active. Blur and refraction cannot be told apart on a smooth linear gradient; proof needs a striped or high-contrast plate. The CYLTabBarController 08343e9f Android example has no striped-plate demo (only the unit test `CYLLiquidGlassTest`). Discover page was not captured this run.
- Gaps: Flutter, React Native (platform views, no backdrop property), HarmonyOS and mini program (sample by themselves) have no `backdropSource`; no change. A striped plate demo in the example would be the next step (not added: not asked). Icon-contrast lift not started (owner go pending). Emulator-5558 force-stopped and killed; `C:/w/heavy.lock` released.

## DONE (2026-11-26): repin ClassifyMenu 1207883c, debug striped plate, scroll and icon colour capture (Win platforms)

- Pins: ClassifyMenu `1207883c146511a0a4ab5fd0b2280656e22aee5f` (`feat/glass-backdrop`, replaces `6a2fbf25`), CYLTabBarController `08343e9f` and CYLDeallocBlockExecutor `4276a6da` unchanged. Same files as before (`gradle.properties`, `oh-package.json5` + vendor re-sync, mini program `package.json` + sync-example); the Flutter example pins only the tab bar, so its `pubspec.yaml` is unchanged. RN has no typed `iconColor` in this repository's bridge, so no RN example change.
- Debug switch (off by default): `adb shell am start -n com.cyl.search.example/.MainActivity --ez CYLDebugStripes true` swaps the gradient plate for 8 hard-edged saturated stripes; same sibling position, `backdropSource` is that plate (`CYLBackdropPlate.kt`, `MainActivity`).
- Capture, WORKS: [Examples over the striped plate, light and dark, at rest and after a 600 px swipe](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-examples-striped-plate-scroll-light-dark-at-1207883c.png) (Android emulator API 37, CYL_Second_API_37, Windows 11 host, ClassifyMenu 1207883c, 2026-11-26 NZDT). The glass blurs the stripe edges (soft blends across the board and tags), and after the swipe the stripes behind the scrolled board and tags are the plate's stripes at the new position, so the glass follows the scroll at 1207883c. The window was set to 1080x1300 (`wm size`, reset afterwards) because the Examples page is shorter than the 2400 px screen and cannot scroll otherwise. Refraction is not separately visible at stripe edges beyond the blur.
- Icon colour: [Discover with Style: Liquid Glass, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-discover-glass-icon-color-light-dark-at-1207883c.png) (Android emulator API 37, CYL_Second_API_37, Windows 11 host, ClassifyMenu 1207883c, 2026-11-26 NZDT). The fold chevron is dark on light glass and light on dark glass (the example's explicit static `iconColor`); the HOT badge keeps its own colours in both (built-in colours never change). Whether the core's own lift fires cannot be told apart from the explicit colour.
- Gap: Discover's recent-searches list and its style switch default to Flat (the page's own Flat / Liquid Glass switch), so the glass appears only after the switch; rule 6 wants glass by default. Not changed here.
- Tests (one batch): Android `:cylsearch:testDebugUnitTest` 114 run in this repository (ClassifyMenu's own 258 do not run here), 10 `CYLSearchViewQMUIPortTest` SQLite failures in the full run, 0 alone; `:app` tests and `:app:assembleDebug` ok. Flutter test 37, analyze 9 infos, `build apk --debug` ok. RN `tsc` clean, jest 18. Mini program `npm test` 133 (not 292), HarmonyOS host logic 72 (not 188): those suites are ClassifyMenu's own and are not part of this repository. Check scripts ok. Emulator-5558 force-stopped and killed (it needed `-no-window -no-metrics`: a crash-consent dialog of the earlier forced kill blocked the windowed start); `C:/w/heavy.lock` released.

## 2026-11-26 iOS repin: ClassifyMenu 6a2fbf25 + CYLTabBarController 08343e9f

- Owner confirmed in this session ("Repin now"). Windows moved its platforms in feedfa8; iOS Podfiles, the Flutter and RN example Podfiles and `Podfile.lock` moved by the Mac session to ClassifyMenu `6a2fbf2589393d8e563ab7775a934db97167f39d` (27 commits ahead of 22c9f5ca; not announced by the ClassifyMenu Mac session, taken from the Windows repin) and CYLTabBarController `08343e9f76d609e1a8c0b45c01fd31a0b7a1e5bc` (6f563ef4 + 3 Android backdrop commits, no iOS change).
- iOS suite (light simulator, clean build): 201 tests, 0 failures. Screenshot `docs/assets/ios-iphone18pro-sim-ios27.2-20261126-pin-6a2fbf25-discover-gallery.png` (iOS, iPhone 18 Pro simulator, iOS 27.2, Xcode 27.2, macOS 27, at `82d77da`, 2026-11-26, +13:00). Simulator `9F762C22` and the app stopped after the run.

## DONE (2026-11-26): Flutter Discover first-open layout on iOS, status bar per theme, Liquid Glass default on Discover

- Context: the Mac iOS batch (`docs/assets/ios-iphone18pro-sim-ios27.2-20261126-rn-flutter-discover-light-dark-at-64d1500.png`, 5th panel) showed the Flutter Discover page, on first open, with the back button flush with the left edge and the search bar starting about 47 px early; the next layout pass (an appearance change) fixed it; React Native was fine (3 runs).
- Cause (static reasoning, not reproduced: iOS cannot run on Windows): the Flutter bridge returned the core's `CYLSearchNavigationBar` (a `UINavigationBar` with a root item and the bar as title view) directly as the platform view. The platform view is created while the pushed route is still sliding in, so the navigation bar is laid out before it is in a window: no layout margins and no safe area, so the back button and the title view are placed from the raw edge until a later layout pass. Not a Dart problem: Dart sends `embedsInNavigationBar` and `showsBackButton` at creation and `SafeArea` gives the 44 pt slot. No core change needed.
- Fix (Flutter bridge only, `ios/.../FlutterCylsearchPlugin.swift`): new `CYLFlutterNavigationBarContainer` is the platform view; it holds the navigation bar, sets its items again once it has a window (`didMoveToWindow`), and lays it out again on the window change, on every `safeAreaInsetsDidChange` and on the next main-queue turn.
- Status bar (Flutter example): `cylStatusBarStyle(Brightness)` in `main.dart` is the `AppBarTheme.systemOverlayStyle` of both themes and an `AnnotatedRegion` in `MaterialApp.builder`: transparent bar, dark icons (Android `statusBarIconBrightness`, iOS `statusBarBrightness: light`) on the pale gradient, light icons on the dark one.
- Liquid Glass default: Android Discover (`CYLSearchDiscoverFragment`) started flat (`glassStyle = false`, styles built without the background style); it now starts with glass and the switch on, both lists get `applyBackgroundStyle` in their styles. Flutter Discover already had `_glass = true` and showed glass on the emulator before this change (the reported flat default was not reproduced on Android); a widget test now pins it. React Native and HarmonyOS Discover have no Style switch and always use `liquidGlass`; the mini program Discover has no Style switch (nothing changed).
- Tests: `flutter test` (package 37, example 8 incl. new `example/test/discover_platform_test.dart`: status bar style per theme, Discover creation params: one bar with `embedsInNavigationBar` + `showsBackButton`, both lists `liquidGlass`); `flutter analyze` (info-level `deprecated_member_use` only, as before); `flutter build apk --debug` ok; Android `:app:testDebugUnitTest :app:assembleDebug` ok; RN `tsc` clean, jest 18/18; mini program `npm test` 133/133; `check-example-fold.sh`, `check-example-taglist.sh`, `check-screenshot-labels.sh` ok. HarmonyOS: hvigor builds `entry@emulator` and `entry@ohosTest` (emulatorTest) from `C:\cylbuild\harmonyos` after deleting its `oh_modules`/`.hvigor` and `ohpm install` (before that, a stale `oh_modules` failed in vendor modules); on the shared emulator 127.0.0.1:5555 (not started by this session, left running) `aa test` passed 24 tests, then `App died` at test 25 `examplesMenuOpensPlaceholderStyles`, twice; no HarmonyOS file changed, so not caused by this change, not isolated on a baseline.
- Screenshots (Android emulator-5558 API 37, started and stopped by this session): ![Android Discover glass default, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emu5558-20261126-discover-glass-default-light-dark.png) Android, CYL_Second_API_37 API 37 x86_64, Windows 11 Pro 10.0.22631, CYLSearchViewController 9710453 plus working tree, 2026-11-26 01:07 +13:00.
  ![Flutter on Android Discover, glass default and status bar, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-android-emu5558-20261126-discover-glass-statusbar-light-dark.png) Flutter 3.50.0 on Android emulator-5558 API 37, CYLSearchViewController 9710453 plus working tree, 2026-11-26 01:07 +13:00. Status bar transparent over the gradient with dark icons (light) and light icons (dark). Seen, not changed: the dark Flutter page's back arrow is dark on dark (native bar tint on Android does not follow the Flutter brightness).
- Mac must verify on the iOS simulator: (1) Flutter Discover first open (Discover tab, fresh launch, light and dark): back button inset from the left edge and the search bar starting at the same x as after an appearance change, no second layout pass needed; (2) status bar: dark text over the pale light gradient, light text over the dark gradient, on the Flutter tabs and the Discover page. If (1) still fails, report the first-open frame values (nav bar `layoutMargins`, `safeAreaInsets`).

## 2026-11-26 iOS repin: ClassifyMenu 1207883c (tab bar 08343e9f unchanged)

- Windows moved its platforms to ClassifyMenu `1207883c146511a0a4ab5fd0b2280656e22aee5f` (9 commits ahead of 6a2fbf25: Android scroll resampling, dark-glass icon lift on Android, HarmonyOS and the mini program, tests, docs; no iOS source change). iOS Podfiles, the Flutter and RN example Podfiles and `Podfile.lock` moved by the Mac session. CYLTabBarController stays `08343e9f`, Dealloc `4276a6da`.
- iOS suite (light simulator, incremental build): 201 tests, 0 failures. Simulator `9F762C22` and the app stopped after the run.

## DONE (2026-11-26): repin ClassifyMenu c0b183de (iOS board-inset model), HarmonyOS gallery freeze, Flutter dark back arrow (Win platforms)

- Pins: ClassifyMenu `c0b183de12c62c8b0b575b5a9ff0613f9a970468` (`feat/glass-backdrop`, replaces `1207883c`), CYLTabBarController `08343e9f`, Dealloc `4276a6da` unchanged. Updated: `android/merged/gradle.properties`, `harmonyos/oh-package.json5` (+ `sync-sub-repositories.sh` with `CYL_CLASSIFYMENU_DIR` at that SHA, vendor re-synced, mirror rebuilt from scratch), mini program `package.json` (sync-example not re-run, outputs are git-ignored). No example sets `sectionBoardInset` (grep), so no example adaptation was needed. iOS Podfiles are left to the Mac session.
- Geometry on Android (emulator-5558 `CYL_Second_API_37`, `wm density 480` = 360 dp wide, debug striped plate, script `C:/w/measure-board.js`, light and dark give the same numbers): Examples board outline 16 dp to 344 dp (script reads the first contrast change 1 dp inside, 17.3 / 342.3), first tag left edge 28.0 dp, so board-to-tag 12 dp as the rule (unset: 320 list gives board 16..304, tags 28..292; 360: 16..344, tags 28..332). Discover "Recent searches" board 16.0 .. 343.7 dp, tags from 28.0 dp (12 dp). Flutter example on Android (same list, dark) shows the same 16 / 28. Not measured: a tag touching the right end of the tag column (no Examples tag is long enough; the right side is symmetric by construction), a non-default `sectionBoardInset` (0 hugs, above 12 passes the margin) on a device, and the mini program card margin on a device.
- Screenshots: [Examples, light and dark, at c0b183de](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-examples-board-inset-light-dark-at-c0b183de.png) (Android emulator API 37, Windows 11, 2026-11-26); [Discover, light and dark, at c0b183de](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-discover-board-inset-light-dark-at-c0b183de.png); [Flutter Discover in dark mode, back arrow, at c0b183de](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-android-emulator-api37-20261126-discover-dark-back-arrow-at-c0b183de.png) (Android emulator API 37, Flutter debug APK, 2026-11-26).
- Flutter dark back arrow (Android): the arrow of the Discover bar is the native toolbar's `abc_ic_ab_back_material` (a tint of the creation-time theme); the plugin now tints it white or dark from the Flutter `brightness` at creation and on every update (`FlutterCylsearchPlugin.kt`, `tintBackArrow`), and the example's `AppBarTheme` sets `foregroundColor` / `iconTheme` / `actionsIconTheme` per brightness (`cylAppBarForeground`, test in `discover_platform_test.dart`). Verified on the emulator in dark mode: the arrow is white.
- HarmonyOS `examplesMenuOpensPlaceholderStyles` "App died" (test 25): it is an app freeze, not a native crash. faultlog `appfreeze-...THREAD_BLOCK_6S`: the ArkTS main thread was busy more than 6 s in JS (frame `BCStub_HandleReturnStwCopy`), the watchdog killed the process. Cause: `PlaceholderGalleryPage` (since `31bfd02`, glass tag lists for every demo menu) builds one `CYLTagListView` with 42 sections (168 glass tags with images) in one go. Baseline check on the same emulator, same vendor, same pin: with `ExamplesMenu.ets` of `31bfd02^` (List of cells) test 25 passes and the suite runs to the end (57 run, 55 pass, 2 errors); with the conversion at the new pin it dies at test 25 (24 pass), reproduced twice. Not isolated: whether it also dies at `1207883c` (the earlier run, "twice", says the old pin died too, so the pin is not the cause). Fix in the example: `CYLGalleryChunks.ets` (pure logic, host-tested in `scripts/host-logic-test.mjs`, 74 pass) builds the tag lists 6 sections at a time and adds the next chunk when the scroll reaches the end. After the fix the same emulator run: 57 run, 55 pass, 2 errors, no app death. The 2 errors (`multipleModeSearchBarAddsSearches`: no control labelled "iammert/MultiSearchView"; `searchControllerScreenUsesTheCoreOptions`: no Examples tag for row 5) also occur on the baseline file, were never reached before (the run died at 25), and are test-side lookups after the earlier list conversions; open TODO (a scroll before the lookup did not fix the second; reverted). The emulator 127.0.0.1:5555 was not started by this session (a placeholder app of another project sat idle in the background for hours); the app of this session was force-stopped, the emulator left running.
- Tests (one batch): Flutter package 37, example 9 pass; `flutter analyze` info-level `deprecated_member_use` only (7); `flutter build apk --debug` ok; Android `:cylsearch:testDebugUnitTest` full run 114 tests, 10 failed, all `CYLSearchViewQMUIPortTest` (SQLite, known); that class alone passes; `CYLTagListConfigurationTest.animationSourceTextSplitsOptionsAsTheEngineDoes` did not fail; `:app:assembleDebug` ok; RN `tsc` clean, jest 18/18; mini program `npm test` 133/133; HarmonyOS host logic 74/74; `check-example-fold.sh`, `check-example-taglist.sh` ok. Emulator 5558 shut down (density and night mode reset), the apps stopped.

## 2026-11-26 iOS repin: ClassifyMenu c0b183de (tab bar 08343e9f unchanged)

- Windows moved its platforms to ClassifyMenu `c0b183de12c62c8b0b575b5a9ff0613f9a970468` (853bfa2): 13 commits ahead of 1207883c, iOS part = header font 17 pt semibold, short header-to-board gap, `sectionBoardInset`, the glass card drawn untinted when `sectionBackgroundColor` is unset. iOS Podfiles, Flutter and RN example Podfiles, `Podfile.lock` moved by the Mac session; tab bar `08343e9f` and Dealloc `4276a6da` unchanged.
- iOS suite (light simulator, incremental build): 201 tests, 0 failures. Screenshot `docs/assets/ios-iphone18pro-sim-ios27.2-20261126-pin-c0b183de-header-untinted-board.png` (iOS, iPhone 18 Pro simulator, iOS 27.2, Xcode 27.2, macOS 27, at `7a79dca`, 2026-11-26, +13:00): headers smaller, the board see-through. Simulator `9F762C22` and the app stopped after the run.

## DONE (2026-11-26): HarmonyOS UI suite, two failing tests fixed (57/57)

- Failed at 853bfa2 (57 run, 55 pass, 2 errors): `multipleModeSearchBarAddsSearches` ("No control labelled
  \"iammert/MultiSearchView\"") and `searchControllerScreenUsesTheCoreOptions` ("No Examples tag for ...").
- Cause (tests only, no example defect): the Ports page and the Examples page are glass tag lists (`CYLTagListView`, 3-row
  fold). A tag draws no text uitest finds, so the Ports tag was looked up by its title; the Examples tag at row 5 sits
  behind the fold and, once expanded, can lie below the visible part of the page, where uitest does not report it.
- Fix: `tapDemoTag` in `CYLSearchUI.test.ets` finds a tag by id `CYLTagListItem-0-<row>`, taps the fold control
  `CYLTagListFold-0` when the tag is folded away, and swipes the page until the tag is above the tab bar. Both tests use
  it (Ports row 4, Examples row 5); the assertions are unchanged.
- Result: host logic tests pass; `entry@emulator` and `entry@ohosTest` (emulatorTest) build; `aa test` on the emulator
  127.0.0.1:5555 (idle: no app or test process, not started by this session, left running): Tests run: 57, Failure: 0,
  Error: 0, Pass: 57. The app was force-stopped afterwards.

## DONE (2026-12-09; TODO 2026-11-26): one search bar component for the navigation bar's field (Discover look in the core)

- Closed (2026-12-09, docs sweep): closed by the DONE entries of `9103ae5` and `81e9c95` below.
- Prompt (verbatim): "测试发现的 问题如下：search bar没有使用统一的searchbar组件，而是大量重复组件。 我确认下面的截图中至少存在两个searchbar 组件。第一个是符合预期的/tmp/xpr/run/s-disc-light.png  这个searchbar代码应该封装在core核心代码中，因为他完成了用stackview制作最外层组件，拥有分隔符，能适配暗黑模式。先确保该seachbar 是在core中，然后迁移下面两个的searchbar实现：复用该组件，不要采用多个seachbar实现。    /tmp/xpr/run/s-rem-dark.png /tmp/xpr/run/s-rem-dark.png  注意这里我说的searchbar指的是导航栏顶部的搜索输入框包括输入框边框。边框以外的区域并你在本次修改范围"
- Prompt (English): "Testing found a problem: the search bar does not use one shared search bar component, there are many duplicated ones. I confirm at least two search bar components in the screenshots below. The first, /tmp/xpr/run/s-disc-light.png, is as expected; its code should live in the core, because it is built with a stack view as the outermost component, has a divider and adapts to dark mode. First make sure that search bar is in the core, then migrate the two below to it: reuse the component, do not use several search bar implementations. (/tmp/xpr/run/s-rem-dark.png, twice.) By search bar I mean the input box at the top of the navigation bar, including the box's border. The area outside the border is not in the scope of this change."
- Finding: `CYLSearchBarView` (stack view, divider, dark mode) is in the core, but the Discover LOOK (bordered capsule, radius 18, soft shadow, no magnifier, 16 pt) was set in the example (`setUpSearchBar`), while the contact remark screen used a plain `UITextField` (grey fill) and the tag editor a default-styled bar.
- Plan: core preset `CYLSearchBarView.applyNavigationFieldStyle()` (+ ObjC name); Discover, remark name field and tag editor search call it; static code, one test batch.

## DONE (2026-11-26): one core search field for the navigation bar (iOS)

- Core: `CYLSearchBarView.applyNavigationFieldStyle()` (`Sources/CYLSearchBar/CYLSearchNavigationBar.swift`, ObjC `applyNavigationFieldStyle`): bordered capsule (radius 18), soft shadow, no magnifier, 16 pt Dynamic Type text, opaque white/black fill. The Discover look was example code before; now the example only calls it.
- Migrated: Discover (`setUpSearchBar`), the remark name (a plain grey `UITextField` before, now a `CYLSearchBarView` embedded with `embedInNavigationBar(of:)`; `nameField` stays as its text field), the Edit Tags search (`searchBar`). Only the field and its border changed.
- Found on the way: in the sheet the Edit Tags field was see-through in dark mode with the default fill; the preset's opaque fill fixed it.
- Test: `testContactTagsDemo...` asserts the remark title view is the core bar and both bars are bordered, radius 18, no icon. Full suite 201 tests, 0 failures. Screenshot: [one field, three screens](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261126-one-navigation-search-field-stitched.png) (iOS, iPhone 18 Pro simulator, iOS 27.2, Xcode 27.2, macOS 27, at `9103ae5`, 2026-11-26, +13:00).
- Not changed (outside "the navigation bar's input box"): the editing bar (`editingBar`), the search bar demos' own styles, other platforms (the Android/HarmonyOS/Flutter/RN/mini program fields were not looked at; no peer asked).

## DONE (2026-11-26): the Search tab uses the core search field too (owner chose "Replace with CYLSearchBarView")

- Prompt (verbatim): "补上缺失的图片 继续上面的任务" with two screenshots: the Edit Remarks screen and the Search tab ("Filter results", a system search bar). Prompt (English): "Here are the missing images, continue the task above." Owner answer to the question about the Search tab: "Replace with CYLSearchBarView".
- Change: `CYLSearchExampleViewController` (the Search tab) drops its `UISearchController` and uses `searchBar` (`CYLSearchBarView`, `applyNavigationFieldStyle()`, embedded with `embedInNavigationBar(of:)`, delegate `textDidChange` requeries). The "Repro: OFF/ON" button is gone (it toggled `hidesSearchBarWhenScrolling`, which no longer exists here); "Overlay" stays. Tests updated (results page asserts the core field, the covering tests use `searchBar`).
- Result: iOS suite 201 tests, 0 failures. Screenshot: [Search tab and Edit Remarks](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261126-search-tab-core-field-stitched.png) (iOS, iPhone 18 Pro simulator, iOS 27.2, Xcode 27.2, macOS 27, at `81e9c95`, 2026-11-26, +13:00).
- The Edit Remarks screenshot the owner sent showed the old grey field: an older build. This build (9103ae5 and later) shows the core capsule.
- Other platforms keep their Issue #1317 "Repro" page; not touched.

## TODO (2026-11-26): no system search bar on any platform; the navigation field preset on every platform

- Sweep (2026-12-09): `8995a7c` removed the system bars (no `UISearchBar` / `UISearchController` left). Left: WeChat DevTools rendering (owner AppID); marking rows E1 to E22 in docs/qmui-search-controller.md (this Mac); `:sample-yechaoa` still imports the system `SearchView` (UNVERIFIED whether it is in scope).
- Prompt (verbatim): "want the same preset exposed to Android, HarmonyOS, Flutter, React Native and the mini program。所有平台不允许使用系统searchbar，全部替换为 cylsearchbarview。主要改造core代码 找到本项目instructions 相关文件（可能包含根目录的agent Claude文件instructions 文件， 首先确认下面内容的归类。如果agent Claude文件文件超出每个文件200行限制，则优先放入docs 里的instructions文件夹合适文件，）以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入，并且在本次任务中就执行一次下面的指令：执行git 操作前，必须全文阅读git 对应的tag文件。再进行git操作。want the same preset exposed to iOS Android, HarmonyOS, Flutter, React Native and the mini program。所有平台不允许使用系统searchbar，全部替换为 cylsearchbarview。主要改造core代码.example中也不允许使用系统searchbar 替换为 cylsearchbarview"
- Prompt (English): "Expose the same preset (the Discover look: bordered capsule, soft shadow, no magnifier, opaque light/dark fill) on iOS, Android, HarmonyOS, Flutter, React Native and the mini program. No platform may use a system search bar; replace every one with CYLSearchBarView. Change mainly the core code; examples may not use a system search bar either. Find the instruction and skill files (decide the category first; past 200 lines in an agent file, use the fitting `docs/instructions` file; add files when missing), write in English, and carry out once in this task: read the git tag file in full before any git operation."
- Classification: the git rule is already in tag `git` (AGENTS.md "Git, commits and pull requests", `docs/instructions/git.md`, skill `cyl-commit`) since 2026-11-22; applied again here (git.md read in full before the first git operation of this task, see its section). The search-field rule is new: tag `core` (`docs/instructions/core.md`, "One search field"), tag `example-demos` (rule 8), skill `cyl-search-field`.
- Status: rules written; platform work below in this entry as it lands.
- 2026-11-26 Android / Flutter / React Native, step 1 (preset bridge): `CYLSearchBarView.applyNavigationFieldStyle()` in the Android core (radius 18 dp, shadow 0.06, no magnifier, 16 sp, opaque white / black fill; test `CYLSearchBarNavigationFieldStyleTest`); Flutter `CYLSearchBar(navigationFieldStyle:)` (Dart + `FlutterCylsearchPlugin.kt`) and React Native `navigationFieldStyle` (codegen spec + Android view) call it. iOS natives (`FlutterCylsearchPlugin.swift`, `CylsearchBarView.mm`) are for the Mac session to wire. TODO: example conversion (step 2); Android classes wrapping a system search widget become facades over `CYLSearchView` (see `docs/no-system-searchbar.md`).
- iOS decision (owner, 2026-11-26): "Rebuild on CYLSearchBarView". Plan and API map: [no-system-searchbar.md](no-system-searchbar.md). Windows messaged with the preset spec for Android, HarmonyOS, mini program, Dart/TS (the HarmonyOS `CYLSearchController.ets` follows the same facade model).

### HarmonyOS and mini program: the navigation field preset (2026-11-26)

- HarmonyOS core: `CYLSearchBarView.applyNavigationFieldStyle()` (bordered capsule radius 18, shadow 0.06, no magnifier, 16 fp text,
  fill resource `cyl_search_navigation_field_fill`: white light, black dark). Examples call it (Discover, Ports demos, Material
  search, search bar demo, contact tag search); the contact remark name is a `CYLSearchBarComponent`, no `TextInput` is left.
  Material search "colored" theme keeps only the indigo page background (the field is the opaque preset).
- Mini program core: `cylNavigationFieldStyle()`, `CYLSearchBarView.applyNavigationFieldStyle()`, and on `cyl-search-bar` the property
  `navigationFieldStyle` (a method cannot share a property's name, so the method is `applyNavigationFieldStyle()`). Example pages
  discoverSearch, lapism, reveal, contactTags (remark name) and the demo search bar use it; no `<input type="search">` or `<search>`.
- `CYLSearchController.ets` (HarmonyOS) already is a facade over `CYLSearchView` (no `Search()`); no change needed. The mini program has
  no class wrapping a system search widget.
- Tests: `node harmonyos/scripts/host-logic-test.mjs` 78 pass; mini program `npm test` 138 pass.
- TODO: not verified on device: HarmonyOS build (entry@emulator, ohosTest) and emulator run, WeChat DevTools rendering (opaque dark
  fill, remark field at 48 px height, multiple-mode `multiSearch` page and yechaoa toolbar keep their own looks: no field box / icon only).
- 2026-11-26 Android / Flutter / React Native, step 2 (examples): the contact remark name, the new-tag input, the contact tags search and editing bars (Android, Flutter, React Native) and Android Discover use the core field with the preset (`applyNavigationFieldStyle()` / `navigationFieldStyle`); the system `EditText`, `TextField` and `TextInput` search or text inputs are gone from those examples (leftover greps: Android `EditText|SearchView`, Flutter `TextField|SearchBar|SearchAnchor`, RN `TextInput` find none outside the ported libraries' replicas). Tests: Flutter 37 + example 9 pass, RN jest 18 pass and tsc clean, Android `:cylsearch:testDebugUnitTest` 105 of 115 pass (the 10 failures are the known `CYLSearchViewQMUIPortTest` SQLite pointer failure in the full suite, not touched here). TODO: Android classes that wrap a system search widget as facades over `CYLSearchView` (`docs/no-system-searchbar.md`); the cjj reveal / lapism port demos keep their library-specific field looks.
- 2026-11-26 iOS bridges wired to Windows' `navigationFieldStyle` (b9e5982): `FlutterCylsearchPlugin.swift` and `CylsearchBarView.mm` call `applyNavigationFieldStyle()` when the flag is true and then skip the shadow, style and magnifier overrides. Static code; the RN and Flutter iOS test batch (contact tags remark and search fields) is chenyilong-3e's. Windows status: HarmonyOS and mini program preset 9973e0e, examples on the core field efc8fe1; HarmonyOS `CYLSearchController` is already a facade over `CYLSearchView`; Android and the mini program wrap no system search widget.

## DONE (2026-11-26): iOS has no system search bar left (core, examples, tests)

- Prompt: see the entry "no system search bar on any platform" above; the owner chose "Rebuild on CYLSearchBarView" and, after the advisor comparison, option 1 (keep the delegate-driven API).
- Core: `CYLSearchController` rebuilt over `CYLSearchBarView` with its own page (no `UISearchController`, no `UISearchBar`); `CYLSearchBar` deleted; `CYLSearchTableViewController.searchBar` is a `CYLSearchBarView?`; `CYLSearchBarAppearance` no longer probes a system bar; `CYLSearchHeaderSnapper` lost its UIKit initializer. Breaking change to the published API (see [no-system-searchbar.md](no-system-searchbar.md)).
- Examples: Search controller, Navigation item, Collection view, Bar in a view, Short list and the Search bar styles screen run on the new controller; the Search bar styles screen uses `leadingView` / `trailingAccessoryViews`. `CylsearchListView.mm` already used `CYLSearchView`.
- Grep done: `grep -rnE "UISearchBar|UISearchController|UISearchTextField" Sources CYLSearchExample CrossPlatform/*/ios` (outside Pods and vendor) returns 0 hits.
- Tests removed or rewritten (each, with the reason):
  - `CYLSearchBarStyleTests.swift` deleted: every test was about the `UISearchBar` subclass `CYLSearchBar`, which no longer exists; `CYLSearchBarView` has its own style tests.
  - `CYLSearchAPIFenceTests`: `testSearchBarMembers` and the fence of removed members (`searchController`, `hidesNavigationBarDuringPresentation`, `forwardsAppearanceFromContentsViewController`, the two status bar providers, the five `UISearchController` callbacks) removed.
  - `CYLSearchControllerLifecycleTests` rewritten (31 tests to 10): kept E2, E3 (leaks), E8, E9 (empty view), E10, E16, E17, history, delegate order, plus the new "search bar is the core field". Dropped because they only test UIKit's presentation: E1 (presentation context and results inset), E4 (obscuring), E5 (system view loaded), E6 (Cancel after non-animated deactivate), E7 (results inset across push), E20 (forwarded appearance), E21 (navigation bar resynchronization, redraw after animated push), E22 (status bar providers), the two guard tests (the presentation guard is gone), `testNoSelectorOverridesAPrivateSuperclassMethod` (no system superclass), B7 to B9 (system bar cancel jitter, header frame, background image, bar tint; the core field has no system background).
  - `CYLSearchControllerSwipeTests` rewritten (9 to 2): E11 to E14 tested the window snapshot and UIKit presentation; the new page slides itself, so only the recognizer and the option are checked (XCTest cannot make a screen-edge touch).
  - `CYLSearchIssueScenarioTests`: the two I3 tests about the system bar's black band and hidden background deleted; `hidesNavigationBarDuringPresentation` lines removed; sampling uses the model frame because the core no longer animates the field.
  - `CYLSearchCoreObjectiveCSmokeTests.m`: the two `CYLSearchBar` methods (`testSearchBarFromObjectiveC`, `testSearchBarObjectiveCMembersAreFenced`) and the removed members of the controller fence deleted.
  - Smaller edits: covering tests use `activePageView`; the scroll indicator is not content in `viewsCoveredByView`; the keyboard test measures without a real keyboard.
- Result: iOS suite 141 tests, 0 failures (201 before; 60 tests removed or merged, listed above). Screenshot: [three demos on the core field](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261126-search-controller-on-core-field-stitched.png) (iOS, iPhone 18 Pro simulator, iOS 27.2, Xcode 27.2, macOS 27, at `8995a7c`, 2026-11-26, +13:00). Simulator `9F762C22` stopped after the run.
- Not done: other platforms' systems bars are Windows' (messaged); HarmonyOS reports `CYLSearchController` already a facade over `CYLSearchView`.

## TODO (2026-11-26): CYLSearchBarView focuses its field whenever it appears (viewDidAppear-like), through CYLDeallocBlockExecutor

- Sweep (2026-12-09): iOS done; Dealloc pull request 29 merged. Left: Android, HarmonyOS and the mini program on the executor (CYLDeallocBlockExecutor); the return from background on the iOS simulator (this Mac); the keyboard on the other platforms (phone).
- Prompt (verbatim): "为cylseachbar实现出现屏幕就立即执行键盘聚焦功能，预期是第一次进入seachbar所在页面，前后台切换，切换tababr等等场景，只要是消失后重新出现就触发自动聚焦。类似iOS里的viewdidappear事件。为本仓库的core核心代码改spec配置依赖 CYLDeallocBlockExecutor 。借助CYLDeallocBlockExecutor完成该生命周期管理，如果无法实现 修改CYLDeallocBlockExecutor 新增代码API完成。"
- Prompt (English): "Make CYLSearchBar focus its keyboard the moment it appears on screen: the first time the page with the search bar is entered, on switching to the background and back, on switching tab bar tabs, and so on: every time it reappears after having disappeared, focus automatically, like iOS's viewDidAppear. Change this repository's core spec configuration to depend on CYLDeallocBlockExecutor. Use CYLDeallocBlockExecutor for the life cycle management; if it cannot do it, change CYLDeallocBlockExecutor and add code or an API."
- Finding: the library already has `didEnterScreen` / `didLeaveScreen` for any `UIView` (window, hidden, alpha, scroll visibility), which covers the first entry, tab switches and push / pop. It has NO event for "the app became active again while the view is on screen" (its own docs: "app foreground / background never feeds an appear event" on Flutter; iOS has no source either). So the library needs a new generic event.
- Plan: (1) CYLDeallocBlockExecutor: new derived event `didBecomeActiveOnScreen` (owner: the Dealloc session, requested by message); (2) this repo: `CYLSearchViewController.podspec` depends on `CYLDeallocBlockExecutor`, Podfile pin moves to the new SHA; `CYLSearchBarView.focusesOnAppear` (NO by default) registers `didEnterScreen` and `didBecomeActiveOnScreen` callbacks and calls `showKeyboard()`; Discover and the Search tab turn it on; (3) other platforms through their own life cycle ports (Windows).
- Status: spec sent to the Dealloc session; iOS side in progress.
- 2026-11-26 stage 1 done on iOS: `CYLSearchViewController.podspec` depends on `CYLDeallocBlockExecutor ~> 1.4`; `CYLSearchBarView.focusesOnAppear` (NO by default) registers CYLDeallocBlockExecutor's `didEnterScreen` on the bar and focuses the field; Discover and the Search tab turn it on; test `testFocusesOnAppearEveryTimeTheBarReappears` (first entry, remove and re-add as a tab switch or push does, option off). iOS suite 142 tests, 0 failures. Not yet: return from the background (needs the new `didBecomeActiveOnScreen` event of CYLDeallocBlockExecutor, requested from its session; repin and a test follow). Other platforms (Windows): Android, HarmonyOS, Flutter, RN, mini program through their own life cycle ports (message sent).
- 2026-11-26 Android, Flutter, React Native (same TODO, option `focusesOnAppear`, default false, same name everywhere):
  - Android core `CYLSearchBarView.focusesOnAppear`: the appear moments are attach to the window, visibility change to VISIBLE, window focus gained and ON_RESUME of the lifecycle owner (`ViewTreeLifecycleOwner`, else the host Activity); focus = `showKeyboard()`. No new dependency, no pin change. TODO: CYLDeallocBlockExecutor's Android dependency is deferred until the library ships a new on-screen event; the moments then move to it.
  - Owner filter (new, 2026-11-26, overrides the unconditional behavior): the field auto-focuses ONLY when the bar is embedded in a toolbar (`embedInToolbar`) that currently shows a back button (navigation icon) and the bar is on screen. No back button (root tab, plain bar) never auto-focuses even with the flag true. Same rule asked of the other platforms.
  - Flutter: named argument `focusesOnAppear` goes in the creation parameters; `FlutterCylsearchPlugin.kt` applies it to the core and answers a `focus` method call (`showKeyboard()`); Dart sends `focus` on the pop of the route above (secondary animation dismissed) and on `AppLifecycleState.resumed` (the package has no RouteAware, so the route's `secondaryAnimation` serves). The Android filter above applies to those calls too. iOS native files untouched (Mac).
  - React Native: prop `focusesOnAppear` in `CylsearchBarViewNativeComponent.ts`, Android manager sets the core's flag. No JS-side moments: the package has no navigation hook, and an AppState listener cannot know whether the bar is on screen; the native Android moments cover resume. iOS (`CylsearchBarView.mm`) untouched (Mac).
  - Examples: Discover (back button) turns it on in Android, Flutter and RN; the Android Search tab sets the flag but, being a root tab without a back button, will not auto-focus (by the filter). Flutter and RN Search tab demos use `CYLSearchView`, not a bar, and set nothing.
  - Tests: Robolectric `CYLSearchBarFocusesOnAppearTest` (with arrow focuses on entry, re-attach, visible, resume, turning on; without arrow and plain bar never; off by default); Dart parameter test.
  - Not verified: no device run, no real soft keyboard, Flutter route / lifecycle path (Dart) only by the parameter test, RN native view not built.
- 2026-11-26 HarmonyOS and WeChat mini program (same TODO, option `focusesOnAppear`, default false):
  - Owner filter (2026-11-26, overrides the unconditional behavior): auto-focus ONLY when the bar sits in a navigation bar that currently shows a back button and the bar is on screen; no back button (root tab or page, plain bar) never auto-focuses even with the flag true.
  - HarmonyOS: `CYLSearchBarView.focusesOnAppear` and `showsBackButton` (set by `CYLSearchNavigationPage` from `showsBack`; the arrow `navigationIcon` counts too). Moments: `CYLSearchBarComponent.aboutToAppear`, `onVisibleAreaChange` (hidden to visible), application foreground (`applicationStateChange`), and `barDidAppear()` for a host's `onPageShow`; focus = `focusControl.requestFocus` through `showKeyboardWhenDrawn`. Pure decision `cylSearchShouldFocusOnAppear` (with / without back, iconified, editing) and `cylSearchVisibilityAppeared` in `host-logic-test.mjs`.
  - Mini program: `cyl-search-bar` property `focusesOnAppear` (Boolean, false); moments `attached` and `pageLifetimes.show`; the input's `focus` is set false, then true. Back button = `navigationIcon` "arrow" or `getCurrentPages().length > 1` (`cylSearchHasBackButton`). `cyl-search` passes the property to its inline bar. Test `test/focus_on_appear.test.js`.
  - Examples: HarmonyOS Discover (back button when pushed) and mini program discoverSearch keep it on; the HarmonyOS Search tab (`SearchExample`) and the mini program Search tab (reproduction, `cyl-search inline`) set the flag but, as root tabs without a back button, will not auto-focus.
  - Dependencies: no CYLDeallocBlockExecutor dependency and no pin change; TODO until Mac announces the unified pin pair (the library's foreground event is not shipped yet); the moments then move to it.
  - Tests: `node harmonyos/scripts/host-logic-test.mjs` 81 pass, 0 fail; mini program `npm test` 143 pass, 0 fail.
  - Not verified: no device, emulator or DevTools run; ArkUI `onVisibleAreaChange` / `applicationStateChange` / `focusControl` and the mini program `pageLifetimes.show` and input `focus` toggle only by static code and the pure-logic tests; no real soft keyboard; the ArkTS code was not compiled.

## DONE (2026-11-26): keyboard life cycle of CYLSearchBarView and the default search button (iOS)

- Prompts (verbatim): (a) "最好是在管理cylseachbarview 这个最小控件的生命周期。这样可以应用在所有容器中。advisor帮忙设计CYLDeallocBlockExecutor的api以及本项目如何调用，sonnet实现。唤起的键盘也应是底部有搜索按钮的特定键盘类型 advisor在设计时也应考虑用户点击seachbarview以外的任何区域都应隐藏键盘。这也需要生命周期管理 包括容器内的滚动手势或者滚动事件"; (b) "cylsearchbar 参考 下面的已经实现的例子 /tmp/xpr/run/s-disc-new.png 将cylsearchbar里的组件 search字样，文字或者icon作为初始化时候的默认配置。保留控件。默认显示文字。并在core中内置搜索🔍icon。允许用户选择文字还是icon类型。且允许自定义icon或文字。所有example必须遵循该协议，必须至少出现一个保留的默认的搜索按钮。"
- Prompt (English): (a) manage the life cycle in the smallest component, the search bar view, so it works in every container; the keyboard has the Search key; any touch outside the bar, including scroll gestures and scroll events in the container, hides the keyboard; design the CYLDeallocBlockExecutor API with the advisor, implement; (b) take the "Search" word (text or icon) of the Discover bar as the default configuration of the bar at init: keep the control, show text by default, built-in magnifier icon in the core, the user may choose text or icon and custom text or icon; every example must follow it with at least one kept default search button.
- CYLDeallocBlockExecutor (PR #29, `775fc2f67ba34eabbc17d6a9fbd941e4b1742399`, branch `feat/screen-focus-events`): events `didBecomeActiveOnScreen` and `didTouchOutside`; library tests 88/88 Debug and Release.
- Core: `CYLSearchViewController.podspec` depends on `CYLDeallocBlockExecutor ~> 1.4`; the three iOS Podfiles pin `775fc2f6`. `CYLSearchBarView`: `focusesOnAppear` (didEnterScreen + didBecomeActiveOnScreen, waits for a running transition), `dismissesKeyboardOnOutsideTouch` (YES; observes `didTouchOutside` only while editing; not for editing bars), Search key, default search button (`showsSearchButton`, `searchButtonStyle` `CYLSearchBarSearchButtonStyle` text / icon, `searchButtonTitle`, `searchButtonImage`, `searchButtonHandler`, `searchButtonItem`; localized "search.button" in en, ja, zh-Hans, zh-Hant).
- Examples: Discover uses the built-in button (its own text item and divider are gone; `searchButtonHandler` keeps "search the placeholder when empty"); every other bar shows the default button (remark name field too, per the owner's rule); the remark field no longer overrides the Done key.
- Tests: iOS suite 144 tests, 0 failures. New: default search button (style, custom title and icon, handler, delegate also for empty text, editing bar has none), Search key and outside touch (observed only while editing; `hideKeyboardForOutsideTouch` driven directly because XCTest cannot create a `UITouch`), focus on appear. Three older tests opt out of the default button (their subject is the owner's items, or the Cancel and accessory sizing).
- Seen on the simulator (iPhone 18 Pro, iOS 27.2): Discover focuses itself on entry with the blue Search key; the "Search" button sits after the camera and the built-in divider. Not checked on a device: real touches (tap on a tag hides the keyboard, drag hides it, tap on the bar's own camera does not) and the return from the background; TODO with axe.
- Open: Windows reported an owner filter for `focusesOnAppear` (auto-focus only when the bar sits in a navigation bar that shows a back button and is on screen); not applied on iOS, awaiting the owner's confirmation here because it narrows the 2026-11-26 order (tab switches would not focus on a root tab).
- Open: iOS Flutter and React Native bridges still have to pass `focusesOnAppear`, `showsSearchButton`, `searchButtonStyle`, `searchButtonTitle`, `searchButtonImage` (Windows owns the Dart and TypeScript side; spec sent).
- 2026-11-26 iOS bridges: `FlutterCylsearchPlugin.swift` reads `focusesOnAppear` and answers the 'focus' call; `CylsearchBarView.mm` passes the prop (static; the RN and Flutter iOS batch is chenyilong-3e's). The default search button parameters (`showsSearchButton`, `searchButtonStyle`, `searchButtonTitle`, `searchButtonImage`) are not in the Dart and TS API yet (Windows).

## TODO (2026-11-26): first-level search bar as the whole bar in the navigation bar, back button in and out (Android core, Flutter, React Native bridges)

- Sweep (2026-12-09): iOS and the emulator runs done (`10e1cb7`, `ea757a4`, `e8b4927`, `3289796`). Left (this Mac): Flutter predictive back does not drive the bar (no `PopScope`); the React Native hardware back reverse animation was never run. Owner: the README `goBack()`.
- Prompt: verbatim in [example-demos.md](instructions/example-demos.md), rule 10 (screen recording of a shopping app).
- Android core API (`CYLSearchBarView`, Mac mirrors the names on iOS; HarmonyOS and the mini program follow iOS):
  - `embedInToolbar(toolbar)` is the default: the bar is the WHOLE bar, full width; `respectsSafeArea` (true) turns the system bars' and cutout's left/right insets into the toolbar padding.
  - `showBackButton(animated = true)`, `hideBackButton(animated = true, completion)`: the navigation icon fades and slides in or out (alpha + translation, 0.25 s) while the toolbar's start inset and the bar's own start inset follow, so the width shrinks or grows smoothly; the core does the width, the page sets none.
  - `backButtonProgress` (0 to 1), `isBackButtonShown`, `setBackButtonProgress(p)` for an interactive gesture, `backPressedCallback(onBack)` (predictive back: progress follows the gesture, cancel brings the button in, commit hides it then calls `onBack`), `backButtonHandler`, `backButtonDrawable`.
  - `onFirstLevelTap: (() -> Unit)?` makes the bar the push trigger: a tap on the field (not the items) does not edit; the core calls `showBackButton(true)` then the handler. `pushesOnTap` (read-only), `performFirstLevelTap()`.
  - The second-level page builds the same bar (same style), `focusesOnAppear = true`, embeds it, calls `showBackButton(true)` after attach; back (button or gesture) calls `hideBackButton(true) { pop }`.
- Bridges (same names, iOS native files untouched, Mac wires them): Flutter `CYLSearchBarView(pushesOnTap, onFirstLevelTap, animatesBackButton)`, method channel call `didTapFirstLevel`, parameters `pushesOnTap`, `animatesBackButton`; `showsBackButton` changes after creation now animate on Android. React Native props `pushesOnTap`, `animatesBackButton`, event `onFirstLevelTap` (codegen spec `CylsearchBarViewNativeComponent.ts`).
- Examples: Android (`CYLSearchTabBars.kt`: `cylTabSearchBar` one style per tab, `CYLExamplePage.searchStyleKey`, `CYLSearchDiscoverHomeFragment`, second-level `CYLSearchDiscoverFragment.newInstance(key)`, `MainActivity` predictive back via `CYLInteractiveBack`); Flutter (`example/lib/tab_search_bar.dart`, `cylFirstLevelAppBar`, `cylPushSearchPage`; the Discover page takes a `tab`); React Native (`FirstLevelBar`, `TAB_LOOKS` in `example/src/App.tsx`). The plus-button bar demo and the QMUI replica screens keep their own bars (they are not first-level search entries).
- Tests (one batch, 2026-11-26): Android `CYLSearchBar*` 42 tests 0 failures (new `CYLSearchBarFirstLevelTest` 8), app unit tests 15 pass; Flutter plugin `flutter test` 39 pass (+1 new), example 9 pass, analyze only the pre-existing `material.dart` deprecation infos; React Native jest 18 pass, `tsc` clean.
- Not verified: no device or emulator run (no screen recording of the transition), the animation only by Robolectric end states; Flutter on Android: the back button animates out before the pop, but the Flutter route back gesture itself does not drive the bar; React Native: the hardware back unmounts the second page without the reverse animation; the Flutter and RN native bars were not built; iOS native files untouched (Mac wires `pushesOnTap`, `animatesBackButton`, `didTapFirstLevel` / `onFirstLevelTap`).

- 2026-11-26 icon style of the default search button (prompt, verbatim: "icon搜索保留控件，参考附件样式 注意icon搜索样式，icon以及背景边框，总体是一个cylanimateditemview"; English: "the icon search keeps the control, follow the attached style; the icon, its background and border are one CYLAnimatedItemView"): `.icon` is a filled capsule (28 pt high, 16 pt side insets) with the magnifier in the inverse color (black with white in light mode, white with black in dark mode), drawn by the item's own `CYLAnimatedItemView` style. New `CYLSearchBarItem` properties `cornerRadius` (`automaticCornerRadius`, 0 square, `CYLAnimatedItemCornerRadiusCapsule`), `borderColor`, `borderWidth`, `itemHeight`; no extra views. The Search tab example uses the icon style, Discover the text style. Suite 144 tests, 0 failures. Screenshots `/tmp/xpr/run/c-search-icon.png`, `c-search-icon-dark.png`.

## DONE (2026-11-26, static, not run on a device): first-level search bar in the navigation bar, HarmonyOS and the mini program

- Prompt: verbatim in [example-demos.md](instructions/example-demos.md), rule 10 (screen recording of a shopping app). Names are the ones the Android session chose (iOS mirrors them): `showBackButton(animated = true)`, `hideBackButton(animated = true)`, `backButtonProgress` (0 to 1), `isBackButtonShown`, `pushesOnTap`, `onFirstLevelTap` (hook, runs after the back button started to come in), `firstLevelTapped()`, `syncBackButton(isRootPage, animated)`, presets `applyPreset(CYLSearchBarPreset.x)`.
- HarmonyOS core (`harmonyos/cylsearch`): `CYLSearchBarView` gets the API above; the new component `CYLSearchNavigationTitleBar` is the navigation bar's content (back slot 0 to 32 vp animated with `animateTo` over `backButtonProgress`, the bar is `layoutWeight(1)` so its width follows, 16 vp insets inside the safe area; a transparent layer over a `pushesOnTap` bar takes the tap). With its `stack` parameter the back button follows the `Navigation` stack through `NavPathStack.setInterception` (willShow: in on a push, out when the root page is the target, so the system back gesture and the back button reverse it; one interception per stack). `CYLSearchNavigationPage` uses it. `CYLSearchBarPreset` (navigationField, pill, rounded, outlined, centeredCapsule) via `applyPreset`. Pure logic (state machine, widths, tap action, presets) sits in the "Pure logic" part of `CYLSearchBarView.ets`.
- HarmonyOS example: each tab root shows its own preset as the whole bar: Search `pill`, Examples `rounded`, Search bar (plus) `outlined`, Tag style `centeredCapsule`, Discover `navigationField` with camera and Search button (the reference look). A tap pushes the new second-level page `SearchSecondLevelPage` (`demos/FirstLevel.ets`: the same preset, keyboard up, Recently searched and Popular lists from the Discover data), Discover pushes its own page. The Discover tab no longer opens its page by itself. Pages call only `cylFirstLevelBar(preset, placeholder, stack)` (`pushesOnTap`, `onFirstLevelTap`).
- Mini program core (`src`): `core/CYLSearchNavigationBar.js` (pure functions `cylBackButtonRequest`, `cylBackSlotWidth`, `cylBarWidth`, `cylFirstLevelTapAction`, `cylBackButtonWantedFor`; the class has the API above); `cyl-search-navigation-bar` has `pushesOnTap`, `pushUrl` (default navigation `wx.navigateTo`), event `firstleveltap`, methods `showBackButton` / `hideBackButton`, the bar is flex with a CSS transition on the back slot (0.25 s), and the component's `pageLifetimes.show` takes the back button out again when the first-level page is shown (native swipe back or back button). `cyl-search-bar` has the `preset` property; `CYLSearchBarView.applyPreset(name)`.
- Mini program example: `demo-components/cyl-demo-first-level-bar` (one core call per tab) and `pages/searchSecond`; tabs Search `pill` (the Issue #1317 reproduction stays as the Examples row), Examples `rounded`, Search bar `outlined`, Tag style `centeredCapsule`, Discover `navigationField` with items (no auto push any more).
- Tests (run once at the end): `node harmonyos/scripts/host-logic-test.mjs` 90 pass, 0 fail (81 before this task plus the state machine, presets and examples-use-the-core checks); mini program `npm test` 154 pass, 0 fail (new `test/first_level_navigation.test.js`).
- Not verified: no DevEco build, no emulator or device, no WeChat DevTools run. Unchecked: ArkTS compile of the new struct and the `setInterception` typing (`NavBar` alias, `NavigationOperation`), the animateTo re-layout of the `Row`, hit testing of the tap layer over the bar's items, tab bar overlap, the iOS-style swipe back on the mini program (and that `pageLifetimes.show` fires before the return animation ends), CSS transition on real WeChat.
- TODO: the Examples-menu pushed pages (Search bar, Search and refresh, Material samples) keep their in-page bars; on HarmonyOS the "Overlay" button and the "Repro" switch of the Search tab live only on the pushed Search-and-refresh page now; the default search button (core.md rule 5) is not in the HarmonyOS or mini program core yet (the Discover items add their own); the round black search button of the recording is a text item with the core's item look (radius 10), not a round one; first-level bar of the pushed `showsBack` pages is unchanged.
- 2026-11-26 library and pins: CYLDeallocBlockExecutor now has `appDidBecomeActiveOnScreen` (PR #30, built by its own session, renamed from `didBecomeActiveOnScreen`, `32c2103`) and my `didTouchOutside` on top (PR #29, base `feat/did-become-active-on-screen`, `eab21d10f8e80ccee67e6e74271cd5bc6ff9a50e`, library tests 90/90 Debug and Release). The three iOS Podfiles pin `eab21d10`; both PRs must merge (#30 first) before the pin can name a master commit. The bar uses `didEnterScreen`, `appDidBecomeActiveOnScreen`, `didTouchOutside`.
- 2026-11-26 back-button filter for `focusesOnAppear` applied on iOS (relayed twice by the Windows session as the owner's decision; also written in example-demos.md rule 10): auto-focus only when the bar is embedded in a navigation bar that shows a back button; root tab pages and plain bars never focus (the Search tab example no longer auto-focuses; Discover, pushed from the first-level page, does). `focusesOnAppear` also asks the library to re-evaluate the screen state after each layout, because a system-owned bar is only re-evaluated at window moves. Test: root page does not focus, pushed page focuses and focuses again after a pop. If the owner reverses the decision, remove `isInNavigationBarWithBackButton` from `focusIfAppearing()`.
- Still open: example-demos.md rule 10 (primary-page search bar push: back button animates in, width shrinks, push; swipe back reverses) is not built on iOS yet; Windows pushed API names (showBackButton, hideBackButton, backButtonProgress, pushesOnTap, onFirstLevelTap, applyPreset) for the other platforms.

## DONE (2026-11-26): default search button on Android, Flutter and React Native (Win session)

- Context: owner order "implement the default search button in the core and make every example show it" (core.md rule 5, example-demos.md rules 9 and 10); iOS is done by the Mac session (`Sources/CYLSearchBar`).
- Done in the bridge commit: Android core `CYLSearchBarView` (`showsSearchButton`, `searchButtonStyle` Text/Icon, `searchButtonTitle`, `searchButtonImage`, `searchButtonHandler`, `searchButtonItem`; the item gained `cornerRadius`, `borderColor`, `borderWidth`, `itemHeight`); the text is the existing localized `cyl_search_submit` ("Search", ja, zh-Hans, zh-Hant); Flutter (`showsSearchButton`, `searchButtonStyle`, `searchButtonTitle`, `searchButtonHandler`, method `didTapSearchButton`) and React Native (props of the same names, `hasSearchButtonHandler` and event `onSearchButtonTap` behind the `searchButtonHandler` callback) with their Android native sides and the codegen spec.
- Tests: `CYLSearchBarSearchButtonTest` (Android), a Dart parameters test, a TypeScript props test. Run once at the end of the task.
- Core, second commit: the icon pill is concentric (end padding = (field height - pill height) / 2, same gap above, below and at the end; Robolectric test).
- Examples: the Android, Flutter and React Native tab bars and Discover pages use the core default button (round icon on the camera tab, text on the others, `searchButtonHandler` pushes or searches), their own "Search" text items and explicit dividers are gone; the other bars show it by default; editing bars have none.
- TODO: not verified on a device or emulator (static code, unit tests only); an empty-text tap on the search page calls `searchViewDidSubmitText` and may close it (`closesOnSubmit`), to decide with iOS; the iOS RN and Flutter native sides are the Mac session's.

## DONE (2026-11-26, static, not run on a device): default search button on HarmonyOS and the mini program

- Prompt (owner, relayed by the coordinator): "implement the DEFAULT SEARCH BUTTON in the core and make every example show it", iOS names mirrored (core.md rule 5, example-demos.md rule 9). Addendum from Mac: the `.icon` pill is concentric in the field (gap above = gap below = gap at the right, `(fieldHeight - itemHeight) / 2`, 4 for 36 and 28), done in the core, never in an example. The `focusesOnAppear` rule is unchanged (pending a user decision).
- API (same names on both platforms): `showsSearchButton` (true; false for editing bars, multiple mode has none), `searchButtonStyle` (`text` | `icon`; HarmonyOS enum `CYLSearchBarSearchButtonStyle`), `searchButtonTitle`, `searchButtonImage`, `searchButtonHandler`, `searchButtonItem` (not in `items`), `searchButtonTapped()`; `CYLSearchBarItem.cornerRadius` (`CYLSearchBarItemCornerRadiusAutomatic` -1, `CYLSearchBarItemCornerRadiusCapsule` 1000), `borderColor`, `borderWidth`, `itemHeight`. Localized "Search" (`cyl_search_button`: Search, 搜索, 搜尋, 検索). A tap submits the text; `searchButtonClicked` (mini program event `submit`) also fires for empty text. `.icon` = filled capsule, 28 high, 16 side insets, black with white magnifier in light mode, white with black in dark mode (HarmonyOS resources `cyl_search_button_fill` / `cyl_search_button_glyph` with a dark qualifier).
- HarmonyOS: `CYLSearchBarComponent` draws the button inside the field after the items (divider only when an item precedes it); the first-level tap moved from a layer over the whole bar to the field (`onClick` on the field, input `hitTestBehavior` none while `pushesOnTap`), so the items and the button keep their taps. Example: Discover and its entry bar lost their own Search text item and divider (the camera stays an owner item), the Search tab uses the icon style (`cylFirstLevelBar(..., searchButtonStyle)`, passed to the second-level page), every other bar shows the default text button, editing bars hide it.
- Mini program: `cyl-search-bar` properties `showsSearchButton`, `searchButtonStyle`, `searchButtonTitle`, `searchButtonImage`, `pushesOnTap` (the field cover triggers `firstleveltap`; the navigation bar's transparent layer is gone, the page forwards the event to the new `firstLevelTapped()`); example: the first-level demo component forwards, Discover items lost their own Search item and divider, the Search tab uses the icon style (also on `searchSecond`).
- Tests (one batch): `node harmonyos/scripts/host-logic-test.mjs` 102 pass, 0 fail (90 before; new: visibility, divider, looks, tap action, item radius and height, names, localized strings, concentric gaps, examples add no own Search item); mini program `npm test` 162 pass, 0 fail (154 before; new `test/default_search_button.test.js` 8: model, looks, item API, tap, concentric gaps, component data, first-level field versus button tap, examples add no own Search item and never hide it). Two older regexes of the item corner radius follow the new helper.
- Not verified: no DevEco build, no emulator or device, no WeChat DevTools run. Unchecked: the ArkTS compile (getter `searchButtonItem` read in `build`, `hitTestBehavior` on the input, the `responseRegion` of the 28 high pill), that the field `onClick` still receives taps beside the input on a device, the visual concentric gap (the item view's own insets and the 36 vp minimum of `CYLTagButtonHost`), the mini program `cyl-tag-button` honoring `itemHeight` 28, the `cover` above the input and below the items, bubbling of `firstleveltap` handling in the page, dark mode colors.
- TODO: the mini program and HarmonyOS READMEs do not list the new API yet (README.md is not touched in this task); the "Overlay" and "Repro" items are unchanged.

- 2026-11-26 pill spacing and the depth rule (prompt, verbatim: "调整搜索按钮上下右侧间距达到附件效果。注意该调整应在cyltseachbarview的core 核心代码中完成 调整自动对焦键盘与左侧返回按钮的绑定，改为更通用的方案，如果不是在一级页面，二级及以上页面自动对焦。我认为这个和左侧返回按钮效果一致且更通用。更好实现。通知macos session相关要求改动"; English: "adjust the search button's top, bottom and right spacing to the attachment, in the core; replace the binding of the auto-focus to the left back button by a more general rule: on a second-level or deeper page, not on a first-level page; notify the macOS session of the changes"):
  - Core `CYLSearchBarView`: the icon button is a capsule 28 pt high (its own `itemHeight`, honored by `CYLSearchBarItemButton.sizeThatFits`) inside the 36 pt field, and the field ends its trailing views at `(fieldHeight - itemHeight) / 2` = 4 pt instead of the usual 12 pt inner inset when the default icon button is last, so the gap is the same above, below and at the right (the outlines run concentric). Test `testIconSearchButtonHasAnEqualGapOnThreeSides`.
  - Auto-focus rule: `focusesOnAppear` now focuses only on a second-level or deeper page: `CYLSearchBarView.isOnSecondLevelOrDeeperPage` (the page that holds the bar, or the top page for a navigation-bar title view, is not the first view controller of its navigation controller; a `CYLSearchNavigationBar` with a back item counts), replacing the back-button check (`hidesBackButton`, left items no longer matter). Test covers title-view bars and plain bars on root and pushed pages.
  - Suite 145 tests, 0 failures. Screenshot `/tmp/xpr/run/d-search-pill.png`: equal gaps; the Search tab (first level) does not focus.
  - Notified: chenyilong-3e (Mac RN and Flutter iOS), macCYLDeallocBlockExecutor (no library change needed), and the Windows session (its back-button filters become the depth rule).
- 2026-11-26 iOS bridges for the default search button (Windows API: Flutter `showsSearchButton`, `searchButtonStyle`, `searchButtonTitle`, `searchButtonHandler` with `hasSearchButtonHandler` and the native-to-Dart call `didTapSearchButton`; RN props of the same names, `hasSearchButtonHandler`, event `onSearchButtonTap`): wired in `FlutterCylsearchPlugin.swift` and `CylsearchBarView.mm` (static; the RN and Flutter iOS compile and run are chenyilong-3e's batch). Windows' open question answered: on a search page (`CYLSearchView`) a tap on the default button with empty text submits, records and closes nothing and keeps the keyboard (as the Search key; `submit()` refuses empty text); with text it submits as before (test `testDefaultSearchButtonWithEmptyTextDoesNothingInASearchView`). Suite 146 tests, 0 failures. Windows keeps the back-button filter until its own user answers on the depth rule; iOS has the depth rule (owner order in this session).
- 2026-11-26 HarmonyOS and mini program: empty search button, depth auto-focus, Discover tag inset (owner orders, static; the host-logic and npm test batch is the only check, no device or DevTools run, so every visual point is not verified on device).
  - Empty text on the default search button of a search page: HarmonyOS `CYLSearchView` delegate and mini program `cyl-search` `onSubmit` return early for empty or blank text (pure `cylSearchViewIgnoresEmptySubmit`), submit and record nothing, close nothing and call the bar's `showKeyboard()`; the bar-level `searchButtonClicked` / `submit` still fires for empty text on a plain bar. With text it submits as before.
  - Auto-focus rule (replaces the back-button filter): `cylSearchShouldFocusOnAppear(focusesOnAppear, isOnSecondLevelOrDeeperPage, iconified, editing|editable)`. HarmonyOS: new `CYLSearchBarView.pageDepth` (1 = first level) and `isOnSecondLevelOrDeeperPage`, fed by `CYLSearchNavigationTitleBar` (stack interception: depth = stack size + 1, 1 on the nav bar) and `CYLSearchNavigationPage` (new `stack` param, else `showsBack` means 2); the arrow navigation icon no longer counts. Mini program: `getCurrentPages().length > 1` (`cylSearchIsOnSecondLevelOrDeeperPage`, replaces `cylSearchHasBackButton`).
  - Discover tag inner spacing: no defect found on HarmonyOS or the mini program, no change. Evidence: HarmonyOS `CYLTagAppearance.storedContentInsets` defaults to (5, 10, 5, 10), vendored `gridStyle` and the example's `cylDiscoverStyle` never zero it, and `CYLTagButton.layoutSubviews` and the width measure use max(appearance inset, 14 on drawn glass); mini program tag list model default `contentInsets` is 10 and the layout takes max(14 on glass, inset) (`cyl-tag-list/model.js`). The Android defect (zero inset) has no counterpart; not verified on device.
- 2026-11-26 Android, Flutter, React Native: three owner orders (empty search button, page-depth auto-focus, Discover tag inner spacing).
  - Empty-text search button: `CYLSearchView`'s bar delegate returns early for empty text (no `searchViewDidSubmitText`, no history entry, no close, keyboard stays); a plain `CYLSearchBarView` still tells its delegate (bar contract). Flutter and RN Android use the core, so they follow. Test `CYLSearchViewEmptySearchButtonTest` (iOS: testDefaultSearchButtonWithEmptyTextDoesNothingInASearchView).
  - Auto-focus rule (replaces the back-button filter): Android core `CYLSearchBarView.pageDepth: Int?` (host sets; 0 first level, 1+ deeper) and read-only `isOnSecondLevelOrDeeperPage`; default from `FragmentManager.backStackEntryCount` of the bar's Fragment (else the host `FragmentActivity`). Flutter: Dart sends `pageDepth` (0 on `ModalRoute.isFirst`, else 1) in the creation parameters, gates its `focus` call, the plugin sets `bar.pageDepth` and checks the rule on `focus`. RN: new prop `pageDepth` (Int32, default -1 = unset) in `CylsearchBarViewNativeComponent.ts`, Android manager sets it; the RN example's second-level page passes `pageDepth={1}`. iOS native files untouched; Mac wires `pageDepth` (Flutter parameter, RN prop is ignored on iOS, iOS has its own rule). Test `CYLSearchBarFocusesOnAppearTest` rewritten (depth 1 focuses, depth 0 / plain bar never, fragment back stack default, host override wins); Dart parameter test.
  - Discover tag spacing: cause found in ClassifyMenu `CYLTagButton`: inner inset = max(`appearance.contentInsets` left/right, resolved `itemContentHorizontalInset`); `gridStyleWithNumberOfItemsPerRow` sets `margin = 0` and `applyGrid` did not set it (`applyDefaults` sets 14), so on a flat tag (or where glass is not drawn) titles and the trailing HOT icon touched the rim. Fix only in the core: `CYLSearchTagListStyle.applyGrid` sets `margin = TAG_CONTENT_HORIZONTAL_INSET` (14) for every state, flat and glass; the vendored ClassifyMenu is unchanged; the Android example, Flutter and RN (both call `applyGrid`) get it. Test `theGridKeepsTitlesAndIconsOffTheRimLikeTheDefaultStyleFlatAndGlass`.
  - Tests (one batch): Robolectric `CYLSearchBar*`, `CYLSearchTagListStyleTest`, `CYLSearchViewEmptySearchButtonTest`, `CYLSearchSuggestionCacheTest` pass; `flutter test` 40 pass, `flutter analyze` only the existing deprecation infos; RN jest 19 pass, `tsc --noEmit` clean.
  - Not verified on device: no emulator run, so no before/after Discover screenshot; the 14 dp inset is verified as a resolved style value only. TODO: confirm on an emulator that the trailing icon tag also clears the right rim, and that Flutter and RN Android pass the page depth to a real second-level route.

## DONE (2026-11-26): first-level search bar push, iOS core and examples (example-demos.md rule 10)

- Prompt: verbatim in [example-demos.md](instructions/example-demos.md) rule 10; owner said "go" to build it on iOS. Windows names mirrored.
- Core `CYLSearchBarView`: `pushesOnTap` (a tap on the field calls `onFirstLevelTap` and never edits, no keyboard, VoiceOver button trait), `onFirstLevelTap`, `performFirstLevelTap()`, `isBackButtonShown`, `backButtonProgress` (0 or 1), `showBackButton(animated:)`, `hideBackButton(animated:)` (the bar's own navigation arrow, for a host without a navigation controller); `CYLSearchBarPreset` (`navigationField`, `pill`, `rounded`, `outlined`, `centeredCapsule`) and `applyPreset(_:)`, each preset replacing the previous one (`resetFieldLook()`).
- iOS design finding (checked on the simulator, axe edge swipe): hiding the system back button (the way to show the bar's own arrow on a second-level page) disables UIKit's swipe back on iOS 27.2, and a gesture delegate that allows it does not bring it back (the unit test passed, the real swipe did not pop; a control page with the system button popped). So the core keeps the SYSTEM back button on pushed pages: UIKit's own push animates the back button in and the second-level bar (the pushed page's title view) takes the narrower width, the swipe back and the back button reverse it. The first-level bar only pushes; no custom animation, no gesture hack.
- Examples: each tab root shows its own whole bar through `cylInstallFirstLevelSearchBar(preset:placeholder:)`: Search `pill` (the page's own bar), Examples `rounded`, Search bar (plus) `outlined`, Tag style `centeredCapsule`, Discover `navigationField` with the camera and the default Search button; a tap pushes `CYLSearchSecondLevelViewController` (same preset, keyboard up, Recent and Discover tag lists) or, on Discover, the Discover page. The Discover tab no longer opens its page by itself. Camera and the default button on the first-level Discover bar also push.
- Checked on the simulator: first-level bars at full width; a tap pushes, the system back arrow comes in, the bar is narrower, the keyboard comes up with the Search key (auto-focus on the second level only); the back arrow and the edge swipe return to the first level. Screenshot [five tabs and the second level](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261126-first-level-search-bars-stitched.png).
- Tests: iOS suite 149 tests, 0 failures (new: first-level tap never edits, presets replace each other and the back button API, a tab root installs a pushing bar and its pushed page focuses). The Search tab test expects the pill preset.
- Not verified: the mid-push frames of the system transition (one screenshot only); real finger scroll and the return from the background (as before). `pageDepth` and the bridge props (Flutter and RN `pushesOnTap`, `animatesBackButton`, `onFirstLevelTap`) are the next commit.
- 2026-11-26 iOS bridges for rule 10: core `CYLSearchBarView.pageDepth` (-1 reads the navigation stack, 0 first level, 1 or more deeper; for hosts without a navigation controller); Flutter plugin reads `pageDepth` and `pushesOnTap` and calls Dart `didTapFirstLevel`; RN `CylsearchBarView.mm` passes `pageDepth`, `pushesOnTap` and sends `onFirstLevelTap`. `animatesBackButton` is ignored on iOS (the system push animates the back button). Static; chenyilong-3e compiles and runs them.
- 2026-11-26 chenyilong-3e's core fix f3fd6a4 (the item stack is measured by its items, so a late-added camera is not squeezed to 0 on the first display in RN): native iOS suite run on it, 149 tests, 0 failures. Round closed: rule 10 on iOS (core, examples, bridges) verified by the native suite, the simulator (axe tap, back, edge swipe) and the RN and Flutter iOS batch at 2bff405 plus the RN camera fix.

## DONE (2026-11-26): the icon style is the default of the search button (prompt, verbatim: "将icon搜索图标样式改为默认样式，之前默认样式应该是文字。 效果参考： /tmp/xpr/run/d-search-pill.png"; English: "make the icon search style the default style; the default used to be text; reference /tmp/xpr/run/d-search-pill.png")

- Core: `CYLSearchBarView.searchButtonStyle` defaults to `.icon` (a filled capsule 28 pt high with the built-in magnifier, equal gap above, below and at the right, black with white in light mode, white with black in dark mode); `.text` (the localized "Search") is the opt-in. Docs: core.md rule 5, example-demos.md rule 9, skill `cyl-search-field`. Enum values unchanged (`text` 0, `icon` 1).
- iOS bridges: Flutter and RN iOS read the style name and treat everything except "text" as icon (the core default), so an absent value gives the icon. The Dart and TypeScript defaults (Windows) still send "text": they must change to "icon" (or send nothing) for the default to follow.
- Examples: all use the default icon style; Edit Remarks sets `.text` as the one text-style example. Search tab's explicit `.icon` removed.
- Tests: default asserts `.icon`, the text style is the opt-in. Suite 149 tests, 0 failures. Screenshot [icon default](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261126-icon-search-button-default-stitched.png) (iOS, iPhone 18 Pro simulator, iOS 27.2, Xcode 27.2, macOS 27, at `77a5193`, 2026-11-26, +13:00).

## DONE (2026-11-26): even spacing in the trailing group (prompt, verbatim: "调整stackview内元素之间的间距逻辑，避免下面的情况，间距不均匀 /tmp/xpr/run/g-discover.png 该截图显示分隔符左侧比右侧间距大。两者应该均匀" and "我推测原因是你不是通过stackview的间距来调整相机等元素的位置，而是通过坐标。调整该逻辑，搜索输入框作为一个可伸缩长度的控件，按照右侧元素的宽度尽可能占有更多空间。右侧元素按照stackview的间距调整从右到左均匀分布。"; English: "the spacing inside the stack view is uneven, the gap left of the divider is bigger than the right; adjust the logic: the search field is a flexible-length control taking as much space as the right-hand elements leave, and the right-hand elements are distributed evenly by the stack view's spacing from right to left")

- Cause (measured, not a coordinate problem): the camera and the field's right-hand group were already laid out by the stack view (the field takes the rest of the width, the group is one trailing view), but a plain icon item was a 36 pt square with about 7 pt of empty room around its 22 pt glyph, so the visible gap beside the divider was 8 + 7 on the left and 8 on the right (the capsule button draws its own edge).
- Fix in the core (`CYLSearchBarItemButton`): a plain icon or text item (no background, outline) hugs its content (the glyph width, a text item without the 4 pt inset); its touch area is widened to 36 pt by `point(inside:with:)`; an item that draws a shape of its own keeps its 36 pt size. The stack spacing (8 pt on each side of the divider) is then the visible gap on both sides. An interrupted first attempt (per-side compensation of the spacing) was reverted.
- Tests: `testDividerGapsAreEven` (gap glyph to divider equals divider to capsule within 0.5 pt, the camera is 22 pt wide, the 36 pt touch area, the text field ends where the group begins); the old camera width assertion became "hugs the glyph, 36 pt touch". Suite 150 tests, 0 failures. Screenshot `/tmp/xpr/run/g-discover-even.png`.
- Rule: core.md "Trailing group layout".

## DONE (2026-11-26): real device check of the Windows work on Android and Flutter-on-Android

- Prompt (owner): do a REAL DEVICE CHECK of the Windows work of 2026-11-26 on Android and Flutter-on-Android (checks (a) to (e) of the order: whole first-level bars per tab, push with back button and keyboard and system / predictive back, empty search button, Discover tag insets, dark mode).
- Device: own emulator AVD `CYL_Second_API_37`, port 5558 (`-no-window`), 1080x2400, debug builds of `android/merged :app` and the Flutter example; the emulator was killed afterwards, emulator-5556 untouched. React Native example: NOT run (no cheap build; not attempted). Screenshots: `docs/assets/android-emulator-api37-20261126-*-at-ea757a4.png` (defects before the fix: `...-defects-before-fix-at-e92246d.png`), taken 2026-11-26 NZDT on the Windows host.
- (a) PASS with notes. Native, light and dark: every tab root shows its own whole bar ([first level](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-native-light-first-level-at-ea757a4.png), [dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-native-dark-first-level-at-ea757a4.png), commit ea757a4, 2026-11-26): plain bordered, rounded, pill, centered gray capsule, Discover with camera and the round icon pill; text default button elsewhere. Pill gaps look equal on the Discover tab. Notes: the Search tab bar is not full width because its own OVERLAY action sits beside it (allowed: tab's own trailing item); List style and Tag style tabs keep their own magnifier action (opens the CYLSearchView demo) beside the bar, which duplicates the search job (example-demos rule 9, owner to decide); the Search bar (plus) tab is the bar API demo page (bar under a title, Cancel), NOT a first-level pushing bar (iOS uses the outlined preset there): gap, not fixed. Flutter: [four tabs](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-flutter-light-first-level-at-ea757a4.png) full width, with the default button.
- (b) PASS after two fixes. Native: the tap shows the back arrow, narrower bar, keyboard on all five tabs ([second level](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-native-light-second-level-at-ea757a4.png), [frames](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-native-push-transition-frames-at-ea757a4.png), commit ea757a4, 2026-11-26); system back (keyevent) and the edge swipe return and widen the bar ([predictive back frames](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-native-predictive-back-frames-at-ea757a4.png)). On the software-rendered debug emulator the page swap stalls about 0.5 to 1.2 s (first push cold 1.2 s): the back arrow is visible mid-way only in warm pushes; not judged a code defect. Defect 1 (fixed in 10e1cb7): with `centersPlaceholder` (Tag style tab) only a tap on the placeholder text pushed; the empty part of the field did nothing. `CYLSearchBarView.isFirstLevelTapTarget` now takes the whole field minus items and clear button; test `theWholeFieldBesideACenteredPlaceholderIsTheTapTargetButItemsAreNot`, `CYLSearchBar*` unit tests pass, re-checked on the device. Defect 2 (fixed in ea757a4): Flutter on Android, after the second-level page was popped the first-level bar kept the back arrow and the narrow width (the home route's secondary animation never fires for a `PageRouteBuilder` push); the widget now watches `ModalRoute.isCurrent` and calls the new Android plugin method `hideBackButton`; `flutter test` 40 pass, verified on the device in light and dark ([back](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-flutter-light-second-level-and-back-at-ea757a4.png), [dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-flutter-dark-second-level-and-back-at-ea757a4.png)). No Dart test of the route watcher (it needs a platform view); device check only. Flutter predictive back: not run separately (system back key only).
- (c) PARTIAL / CONFLICT. On the Discover-style second-level page (native example `CYLSearchDiscoverFragment`, copied from ClassifyMenu; iOS `searchTapped` does the same) an empty-text tap on the Search button does not do nothing: it searches the placeholder topic ("Spring camping gear checklist"), puts it into the field and the recents, the keyboard stays. With text it submits (text and recents change). That page is not a `CYLSearchView`, so the core rule (empty submit ignored) was not exercised on a device. Owner decision needed: keep the iOS placeholder-topic behavior or make the example do nothing on empty text.
- (d) PASS. Discover tag titles and the HOT icon keep about 14 dp from the pill rim (light and dark, native Android; Flutter second level too).
- (e) PASS. Dark mode (`cmd uimode night yes`) of all first-level and second-level screens native and Flutter reads correctly. Flutter Discover tab root shows an empty glass box and no tags (not investigated).
- Not run: React Native Android, Flutter predictive-back gesture, a real device. Commits: 10e1cb7, ea757a4.
- Evidence images: [defects before the fix](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-defects-before-fix-at-e92246d.png) (Android API 37 emulator, base commit e92246d, 2026-11-26) and [native dark second level](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-native-dark-second-level-at-ea757a4.png) (commit ea757a4, 2026-11-26).

- Release RAM manual and scripts (2026-11-26, Windows): `docs/Release-RAM.md` (Windows section written, macOS section is a stub for a macOS session), `release-ram.ps1` in the root and `scripts/release-ram/*.ps1`. Tested on the Android AVD (own emulator): a busy emulator is refused without -Force, restarted with -Force; a suspended (hung) emulator is killed by taskkill /T /F and restarts; -Keep and -StopOnly work; emulator-5556 untouched. Not run live: HarmonyOS part, Obsidian/Android Studio/Chrome/Edge closing, explorer restart, brightness (no built-in display).

- Release RAM real run (2026-11-26, Windows, owner order): explorer.exe restarted; no Obsidian/Android Studio/Chrome/Edge were running; Android emulator-5558 and HarmonyOS "Mate 70 Pro" restarted by scripts/release-ram/restart-emulators.ps1; fixed the HarmonyOS start (Emulator.exe needs -path and -imageRoot, official stop is `Emulator.exe -stop`). Sessions were told. emulator-5556 untouched.

## DONE (2026-11-26, Windows, static): icon default search button and even trailing-group gaps on Android, Flutter, React Native and the mini program (two owner orders relayed from the Mac session; iOS 77a5193 and f778fd1; HarmonyOS later)
- Prompt (English): "(1) The icon is the default style of the default search button on every platform, the text style is opt-in; keep exactly one example per platform with the text style (the remark name field). (2) The gaps beside the divider in the trailing group are even: the field is the flexible control, the group's items are spaced only by the container's spacing, a plain icon or text item hugs its content with a 36 dp touch area, an item with a shape of its own keeps its size."
- (1) Default icon: Android core `searchButtonStyle = Icon`; Flutter Dart default `icon` (commit 83e1343, pushed first for the Mac session); React Native codegen default `'icon'`; mini program core and component default `icon`. The Flutter and React Native Android bridges treat any value but `text` as icon. Examples use the default; the remark name field sets the text style (Android `CYLContactTagsPages`, Flutter `contact_tags_page.dart`, React Native `ContactTagsDemo.tsx`, mini program `contactTags`). Tests changed to the new default (Android `CYLSearchBarSearchButtonTest`, Flutter `cyl_search_view_test.dart`, mini program `default_search_button.test.js`, `components.test.js`).
- (2) Trailing group, in the cores: Android `CYLSearchBarItemButton.hugsContent` (plain icon or text item: width of its glyph or title, no 36 dp square, no 4 dp text inset; the divider has no 8 dp gap inset) and the new `CYLTrailingGroup` row (spacing only by the 8 dp margin of each view; a touch within 36 dp across a hugging item is forwarded to it); an item with a background or outline (the icon capsule) keeps its size. Flutter and React Native Android follow (they embed the Android core). Mini program: `cylSearchItemHugsContent`, `cylSearchTrailingGroupLayout`, classes `cyl-gap` (8 px before each element), `cyl-item-hug` (no min width, a 36 px `::after` hit area), divider margin 0.
- Tests: Android Robolectric `CYLSearchBarTrailingGroupTest` (glyph-to-divider equals divider-to-capsule within 1 px, hugging width, slop touch); mini program `test/trailing_group_layout.test.js`.
- Not verified: Android and Flutter and React Native Android on a device (no emulator used); the mini program in WeChat DevTools (the `::after` hit area and the flex margins are untested there); HarmonyOS not touched.
- TODO: device check of the Android trailing group (gap, 36 dp touch beside the camera glyph, TalkBack); WeChat DevTools check of the mini program group; HarmonyOS gets both changes later.

## DONE (2026-11-26): HarmonyOS device check of the first-level search bar, default search button and focus work (Windows)

- Scope: the HarmonyOS work that was never compiled or run (navigation field preset, `focusesOnAppear` with page depth, first-level bar `CYLSearchNavigationTitleBar` + `pushesOnTap`, default search button, empty-text rule, `FirstLevel.ets`). Mirror `C:\cylbuild\harmonyos` re-synced from the repo at `85d6a31` (no `oh_modules` wipe: no vendor change), `entry@emulator` and `entry@ohosTest` (emulatorTest) built; emulator Mate 70 Pro 127.0.0.1:5555 (HarmonyOS 6.0.1 API 21, started earlier by the Release RAM script, stopped with `Emulator.exe -stop` afterwards; lock `C:/w/heavy.lock` taken and removed). Fix commit `c5c1c60`.
- (0) Compile: ONE error set, in the core: `CYLSearchBarComponent` foreground listener (`context.getApplicationContext().on('applicationStateChange', {...})` returns void and `off` takes the callback object, not an id; ArkTS: "No overload matches this call" and "Type 'void' is not assignable to type 'number'", `CYLSearchBarView.ets:2841/2853`). Fixed by keeping an `ApplicationStateChangeCallback` (import from `@kit.AbilityKit`). Everything else compiled: `setInterception` typing, `applyNavigationFieldStyle`, the `searchButtonItem` getter in `build`, `hitTestBehavior`, `responseRegion`, `pageDepth`, `FirstLevel.ets`. The pinned `cylanimateditem` (`CYLAnimatedItemColorCount.ts`) compiled with this DevEco SDK, nothing was patched in the mirror this time (the earlier "object compared with string" patch is not needed any more; the vendor copy is byte-identical to the mirror).
- (a) PASS: each tab root shows its own whole bar, full width: Search `pill` with the black round icon search button, Examples `rounded` (translucent over the gradient), Search bar `outlined`, Tag style `centered` capsule, Discover `navigationField` with camera, divider and the text search button. Round icon button on the Search tab measured on the screenshot: 13 px above, 12 px below, 12 px right to the capsule rim. [Tab roots, light](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-emulator-20261126-first-level-tab-roots-light-at-c5c1c60.png) (HarmonyOS emulator Mate 70 Pro, HarmonyOS 6.0.1 API 21, DevEco Studio 6.0.1, Windows 11, commit c5c1c60, 2026-11-26 NZDT).
- (b) PASS with a limit: tapping the Discover bar pushes the second-level page; mid-push frame shows the back button in and the bar narrowing, then the keyboard is up with the cursor; the system Back key runs the reverse (page slides out, bar full width, back button gone); the back button tap returns too. Auto-focus only on the second level: no tab root raises the keyboard. NOT verified: the edge swipe-back gesture (uitest `swipe` from x=2 opens the system dock instead of acting as the system back gesture; Back key used). [Push and back, light](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-emulator-20261126-first-level-push-back-light-at-c5c1c60.png) (same device, commit c5c1c60, 2026-11-26 NZDT).
- (c) PASS: on the Search tab's second-level page an empty-text tap on the icon search button changes nothing and the keyboard stays. [Empty text tap](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-emulator-20261126-empty-search-button-at-c5c1c60.png) (same device, commit c5c1c60, 2026-11-26 NZDT). Note: on Discover an empty tap submits the placeholder (the hint is a search term there), by design.
- (d) PASS: Discover tag titles, HOT icon and rows spaced evenly (same shots).
- (e) PASS: dark mode (system 深色): bars and second-level pages dark, white round button, tag lists dark, nothing unreadable. [Dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-emulator-20261126-first-level-dark-at-c5c1c60.png) (same device, commit c5c1c60, 2026-11-26 NZDT). Light restored afterwards.
- Defect found and fixed (example): the Issue #1317 reproduction page, pushed from Examples, shows the back button in the left slot, so the "Overlay" button (`CYLSearchView.showSearchIn`) had no way in once the Search tab became a first-level bar. It sits beside the reproduction toggle now (`SearchExample.ets`, `navButtons`). [Reproduction page](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-emulator-20261126-reproduction-overlay-button-at-c5c1c60.png) (same device, commit c5c1c60, 2026-11-26 NZDT).
- (f) `aa test`: first run at `85d6a31` + compile fix: 57 run, 4 errors (`searchTabShowsResultsAndReproductionToggle`, `overlayShowsResultsOfTheDataSource`, `discoverTabShowsRecentSearches`, `discoverRefreshButtonHasItsLabel`: the controls moved with the first-level structure). Tests adapted, assertions kept: the reproduction page and its toggle and overlay are reached from the Examples tab (`openReproduction`, `closeReproduction`), Discover is reached through the first-level bar (`tapFirstLevelBar`), the keyboard that the pushed page raises is hidden by Back before the mic button is looked up. Result: Tests run: 57, Failure: 0, Error: 0, Pass: 57 with `-s timeout 40000`; with the old `-s timeout 15000` the overlay test runs out of time (it now has an extra navigation) and the rest of the suite follows. The documented command now says 40000 (`cyl-harmonyos-setup`, `windows.md`). Host logic `node harmonyos/scripts/host-logic-test.mjs`: 105 pass.
- Not verified: the edge swipe-back gesture; the real animation smoothness (frames are 120 to 150 ms apart screenshots, not a recording); the trailing-group gap change (Android and Flutter only so far, HarmonyOS not ported: the Discover bar's camera, divider and button spacing was only looked at); Rive and PAG (x86_64 emulator HAP).
- TODO: port the Android `CYLTrailingGroup` gap rule to HarmonyOS; a recording of the push and back on an arm64 device or emulator; real edge swipe-back on a device.

## DONE (2026-11-26): CI errors of the iOS workflow (prompt, verbatim: "修复ci 错误https://github.com/ChenYilong/CYLSearchViewController/actions/runs/45583333727/job/139130073440#step:3:1 https://github.com/ChenYilong/CYLSearchViewController/actions/runs/45745662592/job/139662078569#step:3:1"; English: "fix the CI errors of these two runs")

- Run 45583333727 (head 5368db2), job `shellcheck`: SC2086 in `scripts/check-example-fold.sh` line 7 (the unquoted `$dirs`); job `pod lib lint`: "CocoaPods could not find compatible versions for pod CYLDeallocBlockExecutor" (the podspec's new dependency is not on the trunk).
- Run 45745662592 (head b51cfac), jobs `Public API comments` and `shellcheck` (logs not downloadable while the run was in progress): reproduced locally on the current head: `scripts/check-public-api-comments.sh` failed on `///` comments (`CYLSearchBarPreset` cases, `activePageView`) and on five undocumented public methods of `CYLSearchController` (the delegate and gesture methods); `scripts/check-licenses.sh` failed because it still expected the deleted `CYLSearchBar.swift` to carry Tencent's header.
- Fixes: `check-example-fold.sh` passes the directories as positional parameters (`set --`, `"$@"`), no word splitting; three-line `/** ... */` blocks for the preset cases and the five public methods, a plain `//` comment for the internal property; `check-licenses.sh` drops `CYLSearchBar` from the ported files; `pod-lint.sh` checks CYLDeallocBlockExecutor out at the Podfile's pinned commit like the other sub-repositories (the podspec in its repository root is picked up by `--include-podspecs`).
- Local verification: `shellcheck scripts/*.sh` clean; `check-public-api-comments.sh` OK; `check-licenses.sh` OK (9 files); `check-example-fold.sh` ok; `scripts/pod-lint.sh lib` "CYLSearchViewController passed validation" with CYLDeallocBlockExecutor at eab21d1. The suite did not change (150 tests, 0 failures before). CI is not waited for (owner rule).
- 2026-11-26 chenyilong-3e's batch at b51cfac (icon default, even gaps): FAIL 2 fixed in the core: the camera's widened touch area was reachable on its right only, because the first item of the trailing row lies at the row's left edge and the widened area beyond the row's bounds was rejected by UIKit's hit testing. `CYLSearchBarItemStack` (a subclass of the library's row) widens its own hit area by 8 pt on each side and sends a point beyond its bounds but inside an item's widened area to that item. Test `testDividerGapsAreEven` hit-tests 6 pt left of the first item; checked on the simulator with axe (tap 6 pt left of the camera: nothing, the camera swallowed it; tap inside the field: pushes). FAIL 1 (RN and Flutter camera 22 pt item with a Lottie glyph that draws about 17 pt inside it, so the visible gap is about 2.7 pt wider on the camera side) is the example art, not the core: the core measures gaps from the item's frame (8 pt on both sides of the divider); the examples should size the camera to the drawn glyph or use a trimmed asset. Suite 150 tests, 0 failures.

## DONE (2026-11-26, Windows, static): camera glyph size and first/last item hit area (follow-up of 4e65ee6, from the Mac RN/Flutter iOS batch)
- (1) Camera glyph: `search_camera.json` was a 44 x 44 composition drawing its glyph about 34.6 wide inside it, so a 22 frame showed 17.3 and the visible gap camera-to-divider was about 2.7 wider than divider-to-capsule (the core measures gaps from the item frame, unchanged). Measured from the Lottie JSON: every layer sits at (22, 22) with a 100% scale; the widest shape is `body` (rounded rect 32 wide, centered, stroke 2.6), so the drawn width is 32 + 2.6 = 34.6 comp units (height 29.1: viewfinder top -13.3, body bottom +15.8 about the center). Fix: a trimmed composition 36 x 36 (layers moved to (18, 18)); at the 22 frame that the RN and Flutter bridges fix for every icon item (no size prop there) the glyph is 21.2 wide, about 0.4 of margin each side, so the gaps are even within 0.5. The glyph is larger than before (17.3 to 21.2), as an icon item of 22 is meant. Copies changed: Android example, Flutter example (assets and ios/Runner/SVGA), React Native example (android assets and ios SVGA). The canonical `CYLSearchExample/CYLSearchDiscover.bundle/search_camera.json` (iOS native, not touched here) is still 44 x 44: the Mac session should copy the trimmed file over it and set its camera width to the glyph. Not verified on a device or simulator.
- (2) Hit area: Android `CYLTrailingGroup` forwarded the widened touch only for points inside the group's own bounds; a glyph narrower than 20 dp widens by more than the 8 dp margin, so that area lies outside the group and the field never handed the touch on. New `CYLFieldLayout` (the field view) hands a DOWN beside a hugging item, outside the group but inside its widened area, to the group for the whole gesture. Mini program: `.cyl-field` and `.cyl-item-hug` are `overflow: visible` (nothing clips the `::after` area, the field padding of 12 holds the last item's overhang of at most 9), the `::after` has `z-index: 1` above the tap cover.
- Tests: Android Robolectric `CYLSearchBarTrailingGroupTest.aTapBesideTheFirstItemThroughTheBarReachesItsClickHandler` (taps through the bar: 6 dp beside a 22 dp and an 18 dp glyph and 8.5 dp beside the 18 dp glyph reach the handler, 12 dp does not); mini program `trailing_group_layout.test.js` (CSS and model). Not verified: any device (Android, WeChat DevTools); HarmonyOS and iOS native not touched.

## DONE (2026-11-26, Windows, device check): icon default search button and even trailing-group gaps on HarmonyOS (the same two owner orders; Android and mini program 4e65ee6, iOS 77a5193 and f778fd1)
- Prompt (English): "(1) The icon is the default style of the default search button on HarmonyOS, text is opt-in; keep exactly one example with the text style (the remark name field). (2) Trailing group (camera | divider | search button): the gaps beside the divider are even; the field is the flexible control, items are spaced only by the container's spacing, a plain icon or text item hugs its content with a 36 vp touch area from the hit region, an item with a shape of its own (the icon capsule) keeps its size; pure layout function with a host-logic test."
- (1) Core `CYLSearchBarView.searchButtonStyle` defaults to `icon`. Examples: `cylFirstLevelBar` and `CYLSearchSecondLevelParam.searchButtonStyle` are optional (unset keeps the default), the Search tab no longer names a style, only `CYLContactRemarkPage` (remark name field) sets `CYLSearchBarSearchButtonStyle.text`. Host-logic test "the icon style is the core default; the remark name field is the only example with the text style" replaces the old "Search tab icon, Discover text" assertion.
- (2) Core, `CYLSearchBarView.ets`: pure `cylSearchItemHugsContent`, `cylSearchTrailingGroupLayout` (plus `CYL_SEARCH_TRAILING_SPACING` 8, `CYL_SEARCH_TOUCH_WIDTH` 36); `CYLSearchBarItem.drawsShape` and `hugsContent`; a hugging item gets `minimumSize.width = 0` (36 high) and its `responseRegion` is 36 vp across (other items keep 44); `cylSearchBarItemInsets` takes `hasShape` (divider 0, text item 4 only with a shape, else 0), so the only space in the group is the field row's 8 vp spacing. The widened hit area of the first item lies inside the field row (the 8 vp spacing before it and the row's padding), so no row-level widening was needed on HarmonyOS. Examples: the camera item of Discover (both bars) is `imageSize` 18 (the drawn glyph) instead of 22.
- Tests: host-logic 110/110 (new: insets, hugging rule, glyph-to-divider equals divider-to-capsule within 1 vp, 36 vp hit area, a point 6 vp beside the first item and a narrow last item is inside its hit region); ohosTest `searchBarItemsAreDrawnByTagButtons` asserted the old 36 vp minimum width of a plain icon item: it now asserts the camera is 20 wide and 36 high (hugging) and that an item with a background stays at least 36 wide (adapted to the new behavior, not weakened).
- Verified: hvigor `entry@emulator` and `entry@ohosTest` (emulatorTest) compile and package; device: Mate 70 Pro emulator, `aa test` 57/57 (first run 56/57 on the old width assertion above). Measured on the Discover tab (screenshot 1316 px wide, about 3.2 px per vp), light and dark identical: camera glyph ends x=1012, divider x=1044..1046(7), capsule starts x=1075: glyph to divider 31 px, divider to capsule 27 to 28 px (about 9.7 vs 8.4 to 8.8 vp, a difference of 0.9 to 1.3 vp including antialiasing; the pure function gives exactly 8 and 8). [Discover trailing group, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-emulator-20261126-trailing-group-light-dark-at-8706106.png) (HarmonyOS 6.0.1 emulator Mate 70 Pro x86_64, DevEco Studio 6.0.1, Windows 11 host, commit 8706106, 2026-11-26 NZDT). The Search tab bar has no camera item, so the group was measured on Discover (camera, divider, icon capsule).
- Not verified: a real tap 6 vp beside the camera glyph on the device (only the pure hit-area function and the unchanged `responseRegion` path); the text style trailing group (remark name field) on the device; TalkBack; arm64 device and Rive/PAG (emulator HAP leaves them out). The dark-mode switch was done in Settings and restored to light.
- TODO: tap test beside the first item (ohosTest with the device click), a text-style group screenshot (remark name field), `docs/harmonyos-api-alignment.md` has no row for the default (no change needed).
- 2026-11-26 trimmed camera asset (Windows 784aea4: `search_camera.json` 36 x 36 composition, the glyph about 21 pt wide in a 22 pt frame, even gaps within 0.5): copied over the canonical iOS bundle file `CYLSearchExample/CYLSearchDiscover.bundle/search_camera.json` (was 44 x 44). iOS suite 150 tests, 0 failures (the animation test loads the file). Windows also reports the HarmonyOS icon default, even group and hit area (8706106) and Android's first/last hit area fix.

## DONE (2026-11-26, Windows): WeChat DevTools check of the mini program example (first-level bar, default search button, trailing group, board inset)
- Prompt (English): "Check the WeChat mini program example inside the real WeChat DevTools (it only passed npm test as pure models): tab roots with the default icon button, first-level push and back, empty search button tap, Discover tag spacing, trailing group gaps and a tap beside the camera, the card margin and a non-default sectionBoardInset."
- Setup: `wechatide-skill` 0.3.11 (`check_wechatide_status`: equal, logged in, no token; the CLI started the IDE itself, nothing for the owner to click). Project root `CrossPlatform/wechat-miniprogram-cylsearch` (`open_project_window --window-mode fullMode`). Tools returned `APPID_ERROR` for the committed `touristappid` and, with the private AppID (`project.private.config.json`, in the account's `get_user_appids` list), only after `appid` was set in `project.config.json` for the run (reverted, not committed); they also fail briefly while DevTools recompiles after a file change (a `open_project_window` reuse call, then retry). The DevTools `beforeCompile` hook did NOT refresh `example/miniprogram/components`: it held a pre-first-level copy (no search button, no `cyl-gap`), so everything first looked wrong; `node scripts/sync-example.js` fixed that (generated, git-ignored, not committed). The window and the IDE were closed at the end (`close_project_window`, `quit`).
- Defects found and fixed in the core (commit cbea34a, `npm test` 173 pass, 169 before; new `test/absolute_image_path.test.js`, a case in `first_level_navigation.test.js`, the divider test now forbids a margin):
  1. The default search button drew a black pill WITHOUT its magnifier: the core hands the item the package-relative path `../images/search.svg`, which the item's `cyl-tag-button` (another folder) resolved against its own folder. `cyl-search-bar` now gives items and the button absolute paths from its own `this.is` (`cylAbsoluteImagePath`).
  2. The divider had no gap before it: `.cyl-divider { margin: 0 }` overrode `.cyl-gap`; measured camera 197..219, divider 227 (gap 8 after the fix, was 0), divider 228 to button 236 (8). Rule: the divider has no margin of its own.
  3. A `showsBack` set by a page in `onLoad` (`pages/discoverSearch`) was read once at `attached`, so the second-level page showed no back arrow and the bar was not narrower. `cyl-search-navigation-bar` has a `showsBack` observer that lays the bar out again.
- (a) PASS: five tab roots, whole bars up to the menu button, default icon button with magnifier ([tab roots](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/miniprogram-devtools-20261126-tab-roots-at-cbea34a.png), WeChat DevTools simulator iPhone 390 pt, base library 3.6.6, Windows 11 Pro, commit cbea34a, 2026-11-26 +13:00). Judged by eye: the Search `pill` tab shows a thin outline around the field, which I did not compare with the iOS reference.
- (b) PASS: tapping the Discover bar: stack `pages/discover`, `pages/discoverSearch`, back arrow shown, bar narrower, input focused (`inputFocus` true); the nav back arrow returns, the back slot is hidden again (`pageLifetimes.show`), bar whole ([push and back](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/miniprogram-devtools-20261126-push-and-back-at-cbea34a.png), same device, commit cbea34a, 2026-11-26). Tab roots never focus; the Search tab's `searchSecond` focuses at depth 2. The tap was a DevTools element tap (`automation_element_action`), not a finger; the edge swipe-back was not run.
- (c) PASS: on `searchSecond` an empty-text tap on the search button keeps depth 2, `inputFocus` true, no console error ([empty tap](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/miniprogram-devtools-20261126-empty-search-button-at-cbea34a.png), same device, commit cbea34a, 2026-11-26). The DevTools has no soft keyboard, so the keyboard itself is not seen, only the focus state.
- (d) PASS by eye: Discover second-level tags in two columns, even gaps (about 24 horizontal, 22 vertical px) (shown in the push and back image).
- (e) PASS for the gaps: glyph-to-divider 8, divider-to-button 8 (measured, after fix 2). NOT verified: a tap 6 px beside the camera (the tool dispatches the event on the element, no hit test; the `::after` 36 px area is untested with a real pointer).
- (f) PASS: Examples card margin 16 and tag column 28 (12 apart); `sectionBoardInset` 0 gives card 28..362, 24 gives 4..386 with tags still at 28 ([board inset](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/miniprogram-devtools-20261126-board-inset-at-cbea34a.png), same device, commit cbea34a, 2026-11-26).
- Not verified: dark mode (no tool toggles the DevTools appearance); a real finger; the swipe back.
- TODO: dark mode of the mini program in DevTools; a real pointer tap beside the camera glyph; the `beforeCompile` hook not refreshing the components in DevTools (always run `node scripts/sync-example.js` before a check); the pill field outline compared with iOS.

## DONE (2026-11-26, Windows): first real Android build and emulator run of the React Native example (API 37, emulator-5558)
- Prompt (English): "REAL BUILD + DEVICE CHECK of the React Native example on Android (CrossPlatform/react-native-cylsearch, example); so far RN only passed jest and tsc." Result at core `2311a37` plus the fix `e8b4927`.
- Build: `assembleDebug` (x86_64 only) succeeded after three environment fixes, none in the package: (a) the git-ignored `example/vendor/CYLTabBarController` checkout was at 9c8cf475, not the pin `cyl.tabbar.commit` 08343e9 of `android/merged/gradle.properties`, so `react-native-cyltabbar` failed with 250 Kotlin errors (unresolved animateditem symbols): the checkout was moved to the pin and the module cleaned; (b) Windows 260-character limit: ninja stops on `.../example/node_modules/react-native-cyltabbar/android/build/generated/source/codegen/jni/.../ComponentDescriptors.cpp` under the long OneDrive path; `subst` does not help because Node resolves the real path; the build ran from a short git worktree `C:/w/rn` (node_modules and vendor copied, tab bar/classify menu/placeholder checkouts passed as `-Pcyl.tabbar.dir`, `-Pcyl.classifymenu.dir`, `-Pcyl.placeholder.dir`); (c) a cold AVD start needs `-Headless` (windowed start did not finish booting twice, 240 s each). The RN bridge overrides (`setNavigationFieldStyle`, `setSearchButtonStyle/Title`, `setHasSearchButtonHandler`, `setFocusesOnAppear`, `setPageDepth`, `setPushesOnTap`, `setAnimatesBackButton`) compile against the codegen interface.
- Run (Metro + `adb reverse tcp:8081`, dev permission dialog "nearby devices" answered): PASS tab roots, each with its own whole bar full width and the default icon search button: [list + empty results](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/rn-android-emulator-api37-20261126-tab-roots-list-empty-at-e8b4927.png) (2026-11-26, e8b4927; empty results has the centered placeholder by its look; the camera is on Discover only, by `TAB_LOOKS`). PASS [Discover first level, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/rn-android-emulator-api37-20261126-discover-first-level-light-dark-at-e8b4927.png) (2026-11-26, e8b4927). PASS tap on the bar pushes the second level: back arrow in, bar narrower, keyboard up, auto-focus (`pageDepth` 1) [light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/rn-android-emulator-api37-20261126-discover-second-level-light-dark-at-e8b4927.png) (2026-11-26, e8b4927); the first level did not focus (keyboard hidden). PASS empty-text tap on the search button of the `CYLSearchView` page ("Open search"): nothing happens, keyboard stays ([before/after](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/rn-android-emulator-api37-20261126-search-page-empty-button-at-e8b4927.png), 2026-11-26, e8b4927; on the Discover second level the example itself falls back to the placeholder text by design, and the plain bar of the "Search bar" tab tells its delegate and closes the keyboard by the bar contract). PASS tap 16 px (about 6 dp) left of the camera glyph reached the camera (message "Search by image is not available in this demo"); 16 px right of it not told apart (same message). 
- DEFECT 1, fixed (`e8b4927`): in dark mode every RN tag list kept black tag and section-title text on the dark page ([before the fix](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/rn-android-emulator-api37-20261126-discover-second-level-dark-before-fix-at-2311a37.png), 2026-11-26, 2311a37): `CylsearchTagListView.applyListStyle` called `CYLSearchTagListStyle.applyDefaults/applyGrid` without a context (night = false); Flutter already passed it. After the fix the dark second level shows white labels (screenshot above, dark side).
- DEFECT 2, open (core Android): trailing-group gaps are not even. Light Discover first level, row y=120 of the 1080 px screenshot (2.625 px per dp): camera glyph ends x=852, divider x=879..881, capsule starts x=900: glyph to divider 27 px (10.3 dp), divider to capsule 18.5 px (7.0 dp); the HarmonyOS rule is within 1 vp. The visible glyph is about 18.3 dp wide in a 22 dp frame with the trimmed `search_camera.json` (36 x 36), so the glyph is drawn smaller than the frame; cause not found (item frame / Lottie scale type in `CYLTagButton`, or the divider insets in `CYLSearchBarItemView.onMeasure`).
- DEFECT 3, open (example / tab bar): in dark mode the tab bar stays light and the label of the plus tab ("Search bar") is white on the light bar, invisible (screenshots above, bottom). Tab bar library theming, not touched.
- Hardware back (example): the first press closes the keyboard, the second leaves the second level within 250 ms with no reverse animation of the back button: the `BackHandler` in `example/src/App.tsx` calls `setSearchTab(null)` at once, while the arrow's own tap runs `hideBackButton(animated)` then `onBackButtonTap`. Not fixed: a faithful fix needs an imperative handle method on `CYLSearchBarHandle` (spec Commands, TS, tests), more than a small change.
- Not verified: light-mode Discover tag spacing beyond the screenshots (no numbers measured); the tags/Tag-style tab and the "Search controller" demos; release build; arm64.
- TODO: DEFECT 2 and 3, a `goBack()` handle (or a prop) so hardware back plays the reverse animation, CI for the RN Android build (the pin/vendor mismatch in (a) is silent: `scripts` could check `example/vendor/CYLTabBarController` against `cyl.tabbar.commit`).

## DONE (2026-11-26, Windows): Android example tab bar icon tint check at the CYLTabBarController pin d19e138e (emulator-5558, API 37)
- Prompt (English): "repin cyltabbar, run the Android example, check for exceptions, check that tab bar icons tint correctly; the SELECTED icon must tint correctly; if tint does not work forward to the cyltabbar session."
- Pin (Android only): `android/merged/gradle.properties` `cyl.tabbar.commit` 08343e9f -> `d19e138ef3011fec3cb0f1a5a84cf01b122c45a7` (`scripts/latest-cyl-commit.sh --sha` returned the same). `settings.gradle.kts` checks `.cyl-deps/CYLTabBarController` out at that commit on its own; verified HEAD = d19e138e. `:app:installDebug` BUILD SUCCESSFUL.
- Exceptions: none (`logcat` FATAL / `E AndroidRuntime` / `E CYL` / ANR empty over launch, all four tabs, light and dark, SVGA variant).
- RESULT: TINT FAILS for the static icons of the example's flat bar, SELECTED and UNSELECTED, in light and dark. Measured on the 1080 x 2400 screenshots (the extreme pixel of the icon box, bar background 249,249,249): Search, Examples, List style, More icons are pure black (0,0,0) whether selected or not; the LABELS tint correctly (selected 0,122,255, unselected 142,142,147). Expected: selected icon 0,122,255, unselected about 142,142,147. The example sets no icon colors (`CYLTabBarConfiguration.json`: `system:magnifyingglass`, `system:list.bullet`, vector drawables `cyl_tab_list_style`, `cyl_tab_tag_style`, `cyl_tab_discover`), so this is the vendored tab bar, not the example. The plus button (white glyph on 0,122,255) is fine.
- SVGA (animated, multicolor) icons (`--es CYLDemoTabIconSource 2`, light): the selected icon shows its own colors (orange 255,150,30), unselected ones render gray 216,216,216 (by design for colored art, not a tint); the 5th tab (More, a static symbol) is again black 0,0,0 in both states. Animation itself was not captured (screenshots only).
- Dark mode: the tab bar stays LIGHT (background 249,249,249) while the page is dark (same as the RN DEFECT 3 above); labels stay readable on it.
- Foreign process note: while the run was going the night mode flipped by itself twice (light to dark) and `com.cyl.refresh.merged.example` (the CYLTableViewPlaceHolder example) came to the top once after a `monkey` launch; the final runs used `am start` with a fresh force-stop and checked the mode before each shot (no change during them).
- Forward to the cyltabbar session: static icons (symbol and vector drawables) are not tinted on Android at d19e138e: selected icon must be the selected tint (0,122,255 here), unselected the normal tint (142,142,147); the dark bar background does not follow dark mode.
- Screenshots (Android emulator API 37, CYL_Second_API_37, Windows 11 host, Gradle debug build, commit 114ef3f, 2026-11-26 NZDT; header and footer added 2026-11-27): [static, light, Search selected](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-tint-static-search-selected-light-at-d19e138e.png), [Examples](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-tint-static-examples-selected-light-at-d19e138e.png), [List style](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-tint-static-listStyle-selected-light-at-d19e138e.png), [More](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-tint-static-more-selected-light-at-d19e138e.png); dark: [Search](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-tint-static-search-selected-dark-at-d19e138e.png), [Examples](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-tint-static-examples-selected-dark-at-d19e138e.png), [List style](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-tint-static-listStyle-selected-dark-at-d19e138e.png), [More](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-tint-static-more-selected-dark-at-d19e138e.png); SVGA: [Search](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-tint-svga-search-selected-light-at-d19e138e.png), [Examples](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-tint-svga-examples-selected-light-at-d19e138e.png), [List style](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-tint-svga-listStyle-selected-light-at-d19e138e.png), [More](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-tint-svga-more-selected-light-at-d19e138e.png).
- Not verified: the plus tab's own page (it opens another demo), animated icon playback, arm64/real device.

## DONE (2026-11-26, Windows): HarmonyOS repin CYLTabBarController d19e138e and selected-icon tint check on the emulator
- Prompt (English): "Same for HarmonyOS: repin cyltabbar, run the platform example, check whether the tab bar's SELECTED flat-style icon tints correctly, give screenshots and a conclusion; if tint does not work forward to cyltabbar."
- Pin: `cylTabBarControllerCommit` 08343e9f -> `d19e138ef3011fec3cb0f1a5a84cf01b122c45a7` (same SHA as the Android pin 114ef3f); `sync-sub-repositories.sh` (vendor is git-ignored, nothing to commit there); host-logic 110/110. Build: hvigor `entry@emulator` in `C:\cylbuild\harmonyos` succeeds at the new pin with no patch (28 s). Run: Mate 70 Pro emulator 127.0.0.1:5555, `aa start --pi CYLDemoTab n`; hilog over launching and switching tabs 0,1,3,4 four times (light/dark x two builds): no FATAL, JS ERROR, AppFreeze or crash line from the app.
- Dark mode: the emulator Settings app could not be driven, so dark was forced for the app with `setColorMode(DARK)` in the scratch mirror only (launch parameter `CYLProbeDark`); same for the probe below. Neither patch is in the repository.
- Result 1, the example as shipped (screenshots: tab bar crops 1316 px wide, 2026-11-26, repo base 114ef3f, pin d19e138e): the example sets NO `iconColor`/`selectedIconColor`/`tabBarStyleType`; its selected icon is a second, pre-colored SVG (`tab_*_selected.svg` #007AFF, `tab_*_normal.svg` #8E8E93). So it does not exercise tint. Measured icon pixels, light and dark identical: selected tab #007AFF (Search, Examples, Tag style, Discover), unselected #8E8E93 (values quantised to 8 levels: #0078f8 / #888890). Correct colors, but baked, not tinted.
- Result 2, tint probe (scratch mirror only: `tabBarStyleType: FlatDesign`, `iconColor #00AA00`, `selectedIconColor #FF2D55`, and the resolver returns the NORMAL image for both states, so any color change is the library tint):
  - Stroke-based SVGs (Search `magnifyingglass`, Discover `sparkle.magnifyingglass`) TINT: selected #FF2D55 (measured #f82850), unselected #00AA00 (#00a800), light and dark. Tag style unselected (`tag`, stroke) tints green.
  - Fill-based SVGs DO NOT TINT: Examples (`list.bullet`, root `fill="#8E8E93"`): stays #8E8E93 selected and unselected, never green or pink; Tag style SELECTED (`tag.fill`, path `fill`, white dot): stays #8E8E93 (the dot stays white), never pink. So the selected icon of 2 of the 4 tabs does not take `selectedIconColor` in flat style.
  - Dark flat style: the bar is a mid grey (#949494 over the page) instead of a dark system background, so #8E8E93 unselected titles and the untinted grey icons are almost invisible (Examples icon n=0 distinguishable pixels).
  - Not verified: Lottie/PAG/Rive icons (the x86_64 emulator HAP leaves out Rive and PAG), the plus tab, real device, light/dark system switch (only the app color mode).
- To forward to the cyltabbar session: pinned d19e138ef3011fec3cb0f1a5a84cf01b122c45a7; `CYLTabBarController.cylIconColorFilter` (a `ColorFilter` matrix on `Image`, `cylTintColorFilter` is a correct full recolor matrix) is applied to the icon `Image` but ArkUI ignores it for SVGs whose shapes use `fill` attributes (list.bullet, tag.fill), works for stroke SVGs; suggest `fillColor(color)` on SVG icons and/or `renderMode`, then re-measure; also the flat bar background in dark mode.
- Screenshots (tab bar crops of the selected tab; each line: 2026-11-26, base commit 114ef3f, pin d19e138e):

| mode | selected tabs (one stitched image each) |
| --- | --- |
| example light | [Search, Examples, Tag style, Discover selected](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-emulator-20261126-tabbar-tint-example-light-at-114ef3f.png) 2026-11-26 114ef3f |
| example dark | [Search, Examples, Tag style, Discover selected](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-emulator-20261126-tabbar-tint-example-dark-at-114ef3f.png) 2026-11-26 114ef3f |
| probe-flat-icon-colors light | [Search, Examples, Tag style, Discover selected](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-emulator-20261126-tabbar-tint-probe-flat-icon-colors-light-at-114ef3f.png) 2026-11-26 114ef3f |
| probe-flat-icon-colors dark | [Search, Examples, Tag style, Discover selected](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-emulator-20261126-tabbar-tint-probe-flat-icon-colors-dark-at-114ef3f.png) 2026-11-26 114ef3f |

## DONE (2026-11-26, Windows): Android example opts in to template icon tint (`CYLTabBarControllerIconRenderingMode`: `template`), emulator check at pin d19e138e
- Change: both `CYLTabBarConfiguration.json` and `CYLTabBarConfiguration_svga.json` get `"CYLTabBarControllerIconRenderingMode": "template"` at controller level (Android core tint spec v2: a static icon is tinted only when the config opts in). Pin unchanged (d19e138ef3011fec3cb0f1a5a84cf01b122c45a7), base b4993123, emulator-5558 (CYL_Second_API_37, API 37), `am start --ei CYLDemoTab n` after force-stop, 1080x2400, extreme pixel per icon box (bar background 249,249,249).
- RESULT (before = 114ef3f run without the key: all static icons 0,0,0 selected and unselected): now Search, Examples, List style icons: selected 0,122,255, unselected 142,142,147, full colour, identical in light and dark. The "More" overflow icon (5th slot, not a config item) stays 0,0,0 selected and unselected, light and dark: NOT tinted. Forward to the tab bar session: the More overflow icon ignores the template tint. Tab indices: 0 Search, 1 Examples, 2 List style, 3 More.
- SVGA variant (light, More selected): Search/Examples/List style unselected 216,216,216 (animation rule, unchanged from before), More 0,0,0.
- Dark mode: the bar stays light (249,249,249) while the page is dark; unchanged, the example sets no CYLTabBarBackgroundColor or dark colours (open owner decision, not changed).
- logcat: no FATAL / AndroidRuntime / E CYL. Foreign interference: none seen (night mode and top activity checked before every shot; foreground was always com.cyl.search.example).
- Screenshots (Android emulator API 37, CYL_Second_API_37, Windows 11 host, Gradle debug build, commit 37befaf, 2026-11-26 NZDT; header and footer added 2026-11-27): [Search light](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-template-static-search-selected-light-at-b4993123.png), [Examples light](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-template-static-examples-selected-light-at-b4993123.png), [List style light](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-template-static-listStyle-selected-light-at-b4993123.png), [More light](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-template-static-more-selected-light-at-b4993123.png); dark: [Search](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-template-static-search-selected-dark-at-b4993123.png), [Examples](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-template-static-examples-selected-dark-at-b4993123.png), [List style](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-template-static-listStyle-selected-dark-at-b4993123.png), [More](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-template-static-more-selected-dark-at-b4993123.png); SVGA: [More light](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-template-svga-more-selected-light-at-b4993123.png).
- TODO: More overflow icon untinted (tab bar session); dark bar background (owner decision); SVGA animation playback not captured.

## DONE (2026-11-26, Windows): Android More overflow icon tint verified at CYLTabBarController af56db22 (repin from d19e138e)
- Pin (android/merged/gradle.properties only): d19e138ef3011fec3cb0f1a5a84cf01b122c45a7 -> af56db22c8a5e4f0b6aad2532fb81ec0383efe1e (also the newest commit of feat/harmony-animated-item-engines and of scripts/latest-cyl-commit.sh --sha). `.cyl-deps/CYLTabBarController` HEAD after the build: af56db22c8a5e4f0b6aad2532fb81ec0383efe1e. Base commit of the example: b4993123 + this commit; emulator-5558 (CYL_Second_API_37, API 37), 1080x2400, config key CYLTabBarControllerIconRenderingMode template, `am start --ei CYLDemoTab n` after force-stop, extreme pixel per icon box (bar background 249,249,249), measured with C:/w/an-tpl2.js.
- RESULT, light and dark identical (night mode and foreground app checked before every shot: always the example, mode as set). Selected tab in turn (Search / Examples / List style / More): the selected icon is 0,122,255 and the other three are 142,142,147 in all four shots per mode. More selected (its list showing): 0,122,255 (before at d19e138e: 0,0,0); More unselected: 142,142,147 (before: 0,0,0). Search, Examples, List style unchanged (selected 0,122,255, unselected 142,142,147). Plus button and labels looked unchanged in the screenshots (plus button blue, selected label blue, others grey).
- Dark mode: bar background stays 249,249,249 (owner decision, not changed). logcat: no FATAL / AndroidRuntime / E CYL. Foreign interference: none seen.
- Screenshots (Android emulator API 37, CYL_Second_API_37, Windows 11 host, Gradle debug build, CYLTabBarController af56db22, commit 9c9ae2d, 2026-11-26 NZDT; header and footer added 2026-11-27): light: [Search](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-more-search-selected-light-at-af56db22.png), [Examples](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-more-examples-selected-light-at-af56db22.png), [List style](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-more-listStyle-selected-light-at-af56db22.png), [More](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-more-more-selected-light-at-af56db22.png); dark: [Search](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-more-search-selected-dark-at-af56db22.png), [Examples](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-more-examples-selected-dark-at-af56db22.png), [List style](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-more-listStyle-selected-dark-at-af56db22.png), [More](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261126-tabbar-more-more-selected-dark-at-af56db22.png).
- TODO: dark bar background (owner decision, docs/Dark-Mode-Adaptation.md in CYLTabBarController); SVGA variant not re-measured at af56db22.

## DONE (2026-11-26, `feat/harmonyos-parity`, Mac iOS session): handover document, iOS part

- **Prompt (owner, verbatim)**: "你本次主要添加的是iOS端章节， 需要更新的文档地址在这里：我现在要离职，我要把这个项目的开发工作交给下一个同事，请你写一份全英文交接文档。放进docs的todo文件夹，如果没有就新建。在todo 文件夹下新建一个文件夹，文件名规则为 ： 年月第几周 ，举例说明：20261104 表示2026年11月的第四周。首先你要查到我们现在在本月的哪一周，然后再新建文件夹。如果该文件夹已经存在则无须新建文件夹。文件夹新建好后创建文档，注意这个文件夹下只能有一个文件，你如果发现已经有文件，你要进入文件追加内容，而非再新建文件。文档名为本次交接任务的重点todo项的提炼内容总结，需要标题告诉下一个同事，你接下来重点做什么。文档内容要写入目前项目所有todo。并要求advisor对目前项目进度打分，以及距离发布标准，百分制打分，能得多少分以及miss point在哪里。事无巨细，todo 重大缺陷，还没做决定的一些问题都要记录下。给出表格，第一列 本项目所有处于open 状态的分支地址，第二列以及每个分支的进度百分比评估，第三列todo项。 再给出表格，本项目中所有bug 列表，以及为什么没有修，以及修复计划，修复思路，以及相关文档地址。立即推送到本分支。由于仅仅是文档，修复，没有代码风险。文档好后，把基于分支的，我能直接访问的GitHub https开头的链接发给我，我转发给同事，以完成交接工作。"
- **Prompt (English)**: "You mainly add the iOS chapter this time (the text gives no document address after 'here'). I am leaving the job and hand this project to the next colleague: write an all-English handover document in docs/todo (create it if missing), in a folder named year, month and week of the month (20261104 = the 4th week of November 2026); find the current week first; reuse an existing folder. The folder may hold only one file: if one exists, append to it. The file name summarizes the key TODOs and the title tells the colleague what to focus on next. Include all current TODOs. Ask the advisor to score the project progress and the distance to release out of 100, with the missing points. Record every TODO, major defect and undecided question. A table: open branch links, progress percentage, TODOs. A table of all bugs: why not fixed, fix plan, approach, related documents. Push to this branch at once (documents only, no code risk) and send me the https GitHub link on the branch."
- **Result**: the Windows session had already created the one file (`1f02417`), so sections 10 to 17 (iOS chapter, second advisor assessment, corrections, extra bugs, decisions and TODOs) were appended to it with a pointer near the top; its name was kept. [Handover document](todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md). No code changed; no test run. This entry was written together with the document, not before it.

## DONE (2026-11-27, `feat/harmonyos-parity`, Windows session): take over the 20261104 handover, fix I7, then the first non-iOS code item

- **Context**: handover file [docs/todo/20261104/...](todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md) read in full at `ccbb430`. iOS items (I1 to I6) stay with the Mac session `mac/CYLSearchViewController`; the pin pair is announced by the Mac session, so no repin here. The `iOS` CI run 45796028453 on PR #11 has been pending since 2026-11-26T09:52Z; pushes from this session are held and sent once at the end so that run is not replaced more than once.
- **Requirements**: pull the newest remote code; switch to the branch of the newest commit (`feat/harmonyos-parity`); read every file of the handover folder; carry out the handover; start writing code.
- **Prompt (verbatim)**: "拉取远端最新代码，找到本项目最近的一条commit所在分支，切换到最近提交所在分支。阅读分支下，docs 文件夹下的包含 handover 文字的文件夹，遍历文件夹中的所有文件以及子文件夹下的所有文件。阅读交接文档完成交接任务。开始编写代码。"
- **Prompt (English)**: "Pull the newest remote code, find the branch of the project's most recent commit and switch to it. Read the folder under docs that contains the handover text, every file in it and in its subfolders. Read the handover document and complete the handover. Start writing code."
- **Acceptance (100)**: (1) I7: the 8 `android-emulator-api37-20261126-tabbar-more-*-at-af56db22.png` images carry a stitched header and footer (originals kept in `docs/assets/raw/`), each is linked from a Markdown line with date and commit, and `sh scripts/check-screenshot-labels.sh 9c9ae2d^ HEAD` passes for them; (2) one non-iOS code item from handover section 7 fixed with a test or a device run as evidence; (3) handover file and this entry updated; commits pushed once.
- **Acceptance (60)**: (1) done and committed; (3) done.
- **Status**: started 2026-11-27. Score 85 / 100 (pass).
  - (1) DONE: I7 and the same defect on 21 more images. All 29 Android tab bar images of 2026-11-26 (`tabbar-tint-*-at-d19e138e` 12, `tabbar-template-*-at-b4993123` 9, `tabbar-more-*-at-af56db22` 8) had no header and footer; re-stitched with `scripts/stitch-screenshots.ps1` (header: device, host, build, pin, mode, tab; footer: commit and the measured colours of the entries above), originals in `docs/assets/raw/`, every task-log line that shows them now has the date and the commit. `sh scripts/check-screenshot-labels.sh 114ef3f^ HEAD`: `screenshot labels: ok` (33 images in the range). Commit 7ce7c73.
  - (2) DONE in the core, unit-tested; device run pending. Flutter Discover tab root "empty glass box" (handover section 7, task-log.md:2059): cause found by code reading and reproduced in a widget test. Every Flutter platform-view widget (`CYLSearchView`, `CYLSearchBarView`, `CYLTagListView`, `CYLPlaceholderView`) sent `update` only through `_channel?.invokeMethod`, so a change made between the first build and the native view's creation callback was dropped: the Discover tab root builds `CYLTagListView(tags: [''])`, its title arrives from the assets before the view is created, and the native list kept the empty tag. Fix: each `_created` sends `update` with the current parameters once. New `test/cyl_created_update_test.dart` (4 tests) failed 4/4 before the fix and passes after; `flutter test` 44/44; `flutter analyze` only the existing `material.dart` deprecation infos.
  - (3) handover file appended (section 18). Pushed once as 848bbf1 (merged the Mac session's 391a901).
  - Extra: checked against the PR #11 base (`sh scripts/check-screenshot-labels.sh $(git merge-base origin/master HEAD) HEAD`): 14 failures, all with header and footer but no date on the linking line. The 4 Android ones (`*-at-6a2fbf25`, `*-at-22c9f5ca`, two `*-at-1207883c`) got their label line; the 10 `ios-iphone18pro-sim-ios27.2-20261125-*` / `-20261126-*` ones are left to the Mac session (the check now prints `10 problem(s)`, all iOS).
  - CI note: the `iOS` workflow uses `cancel-in-progress: false` and its macOS jobs run on `${{ vars.MACOS_RUNNER || 'macos-26' }}`; a run queued for hours points to no available macOS runner rather than to cancellations (handover I8). Not changed.
  - Missing (15): the Flutter Android example was not run on the emulator to see the Discover tags (`C:/w/heavy.lock` held, no owner file, not forced) (10); the pending `iOS` CI run 45796028453 was not left to finish, it had been queued about 4 hours with no runner and one push replaces it (5).

## DONE (2026-11-27, `feat/harmonyos-parity`, Mac iOS session): fix bug I1, the `CYLSearchController` overlay left on screen after a pop or a dismissal

- **Context**: handover bug I1 (P1, [handover](todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md),
  section 14). `CYLSearchController.activate` adds `pageView` to the navigation controller's view or the window and nothing ever removes
  it: `deactivate` only hides it, and there is no `deinit`. The swipe-to-dismiss recognizer stays on the same host view. Popping or
  dismissing the contents page while the search is active can leave the overlay on screen. File: `Sources/CYLSearchBar/CYLSearchController.swift`.
  PR #11 (`feat/harmonyos-parity` into `master`) carries the work.
- **Requirements**: pull the remote, switch to the branch of the newest commit, read the handover folder in `docs/`, take over the handover
  tasks and start writing code. This session is a Mac session, so it takes the iOS items; I1 is the first code item of the Mac list.
- **Prompt (verbatim)**: "拉取远端最新代码，找到本项目最近的一条commit所在分支，切换到最近提交所在分支。阅读分支下，docs 文件夹下的包含 handover 文字的文件夹，遍历文件夹中的所有文件以及子文件夹下的所有文件。阅读交接文档完成交接任务。开始编写代码。"
- **Prompt (English)**: "Pull the newest remote code, find the branch of the project's most recent commit and switch to it. Read the
  folder under docs that contains the word handover, every file in it and in its subfolders. Read the handover document, complete the
  handover tasks, and start writing code."
- **Plan**: (1) failing tests first: activate, pop, expect no overlay in the navigation view; activate, dismiss the presented navigation
  controller, expect the same; cancel, expect no page view left in the host. (2) Leave the search and remove the page and the swipe
  recognizer when the contents page leaves for good (`viewDidDisappear` of CYLDeallocBlockExecutor with `isMovingFromParent` or
  `isBeingDismissed` up the parent chain), remove the page when the search ends, and in `deinit`.
- **Acceptance**: 100 = the three tests fail before and pass after, the full `CYLSearchExampleTests` suite passes on an iOS simulator,
  pushed, this entry marked DONE with the evidence. 60 = the pop test fails before and passes after, the lifecycle and swipe test classes
  pass, pushed.
- **Status**: DONE (2026-11-27). Score 100 / 100.
- **Result**: `CYLSearchController` watches the contents page's `viewDidDisappear` (CYLDeallocBlockExecutor, key
  `CYLSearchControllerLeaveOnDisappear`) while the search is active; when the page or a parent is popped or dismissed, the search
  ends. Ending the search now removes the page from its host and the swipe recognizer from the host view, and stops the watch;
  `deinit` removes both too. A push from the contents page keeps the search.
- **Evidence**: before the fix, `CYLSearchControllerLifecycleTests` ran 13 tests with 6 failures, all in the three new tests
  `testI1PopWhileSearchingRemovesThePage`, `testI1DismissWhileSearchingRemovesThePage` and `testI1LeavingTheSearchRemovesThePage`
  (page and recognizer left on the navigation controller's view, `isActive` still true). After the fix, the full
  `CYLSearchExampleTests` suite ran 153 tests with 0 failures (iPhone Air simulator, iOS 26.1, Xcode on macOS, 2026-11-27).
- **Not covered**: a real device; the interactive (swipe) pop that the user cancels halfway, where `isMovingFromParent` is true in
  `viewWillDisappear` but `viewDidDisappear` is not called, so the search correctly stays (not tested).

## DONE (2026-11-27, `feat/harmonyos-parity`, Windows session): continue the handover, RN `goBack()` on `CYLSearchBarHandle`

- **Context**: second pass over `docs/todo/20261104/` (one file, sections 1 to 19; 19 is the Mac I1 fix). The Flutter device run of the first pass still waits: `C:/w/heavy.lock` is held by `winsCYLTabBarController` (Gradle tests, owner file present). Next unblocked Windows item of handover section 7: "RN hardware back: no reverse animation" (task-log.md:2134): the example's `BackHandler` calls `setSearchTab(null)` at once, while a tap on the bar's back arrow first hides the arrow with its animation (`hideBackButton(animated)`) and then sends `onBackButtonTap`.
- **Requirements**: read every file of the `docs/todo` folders, complete the handover, continue writing code.
- **Prompt (verbatim)**: "阅读docs 文件夹下的包含 todo 文字的文件夹，遍历文件夹中的所有文件以及子文件夹下的所有文件。阅读交接文档完成交接任务。继续编写代码。"
- **Prompt (English)**: "Read the folders under docs whose name contains todo, every file in them and in their subfolders. Read the handover document and complete the handover. Continue writing code."
- **Plan**: a `goBack` command in the codegen spec (`CylsearchBarViewNativeComponent.ts`), `goBack()` on `CYLSearchBarHandle` (`index.tsx`), Android: the same path as the arrow's tap (`hideBackButton(animated)` then `onBackButtonTap`; without a back button the event goes at once), iOS: sends `onBackButtonTap` like the navigation bar's back handler (iOS has no hardware back; Mac session verifies the build); the example's hardware back calls `goBack()`; jest test.
- **Acceptance (100)**: spec, TS handle, Android and iOS command implemented; jest test for `goBack` red before and green after; `yarn tsc` and jest pass; Android library compiles (Gradle); device run on the emulator shows the reverse animation on hardware back; docs updated; pushed.
- **Acceptance (60)**: spec, TS, Android, iOS and example changed; jest and tsc pass; docs updated; pushed; device run and Gradle compile listed as TODO if the heavy lock stays held.
- **Status**: DONE (2026-11-27) at a pass, 65 / 100. Commit 3289796.
  - Done: codegen command `goBack` (`CylsearchBarViewNativeComponent.ts`), `goBack()` on `CYLSearchBarHandle` through the new exported builder `cylSearchBarHandle` (`index.tsx`, next to the other exported `cyl*` helpers), Android `CylsearchBarView.goBack()` (arrow slides out with `animatesBackButton`, then `topBackButtonTap`; event at once without an arrow) and the manager override, iOS `- (void)goBack` (sends `onBackButtonTap`), the example's hardware back on the Discover page calls `goBack()` (the App-level `BackHandler` that left at once is gone). The core's `hideBackButton(animated, completion)` always runs the completion (at once on the no-animation path, else at the end unless a newer back animation cancels it, whose own completion then runs), so the back key cannot get stuck.
  - Tests: 3 new jest tests (red before, green after), jest 22/22, `tsc` clean (covers `example/src`), eslint on the changed library files clean apart from the CRLF working copy (the example `App.tsx` was never prettier-formatted, pre-existing), `bash scripts/check-public-api-comments.sh` OK; Flutter example tests 9/9 (first task's fix).
  - Device runs BLOCKED by the pin split (new finding, handover section 20): with `C:/w/heavy.lock` held 03:12 to 03:2x and emulator-5558 booted, `flutter build apk --debug` of the Flutter example fails in `:flutter_cyltabbar:compileDebugKotlin`: `CYLTabBarStyle.kt` at the Flutter pin 08343e9f imports `com.cyl.animateditem.CYLGlassHighlight`, but `:cylanimateditem` comes from `android/merged` at the Android pin af56db22, which has no such class. Moving the Flutter pin to af56db22 for one local build (reverted) fails instead with `Unresolved reference 'CYLTabBarItem'` / `'CYLTabBarItemIconViewProvider'` in `cyltabbar/CYLTabBar.kt`. RN Android composes the same way (vendored tab bar 08343e9f + `cylanimateditem` from `android/merged`), so its build is expected to fail the same way (not run).
  - Incident: `restart-emulators.ps1 -Force` stopped an emulator-5558 (pid 32232) that this session had not started; the lock was free at the time. The other Windows sessions were told.
  - Later (2026-11-27 08:30 to 08:33, `C:/w/heavy.lock` held): `gradlew :react-native-cylsearch:compileDebugKotlin` from the RN example (real path; a `subst` drive fails codegen with "different roots") BUILD SUCCESSFUL: codegen made `void goBack(T view)` in `CylsearchBarViewManagerInterface`, `CylsearchBarView.class` compiled at 08:32:59. Score now 80 / 100.
  - Missing (20): the device run of the reverse animation (10), blocked by the pin split; iOS build of the RN `goBack` (Mac session) (5); README entry for `goBack()` (owner rule) (5).

## DONE (2026-11-27, `feat/harmonyos-parity`, Mac iOS session): handover I8 (iOS CI never finishes) cause, and the 10 iOS screenshot labels

- **Prompt (verbatim)**: "阅读docs 文件夹下的包含 todo 文字的文件夹，遍历文件夹中的所有文件以及子文件夹下的所有文件。阅读交接文档完成交接任务。继续编写代码。"
- **Prompt (English)**: "Read the folder under docs whose name contains todo, every file in it and its subfolders. Read the handover document,
  complete the handover tasks, and keep writing code."
- **I8 cause**: not newer pushes. The `iOS` run `45745662592` (pull request #11, `b51cfac`, 2026-11-26 02:56 UTC) stayed `queued`: three
  macOS jobs (pod lib lint, Example screenshots, Example build and analyze) never got a runner. With `cancel-in-progress: false` it
  held the concurrency group `ios-iOS-refs/pull/11/merge`, so every later run waited as `pending` until the next push replaced it.
  Cancelled it (`gh run cancel 45745662592`); the run on `8b5581c` (`45835341313`) left `pending` for `queued` within 20 seconds.
  **TODO**: if a macOS job can wait for hours again, add a `timeout-minutes` to the macOS jobs or a scheduled clean-up of stale runs;
  check whether macOS runner minutes are exhausted.
- **Screenshot labels**: the 10 iOS images the PR #11 range check (`sh scripts/check-screenshot-labels.sh $(git merge-base origin/master HEAD) HEAD`)
  reported had a header and footer but their task-log line had no date or commit. Each line now names the commit read from the
  image header ("base X (+ this commit)", so the commit that added the image), the date and the time zone. The check now reports
  only 4 Android images (Windows session).
- This entry was written after the work, not before it.


## DONE (2026-11-27, `feat/harmonyos-parity`, Mac iOS session): fix bug I3, the `CYLSearchController` page keeps an old frame after a size change

- **Context**: handover bug I3 (P2, section 14). `layoutPage()` runs on activation and on text, keyboard and empty view changes only;
  `pageView` is a plain `UIView` in the navigation controller's view or the window, so a rotation or a size change (iPad split view,
  Stage Manager) leaves the page at its old frame. File: `Sources/CYLSearchBar/CYLSearchController.swift`.
- **Prompt (verbatim)**: "阅读docs 文件夹下的包含 todo 文字的文件夹，遍历文件夹中的所有文件以及子文件夹下的所有文件。阅读交接文档完成交接任务。继续编写代码。"
- **Prompt (English)**: "Read the folder under docs whose name contains todo, every file in it and its subfolders. Read the handover
  document, complete the handover tasks, and keep writing code."
- **Plan**: failing test first (activate in a 402 x 874 window, resize the window to 874 x 402, expect the page to fill the host's width
  and reach its bottom); then the page resizes with its host (autoresizing) and lays itself out again from its own `layoutSubviews`.
- **Acceptance**: 100 = the test fails before and passes after, the full `CYLSearchExampleTests` suite passes, pushed, entry DONE.
  60 = the test fails before and passes after, the lifecycle tests pass, pushed.
- **Status**: entry written; work not started.

## DONE (2026-11-27, `feat/harmonyos-parity`, Windows session): mini program `cyl-search-bar` draws the appearance's `cancelTitle` and `clearIconImage`

- **Context**: handover section 6 (WeChat mini program): "`cyl-search-bar` does not draw `clearIconImage` / `cancelTitle`" (task-log.md:1504). The core model (`src/core/CYLSearchBarView.js`, `CYLSearchBarAppearance.styles`) already mapped both (`cancelTitle`, `clearIcon`), but the component never used them. Chosen while `C:/w/heavy.lock` was held by the ClassifyMenu session and the pin pair waits for the owner (Mac session, 2026-11-27: do not repin).
- **Prompt (verbatim)**: "continue"
- **Prompt (English)**: "continue" (after: "阅读docs 文件夹下的包含 todo 文字的文件夹……继续编写代码。", read the todo folders, complete the handover, continue writing code).
- **Acceptance (100)**: a test red before and green after; `npm test` all pass; the bar's own `cancelButtonTitle` wins over the appearance's (iOS: the appearance is applied under the bar's own properties); a DevTools check of both. **(60)**: the first three.
- **Result**: `src/cyl-search-bar/index.js` sets `appearanceCancelTitle` and `clearIcon` from the appearance; `index.wxml` shows `cancelButtonTitle || appearanceCancelTitle || labels.cancel` and an `<image>` of `clearIcon` instead of the built-in clear mask when set; `index.wxss` sizes it like the built-in icon (18 px). New test in `test/components.test.js` failed before the change; `npm test` 174/174 (173 before). `bash scripts/check-public-api-comments.sh` OK.
- **Score**: 75 / 100. **Missing (25)**: not seen in WeChat DevTools (`wechatide-skill`, private AppID flow; the image path and the tint of the custom clear image are unchecked).

- **Status**: DONE (2026-11-27). Score 100 / 100.
- **Result**: the page is a `CYLSearchPageView` that resizes with its host (`autoresizingMask` width and height) and, when its size
  changed, asks the controller to lay it out again (`layoutPage()`: below the field, to the host's bottom, keyboard inset).
- **Evidence**: `testI3SizeChangeLaysThePageOutAgain` (window 402 x 874 to 874 x 402 while active) failed before the fix (width and
  height kept the old values) and passes after; full `CYLSearchExampleTests` 154 tests, 0 failures (iPhone Air simulator, iOS 26.1,
  2026-11-27). The first before-fix run hung at app launch for 14 minutes while other sessions built; it was stopped and rerun.
- **Not covered**: a real device rotation and iPad split view (the test resizes the window); the iOS example is portrait only.

## DONE (2026-12-09, superseded; TODO 2026-11-27, `feat/harmonyos-parity`, Mac iOS session): one pin pair on every platform, and the RN iOS build of `goBack`

- Closed (2026-12-09, docs sweep): the pins `dd691795` / `d5f1b436` were replaced by the master pins. Carried forward: the React Native iOS Debug build failed to link (`facebook::react::Props::getDebugProps()`), never investigated.
- **Context**: handover sections 4, 8 (item 9) and 20: the platforms pin different CYLTabBarController commits (iOS, Flutter, mini
  program `08343e9f`; Android `af56db22`; HarmonyOS `d19e138e`), which now breaks the Flutter and RN Android builds. The Windows session
  asked the Mac session to announce the pair, and to build the RN iOS example after `goBack` (`3289796`).
- **Owner decision (2026-11-27, this session)**: wait for the tab bar session's newer commit and repin every platform once to it.
- **State**: CYLTabBarController head of `feat/harmony-animated-item-engines` is `dd691795fbdb6a9f8b80950f2c1ca4b748a150f9`
  (contains `f7c24ce7`, which the Mac tab bar session tested on iOS, plus `eb4b390a`). ClassifyMenu `c0b183de` does **not** compile
  against it (iOS: `CYLAnimatedItemCornerRadiusCapsule` missing, `isAnimationEngineAvailable` override errors in `CYLTagButton.swift`),
  so the tab bar pin cannot move alone. The ClassifyMenu session is repinning ClassifyMenu to `dd691795` on `fix/shared-contrast-ios`
  (PR #42) and will send that SHA; the pair is `dd691795` + that SHA. The root Podfile was tried at `dd691795` and restored.
- **RN iOS build of `goBack`**: not built. The git-ignored `example/vendor/CYLTabBarController` is at `41660d24` with many uncommitted
  local changes from an earlier Mac session, so `scripts/fetch-cyltabbar.sh` cannot check out the pin; the build fails in ClassifyMenu
  for the same API reason. Waiting for the owner's permission to discard those local changes.
- **Acceptance**: 100 = the pair announced, iOS Podfiles (root, Flutter, RN) repinned, the iOS suite passes, the RN iOS example builds
  with `goBack`, pushed. 60 = the pair announced and the root iOS suite passes at it.
- **Owner rule (2026-11-27)**: integrators check compiling only; no full suites, no waiting for CI. Acceptance above changes from
  "the iOS suite passes" to "the iOS examples compile".
- **RN iOS build of `goBack` (DONE 2026-11-27)**: the old local copy was moved to `example/vendor/CYLTabBarController.bak-20261127`
  (kept, not deleted) and a clean copy of `08343e9f` fetched. `xcodebuild build -configuration Release` of `CylsearchExample`
  (simulator): BUILD SUCCEEDED, `CylsearchBarView.mm` with `goBack` included. **TODO**: the Debug build fails at link time
  (React Native debug-only symbols such as `facebook::react::Props::getDebugProps()` missing, referenced from `CylsearchBarView.o`,
  `CylsearchListView.o` and the third-party `RNCSafeAreaViewShadowNode.o`): a mismatch between the React Native core and the debug
  configuration on this Mac, not the `goBack` change; not investigated.
- **Frozen tab bar pin**: `d5f1b436e112fb88761d99177f294e2155be98ea` (tab bar sessions, Mac and Windows). Waiting for the ClassifyMenu
  commit repinned to it.
- **Status**: waiting for the ClassifyMenu SHA.

## DONE (2026-11-27, `feat/harmonyos-parity`, Mac iOS session): fix bug I2, the results view controller gets no appearance callbacks

- **Context**: handover bug I2 (P2, section 14). The results view controller's view sits on the search page in the navigation
  controller's view or the window; it is no child of any controller (a child of the contents page raised
  `UIViewControllerHierarchyInconsistency`), so `viewWillAppear` / `viewDidAppear` / `viewWillDisappear` / `viewDidDisappear` never
  run. File: `Sources/CYLSearchBar/CYLSearchController.swift`; the unused test helper `CYLAppearanceRecordingResults` is in
  `CYLSearchExampleTests/CYLSearchControllerTestSupport.swift`.
- **Prompt**: the one of the I3 entry above ("continue writing code").
- **Plan**: failing test first (a recording results controller: activate, then leave the search; expect will/did appear, then
  will/did disappear, once each); then forward the appearance with `beginAppearanceTransition` / `endAppearanceTransition` at the
  presentation and dismissal moments (the handover's second approach), no containment.
- **Acceptance**: 100 = the test fails before and passes after, the I1 pop path also delivers the disappear calls, full
  `CYLSearchExampleTests` passes, pushed, entry DONE. 60 = the test fails before and passes after, the lifecycle tests pass, pushed.
- **Status**: DONE (2026-11-27). Score 100 / 100.
- **Result**: `activate` calls `beginAppearanceTransition(true, animated:)` on the results view controller and ends it with the
  presentation (`didPresent`); `deactivate` calls `beginAppearanceTransition(false, animated:)` and ends it with the dismissal
  (`didDismiss`). The I1 pop path goes through `deactivate`, so it delivers the disappear calls too. No containment.
- **Evidence**: `testI2ResultsControllerGetsAppearanceCalls` and `testI2PopWhileSearchingTellsTheResultsControllerItDisappears`
  failed before the fix (no call at all, 3 failures) and pass after; full `CYLSearchExampleTests` 156 tests, 0 failures (iPhone Air
  simulator, iOS 26.1, 2026-11-27).
- **Not covered**: containment updates (`willMove(toParent:)`, trait and size propagation from a parent) are still missing: the
  results view controller has no parent. A presentation from the results controller uses the window's root as presenter.

## TODO (2026-11-27, `feat/harmonyos-parity`, Windows session): first-level bar not full width on Android; parity scores to 100

- Sweep (2026-12-09): the width is fixed (`d958f73`), the HarmonyOS table (`fe9d844`), Flutter and React Native tables at 100. Left: the 31 TODO rows of docs/ios-api-alignment.md (new public iOS API, owner).
- **Context**: screenshot `docs/assets/android-emulator-api37-20261126-tabbar-more-more-selected-dark-at-af56db22.png` (List style page through More): the first-level bar does not reach the trailing edge, a separate magnifier action sits beside it. `CYLExamplePage` promises "the WHOLE search bar, full width" for first-level pages but still adds the subclass's toolbar actions (Search tab: Overlay; List style / Tag style: their own magnifier, open decision 3, rule 9). Parity tables regenerated 2026-11-27: Android 98 (8 TODO), HarmonyOS 99 (4), mini program 97 (10); Flutter and RN have no table. Advisor plan: fix the width bug, check the 22 TODO rows by hand, close real gaps in the cores (`automaticCornerRadius`, `performFirstLevelTap`, `applyNavigationFieldStyle`, Android `CYLSearchBarPreset`), I6 `searchButtonImage`, first Flutter and RN scorecards; `dismissesKeyboardOnOutsideTouch` waits for the owner (section 8 item 11). Pins unchanged (the Mac session announces the pair).
- **Prompt (verbatim)**: "fix cyl  search bar view is not wide enough bug C:\Users\Chen Yilong\OneDrive - AUT University\Documents\GitHub\CYLSearchViewController\docs\assets\android-emulator-api37-20261126-tabbar-more-more-selected-dark-at-af56db22.png continue TODO (missing points): advisor opus advisor点评目前全平台接口实现得分 以及下一步计划与建议。并立即让默认模型sonnet按照建议去实现。将得分优化到100转发合适任务给其他session 直接使用本机环境进行测试，iOS在macos机器，其余在windows机器。转发任务给相应session无需等待ci结果。集成方自己测试，只保留编译检查，不跑上面这完整套件"
- **Prompt (English)**: "Fix the bug that the CYL search bar view is not wide enough (screenshot above). Continue the TODO (missing points), advisor Opus: the advisor reviews the current API implementation score of every platform and gives the next plan and suggestions; the default model (Sonnet) implements them at once; raise the score to 100; forward fitting tasks to the other sessions; test with the local environment, iOS on the macOS machine, the rest on Windows; forward tasks without waiting for CI; integrators test on their own: keep only compile checks, do not run the full suites."
- **Acceptance (100)**: the first-level bars of the Android tab roots are full width (no toolbar action beside them), the List style / Tag style demos still reachable; every parity table at 100 or each remaining row explained; Flutter and RN tables exist; compile checks pass on every touched platform; iOS parts sent to the Mac session; pushed. **(60)**: the width bug fixed and compiling; tables regenerated and the hand-checked rows corrected; pushed.
- **Checks**: compile only (user's instruction), no full suites, no device runs, no CI wait; this departs from the test-first rule on purpose.
- **Status**: started 2026-11-27.
- **Progress (2026-11-29, Windows session)**: the Android tab roots are full width and its table is at 100 (`d958f73`);
  the HarmonyOS table is at 100 (`fe9d844`); I6 is done outside the React Native iOS side (`fe19fb9`).
  The mini program table is at 100 and all three tables were recounted at 444 rows (entry of 2026-11-29, "the ten mini
  program parity rows"). **TODO**: the reverse Android-to-iOS table (31 `TODO` rows
  when regenerated in `115ef09`, not rerun) is the Mac session's; Flutter and React Native have no table; no device runs.

## DONE (2026-11-27, `feat/harmonyos-parity`, Mac iOS session): handover bug I6, iOS side: `searchButtonImage` in the Flutter iOS bridge

- **Context**: handover bug I6 (P3): Flutter and React Native cannot set a custom image for the default search button. The advisor's
  plan of 2026-11-27 (score every platform's API to 100) split it: Dart, TypeScript and Android to the Windows session, the iOS
  bridges here, under the agreed name `searchButtonImage` (a Flutter asset key / an image name string).
- **Prompt (verbatim)**: "continue TODO (missing points): advisor opus advisor点评目前全平台接口实现得分 以及下一步计划与建议。并立即让默认模型sonnet按照建议去实现。将得分优化到100转发合适任务给其他session 直接使用本机环境进行测试，iOS在macos机器，其余在windows机器。转发任务给相应session无需等待ci结果。集成方自己测试，只保留编译检查，不跑上面这完整套件"
- **Prompt (English)**: "Continue the TODOs (missing points). Advisor (Opus): rate the current API implementation score on every platform and
  give the next plan and advice; then have the default model (Sonnet) implement it at once. Bring the score to 100; forward fitting
  tasks to the other sessions, which test on their own machines (iOS on the Mac, the rest on Windows). Forward without waiting for CI.
  Integrators test themselves; keep compile checks only, do not run the full suites."
- **Result**: the Flutter iOS bridge reads `searchButtonImage` (a Flutter asset key; "" or absent keeps the core's magnifier) into
  `CYLSearchBarView.searchButtonImage`. The asset lookup of the tag list (3.0x / 2.0x variant first) moved into the shared
  `cylFlutterAssetImage(_:displayScale:)`, used by both. Compile check: `flutter build ios --simulator --debug --no-codesign` of the
  Flutter example: built.
- **TODO**: ~~the Dart parameter (Windows session)~~ done 2026-11-29 (`fe19fb9`). The React Native iOS side (Mac session): the
  TypeScript spec prop `searchButtonImage` exists since `fe19fb9`, `CylsearchBarView.mm` does not read it yet.

## DONE (2026-11-29, `feat/harmonyos-parity`, Windows session): publish the learn-codebase notes in `docs/learn-codebase/`

- **Context**: a learn-codebase pass over this repository (2026-11-29, HEAD `ad32984` plus uncommitted changes; static reading only)
  produced notes in claude-mem's local deliverables folder. They were moved to
  [docs/learn-codebase/learn-codebase-2026-11-29/](learn-codebase/learn-codebase-2026-11-29/README.md), which claude-mem watches
  (Markdown files up to 64 KB, so five larger files are split into parts). This entry was written after that work, not before it.
- **Requirements**: remove local paths and the local user name; check the suspected secret keywords; mark unverified conclusions;
  update the task log; commit and push to this public repository; claude-mem keeps ingesting the folder.
- **Prompts** (verbatim except that local paths are replaced by `<local path>`):
  - "交付物 放到仓库 docs/learn-codebase/ 下， \"<local path>\" 按照文档，建议， 将 交付物\"<local path>\\{{git project name}}\" 移动到 docs/learn-codebase/ ，并更新 让 claude-mem 主动收录我们本次在本git仓库内新建的文件夹 project 对应 本项目的名字也就是 {{git project name}}。"
  - "要把这些笔记提交到公开仓库！先清除本机路径和用户名，检查扫描出的两处疑似密钥关键词，把没复核的结论明确标出来，再更新 Task-Log 并推送。claude-mem 照常能收录。"
- **Prompts (English)**: "Put the deliverables under docs/learn-codebase/ in the repository, following the suggestions of the referenced
  document: move this project's deliverables folder there, and have claude-mem actively ingest the new folder under this project's
  name." Then: "These notes are to be committed to the public repository. First remove local paths and the user name, check the two
  suspected secret keywords the scan reported, clearly mark the conclusions that were not re-checked, then update the task log and
  push. claude-mem must keep ingesting them."
- **Acceptance (100)**: no local user path or local user name in the new files and this entry; every secret-keyword candidate
  reviewed; every Markdown file carries an unverified notice and stays within 64 KB; links resolve; only these notes and this entry
  are committed; pushed; claude-mem records the new revisions. **(60)**: cleaned, marked and pushed.
- **Status**: DONE (2026-11-29).
- **Result**:
  - Left out of the repository: the raw claude-mem observation dumps and their index (`memory/`), which held almost all local paths.
  - Reworded: one mention of a cloud-sync folder product and two of temporary session files. Kept on purpose: public identifiers
    (the GitHub account, bundle and Maven ids, the copyright line) and generic or repository-documented paths
    (`C:\cylbuild\harmonyos`, `C:/w/heavy.lock`, `%APPDATA%`, `C:\Program Files\...`).
  - Secret keywords: the earlier scan of this pass (email addresses, common token formats, private key headers) reported no match, so
    which two hits the prompt means is unknown. A wider keyword scan (password, secret, API key, credential, keystore, signing and
    token formats) matched ordinary prose and API names such as `textPassword` and `safe-password`, mentions that a debug keystore
    was not read, notes on unsigned builds, and, in a left-out dump, "Sonatype credentials still to be added". No secret value was found.
  - Every Markdown file starts with an "UNVERIFIED" notice; first-read findings are labelled "R (not re-checked)".
  - These were pattern scans, not a line-by-line review of the published text.
- **TODO**:
  - Nothing was built, run or tested: reproduce the findings (iOS needs a Mac; two HarmonyOS UI tests need an emulator).
  - Re-check the subagent digests' claims and contradictions against the code.
  - Local paths remain outside the new notes and were not edited in this task: the 2026-11-27 entry of this file above (committed
    in `d958f73`, published by this push) quotes a prompt containing one, and `.agents/skills/cyl-harmonyos-setup/SKILL.md` line 31
    was already public on several remote branches. Removing them from history would need a rewrite, which needs the owner's decision.

## DONE (2026-11-29, `feat/harmonyos-parity`, Windows session): learn-codebase guide and the `memory` tag

- **Context**: the learn-codebase notes were published in `docs/learn-codebase/` (entry above). The next person or computer
  needs to know where to put the output, how claude-mem ingests it and how to clean it before committing.
- **Requirements**: a new English `docs/learn-codebase/README.md` recording, from this experience, how to set the output path
  when running claude-mem's learn-codebase again (for example on another computer) and how to remove private information
  before committing the output; a new `memory` tag in the agent files that requires reading that document, linked by relative
  path, before learn-codebase runs; everything in English.
- **Prompt (verbatim, local path replaced by `<local path>`)**: "在 该根目录下 \"<local path>\\docs\\learn-codebase\"   新建一个文档， README ， 该文档需要记录，以后换了电脑， 之后， 重新使用 claude-mem 的 learn-codebase 指令的时候， 应该如何指定交付物路劲， 以及交付物如何删除隐私信息后提交git，结合本次经验， 总结成文档， 并在agents文件中，新建tag ，叫做 memory ， 该新建文档中， 需要在 执行 learn-codebase 之前阅读，本次新建的文档，给出相对路径的文档地址。 以上指令全英文执行，文档全英文编写。"
- **Prompt (English)**: "In <local path>/docs/learn-codebase create a document, README. It records how, later on another
  computer, to specify the output path when using claude-mem's learn-codebase command again, and how to remove private
  information from the output before committing it to git, summarized from this experience. Create a new tag named memory
  in the agents file: this new document must be read before running learn-codebase; give its relative path. Carry all of this
  out in English and write the documents in English."
- **Acceptance (100)**: the guide covers output path, claude-mem watch setup on a new computer, privacy cleanup, commit and
  verification; its commands were tried on this computer without changing real settings, and unverified points are marked;
  the `memory` tag is in `AGENTS.md` and `instructions.md` with the relative link, with its tag file (`meta` rules), each file
  within 200 lines, links resolve; the guide stays within claude-mem's 64 KB limit; committed and pushed. **(60)**: guide and
  `AGENTS.md` tag written and pushed.
- **Status**: DONE (2026-11-29).
- **Result**: [docs/learn-codebase/README.md](learn-codebase/README.md); the `memory` tag in `AGENTS.md` and `instructions.md`
  with [docs/instructions/memory.md](instructions/memory.md); `memory` added to the tag list of the `cyl-docs` skill.
- **Evidence** (Windows 11, claude-mem 17.0.2): the three Python scripts were taken out of the guide and run. The settings
  script, on a copy of invented settings, changed only the watch-root key and changed nothing on a second run (the real
  settings file was not modified). The scan caught 4 of 4 planted samples; on `docs/learn-codebase` its 2 blocking hits are
  harmless (the guide's example short name `ABCDEF~1` and a compiler short file name quoted in a digest). The memory check
  reported 55 of 55 files stored in their current version (the guide was edited before that check). Relative links of the
  four edited or new Markdown files resolve; `AGENTS.md` and `instructions.md` have 179 lines; the guide is 14,951 bytes.
- **TODO**:
  - Untested: Linux, and a new learn-codebase run with its prompt. A second computer (macOS) was tried 2026-11-29 (next entry).
  - PR #18 (`docs/agents-tag-format`) rewrites `AGENTS.md` and `instructions.md` with a different set of 12 tags, without
    `memory` and other tags used on this branch: expect conflicts across both whole files, not only one heading. Which
    pull request merges first is the owner's decision.
  - ~~Which claude-mem records cloud sync uploads was not checked.~~ Checked 2026-11-29 by reading the 17.0.2 plugin code
    and the local database (guide, section 3, "Cloud sync"): every locally created row is uploaded, observations with their
    `metadata`, which holds the full local path of a watched file; on the Windows computer all 117 memory-file rows of this
    project are marked acknowledged. The hub was not queried and nothing was deleted: whether to delete cloud records is the
    owner's decision. On the Mac (2026-11-29) sync is configured, its state is `failing` and `lastSuccessAt` is empty. The
    watched notes are public in this repository.

## DONE (2026-11-29, `feat/harmonyos-parity`, Mac session): follow the learn-codebase guide on a second computer (macOS)

- **Context**: closes the first open item of "learn-codebase guide and the `memory` tag" above: the guide was untested on a
  second computer and on macOS.
- **Requirements**: update the newest documents' open TODO; follow `docs/learn-codebase/README.md` to finish the setup.
- **Prompts** (verbatim): "GIT PULL THEN follow docs/learn-codebase/readme to finish setup, and continue to do learn-codebase";
  "找到最近更细腻过得文档， 找到todo ，fix todo" ("细腻过得" reads as a typo for "更新过的", "updated").
- **Prompt (English)**: the first is English; the second: "Find the most recently updated document, find the TODO, fix the TODO."
- **Scope**: the guide's setup, ingestion and scripts on macOS. A new full learn-codebase reading is not part of this entry.
- **Status**: DONE (2026-11-29).
- **Result** (macOS, claude-mem 17.0.2): watch root added for this repository's `docs/learn-codebase` (other entries kept),
  worker restart verified, 55 of 55 files stored in their current version. Fixed in the guide: `add_watch_root.py` loosened
  the permissions of `settings.json`; the commit-message check needs `sh`; the hooks path in a linked worktree.
- **TODO**:
  - A new learn-codebase run with the guide's prompt, and Linux: untested.
  - ~~Script modes are mixed.~~ Done 2026-11-29 (`b27dc33`): `check-commit-message.sh`, `check-example-fold.sh`,
    `check-example-taglist.sh`, `check-screenshot-labels.sh` and `public-api-doc-coverage.sh` have the executable bit.
  - Privacy scan verdict: both default hits are sample 8.3 short names. With the user name as an extra term there are
    16 more hits, reviewed from the printed excerpts: public identifiers (GitHub handle, repository URLs, bundle and
    Maven ids, copyright line), kept on purpose.

## DONE (2026-11-29, `feat/harmonyos-parity`, Windows session): fix the open TODOs of the recently updated documents

- **Context**: the newest documents are the 2026-11-29 entries of this log, the learn-codebase guide, and the 2026-11-27
  entries and handover (`docs/todo/20261104/`).
- **Requirements**: read the recently updated documents, extract their TODOs and keep fixing them. This session runs on
  Windows: iOS items go to the Mac sessions; items that wait for the owner or for another session stay open.
- **Prompt (verbatim)**: "> > 阅读 最近更新过的文档， 提取其中的todo ， 继续fix todo"
- **Prompt (English)**: "Read the recently updated documents, extract the TODOs in them, and continue fixing the TODOs."
- **TODOs taken on** (in this order):
  1. Script modes are mixed (Mac entry of 2026-11-29): five `scripts/*.sh` lack the executable bit.
  2. Which claude-mem records cloud sync uploads was not checked (2026-11-29): answer by reading the plugin code.
  3. Handover bug I6, Windows side: `searchButtonImage` in the Dart and TypeScript APIs and their Android bridges.
  4. HarmonyOS part of the 2026-11-27 parity TODO (99 to 100): only after the ownership of the uncommitted HarmonyOS files
     and the open decision on `dismissesKeyboardOnOutsideTouch` are checked.
- **Not taken on** (blocked or not this session's): the merge order with PR #18, rewriting published history, the pin pair
  (waiting for the ClassifyMenu commit), the `goBack()` README (owner), Linux and a new learn-codebase run, iOS items.
- **Acceptance (100)**: items 1 to 3 fixed with evidence (compile checks and the packages' unit tests only, owner rule of
  2026-11-27), item 4 finished or its blocker stated with evidence, closed items marked in their source entries, pushed.
  **(60)**: items 1 and 2 done and item 3 implemented with the Dart and TypeScript tests passing, pushed.
- **Status**: DONE (2026-11-29). Score 100 / 100 against the acceptance above (compile and unit-test level).
- **Result**:
  1. Executable bit on the five scripts (`b27dc33`; mode change only).
  2. Cloud sync: answered in the guide, section 3 (`daf6d72`); also noted in the guide entry above.
  3. I6 (`fe19fb9`): the two new tests failed first (Dart: no such parameter; `tsc`: unknown property). Then `flutter test`
     44 passed, `flutter analyze lib test` 4 deprecation infos, `tsc` clean, jest 22/22, public API comment check OK,
     `:react-native-cylsearch:compileDebugKotlin` and `:flutter_cylsearch:compileDebugKotlin` BUILD SUCCESSFUL.
  4. HarmonyOS (`fe9d844`): four sessions asked about the uncommitted files answered that they were not theirs.
     `dismissesKeyboardOnOutsideTouch` is on by default as `docs/instructions/core.md` rule 6 requires and as the Android
     core does since `d958f73`; the 2026-11-26 handover listed it as deferred on Windows platforms. The table generator
     reproduced 437 of 437 rows (100/100), host logic tests 110/110, `entry@emulator` BUILD SUCCESSFUL in the ASCII
     mirror (its two locally modified probe files were swapped for the repository's and restored byte for byte).
  - Also: the work list of `docs/no-system-searchbar.md` marked from the 2026-11-26 result (`a25904c`).
  - Also: the guide's `check_memory.py` reported a current CRLF file as "not current"; fixed, then 55 of 55 files stored in
    their current version.
- **TODO**:
  - No device or emulator run: the custom search button image on Flutter and React Native, and on HarmonyOS the
    outside-touch keyboard dismissal and `performFirstLevelTap`.
  - HarmonyOS, from reading the code: the `willClick` and `scrollEvent` observers are removed only when editing turns off
    (`stopObservingOutsideTouches()` in the editing-state setter); `CYLSearchBarComponent.aboutToDisappear` does not call
    it. Whether ArkUI ends editing when an editing bar leaves the screen was not tested; if it does not, the observers stay
    registered.
  - React Native iOS does not read `searchButtonImage`; `docs/qmui-search-controller.md` rows E1 to E22 are not marked
    (both for the Mac session; none was reachable from this computer).
  - Owner or other sessions: confirm the HarmonyOS outside-touch default against the handover's "deferred"; the merge order
    with PR #18; the history rewrite for old local paths; cloud records; the pin pair (waiting for the ClassifyMenu
    commit); the `goBack()` README; Linux and a new learn-codebase run.
  - Mini program parity table: the 10 rows are filled (entry below).

## DONE (2026-11-29, `feat/harmonyos-parity`, Windows session): the ten mini program parity rows, then the remaining TODOs

- Context: `docs/miniprogram-api-alignment.md` is at 97 / 100 (437 rows, 10 `TODO`): `CYLSearchBarView` `pushesOnTap`, `onFirstLevelTap`, `performFirstLevelTap()`, `isBackButtonShown`, `backButtonProgress`, `focusesOnAppear`, `pageDepth`, `dismissesKeyboardOnOutsideTouch`; `CYLSearchBarItem.automaticCornerRadius`; `CYLSearchNavigationBar.applyNavigationFieldStyle()`. By reading, several of them exist only in the component `cyl-search-bar` or on `CYLSearchNavigationBar`, not on the core bar class.
- Requirements: core first (`src/core` and the components), the same meaning as iOS (the reference) and HarmonyOS; no counterpart faked: what the platform cannot do is written as `N/A: reason`. No README edits, no example edits without asking. Then continue with the remaining TODOs a Windows session can do without an owner decision or a Mac, and report the blocked ones.
- Prompt (owner, verbatim): "继续 fix 剩下的 todo，先补小程序接口对齐那 10 行"
- Prompt (English): "Continue fixing the remaining TODOs; first fill the 10 rows of the mini program API alignment."
- Acceptance 100: the generator reports 100 / 100 (0 `TODO`) with every filled row backed by working core or component behavior and a node test; `npm test` and the public API comment check pass; a DevTools or device run shows the behavior. 60: the 10 rows are implemented and unit tested, with nothing run in DevTools.
- Status: DONE (2026-11-29).
  - The ten rows (`fd04fd9`): the members are on the core `CYLSearchBarView` and `<cyl-search-bar>` reads them; new test
    `test/first_level_bar_api.test.js`. `automaticCornerRadius` is the existing `CYLSearchBarItemCornerRadiusAutomatic`.
  - Behaviour change in the mini program: an editing bar no longer drops the keyboard on a tap outside it (as iOS), and
    the navigation arrow now leaves with the leading view (`showsLeadingView`).
  - Found while checking (`88fe570`): the Swift parser shared by the Android, HarmonyOS and mini program tables dropped
    public methods with default arguments or multi-line signatures, and dropped or mis-attributed members of extensions.
    The earlier 100 / 100 results counted 437 rows; there are 444. All three tables are now 444 / 444. The mini program
    gained `CYLSearchController.showEmptyView(text, detailText, buttonTitle, buttonAction)`; the other new rows were
    existing counterparts or `N/A` with a reason. Rows filled by name show that a counterpart is declared, not that its
    behaviour matches. The HarmonyOS scorecard (`docs/harmonyos-cross-platform.md`), built from the same table, was
    regenerated: 469 / 469 (it still listed types removed from iOS earlier, such as `CYLSearchBar`).
  - HarmonyOS (`f6f450d`): `CYLSearchBarComponent` removes the outside-touch observers when it leaves and adds them back
    while editing.
  - Checks: mini program `npm test` 183 / 183, HarmonyOS host tests 111 / 111, public API comment check OK, the three
    generators `--check` 100, HarmonyOS `entry@emulator` BUILD SUCCESSFUL (compile only, no emulator).
  - WeChat DevTools simulator (base library 3.6.6, a temporary copy of the package at `fd04fd9`, the project's private
    AppID; one bar was given an `id` in the copy): on `pages/searchSecond` the field has focus; `showBackButton` gives a
    40 px back slot and `isBackButtonShown`, `hideBackButton` 0 px; `dismissesKeyboardOnOutsideTouch: false` sets the
    input's `hold-keyboard` data; `performFirstLevelTap()` on the Search tab pushes `pages/searchSecond`, which focuses.
    No console line matched `error`. No screenshot.
  - **TODO**: not seen anywhere: the keyboard staying or dropping on a real device (the simulator run read data only),
    whether the start of a scroll drops it, `showEmptyView` on screen, the HarmonyOS observer change at run time.
  - **TODO (decision)**: HarmonyOS `pageDepth` counts the first level as 1; iOS, Android and the mini program count it as
    0. HarmonyOS `performFirstLevelTap()` also needs `pushesOnTap` and brings the back button in; iOS and the mini program
    only run the hook. Changing either changes the HarmonyOS package's behaviour.

## DONE (2026-11-29, `feat/harmonyos-parity`, Windows session): the Flutter and React Native API parity tables

- Context: the iOS public API (444 members) has parity tables for Android, HarmonyOS and the mini program; Flutter
  (`CrossPlatform/flutter_cylsearch`) and React Native (`CrossPlatform/react-native-cylsearch`) have none (open since
  the 2026-11-27 entry). Both wrap the native views, so only what the Dart or TypeScript API exposes counts.
- Requirements: `docs/flutter-api-alignment.md` and `docs/react-native-api-alignment.md`, written by a script from the
  same Swift parser; column 3 names a member that exists in the package's Dart or TypeScript sources, else `N/A` with a
  platform reason, else `TODO`. "Not wrapped yet" is `TODO`, never `N/A`. Hand mappings are checked against the sources.
  No new wrapper API in this step; implementing the `TODO` rows is the next loop of the parity rule.
- Prompt (owner, verbatim): "继续做 Flutter 和 React Native 的接口对齐表"
- Prompt (English): "Continue: make the Flutter and React Native API parity tables."
- Acceptance 100: both tables exist with every iOS member as a row, every filled row names an existing wrapper member or
  an `N/A` reason, `--check` passes, the score is written under each table, and a test or the script fails when a hand
  mapping names a member that does not exist; pushed. 60: both tables exist with scores from automatic matching.
- Status: DONE, with these results.
  - [flutter-api-alignment.md](flutter-api-alignment.md): 462 rows; 214 with a Dart counterpart, 72 `N/A`, 176 `TODO`;
    score 61. [react-native-api-alignment.md](react-native-api-alignment.md): 197, 71, 194; score 58. Shared code:
    `scripts/wrapper_api_alignment.py`.
  - A mapping that names a missing member, a missing string value or no iOS declaration fails the script:
    `python3 scripts/test_wrapper_api_alignment.py`, 4 / 4. All five generators pass with `--check`. No CI workflow
    runs any of them.
  - Correction to the entry above: the shared Swift parser still skipped 18 public declarations (`@objc public` types
    and their members, `override` / `lazy` / `internal(set)` members, `default`), and it gave an internal type's
    methods to the public type before it. The tables have 462 rows, not 444. Android, HarmonyOS and the mini program
    are at 99, not 100: `CYLSearchBarView.isEmbeddedInNavigationBar` is open in all three; the other new rows were
    matched or are lifecycle overrides marked `N/A`. The scorecard is regenerated (486 of 487). The public
    `typealias CYLSearchBarViewMarginsProvider` has no row (the tables list no type aliases). The audit that found
    these was a one-off script; nothing guards against another skipped form.
  - Found by the text search of the native bridges, confirmed by a second search, not run and not fixed: React Native
    iOS ignores `searchButtonImage` (known), `animatesBackButton` and `CYLSearchListView`'s
    `hidesSearchBarWhenEmptyViewShowing`; Flutter iOS ignores `animatesBackButton`.
  - Not run: no Flutter or React Native build, test or device (only scripts and documents changed). "Counterpart" means declared, not behaving like iOS.
  - TODO: implement the open rows (core and wrapper), then the reverse tables; the three iOS bridge gaps (Mac session);
    `isEmbeddedInNavigationBar` on Android, HarmonyOS and the mini program.

## TODO (2026-11-29, `feat/harmonyos-parity`, Windows session): the open parity items, then the Flutter and React Native rows

- Sweep (2026-12-09): items 1 to 3 done (`42744ce`, `b88ed1c`); the rows finished by the next entries. Left: the React Native iOS bridge gaps (docs/todo/20261129/Mac-Flutter-RN-iOS-Bridge-Gaps.md, this Mac); package READMEs; actionlint (owner).
- Context: the entry above. All tables have 462 rows: Android, HarmonyOS and the mini program 99, Flutter 61, React
  Native 58. Windows session: the iOS side (including the iOS halves of the Flutter and React Native bridges) belongs
  to a `Mac` session (workflow.md, "Sessions by platform"); no session with that name is listed today.
- Requirements, in order: (1) `isEmbeddedInNavigationBar` in the Android, HarmonyOS and mini program cores;
  (2) decide whether `typealias CYLSearchBarViewMarginsProvider` gets a row; (3) run the alignment checks in CI;
  (4) hand the four iOS bridge gaps to a Mac session; (5) fill the open Flutter and React Native rows, core first: a
  member the Android core lacks is added there first, then the Dart or TypeScript member and the Android bridge. Each
  row filled without its iOS bridge shows the table's "[Android only: …]" note until a Mac session adds it. When a
  table reaches 100, its reverse table.
- Prompt (owner, verbatim): "继续补齐 Flutter 和 React Native 的待办接口，核心层优先"; then, pasted: "下一步 按对齐流程，接下来是在核心层和两个包里补齐待办接口，两张表到 100 分后再做反向对齐表。" with the TODO lines "在
  Android、HarmonyOS 和小程序上实现 isEmbeddedInNavigationBar。", "决定公开类型别名 CYLSearchBarViewMarginsProvider 是否单独占一行；目前各表都不列类型别名。",
  "由 Mac 会话补上并验证上面 4 处 iOS 桥接缺口。", "由你决定是否把对齐脚本和新测试接入 CI。"
- Prompt (English): "Continue filling the open Flutter and React Native interfaces, core first. Next, by the parity
  loop, fill the open interfaces in the cores and both packages; after both tables reach 100, make the reverse
  tables." The pasted lines: implement `isEmbeddedInNavigationBar` on Android, HarmonyOS and the mini program; decide
  the type alias's row; a Mac session adds and verifies the four iOS bridge gaps; decide whether the alignment scripts
  and the new test run in CI (read here as the go-ahead to wire them in).
- Acceptance 100: items 1 to 3 done and checked; item 4 written down for a Mac session; both wrapper tables at 100
  with every filled row naming an existing member or an `N/A` reason, the Dart and TypeScript tests and the Android
  build green, the Mac items listed; pushed. 60: items 1 to 4, and a first batch of wrapper rows on both packages
  with their tests and the Android build green.
- Status: PARTLY (2026-11-29). The 60 bar is met; 100 is not: the Flutter table is at 78 and React Native at 73.
  - Item 1: `42744ce`. Mini program tests 183 / 183, HarmonyOS host tests 113 / 113 and a HarmonyOS mirror compile
    passed; the Android member already existed. Android, HarmonyOS and mini program tables 462 / 462; scorecard 487 / 487.
  - Item 2: the type alias gets no row (it is only the type of two properties that have rows); the five table
    headers say so.
  - Item 3: `b88ed1c`, `.github/workflows/api-alignment.yml`. Its first run on pull request #11 passed. `actionlint`
    was not run on it: the session's permission check refused to run the downloaded binary; the owner decides.
  - Item 4: [Mac-Flutter-RN-iOS-Bridge-Gaps.md](todo/20261129/Mac-Flutter-RN-iOS-Bridge-Gaps.md). No Swift or
    Objective-C changed.
  - Item 5, batch 1 (`5fd1561`): 38 search bar settings, `isEditable` and the bar's events in both packages
    (Flutter 73, React Native 69). Batch 2 (`60923d3`): the look of a bar item, 17 properties, read by the Android
    core's item map first (Flutter 78, React Native 73). Open rows: Flutter 100, React Native 121.
  - Regression from batch 1, fixed in `9b6eeb7`: React Native's `minimumTextLength` moved from a native prop into
    `optionsJSON`, which the iOS bridge does not read (found by reading the code, not by running iOS). A Jest test
    covers it. No other options key shared a name with a native prop.
  - Tests: Flutter 49 / 49; `yarn tsc` clean; Jest 26 / 26; `compileDebugKotlin` of both packages passed; wrapper
    script tests 4 / 4; public API comments pass. Android core unit tests with batch 2: 148 in one run, 10 failures,
    all in `CYLSearchViewQMUIPortTest`, which passes 10 / 10 run alone. Earlier entries of this log record the same 10
    full-run failures; a second full run saved to its own log gave 148 tests, the same 10 failures, each
    `IllegalStateException: Illegal connection pointer` (Robolectric SQLite). `flutter analyze` after batch 1: 13
    deprecation notes. ESLint on `src` with line endings ignored left 4 errors on lines this work did not write.
  - Not run: the iOS half of neither package was compiled after `5fd1561` (`.github/workflows/ios.yml` does not build
    them, though batch 1 changed the React Native codegen spec: one prop, four events); no device or emulator run of either package. React Native's Android JSON and color string parsing has no
    runtime test. The package READMEs do not describe the new members yet.
- TODO: the open rows (core first), then the reverse tables once a table reaches 100; the Mac list; READMEs;
  `CYLSearchViewQMUIPortTest` failing in the full run.

## DONE (2026-12-09; TODO 2026-11-29, `feat/harmonyos-parity`, Windows session): the open `CYLSearchBarView` and `CYLSearchBarAppearance` rows

- Closed (2026-12-09, docs sweep): the entry says DONE (2026-11-29). Carried forward: the React Native codegen spec has commands, props and events that `CylsearchBarView.mm` does not implement.
- Context: the entry above. The Flutter table is at 78 (100 open rows), React Native at 73 (121). Of the open rows,
  `CYLSearchBarView`, its appearance and its delegate hold about 30 in Flutter and 32 in React Native. The Android core
  table is at 100.
- Requirements: fill those rows in both packages, core first (a member the Android core lacks is added there first,
  then the Dart or TypeScript member and the Android bridge); no Swift or Objective-C (Windows session); each new
  member without its iOS half is added to the Mac handoff document.
- Prompt (owner, verbatim): "继续按核心层优先补齐剩下的接口，先做 CYLSearchBarView 和 CYLSearchBarAppearance"; pasted with it, the six
  TODO lines of the previous reply.
- Prompt (English): "Continue filling the remaining interfaces core first; do CYLSearchBarView and
  CYLSearchBarAppearance first."
- Acceptance 100: in both tables every `CYLSearchBarView`, `CYLSearchBarAppearance` and
  `CYLSearchBarViewDelegate` row names an existing member or has an `N/A` reason that holds on that platform; Dart
  and TypeScript tests, `tsc` and both Android compiles pass; the new members that send values or calls to Android
  have a test; the handoff document lists them; pushed. 60: half of those rows, with the same checks.
- Status: DONE (2026-11-29).
  - Rows: none of the three types is open in either table. Flutter 78 to 84 (71 open rows left), React Native 73 to
    80 (89 left). `pinToKeyboard` is `N/A` in both (a native constraint on a view the framework lays out); in React
    Native `init()` and `copy(with:)` of the appearance are `N/A` (a plain object).
  - Core first (Android): `submitFromKeyboard()` (a held submit of an editing bar must still run
    `editingSubmitHandler`), `setSearchButtonLook` (the look survives a rebuild of the button) and
    `CYLSearchBarAppearance.defaultChanges`. The Android table said DONE for `default` although an app could not
    change it. The wrappers keep their own app-wide default in Dart and TypeScript and do not use `defaultChanges`.
  - `shouldSubmitText` is asynchronous in both packages: the native view refuses, asks, and runs the keyboard's submit
    on a yes if the text is unchanged. `submit()` answers false (Flutter) or nothing (React Native) while it is held.
    On an editing bar an approved `submit()` command also runs the editing handler.
  - Generators: `ANDROID_ONLY` lists the members the text search cannot judge (state fields, functions, names the iOS
    bridge uses for something else), so those rows say "Android only". It must be emptied as iOS catches up.
  - Fixed on review: in Flutter an appearance image would have replaced `clearImage` / `fieldBackgroundImage` set on
    the bar from the second update on. No test covers this Android path. Left as is: in the one update that takes the
    bar's own image away, the appearance's image is cleared too and comes back with the next update.
  - Checked after the push: none of the 178 rows of the three types is open in either table; no
    `CYL_SEARCH_BAR_OPTION_KEYS` name is also a React Native native prop; the default appearance rows lost a wrong
    "Android only" note (it is merged in Dart and TypeScript, so iOS gets the keys it reads).
  - CI: the runs were still queued during a GitHub Actions incident (`0fj57jwq889s`).
  - Tests: Flutter 55 / 55, `flutter analyze` 13 deprecation notes; `yarn tsc` clean, Jest 34 / 34; both packages'
    `compileDebugKotlin` passed (the generated React Native interface has the new commands); wrapper script tests and
    public API comments pass. A temporary Robolectric probe of the submit gate passed 2 / 2 (search bar and editing
    bar, keyboard search action; removed afterwards). Android core unit tests: 151 in one run, the 10 known
    `CYLSearchViewQMUIPortTest` failures (`Illegal connection pointer`), the other 141 pass, including the 3 new ones.
    ESLint on `src` with line endings ignored: 4 errors, on lines this work did not write.
  - Not run: no device or emulator. The new Android bridge code other than the submit gate (commands, state answer,
    appearance and search button parsing) has no runtime test. Neither package's iOS half was compiled; the React
    Native codegen spec gained 11 commands, 2 props and 2 events that `CylsearchBarView.mm` does not implement
    (handoff section 5). READMEs not updated.

## DONE (2026-12-09; TODO 2026-11-29, `feat/harmonyos-parity`, Windows session): the remaining Flutter and React Native rows

- Closed (2026-12-09, docs sweep): closed by the DONE entry of 2026-11-29 (`2282660`); both tables are at 100.
- Context: the entry above. The Flutter table is at 84 (71 open rows), React Native at 80 (89 open rows); the 71
  Flutter rows are also open in React Native. The Android table marks the open members DONE, so the work is mostly in
  the two packages. The Flutter `CYLSearchListView` is a Dart widget, not the core's list view.
- Requirements: fill the open rows, core first (a gap or a bug of the Android core is fixed there, with a test, before
  a package uses it); no Swift or Objective-C from a Windows session; add each new member without an iOS half to the
  Mac handoff document and to `ANDROID_ONLY` of the generators where the text search cannot tell. When a table reaches
  100, make its reverse table (the package's public API against iOS).
- Prompt (verbatim): "继续按核心层优先补齐剩下的接口" followed by the pasted list "TODO (13 points): 按核心层优先补齐剩下的接口（Flutter
  71 行，React Native 89 行）；某张表到 100 分后做它的反向对齐表。" and five lines for other work (the iOS halves on a Mac, device
  checks, running `actionlint`, the 10 `CYLSearchViewQMUIPortTest` failures, the READMEs).
- Prompt (English): "Continue filling the remaining interfaces, core first." The request names the interfaces only, so
  the five other pasted lines are not part of this task.
- Acceptance 100: no open row in either table (a counterpart that exists, or an `N/A` reason that holds on that
  platform); Dart and TypeScript tests, `tsc` and both packages' Android compiles pass; new members that send values or
  calls to Android have a test; the handoff document lists them; the reverse table of each table that reaches 100
  exists; pushed. 60: 60 percent of each table's open rows (Flutter 43, React Native 54), with the same checks.
- Status: PARTLY (2026-11-29). Acceptance 60 is met; 100 is not: 7 rows are open in each table.
  - Tables: Flutter 98 (373 counterpart, 82 N/A, 7 open, from 71); React Native 98 (370, 85, 7 open, from 89). The 7 are
    the same in both: the `CYLSearchSuggestionCache` protocol, `CYLSearchView.suggestionCache` (an app's own store),
    `CYLSearchResources` and its 4 methods. They need a store the native side can call back into, and a package-wide
    channel (Flutter) and TurboModule (React Native). No table reached 100, so no reverse table was made.
  - Commits `1098ee3`, `4b87a38`, `2282660`, pushed.
  - Checks on `2282660`: Flutter tests 66/66; `flutter analyze` 15 issues, all deprecation notices; Jest 43/43 and
    `tsc` clean; ESLint's 4 errors are on lines this work did not write; core `CYLSearchViewSettingsTest` 9/9; the full
    core run has 160 tests and fails only the 10 known `CYLSearchViewQMUIPortTest` ones; both packages' Android Kotlin
    compiled from these sources; both tables pass `--check`.
  - A review after `4b87a38` found two preset bugs, fixed in `2282660`: the Flutter bridge put the magnifier back over a
    preset, and React Native lost `searchBarStyle` and `fieldShadowOpacity` when a preset was taken back. Taking a preset
    back now restores the saved values (core `saveFieldLook`, with a test); before, it applied the plain preset.
  - Not verified: no device or emulator run. The two bridges' Kotlin (the preset apply order and its fix, the commands
    and events, the tag corner radius) is compiled only, with no test. Robolectric reports no font weight, so a text
    attribute's `weight` needs a device. Nothing was built for iOS: the iOS bridges lack the new members, and React
    Native's iOS views do not implement the new commands.
  - `docs/ios-api-alignment.md` (Android core to iOS) was not regenerated: it is far behind the sources. It would list
    this work's new Android members without an iOS counterpart, among others (`CYLSearchViewSettings`, and the earlier
    `setSearchButtonLook` and `submitFromKeyboard`).
  - Rule disagreement: `core` says the core owns the content below the search bar; `contentView` (both packages) and
    React Native's `launchView` are views of the app drawn by the package over the native page, as Flutter's list and
    launch view already were.

## DONE (2026-11-29): the last seven wrapper rows (suggestion cache and CYLSearchResources)

- Context: the entry above. Both parity tables are at 98 with the same 7 open rows: the `CYLSearchSuggestionCache`
  protocol, `CYLSearchView.suggestionCache` (an app's own store), `CYLSearchResources` and its 4 methods. The Android
  core has no public counterpart of `CYLSearchResources.suggestionCache(policy:name:)`.
- Requirements: core first (the public built-in store and anything else the packages need, with tests). The native
  `cachedQueries()` is synchronous and Dart and JavaScript cannot answer it, so an app's store is mirrored on the native
  side. Package-level calls use a plugin channel (Flutter) and a TurboModule (React Native); without a native half (iOS)
  they must not crash. No Swift or Objective-C from a Windows session; new members go to `ANDROID_ONLY` and the Mac
  handoff document. When a table reaches 100, make its reverse table (the package's public API against the iOS core).
- Prompt (verbatim): "继续按核心层优先补齐剩下的接口"
- Prompt (English): "Continue filling the remaining interfaces, core first."
- Acceptance 100: no open row in either table, each with a working counterpart or an `N/A` reason that holds; core,
  Dart and TypeScript tests, `tsc` and both packages' Android compiles pass; the reverse table of each table that reaches
  100 exists; pushed. 60: 5 of the 7 rows in each table, with the same checks.
- Status: DONE (2026-11-29, Windows). Commits `1acc572` (core) and `129c0b6` (wrappers, tables). Both forward tables
  have no open row (100; many rows say `[Android only]`, and nothing was built for iOS).
- Evidence, run on Windows: the three core test classes of the new members 22/22; the whole `:cylsearch` unit tests 165
  run, the same 10 `CYLSearchViewQMUIPortTest` failures as before; `flutter test` 70 passed, `flutter analyze` 16
  infos, all `material.dart` deprecations; Jest 46 passed, `tsc` clean; `compileDebugKotlin` of both packages
  (forced rerun) passed; the React Native example's `:app:assembleDebug` (x86_64) passed with 211 tasks executed, so
  the new TurboModule's codegen C++ built; the table scripts' tests 5 passed; all 9 checks of PR #11 passed at `129c0b6`.
- The React Native build needed what the 2026-11-26 one needed: a short worktree (`ninja` stops at Windows' 260
  characters under this long checkout path) with `vendor/CYLTabBarController` at the pin. The git-ignored `vendor/` of the
  main checkout is still at `08343e9f`, not `af56db22`; building there fails in `react-native-cyltabbar`.
- Reverse tables (new generator `scripts/wrapper-reverse-alignment.py`): Flutter 75 (102 `TODO` of 409 rows), React
  Native 75 (95 of 382). Their rows come from the forward tables and nobody has checked them by hand; many React Native
  rows have no doc comment.
- Not run: no device or emulator run of the new calls; the bridge Kotlin has no unit tests of its own; no iOS (Mac
  handoff, section 7).

## DONE (2026-12-09, superseded; TODO 2026-11-29): repin CYLTabBarController `e7bb672`; badges only through CYLBadge

- Closed (2026-12-09, docs sweep): the pin was replaced by the master pins; badges go through CYLBadge. Carried forward: the React Native centre tab title stays black (owner); CYLTableViewPlaceHolder draws its own `badgeLabel` (its repository).
- Context: `feat/harmonyos-parity` (PR #11). The iOS search bar item badge is laid out by hand
  (`Sources/CYLSearchBar/CYLSearchBarView.swift`, `layOutItemBadge`, on `CYLTagButton.badgeLabel`). Other platforms draw
  badges too. Pins today: CYLTabBarController and CYLAnimatedItem `08343e9f` (iOS Podfiles), `cyl.tabbar.commit`
  `af56db22` (`android/merged/gradle.properties`), plus pubspec, mini program and HarmonyOS manifests. Another session
  also pushes to this branch: fetch and rebase before every push, never force.
- Requirements:
  - Repin CYLTabBarController to `e7bb672ede94742794ad52b208f812d6befbbb7f` on `feat/harmonyos-parity`.
  - Badges only through the new CYLBadge API: no self-drawn dot or number views or layers, no image snapshots, no system
    `badgeValue` styling, no third-party badge library, no copied badge source. Remove the old implementations.
  - A badge effect CYLBadge cannot do is recorded as a gap and reported, not worked around.
- Prompt (verbatim): "repin badge", then "现在改", then "确认：在 feat/harmonyos-parity 分支上 repin CYLTabBarController 到
  e7bb672ede94742794ad52b208f812d6befbbb7f，角标只能用 CYLBadge 的新 API 实现。"
- Prompt (English): "repin badge"; "change it now"; "Confirmed: on branch feat/harmonyos-parity, repin CYLTabBarController
  to e7bb672ede94742794ad52b208f812d6befbbb7f; badges may only be implemented with CYLBadge's new API."
- Acceptance: 60 = every iOS pin moved, the iOS core badge goes through CYLBadge only, the example builds and the unit
  tests pass. 100 = also every other platform's badge through CYLBadge with its pins moved, gaps documented,
  labeled screenshots, CI green.
- Status: started.
- Split between sessions (added by the Windows session `github-7c`, whose user prompt was "repin cylbadge"): to avoid
  doing the same work twice, the Windows session takes Android, HarmonyOS, the mini program, Flutter and React Native
  (their pins, manifests and badge code), and leaves `Sources/`, every Podfile and `Podfile.lock` to the session that
  wrote this entry. The rules put iOS on a Mac. Say so here if it should be split differently. CYLBadge's HarmonyOS,
  Android and mini program units may be pinned on their own (`cylbadge` with `cylutils`), which need not move
  `cylanimateditem` or `cyltabbar`; this is being checked.
- Windows blockers (2026-11-29, read from the sources, nothing built yet): (1) on Android, `cylbadge` and `cylutils`
  cannot be pinned alone: the `cyltabbar` of the old pin `af56db22` has its own `com.cyl.tabbar.CYLBadge` classes, so
  `cyltabbar` and `cylanimateditem` move too. (2) The newer engine declares `badgeValue`, which hides the one of
  ClassifyMenu `c0b183de`'s `CYLTagButton`, so the ClassifyMenu pin moves as well. (3) The search bar item badges of
  Android, HarmonyOS and the mini program are drawn by ClassifyMenu's `CYLTagButton`, so "badges only through CYLBadge"
  is a change of that sub-repository first. The Windows pins move when ClassifyMenu has pushed that commit. iOS has the
  same name clash by the sources (`CYLTagButton.swift` declares `open var badgeValue` at `c0b183de` and at `e3ad92d4`).
- Correction and recheck (Windows, 2026-11-29 evening, ClassifyMenu `f9e6c9fd`, read from the sources): `cylbadge` can
  not be pinned alone on Android also because one commit checks out the whole CYLTabBarController. At `e3ad92d4`, Android
  `CYLTagButton` renames its property to `tagBadgeValue` (`9b62c229`), which ends blocker (2) on Android, but it still
  draws its own `badgeLabel` with a `GradientDrawable`, so blocker (3) stands. `f9e6c9fd` adds only the task entry of
  ClassifyMenu's Mac session; no CYLBadge code is pushed yet. That entry leaves ClassifyMenu's vendored `harmony/`
  modules to the Windows session. No Windows pin has moved.
- Later on 2026-11-30: that is no longer so. Other sessions moved the Windows pins; the current ones are listed in
  [dependencies](instructions/dependencies.md).
- iOS result (2026-11-29, Mac session): score 60 / 100.
  - Pins: CYLTabBarController, CYLAnimatedItem, CYLBadge, CYLUtils `e7bb672`; CollectionViewClassifyMenu `f85cf7d9`;
    CYLTableViewPlaceHolder `6ae1c6e` (`f4cf978` does not compile with the new base class). CYLDeallocBlockExecutor
    stays at `eab21d10`: the proposed `4276a6d` has no `appDidBecomeActiveOnScreen`, which the core uses.
  - The search bar item badge uses only the tag's `badgeValue` / `badgeAttributes` and `cyl_badgeMargin`;
    `layOutItemBadge` is removed. The podspec depends on CYLBadge. Renames followed:
    `cylAnimatedItemCornerRadiusCapsule`, `cylHeader`, `cylReloadData`.
  - Evidence: `scripts/unit-tests.sh` on "iPhone 18 Pro (CYLSearch iOS TODOs)", iOS 27.2: 156 tests, 0 failures.
    `check-public-api-comments.sh`, `check-screenshot-labels.sh` and `shellcheck scripts/pod-lint.sh` pass.
  - Not verified: the badge on screen (no screenshot; the old code kept it inside the item, CYLBadge places it itself),
    `pod lib lint`, CI, and the Flutter and React Native iOS examples (Podfiles moved, `pod install` not run, their
    lockfiles unchanged).
  - One edit in the Windows session's files: `cyl.tabbar.ios.commit` in `android/merged/gradle.properties` (an iOS-only
    key the React Native iOS checkout reads).
- TODO, CYLBadge gaps (published API kept, no workaround): `badgeSize` has no effect; of `badgeContentInsets` only
  `left + right` is used; of the badge text attributes only font and foreground color. Behavior change: VoiceOver reads
  CYLBadge's description ("5 new messages") instead of "5".
- TODO, sub-repository: CYLTableViewPlaceHolder `6ae1c6e` still draws its own `CYLPlaceholderView.badgeLabel`; fix it
  there first, then pin.
- Fix after `5ab0a6f` (that docs commit carries the feature subject by mistake; it changes only this file): the item
  clips its content, and CYLBadge's badge left it (badge x 18.5 to 37.5 in a 32 pt item, y -1.5), so it was cut. A
  plain icon item now reserves the badge's overhang on both sides, and the badge center is 2 pt lower
  (`centerOffset`). New assertion: the badge lies inside the item. 156 tests, 0 failures, same simulator. Only the "3"
  badge on an icon item is asserted; taller fonts, text items and the look on screen are not checked.
- For the Windows session: `CrossPlatform/flutter_cylsearch/example/ios/Podfile` now pins `e7bb672`, while
  `example/pubspec.yaml` (`flutter_cyltabbar`) still refs `08343e9f`. The core needs the new CYLAnimatedItem and
  CYLBadge, so the Flutter iOS example is not expected to build until that ref moves. Its `Podfile.lock` and React
  Native's are stale, so "every iOS pin moved" is not met for Flutter.
- TODO: Android, HarmonyOS, mini program, Flutter, React Native (Windows session); pin notes in
  `docs/instructions/dependencies.md`; labeled screenshots.
- Continued (2026-11-30, Mac session). Prompt (verbatim): "继续repin cylbadge". Prompt (English): "Continue the CYLBadge
  repin." Start state: PR #11 at `b32d7ec`, only `pod lib lint` fails; an uncommitted `scripts/pod-lint.sh` change
  aimed at it is in the worktree. Status: TODO.
- `pod lib lint` fixed (2026-11-30): `5ab0a6f` listed CYLBadge and CYLUtils in `scripts/pod-lint.sh`, so their
  podspecs came from three checkouts of CYLTabBarController; the CYLAnimatedItem checkout alone provides all of them.
  `sh scripts/pod-lint.sh` passes validation locally (macOS 27, Xcode 27.2; script as changed here, core sources of
  `6fb4048`) and `shellcheck` is clean. CI (macOS 26) is not checked yet.
- Continued (2026-11-30, Windows session `windows/CYLSearchBarView`). Prompt (verbatim): "继续repin cylbadge todo 工作。"
  Prompt (English): "Continue the repin cylbadge TODO work." Pins checked: CollectionViewClassifyMenu `f85cf7d9` (the
  iOS pin) still pins CYLTabBarController `1cbb260a` for Android and has no HarmonyOS `cylbadge`, so the Windows
  platforms take `fd5b804a` (e7bb672e on Android, `harmony/` and the mini program, with the mini program rename fix).
  iOS has to move to the same SHA (Mac session). Status: TODO, pins in progress.
- Compile check of the default-look commits before the repin (`cf485ea`, old pins): Android
  `:cylsearch:compileDebugUnitTestKotlin :app:compileDebugKotlin` and HarmonyOS `entry@emulator assembleHap` both
  succeed.
- Windows result (2026-11-30): pins moved as listed in `docs/instructions/dependencies.md`. Checked: Android
  `:cylsearch:compileDebugUnitTestKotlin :app:compileDebugKotlin` succeeds (PlaceHolder taken from a local export of
  `6ae1c6e` with `-Pcyl.placeholder.dir`: the online partial-clone checkout stalled past the build's 10 minute limit,
  so the default checkout of that pin is not verified); HarmonyOS `entry@emulator assembleHap` succeeds; mini program
  tests 183/183 after `npm run sync-example`; `flutter analyze` of the example shows deprecation infos only. Not
  checked: the React Native and Flutter Android host builds, unit test runs, screenshots, CI.
- Badges, NOT yet through CYLBadge (search bar items, drawn by CollectionViewClassifyMenu's `CYLTagButton` on Android,
  HarmonyOS and the mini program). Android gap at `fd5b804a`: the tag's `onLayout` never places the inherited
  `badgeAnchorView` and the tag clips to its outline, so the item keeps `tagBadgeValue` (the tag's own badge). The fix
  belongs in CollectionViewClassifyMenu first. The sessions asked (macOS ClassifyMenu, and the one that held the
  Windows ClassifyMenu work) say they are not doing it and have no branch for it. Status: TODO, Windows score 50/100.
- Badge gaps by file: Android `CYLSearchBarView.kt` (`tagBadgeValue`, `layOutItemBadge` on `badgeLabel`) and the
  example's `CYLBadgeDrawable` "hot" image badge (`CYLSearchDiscoverFragment.kt`); HarmonyOS: `button.badgeValue` in
  `CYLSearchBarView.ets` reaches ClassifyMenu's `tagviews/CYLTagButton.ets` (`badgeLabel`, its own drawing); mini
  program: `badgeValue` of `cyl-tag-button`, drawn as `<text class="cyl-badge">` in its wxml. Owner's decision to
  accept CYLBadge's behaviour on every platform: recorded in CYLTableViewPlaceHolder `722bd536` (its task log).
- Follow-up (2026-11-30): `sync-sub-repositories.sh` now copies `cylbadge` and `cylutils` too (run to a scratch folder:
  same 11 modules as the Python script).

- iOS (Mac session): move the CollectionViewClassifyMenu pin from `f85cf7d9` to `fd5b804a` so every platform pins one
  commit (message sent; not confirmed).

- Continued (2026-11-30, Windows session). Prompt (verbatim): "检查本地uncommitted code ，结合上下文继续完成，并整合进正在完成的任务中 提交到本分支。"
  Prompt (English): "Check the local uncommitted code, finish it in light of the context, fold it into the task in progress and
  commit it to this branch." Result: committed `CrossPlatform/flutter_cylsearch/example/pubspec.lock` (the lock of the
  `flutter_cyltabbar` ref `e7bb672e` already in `pubspec.yaml`, written by `flutter pub get`; the committed lock still
  named `9c8cf475`) and the three missing page styles of the mini program example (`pages/materialMenu`,
  `pages/reproduction`, `pages/searchBar`: a file-name comment only, like a WeChat DevTools placeholder). Mini program
  tests 183/183 with these files present. Left alone: the old lock change in the detached worktree `C:/w/cvcm-repin`
  (it names `09bde3ca`, superseded). Still TODO: React Native and Flutter Android host compiles (the build lock was held
  by another session and 1.3 GB of memory was free).

- Follow-up (2026-11-30): CYLTableViewPlaceHolder moves to `a96b71e7` on Android and HarmonyOS (its session reported
  the HarmonyOS build and host tests passing; its Android library code equals `6ae1c6e`). Checked here at that pin:
  Android `:cylsearch:compileDebugUnitTestKotlin :app:compileDebugKotlin` (default `.cyl-deps` folder, filled from a
  local clone, no `-Pcyl.placeholder.dir`); HarmonyOS `entry@emulator assembleHap`; React Native Android host
  `:app:compileDebugKotlin` and `:app:checkDebugDuplicateClasses --rerun`; Flutter Android host the same two tasks.
  All succeed, which closes the two host compiles left open above. Still not checked: a first online checkout of the
  pins on a clean machine, unit test runs, screenshots, CI.

- Handover (2026-11-30, Windows session). Prompt (verbatim): "通知对应session修复一件事： 搜索栏条目的角标仍由 ClassifyMenu 的
  CYLTagButton 自己绘制，还没走 CYLBadge。要不要由我这个会话去改那个仓库？我建议由我做，在单独的工作目录里从 fd5b804a
  开始，先改 Android。我问过的会话都没在做。" Prompt (English): "Notify the corresponding session to fix one thing: search bar
  item badges are still drawn by ClassifyMenu's `CYLTagButton`, not through CYLBadge. (The quoted question and
  suggestion of this session follow: do it in a separate worktree from `fd5b804a`, Android first; the sessions asked
  were not doing it.)" Reading: the ClassifyMenu session takes the fix; this session does not edit that repository.
  Sent to `windows/CollectionViewClassifyMenu`. Acceptance of the handover: 100 = Android, HarmonyOS and mini program
  tag badges drawn through CYLBadge and pushed, with the commit to pin; 60 = Android done and the other gaps named.
  After that this repository moves the pin and goes back from `tagBadgeValue` to the CYLBadge badge. Status: TODO.

- Continued (2026-11-30, Windows session). Prompt (verbatim): "继续完成todo TODO (35 points): 各端搜索栏角标改走 CYLBadge（先改
  ClassifyMenu，等你确认），包括 Android 示例的 “hot” 图片角标。 TODO (5 points): 小程序的 PlaceHolder 版本（等对方完成迁移）；iOS 的
  ClassifyMenu 版本同步到 fd5b804a（Mac 端是否处理未确认）。 TODO (5 points): 带标注的截图，包括默认搜索栏与参考图的对比。 TODO (5
  points): CI 结果，以及在干净环境里首次在线下载依赖的验证。" Prompt (English): "Continue the TODOs: (35) search bar item badges
  through CYLBadge on every platform, including the Android example's 'hot' image badge; (5) the mini program
  PlaceHolder pin and the iOS ClassifyMenu pin; (5) labelled screenshots, with the default search bar against the
  reference image; (5) CI results and a first online dependency download in a clean environment." Status: TODO, in
  progress.
- Results of that continuation (2026-11-30, Windows session):
  - First online download, fixed. A full checkout of the pins is large (at the pinned commits: CYLTableViewPlaceHolder
    590 MB with 542 MB of docs, CYLTabBarController 371 MB), and one had passed the build's 10 minute limit.
    `android/merged/settings.gradle.kts` now checks out only the Android folders (`4b61664`). From a clean local clone
    with no `.cyl-deps`, `:app:assembleDebug` succeeds in 3 min 7 s, downloads included; the three folders take 33, 23
    and 15 MB.
  - Screenshot (Android emulator API 37 `CYL_Second_API_37` 1080x2400, Windows 11 Pro 10.0.22631, AGP 9.2.1, compileSdk 35, 2026-11-30 11:48 NZDT, commit 4b61664, pins e7bb672e / fd5b804a / a96b71e7): ![default search bar on every tab root](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261130-default-search-bar-at-4b61664.png)
    Compared by eye with the Discover panel of the reference image (`assets/android-emulator-api37-20261126-native-light-first-level-at-ea757a4.png`):
    the same capsule, placeholder, camera, divider and one icon button. Not compared pixel by pixel; light mode only;
    HarmonyOS, mini program, Flutter and React Native have no screenshot.
  - CI on pull request 11 (head `2ab18b6` when read): `labels` and `tables` pass; the iOS workflow was pending, and
    its three runs before that one were cancelled (the workflow keeps one pending run; each push replaces it).
  - iOS CollectionViewClassifyMenu pin: moved to `fd5b804a` by the Mac session (its entry in this file). iOS has
    CYLTableViewPlaceHolder `6ae1c6e`; Android and HarmonyOS have `a96b71e7`. The mini program stays on `f4cf978`.
  - Badges through CYLBadge: blocked. The CollectionViewClassifyMenu session has not started; it is asking its owner,
    and a new base there should be the merged commit its macOS session is preparing.
    Later report from the macOS CollectionViewClassifyMenu session: its open pull requests are merged into
    `feat/harmony` at `28e2df97` (includes `fd5b804a`; its pull request 38 removes the duplicate tag containers, so
    check imports when the pin moves; badges not reworked). Not verified here; the pin stays at `fd5b804a`.


- Continued again (2026-11-30, Windows session). Prompt (verbatim): "fix todo TODO (35 points): 各端搜索栏角标改走 CYLBadge，包括 “hot” 图片角标（等 ClassifyMenu 的改动）。 TODO (5 points): ClassifyMenu 版本移到包含角标改造的提交；统一各端 PlaceHolder 版本。 TODO (5 points): HarmonyOS、小程序、Flutter、React Native 的截图。 TODO (5 points): 最新提交 a460733 的 iOS CI 结果。"
  Prompt (English): "Fix the TODOs. (35 points) The search bar badges of every platform go through CYLBadge, the 'hot' image
  badge included (waiting for the ClassifyMenu change). (5) Move the ClassifyMenu pin to the commit with the badge
  rework; one CYLTableViewPlaceHolder version on every platform. (5) Screenshots on HarmonyOS, the mini program,
  Flutter and React Native. (5) The iOS CI result of the latest commit a460733." Status: TODO, started. The work
  outside this repository needs the owner's path authorization first (docs/instructions/file-scope.md); asked.
  - Owner (2026-11-30, asked in the session): the outside paths are authorized for this task. The CYLTagButton badge
    rework: this session was chosen here, but the owner then told the windows/CollectionViewClassifyMenu session to
    keep it (its report); this session made no change in that repository and will move the pins to its pushed commit.
  - HarmonyOS screenshot (HarmonyOS 6.0.1 API 21 emulator Mate 70 Pro x86_64, DevEco Studio 6.0.1, Windows 11 Pro 10.0.22631, 2026-11-30 12:37 NZDT, commit 81df787, pins e7bb672e / fd5b804a / a96b71e7): ![default search bar on the five HarmonyOS tabs](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos601-mate70pro-20261130-default-search-bar-at-81df787.png)
    Not compared pixel by pixel; light mode only.
  - CYLTableViewPlaceHolder: iOS moved to `a96b71e7` by the Mac session (`8481586`, its report), so iOS, Android and
    HarmonyOS now match. TODO: the mini program stays on `f4cf978` (a search of its sources at `085fef00` found no
    CYLBadge use, so it still waits for that migration).
  - iOS CI of `a460733` (run 46321518148, read 2026-11-30 12:45 NZDT): shellcheck, public API comments, example build
    and analyze and unit tests passed; example screenshots and `pod lib lint` still queued, so no final result. The
    run of the newer `03bcdb1` was pending.
  - TODO, mini program screenshot: the repository script `scripts/devtools-screenshots.js` did not launch DevTools here;
    over an automation port it saved its first step, then failed (`#reproduction` not found). Later `cli.bat auto` calls
    failed with `ETIMEDOUT` while fetching AppID permissions. Those DevTools calls ran while another session held the
    machine's build lock for a DevTools run (this session did not check the lock first); that session was told.
  - TODO, Flutter and React Native screenshots: not started, the build lock is held. With them, check the React Native
    Android `fieldShadowOpacity` default of `1e21aaf` (the Mac session did not type check or build it).

- Continued (2026-11-30, Windows session). Prompt (verbatim): "完成本pr合并master评分标准中的missing point为合并到master做准备"
  Prompt (English): "Complete the missing points of this pull request's scoring rubric for merging into master, to prepare
  the merge into master." Status: TODO, started. The assessment with that rubric ("advisor assessment of readiness to
  merge" in this file) was not found on any remote branch (read at 154c449); asked the macOS session for it. Merging
  into master is not part of this task.
  - The macOS session then said it is writing the assessment (planned: docs/merge-readiness-feat-harmonyos-parity.md,
    not pushed yet) and takes the iOS gaps; Android, HarmonyOS, the mini program and Flutter / React Native Android are
    this session's. It asked not to move pins until the document names the CollectionViewClassifyMenu / CYLTabBarController
    pair (both branches moved).
  - Flutter screenshot (Flutter 3.50.0 on Android emulator API 37 `CYL_Second_API_37` 1080x2400, Windows 11 Pro 10.0.22631, 2026-11-30 12:51 NZDT, commit 0c3221c, pins e7bb672e / fd5b804a / a96b71e7): ![Flutter Android default search bar on the five tabs](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-android-api37-20261130-default-search-bar-at-0c3221c.png)
  - React Native: `tsc` passes and tests 46/46 with `1e21aaf`. Fixed here: the Android prop `fieldShadowOpacity` now
    declares the same default (`defaultDouble = 0.06`); without it a removed prop would arrive as 0 (read from the
    annotation, not reproduced). The release APK does not build from the repository path (native file names over 260
    characters); built x86_64 from a copy under `C:\w`.
  - React Native screenshot (React Native 0.88.0 on Android emulator API 37 `CYL_Second_API_37`, Windows 11 Pro 10.0.22631, 2026-11-30 13:03 NZDT, commit 0c3221c plus the shadow fix, pins e7bb672e / fd5b804a / a96b71e7): ![React Native Android default search bar on the five tabs](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/react-native-android-api37-20261130-default-search-bar-at-0c3221c.png)
  - TODO, seen in those React Native screens: the center tab's title stays black while the other unselected titles are
    gray. `example/src/App.tsx` passes `titleColor: palette.text` to the plus button. It is an example-layer change, so
    the owner is asked first (docs/instructions/core.md).
  - Mini program screenshot (WeChat DevTools simulator iPhone 12/13 (Pro) 390x844, base library 3.6.6, Windows 11 Pro 10.0.22631, 2026-11-30 13:06 NZDT, commit f57acf2, pins e7bb672e / fd5b804a / f4cf978): ![mini program default search bar on the five tabs](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/miniprogram-devtools-iphone12-20261130-default-search-bar-at-f57acf2.png)
    Taken with a temporary script over `cli.bat auto`. This replaces the mini program screenshot TODO above. TODO:
    `scripts/devtools-screenshots.js` still stops after its first step (`#reproduction` not found).

## DONE (2026-12-09, superseded; TODO 2026-11-30): the Windows rows of the merge assessment, fifth round, with the example look ports

- Closed (2026-12-09, docs sweep): pull request 11 is merged (`78496f2b`) and B4 to B6 are met. Carried forward: no image badge on Android (CYLBadge).
- Context: `feat/harmonyos-parity` (PR #11), [merge assessment](merge-readiness-feat-harmonyos-parity.md) at 69 / 100.
- Prompt (verbatim): "继续完成本pr合并master评分标准中的missing point为合并到master做准备"
- Prompt (English): "Continue with the missing points of this PR's merge-to-master score, to prepare the merge."
- Owner's answers (this round only): CollectionViewClassifyMenu and CYLTabBarController may be read (files, GitHub
  commits and CI), not changed; the build, emulator and DevTools paths outside the project are granted as before; port
  rules 11-13 of [example-demos](instructions/example-demos.md) in this round, with the light and dark mapping the
  macOS session chose; keep the tab bar pin (the HarmonyOS icon tint fix waits for the target pin).
- Requirements: B4-B6 (18 points, the open Windows rows) if the target pin pair exists. In the Android, HarmonyOS,
  mini program, Flutter and React Native Android examples: Liquid Glass first for the tab bar and every tag list, one
  switch that makes both flat and is kept, and the `#00033F` / `#00FFBC` gradient behind the tab pages, from the cores'
  own style parameters. A missing core capability goes into the core first.
- Acceptance 100: B4-B6 done, or their blocker checked and recorded with commits and run IDs; rules 11-13 work on all
  five platforms, with unit tests passing and a labeled screenshot of both looks on each. Acceptance 60: the blocker
  recorded, and rules 11-13 built and seen on Android, HarmonyOS and the mini program.
- Added in the same round: [example-demos](instructions/example-demos.md) rule 14 (two waves), announced by the macOS
  session after the work began; the owner chose to port it in this round too, on all five platforms.
- B4-B6 checked 2026-11-30, no target pin pair yet, so no pin was moved:
  - CollectionViewClassifyMenu `feat/harmony`: at `78af48b8` the Localization (46382949288) and Mini Program
    (46382949166) runs passed and the iOS run 46382949243 was later cancelled; at the newer head `805e5021` the iOS run
    46388541225 was pending. The last green iOS run found was 46364266400 on `f8bf9cc0`.
  - `f8bf9cc0` and `78af48b8` bundle the tab bar `8ef055f0`, 24 commits after `a2bb8681`. At `78af48b8`, a search for
    the own-badge drawing names in the `CYLTag` and `CYLTagButton` sources (Swift, Kotlin, ArkTS, mini program) found
    none.
  - B4: at CYLTabBarController `e4647950` the Android `CYLBadge` sources read have no image badge path.
    CollectionViewClassifyMenu `612249f1` removed its badge image API (a breaking change), which conflicts with step 1
    of the merge assessment (an image badge in `CYLBadge` on Android). The owner has to decide.
- Status: started.

## DONE (2026-12-09, superseded; TODO 2026-11-30): the Windows rows of the merge assessment, fourth round

- Closed (2026-12-09, docs sweep): pull request 11 is merged (`78496f2b`). Carried forward (CYLTableViewPlaceHolder): the placeholder icon colors differ by platform; the HarmonyOS empty-cache icon is static.
- Context: `feat/harmonyos-parity` (PR #11), [merge assessment](merge-readiness-feat-harmonyos-parity.md) at 61 / 100.
- Prompt (verbatim): "继续完成本pr合并master评分标准中的missing point为合并到master做准备"
- Prompt (English): "Continue with the missing points of this PR's merge-to-master score, to prepare the merge."
- Owner's answers (this round only): CollectionViewClassifyMenu and CYLTableViewPlaceHolder may be read (files, GitHub
  commits and CI), not changed; the build, emulator and DevTools paths outside the project are granted as before. For
  row B4: keep waiting for an image badge in CYLBadge Android (a picture drawn as a tag icon is not accepted). For row
  P2: repin Android and HarmonyOS now to the iOS commit `3c196dd9`, although the two ports' default icon color is not
  changed there yet; record the color difference as open.
- Rows: P2 (repin, tests, screenshots); B4-B6 when the target exists.
- Acceptance 100: Android and HarmonyOS pin `3c196dd9`, their unit tests pass at it, light and dark screenshots show
  the empty placeholder on both, documents updated. Acceptance 60: both pins moved and both unit test sets pass.
- Status: P2 part done, 90 / 100 (2026-11-30). Not marked DONE: B4-B6 have no target yet.
  - Pins: Android and HarmonyOS now name CYLTableViewPlaceHolder `3c196dd9`, the iOS commit.
  - Android: unit tests at that pin, app 15 / 15 and `:cylsearch` 165 / 165, no failure or skip.
  - HarmonyOS: both HAPs build; on the Mate 70 Pro emulator, `Tests run: 57, Failure: 0, Error: 0, Pass: 57`. The HAP's `CYLPlaceholderEmpty.json` has the same SHA-256 as the synced library's. The dependency sync used `CYL_PLACEHOLDER_DIR` = `android/merged/.cyl-deps/CYLTableViewPlaceHolder` (at `3c196dd9`), because the script's own fetch of that repository stalled.
  - [android-placeholder-pin](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261130-placeholder-pin-3c196dd9.png): Android emulator, Android 17 (API 37), Gradle 9.4.1, compileSdk 35, Windows 11, commit d8d0081 plus the pin, CYLTableViewPlaceHolder 3c196dd9, light and dark, 2026-11-30 NZDT. The cactus animation is dark in light mode and white in dark mode.
  - [harmonyos-placeholder-pin](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-emulator-20261130-placeholder-pin-3c196dd9.png): HarmonyOS emulator Mate 70 Pro, HarmonyOS 6.0.0.112, DevEco Studio 6.0.1, Windows 11, commit 0eb83b6 plus the pin, CYLTableViewPlaceHolder 3c196dd9, light and dark, 2026-11-30 NZDT.
- TODO (open): the default color of static template icons. iOS `3c196dd9` uses the label color; Android `CYLPlaceholderView.kt:450` is `defaultIconColor = ACCENT` and HarmonyOS `CYLPlaceholderView.ets:173` is `defaultIconColor = CYLPlaceholderAccentColor` (`#007AFF`). Code only: neither screenshot shows it. The change belongs to CYLTableViewPlaceHolder.
- TODO (open): for an empty cache HarmonyOS draws the library's static, untinted `Empty` icon (sampled `#8EA1B0`) where Android plays the cactus animation. `CYLPlaceholderScenario.ets` gives `NoContent` as `iconComponent('empty', ...)` at both pins, so this is older than the repin. The new one-color `CYLPlaceholderEmpty.json` was therefore not seen drawn on HarmonyOS.
- TODO (open): B4-B6. CollectionViewClassifyMenu `411a343b` (branch feat/harmony) bundles a tab bar with the needed CYLBadge change, but its iOS run 46354828450 was queued when read; the green run 46342954234 is on `c3cc304c`, which bundles an older one; its `badgeText` path waits for the macOS change and has no image badge. The owner chose on 2026-11-30 to wait for an image badge in CYLBadge Android.

## DONE (2026-12-09, superseded; TODO 2026-11-30): fix the CI errors and watch CI for an hour

- Closed (2026-12-09, docs sweep): pull request 11 is merged (`78496f2b`); CI on `master` is green.
- Context: `feat/harmonyos-parity` (PR #11). At the start, `Screenshot labels` failed twice on `cfe1ae8`
  (runs 46344023867 and 46344032049); its `iOS` run 46344031932 was pending.
- Prompts (verbatim): "修复ci错误" and "watch ci for 1hour and keep fix it"
- Prompt (English): "Fix the CI errors." and "Watch CI for one hour and keep fixing it."
- Requirements: fix what fails; watch from about 16:05 to 17:05 NZDT. The macOS session asked for `[skip ci]` pushes
  until its `iOS` run ends.
- Acceptance 100: every failure seen in the hour is fixed and CI shows it green on the newest commit. Acceptance 60:
  every failure is fixed, or handed to its owner with the log, and fixes are shown by the command CI runs.
- Status (2026-11-30, 17:05 NZDT): score 85: acceptance 60 met, 100 not.
  - One kind of failure: `Screenshot labels` on `cfe1ae8` (runs 46344023867, 46344032049), and the same in the files
    `243b22a` renamed: two image links without a date on their line. Fixed in `d19b6df`. Shown by the check script run
    locally over the whole pull request (ok, again at `764e21e`); the later green CI runs check only newer images, so
    they do not repeat it, and the two red runs on `cfe1ae8` stay.
  - `API alignment`: green on the newer commits; its steps also passed locally at `44faeae`.
  - Skip markers: this session's commits with one left the pull request with no checks. The macOS session added "Never
    skip CI" (`docs/instructions/git.md`, `01aca73`), followed from then on.
  - `iOS`: `46340308166` (`1913786`) success; no failed `iOS` run seen. At 17:05, `46346308901` (`01aca73`) still ran
    `Example screenshots` (its other jobs success), and `46348664295` (`764e21e`) waited; this entry's push replaces that
    waiting run. Cancelled runs were superseded.
- TODO: the `iOS` result of the newest commit (macOS and Windows sessions; this watch has ended).

## DONE (2026-12-09, superseded; TODO 2026-11-30): the Windows rows of the merge assessment, third round

- Closed (2026-12-09, docs sweep): pull request 11 is merged (`78496f2b`); B4 to B6 met on 2026-12-01.
- Context: `feat/harmonyos-parity` (PR #11), [merge assessment](merge-readiness-feat-harmonyos-parity.md) at 52 / 100.
- Prompt (verbatim): "继续完成本pr合并master评分标准中的missing point为合并到master做准备"
- Prompt (English): "Continue with the missing points of this PR's merge-to-master score, to prepare the merge."
- Owner's answers (this round only): CollectionViewClassifyMenu may be read (files, GitHub commits and CI); repin and
  remove the own badge drawing only if a commit meets the conditions; build and test paths outside the project granted
  as in the second round.
- Rows: B4-B6 when the target commit exists; D3: state the open items of the entries the second round's list shows
  with "None marked".
- Acceptance 100: B4-B6 proofs recorded and every listed entry names its open items or is closed with evidence.
  Acceptance 60: the D3 list is complete and the state of the target commit is recorded with run IDs.
- Status (2026-11-30): score 65: acceptance 60 met, 100 not (B4-B6).
  - ClassifyMenu: `630058d7` is still the head of `feat/harmony`, its `iOS` run 46335609147 still queued; no newer
    commit, so no repin and no code change.
  - D3: in the merge assessment every listed entry now says what it leaves open, written from the entry or from its
    `TODO` lines, as the entry records it (not checked against today's code). New evidence for two: the 57 / 57
    HarmonyOS run of `cd6d18c` includes the 10 `CYLSearchUI` tests (23 + 12 + 12 + 10).
  - No build, emulator or DevTools run in this round.
  - Image badge at `630058d7`: none drawn through CYLBadge (merge assessment, "B4-B6, third round").
  - Rules: `behavioral.md` and `git.md` were read again for this round only after `1b8690e` and `f9b0697`; both
    messages pass the checks.
- TODO: B4-B6, as in the second round.

## DONE (2026-12-09, superseded; TODO 2026-11-30): the Windows rows of the merge assessment, second round

- Closed (2026-12-09, docs sweep): pull request 11 is merged (`78496f2b`). The icon item continues in "the same search bar icon files on every platform".
- Context: `feat/harmonyos-parity` (PR #11), [merge assessment](merge-readiness-feat-harmonyos-parity.md) at 45 / 100.
- Prompt (verbatim): "继续完成本pr合并master评分标准中的missing point为合并到master做准备"
- Prompt (English): "Continue with the missing points of this PR's merge-to-master score, to prepare the merge."
- Owner's answers (this task only): build and test paths outside the project granted (HarmonyOS mirror, `C:\w\`,
  Android SDK, emulators and Gradle cache, DevEco Studio and its emulator, Flutter, WeChat DevTools, their output);
  CollectionViewClassifyMenu may be read (files, GitHub commits and CI); repin and remove this repository's own badge
  drawing only if it meets the assessment's conditions.
- Rows: V4 (Android, HarmonyOS and mini program unit tests at one commit), K3 Android part, D1 outside iOS, D3 (the
  Windows entries `DONE` with evidence or their open items listed), B4-B6 when the target commit exists. The score in
  the assessment is the Mac session's (step 14): this entry hands it the evidence.
- Acceptance 100: every one of these rows has its proof recorded. Acceptance 60: V4, K3 Android, D1 outside iOS and D3.
- Status (2026-11-30): score 70: acceptance 60 met (D3 as a list, for the Mac session to judge), 100 not (B4-B6).
  - V4, on Windows 11, code of `cd6d18c` (`65aa40d` plus the test fix; the commits between change documents only):
    - Android: `./gradlew testDebugUnitTest --continue` in `android/merged` at `65aa40d`: app 15 / 15; `:cylsearch`
      165 with 10 failures, all `CYLSearchViewQMUIPortTest`, "Illegal connection pointer". The same code passed in one
      rerun and failed in another. Cause: the process-wide history signal still called views left by earlier test
      classes, whose database belongs to an earlier Robolectric environment. Fixed in the test class (`cd6d18c`, no
      assertion or product code changed); then `:cylsearch:testDebugUnitTest --rerun` 165 / 165 four runs in a row.
    - The same command also runs the pinned CYLTabBarController module `:cyltabbar` (not this repository's code): 159
      tests, 2 failed (`CYLConfigurationThemesTest`, `CYLTabBarControllerTest`: configuration files not read in the
      exported checkout; cause not investigated further), 1 skipped. So the whole command does not exit 0.
    - HarmonyOS: `entry@ohosTest` (`buildMode=emulatorTest`), `aa test`, Mate 70 Pro emulator, API 21, x86_64, without
      Rive and PAG: 57 / 57. The build mirror matched the repository except `ICON-SOURCES`, lock files and scripts.
    - Mini program: `npm test` 186 / 186.
  - K3 Android: the React Native release APK of the launch screen task (`1879ef8`). D1 outside iOS: `master` has no file
    under `android/`, `harmonyos/` or `CrossPlatform/`, as `CHANGELOG.md` says.
  - D3: 9 entries headed `DONE`; the other open ones are listed in the merge assessment (`e4d4b6f`), as excerpts that
    were not verified again.
  - Resources: the macOS session's six search icon files are in the three cores (`3170a05`); resource check and mini
    program tests pass. The ports still draw their own magnifier and camera.
  - B4-B6 not done: the green ClassifyMenu run (`d2250cde`) is on a commit that does not meet the target; `630058d7`
    had its `iOS` run 46335609147 queued at the last check.
  - Rules: `docs/instructions/git.md` was read again only after four commits made after a context summary (`1879ef8`,
    `2ba48f4`, `fc621e4`, `0b66b6a`); their messages pass the checks.
- TODO: repin and remove the own badge drawing on Android, HarmonyOS and the mini program (B4-B6) once ClassifyMenu
  has a commit that meets the target with a green `iOS` run.
- TODO: use the iOS magnifier and camera files as the ports' default icons, with screenshots.

## TODO (2026-11-30): one launch screen with the 2016 image on every platform, never blank

- Sweep (2026-12-09): iOS and Flutter launch screens were seen (`49464b7`, `f209be5`). Left (this Mac): the React Native iOS launch screen on screen; Android dark mode and versions below 12.
- Context: `feat/harmonyos-parity` (PR #11). `1262f67` shows the `CYLTabBar` banner outside iOS, after a plain white
  Android system splash. Replaces the picture of the entry "the same launch screen as iOS".
- Prompt (verbatim): "启动图保持统一，不能是空白页，模仿cyltabbarcontroller项目中iOS某一个example中使用2016年那张图片局中显示"
- Prompt (English): "Keep the launch screens the same, none may be a blank page; imitate the one iOS example of the
  CYLTabBarController project that uses the picture from 2016, shown centered."
- Owner's answers: read CYLTabBarController (this task only, no change there) and copy the picture here; builds and
  emulators allowed again, one at a time, with the build lock; the picture is the 2016 portrait original filling the
  screen (centered, cropped to fill); this session changes the iOS launch screens too.
- Source: CYLTabBarController `6ab81f98` (2016-01-26), `Example/Images.xcassets/LaunchImage.launchimage/
  iPhone6-Plus-portrait@3x.png`, 1242 x 2208 (its widest portrait file; the project is the owner's, MIT).
- Requirements: byte-identical copies; iOS (this app, Flutter iOS, React Native iOS), Android, Flutter Android, React
  Native Android and HarmonyOS aspect fill, centered, on the whole screen; no blank launch page (the Android system
  splash cannot show a full-screen picture: it shows the picture's middle as its icon on the picture's orange); the
  mini program has no project setting for WeChat's loading page, so its example gets a launch page of its own.
- Acceptance 100: every platform changed, built where this machine can, a labeled screenshot of each launch screen;
  iOS sent to the macOS session to build. Acceptance 60: every platform changed and the Android, Flutter Android,
  React Native Android and HarmonyOS builds seen on screen with the picture.
- Status (2026-11-30): score 80: acceptance 60 met, 100 not (iOS is neither built nor seen).
  - Changed (`3df4baa`): one byte-identical copy of the picture (sha1 018b4565) in this app, the Flutter and React
    Native iOS examples, the three Android examples, the HarmonyOS example and the mini program example.
  - Found on the emulator and fixed (`1879ef8`): the Android 1 s started in `onCreate`, under the system splash, so the
    Flutter example never showed the picture; it now starts at the picture's first draw.
  - Built: Android native (`:app:assembleDebug`; `:cylsearch:testDebugUnitTest` 165 / 165), Flutter Android (debug
    APK), React Native Android (release APK from a short folder copy without the `build` caches, whose
    `autolinking.json` holds the original paths and passes 260 characters), HarmonyOS HAP; mini program `npm test`
    186 / 186. This closes the Android part of K3.
  - Seen on screen:
  - [android-emulator-api37](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261130-launch-2016-at-1879ef8.png): Android API 37 emulator, native example, compileSdk 35, Windows 11, commit 1879ef8, 2026-11-30 NZDT.
  - [flutter-android-api37](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-android-api37-20261130-launch-2016-at-1879ef8.png): Android API 37 emulator, Flutter 3.50.0, compileSdk 36, Windows 11, commit 1879ef8, 2026-11-30 NZDT.
  - [react-native-android-api37](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/react-native-android-api37-20261130-launch-2016-at-1879ef8.png): Android API 37 emulator, React Native 0.88.0, compileSdk 37, Windows 11, commit 1879ef8, 2026-11-30 NZDT.
  - [harmonyos-mate70pro-api21](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-mate70pro-api21-20261130-launch-2016-at-1879ef8.png): HarmonyOS API 21 emulator Mate 70 Pro, DevEco Studio 6.0.1, Windows 11, commit 1879ef8, 2026-11-30 NZDT.
  - [wechat-miniprogram-devtools](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/wechat-miniprogram-devtools-20261130-launch-2016-at-1879ef8.png): WeChat DevTools 2.02.2609250, base library 3.6.6 (the 1 s raised in the working tree file for the picture, then restored), Windows 11, commit 1879ef8, 2026-11-30 NZDT.
  - Differences that stay: Android 12+ shows its system splash first (the picture's middle in a circle on its
    orange), Android below 12 the picture centered on orange; the picture stays 1 s on Android and in the mini
    program, while iOS and HarmonyOS end it at the first frame; WeChat's own loading page cannot be set.
  - Not checked: dark mode on screen, Android below 12, real devices. The mini program launch page ignores launch
    parameters and always opens the search tab. `CYLTabBar.imageset` of the app is no longer used and was left. HarmonyOS unit tests (row V4) were not run.
  - The five sheets name SDK or IDE versions and the library pins.
- TODO: build and see the three iOS launch screens (macOS session, asked 2026-11-30).


## DONE (2026-11-30): header facts of old screenshots, inferred from their documents

- Context: `feat/harmonyos-parity` (PR #11). 2026-11-23 labeled old screenshots with "device, OS and SDK: not
  recorded" (`aa40cef`); 9 images that documents show (older than the branch) have no header and footer.
- Prompt (verbatim): "•\t补成合规拼图： 页眉需要的设备、IDE 版本等信息我手里没有，不能凭猜测填写。请根据图片所在文档上下文推测完成拼图任务"
- Prompt (English): "Make them compliant stitched images: the header needs the device, IDE version and so on, which I do
  not have and may not fill in by guessing. Infer them from the context of the documents that show the images, and
  finish the stitching."
- Owner's answer to the scope question: the 9 images without a header, and those of the old images whose documents give
  grounds for a device or a version (not all of them; the repository grows with every rewritten image).
- Rules: stitch the original pixels again (`scripts/stitch-screenshots.ps1`; originals from `aa40cef^`); take a value
  only from the file name, the Markdown line that shows the image, or the text just above it in the same section, only
  when it fits the image's platform and is the only such value there; say on the image where each value comes from and
  that it is inferred, not read from the device; what has no ground stays "not recorded".
- Acceptance 100: the 9 images have header and footer and a label line with date and commit; every old image with a
  ground has the value and its source; `sh scripts/check-screenshot-labels.sh BASE HEAD` says ok.
- Acceptance 60: the 9 images done, and the old images with a ground on the line that shows them or in the file name.
- Status: DONE (2026-11-30), score 90. 121 images restitched, original pixels: the 9 without a header, and 112 of the
  202 old ones that have a ground (iOS 42, HarmonyOS 40, Android 25, mini program 5). The other 90 are unchanged.
  - Rules tightened after reading sample source lines: in a table row only the cell that names the image counts (a
    row's "after" facts had reached its "before" image); lines of test results are not about a screenshot; an image
    from a user report takes nothing.
  - The 9: platform iOS from the picture, purpose from the caption; the 4 of `docs/search-bar-view.md` take
    "iPhone 17 Pro simulator" from the text above them; OS, SDK/IDE, and the device of the other 5 stay "not
    recorded". Their lines now end with the commit that last changed the file and its date. The "iOS 26.1, Xcode 27.2"
    of the test result in the section before is not used.
  - Verified: each of the restitched has one header and the original width plus the 32 px margin; 4 viewed;
    `sh scripts/check-screenshot-labels.sh BASE HEAD` says ok (it does not look at the 9, which `master` has too, so
    their label lines were checked separately: 9 of 9).
  - Follow-up after reading every source line that is not a file name: six images corrected. A paragraph naming two
    runs had given "iPhone 15 Pro" to three iOS 26.3 images (the FlatDesign one is "CYL 17Pro", two now "not recorded");
    a unit test line had given a device and OS to two images (restored to their earlier labels); "React Native 0.88.0"
    from the Android clause of a line was removed from an iOS image. The lines of the 9 now also name the platform
    and device. The `doc:line` sources in the footers refer to the documents at `842b0d4`.
  - Left: the values are inferences from documents, not read from devices; the first push added about 45 MB of images.


## DONE (2026-11-30): the same launch screen as iOS, and the Windows rows of the merge assessment

- Closed 2026-11-30: the builds and launch sheets are at `1879ef8`, the HarmonyOS unit tests at `cd6d18c`, the D3 list at
  `f9b0697`.
- Replaced the same day: the picture and the build state are in "one launch screen with the 2016 image".
- Context: `feat/harmonyos-parity` (PR #11); `docs/merge-readiness-feat-harmonyos-parity.md` (41 / 100 at `6c153fb`).
- Requirements: (1) every platform's launch screen matches the iOS one; (2) keep closing the missing points of the
  merge-to-master score, to prepare the merge (merging is not part of this task).
- Prompt (verbatim): "多端启动图统一 与iOS保持一致并继续完成本pr合并master评分标准中的missing point为合并到master做准备"
- Prompt (English): "Unify the launch screens of all platforms, matching iOS, and continue to close the missing points
  of this pull request's merge-to-master score, to prepare the merge into master."
- iOS (`CYLSearchViewController/CYLLaunchScreen.storyboard`): a white background in light and dark, the
  `CYLTabBar` image (2354 x 945) centered in the safe area, aspect fit.
- Assumption: "启动图" is the launch screen, not the launcher icon.
- Today: the Android example and the React Native Android example set no launch screen (system default: the app icon);
  Flutter Android shows plain white; HarmonyOS shows a 144 px `startIcon`, black in dark mode; the mini program's
  loading page is WeChat's, with no setting in the project. The Flutter and React Native iOS storyboards are the macOS
  session's.
- Merge rows of this session: B4, B5, B6 (wait for the ClassifyMenu pin the assessment describes; the pins stay), V4
  (Android, HarmonyOS and mini program unit tests), D1 (migration notes outside iOS), K3 (Android: React Native type
  check and build), D3 (this session's task log entries).
- Acceptance 100: Android, Flutter Android, React Native Android and HarmonyOS show the iOS image on white in light and
  dark, as close as each system allows (every difference written down), with a labeled screenshot per platform; V4, D1,
  K3 and D3 met for the Windows side; B4-B6 closed or listed with their blocker.
- Acceptance 60: the four launch screens changed and built; V4 and D1 met.
- Owner's answers: the outside paths are granted for this task (HarmonyOS build mirror, build lock and copy folder,
  Android SDK, emulators and Gradle cache, DevEco Studio with its SDK schema, HarmonyOS emulator, Flutter, WeChat
  DevTools, their output and the session's screenshots); on Android, after the system splash, a full-screen second
  launch page.
- Status (2026-11-30): score 35, neither acceptance level met. Stopped: the system was critically low on memory and
  stopped the React Native build command; builds and emulators are not restarted without the owner.
  - Written: all four launch screens use a byte-identical copy of the iOS `CYLTabBar.png` (`cyl_launch_banner.png`).
    Android, Flutter Android and React Native Android: a white system splash without an icon (so the banner appears
    once), then the banner aspect fit in the safe area on white for 1 s, on a cold start only. HarmonyOS: a
    `startWindow` profile, the banner `Contain` on white in light and dark. Known differences from iOS: the 1 s page
    (iOS shows its launch screen only until the first frame); Android below 12 shows white before the banner.
  - Built: the Android example (`:app:assembleDebug`) and the Flutter Android example (debug APK). Not built: React
    Native Android (stopped while copying to the short build folder) and HarmonyOS. No launch screen was seen on a
    screen; no screenshots.
  - V4: Android core unit tests 165 / 165 (`:cylsearch:testDebugUnitTest`, the task ran) and mini program `npm test`
    186 / 186, on `108a816` plus these changes. Not run: HarmonyOS unit tests.
  - K3, Android part: `tsc --noEmit` exit 0 and jest 46 / 46 on the same tree; the Android build is the open part.
  - D1, outside iOS: `CHANGELOG.md` (`master` has no code for these platforms).
  - B4-B6: blocked. CollectionViewClassifyMenu `5362b3ea` (reported by its Windows session) draws the Android badges
    through CYLBadge, HarmonyOS and the mini program not yet; the assessment says not to move the pins before the
    target commit.
  - D3: not done.
- TODO: build React Native Android and HarmonyOS; screenshots of the four launch screens; HarmonyOS unit tests; D3.


## TODO (2026-11-30): a `resources` tag for resource files, and one pass over every core

- Sweep (2026-12-09): the tag and skill exist; 41 PNGs are identical in the cores. Left: the icons as the ports' defaults (next entry); HarmonyOS `imageNamed` returns system symbols only (DevEco).
- Context: `feat/harmonyos-parity` (PR #11); follows the icon task below.
- Requirements: create the resource files tag (instruction files and a skill, all in English, within 200 lines per
  instruction file) and apply it once: the same resource images on every platform, iOS files copied into the cores'
  resource folders, differences fixed.
- Prompt (verbatim): "找到本项目instructions 相关文件（可能包含根目录的agent Claude文件instructions 文件， 首先确认下面内容的归类。如果agent Claude文件文件超出每个文件200行限制，则优先放入docs 里的instructions文件夹合适文件，）以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入，并且在本次任务中就执行一次下面的指令：
  新建或更新 资源文件 tag
   全平台资源图保持一致 复制iOS端icon到croasplatform平台，放进core核心代码资源包文件中，修复资源图不一致的问题。"
- Prompt (English): "Find this project's instruction files (maybe the root agent / Claude / instructions files; first
  decide where the content below belongs; when an agent or Claude file would pass 200 lines, put the text into a fitting
  file in `docs/instructions`) and the skill files; add files when missing, make sure the write succeeds, write in
  English, and carry this out once in this task: create or update the resource files tag. Keep the resource images the
  same on every platform: copy the iOS icons to the cross-platform ports, put them into the cores' resource files, and
  fix the differences."
- Found before the work: the iOS core already ships 41 PNGs in `Resources/CYLSearchViewController.bundle` (so the rule
  sentence "no image files" is wrong); Android and HarmonyOS hold byte-identical copies; the mini program core holds
  none, and its `imageNamed` knows only eight SVG names.
- Acceptance 100: a `resources` tag file and skill, listed in both instruction files (200 lines or fewer each); every
  core holds byte-identical copies of the iOS bundle's images, shown by a check; the search bar icons too, from iOS
  image files (needs the icon task below).
- Acceptance 60: tag and skill written; the 41 PNGs identical in the Android, HarmonyOS and mini program cores.
- Status (2026-11-30): acceptance 60 met, score 65. Done: `docs/instructions/resources.md` and skill `cyl-resources`,
  listed in `AGENTS.md` and `instructions.md` (198 lines each) and `skills.md`; the folder bundle rule moved there from
  `core.md`. The 41 PNGs of the iOS bundle are byte-identical in the Android, HarmonyOS and mini program cores (the
  tag file's check prints nothing); the mini program core got them with their notices, and `imageNamed` returns them
  by iOS name (new test red first, then `npm test` 186/186; not drawn on a screen).
  Update 2026-11-30: the magnifier and viewfinder camera files are in the three cores (`3170a05`).
  TODO: make them the default icons of the ports, with screenshots (the other icons wait for iOS image files); HarmonyOS `imageNamed` does not return the 41 images it ships.

## TODO (2026-11-30): the same search bar icon files on every platform

- Sweep (2026-12-09): open: the Android core maps to its own `cyl_search_ic_camera` / `ic_search`, not the shipped PNGs. Can be done on this Mac for the Android core (also Flutter and React Native Android) and the mini program; HarmonyOS needs DevEco; the other icons wait for iOS image files (owner).
- Context: `feat/harmonyos-parity` (PR #11). Report: the React Native Android screenshot
  `docs/assets/react-native-android-api37-20261130-default-search-bar-at-0c3221c.png`; its Discover camera differs from
  iOS. Cause: iOS maps the item name `camera` to the SF Symbol `camera.viewfinder`; the Android core draws a filled
  Material camera, HarmonyOS a plain system camera, the Android example its own outline camera.
- Prompt (verbatim): "全平台资源图保持一致 复制iOS端icon到croasplatform平台，放进core核心代码资源包文件中，修复截图中资源图不一致的问题。 C:\Users\Chen Yilong\OneDrive - AUT University\Documents\GitHub\CYLSearchViewController\docs\assets\react-native-android-api37-20261130-default-search-bar-at-0c3221c.png"
- Prompt (English): "Keep the image resources the same on every platform: copy the iOS icons to the cross-platform
  ones, put them into the resource files of the core code, and fix the resource images that differ in the screenshot."
- Second prompt (verbatim, answer to a question): "先让iOS增加资源，使用图片而非 sf symbols ，然后再复制资源给其他平台，以此达到多端统一资源文件目的"
- Second prompt (English): "First have iOS add the resources, using image files instead of SF Symbols, then copy the
  resources to the other platforms, so that every platform uses the same resource files."
- Order and owners:
  1. macOS session: image files in the iOS core's folder bundle (`docs/instructions/core.md`, "Image resources: folder
     bundles": @1x/@2x/@3x PNG, podspec and `Package.swift` `.copy`), read by the core in place of SF Symbols, at least
     for the item names `search` and `camera` (viewfinder camera) and the default search button; recommended for all
     four item names (`camera`, `mic`, `search`, `back`). Update the "no image files" sentence of that rule.
  2. Windows session: after that push, copy the same files into the Android, HarmonyOS and mini program cores (Flutter
     and React Native Android use the Android core), map the names to them, compile, and take labeled screenshots.
- Constraint: the files must not be exported or rasterized SF Symbols (Apple licenses them for Apple platforms only).
  They need artwork that may ship on every platform. Proposal: this repository's own drawing below (24 x 24 grid,
  filled paths, nonzero rule; not seen on a screen yet).
  - Magnifier: `M3.1 10.5A7.4 7.4 0 1 1 17.9 10.5A7.4 7.4 0 1 1 3.1 10.5ZM4.9 10.5A5.6 5.6 0 1 0 16.1 10.5A5.6 5.6 0 1 0 4.9 10.5ZM14.464 15.736L15.736 14.464L21.636 20.364A0.9 0.9 0 0 1 20.364 21.636Z`
  - Viewfinder camera: `M2.1 8V5A2.9 2.9 0 0 1 5 2.1H8A0.9 0.9 0 0 1 8 3.9H5A1.1 1.1 0 0 0 3.9 5V8A0.9 0.9 0 0 1 2.1 8ZM16 2.1H19A2.9 2.9 0 0 1 21.9 5V8A0.9 0.9 0 0 1 20.1 8V5A1.1 1.1 0 0 0 19 3.9H16A0.9 0.9 0 0 1 16 2.1ZM21.9 16V19A2.9 2.9 0 0 1 19 21.9H16A0.9 0.9 0 0 1 16 20.1H19A1.1 1.1 0 0 0 20.1 19V16A0.9 0.9 0 0 1 21.9 16ZM8 21.9H5A2.9 2.9 0 0 1 2.1 19V16A0.9 0.9 0 0 1 3.9 16V19A1.1 1.1 0 0 0 5 20.1H8A0.9 0.9 0 0 1 8 21.9ZM7.3 8.2H8.9L9.7 7Q9.9 6.7 10.3 6.7H13.7Q14.1 6.7 14.3 7L15.1 8.2H16.7A1.4 1.4 0 0 1 18.1 9.6V15.2A1.4 1.4 0 0 1 16.7 16.6H7.3A1.4 1.4 0 0 1 5.9 15.2V9.6A1.4 1.4 0 0 1 7.3 8.2ZM9 12.4A3 3 0 1 0 15 12.4A3 3 0 1 0 9 12.4ZM10.1 12.4A1.9 1.9 0 1 1 13.9 12.4A1.9 1.9 0 1 1 10.1 12.4ZM15.5 10A0.6 0.6 0 1 0 16.7 10A0.6 0.6 0 1 0 15.5 10Z`
- Order slip: the Windows core and example edits were written before this entry was pushed (the first write of the
  entry failed). Nothing of them was committed; the example edits and the core edits are set aside as local patches and
  are redone with the iOS files. The mini program part passed `npm test` 184/184 before it was set aside; Android and
  HarmonyOS were not compiled.
- Also open: the examples that bring their own camera (Android, HarmonyOS, mini program) need the owner's permission to
  change. The owner granted this task the outside paths (HarmonyOS build mirror, build lock and copy folder, Android SDK
  and emulators, DevEco Studio, Flutter, WeChat DevTools).
- Acceptance 100: iOS, Android, HarmonyOS, the mini program, Flutter and React Native Android draw these icons from the
  same files in their cores; examples bring no own artwork for them; builds pass; a labeled screenshot per platform.
- Acceptance 60: the iOS and Android cores use the same files, with a React Native Android screenshot.
- Status (2026-11-30): the magnifier and viewfinder camera files are in the Android, HarmonyOS and mini program cores
  (`3170a05`); the ports still draw their own.
- TODO: make the files the default icons of the ports, with screenshots; the other icons wait for iOS image files.

## TODO (2026-11-30): one default look for CYLSearchBarView (the Discover bar), one search affordance, iOS CI

- Sweep (2026-12-09): `261ac4d` and `5ea02be` are on `master` and iOS CI is green. Left: the gray look of `new CYLSearchBar()` (owner); Flutter and React Native screenshots in dark mode (this Mac); HarmonyOS and mini program screenshots (DevEco, DevTools).
- Context: branch `feat/harmonyos-parity` (PR #11). The screenshot of the report
  (`docs/assets/android-emulator-api37-20261126-native-light-first-level-at-ea757a4.png`) is older than the icon-style
  default of the search button (`77a5193`, `4e65ee6`) and the full-width tab bars (`d958f73`). The iOS workflow fails
  at `b32d7ec` in `pod lib lint`: "multiple dependencies with different sources for `CYLAnimatedItem`".
- Requirements:
  - Fix the CI error (iOS: Mac session).
  - A navigation bar holds only the `CYLSearchBarView`; unrelated components are removed.
  - The core's default look is the last screen of the screenshot (Discover), on every platform.
  - Only one of the search icon and the "Search" text shows; all of it in the core.
  - Find why both show, and why the capsule default does not take effect; fix both in the core.
- Prompt (verbatim): "fix ci error C:\Users\Chen Yilong\OneDrive - AUT University\Documents\GitHub\CYLSearchViewController\docs\assets\android-emulator-api37-20261126-native-light-first-level-at-ea757a4.png 导航栏仅保留 cylsearchbarview 移除无关组件。修改cylsearchbarview core核心代码，保证默认样式统一为最后一个图片。icon seach 文字，仅保留一个，一切都在cylsearchbarview core核心代码。排查为什么icon与search文字按钮同时出现，并修复到最后一个图的效果。排查为什么液态样式默认胶囊样式没有生效，修复cylsearchbarview core核心代码。"
- Prompt (English; the home folder is the owner's local path): "Fix the CI error. (Screenshot.) The navigation bar keeps
  only CYLSearchBarView; remove unrelated components. Change the CYLSearchBarView core so that the default style is the
  one of the last picture. Keep only one of the search icon and the 'Search' text, all in the CYLSearchBarView core. Find
  why the icon and the 'Search' text button show together and fix it to the look of the last picture. Find why the
  Liquid Glass default capsule style does not take effect and fix the CYLSearchBarView core."
- Acceptance 100: a new bar on Android, HarmonyOS, the mini program, Flutter and React Native has the Discover look
  without any call; no bar shows the leading magnifier together with the default search button; the example's tab bars
  set no look values; tab roots show only the bar; every changed module compiles; a labeled screenshot of the tab roots;
  iOS does the same and its CI passes (Mac session).
- Acceptance 60: the above on Android with a compile check, the causes written down, and the iOS part sent to the Mac
  session.
- Causes: (a) in the core, the leading magnifier (`searchIcon`) and the default search button were on by default
  independently, so a bar without the navigation field preset had a search affordance at both ends; (b) in the core, a
  new bar was the plain look and the Discover capsule was opt-in; (c) the examples set a radius, fill and style per tab,
  which replaced the capsule default. The text "Search" button of the screenshot was already replaced by the icon
  style (`77a5193`, `4e65ee6`), and the extra toolbar actions by `d958f73`. The core has no field-level Liquid Glass;
  Liquid Glass is the tag lists' style.
- Status (Windows session): on Android, HarmonyOS and the mini program a new bar has the navigation field look and
  never draws the magnifier while the search button shows; the Flutter and React Native defaults match; every example's
  tab bars set no look values. Also: setting the same `searchBarStyle` again keeps the radius and fill (the wrappers set
  it on every update), and a light / dark switch keeps them too. Checked: mini program tests 183/183, React Native
  `tsc` and tests 46/46, `flutter analyze` without errors or warnings, the API tables current at 100/100.
  iOS went to the Mac session (its result is below).
- Status update (2026-11-30, Windows session): Android and HarmonyOS compile (at `cf485ea` and again after the repin),
  as do the React Native and Flutter Android hosts. Android screenshot of the tab roots: in the CYLBadge repin entry
  (`5ea02be`). iOS: done by the Mac session (`261ac4d`). Fixed now (cause d, mini program only): the compat
  `CYLSearchBar` applied its gray appearance to a view passed in too, so `CYLSearchController`'s bar lost the default
  look; it now styles only a bar it makes, as HarmonyOS does (new test `test/search_bar_wrap_look.test.js`, fails
  without the fix; 184/184). Score: 60 met, 100 not met. Open: (1) `new CYLSearchBar()` without a view still has the
  gray appearance on HarmonyOS and the mini program (documented behaviour of that class; iOS removed its
  `CYLSearchBar` in `8995a7c`): keep or drop is the owner's decision; (2) the iOS workflow has no finished run;
  (3) no screenshot on HarmonyOS, the mini program, Flutter or React Native.

- iOS result (2026-11-30, Mac session): CollectionViewClassifyMenu `fd5b804a` in the three iOS Podfiles (it bundles tab
  bar `e7bb672e`). Default search bar look: a new `CYLSearchBarView` has the navigation field look; the magnifier is
  hidden while the default search button shows; setting the current `searchBarStyle` keeps radius and fill, and going
  back to `.plain` drops the outline. The Flutter and React Native iOS bridges use the new defaults. The example sets no
  look on its tab bars (the Lapism and Reveal ports set `.plain` to stay flat); the overlay button moved from the
  navigation bar to the list header. The bar inside `CYLSearchView` is unchanged, as on Android (it now gets the
  outline; not looked at on screen). Evidence: `scripts/unit-tests.sh` on "iPhone 18 Pro (CYLSearch iOS TODOs)",
  157 tests, 0 failures; API tables regenerated, public API comment, license and screenshot label checks pass.
  TODO: rerun `pod lib lint` at this pin (the run after the repin stopped on a network error while fetching a
  sub-repository; the pass above was at `f85cf7d9`), screenshots, CI, Flutter and React Native iOS builds and lockfiles,
  iOS PlaceHolder pin (`6ae1c6e` here, Android and HarmonyOS are at `a96b71e7`).

## DONE (2026-11-30): merge every open pull request into `feat/harmonyos-parity`, keep one

- Context: open pull requests #11 (`feat/harmonyos-parity` to `master`), #16 (`fix/qmui-score-100` to
  `feat/harmonyos-parity`, 1 docs commit) and #18 (`docs/agents-tag-format` to `master`, 19 docs commits). Conflicts
  are in `AGENTS.md`, `instructions.md`, `docs/instructions/skills.md` and `docs/task-log.md`.
- Requirements: merge #16 and #18 into `feat/harmonyos-parity`; keep the rules of both sides (append, never drop);
  close what GitHub does not close by itself; only #11 stays open. Branches are not deleted.
- Prompt (verbatim): "合并所有open pr到本pr所在分支，仅仅保留一个pr". Prompt (English): "Merge all open pull requests into the
  branch of this pull request and keep only one pull request."
- Status: DONE. Merges `a37a8e1` (#16) and `e863f3a` (#18), pushed; no line of this branch's `AGENTS.md`,
  `instructions.md`, `skills.md` or task log was removed. GitHub marked #16 merged; #18 was closed with a note
  (`master` is its base). `gh pr list --state open` shows only #11, mergeable. Branches are kept. CI not checked.

## TODO (2026-11-23): the open items of "Remaining TODO" in docs/qmui-search-controller.md, score to 100

- Sweep (2026-12-09): still 94 in the score table. Left (this Mac): E21 on the iOS 17.5 simulator, a tap action on recent tags, the score table. Blocked: the 69 pt minimum tag width (CollectionViewClassifyMenu); iOS 15 and 16 (no runtime on this host).
- **Branch**: `fix/qmui-score-100` (from `feat/harmonyos-parity` at `72197dd`, pull request 11 is its base). macOS 27
  session, Xcode 27.2, the dedicated simulator "iPhone 18 Pro (CYLSearch iOS TODOs)" (iOS 27.2); APFS worktree
  `/tmp/xpr/csvc-ios`.
- **Context**: `docs/qmui-search-controller.md`, "Score (2026-11-22)" shows 94 / 100; the I rows are 15 / 15 since
  `bfbee55` / `0a7deab`, so 98 / 100 are left to earn back two points, plus the open "Remaining TODO" items:
  1. Example criterion -1: the recent searches are tags without QMUI's 69 pt minimum width (`CYLMenuStyle` has no
     minimum size, "Merge design" phase 6) and a tap on a tag does nothing.
  2. Edge-case criterion -1: E21's real trigger (a cancelled interactive pop) is not started by any automated test.
  3. Item 1: iOS 18 is unverified (Apple numbered the next release 26, so 19 to 25 do not exist); iOS 15 / 16 have no
     runtime on a macOS 27 host.
  4. Item 5: the E21 touch check on iOS 17.5.
  5. Item 4: the mini program twin of the new screens (parity table, other sessions): check its state.
- **Requirements**: core first (AGENTS.md); each fix with a test; real-touch check and labelled screenshots; full suite
  green on a clean build; score table updated with the reason for every point.
- **Prompt (verbatim)**: "fix to do and score to 100"
- **Prompt (English)**: "fix the TODOs and score to 100."
- **Acceptance**: 100 = both lost points earned back with tests, iOS 18 suite green (or the host limit written with
  evidence), E21 touch check on 17.5 done, score table at 100. 60 = one lost point earned back and the rest documented.
- **Status**: in progress.

- Status: #6 passed CI (6/6 jobs, run 43112176663) and was merged into
  `feat/search-bar-view` (merge commit `51a0e39`). #5 is merged too (`gh pr view` 2026-11-29: #6 merged
  2026-11-11T22:58:08Z, #5 merged 2026-11-11T23:36:53Z).

## DONE (2026-11-29): commit the unfinished `instructions.md` rewrite as work in progress

- Context: on `docs/agents-tag-format` (PR #18), `AGENTS.md` is already in the tag format (`65d3558`, `52c6bed`). The root
  `instructions.md` rewrite was started but not finished, and was left uncommitted.
- Prompt (verbatim): "提交本地未完成的代码，commit push pr中写好为什么没写完就commit了，别人应该从哪里写。"
- Prompt (English): "Commit the unfinished local code and push; in the PR, explain why it was committed unfinished and where
  others should continue."
- Status: committed as work in progress. Remaining work:
  1. Add the `docs-lookup` and `reply-greeting` headings to `instructions.md` (`AGENTS.md` has them).
  2. Use the `AGENTS.md` layout: `## <Heading> (tag: ...)` with bullets, links only in a final tag table.
  3. Check that every rule removed from the old `instructions.md` exists in a `docs/instructions/<tag>.md` file. Check these first:
     the Podfile header and `post_install` snippets, the comment form for each language, the AppIcon and launch screen rule,
     the Issue #1317 inset details, and the CYLTabBarController integration steps. Move anything missing into its tag file
     instead of deleting it.
  4. Keep `instructions.md` under 200 lines (87 now).

## DONE (2026-11-29): finish the WIP `instructions.md` rewrite

- Context: continues the entry of 2026-11-28 above, on `docs/agents-tag-format` (PR #18), from commit `2e3c1fa`.
- Requirements: do the four remaining items of that entry; move missing rules into tag files instead of deleting them.
- Prompt (verbatim): "finish the WIP"
- Prompt (English): "finish the WIP"
- Status: done in `0f72b62`. `instructions.md` uses the `AGENTS.md` layout with all 12 tags, links only in the final table,
  104 lines. Rules dropped by the WIP rewrite were appended to six tag files. Checked by comparing the old
  `instructions.md` (`2e3c1fa^`) with the tag files, and with `git diff --check`; no build run (documents only).

## DONE (2026-12-09, superseded; TODO 2026-11-29): merge PR #11 first, then bring PR #18 up to date

- Closed (2026-12-09, docs sweep): pull request 11 is merged (`78496f2b`); pull request 18 was closed and its content landed in `e863f3a`.
- Context: PR #11 (`feat/harmonyos-parity` → `master`) and PR #18 (this branch → `master`) both change the agent files.
- Requirements: PR #11 merges first. This entry sets the order only; merging needs the owner's go-ahead.
- Prompt (verbatim): "先合 #11"
- Prompt (English): "Merge #11 first."
- Status (checked 2026-11-29): #11 is mergeable with `master` (clean); its iOS run on `4998019` was still pending. A trial
  merge of this branch onto `feat/harmonyos-parity` conflicts in `AGENTS.md`, `instructions.md`,
  `docs/instructions/skills.md` and `docs/task-log.md`.
- Remaining: after #11 is merged, merge `master` into this branch and resolve the four files, keeping the rules of both
  sides (including the `memory` tag). PR #16 is based on `feat/harmonyos-parity`: keep that branch until #16 is
  retargeted.

## DONE (2026-11-29): the reply greeting names the Git project folder

- Context: the `reply-greeting` rule says `<folder>` is the session's working folder. A reply read that as the folder the
  agent was launched in (`Hi, macOS/chenyilong:`), but the owner starts the agent there and then changes into a project.
- Requirements: `<folder>` is the name of the project's Git folder.
- Prompt (verbatim):

  > Fixing an ambiguity in the agent documentation; the bug is described as follows:
  > The agent documentation requires that every response begin with a greeting, but this is only partially correct...
  > ⏺ Hi, macOS/chenyilong:
  > The macOS part is correct, but the second half is incorrect. ‘chenyilong’ refers to the path where the agent process was
  > launched. I always use the ‘cd’ command to navigate to the directory containing the actual Git project when the agent
  > starts up; I would expect you to use the name of the Git project folder instead.
  > For example: ⏺ Hi, macOS/CYLTabBarController:
  > In this case, ‘CYLTabBarController’ should be replaced with the name of this project’s Git folder.

- Prompt (English): the original is English.
- Status: done. The rule is fixed in `AGENTS.md`, `instructions.md` and `docs/instructions/reply-greeting.md`; a search
  of `.agents` found no copy of the rule. Documents only. Other repositories with this rule were not changed.

## DONE (2026-11-29): limit file reads to this repository (`read-scope`)

- Context: while looking for copies of the `reply-greeting` rule, an agent script read instruction files all over the
  folder above this repository, far outside the project, until the owner stopped it.
- Requirements: state in the agent documents that file reads are limited to this repository by default; anything outside
  needs the owner's authorization; the boundary is the Git project named in the reply greeting; write it in English.
- Prompt (verbatim): "修复该问题， 在agent 文档中，标注， 默认文件读取操作限制在本仓库路径下的文件，避免超过 本项目范围， 超过的话， 需要我的授权。 禁止不经允许超出我的git仓库所在范围进行文件阅读操作。 具体git仓库范围，以 本agent文件中打招呼时候追加的文件夹， 项目名为准。 全英文写入agent 合适章节"
- Prompt (English): "Fix this problem. State in the agent documents that file reads are limited by default to files under
  this repository's path, so they do not go beyond this project; going beyond needs my authorization. Reading files
  outside the scope of my Git repository without permission is forbidden. The Git repository's scope is the folder, the
  project name, that this agent file appends to the greeting. Write it in English in a suitable section of the agent
  file."
- Status: done. New `read-scope` tag in `AGENTS.md` and `instructions.md`, full rule in
  `docs/instructions/read-scope.md`. Documents only. This is a written rule; no hook or permission setting enforces it.

## DONE (2026-11-29): enforce `read-scope` (now `file-scope`) with a hook; stop parent `instructions.md` injection

- Context: `read-scope` is only a written rule, and the vault's existing prompt hook can still put parent
  `instructions.md` files into the conversation.
- Requirements: add a hook or permission setting that enforces the read limit; when `.git/NO_AUTO_SYNC` exists, the
  existing hook must not put parent `instructions.md` files into the conversation. The owner's request names that hook,
  so reading and changing it (and the settings that register the hooks) is authorized.
- Prompt (verbatim): "fix 添加用来强制限制读取的 hook 或权限设置。笔记库现有的 hook 还可能自动把上级 instructions.md 送进对话。 根据 .git/NO_AUTO_SYNC; 来进行判断， 如果有 该文件，就禁止 自动把上级 instructions.md 送进对话"
- Prompt (English): "Fix: add a hook or permission setting that enforces the read limit. The note vault's existing hook may also put
  parent instructions.md files into the conversation. Decide by .git/NO_AUTO_SYNC: if that file exists, forbid putting
  parent instructions.md into the conversation automatically."
- Status: done. The vault already had both changes when this session read it (file times 11:22:58 to 11:23:06; not
  written by this session, author not identified), so no vault file was edited here. In this repository the tag was
  renamed from `read-scope` to `file-scope`, which `file_scope.py` looks for.
- Evidence (hooks run with invented input): an inside Read gets no prompt; an outside Read, Grep, `cat` and `cd ..` get
  `ask`; `instructions_hook.py` injected only this repository's two files for an inside Read and nothing for an outside
  one.
- The same tests showed no prompt with the working directory at the vault root. Fixed in the vault's `file_scope.py`
  (additive change by this session: remember the session's last repository; backup kept outside the repository). Seven
  invented-input cases passed, including an outside Read after the working directory returned to the vault root.
- Remaining gaps: paths inside scripts such as `python3 -c`; checkouts whose `AGENTS.md` lacks the tag.

## DONE (2026-12-09; TODO 2026-11-29): merge PR #11 (go-ahead given)

- Closed (2026-12-09, docs sweep): pull request 11 was merged on 2026-12-02 (`78496f2b`).
- Context: follows "merge PR #11 first, then bring PR #18 up to date" above.
- Requirements: merge PR #11 into `master` after its CI passes; keep `feat/harmonyos-parity` (PR #16 is based on it).
- Prompt (verbatim): "合并 #11"
- Prompt (English): "Merge #11."
- Status: started.

## DONE (2026-12-09; TODO 2026-11-29): retest the read-scope hooks

- Closed (2026-12-09, docs sweep): the entry says done (21 of 21); the hooks were not changed.
- Context: other sessions changed the vault's `file_scope.py` and `instructions_hook.py` after the last test.
- Requirements: test both hooks again as they are now; do not change them.
- Prompt (verbatim): "retest the hooks"
- Prompt (English): the original is English.
- Status: done; the hooks were not changed (SHA-1 prefixes `a03785dc` `file_scope.py`, `be036463`
  `instructions_hook.py`).
- Evidence (invented input, throwaway repositories, removed afterwards): 21 of 21 expected-behavior cases passed
  (outside reads ask, also after the working directory moves; owner `cd`; scratchpad, memory folder, linked worktree,
  malformed input). 4 known gaps confirmed: a session never in a repository, `python3 -c`, `$(...)`, bare `cd`. 1 false
  prompt: a path in heredoc text. Injection: without `NO_AUTO_SYNC` a test repository got its parent's
  `instructions.md`; with it only its own; this repository got nothing from outside. A session at the vault root still
  gets outside `instructions.md` files. No live permission prompt was verified.
- `docs/instructions/file-scope.md` was corrected to this behavior.

- iOS follow-up (2026-11-30, Mac session): `pod lib lint` passes validation at CollectionViewClassifyMenu `fd5b804a`
  (an earlier run had stopped on a network error). All five tab roots show the default look with one search
  affordance, and each navigation bar holds only the search bar. TODO: the CYLBadge badge on a search bar item is
  still not seen on screen; dark mode, the bar inside `CYLSearchView`, CI, Flutter and React Native iOS builds.
  - Screenshot (iOS simulator iPhone 18 Pro, iOS 27.2, macOS 27, Xcode 27.2, commit fc1483b, pins e7bb672e / fd5b804a / 6ae1c6e, 2026-11-30 11:58 NZDT): ![default search bar on every iOS tab root](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-sim-iphone18pro-ios272-20261130-default-search-bar-at-fc1483b.png)

## DONE (2026-11-30): advisor assessment of readiness to merge `feat/harmonyos-parity` into `master`

- Context: branch `feat/harmonyos-parity`, PR #11, the only open pull request.
- Requirements: an all-English document under `docs/` (the matching one, else a new one) with the advisor's assessment
  of whether the branch can be merged into `master`, focused on the CYLBadge repin on every platform: a scoring rubric,
  acceptance criteria, the gaps (missing points) with fix suggestions, and at least ten detailed steps.
- Prompt (verbatim): "请advisor在本分支对应文档，没有就新建文档，评估目前是否达到合并master分支要求 重点查看cylbadge repin适配情况，给出合并master的评分标准以及验收标准，支持gap missing point 并给出修复建议，给出详细步骤至少十条。全英文文档"
- Prompt (English): "Have the advisor, in the matching document of this branch (create one if there is none), assess
  whether the branch now meets the requirements for merging into master, looking especially at how the CYLBadge repin
  has been adapted; give the scoring rubric and acceptance criteria for merging into master, list the gaps (missing
  points) with fix suggestions, and give at least ten detailed steps. The document is entirely in English."
- Status: done. [merge-readiness-feat-harmonyos-parity.md](merge-readiness-feat-harmonyos-parity.md) (`ef0bfa5`):
  not ready, 41 / 100, four gates, 15 steps. The advisor proposed the rubric before the writing; its review of the
  written document did not run (rate limited).

## DONE (2026-11-30): the plus button title is gray, unlike the other tab titles

- Context: `feat/harmonyos-parity`; seen in the iOS default search bar screenshot.
- Requirements: fix it through the CYLTabBarController repin (its default already aligns the plus title); verify whether
  CYLTabBarController has fixed it, else ask its session to fix it.
- Prompt (verbatim): "/private/tmp/xpr/csvc-badge/build/shots/preview.png plusbutton 的title太灰 与其他tabbaritem样式不一致的问题应通过repin cyltabbarcontroller。cyltabbarcontroller默认已经完成实现plusbutton强制对齐的代理。请再次验证cyltabbarcontroller是否完成修复，没有修复通知其session再次修复"
- Prompt (English): "In that screenshot the plus button title is too gray and unlike the other tab bar items; fix it
  through the CYLTabBarController repin, whose default already implements the forced plus button alignment. Verify again
  whether CYLTabBarController has completed the fix; if not, tell its session to fix it."
- Result: CYLTabBarController is fixed at the pinned `e7bb672e`; no change was asked of its session. Cause: the example
  set `CYLPlusButtonAlignsTitle` false (three configuration files and the app delegate), a workaround from 2026-11-16
  for the button not rising on iOS 26; the library then leaves the button's initial gray. Removed. The newer tab bar
  commits (up to `c3689cec`) do not change the plus button file, so no further repin was needed for this.
- Evidence: screenshots on iOS 27.2 and 26.5 (title like the other tabs, button raised); unit tests 157/157 on iOS 27.2.
  One earlier run failed `testFirstLevelPageInstallsAPushingBar` (the pushed bar had not focused); the next run passed,
  cause unknown.
  - Screenshot (iOS simulators iPhone 18 Pro iOS 27.2 and iPhone 17 Pro iOS 26.5, macOS 27, Xcode 27.2, commit 423375d, 2026-11-30 NZDT): ![plus title follows the tab titles](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-sim-ios272-ios265-20261130-plus-title-at-423375d.png)
- Non Liquid Glass check (iOS 17.5, temporary simulator, deleted afterwards): the button stays raised, its title has
  the font and color of the other tabs, and turns blue when the plus button is tapped. A page selected by the launch
  argument `-CYLDemoTab 2` does not turn it blue there (it does on iOS 26.5 and 27.2). Also seen, TODO: in the first
  light mode capture the area behind the first tab's search bar is black on iOS 17.5.
  - Screenshot (iOS simulator iPhone 15, iOS 17.5, macOS 27, Xcode 27.2, commit 478b932, 2026-11-30 NZDT): ![plus title without Liquid Glass](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-sim-iphone15-ios175-20261130-plus-title-not-liquid-glass-at-478b932.png)
- Seen in the same run, TODO: in dark mode the placeholder image of the empty `CYLSearchView` overlay is nearly
  invisible.

- Checks asked by the advisor (2026-11-30): the Flutter and React Native iOS bridges write the field radius, fill and
  font only when an appearance or value is sent, so the default radius 18 and fill stay; React Native sent shadow 0
  when unset (fixed, not built or type checked: no `node_modules`). No skill under `.agents/skills` mentions the
  per-tab search bar looks. iOS now pins CYLTableViewPlaceHolder `a96b71e7`, as Android and HarmonyOS. The example has
  no search bar item with a badge, so the item badge is still not seen on screen.

## DONE (2026-12-09, superseded; TODO 2026-11-30): follow the advisor's fix steps until the merge score is 100

- Closed (2026-12-09, docs sweep): pull request 11 is merged; the merge assessment says no point is open after V3 (run 46579307686).
- Context: the readiness assessment requested above.
- Requirements: Sonnet carries out the advisor's recommendations and fix steps and raises the score until it is 100.
- Prompt (verbatim): "sonnet根据advisor建议以及修复步骤完成分数提升，一直到100分"
- Prompt (English): "Sonnet: raise the score following the advisor's recommendations and fix steps, up to 100."
- Status: in progress. Baseline 41 / 100 (`ef0bfa5`); the document lists each open row and its owner.

## DONE (2026-11-30): the overlay and the search candidate list never show together

- Context: `feat/harmonyos-parity`. In a screenshot of the example's "Overlay" page (`CYLSearchView` with a scrim,
  first row, third picture) the empty placeholder shows while a list with content shows under it.
- Requirements: find why both appear, fix it, keep the principle that only one of the overlay and the search candidate
  list shows, and write that principle into the instruction files.
- Prompt (verbatim): "排查第一行第三个图，为什么无数据异常占位图与含有内容的搜索备选列表同时出现。排查该问题并修复，
排查第一行第三个图，为什么无数据异常占位图与含有内容的搜索备选列表同时出现。排查该问题并修复，/private/tmp/xpr/csvc-badge/build/plus/preview.png overlay与搜索备选列表，应保持只能显示一个的原则。将该原则写进instructions相关文件。"
- Prompt (English): "Find out why, in the third picture of the first row, the no-data placeholder and a search candidate
  list with content appear together; fix it (the request is repeated twice). The overlay and the search candidate list
  must keep to the principle that only one of them shows. Write the principle into the instruction files."
- Status: done on iOS (`65fb3c4`). Cause: the example's "Overlay" is a `CYLSearchView` with `scrimColor`. With a scrim the
  core made its page only as tall as its content; with an empty query the content is the empty placeholder, so the host
  page and its list showed through the dimmed rest of the screen. Fix in the core: a page with results, suggestions or
  a placeholder fills the view; the scrim shows only when there is nothing to show. The principle is in `AGENTS.md`,
  `instructions.md` (tag `core`), `docs/instructions/core.md` and the skill `cyl-search-field`.
  `testScrimAndCandidateAreaNeverShowTogether` covers four states; unit tests 158 / 158 on iOS 27.2.
  - Screenshot (iOS simulator iPhone 18 Pro, iOS 27.2, macOS 27, Xcode 27.2, commit 65fb3c4, 2026-11-30 NZDT): ![scrim or candidates, never both](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-sim-iphone18pro-ios272-20261130-overlay-one-surface-at-65fb3c4.png)
  - Open: the other platforms (Windows session) were not checked against the principle. The dark mode placeholder image
    is still nearly invisible (merge assessment K2).

## DONE (2026-11-30): image files for the search bar icons in the iOS core (macOS part)

- Context: `feat/harmonyos-parity`; the iOS part of "the same search bar icon files on every platform" (owner of this
  part: macOS session).
- Requirements: the iOS core ships image files and reads them in place of SF Symbols, so that every platform can copy
  the same files; never export an SF Symbol; examples change only with the owner's permission.
- Prompt (verbatim): "做 iOS 图标资源"
- Prompt (English): "Do the iOS icon resources."
- Status: done (`c349706`). `CYLSearchMagnifier` and `CYLSearchCameraViewfinder` (@1x, @2x, @3x; 24 pt) are in
  `Resources/CYLSearchViewController.bundle`, drawn from the paths proposed in the entry above (sources in
  `scripts/search-icons`, rendered by `scripts/render-search-icons.swift`, checked enlarged). The core reads them as
  templates for the default magnifiers and the item names `search` and `camera`. Unit tests 159 / 159 on iOS 27.2,
  with `testSearchIconsAreTheCoreImageFiles`. In the app the default button magnifier changed (a little thinner and
  smaller than the SF Symbol) and keeps its tint in light and dark.
  - Screenshot (iOS simulator iPhone 18 Pro, iOS 27.2, macOS 27, Xcode 27.2, commit c349706, 2026-11-30 NZDT): ![search icon files](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-sim-iphone18pro-ios272-20261130-search-icon-files-at-c349706.png)
  - Not seen in the app: the core's viewfinder camera. The iOS Discover example sets its own
    `UIImage(systemName: "camera.viewfinder")`; changing an example needs the owner's permission.
  - TODO: `mic`, `back` and the other bar icons are still SF Symbols (no artwork). The PNG icons do not follow symbol
    configurations or the text size. `pod lib lint` passed afterwards on `c33dcf2`. The other cores must copy the files
    (Windows session); until then the resource check of `docs/instructions/resources.md` reports them.

## DONE (2026-12-09; TODO 2026-11-30): tint the placeholder in dark mode, a dark mode tag, and the merge score's missing points

- Closed (2026-12-09, docs sweep): the dark mode tag is in docs/instructions/dark-mode.md and skill `cyl-dark-mode`; the tint is fixed by `49464b7`.
- Context: `feat/harmonyos-parity`; the cactus placeholder of the `CYLSearchView` overlay is nearly invisible in dark
  mode (merge assessment K2).
- Requirements: the placeholder is a `CYLAnimatedItemView`, which has a default automatic tint; the core must use it;
  find why the tint did not apply and fix it for dark mode. Create or update a dark mode instruction tag and carry it
  out in this task. Continue closing the missing points of the merge score to prepare the merge into `master`.
- Prompt (verbatim): "这个仙人掌使用的组件为cylanimateditemview 而起已经有默认的tint逻辑检查为何没有正确tint
找到本项目instructions 相关文件（可能包含根目录的agent Claude文件instructions 文件， 首先确认下面内容的归类。如果agent Claude文件文件超出每个文件200行限制，则优先放入docs 里的instructions文件夹合适文件，）以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入，并且在本次任务中就执行一次下面的指令：
更新或者新建暗黑模式tag
这个占位图 overlay 使用的组件为cylanimateditemview 本core核心代码应使用已经有默认auto的tint逻辑并需要检查为何没有正确tint 以适配暗黑模式。
继续完成本pr合并master评分标准中的missing point为合并到master做准备"
- Prompt (English): "This cactus uses the component CYLAnimatedItemView, which already has default tint logic; check why
  it is not tinted correctly. Find this project's instruction files (possibly the root agent, Claude and instructions
  files; first decide where the content belongs; when an agent or Claude file would pass 200 lines, put it into a fitting
  file in docs/instructions) and the skill files (add files when missing, make sure the write succeeds), write in
  English, and carry this out once in this task: update or create a dark mode tag. The placeholder overlay uses
  CYLAnimatedItemView; this core must use its existing default automatic tint logic, and check why it did not tint, to
  adapt to dark mode. Continue to complete the missing points of this pull request's master merge score to prepare the
  merge into master."
- Status: in progress.
  - Cause found, not fixed: `CYLAnimatedItemView`'s automatic tint is on (the core turns nothing off) but declines the
    file. `CYLPlaceholderEmpty.json` (CYLTableViewPlaceHolder `a96b71e7`) has five fills (0, 0, 0) and one (58, 58, 58);
    automatic tints one-color files only (within +-2/255). With that one fill made (0, 0, 0) locally (restored after),
    the cactus took the app tint (blue) in light and dark: it would no longer be black in light mode.
  - Screenshot (iOS simulator iPhone 17 Pro, iOS 26.5, macOS 27, Xcode 27.2, commit 8641bd1, 2026-11-30 NZDT): ![dark placeholder trial](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-sim-iphone17pro-ios265-20261130-dark-placeholder-one-color-trial-at-8641bd1.png)
  - Sent to the CYLTableViewPlaceHolder session; the fix belongs in that file. TODO: pin the fixed commit, screenshot again.
  - Dark mode tag added: `docs/instructions/dark-mode.md`, skill `cyl-dark-mode`.
  - `pod lib lint` passed on `c33dcf2` (the icon and one-search-surface changes).
  - Merge score 45 to 52 of 100: the iOS migration notes (row D1) are in `CHANGELOG.md` (`db36092`).
  - K3, React Native iOS build: the cause is in CYLTabBarController (see the merge assessment); reported, not fixed.
  - TODO (48 points): CYLBadge outside iOS (B4 to B6) and other platforms' tests (V4), Windows session; iOS badge
    settings and demo (B2, B3; B2 waits for a ClassifyMenu that bundles `b4be370c`); a green iOS CI run (V3); the dark
    placeholder fix, iOS 17.5 defects (K2); the React Native iOS build (K3); close the open task log entries (D3).

## DONE (2026-12-09; TODO 2026-11-30): fix the overlay placeholder that is invisible in dark mode, following the agent documents

- Closed (2026-12-09, docs sweep): DONE on iOS (`49464b7`); Android and HarmonyOS moved on to `97b6093b`. docs/instructions/dependencies.md now names the current pins.
- Context: `feat/harmonyos-parity`; `build/plus/preview.png`, dark overlay: only the cactus's ground shadow shows. Cause
  found in the entry "tint the placeholder in dark mode".
- Requirements: fix it as the agent documents say: in the sub-repository that owns the file, then pin it here; no tint
  override in this core.
- Prompt (verbatim): "/private/tmp/xpr/csvc-badge/build/plus/preview.png 修复overlay 暗黑模式不可见 参照agent文档"
- Prompt (English): "Fix the overlay that is invisible in dark mode in this preview image; follow the agent documents."
- Status: waiting for CYLTableViewPlaceHolder. The file-scope rule asks before another repository is read or changed;
  asked on 2026-11-30, the owner chose to give the fix to the CYLTableViewPlaceHolder session. The specification was
  sent to it. The same blob (`0c4ca05f`) is in its iOS, Android, HarmonyOS and mini program packages.
- TODO: after its commit: repin iOS (root, Flutter and React Native `Podfile` and `Podfile.lock`), note the temporary
  pin difference to Android and HarmonyOS in `docs/instructions/dependencies.md`, unit tests, `pod lib lint`, light
  and dark overlay screenshots, a new `build/plus/preview.png`.
- Update (2026-11-30): two changes are needed there, a one-color file and no app tint as the placeholder view's default
  color (the next entry). Its `fa4664a8` has the file only; the second waits for its owner.
- Status: DONE on iOS (`49464b7`). Both changes are in `3c196dd9`. Open: Android and HarmonyOS keep `a96b71e7`.
- Result (2026-11-30): iOS repinned to CYLTableViewPlaceHolder `3c196dd9` at `49464b7`. Unit tests 159/159 and
  `pod lib lint` passed locally. Android and HarmonyOS not repinned. That library's pull request was not merged and its
  CI had not finished when checked.
- Screenshot (iOS Simulator, iOS 27.2): `docs/assets/ios-sim-iphone18pro-ios272-20261130-dark-placeholder-fixed-at-49464b7.png` (2026-11-30, `49464b7`).

## TODO (2026-11-30): the Discover camera icon, the iOS launch screens, and the placeholder's default colors

- Sweep (2026-12-09): DONE on iOS (`49464b7`), items 1 to 4. Left: the fixed gray `CYLScenarioLineIconColor` (CYLTableViewPlaceHolder, owner).
- Context: `feat/harmonyos-parity`.
- Requirements: (1) the iOS Discover example uses the core's viewfinder camera file (the owner permits this example
  change); (2) build and see the three iOS launch screens of `3df4baa`; (3) find why the icon is drawn in light mode
  with the tint seen in dark mode; (4) the cactus reuses CYLAnimatedItemView's default dark mode tint logic, with no
  special customization.
- Prompt (verbatim): "改 Discover 相机”、“验证启动页
检查第三截图为什么白天模式icon也被渲染为暗黑模式对应的tint？/private/tmp/xpr/csvc-badge/build/icons/dm-before-dark.png
仙人掌用什么颜色？ 用应用主色，还是中性色。如果要中性色，需要由占位图库来改。 复用cylanimateditemview 默认暗黑tint 逻辑，无须特殊定制"
- Prompt (English): "Change the Discover camera; verify the launch screens. Check why, in the third screenshot, the icon
  in light mode is also rendered with the tint that belongs to dark mode. Which color for the cactus, the app tint or a
  neutral one? A neutral one needs a change in the placeholder library. Reuse CYLAnimatedItemView's default dark mode
  tint logic; no special customization is needed."
- Status: DONE on iOS (`49464b7`): items 1 to 4. Item 4 came with the repin to `3c196dd9` (the overlay entry above).
  The numbered notes below describe the state before that repin.
  1. Both Discover cameras use the core's `CYLSearchCameraViewfinder` as a template; the animated file on the Discover
     page is unchanged. Unit tests 159/159 and 6/6.
  2. Root example and Flutter example: the launch picture shows in light and dark. React Native example: its storyboard
     compiles with `ibtool`; not seen on screen, the app does not build with the pinned tab bar (merge score K3). All
     three storyboards compile. A build with `CODE_SIGNING_ALLOWED=NO` shows a black launch screen (system log:
     resource validation, security error -67056); check launch screens with a locally signed build.
  3. `CYLPlaceholderView` hands the app tint to `CYLAnimatedItemView` as the subclass color, so both modes were tinted.
     The screenshot sent earlier as the expected result (app tint in both modes) was not the default behavior.
  4. Trial of the default behavior: black in light, white in dark. `fa4664a8` in CYLTableViewPlaceHolder has the
     one-color file only.
- Screenshots (iOS Simulator, iPhone 18 Pro (CYLSearch iOS TODOs), iOS 27.2, Xcode 27.2 (27B52), source `f209be5`,
  2026-11-30): `docs/assets/ios-sim-iphone18pro-ios272-20261130-launch-screens-at-f209be5.png`;
  `docs/assets/ios-sim-iphone18pro-ios272-20261130-discover-core-camera-at-cfe1ae8.png` (2026-11-30, source `cfe1ae8`);
  `docs/assets/ios-sim-iphone18pro-ios272-20261130-dark-placeholder-default-color-trial-at-cfe1ae8.png` (2026-11-30; "today" panels: source `cfe1ae8`; trial panels: source
  `f209be5` plus local Pods edits).
- TODO (the iOS repin is done): CYLTableViewPlaceHolder's owner decides the fixed gray of the
  line icons (`CYLScenarioLineIconColor`).

## TODO (2026-11-30): write how the Discover demo is entered into the example-demos tag

- Sweep (2026-12-09): the documents are done (`c2682ab`, `9bb8543`). Left (owner): keep or remove the extra "Discover" row; a video for the width change during push.
- Context: `feat/harmonyos-parity`. The last panel of `build/icons/cmp-light.png` is the first-level Discover tab.
- Requirements: find the owner's commit record of how the second-level Discover page is entered (with its recording),
  and write the demo into the example-demos tag of the agent files; create the tag when missing.
- Prompt (verbatim): "/private/tmp/xpr/csvc-badge/build/icons/cmp-light.png 关于本截图最后一张，discover 二级页面的进入方式请翻看之前的commit记录，我之前记录过一次如何进入discover页面还附赠过一个视频，描述如何进入，应该是点击一级页面顶部搜索框，搜索框自动调整宽度显示返回按钮，本质还是push支持手势返回。请找到commit记录，并将该演示写进agent文档的example演示tag ，如果没有就新建。"
- Prompt (English): "About the last panel of this screenshot: see the earlier commit records for how the second-level Discover page is
  entered. I recorded it once, with a video: tap the search bar at the top of the first-level page; the bar adjusts its
  width and shows the back button; it is a push and supports the swipe-back gesture. Find the commit record and write
  this demo into the example demo tag of the agent documents; create the tag when there is none."
- Status: DONE (documents). Record: `c2682ab` (2026-11-26), rule 10 of `docs/instructions/example-demos.md`; the video
  is not in the repository. Written: the "Discover demo" section there, a line in the example-demos tag of `AGENTS.md`
  and `instructions.md`, and the `cyl-search-field` skill. Checked on the simulator: tap, push, swipe back, back button.
- Screenshot (iOS Simulator, iOS 27.2): `docs/assets/ios-sim-iphone18pro-ios272-20261130-discover-entry-push-and-back-at-9bb8543.png` (2026-11-30, `9bb8543`).
- TODO (owner): remove the extra "Discover" row or keep it (kept: correct the entry class comment, which says the first
  appearance opens Discover at once; it does not); compare the two animation defects with the video.
- TODO (defects, not fixed): near the end of the swipe back the back button covers the first-level bar's text; during
  the push the bar's width does not change in place.

## DONE (2026-12-09; TODO 2026-11-30): restore the pull request's CI checks and keep closing the merge score's missing points

- Closed (2026-12-09, docs sweep): `01aca73` is on `master`; CI is green; pull request 11 is merged. Left (owner): G4, accepting the breaking changes; no image badge on Android (CYLBadge).
- Context: `feat/harmonyos-parity`, pull request 11; merge score 52 / 100.
- Requirements: find why the pull request shows no CI check and restore the checks; keep completing the missing points
  of `docs/merge-readiness-feat-harmonyos-parity.md` to prepare the merge into `master`.
- Prompt (verbatim): "继续完成本pr合并master评分标准中的missing point为合并到master做准备
检查本pr为什么没有ci检查 恢复ci检查 我需要ci检查"
- Prompt (English): "Keep completing the missing points of this pull request's merge score, to prepare the merge into
  master. Check why this pull request has no CI checks and restore them; I need CI checks."
- CI cause (checked with `gh pr view 11`: mergeable, clean, not a draft, an empty check list): the head commit message
  carried a skip marker. No rule asked for it; the sessions used it for documents-only commits. Fix: the commit message
  checker rejects every such marker, the rule is in `docs/instructions/git.md`, and this commit is pushed without one.
- Status: in progress. CI checks restored at `01aca73`; the superseded run `46344031932` (`cfe1ae8`, no macOS job
  started) was cancelled so that the head's run `46346308901` could start. Score 52 → 66 / 100: B3 (badge demo,
  `8404227`, unit tests 159/159), V4 (Windows evidence judged, reported), D3 (every TODO entry listed).
- Screenshot (iOS Simulator, iOS 27.2): `docs/assets/ios-sim-iphone18pro-ios272-20261130-search-bar-item-badge-at-8404227.png` (2026-11-30, `8404227`).
- TODO (34 points): B4-B6 (18), V3 (6), B2 (4), K2 (3), K3 (3). TODO (owner): G4; the placeholder's default color;
  whether a "hot" picture drawn as a tag icon is accepted instead of an image badge; the extra "Discover" row.
- Update (2026-11-30): the owner's question on the placeholder's default color is closed (label color, `49464b7`).
  Pin consistency (P2, 5 points) is open until Android and HarmonyOS pin the same commit as iOS: score 61 / 100.

## DONE (2026-12-09, superseded; TODO 2026-11-30): close the merge score's remaining defect row (K2)

- Closed (2026-12-09, docs sweep): K2 is 3/3 in the merge assessment (`5ae281a`, `0eb83b6`). Carried forward: on iOS 17.5 the plus title stays gray when the app launches on its tab (CYLTabBarController); a recheck on tab bar 1.100.6 can be done on this Mac.
- Context: `feat/harmonyos-parity`, pull request 11; merge score 61 / 100. Rows owned by the Mac session and not waiting
  for others: K2 only (3 points); V3 waits for the running iOS run.
- Requirements: keep completing the missing points to prepare the merge into `master`. K2 open items: (b) iOS 17.5 black
  behind the first tab's search bar, (c) iOS 17.5 plus title not tinted when selected by launch argument, (d) the back
  button over the first-level text near the end of the swipe back from Discover.
- Prompt (verbatim): "继续完成本pr合并master评分标准中的missing point为合并到master做准备"
- Prompt (English): "Keep completing the missing points of this pull request's merge score, to prepare the merge into
  master."
- Status: in progress. (b) and (c) explained, not fixed; (d) open; K2 stays 0.
  - (b) happens on every launch (four of four settled frames: 16% near-black pixels in the strip around the bar; 3% in
    the trial), not only in one first capture as written before. Cause: the example's first page keeps its view below the
    navigation bar (`edgesForExtendedLayout.remove(.top)`) and nothing paints behind the transparent bar of iOS 17.5.
    Setting the navigation controller view's background removes the black (local trial, not committed).
  - (c) the plus button is selected (`isSelected`, state 4) but its title stays gray when the app launches on its tab;
    selected in code after tab 0 was shown, it is blue. Likely mechanism, from reading CYLTabBarController `e7bb672e`
    `CYLPlusButton+CYLImplementation.swift` line 1373: with no tab title shown selected, the selected color falls back
    to the normal gray. The trial does not prove which fallback runs. Reported to its macOS session.
- Screenshot (iOS Simulator, iOS 17.5, temporary iPhone 15, 2026-11-30, `d8d0081`): `docs/assets/ios-sim-iphone15-ios175-20261130-two-defect-causes-at-d8d0081.png` (2026-11-30, `d8d0081`).
- CI: run `46353158487` (`d8d0081`) failed in Unit tests, `testSearchKeyAndOutsideTouchHidesTheKeyboard` (two asserts
  after the second `showKeyboard()`; the test took 25.2 s there, 1.3 s locally). Not reproduced: 20 of 20 local passes.
  The bar's focus-losing paths on this route are synchronous (its two async calls only take focus), so the test's fixed
  0.3 s wait is the likely cause; not proven. The test now asks for focus until it has it (15 s at most) and asserts it.
  Full local run after the change with a 5 s limit: 159/159. The run was cancelled and replaced by a push.
- TODO (owner): allow the one-line example fix for (b) (an example-only change).
- (d) explained: in a video of one slow swipe on iOS 27.2, UIKit keeps the navigation bar's own back button in place
  while the first-level page, whose search bar spans the full width, slides in below it; the button dissolves when the
  transition finishes and the settled page shows no overlap. No code in `Sources/CYLSearchBar` or the Discover example
  creates or animates that button (searched for back button items and transition animations). K2 scores 3 / 3:
  merge score 64 / 100.
- Screenshot (iOS Simulator, iOS 27.2, 2026-11-30, `0eb83b6`): `docs/assets/ios-sim-iphone18pro-ios272-20261130-swipe-back-system-back-button-at-0eb83b6.png` (2026-11-30, `0eb83b6`).
- TODO: a green iOS run (V3).

## DONE (2026-12-09; TODO 2026-11-30): fix steps for the missing points, and Liquid Glass first examples with a two color gradient

- Closed (2026-12-09, docs sweep): `5ae281a`, `af88fc1` and the ports (`1ddfe459`, `1885ca25`, `6ed87897`, `c476010a`, `3ecc1334`) are on `master`.
- Context: `feat/harmonyos-parity`, pull request 11; merge score 64 / 100 (36 points open; the list in the prompt is
  the earlier one of 39).
- Requirements: (1) the advisor's detailed fix steps for the missing points, in the merge TODO of this pull request;
  (2) example rules in the agent files and skills, and carried out once in this task.
- Prompt (verbatim): "请advisor给出下面的missingpoint的修复建议给出详细步骤，更新到本pr 准备merge到master的todo中还差 39 分

	•	TODO (18 points): 安卓、鸿蒙、小程序改用统一角标组件，等 Windows 和上游。
	•	TODO (6 points): 要合并的那个提交上 iOS CI 通过。
	•	TODO (5 points): 安卓和鸿蒙升级占位图库版本。
	•	TODO (4 points): iOS 角标设置生效。还没有符合条件的上游版本。
	•	TODO (6 points): 剩下的显示问题（3 分）和 React Native iOS 构建（3 分）。
找到本项目instructions 相关文件（可能包含根目录的agent Claude文件instructions 文件， 首先确认下面内容的归类。如果agent Claude文件文件超出每个文件200行限制，则优先放入docs 里的instructions文件夹合适文件，）以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入，并且在本次任务中就执行一次下面的指令：

更新或新增example tag : taglist优先使用液态玻璃样式。cyltabbar优先使用液态样式。允许example点击开关切换扁平与液态，优先展示液态。cyltabbar 对应的视图背景色使用渐变色，渐变色 颜色取 iterm2里的配置，也就是macos正在运行的进程的item2所使用的配置文件中的自定义颜色，主要为两个颜色。请macos获取windows系统转发任务给macos session完成背景色颜色获取。"
- Prompt (English): "Have the advisor give detailed fix steps for the missing points below and put them into this pull
  request's TODO for the merge into master (39 points: 18 unified badge component on Android, HarmonyOS and the mini
  program, waiting for Windows and upstream; 6 a green iOS run on the merging commit; 5 the placeholder repin on Android
  and HarmonyOS; 4 the iOS badge settings; 6 the remaining display defects and the React Native iOS build). Find the
  instruction files and skills, decide where the following belongs (move text to docs/instructions when a file would
  pass 200 lines; add files when missing), write in English, and carry it out once in this task: update or add the
  example tag: tag lists prefer Liquid Glass; CYLTabBar prefers the Liquid Glass style; the example can switch between
  flat and Liquid Glass and shows Liquid Glass first; the views of the CYLTabBar pages use a gradient background whose
  colors come from the custom colors, mainly two, of the iTerm2 profile used by the iTerm2 process running on macOS. The
  macOS session gets the colors for the task the Windows session forwards."
- Colors: `#00033F` and `#00FFBC`, the custom background and text colors of the owner's active iTerm2 profile
  (read on 2026-11-30; only its color values were taken).
- Status (2026-11-30): iOS done, code in `5ae281a`; fix steps in
  [the merge assessment](merge-readiness-feat-harmonyos-parity.md) (31 points open, score 69 after P2). It was committed
  locally while the iOS run 46358833777 ran; that run then passed every job.
- Result: the example shows Liquid Glass first; the "Style" button on the Examples page (user default
  `CYLDemoFlatStyle`) makes the tab bar and the tag lists flat. Unit tests: 161, no failure, iOS 27.2 simulator (two
  runs; two tests are new). The iOS 17.5 black area behind the first tab's search bar is gone.
- Screenshots (iOS 27.2 simulator iPhone 18 Pro, Xcode 27.2):
  `assets/ios-sim-iphone18pro-ios272-20261130-liquid-glass-first-at-5ae281a.png` (2026-11-30, `5ae281a`),
  `assets/ios-sim-iphone18pro-ios272-20261130-flat-switch-at-af88fc1.png` (2026-11-30, `af88fc1`; style set by the launch
  argument) and `assets/ios-sim-iphone18pro-ios272-20261130-style-switch-tapped-at-af88fc1.png` (2026-11-30, `af88fc1`).
  iOS 17.5 simulator iPhone 15:
  `assets/ios-sim-iphone15-ios175-20261130-gradient-behind-search-bar-at-5ae281a.png` (2026-11-30, `5ae281a`).
- Switch, tapped on screen at `af88fc1` (by position: the button's identifier matched two elements): one tap made the tab
  bar, the button's text and the Discover tags flat, a relaunch kept it, a second tap restored Liquid Glass.
- Second fix (`af88fc1`): in the flat style the plus button covered its title; the example now sets
  `CYLPlusButtonCenterYOffset` -16 there. An earlier trial here had wrongly found no effect (its negative values were
  passed as launch arguments and not applied). The SwiftUI host's tab bar takes the style too. Unit tests: 161, no
  failure.
- Seen, not changed: with SVGA tab icons the unselected icons look faint, in the Liquid Glass and in the `default` style.
- TODO: the Windows platforms' ports (rules 11-13); Flutter and React Native iOS. (The light and dark colors were
  confirmed by the owner later on 2026-11-30: see "moving wave gradient" below.)

## TODO (2026-11-30): moving wave gradient; the owner's light and dark backgrounds

- Sweep (2026-12-09): iOS (`91f90d7`) and the five ports done; HarmonyOS has no Reduce Motion API. Left (this Mac): the Reduce Motion toggle on the simulator; the faint shade step under the first tab's search bar on iOS 17.5 dark.
- Context: `feat/harmonyos-parity`, pull request 11, after `4434bc9` (Liquid Glass first and the two color gradient).
- Requirements: update the example tag's documents; the gradient background moves with a wave effect; light mode has a
  pale background and dark mode a deep one, clearly different, and the example changes it automatically when the system
  switches between light and dark. The owner's reference is `build/look/chk-all.png`, a local contact sheet of the flat
  style in light and dark made from the previous task's code.
- Prompts (verbatim), in the order sent:

> 更新example tag ，文档，并 让渐变背景动起来，实现波动效果
> 更新example tag 文档，将目前的配色作为暗黑模式的背景色，白天模式使用本项目icon图片中两个占比最大的色块，在example切换白天黑夜模式时自动更换背景颜色。
> 更新example tag： 需要暗黑模式与白天模式的背景保持区别，否则无法测试白天模式与暗黑模式的背景色与我们组件叠加后的效果。 白天要浅色低，暗黑要深色底。这个是原则，最终想实现的效果参考本图：。/private/tmp/xpr/csvc-badge/build/look/chk-all.png
> 更换你白天模式背景色以下面截图的颜色为准：更新example tag： 需要暗黑模式与白天模式的背景保持区别，否则无法测试白天模式与暗黑模式的背景色与我们组件叠加后的效果。 白天要浅色低，暗黑要深色底。这个是原则，最终想实现的效果参考本图：。/private/tmp/xpr/csvc-badge/build/look/chk-all.png

- Prompts (English):
  1. "Update the example tag and documents, and make the gradient background move, with a wave effect."
  2. "Update the example tag documents: use the current colors as the dark mode background; light mode uses the two
     largest color areas of this project's icon image; the background changes automatically when the example switches
     between light and dark." (The light mode part is superseded by prompt 4.)
  3. "Update the example tag: the dark and light backgrounds must stay different, otherwise the look of our components
     over them cannot be tested in both modes. Light mode needs a pale base, dark mode a deep base. That is the
     principle; the wanted result is shown in this picture."
  4. "Change your light mode background to the colors of the screenshot below, which decides: (prompt 3 again, with the
     same picture)."
- Reading: the latest prompt decides, so the light colors are the ones in the reference picture (not the icon's). Its
  pixels match the code of `5ae281a` in both modes, so the color values do not change.
- Status (2026-11-30): iOS done, code in `91f90d7`; rules 13 (exact stops, owner confirmed) and 14 (waves).
- Result: two Core Animation waves move on each page's gradient and stand still with Reduce Motion. Unit tests: 162, no
  failure, iOS 27.2 simulator. On the simulator: between frames about 2 s apart, 11% of the sampled pixels of the lower
  half changed and none of the upper half (also after a return from the background and after a tab change). With the app
  running, `simctl ui appearance` switched the background both ways in the same process. The app process showed 0.2% CPU
  while the waves moved (one `ps` reading). Reduce Motion is covered by a unit test only, not switched on a device.
- Screenshots (2026-11-30, `91f90d7`, Xcode 27.2):
  `assets/ios-sim-iphone18pro-ios272-20261130-moving-waves-light-dark-at-91f90d7.png` (2026-11-30, `91f90d7`, iOS 27.2
  simulator iPhone 18 Pro) and, on the second platform,
  `assets/ios-sim-iphone15-ios175-20261130-moving-waves-light-dark-at-91f90d7.png` (iOS 17.5 simulator iPhone 15, 2026-11-30 NZDT,
  Xcode 27.2, `91f90d7`).
- Seen, not changed: in dark mode on iOS 17.5 a faint shade step shows under the first tab's search bar, where the
  navigation bar's still gradient meets the page's.
- TODO: rules 11 to 14 on the other platforms (Windows: its platforms; Flutter and React Native iOS: not done); Reduce
  Motion on a device; the faint step on iOS 17.5.

## TODO (2026-11-30): the open rows of the Flutter and React Native reverse tables

- Sweep (2026-12-09): both tables at 99 (`9dca319`). Left: iOS core counterparts of `leadingViewMargins`, `trailingAccessoryViewsMargins`, `goBack`, `listsContent` (new public Swift API, owner).
- Context: `feat/harmonyos-parity` (PR #11). Both forward tables are at 100. The reverse tables (the package's public
  API against the iOS core) are at 75: 102 `TODO` rows (Flutter) and 95 (React Native). Other sessions are working in
  the main checkout, so this task uses its own worktree. The CYLBadge repin of the earlier entry has since been done by
  other sessions (see the pins in `docs/instructions/dependencies.md`) and is not part of this task.
- Requirements: core first. Fix the generator before filling rows: a `TODO: ...` text counts as open, and every hand
  reference must name a declaration of the iOS core or of a pinned sub-repository (CollectionViewClassifyMenu,
  CYLTableViewPlaceHolder, checked in `android/merged/.cyl-deps`). A package member that iOS has gets its counterpart
  (in the forward table when its row is the incomplete one). Wrapper plumbing gets an `N/A` reason for its group. A
  package member the iOS code lacks stays `TODO` and goes to the Mac handoff: a Windows session writes no Swift.
- Prompt (verbatim): "继续按核心层优先补齐剩下的接口"
- Prompt (English): "Continue filling the remaining interfaces, core first."
- Acceptance 100: no `TODO` row in either reverse table, each counterpart checked against the iOS sources and each
  `N/A` reason true; the forward tables stay at 100; every generator's `--check` and the table tests (with new tests
  for the two generator fixes) pass; pushed; the API alignment check passes in CI. 60: at most 20 open rows in each
  table, each open row explained, with the same checks.
- Status (2026-11-30, Windows): PARTLY, code in `9dca319`. 60 is met, 100 is not: both reverse tables are at 99, with
  2 open rows each, and all 4 are members the iOS code lacks (Flutter `CYLSearchBarView.leadingViewMargins` and
  `trailingAccessoryViewsMargins`; React Native `CYLSearchBarHandle.goBack` and `CYLSearchViewState.listsContent`).
  They are core work for a Mac session (handoff section 8).
- Rows: Flutter 402 counterpart, 4 `N/A`, 2 `TODO` of 408; React Native 349, 31, 2 of 382. Many counterparts are
  ClassifyMenu's and CYLTableViewPlaceHolder's iOS names. The hand entries were written from the sources; the script
  checks that each name is declared (a sub-repository name: in a file that declares or extends its type), not that the
  two sides behave alike.
- Fixed on the way: a `TODO:` text now counts as open; a hand reference that is not declared fails; the private name
  `CYLSearchNavigationBar._` left the table; the forward rows of the history calls name the page's calls again; two
  Dart comments no longer claim iOS properties that do not exist.
- Checks (Windows): the table tests 9 passed with the pinned sub-repository checkouts (8 and 1 skipped without them,
  as in CI); every forward table still 100 with `--check`; public API comments OK. No package build or test run: the
  only package change is in Dart comments.
- Second prompt, received during this task (verbatim): "继续完成本pr合并master评分标准中的missing point为合并到master做准备".
  Not worked on here beyond listing this entry for row D3: the entry "the Windows rows of the merge assessment, fifth
  round" has the same prompt, and its session had uncommitted changes in the main checkout.

## DONE (2026-11-30): the merge score from session github-7c: keep row D3 true

- Context: `feat/harmonyos-parity` (PR #11), [merge assessment](merge-readiness-feat-harmonyos-parity.md) at 69 / 100.
  The open Windows rows are B4-B6, which the entry "the Windows rows of the merge assessment, fifth round" claims; its
  session had uncommitted example changes in the main checkout. This session stays out of that work and needs no build.
- Prompt (verbatim): "继续完成本pr合并master评分标准中的missing point为合并到master做准备"
- Prompt (English): "Continue with the missing points of this PR's merge-to-master score, to prepare the merge."
- Requirements: row D3 holds only while every entry headed `TODO` is listed with its open items. Add the missing ones,
  correct what became stale in the rows and notes this session wrote or closed, and change no score.
- Acceptance 100: a comparison of the headings with the list finds no entry headed `TODO` without a row; the stale
  rows say which commits closed their items; pushed. 60: every entry headed `TODO` has a row.
- Status: DONE (2026-11-30), score 100. Rows 49 and 50 added (the fourth and fifth round entries); rows 23 and 25 now
  name the commits that closed their items; the repin entry has a dated correction. A comparison of the headings with
  the list finds no entry headed `TODO` without a row. One row has no such heading: row 29, headed `DONE` on purpose.
  No score changed. Check again at the freeze (step 13).
- The prompt was sent a second time during this task. Seen then, for the session of the fifth round: ClassifyMenu
  `feat/harmony` `340ba56a`, read in the dependency checkout, pins CYLTabBarController `8ef055f0`, which contains
  `a2bb8681` (target condition 3). Its Android tag button, HarmonyOS tag button and mini program tag button name
  CYLBadge. A name search of `cylbadge` Android at `8ef055f0` found no image badge call, which row B4 waits for; this
  is not proof that none exists. Its iOS CI (condition 2) was not checked, and nothing was built.


## DONE (2026-12-09, superseded; TODO 2026-11-30): merge readiness, recheck the pin target and the gates

- Closed (2026-12-09, docs sweep): V3 is met and pull request 11 is merged. Carried forward: the Android `badgeContentInsets` default is `4,0,4,0`, iOS and HarmonyOS use 4 on every edge (UNVERIFIED whether intended).
- Context: `feat/harmonyos-parity`, pull request 11, merge score 69 / 100 at `992304e`.
- Requirements: keep closing the missing points of the merge score, to prepare the merge into master.
- Prompt (verbatim): "继续完成本pr合并master评分标准中的missing point为合并到master做准备"
- Prompt (English): "Keep completing the missing points of this pull request's merge score, to prepare the merge into
  master."
- Found so far: CollectionViewClassifyMenu `7f226175` has a green iOS run (46379212617) and bundles CYLTabBarController
  `8ef055f0` (contains `a2bb8681` and `b4be370c`). The pinned `fd5b804a` has a green iOS run too (46310672599).
- Also: the unit test `testSearchKeyAndOutsideTouchHidesTheKeyboard` failed in the CI run of `8c7b1d5` (46403479362);
  its first focus now waits as its second one does. Local run on the iOS 27.2 simulator: 162 tests, 0 failures.
- Result (2026-12-01): iOS moved to CYLTabBarController `e4647950` with CollectionViewClassifyMenu `5d40c0c7`. Local:
  unit tests 162 / 162 three times, `pod lib lint`, React Native and Flutter iOS simulator builds (not launched), React
  Native `tsc`. Merge score 66 / 100: K3 +3, P1 −6 until the other platforms move.
- Later on 2026-12-01: React Native iOS launched at `75f39a67` (K3). B2 done in `ff878571`: unit tests 163 / 163 three
  times, `pod lib lint`, screenshot. Score 70 / 100.
- Not verified: the React Native and Flutter iOS examples were not rebuilt at `ff878571` (a core change after their
  builds at `75f39a67`). Parity item for the Windows ports: the iOS default `badgeContentInsets` is now 4 on every edge.
- After the Windows sixth round (pushed up to `d8cd98f`): P1, B4 and B5 scored, 89 / 100. Decided with the `advisor` tool
  from each row's criterion and "Done when"; the owner can overrule it. B5's text item defect is outside K2's criterion.
- The `f9b48bca` iOS run was canceled while all its macOS jobs were queued, so that `bd0670fa` could start (owner's
  written rule). `75f39a67`, `bd0670fa`, `6b100ba`: hosted runners did not pick up jobs; one network failure in the
  dependency fetch. No code failure was seen.
- Process: after a session context summary `docs/instructions/git.md` was not read again before `ff878571`,
  `f9b48bca` and `bd0670fa`. It was read in full afterwards; the three messages pass
  `scripts/check-commit-message.sh`, carry the author line and no `Co-Authored-By`.
- B6 scored after the Windows screenshot (`d0a59e0`), 94 / 100. On the Mac at `d0a59e0`: mini program 189 / 189 after
  `npm run sync-example` (without it 8 tests fail on missing generated files). Local `Example build and analyze` job at
  `9677cc6`: both pass, 0 warnings in `Sources/`.
- Freeze: this is the last commit. V3 is the `iOS` run on it; its ID is not written back (merge assessment, step 14).
- Open: V3.
- Decided by the advisor: move iOS to ClassifyMenu `5d40c0c7` with CYLTabBarController `e4647950` now. Basis: the "Target"
  paragraph of the merge assessment and CollectionViewClassifyMenu's `docs/instructions/testing.md`, "Local first, GitHub
  CI last". The owner can overrule it.
- Status: PARTLY.

## DONE (2026-12-09, superseded; TODO 2026-11-30): sync the tab bar fix to the Windows platforms

- Closed (2026-12-09, docs sweep): replaced by `f6490bb` and the non-iOS pin `6009bbe4`, which contains the fix `56178042`. Left (Windows session): the tab bar seen on screen at that pin; the HarmonyOS dark screenshot.
- Context: `feat/harmonyos-parity` (PR #11). At CYLTabBarController `e7bb672e` the HarmonyOS tab icons render
  black-filled. The fix is `56178042` (HarmonyOS only: `CYLTabBarController.ets`, `CYLAnimatedItemView.ets`). This
  supersedes the same day's round 5 answer to keep the pin until a target version.
- Requirements: pin a commit that has the fix on the Windows-owned platforms, re-sync the copies with the sync scripts
  (no hand patches), build and test, check the HarmonyOS tab bar in light and dark.
- Prompt (verbatim): "同步标签栏修复"
- Prompt (English): "Sync the tab bar fix."
- Acceptance: 60 = HarmonyOS builds with the fix, its tests pass and the tab icons render their tint on the emulator.
  100 = also every Windows platform on one commit that CollectionViewClassifyMenu pins too, built and tested, iOS moved
  by the macOS session, CI green.
- Pins: Android, HarmonyOS, Flutter and React Native at `e46479509771b006e291576fafeb70288a8ba521` (open PR 824 head,
  with `56178042`). The mini program stays at `e7bb672e` (reason in `docs/instructions/dependencies.md`). iOS keys,
  Podfiles and lockfiles are unchanged. `fetch-cyltabbar.sh` now reads the iOS key on macOS only; before, it also
  overrode the shared key on Windows.
- Verified (Windows): HarmonyOS 57 / 57 on the Mate 70 Pro emulator, tab icons tinted in light and dark; Android app
  19 / 19, `:cylsearch` 165 / 165, `assembleDebug`; Flutter example tests 13 / 13 and debug APK; React Native Jest
  48 / 48, `tsc`, x86_64 debug APK from a short copy (`C:\w\csrn`, 260 character limit); mini program 189 / 189.
- Build notes: after the commit change, Flutter and React Native first failed to compile `cyltabbar` with unresolved
  references; with `-P kotlin.incremental=false` (React Native: `-Pkotlin.incremental=false`) both build, so a stale
  Kotlin incremental cache is the likely cause. A `CYL_TABBAR_DIR` environment variable makes Gradle and the mini
  program sync read that folder's working tree instead of the pin.
- Not checked: the tab bar on screen on Android, Flutter and React Native at the new commit; CI.
- Held: the macOS session reports that pushing this pin now fails merge row P1 (6 points), because no
  CollectionViewClassifyMenu commit bundles `e4647950` (`7f226175` and `b886d532` bundle `8ef055f0`, which lacks
  `56178042`). It asked ClassifyMenu to bundle a commit that has the fix. Whether to push now is the owner's decision.
- Owner's answers (2026-11-30): hold the pin push until CollectionViewClassifyMenu bundles a commit with the fix;
  fix the HarmonyOS dark flat bar now and retest it.
- The pin commit is not on this branch: it is kept locally as `refs/parked/tabbar-fix-pin` (`8da5616`), so the pins on
  the branch are still `e7bb672e`, and the pin notes above describe that commit. The macOS session then reported that
  ClassifyMenu `5d40c0c7` bundles `e4647950` (its GitHub iOS run was cancelled, so not yet green) and that all
  manifests move together after its owner decides the timing. A later pin may differ and has to be built again.
- Dark flat tab bar, fixed in the example (`EntryAbility`: `cyl_updateColorMode` in `onCreate` and
  `onConfigurationUpdate`). Why the example and not the core: CYLTabBarController requires the host ability to report
  the color mode (its `CYLColorModeStorageKey` comment), and the example never did. Retest at the branch's pin
  `e7bb672e` (2026-12-01, Mate 70 Pro emulator): 57 / 57; the bar followed a live switch to dark and back, a cold start
  in dark, and a style switch in dark. No stitched screenshot yet.
- Score: 60 / 100.
- Status: pins built and tested, push waiting for CollectionViewClassifyMenu and the macOS session's timing.

## DONE (2026-12-01; TODO 2026-12-01): mini program AppID and Windows sessions in the example tag

- Context: `feat/harmonyos-parity`, pull request 11. The `example-demos` tag is the example tag of the agent files.
- Requirements: write into the example tag (create one only if missing), in English, where the WeChat mini program AppID
  is stored locally, that it is the AppID to use, and that macOS sessions forward mini program work to Windows sessions.
- Prompt (verbatim): "写进agent example相关tag， 没有就新增， 微信小程序appid 本地存储路径在 这里， macos请转发给windows session完成小程序开发， > C:\w\cvcm-b\CrossPlatform\wechat-miniprogram\project.private.config.json APPID 用这个里面的，全英文"
- Prompt (English): "Write this into the example-related tag of the agent documents; create the tag when there is none. The local file that stores the WeChat mini program AppID is here; macOS, please forward mini program development to the Windows session to complete: `C:\w\cvcm-b\CrossPlatform\wechat-miniprogram\project.private.config.json`. Use the AppID in this file. All in English."
- Acceptance: 100: rules 15 and 16 in `docs/instructions/example-demos.md`, one line under `example-demos` in both
  `AGENTS.md` and `instructions.md`, each file at most 200 lines, no AppID value in any tracked file. 60: the rules
  are in the tag file.
- Status: 100 / 100. Documents only: the AppID file was not opened, and no mini program build or run was part of this.

## DONE (2026-12-09, superseded; TODO 2026-12-01): the Windows rows of the merge assessment, sixth round, move to the new pin pair

- Closed (2026-12-09, docs sweep): pull request 11 is merged and V3 is met. Carried forward: the HarmonyOS badge over the first character of a text-only item (fix in `6009bbe4`, never seen; DevEco); no image badge on Android.
- Context: `feat/harmonyos-parity` (PR #11). Merge score 66 / 100. The macOS session moved iOS to
  CYLTabBarController `e4647950` with CollectionViewClassifyMenu `5d40c0c7` (`75f39a6`). Open Windows rows: P1 (6) and
  B4-B6 (18). Earlier entries of this day and of 2026-11-30 cover the fifth round and "sync the tab bar fix".
- Requirements: move every Windows manifest to the pair, build and test each platform, draw the search bar badges
  through CYLBadge (assessment step 5), add the API break to `CHANGELOG.md`, record evidence in the assessment's
  Windows section without changing scores.
- Prompt (verbatim): "继续完成本pr合并master评分标准中的missing point为合并到master做准备"
- Prompt (English): "Keep completing the missing points of this pull request's merge score, to prepare the merge into
  master."
- Owner's answers (this round): move the pins and push once the local tests pass; the Android "hot" image badge becomes
  a CYLBadge text badge "hot" for now, with the image kept as a gap (the Mac decides whether that meets B4); read-only
  access to CYLTabBarController and CollectionViewClassifyMenu; the build environments outside the project
  (`C:\cylbuild\harmonyos`, `C:\w`, Android SDK, emulator and Gradle cache, DevEco Studio and its emulator, Flutter,
  WeChat DevTools).
- Acceptance: 60 = every Windows manifest at the pair, builds and unit tests pass on Android, HarmonyOS and the mini
  program, pushed. 100 = also B4-B6 met with a clean search, Flutter and React Native Android built, labeled
  screenshots per platform, CI green.
- Status (2026-12-01): PARTLY, 92 / 100 (acceptance 60 met; 100 not). Pins and badge drawing `f6490bb`, demo item
  `bd02d07`, Android badge clipping fix `0c5b6fc`, pushed up to `d8cd98f`; then the mini program screenshot (the owner
  allowed reading the AppID file in this round; the git-ignored local config already held the same AppID, so no file
  changed). Results and screenshots: the merge assessment, "Windows evidence, sixth round". It also holds the result of
  the "sync the tab bar fix" entry's pin move. The macOS session scored P1, B4 and B5 at `9677cc6` (89 / 100).
- TODO (5 points): HarmonyOS, the badge of a text only item covers its first character (CYLTabBarController; its
  session **reported** a fix in `c262d60a`, outside the pinned pair, not checked here).
- TODO (3 points): a green iOS run on the branch head (macOS session).
- Follow-up outside the score: no Android image badge; "hot" is a text badge.

## README: core feature demo screenshots (2026-12-03, owner)

- Status: TODO.
- Prompt (verbatim): "更新readme增加必要核心功能演示截图"
- Prompt (English): "Update the README and add the necessary demo screenshots of the core features."
- Context: the README screenshot section shows commit 9735f79 (2026-11-12, before the Swift core and the 0.1.0 release). Plan: run `scripts/example-screenshots.sh` on the own simulator (iPhone 18 Pro, CYLSearch iOS TODOs, iOS 27.2) at the release commit, pick the core feature screens (search bar moves into the navigation bar, suggestions, tag style, multiple mode), crop and stitch one image top to bottom, upload it and the originals to the image repository (`CYLSearchViewController/docs/assets/`), label them (platform, host, simulator, SDK, commit, time) and replace the README block.
- TODO: everything above (0 of 5 steps).

- DONE 2026-12-03: README core feature screenshots (README "Screenshots"): one stitched image of three screens, original pixels, labeled, in the image repository (commit `b3fa09d` there). Captured on iPhone 18 Pro, iOS 27.2, Xcode 27.2, master `5a9a1368`; PlaceHolder came from a local shallow clone of its pinned commit because cloning the main repository drops (same sources).


## DONE (2026-12-04): English handover document in `docs/todo/20261201`

- Context and branch: `docs/handover-20261201`, from `feat/example-spm` (pull request 25, the one open pull request).
- Prompt (verbatim; the sentence about the owner's personal situation and the closing clause about forwarding the link are left out):
  "我要把这个项目的开发工作交给下一个同事，请你写一份全英文交接文档。放进docs的todo文件夹，如果没有就新建。在todo 文件夹下新建一个文件夹，文件名规则为 ： 年月第几周 ，举例说明：20261104 表示2026年11月的第四周。首先你要查到我们现在在本月的哪一周，然后再新建文件夹。如果该文件夹已经存在则无须新建文件夹。文件夹新建好后创建文档，注意这个文件夹下只能有一个文件，你如果发现已经有文件，你要进入文件追加内容，而非再新建文件。文档名为本次交接任务的重点todo项的提炼内容总结，需要标题告诉下一个同事，你接下来重点做什么。文档内容要写入目前项目所有todo。并要求advisor对目前项目进度打分，以及距离发布标准，百分制打分，能得多少分以及miss point在哪里。事无巨细，todo 重大缺陷，还没做决定的一些问题都要记录下。给出表格，第一列 本项目所有处于open 状态的分支地址，第二列以及每个分支的进度百分比评估，第三列todo项。再给出表格，本项目中所有bug 列表，以及为什么没有修，以及修复计划，修复思路，以及相关文档地址。立即推送到本分支。由于仅仅是文档，修复，没有代码风险。文档好后，把基于分支的，我能直接访问的GitHub https开头的链接发给我。"
- Prompt (English): Write an all-English handover document in `docs/todo/<year month week>` (one file per folder; append when it
  exists), titled with what the next colleague does first, holding every TODO, the advisor's score against release standard with
  missing points, a table of open branches (address, percentage, TODO), a bug table (why not fixed, plan, approach, documents) and
  open decisions; push it and send the GitHub link.
- Acceptance: 100 = all of the above pushed and the link opens; 60 = document pushed with scores and both tables.
- Result: [the handover](todo/20261201/Next-Green-CI-Release-0.1.1-NonIOS-Pins-By-Tag-Publish-Decision.md). Limit: inline TODO words
  in documents were not reviewed line by line.

## DONE (2026-12-04): commit all local-only work and record it in the handover

- Branch: `docs/handover-20261201` (pull request 26).
- Prompt (verbatim): "提交所有本地未提交的内容，提交pr，并加入交接文档。标注todo"
- Prompt (English): "Commit everything not yet committed locally, open a pull request, add it to the handover document, mark TODOs."
- Acceptance: 100 = every local-only change is on GitHub or listed with the reason; 60 = the uncommitted changes are on GitHub.
- Result: section 10 of the handover; three patches in `docs/archive/20261201/`. Binary `.svga` files and the screenshot are not
  committed. TODOs are in section 10.

## Windows: release RAM run of 2026-12-08, Android emulator-5558 not restarted (DONE 2026-12-08, see the netsimd entry below)

- Branch: `docs/release-ram-windows-2026-12-08`.
- Prompt (English): "Run the Windows chapter of the Release RAM document: close Obsidian, Android Studio, Chrome and Edge, restart the file browser, close the inactive emulators, restart the emulators this task needs."
- Acceptance: 100 = the apps closed, the explorer restarted, both emulators restarted, the other sessions told; 60 = HarmonyOS restarted and the others told what failed.
- Result (60): explorer and HarmonyOS done; `emulator-5558` does not boot (record in `docs/Release-RAM.md`, "Test record (2026-12-08, Windows)"). Other sessions were told it is partial.
- DONE: the cause was a hung `netsimd` (fixed in pull request 43, `cf6b18b3`); the sessions were told (see below).

## TODO (2026-12-06): static code for the Windows platforms, tested later in one batch

- Sweep (2026-12-09): pull request 31 is merged (`f172ae81`). Left: the owner's run of steps 2 to 5 (step 4 needs DevEco); tab bar by tag in the resolvers and `check-nonios-pins.sh` in CI (owner); the move to tab bar 1.101.1 is draft pull request 42.
- Branch `chore/static-nonios-repin`, from `docs/pag-first-frame` (pull request 30), pull request based on it.
- Prompt (verbatim): "静态编写代码，等符合测试条件时一次性测试。一次性交付合适session进行测试任务。无须等待ci结果，无须等待其他session处理。代码编写优先，测试 CI放最后统一处理。请advisor制定测试条件满足的标准，并请sonnet执行代码编写与测试任务。继续:能做的是把这些平台的代码也静态写出来,但全是标记未验证 静态编写代码完成我手动验证"
- Prompt (English): "Write the code statically; test everything in one batch when the test conditions are met; hand testing to a suitable session once. Do not wait for CI or other sessions. Code first, tests and CI last. The advisor sets the standard for the test conditions and Sonnet writes the code and runs the tests. Continue: write these platforms' code statically too, all marked unverified; after the static code is done I verify it by hand."
- Acceptance: 100 = the code is written, the static gates are met and the owner's run passes; 60 = code written and static gates met, owner's run listed.
- Status: CODE WRITTEN, UNVERIFIED (static). Score 60. The advisor was rate-limited: the standard is Sonnet's. Details and the owner's run: section 11 of docs/todo/20261201/Next-Green-CI-Release-0.1.1-NonIOS-Pins-By-Tag-Publish-Decision.md.
- TODO: the owner's run; the by-tag resolvers (owner decision); `1.100.6` once ClassifyMenu bundles it.

## TODO (2026-12-08): rename the pub.dev package flutter_cylsearch to cyl_search_view_controller (package name only)

- Context: branch `feat/rename-cyl-search-view-controller` (pull request 39), from `master` `c6b00dd1` (release 0.1.2).
  `flutter_cylsearch` 0.1.2 is on pub.dev (first version, by hand, 2026-12-08). pub.dev cannot rename, so a new package is published
  and the old one is discontinued. Next tag `0.1.3` (pub.dev version = tag). The package depends on no cyl Dart package; the example
  keeps its `flutter_cyltabbar` git dependency until `cyl_tab_bar_controller` answers 200 on pub.dev.
- History: a first prompt asked for a full rename (folder, Kotlin package, plugin classes, channels, example ids); the owner then
  narrowed it ("this time change only the package name, not the code"). The full rename was discarded before any commit.
- Requirements (second prompt, the one that applies):
  1. Change only strings that ARE the package name: `pubspec.yaml` `name:`; `package:flutter_cylsearch/` imports (lib, test, example)
     and asset lookups `package: 'flutter_cylsearch'` (none exist); iOS `ios/cyl_search_view_controller.podspec` (file name, `s.name`,
     `source_files`), SwiftPM folder `ios/cyl_search_view_controller/`, package name, product `cyl-search-view-controller`, target and
     `Sources/cyl_search_view_controller/` (Flutter's GeneratedPluginRegistrant.m does `@import <package name>;`); release.yml and
     publish scripts (pub.dev URLs), README install line, CHANGELOG migration note, docs.
  2. Do NOT change: Kotlin package and folders, Gradle namespace, plugin class names, pubspec `package:`/`pluginClass:`, channel and
     view-type strings, Dart file names, the repository folder `CrossPlatform/flutter_cylsearch`, example app ids.
  3. Publish (owner approves each outward step): after the merge, first version by hand (`dart pub publish`); owner turns on automated
     publishing at https://pub.dev/packages/cyl_search_view_controller/admin (repository ChenYilong/CYLSearchViewController, tag
     pattern `{{version}}`, require environment off); tag the same version (release.yml skips a version already live); owner marks
     `flutter_cylsearch` discontinued, suggested replacement `cyl_search_view_controller`. Then message mac/CYLTableViewPlaceHolder
     with the version and commit.
- Prompt (verbatim, Chinese line first): "命名一致性，本次，只改包名，不改代码。" (English: "Naming consistency; this time, change only
  the package name, not the code.") followed by the English order "Rename the pub.dev package flutter_cylsearch to
  cyl_search_view_controller. [...] When https://pub.dev/api/packages/cyl_search_view_controller returns 200, message
  mac/CYLTableViewPlaceHolder with the version and commit." (full text in the session; the requirements above list every item).
- Acceptance (100): a copy of only the package folder in a fresh app (path dependency): `flutter clean && flutter build apk --debug`
  and `flutter build ios --simulator --no-codesign` build; the app on this session's own simulator renders the search page; `flutter
  pub deps` shows no `flutter_cylsearch`; `flutter pub publish --dry-run` 0 warnings; local CI cheap checks before every push; then
  the publish steps and the message. (60): the builds, the simulator run and the dry run pass, the pull request is green.
- Decision (agent, 2026-12-08): pub's validator warns when no `lib/<package name>.dart` exists, which the order's "0 warnings" needs
  while "do not change Dart file names" forbids renaming `lib/flutter_cylsearch.dart`. Added `lib/cyl_search_view_controller.dart`,
  a one-line re-export; the old file is unchanged and still importable.
- Status (2026-12-08): edits done. Fresh app (`$TMPDIR/rename-check`, package folder copied without example): APK built, iOS
  simulator app built; on this session's simulator "CYLSearch rename-check" (iPhone 17 Pro, iOS 27.2) the native search page renders
  and `controller.history()` returned `[Swift]` through the view channel (no MissingPluginException); simulator stopped after the
  run. `flutter pub deps`: `cyl_search_view_controller 0.1.3`, no `flutter_cylsearch`. Package tests 70 passed, example tests 13
  passed, analyze clean (package and example). Local checks: shellcheck, actionlint, licenses, public API comments, podspec parity,
  API alignment generators (no table drift), screenshot labels: pass. TODO: the screenshot is local only (not stitched into the image
  repository yet); dry run 0 warnings after the commit; CI; the publish steps.

## TODO (2026-12-08): rename the Maven Central artifactId cylsearch to cyl-search-view-controller

- Context: same branch, pull request and tag as the Flutter rename above (one release, next tag `0.1.3`). Central cannot rename or
  delete a component, so `io.github.chenyilong:cyl-search-view-controller` is published as a new coordinate; `cylsearch` 0.1.2 stays
  there; no relocation POM. groupId, Gradle module names (`:cylsearch`, `:classifymenu`, `:placeholder`), Kotlin packages,
  namespaces and all code stay unchanged: package names only.
- Requirements (owner's order 2026-12-08, naming consistency): artifactId = kebab-case of the iOS pod name, `cyl-` prepended when the
  pod name lacks CYL. Table: `cyltabbarcontroller-utils|-badge|-animateditem` -> `cyl-utils|cyl-badge|cyl-animated-item`;
  `cyltabbarcontroller(-pages)` -> `cyl-tab-bar-controller(-pages)`; `classifymenu` -> `cyl-collection-view-classify-menu`;
  `cyltableviewplaceholder(-refresh)` -> `cyl-table-view-place-holder(-refresh)`; `cylsearch` -> `cyl-search-view-controller` (this
  repository, last); `cyl-dealloc-block-executor-*` unchanged.
  1. `artifactId =` in `android/merged/cylsearch/build.gradle.kts`.
  2. Every `io.github.chenyilong:<old>` dependency string: Gradle, the Flutter and React Native Android halves, examples.
  3. Dependency substitution rules (a stale rule fails silently).
  4. Publish scripts (Central gates: sibling checks, skip URLs, bundle checks), README install lines, docs, CHANGELOG migration note.
- GATE: the dependencies on `classifymenu`, `cyltableviewplaceholder(-refresh)` (and the tab bar artifacts under them) switch to
  the new names only when `https://repo1.maven.org/maven2/io/github/chenyilong/<new>/maven-metadata.xml` returns 200 for each, never a
  mix of old and new (duplicate classes). Checked 2026-12-08: every new name is 404; the old ones `classifymenu`,
  `cyltableviewplaceholder`, `cyltabbarcontroller-animateditem` and `cylsearch` are 200. `sh scripts/check-maven-gate.sh` prints the
  state.
- Prompt (verbatim, English): "Rename the Maven Central artifactId cylsearch to cyl-search-view-controller. Owner's order 2026-12-08:
  naming consistency, same rule as the Flutter rename; THIS TIME change only package names, not code. [...] When
  https://repo1.maven.org/maven2/io/github/chenyilong/cyl-search-view-controller/maven-metadata.xml returns 200, message
  mac/CYLTableViewPlaceHolder with the version and commit." (the requirements above list every item.)
- Acceptance (100): (1) `git grep -nE 'cylsearch[":]|classifymenu[":]|cyltableviewplaceholder|cyltabbarcontroller-'` finds only
  CHANGELOG history and the migration note (Gradle module paths such as `:cylsearch` are module names, not artifacts, and stay: the
  pattern cannot be met literally, so the check is on Maven coordinates, `io.github.chenyilong:<old>`); (2) the staging bundle,
  unzipped: no POM names an old artifactId and the POM's own artifactId is `cyl-search-view-controller`; (3) a fresh consumer Gradle
  project on the new coordinates through mavenLocal: `./gradlew :app:dependencies` shows no old coordinate and the build passes; unit
  tests pass; local CI cheap checks pass before every push. Then, with the owner's approval of each outward step: tag after the merge,
  USER_MANAGED upload, the owner presses Publish; message mac/CYLTableViewPlaceHolder when the metadata URL answers 200.
  (60): the own artifactId, Flutter and React Native dependency strings, the substitution rules for it and the scripts and docs are
  changed, the bundle check (2) passes; the gated names wait for the gate.
- Status: started 2026-12-08.
- Result (2026-12-08, Windows, JDK 17, Gradle 9.4.1; step 1 of the gate only, 60 of 100): `./gradlew -PcylPublish=true
  -PcylVersion=0.1.3 :cylsearch:publishReleasePublicationToStagingRepository :cylsearch:publishReleasePublicationToMavenLocal` passes
  (3 min); the POM's own artifactId is `cyl-search-view-controller`, the `.module` file has no `cylsearch` module, the only `cylsearch`
  text left is the resource path `META-INF/cylsearch/LICENSE.material-design-icons`. A fresh consumer project (AGP 9.2.1, only
  `implementation("io.github.chenyilong:cyl-search-view-controller:0.1.3")`, mavenLocal limited to that module) builds
  (`:app:assembleDebug`) and `:app:dependencies` shows no `cylsearch`; it shows the siblings under their old names
  (`classifymenu`, `cyltableviewplaceholder(-refresh)`, `cyltabbarcontroller-*`), as the gate says, so acceptance (3) "no old
  coordinate" is NOT met yet. The consumer needs `https://jitpack.io` for `cyl-dealloc-block-executor-core:1.4.0` (known, see
  docs/Publishing-Platforms.md). `:cylsearch:testDebugUnitTest`: 166 tests, 0 failures. The bundle zip step of
  `scripts/publish-android.sh` was not run (it needs python3, not installed on this machine); the new POM checks in the script were
  not run either, only their patterns were read against the POM.
- TODO: (a) when `sh scripts/check-maven-gate.sh` prints `live` for every line: switch the sibling dependencies, the
  `cyltabbarcontroller-*` substitution rules, `android_prerequisites` and the README line in one commit, rerun the bundle and the
  consumer checks (2026-12-09: `cyl-animated-item`, `cyl-badge`, `cyl-utils` answer 200; `cyl-collection-view-classify-menu`
  and `cyl-table-view-place-holder(-refresh)` still 404, so still gated); (b) moot: 0.1.3 and 0.1.4 are on Central (DONE);
  (c) DONE: tags `0.1.3` (1fe4124d) and `0.1.4` (5e189f8f), Central metadata lists both (2026-12-09); (d) DONE 2026-12-09: sent
  to mac/placeholder (the name mac/CYLTableViewPlaceHolder is not listed), not confirmed read.

## TODO (2026-12-08): package names consistent across all registries (npm, ohpm; with the pub.dev and Maven entries above)

- Context: same branch `feat/rename-cyl-search-view-controller`, pull request 39, one tag `0.1.3`. This prompt replaces the
  Flutter-only and Maven-only prompts: the pub.dev rename (entry above, done on this branch) and the Maven rename (entry above,
  commits 078b6667 and 596dd05b) stay; npm and ohpm are added here. Gate state 2026-12-08: every new upstream name answers 404
  (Maven cyl-collection-view-classify-menu, cyl-table-view-place-holder(-refresh), cyl-animated-item, cyl-badge, cyl-utils,
  cyl-tab-bar-controller(-pages); npm cyl-table-view-place-holder-miniprogram, cyl-collection-view-classify-menu-miniprogram), so
  every upstream dependency keeps its old name until each answers 200 (never a mix).
- Requirements: rule = the iOS pod name with "cyl" prepended if missing; pub.dev snake_case, Maven and ohpm kebab-case, npm kebab-case
  plus `-react-native` | `-miniprogram` | `-harmonyos`. This repository: pub `cyl_search_view_controller`, Maven
  `cyl-search-view-controller`, npm `cyl-search-view-controller-miniprogram` (was `cyl-search-miniprogram`) and
  `cyl-search-view-controller-react-native` (was `react-native-cylsearch`, unpublished), ohpm `cyl-search-view-controller` (was
  `cylsearch`, unpublished). Change only strings that are a package name (manifests, imports, dependency keys, usingComponents
  paths, autolinking, workflows, README, docs, CHANGELOG migration note); no code. Out of scope: RN podspec/SwiftPM names
  (Cylsearch), HarmonyOS module folders and module.json5, the Swift mirror, example names. Publish with the owner's approval of each
  step; old names: pub.dev discontinued, npm deprecated (`npm deprecate cyl-search-miniprogram "Renamed to
  cyl-search-view-controller-miniprogram"`), Maven no new versions. Then message mac/CYLTableViewPlaceHolder with every new name,
  version and the commit.
- Prompt (verbatim, English): "Package-name consistency across ALL registries, owner's order 2026-12-08: THIS TIME change only
  package names, not code; uniformity ranks above compatibility. This prompt REPLACES the earlier Flutter-only and Maven-only
  prompts; [...] When done, message mac/CYLTableViewPlaceHolder with every new name, version and the commit." (full text in the
  session; the requirements above list every item).
- Acceptance (100): git grep for every old name of this repository finds only CHANGELOG history and the migration note (upstream old
  names stay until their gates open); Flutter fresh app (done, entry above); Maven staging POMs name no old artifactId and a fresh
  mavenLocal consumer is clean; npm: `npm pack` into a fresh RN app that builds Android and iOS; mini program `npm test`; HarmonyOS
  build or forwarded to the Windows session (UNVERIFIED until it reports); local CI cheap checks before every push. (60): the renames
  pushed, mini program tests and the Flutter and Maven checks pass, the RN and HarmonyOS builds listed as UNVERIFIED.
- Status: in progress. npm and ohpm names renamed (mini program `cyl-search-view-controller-miniprogram`, React Native
  `cyl-search-view-controller-react-native`, ohpm `cyl-search-view-controller`; `.ets` imports, `oh-package.json5` keys, RN
  exports conditions, tsconfig paths, Metro and Vite conditions, yarn.lock workspace key, publish-platforms.sh, docs, migration
  notes). Checks: mini program `npm test` 160 pass, 8 fail (the same 8 fail on the base: example tests that need the vendor
  checkout); `npm pack --dry-run` names the new package; HarmonyOS host logic test 108 pass, 5 fail (same on the base); cheap
  checks (shellcheck, actionlint, licenses, API comments, podspec parity, screenshot labels, alignment generators) pass.
  UNVERIFIED: RN fresh-app build (needs Maven `cyl-search-view-controller:0.1.3` live), HarmonyOS build (Windows session),
  Maven staging POM and mavenLocal consumer. Old names left on purpose: folder names (`react-native-cylsearch`,
  `wechat-miniprogram-cylsearch`, `flutter_cylsearch`, `harmonyos/cylsearch`), HarmonyOS module name and `module.json5`, the
  example project name, dated DONE records in `docs/miniprogram-api-alignment.md`, upstream names until their gates answer 200.

## DONE (2026-12-09; TODO 2026-12-08): the Flutter main library follows the package name (0.1.4)

- Closed (2026-12-09, docs sweep): Maven Central serves `io.github.chenyilong:cyl-search-view-controller:0.1.4` (the POM answers 200,
  checked 2026-12-09), so the owner published deployment 1ede4915; every registry of 0.1.4 is live.
- Context: 0.1.3 published `cyl_search_view_controller` with the main library still at `lib/flutter_cylsearch.dart` plus a
  re-export `lib/cyl_search_view_controller.dart`; the owner's correction to the rename prompt removes that.
- Requirements: rename `lib/flutter_cylsearch.dart` to `lib/cyl_search_view_controller.dart`, update its imports (tests,
  example), no re-export file; version 0.1.4 (podspec, pubspec), CHANGELOG migration notes. The Maven pins stay at 0.1.3 (live).
- Prompt (verbatim): "fix 包名还没改flutter_cylsearch: ^0.1.2 Correction to the rename prompt: also rename the main library
  lib/<old>.dart to lib/<new>.dart and update its imports; flutter pub publish --dry-run warns otherwise. Do not add a
  re-export file." (Also relayed by mac/placeholder, reference CYLTableViewPlaceHolder PR #62.)
- Acceptance (100): no `flutter_cylsearch.dart` outside history; analyze and tests pass; `dart pub publish --dry-run` 0
  warnings; 0.1.4 tagged and published on pub.dev with the owner's approval. (60): merged, not yet published.
- Status: DONE (100). PR #40 merged (5e189f8f), tag 0.1.4; pub.dev `cyl_search_view_controller` 0.1.4 published by the Release workflow (automated publishing on); npm mini program 0.1.4 published; Maven 0.1.4 deployment 1ede4915 validated, waiting for the owner's Publish.

## Windows: cause of the failed Android emulator-5558 start (2026-12-08, follow-up of the release RAM run)

- Branch: `fix/release-ram-stale-netsimd`.
- Prompt (English): "Keep investigating the Android cause and update the script; the cause is still unknown; not yet tried: reboot, cold boot with wiped data, another emulator version."
- Acceptance: 100 = cause shown by an experiment, script fixed and tested on the failing case, document updated; 60 = cause only.
- Result (100 for the cause and the fix, the without-`-Force` warning branch untested): a hung `netsimd` from `emulator-5556` blocks every later emulator; see `docs/Release-RAM.md`, "Cause of the failed `emulator-5558` start". `restart-emulators.ps1` now probes it and has a 45 s watchdog. `emulator-5558` boots. Not done: the other Release RAM items (baidu, OneDrive, Copilot, JetBrains, llama-server); `C:` has 6.7 GB free.
- Sessions told (2026-12-08): sent to four Windows sessions; `windows/CollectionViewClassifyMenu` held the message until it
  expired (not delivered), the other three gave no notice (not confirmed read). macOS sessions not told (macOS ran its own
  free-RAM run that day).

## DONE (2026-12-08): SonarCloud S3776 in `restart-emulators.ps1` (pull request 43)

- Prompt (verbatim): "fix https://sonarcloud.io/project/issues?id=ChenYilong_CYLSearchViewController&pullRequest=43&issueStatuses=OPEN,CONFIRMED&sinceLeakPeriod=true"
- Finding: `Start-AndroidEmulator` has a cognitive complexity of 18 (15 allowed).
- Result: the netsimd watchdog moved into `Test-OfflineWithNetsim` and `Restart-AfterNetsim`; behaviour unchanged. Not run on Windows (no pwsh on the macOS session): UNVERIFIED until a Windows run.

## TODO (2026-12-09): sweep every open TODO in docs/ and continue them

- Branch: `docs/todo-sweep-20261209`, from `master` at `4c118b37`. macOS session (Xcode 27.2, Flutter, Node, JDK 17, Android SDK;
  no PowerShell, no DevEco, no phone).
- Prompt (verbatim): "遍历寻找docs目录里的所有文档，找到todo，继续完成todo"
- Prompt (English): "Go through every document in the docs folder, find the TODOs, and continue completing them."
- Scope: TODO headings in `docs/` (not `docs/learn-codebase/`, `docs/archive/` or the `docs/todo/<week>/` handovers, which repeat
  task-log items); the in-flight 2026-12-08 rename entries are left to their own pull requests.
- Method: (a) stale entries become DONE only with a commit, pull request or CI run as evidence; (b) entries this Mac can finish
  alone are done one at a time; (c) entries that need the Windows session, DevEco, a phone, the owner, a registry or a sibling
  repository keep TODO and name the blocker.
- Acceptance: 100 = every (a) closed with evidence, every (b) done and tested, every (c) names its blocker; 60 = (a) closed and
  the triage written here.
- Triage (2026-12-09, three read-only agents, evidence checked against `master`): about 75 open headings. Closed with evidence
  (heading now `DONE (2026-12-09; TODO …)`, first bullet "Closed (2026-12-09, docs sweep)"): 36 in this file, 3 in CI-CD.md, 5 in
  Swift-Package-Manager.md, 7 in qmui-search-controller.md, 3 in Release.md; superseded ones say `superseded`. Partly done entries keep
  `TODO` and got a first bullet "Sweep (2026-12-09)" with what is done and what is left, and who blocks it.
- Done in this sweep (code): the mini program `pretest` creates `example/miniprogram/components` (no network), and the two
  tests that need the full sync skip without it, like the others: a fresh checkout gives 184 pass, 0 fail, 5 skipped (was 3 failures);
  docs/instructions/dependencies.md names the current non-iOS pins; a cold consumer of 0.1.1 resolves (docs/Release.md).
- Product defects carried forward from the closed entries (not fixed; owner in brackets):
  1. (Correction, 2026-12-09: not a defect.) The React Native codegen spec declares 11 bar commands that iOS does not implement
     (`setText`, `submit`, `performFirstLevelTap`, `hideBackButton`, `hideKeyboard`, `setIconified`, `beginNewSearch`, `completeSearch`,
     `selectSearch`, `approveSubmit`, `requestState`); the spec documents them as "Android only so far" and the JS handle drops them on
     iOS (`supported = Platform.OS === 'android'`). A parity gap; the iOS core has every method.
  2. The React Native iOS Debug build failed to link (`facebook::react::Props::getDebugProps()`), never investigated (this Mac).
  3. Flutter predictive back does not drive the bar; React Native hardware back skips the reverse animation (this Mac).
  4. HarmonyOS: an item badge covers the first character of a text-only item (fix in tab bar `6009bbe4`, never seen; DevEco);
     `imageNamed` returns system symbols only; the empty cache shows a static icon where Android plays the cactus.
  5. iOS 17.5: the plus tab title stays gray when the app launches on that tab; a faint shade step under the first tab's search bar
     in dark mode (CYLTabBarController; recheck on this Mac).
  6. No image badge on Android (CYLBadge); CYLTableViewPlaceHolder draws its own `badgeLabel`; placeholder icon colors differ by
     platform (CYLTableViewPlaceHolder); the Android `badgeContentInsets` default is `4,0,4,0`, 4 elsewhere (UNVERIFIED whether meant).
  7. Android example tab bar light in dark mode, FLAT white icons on a white bar; the React Native centre tab title stays black
     (CYLTabBarController / owner); the tab bar at `6009bbe4` was never seen on screen on Android, Flutter and React Native.
- Left for this Mac, ranked (estimates for this machine under its usual load):
  1. The React Native iOS Debug link failure of item 2 (45 minutes; a working React Native iOS build is needed for item 1 anyway),
     then the 11 bar commands of item 1 on iOS (about 4 hours, own pull request).
  2. The iOS magnifier and camera PNGs as the default icons: Android and the mini program done on Windows (`76fe5457`, next entry);
     left: the mini program seen in DevTools, HarmonyOS (needs an API change) (1 hour).
  3. Dark mode of the React Native and Flutter contact tags pages (35 minutes); `style.animationSpeed` overridden by the item's
     speed 1 (animated-icon-component.md row 42, 45 minutes).
  4. Flutter `PopScope` for predictive back (1.5 hours); the React Native iOS Debug link failure (45 minutes); the Android inline hot
     badge (1 hour).
  5. Simulator checks: Reduce Motion, iOS 17.5 plus title, focus after returning from the background, 10 suggestions, E21 (1.5 hours).
- Status: PARTLY (60 met: (a) closed, triage written; 100 not: the ranked list above is open).
- Merged (2026-12-09): pull request 46 as `fb4e58c6`, on local results. The GitHub macOS jobs "Unit tests" and "Example
  screenshots" waited about 5 hours for a runner and were cancelled without running; on this Mac at `dfbcaf1e`: unit tests 163
  of 163, screenshots 10 of 10 (0 failed), the alignment scripts, `git diff --exit-code -- docs`, shellcheck and the other light
  checks pass. Master was merged in first (`c263a015`, conflict in this file only); the pull request then touches only `docs/`
  and the mini program, whose 189 tests pass.

## TODO review of docs/ (2026-12-09, Windows)

- Prompt (English): "Go through every document in docs, find the TODOs and keep finishing them."
- Method: every TODO under `docs/` except `docs/learn-codebase/**`, `docs/archive/**` and patches, checked against the current
  scripts, registries and tags (master `ab257951`). Classes: done now, gated, already done.
- Done in this change: the Windows Release RAM additions (`stop-apps.ps1`: keywords baidu, Copilot, JetBrains, `llama-server`,
  opt-in OneDrive; `docs/Release-RAM.md`); the warning branch of the `netsimd` watchdog tested; the HTTP/1.1 rule applied to
  `scripts/ci-checkout-dependencies.sh` and `scripts/ci-spm.sh` (`docs/instructions/ci-cd.md`, `git.md`; `pod-lint.sh` is
  deleted); the Maven notice sent to mac/placeholder; this file's own Maven and release RAM TODO lines updated.
- Already done, the lines stay as history: tags `0.1.0` to `0.1.4` exist (`docs/Release.md` lines about the first tags); pub.dev
  `cyl_search_view_controller` 0.1.4 and npm `cyl-search-view-controller-miniprogram` are published
  (`docs/android-and-cross-platform.md`, npm publish TODO); the documents-only CI skip was seen in runs 46845000137,
  46850890361 and 47475606981; `consumer link ok` in run 47472224197 (`docs/CI-CD.md`); the HarmonyOS badge entry was closed on
  screen at `09e923ae`.
- Gated (not done): the Maven sibling switch (`cyl-collection-view-classify-menu`, `cyl-table-view-place-holder(-refresh)` 404);
  npm `cyl-table-view-place-holder-miniprogram` and `cyl-collection-view-classify-menu-miniprogram` 404; the tab bar repin to
  1.101.x and the Flutter example on pub.dev `cyl_tab_bar_controller` (pull request 42, owner); `check-nonios-pins.sh` in CI and
  `restore-keys` in `ios.yml` (workflow edits, owner); the SwiftPM `from:` bumps (`docs/todo/20261204/SPM-Static-Handoff.md`,
  iOS, macOS); the mini program keyboard check (owner's phone); SonarCloud import and deleting the archive patches (owner).
- Open and doable on Windows, not done in this change: build a fresh React Native app on the published packages (Android) and
  HarmonyOS on the renamed ohpm package; wire the copied magnifier and camera images in as the default icons on Android,
  HarmonyOS and the mini program (`docs/instructions/resources.md`), with screenshots; compare the 2026-11-17 iOS table patch
  with `docs/ios-api-alignment.md`; check the Android SVGA tab icons on the emulator.
- Second round (2026-12-09, prompt "参照todo事项，逐个完成并更新文档", English: "Go through the TODO items one by one, finish
  them and update the documents"):
  - Android unit tests three times (the handover's SQLite flake of `CYLSearchViewQMUIPortTest`): 166 tests, 0 failures, 0
    errors in each of three runs (JDK 17, `--rerun-tasks`). The flake did not show; closed until it shows again.
  - Found on the way: the first run hung 12 minutes in `settings.gradle.kts` (`git clone` of CYLTableViewPlaceHolder, no output,
    no CPU) and the next one failed in the checkout. Network git there ran over HTTP/2. Fixed: `pinnedCheckout` passes
    `-c http.version=HTTP/1.1` and sets it in each clone; the same rule now holds in `scripts/sync-example.js` (mini program),
    `harmonyos/scripts/sync-sub-repositories.{py,sh}`, `scripts/latest-cyl-commit.sh` and `scripts/publish-screenshots.sh`
    (`docs/instructions/git.md`, rule 3). After the fix the test runs passed.
  - Default icons (`docs/instructions/resources.md`): Android draws the copied `CYLSearchMagnifier` and
    `CYLSearchCameraViewfinder` PNGs (`cyl_search_ic_search`, `cyl_search_ic_camera` are `<bitmap>` drawables of them; the
    example's search bar page uses the core's camera instead of `android.R.drawable.ic_menu_camera`). Seen on emulator-5558:
    the default search button draws the new magnifier and the search bar page the viewfinder camera. Mini program: `search.svg`, `camera.svg` and the `.cyl-mask-search` mask
    use the drawings the PNGs come from; package tests 181 of 186 pass, the 2 failures (`cyl-animated-item` capsule constant,
    `example_tag_glass`) need `example/vendor/CYLTabBarController`, whose clone ended twice with `fatal: early EOF` over HTTP/1.1
    too (same failures without this change). Not seen in DevTools. HarmonyOS: not done, it needs an API change (`SymbolGlyph`
    takes no media PNG).
  - `restart-emulators.ps1` after the S3776 refactor of pull request 43: parses with no error; `-DryRun` stopped at
    `C:/w/heavy.lock` (held by another Windows session), which is the intended behavior. Full run on Windows after another session stopped both emulators (lock free): `[start] CYL_Second_API_37 on port 5558`, `[ok] emulator-5558 finished booting` in 29 s. netsimd was healthy, so the watchdog branch (`Test-OfflineWithNetsim`, `Restart-AfterNetsim`) did not run; it is checked only by reading.
  - Still open: React Native app on the published packages and HarmonyOS on the renamed ohpm package; the Android SVGA tab
    icons on the emulator; the 2026-11-17 iOS table patch against `docs/ios-api-alignment.md` (iOS, macOS session).
- Merged (2026-12-09): pull request 45 as `02e101b2`. Its GitHub "Unit tests" job never ran (attempt 3 cancelled after 8
  minutes with no macOS runner); run on the macOS session at its head `e14312ad` (`scripts/unit-tests.sh`, iPhone 17, iOS 26.5,
  clean build): 163 tests, 0 failures. The other 9 checks passed on GitHub.
- Queue (2026-12-09): six runs of `feat/harmonyos-parity` (pull request 11, merged 2026-12-02), created 2026-11-29, list as
  `queued` with 0 jobs; cancel answers "completed", force-cancel "not queued yet", delete 403. They hold no runner; left for
  GitHub Support (run ids 46220488130, 46220488140, 46220488209, 46220505692, 46220505709, 46220505790).

## TODO (2026-12-09): examples and sub-dependencies take the thin `-Swift` mirrors; slim the sync scripts

- Branch: `chore/slim-dependency-fetch`, from `master` at `4c118b37`. macOS session.
- Prompt (verbatim): "找到本项目instructions 相关文件（可能包含根目录的agent Claude文件instructions 文件， 首先确认下面内容的归类。如果agent Claude文件文件超出每个文件200行限制，则优先放入docs 里的instructions文件夹合适文件，）以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入，并且在本次任务中就执行一次下面的指令：执行example 操作前，必须全文阅读example 对应的tag文件。再进行example操作。修复同步脚本：使用镜像 瘦身spm替换cocoapods：否则可能出现以下问题: 同步脚本正在拉取 CYLTabBarController 的源码，仓库大，比较慢，已经跑了十几分钟。我等它完成，脚本结束时会收到通知。你应当在编写example过程中，以及core依赖的子组件中，依赖镜像而非直接使用库本身。在本项目中 镜像库的格式为 库名-Swift ，请在 https://github.com/repos?q=contributed-by%3A%40me++visibility%3Apublic+-Swift  所在仓库中寻找相关镜像库。具体参考评论https://github.com/ChenYilong/CYLTabBarController/issues/826"
- Prompt (English): "Find this project's instruction files (the root agent, Claude and instructions files; first decide where the text below
  belongs; when an agent or Claude file would pass 200 lines, put it into a fitting file in docs/instructions) and the skill files
  (add files when missing, make sure the write succeeds), write in English, and carry this out once in this task: before any
  example operation, read the example's tag file in full, then do the example operation. Fix the sync scripts: use the mirrors,
  slim SwiftPM instead of CocoaPods; otherwise this happens: 'the sync script is fetching CYLTabBarController's source; the
  repository is large and slow, it has run for more than ten minutes; I wait for it and get a notice when it ends.' When writing
  examples, and in the sub-components the core depends on, depend on the mirrors, not on the libraries themselves. In this
  project a mirror is named `<library>-Swift`; find them among the public repositories at the link. See the comment in
  CYLTabBarController issue 826."
- Classification: tags `example-demos` (read the tag file first; examples use mirrors) and `dependencies` (sub-dependencies use
  mirrors); AGENTS.md and instructions.md are at 199 lines, so the rule lives in docs/instructions with a pointer there.
- Found: the mirrors are CYLTabBarController-Swift, CollectionViewClassifyMenu-Swift, CYLTableViewPlaceHolder-Swift,
  CYLDeallocBlockExecutor-Swift and CYLSearchViewController-Swift. Each carries `Package.swift`, the iOS sources, LICENSE and
  README only: no Android, HarmonyOS, mini program, Flutter or React Native files.
- Acceptance: 100 = rule written (tag files, AGENTS.md and instructions.md pointers, skills); every iOS SwiftPM dependency is a
  mirror (listed as evidence); every non-iOS sync fetches only the pinned commit (shallow, sparse), measured cold before and
  after, with the tests passing; what cannot use a mirror is named with its reason. 60 = rule written and the scripts changed.
- Done: rules 17 to 20 in docs/instructions/example-demos.md, "Sub-dependencies come from the `-Swift` mirrors" in
  docs/instructions/dependencies.md (with the list of every SwiftPM dependency: all mirrors), pointers in AGENTS.md and
  instructions.md (still 199 lines), skills `cyl-spm-example` and `cyl-sub-repositories`. Scripts fetch only the pinned commit
  (`--depth 1 --filter=blob:none`): the mini program `sync-example.js`, both HarmonyOS `sync-sub-repositories` scripts, Android
  `pinnedCheckout`. The React Native `fetch-cyltabbar.sh` already fetched one commit (`--depth 1`); its whole tree stays because the
  React Native iOS `Podfile` builds pods from it.
- Result: mini program sync cold, more than 900 s before, 78 s after, 189 tests pass; HarmonyOS sync cold, 2596 s with one silent
  failure before, 288 s with all 11 folders after; Android checkout cold 71 s, 1 commit per repository, `:cylsearch:testDebugUnitTest`
  passes (dependencies.md). HarmonyOS build: Windows session (UNVERIFIED here).
- Not done, with the reason: the React Native iOS `Podfile` still takes the main ClassifyMenu and PlaceHolder repositories (`:git`);
  moving it to the mirrors is its own step (rule 19). The Flutter example's tab bar is a pub `git:` dependency, which pub clones whole
  (it failed on 2026-12-09 with `curl 18`); the hosted pub.dev package replaces it in pull request 42.
- Status: PARTLY (60 met; 100 waits for the React Native iOS step, rule 19).

## TODO (2026-12-09, Windows): static analysis and CI errors, checked locally first

- Prompt (verbatim): "修复静态分析与ci错误，同步进行local ci验证修复GitHub ci"
- Prompt (English): "Fix the static analysis and CI errors; verify locally at the same time, and fix GitHub CI."
- GitHub CI before the change: nothing red. `master` `fb4e58c6`: every check passed, SonarCloud quality gate `OK`. Open pull
  requests 47 and 48 green; 42 has a merge conflict (another session's). The two "failed" iOS runs of 2026-12-08 (48068835600,
  48065239675) had only cancelled macOS jobs, and later runs of the same branches passed: no defect behind them.
- SonarCloud on `master`: 845 open issues: 802 code smells (`swift:S1172` 317, `kotlin:S1186` 45, `swift:S1186` 38, `shell:S7688`
  31, …), 39 vulnerabilities, 4 bugs, 0 security hotspots. Pull request 50 fixed the bugs and vulnerabilities that sit in non-iOS
  code this machine can run. Another session's pull request 49 fixed the same set at the same time (plus `swift:S1764`) and was
  merged first (`1de36595`); master was then merged into pull request 50 with 49's version of every shared file, so 50 now adds
  only `allowBackup="false"` / `usesCleartextTraffic="false"` on the four sample modules and this entry. What was done and tested
  in pull request 50 (the same fixes as 49, in other words):
  - Blocker `pythonsecurity:S6096` (Zip Slip), `harmonyos/scripts/sync-sub-repositories.py`: an archive entry that resolves
    outside the vendor folder stops the script. Tested with crafted archives (`py -3`): normal entries are written, `p/../../evil.txt`
    and an absolute entry stop it before anything is written.
  - `jssecurity:S8707` (path traversal), `harmonyos/scripts/import-cyltabbar-localizations.mjs`: the CYLTabBarController checkout must
    sit in the folder that holds this repository (the default does), and language folder names must be plain. A path outside is
    refused; the default run writes the same 58 files as the original script.
  - `javascript:S2871` and `S4036`, `android/merged/scripts/ios-alignment.mjs`: an explicit code-unit compare function (the same
    order as before: the generated table is byte-identical) and the PATH note used in `sync-example.js`.
  - `Web:PageWithoutTitleCheck`: a `<title>` in the React Native example's `index.html`.
  - `rubydre:S7865`: `ENV.fetch(name, '')` in `Examples/CYLSearchSPM/generate.rb` (same behavior; Ruby not run here).
  - `xml:S6358` / `xml:S5332`: `allowBackup="false"` and `usesCleartextTraffic="false"` on the Android example app, its four
    sample modules and the Flutter example app (nothing in them uses http or backup). The first local Gradle run failed:
    `Manifest merger failed : Attribute application@allowBackup value=(false) ... is also present at
    [com.github.yyued:SVGAPlayer-Android:2.6.1] ... value=(true)`; both apps now list `android:allowBackup` in `tools:replace`
    next to `android:label`, which they already replaced for the same library. No GitHub job builds Android, so only a local
    build finds this.
- Local CI (Windows): API alignment workflow (7 generators, tables unchanged apart from line endings, wrapper tests 9 OK), screenshot
  labels ok, `node --check`, `py_compile`, the Gradle manifest merge of the Android example (see the pull request). Not run here:
  the macOS jobs of `ios.yml` (no iOS file changed apart from the Ruby generator).
- TODO (owner or Mac session, not changed here):
  - Done by pull request 49: `swift:S1764` in `CYLSearchExampleTests/CYLSearchAPIFenceTests.swift:91` (the value goes through a
    local constant).
  - `swift:S7694` (root `Package.swift` without `Package.resolved`) and `text:S8569` (7 Gradle builds without a lock file): committing
    lock files is a dependency-policy decision.
  - `kotlin:S7204` (no obfuscation in the release builds of the two example apps), `githubactions:S6505` / `S8547` in the React Native
    package's own CI (Yarn lifecycle scripts, a non-locked install).
  - The unbuilt upstream copies `android/lapism-search`, `android/MiguelCatalan-MaterialSearchView`, `android/iammert-MultiSearchView`
    (S6358, S5332, S7207): third-party originals kept as they were translated; fix them or exclude them from the analysis.
  - The 802 code smells; `shell:S7688` (`[[`) does not apply to the POSIX `sh` scripts.
- After the merge of pull request 49 (master `1de36595`): its Zip Slip guard and path check pass the same crafted tests (normal
  entries written; `p/../../evil.txt` and an absolute entry stop the script; `C:/Windows` refused by the localization import).
- Verify after the push: the pull request's SonarCloud issues
  (`/api/issues/search?componentKeys=ChenYilong_CYLSearchViewController&pullRequest=<n>&resolved=false`) and, after the merge, the
  `master` counts.
- Merged with pull request 49 (macOS session, same day, merged first): it fixed the same six files, plus `swift:S1764`;
  this branch now takes its versions of those files and adds the four sample-module manifests and this entry.

## TODO (2026-12-10, Windows): Linux CI for the other platforms, React Native formatting, SonarCloud decisions

- Prompt (owner's answers, verbatim): "2. Yes: add Linux jobs now (HarmonyOS logic + text checks, Android, Flutter, React Native, mini
  program tests). Fetch the vendored tab bar from the -Swift mirrors or shallow. Full HarmonyOS build later. 3. Yes: React Native lint
  auto-fix in its own formatting-only PR, merged before lint becomes a GitHub check. Do 3 first, then 2. SonarCloud: Mark the 2 path
  warnings in the HarmonyOS localization script as false positives. Exclude android/lapism-search, android/MiguelCatalan-*,
  android/iammert-* from analysis (sonar.exclusions) instead of leaving the 12 findings open. Project settings: only tighten the React
  Native package's CI file (immutable install, no lifecycle scripts). Mark lock files (Package.resolved, Gradle) and example-app
  obfuscation as won't-fix. Decision 1 (HarmonyOS on 1.101.2) stays until ClassifyMenu bundles 1.101.2+."
- Done: pull request 52 (formatting only); `platforms.yml` and `scripts/ci-platforms.sh` (rules: docs/instructions/ci-cd.md, "Linux jobs for
  the other platforms"); the three upstream copies in `sonar.exclusions`; `enableScripts: false` and `--mode=skip-build` in the React
  Native package.
- TODO (owner, SonarCloud login needed): mark as false positive the two `jssecurity:S8707` of `import-cyltabbar-localizations.mjs`; mark as
  won't fix `swift:S7694` (1), `text:S8569` (5) and `kotlin:S7204` (2).
- Done (2026-12-10, macOS session, branch `chore/rn-gemfile-lock`): `githubactions:S8547`. `example/Gemfile.lock` committed (`bundle lock`,
  Ruby 3.3.6, Bundler 2.5.22, platforms `ruby`, darwin and linux); the React Native package's `ci.yml` installs with `BUNDLE_FROZEN=true`;
  `example/Gemfile` left `sonar.exclusions`. Checked locally: a frozen install from the lock passes, and with one gem added to the Gemfile it
  stops ("the lockfile can't be updated because frozen mode is set"). Not run: the package's own `ci.yml` (it runs only in the package's
  own repository layout, not from this repository's `.github/workflows`).
- Merged (2026-12-10, macOS session): pull request 52 as `91a6841c`, pull request 53 as `d64c0257` (merge commits; 53 after its 16 checks
  passed, base moved to `master` by hand).
- TODO (owner): the SonarCloud marks above; this session has no SonarCloud login or token. Open vulnerabilities on `master` were 24 before
  the new analysis; expected after the marks and this change: 0. List what is left when the number differs.
- TODO: the HarmonyOS app build on a Linux runner.

## TODO (2026-12-10, Windows): local CI run on `master`, HarmonyOS build repaired

- Prompt (verbatim): "dry run Local ci and watch GitHub ci for 3 hours and keep fix it."
- Base: `master` `2ba719b9`, whose GitHub CI was green. GitHub CI builds only iOS, so none of the failures below showed there.
- Found and fixed:
  - **The HarmonyOS example did not build** since pull request 42 (which recorded its HarmonyOS build as not run):
    1. `ohpm install` stopped with `00604006 Inconsistent Dep Names`: CollectionViewClassifyMenu `c8e913ff` names its package
       `cyl-collection-view-classify-menu` (was `@cyl/classifymenu`) and CYLTableViewPlaceHolder `7ec0a0a6` still asked for the old tab bar names.
       Keys and imports now use the new names; CYLTableViewPlaceHolder moved to `7dbe5e1f` (`cyl-table-view-place-holder`).
    2. CYLTabBarController 1.101.1 imports `cylanimateditem`, its own old name. HarmonyOS moved to 1.101.2 (`b10d4702`), whose only code
       change is that import. The other platforms stay on 1.101.1, which ClassifyMenu `c8e913ff` bundles for them.
       `scripts/check-nonios-pins.sh` reads the new key `cyl.tabbar.harmony.tag` and still fails on a wrong commit.
  - HarmonyOS lacked seven strings of the iOS example in four languages; the search bar demo asked for one of them (`demo.searchBar.messages`).
    `import-ios-resources.py` was not used: it would drop four names the ArkTS code still reads (`discover_style*`, `discover_animationItem`).
  - The HarmonyOS look switch has a screen reader label and the iOS hint.
  - Checks that expected older code: `host-logic-test.mjs` (5 tests), `check-accessibility-i18n.mjs` (a text key and a localized default were
    reported as English text) and `check-example-taglist.sh` (glass style through the look switch). Each still fails on a seeded error.
  - React Native: `yarn install --immutable` refused `yarn.lock` (entries renamed, not sorted again); ESLint walked into `example/vendor`
    and crashed after 14 minutes.
- Local results:

  | Check | Before | After |
  |:---|:---|:---|
  | `ios.yml` ubuntu jobs, `api-alignment.yml`, `screenshot-labels.yml` | pass | pass |
  | HarmonyOS `ohpm install`, `assembleHap` (entry), ohosTest package | install failed | pass |
  | HarmonyOS host logic tests | 108 of 113 | 113 of 113 |
  | HarmonyOS accessibility check, iOS string parity | 3 problems, 28 problems | 0, 0 |
  | Example tag list check | failed | pass |
  | Android `assembleDebug`, `:app` and `:cylsearch` unit tests | pass | pass (HarmonyOS pin key added to `gradle.properties` later) |
  | Flutter package and example tests | 70 and 13 pass | not affected |
  | Mini program `npm test` | 189 pass | 189 pass |
  | React Native immutable install, `tsc`, Jest, `bob build` | install failed | pass, 48 tests |
  | React Native ESLint | crashed | runs; 227 formatting errors left |
  | macOS jobs | not run here (Windows) | GitHub CI |

- TODO (owner): run the HarmonyOS, Android, Flutter, React Native and mini program checks in GitHub CI too; this break passed it unseen.
- TODO: the 227 formatting errors (and 2 style warnings) ESLint reports in the React Native package; a separate, formatting-only change.
- TODO: `sh scripts/check-maven-gate.sh` still reports three artifacts missing on Maven Central (known gate, entry of 2026-12-08).
- TODO: the HarmonyOS app was built, not run on an emulator.

## TODO (2026-12-08): depend on CYLTabBarController 1.101.1 under its new package names

- Context: CYLTabBarController 1.101.1 (tag, `ca4caa27`) renamed its packages (pub `cyl_tab_bar_controller`, Maven `cyl-*`, npm
  `cyl-tab-bar-controller-*` and `cyl-animated-item-*-miniprogram`, ohpm `cyl-*`); the examples here switch to them.
- Requirements: package-name strings and the tab bar pins only (commit `ca4caa27`, tags 1.101.1): Flutter example dependency and
  import, the Gradle substitutes (`cyl-animated-item`, `cyl-badge`), the React Native example package (the export condition
  `react-native-cyltabbar-source` is unchanged upstream), the mini program usingComponents and synced package names, the HarmonyOS
  dependency keys and import specifiers; folders, Gradle project paths, HarmonyOS module names and SwiftPM identities unchanged.
- Prompt (verbatim, from mac/CYLTabBarController, forwarded by the owner): "CYLTabBarController 1.101.1 renamed its packages; switch
  your dependencies to the new names (owner's naming order, 2026-12-08). [...] no mixing of old and new names in one build. [...]"
  Owner's choice (2026-12-08): "Prepare now, finish later": a draft PR now; the builds after CollectionViewClassifyMenu (PR #72) and
  CYLTableViewPlaceHolder move to tab bar 1.101.1, whose pins then move here too.
- Acceptance (100): no old tab bar package name outside history; `scripts/check-nonios-pins.sh` passes; Flutter, Android, React
  Native, mini program and HarmonyOS example builds from a clean state; tests. (60): renames pushed as a draft, builds UNVERIFIED.
- Status: in progress. Renames done; `check-nonios-pins.sh` fails as expected (ClassifyMenu `0baebe25` bundles tab bar `6009bbe4`).
  Waiting for the sibling releases.

## TODO (2026-12-08): depend on CYLTableViewPlaceHolder under its new package names (gated)

- Context: CYLTableViewPlaceHolder renamed its packages (pod name: snake_case on pub.dev, kebab-case on Maven and ohpm,
  kebab-case plus platform suffix on npm); only package names changed.
- Requirements: switch each row only when its new name answers 200; until then keep the old name (no mix). Gate check 2026-12-08:

  | Registry | Old name (used here) | New name | First version | State here |
  | --- | --- | --- | --- | --- |
  | pub.dev | flutter_cylplaceholder | cyl_table_view_place_holder | 2.0.3 | live; not used by this repository (no change) |
  | Maven Central | cyltableviewplaceholder | cyl-table-view-place-holder | 0.1.1 | 404, gated (`android/merged/cylsearch/build.gradle.kts`, `scripts/publish-platforms.sh`) |
  | Maven Central | cyltableviewplaceholder-refresh | cyl-table-view-place-holder-refresh | 0.1.1 | 404, gated |
  | npm | cyl-placeholder-miniprogram | cyl-table-view-place-holder-miniprogram | 0.2.1 | 404, gated (package.json, usingComponents, sync-example.js, tests, README) |
  | npm | react-native-cylplaceholder | cyl-table-view-place-holder-react-native | 0.0.1 | 404; not used by this repository |
  | ohpm | cylplaceholder | cyl-table-view-place-holder | - | gated (waits for ClassifyMenu's tab bar 1.101.1 re-import); keys and `.ets` imports |

- Prompt (verbatim, first line): "CYLTableViewPlaceHolder renamed its packages (naming consistency: iOS pod name, snake_case on
  pub.dev, kebab-case on Maven/ohpm, kebab-case + platform suffix on npm). [...] On 404, keep the old name and leave a TODO in your
  Task-Log with this table."
- Acceptance (100): every gated row switched once live, on the branch of the tab bar 1.101.1 switch (PR #42), the leftovers search
  clean except folder paths and history, the examples built. (60): this TODO logged.
- Status: gated. No row switched (pub.dev not used; the rest 404).
- Repinned (2026-12-09, macOS session, on "修复合并冲突 并合并" (fix the merge conflict and merge)): CollectionViewClassifyMenu
  `c8e913ff` (its `master` after pull request 73, bundles tab bar `ca4caa27`; no tag bundles 1.101.1 yet) for Android,
  HarmonyOS and the mini program; CYLTableViewPlaceHolder `7ec0a0a6` (its `master`) for Android and HarmonyOS, because `97b6093b`
  asks for `cyltabbarcontroller-animateditem:1.101.1`, which does not exist. Local: `check-nonios-pins.sh` ok; mini program
  `sync-example` + `npm test` 189/189 (188/189 before the repin: test 149); Android `assembleDebug` and
  `:cylsearch:testDebugUnitTest` pass; shellcheck clean. Not run here: HarmonyOS build (Windows), Flutter and React Native apps.

## TODO (2026-12-10): local CI before GitHub CI, posted on the pull request; local and GitHub CI check the same things

- Branch: `docs/local-ci-before-github-ci`, from `master` at `eab5a480`. macOS session.
- Prompt: verbatim and in English in docs/instructions/ci-cd.md, section "Local CI before GitHub CI" (2026-12-10).
- Classification: tag `ci-cd`; `AGENTS.md` and `instructions.md` at 199 lines, so one sentence added to their `ci-cd` line (still 199 lines),
  the rule in docs/instructions/ci-cd.md, the steps in skill `cyl-ci-wait`.
- Acceptance: 100 = rule written in the three places; `scripts/local-ci.sh` runs every command of the three CI workflows and fails on a
  workflow script it does not run; the full local run is green on this branch and posted on its pull request; GitHub CI green, or every
  GitHub failure explained and aligned. 60 = rule written and the script added.
- Done: `scripts/local-ci.sh` (Ubuntu and macOS jobs, own simulator created and deleted, `build/local-ci/summary.md`); parity step tested
  with a throwaway `run: scripts/new-check.sh` line in `ios.yml` (fails, names the script) and on the clean tree (passes). Gap found and
  closed: the `example` job's "Fail on warnings in Sources/" step was not part of the manual local runs.
- Read before the CI operations of this task: docs/instructions/ci-cd.md in full (327 lines).
- Second request (2026-12-10, prompt verbatim and in English in ci-cd.md, "Review after a green local dry run"): after the all-green local
  run, the advisor reviews the pull request (the default model when there is none), the review is posted on it, the default model fixes
  the accepted points and replies in every thread. Applied once on pull request 54.
- After pull request 53 (2026-12-10): `master` merged in (ci-cd.md keeps both table rows and the three new sections); `local-ci.sh`
  runs the `platforms.yml` jobs too (`ci-changes.sh platforms.yml` and the five `ci-platforms.sh` jobs, in both modes). A platform job
  whose tools are missing is "not run" with the reason and counted apart, never as passed (seen: Android without `JAVA_HOME`).
- Advisor review on pull request 54: 7 inline comments, all fixed in `72671c47`, every thread answered.

## TODO (2026-12-12): all-platform API score to 100: the iOS counterparts of the Android and wrapper APIs

- Branch: `feat/ios-reverse-api-parity`, from `master` at `1732df56`. macOS session (iOS); the Windows session takes the other platforms.
- Prompt (verbatim): "continue TODO (missing points): advisor advisor点评目前全平台接口实现得分 以及下一步计划与建议。并立即让默认模型sonnet按照建议去实现。将得分优化到100转发合适任务给其他session 直接 dry-run the release script for 使用本机环境进行测试，iOS在macos机器，其余在windows机器。转发任务给相应session无需等待ci结果。集成方自己测试，只保留编译检查，不跑上面这完整套件"
- Prompt (English): "Continue the TODO (missing points): the advisor scores the API implementation on all platforms and gives the next plan and advice; Sonnet implements it at once. Bring the score to 100 and forward the fitting tasks to the other sessions directly. Dry-run the release script (the sentence ends there). Test with the local environment: iOS on the macOS machine, the rest on the Windows machine. Forward tasks without waiting for CI results. Integrators test by themselves: keep only compile checks, do not run the full suite."
- Advisor score (2026-12-12, `master` at `1732df56`): 96 by the committed tables; iOS to Android, HarmonyOS, mini program, Flutter and
  React Native 100 each (462 rows); Android to iOS 96 as committed, but the table was stale: regenerated, section A has 404 rows and 39
  `TODO` (90); Flutter to iOS 99 (2 rows), React Native to iOS 99 (2 rows). Every open row is a gap of the iOS core.
  `android/merged/scripts/ios-alignment.mjs` is run by no workflow and not by `scripts/local-ci.sh`, which is why the table went stale.
- Plan (advisor): the iOS core gets the counterparts under the Android names (Sonnet writes Swift and tests; compile check only, as the
  owner asked); the generator maps and the generated tables are updated after it; a row becomes N/A only with a platform reason.
- Forwarded to the Windows session (2026-12-12): the platform gaps outside the score, compile checks and the publish dry run; result in
  pull request 57 and its entry in this file.
- Release dry run (this Mac, `bash scripts/release.sh 0.1.5`, clean `master` at `1732df56`): stops at "CHANGELOG.md has no heading
  `## 0.1.5`"; the checks before it (on master, clean, equal to origin/master) pass.
- Acceptance: 100 = no `TODO` row in the three reverse tables, the Swift core compiles without warnings, the five forward tables
  regenerated with no `TODO`; 60 = score, plan and the forwarded tasks written here.
- Done on this Mac (2026-12-12): of the 43 rows, Sonnet implemented 36 in the iOS core (one of them by changing the
  `backButtonProgress` setter), 2 are existing names (`navigationHandler`, `navigationImage`), and 5 are not applicable with a reason
  in `ios-alignment.mjs` (`respectsSafeArea`, `backPressedCallback`, `CYLSearchListView.adapter`, the two status bar providers). Reverse tables: Android to
  iOS section A 100 (404 of 404), Flutter to iOS 100, React Native to iOS 100. CHANGELOG has the 0.1.5 section.
- Open after it, forwarded (2026-12-12):
  1. Closed (2026-12-12, Windows session, `138eb431` on this branch): the new iOS rows of the five forward tables (508 rows each;
     they were Android 98, HarmonyOS 93, mini program 92, Flutter 91, React Native 91) are back at 100; its entry "the forward tables
     back to 100" lists the new N/A rows for the owner. Left for this Mac: the Flutter and React Native iOS bridges do not pass the new
     bar options, page settings, scope events and `opensSearchViewOnTap` yet (the tables say "Android only"). Windows session: map what exists, implement or mark N/A with a reason.
  2. Section B (CollectionViewClassifyMenu, measured at the pin `c8e913f`): 98, 8 `TODO`. Closed in that repository's pull request
     74 (its own table 961 of 961), not merged; regenerate here after the pin moves to a commit that has it.
  3. Owner: `hidesNavigationBarDuringPresentation` is false by default on iOS (true on Android); `opensSearchViewOnTap` is true by
     default on iOS; `CYLSearchViewSettings` has no `showsSuggestionsLaunchView` / `alwaysShowsSearchResultsController` keys on iOS.
  4. `android/merged/scripts/ios-alignment.mjs` is still run by no workflow (it needs the tag library's iOS sources, which the
     Gradle checkout does not hold; steps in docs/ios-api-alignment.md), and it does not check its hand entries against the sources.
  5. Owner, N/A rows to confirm: the two status bar providers (`CYLSearchController` is never a child or presented controller, so
     UIKit does not ask it; the host overrides `prefersStatusBarHidden`), `respectsSafeArea`, `backPressedCallback`, `adapter`.
- Advisor review on pull request 58 (10 inline comments, all answered): fixed in `9ebe4d78` (fence and Objective-C smoke lines,
  `activatesOnEditing` internal, the navigation bar restored when the view leaves its window, the settings test, the ignored settings
  keys documented, the observer removed on deinit); not taken with a reason: scope bar API (Android has no more), status bar providers.
- Local check: `bash scripts/local-ci.sh` on `9ebe4d78`: 29 passed, 0 failed, 0 not run (unit tests 190 of 190), posted on the
  pull request.
- Second advisor pass (2026-12-12): the navigation bar is hidden again at the first layout after the open search returns to a window
  (a pushed screen popped); three SonarCloud findings of the pull request fixed (two empty closures, one unused parameter, all in tests); no class or
  member of the Flutter and React Native iOS bridges has a new name (searched, not compiled); `willMove(toWindow:)` closed as a
  framework override in the forward tables.
- SonarCloud on pull request 58 (2026-12-12): 10 findings in the Windows code; 8 fixed (`Number.parseInt`, `value.map(String)`, object
  spread twice, `Set` for the inset options, two repeated Python literals as constants, and `!(headerHeight > 0)` rewritten with an
  explicit NaN test, because `<= 0` alone would change the result for NaN). Left on purpose: `Object.hasOwn` (S6653) and an optional
  chain (S6582) in the mini program: its compile setting transpiles syntax and adds no runtime polyfill, and the source uses neither
  yet, so an older phone could break. Mini program tests 201 of 201; the React Native and mini program CI jobs pass locally.
- Not checked: the release script after its CHANGELOG check (it needs a clean `master`, so after the merge). Pull request 57 (Windows)
  and this one both add to this file and to generated tables: the second to merge takes `master` in and regenerates. Not seen on screen: the scope bar, the keyboard overlap, the
  partial back arrow, hiding the navigation bar.
- Status: PARTLY (60 met; 100 needs item 2: section B is 98 until the tag library's pull request 76 merges and the pin moves).

## TODO (2026-12-12, Windows): the forward tables back to 100 after the iOS reverse parity (pull request 58)

- Branch: `feat/platform-api-parity-for-ios`, from `feat/ios-reverse-api-parity` at `b03e1778` (pull request 58). Windows session.
- Request (forwarded by the macOS session): the iOS core took over the Android, Flutter and React Native names, so the five forward
  tables (iOS -> platform, 508 rows) had TODO rows: Android 8, HarmonyOS 35, mini program 40, Flutter 42, React Native 44. Map what a
  platform has under another name, implement what is missing, mark N/A with a reason per row. Compile checks only. The defaults of
  `hidesNavigationBarDuringPresentation` and `opensSearchViewOnTap` stay as they are for the owner.
- Acceptance: 100 = every forward and reverse table at 100 with the generators, compile checks reported per platform. 60 = mappings only.
- Result (generators, 2026-12-12): Android 100 (DONE 476, N/A 32), HarmonyOS 100 (scorecard 533 / 533), mini program 100, Flutter
  100 (N/A 85), React Native 100 (N/A 91); reverse Flutter 100 (421 rows), React Native 100 (391 rows); `test_wrapper_api_alignment.py` OK.
- Android: `CYLSearchBarView.goBack()` added (iOS behaviour: the arrow slides out, then `backHandler` of the `CYLSearchNavigationBar`,
  else the navigation tap); seven rows mapped (`leadingAccessoryViewMargins`, `trailingAccessoryViewMargins`, `opensSearchViewOnTap`,
  `TAG_CONTENT_HORIZONTAL_INSET`, `backgroundStyleNamed`, the two constructors).
- HarmonyOS, mini program, Flutter, React Native: new members on each core or package (scope bar from `scopeButtonTitles`,
  `showsCancelButtonWhenEditing`, `alwaysEnablesCancelButton`, `goBack`, `submitFromKeyboard`, `clearsQueryOnClose`, `listsContent`,
  the list's `opensSearchViewOnTap` / `footerHeight` / `searchBarHiddenHeight` / `settleSearchBar`, `CYLSearchMirroredSuggestionCache`,
  `CYLSearchViewSettings` on HarmonyOS, ...); the rest mapped. The N/A rows and their reasons are in each script and table.
- Decisions to confirm (owner): the mini program marks `imagePNGData` and the four `CYLSearchViewSettings` rows N/A (a bridge for a host in
  another language; a page sets `<cyl-search>` properties), although Android has them. Flutter marks `hidesNavigationBarDuringPresentation`
  N/A (the app bar is a widget of the route).
- Left (for the macOS session): the Flutter and React Native iOS bridges do not pass the new bar options, page settings and the scope
  event yet ("Android only" in the tables). Not seen on screen anywhere (scope bars, `goBack`, in-place editing).
- Reverse script: three hand entries became redundant (a forward row now names them) and were removed; `CYLSearchListViewState`
  (new public Flutter class) maps to `CYLSearchTableViewController`.
- Compile checks (2026-12-12, this machine): HarmonyOS `assembleHap` (emulator target) pass, host tests 119 / 119; Android
  `:app:assembleDebug` pass; Flutter `flutter analyze` 0 errors and `flutter build apk --debug` of the example pass (the plugin's
  Kotlin); React Native `typecheck` pass, jest 48 / 48, `:cyl-search-view-controller-react-native:compileDebugKotlin` pass (lint: only
  CRLF prettier errors of this Windows checkout, 0 with `endOfLine: auto`); mini program `npm test` 201 / 201. Not run: screens,
  device tests, the iOS bridges (macOS).
- Status: PARTLY (tables at 100 and compiled; the iOS bridge side and on-screen checks are left).
- After the macOS review commits (`9ebe4d78`, `3e18b5f0`), rebased on them: `CYLSearchController.activatesOnEditing` is internal now,
  so its three hand mappings were removed; the new `CYLSearchView.willMove(toWindow:)` (gives the navigation bar back when the view
  leaves its window) is DONE on Android (`onDetachedFromWindow` now calls `applySystemBars(false)`: the same gap existed there) and N/A
  on HarmonyOS, the mini program, Flutter and React Native (nothing outside the page or native view is hidden). Every table at 100 again.
- Android unit tests on this machine fail with `ClassReader` errors under JDK 25 (Android Studio's runtime; Robolectric cannot read its
  classes) and DevEco's JDK 21 has no `jlink`: there is no JDK 17 here. Not run; GitHub's Platforms job runs them on JDK 17.

## TODO (2026-12-12, Windows): platform gaps outside the API score, publish dry run, compile checks only

- Branch: `fix/harmonyos-image-names-and-cactus`, from `master` at `1732df56`. Windows session (DevEco, Android SDK, Flutter, Node).
- Request (forwarded by the macOS session from the owner): close the platform gaps of items 4, 6 and 7 of the 2026-12-09 entry "sweep
  every open TODO" where this machine can; dry-run `scripts/publish-android.sh` and `scripts/publish-platforms.sh` for the next version
  (no upload, no tag); this round each platform gets compile checks only ("集成方自己测试，只保留编译检查", English: "integrators test
  it themselves; keep only the compile checks"); workflow YAML unchanged; no merge, tag, publish or tab bar version change.
- Acceptance: 100 = every gap fixed with a compile check or its blocker named, both dry runs reported step by step, the compile check of
  every platform reported (pass, fail or not run). 60 = the gaps triaged.
- Done (code):
  1. HarmonyOS `CYLSearchResources.imageNamed` returned the eight short system symbols only. It now also returns the library's 43 image
     files by their iOS name (`CYLSearchNoResults`, `CYLSearchMagnifier`; mapped as Android `drawableName` does) and logs a missing name.
     `$r` takes literals only, so the files are listed once; `host-logic-test.mjs` checks the list against `resources/base/media` and
     every iOS bundle image against the list (116 / 116).
  2. HarmonyOS empty cache: the example registered the engine views but no placeholder animator except the core's GIF, so
     `CYLPlaceholderNoDrafts.json` showed its static icon. `cylRegisterExampleAnimationEngines` now registers the Lottie, PAG, Rive and
     SVGA placeholder animators (`CYLAnimatedItemEnginePlaceholderAnimator.registerForType`). Not seen on screen (compile check only).
- Answered without code:
  - HarmonyOS item badge over the first character of a text item: the upstream fix `6009bbe4` is an ancestor of the HarmonyOS pin
    1.101.2 (`b10d4702`, GitHub compare: 27 ahead, 0 behind), so the vendored badge has it. Not seen on screen.
  - Android `badgeContentInsets` default `4,0,4,0`: meant. It is a sentinel: equal to it, nothing is passed to CYLBadge, which keeps
    its own `badgeMargin` (`CYLSearchBarItem.cylBadgeStyle`; HarmonyOS does the same with `4`). Costs: the reported default differs
    from iOS (`4,4,4,4`), and an app that sets exactly `4,0,4,0` gets CYLBadge's margin. Changing it is the owner's decision.
  - Android image badge: blocked upstream (CYLBadge Android has no image badge) and the tab bar version must not change this round.
  - Item 7 (Android example tab bar light in dark mode, React Native centre title): CYLTabBarController / owner, not this repository.
- Compile checks (2026-12-12, this machine, tree of this branch):

  | Platform | Command | Result |
  |:---|:---|:---|
  | Android | `gradlew :app:assembleDebug` | pass |
  | HarmonyOS | `hvigorw -p module=entry@emulator assembleHap` (DevEco), plus `ci-platforms.sh harmonyos` | pass |
  | Flutter | `flutter analyze --no-fatal-infos lib test` | pass (8 infos) |
  | React Native | `yarn typecheck` (tsc) | pass |
  | Mini program | `node --check` on 58 JS files, JSON parse | pass; WXML not checked |
  | Unit and UI test suites | | not run (owner: compile checks only) |

- Publish dry runs for 0.1.5 (nothing uploaded, no tag):
  - `publish-platforms.sh all 0.1.5`: stops at once, `CHANGELOG.md has no heading "## 0.1.5"`. The steps below ran with a temporary
    heading that was removed again.
  - mini-program: package staged and packed (93 files, 122.3 kB); `--publish` would stop: npm has no `cyl-tag-list-miniprogram@^1.0.2`.
  - react-native: the Maven siblings are there; `--publish` would stop: `cyl-search-view-controller:0.1.5` is not on Maven Central (it
    is published by the Android step first); the upload is not wired yet (the script says so).
  - android (`publish-android.sh staging --version 0.1.5`): Gradle staging passed, POM and files checked, bundle of 25 files, unsigned
    (no `SIGNING_KEY`). Note printed: the POM names the siblings by their old artifactIds. First run failed at the bundle step only
    because `python3` on this machine is the Microsoft Store stub; passed with `python3` pointing to `py -3`.
  - harmonyos: prints the manual ohpm steps.
- Status: PARTLY (the code gaps fixed and compiled; seen on screen: not done, by the owner's scope).

## DONE (2026-12-12; TODO 2026-12-12, Windows): the local CI dry run passes on a Windows host

- Branch: `fix/local-ci-windows-host`, from `master` at `1732df56`. Windows session.
- Prompt (verbatim, the part this entry answers): "continue TODO (missing points): … 使用本机环境进行测试，iOS在macos机器，其余在windows机器。转发任务给相应session无需等待ci结果。"
- Prompt (English): "Continue the TODOs (missing points) … Test in the local environment: iOS on the macOS machine, the rest on the
  Windows machine. Forward tasks to the matching session; do not wait for CI results."
- Found: `bash scripts/local-ci.sh --quick` on `master` in Git for Windows gave 13 passed, 10 failed. No failure was in the code:
  `python3` is the Microsoft Store stub there (8 table steps), and the checkout had CRLF line endings (`shellcheck` SC1017; Prettier in
  the React Native lint).
- Fix: `local-ci.sh` takes the first of `python3`, `python` and `py -3` that really runs, and sets `PYTHONUTF8`; a new
  `.gitattributes` keeps `*.sh` and the React Native package's `.js`, `.ts` and `.tsx` files LF on every host.
- Acceptance: 100 = the quick run passes every step on Windows with no step "not run", and the workflows are unchanged; 60 = the
  table steps run.
- Result: 23 passed, 0 failed, 0 not run (Windows 11, Git Bash, `--quick`: the macOS jobs are not part of it). Not run here: the
  macOS jobs, and the script on macOS or Linux after this change (the Python lookup takes `python3` first there, as before).
- Also on 2026-12-12: no open pull request in this repository; the owner's request about open pull requests (scores of 90 or more,
  reviews fixed) was relayed to the Windows sessions of CYLTableViewPlaceHolder (77), CYLTabBarController (845, 844, 813, 836) and
  CollectionViewClassifyMenu (74). CYLWebViewController 1 (draft) has no session known here.
- Status: 100 / 100.

## DONE (2026-12-12): URL style back and forward buttons on every non-iOS platform

- Prompts: "update cylsearch url style add left and right button to action go back and go forward action to webview", then "... those button should support liquidglass style and flatdesign switch" (owner, relayed by session github-07), approved by the owner in this session as "do the URL back/forward buttons".
- Result: `showsBackForwardButtons`, `canGoBack`, `canGoForward`, `backForwardButtonStyle` (Flat or LiquidGlass) and the callbacks `searchBarViewBackButtonClicked` / `searchBarViewForwardButtonClicked` on Android, HarmonyOS, Flutter (`onBackButtonClicked`, `onForwardButtonClicked`), React Native (same events) and the mini program (`backbuttonclicked`, `forwardbuttonclicked`). The library had no glass/flat switch for the field, only for the tag lists (`tagBackgroundStyle`), so the buttons got a switch of the same two values.
- Local: HarmonyOS check and 128 host tests, Flutter, mini program (209 tests), alignment tests (9): pass. React Native: jest and tsc pass, `lint` fails only on CRLF (`core.autocrlf`). Android: compile passes; Robolectric tests cannot run under JDK 25 (188 `ClassReader` failures, the existing ones too), so the new `CYLSearchBarBackForwardButtonsTest` is verified by GitHub CI only.
- TODO: iOS counterparts (Mac session): the Flutter and React Native reverse tables are 97 and 98 until iOS has the same API; the pasted API names are in docs/flutter-reverse-api-alignment.md and docs/react-native-reverse-api-alignment.md. Not run: DevTools, an emulator screenshot of the two looks.

## DONE (2026-12-13): iOS back and forward buttons (the iOS part of pull request 59)

- Prompt: a peer message from the session that built the other platforms asked for the same API on iOS, the Flutter iOS plugin and the React Native iOS view.
- Result: `CYLSearchBarView` has `showsBackForwardButtons` (false), `canGoBack`, `canGoForward` (true), `backForwardButtonStyle` (`.flat` default, `.liquidGlass`; flat below iOS 26), the `backButton` / `forwardButton` views (36 pt circles with chevrons, dimmed to 0.35 when disabled, back before the bar, forward after it) and the delegate callbacks `searchBarViewBackButtonClicked:` / `searchBarViewForwardButtonClicked:`. The Flutter plugin takes the four creation parameters and sends `didClickBackButton` / `didClickForwardButton`; the React Native view takes the four props and sends `onBackButtonClicked` / `onForwardButtonClicked`. Strings: `search.forward` in the four languages (`search.back` existed).
- Tables: all five forward tables and both wrapper reverse tables are 100 again; the mini program and HarmonyOS scripts now match an enum case written `Flat` against iOS `flat`.
- Local: `CYLSearchBackForwardButtonsTests` (3 tests) pass on an iPhone 15 Pro simulator; alignment tests (9) pass. The Flutter and React Native iOS code is compiled by CI only; not seen on a device.

## DONE (2026-12-13): PR 63 to 90 points (the clipboard tag on iOS and Android, tables, centred cancel cross)

- Prompt: the owner ordered every draft pull request to reach 90 points and be ready for review within three hours.
- Result: `showsCopiedTextTag` (opt-in) on `CYLSearchView` for iOS and Android; the cross fix of the icon cancel button is merged (e89afa8d) with a layout test; all parity tables regenerated (lowest 93).
- Score: 93 of 100 (after the iOS simulator screenshots of the CYLWebViewController session) (`docs/url-field-search-and-clipboard.md`). Open (10 points): screenshots, Flutter and React Native bridges.

## DONE (2026-12-13): Flutter and React Native bridges for the three PR 63 members (Android side)

- Prompt: the owner said to continue with the open gaps of pull request 63 after its merge (`09d276dc`).
- Result: `cancelButtonStyle`, `searchEngineURLTemplate` (bar) and `showsCopiedTextTag` (search view) in `flutter_cylsearch` (Dart, Android plugin, widget tests) and `react-native-cylsearch` (native components, index, Android view and managers, jest).
- Local: Flutter `flutter test` 105 pass, `flutter analyze` 18 info and no error; React Native jest 98 pass, `tsc`, `bob build --target typescript` pass, eslint clean apart from CRLF; alignment tests (9) pass. The two Android Kotlin changes are not compiled here (JDK 25), GitHub CI checks them.
- TODO: the iOS plugin and view of both wrappers (Mac session); Android emulator screenshots of the icon cancel button; `submittedAddress` is a getter and is not bridged.

## TODO (2026-12-13): the search bar is in a navigation bar by default

- Context: the address bar of the CYLWebViewController browser is not in the navigation bar, because the core only moves a bar there when
  `embedInNavigationBar(of:)` is called. Branch `feat/navigation-bar-default`, stacked on `feat/icon-cancel-button` (pull request 63).
- Requirements: in the default style `CYLSearchBarView` is always in the navigation bar, fixed in the core, with no integrator setup;
  only *not* showing it there needs an explicit call; an integrator who calls neither that nor `embedInNavigationBar(of:)` is told by a
  debug log (a compile warning cannot report a missing call).
- Prompt (verbatim): "检查CYLSearch 组件，我期望默认样式，下，CYLSearchBarView总是在导航栏上。检查为什么在本项目中没有在导航栏上，确保尽量在CYLSearch的core中修复该默认属性，无须集成方额外设置。如有必要更新CYLSearch以满足该需求" and "我预期是：不需要显示在导航栏才需要显式调用不显示在导航栏 。如果没有显示调用调用不显示在导航栏相关接口，同时又不调用embedInNavigationBar(of:) 应通过debug日志或者编辑警告来告知集成方"
- Prompt (English): "Check the CYLSearch component: I expect that in the default style CYLSearchBarView is always in the navigation bar. Find why it is
  not there in this project and fix that default in the CYLSearch core as far as possible, with no extra setup for the integrator." and
  "Only not showing it in the navigation bar should need an explicit call. If neither that opt-out nor embedInNavigationBar(of:) is
  called, tell the integrator through a debug log or a compile warning."
- Acceptance (100): the four placement cases are tested (navigation controller, none, hand-placed in a container, opted out), the core's
  own bars are unchanged, the full iOS suite passes, screenshots, CHANGELOG and contract C updated, other platforms logged.
  Acceptance (60): the default and the log work on iOS with tests.

## DONE (2026-12-13): the search bar is in a navigation bar by default (iOS)

- Result: `embedsInNavigationBar` (true by default) moves a bar placed directly in a view controller's view into the navigation bar;
  the views below it move to the top of the safe area; DEBUG logs a bar left outside when neither API was called; a hidden field of
  `CYLSearchView` takes no space; the bar slides in with the page push (`9a29cc80`).
- Evidence: iOS suite on an iPhone 17 Pro simulator (iOS 26.5, Xcode 27.2): 234 tests, 0 failures. CYLWebViewController with this
  commit, both navigation styles (2026-12-13, commit bd17484): ![address bar in the navigation bar](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/2026-12-13_iOS-26.5_iPhone17Pro-sim_Xcode27.2_bd17484_address-bar-in-navigation-bar.png)
- Score: 90 of 100. TODO (5 points): screenshots of the CYLSearch example pages. TODO (5 points): Android, HarmonyOS, mini program,
  Flutter and React Native still need the explicit call or prop.

## TODO (2026-12-14): the search bar is in the navigation bar by default on every platform

- Context: pull request 64 made `embedsInNavigationBar` true by default on iOS and left the other platforms opt-in. Branch
  `feat/embed-default-all-platforms`, base `master`.
- Prompt (verbatim): "对齐iOS端，iOS端上，是embedsInNavigationBar 默认 true 。Android、鸿蒙、小程序、Flutter、RN 改为与iOS一致的"默认嵌入"；Flutter/RN 的 iOS 栏要采用iOS已经实现的默认的embedsInNavigationBar 设为 true	默认值；"
- Prompt (English): "Align with iOS, where embedsInNavigationBar is true by default: Android, HarmonyOS, the mini program, Flutter and React Native change to the same default embedding; the Flutter and React Native iOS bars take the iOS default of true."
- Acceptance (100): Android core moves a page bar by default with a test; Flutter and React Native default true on Dart, TypeScript, Android and iOS, with every in-page example bar passing false; alignment tables regenerated; HarmonyOS and the mini program either implement the default or state the platform limit.
  Acceptance (60): the Flutter and React Native defaults with their tests.

## DONE (2026-12-14): default embedding on Android, Flutter and React Native

- Result: `CYLSearchBarView.embedsInNavigationBar` (Android, `CYLSearchBarEmbedByDefault.kt`); the default is true in Dart, TypeScript, the RN Android view (initialised after its fields, `defaultBoolean = true`) and the codegen spec; the wrappers send false for the editing bar and the multi search field; the examples pass false for in-page bars. HarmonyOS and the mini program: N/A rows with the reason.
- Local: Flutter `flutter test test/cyl_search_view_test.dart` 26 pass; React Native jest 101 pass and `tsc` clean; the 7 alignment generators and `test_wrapper_api_alignment.py` pass; `check-public-api-comments.sh` ok.
- Score: 85 of 100. TODO: Robolectric test and Kotlin of the wrappers unverified until GitHub CI; iOS wrapper code is untouched (`?? false` in the Flutter iOS plugin reads a value Dart always sends; the React Native iOS view reads the codegen default), the Mac session verifies it on a simulator; fragment pages on Android; HarmonyOS and the mini program have no literal default (owner decision whether to wrap pages in `CYLSearchNavigationPage` by default).


## DONE (2026-12-15): follow-up of the default embedding (PR #66 CI, Android device, HarmonyOS and mini program decision)

- Request (verbatim): "全做" after the TODO list of the score 90 reply (iOS wrapper simulator check, HarmonyOS and mini program default decision, merge, HarmonyOS build and back/forward look, the copied-text tag, Release RAM push, N/A rows, SonarCloud marks).
- GitHub CI of PR #66 at `f5505761`: 16 of 16 pass (Android after rerunning a Maven Central 429, Flutter, React Native, the four macOS jobs, tables, SonarCloud). The Kotlin of both Android wrappers compiles there.
- Android emulator (CYL_Second_API_37, debug build of this branch, `:app:installDebug`): the example runs; the reserved "Text that you copied" tag shows on the Address page when the field holds a query and the clipboard holds text (the keyboard clipboard chip shows the same text), and a tap loads the copied text ("Loaded: https://CYLcopiedSample"). The tag does not show while the launch view with "Recent searches" owns the space under an empty field (by design, `launchVisible` overrides the suggestions). `cmd clipboard` is not available on this image: copy with select-all (`input keycombination 113 29`) and `KEYCODE_COPY` (278).
- Decision (HarmonyOS, mini program): keep N/A. ArkUI's `isEmbedded` is set only by `CYLSearchNavigationPage`, and a mini program page needs `"navigationStyle": "custom"` in its own JSON; a component cannot move itself into a page title in either. The example pages already use the two navigation components.
- Not done: iOS wrapper simulator check (Mac), HarmonyOS hvigor build and back/forward look on the emulator, merge (needs an explicit order), Release RAM push (needs the typed phrase). Screenshots are in `C:/w/embed-shots/` and not pushed to the image repo.
- Score: 90 of 100.

## TODO (2026-12-15): the `scripts` tag: a registry of the root `scripts/` folder, read before any script operation

- Context: `scripts/` already holds the project's scripts (47 files) but no tag describes them; a new script is easily written twice.
- Requirements: a tag `scripts` (category in `AGENTS.md` and `instructions.md`, full text in `docs/instructions/scripts.md`, a skill); every script kept in
  `scripts/`; check the registry before writing one; read the tag file in full before any script operation; after a script task decide whether to keep or
  delete the script, and when it is kept record in the tag file when to use it, how to change it and which parameters it takes; both instruction files
  stay within 200 lines; written in English.
- Prompt (verbatim): "找到本项目instructions 相关文件（可能包含根目录的agent Claude文件instructions 文件， 首先确认下面内容的归类。如果agent Claude文件文件超出每个文件200行限制，则优先放入docs 里的instructions文件夹合适文件，）以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入，并且在本次任务中就执行一次下面的指令： 执行脚本 操作前，必须全文阅读脚本 对应的tag文件。再进行脚本操作。 请在根目录创建脚本文件夹，并在脚本tag中记录脚本作用，你在本项目中使用的脚本文件，应总是保存在该文件夹内，创建脚本文件时应总是先查脚本tag，找有没有已经建好的脚本文件。执行完脚本任务后，需要评估是否有必要删除脚本，如果该脚本有保存起来供以后的任务 比如ci 或者测试使用的场景，保留脚本前一并在文档中标注以后什么场景下如何使用该脚本，如何修改 如何传参数以完成以后的任务。"
- Prompt (English): "Find this project's instruction files (root agent / Claude / instructions files; first decide where the content below belongs; when an agent or Claude file would pass the 200-line limit, put the text into a fitting file in `docs/instructions`) and skill files (add files when missing, make sure the write succeeds), write in English, and carry out once in this task: before any script operation, read the script's tag file in full, then operate. Create a scripts folder in the root and record each script's purpose in the scripts tag; the script files you use in this project always stay in that folder; when creating a script, check the tag first for an existing one. After a script task, assess whether the script should be deleted; when it is kept for later tasks such as CI or tests, note in the documents, before keeping it, in which later scenario to use it, how to change it and how to pass parameters."
- Acceptance (100): tag file with a registry of every script (purpose, when, parameters, how to change), the rules, a skill, a heading in both instruction files within 200 lines, a check that fails for a script missing from the registry, run once. Acceptance (60): tag file and both headings.
- Status: DONE (2026-12-15), score 95 of 100. Result: `docs/instructions/scripts.md` (rules and a registry of all 55 entries of `scripts/`), skill `cyl-scripts`,
  category `scripts` in `AGENTS.md` and `instructions.md` (the skills table moved into `docs/instructions/skills.md`, so both files are 180 lines),
  `scripts/check-scripts-registry.sh` (new, kept: it enforces the registry; run it before any change under `scripts/`).
  Evidence: the check passes on the folder and fails for an unregistered script and for a row without a script (two negative controls); `shellcheck` clean on it.
  The script operation of this task: the registry was searched first, the check script was written, run, then kept and registered. TODO (5 points): the check is not a CI job.

## DONE (2026-12-15): API parity of Android, Flutter, React Native, HarmonyOS and the mini program (branch feat/windows-api-parity)

- Request: raise the parity score of every non-iOS platform to at least 90 without relabelling: one deduplicated list of the TODO symbols, each grepped, then DONE with the symbol name, N/A with a real platform limit, or implemented.
- Android (`1f430f1b`): `CYLSearchIconEngines`, `searchIconLoadProgress`, `preferredSearchIconEngine`, `bindLoadState`, the frame loop, `CYLSearchLoadProgressHUD`, state observers, `defaultSearchIcon`; the four icon files in the assets. The claim that Android has `CYLSearchPageLoadCoordinator` is true (`android/merged/cylsearch/.../CYLSearchPageLoadCoordinator.kt`). Table 100 (545 DONE, 33 N/A). Compiled with `:cylsearch:compileDebugKotlin :app:compileDebugKotlin`; 7 new unit tests pass.
- Flutter and React Native (`c5c90a70`): the Dart and TypeScript API and the Android bridges. Tables 100 (before 94 and 90). `flutter analyze` and `tsc --noEmit` clean for the new code; one run of each new test file passes; the Kotlin bridges are not Gradle-built.
- HarmonyOS: the ArkTS API, the icon files in rawfile, `host-logic-test.mjs` 179 pass. Table 93 to 100. The `embedsInNavigationBar` row written `TODO: N/A ...` was already counted as N/A by the generator (it counts a row as TODO only when the cell is exactly `TODO`). Not built with hvigor.
- Mini program: the same API in `src/core`; table 93 to 100; 5 new tests pass, 43 existing ones of three suites still pass; not opened in DevTools.
- Not done: iOS semantics (Mac); on-device playback of Lottie, Rive and SVGA; PAG has no icon file; the frame loop of the static icon is drawn on Android only; the HarmonyOS and mini program stop button hides the engine icon while loading, as on Android.

## DONE (2026-12-15): clear 16 SonarCloud minor issues in the parity ports

- Branch `fix/sonar-parity-minor` (from master `a07511af`). Prompt: fix the 16 minor SonarCloud issues of the Mini Program, React Native, the alignment script and the Android bar, with small behaviour-preserving edits and no suppressions.
- S7757 (class fields instead of constructor assignments): mini program `CYLSearchBarView.js` (`searchIconLoadProgress`, `preferredSearchIconEngine`, `searchIconAnimatesFramesWithoutEngine`), `CYLSearchLoadProgressHUD.js` (`visible`, `fraction`), `CYLSearchPageLoadState.js` (`observers`, `nextToken`). `scripts/miniprogram-api-alignment.py` now also counts a class field declaration as a member, so the generated table is unchanged.
- S7758 (`codePointAt`): mini program `CYLSearchURLCompletion.js`, React Native `CYLSearchWebSupport.ts`.
- S6582 (optional chaining): mini program `cyl-search/index.js`, React Native `CYLSearchLoadProgress.tsx`.
- S6754 (symmetric `useState`): `CYLSearchLoadProgress.tsx` twice, now `useReducer` for the re-render tick.
- S6759 (read-only props): `CYLSearchLoadProgressHUD` props in `CYLSearchLoadProgress.tsx`.
- S6326 (regex with several spaces): `scripts/react-native-api-alignment.py` two patterns, `^ {2}`.
- S6516 (lambda for a functional interface): Android `CYLSearchBarView.kt`, `searchIconTicker` is a `Runnable { }`.
- Checks: mini program `node --test test/*.test.js` 229 pass, the same 7 example-sync failures as on master; React Native `tsc` clean, lint 0 errors, jest 71 tests pass (`index.test.tsx` fails to parse react-native on master too); all 7 generators run, `git diff -- docs` empty, `test_wrapper_api_alignment.py` OK; `:cylsearch:compileDebugKotlin` BUILD SUCCESSFUL.

## DONE (2026-12-17): README mini program replica screenshot retaken

Windows. The README picture of the mini program example (six states: Search tab, Examples tab, MaterialSearchView sample with tags, Discover, Themed sample, placeholder styles) was the 2026-11-15 image with "platform not recorded". Retaken in WeChat DevTools (iPhone 12 simulator) with the example at CYLTabBarController 1.101.2 (commit `369a14ff` of this branch), stitched with `scripts/stitch-screenshots.ps1`, pushed to the image repository as `CYLSearchViewController/docs/assets/readme-miniprogram-ios-replica-20261217-at-369a14ff.png` (image repo `c851e45`), and the README line now names it. The states were set from the CLI (`simulator_open_page`, `automation_evaluate` calling `openSearch` and `setQuery`), not by hand; the 08 page needed `style=tags`, whose `&` the Windows `wechatide.cmd` cuts, so the URL was built in the page with `String.fromCharCode(38)`. The example used a local AppID edit that is not committed.

## DONE (2026-12-18): assessment of HarmonyOS in the Flutter and React Native wrappers

Windows. New `docs/harmonyos-in-flutter-and-react-native.md`. Step 1 (read from the sources): neither wrapper supports HarmonyOS. Flutter declares `android` and `ios` only and its `_platformView` shows "not available on <platform>" for any other target; React Native declares `ios` and `android` in the codegen config and renders the same native components on every OS (its `supported = Platform.OS === 'android'` flag only gates the imperative handle commands and two overlays, an existing iOS parity gap, not platform support). The ArkTS core (`harmonyos/cylsearch`, 9,876 lines) is separate and published by itself, with an API made for wrappers (`CYLSearchBarItem.item`, `backHandler`). Step 2: feasible as a third native shell over the shared Dart and TypeScript layers (estimated 1,100 to 2,700 lines); the deciding fact is a version gap read from public pages (accessed 2026-12-18): the Flutter fork lists 3.35.7 to 3.44 against our 3.50.0 SDK, the React Native port 0.72, 0.77 and 0.82 (in progress) against our 0.88.0; nothing was built. Recommendation: say it in the READMEs now, spike Flutter with the bar only in its own package, decide on React Native later.

## DONE (2026-12-17): mini program AppID and SVGA engine playback check

Windows, `CrossPlatform/wechat-miniprogram-cylsearch`.

- The example's `project.config.json` named `touristappid`, which WeChat DevTools rejects (`APPID_ERROR`). It now names `wx5e29c9d33906f074`, the AppID of the CYLTabBar example. The error still appears now and then on a single call; a short wait and a retry passes.
- Engine playback, checked in the running DevTools with `automation_evaluate`: on `pages/examples/index`, `playAnimation()` on `#svga-demo-tag`, then `cylFrame` and `cylPlaying` of the `cyl-svga` engine read every 40 ms. 24 of 76 samples were playing, the frame went 1, 9, 16, 23, 29 over 960 ms, then stayed at the last frame with `cylPlaying` false (one loop). Screenshots could not show it: one CLI screenshot takes 1 to 2 s, longer than the animation.
- Only the SVGA engine was checked, not Lottie, Rive or PAG.

## DONE (2026-12-17): mini program first-level search bar needed two taps

Windows, `CrossPlatform/wechat-miniprogram-cylsearch`.

- Report: the search bar at the top of the new mini program cannot be tapped. Reproduced in WeChat DevTools with real mouse clicks (the automation tap dispatches the event straight to the cover and hid the fault): the tap on the field of a first-level bar did not push the search page on the first tap, only on the next.
- Cause, found by switching one part at a time with real clicks: the disabled `<input>` inside the field of a not editable or `pushesOnTap` bar swallowed the first tap. Raising the tap cover with `z-index` did not help; removing the input did.
- Fix: `src/cyl-search-bar/index.wxml` renders the input only for an editable bar that does not push on tap; otherwise a view draws the text (placeholder grey, one line, ellipsis) under the tap cover. `test/cyl-search-bar-wxml.test.js` pins this. Mini program tests 258 pass (the earlier 7 example-sync failures did not show here).
- Checked by real clicks on the Examples tab: the bar pushes the search page on the first tap, twice in a row (back in between). Not checked: a phone.

## DONE (2026-12-12): Release RAM run on the owner's order, Windows section

- Prompt: the Release RAM order, English only: find the document, read the Windows and macOS sections, run the one that matches this
  machine, and if a section is missing write the scripts in the repository root and test them, mainly the forced restart of an emulator
  that is in use. Both sections and the scripts already existed (`docs/Release-RAM.md`, `release-ram.ps1`, `scripts/release-ram/`), so
  the Windows section was run as written and nothing was rewritten.
- Result: Copilot app and `explorer.exe` restarted, Android `emulator-5558` and HarmonyOS `Mate 70 Pro` started and booted; a busy
  Android emulator was refused without `-Force` and restarted with it (51 s). Sessions notified. Record: docs/Release-RAM.md, "Test record (2026-12-12, Windows)".
- Status: DONE. Not run: the pasted `Free-RAM.ps1 -FreeDisk` commands (they delete files; owner's order needed).

## DONE (2026-12-15): screenshot of the Android copied-text tag

- Android emulator API 37, light, debug build of commit `f5505761` (2026-12-15): the reserved "Text that you copied" tag shows on the Address page, and a tap loads the copied text. Screenshot: [copied-text tag and tap](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-emulator-api37-20261215-address-page-copied-text-tag-and-tap-at-f5505761.png) (pushed to the image repo as `1174d21`).

## TODO (2026-12-16): merge all open PRs, track what is left

- Context: open PRs were #75 (docs, green, merged) and #73 (tracking PR, one empty commit; its comments held the pending list). No unresolved review threads on either. Single new tracking branch: `chore/pending-tasks-after-pr73`.
- Requirements: merge all open PRs after CI is green; fix conflicts; move every pending task into one new branch's PR; then start the to-do items.
- Prompt (verbatim): "Merge all open PRs into the master/main branch.after ci is green. fix merge conflict . For each open PR you merge, perform the following steps: Read the descriptions and comment sections of all PRs ready for merging; pay attention to comments that have been reviewed but not marked as resolved; identify any missing points; and move all pending tasks to the comment section of a new branch you create. In the PR description, ensure that this operation creates only a single branch to track the remaining tasks. Once all merges are complete, begin reading the description section of the newly created PR and start working on the to-do items."
- Prompt (English): the original is English.
- Status: #75 and #73 merged; the pending list is in the first comment of PR #76 (the only open PR). Checked: the iOS, Platforms and API alignment runs on master `72fdfa69` are green; `scripts/release.sh 0.1.6` dry run refuses to run off `master` (`error: not on master`), so it was not run from the tracking worktree. Remaining items need a simulator, the Windows peer or the owner (see #76).

## TODO (2026-12-18, built with hvigor, not run on the emulator): fixes for the review of PR 93 (HarmonyOS load error page and lifecycle)

Windows, `harmonyos/cylsearch`. Built with `hvigorw assembleHap` on Windows (DevEco Studio 6.0.1; the first build failed on an untyped object literal for the token, now a typed `CYLTeardownToken` class; it is BUILD SUCCESSFUL and the `FinalizationRegistry` code compiles; run-time behaviour not yet seen on the emulator): `CYLSearchPageLifecycle` gives each teardown its own unregister token (cancelling one no longer drops another teardown of the same page) and guards a runtime without `FinalizationRegistry`; `CYLSearchLoadErrorPageView` builds its placeholder model when `showing` turns true, so the failure description reaches it. Review of PR 94 (2026-12-18) applied on top: the `FinalizationRegistry` guard now runs before the teardown is stored (nothing is kept and `cancelTeardown` is false without a registry), and two tests replace the registry to see the tokens: `cancelUnregistersOnlyItsOwnToken` and `withoutAFinalizationRegistryNothingIsKeptAndCancelIsFalse`; both fail on PR 93's code (187 pass, 2 fail there) and pass here (189 of 189). Still To Do: hvigor build and the emulator run, which move the rows from UNVERIFIED to verified.

2026-12-21 (review of PR 93, second round): one unregister token per teardown in the lifecycle of the mini program, React Native and Flutter (as HarmonyOS), with the `typeof FinalizationRegistry` guard on the first two; the Android watcher posts the teardown to the main looper and survives a failing teardown; the React Native and Flutter error pages follow the dark scheme; `docs/ios-api-alignment.md` is back to `master`'s text (its generator needs the ClassifyMenu checkout and master lost its begin marker in #97); the two SonarCloud findings are fixed. Tests: mini program (node, run here), React Native, Flutter and Android JVM (CI only: no JDK 17 or Flutter here). TODO (not scored): restore the `<!-- ios-alignment:begin -->` marker on `master` and regenerate `docs/ios-api-alignment.md` with the checkout (needs its own pull request); draw the load error page in the mini program (the model has no wxml yet); `UNVERIFIED` markers stay until a build of each platform has run its code (Android and Flutter CI compile it; HarmonyOS needs hvigor).

2026-12-21 (static code first, tests last, owner's order): `CYLSearchPageLoadCoordinator` written for Flutter, React Native, the mini program and HarmonyOS from the Kotlin and iOS sources, every new symbol marked `UNVERIFIED`; the mini program error page view with its `onChange` wiring; the HarmonyOS error page honours `scenario`. Tables regenerated: Android, HarmonyOS and the mini program 0 TODO; Flutter and React Native keep one row, `CYLSearchView.launchTagView` (the launch view's tag list, not the coordinator). Checked here: mini program `npm test` 270 pass, React Native typecheck/eslint/prettier and 34 jest tests (with `--cache=false --maxWorkers=1`), `local-ci.sh --quick` with only the three machine failures. For the owner's manual verification: Dart analyze and tests, hvigor build, the WeChat developer tool, Android compile; open points: Flutter refresh handler and editing check, the HarmonyOS Retry accessibility label (the placeholder library has no label field), the mini program bar keeps its own error page model.


## DONE (2026-12-18): regenerate the committed alignment tables of PR 95

Windows. The `tables` job failed on `feat/ios-parity-100` because the eight generated docs were from before the 28 new iOS rows (588 to 616 rows). Ran the seven generators of `.github/workflows/api-alignment.yml` and committed the result; no hand edits. Scores now: Android 98, HarmonyOS 95, mini program 95, Flutter 94, React Native 94, React Native reverse 98; the new TODO rows on the non-iOS platforms are the real work left.

2026-12-21 (review of PR 95): `CYLSearchPageLoadCoordinator.deinit` now removes the pull-to-refresh header it installed (a pull after the release spun for ever), and `CYLSearchPageLoadCoordinatorTests` (six tests: error page and retry, address field, page left, header added and removed, header removed on release, an app's own header kept) is registered in the example project. Not run on this Mac (Xcode 14.2, no iOS 26.5 simulator): GitHub CI runs the suite. TODO (not scored): port the coordinator rows to the other platforms after #93 merges.

## DONE (2026-12-21): shared CI ran no scripts-registry check

- Prompt (verbatim): "Investigate and fix the \"shared CI gap\" in ChenYilong/CYLSearchViewController (iOS + Android share CI)." The exact gap was not named.
- Finding: AGENTS.md (tag `scripts`) says `bash scripts/check-scripts-registry.sh` must pass, but no workflow and no step of `scripts/local-ci.sh` ran it, so a script without a registry row passed CI on every platform. (`check-commit-message.sh` is a commit-time hook check and `check-maven-gate.sh` asks the network; both stay manual.)
- Fix: step in the `shellcheck` job of `ios.yml`, matching step in `scripts/local-ci.sh`, rows in `docs/instructions/ci-cd.md` and `scripts/` registry. Checked: registry ok (58 entries), shellcheck and actionlint clean, local-ci parity step passes. Not checked on GitHub yet.

## TODO (2026-12-23): take PR 100 to ready for merge

- Context: owner's order of 2026-12-23 16:58 NZDT, relayed by the coordinator: PR 100 (`chore/pending-tasks-after-pr93`, code head `d9bfa51`) is this session's only task.
- Requirements: mark the pull request Ready for Review; fix every open review comment and listed score deduction; merge only with base `master`, an independent score of 90 or more on the current head, no unresolved thread and green required checks; compile checks only; no tag, release or publish.
- Prompt (verbatim): "PR 96 is not in my assignment; gudgeon (ctx_67f94855e8fa) keeps it. Do not touch PR 96. Your task is #100 only (branch chore/pending-tasks-after-pr93, head d9bfa51). Proceed on #100 per the order."
- Prompt (English): the original is English.
- Acceptance: 100: every item of the PR body done. 60: the code on the branch compiles and no open review comment is left.
- Status: in progress. The score is posted on the pull request, not here, so that it names the head it reviewed.
- Progress: Ready for Review set; Flutter coordinator widget tests added; failure text and address now set before the
  `Failed` phase on five platforms; CYLTableViewPlaceHolder in the React Native iOS example pinned by commit (lock edited
  by hand, `pod install` not rerun).

## TODO (2026-12-23): PR 100, second review round

- Context: independent review of head `3b1c38a7` (no blocker; 94.25 for the code).
- Requirements: fix the page load findings (mini program shared model, React Native recycle, Flutter `text`, `stop()`,
  second failure, Flutter coordinator, React Native constructor), the small items and the documents, in one push.
- Prompt (verbatim): "Second round for PR 100. [...] Please fix the list below in one push. Do not merge, do not rename
  folders, no force push." (English already; from the coordinating session.)
- Acceptance: 100: every item fixed with a test where one can run; 60: the two-line and SonarCloud items and tests.
- Status: fixes pushed (`9beb6f2`); `CylsearchBarView.mm` not compiled, Windows and device checks open; see the pull request.

## TODO (2026-12-23): PR 100, third review round

- Context: reviewers scored head `0ede089` at 97.3 for code, tests and docs; no blocker.
- Requirements: Flutter Discover `setText`, mini program focus on a written-back text, two SonarCloud issues, the
  HarmonyOS error view redraw, an iOS test of the rebuilt error page, `refreshHandler` after `stop()`, documents, the
  pull request description, then one React Native iOS compile and one Flutter Android build.
- Prompt (verbatim): "PR 100 round 3. [...] This list closes the code part. Same branch, same workspace, one push at
  the end. Do not merge, do not close #99, do not decide the owner's open questions." (English already; from the
  coordinating session.)
- Acceptance: 100: every item done, with what did not run named; 60: items 1 to 6 with their light tests.
- Status: round 3 pushed (`fa282b1`); the owner then decided (22:54 NZDT, "1、2、3、5 同意"): close #99, move the open
  items to a tracking pull request, `runPending` not public, `launchTagView` N/A on Flutter and React Native,
  asynchronous teardown accepted; what ran and what is open is in the pull request description.

## TODO (2026-12-22): BottomSearchBar style of CYLSearchBarView (iOS)

- **Branch**: `feat/bottom-search-bar` from `master`. Do not touch PR #99 or #100.
- **Context**: design reference Orca `mobile/src/components/nav-bar/BottomSearchBar.tsx` (MIT), reimplemented natively, no code copied; owner screenshots, keyboard down and up.
- **Requirements**: keep the default navigation-bar style unchanged; new BottomSearchBar style above the CYLTabBarController tab bar; on the keyboard when editing; fixed gaps (16 pt at rest, 8 pt over the keyboard); left button configurable, hidden when unset; safe area, keyboard show, hide and interactive dismiss, tab switch, hidden tab bar, rotation, list inset; iOS only, list the other platforms' work; no change in CYLTabBarController; draft PR with screenshots; no merge, no release.
- **Prompt** (verbatim): "cylsearchbarview 在保留默认嵌入导航栏的样式基础上， 新增样式BottomSearchBar， 嵌入cyltabbar ， 样式描述如下， 用户调用此样式初始化后， cylsearchbarview显示在CYLTabBar 上方， 当点击弹出输入框时候， cylsearchbarview还是和原来一样显示在输入框顶端。 除此之外中间保持固定的间距， ，以下面的效果为准。那么就去 orca的BottomSearchBar实现为准，效果见附件 代码见https://github.com/stablyai/orca/blob/main/mobile/src/components/nav-bar/BottomSearchBar.tsx"
- **Prompt** (English): keep the default navigation-bar style of CYLSearchBarView and add the style BottomSearchBar, embedded with CYLTabBar: it shows above the tab bar, and on top of the keyboard when the field is tapped, with a fixed gap, following Orca's BottomSearchBar.
- **Placement rule**: this style floats over the list by design, against "a search bar never covers any view"; inferred from the request, to be confirmed. The list is inset so its last row stays reachable.
- **Acceptance**: 100 = every requirement verified by tests and simulator screenshots, local CI green, documents, draft PR. 60 = the style builds, tests pass, screenshots keyboard down and up.
- **Status** (2026-12-22): implemented, 8 tests in `CYLSearchBottomBarTests` pass, screenshots in docs/bottom-search-bar.md, draft PR open.
  Score 85/100 (pass). Local CI on `484e553`: 28 passed, 3 failed (stale parity tables, two missing HarmonyOS strings, an old menu row count); the three were fixed and rerun green on `8e8ef24`.
  Missing: (5) iOS 15 to 18, iPad keyboards, device, real rotation; (4) VoiceOver, tab switching and interactive dismiss have no test; (3) the macOS GitHub jobs had not finished; (3) the rule departures in docs/bottom-search-bar.md wait for the owner.
  Remaining: the TODO sections of docs/bottom-search-bar.md.

## DONE (2026-12-23): PR #101 to 90 points and ready for review

- **Branch**: `feat/bottom-search-bar`. Do not merge or release; do not touch PR #99 or #100.
- **Context**: draft PR #101 (BottomSearchBar, entry of 2026-12-22) stands at 85/100. No general pull request scoring rule was found in this repository, so the rubric below is that entry's acceptance and its four missing-point lines.
- **Requirements**: show the screenshots in the documentation itself; score the PR, list what loses points, fix until at least 90, without counting untested things; report `Example build and analyze` and SonarCloud on the head; mark ready for review only when the score is 90 or more and checks are green.
- **Prompt** (verbatim): "直接把截图放进文档中 并修复pr分数到90分，然后标记为ready to review"
- **Prompt** (English): put the screenshots directly into the document, bring the PR score to 90, then mark it ready for review.
- **Rubric** (fixed before the work; 85 already earned):

| Missing item | Points |
|:---|---:|
| Tests pass and screenshot on an iOS 17.5 iPhone (flat tab bar) | 1 |
| Tests pass and screenshot on an iPad | 2 |
| Real interface rotation, not a window resize | 1 |
| A physical device, and iOS 15, 16, 18 | 1 |
| Tab switching tested | 1 |
| Interactive keyboard dismissal seen mid-drag | 1 |
| Accessibility tree order and hidden controls checked | 1 |
| VoiceOver on a device | 1 |
| All GitHub checks pass on the head | 2 |
| SonarCloud analyzed the head with no open issue | 1 |
| The owner accepts the departures from project rules | 3 |

- **Screenshots**: embedded from the image repository (tag `assets`), not committed here; `scripts/check-screenshot-labels.sh` fails an added image.
- **Acceptance**: 100 = all rows; 90 = ready for review.
- **Status** (2026-12-23): 89/100, draft. Earned: iOS 17.5 (1), iPad (2), rotation (1), tab switching (1), interactive
  dismissal (1), accessibility tree (1), so 92 on the rubric; minus 3 for a defect the rubric did not foresee: the example's
  raised plus button takes taps over the bottom of the field (docs/bottom-search-bar.md).
  Missing: the defect (3); physical device and iOS 15, 16, 18 (1); VoiceOver on a device (1); all GitHub checks on the head
  (2); SonarCloud analysis of the head (1); the owner's acceptance of the rule departures (3).
  CI on `159777a`: `Unit tests` was cancelled 4 times with no GitHub runner; the other checks passed, local CI 31/31.
  Update (2026-12-23): the checks and SonarCloud then passed on `cf7ca65`; the score was 92/100 and the PR was marked ready.

## DONE (2026-12-23): BottomSearchBar in liquid glass

- **Branch**: `feat/bottom-search-bar` (PR #101). Do not merge or release; do not change CYLTabBarController.
- **Context**: with the liquid glass tab bar the page's content passes under it, and the raised plus button reaches above the safe area.
- **Requirements**: a geometry protocol in the core (no CYLTabBarController import; defaults 16 / 12 unchanged); conformance in the example; side insets match the glass tab bar; a larger gap than flat; the bar fully above the tab bar and tappable while content passes under it; fade and list inset checked; minimize-on-scroll checked; screenshots of both styles from the image repository.
- **Prompt** (verbatim): "advisor还需要考虑液态样式的时候的cyltabbar安全区，液态cyltabbar底部安全区左右安全区以及cylsearchbar与cyltabbar的间距在液态样式下要比扁平样式时更多。如有必要core核心层可以将cyltabbar作为可选的依赖项，通过版本管理工具比如spm是traits选择在cyl bottomsearchbar样式时引入cyltabbar。或者通过面向协议编程的方式不引入cyltabbar但通过协议约束安全区"
- **Prompt** (English): handle the CYLTabBar safe area in liquid glass: its bottom and side insets, and a larger gap between the search bar and the tab bar than in the flat style; if needed make CYLTabBar an optional dependency (SwiftPM trait), or constrain the safe area through a protocol without importing it.
- **Prompt** (verbatim, added): "特别考虑液态玻璃 允许内容穿透tabbar时候 cylsearchbar 也应在cyltabbar之上"
- **Prompt** (English): in liquid glass, when content passes through the tab bar, the search bar must still be above CYLTabBar.
- **Acceptance**: a hit test on the real CYLTabBarController shows the whole bar is tappable in liquid glass; tests pass in liquid and flat; screenshots; anything not run is marked UNVERIFIED.
- **Prompt** (verbatim, added): "cyltabbar 加号按钮可以压住cylsearch"
- **Prompt** (English): the CYLTabBar plus button may overlap the search bar.
- **Prompt** (verbatim, added): "我已经决定，cylsearchbar 的core 将 引入cyltabbar 作为可选组件，在 bottombar场景下必须引入该组件，以完成高度与间隔的默认配置。"
- **Prompt** (English): the core takes CYLTabBar as an optional component; the bottom bar requires it, for the default height and gaps. This replaces "the core imports no tab bar".
- **Status** (2026-12-23): implemented as the optional component `CYLBottomSearchBar` (pod subspec `BottomBar`). Glass side
  margin 21, gap 21, the raised button may overlap; flat 16 / 12 unchanged. 11 tests pass on iOS 26.5 and iPadOS 26.5, 10 and
  1 skipped on iOS 17.5; SwiftPM and CocoaPods consumers build with the component on and off. UNVERIFIED in glass: hidden tab
  bar, rotation, interactive dismissal, a second iPhone width, a device.
  Later the same day (PR #101, `0bd2eba`): a pushed page hiding the tab bar, rotation and a second width were checked.

## TODO (2026-12-23): PR #101 to 90 or more on the current head, then merge

- **Branch**: `feat/bottom-search-bar` (PR #101, base `master`). Deadline 2026-12-23 19:58 NZDT.
- **Context**: the last score on the pull request (95) was given for an older head. A review of `ea1dcff` gave 92/100 and found
  that a `CYLTabBarController` subclass cannot override the bottom bar's geometry.
- **Requirements**: fix every open comment and deduction that code can fix; score only from a reviewer that did not write the
  code; merge only when the base is `master`, the score is 90 or more on the head, no thread is open and checks are green.
- **Prompt** (owner's order as dispatched, English): own this pull request until merged; reach 90 or more, then keep going
  toward 100; test locally on the Mac (compile checks, not full suites); do not wait for CI before reporting.
- **Acceptance**: 100 = every deduction closed, including a device, VoiceOver and the owner's acceptance of the rule
  departures; 60 = subclass override fixed and checked.
- **Status** (2026-12-23): the three geometry methods are `open` (checked by a subclass in the tests), a tab bar at the top
  no longer counts as covering the bottom, and `CYLSearchBottomBarTests` passed 12/12 on iPhone 17 and 17 Pro Max (iOS 26.5,
  glass, with a temporary rotation check) and iPhone 15 (iOS 17.5, flat). The score of the final head is recorded on the pull
  request, not here. Open: a physical device with iOS 15, 16, 18; VoiceOver on a device; the owner's acceptance of the rule
  departures; iPad not rerun since the fade fixes (rerun 2026-12-24: 24 of 24 on iPadOS 26.5).


Update (2026-12-23 17:45 NZDT, owner, sent from the group chat): "continue fix all pr to 100 scores". A second independent
review of `0bd2eba` scored it 81.5/100 (pull request comment 7980799653); merge held. Fixed with tests: list inset ends
above the fade, fade reaches the bottom when nothing covers it, taps in the opaque strip, keyboard state after a reinstall,
no "Back" label, podspec parity by subspec, API fence, documents. `CYLSearchBottomBarTests` 16/16 on iOS 17.5, 26.5, 27.2.
The new tests were not run against the old code first (machine load). Open: restitched screenshots (image repository), the
demo gradient and the rule exceptions (owner), device and iOS 15, 16, 18.

Prompts of this entry, verbatim:

- 2026-12-23 16:58 NZDT (owner's order as the worker received it): "Owner's direct order, 23 Dec 2026 16:58 NZDT. Deadline
  19:58 NZDT today (run `date` first). You own this PR until merged." followed by the merge rules now in Requirements.
- 2026-12-23 17:45 NZDT (owner, sent from the group chat): "continue fix all pr to 100 scores"
- 2026-12-23 evening (the coordinator's task): "Independent review (not the author) scored PR 101 head 93b0e488 at 86/100.
  Fix the code-fixable deductions, then ask for a fresh independent re-score; do not self-score; do not merge until 90+ on
  the new head, green required checks, zero threads. No force push."

Result of the third review: fixed the host's hidden leading view, the undock on removal or reparenting, the SPI
documentation blocks and the superseded screenshot. Not done: a minimum CYLTabBarController version in the podspec (the
owner's rule in docs/Release.md is that the podspec names no version; needs the owner's yes) and a CocoaPods check in CI
(the owner's rule keeps CocoaPods commands out of CI).

Fourth review of `93b0e488` (relayed from the group room), fixed in the same push: the fade ends at the top of what covers
the bottom (a named cover or one the safe area holds), its sides take taps, `.arrow` keeps its "Back" label, the parity
script also rejects a root-level tab bar dependency, the documentation coverage script reads the component.
`docs/instructions/search-bar-placement.md` still says the exception waits for confirmation: the owner has not answered.

- Update 2026-12-23 22:2x: `CYLSearchBottomBarTests` 22 of 22 on iPhone 17 (iOS 26.5), glass and flat. The first run failed
  one new test in both styles (bar installed while the keyboard is up kept the 16 pt gap); fixed by applying the geometry
  again after the keyboard check. Not run: `scripts/local-ci.sh`, iOS 17.5 and 27.2, a physical device.

- Owner decision 2026-12-23 22:50 NZDT: "A" (accept the new bottom style as it is, plain page background; B was a gradient
  background as in the default style). A includes: (1) the bar floats over the list and holds no fixed place; (2) no search
  button, the keyboard's Search key does it; (3) light gray fill with a thin border, different from the default style;
  (4) the example page is plain white, no gradient. It approves no merge. `a651cfc` pushed before the pictures (sessions
  were being ended on this Mac).

- Owner order 2026-12-23 22:14 NZDT, verbatim: "Place screenshots and description table in the relevant docs; if appropriate,
  place them in the corresponding Git repository for image resources." Done: `bottom-search-bar-states-20261223.png` (8
  states from `a651cfc` plus temporary test code), image repository commit `e17e5b6`; two tables in
  `docs/bottom-search-bar.md`; README updated.

## TODO (2026-12-23): BottomSearchBar style on Android, Flutter, React Native, mini program and HarmonyOS

- **Branch**: `ChenYilong/feat-bottom-search-bar`, on top of `feat/bottom-search-bar` (PR #101, iOS). Do not touch iOS files; do not merge or publish; do not wait for CI.
- **Context**: PR #101 is the reference (API `bottomSearchBar(placeholder:)`, `installAtBottom(of:scrollView:)`, optional `navigationImage`, the two screenshot sets of docs/bottom-search-bar.md); visual reference Orca `BottomSearchBar.tsx`.
- **Requirements**: default navigation-bar style unchanged; new style above the CYLTabBar with a 16 pt gap, 8 pt above the keyboard, the left button hidden and a round close button on the right while searching; core first, then each example; static code first, tests once at the end; anything not run is marked UNVERIFIED.
- **Prompt** (verbatim, from the coordinating session, English): "Implement the BottomSearchBar style of CYLSearchBarView on every NON-iOS platform of CYLSearchViewController: Android (core + example), Flutter, React Native, WeChat mini program, HarmonyOS. iOS is done by another session in draft PR #101 (ChenYilong/CYLSearchViewController); fetch that branch first and treat its API (CYLSearchBarView.bottomSearchBar(placeholder:), installAtBottom(of:scrollView:), optional navigationImage left round button) and its two reference screenshots (keyboard hidden / shown) as the reference. Behavior: default navigation-bar embedded style unchanged; new style puts the search bar above the CYLTabBar with a fixed gap (about 16pt; when keyboard is shown the bar sits above the keyboard with about 8pt gap, left filter button hidden, round X close button on the right)."
- **Acceptance**: 100 = every platform implemented in core and example, tested, seen on a device or emulator with the keyboard down and up, documents and parity tables current, one draft PR. 60 = every platform implemented with tests that pass where a host can run them.
- **Status** (2026-12-23): 72 of 100 from a reviewer for `b3c83619` (66 for `8044a809`, 57 for `2695add0`), above the 60 line. All five platforms are implemented (core and example) and pushed to draft PR #102. On this Windows host:

| Platform | What ran | Result |
|:---|:---|:---|
| Android | `ci-platforms.sh android` with JDK 17 | passed, the new bottom bar tests among them (JDK 25 fails Robolectric) |
| HarmonyOS | `ci-platforms.sh harmonyos`; `hvigorw ... assembleHap` (`entry@emulator`) from an ASCII mirror | passed; HAP built |
| Flutter | `ci-platforms.sh flutter`; `flutter build apk --debug` of the example (compiles the Kotlin bridge) | passed; APK built |
| React Native | `ci-platforms.sh react-native`; `compileDebugKotlin` of the library | lint, types, 84 tests and the Kotlin compile passed; `index.test.tsx` does not load on this host (same on the base; it passes in CI for the base) and passes 35 of 35 with React Native mocked; the job stops there, so `prepare` was run by itself |
| WeChat mini program | `ci-platforms.sh miniprogram` | 275 of 275 |

  UNVERIFIED on every platform (nothing was started on a device, emulator or DevTools): keyboard motion, the place above the tab bar and the raised plus button, rotation, dark mode, screen reader order, screenshots. Missing points are the TODO list of [bottom-search-bar.md](bottom-search-bar.md), "Other platforms".

- **Owner's order** (2026-12-23 16:58 NZDT, deadline 19:58): take PR #102 to 90 or more from a fresh review of its head
  and mark it ready; compile checks only; merge only with base `master`. A review of `2695add0` scored 57. Fixed after it:
  the Android bar sat behind a floating tab bar and jumped during the keyboard animation; the geometry of a Liquid Glass
  tab bar on every platform; the Flutter keyboard overlap; the shared keyboard mode on HarmonyOS; no demo on iOS in
  Flutter and React Native. The failed iOS checks on `6b6bf650` had no macOS runner ("job was not acquired"), not a test
  failure.

## TODO (2026-12-23): BottomSearchBar demo screenshots and the optional tab bar component (PR #102)

- **Context**: PR #102 at `90b96d65`, 67 of 100 from a reviewer; nothing had been run on a device.
- **Requirements**: run the demos (Android emulator, HarmonyOS emulator, WeChat DevTools) and publish screenshots with platform
  and version (image repository, a status table in docs, a README link, a PR #102 comment); fix the conflict with #101 and
  review items 14-16, 19-22, 29; fresh score from a reviewer that wrote no code; no merge; Ready only at 90 or more.
- **Owner decision** (2026-12-23): CYLTabBar is an optional component of the core on every platform; using the bottom search
  bar requires it, and it supplies the default spacing and safe area (more spacing in liquid glass than flat; the plus button
  may overlap the bar and does not enlarge the gap). Projects that do not use the bottom bar do not pull it in; the consumer
  override stays. If a platform has no usable CYLTabBar, or the CYLTabBarController repository must change: stop and report.
- **Prompt** (verbatim, relayed by the coordinator, English): "The owner explicitly asks you to RUN the demos and wants to see
  screenshots before deciding." "CYLTabBar is an OPTIONAL component of the core on every platform; using the bottom search
  bar REQUIRES it, and it supplies the default spacing and safe-area configuration (liquid style has larger spacing than
  flat; the plus button may overlap the search bar and must not enlarge the gap)."
- **Acceptance**: 100 = screenshots on all five platforms, the optional component on all five, the review items closed, 90 or
  more. 60 = screenshots of the platforms that can run, each blocked one with its exact step.
- **Status** (2026-12-24): run on Android, HarmonyOS, Flutter, React Native and the DevTools simulator; the optional
  component, the review items and the score are carried on in "PR #102 to 100 from the 40-row re-score" below.

### Run results (2026-12-24, PR #102)

- Seen running: Android 17 emulator, HarmonyOS 6.0.1 emulator, WeChat DevTools simulator (docs/bottom-search-bar.md, "Other platforms, seen running"). Found and fixed: gray fade (HarmonyOS), back arrow shown as text (mini program demo).
- Done later with #102: Flutter and React Native on Android were seen running, the Android tests of the color fix and the inset change pass, and flat style was seen (docs/bottom-search-bar.md). What is still not run is listed in pull request #107.
- Done later with #102: the optional tab bar component (an add-on on every platform, none published). Its publishing, the remaining review items and the `&#x2039;` / `&#x203A;` entities in the mini program core navigation buttons (not checked) are followed in pull request #107.

### CYLTabBar as the bottom bar's optional component: what is known (2026-12-24)

Built later the same day (docs/bottom-search-bar.md, "Room for a floating tab bar: the optional add-ons"); what was
known before. Registry answers on 2026-12-24 (HTTP status of the package page, contents not read): Maven Central
`io.github.chenyilong:cyl-tab-bar-controller` 200, pub.dev `cyl_tab_bar_controller` 200, npm
`cyl-tab-bar-controller-react-native` and `cyl-tab-bar-controller-miniprogram` 200; ohpm `cyl-tab-bar-controller` 404 at
the address tried (UNVERIFIED as absence). Whether each public API exposes style, height and margins to a consumer is
still to be checked before a module is added.

Flutter, checked in the pinned `flutter_cyltabbar` (b10d4702): `CYLTabBar` sizes itself to the bar, the safe area and the
plus button's rise, and keeps that height private (`cyl_tab_bar.dart`, `_height`, set by `onTabBarLayout`). No public API
gives the bar's height without the rise. Corrected 2026-12-24: the 21 pt gap needs no CYLTabBarController change; the page
runs behind the tab bar and passes the covered height (the 40-row review, row 9). React Native and the other platforms:
not checked for this.

### Second run (2026-12-24 07:12 to 07:20 NZDT, at 6609c7c2)

- Android `CYLSearchBottomBarTest` passed and the app was rebuilt; recaptured at rest, keyboard up, dark and landscape (the close
  button is now a circle). React Native built and seen at rest and keyboard up: about 38 dp over the glass capsule instead of
  21, as in Flutter (about 40 dp). This replaces the Flutter and React Native UNVERIFIED line of the first run.

### CYLTabBar component: not built, what each pinned tab bar exposes (2026-12-24)

Superseded the same day: every platform has its add-on now, none published (their names and publishing are not
decided). Found by name search in the pinned sources, not by building against them:

- Android: `CYLTabBarController.tabBarStyleType` and `tabBarHeight`; the bar also dispatches its height as insets. Buildable.
- HarmonyOS: `CYLTabBarStyleType` and `CYLTabBarDefaultHeight`; the floating bar's height is published as
  `CYLBottomOverlayInsetStorageKey` (`onBottomOverlayInsetChange`).
- React Native: no exported height or inset name in `cyl-tab-bar-controller-react-native`; likely needs that package.
- Flutter: blocked, the height without the plus button's rise is private (above).
- Mini program: not checked.

## TODO (2026-12-24): PR #102 to 100 from the 40-row re-score

- **Context**: PR #102 at `cf5d1fc1` scored 65.55 of 100 by an independent review (PR comment 8006392959, 40 rows).
- **Requirements**: owner's standing order: 100 points, non-iOS on Windows. In order: rows 1 and 6 on an API 34 emulator with
  three-button navigation before any Android change; the optional CYLTabBar component on Android, Flutter, React Native,
  HarmonyOS and the mini program (rows 2, 3, 4, 5, 8); row 23, then rows 9 and 10; row 11 (hvigor build and emulator);
  the rest. Rows 15 (a phone) and 28 (the owner's art) stay open. The iOS folders of the Flutter and React Native wrappers
  belong to a macOS worker. No Ready, no merge; a fresh score from a reviewer that wrote no code after rows 1 to 10.
- **Prompt** (verbatim, relayed by the coordinator, English): "Owner's standing order: 100 points, non-iOS on Windows. Do
  these in order" ... "The owner already decided it is optional in the core and required for the bottom bar. If a platform
  needs a published package name you cannot create, or a CYLTabBarController repo change, report that platform to me
  instead of editing the repo."
- **Acceptance**: 100 = the rows closed with tests or runs, except 15 and 28. 60 = rows 1 to 10 closed or reported blocked.
- **Status** (2026-12-24): scored 88.7 at 41eb658d (rows 4 and 6 partly done, row 7 open) and 92.2 at 110465d6; what those scores left is being closed.

## TODO (2026-12-24): iOS bridges of the BottomSearchBar style, review fixes (#105)

- Context: the independent review scored the bridges at `e4cd162` 93.5 of 100 (table:
  https://github.com/ChenYilong/CYLSearchViewController/pull/105#issuecomment-8012127220).
- Requirements: rows 1, 3, 4, 6, 9, 10 and 11 of the table; the iOS room values; the React Native example on iOS; the
  keyboard events on iOS; the Flutter example's splash screen; the tests of row 8; the "Android only" notes and tables;
  run both wrappers on iPhone 17, iOS 27.2, and replace the pictures. #105 stays a draft, no merge, no release.
- Prompt (verbatim, start of the dispatch): "Your bridges at e4cd162 are accepted: the independent review scored them
  93.5 of 100, no blocker. This batch takes them to 100. Same branch, #105 stays a draft into
  ChenYilong/feat-bottom-search-bar, do not merge." (English already.)
- Acceptance: 100 when every row is fixed, tested and seen on the simulator; 60 when the code and unit tests are done.
- Status: code, Jest (139 of 139), `tsc` of `src`, `flutter test` (138 and 16) and the tables done; the simulator runs
  were done later on iOS 26.5 (the 17:30 line below).
- 2026-12-24 12:57 NZDT: no build window in 45 minutes (0 to 0.4% idle, other `xcodebuild` runs), so nothing was built or
  run on iOS. To do: both wrappers on iPhone 17 iOS 27.2 as the dispatch lists, `RunnerTests` with a local path override,
  the core test, the new pictures.
- Flutter and the optional component (plan): `CYLBottomSearchBar` belongs to the optional package
  `flutter_cylsearch_bottombar`, with an iOS plugin of its own that links the product once a release has it; the plugin
  `flutter_cylsearch` looks for the factory at run time (run on 2026-12-24 with the product linked by the plugin's own
  package; UNVERIFIED when the optional package or the app links it) and does not depend on the product.
- 2026-12-24 17:30 NZDT, on iPhone 17 iOS 26.5 at `3f51051` (Xcode 27.2, macOS 27.4): Flutter `RunnerTests` with a local
  override that has the component: `** TEST SUCCEEDED **` (2 tests, 1 skipped, 0 failures,
  `testBottomBarKeepsItsLookThroughAnUpdate` passed); with the published 0.1.5: `** TEST SUCCEEDED **` (2 tests, 1
  skipped, 0 failures); React Native Release and Flutter Debug app: `** BUILD SUCCEEDED **`. Flutter left the splash
  screen in 3 of 3 cold starts. Demos in glass and flat, light and dark: measured values in `bottom-search-bar.md`. Jest
  142 of 142, `flutter test` 139 and 18, `flutter analyze` clean, tables unchanged after merging `a9bcf63`. Open: the
  React Native bar lags behind the keyboard; the React Native example's tab bar keeps its capsule look in flat, so its flat
  values are the search bar's own geometry; the pictures are not published; the core test was not rerun here.
- 2026-12-24 18:30 NZDT, the two faults above fixed on iPhone 17 iOS 26.5: the React Native bar rides in the keyboard's
  own animation (at least 8.3 pt above it in every recorded frame of a rise, also with JavaScript blocked for 500 ms) and
  the example builds the flat tab bar (83 pt high; sides 12, gap 16, keyboard 8). Flutter: the strip reaches the page
  bottom under the keyboard (seen in the glass demo with the keyboard up, screenshot of 18:29) and a removed appearance
  keeps the app's placeholder; `RunnerTests` `** TEST SUCCEEDED **` (2 tests, 1 skipped) with the local override that has
  the component, `testBottomBarKeepsItsLookThroughAnUpdate` passed. Jest 143 of 143, `flutter test` 140 and 18, tables unchanged. Open: publishing the pictures; the
  React Native recycling change and iOS 27.2 (UNVERIFIED); the plus button over its title in flat (addressed in the next entry).
- 2026-12-24 20:35 NZDT, on iPhone 17 iOS 26.5 (Xcode 27.2, macOS 27.4): the flat plus button is raised by 16 on iOS in
  both wrapper examples and React Native keeps an appearance's placeholder (tried: appearance only, another prop changed, appearance removed, prop
  set, prop removed, appearance added again, both set, prop removed with the appearance kept). React Native glass: touches
  through the full-page rider and the list at its end behave as expected; after filtering at the end, hiding the keyboard
  moves the rows about 240 pt in one frame (not fixed). Flat: the button overlaps the field by about 3 pt and Flutter cuts
  the ends of its title. Pictures published (commit 4c6766b). Open: a page inside a `KeyboardAvoidingView` (`raised`).

## DONE (2026-12-26): address page demo, drop a failed `/missing` task from the running set

- Context: pull request 107; `CYLSlowDemoPages` in `CYLSearchExample/CYLSearchAddressDemoViewController.swift` called
  `didFailWithError` for `…/missing` and kept the identifier in `running`, so the set grew with each failed load.
- Requirements: remove the identifier there, as the success path does; small change; compile the example and run a
  related test; do not push while a run of the current head is queued (wait up to 2 hours); pull request stays a draft.
- Prompt (verbatim and English, the coordinator's): "the /missing branch calls task.didFailWithError but never removes
  the identifier from the running set, so the set grows with each failed load. Remove it there, as the success path does."
- Acceptance: 100: identifier removed, example builds, related test passes, pushed; 60: removed and builds.
- Status: done (100; push held on 2026-12-26 08:22 NZDT for the iOS run of `6333c5c`, pushed after all checks of
  `ccd1995` passed). 2026-12-26 03:28 NZDT, Xcode 27.2, iPhone 17 iOS 26.5 simulator: the example built and
  `testTheAddressPageOpensOnlyItsOwnAddresses` passed (1 test, 0 failures). The `running` set is private, so no test
  checks its size.

## TODO (2026-12-26)
- Context: draft pull request 107, the two unticked **[Mac]** boxes about clipped titles.
- Requirements: (1) iOS tag editor, manage mode: the "Done Managing" title is whole. (2) Flutter on iOS, flat style: find why the title under the raised plus button is cut; whole title, or a linked CYLTabBarController issue. Find each cause by a run; no work-around for another library's fault; keep the PR a draft.
- Prompt (verbatim, English): "work on the to-dos of PR 107, keep it a draft, never merge, never mark it ready."
- Acceptance: 100 = both boxes meet their Done-when, with labelled light and dark pictures; 60 = both causes found by a run and written down.
- Status: DONE (2026-12-26) for the Flutter box; the "Done Managing" title is **not** fixed (cause in CollectionViewClassifyMenu). Score 75.
- Cause, "Done Managing" (measured in a run): CollectionViewClassifyMenu caps a section header's accessory view at 30% of
  the header's inner width (`CYLTagListHeaderRoom.accessoryFraction`, `CYLTagListView.swift:90`, mirror 1.0.1, same on the
  main repository's `master`), although "My Tags" leaves room. The button is 103.8 pt wide and needs 108. No option changes
  the cap; nothing is worked around here.
  Check: the header is 402 pt wide with 28 pt at each side (the button ends at 374), and 0.3 x 346 = 103.8, the measured
  width. Two ways to fix it, the owner's choice: change CollectionViewClassifyMenu and release its mirror, or change the
  example (for example a shorter title). No issue was opened in that repository.
- The Flutter example was built in a copy against this checkout's `Sources` (it does not compile against the released
  0.1.5); 1.101.2 is the version in its committed `Package.resolved`.
- Cause, Flutter plus title: CYLTabBarController leaves the button's content view clipping when the title is inside its
  rectangle; its rounded corners cut the title. Reported as https://github.com/ChenYilong/CYLTabBarController/issues/904.
- ![iOS tag editor, manage mode, light and dark: "Done Managing" cut](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-tag-editor-done-managing-clipped-pr107-20261226.png) iOS, iPhone 17 simulator, iOS 26.5, Xcode 27.2, host macOS 27.4; commit bc8eb312, 2026-12-26 NZDT, CollectionViewClassifyMenu-Swift 1.0.1.
- ![Flutter iOS flat style, light and dark: plus title cut](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-ios-flat-plus-title-clipped-pr107-20261226.png) Flutter 3.47.9 debug, iPhone 17 simulator, iOS 26.5, Xcode 27.2, host macOS 27.4; commit bc8eb312, 2026-12-26 NZDT, CYLTabBarController 1.101.2.
- ![Plus title as shipped and with the clip off](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-ios-flat-plus-title-clip-off-pr107-20261226.png) Flutter 3.47.9 debug, iPhone 17 simulator, iOS 26.5, Xcode 27.2, host macOS 27.4; commit bc8eb312, 2026-12-26 NZDT, CYLTabBarController 1.101.2; the clip was turned off in lldb only.
- TODO (25 points): "Done Managing" whole. Needs a CollectionViewClassifyMenu change (let the accessory take the room the
  title does not use), then a new mirror release, then light and dark pictures.

## TODO (2026-12-27): move long agent files, the skills and the learn-codebase files into `docs/instructions` (step 1)

- Context: branch `ChenYilong/investigate-ci-workflows`, from `master` `044fd11`; open draft pull requests 107 and 108 belong to other sessions.
- Requirements: inventory every agent instruction file with its line count; agent files over 200 lines go to
  `docs/instructions/` (same file name), the skills and the learn-codebase files too, in subfolders; update every link;
  `docs/learn-codebase/README.md` exists afterwards, in English; no workflow file changes; one draft pull request, never
  merged, never marked ready.
- Prompt (verbatim, the original is English): "Step 1, do not change CI yet. Find every agent instructions file in the repo (CLAUDE.md, AGENTS.md, skills files, learn-codebase files, any tag files for git operations and for ci cd). Count lines of each. Any agent file over 200 lines: move it into docs/instructions/ (keep the file name), and put the skills files and the learn-codebase files there too, in a sensible subfolder. Update every link to a moved file. If docs/learn-codebase/README.md does not exist, create it, written entirely in English, describing what the learn-codebase files are and where they now are."
- Step 2 (owner: first mark the pull request ready, then CI runs): every `pull_request` workflow skips drafts.
- Acceptance: 100 = every move done, no new broken relative link, skills still load through `.agents/skills` and
  `.claude/skills`, the mirror keeps its layout, local CI green, draft pull request open; 60 = moves done and links updated.
- Status (2026-12-27): steps 1 and 2 pushed, draft pull request 109. Local CI `--quick` on `8a7b857` in a clean worktree: 25 passed, 0 failed.
  On the draft, the `pull_request` runs of `8a7b857` ended `skipped`. Score 90. TODO: macOS jobs not run (5); the ready-for-review
  start not seen (5). In this checkout on an external volume, three quick steps fail on `._` files; a clean worktree passes.

## DONE (2026-12-27): category and platform record of the instruction files (item 137)

- Context: branch `docs/instruction-categories` from the head of pull request 109 (`1fbb928b`, open), which already moved
  the skills and learn-codebase into `docs/instructions`. Pull requests 110 to 112 belong to other sessions.
- Requirements: locate the instruction files, skills, `docs/instructions` and `docs/learn-codebase`; categorize each, with
  the platform only when the content names one; agent files at 200 lines or fewer; `docs/learn-codebase/README.md` exists,
  in English; draft pull request, nothing merged; no iOS example change; no other repository changed.
- Prompt (verbatim, the original is English): "Locate the files that hold this project's instructions: the agent
  instruction files (CLAUDE.md, AGENTS.md, SOUL.md-like files, .claude/, .agents/), the skills, docs/instructions,
  docs/learn-codebase. Confirm the category of each piece of content first. If any agent instruction file is over 200
  lines, move the right parts into docs/instructions, along with the skills files and the learn-codebase files. Leave a
  short pointer in the agent file. Every agent file must end up at 200 lines or fewer. If docs/learn-codebase/README.md
  does not exist, create it. Write the whole document in English. Make sure it is saved. Platform rule: when you
  categorize, add the platform (iOS, Android, HarmonyOS, Flutter, React Native, mini program, web, Mac) whenever the
  content names one. If nothing matches, do not add a platform."
- Acceptance: 100 = every file in the record with category and platform, links resolve, agent files at 200 lines or fewer,
  draft pull request open; 60 = record written and pushed.
- Status (2026-12-27): table in `docs/instructions/meta.md`; `AGENTS.md` 180, `instructions.md` 180, `CLAUDE.md` 4 lines before
  and after; relative links resolve; draft pull request 113 on pull request 109. Score 100. No local CI run (documents only).

## DONE (2026-12-28): merge `master` into pull request 109

- Context: branch `ChenYilong/investigate-ci-workflows`, head `1fbb928`, GitHub reported it conflicting after pull requests 108 and 115.
- Prompt (verbatim, owner's order as relayed, English): "fix merge conflict, https://github.com/ChenYilong/CYLSearchViewController/pull/109"
- Result: merge commit (no rebase). The new `lint.yml` got the draft skip; `scripts/lint.sh` and the ESLint config exclude the
  moved skills. Not run: PowerShell lint (no `pwsh`), macOS build jobs.

## TODO (2026-12-29): update the skills plugin and docs for the moved skills and learn-codebase files

- Context: branch `docs/plugin-json-instructions-29-dec`, from `master` `1d1c6b3` (pull request 109 merged); pull request base: `master`.
- Requirements: update path references that still point to the old learn-codebase and skills locations; keep every JSON file valid; do not change paths that did not move or that the `-Swift` mirror needs.
- Prompt (verbatim, the original is English): "we updated master location of learn-codebase and skills files ... after the merge change it to docs/instructions/learn-codebase. so we should update skills plugin.json docs"
- Acceptance: 100 = stale references updated, `claude plugin validate .` still lists three skills, mirror layout still loads, pull request open; 60 = stale references updated.
- Status (2026-12-29): stale references updated; `.claude-plugin/plugin.json` unchanged on purpose: in a simulated mirror layout, `claude plugin validate` fails with `Path not found` for all three skills when repointed to `docs/instructions/`. Score 90. TODO: the real mirror sync and install were not run (10).

## DONE (2026-12-28): merge pull request 109's branch into pull request 113 (item 178)

- Context: pull request 113 (`docs/instruction-categories`, head `177b706`) conflicted with its base at `c2e3c0c`.
- Prompt (verbatim, the original is English): "fix merge conflict for all open PRs". Requirement for this session: merge
  commit, no rebase or force push, both sides kept, nothing merged into the base.
- Result: one conflict, `docs/task-log.md`, both entries kept. Agent files 180, 180 and 4 lines. Script registry, shell and
  YAML lint, merge-conflict gate and relative links pass. Not run: other lint targets, local CI, builds (documents only).
