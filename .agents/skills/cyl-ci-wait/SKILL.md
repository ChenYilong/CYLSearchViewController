---
name: cyl-ci-wait
description: "Use every time a task has to wait for a CI result (pushed commit, pull request check, workflow run): run the equivalent checks on this machine while CI runs, compare job by job, debug and fix local failures, report both results."
---

# Wait for CI by running it locally

Full rule: [docs/instructions/ci-cd.md](../../../docs/instructions/ci-cd.md) (tag `ci-cd` in `AGENTS.md`).

1. List the jobs of the running workflow from `.github/workflows/*.yml` (read the file).
2. Start the local equivalent of each job in the background with a log (table in `ci-cd.md`); use your own simulator only.
3. When it ends, read GitHub's result through the GitHub MCP (`actions_list`) or the API; never poll or sleep in a loop.
4. A local failure: debug, fix in the core first, commit, push (batch). A GitHub-only failure: find the environment difference.
5. Report per job: `local: pass|fail`, `GitHub: pass|fail|pending`, the cause of any difference.

Order of preference: local, then a session on the right OS, GitHub last. Never add a CI skip marker to a commit.
