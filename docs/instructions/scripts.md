# Scripts (tag: `scripts`)

Details of the `scripts` tag of [AGENTS.md](../../AGENTS.md) and [instructions.md](../../instructions.md) (added 2026-12-15).
**Read this file in full, every line, before any script operation** (running, writing, changing or deleting a script),
then operate. Skill: `cyl-scripts`. Folder rules for the CI scripts: [scripts/instructions.md](../../scripts/instructions.md).

- Prompt (verbatim): "执行脚本 操作前，必须全文阅读脚本 对应的tag文件。再进行脚本操作。 请在根目录创建脚本文件夹，并在脚本tag中记录脚本作用，你在本项目中使用的脚本文件，应总是保存在该文件夹内，创建脚本文件时应总是先查脚本tag，找有没有已经建好的脚本文件。执行完脚本任务后，需要评估是否有必要删除脚本，如果该脚本有保存起来供以后的任务 比如ci 或者测试使用的场景，保留脚本前一并在文档中标注以后什么场景下如何使用该脚本，如何修改 如何传参数以完成以后的任务。"
- Prompt (English): "Before any script operation, read the script's tag file in full, then operate. Create a scripts folder in the
  root and record each script's purpose in the scripts tag; the script files you use in this project always stay in that
  folder; when creating a script, check the tag first for an existing one. After a script task, assess whether the script
  should be deleted; when it is kept for later tasks such as CI or tests, note in the documents, before keeping it, in which
  later scenario to use it, how to change it and how to pass parameters."

## Rules

1. Every script of this project lives in the root folder `scripts/` (a helper folder inside it is fine, such as
   `scripts/release-ram/`). A throwaway script for one session goes to the session's scratchpad, never into the repository.
2. **Before creating a script**, read this file and search the registry below, then `ls scripts`: extend an existing script
   (a new option or argument) before adding a second one that does nearly the same.
3. **After the task**, decide: delete the script, or keep it. Keep it only when a later task will need it (CI, tests,
   release, parity tables, a repeated check). A kept script gets, in the same commit:
   - a registry row below: purpose, when to use it, how to run it with its parameters, how to change it;
   - a header comment in the script itself (`Usage:` line, what it needs, exit status);
   - `shellcheck` clean for `.sh`; `bash scripts/check-scripts-registry.sh` passes.
4. A script that CI runs is also named in its workflow and in `scripts/local-ci.sh` (`docs/instructions/ci-cd.md`).
5. Scripts that were written statically on a machine that cannot run them say so in their header (`UNVERIFIED`) and in the
   registry row until a machine that can run them has done so.
6. Never put a secret, token or personal path in a script; secrets come from the environment and the script names the variable.
7. The check `bash scripts/check-scripts-registry.sh` fails for a script missing from the registry and for a registry row whose
   script does not exist. Run it before committing any change under `scripts/`.

## Registry

Run every script from the repository root. "Parameters" are the script's own; the header comment of the script is the
authority when it differs.

### Checks (read-only, safe to run any time)

