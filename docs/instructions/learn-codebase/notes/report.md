> **UNVERIFIED.** Static reading of commit `e2b43c20` (master) on 2026-12-16 by subagents; nothing was built, run or tested. Every claim is a lead unless a note marks it "checked in source" or "reproduced".

# Learn-codebase report (entry point)

- **Commit read:** `e2b43c20` ("docs: learn-codebase guide, plugin manifests and skills in the Swift mirror sync (#78)").
- **Date:** 2026-12-16. **Mode:** full pass (first run on the stable `notes/` layout). **OUTPUT_DIR:** `docs/learn-codebase/notes/`. **SKILLS_DIR:** `.agents/skills/`.
- **Next run:** weekly, incremental: `git diff --stat e2b43c20..HEAD`, map paths to areas, re-read only those (guide section 7).

## Areas and notes

| Area | Note file(s) | Coverage |
| --- | --- | --- |
| iOS bar (`CYLSearchBarView` and 8 more files) | `notes-ios-bar-1.md` | 9 files read in full, line counts match |
| iOS search page, controller, resources, manifest | `notes-ios-search-1.md` | 13 files read in full; `CHANGELOG.md` lines past 120 cut at 400 characters; resource bundle by name only |
| Android (`android/merged`) | `notes-android-1.md` | **Partial:** 15 main Kotlin files read; 20 of 34 library tests read, 15 by test name only; about 3,900 lines of the app module and 7 app tests not read; 5 vendored upstream folders listed, not read |
| HarmonyOS | `notes-harmony-1.md` | Library, entry app, 4 test suites and 8 scripts read; data JSON and string tables not read; `vendor/` absent |
| WeChat Mini Program | `notes-miniprogram-1.md` | **Partial:** core, components, scripts and example JS read; 28 test files read by title only; about 120 example wxml/wxss files by grep; generated resources file skipped |
| Flutter plugin | `notes-flutter-1.md` | Dart, both native bridges and all tests read; generated data files by head/tail |
| React Native library | `notes-react-native-1.md` | `src`, native bridges, example and config read; lock files, vendored yarn and keystore skipped |
| iOS example apps and README | `notes-ios-example-1.md` | Swift sources and project settings read; translated `.strings` and two data JSON files partly read |
| Tests (`CYLSearchExampleTests`) | `notes-tests-1.md` | All 20 files (8,599 lines) read; other platforms' test folders listed only |
| Scripts, CI, instruction files, skill inventory | `notes-scripts-ci-docs-1.md`, `notes-scripts-ci-docs-2.md` | Scripts, 6 workflows and instruction files read; five Python generators partly; rest of `docs/` by heading |

## Leads worth a look first (all unverified unless marked)

1. **Release metadata disagrees** (checked in source): the podspec says 0.1.4 at HEAD and in the 0.1.5 tag; the CHANGELOG still calls 0.1.3 and 0.1.5 "(unreleased)" although the tags exist; the Flutter pubspec is 0.1.4 while its podspec and Android version are 0.1.0.
2. **iOS bridges ignore most options** (checked by grep in the Flutter and React Native notes): the Flutter and React Native iOS bridges read only a subset of the parameters the Android bridges read (`options`, `preset`, `cancelButtonStyle`, `isLoading`, `showsCopiedTextTag`, `tagCornerRadius` and more). Some doc comments do not say "Android only so far". `resultsQuery` also defaults differently (iOS `""`, Android null) in React Native.
3. **Default look versus doc comments** (checked in source, iOS and Android): a new bar looks bordered with radius 18 and a 16 pt font because `commonInit()` ends by applying the navigation-field look, although the stored defaults and doc comments say plain.
4. **`CYLSearchBarAppearance` is mostly unused** (checked in source): only `barBackgroundColor` is applied by `CYLSearchBarView`.
5. **Stale documents**: `README.md` and `docs/instructions/issue-1317.md` still describe a `UISearchController` and a "Repro" toggle that the example no longer has; `Sources/CYLSearchBar/instructions.md` says "three files and four public classes" (19 files exist); `docs/instructions/ci-cd.md` and several skills still mention `pod-lint`, `--no-mirror` and Podfile steps that no longer exist.
6. **Release flow** (checked in source): the CI gate before a release looks only at `ios.yml`, so a red `platforms.yml` does not block it; `publish-platforms.sh all --publish` always ends FAILED because the React Native upload is not wired.
7. **Tests**: no UI-test target; about 51 fixed run-loop waits; several tests reach private members by string; the API fence does not name `bindLoadState`, `CYLSearchPageLoadState`, `embedInNavigationBar`, `CYLSearchNavigationBar` and others.
8. **Smaller defects** (unverified leads): `scripts/devtools-screenshots.js:103-104` calls a method that does not exist (`addSearchText`; the component has `addSearch`); `RunnerTests.swift` of the Flutter example calls a removed method; Mini Program forward button label is hard-coded English; HarmonyOS `CYLSearchNavigationPage.titleBar` may not pass its `stack`.

## Not done in this run

- The old snapshot `docs/learn-codebase/learn-codebase-2026-11-29/` was **deleted** on the owner's instruction (2026-12-16); git history keeps it (`git log -- docs/learn-codebase/learn-codebase-2026-11-29`). Its `reference/`, `data/` and `docs-knowledge/` content was not carried over; the notes here were written from the current code.
- Nothing was built, run or tested. The claude-mem watch root of this machine points at another checkout of the project, so these notes are not imported until the merged notes are pulled into that checkout (guide section 4).
