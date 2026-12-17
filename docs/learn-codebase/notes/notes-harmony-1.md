> **UNVERIFIED.** Static reading of commit e2b43c20 on 2026-12-16 by a subagent; nothing was built, run or tested. Claims are the subagent's own and unchecked unless marked "checked in source".

# HarmonyOS area: library `cylsearch`, example `entry`, scripts (notes 1 of 1)

All paths are repository-relative, under `harmonyos/`. Line numbers were re-anchored with `grep -n` on this commit. The old snapshot `docs/learn-codebase/learn-codebase-2026-11-29/notes/03-harmony-core.md` and `07-example-harmony.md` exist; I did not diff against them, so these notes come from current code only.

## 1. Purpose and coordinates

- `cylsearch` is a HarmonyOS NEXT stage-mode HAR library, ohpm name `cyl-search-view-controller`, version 0.1.0, main `Index.ets`, MIT, author ChenYilong (`cylsearch/oh-package.json5`). It is the ArkTS port of the iOS CYLSearchViewController (names mirror iOS, QMUI and the Android Kotlin port).
- `entry` is the example HAP, bundle `com.cyl.search.harmonyos`, versionName 0.1.0, versionCode 1000000 (`AppScope/app.json5`). App label "CYLSearch".
- Toolchain (checked in source, `build-profile.json5`): compatibleSdkVersion and targetSdkVersion "6.0.1(21)", runtimeOS HarmonyOS, `strictMode.useNormalizedOHMUrl: true`, build modes debug/release/emulatorTest, no signingConfigs (empty). hvigor config modelVersion 5.0.0 (`hvigor/hvigor-config.json5`), `hvigorfile.ts` use `appTasks` (root) / `harTasks` (library) / `hapTasks` (entry).
- Library dependencies, all `file:../vendor/...` (checked in source): `cyl-table-view-place-holder` -> vendor/cylplaceholder, `cyl-collection-view-classify-menu` -> vendor/classifymenu, `cyl-badge` -> vendor/cylbadge, `cyl-utils` -> vendor/cylutils.
- Entry dependencies: the library (`file:../cylsearch`), `cyl-tab-bar-controller` (vendor/cyltabbar), `cyl-animated-item` plus `-lottie`, `-pag`, `-rive`, placeholder, classify-menu, and `@ohos/lottie` 2.0.38, `@tencent/libpag` 4.5.102, `@ohos/rive` 1.0.4 (also root `overrides`). Root devDependency `@ohos/hypium` 1.0.21.
- The library itself depends on no animation engine: the example registers Lottie/GIF/Rive/PAG/SVGA engines (`entry/src/main/ets/animation/CYLExampleAnimationViews.ets`), and `CYLSearchIconEngines` in the library only resolves among what is registered.
- Vendor modules: `/vendor` is in `harmonyos/.gitignore`, so it is NOT tracked and was not readable (the directory does not exist in the checkout). It is created by `scripts/sync-sub-repositories.py` or `.sh` at three pinned commits in `oh-package.json5`: `cylTabBarControllerCommit` b10d47028f4a5e19f3ba60a362534cfe3fa86a4b, `cylTableViewPlaceHolderCommit` 5a3224d1d1c7b64ef69945d0d09a1d055668334f, `collectionViewClassifyMenuCommit` da21687617f3f5cd7b0156d9941638c9a8abe52f. Eleven vendored modules (build-profile lists them): cyltabbar, cylplaceholder, classifymenu, cylbadge, cylutils, cylanimateditem, cylanimateditemrive, cylanimateditem_lottie, cylanimateditem_pag, cylanimateditem_rive, cyldeallocblockexecutor. A build from a clean checkout therefore needs the sync script first (checked in source: script docstring "run this before building").
- Emulator build: `entry/build-profile.json5` option `emulator` excludes `**/arm64-v8a/*.so`; debug/release and the ohosTest target (emulatorTest) map to it (x86_64 emulator). `CYLAnimatedItemEngines.loadX86_64DebugEngines(context)` is called in the example animation file.
- Permissions: only `ohos.permission.MICROPHONE` (usedScene inuse), for the Voice sample (`entry/src/main/module.json5`; `entry/src/main/ets/common/SpeechRecognizer.ets` uses CoreSpeechKit, language hard-coded 'zh-CN', 6 s timeout always scheduled - unverified).