| Script | Purpose | Use it when | Parameters | Change it by |
|:---|:---|:---|:---|:---|
| `check-commit-message.sh` | Checks a commit message: `git cz` subject (3 to 64 characters), English only | Before every commit (skill `cyl-commit`) | `<message file>` | Edit the subject regex or the length limits at the top |
| `check-example-fold.sh` | Example tag lists use the tail fold control with the icon only | After touching an example's tag list | none | Add a pattern to the example list it greps |
| `check-example-taglist.sh` | Example demo menus are glass tag lists with an explicit tail icon, and the React Native example's Podfile builds the flat tab bar | After adding or changing a demo menu or that Podfile | none | Add the new example's folder to its list |
| `check-licenses.sh` | Every published package ships the MIT `LICENSE` in its bundle | After touching a package manifest or bundle (skill `cyl-license`) | none | Add one line per newly published package |
| `check-merge-conflict.sh` | Fails when two commits conflict; the first job of every `pull_request` workflow runs it | CI, or before a push: does the branch merge into its base | `<base> <head>`; exit 0 clean, 1 conflict, 2 could not run | Edit the messages or the `git merge-tree` call; keep the gate job of the five workflows in step |
| `check-maven-gate.sh` | Asks Maven Central whether each renamed artifact answers 200 | Before switching dependencies to the renamed artifactIds | none; exit 0 live, 1 missing, 2 unreachable | Edit its artifact list |
| `check-nonios-pins.sh` | Android, mini program, Flutter and HarmonyOS name one CYLTabBarController commit or tag | After changing a tab bar pin | none (online part needs network) | Edit the pin sources it reads |
| `lint.sh` | Lint of one code language; `.github/workflows/lint.yml` and `local-ci.sh` run it (`lint/README.md`) | After changing code; after a lint fix, to refresh a baseline | `shell\|yaml\|python\|javascript\|swift\|kotlin\|powershell\|arkts [--update-baseline]` | Add a `lint_<name>` function and a `case` arm, the matrix entry and the `local-ci.sh` step |
| `check-podspec-parity.sh` | A podspec and its `Package.swift` do not drift apart | After changing either | none | Add the field pair to compare |
| `check-public-api-comments.sh` | Public API comments are one three-line block in the language's official form | After adding or changing public API | none | Add a language or path pattern |
| `check-screenshot-labels.sh` | Screenshots carry a header and a footer and are described by a document | Before committing images (tag `docs`) | none (staged images) or `BASE HEAD` as CI runs it | Edit the label rules at the top |
| `check-scripts-registry.sh` | Every script is in this registry and every row has its script | Before committing a change under `scripts/`; the `shellcheck` job of `ios.yml` and `scripts/local-ci.sh` run it | none | Edit the exclusion list at the top |
| `public-api-doc-coverage.sh` | Documentation coverage of the public API (macOS, Xcode) | Reporting API documentation gaps | `[built products dir] [package checkouts dir]` (the second after `-clonedSourcePackagesDirPath`) | Edit the symbol filter |
| `test-ci-docs-only.sh` | Tests `ci-docs-only.sh` on a throwaway repository | After changing `ci-docs-only.sh` | none | Add a case (a changed path and its expected answer) |
| `test-min-release-version.sh` | Tests `check-min-release-version.sh` with local podspec files, no network | After changing `check-min-release-version.sh`; `ios.yml` runs it | none | Add a podspec case and its expected exit status |
| `test_wrapper_api_alignment.py` | The Flutter and React Native tables are current and map to existing members | After changing a wrapper or its table | none | Add an assertion |

### CI and local CI

