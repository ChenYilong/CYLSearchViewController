# Learn-codebase changes (append-only; newest entry last)

## 2026-12-16 — full pass at `e2b43c20`

- **Mode:** full pass, first run on the stable layout. OUTPUT_DIR `docs/learn-codebase/notes/`, SKILLS_DIR `.agents/skills/`.
- **Areas re-read:** all (see `report.md` for coverage and gaps: Android and Mini Program are partial reads).
- **Notes written:** `report.md`, `notes-ios-bar-1.md`, `notes-ios-search-1.md`, `notes-android-1.md`, `notes-harmony-1.md`, `notes-miniprogram-1.md`, `notes-flutter-1.md`, `notes-react-native-1.md`, `notes-ios-example-1.md`, `notes-tests-1.md`, `notes-scripts-ci-docs-1.md`, `notes-scripts-ci-docs-2.md`.
- **Privacy scan:** `scan_notes.py` from README section 5: 18 hits, all reviewed: public GitHub handle `ChenYilong` in repository URLs (16) and image file names such as `plus-button@2x.png` that look like email addresses (2). No home path, temp path, token or personal email. A scan is not a review; samples were also read.

### Skills updated (each edit checked against the code or manifest named; nothing built or run)

| Skill file | Change | How checked |
| --- | --- | --- |
| `.agents/skills/cyl-api-map/SKILL.md` | "three files, four public classes" replaced by 19 Swift files; added rows for presets/appearance, navigation-bar embedding and back rules, page load state, progress HUD, error page, search icon engines; stamped with the commit | every symbol grepped in `Sources/CYLSearchBar`; file count by `wc -l`; the `CYLSearchView` and `CYLSearchResources` symbols were found by grep only |
| `docs/skills/cyl-search-integration/SKILL.md` | newest mirror tags (0.1.5, PlaceHolder 2.0.4, Dealloc 1.5.2); manifest facts (iOS 15, tools 6.1, Swift 5 mode, dependency floors, `sqlite3`); `CYLSearchTagListStyle` is a helper, not called by `CYLSearchView`; corrected empty-state conditions; podspec wording | `Package.swift`, podspec, `Sources/CYLSearchBar`, `git ls-remote --tags` |
| `.agents/skills/cyl-spm-example/SKILL.md` | real project structure (local package references, traits, remote floors) and the `Package.resolved` path | `CYLSearchExample.xcodeproj/project.pbxproj`; steps 4 and 6 (Flutter, React Native) not verified |
| `.agents/skills/cyl-accessibility-i18n/SKILL.md` | checked line only: accessibility calls, `multisearch.item` as `accessibilityValue`, 89 lines in each of the 4 languages | iOS sources and `.strings` files; Android and HarmonyOS statements not checked |

### Other files updated

- `README.md`: "Quick start" now gives detailed steps for the plugin route and the copy route, pointing at the Swift mirror.
- `scripts/spm-mirror-README.md`: corrected the statement that the dependencies are "pinned by revision" (`Package.swift` uses `from:`; `scripts/release.sh` forbids a revision pin); added what the agent should do and how to check the result.

### Hand-offs not applied (skill owners did not read these areas; each needs a code check first)

- `cyl-ci-wait`, `cyl-verify`, `cyl-xcode-compat`, `cyl-docs`, `cyl-commit`: stale `pod-lint`, Podfile and `--no-mirror` text; the job-to-local table lacks three scripts; screenshots rule in `docs/instructions/docs.md` versus `check-screenshot-labels.sh`; see `notes-scripts-ci-docs-2.md`.
- `cyl-api-parity`: iOS Flutter and React Native bridges read only a subset of the Android parameters; see `notes-flutter-1.md` and `notes-react-native-1.md`.
- `cyl-search-integration`: Mini Program, Flutter, React Native and HarmonyOS package names and versions are in their notes; they are not iOS steps and were not added.
- `cyl-tabbar-integration`: example tab bar mirror floor 1.100.6, `cylPlusButtonCenterYOffset: -16` for the flat tab bar, pages registered before the tab bar is created (`notes-ios-example-1.md`).
- `AGENTS.md` skill table lacks `cyl-spm-example` (`notes-scripts-ci-docs-2.md`).

