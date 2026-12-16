> **UNVERIFIED.** Static reading of the files below at commit d571e7a4 (head of PR 78, squash-merged as e2b43c20) on 2026-12-16; nothing was built, run or tested. Claims are labeled: U (unverified lead), C (checked in the source by a second read or grep), R (reproduced by running something; you will not have any R).

# Notes: harmonyos-2 (HarmonyOS search library `cylsearch` main file, example app `entry`, resources)

Scope: 83 files. All were read in full. The 46 locale string files (32 library, 14 entry) were loaded and parsed as JSON by a script that compared key sets with the base file and printed every value of the files that carry few keys; the full-size ones (ja_JP, zh_CN, zh_TW of the library) were printed completely. `harmonyos/cylsearch/src/main/resources/rawfile/CYLSearchIcon.json` is one line (no newline), so `wc -l` says 0 and the table says 1.

## 1. Files

| path | lines total | lines read | purpose |
|---|---|---|---|
| harmonyos/cylsearch/src/main/ets/CYLSearchView.ets | 2859 | 2859 | Search page state/API (CYLSearchView), components (CYLSearchComponent, CYLSearchRefreshComponent, CYLSearchTableComponent), CYLSearchTableView, CYLSearchViewSettings, pure helpers |
| harmonyos/cylsearch/src/main/module.json5 | 7 | 7 | HAR module descriptor (name cylsearch, type har, phone/tablet/2in1) |
| harmonyos/cylsearch/src/main/resources/base/element/color.json | 24 | 24 | 5 light colors for the search bar |
| harmonyos/cylsearch/src/main/resources/base/element/string.json | 388 | 388 | 96 English strings: library UI (cyl_search_*), placeholders, and demo texts (cyl_demo_*, cyl_styles_*) |
| harmonyos/cylsearch/src/main/resources/dark/element/color.json | 24 | 24 | 5 dark colors for the search bar |
| harmonyos/cylsearch/src/main/resources/rawfile/CYLSearchIcon.json | 1 | 1 | Lottie JSON of the animated search icon (magnifier circling, 36 frames, 24x24) |
| harmonyos/cylsearch/src/main/resources/ar/element/string.json | 32 | 32 | ar strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/ca/element/string.json | 32 | 32 | ca strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/cs/element/string.json | 32 | 32 | cs strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/da/element/string.json | 32 | 32 | da strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/de/element/string.json | 32 | 32 | de strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/el/element/string.json | 32 | 32 | el strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/es/element/string.json | 32 | 32 | es strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/fi/element/string.json | 32 | 32 | fi strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/fr/element/string.json | 32 | 32 | fr strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/he/element/string.json | 32 | 32 | he strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/hi/element/string.json | 32 | 32 | hi strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/hr/element/string.json | 32 | 32 | hr strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/hu/element/string.json | 32 | 32 | hu strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/id/element/string.json | 32 | 32 | id strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/it/element/string.json | 32 | 32 | it strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/ja_JP/element/string.json | 388 | 388 | ja_JP strings, 96 keys |
| harmonyos/cylsearch/src/main/resources/ko/element/string.json | 32 | 32 | ko strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/ms/element/string.json | 32 | 32 | ms strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/nb/element/string.json | 32 | 32 | nb strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/nl/element/string.json | 32 | 32 | nl strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/pl/element/string.json | 32 | 32 | pl strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/pt_BR/element/string.json | 32 | 32 | pt_BR strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/ro/element/string.json | 32 | 32 | ro strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/ru/element/string.json | 32 | 32 | ru strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/sk/element/string.json | 32 | 32 | sk strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/sv/element/string.json | 32 | 32 | sv strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/th/element/string.json | 32 | 32 | th strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/tr/element/string.json | 32 | 32 | tr strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/uk/element/string.json | 32 | 32 | uk strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/vi/element/string.json | 32 | 32 | vi strings, 7 keys |
| harmonyos/cylsearch/src/main/resources/zh_CN/element/string.json | 388 | 388 | zh_CN strings, 96 keys |
| harmonyos/cylsearch/src/main/resources/zh_TW/element/string.json | 388 | 388 | zh_TW strings, 96 keys |
| harmonyos/entry/build-profile.json5 | 26 | 26 | Build options: emulator target drops arm64-v8a .so files; ohosTest and emulatorTest binding |
| harmonyos/entry/hvigorfile.ts | 6 | 6 | Hvigor entry (hapTasks) |
| harmonyos/entry/oh-package.json5 | 21 | 21 | Entry dependencies: local file: packages and @ohos/lottie, @tencent/libpag, @ohos/rive |
| harmonyos/entry/src/main/ets/animation/CYLExampleAnimationViews.ets | 35 | 35 | Registers animation engines (Lottie, PAG, Rive, GIF, SVGA) |
| harmonyos/entry/src/main/ets/common/DemoAppearance.ets | 60 | 60 | Liquid Glass or flat look switch, persisted |
| harmonyos/entry/src/main/ets/common/DemoBackdrop.ets | 125 | 125 | Gradient and two animated sine waves backdrop |
| harmonyos/entry/src/main/ets/common/DemoCommon.ets | 364 | 364 | Shared demo helpers: format, text lookup, routes, snackbar, nav bar, cell, tab icon source, plus-button constants |
| harmonyos/entry/src/main/ets/common/DemoTagMenu.ets | 108 | 108 | Grouped demo list as a ClassifyMenu tag list |
| harmonyos/entry/src/main/ets/common/SpeechRecognizer.ets | 67 | 67 | CoreSpeechKit one-shot voice recognizer |
| harmonyos/entry/src/main/ets/demos/contacttags/CYLContactTagServer.ets | 112 | 112 | Simulated server (cache B) with latency and HUD |
| harmonyos/entry/src/main/ets/demos/contacttags/CYLContactTagsPages.ets | 872 | 872 | Contact tags pages: Edit Remarks, Edit Tags, contact list |
| harmonyos/entry/src/main/ets/demos/contacttags/CYLContactTagStore.ets | 334 | 334 | Contact tags data model, preference-backed caches, store |
| harmonyos/entry/src/main/ets/demos/CYLGalleryChunks.ets | 36 | 36 | Chunk arithmetic for the 42-section placeholder gallery |
| harmonyos/entry/src/main/ets/demos/Discover.ets | 635 | 635 | Discover tab, discover data loading, folding math |
| harmonyos/entry/src/main/ets/demos/ExamplesMenu.ets | 343 | 343 | Examples tab, placeholder gallery and detail pages |
| harmonyos/entry/src/main/ets/demos/FirstLevel.ets | 115 | 115 | First-level search bar factory and second-level search page |
| harmonyos/entry/src/main/ets/demos/MaterialSearch.ets | 308 | 308 | MaterialSearchView sample menu and sample page |
| harmonyos/entry/src/main/ets/demos/Ports.ets | 326 | 326 | Ports of lapism, yechaoa, cjj and MultiSearchView examples |
| harmonyos/entry/src/main/ets/demos/SearchBarDemo.ets | 171 | 171 | Search bar demo page and ports list |
| harmonyos/entry/src/main/ets/demos/SearchController.ets | 356 | 356 | QMUI-style Search controller and Search bar styles screens |
| harmonyos/entry/src/main/ets/demos/SearchExample.ets | 242 | 242 | Issue 1317 reproduction: search + pull to refresh |
| harmonyos/entry/src/main/ets/entryability/EntryAbility.ets | 111 | 111 | UIAbility: engine registration, launch parameters, color mode |
| harmonyos/entry/src/main/ets/pages/Index.ets | 299 | 299 | Root page: CYLTabBarController with five tabs and routes |
| harmonyos/entry/src/main/module.json5 | 46 | 46 | Entry module descriptor, MICROPHONE permission, ability |
| harmonyos/entry/src/main/resources/base/element/color.json | 11 | 11 | Entry colors (light) |
| harmonyos/entry/src/main/resources/base/element/float.json | 8 | 8 | page_text_font_size 50fp |
| harmonyos/entry/src/main/resources/base/element/string.json | 351 | 351 | 89 English entry strings (tabs, discover, contactTags) |
| harmonyos/entry/src/main/resources/base/media/layered_image.json | 7 | 7 | Layered icon (background/foreground) |
| harmonyos/entry/src/main/resources/base/profile/main_pages.json | 5 | 5 | Page list: pages/Index |
| harmonyos/entry/src/main/resources/base/profile/start_window.json | 5 | 5 | Start window background and image |
| harmonyos/entry/src/main/resources/dark/element/color.json | 11 | 11 | Entry colors (dark) |
| harmonyos/entry/src/main/resources/ar/element/string.json | 20 | 20 | ar entry strings, 4 keys |
| harmonyos/entry/src/main/resources/ca/element/string.json | 20 | 20 | ca entry strings, 4 keys |
| harmonyos/entry/src/main/resources/cs/element/string.json | 20 | 20 | cs entry strings, 4 keys |
| harmonyos/entry/src/main/resources/da/element/string.json | 20 | 20 | da entry strings, 4 keys |
| harmonyos/entry/src/main/resources/de/element/string.json | 20 | 20 | de entry strings, 4 keys |
| harmonyos/entry/src/main/resources/el/element/string.json | 20 | 20 | el entry strings, 4 keys |
| harmonyos/entry/src/main/resources/es/element/string.json | 20 | 20 | es entry strings, 4 keys |
| harmonyos/entry/src/main/resources/fi/element/string.json | 20 | 20 | fi entry strings, 4 keys |
| harmonyos/entry/src/main/resources/fr/element/string.json | 20 | 20 | fr entry strings, 4 keys |
| harmonyos/entry/src/main/resources/he/element/string.json | 20 | 20 | he entry strings, 4 keys |
| harmonyos/entry/src/main/resources/hi/element/string.json | 20 | 20 | hi entry strings, 4 keys |
| harmonyos/entry/src/main/resources/hr/element/string.json | 20 | 20 | hr entry strings, 4 keys |
| harmonyos/entry/src/main/resources/hu/element/string.json | 20 | 20 | hu entry strings, 4 keys |
| harmonyos/entry/src/main/resources/id/element/string.json | 20 | 20 | id entry strings, 4 keys |

