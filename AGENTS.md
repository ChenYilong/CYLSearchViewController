# Agent Instructions

This repository is the CYLSearchViewController search library (iOS Swift core, ports to Android, HarmonyOS, the
WeChat mini program, Flutter and React Native) and its examples, with the Issue #1317 reproduction. Read
`instructions.md` and the applicable skill in `.agents/skills/` before making changes.

The content is grouped by tag. Every category below has a short summary; its full text is in
`docs/instructions/<tag>.md`: read that file whenever the task touches the tag (tag: `meta`).

## Behavioral guidelines: read in full first (tag: `behavioral`)

- **You must read this file in full, every line, before any task:**
  [docs/instructions/behavioral.md](docs/instructions/behavioral.md). Its rules (think before coding, simplicity first,
  surgical changes, goal-driven execution) apply to every task, together with the rest of this file.
- **Before you run any simulator or emulator, read the simulator run rules** ([docs/instructions/testing.md](docs/instructions/testing.md), "Simulator and emulator runs", or the skill `cyl-simulator-run`): after a test or screenshot run, terminate the app and stop the simulator process at once; never leave the app running or the simulator booted.

## Skills (tag: `skills`)

`.agents/skills` holds the skills (`.claude/skills` points there). A new integrator-facing skill is also added to `.claude-plugin/plugin.json` (not exposed otherwise). Details: [docs/instructions/skills.md](docs/instructions/skills.md).

| Skill | Use it when |
|:---|:---|
| `cyl-tabbar-integration` | Adding or changing a `CYLTabBarController` in the example (configuration file, plus child view controller, latest commit) |
| `cyl-plus-button` | Writing or changing the plus button: configuration keys, title alignment, Liquid Glass limits |
| `cyl-new-project` | Creating or extending an example project |
| `cyl-api-map` | Finding the public API of `CYLTableViewPlaceHolder` and `CYLTabBarController` |
| `cyl-xcode-compat` | Touching the `.xcodeproj`, Podfile or deployment targets |
| `cyl-sub-repositories` | Adding or updating a sibling project as a sub-repository (CollectionViewClassifyMenu, CYLTableViewPlaceHolder): commit pin, core option, example, every platform |
| `cyl-license` | Any package published to a registry (CocoaPods, Maven/Gradle, npm, pub, ohpm): the MIT `LICENSE` inside its resource bundle, the manifest field, the check |
| `cyl-task-start` | Starting, scoring and finishing any task: check other sessions, `TODO` and branch at the top, the `docs/` entry with acceptance criteria, scoring until it passes, missing points as `TODO`s at the end; restarting a hung emulator |
| `cyl-docs` | Editing `README.md` or `docs/` |
| `cyl-verify` | Building, testing, running the simulator; real pointer input for scrolling and drag gestures |
| `cyl-ci-wait` | Waiting for a CI result (pushed commit, pull request check, workflow run): run the equivalent jobs locally meanwhile, compare, fix |
| `cyl-simulator-run` | Before running a simulator or emulator: the run rules; after the test or screenshot run, terminate the app and stop the simulator process at once, boot again when needed |
| `cyl-api-parity` | Comparing two platforms' APIs: the parity table (source API, description, target counterpart, `TODO` by default), its score, and the loop to 100 |
| `cyl-example-taglist` | A demo or example needs a table-view-like grouped list: show it as ClassifyMenu's tag list (sections, adaptive width, wrapping titles, 3-row fold whose control is the tail tag, icon only, long-press subtitle bubble) |
| `cyl-search-field` | Any search or text field in the core or an example, on any platform: `CYLSearchBarView` with the navigation field preset, never a system search bar |
| `cyl-resources` | Adding, changing, copying or comparing a core's images, icons or other resource files: iOS first, identical copies in every core, provenance, the check |
| `cyl-dark-mode` | Anything drawn in light and dark: placeholder art, icons, colors; art that is invisible or not tinted in dark mode |
| `cyl-fix-in-core` | Fixing any issue or bug: in the core (code published to a package registry) first; example-layer fixes only after asking, with the reason documented; the content below the search bar and its scrolling belong to the core |
| `cyl-naming` | Adding or renaming any type, function, member, constant or component: when `CYL` / `cyl_` is required, and the SonarCloud naming rules |
| `cyl-commit` | Writing any commit message: `git cz` style, English only, the author line, the checks before committing |
| `cyl-accessibility-i18n` | Screen readers and localization in any code; writing UI tests that find controls by their labels |
| `cyl-harmonyos-setup` | Preparing DevEco Studio and the HarmonyOS emulator: SDK paths, virtualization, Huawei ID, region `CN` in `country.region.xml` |
| `cyl-scripts` | Running, creating, keeping or deleting any script: read the scripts tag first, look in its registry, `scripts/` is the only folder, document a kept script |
| `swift-api-design-guidelines`, `swift-language`, `swift-concurrency`, `swift-testing`, `swift-architecture`, `uikit`, `uikit-layouting` | Writing or translating Swift, and UIKit views, controllers and layout (third-party, pinned in `.agents/skills.json`) |