| Script | Purpose | Use it when | Parameters | Change it by |
|:---|:---|:---|:---|:---|
| `local-ci.sh` | Dry run of the GitHub workflows on this machine (its own simulator is slimmed with `simslim` when installed); writes `build/local-ci/summary.md` | With every push (tag `ci-cd`) | `[--quick] [--base <commit>]` | Add a `step` line; a workflow script with no local equivalent goes to `NOT_LOCAL` with the reason |
| `ci-platforms.sh` | The Linux jobs of `platforms.yml` | CI, or one platform locally | `harmonyos\|android\|flutter\|react-native\|miniprogram`; the Android run retries only a Robolectric download error | Add a function and a `case` arm; add the job to `platforms.yml` and `local-ci.sh` |
| `ci-ios-wrappers.sh` | Builds the React Native iOS example and runs the Flutter `RunnerTests` against this checkout, with the BottomSearchBar component | `local-ci.sh` (no workflow runs it), or after a change to the iOS code of a wrapper | `<simulator udid>`; env `CYL_IOS_WORK` (the copy and build output, default `build/ios-wrappers`) | Edit the steps; the package rewrite of `Package.swift` fails loudly when the manifest changes |
| `ci-changes.sh` | The `changes` job: is the change documents only | A workflow's first job | `<workflow file>`; env `GH_TOKEN`, `GITHUB_REPOSITORY`, `HEAD_SHA`, `BEFORE`, `BASE_SHA`, `GITHUB_EVENT_NAME` | Edit the path rules in `ci-docs-only.sh` |
| `ci-docs-only.sh` | Decides whether the change between two commits is documents only | Called by `ci-changes.sh` | `<reference commit> <head commit>` | Edit the document paths; rerun `test-ci-docs-only.sh` |
| `ci-build-core.sh` | Swift Package Manager build of the core (iOS Simulator) | Checking the core builds | none (macOS) | Edit the destination or scheme |
| `ci-build-example.sh` | Builds or analyzes the iOS example | `ios.yml`, or locally on macOS | `[build\|analyze] [extra xcodebuild settings...]` | Edit the default settings |
| `ci-spm.sh` | SPM-only app check with a cold package cache and size report | SPM slimming work (macOS) | none | Edit the report |
| `unit-tests.sh` | iOS unit tests with a pre-resolve retry | `ios.yml`, or locally on macOS | `[simulator name]` | Edit the retry count |
| `resolve-packages.sh` | Resolves the example's packages into `build/SourcePackages`, up to three times | Before an iOS build on macOS | none | Edit the retry count |
| `example-screenshots.sh` | Runs the example on a simulator and takes the screenshots | Screenshot jobs (skill `cyl-simulator-run`: stop the app and simulator afterwards) | `[simulator name]`; env `EXTRA_ROWS` adds demo menu rows | Edit the screen list |
| `ci-publish-screenshots.sh` | Pushes a pull request's CI screenshots add-only to `ChenYilong/ChenYilong`, `CYLSearchViewController/docs/assets/pr-<n>/`, and shows them in one comment of `github-actions[bot]` updated in place (marker `<!-- cyl-example-screenshots -->`); without the secret or on a failed push the comment links the run artifact | `ios.yml`, job "Example screenshots", after `example-screenshots.sh`, and the manual run `gh workflow run ios.yml --ref <branch> -f pr_number=<n> [-f rows="14"]` (also for drafts); only in Actions (it pushes and comments) | `[folder, default build/screenshots]`; env `GITHUB_TOKEN`, `GITHUB_REPOSITORY`, `GITHUB_SHA`, `GITHUB_RUN_ID`, `PR_NUMBER`, `SCREENSHOT_SHA`, secret `SWIFT_MIRROR_TOKEN` | Edit `IMAGE_REPO`, `IMAGE_ROOT`, `MARKER` or `PER_ROW` at the top; keep it bash 3.2 (macOS runner) |
| `latest-cyl-commit.sh` | Prints the newest CYLTabBarController commit on any branch | Before a build that depends on it | `[--podfile]` for other projects | Keep its attribution header |
| `local-run-environment.sh` | Keeps the local run environment comment at the top of `ios.yml` | After a toolchain change | none | Edit the fields it prints |
| `spm-cold-resolve.sh` | Cold SPM resolve with size measurement (`UNVERIFIED`, handoff H1) | macOS SPM measurement | `[output folder]` | Fix after its first real run |
| `measure-cocoapods-size.sh` | Size of the old CocoaPods tree (`UNVERIFIED`, handoff H2) | macOS comparison | `[git ref, default master]` | Fix after its first real run |

### Release and publishing

| Script | Purpose | Use it when | Parameters | Change it by |
|:---|:---|:---|:---|:---|
| `release.sh` | Release by git tag; a dry run unless told to apply | Releasing | `<version> [--apply]` | Edit the tag steps |
| `check-min-release-version.sh` | A release version must be at least the version of CYLTabBarController on its master; stops when it cannot read that version | Called by `release.sh`, `release.yml` and `publish-platforms.sh` before any tag | `<major.minor.patch>`; env `CYL_TABBAR_PODSPEC_FILE` reads a local file instead of the network | Edit the podspec URL or the comparison; rerun `test-min-release-version.sh` |
| `publish-platforms.sh` | Publishes the platform packages of one tag | Releasing non-iOS packages | `<platform> <x.y.z> [--publish]`; platform `mini-program\|android\|react-native\|all\|harmonyos`; no `--publish` is a dry run | Add a platform function |
| `publish-android.sh` | Publishes the Android library to Maven Central | Called by `publish-platforms.sh` | needs the Central Portal credentials in the environment | Edit the artifact coordinates |
| `sync-spm-mirror.sh` | Copies the core of a pushed branch to the `-Swift` mirror | Mirror update (`scripts/spm-mirror-README.md`) | `[<branch>] [--tag <version>]` | Edit the file list |

### Generated tables and data