## 2. What each file or group does

### 2.1 `cylsearch/src/main/ets/CYLSearchView.ets` (2859 lines)

Imports (lines 1-45): ArkUI kit, AbilityKit, `cyl-table-view-place-holder`, `cyl-collection-view-classify-menu`, and siblings `./CYLSearchBarView`, `./CYLSearchResources`, `./CYLSearchPageLoad` (those siblings are not in this area; hand-off below). The file comment says the pure logic (lines 47-315) uses no ArkUI and no kit and is run by `harmonyos/scripts/host-logic-test.mjs` under Node (U: the script was not read).

**Pure helpers (not exported, lines 52-313), C:** `cylFoldSearchText` (NFD, strip combining marks, lowercase), `cylSuggestionMatches`, `cylFilterSuggestions` (empty query: cached queries, else all suggestions only with `showsAllForEmptyQuery`, else none; non-empty: matching cached first, then matching suggestions without repeats), `cylSearchMatchRange` (per-character fold so the range is in original text), swipe-to-dismiss rule (start x <= 24, dx > 10 and > |dy|; completes at dx > width/4), `cylSearchEmptyViewShown`, launch-view rules, `cylSearchLaunchSections`, `cylSearchRecordedQuery` (URL field records the completed URL via `CYLSearchURLCompletion.completedURL`), `cylSearchHeaderFillerHeight`, `cylSearchHeaderSettleOffset` (settles hidden from the half), `cylSearchViewIgnoresEmptySubmit`, `cylSearchLineBreakOverflow` (names like byTruncatingTail map to 0 none, 1 clip, 2 ellipsis, -1 unknown).

