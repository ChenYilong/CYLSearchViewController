# Scripts (tag: `scripts`)

Details of the `scripts` tag of [AGENTS.md](../../AGENTS.md) and [instructions.md](../../instructions.md). Added 2026-12-14.
**Read this file in full, every line, before any script operation** (running, creating, changing, keeping or deleting a
script); again when it changed. Skill: `cyl-scripts`.

- Prompt (verbatim): "执行脚本 操作前，必须全文阅读脚本 对应的tag文件。再进行脚本操作。 请在根目录创建脚本文件夹，并在脚本tag中记录脚本作用，你在本项目中使用的脚本文件，应总是保存在该文件夹内，创建脚本文件时应总是先查脚本tag，找有没有已经建好的脚本文件。执行完脚本任务后，需要评估是否有必要删除脚本，如果该脚本有保存起来供以后的任务 比如ci 或者测试使用的场景，保留脚本前一并在文档中标注以后什么场景下如何使用该脚本，如何修改 如何传参数以完成以后的任务。"
- Prompt (English): Before any script operation, read the script tag's file in full. Create the scripts folder in the root and
  record each script's purpose in the scripts tag; scripts used in this project are always saved in that folder; before
  creating a script, check the tag for an existing one. After a script task, evaluate whether the script should be deleted;
  a script kept for later tasks (CI, tests) is documented first: when to use it, how, how to change it, how to pass parameters.

## Rules

1. **One folder.** Every script this project uses lives in the root folder `scripts/` (sub-folders for a family, for example
   `scripts/release-ram/`). No script is left in the repository root, in `docs/`, in a platform folder or in `/tmp`. A one-off
   script that is not kept lives in the session's scratchpad and is deleted when the task ends.
2. **Look before you write.** Before creating a script, search the registry below (and `ls scripts`) for one that already does
   the job; extend it (new flag) rather than adding a near-duplicate.
3. **Registry.** Every script in `scripts/` has a row below: purpose, when to use, usage and parameters. A new script adds its
   row in the same commit; a deleted one loses its row. A script missing here is a defect: add it.
4. **After the task, evaluate.** Delete a script that served one task only. Keep one that later CI, test, release or
   documentation tasks will use; before keeping it, write its row: the scenario (when), the command (how), how to change it
   (which variable, list or file to edit) and every parameter. A kept script has a `Usage:` comment on top and, for shell, is
   clean under `shellcheck` (CI job `shellcheck`); a Python table builder offers `--check`.
5. **Safe by default.** A script that changes anything outside the working tree (publishes, tags, stops apps, restarts
   emulators) prints a dry run unless `--apply` / `--publish` is given. Validation scripts never publish and never ask questions.
6. **Run with the right shell.** `bash scripts/<name>.sh` on macOS (not zsh; tag `macos`); scripts with `#!/bin/sh` run with `sh`.
   Python scripts run with `python3`. Scripts that need Xcode, a simulator or an emulator run only where that exists (tag
   `testing`; after a simulator or emulator run stop what you started, skill `cyl-simulator-run`).
7. **Attribution.** A script copied from another project keeps its attribution line (`local-run-environment.sh`,
   `latest-cyl-commit.sh`, `publish-android.sh`).
8. **Folder rules.** [scripts/instructions.md](../../scripts/instructions.md) holds the folder's own notes (CI scripts are what the
   workflows run, so keep them usable locally).

## Registry

Paths are relative to the repository root. "Mac" = needs macOS (Xcode, simulator or CocoaPods); the others run anywhere with
`sh`/`bash`/`python3`.

### Checks (run before committing; most run in CI)

