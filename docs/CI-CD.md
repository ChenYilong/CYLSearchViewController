# CI/CD

`.github/workflows/ios.yml` is modeled on CYLTabBarController's
`.github/workflows/ios.yml` at its newest commit across all branches:

| Field | Value |
|:---|:---|
| Commit | `d574501c1af217fb91347845085b46f047644ad9` |
| Branch | `feat/cross-platform-components` |
| Commit date | 2026-11-11 17:40:12 +1300 |

## Triggers

Pull requests, pushes to `master` and to `claude/**` branches, and manual runs
(`workflow_dispatch`). A newer run on the same ref cancels the older one.

## Jobs

| Job | Runner | What it does | Upstream counterpart |
|:---|:---|:---|:---|
| Changes | `ubuntu-latest` | A pull request that changes only `docs/`, `assets/` or `*.md` skips the macOS steps; the jobs still pass | Same |
| shellcheck | `ubuntu-latest` | `shellcheck scripts/*.sh` | Same |
| Public API comments | `ubuntu-latest` | `scripts/check-public-api-comments.sh` (AGENTS.md, "Comments on public API") | New here |
| Cold package resolve evidence (NOT applied) | macOS | Patch `docs/todo/20261204/cold-resolve-job.patch`: `scripts/spm-cold-resolve.sh` twice cold, then `REUSE=1`; uploads the logs; never fails the run (UNVERIFIED, 2026-12-05) | New here |
| Swift package core | macOS | `scripts/ci-build-core.sh` | Same |
| Example build and analyze | macOS | Takes its dependencies through Swift Package Manager and runs `scripts/ci-build-example.sh build` and `analyze`; fails on warnings in `Sources/` | `framework` + `examples` |
| Unit tests | macOS | `scripts/unit-tests.sh` (test action of the shared `CYLSearchExample` scheme) | Same |

Not copied: the Carthage job (this pod ships no XCFramework) and the demo
matrix (this repository has one example).

The macOS runner is `macos-26`. Set the repository variable `MACOS_RUNNER` to
use another one (for example `xcode-27`) without editing the workflow.

## Sibling dependency

The example takes CYLTableViewPlaceHolder and the other sibling libraries through Swift Package Manager; CI clones no
sibling folder (`scripts/ci-checkout-dependencies.sh`, for the removed Podfile, was deleted on 2026-12-27).

## Run locally

```sh
scripts/check-public-api-comments.sh
scripts/ci-build-core.sh
rm -rf build && scripts/ci-build-example.sh build
scripts/ci-build-example.sh analyze
scripts/unit-tests.sh "iPhone 17"
scripts/local-run-environment.sh
```

## Status

- First runs: `master` passed every job on 2026-11-11 (run 43007916007).
  On `feat/search-bar-view` (run 43100220331, 2026-11-12) every job passed
  except "Fail on warnings in Sources/", which found one analyzer warning:
  `-[CYLSearchBarView resignFirstResponder]` did not call super
  (`osx.cocoa.MissingSuperCall`). Fixed; a local analyze of the shared scheme
  reports no warning in `Sources/`.
- Warning count in `Sources/`: 0 (local analyze, Xcode 27.2). The pods have
  analyzer issues of their own; the gate covers `Sources/` only.
- `scripts/local-run-environment.sh` (copied from CYLTabBarController with
  attribution) writes the first line of `ios.yml`:
  `# local-run-environment: macOS 27.3 (26C5035r), Xcode 27.2 (27B52)`.
  Run it before a local build.

## Decisions

- The sibling `CYLTableViewPlaceHolder` follows its default branch, so CI
  finds a breaking change there early. If it breaks this repository, set
  `CYL_PLACEHOLDER_REF` in the workflow to the last good commit.
- The "CYLTabBarController commit" step only warns when the Podfile pin is not
  the newest upstream commit. The newest commit moves several times a day
  (`caf3c92` to `d36c708` on 2026-11-11 and 12), so failing would block
  unrelated changes; the pin is refreshed with `scripts/latest-cyl-commit.sh`.

## Maintenance

- When upstream `ios.yml` changes, compare it and update this workflow and the
  commit recorded above.

## DONE (2026-11-12): screenshot rules in the build and CI/CD sections