**Pull to refresh (lines 331-350, 1682-1712), C:** per-Scroller `CYLRefreshScrollViewModel` kept in a `WeakMap<Scroller, ...>`. Static API: `CYLSearchView.setRefreshHandler(handler | undefined, scroller)`, `beginRefreshingIn`, `endRefreshingIn`, `isRefreshingIn`. The list must be drawn inside `CYLSearchRefreshComponent` (line 2370) with the same scroller.

**Exported enums and legacy classes, C:** `CYLSearchSuggestionStyle { list = 0, tags = 1 }` (362); deprecated `CYLMenuFoldControlPosition { inline, bottom, none }`, `CYLMenuFoldControlContent { icon, title }`, `CYLMenuFoldControl(position = inline, content = icon)` (378-432), mapped by `cylTagFoldControl` onto the classify-menu control (inline to tail, bottom to footer). Same names also exist in `cyl-collection-view-classify-menu`; this file imports those under aliases (`CYLTagFoldControl` etc., lines 19-21).

**`CYLSearchViewDelegate` (485-541), C:** all optional: `searchViewDidShow`, `searchViewDidClose`, `searchViewTextDidChange(view, text)`, `searchViewDidSubmitText(view, text): boolean` (true = handled, search stays open; false lets `closesOnSubmit` close it), `searchViewDidChangeFocus`, `searchViewDidSelectSuggestion(view, suggestion, index)`, `searchViewVoiceButtonClicked`, `searchViewNavigationButtonClicked` (without it the button closes the view), `searchViewDidSelectResult`, `searchViewWillShow`, `searchViewWillClose`, `searchViewUpdateResults(view, string)` (called on every change, also with "" when the search opens), `searchViewHistoryDidChange`.

**`CYLSearchEmptyView` (547-635), C:** `@ObservedV2` with `@Trace` fields; `show(text, detail?, buttonTitle?, buttonAction?)`, `showScenario(scenario)`, `hide()`, static `message(...)` builds a placeholder from the bundled animation `CYLPlaceholderNoResults.json` (size 96), hint and outlined button.

**`CYLSearchViewDataSource` (641-650), C:** two required members: `searchViewResultsForQuery(view, query): Object[]` and `searchViewConfigureResultCell(view, result): string`.

**`CYLSearchView` class (692-1951), C.** `@ObservedV2`, no-argument constructor, `searchBarView` is a `CYLSearchBarView` created in the field initializer (705) and the constructor sets `navigationIcon = arrow` and installs its own bar delegate (917-961). Defaults I read:
- `suggestionStyle = tags`, `suggestionsFoldedRowCount = 2` (0 shows every row), `suggestionsFoldControl` default tail + icon.
- `showsEmptyResultsPlaceholder = false`, `showsEmptySuggestionsPlaceholder = true`, `showsCopiedTextTag = false`, `submitsOnSuggestionSelection = false`, `focusesSearchFieldOnShow = true`, `showsSuggestionCacheHeader = true`, `animationDuration = 0.25` (seconds), `closesOnSubmit = true`, `supportsSwipeToDismissSearch = false`, `highlightsResultMatches = false`, `clearsQueryOnClose = false`, `showsLaunchViewUntilTextChanges = false`, `showsSuggestionsLaunchView = false`, `showsHistoryAndSuggestionsLaunchView = false`.
- `suggestionCachePolicy = database`, `suggestionCacheName = "CYLSearchView"`, `suggestionCacheTitle = $r('app.string.cyl_search_recent')`, `suggestionImage = $r('sys.symbol.magnifyingglass')`, `suggestionLineBreakMode = TextOverflow.None`, `emptyResultsScenario = NoSearchResults`, `emptySuggestionsScenario = NoContent`.
- Open/close: `showSearch(animated = true)`, `closeSearch(animated = true, completion?)`, `setActive(active, animated)`, `showSearchIn(context, animated = true)`, `installInView(context)`, `handleBackPress(): boolean`, `accessibilityPerformEscape()`, `attachToMenuItem(): () => void`. A generation counter makes the newest open or close win (1530, 1566).
- Query and content: `query` get/set, `setQuery(text, submit)`, `suggestions`, `suggestionFilter`, `resultsDataSource` (setting it re-queries), `reloadResults()`, `searchResults`, `resultsHeaderTitleProvider`, `resultCellConfiguration`, `suggestionCellConfiguration`, `contentView`, `launchView`, `launchTagView` (lazy `CYLTagListState`, liquid-glass style, transparent background), `suggestionsSectionTitle`, `historyStore`, `useMirroredSuggestionCache(cache | undefined)`, `clearSuggestionCache()`.
- Refresh: `refreshHandler` get/set, `beginRefreshing()`, `endRefreshing()`, `isRefreshing`.
- State read-outs: `isSearchOpen`, `isActive`, `showsResults`, `showsEmptyResults`, `showsEmptySuggestions`, `listsContent`, `showsDimming`, `searchBarBottom` (vp, set by the component), `tagGestureActive`.
- Restoration: `encodeRestorableState()` returns `{open, query}`, `decodeRestorableState(state)` (1736-1749). U: nothing in this area calls them.
- Submit flow (1855-1871): the query goes to `suggestionCache.addQuery` (URL-completed for URL fields), history is announced, then the delegate decides; unhandled + `closesOnSubmit` closes, else suggestions are dismissed. Empty text on the bar's search button is ignored and the keyboard stays (925-930).
- Accessibility: `clearSuggestionCache` announces `search.recentCleared` through `accessibility.sendAccessibilityEvent` and needs a context (1812-1826).