## How these files are organized (tag: `meta`)

- Instruction files stay within 200 lines; one always-visible heading per category with its tag; full text in
  `docs/instructions/<tag>.md`, read when the task touches the tag. New rules: full text in the tag file, one line here. Details: [docs/instructions/meta.md](docs/instructions/meta.md).

## Task workflow (scenario: every task) (tag: `workflow`)

- Before a task: `git pull`, read what changed in the rules since the session began, check the other sessions
  (`ListAgents`) and keep out of their files; Mac sessions take iOS, Win sessions the other platforms.
- First reply lines: `TODO (branch <branch>): <task>`. Write the task into `docs/` (the feature's document, else
  `docs/task-log.md`) as `## TODO (YYYY-MM-DD)` with Context, Requirements, Prompt (verbatim + English), Acceptance
  (100 and 60) and Status; commit and push it before the work.
- Score after each milestone; below 60 keep working; mark `DONE (YYYY-MM-DD)` with evidence; end the final reply with
  `TODO (n points): …` lines for every missing point. Skill: `cyl-task-start`.
- Details: [docs/instructions/workflow.md](docs/instructions/workflow.md) (Task log before every task; Sessions by platform: Mac for iOS, Win for the other platforms).

## Git, commits and pull requests (tag: `git`)

- **Before any git operation, read [docs/instructions/git.md](docs/instructions/git.md) in full** (every line; again
  when it changed); then run it. Read-only commands (`status`, `log`, `diff`) excepted. Network git commands run over HTTP/1.1, which has priority over HTTP/2 (`git -c http.version=HTTP/1.1 …`; tags `git` and `ci-cd`).
