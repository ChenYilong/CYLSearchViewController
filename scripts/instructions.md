# Folder Instructions

- Inherit the repository's `instructions.md` and `AGENTS.md`.
- Keep release and validation scripts non-interactive unless a publishing
  command is explicitly selected. Never publish as part of validation.
- `latest-cyl-commit.sh` prints the newest CYLTabBarController commit on any
  branch; run it before every build that depends on CYLTabBarController.
- `ci-checkout-dependencies.sh`, `ci-build-example.sh`, `unit-tests.sh` and
  `check-public-api-comments.sh` are what `.github/workflows/ios.yml` runs;
  keep them usable locally and clean under `shellcheck` (`docs/CI-CD.md`).

- 2026-12-14: before any script operation read `docs/instructions/scripts.md` in full (tag `scripts`): the rules and the catalog of
  every script here (purpose, when to use it, parameters, how to change it). Search the catalog before creating a script.

## Task log before every task

Before any task, log it as `TODO` in the most suitable document in `docs/`
(else `docs/task-log.md`): context, the user's requirements, the user's prompt
(verbatim plus English translation) and a status line. Commit and push it,
then start; mark it `DONE (YYYY-MM-DD)` with the result when the task ends.
Full rule: `AGENTS.md`, "Task log before every task".
- 2026-12-10: `ci-platforms.sh <platform>` is what `.github/workflows/platforms.yml` runs (HarmonyOS host checks, Android, Flutter,
  React Native, mini program); it runs locally the same way.
- 2026-12-04: `pod-lint.sh` is removed; `ci-build-core.sh` is the library check (Swift Package Manager).
- 2026-12-04: `check-podspec-parity.sh` fails when a podspec and its `Package.swift` drift apart (run in the `shellcheck` job).