## 2. Public API (`cylsearch/Index.ets`, 107 lines)

Exports (checked in source). Names follow iOS; the QMUI-shaped fronts exist for parity.
- Bar core (from `CYLSearchBarView.ets`): CYLSearchBarView, CYLSearchBarViewDelegate, CYLSearchBarComponent, CYLSearchBarItem (+ State, Style, TextAttributes), CYLSearchBarMode (single/multiple), CYLSearchBarStyle, CYLSearchBarPreset (0-4), CYLSearchBarAppearance (`defaultAppearance`, tint `#0068F8`), CYLSearchBarSearchButtonStyle (text/icon; icon is default), CYLSearchBarCancelButtonStyle, CYLSearchBarBackForwardButtonStyle (Flat/LiquidGlass), CYLSearchBarNavigationIcon, CYLSearchBarIconPosition, CYLSearchBarExpansionAnimation (fade/circularReveal), CYLSearchEdgeInsets, CYLSearchRefreshButton, CYLSearchNavigationTitleBar, CYLSearchNavigationPage, constants CYL_SEARCH_NAVIGATION_BAR_HEIGHT 56, CYL_SEARCH_NAVIGATION_FIELD_HEIGHT 36, CYL_SEARCH_SCOPE_BAR_HEIGHT 36, CYLSearchBarItemCornerRadiusAutomatic -1, CYLSearchBarItemCornerRadiusCapsule 1000.
- Search view (from `CYLSearchView.ets`): CYLSearchView, CYLSearchViewDelegate, CYLSearchViewDataSource, CYLSearchViewSettings, CYLSearchComponent, CYLSearchRefreshComponent, CYLSearchTableView / CYLSearchTableComponent, CYLSearchEmptyView, CYLSearchSuggestionStyle (list/tags), and the deprecated CYLMenuFoldControl, CYLMenuFoldControlContent, CYLMenuFoldControlPosition shims that forward to classify-menu's tag-list fold control.
- QMUI-shaped fronts: CYLSearchBar (`CYLSearchBar.ets`), CYLSearchController + CYLSearchControllerDelegate + CYLSearchStatusBarStyle, CYLSearchBarPosition + CYLSearchNavigationBar, CYLSearchTableViewController, CYLSearchTagListHeader + CYLSearchTagListStyle.
- Web-view support (`CYLSearchPageLoad.ets`): CYLSearchURLCompletion, CYLSearchIconEngines, CYLSearchPageLoadPhase/State, CYLSearchLoadProgressHUD(+View).
- Resources: CYLSearchResources, CYLSearchSuggestionCache (interface), CYLSearchSuggestionCachePolicy (none/database/userDefaults/sandboxFile), CYLSearchMirroredSuggestionCache.
- Re-exports for the separate cylwebview consumer: CYLPlaceholder* family from `cyl-table-view-place-holder`, and LifecycleRegistry/Controller/Center/Event/Timing, CYLLifecycleBridge (+ types) from `cyl-utils`.

## 3. File map of the library (all read in full; lines read = `wc -l`)