**`CYLSearchComponent` (1997-2363), C.** `@ComponentV2`, `@Require @Param searchView`. Draws nothing while closed; the root stack has `HitTestMode.None` when closed (2361). On `aboutToAppear` it sets `searchView.uiContext`, subscribes to `CYLMenuGestureState.shared`, calls `installInView(hostContext)` and listens to `keyboardHeightChange` of the last window to inset the content (2025-2042). Priority of what is drawn under the bar (2281-2316): empty view, empty-results placeholder, results (inside `CYLRefreshContainer` when `refreshHandler` is set), built-in two-section launch tag list, custom `launchView`, empty-suggestions placeholder, then the suggestions (cache header + tags or list). Fixed sizes: row min height 44, suggestion font 17, header font 15. Back key code 2070 on key-up calls `accessibilityPerformEscape` (2351-2355).

**`CYLSearchRefreshComponent` (2370-2386), `CYLSearchTableView` (2395-2535), `CYLSearchTableComponent` (2541-2616), C.** The table view models a list whose first row is a search bar: `showsSearchBar = false`, `hidesSearchBarInitially = false`, `hidesSearchBarWhenEmptyViewShowing = false`, `snapsHeaderSearchBar = true`, `searchView` (a tap on the bar opens it), empty-view API, `layoutChanged`, `settle`. The constructor sets the bar placeholder to `$r('app.string.cyl_search_field')`, `automaticallyShowsCancelButton`, `clearsTextOnCancel`, `usedAsTableHeaderView` (2452-2458). The component builds your rows via `@BuilderParam rows`, a header `ListItem`, and a filler `ListItem` that lets the bar scroll away above a short list. `CYLSearchView.setSnapsHeader(snaps, table)` (1339) just stores two fields on the table.

**`CYLSearchViewSettings` (2623-2859), C.** Plain-value adapter for hosts such as the Flutter and React Native ports: `new CYLSearchViewSettings(view, loadImage)`, `apply(map)`, `state()`. Keys: `dividerColor`, `backgroundColor`, `resultsHeaderTextColor`, `suggestionImageTintColor`, `suggestionBackgroundColor`, `suggestionTextColor` (ARGB number or "#RRGGBB"/"#AARRGGBB" via `cylSearchLookColor`), `suggestionLineBreakMode`, `emptySuggestionsScenario` (by name through `CYLPlaceholderScenarioCatalog.scenarioNamed`), `suggestionCacheFooterTitle`, `showsEmptySuggestionsPlaceholder`, `animationDuration`, `closesOnSubmit`, `showsVoiceButton`, `suggestionFilter` (true means: suggestions listed in `suggestionMatches` match), `resultsHeaderTitle` + `resultsHeaderQuery`, `suggestionImage` (empty string removes the icon; other strings go through `loadImage`). A key that is left out restores the original value (setValue / runRestore, 2814-2840). `state()` returns `isActive, searchOpen, isRefreshing, isEmptyViewShowing, searchBarMaxY, filteredSuggestions, listsContent, history`.

**Surprises and defects in this file:**
- C: `showsSuggestionsLaunchView = true` also sets `showsAllForEmptyQuery = true` (1079); setting it back to false does not reset that flag (1074-1082).
- C: with animation, `closeSearch` calls `completion` inside `onFinish` even when a newer `showSearch` superseded the close (1572-1578); only the `searchViewDidClose` report and query clearing are guarded by the generation. Without animation `completion` runs synchronously.
- C: `CYLSearchComponent` writes two `hilog.info` lines with tag `testTag` (2021, 2028): debug logging in library code.
- C: `resolvedTitle` only knows two fallback texts, "Popular searches" and "Recent searches" (1939); any other failure returns "Recent searches".
- C: `filteredSuggestions[index]` in the tag click handler assumes the copied-text tag is the only extra tag and index 0 (977-989).
- U: threading: everything runs on the UI thread; the database cache is read in the background and calls back to `refilter` (1877), the only cross-thread note in the file.
- C: the hard-coded key code 2070 (2352) has no named constant.

### 2.2 `cylsearch` resources and module

