# Changelog

## Unreleased

- Android example: the address page loads pages in a `WebView` with the page load coordinator, like the iOS page. The example asks for the `INTERNET` permission for it.
- HarmonyOS: the search button of `CYLSearchBarView` turned into the stop button while loading and stayed one after the load; it now changes back.
- Android: a restored search page keeps that the person had changed the text, so with `showsLaunchViewUntilTextChanges` it shows the results or suggestions again, not the launch view.
- HarmonyOS example: an address page ("Address page") with the page load coordinator, the launch view with history and popular searches, stop, Retry and pull to refresh. It needs no network and no web view.
- Flutter example: the "new tag" bar of the tag editor in manage mode ends above the Android system navigation area; the gesture handle lay over the field.
- Android: the editing bar of `CYLSearchBarView.pinToKeyboard` rests above the bottom system-bar inset while the keyboard is down, so a tab bar floating over the page no longer covers it. The example's lists and its "Hold to ask" button end above the tab bar.
- Flutter: the failed-load page (`CYLSearchLoadErrorPage`) shows the placeholder image with the message and an outlined Retry button at least 44 pt high, like React Native.
- Flutter and React Native examples: an address page ("List style", "Address page") with the page load coordinator, the launch view with history and popular searches, stop, Retry and pull to refresh. It needs no network and no web view.
- Flutter and React Native on iOS: `isEditable: false` and `onTapWhileNotEditable` work; the field edited and no tap was reported.
- Flutter: the progress bar of `CYLSearchLoadProgressHUD` drew with no height, so it never showed.
- React Native: `CYLSearchLoadErrorPage` showed neither its image nor its message, because the native placeholder had no size.
- HarmonyOS: `CYLSearchComponent` (the search view's results, suggestions and launch tags) and `CYLSearchTableComponent` have `contentEndOffset` (default 0), the room a bottom bar covers, so that the list's last row can be scrolled above it while rows still pass behind the bar. The example uses it, and the same on its other scrolling pages, with the height the tab bar reports: the last row of a page was covered by the tab bar. The search view's results, and the "new tag" bar of the example's tag editor, were under it too.
- iOS example: an address page (Examples, "Address page with a web view") with a web view, the page load coordinator and the launch view with history and popular searches.
- iOS: the round button of the BottomSearchBar stays round at the largest text sizes, and its image no longer grows past it. The bar in the navigation bar is unchanged.
- Flutter and React Native on iOS: the web address settings (`urlFieldInput`, `selectsAllOnFocus`, `isURLField`, the launch view with history and popular searches, `isLoading` and the stop event) now reach the native views; seen running on an iPhone 17 simulator with iOS 26.5.
- iOS core: setting `CYLSearchBarView.appearanceStyle` back to nil gives an ordinary bar its own font, colors, fill and border again. So removing an appearance does the same in Flutter and React Native on iOS, and so does removing `fontSize` in Flutter.
- iOS, Flutter, React Native: pull to refresh takes a trigger mode (`setRefreshHandler(_:for:triggerMode:)`, `refreshTriggerMode`; `anywhere` by default). The iOS page load coordinator now pulls on edge, as on Android: a drag that started below the top no longer refreshes.
- Flutter on iOS: `keyboardType`, `returnKeyType`, `autocapitalizationType`, `autocorrectionType` and `showsCancelButtonWhenEditing` of `CYLSearchBarView` now reach the bar and win over `urlFieldInput`.
- Android: the screen reader texts of the web back and forward buttons come from the string table (English, Simplified and Traditional Chinese, Japanese), not fixed English words.
- HarmonyOS: `CYLSearchBarView.navigationImage` also takes an app's own image (drawn in the text color), not only a system symbol.
- iOS: the editing bar of `pinToKeyboard(in:)` stays on the keyboard while `keyboardLayoutGuide` is turned.
- iOS: the address-page API listed under 1.110.0 was seen running on 2026-12-25 on an iPhone simulator, iOS 26.5, in the example address page (docs/web-view-support.md).

## 1.120.0, compared with `0.1.5`

1.110.0 was prepared but never tagged; the changes in its section below are part of this release, and its known issues still apply.

- Web: the BottomSearchBar style as web components (`<cyl-search-bar>`, `<cyl-search-tags>`), liquid glass and flat, with the page load state, in `CrossPlatform/web-cylsearch`. Source only: the package is private and is not on npm.
- iOS example: the last Objective-C test is now Swift. The iOS library is unchanged since the 1.110.0 section.

## 1.110.0, compared with `0.1.5`

1.101.2 was prepared but never tagged; its changes are part of this release.

- **Swift Package Manager integrators:** `from: "0.1.x"` stays on 0.1.x (SwiftPM stops below 1.0.0); the install line is now `from: "1.110.0"`.
- **What ships at 1.110.0:** the git tag (iOS) and the Swift package mirror only. The Android, Flutter, React Native, HarmonyOS
  and WeChat mini program packages are not published at this version. The newest published versions are 0.1.4 on Maven Central and
  pub.dev, and 0.1.3 and 0.1.4 of the mini program on npm; React Native and HarmonyOS have none. Entries below about those
  platforms describe the source at this tag.
- **Flutter plugin on iOS (Swift Package Manager):** it still asks the mirror `from: "0.1.5"`, which stays below 1.0.0, so at this
  tag it resolves core 0.1.5: there is no `CYLBottomSearchBar`, and `bottomSearchBarStyle` shows the default search bar.
- **Known issue:** the Android side of the Flutter and React Native wrappers still asks for the Android core 0.1.3, which lacks
  classes they import (compared by class list; not built). See docs/task-log.md.
- Android, the mini program and the Flutter example: CYLTabBarController 1.101.2 (was 1.101.1), the commit HarmonyOS already
  used. The React Native example's iOS checkout stays on 1.101.1.
- **Behaviour change.** `embedsInNavigationBar` is true by default, as on iOS. Android: a `CYLSearchBarView` placed directly in an
  `AppCompatActivity` page moves into the toolbar when it is attached; set `embedsInNavigationBar = false` to keep it where you put
  it. Flutter and React Native: the prop is true by default; pass `false` for a bar that stays in the page. The editing bar and the
  multi search field never move. HarmonyOS and the mini program keep their explicit entries (`CYLSearchNavigationPage`,
  `<cyl-search-navigation-bar>`): a component cannot move itself into a page's title there.
- CocoaPods: the core did not compile without an animation engine subspec (`CYLTabBarItemAnimatorRegistry` not found); it now depends on `CYLAnimatedItem/Engine`, the engine with no animation library.
- iOS: the BottomSearchBar style, in the optional component `CYLBottomSearchBar` (SwiftPM product; CocoaPods `CYLSearchViewController/BottomBar`), which brings CYLTabBarController. `CYLSearchBarView.bottomSearchBar(placeholder:)` and `installAtBottom(of:scrollView:)` float the bar above the tab bar and on the keyboard, with `bottomFadeColor`, an optional round button (`navigationImage`, with `navigationAccessibilityLabel` for VoiceOver) and `CYLSearchBottomBarGeometry`, which `CYLTabBarController` answers by default (liquid glass: 21 pt gap and side margin) and a host can override. The default style is unchanged. See docs/bottom-search-bar.md.
- Android, HarmonyOS, Flutter (Android), React Native (Android, and iOS with the pod's `BottomBar` subspec) and the WeChat mini program: the BottomSearchBar style, in each core, with the room for a floating tab bar from an optional part, not published: the Android module `cylsearch-bottombar`, the HarmonyOS HAR `cyl-search-bottom-bar`, the Flutter package `cyl_search_bottom_bar`, and `cylBottomSearchBarRoom` in the React Native and mini program libraries. See docs/bottom-search-bar.md, "Other platforms".
- iOS: the BottomSearchBar stands on the reported keyboard frame while `keyboardLayoutGuide` is turned (seen after a rotation asked for in code on iOS 26.5, also for a bar installed while it is turned; not tried with a rotation by hand).
- React Native on iOS: the bar's ref takes `setText` (it did nothing before).
- Flutter on iOS now reads `navigationImage`, `navigationAccessibilityLabel` and `onNavigationButtonTap`, and an ordinary bar now shows the button on iOS.
- iOS 17.5: a pushed page's bar in the navigation bar with `focusesOnAppear` did not focus; it does now, when the push ends.
- HarmonyOS, Flutter, React Native and the mini program: `CYLSearchPageLoadCoordinator`. On every platform a failed load sets the failure text and address before the `Failed` phase. HarmonyOS and the mini program add `stop()`; React Native adds an `onChange` callback and ignores a refresh while one runs; the mini program sends the field's values to the page. Not run on a device.
- Flutter on iOS: the bar takes `setText` and reports `onBeginEditing` and `onEndEditing`; the plugin needs `CYLSearchViewController-Swift` 0.1.5 or later.
- React Native on iOS: a change of another prop no longer puts the old `text` back over what the person typed.
- Every platform: a second failure while the error page shows replaces its text (HarmonyOS: not built or run yet). `stop()` hides the error page and ignores later events (HarmonyOS, mini program). Flutter: a rebuild no longer writes the widget's unchanged `text` over the field.
- Flutter and React Native: `CYLSearchPageLifecycle.runPending` is no longer public (owner's decision); `launchTagView` is N/A on both.
- Android: `CYLSearchPageLifecycle.runPending` is `internal` (owner's decision): a removal from the public Android API.
- Flutter and React Native: the load error page's default texts in English, Japanese, Simplified and Traditional Chinese.
- iOS: the address-page API of the Android core. `CYLSearchBarView.isURLField`, `applyURLFieldInput()` (URL keyboard, no capitalization or correction, Go key), `selectsAllOnFocus`, `isLoading` (the default search button becomes a stop button) with the optional delegate method `searchBarViewStopButtonClicked(_:)`; `CYLSearchPageLoadCoordinator` (drives the address field, stop button, progress HUD and error page from a `CYLSearchPageLoadState`); on `CYLSearchView`: `launchTagView`, `showsHistoryAndSuggestionsLaunchView`, `suggestionsSectionTitle` and `showsLaunchViewUntilTextChanges`. New strings `search.stop` and `search.popular` (en, ja, zh-Hans, zh-Hant). Built for the iOS Simulator; not run.
- iOS: the search icon of `CYLSearchBarView` follows the progress of a page load (stage 1). `searchIconLoadProgress` (0 to 1) or
  `bindLoadState(_:)` with a `CYLSearchPageLoadState` (new `addChangeObserver(_:)` and `removeChangeObserver(_:)`: any number of observers) drive it; `preferredSearchIconEngine`,
  `availableSearchIconEngines` and `resolvedSearchIconEngine` choose among the engines of CYLAnimatedItem
  (`CYLSearchIconEngines`: Lottie, GIF, Rive, PAG, SVGA); without an engine the static magnifier is drawn frame by frame
  (`searchIconAnimatesFramesWithoutEngine`); `CYLSearchBarView.defaultSearchIcon` is the core magnifier. The built-in resources per engine follow in a later stage.
- iOS: the error page shows the state's `failureDescription` as a hint above Retry (was fixed text only).
- iOS: a failed load shows an error page (`CYLSearchLoadErrorPage`: CYLTableViewPlaceHolder's Retry scenario over the container passed to `bindLoadState(_:hudContainer:)`); Retry calls `retryStarted()` and `CYLSearchBarView.loadRetryHandler`, where the app reloads. Requested by the CYLWeb session so that CYLWeb does not depend on CYLTableViewPlaceHolder.
- iOS: `CYLSearchPageLifecycle.onPageDealloc(_:teardown:)` runs a teardown when a page object deallocates (CYLDeallocBlockExecutor), and the library re-exports `CYLDeallocBlockExecutor`, so an app that names only CYLSearch (CYLWeb) can register per-page cleanup.
- iOS: GIF is built in (ImageIO), so it no longer counts as a loaded engine when the app names none: a Lottie-only app plays Lottie, an app without an animation library plays the frame loop, and GIF plays when named.
- iOS: `CYLSearchIconEngines.available` also reads the animator registry: under Swift Package Manager the build switch (`CYLAnimationTypeIsAvailable`) reports only Lottie even when Rive, SVGA and GIF are registered.
- iOS: the built-in engine icon starts playing when its player is ready (setting `animationURL` alone only prepares it).
- iOS: the engine the app loaded decides which built-in icon the default search button plays for the whole load (`preferredSearchIconEngine` names one when several are loaded): Lottie plays `CYLSearchIcon.json` (original work of this project: one white-stroke layer, the glass circling, tinted by the item), Rive plays the SEARCH artboard of `CYLSearchIcon.riv` (CYLTabBarController's icons.riv: state machine `SEARCH_Interactivity`, input `active`; white strokes, so only on a dark pill, in dark mode the frames play). SVGA plays `CYLSearchIcon.svga`, an unchanged copy of `tab_search.svga` (Apache-2.0, kongpf8848/Animation; the owner approved shipping it on 2026-12-14; see NOTICE in the bundle). GIF plays `CYLSearchIcon.gif` (24 frames, original work, generated by `scripts/generate-search-icon-gif.swift`). PAG has no built-in file yet and plays the frames. Seen on the iOS simulator (2026-12-14): the Lottie icon circles on the default search button; it did not play before the fix below. Seen on the simulator the same day: Rive (the lens moves; its file takes about a second to load), SVGA (the orange house-search icon plays) and GIF (frames change). PAG has no engine file, so it is not seen. the Lottie file is accepted by the Lottie renderer in a test.
- iOS: `bindLoadState(_:hudContainer:)` and `CYLSearchLoadProgressHUD` show the page load as the `.topBar` HUD of CYLTableViewPlaceHolder along the top edge of the page container. It needs CYLTableViewPlaceHolder `2.0.4` (PR #86): `Package.swift` and the example project take `CYLTableViewPlaceHolder-Swift` from `2.0.4`.
- Android: the same icon API as iOS: `CYLSearchIconEngines`, `CYLSearchBarView.searchIconLoadProgress`, `preferredSearchIconEngine`, `availableSearchIconEngines`, `resolvedSearchIconEngine`, `searchIconAnimatesFramesWithoutEngine`, `bindLoadState(state)` and `bindLoadState(state, hudContainer)`, `CYLSearchBarView.defaultSearchIcon(context)`, `CYLSearchLoadProgressHUD`, and `CYLSearchPageLoadState.addChangeObserver` / `removeChangeObserver`. The engine the app loaded plays its built-in icon (`src/main/assets/CYLSearchIcon.*`, copies of the iOS bundle) on the default search button; several loaded and none named: the app names one; none: the frames of the static magnifier. GIF is built in. PAG has no file yet.
- Flutter and React Native (Android side): `CYLSearchIconEngines` (`lottie`, `gif`, `rive`, `pag`, `svga`, `all`, `available`, and in TypeScript `resolve`), the bar's `searchIconLoadProgress`, `preferredSearchIconEngine` and `searchIconAnimatesFramesWithoutEngine`, `availableSearchIconEngines`, `resolvedSearchIconEngine` and `submittedAddress` (Flutter controller; in TypeScript through `CYLSearchIconEngines` and `CYLSearchURLCompletion.address`), `bindLoadState` (Flutter controller) / `useCYLSearchLoadState` (TypeScript), `CYLSearchLoadProgressHUD` (a widget and a component), `CYLSearchPageLoadState.addChangeObserver` / `removeChangeObserver`, and `CYLSearchURLCompletion.address` with `defaultSearchEngineURLTemplate`. TypeScript also gets the page load state's accessors it lacked in the table. Android only so far; compiled by `flutter analyze` and `tsc --noEmit`, the Kotlin bridge is not built yet.
- HarmonyOS: `CYLSearchIconEngines`, `CYLSearchBarView.searchIconLoadProgress`, `preferredSearchIconEngine`, `availableSearchIconEngines()`, `resolvedSearchIconEngine()`, `searchIconAnimatesFramesWithoutEngine`, `bindLoadState(state, hud)`, `defaultSearchIcon`, `searchEngineURLTemplate` and `submittedAddress()`, `cancelButtonStyle` (`CYLSearchBarCancelButtonStyle`), `CYLSearchLoadProgressHUD` with `CYLSearchLoadProgressHUDView`, `CYLSearchPageLoadState.addChangeObserver` / `removeChangeObserver`, `CYLSearchURLCompletion.address` and `CYLSearchView.showsCopiedTextTag` with `copiedText`. The engine icons are copied to the rawfile folder (the engine view plays them; PAG has no file). Host logic tested with `harmonyos/scripts/host-logic-test.mjs`; not built with hvigor. The frame loop of the static icon is not drawn.
- Mini Program: the same API as HarmonyOS in `src/core` (`CYLSearchIconEngines`, `CYLSearchLoadProgressHUD`, `bindLoadState`, `submittedAddress()`, `CYLSearchURLCompletion.address`, page load state observers, `cancelButtonStyle`, `showsCopiedTextTag` with `copiedText`); the four icon files are in `src/images`. Tested with one run of `test/search_icon_load.test.js`; not opened in DevTools.
- Android: `CYLSearchNavigationBar` keeps its content below the status bar and the display cutout by itself when it is at the top of an edge-to-edge window (Android 15 and later draw under the status bar), also after `CYLSearchBarView.embedInToolbar`. A bar lower in the window adds nothing. A host does nothing.
- Android: the search button of a `CYLSearchBarView` is always the last view of the field; the clear button sits before it (it came after it while editing).

## 0.1.5, compared with `0.1.4`

**Behaviour change (iOS).** A `CYLSearchBarView` that is a direct subview of a view controller's view now moves into the
navigation bar when it appears (`embedsInNavigationBar`, true by default); views laid out below it move to the top of the safe
area. Set `embedsInNavigationBar = false` to keep the bar where you put it. Bars in containers, table headers and search
controllers are not moved. A `CYLSearchView` whose own field is hidden no longer reserves its height. DEBUG builds log once when such a bar is not in a navigation bar and neither was called.

iOS core only: the counterparts of Android and wrapper APIs that iOS lacked (docs/ios-api-alignment.md, section A: 100).

- `CYLSearchBarView`: `textFieldMargins`, `leadingViewMargins`, `trailingAccessoryViewsMargins`, the QMUI-style names
  `leadingAccessoryView`, `trailingAccessoryView` (with their `shows…` and `…Margins` forms), `showsCancelButtonWhenEditing`,
  `alwaysEnablesCancelButton`, `usedAsTableHeaderView`, `backgroundView`, `scopeButtonTitles` with `segmentedControl`,
  `keyboardOverlapHandler`, `submitFromKeyboard()`, `goBack()`, `hideBackButton(animated:completion:)`, `saveFieldLook()`,
  `setSearchButtonLook(_:)`.
- `CYLSearchView`: `clearsQueryOnClose`, `hidesNavigationBarDuringPresentation` (false by default), `listsContent`,
  `useMirroredSuggestionCache(_:)`; new classes `CYLSearchMirroredSuggestionCache` and `CYLSearchViewSettings`.
- `CYLSearchTableViewController`: `opensSearchViewOnTap`, `footerHeight`, `searchBarHiddenHeight`, `settleSearchBar()`;
  `CYLSearchController.activatesOnEditing`.
- `CYLSearchTagListStyle.tagContentHorizontalInset`, `backgroundStyle(named:)`; `CYLSearchResources.imagePNGData(named:)`.
- URL style: a back button on the left and a forward button on the right of `CYLSearchBarView` (iOS, Android, HarmonyOS, Flutter,
  React Native, mini program; the iOS `CYLSearchBarView` delegate names are `searchBarViewBackButtonClicked:` and `searchBarViewForwardButtonClicked:`, `.liquidGlass` is the glass material on iOS 26 and later and flat below). `showsBackForwardButtons` (false by default), `canGoBack` and
  `canGoForward` (true by default; a disabled button is dimmed and ignores taps), `backForwardButtonStyle` with two looks, `Flat`
  (a solid circle, default) and `LiquidGlass` (a translucent, lightly bordered circle), switchable at any time, and the
  delegate callbacks `searchBarViewBackButtonClicked` and `searchBarViewForwardButtonClicked` (Flutter and React Native:
  `onBackButtonClicked`, `onForwardButtonClicked`). The host sets `canGoBack` and `canGoForward` from its web view.
- Changed: `CYLSearchBarView.backButtonProgress` between 0 and 1 now slides the back arrow part of the way (it showed the
  arrow fully before); 0 and 1 are unchanged.

## Flutter and React Native bridges (unreleased), on top of `0.1.5`

- Android side of both wrappers: `CYLSearchBarView.cancelButtonStyle` (`text` default, `icon`), `CYLSearchBarView.searchEngineURLTemplate`
  and `CYLSearchView.showsCopiedTextTag` (false by default). The iOS plugin and view of both wrappers stay with the Mac session.

## Web view support (unreleased, Android core), on top of `0.1.5`

Android core only (`io.github.chenyilong:cyl-search-view-controller`); additive, nothing existing changes. Details and the rows of
the other platforms (`TODO`): docs/web-view-support.md.

- `CYLSearchBarView`: `applyURLFieldInput()` (the URL field preset: URL keyboard, no capitalization, no correction, Go, select all
  on focus, Cancel while editing), `selectsAllOnFocus`, `isLoading` (the default search button becomes a stop button) and the
  delegate callback `searchBarViewStopButtonClicked`.
- `CYLSearchURLCompletion.completedURL(text)` and `hasScheme(text)`: scheme completion (`https://`; `http://` for `localhost` and
  IP literals).
- `CYLSearchPageLoadCoordinator` with `CYLSearchPageLoadState` and `CYLSearchPageLoadPhase`: one object that drives the field, the
  progress HUD (top bar), the error page with Retry and pull to refresh while a page loads.
- `CYLSearchView.setRefreshHandler(handler, scrollView, triggerMode)`: pull to refresh that starts at the edge only
  (`CYLRefreshTriggerMode.OnEdge`).
- CYLTableViewPlaceHolder is pinned at `1b728942` on Android (HUD top bar, `PageLoadFailed`, `OnEdge` for any content view).
- HarmonyOS: `cyl-search-view-controller` re-exports the placeholder HUD, the placeholder stack view with its scenario and action
  types, and the lifecycle registry of CYLDeallocBlockExecutor (new dependency `cyl-utils`). Since 2026-12-13 also
  `CYLPlaceholderHUDProgressStyle`, `CYLPlaceholderHUDTopBarView` and `CYLPlaceholderScenarioCatalog` (the thin top bar and the
  `PageLoadFailed` page), with the HarmonyOS pins CYLTableViewPlaceHolder `5a3224d1` and CollectionViewClassifyMenu `d2fd13be`. Built
  with hvigor through CYLWebViewController's HarmonyOS package. The CollectionViewClassifyMenu pin moved on to `da216876` (host checks).
- `CYLSearchView` (2026-12-13, for a second-level address page): `showsHistoryAndSuggestionsLaunchView` (the built-in launch view as
  one tag list, `launchTagView`, with the sections Recent, with its clear button, and Popular, titled by `suggestionsSectionTitle`),
  `showsLaunchViewUntilTextChanges` (a launch view stays over a text in the field until the person changes it); both false by default.
  `CYLSearchBarView.isURLField` (on after `applyURLFieldInput()`): the history records the completed address.
- Changed default: the tags of `CYLSearchView.suggestionsTagView` start with CollectionViewClassifyMenu's default style with Liquid
  Glass tags and section boards and a clear list background (the flat default on a grouped background before). A style the app sets
  stays; `suggestionsTagView.style = CYLMenuStyle.defaultStyle()` gives the earlier look.
- HarmonyOS and mini program (2026-12-13), the same names as Android: `applyURLFieldInput()`, `selectsAllOnFocus`, `isURLField`,
  `isLoading` with the stop button and `searchBarViewStopButtonClicked`, and on `CYLSearchView`
  `showsHistoryAndSuggestionsLaunchView`, `suggestionsSectionTitle`, `showsLaunchViewUntilTextChanges` and the completed address in the
  history. HarmonyOS: `launchTagView` (a `CYLTagListState`); a first-level bar with `pushesOnTap` outside
  `CYLSearchNavigationTitleBar` resets its back button when it shows again (`resetBackButtonOnReappear()`). Mini program: the
  properties `urlFieldInput` (the Go key; WeChat's input has no URL keyboard), `selectsAllOnFocus`, `isURLField`, `isLoading` and
  the event `stopbuttonclicked` on `cyl-search-bar` and `cyl-search`; no `launchTagView` (each section is a `cyl-tag-list`). The
  default look of `suggestionsTagView` is unchanged on both. Host and node tests only; not seen on a device.
- Fixed (Android core): one hardware Enter submitted twice when `returnKeyType` was `IME_ACTION_UNSPECIFIED`; it submits once.
- Fixed (React Native, Android host): a list that asked for a layout during the view's own layout pass stayed without a size until the
  host laid the view out again; the pass now repeats while views inside still wait (compiled, not seen on a device).
- Flutter and React Native (2026-12-13, Android host; the iOS host follows from the Mac session): on `CYLSearchBarView`
  `urlFieldInput` (the preset `applyURLFieldInput()`), `selectsAllOnFocus`, `isURLField`, `isLoading` and `onStopButtonClicked`; on
  `CYLSearchView` (React Native: `CYLSearchViewSettings`) `showsHistoryAndSuggestionsLaunchView`, `suggestionsSectionTitle`,
  `showsLaunchViewUntilTextChanges`, `urlFieldInput`, `selectsAllOnFocus`, `isURLField`.

## 0.1.4, compared with `0.1.3`

No public API changed; file name only.

- Flutter, migration: the main library of `cyl_search_view_controller` is `lib/cyl_search_view_controller.dart` (was
  `lib/flutter_cylsearch.dart`, which 0.1.3 re-exported under the new name; the re-export is removed). Import
  `package:cyl_search_view_controller/cyl_search_view_controller.dart`.

## 0.1.3 (unreleased), compared with `0.1.2`

No public API changed; package names only. UNVERIFIED (static, 2026-12-08): not built on this change yet.

- Android, migration: the Maven Central artifactId `cylsearch` is now `cyl-search-view-controller` (rule: the kebab-case of the iOS
  pod name, `cyl-` prepended when the pod name lacks CYL). Central cannot rename or delete a component, so
  `io.github.chenyilong:cylsearch:0.1.2` stays on Central, is not updated and has no relocation POM. Replace
  `io.github.chenyilong:cylsearch:0.1.2` with `io.github.chenyilong:cyl-search-view-controller:0.1.3`. The groupId, the Kotlin
  packages and the classes are the same.
- Flutter and React Native: the Android side depends on `io.github.chenyilong:cyl-search-view-controller:0.1.3`.
- The POM still names its siblings `classifymenu`, `cyltableviewplaceholder` and `cyltableviewplaceholder-refresh` until
  `cyl-collection-view-classify-menu`, `cyl-table-view-place-holder` and `cyl-table-view-place-holder-refresh` are on Central
  (`sh scripts/check-maven-gate.sh`); the dependencies switch together, never a mix of old and new names.
- Flutter: the pub.dev package is renamed `flutter_cylsearch` -> `cyl_search_view_controller` (owner, 2026-12-08: the snake_case of
  the pod name). pub.dev cannot rename, so 0.1.3 is the first version of the new package and `flutter_cylsearch` (last version 0.1.2)
  is discontinued with that replacement. Only the package name changed (`pubspec.yaml`, `package:` imports, the iOS podspec and Swift
  package); the folder `CrossPlatform/flutter_cylsearch` and the code keep their names. Migration note in the package's CHANGELOG.md.
- npm, migration: the mini program package `cyl-search-miniprogram` (last version 0.1.2, deprecated) is now
  `cyl-search-view-controller-miniprogram`: `npm i cyl-search-view-controller-miniprogram`, `usingComponents` paths
  `cyl-search-view-controller-miniprogram/<component>/index`, `require('cyl-search-view-controller-miniprogram')`. The React Native
  package (never published as `react-native-cylsearch`) is `cyl-search-view-controller-react-native`; its iOS pod stays `Cylsearch`.
- ohpm: the HarmonyOS library (never published as `cylsearch`) is `cyl-search-view-controller`; imports are
  `from 'cyl-search-view-controller'`. The module folder and `module.json5` keep the name `cylsearch`.
- Upstream names (`cyl-collection-view-classify-menu`, `cyl-table-view-place-holder`, the tab bar's `cyl-*` artifacts and their
  `-miniprogram` npm packages) are used only once each is live; until then the old names stay, never a mix.

## 0.1.2 (2026-12-08), compared with `0.1.1`

No public API changed.

- Android: the library is published to Maven Central as `io.github.chenyilong:cylsearch` (`scripts/publish-android.sh`, the
  `Maven Central (Android)` job of `publish-platforms.yml`, pull request 36). Its POM names the sibling libraries by their Maven
  Central coordinates: `classifymenu` `1.0.4`, `cyltableviewplaceholder` and `cyltableviewplaceholder-refresh` `0.1.0`.
- Flutter and React Native: the Android side depends on `io.github.chenyilong:cylsearch:0.1.2`.

## 0.1.1 (2026-12-04), compared with `0.1.0`

No public API changed.

- SwiftPM: `Package.swift` requires the tab bar mirror `CYLTabBarController-Swift` from `1.100.2` (was `1.100.1`), which fixes the
  `CYLUtilsObjC` module resolution (pull request 22).
- Example (SwiftPM): the tab bar mirror from `1.100.6` with the `SVGA` trait, so the SVGA tab icons draw (pull request 29; `1.100.6` UNVERIFIED (static, 2026-12-06)).
- Example (Flutter, iOS): Swift Package Manager instead of CocoaPods (no `Podfile`; `ios/CYLTabBarTraits` enables the `Rive` and `SVGA` traits); iOS simulator and debug APK builds pass, not launched (2026-12-06).
- CocoaPods: the Podfiles of the examples name the dependencies by release tag where one exists (pull request 20).
- Release: `scripts/release.sh <version> --apply` tags both repositories in one run, the SwiftPM mirror first and this
  repository second, and checks both tags; `--no-mirror` is gone (pull request 29).

- The iOS example and CI use Swift Package Manager; CI and the release run no CocoaPods command (the job "pod lib lint" is replaced by a
  Swift package build of the core).
- The release version comes from this file's heading and the tag.
- The Flutter plugin has its own `Package.swift`.

## 0.1.0 (2026-12-03; pull request 11, `feat/harmonyos-parity`), compared with `master` at `55022ba`

### Android, HarmonyOS, WeChat mini program, Flutter, React Native

New in this release. `master` has no code for these platforms (no file under `android/`, `harmonyos/` or
`CrossPlatform/`), so no public API of theirs is removed, renamed or changed against `master`, and no migration is
needed.

| Platform | Package folder |
|:---|:---|
| Android | `android/merged/cylsearch` |
| HarmonyOS | `harmonyos/cylsearch` |
| WeChat mini program | `CrossPlatform/wechat-miniprogram-cylsearch` |
| Flutter | `CrossPlatform/flutter_cylsearch` |
| React Native | `CrossPlatform/react-native-cylsearch` |

#### Changes through the pinned libraries (2026-12-01, against earlier commits of this branch only)

2026-12-01: the pins moved to CYLTabBarController `a707c1ff` with CollectionViewClassifyMenu `f862e740` (iOS first,
then the other platforms and the React Native iOS example). The pinned tab bar's changes describe clearer Liquid
Glass with brighter edges by default; the tags of the Android, HarmonyOS and mini program examples showed no pixel
difference from the pair before (Windows, 2026-12-01; HarmonyOS above a limit of 8 per channel). On iOS the glass tags do look different: their edges are brighter on the
Discover page, the one page compared
([before and after](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-sim-iphone18pro-ios272-20261201-discover-repin-a707c1ff-at-cbb8093e.png): iOS
Simulator iPhone 18 Pro, iOS 27.2, Xcode 27.2, `cbb8093e`, 2026-12-01 13:03 NZDT).
In the mini program the title under the plus button sits lower than the other tab titles with this pin (open, see
[the evidence](docs/merge-readiness-feat-harmonyos-parity.md)). The badge changes below came with the pair before it.

2026-12-02: the CYLTabBarController history was rewritten, so the pin moved from `a707c1ff` to the head of its
`feat/harmony-animated-item-engines`, `09e923ae` (iOS, Flutter, Android, HarmonyOS and the mini program manifests).
CollectionViewClassifyMenu moved from `f862e740` to `f92e79e1`, which names `09e923ae`. This head holds more changes than the 2026-12-01 pin (the Android tab bar
default of 64 dp, a theme API in `CYLTabBarController.h`, glass changes); their lines are not written yet.

2026-12-02: the iOS core has a `Package.swift` (Swift Package Manager; resolution still fails on one dependency, see the README),
and `Examples/CYLTabBarSPM` takes CYLTabBarController through Swift Package Manager only.

CYLTabBarController `e4647950` and CollectionViewClassifyMenu `5d40c0c7` draw every badge with CYLBadge. `master` has
none of these platforms, so only builds made from earlier commits of this branch are affected:

- Android: a search bar item's view (`CYLTagButton`) has no `tagBadgeValue`, `badgeLabel` or own badge colors; read
  `badgeValue`, `badgeAttributes` (CYLBadge's keys) and `badgeAnchorView`. ClassifyMenu's `CYLBadgeDrawable` is gone.
- HarmonyOS: the item view has no `badgeColor`, `badgeTextColor`, `badgeFont`, `badgeMinimumSize`,
  `badgeContentInsets` or `badgePositionAdjustment`; it has `badgeValue`, `badgeAttributes` and the `badge` object.
- Mini program: `cyl-tag-button` takes `badgeAttributes` instead of `badgeColor`, and `cyl-tag-cloud` is removed
  (use `cyl-tag-list`; ClassifyMenu's `cyl-tag-list-miniprogram` README, "Migration from cyl-tag-cloud").
- Android, Flutter and React Native Android: a tag image that has a label (the "hot" picture) shows as a CYLBadge text
  badge with the label as its text, because CYLBadge draws no picture there yet. iOS is unchanged.

The properties of `CYLSearchBarItem` (`badgeValue`, `badgeColor`, `badgeSize`, the insets and the position
adjustment) keep their names on every platform. A search bar item with a badge can now be wider and taller by the room
the badge needs (HarmonyOS: a 20 x 36 icon item becomes 32 x 40), so that it is not clipped.

### iOS

Compared with the five public headers of `master` (`Sources/CYLSearchViewController/*.h`). Method: every class,
protocol and enum, and every property and Objective-C selector in them, looked up in the Objective-C interface header
that this branch's core builds. Not compared: parameter and return types of methods, and Swift spellings except those of
`CYLSearchResources`. Runtime behavior was compared, by reading the code, only for the two classes kept by name. The replacements
below are the nearest interfaces; no old caller was ported to them to prove that they are equivalent.

**The language and the dependencies changed.** The core is Swift (`Sources/CYLSearchBar`), `master` is Objective-C.
Import the module (`@import CYLSearchViewController;`). The pod now depends on `CollectionViewClassifyMenu`,
`CYLAnimatedItem`, `CYLBadge`, `CYLTableViewPlaceHolder/Core` and `CYLDeallocBlockExecutor`. The deployment target
stays iOS 15.0. No resource file and no English string key of `master` is removed.

**Default placeholder icon color:** with CYLTableViewPlaceHolder `3c196dd9` (the commit the examples pin), a template
placeholder icon without an explicit color uses the label color (black in light, white in dark), not the view's tint
color. A selected icon keeps the tint color, and an explicit icon color still wins.

**Unchanged by name:** `CYLSearchBarView` and `CYLSearchBarViewDelegate` (every `master` member is there). The
Objective-C selectors of `CYLSearchResources` are unchanged too, but two of its **Swift** spellings changed:

| `master`, from Swift (type-checked against its header) | Now |
|:---|:---|
| `CYLSearchResources.resourceBundle()` | `CYLSearchResources.resourceBundle` (a property) |
| `CYLSearchResources.imageNamed("…")` | `CYLSearchResources.image(named: "…")` |

**Changed: `CYLSearchController`** is still a view controller of that name with a different interface. These `master`
members are gone:

| On `master` | Nearest now |
|:---|:---|
| `-initWithSearchDataSource:` | `-initWithContentsViewController:` (also `…resultsViewController:`, `…resultsTableViewStyle:`) |
| `delegate`, `-searchControllerDidCancel:` | `searchResultsDelegate` with `willDismissSearchController:` / `didDismissSearchController:`. The delegate is now also the results table's data source and delegate, and must implement `searchController:updateResultsForSearchString:` |
| `resultsViewController` | `searchResultsController`, `tableView` |
| `presented` | `isActive` |
| `-showInViewController:` | Create it with the contents view controller, then `-setActive:animated:` |
| `-hide:` | `-setActive:animated:`; no completion block |

**Removed:**

| On `master` | Nearest now |
|:---|:---|
| `CYLSearchResultsViewController` (all members) | `CYLSearchTableViewController`, or `CYLSearchController` with a results table |
| `CYLSearchResultsDataSource` (`resultsForQuery:`, `configureCell:withResult:`, `didSelectResult:`) | `CYLSearchControllerDelegate` (the table view methods and `updateResultsForSearchString:`), or `CYLSearchViewDataSource` |
| `CYLSearchPlaceholderView`, `CYLSearchPlaceholderKind`, `CYLSearchPlaceholderStyle`, `CYLSearchPlaceholderMessage` | CYLTableViewPlaceHolder: `CYLPlaceholderStackView` with a `CYLPlaceholderScenario`; `-showEmptyViewWithScenario:` or `-showEmptyViewWithText:detailText:buttonTitle:buttonAction:` on the controller. No one-to-one map of the old styles and messages is given |

**Behavior changes of kept API** (from reading `master`'s `CYLSearchBarView.m` and `CYLSearchResources.m` beside the
Swift code; `CYLSearchResources` looks resources and strings up the same way):

- `CYLSearchBarView` starts with the navigation field look (`applyNavigationFieldStyle` runs at creation). On a new bar:
  `searchIcon` is nil (`master`: a leading magnifier), the style is bordered (`master`: no border), the corner radius is
  18 (`master`: half the height), the shadow opacity is 0.06 (`master`: 0), the fill is white in light and black in
  dark (`master`: `tertiarySystemFillColor`), and the font is the 16 point system font scaled for Dynamic Type
  (`master`: the body text style). A search button shows inside the field.
- The default side `contentInsets` are 16 points instead of 12.
- The keyboard's search key on an empty or blank field no longer calls `searchBarViewSearchButtonClicked:`
  (`master` always called it).
- The default magnifier and the item names `search` and `camera` are image files of the core's bundle
  (`CYLSearchMagnifier`, `CYLSearchCameraViewfinder`, the project's own drawings) instead of SF Symbols. As PNG
  templates they take the tint, but they do not follow symbol configurations or scale with the text size.

**Changes against earlier commits of this branch** (not against `master`, which has no `CYLSearchView`):

- `CYLSearchView` with a `scrimColor`: results, suggestions and placeholders fill the view; before, the page was
  only as tall as them and the dimmed host showed below. The scrim shows only when there is nothing to show.
