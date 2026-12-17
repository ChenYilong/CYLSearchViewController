> **UNVERIFIED.** Static reading of commit e2b43c20 on 2026-12-16 by a subagent; nothing was built, run or tested. Claims are the subagent's own and unchecked unless marked "checked in source".

# Android area notes (android/merged and vendored folders)

## 1. Purpose and public API

`android/merged` is a Gradle (Kotlin DSL) multi-module build. It ports the iOS CYLSearchViewController to Android as the library module `:cylsearch` (package `com.cyl.search`), with an example app `:app` (`com.cyl.search.example`), three vendored-source search modules and four sample modules. (checked in source: `android/merged/settings.gradle.kts`)

Architecture of the core (checked in source):
- `CYLSearchView : FrameLayout` is a page overlay with a delegate `CYLSearchViewDelegate` and a data source `CYLSearchViewDataSource`. It replaces the earlier fragments `CYLSearchController` and `CYLSearchResultsViewController`. iOS `CYLSearchController` maps to `CYLSearchView` (alias table in `android/merged/scripts/api-alignment.py`).
- `CYLSearchBarView : FrameLayout` is the configurable bar (iOS `CYLSearchBar`). Delegate: `CYLSearchBarViewDelegate` (about 20 optional methods).
- `CYLSearchListView` (iOS `CYLSearchTableViewController`): a `RecyclerView` with the bar as first item.
- `CYLSearchNavigationBar : Toolbar` holds the bar; `CYLSearchBarPreset` enum lives in the same file.
- `CYLSearchBarAppearance` (merged default style), `CYLSearchViewSettings` (plain-value map, used by the Flutter and React Native bridges).
- Page-load support for web views: `CYLSearchPageLoadState` (pure state machine) and `CYLSearchPageLoadCoordinator` (drives field, progress HUD, error page, pull to refresh). Enum `CYLSearchPageLoadPhase` = Idle, Loading, Finished, Failed.
- Suggestion history: `CYLSearchSuggestionCachePolicy` (None, Database, UserDefaults, SandboxFile, `named()`), interface `CYLSearchSuggestionCache`, `CYLSearchMirroredSuggestionCache`, internal `CYLSearchSuggestionStore` (SQLite `cyl_search_suggestions.db` v1 table `queries`; SharedPreferences "CYLSearchSuggestionCache"; JSON file `files/CYLSearchViewController/suggestions-<name>.json`; max 20), internal `CYLSearchHistorySignal` (process-wide observers).
- Animated search icon engines: Lottie, GIF, Rive, PAG, SVGA. The core adds no animation library; the app does. `CYLSearchIconEngines.kt`, `CYLSearchIconFrames.kt` (24 frames, 1.2 s loop, cache 4).
- Tag lists come from the sibling library CollectionViewClassifyMenu (`com.cyl.classifymenu`), placeholders and HUD from CYLTableViewPlaceHolder (`com.cyl.placeholder`, `com.cyl.refresh`), tab bar and item view from CYLTabBarController. The QMUI_iOS port in the bar and view is MIT (`cylsearch/LICENSE.QMUI`).

Key public properties of `CYLSearchView` (checked in source, `CYLSearchView.kt`): `searchBarView`, `suggestions`, `suggestionFilter`, `filteredSuggestions`, `suggestionStyle` (List or Tags; default Tags), `suggestionCachePolicy` (default Database), `suggestionCacheName` ("CYLSearchView"), `suggestionCache`, `showsSuggestionsForEmptyQuery`, `showsSuggestionsLaunchView`, `launchView`, `resultsDataSource`, `resultsTableView`, `searchResults`, `refreshHandler`, `isSearchOpen`, `isActive`/`setActive`, `animationDuration` (0.25), `scrimColor` (`dimmingColor` is a deprecated alias), `pageBackgroundColor`, `noResultsText`, `highlightsResultMatches`, `clearsQueryOnClose`, `closesOnSubmit`, `supportsSwipeToDismissSearch`, `alwaysShowsSearchResultsController`, `snapsHeaderSearchBar`, `resultsHeaderTitleProvider`, `suggestionCacheFooterTitle`, `showsCopiedTextTag`, `emptyView`/`showEmptyView`/`hideEmptyView`, `installSearchBar(recyclerView)`, `installInView`, `showSearch(...)`, `closeSearch(animated, completion)`, `attachToMenuItem`, `clearSuggestionCache`, `addHistoryDidChangeListener`. Companion: `emptyPlaceholder`, `setRefreshHandler` (2 overloads), `beginRefreshing`, `endRefreshing`, `isRefreshing`.

