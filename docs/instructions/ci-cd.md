# CI/CD: never idle while CI runs [`ci-cd`]

Details of the `ci-cd` tag of [AGENTS.md](../../AGENTS.md) and [instructions.md](../../instructions.md). Added 2026-12-02 at the
owner's request. Skill: `cyl-ci-wait`.

## Rule

Every time a task has to wait for a CI result (a pushed commit, a pull request check, a workflow run), the wait is not idle time:

1. **While CI runs, run the equivalent checks on this machine.** Take the jobs of the workflow that is running (read the
   `.github/workflows/*.yml` file, never from memory) and run the same scripts with the same arguments locally, on the platform this
   session owns (macOS session: iOS and the shell checks; Windows session: Android, HarmonyOS, mini program).
2. **Compare the two results job by job.** A local failure is a real failure: debug it, fix it in the core first
   (tag `core`), commit and push the fix (batch pushes, tag `git`). A job that passes locally and fails on GitHub is an environment
   difference: find it (runner image, Xcode or SDK version, cache, network, concurrency group) and record it.
3. **Order of preference** (memory `ci-local-first-github-last`): run locally; else forward the job to a session on the right OS;
   GitHub CI is the last resort and is never the first way to find a failure.
4. **Do not poll.** Start the local run in the background with a log file, read the workflow's state through the GitHub MCP
   (`actions_list`) or the API when the local run ends, and never sleep in a loop to wait for GitHub.
5. **Report both**: one line per job, `local: pass|fail`, `GitHub: pass|fail|pending`, and the cause of any difference.

## Which local command matches which CI job (`ios.yml` and the others)

| CI job or workflow | Local equivalent |
|:---|:---|
| shellcheck | `shellcheck scripts/*.sh` exactly as the workflow runs it: default severity, style findings such as SC2181 fail the job (`-S warning` hides them) |
| shellcheck job, registry step (2026-12-21) | `bash scripts/check-scripts-registry.sh`: every script is in `docs/instructions/scripts.md` and every row has its script; the `shellcheck` job of `ios.yml` runs it, so a script added without a registry row fails the pull request |
| actionlint | `actionlint` on the changed workflow files |
| Public API comments | `sh scripts/check-public-api-comments.sh` |
| Screenshot labels | `sh scripts/check-screenshot-labels.sh $(git merge-base origin/master HEAD) HEAD` |
| API alignment | the script that workflow runs (read `.github/workflows/api-alignment.yml`) |
| Swift package core | `sh scripts/ci-build-core.sh` |
| Example build and analyzer | `sh scripts/ci-build-example.sh build` and `analyze` (unsandboxed) |
| Unit tests | `sh scripts/unit-tests.sh "<your own simulator name>"` |
| SPM consumer | `sh scripts/ci-spm.sh --udid <your own simulator>` |
| Every job (dry run of GitHub CI, 2026-12-10) | `bash scripts/local-ci.sh` (`--quick`: Ubuntu jobs only); table in `build/local-ci/summary.md` |
| Platforms (`platforms.yml`, five jobs) | `bash scripts/ci-platforms.sh harmonyos`, `android`, `flutter`, `react-native`, `miniprogram` |

Use your own simulator or emulator only, never `simctl shutdown all`, and stop what you started (tags `testing`, `macos`).
A workflow that has no local equivalent yet gets one: add the script under `scripts/` (it must pass `shellcheck`), then list it here.

## Evidence

