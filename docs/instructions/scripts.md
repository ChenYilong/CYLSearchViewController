# Scripts (tag: `scripts`)

Details of the `scripts` tag of [AGENTS.md](../../AGENTS.md) and [instructions.md](../../instructions.md). Skill: `cyl-scripts`.

## Rules for every script operation (added 2026-12-14)

- Prompt (verbatim): "找到本项目instructions 相关文件（可能包含根目录的agent Claude文件instructions 文件， 首先确认下面内容的归类。如果agent Claude文件文件超出每个文件200行限制，则优先放入docs 里的instructions文件夹合适文件，）以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入，并且在本次任务中就执行一次下面的指令： 执行脚本 操作前，必须全文阅读脚本 对应的tag文件。再进行脚本操作。 请在根目录创建脚本文件夹，并在脚本tag中记录脚本作用，你在本项目中使用的脚本文件，应总是保存在该文件夹内，创建脚本文件时应总是先查脚本tag，找有没有已经建好的脚本文件。执行完脚本任务后，需要评估是否有必要删除脚本，如果该脚本有保存起来供以后的任务 比如ci 或者测试使用的场景，保留脚本前一并在文档中标注以后什么场景下如何使用该脚本，如何修改 如何传参数以完成以后的任务。"
- Prompt (English): "Find this project's instruction files (the root agent / Claude / instructions files; first decide where the
  content below belongs; when an agent or Claude file would pass the 200-line limit, put the text into a fitting file in
  `docs/instructions`) and skill files (add files when missing, make sure the write succeeds), write in English, and carry this out
  once in this task: before any script operation, read the script tag file in full, then operate. Create a scripts folder in the
  repository root and record what each script does in the scripts tag; every script file you use in this project is always saved in
  that folder; when you create a script, first check the scripts tag for an existing one. After a script task, decide whether the
  script should be deleted; when it is kept for later tasks (CI, testing), document before keeping it in which scenario to use it
  later, how to use it, how to change it and how to pass its parameters."
- The folder is `scripts/` in the repository root. It existed before this tag (about 50 scripts, the CI and release scripts among
  them), so it is the scripts folder; no second folder is created. [scripts/instructions.md](../../scripts/instructions.md) holds its
  folder-level notes.
- Rules:
  1. **Before any script operation (run, create, change, delete) read this file in full**, every line (again when it changed).
     Read-only listing of the folder is excepted.
  2. **Every script lives in `scripts/`** (a subfolder for a family: `scripts/release-ram/`, `scripts/search-icons/`). No script
     stays loose in the repository root, in `docs/`, in a platform folder or in a temporary folder at the end of a task. A script
     that only exists for a moment may be written in the session scratchpad, then it is deleted in the same task.
  3. **Before creating a script, search the catalog below** (and `ls scripts/`) for one that already does the job; extend that
     one (new flag, new argument) instead of adding a near copy. A new script is added to the catalog in the same commit.
  4. **A script's header comment** holds: what it does, `Usage:` with every argument and flag, the environment variables, the exit
     status, the platform it runs on, and `UNVERIFIED` when it was never run. Scripts are non-interactive, clean under
     `shellcheck` (shell) and take no secret as an argument. Shell scripts: bash on macOS (never zsh).
  5. **After the task, decide: keep or delete.** Keep a script only when a later task will run it again (CI, release, tests,
     checks, generators). Delete a one-off script (a single migration, a throw-away probe) in the same task. A kept script gets, in
     the same commit, a catalog row: purpose, when to use it later, how to run it and pass parameters, how to change it.
  6. A script that changes files, publishes, pushes or deletes is dry-run by default and acts only with an explicit flag
     (`--apply`, `--publish`), as `release.sh` and `publish-platforms.sh` do. A publishing command is never run as validation.
  7. A script that reads outside the repository follows `file-scope`; the image repository of tag `assets` is the one exception.
- Check: `bash scripts/check-instruction-files.sh` (first used 2026-12-14; see the catalog).

## How to change a script, pass parameters, add a row

- Change: edit the file in `scripts/`, keep its `Usage:` header and the catalog row true, run `shellcheck scripts/<name>.sh` and the
  script itself (dry run first), then commit both together. A change of a script that CI runs also changes the workflow call
  (`.github/workflows/*.yml`) and `local-ci.sh` when they list it (tag `ci-cd`).
- Parameters: positional arguments and `--flags` are shown in the header's `Usage:` line and in the catalog column "Run". Values
  that vary by machine (tokens, paths, hosts) come from environment variables named in the header, never from the command line.
- New row: copy a row of the matching table, fill the columns (script, purpose, use it when / run / change).
  The catalog lists scripts that exist; remove its row when you delete a script.

## Catalog