| Script | Purpose and when | Usage and parameters |
|:---|:---|:---|
| `check-commit-message.sh` | Checks a commit message against the commit rule (tag `git`): `git cz` style, 3 to 64 characters, English only, author line. Before every commit | `bash scripts/check-commit-message.sh <message file>` |
| `check-public-api-comments.sh` | Every public API has the three-line official documentation block (tag `code-style`); CI job `Public API comments` | `bash scripts/check-public-api-comments.sh` |
| `check-licenses.sh` | Every published package ships the MIT `LICENSE` in its resource bundle (tag `licenses`) | `bash scripts/check-licenses.sh` |
| `check-screenshot-labels.sh` | Staged screenshots have the header and footer label (tag `docs`) | `sh scripts/check-screenshot-labels.sh` (staged images) |
| `check-example-fold.sh` | Example tag lists use the tail fold control with the icon only (`example-demos.md`, rule 3) | `sh scripts/check-example-fold.sh` |
| `check-example-taglist.sh` | Example demo menus are glass tag lists (`example-demos.md`, rules 1 to 7) | `sh scripts/check-example-taglist.sh` |
| `check-podspec-parity.sh` | A podspec and the `Package.swift` that replaces it do not drift apart (text comparison) | `sh scripts/check-podspec-parity.sh` |
| `check-nonios-pins.sh` | Android, mini program and Flutter name one CYLTabBarController commit | `sh scripts/check-nonios-pins.sh [--offline]` (offline compares only the four manifests) |
| `check-maven-gate.sh` | Whether each renamed `io.github.chenyilong` artifact answers 200 on Maven Central | `sh scripts/check-maven-gate.sh` (needs network) |
| `local-run-environment.sh` | Keeps the local-run comment at the top of `.github/workflows/ios.yml` current (copied from CYLTabBarController) | `scripts/local-run-environment.sh [--check]` |
| `public-api-doc-coverage.sh` | Documentation coverage of the built public API (Mac) | `scripts/public-api-doc-coverage.sh [built products dir]` |
| `test-ci-docs-only.sh` | Tests `ci-docs-only.sh` on a throwaway repository | `sh scripts/test-ci-docs-only.sh` |

### CI and local CI

| Script | Purpose and when | Usage and parameters |
|:---|:---|:---|
| `local-ci.sh` | Dry run of GitHub CI on this machine, same commands in the same order; before every push (tag `ci-cd`); writes `build/local-ci/summary.md` | `bash scripts/local-ci.sh [--quick] [--base <commit>]` |
| `ci-changes.sh` | The `changes` job of a workflow: does the push change more than documents | `scripts/ci-changes.sh <workflow file>` |
| `ci-docs-only.sh` | True when the commits between two refs change documents only | `scripts/ci-docs-only.sh <reference commit> <head commit>` |
| `ci-platforms.sh` | The jobs of `.github/workflows/platforms.yml`, one platform each; runs the same locally | `scripts/ci-platforms.sh harmonyos\|android\|flutter\|react-native\|miniprogram` |
| `ci-build-core.sh` | SwiftPM build of the core for the iOS Simulator (Mac) | `scripts/ci-build-core.sh` |
| `ci-build-example.sh` | Builds or analyzes the iOS example (Mac) | `scripts/ci-build-example.sh [build\|analyze] [extra xcodebuild settings...]` |
| `ci-checkout-dependencies.sh` | Dependency checkout step of `ios.yml` (kept usable locally) | `scripts/ci-checkout-dependencies.sh` |
| `ci-spm.sh` | Swift Package Manager check of the core with a generated SPM-only app (Mac) | `sh scripts/ci-spm.sh --udid UDID [--core local\|remote] [--version X.Y.Z] [--graph full] [--dealloc-local PATH] [--tabbar-local PATH] [--placeholder-local PATH] [--max-core-mb N]` |
| `unit-tests.sh` | Runs the unit tests on a simulator (Mac) | `scripts/unit-tests.sh [simulator name]` |
| `example-screenshots.sh` | Example screenshots of CI (Mac) | `scripts/example-screenshots.sh [simulator name]` |
| `publish-screenshots.sh` | Publishes the CI screenshots to the image repository (GitHub Actions, after `example-screenshots.sh`) | `scripts/publish-screenshots.sh` |
| `resolve-packages.sh` | Resolves the Swift packages of the example (Mac) | `scripts/resolve-packages.sh` |
| `spm-cold-resolve.sh` | Cold package resolution for timing and size (Mac) | `scripts/spm-cold-resolve.sh [output folder]` |
| `measure-cocoapods-size.sh` | Size of the CocoaPods tree of a git ref (Mac with CocoaPods) | `scripts/measure-cocoapods-size.sh [git ref, default master]` |
| `latest-cyl-commit.sh` | Newest CYLTabBarController commit on any branch (copied; run before a build that depends on it) | `scripts/latest-cyl-commit.sh [--sha \| --podfile]` |

### Release and publishing (never run as validation)