Key public API of `CYLSearchBarView` (checked in source): text and field (`text`, `placeholder`, `fontSize`, `fieldHeight` 36, `contentInsets` 12/6/12/6, `fieldCornerRadius`, `fieldBorder*`, `searchIcon`), items (`items`, `itemViews`, `addItem`, `insertItem`, `removeItem`, `removeAllItems`, `setItems(maps)`, `selectedItem`), search button (`showsSearchButton`, `searchButtonStyle` default Icon, `searchButtonTitle`, `searchButtonHandler`, `searchButtonItem`, `setSearchButtonLook`), URL field (`isLoading`, `selectsAllOnFocus`, `applyURLFieldInput()`, `submittedAddress`), cancel (`showsCancelButton`, `showsCancelButtonWhenEditing`, `cancelButtonTitle`, `cancelButtonFont(Size)`, margins providers), back/forward buttons, `mode` (Single or Multiple with `searches`, `minimumTextLength` 3), `embedInToolbar`, `showBackButton`/`hideBackButton`/`setBackButtonProgress`, `onFirstLevelTap`, `pageDepth`, `focusesOnAppear`, `dismissesKeyboardOnOutsideTouch` (default true), `pinToKeyboard(container)`, `applyPreset`, `saveFieldLook()`. Companion factories: `editingBar`, `backgroundImage`, `textFieldBackgroundImage`, `defaultSearchIcon`.

`CYLSearchBarItem` model (checked in source): `iconItem`, `textItem`, `divider`, `fromMap` (bridges), `AUTOMATIC_CORNER_RADIUS` (-1), `CAPSULE_CORNER_RADIUS` (1000). Items render as `CYLSearchBarItemButton`, which extends `CYLTagButton` from classifymenu.

iOS parity: class names `CYLSearchBar`, `CYLSearchController`, `CYLSearchControllerDelegate`, `CYLSearchTableViewController` are renamed to `CYLSearchBarView`, `CYLSearchView`, `CYLSearchViewDelegate`, `CYLSearchListView`. Tables are generated by `android/merged/scripts/api-alignment.py` (iOS to Android, output `docs/android-api-alignment.md`, score = (DONE + N/A) / rows) and `android/merged/scripts/ios-alignment.mjs` (Android to iOS, output `docs/ios-api-alignment.md`, section A cylsearch, section B classifymenu from `.cyl-deps`). Neither script was run.

## 2. Build, versions, publishing

Files read in full: `build.gradle.kts` (23 lines), `settings.gradle.kts` (106), `gradle.properties` (32), `gradle/libs.versions.toml` (54), `gradle/wrapper/gradle-wrapper.properties` (7), `.gitignore` (7), module build files.