Columns: **Run** = the command and its parameters (a path is relative to the repository root); **Use it when** = the later task.
`macOS` marks scripts that need Xcode or a Mac; the rest run on Linux, Git Bash on Windows or a Mac with bash.

### Instruction files, commits, documents

| Script | Purpose | Use it when / Run |
|:---|:---|:---|
| `check-instruction-files.sh` | The instruction files stay within 200 lines, `AGENTS.md` and `instructions.md` list the same tags, every tag has its `docs/instructions/<tag>.md`, the first tag is `behavioral`, every relative link to `docs/` or `scripts/` resolves. | After any edit of `AGENTS.md`, `instructions.md`, `CLAUDE.md` or a tag file. `bash scripts/check-instruction-files.sh` (no arguments; exit 1 lists each failure). Change: edit its blocks and `meta.md` together. |
| `check-commit-message.sh` | A commit message is `git cz` style, English only, no CJK characters. | Before every commit (tag `git`, skill `cyl-commit`). `bash scripts/check-commit-message.sh <message file>` (see its header for reading a message from standard input). |
| `check-screenshot-labels.sh` | Every image added to a commit carries a label naming platform, device, OS, SDK, host, commits and date (tag `docs`). | Before a commit that adds screenshots, and in CI. `sh scripts/check-screenshot-labels.sh` (staged images) or `sh scripts/check-screenshot-labels.sh <base> <head>`. |
| `check-public-api-comments.sh` | Public API comments are one three-line documentation block in each language's official form (tag `code-style`). | After editing a public API of any core; CI runs it. `bash scripts/check-public-api-comments.sh`. |
| `check-licenses.sh` | Every published package ships the MIT `LICENSE` in its resource bundle (tag `licenses`). | After touching a package, its manifest or its resources; CI runs it. `bash scripts/check-licenses.sh`. Change: add one line to its `required` list per new package. |
| `public-api-doc-coverage.sh` | Counts the core's public symbols that carry a documentation comment (macOS, Xcode). | Reporting documentation coverage. `scripts/public-api-doc-coverage.sh [built products dir]`. |
| `stitch-screenshots.swift` / `stitch-screenshots.ps1` | Stitch screenshots into one PNG with header, footer and captions (macOS / Windows twins). | Every screenshot (tag `docs`). `swift scripts/stitch-screenshots.swift [--columns auto\|1\|2\|3] [--screen-height PX] [--gap PX] [--header TEXT] [--footer TEXT] --out OUT.png IN.png[=caption] ...`; the `.ps1` takes `-Columns -ScreenHeight -Gap -Header -Footer -Out`. |
| `example-screenshots.sh` | Builds the example, opens each tab and demo row on a simulator, saves screenshots (macOS). | CI and local screenshot runs; read tag `testing` first. `scripts/example-screenshots.sh [simulator name]`. |
| `publish-screenshots.sh` | Commits `build/screenshots/*.png` to the `ci-screenshots` branch (GitHub Actions only). | After `example-screenshots.sh` in CI. No arguments. |

### Parity tables and example data

| Script | Purpose | Use it when / Run |
|:---|:---|:---|
| `flutter-api-alignment.py`, `harmonyos-api-alignment.py`, `miniprogram-api-alignment.py`, `react-native-api-alignment.py` | Build the iOS-to-platform API table between the generated markers of `docs/<platform>-api-alignment.md`. | A public API changed on iOS or on a platform (skill `cyl-api-parity`). `python3 scripts/<name>.py [--check] [--todo] [--unused] [--index]` (`--check` fails when the table is out of date; the flags each script offers are in its header). Change: the hand-written mapping tables at the top of the file. |
| `wrapper_api_alignment.py` | Shared part of the Flutter and React Native tables (imported, not run). | Changing both wrapper tables. |
| `wrapper-reverse-alignment.py` | The reverse tables `docs/<package>-reverse-api-alignment.md`. | After the forward tables changed. `python3 scripts/wrapper-reverse-alignment.py [--check] [--todo]`. |
| `test_wrapper_api_alignment.py` | The Flutter and React Native tables are current; a mapping to a missing member fails. | In CI and before a commit that touches a wrapper. `python3 scripts/test_wrapper_api_alignment.py`. |
| `harmonyos-scorecard.py` | The HarmonyOS scorecard of `docs/harmonyos-cross-platform.md`. | Re-scoring HarmonyOS. `python3 scripts/harmonyos-scorecard.py` (flags: see its header). |
| `sync-discover-data.py` | Keeps the Discover demo data of every example equal to the iOS source and checks its refresh rule. | After editing the Discover data. `python3 scripts/sync-discover-data.py` (flags: see its header). |
| `check-example-fold.sh`, `check-example-taglist.sh` | Example tag lists use the glass style and the tail fold control with the icon only (tag `example-demos`). | After editing an example's demo menu; CI runs them. `bash scripts/check-example-fold.sh`. |
| `render-search-icons.swift` | Renders `scripts/search-icons/*.svg` into the core's folder bundle (PNG at 1x, 2x, 3x; macOS). | Changing a core icon (skill `cyl-resources`). `swift scripts/render-search-icons.swift` from the repository root. |

