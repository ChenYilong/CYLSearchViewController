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
| shellcheck | `shellcheck -S warning <every changed script>` |
| actionlint | `actionlint` on the changed workflow files |
| Public API comments | `sh scripts/check-public-api-comments.sh` |
| Screenshot labels | `sh scripts/check-screenshot-labels.sh $(git merge-base origin/master HEAD) HEAD` |
| API alignment | the script that workflow runs (read `.github/workflows/api-alignment.yml`) |
| `pod lib lint` | `CP_CACHE_DIR=/private/tmp/xpr/cp-cache sh scripts/pod-lint.sh lib` (unsandboxed) |
| Example build and analyzer | `sh scripts/ci-build-example.sh build` and `analyze` (unsandboxed) |
| Unit tests | `sh scripts/unit-tests.sh "<your own simulator name>"` |
| SPM consumer | `sh scripts/ci-spm.sh --udid <your own simulator>` |

Use your own simulator or emulator only, never `simctl shutdown all`, and stop what you started (tags `testing`, `macos`).
A workflow that has no local equivalent yet gets one: add the script under `scripts/` (it must pass `shellcheck`), then list it here.

## Evidence

Write the comparison into the document of the task (the task's `docs/` entry, tag `docs`), with the commit id and the date.