| File | Lines | Role |
|---|---|---|
| `cylsearch/Index.ets` | 107 | export list |
| `src/main/ets/CYLSearchBarView.ets` | 4355 | bar model + components. Pure logic 14-~700; CYLSearchBarMode 743; CYLSearchBarItem 869 (backed by classify-menu CYLTagButton); delegate 1377; CYLSearchBarAppearance 1463; CYLSearchBarView 1566-3492; CYLSearchBarItemView 3492; CYLSearchBarSearchesView 3569; CYLSearchBarComponent 3689; CYLSearchRefreshButton 4189; CYLSearchNavigationTitleBar 4220; CYLSearchNavigationPage 4290 |
| `CYLSearchView.ets` | 2859 | search view model. Pure logic 47-315; CYLSearchSuggestionStyle 362; deprecated CYLMenuFoldControl* 378-438; delegate 485; CYLSearchEmptyView 548; data source 641; CYLSearchView 693-1958; CYLSearchComponent 2002; CYLSearchRefreshComponent 2371; CYLSearchTableView 2395; CYLSearchTableComponent 2542; CYLSearchViewSettings 2623 |
| `CYLSearchResources.ets` | 683 | pure logic (cylQueriesAdding 12, cylSearchMediaName 27); cache policy enum 92; cache interface 115; private CYLSearchSuggestionStore 188 (RDB `cyl_search_suggestions.db`, table `queries`, max 20); CYLSearchMirroredSuggestionCache 436; 44-entry `CYL_SEARCH_MEDIA` 498; CYLSearchResources 547 |
| `CYLSearchController.ets` | 690 | QMUI QMUISearchController port; pure logic 14-63 |
| `CYLSearchTableViewController.ets` | 233 | QMUI QMUICommonTableViewController-style host |
| `CYLSearchBar.ets` | 248 | QMUI-shaped getters/setters over CYLSearchBarView |
| `CYLSearchNavigationBar.ets` | 138 | pure logic 3-21 (insets [4,0,4,0], shouldPop false); CYLSearchBarPosition 26; class 50 |
| `CYLSearchTagListStyle.ets` | 257 | pure logic 12-107 (metrics margin 14, font 17, height 36, spacing 12, section insets [4,16,24,16], header 44/20); header 114; style 129 |
| `CYLSearchPageLoad.ets` | 413 | URL completion 63, icon engines 113, phase 160, load-state machine 180, HUD 351, HUD view 393; pure logic 6-344 |

Resources (data): `src/main/resources/base|dark/element/color.json` (24 lines each; five colors: field_background, secondary_label, button_fill, button_glyph, navigation_field_fill; dark differs in all five), per-language `string.json` (388 lines for base, ja_JP, zh_CN, zh_TW; 32 lines for ~30 other languages that carry only the TabBarController-derived strings), `rawfile/CYLSearchIcon.json` (a one-line Lottie file, 1854 bytes, shows 0 lines in `wc -l`), `rawfile/CYLSearchViewController.bundle/` duplicate copies of LICENSE, LICENSE.material-design-icons, LICENSE.placeholder-third-party, NOTICE, ICON-SOURCES, plus the same files at `cylsearch/` top level. Placeholder icons are unmodified google/material-design-icons PNGs (Apache 2.0, revision 10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7, per `cylsearch/ICON-SOURCES`); search bar glyphs are the project's own drawings.

### Behaviour worth knowing (read in source)
- Suggestion history: `CYLSearchResources.suggestionCache(context, policy, name, onLoaded?)`; none returns undefined. All views of one cache are told through a global listener list (`observeHistory`, `announceHistoryChange`, name 'CYLSearchSuggestionStoreDidChange').
- Localized strings use keys `cyl_<iOS key with dots replaced by underscores>` (`localizedString(context, key, language?)`); an unknown key returns the key itself (covered by `CYLSearchCore.test.ets`).
- `CYLSearchView.handleBackPress()` closes an open search; `CYLSearchBarView.handleBackPress()` completes a multi-search edit. Both are hooks the host page calls.
- `CYLSearchView.setQuery(text, submit)` ignores blank submits (`cylSearchViewIgnoresEmptySubmit`), and URL fields record the completed address (`cylSearchRecordedQuery`).
- Refresh for a list is stored in a `WeakMap<Scroller, CYLRefreshScrollViewModel>` (`CYLSearchView.ets` 337).
- First-level navigation bar: `pushesOnTap`, `onFirstLevelTap`, back-slot animation (32 vp slot, title inset 16 hidden / 6 shown); `CYLSearchNavigationTitleBar` observes a `NavPathStack` to set `pageDepth`.