- Versions (checked in source, `libs.versions.toml`): AGP 9.2.1, Kotlin 2.2.20, Gradle wrapper 9.4.1, compileSdk 35, minSdk 23, targetSdk 35 (app), Java 17. appcompat 1.7.0, fragment 1.8.5, material 1.12.0, constraintlayout 2.2.0, recyclerview 1.3.2, cardview 1.0.0, viewpager 1.0.0, viewpager2 1.0.0, core-ktx 1.13.1, activity 1.9.3, customview 1.1.0, swiperefreshlayout 1.1.0, json 20240303, robolectric 4.14.1, junit 4.13.2, androidx-test-core 1.6.1, lottie 6.6.2, svgaplayer 2.6.1; `cyldeallocblockexecutor` is a JitPack commit hash.
- `gradle.properties`: `android.useAndroidX=true`, `nonTransitiveRClass=false`, `android.builtInKotlin=false`, `android.newDsl=false`, jvmargs `-Xmx3g`; pins `cyl.tabbar.commit`, `cyl.classifymenu.commit`, `cyl.placeholder.commit` plus tags for tabbar 1.101.1, harmony 1.101.2, ios 1.101.1. Repositories: google, mavenCentral, JitPack restricted to `com.github.yyued`, `com.github.ChenYilong`, `com.github.ChenYilong.CYLDeallocBlockExecutor`; mode FAIL_ON_PROJECT_REPOS.
- Modules (`settings.gradle.kts`): `:cylsearch`, `:app`, `:search-lapism`, `:search-materialsearchview`, `:search-multisearchview`, `:sample-materialsearchview`, `:sample-multisearchview`, `:sample-yechaoa`, `:sample-reveal`. Sibling projects come from a shallow, sparse, blob-filtered `git fetch --depth 1` into `.cyl-deps/` (10 minute timeout, one retry, HTTP/1.1): `:tabpages`, `:cylutils`, `:cylbadge`, `:cylanimateditem`, `:cyltabbar` from CYLTabBarController `Example-Android/<name>`; `:classifymenu` from CollectionViewClassifyMenu `android/merged/library`; `:placeholder` from CYLTableViewPlaceHolder `android/placeholder`; `:placeholder-refresh` from `android/merged/library`. Local override: `-Pcyl.tabbar.dir`, `-Pcyl.classifymenu.dir`, `-Pcyl.placeholder.dir` or env `CYL_TABBAR_DIR`, `CYL_CLASSIFYMENU_DIR`, `CYL_PLACEHOLDER_DIR`. Consequence: building needs network access to GitHub unless overridden. `.cyl-deps` does not exist in this checkout.
- Root `build.gradle.kts` substitutes `io.github.chenyilong:cyl-animated-item` with `:cylanimateditem` and `cyl-badge` with `:cylbadge`, except when `cylPublish=true`.
- Publishing (`cylsearch/build.gradle.kts`, 158 lines): group `io.github.chenyilong`, artifactId `cyl-search-view-controller`. Version: `-PcylVersion`, else podspec `s.version` read from `../../CYLSearchViewController.podspec` (relative to the Gradle root), else `0.0.0-SNAPSHOT`. With `-PcylPublish=true` project dependencies are swapped for `io.github.chenyilong:classifymenu:1.0.4`, `cyltableviewplaceholder:0.1.0`, `cyltableviewplaceholder-refresh:0.1.0`. PGP signing only when env `SIGNING_KEY` and `SIGNING_PASSWORD` exist. Repositories: local `build/repo` and `staging-deploy` (zipped by `scripts/publish-android.sh`, not read here). Javadoc jar carries `docs/android-api-alignment.md`. POM: MIT plus Apache-2.0 (Material icons).
- Dependencies of `:cylsearch`: `api` classifymenu, placeholder, placeholder-refresh, fragment-ktx, recyclerview; `implementation` appcompat, core-ktx; tests junit, robolectric, androidx-test-core. Robolectric dependency repo is set to a Google Maven Central mirror because Central returned HTTP 429 to CI runners (comment in the build file).
- `:app` (71 lines): kapt for the MultiSearchView data binding; applicationId `com.cyl.search.example`, versionCode 1, versionName 1.0; depends on `:cyltabbar`, svgaplayer, lottie, `:cylsearch`, the four samples, material. Manifest: allowBackup false, cleartext false, `enableOnBackInvokedCallback`, MainActivity launcher, Launch theme.
- Vendored-source modules: `search-lapism` (viewBinding, srcDirs into `android/lapism-search`), `search-materialsearchview`, `search-multisearchview` (dataBinding + kapt), `sample-materialsearchview` (extra `res` with themes), `sample-multisearchview`, `sample-yechaoa` (viewBinding), `sample-reveal` (independent implementation of android-cjj behaviour because upstream has no license). Their `merged` content is only build files, manifests and theme resources; sources live in the vendored folders. Sample themes `cyl_merged_themes.xml` (values and values-v35) opt out of edge-to-edge on v35.