- `module.json5`: `"name": "cylsearch"`, `"type": "har"`, `deviceTypes` phone, tablet, 2in1 (lines 3-5). C.
- Colors (base and dark, C): `cyl_search_field_background` #BBBAC1 / #3A3A3C, `cyl_search_secondary_label` #993C3C43 / #99EBEBF5, `cyl_search_button_fill` #000000 / #FFFFFF, `cyl_search_button_glyph` #FFFFFF / #000000, `cyl_search_navigation_field_fill` #FFFFFF / #000000.
- `rawfile/CYLSearchIcon.json`: Lottie 5.7.0, 36 frames at 30 fps, 24x24, one layer "Search" with an ellipse "Lens" and a line "Handle", white strokes; position animates in a circle. C.
- `base/element/string.json` (96 keys): library UI keys (`cyl_search_back`, `_cancel`, `_forward`, `_clear`, `_clearRecent`, `_button`, `_field`, `_foldLess`, `_foldMore`, `_placeholder`, `_popular`, `_stop`, `_recent`, `_recentCleared`, `_showLess`, `_showMore`, `_submit`, `_suggestions`, `_title`, `_voice`, `_copiedText`, `_copiedTextEmpty`), placeholder texts (`cyl_placeholder_*`), `cyl_refresh_error`, `cyl_tagList_refresh`, and also the example's texts: `cyl_demo_*`, `cyl_styles_*`, `cyl_issue_*`, `cyl_multisearch_*`, `cyl_repro_*`, `cyl_sample_result`, `cyl_controller_*`, `cyl_action_*`. C. Surprise: demo strings ship inside the library (they are read by the example through `CYLSearchResources.localizedString`, which maps key `demo.port.item` to resource name `cyl_demo_port_item`; checked by grep in `CYLSearchResources.ets`, line 629).
- Locale coverage (C, by script): ja_JP, zh_CN and zh_TW have all 96 keys with the same placeholders (`%d`, `%s`, `%1$d`/`%2$d`). The other 29 locales (ar ca cs da de el es fi fr he hi hr hu id it ko ms nb nl pl pt_BR ro ru sk sv th tr uk vi) carry only 7 keys: `cyl_action_ok`, `cyl_demo_port_default`, `cyl_placeholder_empty`, `cyl_search_cancel`, `cyl_search_foldMore`, `cyl_styles_cancel`, `cyl_tagList_refresh`. Everything else, including `cyl_search_clear`, `cyl_search_recent`, `cyl_search_voice`, `cyl_search_foldLess` and `cyl_search_copiedText`, falls back to the English base in those languages (U: the fallback is the platform's documented behavior, not tested). Count check: 32 locale folders = 3 full + 29 partial. Base is English (no `en` folder). Surprise C: `foldMore` is translated but `foldLess` is not (U whether the tag list reads these two strings or its own).

### 2.3 `entry` build and configuration

- `build-profile.json5` (C): targets `default`, `ohosTest`, `emulator`; the `emulator` build option excludes `**/arm64-v8a/*.so` because `@ohos/rive` and `@tencent/libpag` ship arm64 libraries only and the installer rejects a HAP whose native libraries do not match the device ABI; Rive and PAG are therefore unavailable in that target; build with `-p module=entry@emulator`; `-p buildMode=emulatorTest` builds the test HAP for x86_64 (lines 6-19).
- `hvigorfile.ts`: standard `hapTasks`.
- `oh-package.json5` (C): local `file:` dependencies: `cyl-search-view-controller` -> `../cylsearch`; `cyl-tab-bar-controller`, `cyl-animated-item`, `-lottie`, `-pag`, `-rive`, `cyl-table-view-place-holder`, `cyl-collection-view-classify-menu` -> `../vendor/...`; registry packages `@ohos/lottie 2.0.38`, `@tencent/libpag 4.5.102`, `@ohos/rive 1.0.4`.
- `module.json5` (C): type entry, `mainElement EntryAbility`, phone/tablet/2in1, `installationFree false`, one permission `ohos.permission.MICROPHONE` (reason string `microphone_reason`, usedScene when "inuse"), ability exported with home skill.
- Resources: `start_window_background` #FDC36A (same light and dark); `system_indigo` #5856D6 / #5E5CE6; `system_pink` #FF2D55 / #FF375F; demo gradient and wave colors differ per mode; `float.json` has `page_text_font_size 50fp`; layered icon and start window profile reference media (`background`, `foreground`, `startIcon`, `cyl_launch_image`) that are not in this area (U they exist). `main_pages.json` lists `pages/Index` only.
- Entry strings: base has 89 keys (tabs `tab_*`, SVGA demo, Discover, contactTags, microphone reason, style labels). The 14 listed locales (ar ca cs da de el es fi fr he hi hr hu id) each have 4 keys only (`svga_swiftui_close`, `discover_ok`, `contactTags_cancel`, `contactTags_ok`), so the example UI is English there. C. Odd: base keeps SwiftUI strings (`svga_swiftui*`) that no ArkTS file I read uses (U, not grepped in all code).

### 2.4 `entry` ability and root page

- `EntryAbility.ets` (C): `onCreate` registers animation engines, loads the stored tab icon source and the stored look, stores launch parameters, sets color mode `COLOR_MODE_NOT_SET`, calls `cyl_updateColorMode` (also in `onConfigurationUpdate`). Launch parameters via `aa start ... --pi`: `CYLDemoTab`, `CYLDemoTabIconSource` (0, 1, 2), `CYLContactTags`, `CYLContactTagsEditor`, `CYLContactTagsEmpty`, `CYLContactTagsResetCache`, `CYLContactTagsServerLatency`, `CYLDemoStillWaves`, `CYLDebugNoFocus`, `CYLDebugTagGestureActive`; text value `CYLDebugQuery` needs `--ps`. The bundle name appears in a comment: `com.cyl.search.harmonyos`. Loads `pages/Index`.
- `pages/Index.ets` (C): `@Entry` struct; builds `CYLTabBarController` from `CYLTabBarConfiguration.configurationWithRawFile(context, 'CYLTabBarConfiguration.json')` (or `_svga.json`), `CYLTabBarConfiguration.imageResolver`, a raised plus button (image size 56) with page identifier from the file, five roots (search, examples, plus = SearchBarDemoView, tagStyle = MaterialMenuView with tags, discover), one `NavPathStack` per tab, 18 routes. Tint #007AFF, unselected #8E8E93. Tab titles are looked up as string names `tab_*`. The tab bar is rebuilt (ForEach keyed by look) when the Liquid Glass / flat switch changes. `onBackPress` pops the current tab's stack and returns true when the stack is non-empty. U: a search overlay opened on a tab root (SearchExampleView) has no `handleBackPress` wiring (C: not present in `SearchExample.ets`), so Back on that root leaves the app instead of closing the overlay; pushed pages do wire `onBackPressed`.

### 2.5 `entry` common helpers

- `animation/CYLExampleAnimationViews.ets` (C): `cylRegisterExampleAnimationEngines(context?)` loads x86_64 debug engines when a context is given, registers Lottie, PAG, Rive, GIF, SVGA views, and registers Lottie/PAG/Rive/SVGA animators for placeholders. Comment: `cylsearch` depends on no animation library; the placeholder core registers GIF only.
- `DemoAppearance.ets` (C): keys `CYLDemoFlatStyle`, `CYLDemoStillWaves`; preferences file `CYLDemoAppearance`; `cylApplyDemoLook` sets `CYLSearchTagListStyle.tagBackgroundStyle` (library static) and AppStorage.
- `DemoBackdrop.ets` (C): gradient + two sine waves (baseline 0.60 / 0.72, amplitude 22 / 28 vp, period 9 s / 14 s) animated with `createAnimator`; no reduce-motion API, only the launch flag stops them (line 40).
- `DemoCommon.ets` (C): `cylFormat` (%s, %d, positional %1$d), `cylDemoText(context, key, ...args)` (library text via `CYLSearchResources.localizedString`), `cylAppText` (entry string by name, returns the name on failure), `CYLDemoRoute` constants, param interfaces, `CYLSnackbar` (2750 ms), `CYLDemoNavBar`, `CYLDemoCell`, tab icon source (`CYLDemoTabIconSource`, preferences `CYLSearchExample`), `CYL_PLUS_IMAGE_SIZE = 56`, `CYL_PLUS_OVERHANG = cyl_plusButtonOverhang({imageSize: 56, title: '+'})`, V1 wrappers for placeholder views.
- `DemoTagMenu.ets`: grouped list over `CYLTagListState`; 3 visible rows, fold control tail + icon, long press callout, uses `CYLSearchTagListStyle.applyDefaults` and `applyBackgroundStyle(name, list)`. C.
- `SpeechRecognizer.ets` (C): requests `ohos.permission.MICROPHONE`, creates a CoreSpeechKit engine with `language: 'zh-CN'`, `online: 1`, locate CN, short mode, 16 kHz PCM, max 5 s, safety timer 6 s. Defect C: language and region are hard-coded to Mandarin / CN whatever the device language; the safety timer is never cleared (harmless because `finish` is idempotent).

### 2.6 `entry` demos

- `CYLGalleryChunks.ets`: chunk size 6; the Placeholder styles page has 42 sections and building all at once froze the main thread for over 6 s (appfreeze THREAD_BLOCK_6S) on the emulator (comment, line 2-4). C.
- `Discover.ets`: loads `discover/<base|zh_CN|zh_TW|ja_JP>.json` from rawfile by device locale (`getConfigurationSync().locale`, falls back to an empty data object on error); uses `CYLSearchBarView` (`applyNavigationFieldStyle`, `focusesOnAppear`, `contentInsets`, `addItem`), `CYLSearchBarItem.iconItem(symbol, label, handler)` with `animationURL = 'asset:svga/tab_activity.svga'`, `animationLoops`, `animationSpeed`, `restartAnimation()`, `CYLSearchNavigationPage`, `CYLSearchNavigationTitleBar`, `CYLSearchRefreshButton`, `bar.pushesOnTap`, `bar.onFirstLevelTap`, `applyPreset(CYLSearchBarPreset.navigationField)`. The camera item only shows an "unavailable" alert. U: Discover's own folding is a hand-made estimate; the file comment says the core's folding is private to CYLSearchView.
- `ExamplesMenu.ets`: Examples tab with an SVGA `CYLTagButton`, a "Tab icons" switch, a style switch (button calls `cylSetDemoFlatStyle(context, cylDemoUsesLiquidGlass())`, i.e. it flips), 7 rows (reproduction, styles, searchBar, ports, contactTags, searchController, searchBarStyles); Placeholder gallery (41 `CYLPlaceholderStyle` values times 4 messages + a Custom section) and detail page. C.
- `FirstLevel.ets`: `cylFirstLevelBar(placeholder, stack, searchButtonStyle?)` returns a `CYLSearchBarView` with `pushesOnTap = true` and `onFirstLevelTap` pushing the `searchSecondLevel` route; `SearchSecondLevelPage` shows recent and popular tags. C.
- `MaterialSearch.ets`: 6 samples of MiguelCatalan/MaterialSearchView. A sample builds a `CYLSearchView`, calls `installInView`, sets style props, `suggestionCachePolicy = database`, `suggestionCacheName = 'MaterialSearchView'`, delegate (`searchViewDidSubmitText` returns false), voice via `CYLSpeechRecognizer`, and uses `.onBackPressed(() => searchView.handleBackPress())` (line 306). C.
- `Ports.ets`: lapism (`searchBar.navigationHandler`, delegate `searchBarViewShouldBeginEditing`, `searchBarViewDidTapWhileNotEditable`, `searchView.contentView = wrapBuilder(...)`), yechaoa (`iconifiedByDefault`, `showsSubmitButton`, `returnKeyType`, `setIconified`), cjj (`expansionAnimation = circularReveal`, `iconPosition`, `trailingAccessoryViews`), MultiSearch (`mode = CYLSearchBarMode.multiple`, `maximumTextLength = 15`, 4 index delegate methods). C.
- `SearchBarDemo.ets`: `CYLSearchBarView` with `showsCancelButton`, `cancelButtonTitle`, a text item with badge (`CYLSearchBarItem.textItem`, `badgeValue`), `trailingAccessoryViews` builder; ports list of five libraries. C.
- `SearchController.ets`: QMUI-style screens built on `CYLSearchTableView` plus `CYLSearchView` (`supportsSwipeToDismissSearch`, `highlightsResultMatches`, `noResultsText`, `closesOnSubmit = false`, `appearanceStyle = CYLSearchBarAppearance.defaultAppearance`, `navigationIcon = none`, `suggestionCachePolicy = userDefaults`, `showsSuggestionsLaunchView = true`) and the styles screen (`leadingView`, `trailingAccessoryViews`, `textFieldMarginsProvider`, `cancelButtonMarginsProvider`, `setShowsCancelButton`, `setShowsLeadingView`, `setShowsTrailingAccessoryViews`, `centersPlaceholder`, `becomeFirstResponder`). Defect C: the keyword filter is case-sensitive `includes` (line 39) while the highlight is case and accent insensitive.
- `SearchExample.ets`: Issue 1317 reproduction: `CYLSearchView.setRefreshHandler(handler, scroller)` on a list inside `CYLSearchRefreshComponent`, 400 ms fake reload, overlay `CYLSearchView` with `suggestionCachePolicy = none`, `showsEmptyResultsPlaceholder = true`, `refreshHandler`; clears handlers in `aboutToDisappear`. C.
- `contacttags/*`: demo of CollectionViewClassifyMenu tag editing. Store keeps tags with ids in preference files `CYLContactTags` (cache A) and `CYLContactTagsServer` (cache B, simulated server); default latency 5 s (launch parameter overrides); HUD through `CYLPlaceholderSharedHUD()`; rawfile `contacttags/<base|ja_JP|zh_CN|zh_TW>.json` chosen from `i18n.System.getSystemLanguage()` (Discover uses `getConfigurationSync().locale` instead: U inconsistency). Pages use `CYLSearchBarView.editingBar(...)`, `editingSubmitHandler`, `pinToKeyboard(uiContext)`, `applyNavigationFieldStyle`, `searchButtonStyle = text`. Defect C (CYLContactTagsPages.ets 691-702): `promptForNewTag` comments "a dialog with a text field" but `showAlertDialog` has no field; the name used is `this.query`, assigned after the dialog is requested, so with an empty query nothing is created. The store's accent fold uses NFKD (Store.ets 235) while the library uses NFD (U: tiny behavior difference).

## 3. Integrator facts

Only facts an app developer who adds this library needs. File:line refer to the paths in section 1.

1. **Package and module.** HAR named `cylsearch`, package name `cyl-search-view-controller` (from `harmonyos/cylsearch/oh-package.json5`, read by grep, C); consumed as a local dependency `"cyl-search-view-controller": "file:../cylsearch"` (`harmonyos/entry/oh-package.json5:9`, C). Module type har, devices phone/tablet/2in1 (`harmonyos/cylsearch/src/main/module.json5:4-5`, C).
2. **Minimum SDK.** The workspace build profile pins `compatibleSdkVersion` and `targetSdkVersion` to `6.0.1(21)` (`harmonyos/build-profile.json5:8-9`, checked by grep, outside this area's file list, C). The code uses `$r('sys.symbol.*')`, `SymbolGlyph`, `@ObservedV2`/`@Trace`/`@ComponentV2` (V2 state management) and Liquid Glass tag styles, so older SDKs are likely not supported (U).
3. **Required sibling packages.** The core imports `cyl-table-view-place-holder` and `cyl-collection-view-classify-menu` (`CYLSearchView.ets:5-31`) and, through its own package file, `cyl-badge` and `cyl-utils` (oh-package.json5 of `cylsearch`, grep, C). The example also adds `cyl-tab-bar-controller` and the `cyl-animated-item*` engines (`entry/oh-package.json5:10-19`, C); these are example-only.
4. **Create and draw a search view.** `const view = new CYLSearchView()` (no arguments, `CYLSearchView.ets:917`), keep it as a field of your page, and put `CYLSearchComponent({ searchView: view })` over the page it covers inside a `Stack` (`CYLSearchView.ets:1997-2002`, example `MaterialSearch.ets:298`). Open with `view.showSearch()` (1519); close with `closeSearch()` (1560). C.
5. **Give it a context.** `installInView(context)` (1497) or `showSearchIn(context)` (1509); the component also calls it in `aboutToAppear` (2035). Without a context the suggestion cache is not built (`rebuildCache` returns at 1874) and accessibility announcements are skipped (1814). Example calls it explicitly: `MaterialSearch.ets:161`. C.
6. **Back handling is the page's job.** Wire `NavDestination().onBackPressed(() => view.handleBackPress())` (`handleBackPress` at `CYLSearchView.ets:1725`, example `MaterialSearch.ets:306`, `Ports.ets:120`); the component handles key code 2070 on key-up (2351). C. Root-tab overlays are not wired in the example (`SearchExample.ets`, U effect).
7. **Delegate contract.** `searchViewDidSubmitText` returns `true` when handled (view stays open) and `false` to let `closesOnSubmit` (default true) close it (`CYLSearchView.ets:499-502, 825`). `searchViewUpdateResults` fires on every change including "" and on open (532-535, 1547). C.
8. **Suggestions and history.** Set `view.suggestions`; default style is tags folded to 2 rows (`suggestionStyle = tags`, `suggestionsFoldedRowCount = 2`, 710, 1028). Submitted queries are cached by `suggestionCachePolicy` (default `database`, other values used in the example: `userDefaults`, `none`; 908, `SearchController.ets:79`, `SearchExample.ets:100`) under `suggestionCacheName` (default `"CYLSearchView"`, 909); set the policy and name before relying on the store, because each setter rebuilds it (1237-1252) and a custom `suggestionCache` or `useMirroredSuggestionCache` must be set after them (798, 1620). C.
9. **Results and refresh.** Provide `resultsDataSource` (two required functions, `CYLSearchView.ets:641-650`); optional `refreshHandler` adds pull to refresh and you must call `endRefreshing()` on every completion path (1344-1355, 1674). For your own list use `CYLSearchView.setRefreshHandler(handler, scroller)` and draw it inside `CYLSearchRefreshComponent` with the same scroller (1682, 2370). Clear handlers when the page goes away (`SearchExample.ets:107-110`). C.
10. **Reserved and special.** The tag text "Text that you copied" (`cyl_search_copiedText`) is reserved: it appears first when `showsCopiedTextTag = true`, the field is empty and `copiedText` is not blank; the page must read the clipboard itself and set `copiedText` (726-735, 1915). `tagGestureActive` is the tag-drag lock: a host scroller inside `contentView` should bind `enableScrollInteraction(!searchView.tagGestureActive)` (745-749). C.
11. **Deprecated.** `CYLMenuFoldControl*` enums/class exported from this package (378-432) and `dimmingColor` (1194-1204) are deprecated; use `suggestionsTagView.foldControl` and `scrimColor`. C.
12. **Threading.** All members are UI-thread ArkUI state (`@Trace`); the code never creates workers. The database-backed cache loads in the background and calls back into `refilter` (1877-1881). U beyond that comment.
13. **Resources.** The component refers to `$r('app.string.cyl_search_*')` (`CYLSearchView.ets:802, 2091, 2170, 2272, 2454`) and the library carries those names; 29 of 32 locales only translate 7 keys, so most UI text is English outside ja_JP, zh_CN, zh_TW (section 2.2). C. Whether `app.string` resolves for a consumer that is not the main HAP (for example an HSP) is U.
14. **Animations are not bundled.** `cylsearch` plays no animation by itself: the app must register engines before any item shows (`EntryAbility.ets:14-16`, `CYLExampleAnimationViews.ets:23-34`). The example registers Lottie, PAG, Rive, GIF, SVGA and the placeholder animators. C.
15. **Plain-value hosts.** `new CYLSearchViewSettings(view, loadImage)`, `apply(record)`, `state()` for bridges (`CYLSearchView.ets:2623-2737`); supported keys listed in 2644-2652. C.
16. **Emulator.** On an x86_64 emulator use target `emulator` (`-p module=entry@emulator`): Rive and PAG are unavailable there because their .so files are arm64-v8a only (`entry/build-profile.json5:6-19`). C.
17. **Permissions.** The library needs none. The example's Voice sample requests `ohos.permission.MICROPHONE` (`entry/src/main/module.json5:15-21`) and the recognizer is fixed to zh-CN / CN (`SpeechRecognizer.ets:37-41`). C.
18. **Search bar API seen in use** (declared in other files; use is C, declarations are hand-offs): `CYLSearchBarView` with `applyNavigationFieldStyle()`, `applyPreset(CYLSearchBarPreset.navigationField)`, `placeholder`, `delegate`, `pushesOnTap`, `onFirstLevelTap`, `focusesOnAppear`, `searchButtonStyle`, `addItem(CYLSearchBarItem)`, `showKeyboard()`, `hideKeyboard()`, `setText(text, notify)`, `CYLSearchBarView.editingBar(placeholder, button)`; components `CYLSearchBarComponent`, `CYLSearchNavigationPage`, `CYLSearchNavigationTitleBar`, `CYLSearchRefreshButton`; tag style `CYLSearchTagListStyle` (`DemoAppearance.ets:34`, `DemoTagMenu.ets:82-85`). The example's string tab ids and the route names live in `DemoCommon.ets:46-70`.

## 4. Hand-offs

- Other area (the rest of `harmonyos/cylsearch/src/main/ets`: `CYLSearchBarView.ets`, `CYLSearchResources.ets`, `CYLSearchPageLoad.ets`, `CYLSearchTagListStyle`, `Index.ets`): public API of `CYLSearchBarView`, `CYLSearchBarItem`, `CYLSearchResources.localizedString/suggestionCache/observeHistory/announceHistoryChange`, `CYLSearchSuggestionCachePolicy`, `CYLSearchURLCompletion`, `cylSearchLookColor`, `CYLSearchBarViewDelegate` methods (e.g. `searchBarViewShouldBeginEditing`, `searchBarViewDidTapWhileNotEditable`, `searchBarViewDidSelectSearch`).
- `harmonyos/cylsearch/oh-package.json5` and `harmonyos/cylsearch/build-profile.json5`, `harmonyos/build-profile.json5` (SDK 6.0.1(21)), `harmonyos/oh-package.json5`: dependency versions and SDK pinning belong to the build note.
- Other area (rest of `harmonyos/entry/src/main/resources`: locales it, ja_JP, ko, ms, nb, nl, pl, pt_BR, ro, ru, sk, sv, th, tr, uk, vi, zh_CN, zh_TW, media, rawfile such as `CYLTabBarConfiguration.json`, `discover/*.json`, `contacttags/*.json`, `svga/*.svga`): confirm which entry locales translate the 89 entry keys; this note only shows ar..id carry 4 keys each.
- `harmonyos/scripts/host-logic-test.mjs` and the pure logic block of `CYLSearchView.ets` (lines 47-315): the Node test that mirrors it; check it covers every helper listed in 2.1.
- `docs/` notes cited by comments (`docs/instructions/example-demos.md`, `docs/search-core-merge.md`, `docs/task-log.md`, `docs/animated-icon-component.md`): not read; rules 1-14 of example-demos are referenced from `DemoBackdrop.ets` and `DemoTagMenu.ets`.
- Skill `cyl-tabbar-integration` (in `.agents/skills/`, if present): the example's `Index.ets` tab configuration (`CYLTabBarConfiguration.configurationWithRawFile`, `imageResolver`, `CYLPlusButton` with `imageSize 56` and `selectable true`, `CYLTabBarStyleType`) is a HarmonyOS usage of that rule.
- Skill `cyl-plus-button`: the plus button on HarmonyOS uses `cyl_plusButtonOverhang` and `CYL_PLUS_OVERHANG` so scrolling lists end that much lower (`DemoCommon.ets:320-332`, lists use `contentEndOffset(CYL_PLUS_OVERHANG)`).
- Skill `cyl-api-map`: add the HarmonyOS public symbols of `CYLSearchView.ets` (list in 2.1 and facts 4-11).
- Skill `cyl-docs`: the integration steps (facts 4-9) and the emulator note (fact 16) are candidates for the HarmonyOS integration doc.
- Skill `cyl-verify`: HarmonyOS build targets (`default`, `ohosTest`, `emulator`, `emulatorTest` build mode) from `entry/build-profile.json5`; nothing here was built.
- Defect leads for a fix list (all in section 2): closeSearch completion after a superseded close; launch-view flag not reset; debug `hilog` lines in the component; case-sensitive keyword filter in the Search controller demo; `promptForNewTag` dialog without a text field; hard-coded zh-CN recognizer; 29 library locales with 7 keys and demo strings inside the library resources; Back on a root tab does not close an overlay search.