Write the comparison into the document of the task (the task's `docs/` entry, tag `docs`), with the commit id and the date.

## Watch for one hour and keep fixing (added 2026-12-02, second request)

While waiting for CI, also **watch the run for up to one hour and keep fixing every CI error** until every job of the newest head is green
or the hour is over:

1. Start one background watcher that only **notifies** (use the Monitor tool with an `until` loop that sleeps, for example 10 minutes at a time, and
   prints a line when the time limit has passed or when a poll made with a token shows a change). The verdict is never taken from a bare curl
   answer: after each notification the agent asks the GitHub MCP itself (section below). A sleep loop in the foreground is not allowed.
2. On a failed job: read its log (GitHub MCP `get_job_logs`), reproduce it with the local command from the table above, fix it in the
   core first, commit and push (batch the fixes of one round into one push; never a CI skip marker, tag `git`). A push cancels the
   older runs, so the watch restarts on the new head.
3. A cancelled run is not a failure: look at the newer run of the same workflow. A run stuck in `queued` or `pending` for more than
   10 minutes is reported, not retried in a loop.
4. After one hour, or when everything is green, stop the watcher and report per job: `local`, `GitHub`, the fixes made, and what is
   still open. A failure that needs the owner (secrets, runner settings, permissions) is reported, never worked around.

## Documents-only pushes (added 2026-12-02, third request; superseded by "Documents-only pushes skip the CI jobs" at the end of this file)

A push that changes only documents does not run the jobs of `.github/workflows/ios.yml`; they show `skipped` (a skipped job counts as passing).

- **Documents** are any Markdown file (README, AGENTS.md, CLAUDE.md, instructions.md, every SKILL.md, CHANGELOG.md), everything under `docs/`
  (images included) and `LICENSE`. Workflows, scripts, sources, resources, build files and lock files are code.
- **How the job decides**: the first job `changes` (ubuntu, `contents: read`, `actions: read`, checkout with `fetch-depth: 0`) runs
  `scripts/ci-docs-only.sh <before> <head>` (now called by `scripts/ci-changes.sh`) with `github.event.before` and `github.event.pull_request.head.sha || github.sha`. The decision is per
  push (the `before` commit to the head), never per pull request, and never `paths-ignore` (a pull request is compared with its base as a whole).
  Every other job of `ios.yml` has `needs: changes` and `if: needs.changes.outputs.code == 'true'`.
- **Safety**: `code=true` (the jobs run) when the before commit is empty, all zeros, unknown to the clone or equal to the head (first push, force push,
  manual run, nothing changed), and also when no completed run of `ios.yml` for the before commit has conclusion `success`: a documents commit on top
  of a red, cancelled or never-run commit never turns the branch green. Because `ios.yml` runs often wait for a macOS runner or get cancelled, many
  documents pushes will still run in full; that is intended.
- **No skip markers**: never write `[skip ci]` or a similar marker in a commit message; the `changes` job is the only way to skip.
- **Kept running on documents pushes**: `api-alignment.yml` and `screenshot-labels.yml` are cheap ubuntu checks of the documents themselves (the
  generated tables under `docs/`, the labels of linked screenshots); skipping them would leave a hand-edited table or an unlabeled screenshot
  unchecked, so they stay as they were. A required check named after them always has a result.
- **Test**: `bash scripts/test-ci-docs-only.sh` (throwaway repository with real commits: documents only is true; workflow, script, source, lock file or
  a mix is false; empty, all-zero, unknown and equal before commits are false). The `shellcheck` job runs it. Run it after any change to the script.
- **Waiting for CI after a documents-only push**: there is nothing to watch; the checks show `skipped` and the run is green. Look at the `changes`
  job's log line `Run the CI jobs: false (before: ..., head: ...)` to confirm the decision, then go on. After a push that changes code or the
  workflow, the rules above (local equivalent checks, one-hour watch) apply as before.
- **Required checks**: `master` is not a protected branch (checked 2026-12-02 through the GitHub MCP, `protected: false`; rulesets cannot be read with
  that token). If the owner adds required checks, name them after the job names `Changes`, `shellcheck`, `Public API comments`, `Swift package core`,
  `Example build and analyze`, `Unit tests`, `Example screenshots`: they are skipped, which GitHub counts as passing, on a documents-only push.

## Query CI through the GitHub MCP first (added 2026-12-02, fourth request)

Why: a watcher that polled `https://api.github.com/...` with curl hit the unauthenticated rate limit (60 requests per hour per IP, shared by every
session on this machine) and got an error body; one version read that empty answer as "all finished". The GitHub MCP is authenticated and was not limited.

- To read the state of CI (workflow runs, jobs, job logs, check runs, pull request status, branch protection, cancel or re-run), use the GitHub MCP
  tools first: `actions_list`, `actions_get`, `get_job_logs`, `pull_request_read` (`get_status`), `list_branches`, `actions_run_trigger`. Do not use
  curl, WebFetch or the unauthenticated REST API for this.
- curl against `api.github.com` is allowed only when the MCP cannot answer, with a token (`GH_TOKEN`), and never faster than one request per 60 s. An
  answer without the expected field (for example no `workflow_runs`), an HTTP 403 or 429, or an empty body means **UNKNOWN**: never "finished", never
  "green", never "no failure". Report it and ask the MCP.
- A background watcher may only poll slowly with a token and treat any error as UNKNOWN, or just notify when a time limit has passed. The final answer
  about a run always comes from an MCP call made in the agent's own turn.
- In a workflow file, `gh api` with `GH_TOKEN: ${{ github.token }}` is fine (the job token has its own limit).
- A surprising result (a job "finished" in a minute, a count of zero) is checked once through the MCP before it is reported.

## Pull git over HTTP/1.1 (added 2026-12-02)

- Prompt (verbatim): "执行git 操作前，必须全文阅读git 对应的tag文件。再进行git操作。全英文更新将该经验写进ci cd tag，与git tag 用 HTTP/1.1 拉 git,优先级高于 HTTP/2，优先使用HTTP/1.1 拉 git。避免以下问题: 用 HTTP/1.1 拉 git,避开 tab bar 大仓库下载时 HTTP/2 流被取消的问题"
- Prompt (English): "Before any git operation, read the git tag file in full, then run the git operation. Write this experience, in English, into the ci-cd tag and the git tag: pull git over HTTP/1.1; it has priority over HTTP/2; prefer HTTP/1.1 for pulling git. This avoids the problem that an HTTP/2 stream is cancelled while the large tab bar repository downloads."
- Rules (tags `git` and `ci-cd`; the same text sits in docs/instructions/git.md and docs/instructions/ci-cd.md):
  1. Every network git command (`clone`, `fetch`, `pull`, `ls-remote`, `push`, `submodule update`) runs over HTTP/1.1, which has priority over HTTP/2: `git -c http.version=HTTP/1.1 <command>`. For a clone or checkout that stays, set it once in that repository: `git config http.version HTTP/1.1` (repository-local; never edit the global git configuration for this).
  2. Reason: downloading a large repository (the CYLTabBarController repository, hundreds of MB, and its mirrors, which SwiftPM clones whole) over HTTP/2 can end with a cancelled stream (`RPC failed`, `curl 92 HTTP/2 stream ... was not closed cleanly: CANCEL`, `early EOF`, `invalid index-pack output`). HTTP/1.1 does not multiplex, so one cancelled stream cannot abort the pack.
  3. Applies to scripts too: `scripts/*.sh` and workflow steps that clone or fetch a large sibling repository (`ci-checkout-dependencies.sh`, `ci-spm.sh`) must use the `-c http.version=HTTP/1.1` form or the repository-local setting (applied 2026-12-09: `ci-checkout-dependencies.sh` clones with `-c http.version=HTTP/1.1` and sets it in the clone, `ci-spm.sh` exports the `GIT_CONFIG_*` form for SwiftPM). A CocoaPods or SwiftPM step that clones by itself is told through `GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1` in its environment.
  4. When a pull still fails, retry once over HTTP/1.1 before looking for another cause; report the first error text.
- Applied once in the task that added it: `docs/instructions/git.md` was read in full (222 lines) before the git operations of that task.

## Documents-only pushes, fixed: base on the last green commit, no workflow-level queue (added 2026-12-02, fifth request; superseded by the section at the end of this file)

- Prompt (verbatim): "模仿cyldealloc里ci cd做法 仅仅更新文档 不需要全量ci流程检查。检查ci 流程 阅读agent ci cd tag，修复仅仅更新文档不更新代码也需要全量ci流程的问题bug"
- Prompt (English): "Follow the CI/CD approach of CYLDeallocBlockExecutor: a documents-only update needs no full CI run. Check the CI flow, read the agent ci-cd tag, and fix the bug that a documents-only change, with no code change, still needs the full CI flow."
- Compared with CYLDeallocBlockExecutor's `ci.yml` (read through the GitHub MCP, master `12230063`): the same `changes` job and `needs` / `if` gating. Two weaknesses of the first version here, both fixed:
  1. **The base was only the `before` commit.** A documents push on top of a commit whose run was queued, running, cancelled or red ran the full CI, however many pushes were documents. The base is now the **last green commit of the branch**: `scripts/ci-last-green.sh <head>` reads the head commits of the successful runs of `ios.yml` on the branch (`gh api .../runs?branch=<branch>&status=success`, newest first) and prints the first one that is an ancestor of the head. `scripts/ci-docs-only.sh <last green> <head>` then decides on everything changed since: documents only -> `code=false` (every other job skipped); any code since -> CI runs; no green commit (first push, rewritten history, no success yet) or an API error -> CI runs. A skipped run of a documents-only push counts as green (green by induction, it holds only documents on top of a green commit).
  2. **A workflow-level `concurrency` group made every run wait for the run before it.** A documents push, whose jobs are all skipped, sat in the queue behind a macOS run that waited hours for a runner. The groups are now on the four macOS jobs (`lint`, `example`, `unit-tests`, `screenshots`; one group per job and ref, `cancel-in-progress: false`, still at most one pending job per group); a skipped job takes no group, so a documents push is finished within a minute. Ubuntu jobs have no group.
- Tests: `bash scripts/test-ci-docs-only.sh` covered `ci-last-green.sh` (removed in the sixth request; replaced by `ci-changes.sh`) (newest ancestor wins, documents commit as base, empty list, unknown ids, another line skipped). `shellcheck scripts/*.sh` and `actionlint` pass locally.
- Not verified yet (needs a push): that GitHub skips a job-level group together with a job whose `if` is false (expected), and the live decision line `Run the CI jobs: false (last green: ..., before: ..., head: ...)`. Evidence is added to docs/Release.md ("CI check") after the first documents push.

## Documents-only pushes skip the CI jobs (added 2026-12-02, sixth request; the rule that applies now)

- Prompt (verbatim): "，我需要让仓库也遵循以下的ci检查流程，重点修改仅仅文档更新无须全量检查ci流程。包括更新agent 中cicd tag   学习资料： git pull 同级文件夹下的 cvcm 找到 feat/harmony 分支下的 docs/prompts/ci-documengs-only.md文档 reference：https://github.com/ChenYilong/CollectionViewClassifyMenu/pull/32/changes/4078de4d18296c4c4cfcd89b16fe85fdabc6e667"
- Prompt (English): "I need this repository to follow the CI check flow below as well; the point is to change it so that a documents-only update needs no full CI run. This includes updating the `ci-cd` tag in the agent files. Learning material: `git pull` the sibling folder cvcm, find docs/prompts/ci-documengs-only.md on its feat/harmony branch; reference: <the pull request 32 link>."
- Source: `docs/prompts/ci-documents-only.md` on the `feat/harmony` branch of CollectionViewClassifyMenu (the file name has no typo there), commit `4078de4d`, read through the GitHub MCP (not `git pull` in the sibling checkout: that would change a working tree that may be on another branch; the content is the same). Its scripts `ci-changes.sh` and `ci-docs-only.sh` were copied and adapted to English; the test hook `GREEN_SHAS` is an addition here.
- What applies (items 1 to 11 of that prompt):
  1. Documents = any Markdown file, everything under `docs/`, `LICENSE`; everything else is code.
  2. `ios.yml` starts with the job `changes` (ubuntu, `contents: read`, `actions: read`, checkout with `fetch-depth: 0`) whose step `decide` runs `bash scripts/ci-changes.sh ios.yml >> "$GITHUB_OUTPUT"` with `GH_TOKEN`, `BEFORE`, `HEAD_SHA`, `BASE_SHA`.
  3. `scripts/ci-changes.sh`: `code=false` only when everything changed since the reference commit is a document and the reference has a completed successful run of the same workflow. Reference: the nearest commit before the head whose run succeeded: `before`, then the pull request's base (from the merge base when the base moved on; then the base's own run must be green), then up to 50 first-parent commits. `workflow_dispatch` always gives `code=true`.
  4. `scripts/ci-docs-only.sh <reference> <head>` uses `git diff --no-renames --name-only`, so moving code into `docs/` or renaming it to `.md` still counts as code. Empty, all-zero or unknown reference, or no change: `docs_only=false`.
  5. Every other job has `needs: changes` and `if: needs.changes.outputs.code == 'true'` on the job. A job skipped that way needs no runner and passes required checks.
  6. No workflow-level `concurrency`. The four macOS jobs (`lint`, `example`, `unit-tests`, `screenshots`) have `group: ${{ needs.changes.outputs.code == 'true' && format('ios-{0}-<job>', github.ref) || format('ios-skip-{0}-<job>', github.run_id) }}` and `cancel-in-progress: false`; a skipped job gets a group of its own run.
  7. No matrix job in `ios.yml` (checked: none).
  8. No skip marker in a commit message; `changes` is the only way to skip.
  9. Never cancel a documents-only run or the head's run (a cancelled job fails a required check and blocks the merge); cancel only superseded runs of code commits; re-run a run cancelled by mistake.
  10. This section and the agent summaries (`AGENTS.md`, `instructions.md`) and the skill `cyl-ci-wait` carry the rule; the two older sections above are superseded.
  11. Required checks: `master` has no branch protection that this token can read (`protected: false` on 2026-12-02; rulesets are not readable). The job names are unchanged (`Changes`, `shellcheck`, `Public API comments`, `Swift package core`, `Example build and analyze`, `Unit tests`, `Example screenshots`). Whether to require only `Changes` is the owner's decision.