- Context: screenshots of this repository so far live in `docs/assets/` (for example the Swift ports in
  `docs/search-api-comparison.md`, taken on the iPhone 17 simulator, iOS 26.1). The rule is asked while the Swift
  migration of the core (`docs/swift-migration.md`) is in progress on `feat/swift-core`; tasks run in the order
  they were given, so this one follows it.
- Requirements:
  1. Find the build / CI/CD sections of the instruction files and the skills; create them where missing; make sure
     the text is written. Everything in English.
  2. Every screenshot, CI/CD screenshots and local build screenshots alike, is saved with the related document in
     `docs/` (create a document when none fits) and committed to the git repository.
  3. When the result looks as expected, update `README.md` with the latest screenshots (find the section, or create
     it).
  4. Label each screenshot with the platform (iOS, Android, Flutter, React Native, HarmonyOS, mini program), the
     environment (OS version, simulator version, platform SDK version), the repository version or commit link, and
     the time it was taken.
  5. Use clear, original-resolution screenshots.
- Prompt (verbatim): "continue in order. 找到instructions相关文件，以及skills相关文件，找到构建build ci cd章节。如果没有就新建，确保写入成功，全英文写入如下内容：所有截图，包括CI CD截图以及本地构建截图，全部保存在docs文件夹相关文档中，如果无相关文档就新建文档，保存图片到git仓库。并在合适的时机，你认为效果符合预期就更新最新图片到readme，找到相关章节如果没有就新建，并标注运行平台iOS android flutter reactnative 鸿蒙 小程序。运行环境 操作系统版本，模拟器版本，对应平台版本sdk版本（iOS android flutter reactnative 鸿蒙 小程序）本仓库版本号或commit地址。当前时间。截图使用清晰原图。"
- Prompt (English): "Continue in order. Find the instruction files and the skill files, and their build / CI/CD
  section; create it if missing, make sure it is written, and write the following, all in English: all screenshots,
  including CI/CD screenshots and local build screenshots, are saved in the related document in the docs folder
  (create one if there is none) and the images are saved to the git repository. At a suitable time, when you judge
  the result as expected, update README with the latest images (find the related section or create it), and label
  the platform (iOS, Android, Flutter, React Native, HarmonyOS, mini program), the environment (OS version,
  simulator version, the platform's SDK version), this repository's version number or commit link, and the current
  time. Use clear original screenshots."
- Additional requirements (second prompt, same day):
  6. Take and publish screenshots at key milestones: when a `TODO` or `Linux` note can be removed, when a PR can be
     merged, or when the result is judged as expected with no bug and no open issue.
  7. README screenshots show the key details, cropped; not full screen unless needed. Combine several key details
     into one stitched image.
  8. Stitching layout, in order of preference: one image per row stacked top to bottom (easiest on a phone; the
     prompt says "横向排布", read here as the vertical arrangement because the last choice is horizontal), then two
     columns over several rows, and last a horizontal row of at most three images.
  9. The rules go into the build / CI/CD sections of the instruction files and the skills (created when missing),
     in English, with the requirements above.
- Prompt 2 (verbatim): "追加截图细节，全英文：关键节点指的是比如可以删除todo关键词，或者Linux关键词，或者可以merge pr。或者你评估已经符合预期效果无bug 无issue。readme中展示的截取关键细节，如无必要不要全屏截取。最好是采用凭借格式展示多个关键细节。拼接截图，优先采用横向排布，方便手机端查看。其次是双列 多行拼接。最差是横向拼接。横向拼接一行最多三列。找到instructions相关文件，以及skills相关文件，找到构建build ci cd章节。如果没有就新建，确保写入成功，全英文写入如下内容：所有截图，包括CI CD截图以及本地构建截图，全部保存在docs文件夹相关文档中，如果无相关文档就新建文档，保存图片到git仓库。并在合适的时机，你认为效果符合预期就更新最新图片到readme，找到相关章节如果没有就新建，并标注运行平台iOS android flutter reactnative 鸿蒙 小程序。运行环境 操作系统版本，模拟器版本，对应平台版本sdk版本（iOS android flutter reactnative 鸿蒙 小程序）本仓库版本号或commit地址。当前时间。截图使用清晰原图。"
- Prompt 2 (English): "Add screenshot details, all in English: key milestones are, for example, when the TODO
  keyword or the Linux keyword can be deleted, when a PR can be merged, or when you judge the result as expected with
  no bug and no issue. README shows cropped key details; do not capture the full screen unless necessary. Preferably
  show several key details in a stitched format. Stitched screenshots: prefer the horizontal arrangement, easy to
  view on a phone; next, two columns over several rows; worst, horizontal stitching, at most three columns in a row.
  (Then the first prompt's rules again: build / CI/CD sections, screenshots in docs, README update with platform,
  environment, version or commit, time, clear original images.)"
- Result: the rules are in `AGENTS.md` (Verification → "Screenshots of builds and CI/CD"), `instructions.md`
  ("Screenshots of builds and CI/CD", next to Verification), `docs/instructions.md`, the `cyl-verify` skill (CI/CD →
  "Screenshots"), the `cyl-docs` skill ("Screenshots in docs and README") and a pointer in every other `cyl-*`
  skill. New tool: `scripts/stitch-screenshots.swift` (one column = top to bottom, two columns, or a row of three).
  First use: `README.md` has a new "Screenshots" section with four cropped key details of the all-Swift build,
  stacked top to bottom and labeled with platform, host, simulator, SDK, commit and time; the same image and labels
  are in `docs/swift-migration.md`, and the port screenshots in `docs/search-api-comparison.md` got their labels.
- Interpretation recorded: the first layout preference ("横向排布") is read as stacking top to bottom, because
  the last preference is the horizontal row; to be confirmed by the user.
- Confirmed and corrected by the user (2026-11-12): "更新instructions相关文件以及skills里关于截图的我的错误描述拼接顺序：全英文写入：原话里"优先横向排布"和"最差是横向拼接"互相矛盾。更正为优先竖向排布。" (English: in the instruction and skill files, correct my wrong description of the stitching order: "prefer horizontal" and "worst is horizontal" contradict each other; correct it to prefer the vertical arrangement.) Written into `AGENTS.md`, `instructions.md` and every `cyl-*` skill.

## Concurrency: a started run finishes (2026-11-17)

`ios.yml` uses `cancel-in-progress: false`. Several sessions push to the same branch within minutes; with
`cancel-in-progress: true` every push cancelled the running iOS run, and on 2026-11-17 no iOS run finished for more
than two hours. GitHub keeps at most one pending run per concurrency group and replaces it with the newest push, so a
started run completes and the next one tests the newest commit.

## DONE (2026-11-17): Example screenshots in iOS CI

- **Context**: `ios.yml` builds and tests the example but takes no screenshots (progress board row 20 in
  `docs/animated-icon-component.md`); CollectionViewClassifyMenu's `ios.yml` has an "Example screenshots" job
  (`scripts/example-screenshots.sh`, `scripts/publish-screenshots.sh` to the `ci-screenshots` branch). The example
  already opens screens from launch arguments: `-CYLDemoTab <index>` (tab) and `-CYLDemoRow <index>` (a row of the
  demo menu). Artifact storage is blocked from the cloud sessions, so the images go to a `ci-screenshots` branch too.
- **Requirements**: add a screenshot job to this repository's CI; fix ClassifyMenu's publishing (done there:
  pull request runs published under the merge commit).
- **Prompt (verbatim)**: "to fix the screenshot publishing in ClassifyMenu and add a screenshot job to CYLSearchViewController's CI"
- **Acceptance** (pass 60, full 100): job in `ios.yml`, shellcheck and actionlint clean (30); a run publishes all
  10 screens to `ci-screenshots/<branch>/<head sha7>/` (30); every image checked and correct (20); a labelled crop of
  the animated icons in `docs/assets/` (20).
- **Status**: done, score 100 of 100 (2026-11-19). Runs for `c858644` and `4346ede` published all 10 screens to
  `ci-screenshots/feat-harmonyos-parity/<sha7>/`; every screen renders (tabs, the five demo menu rows, the SwiftUI SVGA
  tab bar). Fixed afterwards: the tab order is search, examples, search bar (plus), tag style, discover, so the files
  for tabs 2 to 4 are now `tab2-search-bar`, `tab3-tag-style` and `tab4-discover`; they are published since `0d524e7`.
  2026-11-19: runs for `a3a298e`, `d2d65b2` and `2852f76` had no `tab0-search` ("the app is not running", 3 attempts,
  "Child process terminated with signal 13: Broken pipe"). Cause: under `set -o pipefail`,
  `launchctl list | grep -q` failed when `grep -q` stopped reading early, so a running app looked stopped. Fixed in
  `scripts/example-screenshots.sh`: the list is read into a variable first. Run 44388884124 for `37c96d3` (the fix):
  every job passed, "10 screenshots, 0 failed", all 10 in `ci-screenshots/feat-harmonyos-parity/37c96d3/` checked
  (each shows its tab or demo menu row, `tab0-search` included).

![iOS CI, iOS 26.5 SDK, iPhone 17 simulator, Xcode 26.6, commit 4346ede, 2026-11-17 21:46 UTC: SVGA header of the examples tab and the SwiftUI host's SVGA tab bar](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-ci-animated-icons-svga.png)

iOS, iPhone 17 simulator, iOS SDK 26.5 (`iPhoneSimulator26.5.sdk`), Xcode 26.6, GitHub runner `macos-26`; commit
[`4346ede`](https://github.com/ChenYilong/CYLSearchViewController/commit/4346eded702595c90f60aff11e986e8501e67854);
taken 2026-11-17 21:46 UTC. Top: tab 1 (`-CYLDemoTab 1`), the SVGA header. Bottom: menu row 4, the SwiftUI host's
tab bar with SVGA icons. Cropped, original pixels.

## DONE (2026-12-02): tag `ci-cd`, never idle while CI runs

- **Context**: branch `feat/harmonyos-parity` (PR #11); at the time the iOS workflow of `5054a777` was pending and earlier iOS runs had been
  cancelled by newer pushes.
- **Requirements**: find the instruction files (root agent files, `docs/instructions/`, skills), classify the rule, write it in English; when a
  root file would pass 200 lines, put the text in `docs/instructions/`; add a skill; run the rule once in this task: every time a CI result is
  awaited, run the equivalent checks locally and debug and fix local failures.
- **Prompt (verbatim, Chinese)**: "更新 或新增ci cd tag：每一次需要等待ci结果的时候 等ci的同时，在本机运行与ci任务相同效果 等效的本机验证 调试修复ci失败。"
- **Prompt (English)**: Update or add a ci-cd tag: every time a CI result has to be awaited, run, while CI runs, the equivalent verification on this
  machine, and debug and fix CI failures.
- **Result**: tag `ci-cd` in `AGENTS.md` and `instructions.md` (long bullets unwrapped to stay at 199 lines), full rule in `docs/instructions/ci-cd.md`
  (job-to-command table), skill `cyl-ci-wait` (listed in both root files and `docs/instructions/skills.md`).
- **First run (for `5054a777`)**: local unit tests 163 run, 0 failures; shellcheck and public API comments pass; pod lint, example build and analyze
  started in parallel with the pending GitHub iOS run (results below when they finish).
- **Local results for `5054a777`** (2026-12-02): unit tests 163/0 failures, shellcheck, public API comments, `pod lib lint` (exit 0), example build (succeeded), analyzer (succeeded). GitHub: API alignment and Screenshot labels passed; iOS was still pending when the local run ended, so no difference to explain yet.
- **Second request, same day (appended)**: "等ci的同时，watch ci for 1hour keep fix ci error". Added "Watch for one hour and keep fixing" to
  `docs/instructions/ci-cd.md`, the skill and the tag line; executed once for head `bd02e496` (watcher result below).

## DONE (2026-12-09; TODO 2026-12-02): a push that changes only documents does not run the CI jobs

- Closed (2026-12-09, docs sweep): the documents-only pull request 41 skipped every macOS job (2026-12-08).
- **Context**: branch `feat/harmonyos-parity` (PR #11). Workflows: `.github/workflows/ios.yml` (jobs `changes`, `shellcheck`, `comments`,
  `lint`, `example`, `unit-tests`, `screenshots`), `api-alignment.yml`, `screenshot-labels.yml`. `ios.yml` already has a `changes` job that decides
  per pull request (base to head) and only skips the steps of the macOS jobs; the owner wants a decision per push, with whole jobs skipped.
  Reference implementation: CYLDeallocBlockExecutor, PR #39, branch `feat/example-liquid-glass`, `.github/workflows/ci.yml` (job `changes`) and
  `Tests/ci-docs-only.sh`.
- **Requirements**: the ten numbered requirements of the prompt below.
- **Prompt (verbatim, English)**:

  > Task: change this repository's CI so that a push that changes only documents does not run the CI jobs. Code changes must still run the full CI. Follow the repository's own rules first (AGENTS.md / CLAUDE.md / instructions.md, task log in docs/, the ci-cd rule if there is one). Log this prompt verbatim in the task log before you start.
  >
  > Reference implementation (already working in CYLDeallocBlockExecutor, PR #39, branch feat/example-liquid-glass; read these two files and copy the approach):
  > - .github/workflows/ci.yml: the job `changes`
  > - Tests/ci-docs-only.sh
  >
  > Requirements:
  > 1. Documents are: any Markdown file (README, AGENTS.md, CLAUDE.md, instructions.md, every SKILL.md), everything under docs/, and LICENSE. Adjust this list only if this repository has other pure-document paths; workflows, scripts, sources, resources, build files and lock files are code.
  > 2. Decide per push, not per pull request. Do not use `paths-ignore`: for a pull request GitHub compares the whole pull request against its base, so a documents commit on a pull request that also changes code would still run CI.
  > 3. Add a cheap first job `changes` (ubuntu-latest, `permissions: contents: read, actions: read`, checkout with `fetch-depth: 0`). It runs a script in the repository (for example Tests/ci-docs-only.sh <before> <head>) that prints `docs_only=true` only when every file changed between the `before` commit and the head commit is a document. Use `github.event.before` and `github.event.pull_request.head.sha || github.sha`.
  > 4. Every other job gets `needs: changes` and `if: needs.changes.outputs.code == 'true'`.
  > 5. Safety: the output must be `code=true` (CI runs) when the before commit is empty, all zeros, or not fetchable (first push, force push, manual run), and also when no completed run of this workflow for the before commit has conclusion `success` (check with `gh api repos/$GITHUB_REPOSITORY/actions/workflows/<workflow file>/runs?head_sha=$BEFORE&status=completed`). Reason: a documents commit on top of a red or cancelled commit must never turn the branch green.
  > 6. Never use a skip marker in a commit message (no `[skip ci]` and the like). The only way to skip is this job.
  > 7. Check branch protection / required checks: skipped jobs count as passing, but list any required check name that this change could leave without a result and tell the owner.
  > 8. Test the script on real commits before you push: a documents-only pair must give docs_only=true; a pair that touches the workflow, a script or a source file must give false; empty, unknown and equal before commits must give false. Run shellcheck if the repository has a shellcheck job.
  > 9. Update the agent rules in English: add or update the repository's ci-cd rule (AGENTS.md / CLAUDE.md, or the file in docs/ that holds it if the file would pass 200 lines) and the CI skill if there is one: documents-only pushes skip the jobs, how the job decides, the safety rule, no skip markers, and "when you wait for CI after a documents-only push there is nothing to watch: the checks show skipped".
  > 10. The change itself touches the workflow, so it runs the full CI: push it, watch the GitHub run for up to one hour and fix every failure (cancel runs of superseded commits so the run of the head starts; never cancel the run of the head). Then push one small documents-only commit and check that the jobs show `skipped` and the run is green. Report both run URLs.
  >
  > Do not merge, tag or release. Report in one short message: the files changed, the two run URLs, and any required check that needs the owner's attention.

- **Prompt (Chinese)**: not given; the prompt arrived in English.
- **Plan / decisions** (appended as the work goes): see the list below.
  1. Gate `ios.yml` with a first job `changes` and `needs`/`if` on every other job; script `scripts/ci-docs-only.sh` (copied from the reference) and test
     `scripts/test-ci-docs-only.sh`, run by the `shellcheck` job.
  2. The old `changes` job decided per pull request and only skipped steps; replaced. The step-level `if: needs.changes.outputs.code == 'true'` lines
     stay (redundant, harmless).
  3. `api-alignment.yml` and `screenshot-labels.yml` stay as they are (they check the documents themselves).
  4. `master` is not protected (`protected: false`), so no required check can be left without a result today.

## DONE (2026-12-02): ci-cd tag, query CI through the GitHub MCP first

- **Context**: the one-hour watcher that polled `api.github.com` with curl hit the unauthenticated rate limit (shared by every session on this Mac)
  and answered `UNKNOWN`; an earlier version had read an error answer as "all finished". The GitHub MCP is authenticated and was not limited.
- **Prompt (verbatim, Chinese)**: "根据你的以下经验我想修改agent文件规则，更新ci cd的tag 要求优先使用GitHub MCP 查询 避免以下错误，请帮我写一份prompt，我需要给其他项目进行类似更新 ：观察器：用 curl 的版本被 API 限流（报 UNKNOWN，没有误判结束），我改用 GitHub MCP 查询，观察器继续跑。"
- **Prompt (English)**: Based on this experience I want to change the agent file rules and update the ci-cd tag: query through the GitHub MCP first, to avoid
  this error; write me a prompt, because I need to give it to other projects for a similar update: "watcher: the curl version was rate limited by the API
  (it reported UNKNOWN and did not misjudge the end); I switched to the GitHub MCP and the watcher keeps running."
- **Decision (agent, cited, the owner can overrule)**: the rule is applied in this repository too, as the same message says the agent rules are to be
  updated ("我想修改agent文件规则，更新ci cd的tag") and memory `commit-push-on-feature-branches`; the prompt for other projects was given in the reply.
- **Result**: section "Query CI through the GitHub MCP first" in `docs/instructions/ci-cd.md` and in the skill `cyl-ci-wait`; tag line and skill row updated.

## DONE (2026-12-05): Fix shellcheck failure for the CocoaPods size script

- **Branch**: `feat/spm-static-handoff`; PR #27.
- **Context**: GitHub Actions run [47431509361](https://github.com/ChenYilong/CYLSearchViewController/actions/runs/47431509361) failed in the `shellcheck` job on `scripts/measure-cocoapods-size.sh:17` with SC2329. The function is registered as an EXIT trap; its inline suppression named only SC2317. The other six jobs passed.
- **Requirements**: Identify the Actions failure cause and implement the smallest fix that lets the CI lint job pass.
- **Prompt (verbatim)**: "Fix the failing GitHub Actions job. Analyze the Actions logs, identify the root cause of the failure, and implement a fix. Job URL: https://github.com/ChenYilong/CYLSearchViewController/actions/runs/47431509361/job/145386046136."
- **Acceptance**:
  - **Pass (60)**: Correct the suppression for the trap-invoked function and demonstrate that ShellCheck accepts all `scripts/*.sh`.
  - **Full marks (100)**: The fix passes local `shellcheck scripts/*.sh`, is pushed to PR #27, and its GitHub Actions `shellcheck` job succeeds.
- **Result**: Updated the inline suppression to cover both SC2317 and SC2329. `shellcheck scripts/*.sh`, `bash scripts/test-ci-docs-only.sh` (with local GPG signing disabled for its throwaway commits), and `sh scripts/check-podspec-parity.sh` pass. GitHub Actions run [47451697477](https://github.com/ChenYilong/CYLSearchViewController/actions/runs/47451697477) confirms the `shellcheck` job passes on commit `5dd8352`.
- **Score**: 100/100 for the requested failure. The manual workflow run failed separately in `Example build and analyze` because SwiftPM could not map a `Lottie` binary target while resolving `rive-ios`; `Example screenshots` then failed because the build produced no screenshots. Those failures do not involve this script change and were not altered.

## DONE (2026-12-09; TODO 2026-12-05): finish removing `pod lib lint`; list the tab bar blockers

- Closed (2026-12-09, docs sweep): `c749ec1` is on `master`; the link step shows "consumer link ok" in run 47472224197; the "Swift package core" job replaced the lint.
- Context: branch `feat/spm-static-handoff`, PR #27; `pod lib lint` left CI on 2026-12-04, `scripts/ci-build-core.sh` replaced it.
- Requirements: remove what is left of it, make the Swift Package Manager check equivalent, and write a prompt for the CYLTabBarController session listing what this repository needs from it, above all what blocks CI.
- Prompt (verbatim): "ci 流程继续移除pod lint 替换位 swift spm 等效流程检查 生成prompt将你需要cyltabbar 协助的内容都列出，重点是阻塞你的ci流程的任务全部列出，我粘贴给他。"
- Prompt (English): "In CI, keep removing pod lint and replace it with an equivalent Swift Package Manager check. Generate a prompt listing everything you need CYLTabBarController to help with, above all every task blocking your CI; I will paste it to that session."
- Status: lint references removed and the consumer made dynamic (`c749ec1`); no CI log of the link step yet. Prompt: [Tab-Bar-Request.md](todo/20261205/Tab-Bar-Request.md). `scripts/ci-checkout-dependencies.sh` is no longer called by any workflow (kept).
- Acceptance: 100 = no live instruction names the removed lint, the core check links (seen in a CI log), the prompt is delivered; 60 = the first and third.

## DONE (2026-12-09; TODO 2026-12-05): watch PR #27 CI for three hours and fix every error

- Closed (2026-12-09, docs sweep): the watch closed (DONE below); pull requests 27 and 28 are merged.
- Context: branch `feat/spm-static-handoff`, head `e5628af`, iOS run 47464525456 queued at 15:04 NZDT; the window ends about 18:05 NZDT.
- Requirements: watch CI for three hours; fix each CI error as it appears.
- Prompt (verbatim, English): "watch ci for 3 hour and keep fix ci error"
- Acceptance: 100 = every job of the newest head green inside the window; 60 = every failure diagnosed, with a fix pushed or its blocker named.
- Status: started. This entry is pushed with the first fix, so the queued run is not replaced.

### Watch results so far (2026-12-05, 16:51 NZDT)

- Run 47464525456 (`e5628af`): all seven iOS jobs green. Run 47472224197 (`6487e0e`): all seven green; the core job printed `consumer link ok (dd/Build/Products/Debug-iphonesimulator/PackageFrameworks/CoreConsumer.framework/CoreConsumer)`.
- No new CI error appeared after `e5628af`, so no fix was needed.
- DONE (was TODO): the package resolve retry, unproven then, was proven in CI run 47498616617 (see "Package resolve retry proven").

### Watch closed (2026-12-05)

- Status: DONE. Supersedes "Status: started" above. The branch head stayed `6d18642` until 17:55 NZDT.
- Run 47475606981 (`6d18642`, documents only): green, build jobs skipped by design. The last head that built, `6487e0e`, had all seven jobs green (run 47472224197).
- Merges seen afterwards: #26 (17:07 NZDT), #25 into `master` (17:09), then #27 into `feat/example-spm` (17:10). #27 therefore did not reach `master`; the follow-up pull request from `feat/spm-static-handoff` to `master` carries it.
- `master` run 47477158256 (`5d25f35`, merge of #25): success.
- DONE: the follow-up pull request (#28) was merged. DONE 2026-12-05: retry proven in CI run 47498616617.

### Package resolve retry proven (2026-12-05)

- Run 47498616617 (`15e6950`): "Example screenshots" started with no package cache, attempt 1 failed on the `Lottie` binary target, attempt 2 succeeded, the job passed. The TODO "the package resolve retry is still unproven" above is DONE.

## Stale package folder and traits (2026-12-06)

- Run 47530586921: `Unit tests` and `Example build and analyze` failed with "Trait 'SVGA' enabled by package 'exampledependencies' (ExampleDependencies) is not declared by package 'cyltabbarcontroller-swift'". The log shows `build/SourcePackages` restored through the fallback cache key, so the likely cause is the older checkout in it (inferred; Xcode 27.2 on the Mac resolves the same stale folder without the error).
- Fix: `scripts/resolve-packages.sh` and `scripts/unit-tests.sh` delete `workspace-state.json` and `checkouts` after that error and retry.
- DONE: run 47532258755 on `a6b6c06`, all seven jobs green. `Unit tests` log: cache restored through the fallback key, attempt 1 failed on the trait, attempt 2 failed with the known Lottie cold-start error, attempt 3 resolved.
- Note: that case uses all three attempts. A further failure would reach the test step unresolved.
- TODO (needs a push with `workflow` scope): put the trait set or a version into the cache keys, or drop `restore-keys`, so an older checkout is not restored.

## TODO (2026-12-30): one bot comment with the example screenshots on each pull request

- **Context**: branch `ChenYilong/pr-screenshot-comment` from `master` (`9c7b86c`). `ios.yml`, job "Example screenshots", pushes
  the PNGs to `ci-screenshots` (`scripts/publish-screenshots.sh`) and writes only the job summary. Reference:
  CYLTableViewPlaceHolder `scripts/ci-publish-screenshots.sh` and its pull request 119 comment, whose image URLs carry the
  output of `git commit` ("nothing to commit, working tree clean") in front of the SHA.
- **Requirements**: `scripts/ci-publish-screenshots.sh`, registered in the scripts tag; wired into the existing job, with
  `contents: write` and `pull-requests: write` for that job only; a fork pull request links the artifact instead; commits and
  comment by `github-actions[bot]` with `GITHUB_TOKEN` (no new account, token or secret); one comment per pull request,
  marker `<!-- cyl-example-screenshots -->`, updated in place; `git commit` output discarded and the SHA checked to be 40
  hexadecimal characters; do not merge, do not touch other pull requests, releases or tags.
- **Prompt (verbatim, owner's request as dispatched by the coordinator, room CYLSearchViewController(Windows&macOS), 30 Dec)**:
  "in CYLSearchViewController, the example screenshots of a pull request appear as one PR comment, updated in place, committed
  and posted by the CI bot (github-actions[bot]), the same way CYLTableViewPlaceHolder does it." Owner on which pull requests:
  "PRs which need screenshots".
- **Acceptance**: 60 = `shellcheck`, `actionlint` and the shell lint pass, and a local run of the script against a local bare
  repository with a stub `gh` passes (first publish, unchanged images, rejected push, existing comment). 100 = the pull
  request of this branch shows the bot comment with SHA-only image URLs, a rerun keeps the same comment, and CI is green.
- **Status**: 2026-12-30, the owner chose option A after the blocker (the `GITHUB_TOKEN` cannot write to the image repository)
  and then named the existing Actions secret `SWIFT_MIRROR_TOKEN` as the token (no new secret; `release.yml` uses it for the
  Swift mirror). The script pushes add-only to `CYLSearchViewController/docs/assets/pr-<n>/` in `ChenYilong/ChenYilong`; without
  the secret, or when it cannot write there, the comment links the run artifact. No `ci-screenshots` push any more, so the job
  has `contents: read` and `pull-requests: write`; a branch push without a pull request publishes nothing. These CI images are
  raw simulator screenshots, not stitched or labelled like the screenshots of the documents. The requirement above to check a
  fork and a 40-character SHA still holds. TODO: after the first run of the job, check whether the images were pushed or the
  comment fell back to the artifact link.

## DONE (2027-01-02): screenshot comment for a pull request that runs no CI

- **Context**: branch `ci/screenshot-comment-for-pr`. The owner asked why the bot appends no screenshot comment. Pull requests
  119 and 120 did get it, late: the macOS jobs wait hours for a runner, and since pull request 120 the screenshot job also
  waits for every other job. Comment on 119 about 3 hours after the run started; on 120 about 8 hours after the merge. Draft
  pull requests (111, 112) run no job at all.
- **Requirements**: one comment on an open pull request (preferably 111), updated in place; images added only to
  `ChenYilong/ChenYilong` through `SWIFT_MIRROR_TOKEN`; no merge, no ready mark, no tag, no other job rerun.
- **Prompt (verbatim, as dispatched by the coordinator)**: "check why our github-actions bot does not append the screenshot
  comment on CYL PRs. Learn from CVCM (ChenYilong/CollectionViewClassifyMenu)."
- **Change**: a manual run of `ios.yml` with `pr_number` runs only the job "Screenshots of a pull request"; such runs are
  named "Screenshots of PR <n>" and do not count as green CI (`ci-changes.sh`, `release.sh`).
- **Owner decision, not changed**: CollectionViewClassifyMenu's screenshot job waits only for the conflict check and
  `changes`; ours waits for all jobs on purpose (pull request 120).
- **Status**: run 53137620047 (2027-01-02) passed: 11 screenshots of pull request 111 (`c8f9493`, menu row 14 = H5 demo) added to
  `ChenYilong/ChenYilong` and shown in one comment
  (https://github.com/ChenYilong/CYLSearchViewController/pull/111#issuecomment-8282046660). It waited about 50 minutes for a
  runner. Not run twice, so the in-place update is tested only with a stub `gh`. Owner question (answered): whether to merge pull
  request 121. The owner then decided (2027-01-02): merge it once green, and the normal screenshot job waits only for the
  conflict check and `changes`, as in CollectionViewClassifyMenu (this replaces the ordering of pull request 120).