## 3. File-by-file map

Line counts from `wc -l` equal the lines read for every file under "read in full". Exceptions are listed under section 8.

### Gradle, scripts, licences (android/merged)
| Path | Role | Lines |
|---|---|---|
| `build.gradle.kts` | root plugins apply false, substitutions | 23 |
| `settings.gradle.kts` | modules, `.cyl-deps` fetch | 106 |
| `gradle.properties`, `gradle/libs.versions.toml`, `gradle/wrapper/gradle-wrapper.properties`, `.gitignore` | config | 32, 54, 7, 7 |
| `scripts/import-ios-resources.py` | copies iOS bundle PNGs to `res/drawable-xhdpi`, generates `cyl_search_strings.xml` for en, ja, zh-Hans (`values-b+zh+Hans`), zh-Hant | 51 |
| `scripts/api-alignment.py` | iOS to Android API table | 345 |
| `scripts/ios-alignment.mjs` | Android to iOS API table, MANUAL map | 357 |
| `cylsearch/NOTICE`, `ICON-SOURCES`, `LICENSE.QMUI`, `LICENSE.placeholder-third-party` | notices | read |
| `cylsearch/LICENSE.material-design-icons` (201 lines) and `src/main/resources/META-INF/cylsearch/{LICENSE,NOTICE,...}` copies | listed only | not opened |

### cylsearch main Kotlin (`android/merged/cylsearch/src/main/kotlin/com/cyl/search/`, 15 files, all read in full)
| File | Lines | Role and key types |
|---|---|---|
| `CYLSearchView.kt` | 2203 | `CYLSearchView`, `CYLSearchViewDelegate`, `CYLSearchViewDataSource`, `CYLSearchSuggestionCell`, `CYLLineBreakMode`, `CYLSearchSuggestionStyle`; private `CYLRefreshContainer` wraps a scroll view in `CYLRefreshLayout`; back via `OnBackPressedCallback` (predictive back), window insets, state save and restore |
| `CYLSearchBarView.kt` | 4567 | the bar, 13 enums, `CYLSearchBarViewDelegate`, `CYLSearchBarItem`, `CYLSearchBarItemTextAttributes`, internal `CYLSearchBarItemButton`, `CYLTrailingGroup`, `CYLFieldLayout`, `cylSearchEditorAction` |
| `CYLSearchBarAppearance.kt` | 189 | defaults: field RGB(187,186,193), dark RGB(58,58,60), tint RGB(0,104,248); `defaultChanges`, `copy()`, `applyTo(bar)` |
| `CYLSearchViewSettings.kt` | 189 | plain-map settings, `showEmptyView(map)`, `state()` |
| `CYLSearchListView.kt` | 351 | list with header bar, footer spacer, `showsSearchBar`, `hidesSearchBarInitially`, `opensSearchViewOnTap`, `settleSearchBar` |
| `CYLSearchPageLoadCoordinator.kt` / `CYLSearchPageLoadState.kt` | 226 / 192 | page-load events: `pageStarted`, `progressChanged`, `pageFinished`, `pageFailed`, `pageLeft`, `addressChanged`, `historyChanged`, `retry`, `beginRefreshing` |
| `CYLSearchLoadProgressHUD.kt` | 46 | progress HUD |
| `CYLSearchIconFrames.kt` / `CYLSearchIconEngines.kt` | 76 / 62 | icon animation |
| `CYLSearchBarEmbedByDefault.kt` | 67 | bar embedding default |
| `CYLOutsideTouchWindowCallback.kt` | 22 | outside-touch keyboard dismiss |
| `CYLSearchHeaderSnapper.kt` | 114 | internal, used by `CYLSearchView.setSnapsHeader` |
| `CYLSearchResources.kt` | 393 | `imageNamed`, `imagePNGData`, `localizedString`, cache stores, history signal |
| `CYLSearchTagListStyle.kt` | 201 | `applyDefaults`, `applyBackgroundStyle`, `applyGrid`, `tagCornerRadius`, `styleCustomizer`, `tagBackgroundStyle` |
| `CYLSearchTagListHeader.kt` | 50 | tag list header |
| `CYLSearchURLCompletion.kt` | 85 | `completedURL`, `addressFor`, default engine `https://www.google.com/search?q={query}` |
| `CYLSearchResultsComponent.kt` | 122 | internal `CYLSearchEmptyViewSlot`, `CYLSearchResultHighlight` |
| `CYLSearchNavigationBar.kt` | 125 | `CYLSearchNavigationBar`, `holding(...)`, `STANDARD_HEIGHT=56`, `CYLSearchBarPreset` |
| `CYLSearchCopiedText.kt` | 39 | clipboard tag |