| Script | Purpose | Use it when | Parameters | Change it by |
|:---|:---|:---|:---|:---|
| `flutter-api-alignment.py` | iOS-to-Flutter API table in `docs/` | After any iOS or Flutter API change | none (rewrites between the generated markers) | Edit its mapping dictionaries |
| `react-native-api-alignment.py` | iOS-to-React-Native table | Same, for React Native | none | Edit its mapping dictionaries |
| `harmonyos-api-alignment.py` | iOS-to-HarmonyOS table | Same, for HarmonyOS | none | Edit its mapping dictionaries |
| `miniprogram-api-alignment.py` | iOS-to-mini-program table | Same, for the mini program | none | Edit its mapping dictionaries |
| `harmonyos-scorecard.py` | HarmonyOS scorecard | After HarmonyOS parity work | none | Edit the demo order or rows |
| `wrapper-reverse-alignment.py` | Reverse tables of the Flutter and React Native tables | After a wrapper change | none | Add a hand entry |
| `wrapper_api_alignment.py` | Shared code of the wrapper tables | Imported only | none | Change with both table scripts in mind |
| `sync-discover-data.py` | Keeps the Discover demo data equal in every example | After editing the iOS data | none | Add another example's copy to its list |
| `codegraph-rebuild.sh` | Full CodeGraph rebuild of the root and every platform folder, one local `.codegraph/` index each | After large changes or a CodeGraph upgrade | `[folder ...]`, default all; needs the `codegraph` CLI | Edit the default folder list |

### Images and screenshots

| Script | Purpose | Use it when | Parameters | Change it by |
|:---|:---|:---|:---|:---|
| `render-search-icons.swift` | Renders `search-icons/*.svg` into the core's bundle as 1x, 2x, 3x PNGs | Changing an icon (skill `cyl-resources`) | `swift scripts/render-search-icons.swift` (macOS) | Add the SVG to `search-icons/` |
| `generate-search-icon-gif.swift` | Draws the 24-frame, 96 x 96 transparent magnifier GIF of the built-in search icon (macOS, AppKit); a one-off generator | Regenerating the GIF icon (skill `cyl-resources`: copy it byte-identical to every core) | `swift scripts/generate-search-icon-gif.swift <output.gif>` | Edit the frame count, size or stroke constants at the top |
| `search-icons/` | The project's own 24 x 24 SVG drawings | Input of the script above | none | Replace an SVG, rerun the script, copy the PNGs to every core |
| `stitch-screenshots.swift` | Stitches screenshots with header and footer (macOS) | Any screenshot for the docs | `[--columns auto\|1\|2\|3] [--screen-height PIXELS] [--gap PIXELS] [--header TEXT] [--footer TEXT] --out OUT.png IN1.png[=caption] ...` | Edit the layout constants |
| `stitch-screenshots.ps1` | The same for Windows | Same, on Windows | `-Columns -ScreenHeight -Gap -Header -Footer -Out IN1.png[=caption] ...` | Keep it equal to the Swift tool |

### Release RAM (free memory before a heavy run)

Run only the ones the session needs, after telling the other sessions; they never touch another session's device
(`docs/instructions/testing.md`).

| Script | Purpose | Use it when | Parameters | Change it by |
|:---|:---|:---|:---|:---|
| `release-ram/stop-apps.sh` | macOS: close apps and background tools that hold RAM | Low memory on a Mac | none | Edit the app list |
| `release-ram/finder-and-display.sh` | macOS: Finder windows, display settings, iTerm2 windows | Same | none | Edit the settings |
| `release-ram/restart-simulators.sh` | macOS: shut down inactive simulators, restart the ones this batch needs | Before a simulator batch | none | Edit the device list |
| `release-ram/stop-emulators.sh` | macOS: close Android and HarmonyOS emulators no session uses | After an emulator run | none | Edit the process names |
| `release-ram/stop-apps.ps1` | Windows: close apps that hold RAM | Low memory on Windows | none | Edit the app list |
| `release-ram/close-explorer-windows.ps1` | Windows: close Explorer windows | Same | none | none usually |
| `release-ram/restart-emulators.ps1` | Windows: restart the emulators | A hung emulator (`docs/instructions/testing.md`) | none | Edit the emulator list |
| `release-ram/set-brightness.ps1` | Windows: set the display brightness | Same | see its header | none usually |

### Other files in `scripts/`

- `instructions.md`: the folder's rules (CI scripts stay non-interactive, shellcheck clean).
- `spm-mirror-README.md`: how `sync-spm-mirror.sh` is used with the mirror repositories.
