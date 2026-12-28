---
name: cyl-ci-wait
description: "Use every time a task has to wait for a CI result (pushed commit, pull request check, workflow run): run the equivalent checks on this machine while CI runs, watch the run for up to one hour and keep fixing CI errors, compare job by job, report both results; query CI through the GitHub MCP, never an unauthenticated curl."
---

# Wait for CI by running it locally

Full rule: [docs/instructions/ci-cd.md](../../../docs/instructions/ci-cd.md) (tag `ci-cd` in `AGENTS.md`).

1. List the jobs of the running workflow from `.github/workflows/*.yml` (read the file).
2. Start the local equivalent of each job in the background with a log (table in `ci-cd.md`); use your own simulator only.
3. When it ends, read GitHub's result through the GitHub MCP (`actions_list`) or the API; never poll or sleep in a loop.
4. A local failure: debug, fix in the core first, commit, push (batch). A GitHub-only failure: find the environment difference.
5. Report per job: `local: pass|fail`, `GitHub: pass|fail|pending`, the cause of any difference.

Order of preference: local, then a session on the right OS, GitHub last. Never add a CI skip marker to a commit.

## Watch for one hour

After starting the local checks, start one background watcher (Monitor with a sleeping `until` loop) that only notifies after a time limit (or polls slowly with a
token); the verdict comes from a GitHub MCP call in your own turn. On a failed job: read the log, reproduce locally, fix in the core, push in one batch,
restart the watch on the new head. Stop after one hour or when all jobs are green; report per job. Details: `ci-cd.md`, "Watch for one hour".

## Documents-only pushes

A push or pull request that changes only documents (Markdown, `docs/`, `LICENSE`) is skipped by the `changes` job of `ios.yml`
(`scripts/ci-changes.sh`, which calls `scripts/ci-docs-only.sh`): every other job is skipped at job level and the run is green, so there is
nothing to watch; check the `changes` log line `Run the CI jobs: false (documents only since <commit>, ...)` and go on. CI runs when code changed
since the nearest commit whose `ios.yml` run succeeded, or when there is no such commit among the last 50. Never write a CI skip marker in a
commit message, and never cancel a documents-only run or the head's run (a cancelled job fails a required check). Details: `ci-cd.md`,
"Documents-only pushes skip the CI jobs".

## Query CI through the GitHub MCP first

Use `actions_list`, `actions_get`, `get_job_logs`, `pull_request_read` (`get_status`), `list_branches`, `actions_run_trigger` for every CI query. curl against
`api.github.com` only when the MCP cannot answer, with a token and at most one request per 60 s; an answer without `workflow_runs`, a 403 or 429, or an empty
body is UNKNOWN, never "finished" or "green". Check a surprising result once through the MCP. Details: `ci-cd.md`.

- Pull git over HTTP/1.1 (priority over HTTP/2): `git -c http.version=HTTP/1.1 <clone|fetch|pull|push>`, or `git config http.version HTTP/1.1` in the repository; HTTP/2 streams are cancelled while large repositories download. See docs/instructions/git.md, "Pull git over HTTP/1.1" (tags `git` and `ci-cd`).

> 2026-12-04: after every commit and push, check the unfinished runs of all open pull requests and stop or report the useless ones
> ([ci-cd.md](../../../docs/instructions/ci-cd.md), "Stop CI runs that no longer mean anything").

## Before CI/CD work, and how to report (2026-12-07)

- Read [ci-cd.md](../../../docs/instructions/ci-cd.md) in full before any CI/CD operation (workflow, run, environment, secret, release,
  publish); once per task while it is unchanged.
- The `gh` login has the `workflow` scope: create the `release` environment (required reviewer: the owner; deployment policies `master`
  and `[0-9]*.[0-9]*.[0-9]*`) and add workflow files to `master` yourself, on this machine. Do not stage them for the owner.
