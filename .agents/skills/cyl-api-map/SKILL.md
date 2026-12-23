---
name: cyl-api-map
description: "Find the public API of CYLSearchViewController (search bar, search controller, search page, page-load state, resources, history cache) and of the CYLTableViewPlaceHolder and CYLTabBarController APIs its example uses. Use before writing or reviewing code that calls them."
---

# Public API map

Example request: "Use the cyl-api-map skill to find the exact API to show a search page with suggestions and pull-to-refresh."

## CYLSearchBar (this repository's core)

`Sources/CYLSearchBar`, module `CYLSearchViewController` (`@import CYLSearchViewController;` /
`import CYLSearchViewController`): 20 Swift files. Design: `docs/search-core-merge.md`.
Checked against commit e2b43c20 (2026-12-16).

| Need | Public API |
|:---|:---|
| A search bar at the bottom, above the tab bar (product `CYLBottomSearchBar`, pod `CYLSearchViewController/BottomBar`) | `CYLSearchBarView.bottomSearchBar(placeholder:)`, `installAtBottom(of:scrollView:)`, `bottomFadeColor`; `CYLTabBarController` sets the room by default, conform to `CYLSearchBottomBarGeometry` to override; optional round button: `navigationImage`, `navigationAccessibilityLabel`, `navigationHandler` (docs/bottom-search-bar.md) |
| A search bar (one field) | `CYLSearchBarView` (`mode = .single`, the default), `CYLSearchBarViewDelegate` (all methods optional); style: `appearanceStyle` (`CYLSearchBarAppearance`, `applyDefaultAppearance()`), `searchBarStyle` (`.plain`, `.bordered`), `applyPreset(_:)` with `CYLSearchBarPreset`, `applyNavigationFieldStyle()` (a new bar already has this look) |
| Search controller around a table (header bar or navigation item) | `CYLSearchController(contentsViewController:)`, `installSearchBar(asHeaderOf:)`, `install(in:)` (navigation item), `showSearch(animated:)`, `closeSearch(animated:)`, `searchResultsDelegate` (weak: keep your own reference), `CYLSearchControllerDelegate` (one required method), `snapsHeaderSearchBar`; table-view-controller form: subclass `CYLSearchTableViewController` (`showsSearchBar`, `setUpSearchBar()`) |
| Address completion, settings from a dictionary | `CYLSearchURLCompletion` (default engine Google; no scheme allow-list); `CYLSearchViewSettings` (property names as keys; used by the Flutter and React Native hosts) |
| Several searches side by side | `CYLSearchBarView.mode = .multiple`; `searches`, `selectedSearchIndex` (`NSNotFound` when none), `isEditingNewSearch`, `newSearchButton`, `beginNewSearch()`, `completeSearch()`, `addSearch(_:)`, `selectSearch(at:)`, `removeSearch(at:)`; delegate `searchBarView(_:textDidChange:at:)`, `searchBarView(_:didCompleteSearch:at:)`, `searchBarView(_:didRemoveSearchAt:)`, `searchBarView(_:didSelectSearch:at:)` |
| Buttons inside the bar | `CYLSearchBarItem` (`addItem(_:)`, `CYLSearchBarItemStyle`); default search button: `showsSearchButton` (default true), `searchButtonStyle` (`.icon` default, `.text`), `searchButtonHandler`, `searchButtonItem` |
| Place the bar in a navigation bar | `CYLSearchBarView.embedInNavigationBar(of:)` (the system navigation bar when the controller has one, else a core-made `CYLSearchNavigationBar`); a bar added directly to a view controller's view is moved there by default (`embedsInNavigationBar`, default true; set false to keep it); `CYLSearchNavigationBar.holding(_:)`, `holding(_:showsBackButton:)` with `backHandler` (the bar never pops itself; the host decides) |
| Back button | In a system navigation bar the system back button is used; the bar's own arrow is `navigationIcon = .arrow`, `showBackButton(animated:)`, `hideBackButton(animated:)`, `backButtonProgress`, `goBack()` (calls the `CYLSearchNavigationBar.backHandler` when the bar sits in one with a back item, else the navigation button tap); `pushesOnTap` + `onFirstLevelTap` for a first-level bar; `focusesOnAppear` focuses only on a second-level or deeper page |
| Web page load (address bar) | `CYLSearchPageLoadState` (events `pageStarted(_:)`, `progressChanged(_:)`, `pageFinished(_:)`, `pageFailed(_:description:)`, `pageLeft()`, `refreshStarted()`, `retryStarted()`; `phase`, `progress`, `addChangeObserver(_:)`); `CYLSearchBarView.bindLoadState(_:)` animates the search icon, `bindLoadState(_:hudContainer:)` also adds `CYLSearchLoadProgressHUD` (top bar) and `CYLSearchLoadErrorPage` (Retry calls `loadRetryHandler`); `showsBackForwardButtons`, `canGoBack`, `canGoForward`, `submittedAddress`, `searchEngineURLTemplate`; `CYLSearchPageLifecycle.onPageDealloc(_:teardown:)` |
| Search icon animation engine | `searchIconLoadProgress`, `preferredSearchIconEngine` (nil takes the only loaded engine besides GIF), `resolvedSearchIconEngine`, `availableSearchIconEngines`, `searchIconAnimatesFramesWithoutEngine` (default true: frame-by-frame magnifier when no engine plays); engine names in `CYLSearchIconEngines` (`lottie`, `gif`, `rive`, `pag`, `svga`, `available`) |
| Bar style values | `CYLSearchBarAppearance` (`defaultAppearance`, copyable) |
| Search page: suggestions, results, empty placeholders | `CYLSearchView`, `CYLSearchViewDelegate`; `showSearch(in:animated:)`, `closeSearch(animated:completion:)`, `searchOpen` (Objective-C `isSearchOpen`) |
| Results | `CYLSearchView.resultsDataSource` (`CYLSearchViewDataSource`), `resultsTableView`, `searchResults`, `reloadResults()`; delegate `searchView(_:didSelectResult:)` |
| Pull-to-refresh (the only refresh API) | `CYLSearchView.refreshHandler`, `beginRefreshing()`, `endRefreshing()`, `isRefreshing`; for any scroll view `CYLSearchView.setRefreshHandler(_:for:)`, `beginRefreshing(in:)`, `endRefreshing(in:)`, `isRefreshing(in:)` |
| Images, strings, suggestion cache | `CYLSearchResources`, `CYLSearchSuggestionCache` (protocol), `CYLSearchSuggestionCachePolicy` |