### cylsearch resources (read)
- `res/values/cyl_search_strings.xml` (90 lines, 84 keys, generated from iOS), `cyl_search_page_load_strings.xml`, `cyl_search_launch_sections_strings.xml`, with ja, zh-Hans, zh-Hant variants. The key sets of the four locale strings files are identical (checked by sorted-key diff). The strings file also holds demo strings (`cyl_demo_*`, `cyl_styles_*`, `cyl_controller_*`) that ship in the library.
- 8 vector or bitmap drawables `cyl_search_ic_{arrow_back,clear,close,mic,refresh,search,submit,camera}.xml` read. Binary assets listed by name only: 43 `cyl_search_*.png` in `drawable-xhdpi` plus mdpi/xxhdpi variants of `cyl_search_camera_viewfinder` and `cyl_search_magnifier`; `src/main/assets/CYLSearchIcon.{gif,json,riv,svga}`. `CYLSearchIcon.json` is 1854 bytes (one line, `wc -l` 0).

### cylsearch tests (`cylsearch/src/test/kotlin/com/cyl/search/`, 34 files, 5574 lines in total, Robolectric, mostly `@Config(sdk=[34])`)
Read in full (19): `CYLSearchBehaviorTest` (425), `CYLSearchSuggestionCacheTest` (231), `CYLSearchLaunchSectionsTest` (287), `CYLSearchViewSettingsTest` (174), `CYLSearchBarItemTest` (287), `CYLSearchPageLoadCoordinatorTest` (246), `CYLSearchPageLoadStateTest` (248, plain JUnit, no Robolectric), `CYLSearchMergePhase5Test` (335), `CYLSearchMergePhase5bTest` (202), `CYLSearchBarQMUIPortTest` (291), `CYLSearchViewQMUIPortTest` (277), `CYLSearchControllerAlignmentTest` (277), `CYLSearchTagListStyleTest` (161), `CYLSearchBarSearchButtonTest` (161), `CYLSearchBarFirstLevelTest` (152), `CYLSearchListViewTest` (150), `CYLSearchBarURLFieldTest` (150), `CYLSearchFoldControlTest` (131; native graphics, 420 dpi), `CYLSearchBarTrailingGroupTest` (132), `CYLSearchBarFocusesOnAppearTest` (136).
Test function names only (bodies NOT read): `CYLSearchViewEmptySearchButtonTest` (84), `CYLSearchIconEnginesTest` (63), `CYLSearchNavigationBarInsetTest` (70), `CYLSearchBarEditingBarTest` (62), `CYLSearchBarMultipleModeBackTest` (41), `CYLSearchBarDefaultColorsTest` (106), `CYLSearchURLCompletionTest` (90), `CYLSearchBarBackForwardButtonsTest` (93), `CYLSearchBarEmbedInToolbarTest` (122), `CYLSearchBarSearchButtonLastTest` (39), `CYLSearchCopiedTextTest` (98), `CYLSearchMirroredSuggestionCacheTest` (91), `CYLSearchBarHardwareEnterTest` (78), `CYLSearchBarFlatLookTest` (47), `CYLSearchBarNavigationFieldStyleTest` (37).

What the tests cover (checked in source for the read ones): suggestion filter (case and diacritic insensitive), submit and close, Multiple mode, localization (zh-Hans "取消"), refresh API, every cache policy and history signal across views, launch view and sections, fold control (2 rows, tail chevron), settings map round trip, items (add, insert, remove, badge, selectable, `fromMap`), search button styles and 28 dp capsule, URL field and stop button, page-load state orders and coordinator views, first-level toolbar embedding with back button progress, `focusesOnAppear`, trailing group gaps and 36 dp touch area, list header snapping, window inset handling (view not at window top), empty-view slot, match highlight, predictive back drag and covering page, tag style defaults (Liquid Glass tag background) and dark mode.