## 4. Example app (`entry`, all read in full)

| File | Lines | Role |
|---|---|---|
| `entryability/EntryAbility.ets` | 110 | registers animation engines; reads `aa start --pi/--ps` launch params (CYLDemoTab, CYLDemoTabIconSource, CYLContactTags*, CYLDemoStillWaves, CYLDebugNoFocus, CYLDebugQuery, CYLDebugTagGestureActive); loads `pages/Index` |
| `pages/Index.ets` | 299 | `@Entry`; CYLTabBarController (Liquid Glass or flat), config from rawfile `CYLTabBarConfiguration[_svga].json`, plus button, per-tab NavPathStack, route builder |
| `animation/CYLExampleAnimationViews.ets` | 35 | engine registration |
| `common/DemoAppearance.ets` 60, `DemoBackdrop.ets` 125, `DemoCommon.ets` 364, `DemoTagMenu.ets` 108, `SpeechRecognizer.ets` 67 | | look switch, wave backdrop, route enum, nav bar, cells, snackbar, helpers |
| `demos/CYLGalleryChunks.ets` | 36 | pure logic: chunked build of 42 placeholder sections (6 per chunk) to avoid a 6 s main-thread block |
| `demos/SearchExample.ets` 242, `FirstLevel.ets` 115, `SearchBarDemo.ets` 171, `ExamplesMenu.ets` 343, `MaterialSearch.ets` 308, `Ports.ets` 326 (Lapism, Yechaoa, Reveal, MultiSearch), `SearchController.ets` 356, `Discover.ets` 635 | | the tab pages and ports |
| `demos/contacttags/CYLContactTagServer.ets` 112, `CYLContactTagStore.ets` 334, `CYLContactTagsPages.ets` 872 | | contact-tags demo: simulated server (preferences file B, latency 5 s or `CYLContactTagsServerLatency`), store with cache A, remark page, editor page, contact list |
| `pages/` only Index; routes: tabs search, examples, tagStyle, discover, plus (searchBar) | | |

Contact-tags notes (checked in source): tags have ids (primary keys), `CYLContactTagStore.bundled` merges the language rawfile with preferences cache A; `apply(sections)` takes server data; "Sync" simulates another device by writing a random tag into B and swapping the first two tags (`simulateOtherDeviceEdit`); the editor uses `CYLSearchBarView.editingBar` pinned to the keyboard and a `CYLTagListState` from classify-menu. `promptForNewTag` assigns `name = this.query` after `showAlertDialog` is called, and the dialog has no text input, so the typed name comes from the search field (unverified behaviour; the dialog message only says "tag name").

## 5. Tests