| Script | Purpose and when | Usage and parameters |
|:---|:---|:---|
| `release.sh` | Release by git tag: tags the source and the `-Swift` mirror; dry run by default | `scripts/release.sh <version> [--apply]` |
| `sync-spm-mirror.sh` | Syncs the SwiftPM source mirror (`spm-mirror-README.md` is the mirror's README template) | `scripts/sync-spm-mirror.sh [<branch>] [--tag <version>]` |
| `publish-platforms.sh` | Publishes the mini program, Android, React Native packages of a release tag; dry run unless `--publish` | `scripts/publish-platforms.sh <mini-program\|android\|react-native\|all\|harmonyos> <x.y.z> [--publish]` |
| `publish-android.sh` | Publishes the Android AAR to Maven Central (staging or central) | `scripts/publish-android.sh <staging\|central> --version <x.y.z> [--automatic]` |

### API parity tables (tag `docs`, skill `cyl-api-parity`)

| Script | Purpose and when | Usage and parameters |
|:---|:---|:---|
| `flutter-api-alignment.py` | Builds the iOS-to-Flutter table in `docs/flutter-api-alignment.md` | `python3 scripts/flutter-api-alignment.py [--check] [--todo] [--unused]` |
| `react-native-api-alignment.py` | Same for React Native | `python3 scripts/react-native-api-alignment.py [--check] [--todo] [--unused] [--index]` |
| `harmonyos-api-alignment.py` | Same for HarmonyOS | `python3 scripts/harmonyos-api-alignment.py [--check]` |
| `miniprogram-api-alignment.py` | Same for the WeChat mini program | `python3 scripts/miniprogram-api-alignment.py [--check]` |
| `wrapper_api_alignment.py` | Shared module of the Flutter and React Native builders (imported, not run) | edit it when both tables change |
| `wrapper-reverse-alignment.py` | Reverse tables of the Flutter and React Native tables | `python3 scripts/wrapper-reverse-alignment.py [--check] [--todo]` |
| `test_wrapper_api_alignment.py` | Both wrapper tables are current and no mapping points at something missing | `python3 scripts/test_wrapper_api_alignment.py` |
| `harmonyos-scorecard.py` | HarmonyOS scorecard from both tables (rows without `TODO` / all rows) | `python3 scripts/harmonyos-scorecard.py` |
| `sync-discover-data.py` | Keeps the Discover demo data of every example equal to the iOS source | `python3 scripts/sync-discover-data.py [--check] [--apply-hot]` |

### Images and screenshots (tags `resources`, `docs`)

| Script | Purpose and when | Usage and parameters |
|:---|:---|:---|
| `render-search-icons.swift` + `search-icons/*.svg` | Renders the SVG drawings into the core's bundle as `@1x/@2x/@3x` PNG templates (Mac); edit an SVG, rerun, copy the result byte-identical to every core (`cyl-resources`) | `swift scripts/render-search-icons.swift` from the repository root |
| `stitch-screenshots.swift` | Stitches screenshots with header and footer (Mac); the only way a screenshot is stored | `swift scripts/stitch-screenshots.swift [--columns auto\|1\|2\|3] [--screen-height PIXELS] [--gap PIXELS] ...` (see its header for header, footer and files) |
| `stitch-screenshots.ps1` | The same on Windows | `powershell -ExecutionPolicy Bypass -File scripts/stitch-screenshots.ps1 [-Columns ...] -Header TEXT -Footer TEXT -Out OUT.png IN1.png[=caption] ...` |

### Release RAM and emulators (`scripts/release-ram/`, tag `testing`; dry run unless `--apply`)

| Script | Purpose and when | Usage and parameters |
|:---|:---|:---|
| `stop-apps.sh` / `stop-apps.ps1` | Close the apps that hold RAM (macOS / Windows) | `scripts/release-ram/stop-apps.sh [--apply] [--grace SECONDS]` |
| `restart-simulators.sh` | Shut down inactive iOS simulators, restart the ones needed, even when one hangs | `... [--apply] [--force] [--restart UDID]... [--keep UDID]...` |
| `stop-emulators.sh` | Close Android and HarmonyOS emulators no session uses | `... [--apply] [--keep SERIAL]... [--force]` |
| `restart-emulators.ps1` | Stop a busy or hung emulator and start it again (Windows) | see its `.SYNOPSIS` |
| `finder-and-display.sh` | Finder windows, display settings and iTerm2 windows (macOS) | `... [--apply] [--finder] [--mirror] [--dim] [--reduce-transparency]` |
| `close-explorer-windows.ps1`, `set-brightness.ps1` | Explorer windows; display brightness (Windows) | see the `.SYNOPSIS` of each |

## Checking this file

`ls scripts scripts/release-ram` against the registry (every file has a row); every Python table builder still accepts
`--check`; `shellcheck scripts/*.sh`.