### app module (`android/merged/app/src/main/`, 24 Kotlin sources; also 7 test files)
Read in full: `MainActivity` (133), `CYLSearchTabBars` (61), `CYLExamplePage` (150), `contacttags/CYLContactTagServer` (103), `CYLSearchDemoMenuFragment` lines 1-120 of 318, `AndroidManifest.xml` (24).
Not read (declarations listed by grep only): `CYLBackdropPlate` (50), `CYLDemoAppearance` (63), `CYLGradientWavesView` (137), `CYLSearchAddressPageFragment` (114), `CYLSearchBarDemoFragment` (73), `CYLSearchBarStylesFragment` (197), `CYLSearchControllerDemoFragment` (132), `CYLSearchDiscoverFragment` (489), `CYLSearchExampleFragment` (192), `CYLSearchPortsFragment` (447), `CYLSearchShortListFragment` (45), `CYLSuggestionStyleFragment` (92), `contacttags/CYLContactTagsPages` (843), `contacttags/CYLContactTagStore` (271), the rest of `CYLSearchDemoMenuFragment`, all 7 app test files (`CYLGradientWavesViewTest` 65, `CYLBackdropSourceTest` 64, `CYLDemoAppearanceTest` 61, `CYLSearchPortScreensTest` 232, `CYLSearchBarEmbedByDefaultTest` 117, `CYLSearchDiscoverDataTest` 69, `contacttags/CYLContactTagStoreTest` 86), app `res` XML (strings in en, ja, zh-Hans, zh-Hant 36 to 42 lines, themes, launch colors, 10 drawables), and assets JSON (`CYLTabBarConfiguration.json` was read, 48 lines; `CYLTabBarConfiguration_svga.json` 58, `search-discover.json` 95 x4, `contact-tags.json` 403 x4, `.strings`).
Binary assets by name: `assets/tab_{activity,chat,home,list,profile,search}.svga` (unchanged copies of Apache-2.0 icons per `assets/SVGA-NOTICE.md`; origin of the icons is not named upstream), `assets/CYLSearchDiscover.bundle/<lang>.lproj/discover-hot{,@2x,@3x}.png`, `res/drawable-nodpi/cyl_launch_image.png`. `assets/search_camera.json` is 3131 bytes (one line).

Example app structure (checked in source for read files): `MainActivity` builds `CYLTabBarController.tabBarControllerWithConfigurationFile(this, "CYLTabBarConfiguration.json")` (or the `_svga` file when intent extra `CYLDemoTabIconSource` = 2), registers pages in `CYLTabBarPageRegistry`: ids `search`, `examples`, `plus`, `listStyle`, `tagStyle`, `discover`. Debug extras: `CYLDebugStripes`, `CYLDemoTab` (select tab). Shows a 1 second launch picture on cold start. Back handler pops the selected tab's child fragment stack, forwards predictive-back progress to pages that implement `CYLInteractiveBack`. `CYLExamplePage` is the base fragment (toolbar, optional first-level whole-width search bar, gradient plate behind content). `cylTabSearchBar` builds the bar (fieldHeight 46, insets 16/6/16/6, camera item with animation `file:///android_asset/search_camera.json` on the `discover` tab).