- Exception, for the owner to decide: `api-alignment.yml` and `screenshot-labels.yml` have no `changes` job. They are cheap ubuntu checks of the documents themselves (generated tables under `docs/`, the labels of linked screenshots); gating them would let a hand-edited table or an unlabeled screenshot through. They run only for their own paths and take seconds.
- Local checks: `bash scripts/test-ci-docs-only.sh` (decision table on real commits: documents on a green run false; documents on documents on a green run false; documents on a green documents-only run false; documents on top of a cancelled or failed code run true; a code change true; no green run true; a pull request's first run with only documents and a green base false; the same without a green base true; a script renamed into `docs/` true; a manual run true; an unknown head true), `shellcheck scripts/*.sh`, `actionlint`, and the workflow parsed as YAML: all pass.
- Live check (TODO, after the first push of this change): the run of a documents-only commit on top of a green code run shows `Changes` passed and every other job `skipped` within about a minute, and the pull request stays mergeable. Evidence goes into docs/Release.md, "CI check".

## Release by tag (added 2026-12-03)

- Prompt: see docs/Release.md, "Update 2026-12-03". The release script is modelled on CYLTabBarController's release flow.
- `bash scripts/release.sh <version>` is a dry run: master clean and equal to origin/master, `s.version` of the podspec equal to the version (the tag has no `v`), a `## <version>` heading in CHANGELOG.md, the tag not yet there, a green iOS run on the head (or documents only since one). `--apply` creates the annotated tag and pushes it over HTTP/1.1.
- The tag push starts `.github/workflows/release.yml` (ubuntu): tag equals the podspec version and sits on master, GitHub Release with generated notes, and the source mirror sync when the secret `SWIFT_MIRROR_TOKEN` exists. Never push a tag by hand and never move a published tag.
- `scripts/sync-spm-mirror.sh master --tag <version>` copies `Package.swift`, `Sources/CYLSearchBar`, `Sources/CYLBottomSearchBar`, the resource bundle and `LICENSE` into `ChenYilong/CYLSearchViewController-Swift` (never forced) and tags the mirror commit with the same version.
- Mirror linked to the release (owner, 2026-12-03; prompt: "检查发布脚本，要求发布脚本关联镜像仓库，执行本仓库发布脚本，不仅发布本仓库版本，同时自动关联发布镜像仓库。自动执行"; English: "Check the release script: it must be linked to the mirror repository; running this repository's release script must publish not only this repository's version but also the mirror repository automatically"): `scripts/release.sh <version> --apply` now also runs `scripts/sync-spm-mirror.sh master --tag <version>` right after the tag push, so one command releases this repository and `ChenYilong/CYLSearchViewController-Swift` with the same version. The dry run checks that the mirror is reachable and does not have the tag yet. `--no-mirror` skips it (not the normal case). The mirror sync is idempotent: a mirror tag that exists is left alone, so the workflow's optional mirror step after the same tag is a no-op.
- Live proof of the documents-only rule (2026-12-03): the push of pull request 21 (README and images only) to `master`, run 1041 (`eb4f3927`): job `Changes` succeeded, the six jobs behind it (`shellcheck`, `Public API comments`, `Example screenshots`, `Unit tests`, `pod lib lint`, `Example build and analyze`) were `skipped`, and the run finished `success` in 30 seconds with no macOS runner used. The code run before it was green (run 1037, `3c85a3f0`).

## CI and release use Swift Package Manager, no CocoaPods command (added 2026-12-04)

- Prompt (verbatim): "修改本仓库发布脚本，请完成iOS 由cocoapods迁移spm后，继续flutter的类似发布脚本spm迁移。 CI 的 pod lib lint 任务会失败。先修它。应该改为spm对应的指令，而ci不应该保留任何cocoapods相关指令。"
- Prompt (English): Change this repository's release script: finish the iOS move from CocoaPods to SwiftPM, then do the same release-script move for Flutter. The CI job `pod lib lint` would fail; fix it first. It should become the SwiftPM equivalent, and CI must keep no CocoaPods command.
- Rules (tag `ci-cd`; owner overrules the earlier agent decision "pod lib lint stays"):
  1. No workflow under `.github/workflows`, and no script a workflow or `scripts/release.sh` runs, calls `pod` or reads a podspec or
     Podfile. The iOS package check is `scripts/ci-build-core.sh`.
  2. The version of a release is the `CHANGELOG.md` heading and the tag.
  3. The release script checks that the Flutter plugin's `Package.swift` takes the mirror from a version not newer than the release.
     The Flutter plugin keeps its own version; publishing to pub.dev is the owner's action.
- The podspec and `scripts/pod-lint.sh` stay in the repository as local files; nothing checks them any more, so they can drift
  (deleting them is the owner's decision).

Update 2026-12-04 (documents-only pushes still ran the full CI, run 1044): `scripts/ci-changes.sh` walked first parents only and stopped at
the first green commit, so after a merge whose own run was not green it compared with a commit from before the merge. Now every parent is
walked, every green commit is tried, and a head with the same files as a green commit is skipped. This replaces the "first-parent" and
"nearest commit" wording above. The live proof of run 1041 only covered a previous commit that was already green.
Limit: a pull request's green run tested its head merged with the base of that moment; after later code on `master`, a documents push to
the pull request is skipped and the `master` push run after the merge tests the combination. Live proof of this update: pending.

## Checklist: documents-only gating defects (added 2026-12-04)

Use it when a documents-only change runs the full CI, and before copying `ci-changes.sh` to another repository.

Prompt (condensed from the owner's pasted message, 2026-12-04; the first line is verbatim):

```text
将该经验写入 ci cd tag文档请排查本仓库的 CI“纯文档推送跳过”判定逻辑。来源：CYLSearchViewController 发现的缺陷，表现为只改文档，却跑了全量 CI（含 macOS 任务）。
【范围】只处理你自己负责的仓库。找出所有判断“本次是否需要跑 CI”的脚本和 workflow，所有调用方都要查。如果仓库没有这类判定，直接回复“没有”。
【背景】这类判定一般是：找一个历史上 CI 成功的提交作参照，参照到 HEAD 之间只有文档变化就跳过。
【逐项检查 4 个缺陷】1. 只沿第一父提交找参照（git rev-list --first-parent）。2. 遇到第一个绿色提交就停止（break）。3. HEAD 和某个绿色提交的文件完全相同（空 diff）时，被判成“有代码改动”。4. 发布类 workflow 里只在源仓库执行 git config user.name/email，但后续在临时目录的新 clone 里 commit 或 tag。
【先复现，再修改】改代码之前先写测试用例（a 合并提交与绿色 PR 头文件相同→跳过；b 合并提交无绿色运行、第二父提交绿色、再叠纯文档提交→跳过；c 合并后的基线分支多了代码→运行），再用真实历史重放。
【修复要求】遍历所有父提交（深度上限如 50）；按顺序尝试每个绿色提交；空 diff 的判断写在判定脚本里，不改文档检测脚本语义；从没被任何绿色运行测过的代码不能因文档提交而跳过。
【参考实现】CYLSearchViewController PR #24：4c781d8a、d3c4f7db。本地 25 个用例通过；线上验证还没完成。
【已知限制】PR 跑绿之后基线分支又进了代码，再给该 PR 推纯文档会跳过；合并后基线分支的运行会补测。请在文档里写明。
【约束】按本仓库规则提交、记任务日志；合并、打 tag、发布、改密钥需所有者确认；“找不到任何绿色运行时纯文档 PR 是否跳过”按现有规则。
【回复格式】逐项写 1–4：有/没有/不适用；复现证据；修复提交号；还没验证的部分。
```

(English: write this experience into the `ci-cd` tag document and check this repository's documents-only gating for the four defects below,
reproducing before changing; the block above is a condensed form of the pasted prompt.)

| # | Check | Symptom | Rule |
|:--|:--|:--|:--|
| 1 | The reference search walks first parents only (`rev-list --first-parent`) | A green pull request head behind a merge is never seen | Walk every parent, with a depth limit (50) |
| 2 | The search stops at the first green commit | An older green commit with the same code is ignored | Try every green commit, accept the first that differs in documents only |
| 3 | Same files as a green commit (empty diff) counts as code | A merge with its green head's tree runs the full CI | Test the empty diff in `ci-changes.sh`; leave `ci-docs-only.sh` as it is |
| 4 | A publish workflow sets `git config user.*` in the source checkout, then commits in a fresh clone | `no email was given` on the runner | `GIT_AUTHOR_*` and `GIT_COMMITTER_*` in the step's `env` |

Method: write the test cases first and run them on the old script (a merge with the same files as its green head: skip; a documents commit
on a merge without a run whose second parent is green: skip; a merge that adds base code: run). Then replay a real run: read the reference
commit in its `Changes` log and give the same commits to the script (`GREEN_SHAS`, `HEAD_SHA`, `BASE_SHA`). Check every caller (here
`ios.yml` and `scripts/release.sh`). Safety: code that no green run tested is not skipped on a branch; the limit above for pull requests stays.

Result in this repository: 1 yes, 2 yes, 3 yes (fixed in `4c781d8a`; replay of `3d4728c9` gave `code=true` before, `code=false` after);
4 yes (fixed in `d3c4f7db`, reproduced on a throwaway copy of the mirror). The cases of `4c781d8a` were written with the fix, not run on the
old script first. Not verified: a real documents-only run and a real mirror publish by the workflow.


Also part of that limit (raised by the CYLDeallocBlockExecutor session, 2026-12-04; analysed, not tested): when the base moved on and is
green, a documents-only pull request is skipped although its merge base may never have passed. The merge that CI would test has the base's
code, so the skip is right for that run (item 3 of the 2026-12-02 rule). But the head then counts as a green commit while its own tree was
never tested, so a later search can accept it. Any green pull request run has this property: it tested the merge, not the head.

## Stop CI runs that no longer mean anything, at every commit (added 2026-12-04)

- Prompt (verbatim): "更新agent 文档中的ci cd tag ，要求在每次commit时，总是检查所有处于open状态的pr的ci流程是否还还需继续运行，如果本次commit已经导致相关pr的ci流程无任何实际意义，则需要提醒我，给我提示，让我运行类似的指令，以提高ci的效率，重点检查本commit的同一个pr 里的正在运行的ci，可以提醒我，你也可以自行执行停止无用任务的指令：相关指令：执行 ! gh run cancel 47236582633; gh run cancel 47218719402; gh run cancel 47239357324"
- Prompt (English): Update the ci-cd tag of the agent documents: at every commit, check whether the CI runs of all open pull requests still need to run. If this commit makes a related run meaningless, remind me and give me a command to run, to make CI more efficient; look first at the running CI of this commit's own pull request. You may remind me, or stop the useless runs yourself. Example: ! gh run cancel 47236582633; gh run cancel 47218719402; gh run cancel 47239357324
- Rules (tag `ci-cd`), after every commit and push:
  1. List the unfinished runs (`gh run list --status queued`, then `in_progress`, `pending`, `waiting`) and the open pull requests
     (`gh pr list --state open`). Look at this commit's own pull request first.
  2. A run is useless when: a newer commit of the same pull request changes code, a workflow or a script the run checks; its pull request
     is closed or merged; or another unfinished run covers the same commit and workflow.
  3. A run is NOT useless when: the newer commits are documents only (the documents-only gate needs that run's green result); it is the
     only run of the head commit (start or confirm a replacement first: `gh workflow run ios.yml --ref <branch>`); it is a run of
     `master`, a tag or Release; or you cannot tell. In doubt, keep it and remind the owner.
  4. Stop useless runs of this task's own pull request yourself (`gh run cancel <id>`) and report each id and why. For runs of other
     sessions' or other people's work, do not cancel: give the owner the command, `! gh run cancel <id>; gh run cancel <id>`.
  5. Every report after a commit names what was cancelled, what the owner may cancel, or "no useless run".
  6. Runs of a merged or closed pull request are cancelled by the agent, whoever started them; giving the owner the command applies only to
     other sessions' open pull requests (2026-12-04, agent decision after advisor, owner may overrule).

### `pod lib lint` removed, its Swift Package Manager equivalent (2026-12-04)

- Prompt (verbatim): "移除pod lib lint 完成spm版本同等效果的指令"
- Prompt (English): Remove `pod lib lint` and complete the Swift Package Manager command with the same effect.
- `scripts/pod-lint.sh` and `scripts/pod-lint.xcconfig` are deleted (this replaces "stay as local files" above). The command is
  `scripts/ci-build-core.sh`, run by the CI job "Swift package core" and locally the same way:

| `pod lib lint` checked | `scripts/ci-build-core.sh` |
|:---|:---|
| The podspec loads | `swift package dump-package` |
| Dependencies resolve | `show-dependencies` (and no Lottie) |
| An app builds with the library and imports it | A throwaway consumer, Swift and Objective-C, compiles it (no link) |
| An app links the library | The consumer product is a dynamic library, so the same job links it (added 2026-12-05, UNVERIFIED until a CI log shows the link step); "Example build and analyze" links the root package too |
| Declared resources exist | The built bundle matches `Resources/CYLSearchViewController.bundle`, with `LICENSE` |
| Podspec metadata (summary, license, source) | No equivalent: a Swift package has none; licenses are checked by `check-licenses.sh` |

- Two defects of the first run (47240858027), fixed: the script was committed without the executable bit; `test-ci-docs-only.sh` let a
  manual run's `GITHUB_EVENT_NAME` into its cases.

## SonarCloud static analysis (2026-12-04)

- Prompt (verbatim): "模仿cyltabbar项目给本项目加SonarCloud 静态分析"
- Prompt (English): Add SonarCloud static analysis to this project, following the CYLTabBarController project.
- Method, as in CYLTabBarController: SonarCloud **automatic analysis**, configured only by `.sonarcloud.properties`; no workflow and no
  token. Organization `chenyilong`, expected project key `ChenYilong_CYLSearchViewController`.
- One step is the owner's: import the repository at https://sonarcloud.io/projects/create (it needs the owner's account). Until then
  nothing is analyzed (the component was not found on 2026-12-04).
- Never exclude a file to hide a finding in the project's own code. A manifest whose lock file becomes committed leaves the exclusions.
- After the import: read the findings of the pull request (`https://sonarcloud.io/api/issues/search?componentKeys=ChenYilong_CYLSearchViewController&pullRequest=<n>&resolved=false`)
  after each push and fix new ones.

## Read this file before CI/CD work; environments and workflows on this machine; pub.dev; report local CI first (added 2026-12-07)

- Prompt (verbatim): "找到本项目instructions 相关文件（可能包含根目录的agent Claude文件instructions 文件， 首先确认下面内容的归类。如果agent Claude文件文件超出每个文件200行限制，则优先放入docs 里的instructions文件夹合适文件，）以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入，并且在本次任务中就执行一次下面的指令： 执行ci cd 操作前，必须全文阅读ci cd 对应的tag文件。再进行操作。新增以下内容：gh login has the workflow scope so do /settings/environments Create the release environment  Add the workflow file on master； do it on this machine  : • pub.dev:   pub.dev only accepts automated publishing for an existing package. please do steps like cyltabbar does. just adjust name to our component：The first version has to be published by hand: cd CrossPlatform/flutter_cyltabbar && dart pub publish. Then turn on automated publishing for this repository on pub.dev. always give local ci before GitHub ci like this Item State Local CI 16 passed, 1 failed on the network (Example-Rive), Example-PAG running, spm-products and android not started GitHub CI on 3f6ae278d Still running; it is the gate for the merge"
- Prompt (English): "Find this project's instruction files (the root agent, Claude and instructions files; first decide where the text below belongs; when an agent or Claude file would pass 200 lines, put the text into a fitting file in `docs/instructions`) and the skill files (add files when missing, make sure the write succeeds), write in English, and carry this out once in this task: before any CI/CD operation, read the ci-cd tag file in full, then do the operation. Add: gh login has the workflow scope, so do /settings/environments (create the release environment) and add the workflow file on master yourself, on this machine. pub.dev only accepts automated publishing for an existing package: do it as CYLTabBarController does, with our component's name: the first version is published by hand (`dart pub publish` in the package folder), then automated publishing is turned on for this repository on pub.dev. Always report local CI before GitHub CI, in a table like: Item | State; Local CI | 16 passed, 1 failed on the network (Example-Rive), Example-PAG running, spm-products and android not started; GitHub CI on 3f6ae278d | Still running; it is the gate for the merge."
- Classification: tag `ci-cd` (CI/CD operations, release environment, publish workflow, CI reports). `AGENTS.md` and `instructions.md` are at 199 lines, so the full text is here and their `ci-cd` summary line only names it; skill `cyl-ci-wait` repeats the rules.
- Rules:
  1. **Read this file in full before any CI/CD operation**: editing or adding a workflow, dispatching, cancelling or re-running a run,
     creating or changing an environment, a secret, a variable or a deployment rule, approving a deployment, tagging a release, and
     publishing to a registry. An excerpt or a summary does not count. Once per task is enough while the file is unchanged (`git log -1
     --format=%H -- docs/instructions/ci-cd.md` equals the reading); read it again after a change, a session restart or a context summary.
     Git operations also need `docs/instructions/git.md` in full (tag `git`).
  2. **Environments and workflow files are done on this machine, not handed to the owner.** The `gh` login here has the `workflow` scope
     (`gh auth status`: `repo`, `workflow`), so the agent itself:
     - creates the environment `release` (Settings > Environments): `gh api -X PUT repos/<owner>/<repo>/environments/release` with the
       owner as required reviewer (`prevent_self_review: false`) and custom deployment policies for the branch `master` and the tag pattern
       `[0-9]*.[0-9]*.[0-9]*` (the same as CollectionViewClassifyMenu and CYLTableViewPlaceHolder);
     - adds a workflow file to `master` (`gh api -X PUT repos/<owner>/<repo>/contents/.github/workflows/<file>` or a push), instead of
       staging it under `docs/todo/` for the owner. The commit follows tag `git` (Commitizen subject, author line).
     The owner's approval is still needed for what cannot be undone: the first upload of a package version, a release tag, and approving a
     `release` deployment unless the owner asked for that run.
  3. **pub.dev: the first version by hand, then automated publishing** (as CYLTabBarController does for `flutter_cyltabbar`). pub.dev
     only accepts automated publishing for a package that already exists. For this repository:
     1. `cd CrossPlatform/flutter_cylsearch && dart pub publish --dry-run`, then `dart pub publish` (the owner's Google account; the
        command asks for the login once on this machine).
     2. On https://pub.dev/packages/cyl_search_view_controller/admin > Automated publishing: enable publishing from GitHub Actions, repository
        `ChenYilong/CYLSearchViewController`, tag pattern `{{version}}`; "require environment" off (superseded, see the next section).
     3. Later versions are published by the workflow on a release tag (OIDC, no secret).
     Prerequisite (2026-12-07): the plugin's Android side depends on `io.github.chenyilong:cyl-search-view-controller` (was `cylsearch`, renamed 2026-12-08) (`com.cyl.search:cylsearch:0.1.0` until pull request 36), which is not on Maven Central yet, and
     its iOS side must resolve `CYLSearchViewController-Swift` by version. A first version uploaded before that installs but does not build,
     and a pub.dev version can never be replaced (docs/Publishing-Platforms.md).
  4. **Report local CI before GitHub CI**, always, as a two-column table:

     | Item | State |
     |:---|:---|
     | Local CI | 16 passed, 1 failed on the network (Example-Rive), Example-PAG running, spm-products and android not started |
     | GitHub CI on 3f6ae278d | Still running; it is the gate for the merge |

     The local row counts passed, failed (with the cause) and not-run jobs; the GitHub row names the head commit and its state. GitHub CI
     stays the gate for a merge.
- Applied once in the task that added it (2026-12-07): this file was read in full (264 lines) before the CI/CD operations of the task.

## pub.dev from release.yml behind PUB_DEV_ENABLED (added 2026-12-07, second request)

- Prompt (verbatim): "找到本项目instructions 相关文件（可能包含根目录的agent Claude文件instructions 文件， 首先确认下面内容的归类。如果agent Claude文件文件超出每个文件200行限制，则优先放入docs 里的instructions文件夹合适文件，）以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入，并且在本次任务中就执行一次下面的指令： 执行ci cd  操作前，必须全文阅读ci cd  对应的tag文件。再进行ci cd操作。 set PUB_DEV_ENABLED=true, and gh variable list confirms it. On the next version tag, release.yml will publish  components to pub.dev.  I have Open https://pub.dev/packages/cyl_Xxx/admin and find Automated publishing. 2. Turn on GitHub Actions: repository ChenYilong/xxxx, tag pattern {{version}}. Leave \"require environment\" off."
- Prompt (English): "Find the instruction and skill files (as in the request above), write in English, and carry out once in this task: before a CI/CD operation, read the ci-cd tag file in full, then do it. Set PUB_DEV_ENABLED=true and confirm it with `gh variable list`. On the next version tag, release.yml publishes the components to pub.dev. On pub.dev, open the package's admin page, Automated publishing: turn on GitHub Actions, repository ChenYilong/<repository>, tag pattern {{version}}, and leave \"require environment\" off."
- Classification: tag `ci-cd`; same placement as the section above (summary line in `AGENTS.md` and `instructions.md`, skill `cyl-ci-wait`).
- Rules (this section replaces item 3.2 above: no required environment on pub.dev):
  1. `PUB_DEV_ENABLED` is false from the 1.110.0 release; setting it back to true is the owner's decision after the Android and
     Flutter pin TODO is closed (`docs/task-log.md`); never set it in a session on your own. It was `true` from 2026-12-07; read
     it with `gh variable list --repo ChenYilong/CYLSearchViewController` (updated 2026-12-28).
  2. `.github/workflows/release.yml`, job `pub-dev` (after `publish`, only when `vars.PUB_DEV_ENABLED == 'true'`, `id-token: write`, no
     environment): stops with an error when `cyl_search_view_controller` (named `flutter_cylsearch` until 0.1.2) is not on pub.dev yet; skips when the tag's version is already there;
     otherwise stages `CrossPlatform/flutter_cylsearch` from the tag (`git archive`), sets `version:` to the tag, adds a `## <tag>`
     heading to the staged `CHANGELOG.md` when missing, runs `flutter pub publish --dry-run` (a warning fails it) and publishes with
     `flutter pub publish --force` (OIDC from `dart-lang/setup-dart`). The repository's own `pubspec.yaml` is not changed.
  3. pub.dev settings (owner, on https://pub.dev/packages/cyl_search_view_controller/admin > Automated publishing): enable GitHub Actions,
     repository `ChenYilong/CYLSearchViewController`, tag pattern `{{version}}`, "require environment" **off**. The page exists only
     after the first version was published by hand (`cd CrossPlatform/flutter_cylsearch && dart pub publish`).
- Status (2026-12-07): `flutter_cylsearch` is not on pub.dev (API answer 404), so the job stops with that error on the next tag until the
  first version is uploaded by hand. Prerequisite of that upload: section above, item 3 (Android needs `io.github.chenyilong:cyl-search-view-controller` on
  Maven Central; chain in docs/Publishing-Platforms.md). Checked locally: `actionlint` passes; the staging step with tag `0.1.2` gives `flutter pub publish --dry-run`
  "Package has 0 warnings". Not verified: a run on GitHub.
- Applied once in this task: this file was read in full (305 lines) before the CI/CD operations of the task.

## Local CI before GitHub CI: dry run, fix until green, post it on the pull request, close the gaps (added 2026-12-10)

- Prompt (verbatim): "找到本项目instructions 相关文件（可能包含根目录的agent Claude文件instructions 文件， 首先确认下面内容的归类。如果agent Claude文件文件超出每个文件200行限制，则优先放入docs 里的instructions文件夹合适文件，）以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入，并且在本次任务中就执行一次下面的指令： 执行ci 操作前，必须全文阅读ci cd对应的tag文件。再进行ci操作。 进行ci 前 同步进行dry run local ci on local machine并等GitHub ci出来前反复修复local ci结果，以达到local ci全绿。并将dry run ci 结果贴在pr评论区。如果GitHub ci出现错误，需要检查为什么local ci没有检测出来，如有必要修改 ci yaml文件确保local ci和GitHub ci 检查内容一致。"
- Prompt (English): "Find the instruction and skill files (as in the requests above), write in English, and carry this out once in this task: before any CI operation, read the ci-cd tag file in full, then do the CI operation. Before CI, run a dry run of local CI on this machine at the same time, and keep fixing the local CI result until it is all green, before GitHub CI reports. Post the dry-run result in the pull request's comments. If GitHub CI shows an error, check why local CI did not detect it; if necessary, change the CI YAML files so that local CI and GitHub CI check the same things."
- Classification: tag `ci-cd`. `AGENTS.md` and `instructions.md` are at 199 lines, so the text is here; their `ci-cd` summary line names it and the skill `cyl-ci-wait` repeats it.
- Rules:
  1. **Read this file in full before any CI operation** (push for CI, opening or updating a pull request, re-running, cancelling,
     changing a workflow). Same rule as the 2026-12-07 section, item 1.
  2. **Dry run local CI with every push for CI:** `bash scripts/local-ci.sh` (macOS session: every job; `--quick` runs only the
     Ubuntu jobs, for a session without Xcode, which then forwards the macOS jobs to the macOS session). Start it before or right after
     the push, in the background, while GitHub CI runs.
  3. **Fix until local CI is all green, before GitHub CI reports.** A local failure is a real failure: fix it, rerun the failed step, then
     the whole script once more on the final commit. Push the fixes in one batch (tag `git`).
  4. **Post the result on the pull request:** `gh pr comment <n> --body-file build/local-ci/summary.md` (the "Item | State" table, the
     head commit, the date and the machine). A new comment for each head that was pushed; never edit an older one to look newer. A head
     whose only change since the last full green run is documents needs only `bash scripts/local-ci.sh --quick`; its comment links the
     earlier full run. The report in the chat still gives local CI before GitHub CI (2026-12-07 section, item 4).
  5. **When GitHub CI fails, find why local CI missed it**, and write the reason into the task's log entry: (a) the step is not in
     `scripts/local-ci.sh` (add it); (b) the same command behaves differently (runner image, Xcode, cache, network, simulator): record
     the difference and make the command independent of it; (c) only GitHub can run it (publishing, secrets, the runner queue): list it
     in `NOT_LOCAL` with the reason. A job that never got a runner is not a CI error.
  6. **Keep local CI and GitHub CI the same.** `scripts/local-ci.sh` runs the commands of the CI workflows. Its first step ("Parity
     with the workflows") reads every file under `.github/workflows` and fails when a workflow calls a script with a first argument (for
     example `scripts/ci-build-example.sh analyze`) that no `step` command of `local-ci.sh` calls; publishing scripts are listed in
     `NOT_LOCAL` with the reason. Inline `run:` commands that call no script are not checked: keep them in `local-ci.sh` by hand (as
     "Example: no warnings in Sources/"). When a check exists on one side only, add it to the other: to `local-ci.sh`, or to the
     workflow YAML (a commit under tag `git`, run through `actionlint`).
  7. **The run leaves nothing behind and posts nothing private:** it deletes its simulator and a root `Package.resolved` it created,
     never falls back to another simulator when its own cannot be created (those steps fail), and a failed row names only its log file.
  8. **Platform jobs** (`platforms.yml`, added after pull request 53): `local-ci.sh` runs `bash scripts/ci-platforms.sh harmonyos`,
     `android`, `flutter`, `react-native` and `miniprogram`, also with `--quick`. A job whose tools are missing on this machine (JDK 17
     through `JAVA_HOME`, the Android SDK through `ANDROID_HOME`, Flutter, Yarn, Node) is reported as "not run" with the reason and
     counted apart; it never counts as passed, and another session with the tools runs it.
- Table row: "Every job (dry run of GitHub CI)" -> `bash scripts/local-ci.sh`; the table at the top of this file stays for single jobs.
- Gap found while writing it (2026-12-10): `ios.yml`, job `example`, step "Fail on warnings in Sources/" fails on any compiler warning in
  `Sources/CYLSearchBar`; the earlier manual local runs never checked it. `local-ci.sh` runs it as "Example: no warnings in Sources/".
- Applied once in this task: this file was read in full (327 lines) before the CI operations of the task; result on the task's pull request.

## Review after a green local dry run, then fix and reply (added 2026-12-10, second request)

- Prompt (verbatim): "找到本项目instructions 相关文件（可能包含根目录的agent Claude文件instructions 文件， 首先确认下面内容的归类。如果agent Claude文件文件超出每个文件200行限制，则优先放入docs 里的instructions文件夹合适文件，）以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入，并且在本次任务中就执行一次下面的指令： 执行ci 操作前，必须全文阅读ci cd 对应的tag文件。再进行ci 操作。 dry run local 结束全绿后，请advisor 进行review 本pr，如果没有advisor 就让默认模型进行comments Comments 0 No comments available No comments yet Comments and review threads will appear here. 之后再让默认模型基于review feedback 进行代码修改并回复review"
- Prompt (English): "Find the instruction and skill files (as in the requests above), write in English, and carry this out once in this task: before any CI operation, read the ci-cd tag file in full, then do the CI operation. When the local dry run has finished all green, ask the advisor to review this pull request; when there is no advisor, the default model writes the review comments (the pull request's Comments tab: 'No comments yet; comments and review threads will appear here'). Then the default model changes the code based on the review feedback and replies to the review."
- Classification: tag `ci-cd` (it is the step after the local dry run of the section above). Same placement: summary sentence in
  `AGENTS.md` and `instructions.md`, steps in skill `cyl-ci-wait`.
- Rules:
  1. **Read this file in full before any CI operation** (as above).
  2. **Only after the local dry run is all green** (`bash scripts/local-ci.sh`, every step `pass`), review the pull request.
  3. **Reviewer:** the advisor tool when the session has one (it sees the whole change and the conversation). Without an advisor, the
     default model reviews the diff itself (`gh pr diff <n>`), reading it as a reviewer, not as its author.
  4. **The review goes on the pull request**, not only into the chat: one review with inline comments on the lines concerned
     (`gh api repos/<owner>/<repo>/pulls/<n>/reviews` with `event: COMMENT` and `comments[]` of `path`, `line`, `body`), or one PR
     comment headed "Review" when a point has no line. Each comment states the problem, why it matters and the expected fix.
     Mark which reviewer wrote it ("Review by the advisor" or "Review by the default model").
  5. **Then the default model fixes the code** for every comment it accepts, commits and pushes in one batch (tag `git`), runs the local dry
     run again until green, and posts the new summary (section above, item 4).
  6. **Reply to every review comment** in its thread (`gh api repos/<owner>/<repo>/pulls/<n>/comments/<id>/replies`): the fix commit, or
     why the point is not taken. No comment is left without a reply.
- Applied once in this task: pull request 54 (its own change), after its first all-green local run.

## Linux jobs for the other platforms (added 2026-12-10)

- Owner's decision (verbatim): "Yes: add Linux jobs now (HarmonyOS logic + text checks, Android, Flutter, React Native, mini program
  tests). Fetch the vendored tab bar from the -Swift mirrors or shallow. Full HarmonyOS build later."
- Why: pull request 42 broke the HarmonyOS build and the React Native install while every check was green; only iOS was checked.
- `.github/workflows/platforms.yml` (ubuntu): one job per platform, each runs `bash scripts/ci-platforms.sh <platform>`. The job
  `Platform changes` skips them for documents-only pushes as in `ios.yml`; the reference is a green run of `platforms.yml` itself.
- The `-Swift` mirrors hold no file of these platforms, so the pinned commit is fetched shallow. The Flutter example's tab bar is a pub git
  dependency, which pub clones with its full history; the script overrides it with a shallow checkout for the run and restores the files.
- React Native: an immutable install without lifecycle scripts; ESLint errors fail the job, warnings do not.
- TODO: the HarmonyOS app build (`ohpm install`, `assembleHap`). It needs Huawei's command line tools on the runner, not checked yet.
  Until then a wrong ohpm package name or pin is found only by a local build.

## Release version floor: not below CYLTabBarController master (added 2026-12-16)

- Prompt (verbatim): "Modify this project's release script and the CI/CD workflow to restrict the version number range. Prior to releasing a version, you must navigate to the `master` branch of `CYLTabBarController` to check the following code and read the `https://github.com/ChenYilong/CYLTabBarController/blob/master/CYLTabBarController.podspec#L3` version number. I require that this project's version number must be greater than or equal to that version number. For example, if this project is CYLCURLNetworking and its version number is 1.0. However, if you check [that line] and find that the line displays `s.version      = "1.101.2"`, then the version number for the new release must be set to 1.101.2. This requirement applies to all platforms, including but not limited to iOS, Android, HarmonyOS, WeChat Mini Programmes, Flutter and React Native."
- Classification: tag `ci-cd` (release script and release workflows); the summary sentence is in `AGENTS.md` and `instructions.md` (still 199 lines), the rule for agents is in skill `cyl-ci-wait`.
- Rules:
  1. A release version (the tag, which is also the version of the SwiftPM mirror, Maven, npm, pub.dev, ohpm, the Mini Program and React Native packages) must be **greater than or equal to** the `s.version` on line 3 of `CYLTabBarController.podspec` on the `master` branch of `ChenYilong/CYLTabBarController`. Below it, nothing is released.
  2. `scripts/check-min-release-version.sh <x.y.z>` reads that file from `raw.githubusercontent.com` and compares numerically (`1.101.2` is above `1.99.9`). It reads line 3; when line 3 is not the version line it takes the first `s.version` line and warns. It **fails when the tab bar's version cannot be read** (network, no version line): a release is never made on a guess.
  3. It runs in `scripts/release.sh` (check 0, before every other check and before any tag, so the dry run shows it too) and in `scripts/publish-platforms.sh` (every platform except the manual HarmonyOS steps, so `workflow_dispatch` with an old tag is refused as well; `.github/workflows/publish-platforms.yml` reaches it through that script). Both workflow edits are on `master` since pull request 83 (2026-12-17): the first step of the `publish` job of `.github/workflows/release.yml` (before the GitHub Release, the mirror and pub.dev) and the test step in the `shellcheck` job of `ios.yml`. (They were held back on 2026-12-16 because that session's `gh` token lacked the `workflow` scope.)
  4. Test: `bash scripts/test-min-release-version.sh` (local podspec files through `CYL_TABBAR_PODSPEC_FILE`: equal, higher patch, minor and major pass; lower patch, minor and major fail; numeric order; no version line; version not on line 3; missing file; bad argument). `scripts/local-ci.sh` runs it (the `shellcheck` job of `ios.yml` after the pending workflow edit); the check script itself needs the network and is listed in `NOT_LOCAL`.
- Consequence (2026-12-16): the tab bar is at `1.101.2`, this project's last tag is `0.1.5` and its unreleased CHANGELOG section is `0.1.6`; `bash scripts/release.sh 0.1.6` now stops with "the release version 0.1.6 is lower than CYLTabBarController master (1.101.2)". The next release is `1.101.2` or higher: rename the CHANGELOG heading, and note that pub.dev, Maven and npm versions only grow, so a jump to 1.x cannot be undone; the owner confirms the version before `--apply` (TODO in `docs/task-log.md`).
- Not verified: a real tag run of `release.yml` with the new step (needs the workflow edit and a release tag).
- Applied once in this task: this file was read in full (401 lines) before the CI/CD changes.

## Simulators in a local CI dry run: slim them with simslim (added 2026-12-18)

- Prompt (verbatim, the instruction part): "执行example 操作前，必须全文阅读example 对应的tag文件。 执行ci cd 操作前，必须全文阅读ci cd 对应的tag文件。再进行ci cd操作。 进行dry run local ci的时候，优先使用mobai 进行模拟器操作，如果本地机器没有安装就安装并优先使用以此完成模拟器调试截图等行为：brew install mobai-app/tap/simslim"
- Prompt (English): Before any example operation, read the example tag file in full. Before any CI/CD operation, read the ci-cd tag file in full, then do the operation. When dry-running local CI, prefer the mobai tool for simulator operations; if it is not installed on this machine, install it and prefer it for simulator debugging, screenshots and the like: `brew install mobai-app/tap/simslim`.
- Classification: tag `ci-cd` (local CI dry run) with a pointer from tag `example-demos` (its rule 17 already says to read that file in full before any example operation) and from the simulator skill `cyl-simulator-run`. `AGENTS.md` and `instructions.md` stay under 200 lines (one clause added to the `ci-cd` line); the full text is here; skills `cyl-ci-wait` and `cyl-simulator-run` repeat it.
- What the tool is (checked 2026-12-18, `simslim 0.18.0`, arm64): the formula `mobai-app/tap/simslim` installs `simslim`, which turns off the background services (launchd daemons) a simulator does not need, so more simulators run at the same time on one Mac. It does not take screenshots or drive the UI: screenshots stay `xcrun simctl io <udid> screenshot`, UI steps stay with the project's scripts.
- Rules:
  1. **Install when missing:** `command -v simslim || brew install mobai-app/tap/simslim` (the owner asked for this install; Homebrew may ask to trust the tap).
  2. **Slim only your own simulator.** `scripts/local-ci.sh` creates its own simulator, runs `simslim on <udid> --preserve-boot-state` on it (the services are disabled while it is off; it stays shut down until a script boots it slim) and deletes it at exit. A failed or missing simslim leaves the simulator stock, is written in the summary row `Simulator`, and never fails the run. Never run `simslim watch`, `on` or `off` on a simulator you did not create: another session may use it (tags `testing` and `macos`).
  3. **Cost:** the first slimming of a new simulator took about 2 minutes (it boots once to apply the settings); the later boots are lighter. Measured: 173 of 173 services disabled, `xcrun simctl io` screenshots work.
  4. **Debug a surprise** with `simslim status <udid>` and `simslim doctor <udid> --requires <feature>` (`simslim doctor --list` names the features); re-enable one service with `simslim enable <udid> <label>`. If a failure only happens on a slim simulator, restore it (`simslim off <udid>`), record the difference here and make the step independent of it.
  5. **Read first:** the `example-demos` file in full before any example operation (build, run, screenshots, a dependency change of an example), and this file in full before any CI/CD operation; once per task while the files are unchanged.
- Applied once in this task: `docs/instructions/ci-cd.md` (414 lines) and `docs/instructions/example-demos.md` (271 lines) were read in full before the local CI dry run of the task.

## Merge conflicts are checked before every CI job (added 2026-12-28)

- Prompt (the owner's words): "before ci, check Merge conflicts; if there is Merge conflicts, do not start, do not continue ci steps."
- Rule: every workflow with a `pull_request` trigger starts with the job `merge-conflict` (`scripts/check-merge-conflict.sh`), and
  every other job `needs` it, directly. A new job or a new `pull_request` workflow does the same.
- Limit: GitHub runs no `pull_request` workflow while the pull request has a merge conflict, so such a pull request shows no run and
  no red check at all. The gate fails only when the conflict appears after the event (the base moved, or a re-run). Showing a red
  check for an ordinary conflict would need another trigger (`pull_request_target`): the owner's decision, not taken.
- TODO: a real conflict run on GitHub is untested (tested locally with `git merge-tree` on throwaway branches).

## Draft pull requests run no CI (added 2026-12-27)

- Owner's decision: first mark the pull request ready, then CI runs.
- Rule: every workflow with a `pull_request` trigger skips its jobs while the pull request is a draft. The root job has
  `if: github.event_name != 'pull_request' || github.event.pull_request.draft == false`; jobs that `need` it are skipped with it. `push` and `workflow_dispatch` runs are not affected.
- The trigger lists `types: [opened, synchronize, reopened, ready_for_review]`: without `ready_for_review`, marking a pull request ready starts nothing.
- A new `pull_request` workflow, or a new job without `needs`, takes the same condition.
- Keep the condition on the root job (`changes`), not only on the jobs after it: a run whose jobs are all skipped ends as `skipped`,
  so `scripts/ci-changes.sh` does not count it as green. A successful `changes` job alone would make untested code look green.
- `push` runs still start on a draft's branch where the workflow allows it (`screenshot-labels.yml`: every branch; the others:
  `master` and `claude/**`).
- Converting a pull request back to draft cancels no running run.