## CYLTableViewPlaceHolder

Use the dependency's public headers only (umbrella `CYLTableViewPlaceHolder/CYLTableViewPlaceHolder.h`):

| Need | Public API |
|:---|:---|
| Empty-state view | `CYLPlaceholderView`, `CYLPlaceholderStyle`, `CYLPlaceholderStackView` scenarios (`CYLSearchView.emptyResultsScenario`, `emptySuggestionsScenario`) |
| Empty-state callback | `CYLTableViewPlaceHolderDelegate` |
| Reload and placeholder update | `UITableView (CYLTableViewPlaceHolder)`, `-cyl_reloadData` |
| Pull-to-refresh | not called directly: `CYLSearchView`'s refresh API wraps CYLTableViewPlaceHolder's normal header |

Keep the sample independent of the pod's private implementation. Put search
data access behind a project-owned protocol if it grows beyond local demo data.

## CYLTabBarController

Umbrella header: `<CYLTabBarController/CYLTabBarController.h>`. Upstream docs
at commit `caf3c92`
(`https://github.com/ChenYilong/CYLTabBarController/blob/caf3c925966f71edfc87d1dd2ed9f03cbad6aba1/docs/<Name>.md`):

| Need | Public API | Upstream doc |
|:---|:---|:---|
| Create from a local file (default) | `+tabBarControllerWithConfigurationFile:error:` | Configuration-File |
| Edit the dictionary first (add an action) | `+configurationWithContentsOfFile:error:`, `-initWithConfiguration:` | Configuration-File |
| Tabs | `CYLTabBarControllerTabBarItemsAttributes`, `CYLTabBarItemTitle` / `Image` / `SelectedImage` / `Identifier` | Configuration-File |
| Plus button and its child page | `CYLTabBarControllerPlusButton` + `CYLTabBarItemPageIdentifier`; `CYLTabBarControllerPlusButtonAction` | Configuration-File, PlusButton |
| Pages for page IDs | `CYLTabBarPageRegistry.sharedRegistry`, `-registerPageProvider:forPageIdentifier:`, `CYLTabBarControllerPageRegistry` | Tab-Page-Registry |
| Plus button in code (only when asked) | `+[CYLPlusButton cyl_registerPlusButtonWithAttributes:action:context:]` | PlusButton |
| Plus page navigation title | `CYL_NAVIGATION_TITLE_FOLLOWS_TAB_BAR_ITEM` | Update-Tab-Bar-Items-In-Place |
| Badges on the plus button | `-cyl_showBadge`, `-cyl_showBadgeValue:…` | PlusButton-Badge |
| Accessibility identifiers | tab accessibility API | Tab-Accessibility |