- pub.dev: the first version by hand (`cd CrossPlatform/flutter_cylsearch && dart pub publish`), then turn on automated publishing on
  pub.dev (repository `ChenYilong/CYLSearchViewController`, tag pattern `{{version}}`, "require environment" off). The `pub-dev`
  job of `release.yml` runs only when the variable `PUB_DEV_ENABLED` is `true` (check with `gh variable list`).
  `PUB_DEV_ENABLED` is false from the 1.110.0 release; setting it back to true is the owner's decision after the Android and
  Flutter pin TODO is closed (`docs/task-log.md`); never set it in a session on your own.
- Report local CI before GitHub CI, as a table:

  | Item | State |
  |:---|:---|
  | Local CI | 16 passed, 1 failed on the network (Example-Rive), Example-PAG running, spm-products and android not started |
  | GitHub CI on 3f6ae278d | Still running; it is the gate for the merge |

## Local CI before GitHub CI, posted on the pull request (2026-12-10)

1. Read [ci-cd.md](../../../docs/instructions/ci-cd.md) in full before any CI operation.
2. With every push for CI, run `bash scripts/local-ci.sh` in the background (`--quick`: Ubuntu jobs only, when there is no Xcode).
3. Fix every local failure and rerun until local CI is all green, before GitHub CI reports; push the fixes in one batch.
4. Post the table: `gh pr comment <n> --body-file build/local-ci/summary.md` (a new comment per pushed head).
5. GitHub fails a job that passed locally: write down why local missed it, then make both sides check the same thing (add the step to
   `local-ci.sh`, or change the workflow YAML; `NOT_LOCAL` for GitHub-only steps). The script's first step fails when a workflow runs a
   script it does not run.

## Simulator work in the dry run: simslim first (2026-12-18)

Read [ci-cd.md](../../../docs/instructions/ci-cd.md) in full first. Simulator steps of `bash scripts/local-ci.sh` and your own debugging
or screenshots use `simslim` first (`which simslim`; else `brew install mobai-app/tap/simslim`, arm64 Homebrew). Screenshots:
`xcrun simctl io`. `scripts/local-ci.sh` creates, slims and deletes its own simulator: slim and stop only a simulator you created, never another session's. Report which steps used `simslim`. Rule: `ci-cd.md`, "Simulators in a local CI dry run".

## Review after an all-green local run (2026-12-10)

1. When `bash scripts/local-ci.sh` is all green, ask the advisor to review the pull request (no advisor: the default model reviews
   `gh pr diff <n>` as a reviewer).
2. Post the review on the pull request: inline comments through `gh api .../pulls/<n>/reviews` (`event: COMMENT`), named "Review by the
   advisor" or "Review by the default model".
3. Fix every accepted point, push once, rerun local CI until green, post the new summary.
4. Reply in every review thread (`.../pulls/<n>/comments/<id>/replies`): the fix commit, or why not.

## Release version floor (2026-12-16)

- A release version (the tag, hence every platform package) must be at least the version on line 3 of `CYLTabBarController.podspec` on the master branch of CYLTabBarController. `scripts/release.sh` and `scripts/publish-platforms.sh` run (the `Release` workflow step is pending, see ci-cd.md) `scripts/check-min-release-version.sh <x.y.z>` and stop below it, or when it cannot read the file. Test: `bash scripts/test-min-release-version.sh`. Details: [ci-cd.md](../../../docs/instructions/ci-cd.md), "Release version floor".

## Simulators in a local CI dry run (2026-12-18)

- Read `ci-cd.md` in full before any CI/CD operation and `example-demos.md` in full before any example operation (once per task while unchanged).
- Install the simulator slimmer when missing: `command -v simslim || brew install mobai-app/tap/simslim`. `scripts/local-ci.sh` slims its own simulator with `simslim on <udid> --preserve-boot-state` (about 2 minutes the first time) and notes it in the `Simulator` row; a failure leaves the simulator stock and does not fail the run.
- simslim does not take screenshots: use `xcrun simctl io <udid> screenshot`. Never run `simslim` on a simulator you did not create. Details: `ci-cd.md`, "Simulators in a local CI dry run".