## 4. Data flow
- Typing: `CYLSearchBarView` text change, then `CYLSearchView.query` update, then `searchViewTextDidChange`, `suggestionFilter` or built-in diacritic-insensitive contains, then `filteredSuggestions` to list or tag view; with a `resultsDataSource` the results are asked for per query and shown in `resultsTableView`.
- Submit: bar `submit()`, then delegate `searchViewDidSubmitText`, query stored in the cache (trimmed, newest first, blank ignored), `CYLSearchHistorySignal` posts to every attached view of the same cache name, `closesOnSubmit` closes. A tapped tag with `submitsOnSuggestionSelection` reports text change, then submit (`CYLSearchMergePhase5bTest`).
- Page load: web view events go into `CYLSearchPageLoadCoordinator`, which updates `CYLSearchPageLoadState`, the bar text and `isLoading` (search button becomes Stop), a top-bar progress HUD and an error page with Retry.
- Bridges (Flutter, React Native) go through `CYLSearchViewSettings.apply(map)` and `CYLSearchBarItem.fromMap`; an empty map resets every value to the core default (`CYLSearchViewSettingsTest`).
- Localization: strings generated from the iOS bundle by `scripts/import-ios-resources.py`; `CYLSearchResources.localizedString(context, key, language)`.

## 5. Threading and lifecycle
- All view code runs on the main thread. The page-load coordinator, history signal and animated cancel/show toggles post to the main looper (tests use `shadowOf(Looper).idle`).
- The SQLite, SharedPreferences and JSON-file stores are synchronous calls (unverified whether any is invoked off the main thread; not examined for ANR risk).
- History observers are process-wide; tests clear them by reflection (`CYLSearchViewQMUIPortTest`), which suggests observers live as long as views stay attached and are removed on detach (partly checked in source: "a detached view hears nothing", `CYLSearchMergePhase5Test`).
- `CYLSearchView` registers an `OnBackPressedCallback`; a page that covers an open search takes Back first (`CYLSearchViewQMUIPortTest.backGoesToAPageThatCoversTheOpenSearch`).
- `CYLSearchBarView.focusesOnAppear` reacts to attach, visibility and Activity resume, only on second-level pages (`pageDepth` or fragment back stack).
- `CYLContactTagServer` (example) uses a main-thread `Handler.postDelayed` with `cancel()`.

## 6. Platform constraints
minSdk 23 and targetSdk 35; Java 17; Robolectric tests pin sdk 34. Predictive back needs `enableOnBackInvokedCallback` (set in the app manifest). Edge-to-edge handling is done through window insets in `CYLSearchView` (insets are only the part of the system bars that lies over the view, `CYLSearchMergePhase5bTest`). Liquid Glass tag background style is simulated with blur/refraction against a sibling `backdropSource` plate (example rule 7 in `docs/instructions/example-demos.md`, referenced from code comments). The core has no Lottie, Rive, PAG or SVGA dependency; without the library the item view falls back to the static image (`CYLSearchBarItemTest`).

## 7. Vendored upstream copies (listed, not read)
- `android/MiguelCatalan-MaterialSearchView`: vendored upstream sample or library source, consumed by `:search-materialsearchview` and `:sample-materialsearchview`.
- `android/iammert-MultiSearchView`: vendored, consumed by `:search-multisearchview` and `:sample-multisearchview`.
- `android/lapism-search`: vendored, consumed by `:search-lapism` (srcDirs).
- `android/yechaoa-MaterialDesign`: vendored, consumed by `:sample-yechaoa`.
- `android/android-cjj-MaterialSearchView`: vendored for reference; upstream has no license, so `:sample-reveal` is an independent implementation (comment in its build file).
Reason for skipping: third-party code kept for porting and comparison, not CYL-authored; the brief says to list them. `android/README.md` (18 lines) and `android/.gitignore` were seen only in truncated output.

## 8. Mismatches between line counts and lines read
- `app/.../CYLSearchDemoMenuFragment.kt`: 318 lines, only 1-120 read.
- Files in the "not read" lists above were not read in full: that is a gap, not a count mismatch.
- `search_camera.json` and `CYLSearchIcon.json` report 0 lines to `wc -l` because they are one-line files (3131 and 1854 bytes).
- The two `discover-hot*.png` and `.svga` rows in `find | wc -l` show small nonzero "line" counts; they are binary and skipped.

