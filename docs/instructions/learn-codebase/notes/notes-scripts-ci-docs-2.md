> **UNVERIFIED.** Static reading of commit e2b43c20 on 2026-12-16 by a subagent; nothing was built, run or tested. Claims are the subagent's own and unchecked unless marked "checked in source".

# instruction files, CHANGELOG, docs inventory and skill inventory (area scripts-ci-docs, part 2 of 2)

Part 1 (`notes-scripts-ci-docs-1.md`) covers scripts, workflows and the release flow. Reading caveat for this part: very long verbatim owner prompts (often Chinese) inside the instruction files were displayed truncated to roughly 130 to 300 characters per line; every line was visited, but the tails of those prompt lines were not read. Rules and procedures were read.

## 1. How the instruction files are organized (docs/instructions/meta.md)

- Root files: `AGENTS.md` (199 lines, all read) and `instructions.md` (199, differs from AGENTS.md only in the title and the first paragraph, checked with a diff; both keep the same tags and headings), `CLAUDE.md` (imports `docs/instructions/behavioral.md` then `AGENTS.md`; not in this area's list, read for 20 lines). Rule (meta.md): each root file stays within 200 lines; one visible heading per category with its tag; full text in `docs/instructions/<tag>.md`. New rules go in full into the tag file and as one line in both root files. Both root files are at 199 lines, so there is room for one line.
- `docs/instructions.md` (26 lines) is the documents-folder rule list; `scripts/instructions.md` (22 lines) is the scripts-folder list.
- Tag files in `docs/instructions/` (41 files, line counts): accessibility-i18n 76, animation 26, assets 72, behavioral 98, ci-cd 401, code-style 117, commit-readiness 73, core 189, cyl-tabbar 69, dark-mode 54, dependencies 246, docs-lookup 21, docs 176, example-demos 271, file-scope 58, git 232, harmonyos 63, issue-1317 13, licenses 23, macos 105, memory 20, meta 45, miniprogram 21, project-rules 21, public-api-comments 53, reply-greeting 16, resources 86, search-bar-placement 11, skills 68, task-log 27, testing 71, verification 22, windows 93, workflow 101, xcode-project 44. (Read: every file; see the caveat above for long prompt lines.)
- Several tag files contain the same text twice ("... (instructions.md wording)"), kept on purpose when AGENTS.md and instructions.md worded a section differently ("code wins over the text").

## 2. Rules that matter to a contributor or integrator (from AGENTS.md and the tag files)

Behavior and workflow
- Read `docs/instructions/behavioral.md` in full before any task (think before coding, simplicity first, surgical changes, goal-driven execution). Read `docs/instructions/git.md` in full before any git write operation, `ci-cd.md` in full before any CI/CD operation, `example-demos.md` in full before any example operation (rule 17), `docs/learn-codebase/README.md` in full before learn-codebase. Once per task while the file is unchanged.
- Reply greeting `Hi, <OS>/<folder>:` (reply-greeting.md). File-read scope: only inside the Git project; outside paths need the owner's authorization (file-scope.md; the sole exception is `../ChenYilong/CYLSearchViewController/docs/assets/`). docs-lookup.md: never scan or read in full documents under `docs/` unless the owner names the document or the instructions require it.
- Task log: before any task add a `## TODO (YYYY-MM-DD)` entry (Context, Requirements, Prompt verbatim plus English, Acceptance 100 and 60, Status) to the best `docs/` document (else `docs/task-log.md`, 5447 lines), commit and push it, work, score, mark `DONE (YYYY-MM-DD)`; end replies with `TODO (n points)` lines. Mac sessions take iOS, Win sessions the other platforms (workflow.md).
- Simulator and emulator runs: read testing.md rules first; after a run terminate the app and stop only the device you started, never `simctl shutdown all`.

Git
- Network git over HTTP/1.1 (`git -c http.version=HTTP/1.1`); never a CI skip marker in a commit message; every branch with commits has an open pull request (base: the previously active PR's branch, else `master`); more than two open PRs: ask; on branches other than `master`/`main` commit and push without asking; on `master`/`main` ask first. Commit subject `type(scope): emoji subject`, types `test feat fix chore docs refactor style ci perf release`, 3 to 64 characters, English only, with an author line naming `@ChenYilong` and an email address (not repeated here), two spaces after `By`; `touch .git/hooks/NO_AUTO_SYNC` before a Commitizen commit; the documented `commit-msg` hook overwrites the existing hook and strips every `Co-Authored-By:` line (inspect an existing hook first). Track unfinished items as `TODO` in `docs/`.

Core and examples
- Fix in the core first (code published to a registry); example-layer fixes only after asking and with the reason documented. Core = `Sources/CYLSearchBar` (iOS), `android/merged/cylsearch`, `harmonyos/cylsearch`, the npm/pub packages, the sub-repositories' libraries. One search field everywhere: `CYLSearchBarView` with the navigation field preset, no system search bar, in the core or an example. One search surface: overlay and candidate area never show together. Search bars never cover a view (`testSearchBarsCoverNoView`).
- The same resource images on every platform: iOS bundle first, byte-identical copies elsewhere, never export SF Symbols (resources.md has a hash-compare shell loop).
- Example demos: grouped lists are shown as the ClassifyMenu tag list (fold after 3 rows, tail control icon only, glass style, gradient background with two moving sine waves; fixed colors in example-demos.md rule 13/14). iOS example and CI use SwiftPM by version from the thin `-Swift` mirrors, no Podfile; other platforms fetch only the pinned commit shallow. Mini program: Windows sessions build it; the AppID is never printed or committed.
- Naming: `CYL` prefix for new types; lowerCamelCase members; `cyl_` only in Objective-C selectors of extensions; do not rename shipped APIs. Public API comments: one three-line documentation block in the language's official form (`/**` for Swift, Kotlin, Java, TS, JS; `/*!` for Objective-C); no one-line blocks, no trailing comments; checked by `scripts/check-public-api-comments.sh`.
- Licenses: every published package ships the MIT `LICENSE` (Copyright (c) 2015 ChenYilong) inside its resource bundle; `scripts/check-licenses.sh` enforces nine copies.
- Dark mode, accessibility and localization: check light and dark; screen-reader labels and localization files on every platform; UI tests find controls by accessibility label before ids and coordinates.
- Screenshots and attachments: stored in the image repository `ChenYilong/ChenYilong` under `CYLSearchViewController/docs/assets/`, never in this repository; each image goes through the stitching tool with header and footer; the Markdown line showing it carries platform, device, OS, SDK/IDE, host, commit and date; `scripts/check-screenshot-labels.sh` enforces (CI, on `docs/assets/**` and `**/*.md` changes).
- Dependencies: CYLTabBarController is named by release tag, never by commit (owner, 2026-12-03); sub-repositories (CollectionViewClassifyMenu, CYLTableViewPlaceHolder) are pinned by commit on non-iOS platforms (`android/merged/gradle.properties`, `harmonyos/oh-package.json5`, mini program `package.json`, Flutter example `pubspec.yaml`, checked by `check-nonios-pins.sh`); missing interfaces are added in the sub-repository first. A long dated pin history sits in dependencies.md (current as of 2026-12-13 in that file; the `package` files are the truth).
- CI/CD: while CI runs, run the equivalent checks locally (`bash scripts/local-ci.sh`), compare job by job, watch up to one hour with one background watcher, never poll GitHub in a foreground loop, query CI through the GitHub MCP first (a curl answer with an error is UNKNOWN, never "finished"), post `build/local-ci/summary.md` on the pull request per pushed head, after an all-green local run have the advisor (or the default model) review the PR and reply to every review comment, stop useless CI runs after every commit (ci-cd.md "Stop CI runs ..."), create the `release` environment and add workflow files yourself (the `gh` login has the `workflow` scope), pub.dev first version by hand then automated.
- CHANGELOG discipline: the heading `## X.Y.Z` is the version source for `release.sh` and `release.yml`; the file also has non-version headings (for example "Web view support (unreleased, Android core), on top of `0.1.5`").

## 3. CHANGELOG.md (285 lines; lines 1-150 read in full, 150-285 read with blank lines removed and long lines cut at 200 characters)

Headings (checked in source with grep): `## 0.1.6 (unreleased), compared with 0.1.5` (line 3), `## 0.1.5 (unreleased), compared with 0.1.4` (23), three unversioned "on top of 0.1.5" sections (51, 59, 64), `## 0.1.4` (110), `## 0.1.3 (unreleased)` (118), `## 0.1.2 (2026-12-08)` (144), `## 0.1.1 (2026-12-04)` (153), `## 0.1.0 (2026-12-03; pull request 11 ...)` (170). Local tags 0.1.0 to 0.1.5 exist, so the "(unreleased)" labels on 0.1.3 and 0.1.5 are stale (lead). Content highlights: 0.1.5 behaviour change (iOS `CYLSearchBarView` embeds itself in the navigation bar by default, `embedsInNavigationBar = true`, later also Android, Flutter, React Native); 0.1.3 package renames (Maven `io.github.chenyilong:cyl-search-view-controller`, pub `cyl_search_view_controller`, npm `cyl-search-view-controller-miniprogram`, ohpm `cyl-search-view-controller`; the old `cylsearch` 0.1.2 stays on Central without relocation); 0.1.6: page-load progress icon API (`searchIconLoadProgress`, `bindLoadState`, `CYLSearchIconEngines`) on every platform, error page with Retry. The 0.1.0 section documents the move from the Objective-C `master` to the Swift core.

## 4. docs/ inventory (names and first headings; contents not read except as noted)

Counts: 6 `.patch` files (docs/archive/20261201 three, docs/todo/20261204 two, docs/todo/20261206 one), no images tracked under `docs/` (0 files with an image extension; screenshots live in the image repository), `docs/learn-codebase/` 56 tracked files (this run's target; not listed here). Markdown files outside `docs/instructions/`, `docs/skills/` and `docs/learn-codebase/` (line count, first heading):

- docs/CI-CD.md 303, "CI/CD"; docs/Release.md 117, "Release of CYLSearchViewController" (read the last 40 lines only); docs/Publishing-Platforms.md 191, "Publishing the other platforms"; docs/Release-RAM.md 381, "Release RAM"; docs/Swift-Package-Manager.md 806, "Swift Package Manager support of the iOS core"; docs/licenses.md 94, "Licenses in every published package"; docs/sub-repositories.md 304, "Sub-repositories".
- API tables (generated blocks between HTML markers): docs/android-api-alignment.md 650, docs/ios-api-alignment.md 1351, docs/flutter-api-alignment.md 635, docs/flutter-reverse-api-alignment.md 518, docs/react-native-api-alignment.md 633, docs/react-native-reverse-api-alignment.md 475, docs/harmonyos-api-alignment.md 627, docs/harmonyos-cross-platform.md 892 (scorecard), docs/miniprogram-api-alignment.md 858. Hand edits inside the markers are overwritten by `scripts/*-api-alignment.py`; the `API alignment` workflow fails when committed tables differ from regenerated ones.
- Design and feature documents: docs/search-bar-view.md 280 "CYLSearchBarView"; docs/search-core-merge.md 272 "Search Core Merge (CYLSearchBar)"; docs/search-api-comparison.md 344; docs/qmui-search-controller.md 1665 "QMUISearchBar and QMUISearchController in CYLSearchBar (Swift)"; docs/swift-coding-standard.md 97; docs/swift-migration.md 183; docs/no-system-searchbar.md 51; docs/tag-view-suggestions.md 537; docs/animated-icon-component.md 687; docs/svga-tab-icons.md 6; docs/web-view-support.md 429; docs/url-field-search-and-clipboard.md 74; docs/back-forward-styles.md 28; docs/cancel-button-style.md 36; docs/CYLTabBarController-Integration.md 1152; docs/android-and-cross-platform.md 713; docs/android-upstream-issues.md 202 (open issues of translated Android projects).
- Tracking and history: docs/task-log.md 5447 "Task Log"; docs/core-todo.md 322 "Core TODO"; docs/commit-readiness-2026-11-09.md 22; docs/merge-readiness-feat-harmonyos-parity.md 340; docs/screenshot-index.md 18 "Screenshots without a caption elsewhere"; docs/instructions.md 26; docs/todo/20261104/Next-Unify-Pins-Fix-Tab-Tint-And-Dark-Bar-Verify-RN-MiniProgram.md 447; docs/todo/20261129/Mac-Flutter-RN-iOS-Bridge-Gaps.md 163; docs/todo/20261201/Next-Green-CI-Release-0.1.1-NonIOS-Pins-By-Tag-Publish-Decision.md 470; docs/todo/20261204/SPM-Static-Handoff.md 90; docs/todo/20261205/Tab-Bar-Request.md 55.
- docs/skills/cyl-search-integration/SKILL.md (144 lines, the third-party integration guide; see section 5).

## 5. Skill inventory

`.claude/skills` is a symlink to `../.agents/skills` (checked: `ls -la .claude`). Skill folders each hold a single `SKILL.md` (one file per skill, checked with `find`). Plugin `.claude-plugin/plugin.json` ("cylsearchviewcontroller-skills", version 0.1.0) exposes exactly three: `docs/skills/cyl-search-integration`, `.agents/skills/cyl-api-map`, `.agents/skills/cyl-accessibility-i18n`; `.claude-plugin/marketplace.json` also exists (not read). `.agents/skills.json` pins the third-party skills (not read).

Non-third-party skills (name, SKILL.md lines, description as written in front matter, shortened):

| Skill | Lines | Description (shortened) |
|:---|---:|:---|
| cyl-accessibility-i18n | 81 | Screen readers and localization across the project's code (HarmonyOS in detail); UI automation finds controls by accessibility labels and localized text first. Plugin-exposed. |
| cyl-api-map | 105 | Find the public CYLTableViewPlaceHolder and CYLTabBarController APIs used by the search example. Plugin-exposed. (Its table in the mirror README says it finds the core's public API, while the front matter says placeholder and tab bar APIs: lead.) |
| cyl-api-parity | 34 | Compare two platforms' APIs: parity table, score (no TODO = 100), loop of matching and implementing core first. |
| cyl-ci-wait | 77 | Every time a task waits for CI: run equivalent checks locally, watch up to one hour, keep fixing; local dry run, PR comment, review steps. |
| cyl-commit | 86 | Write and check every commit message: git cz style, English only, author line, steps before committing. |
| cyl-dark-mode | 17 | Anything drawn in light and dark; placeholder art, animation or icon invisible or not tinted in dark mode. |
| cyl-docs | 135 | Document public integration and reproducible steps for CYLSearchViewController (editing README.md or docs/). |
| cyl-example-taglist | 27 | Demo needing a grouped list: show it as ClassifyMenu's tag list (sections, adaptive width, 3-row fold with tail control). |
| cyl-fix-in-core | 75 | Where to fix an issue: in the core first; the example layer only as last resort after asking. |
| cyl-harmonyos-setup | 181 | DevEco Studio and HarmonyOS emulator preparation (SDK paths, virtualization, Huawei ID, region CN in `country.region.xml`, arm64-only libraries on x86_64). |
| cyl-license | 45 | MIT LICENSE in every package published to a registry, inside its bundle; manifest field; the check. |
| cyl-naming | 45 | When `CYL` / `cyl_` prefixes are required and when SonarCloud rules win. |
| cyl-new-project | 102 | Create or extend an "Objective-C example" using CYLTableViewPlaceHolder and CYLTabBarController (description is Objective-C era). |
| cyl-plus-button | 122 | Rules and limits of the CYLTabBarController plus button in this example. |
| cyl-resources | 19 | Adding or comparing images and resource files of a core: iOS first, byte-identical copies, provenance, check. |
| cyl-search-field | 36 | Any search or text field: `CYLSearchBarView` with the navigation field preset, never a system search bar. |
| cyl-simulator-run | 32 | Running a simulator or emulator: read the rules first, stop app and simulator when the run ends. |
| cyl-spm-example | 26 | Changing dependencies, the iOS example project, ios.yml or README install steps: SwiftPM by version, never CocoaPods. NOT listed in the AGENTS.md skill table or in docs/instructions/skills.md (checked in source: 23 `cyl-*` folders, 22 table rows). |
| cyl-sub-repositories | 48 | Integrate a sibling project (CollectionViewClassifyMenu, CYLTableViewPlaceHolder) as sub-repository: commit pin, core option, example, every platform. |
| cyl-tabbar-integration | 187 | Integrate CYLTabBarController into the example: configuration file plus plus-button child controller; description still says "depending on the latest CYLTabBarController commit". |
| cyl-task-start | 61 | Start, score and finish any task: other sessions, TODO and branch at top, docs entry with acceptance, scoring. |
| cyl-verify | 206 | "Install, build, analyze, and test the search sample and its local CocoaPods dependency"; body still starts with `pod install` (line 10) and carries 2026-12-04 notes at lines 204 and 206 saying the Podfile steps no longer apply. |
| cyl-xcode-compat | 78 | Xcode project format, deployment target, CocoaPods workspace and simulator compatibility; note at line 78 says SwiftPM replaced the Podfile. |
| cyl-search-integration (docs/skills) | 144 | iOS app (Swift, UIKit, iOS 15+) integrating CYLSearchViewController with CYLTabBarController by Swift Package Manager; the third-party guide, the one in the plugin. |

Third-party skills not read (pinned in `.agents/skills.json`): swift-api-design-guidelines (7 files), swift-architecture (4), swift-concurrency (10), swift-language (5), swift-testing (5), uikit (31), uikit-layouting (2).

## 6. Drift between documents and code (all checked in source unless noted)

1. docs/instructions/docs.md "Screenshots of builds and CI/CD" ("Where they go") still says every screenshot is committed to this repository under `docs/assets/`; assets.md (2026-12-02) and `check-screenshot-labels.sh` rule 0 forbid adding images there. `docs/instructions.md` (26 lines) repeats the old rule ("live in `assets/` next to the document").
2. verification.md, testing.md ("Verification"), skills `cyl-verify`/`cyl-xcode-compat` descriptions, macos.md "Xcode and dependencies", xcode-project.md: CocoaPods-era steps (`pod install`, Podfile hook, project format 46) while AGENTS.md macOS section says the iOS example is format 60 with Swift packages and no Podfile.
3. dependencies.md and cyl-tabbar.md still contain "Depend on the latest commit through CocoaPods" instructions; later sections say the tab bar is named by release tag (owner, 2026-12-03) and the iOS example uses SwiftPM mirrors.
4. issue-1317.md (13 lines) still mentions `CYLRefreshNormalHeader`; macos.md "Issue #1317" says the example uses the core's refresh API (`CYLSearchView.setRefreshHandler(_:for:)`).
5. search-bar-placement.md names `CYLViewsCoveredByView`; macos.md names `viewsCoveredByView` (Objective-C vs Swift spelling; unverified which exists).
6. Variable names: AGENTS.md CI line refers to `PUB_DEV_ENABLED`; workflows use it; `MAVEN_CENTRAL_ENABLED` and `MACOS_RUNNER` exist only in the workflows and ci-cd.md.
7. The `AGENTS.md` skill table has no `cyl-spm-example`; `.claude-plugin` requires a manual path addition for any integrator skill (skills.md "Integrator skills and the Claude plugin").
8. CHANGELOG "(unreleased)" labels on tagged versions 0.1.3 and 0.1.5 (see section 3).

## 7. Open leads for this part

- The first release after commit `e2b43c20` is the first that ships `.claude-plugin` and skills to the mirror; its real sync, `claude plugin marketplace add ...#<tag>` and install are unverified (docs/Release.md).
- `docs/learn-codebase/README.md` sections 8 to 10 define the skill-to-mirror flow; not read by this reader.
- Public email in the commit author line: AGENTS.md, git.md, commit-readiness.md and `cyl-commit`/`cyl-docs` skills contain a real email address; it is a public handle choice of the owner, not copied here.
- The instruction files assume a multi-session vault setup (`ListAgents`, `SendMessage`, vault hooks `file_scope.py`, `instructions_hook.py`, `NO_AUTO_SYNC`) that is outside the repository; an external contributor cannot follow those rules literally.
