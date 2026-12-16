> **UNVERIFIED.** Static reading of commit e2b43c20 on 2026-12-16 by a subagent; nothing was built, run or tested. Claims are the subagent's own and unchecked unless marked "checked in source".

# React Native package (`CrossPlatform/react-native-cylsearch`)

Area scope: the whole package directory (library sources, iOS and Android bridges, the example app, jest tests, tooling). Old snapshot consulted for orientation only: `docs/learn-codebase/learn-codebase-2026-11-29/notes/06-rn-library.md` and `08-example-rn.md`.

## 1. Identity, versions, layout

| Item | Value | Where |
| :--- | :--- | :--- |
| npm package name | `cyl-search-view-controller-react-native` (README says it follows the iOS pod name since 2026-12-08 and "was never published as `react-native-cylsearch`") | `CrossPlatform/react-native-cylsearch/package.json`, `README.md` |
| Version | `0.1.0` | `package.json` (also feeds the podspec version and git tag `v0.1.0`) |
| Directory name | still `react-native-cylsearch` (so the example's name is `react-native-cylsearch-example`, bundle id `cylsearch.example`, app name `CylsearchExample`) | `example/package.json`, `example/app.json` |
| CocoaPods pod | `Cylsearch` (not the npm name) | `Cylsearch.podspec` |
| Codegen name | `CylsearchViewSpec`, type `all`, Android Java package `com.cylsearch`, 5 iOS component classes | `package.json` `codegenConfig` |
| Android namespace | `com.cylsearch`; `minSdkVersion 24`, `compileSdkVersion 36` (library default; the example app uses 37) | `android/build.gradle`, `example/android/build.gradle` |
| React Native / React | RN `0.88.0`, React `19.3.0` (dev deps); peer deps `react: *`, `react-native: *` | `package.json` |
| TypeScript / Node / Yarn | TS `^6.0.3`, Node `v24.22.1` (`.nvmrc`), Yarn `4.18.1` (vendored release), `nodeLinker: node-modules`, `enableScripts: false` | `package.json`, `.nvmrc`, `.yarnrc.yml` |
| Scaffold | create-react-native-library `0.64.0`, `fabric-view`, `kotlin-objc`, tools eslint/jest/lefthook/release-it/vite | `package.json` `create-react-native-library` |
| Native core (iOS) | pods `CYLSearchViewController`, `CollectionViewClassifyMenu`, `CYLAnimatedItem` (no versions in the podspec; the example Podfile pins ClassifyMenu tag `1.0.0` and CYLTableViewPlaceHolder commit `97b6093b`, the core by `:path`) | `Cylsearch.podspec`, `example/ios/Podfile` |
| Native core (Android) | `api "io.github.chenyilong:cyl-search-view-controller:0.1.3"`, `androidx.appcompat:appcompat:1.7.0`, `react-android`; inside the repo the example substitutes it with the `android/merged` composite build | `android/build.gradle`, `example/android/settings.gradle` |

Build output not in the checkout: `lib/` (bob output: `module` ESM + `typescript` declarations, `main` is `./lib/module/index.js`, `types` `./lib/typescript/src/index.d.ts`); `ios/generated` and `android/generated` (codegen). `package.json` `exports` has a custom condition `cyl-search-view-controller-react-native-source` that makes jest, Metro, vite and `tsc` read `src/index.tsx` directly.

Leftovers (unverified relevance): `tsconfig.json` `customConditions` still lists `react-native-cyltabbar-source` (a sibling package's condition; also set in `example/metro.config.js`); `package.json` `files` lists `cpp` and `react-native.config.js`, neither exists at the package root; `turbo.json` inputs mention `nitro.json`, `cpp` (scaffold defaults).

## 2. Public TypeScript API (all re-exported from `src/index.tsx`, 1251 lines)

Five React components, each a thin wrapper over a codegen native component:

| Component (JS) | Native component name | Spec file | iOS class | Android manager / view | Native core class |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `CYLSearchView` | `CylsearchView` | `src/CylsearchViewNativeComponent.ts` | `ios/CylsearchView.mm` | `CylsearchViewManager.kt` / `CylsearchView.kt` | `CYLSearchView` (full search page, open from the start) |
| `CYLSearchBarView` | `CylsearchBarView` | `src/CylsearchBarViewNativeComponent.ts` | `ios/CylsearchBarView.mm` | `CylsearchBarViewManager.kt` / `CylsearchBarView.kt` (+ `CylsearchBarOptions.kt`, `CylsearchSubmitGate.kt`) | `CYLSearchBarView` (+ `CYLSearchNavigationBar` on iOS, a `Toolbar` + `embedInToolbar` on Android) |
| `CYLSearchListView` | `CylsearchListView` | `src/CylsearchListViewNativeComponent.ts` | `ios/CylsearchListView.mm` | `CylsearchListViewManager.kt` / `CylsearchListView.kt` | iOS: `UITableView` + header `CYLSearchBarView` + `CYLSearchView`; Android: core `CYLSearchListView` + `CYLSearchView` |
| `CYLTagListView` | `CylsearchTagListView` | `src/CylsearchTagListViewNativeComponent.ts` | `ios/CylsearchTagListView.mm` | `CylsearchTagListViewManager.kt` / `CylsearchTagListView.kt` | CollectionViewClassifyMenu `CYLTagListView` + `CYLSearchTagListStyle` |
| `CYLPlaceholderView` | `CylsearchPlaceholderView` | `src/CylsearchPlaceholderViewNativeComponent.ts` | `ios/CylsearchPlaceholderView.mm` | `CylsearchPlaceholderViewManager.kt` / `CylsearchPlaceholderView.kt` | CYLTableViewPlaceHolder `CYLPlaceholderView` |

Wrapper behavior (checked in source, `src/index.tsx`):
- All wrappers pass `colorScheme` from `useColorScheme()`. iOS applies it as `overrideUserInterfaceStyle`; every Android manager has a no-op `setColorScheme` (views follow the activity DayNight theme).
- `CYLSearchBarView` (line ~791): defaults `embedsInNavigationBar` to true unless `editingBar` or `mode === 'multiple'` (tests in `embedsInNavigationBar.test.tsx`); sends `showsBackForwardButtons=false`, `canGoBack/Forward=true`, `backForwardButtonStyle='flat'`, `cancelButtonStyle='text'`, `searchEngineURLTemplate=` Google template, `urlFieldInput=false`, `selectsAllOnFocus ?? urlFieldInput`, `isURLField ?? urlFieldInput`, `isLoading=false`. Splits the 44 "option" keys (`CYL_SEARCH_BAR_OPTION_KEYS`) out of the props into one `optionsJSON` string (insets as `[top,left,bottom,right]`; empty string when none), turns `items` into `itemsJSON` (handlers removed, insets/sizes/offsets re-ordered by `wired()`), `leadingView`/`trailingAccessoryViews`/`appearanceStyle`/`cancelButtonFont`/`searchButtonItem` into `*JSON` strings, margins into number arrays. Deprecated aliases (`leadingAccessory`, `trailingAccessory`, `showsLeadingAccessory`, `showsTrailingAccessory`, `appearance`) forward through `cylBarForwards`. `usesDefaultAppearance` merges the app-wide `setCylDefaultSearchBarAppearance()` value captured at creation.
- `CYLSearchView` (line ~670): splits 26 settings (`CYL_SEARCH_VIEW_SETTING_KEYS`, asserted to be 26 by `searchPage.test.tsx`) into `settingsJSON`; `showsResults` defaults to `results !== undefined`; `suggestionStyle` defaults to `'tags'`; `showsCopiedTextTag` defaults false. Local state: `query` (from `onTextChange`) and `page` (`barBottom`, `listsContent`, `historyJSON` from `onSearchPageChange`). `launchView`/`contentView` are drawn as an absolutely positioned RN `View` over the native view, below `page.barBottom`, only when `Platform.OS === 'android'`. `reportsPage` is true only when `launchView`, `contentView` or `suggestionFilter` is used. `suggestionFilter` and `resultsHeaderTitleProvider` run in JS and their answers are sent inside `settingsJSON` (`suggestionMatches`, `resultsHeaderTitle`, `resultsHeaderQuery`).
- `CYLSearchListView` (line ~1195): `...props` plus `cylListForwards` maps old QMUI names to iOS names (`emptyViewText`->`noResultsText`, `dimmingColor`->`scrimColor`, `launchSuggestions`->`suggestions`, `historyPolicy/Name`->`suggestionCachePolicy/Name`, `onWillShow/DidShow/WillClose/DidClose`->`onWillPresent/...`).
- `CYLTagListView` (line ~916): keeps a `height` state (starts 44) and applies it as `style=[{height}, style]`, updated by the native `onHeightChange` event.

Handles (via `ref`, React 19 ref-as-prop, `useImperativeHandle` with no dependency array):
- `CYLSearchViewHandle`: `setActive`, `closeSearch` (Promise), `showSuggestions`, `dismissSuggestions`, `addQuery`, `removeQuery`, `clearHistory`, `showEmptyView`, `hideEmptyView`, `getState`. Built by exported `cylSearchViewHandle()`; every method is a no-op and `getState` resolves `null` unless `Platform.OS === 'android'` (`supported`, lines ~697 and ~828).
- `CYLSearchBarHandle`: `setActive`, `restartItemAnimation`, `goBack` always forwarded (iOS implements them); `setText`, `submit`, `performFirstLevelTap`, `hideBackButton`, `hideKeyboard`, `setIconified`, `beginNewSearch`, `completeSearch`, `selectSearch`, `getState` gated on Android. Exported builder `cylSearchBarHandle()`.
- `CYLSearchListHandle`: `setActive`, `clearHistory` (both iOS and Android), `showEmptyView`, `hideEmptyView`, `isEmptyViewShowing` (Android only; false on iOS). Builder `cylSearchListEmptyView()`.
- Async "ask" pattern: `cylSearchBarStateRequests<T>()` (in `CYLSearchProps.ts`) hands out increasing request ids, the native view answers with an event carrying the same id (`onBarState`, `onSearchViewState`, `onListState`), `close()` on unmount resolves open questions with null.
- Async submit gate: `shouldSubmitText` (Android only) sets `asksBeforeSubmit`; native holds the submit, sends `onShouldSubmitText`, JS answers with the `approveSubmit` command (`cylSearchBarAnswerSubmit`).

Other exports: `CYLSearchResources` (`suggestionCache(policy,name)`, `image`, `localizedString`), `CYLSearchIconEngines` (names, `available()`, `resolve()`), `CYLSearchSuggestionCache` + policy types, `cylSuggestionCacheSync` (serialises native cache calls against an app-owned store, pushes `setCachedQueries`), web support `CYLSearchURLCompletion` (`hasScheme`, `completedURL`, `address`), `CYLSearchPageLoadState` (+ `CYLSearchPageLoadPhase`), `CYLSearchLoadProgressHUD`, `useCYLSearchLoadState`, constants (`CYL_SEARCH_DEFAULT_SEARCH_ENGINE_URL_TEMPLATE`, `CYLSearchBarCancelButtonStyles`, `CYLSearchBarBackForwardButtonStyles`, `CYL_TAG_TITLE_SINGLE_LINE=1`, `CYL_TAG_TITLE_UNLIMITED=0`), helpers (`cylSplitMatch`, `cylResultsForQuery`, `cylTagSubtitles`, `cylSearchNavigationBarStandardHeight` = 44 iOS / 56 Android), many types. The jest "exports" test asserts the exact component list matches `/^CYL...View$/`: `CYLPlaceholderView, CYLSearchBarView, CYLSearchListView, CYLSearchView, CYLTagListView`.

## 3. File-by-file map

Line counts are `wc -l` of the checkout; "read" = lines I read; all source files were read in full unless the "Read" column says otherwise.

### 3.1 TypeScript library (`src/`)

| File | Lines | Read | Role |
| :--- | ---: | ---: | :--- |
| `src/index.tsx` | 1251 | 1251 | Components, handles, prop types, re-exports |
| `src/CYLSearchProps.ts` | 974 | 974 | Types and pure helpers (JSON encoders, option splitting, settings JSON, request tracker, `cylSplitMatch`, forwards) |
| `src/CylsearchBarViewNativeComponent.ts` | 515 | 515 | Codegen spec: ~100 props, 22 events, 14 commands |
| `src/CylsearchViewNativeComponent.ts` | 303 | 303 | Spec: search page props, 15 events, 11 commands |
| `src/CylsearchTagListViewNativeComponent.ts` | 185 | 185 | Spec: tag list (no commands), 13 events |
| `src/CylsearchListViewNativeComponent.ts` | 193 | 193 | Spec: list + search, 5 commands |
| `src/CylsearchPlaceholderViewNativeComponent.ts` | 24 | 24 | Spec: `placeholderStyle`, `text`, `colorScheme` |
| `src/NativeCylsearchResources.ts` | 29 | 29 | TurboModule spec `CylsearchResources` (4 promise methods); uses `TurboModuleRegistry.get` (not `getEnforcing`) because there is no iOS module |
| `src/CYLSearchResources.ts` | 159 | 159 | JS facade over the TurboModule; every call degrades to empty values when the module is null |
| `src/CYLSearchWebSupport.ts` | 297 | 297 | Pure TS port of Android `CYLSearchURLCompletion` and `CYLSearchPageLoadState` |
| `src/CYLSearchLoadProgress.tsx` | 76 | 76 | `useCYLSearchLoadState`, `CYLSearchLoadProgressHUD` |

### 3.2 Tests (`src/__tests__/`, `src/testSupport/`), run by `yarn test` (jest, preset `@react-native/jest-preset`, custom export condition)

| File | Lines | Covers |
| :--- | ---: | :--- |
| `testSupport/rnMocks.ts` | 35 | Shared mocks: `Platform.OS='android'`, hooks that run once (`useState` returns initial value and a no-op setter, `useEffect`/`useImperativeHandle` no-ops), native components as plain strings |
| `testSupport/installRnMocks.ts` | 20 | Registers those mocks with `jest.mock`/`doMock` for the 5 native component modules |
| `__tests__/index.test.tsx` | 628 | JSON encoders, items, option keys (all 44 keys round trip), forwards of old names, handle builders, state-request matching, default appearance, `cylSplitMatch`, tag subtitles |
| `__tests__/searchPage.test.tsx` | 175 | `CYLSearchView` settings JSON, split, handle commands (26 keys) |
| `__tests__/urlField.test.tsx` | 207 | URL-field props of the bar and address settings of the page |
| `__tests__/webViewSupport.test.ts` | 353 | URL completion and page-load state machine (ported case by case from Android tests, test names are the Android method names) |
| `__tests__/searchIconLoad.test.ts` | 62 | `address()`, change observers, `CYLSearchIconEngines.resolve` |
| `__tests__/resources.test.ts` | 80 | `CYLSearchResources` with and without the native module, `cylSuggestionCacheSync` ordering |
| `__tests__/searchList.test.tsx` | 78 | `cylSearchListEmptyView` |
| `__tests__/backForwardButtons.test.tsx` | 71 | back/forward props pass through |
| `__tests__/cancelStyleCopiedTag.test.tsx` | 81 | `cancelButtonStyle`, `searchEngineURLTemplate`, `showsCopiedTextTag` defaults |
| `__tests__/embedsInNavigationBar.test.tsx` | 26 | `embedsInNavigationBar` default and exceptions |
| `__tests__/exampleLook.test.tsx` | 66 | Imports `example/src/demoAppearance.ts` (colors, waves, flat/Liquid Glass switch) |

The src tree (library, tests, mocks) is about 5,900 lines. All tests are JS-level: they call the function components directly (hooks mocked) and inspect the produced element props. Nothing exercises the native bridges, Fabric codegen, events or commands. There are no native unit tests in this package (the example's Xcode scheme references a `CylsearchExampleTests` target that is not in `project.pbxproj`; see leads). CI (`.github/workflows/ci.yml`, 183 lines) runs lint, typecheck, `yarn test --coverage`, `yarn prepare` (bob), a turbo-cached Android build (JDK 17), an iOS build (macOS, Xcode 26, `RCT_USE_PREBUILT_RNCORE=1`) and a web build of the example (`yarn example build:web`).

### 3.3 iOS bridge (`ios/`, Objective-C++ Fabric `RCTViewComponentView` subclasses; all read in full)

| File | Lines | Role |
| :--- | ---: | :--- |
| `CYLRNSearchSupport.h` | 131 | Imports the Swift headers of the core and its pods (SVGAPlayerLite first, then CYLAnimatedItem, ClassifyMenu, CYLTableViewPlaceHolder, CYLSearchViewController); inline helpers `CYLRNString(s)`, `CYLRNStrings`, `CYLRNFoldControl`, `CYLRNInterfaceStyle`, `CYLRNColor` (`#RRGGBB`/`#AARRGGBB`), `CYLRNInsets`, `CYLRNJSON`, `CYLRNApplySuggestionCache`; declares `CYLRNSquare` |
| `CYLRNSearchSupport.mm` | 36 | `CYLRNSquare`: stroked rounded square accessory (corner 6, border 3, default system blue) with intrinsic size |
| `CYLRNSearchResults.h/.mm` | 17 / 27 | `CYLSearchViewDataSource` shared by search page and list: `results`, optional `resultsQuery`; cell text via `UIListContentConfiguration` |
| `CylsearchView.mm` (+ `.h` 8) | 203 | Page: owns a `CYLSearchView` `installInView:` a container, `closesOnSubmit = NO`, opened in `didMoveToWindow` without animation; maps props; `refreshHandler`/`beginRefreshing` with a `_refreshFromProps` guard; delegate -> `onTextChange`, `onSubmit`, `onSuggestionSelect`, `onSelectResult`, `onClose`; `prepareForRecycle` resets. **No `handleCommand`** and no `settingsJSON`, `ownsSuggestionCache`, `reportsPage`, `handlesNavigationButton`, `showsCopiedTextTag` handling |
| `CylsearchBarView.mm` (+ `.h` 8) | 525 | Bar: wraps `CYLSearchBarView`; optional `CYLSearchNavigationBar` (`navigationBarHoldingSearchBar:showsBackButton:`) when `embedsInNavigationBar`; editing bar swap (`useEditingBar:`), items from `itemsJSON`, multiple-mode searches (`_applyingSearches` suppresses echo events), appearance JSON, margins providers, accessories (`CYLRNSquare`), caches of what was applied so re-renders keep native state; `handleCommand` -> `RCTCylsearchBarViewHandleCommand`; native methods only for `setActive` (show/hide keyboard), `restartItemAnimation`, `goBack` (emits `onBackButtonTap`) |
| `CylsearchListView.mm` (+ `.h` 8) | 306 | Container with `UITableView` (rows), header `CYLSearchBarView` that is non-interactive plus tap gesture that opens the search, and a `CYLSearchView` (results via `CYLRNSearchResults`); `NSNotificationCenter` observer on `CYLSearchResources.historyDidChangeNotification` -> `onHistoryChange`; commands `setActive:animated:` and `clearHistory`; `searchViewWillShow` emits `onWillPresent` and `onUpdateResults("")` |
| `CylsearchTagListView.mm` (+ `.h` 8) | 429 | `CYLTagListView` data source/delegate: titles, ids, selection (multiple), header with clear or refresh (more) button, grid via `CYLSearchTagListStyle applyGridColumns:`, `backgroundStyle` via `applyBackgroundStyleNamed:`, tag images from file paths, editing, rename via `renameRequestHandler`, `respondsToSelector:` trick so the rename icon shows only with `supportsRenaming`, height reporting (`onHeightChange`) |
| `CylsearchPlaceholderView.mm` (+ `.h` 12) | 133 | Maps 52 lower-cased style names to `CYLPlaceholderStyle`, unknown -> `Empty`; builds `CYLPlaceholderView`, centred at content size |

Codegen headers are imported from `react/renderer/components/CylsearchViewSpec/...`. Events are emitted through the generated `*EventEmitter` struct initialisers (`_eventEmitter` checked before use). The podspec sets `s.static_framework = true`, source files `ios/**/*.{h,m,mm,swift,cpp}`, and calls `install_modules_dependencies(s)`.

Not read by iOS (checked with `grep` over `ios/*.mm`, no hit): `optionsJSON`, `settingsJSON`, `preset`, `urlFieldInput`, `isLoading`, `selectsAllOnFocus`, `isURLField`, `searchIconLoadProgress`, `preferredSearchIconEngine`, `searchButtonImage`, `searchButtonLookJSON`, `asksBeforeSubmit`, `onBarState`, `searchEngineURLTemplate`, `cancelButtonStyle`, `showsCopiedTextTag`; list: `opensSearchViewOnTap`, `hidesSearchBarWhenEmptyViewShowing`; tag list: `tagSubtitles`, `titleMaxLines`, `tagCornerRadius`. Consequence: on iOS about 45 bar options, 26 page settings, the URL-field/web-view support, the cancel icon style, search-button look and all Android-only commands are accepted by JS but silently ignored (documented in the TS comments as "Android only so far"). The old 2026-11-29 note already listed `tagSubtitles`, `titleMaxLines` and `hidesSearchBarWhenEmptyViewShowing` as ignored on iOS; still true, and the list is now longer.

### 3.4 Android bridge (`android/src/main/java/com/cylsearch/`, Kotlin, 2,723 lines; all read in full)

| File | Lines | Role |
| :--- | ---: | :--- |
| `CylsearchViewPackage.kt` | 25 | `BaseReactPackage`: 5 view managers + TurboModule `CylsearchResourcesModule` (`NativeCylsearchResourcesSpec.NAME`) |
| `CylsearchResourcesModule.kt` | 42 | TurboModule over `CYLSearchResources`/`CYLSearchIconEngines`; `image` returns `data:image/png;base64,...`; `suggestionCache` runs on the UI thread (`UiThreadUtil`) |
| `CylsearchSupport.kt` | 254 | Helpers: `cylApplyURLFieldInput` (preset plus restore lambda), `cylJsonMap`, `cylStrings/Doubles`, `cylFoldControl`, `CylsearchEvent` + `cylEventData` (direct events named `topXxx`), `cylParseColor`, `applySuggestionCache`, `CylsearchResults` (data source), fonts, `cylLoadImage` (http on a raw thread, `file://`, drawable name; `@2x/@3x` set density), `cylMeasureAndLayout` (up to 4 passes) |
| `CylsearchView.kt` / `CylsearchViewManager.kt` | 294 / 183 | Page. Manager applies props; view has `settingsJSON` handling through `CYLSearchViewSettings`, mirrored app cache (`CYLSearchMirroredSuggestionCache`), URL-field handling, page reports on global layout, refresh bookkeeping, `closeSearch` command answering via `topSearchViewState`; `onAttachedToWindow` shows the search without animation |
| `CylsearchBarView.kt` / `CylsearchBarViewManager.kt` | 655 / 322 | Bar. Keeps props on the view and applies them together in `applyQMUIStyle()` from `onAfterUpdateTransaction`: preset first, appearance, margins, accessories, navigation field style, URL field order (preset -> `selectsAllOnFocus`/`isURLField`/`isLoading` -> options), search button look, options, scope-bar listener. `attachBar()` puts the bar in an AppCompat `Toolbar` (`embedInToolbar`) or directly into the frame. Editing bar swaps the whole `CYLSearchBarView`. `init { attachBar() }` is deliberately last (property initialisers) |
| `CylsearchBarOptions.kt` | 184 | Applies the `optionsJSON` map: each key remembers the core's original value and restores it when the key disappears; images load asynchronously and stale loads are dropped; `isIconified` is applied only when the host value changes |
| `CylsearchSubmitGate.kt` | 33 | Core's synchronous `shouldSubmitText` is answered "no", host is asked asynchronously, approval re-runs `submitFromKeyboard()` if the text is unchanged |
| `CylsearchListView.kt` / `CylsearchListViewManager.kt` | 152 / 111 | List + search; RecyclerView adapter for `rows` (56 dp TextViews); events `topUpdateResults`, `topWillPresent`..., `topHistoryChange`, `topListState`, `topSelectRow` |
| `CylsearchTagListView.kt` / `CylsearchTagListViewManager.kt` | 239 / 150 | Tag list; manager buffers `tags`, `tagIds`, `selectedIds` in per-view-id maps until `onAfterUpdateTransaction`; handles subtitles (long-press callout), `titleMaxLines`, `tagCornerRadius`, image loading with cache, refresh icon |
| `CylsearchPlaceholderView.kt` / `...Manager.kt` | 35 / 44 | Placeholder rebuilt after every update batch |
| `android/build.gradle`, `AndroidManifest.xml` | 40 / 2 | Library module; empty manifest |

Android views `requestLayout()` then `post` a manual measure/layout so content changes inside the native views reach the RN-sized frame.

## 4. Data flow

JS props -> (wrapper encodes: JSON strings, number arrays, option bundle) -> Fabric codegen props -> native view (`updateProps:` on iOS, `@ReactProp` setters then `onAfterUpdateTransaction` on Android) -> native core object (`CYLSearchBarView`/`CYLSearchView`/`CYLTagListView`/`CYLPlaceholderView`).
Native core delegate callback -> iOS `EventEmitter` struct or Android `CylsearchEvent` (`top...` name) -> JS `onXxx` prop -> wrapper callbacks (`onItemSelect` goes through `cylSearchBarSelectedItem`, which calls the item's own `onPress` first).
JS command (`Commands.xxx(ref, ...)`) -> `handleCommand` (iOS) / generated manager interface method (Android) -> core call. Answers for questions come back as events with the request id.
App-owned history store: JS `suggestionCache` -> `ownsSuggestionCache=true`; native page lists a mirror (`setCachedQueries`); native calls (`addQuery`, `removeQuery`, `removeAllQueries`) arrive as `onSuggestionCacheCall`, JS runs them on the store in order then pushes the fresh list.
Resources: `CYLSearchResources.*` -> TurboModule `CylsearchResources` (Android only) -> `com.cyl.search.CYLSearchResources`.

## 5. Threading and lifecycle

- Android: events are dispatched through `UIManagerHelper.getEventDispatcher(...)`; image loading from a URL uses a raw `Thread` and posts the result to the main looper; `CylsearchResourcesModule.suggestionCache` hops to the UI thread because a store change notifies open pages. Page reporting uses a `ViewTreeObserver.OnGlobalLayoutListener` added in `onAttachedToWindow`, removed in `onDetachedFromWindow`.
- Android view manager caches keyed by `view.id` (`CylsearchViewManager.cachePolicies`, tag-list `pending*` maps) are cleaned in `onDropViewInstance`. No explicit `prepareForRecycle` equivalent exists on Android.
- iOS: all on the main thread. Fabric view recycling is handled by `prepareForRecycle` in the page, bar and list views (resets data sources, searches, caches of applied values); the tag list and placeholder views have no recycle override. `CylsearchListView` registers a `NSNotificationCenter` observer in `init` and removes it in `dealloc`.
- JS: `requests.close()` runs on unmount for the bar, page and list so pending `getState()` promises resolve to `null`.
- The search page (`CylsearchView`) opens itself when it gets a window (iOS `didMoveToWindow`, Android `onAttachedToWindow`) and closes via `onClose`; JS is expected to unmount it.

## 6. Platform constraints and parity

- Fabric (new architecture) only: iOS code uses `RCTViewComponentView` and C++ props; Android uses codegen `*ManagerInterface/Delegate`. The example sets `newArchEnabled=true`, `RCTNewArchEnabled`.
- iOS minimum is `min_ios_version_supported` of the RN version (the example forces 15.1); the Liquid Glass look is flat below iOS 26 (TS comment).
- Android `minSdk 24`; cursor color needs API 29 (TS comment).
- Static framework only on iOS (the example Podfile defaults `USE_FRAMEWORKS=static`).
- Parity table (checked in source): Android implements all props/commands/events of the specs; iOS implements the subset listed in 3.3. TS wrappers gate Android-only commands with `Platform.OS === 'android'`. Android-only data: `CYLSearchResources` (TurboModule), `suggestionCache` of an app-owned store, `launchView`/`contentView` overlays, `getState`.

## 7. Example app (`example/`, a yarn workspace, `react-native-cylsearch-example`)

| File | Lines | Role |
| :--- | ---: | :--- |
| `src/App.tsx` | 972 | Tabs "List style", "Tag style", "Empty results", Discover; tag lists of demos (`CYLTagListView`), `CYLSearchView` demos, `ResultsDemo` (pull-to-refresh on a filtered list, 1 s fake refresh), `SearchBarDemo` (single and `mode="multiple"` bars), first-level bar (`pushesOnTap`) and second-level Discover page (`showsBackButton`, hardware back -> `barRef.goBack()`), camera item with Lottie `search_camera.json`; uses the sibling package `cyl-tab-bar-controller-react-native` (`CYLTabBar` with Rive icons `icons.riv` or SVGA files, raised plus button); localized strings and sample data from `search-discover.json` |
| `src/ContactTagsDemo.tsx` | 748 | WeChat-style contact tag editor: in-memory `Store`, simulated server HUD, `CYLSearchBarView` with `navigationFieldStyle` and `editingBar`, tag lists with `selectionMode="multiple"`, `editing`, `supportsRenaming`, `onTagDelete/Move`, `CYLPlaceholderView` |
| `src/SearchControllerDemo.tsx` | 123 | `CYLSearchListView` replica of QMUI `QDSearchViewController` (10 keywords, 20 rows per match) |
| `src/SearchBarStylesDemo.tsx` | 226 | Replica of QMUI `QDSearchBarViewController`: margins, accessories, back/forward buttons; its doc comment says iOS is "waiting for the merge", yet `CylsearchBarView.mm` does read centersPlaceholder, margins and accessories (stale comment, unverified) |
| `src/CYLDemoBackdrop.tsx` | 156 | Gradient and two animated sine waves (native-driver `Animated.loop`), still in tests/reduce motion |
| `src/demoAppearance.ts` | 96 | Flat vs Liquid Glass switch, kept in iOS `Settings` or the Android `CYLDemoAppearance` native module; backdrop colors; imported by `exampleLook.test.tsx` |
| `index.js` (11), `app.json` (4), `babel.config.js` (12), `metro.config.js` (36), `react-native.config.js` (21), `jest.config.js` (3), `vite.config.mjs` (17), `index.html` (26), `package.json` (43) | | Entry (`AppRegistry`, also runs on web through react-native-web + vite); Metro resolves the tab bar package from `vendor/` source; `react-native.config.js` registers the parent package for autolinking |
| `scripts/fetch-cyltabbar.sh` | 38 | Checks out `CYLTabBarController` at a pinned tag (macOS) or commit read from `android/merged/gradle.properties` into `example/vendor/` (git-ignored); needed before `yarn` (the example depends on it by `portal:`) |
| `ios/Podfile` (70), `ios/CylsearchExample/{AppDelegate,SceneDelegate}.swift` (11/56), `Info.plist`, `PrivacyInfo.xcprivacy`, `LaunchScreen.storyboard`, `project.pbxproj` (598, skimmed by grep), scheme | | Scene-based RN host (`RCTReactNativeFactory`), module `CylsearchExample`; a "Copy Rive tab icons" build phase copies `icons.riv` from `vendor/` and `../../../../CYLSearchExample/SVGA/*.svga` (iOS example's files); Podfile pins the sub-repositories |
| `android/app/src/main/java/cylsearch/example/{MainActivity,MainApplication,CYLDemoAppearanceModule}.kt` (65/28/36), `android/app/build.gradle` (132), `android/build.gradle`, `settings.gradle`, `gradle.properties`, manifest, res | | Launch picture overlay for 1 s on cold start, legacy native module for the style switch, Rive (`app.rive:rive-android:10.3.0`) and SVGAPlayer deps, assets from the vendor checkout and the iOS SVGA folder, `includeBuild('../../../../android/merged')` with dependency substitution for the three published coordinates |
| Data | `search-discover.json` (513, 4 languages en/ja/zh-Hans/zh-Hant, `discoverCount` 6), `contact-tags.json` (444) | Read partially (structure and head) |

The example App renders `CYLSearchBarView` with `embedsInNavigationBar={false}` for inline bars and with defaults (embedded) for the first/second-level pages.

## 8. Differences from the 2026-11-29 snapshot

- Package renamed to `cyl-search-view-controller-react-native` (2026-12-08); old notes still use `react-native-cylsearch`.
- Source grew a lot: `index.tsx` 443 -> 1251 lines, `CYLSearchProps.ts` 338 -> 974, `CylsearchBarView.kt` 365 -> 655, `CylsearchView.kt` 156 -> 294, bar spec 268 -> 515. New since then: `CylsearchBarOptions.kt`, `CylsearchSubmitGate.kt`, `CylsearchResourcesModule.kt`, `NativeCylsearchResources.ts`, `CYLSearchResources.ts`, `CYLSearchWebSupport.ts`, `CYLSearchLoadProgress.tsx`, all handles, web view support, tests dir (old notes list no tests), the example's `CYLDemoBackdrop`, `demoAppearance`, `SearchBarStylesDemo`, `SearchControllerDemo`.
- iOS bridge line counts unchanged (`CylsearchBarView.mm` 504 -> 525, rest equal), so the iOS side did not follow the Android growth.

## 9. Findings and open leads (status in brackets)

1. [checked in source, static reading only] **`resultsQuery` default differs between platforms.** iOS `CylsearchListView.mm` sets `_results.resultsQuery = @""` in `init` and then overwrites it from the codegen string prop on every `updateProps:` (line ~145); the data source (`CYLRNSearchResults.mm:15`) lists results only when the query equals it, so an app that omits `resultsQuery` gets results only for the empty text on iOS. Android keeps `resultsQuery` null until the prop is sent, and null lists results for every text (`CylsearchSupport.kt:150-153`). The header comment of `CYLRNSearchResults.h` documents "nil lists the results for every text". The example always passes `resultsQuery`, so it does not show the difference. Not reproduced.
2. [checked in source] **iOS is a strict subset** of the Android bridge (section 3.3 list). Docs in `README.md` do not say so; only per-prop TS comments do. `CYLSearchView.getState/closeSearch`, `launchView`, `suggestionCache`, `CYLSearchResources` have no iOS implementation; `CylsearchView.mm` has no `handleCommand` at all.
3. [unverified] **Direct command calls on iOS would crash.** `CylsearchBarView.mm`/`CylsearchListView.mm` forward every command to the generated `RCT...HandleCommand`, which (as I assume, not read) calls the selector without `respondsToSelector:`. iOS implements only `setActive`, `restartItemAnimation`, `goBack` (bar) and `setActive`, `clearHistory` (list). The JS wrappers prevent it with the `supported` flag, but a caller using the exported `Commands` from the spec files directly on iOS would hit unimplemented selectors.
4. [checked in source] **No native tests and an orphan test target.** All 11 jest test files mock out the native layer; `example/ios/CylsearchExample.xcodeproj/xcshareddata/xcschemes/CylsearchExample.xcscheme` references `CylsearchExampleTests.xctest` while `project.pbxproj` has no `CylsearchExampleTests` target (grep count 0).
5. [checked in source] **Tooling mismatch.** `package.json` keeps `dependenciesMeta.lefthook` and `create-react-native-library.tools` lists `lefthook`, `commitlint` is configured, and `CONTRIBUTING.md` says pre-commit hooks verify commit messages, but there is no `lefthook.yml` in the package and `lefthook` is not in the package's devDependencies (`yarn.lock` has a `lefthook` entry at line 5070, probably from a transitive or earlier dependency; not investigated).
6. [unverified] `CYLSearchView` keeps `query` state from `onTextChange` with an initial value from the `query` prop only (`index.tsx` ~691); a later change of the `query` prop would not update the overlay logic for `launchView` (Android only). `useImperativeHandle` without dependency array rebuilds the handle every render (cheap, harmless).
7. [unverified] Android manager props before `view.id` is assigned: `CylsearchTagListViewManager` and `CylsearchViewManager` key maps by `view.id`; this works if Fabric assigns the id before props (the usual case), not checked.
8. [checked in source] Android bar delegate method `searchBarViewSearchButtonClicked` always hides the keyboard after `topSubmit`; iOS does the same (`CylsearchBarView.mm` `searchBarViewSearchButtonClicked:`). Both ignore the empty text rule (a tap submits empty text too, documented).
9. [checked in source] The README `Building the example on Windows` section contains a stray line break inside the path example (`C:` newline `s`): a lost `\s` escape in the Markdown source.
10. [checked in source] Debug signing: the example's `android/app/build.gradle` signs release builds with the debug keystore (standard RN template, comment says to replace it); the keystore file itself was not read.

## 10. Tests that cover what

- JS encoders and wrapper props: `index.test.tsx`, `searchPage.test.tsx`, `urlField.test.tsx`, `backForwardButtons.test.tsx`, `cancelStyleCopiedTag.test.tsx`, `embedsInNavigationBar.test.tsx`.
- Handles and request tracker: `index.test.tsx` (bar), `searchPage.test.tsx` (page), `searchList.test.tsx` (list).
- Web support: `webViewSupport.test.ts`, `searchIconLoad.test.ts`.
- Resource facade and cache sync: `resources.test.ts`.
- Example look: `exampleLook.test.tsx`.
- Not covered: all `ios/` and `android/` code, codegen, the `CYLSearchLoadProgressHUD`/`useCYLSearchLoadState` components, `CYLTagListView` height state, `CYLPlaceholderView`, `CYLSearchListView` wrapper, the example screens.

## 11. Files skipped or only skimmed

Skipped (reason): `yarn.lock` (11,860 lines, lock file), `.yarn/releases/yarn-4.18.1.cjs` (1,000 lines, vendored third-party release), `example/Gemfile.lock` (145, lock), `example/ios/Podfile.lock` (2,366, lock), `example/android/gradlew` (248) and `gradlew.bat` (98) (generated wrapper scripts), `example/android/gradle/wrapper/gradle-wrapper.jar` (binary), `example/android/app/debug.keystore` (keystore, not read on purpose). Binary assets (names only): `example/src/assets/plus-button.png`, `plus-button@2x.png`, `plus-button@3x.png`, `cyl_demo_wave_crest.png`, `example/src/assets/discover/discover-hot-{en,ja,zh-Hans,zh-Hant}{,@2x,@3x}.png`, `example/ios/CylsearchExample/Images.xcassets/CYLLaunchImage.imageset/CYLLaunchImage.png`, `example/android/app/src/main/res/drawable-nodpi/cyl_launch_image.png`, `example/ios/CylsearchExample/SVGA/tab_{activity,chat,home,list,profile,search}.svga`. Small assets read: `example/ios/CylsearchExample/SVGA/search_camera.json` and `example/android/app/src/main/assets/search_camera.json` (Lottie, `wc -l` 0 because single line, 3131 bytes each; only seen as size, not content).
Partly read: `example/ios/CylsearchExample.xcodeproj/project.pbxproj` (598 lines, searched with grep for ids, build settings and shell phases, about 80 lines seen); `xcscheme` (88, first 40 lines); `.github/ISSUE_TEMPLATE/bug_report.yml` (67, first 30); `CODE_OF_CONDUCT.md` (133, heading only, Contributor Covenant text); `example/README.md` (97, read, RN template text); `search-discover.json` and `contact-tags.json` (head plus key structure; data files); `Images.xcassets/*/Contents.json` (one read, others not).
Everything else in the package (all `src/`, `ios/`, `android/`, example sources, build and config files, `README.md`, `CONTRIBUTING.md`, CI workflow and setup action, `tsconfig*`, `eslint.config.mjs`, `babel.config.mjs`, `turbo.json`, `.nvmrc`, `.yarnrc.yml`, `.gitignore`, `.editorconfig`) was read in full; line counts above are from `wc -l`, no mismatches (the only caveat is single-line JSON files showing 0 lines).