- Host logic tests: `scripts/host-logic-test.mjs` (1550 lines, all read). It slices each `// MARK: - Pure logic (begin)` ... `(end)` region out of seven library files (CYLSearchBarView, CYLSearchView, CYLSearchResources, CYLSearchController, CYLSearchNavigationBar, CYLSearchTagListStyle, CYLSearchPageLoad) plus `entry/.../CYLGalleryChunks.ets`, prefixes `export` on top-level `function`/`class`, writes them to a temp `.ts` under the OS temp dir with a `$r` stub, and imports it with Node (needs Node 22.18+ for type stripping) running `node:test`. Its header comment lists six files; the code list has seven (CYLSearchPageLoad is the extra) - a documentation gap (checked in source). Discover's pure logic is sliced the same way. It also asserts, by regex over sources, many rules: no 1000/999/0.001 literal corner radii, `applyNavigationFieldStyle()` used in named demos, no system `Search()/TextInput/TextArea` in entry, default search button rules, every `CYL_SEARCH_MEDIA` line matches a media file, every iOS bundle PNG has a media copy (needs `Resources/CYLSearchViewController.bundle` outside `harmonyos/`), `cyl_tagList_refresh` present in all library languages, Liquid Glass tag style rules, back-forward button looks, 20+ URL completion and page-load cases ported from Android.
- On-device ohosTest (hypium, `entry/src/ohosTest/ets/test/`): `List.test.ets` 11 registers four suites. `CYLSearchCore.test.ets` 386 (cache policies, empty-results placeholder, back press, multiple mode, tint, item buttons, fold defaults), `CYLSearchMerge.test.ets` 278 (tag-list suggestion area, launch view, history signal, empty view, accessory aliases), `CYLSearchQMUIPort.test.ets` 197 (appearance, margins providers, delegate order, table header rules), `CYLSearchUI.test.ets` 355 (uitest Driver flows by label; comment says the Discover refresh test is "written, not run"). Support: `testability/TestAbility.ets` 17, `testability/pages/Index.ets` 7, `testrunner/OpenHarmonyTestRunner.ets` 14, three one-line resource JSON files.
- Not covered by any test (checked by grep, entry and ohosTest): CYLSearchController, CYLSearchTableViewController, CYLSearchBar, CYLSearchNavigationBar are never instantiated in `entry/src` (only their pure-logic helpers have host tests). Only comments in `SearchController.ets` mention QMUI names. The example's "Search controller" screen uses CYLSearchView and CYLSearchTableView directly.
- Nothing was run; whether the suites pass is unknown.

## 6. Scripts (all read in full)