### Snapshot

- Deleted `learn-codebase-2026-11-29/` (owner's instruction, 2026-12-16); recoverable from git history. claude-mem keeps the observations it already made of those files.

### Mirror

- Synced 2026-12-16 after PR 81 merged: mirror `master` at `5375d46` (message: `Sync from ChenYilong/CYLSearchViewController@36c460b4... (master)`), pushed with the owner's say-so and the default mirror URL (no token variable was set).
- Verified: `gh api .../contents/.agents/skills` lists the skills (31 folders), `.claude-plugin` holds `marketplace.json` and `plugin.json`, and `claude plugin validate .` passed on a fresh clone of the mirror.
- Not verified: `claude plugin marketplace add ...#<tag>` and the install from the real mirror (no tag carries the plugin yet; the next tag will).

## 2026-12-16, second full read (files `notes-full-*.md`)

A second full pass, by 19 area agents, read every in-scope file in full (each note's table shows lines read equal to lines total). It ran at the tree of PR 78's head (squash-merged as e2b43c20), in parallel with the pass above, and is added unchanged except for the file names (prefix `full-`) and the commit reference. Claims are labeled U or C; nothing was built or run.

Areas: ios-core-1/2, ios-example-1/2/3, android-core-1/2/3, harmonyos-1/2/3, miniprogram-1/2/3 (+ part2 of 1), react-native-1/2, flutter-1/2, scripts-ci-1.

Not read: five vendored Android library copies (112 files) and one vendored 3.8 MB yarn release; resource files in some areas were read by script or grep only (the notes say which).

Integrator facts and leads of this pass:

1. iOS 15.0 or later, Swift tools 6.1 (Package.swift:1,17); Android minSdk 23 (Flutter and React Native plugins 24), compileSdk 35; HarmonyOS API 21.
2. A bar added to a page moves itself into the navigation bar unless `embedsInNavigationBar = false` (iOS, Android, Flutter, React Native).
3. `focusesOnAppear` focuses only on pages two or more levels deep (iOS, Android, HarmonyOS, Mini Program, React Native).
4. History is on by default (database policy); `CYLSearchView` closes after a submit unless the delegate returns true or `closesOnSubmit` is false.
5. Pull-to-refresh: call `endRefreshing()` on every path and capture the owner weakly.
6. Animated icons need an engine registered by the app on every platform; no PAG file ships.
7. Flutter and React Native: iOS implements only a subset of the Android props and commands; unsupported ones do nothing, silently.
8. Mini Program and HarmonyOS dependencies are fetched by scripts (sibling repositories pinned by commit), not installed from a registry.

## Defects and leads (all unverified unless the note says C; none fixed by this run)

- Japanese discover data is byte-identical to English (iOS, Android, HarmonyOS).
- Stale or wrong comments: `CYLSearchPageLoadState.swift` header, `Package.swift` version comment, `CYLSearchBarSearchButtonStyle.Text` doc (Android), a comment in `CYLSearchExampleViewController.swift`.
- `CYLSearchView.swift` has an unguarded `filteredSuggestions[indexPath.row]`.
- `CYLSearchNavigationPage` (HarmonyOS) never passes `stack` to its title bar.
- Flutter: pubspec Flutter bound too low; `example/ios/RunnerTests` calls a missing method; version numbers differ (0.1.4, 0.1.0, 0.1.3).
- Scripts: `check-screenshot-labels.sh` legacy loop never runs; `publish-platforms.sh` checks old Maven artifact ids; `ci-changes.sh` reads an unset variable under `set -u`.
- `package.json` of the Mini Program lists required libraries as optional peers.

Skill changes from this pass: `cyl-api-map` rows (controller, table view controller, URL completion, settings), example request lines in the three plugin skills, mirror README template quotes them verbatim.