## 9. Defect and doc/code mismatch candidates
All claims are `checked in source` unless stated; line numbers from `grep -n`.
1. `CYLSearchBarView.kt:482` `fontSize` default is 17f, while the KDoc describes 16 in a new bar. The init ends with `applyNavigationFieldStyle()` so effective values differ (radius 18, shadow 0.06, size 16). Intended, but the declared defaults are misleading. checked in source.
2. `CYLSearchBarView.kt:941` `searchButtonStyle` defaults to `Icon`, while the KDoc on `CYLSearchBarSearchButtonStyle` (`CYLSearchBarView.kt:3735`) calls `Text` "The default". Tests confirm Icon (`CYLSearchBarSearchButtonTest.theBarKeepsAnIconButtonByDefault...`). checked in source.
3. `CYLSearchBarView.kt` near line 1326 to 1335: two consecutive KDoc blocks precede `keyboardOverlapHandler`/`pinToKeyboard`, so one KDoc is orphaned. checked in source (reading); not re-verified for exact structure.
4. `focusesOnAppear` KDoc has a TODO about the CYLDeallocBlockExecutor Android dependency being deferred, while `libs.versions.toml` already declares `cyldeallocblockexecutor`. unverified whether the TODO is stale.
5. The library `cyl_search_strings.xml` contains demo-app strings (`cyl_demo_*`, `cyl_styles_*`, `cyl_controller_*`), so the published AAR carries example-only text. checked in source; whether it is intended is unknown.
6. Mojibake in comments of `app/.../contacttags/CYLContactTagServer.kt` lines 14, 15, 17, 42: the ellipsis character shows as `鈥?` (an encoding round trip). Comment-only, no runtime effect seen. checked in source (grep). Also `CYLContactTagsText` status strings may be affected only if the same text is in code; not checked.
7. `CYLSearchBarFocusesOnAppearTest` has no `@Config(sdk=[34])` unlike the other tests, so it runs on the Robolectric default SDK. checked in source.
8. `CYLSearchView.dimmingColor` and several `leadingAccessoryView*`/`trailingAccessoryView*` APIs are `@Deprecated` aliases kept for old names (tests `oldAccessoryNamesForwardToTheOneSlot`, `dimmingColorIsTheScrimAndATapEndsTheSearch`). Not a defect.
9. `CYLSearchBarQMUIPortTest.defaultAppearanceLandsOnTheBar` contains the assertion `assertEquals("search.field", "Search", bar.placeholder?.takeIf{...}?.let{"Search"})`, which proves only that the placeholder is non-empty. checked in source (weak assertion).
10. `CYLSearchViewQMUIPortTest.cleanCache` reaches into `CYLSearchHistorySignal.observers` by reflection to clear process-wide observers left by earlier test classes; flakiness risk if the field is renamed. checked in source.

## 10. Differences from the old notes (docs/learn-codebase/learn-codebase-2026-11-29/)
Only `01-architecture.md` mentions Android (lines 13, 19, 28, 33, 41) and describes `android/merged/cylsearch` with minSdk 23 and "same class names", with `CYLSearchListView` as the controller/table view controller. The current code agrees with that; it adds details the old notes do not state: the aliases iOS `CYLSearchController` to `CYLSearchView` (no longer a Fragment), the `.cyl-deps` sparse checkout, publishing coordinates, the 34 test files. The old notes' wording "same class names" is not fully right: four iOS names are renamed (section 1). I did not compare the other old note files.

## 11. Open leads
1. Read the rest of the app module (about 3,900 lines) and the 15 test bodies not read; none were checked for defects.
2. `scripts/publish-android.sh`, CI workflows that build `android/merged`, and the `docs/android-api-alignment.md` score were not read; confirm what the current alignment score is.
3. Check whether the unread META-INF `LICENSE`/`NOTICE` copies in `cylsearch/src/main/resources/META-INF/cylsearch/` equal the top-level files in `cylsearch/` (a diff was attempted, not completed).
4. The build depends on three pinned commits fetched from GitHub; check that the pinned commit hashes in `gradle.properties` still exist on the remotes and match the `cylPublish` Maven versions (classifymenu 1.0.4, placeholder 0.1.0).
5. Examine whether `CYLSearchSuggestionStore` SQLite and file I/O are called on the main thread (see section 5).
6. Decide whether to drop demo strings from the library resources (defect candidate 5).