### CI and local CI

| Script | Purpose | Use it when / Run |
|:---|:---|:---|
| `local-ci.sh` | Dry run of the GitHub CI on this machine, same commands and order as the workflows; writes `build/local-ci/summary.md`. | With every push (tag `ci-cd`, skill `cyl-ci-wait`). `bash scripts/local-ci.sh [--quick] [--base <commit>]`. Change: keep it in line with `.github/workflows/*.yml`. |
| `ci-changes.sh`, `ci-docs-only.sh`, `test-ci-docs-only.sh` | Decide at job level that a change is documents only; the test runs the decision on a throw-away repository. | Editing the `changes` job. `scripts/ci-changes.sh <workflow file>` (environment: `GH_TOKEN`, `GITHUB_REPOSITORY`, `HEAD_SHA`, `BEFORE`, `BASE_SHA`, `GITHUB_EVENT_NAME`); `scripts/ci-docs-only.sh <reference> <head>`; `bash scripts/test-ci-docs-only.sh`. |
| `ci-platforms.sh` | The checks of the platforms other than iOS, one job of `platforms.yml` each. | Local run of a platform job. `bash scripts/ci-platforms.sh <harmonyos\|android\|flutter\|react-native\|miniprogram>`. |
| `ci-build-core.sh`, `ci-spm.sh` | Swift Package Manager checks of the core and the SPM-only app (macOS). | iOS core changes. `scripts/ci-build-core.sh`; `scripts/ci-spm.sh`. |
| `ci-build-example.sh`, `unit-tests.sh`, `resolve-packages.sh`, `ci-checkout-dependencies.sh`, `local-run-environment.sh` | Build, analyze and test the iOS example; resolve its packages (up to 3 tries); keep the run comment of `ios.yml`. | iOS example work (tag `testing`). `scripts/ci-build-example.sh [build\|analyze] [xcodebuild settings...]`; `scripts/unit-tests.sh [simulator name]`; `scripts/resolve-packages.sh`. |
| `check-podspec-parity.sh`, `check-nonios-pins.sh`, `check-maven-gate.sh` | Podspec and `Package.swift` agree; the non-iOS platforms pin one CYLTabBarController commit; renamed Maven artifacts answer 200. | Editing manifests or pins (tag `dependencies`). `bash scripts/<name>.sh`; `check-maven-gate.sh` exits 0, 1 or 2 (Central unreachable). |
| `latest-cyl-commit.sh` | Prints the newest CYLTabBarController commit on any branch. | Before a build that depends on CYLTabBarController. `scripts/latest-cyl-commit.sh [--sha \| --podfile]`. |
| `measure-cocoapods-size.sh`, `spm-cold-resolve.sh` | UNVERIFIED size and cold-resolve measurements (macOS). | Only on a handoff item of `docs/todo/20261204/SPM-Static-Handoff.md`. |

### Release and publishing (dry run by default)

| Script | Purpose | Use it when / Run |
|:---|:---|:---|
| `release.sh` | Tags the source and the Swift mirror for a version. | A release. `scripts/release.sh <version> [--apply]`; read `ci-cd.md` first. |
| `sync-spm-mirror.sh` | Copies the package files of a pushed branch into the `-Swift` mirror. | After a push that changes the iOS package. `scripts/sync-spm-mirror.sh [<branch>] [--tag <version>]`. |
| `publish-android.sh`, `publish-platforms.sh` | Publish the Android library; publish the other platform packages of one tag. | A release only. `scripts/publish-platforms.sh <platform> <x.y.z> [--publish]`. Never as validation. |
| `spm-mirror-README.md` | Template of the mirror's README (not run). | Editing the mirror's README text. |

### Emulators and RAM (`scripts/release-ram/`)

`stop-apps.sh`, `stop-emulators.sh`, `restart-simulators.sh`, `finder-and-display.sh` (macOS) and `stop-apps.ps1`,
`restart-emulators.ps1`, `close-explorer-windows.ps1`, `set-brightness.ps1` (Windows) free memory and restart a hung emulator or
simulator (tag `testing`, skill `cyl-simulator-run`; document: `docs/Release-RAM.md`). Dry run without `--apply`. Example:
`scripts/release-ram/stop-apps.sh [--apply] [--grace SECONDS]`. Tell the other sessions before restarting a device.

## Log of script decisions (newest last)

- 2026-12-14: created this tag; the existing `scripts/` folder is the scripts folder. New: `check-instruction-files.sh`, kept
  (it enforces the 200-line and tag rules of `meta`). Run once in this task; passed.
