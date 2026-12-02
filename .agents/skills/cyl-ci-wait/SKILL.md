---
name: cyl-ci-wait
description: "Use every time a task has to wait for a CI result (pushed commit, pull request check, workflow run): run the equivalent checks on this machine while CI runs, watch the run for up to one hour and keep fixing CI errors, compare job by job, report both results."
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

After starting the local checks, start one background watcher (Monitor with an `until` loop, one check per 60 s, at most 60 min) that
prints only job state changes of the newest head. On a failed job: read the log, reproduce locally, fix in the core, push in one batch,
restart the watch on the new head. Stop after one hour or when all jobs are green; report per job. Details: `ci-cd.md`, "Watch for one hour".

## Documents-only pushes

A push that changes only documents (Markdown, `docs/`, `LICENSE`) is skipped by the `changes` job of `ios.yml` (`scripts/ci-docs-only.sh`): the jobs show
`skipped` and the run is green, so there is nothing to watch; check the `changes` log line `Run the CI jobs: false` and go on. The job runs
the jobs anyway when the before commit is unknown or its `ios.yml` run did not succeed. Never write a CI skip marker in a commit message.
Details: `ci-cd.md`, "Documents-only pushes".