- Every branch with commits has an open pull request (base: the previously active PR's branch, else `master`); more
  than two open PRs: ask first. On a branch other than `master` / `main`, commit and push without asking. Never put a CI skip marker in a commit.
- Messages: `git cz` style `<type>(<scope>): <emoji> <subject>`, 3 to 64 characters, English only, the author line
  `By  @ChenYilong <luohanchenyilong@163.com>`; check with `scripts/check-commit-message.sh`; `touch
  .git/hooks/NO_AUTO_SYNC` first. Track unfinished items as `TODO` in `docs/`. Skill: `cyl-commit`.
- Details: [docs/instructions/git.md](docs/instructions/git.md) (Commit readiness; Commitizen commits; Committing on branches; Pull requests for new branches).

## Core architecture and fix-in-core (tag: `core`)

- The search core is `CYLSearchBar` (iOS `Sources/CYLSearchBar`; the same classes on every platform). The core is all
  code published to a registry; fix every bug there first, the example layer last and only after asking.
- The core creates and owns the content page below the search bar and its scrolling (no example lookup of it).
- Focus alone changes nothing below the search bar. Examples adapt to the Swift core. Skill: `cyl-fix-in-core`.
- One search field everywhere: `CYLSearchBarView` with the navigation field preset on every platform; no system search
  bar in the core or an example (`docs/instructions/core.md`, "One search field"). Skill: `cyl-search-field`.
- Only one of the overlay (scrim) and the candidate area (results, suggestions, placeholder) shows ("One search surface").
- Details: [docs/instructions/core.md](docs/instructions/core.md) (Fix issues in the core first; The core owns the content below the search bar and its scrolling; Project rules; Swift core: examples adapt to the core; Core behavior: focus alone changes nothing below the search bar; Search core).

## Resource files (tag: `resources`)

- The same resource images on every platform: the iOS core bundle first, byte-identical copies in every other core; no own drawing, Material icon or system symbol in their place; never export SF Symbols. New core images live in folder bundles. Check and details: [docs/instructions/resources.md](docs/instructions/resources.md). Skill: `cyl-resources`.

## Dark mode (tag: `dark-mode`)

- Check every core screen and its art in light and dark. One-color art relies on `CYLAnimatedItemView`'s automatic tint; art it treats as multi-color is fixed in the file by its owner, never overridden in the core. The default color is the component's own `UIColor.label`; add no app tint default. Details: [docs/instructions/dark-mode.md](docs/instructions/dark-mode.md). Skill: `cyl-dark-mode`.

## Sub-repositories and CYLTabBarController (tag: `dependencies`)

- CYLTabBarController is integrated by default (configuration file, plus button with a plus child view controller,
  raised plus button) and named by release tag, never by commit (owner, 2026-12-03; see docs/instructions/cyl-tabbar.md).
- Sub-repositories (CollectionViewClassifyMenu, CYLTableViewPlaceHolder): pinned by commit on every platform; missing
  interfaces are added there first, then pinned. Skills: `cyl-tabbar-integration`, `cyl-plus-button`,
  `cyl-sub-repositories`.
- Details: [docs/instructions/dependencies.md](docs/instructions/dependencies.md) (CYLTabBarController; Sub-repositories (CollectionViewClassifyMenu, CYLTableViewPlaceHolder); sub-dependencies come from the `-Swift` mirrors, other platforms fetch only the pinned commit).

## Example demos (tag: `example-demos`)

- A grouped, table-view-like list in a demo or example is shown as CollectionViewClassifyMenu's tag list: tag = main title and icon, sections with a titled header, adaptive width, wrapping titles, fold after 3 rows, the fold control is the tail control (the last tag, chevron icon only, no text), tap = cell tap, long press = subtitle bubble, Liquid Glass background over a gradient page (list background clear, rule 7). Missing capability: add it to the core first. Skill: `cyl-example-taglist`. The iOS example, CI and README use Swift Package Manager, never CocoaPods (same file, "The iOS example and CI use SwiftPM"). Target names: no target of an example project has the name of a target in a Swift package it depends on (name the app target `<Name>-App`). Xcode 26.6 gave both one intermediates folder and failed with `Multiple commands produce`; Xcode 27.2 did not, so a green local build does not clear it. Check after adding or renaming a target or a package.
- Liquid Glass first (rules 11-13): tag lists and the CYLTabBarController tab bar prefer Liquid Glass, one example switch makes both flat, and the pages behind the tab bar use a moving wave gradient, pale in light mode and deep in dark mode (rules 13, 14).
- Discover demo entry: tap the first-level search bar; it is a push (back button in, bar narrower, the core's layout), and swipe back or the back button returns.
- WeChat mini program (rules 15, 16): Windows sessions complete its development, and macOS sessions forward that work to them. Use the AppID in the Windows host file named in rule 16; never print or commit it.
- Details: [docs/instructions/example-demos.md](docs/instructions/example-demos.md) (read it IN FULL before any example operation; examples take the `-Swift` mirrors; Grouped demo lists use the tag list; Discover demo).

## Animated components (tag: `animation`)

- Bugs of the animated components: record, screenshot, then fix in CYLTabBarController (never in the example). Animation example pages offer Play all, a speed slider and a loop switch. Details: [docs/instructions/animation.md](docs/instructions/animation.md) (Bugs of the animated components: record, screenshot, fix in CYLTabBarController; Animation examples: playback controls).

## Testing and verification (tag: `testing`)

- Build, test and launch before claiming a fix; CI is `.github/workflows/ios.yml`; scripts pass `shellcheck`, workflows
  `actionlint`. Test scrolling and drags with real pointer input.
- A hung or unbooted emulator is restarted from the command line without asking (tell the other sessions first). Skill: `cyl-verify`.
- After a simulator or emulator run, terminate the app and stop only the device you started; boot it again when needed. Skill: `cyl-simulator-run`.
- Details: [docs/instructions/testing.md](docs/instructions/testing.md) (Verification; Emulators and simulators: restart when hung).

## Scripts (tag: `scripts`)

- **Before any script operation, read [docs/instructions/scripts.md](docs/instructions/scripts.md) in full.** All scripts live in the root `scripts/` folder; check the tag's registry before creating one; after the task decide whether to delete it, and document a kept one (when, how, how to change it, parameters). Skill: `cyl-scripts`.

## CI/CD: never idle while CI runs (tag: `ci-cd`)

- Every time a task waits for a CI result, run the equivalent checks on this machine at the same time, compare job by job, watch the run for up to one hour (one background watcher) and keep fixing CI errors, and report both results; never poll GitHub in a foreground loop; query CI through the GitHub MCP first (curl is rate limited: an error answer is UNKNOWN, never "finished"). A push or pull request that changes only documents skips the jobs at job level (job `changes`, `scripts/ci-changes.sh`; never a skip marker, never cancel a documents-only run): nothing to watch. Pull git over HTTP/1.1, not HTTP/2 (large repositories). A release version must be at least CYLTabBarController master's podspec version (`scripts/check-min-release-version.sh`, in `release.sh` and `publish-platforms.sh`). Skill: `cyl-ci-wait`. Details: [docs/instructions/ci-cd.md](docs/instructions/ci-cd.md). A documents-only change that runs the full CI: use the checklist "documents-only gating defects" in docs/instructions/ci-cd.md. After every commit and push, stop or report useless CI runs of open pull requests (docs/instructions/ci-cd.md, "Stop CI runs"). SonarCloud (automatic analysis, `.sonarcloud.properties`): fix new findings of the pull request. Read docs/instructions/ci-cd.md in full before any CI/CD operation; create the `release` environment and add workflow files to `master` yourself (the `gh` login has the `workflow` scope); pub.dev: first version by hand, then automated publishing (`release.yml` job `pub-dev` when the variable `PUB_DEV_ENABLED` is `true`; no required environment); report local CI before GitHub CI (Item | State table). Dry run `bash scripts/local-ci.sh` with every push for CI, fix until green before GitHub reports, post `build/local-ci/summary.md` on the pull request; when GitHub fails, find why local missed it and align the YAML and `local-ci.sh` (ci-cd.md, 2026-12-10). After an all-green local run: advisor review (default model without one) posted on the pull request, then fix, rerun, reply to every comment.

## Documentation, screenshots and parity tables (tag: `docs`)

- Every screenshot goes through the stitching tool with a header and a footer, is stored in the image repository (tag `assets`), is shown by a
  document whose line names platform, device, OS, SDK/IDE, host, commits and date; `sh scripts/check-screenshot-labels.sh`.
- Parity tables: source API, description, target counterpart (`TODO` by default); score until 100. Projects we
  translate: their open PRs and an open-issues table. Skills: `cyl-docs`, `cyl-api-parity`.
- Details: [docs/instructions/docs.md](docs/instructions/docs.md) (API parity tables; Screenshots of builds and CI/CD; Open pull requests and issues of projects we translate).

## Attachments and images (tag: `assets`)

- Attachments (screenshots, images) live in the image repository https://github.com/ChenYilong/ChenYilong, folder `CYLSearchViewController/docs/assets/` (browse: https://github.com/ChenYilong/ChenYilong/tree/master/CYLSearchViewController/docs/assets), never in this repository.
- To read, download or load an attachment, use in this order: the local path `../ChenYilong/CYLSearchViewController/docs/assets/` (the clone sits beside this project); if the file is missing, `git pull` in `../ChenYilong` and look again; only then the network resource https://github.com/ChenYilong/ChenYilong/blob/master/CYLSearchViewController/docs/assets/<name>. Details: [docs/instructions/assets.md](docs/instructions/assets.md).

## macOS-only: iOS, Xcode, CocoaPods (tag: `macos`)

- iOS 15.0 everywhere. The iOS example project is format 60 with Swift packages, no Podfile (2026-12-04); format 46, the Podfile header and `post_install` apply to CocoaPods projects only; never commit `Pods/`.
- Search bars never cover a view (`testSearchBarsCoverNoView`). Issue #1317: the core's refresh API with
  `hidesSearchBarWhenScrolling = NO`. On macOS run scripts with bash, not zsh. Skill: `cyl-xcode-compat`.
- Details: [docs/instructions/macos.md](docs/instructions/macos.md) (Xcode project; Search bar placement; Issue #1317; Running scripts: prefer bash; Xcode and dependencies; Issue #1317 reproduction).

## Windows-only: HarmonyOS emulator host (tag: `windows`)

- HarmonyOS builds run from an ASCII mirror (`C:\cylbuild\harmonyos`); DevEco Studio 6.0.1, region `CN`, no signing.
- The x86_64 emulator gets the `entry@emulator` target and `-p buildMode=emulatorTest` (no arm64-only Rive and PAG
  libraries); owner of the plan: CYLTabBarController's `cylanimateditem`. Skill: `cyl-harmonyos-setup`.
- Details: [docs/instructions/windows.md](docs/instructions/windows.md) (HarmonyOS: IDE preparation and emulator prerequisites; HarmonyOS: HAPs for the x86_64 emulator leave out the arm64-only Rive and PAG libraries).

## HarmonyOS (tag: `harmonyos`)

- API and example 1:1 with iOS, internals ported from the Android Kotlin sources; HarmonyOS 6.0.1 (API 21), ArkUI V2.
- Rive and PAG tests that need arm64: plan 1 (x86_64 builds in `cylanimateditem`, debug guard until the user approves removing it), else plan 2 (the macOS session). Skill: `cyl-harmonyos-setup`.
- Details: [docs/instructions/harmonyos.md](docs/instructions/harmonyos.md) (HarmonyOS: API and example 1:1 with iOS, internals from the Android Kotlin sources; HarmonyOS: Rive and PAG tests that need arm64, two plans).

## WeChat mini program (tag: `miniprogram`)

- The example is a 1:1 copy of the iOS example (texts, data and images imported from the iOS bundles); the core components take what the example needs. Use `wechatide-skill` for every build, run, automation and screenshot.
- Details: [docs/instructions/miniprogram.md](docs/instructions/miniprogram.md) (Mini program example: a 1:1 copy of the iOS example).

## Accessibility and localization (tag: `accessibility-i18n`)

- All code supports screen readers and is localized from localization files; fix a gap first. UI tests find controls by accessibility label or localized text before ids and coordinates. Skill: `cyl-accessibility-i18n`.
- Details: [docs/instructions/accessibility-i18n.md](docs/instructions/accessibility-i18n.md) (HarmonyOS: screen readers and localization; Accessibility, localization and UI automation by label; Accessibility and localization on every platform; UI tests locate controls through them).

## Licenses in published packages (tag: `licenses`)

- Every published package ships the MIT `LICENSE` (Copyright (c) 2015 ChenYilong) inside its resource bundle; check with `bash scripts/check-licenses.sh`. Skill: `cyl-license`.
- Details: [docs/instructions/licenses.md](docs/instructions/licenses.md) (Licenses in published packages).

## Code style: naming, Swift, API comments (tag: `code-style`)

- `CYL` prefix for new types, `+CYL` / `cyl_` for categories; do not rename existing APIs. Swift follows `docs/swift-coding-standard.md`. Public API comments are one three-line documentation block in the language's official form (`/*!` Objective-C, `/**` Swift, Kotlin, Java, TS, JS); `scripts/check-public-api-comments.sh`.
- Details: [docs/instructions/code-style.md](docs/instructions/code-style.md) (Swift; Comments on public API; Naming).

## Memory: read before learn-codebase (tag: `memory`)

- **Before running claude-mem's learn-codebase, or exporting or committing its output, read [docs/learn-codebase/README.md](docs/learn-codebase/README.md) in full.**
- Notes live in one stable set, `docs/learn-codebase/notes/`, updated in place with no dates in names; every request names `OUTPUT_DIR` and `SKILLS_DIR` and a mode (weekly, or release <tag>). Skills are updated while reading and reach the mirror and the Claude plugin (guide sections 8 to 10). The repository is public: remove private information and mark unverified claims first.
- Details: [docs/instructions/memory.md](docs/instructions/memory.md).

## Finding the document a prompt refers to (tag: `docs-lookup`)

- When a prompt mentions a related document without naming it, find it in memory and the conversation context first (prefer the file mentioned most often and most recently); if still unclear, create a new document instead of searching for one. Never scan the contents of every file under `docs/`, and never read a document under `docs/` in full unless the owner explicitly names that document and asks for a full read, or authorizes it. Details: [docs-lookup](docs/instructions/docs-lookup.md).

## Reply greeting (tag: `reply-greeting`)

- Start every reply with `Hi, <OS>/<folder>:`, then answer. `<OS>` is the session's operating system; `<folder>` is the folder name of the Git project being worked in, not the folder the agent was launched in. Example: launched in `chenyilong`, then `cd` into the Git project `CYLTabBarController`: start with `Hi, macOS/CYLTabBarController:`. Details: [reply-greeting](docs/instructions/reply-greeting.md).

## File read scope (tag: `file-scope`)

- By default, read only files inside the Git project named in the reply greeting (`Hi, <OS>/<folder>:`, tag `reply-greeting`). Never read, search or scan files outside that project without the owner's authorization: ask first, naming the path and the reason.
- This covers every way of reading, including searches, scripts and subagents, and also applies when another rule points outside the project, except the image-repository path of tag `assets` (the owner authorized it on 2026-12-02). Enforced by the vault `PreToolUse` hook `file_scope.py`, partly: see the full rule for what it does not catch. Details: [file-scope](docs/instructions/file-scope.md).