## Task log before every task

Before any task, log it as `TODO` in the most suitable document in `docs/`
(else `docs/task-log.md`): context, the user's requirements, the user's prompt
(verbatim plus English translation) and a status line. Commit and push it,
then start; mark it `DONE (YYYY-MM-DD)` with the result when the task ends.
Full rule: `AGENTS.md`, "Task log before every task".
Also before any task: check other sessions, mark `TODO` and the branch at the top of the session, write
acceptance criteria (full marks, pass), score until it passes, end with the missing points as `TODO`s
(`cyl-task-start`).

## Swift

Swift code follows `docs/swift-coding-standard.md` and the third-party Swift skills in `.agents/skills`
(`swift-api-design-guidelines`, `swift-language`, `swift-concurrency`, `swift-testing`, `swift-architecture`,
`uikit`, `uikit-layouting`). The core's translation and its score: `docs/swift-migration.md`.

## Screenshots

Screenshots of builds and CI/CD: committed, shown in `docs/`, clear originals, labeled with platform,
environment, version or commit, and time; README updated at key milestones (`AGENTS.md`, "Screenshots of builds
and CI/CD").

## Open pull requests and issues of projects we translate

When we translate or port another GitHub project's code (for example `android/`), merge its open pull requests
(before translating, or translate and merge them afterwards), list its open issues in a `docs/` table (issue link,
description, fix status `TODO`), fix them in our code and score after every fix until 100; a translation that has not
started begins at 60. Full rule: `AGENTS.md`, same section.

## Sub-repositories

CollectionViewClassifyMenu and CYLTableViewPlaceHolder are sub-repositories: pinned to their newest commit (never a
local path in a commit), used through an enum or parameter of the core, shown in the example, on every platform.
CYLTableViewPlaceHolder shows its empty-content placeholder when a search has no results. Follow the
`cyl-sub-repositories` skill.

## Screenshot stitching order

Stitched screenshots: stacked top to bottom first, then two columns over several rows, then one row of at most
three. Correction (user, 2026-11-12): the original wording, "prefer the horizontal arrangement" and "worst is horizontal stitching", contradicted itself; the rule is to prefer the vertical arrangement, one image per row stacked top to bottom.

## Swift core: examples adapt to the core (added 2026-11-13)

When an Objective-C to Swift change of the core breaks an example's build, fix the example: example code has the lowest weight of all code here. Change any example code as needed; never keep a core API, overload, shim or deprecated alias only because an example uses it, and never lower the Swift core's quality (naming, types, optionality, access control) to fit an example. Compatibility matters only for callers outside the examples (published API users). The Swift coding standard (docs/swift-coding-standard.md) decides. Rule and context: [docs/swift-migration.md](../../../docs/swift-migration.md).