| Script | Lines | What it does |
|---|---|---|
| `host-logic-test.mjs` | 1550 | see section 5 |
| `check-ios-parity.mjs` | 88 | compares iOS `.strings` (library bundle and the three example bundles) and iOS placeholder PNGs with HarmonyOS string.json and media; exit 1 on a diff; format map `%@`->`%s`, `%ld/%lu`->`%d` |
| `check-accessibility-i18n.mjs` | 125 | lints `.ets` of library and entry: no English literal in `Text(...)`/accessibility calls, every `.onClick` has a label within 30 lines, labelled containers need `accessibilityGroup(true)`, every `$r('app.string.x')` exists in base, ja_JP, zh_CN, zh_TW |
| `import-ios-resources.py` | 100 | copies iOS strings, placeholder images, discover/contact-tags JSON, tab config and license files into HarmonyOS resources (keeps existing names) |
| `import-android-strings.py` | 36 | copies Android `cyl_search_*`, `cyl_placeholder_*`, `cyl_multisearch_*` strings into library string.json, (overwrites the file, unlike the iOS import) |
| `import-cyltabbar-localizations.mjs` | 80 | derives other-language strings from a sibling CYLTabBarController checkout (path must lie inside the repository's parent folder); never overwrites en/ja/zh-Hans/zh-Hant |
| `sync-sub-repositories.py` 119, `.sh` 92 | | fetch the pinned commits shallow into a temp bare cache and extract the HarmonyOS module folders into `vendor/`; env overrides `CYL_TABBAR_DIR`, `CYL_PLACEHOLDER_DIR`, `CYL_CLASSIFYMENU_DIR` |

Two scripts reference paths outside `harmonyos/` (`Resources/CYLSearchViewController.bundle`, `CYLSearchExample`, `android/merged/cylsearch`); they are repo-root relative.

## 7. Data flow and lifecycle (static reading)

1. The host page owns a `CYLSearchBarView`/`CYLSearchView` model (both `@ObservedV2`), renders `CYLSearchBarComponent`/`CYLSearchComponent` (`@ComponentV2`), and forwards back-presses.
2. Typing -> `searchBarViewTextDidChange` -> view `setQuery` -> filter (`cylFilterSuggestions`, folds accents) or ask `resultsDataSource` -> results/empty view.
3. Submit -> record in the history cache -> announce history change to all listeners -> optional close (`closesOnSubmit`).
4. Page-load binding for web views: host calls `pageStarted/progressChanged/pageFinished/pageFailed` on `CYLSearchPageLoadState`; the bar turns the search button into a Stop button while `isLoading`.
5. Threading: all UI on the main thread; database cache writes are queued in the background in order (`CYLSearchCore.test.ets` waits 1 s for them). The example builds the placeholder gallery in chunks to stay under the appfreeze limit.

## 8. Defects and leads (all unverified unless marked)

1. `CYLSearchNavigationPage.titleBar` builds `CYLSearchNavigationTitleBar({ searchBarView, onBack })` without the page's `stack` (`CYLSearchBarView.ets` 4334), while the title bar accepts an optional `stack` (4227). So a page given a `stack` does not give it to the title bar (checked in source; consequence on back-button behaviour unverified). Host tests assert `backButtonFollowsStack = this.stack !== undefined` in the title bar only.
2. `cylAnimate` is duplicated: `CYLSearchBarView.ets` 704 and `CYLSearchView.ets` 322 (checked in source).
3. `hilog` with tag 'testTag' debug output left in `CYLSearchView.ets` 2021 and 2028 (library component) and in `EntryAbility.ets` and `MaterialSearch.ets` (checked in source).
4. `CYLSearchBarView.ets` 2920: TODO about CYLDeallocBlockExecutor not being used (checked in source).
5. The four QMUI-shaped fronts (CYLSearchController, CYLSearchTableViewController, CYLSearchBar, CYLSearchNavigationBar) ship in the public API but are unused by the example and untested on device (checked by grep).
6. `host-logic-test.mjs` header names six files but runs seven (checked in source).
7. Deprecated CYLMenuFoldControl* are still imported by `MaterialSearch.ets` lines 7-9 (checked in source).
8. A clean checkout cannot build: `vendor/` is untracked; `oh-package-lock.json5` is gitignored too, so dependency versions of `@ohos/*` beyond the pinned overrides float (unverified).
9. `entry/src/main/resources/rawfile/svga/NOTICE.md`: the six SVGA tab icons are copied from kongpf8848/Animation (Apache 2.0); the file itself says to replace them "if their origin is ever disputed".
10. `import-android-strings.py` rewrites each library `string.json` with only Android-prefixed keys, which would drop iOS-imported `cyl_search_*` keys that Android lacks; run order with `import-ios-resources.py` matters (unverified, reasoned from the code).
11. `SpeechRecognizer.ets`: language fixed to 'zh-CN' (unverified for other locales).

## 9. Not read in full (data only)

All `string.json` tables, `contacttags/*.json` (403 lines x 4), `discover/*.json` (95 x 4), `CYLTabBarConfiguration*.json` (read first 30 lines of the svga one), `LICENSE.material-design-icons` (201 lines, license text), color JSONs of entry (11 lines each), `layered_image.json` (6 lines, two copies), and the duplicate license copies under `rawfile/CYLSearchViewController.bundle/` were skimmed or only line-counted. They are data, not logic.

## 10. Skipped (binary or non-source), by name

- PNG: library `src/main/resources/base/media/cyl_search_*.png` (44 names behind `CYL_SEARCH_MEDIA`, with mdpi/xldpi/xxldpi variants), entry `background.png`, `foreground.png`, `cyl_launch_image.png`, `discover_hot.png` (+ ja_JP, zh_CN, zh_TW), `startIcon.png`, ohosTest `startIcon.png`, AppScope `background.png`/`foreground.png`.
- SVG (12 `tab_*_normal/selected.svg`, 0 lines), `CYLSearchIcon.gif`, `CYLSearchIcon.riv`, `CYLSearchIcon.svga`, and six entry `rawfile/svga/tab_*.svga`.
- Lock files: none tracked. Build output: none present. Vendored code: `vendor/` untracked, absent.
