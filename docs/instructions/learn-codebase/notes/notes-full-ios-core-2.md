> **UNVERIFIED.** Static reading of the files below at commit d571e7a4 (head of PR 78, squash-merged as e2b43c20) on 2026-12-16; nothing was built, run or tested. Claims are labeled: U (unverified lead), C (checked in the source by a second read or grep), R (reproduced by running something; you will not have any R).

# Notes: ios-core-2

## 1. Files

| path | lines total | lines read | purpose |
|:---|---:|---:|:---|
| Sources/CYLSearchBar/CYLSearchView.swift | 1612 | 1612 | The overlay search page `CYLSearchView` (bar, divider, suggestions as tags or list, results table, empty placeholders, history cache, refresh, open/close, swipe-to-dismiss), its delegate and data source protocols, `CYLSearchSuggestionStyle`, and the dictionary adapter `CYLSearchViewSettings` used by the Flutter and React Native hosts. |

Lines read equal lines total (read in four pages of up to 420 lines).

## 2. CYLSearchView.swift

### 2.1 Declarations (file order)

- `CYLSearchSuggestionStyle` (`@objc(CYLSearchSuggestionStyle)`, Int enum): `.list`, `.tags` (lines 8-18). C
- `CYLSearchViewDelegate` (`@objc`, NSObjectProtocol, every method optional, lines 23-94): `searchViewWillShow/WillClose/DidShow/DidClose(_:)`, `searchView(_:textDidChange:)`, `searchView(_:didSubmitText:) -> Bool`, `searchView(_:didChangeFocus:)`, `searchView(_:didSelectSuggestion:at:)`, `searchViewVoiceButtonClicked(_:)`, `searchViewNavigationButtonClicked(_:)`, `searchView(_:didSelectResult:)`. C
- `CYLSearchViewDataSource` (lines 101-114): required `searchView(_:resultsForQuery:) -> [Any]` and `searchView(_:configureResultCell:withResult:)`. C
- `CYLSearchView` (`public final class`, UIView; adopts `CYLSearchBarViewDelegate`, `UITableViewDataSource`, `UITableViewDelegate`; line 124). Final: cannot be subclassed. C
- `CYLSearchViewSettings` (`@MainActor`, NSObject, line 1446-1612). C

### 2.2 Public API of CYLSearchView (names, types, defaults)

Subviews and structure
- `delegate` (weak, 132); `searchBarView: CYLSearchBarView` (let, 137); `dividerView`; `suggestionsTableView` (plain UITableView); `resultsTableView` (plain UITableView); `suggestionsTagView: CYLTagListView` (computed from a private `CYLSearchSuggestionArea`, 153). C
- `contentView: UIView?` (401): your own view under the divider, inserted below `resultsTableView` and framed to the area below the bar (405, 769). Nil by default. C

Suggestions
- `suggestions: [String] = []` (423), `suggestionFilter: ((query, suggestion) -> Bool)?` (429; nil = case- and diacritic-insensitive contains, per the comment; the comparison itself lives in `CYLSearchSuggestionArea.resolve`, outside this file, so U), `showsSuggestionsForEmptyQuery = false` (434), `filteredSuggestions` (read-only, 439). Argument order of the filter closure is not documented here (U).
- `suggestionStyle = .tags` (196); `showsCopiedTextTag = false` (162; reserved tag "Text that you copied", reads the pasteboard only on tap, 1399-1407); `suggestionsFoldControl` (172), `suggestionsFoldedRowCount: UInt` (default 2 per comment, 0 = every row; the stored value is in `CYLTagListView`, so U).
- List-style cosmetics: `suggestionImage` (default `CYLSearchResources.magnifierIcon`, 445), `suggestionImageTintColor` (secondaryLabel), `suggestionBackgroundColor` (nil), `suggestionTextColor` (label), `suggestionLineBreakMode` (`.byWordWrapping`, 477), `suggestionCellConfiguration: ((UITableViewCell, String, UInt) -> Void)?` (488). C
- `submitsOnSuggestionSelection = false` (483). `focusesSearchFieldOnShow = true` (578). C

History cache
- `suggestionCachePolicy = .database` (498; SQLite per the comment; `.none` turns it off), `suggestionCacheName = "CYLSearchView"` (503), `suggestionCache: CYLSearchSuggestionCache?` (509), `suggestionCacheHeaderView`, `suggestionCacheTitleLabel`, `clearSuggestionCacheButton`, `showsSuggestionCacheHeader = true` (521), `suggestionCacheFooterTitle: String?` (528), `clearSuggestionCache()` (1249), `useMirroredSuggestionCache(_:)` (`@objc(useMirroredSuggestionCache:)`, 1233). Setting the policy or name replaces the store (`rebuildSuggestionCache`, 1242); a custom `suggestionCache` must be set after both (505-506, 1230-1231). C
- Every submitted non-blank query is added to the cache (1284-1287). Empty query shows cached queries newest first under a header (comment 494-497, logic in `CYLSearchSuggestionArea.resolve`, not in this file: U).

Results
- `resultsDataSource` (weak, 249), `searchResults` (read-only, 260), `reloadResults()` (1177), `highlightsResultMatches = false`, `resultMatchHighlightColor: UIColor?` (269-280), `resultsHeaderTitleProvider: ((String) -> String?)?` (289), `resultsHeaderTextColor` (294). C
- When `resultsDataSource` is set and the trimmed query is non-empty, results replace suggestions (`refilter`, 1130-1145). The data source is queried with the untrimmed query (1135). The data source is called on every text change, synchronously on the main thread (refilter is reached from `queryChanged`, 1258); there is no debounce. U (inferred from code path).
- Tapping a result calls `searchView(_:didSelectResult:)` and does nothing else: the page does not close (1384-1391). C

Empty states
- `showsEmptyResultsPlaceholder = false` (202), `noResultsText: String?` (non-empty text also turns the placeholder on, 209-217), `emptyResultsScenario = .noSearchResults` (223), `emptyResultsView` (239); `showsEmptySuggestionsPlaceholder = true` (556), `emptySuggestionsScenario = .noContent` (561), `emptySuggestionsView` (571). The empty-suggestions placeholder is only visible when `suggestionCache != nil` (1160), so with policy `.none` it never shows. C

Refresh (pull-to-refresh via CYLTableViewPlaceHolder)
- `refreshHandler: (() -> Void)?` (315; non-nil installs `CYLRefreshNormalHeader` on `resultsTableView` through `scrollView.cylHeader`), `isRefreshing`, `beginRefreshing()`, `endRefreshing()`. C
- Static helpers for any scroll view: `setRefreshHandler(_:for:)` (`+setRefreshHandler:forScrollView:`), `beginRefreshing(in:)`, `endRefreshing(in:)`, `isRefreshing(in:)` (345-377). C
- The docs say the handler must not capture the view controller strongly and `endRefreshing` must be called on every completion path (313, 343, 363). C

Open/close and state
- `showSearch()`, `showSearch(animated:)`, `showSearch(in:animated:)` (default animated true), `closeSearch()`, `closeSearch(animated:)`, `closeSearch(animated:completion:)`, `setActive(_:animated:)`, `isActive` (setter = non-animated), `searchOpen` (ObjC name `isSearchOpen`, 595), `install(in:)` (`installInView:`, 803), `attach(to:)` (bar button item, 1078), `animationDuration = 0.25` (632), `closesOnSubmit = true` (637), `clearsQueryOnClose = false` (894), `hidesNavigationBarDuringPresentation = false` (901), `supportsSwipeToDismissSearch = false` (619), `query`, `setQuery(_:submit:)`, `listsContent`, `showSuggestions()`, `dismissSuggestions()`, `scrimColor: UIColor?` (nil), `dividerColor` (separator), `backgroundColor` (override: nil gives systemBackground, 650-656), `setSnapsHeader(_:for:in:)` (1093). C
- The view starts hidden (`isHidden = true`, 674); `showSearch` unhides it, sets `accessibilityViewIsModal`, refilters, lays out, optionally focuses, animates alpha 0 to 1 with a 12 pt downward slide (864-874). C
- If the view has no superview, `showSearch` installs it in the key window's root view controller view (or the window), found by scanning connected `UIWindowScene`s (812-819, 833-838). If no key window is found it returns silently and nothing opens. C
- `installInView:` sets frame to the host bounds with flexible width and height, and brings itself to front (803-810). C
- Re-entrancy: both open and close use `presentationState.generation` tokens so an overtaken animation does not fire its completion events (857-863, 972-978). When a close is overtaken the `completion` closure is still called (975-977). C
- Delegate lifecycle events come from `CYLSearchPresentationState.onEvent` (717-725), not directly. The class is defined outside this file, so event exact timing beyond the comments is U. Calling `showSearch` while already open sends no events, only re-focuses (840-845). C
- State restoration: encodes keys "CYLSearchViewQuery" and "CYLSearchViewOpen" and reopens without animation (1005-1022). Needs a `restorationIdentifier` per the comment. U (UIKit restoration APIs are old; not checked whether the library wires an identifier).

Layout facts (layoutSubviews, 743-789)
- Bar is placed at the top of the safe area (`searchBarView.isPlacedByCore = true`, 681); divider height is 1/displayScale; everything else fills below. The page is the full host height unless a scrim is set, there is no `contentView` and nothing is listed, in which case the page is only the bar and the scrim dims the rest (759-765). C
- If `searchBarView.isHidden` the bar height is 0 (752), "a host with its own field hides this one". C
- Keyboard overlap is tracked by `CYLSearchKeyboardOverlap`; table bottom insets are `max(keyboardInset, safe.bottom)` (777-788). C
- `layoutSubviews` re-hides the navigation bar when the view returns to a window while the search is open (745-748). C

Swipe to dismiss
- A `UIScreenEdgePanGestureRecognizer` (via `CYLSearchEdgeSwipe.makeGesture`) is added but disabled until `supportsSwipeToDismissSearch` is YES (626-627, 726-727, 1026-1067); the issue of closing is decided by `CYLSearchEdgeSwipe.completes` (comment says a quarter of the width, rightwards; the implementation is outside this file: U). Internal methods `swipeBegan/Changed/Ended/Cancelled` are non-private (internal) so tests can call them. C
- `accessibilityPerformEscape` closes the search (1069). C

CYLSearchBarViewDelegate behaviour (1263-1334)
- Submit with blank text: no cache write, no delegate call, no close, keyboard shown again (1279-1282). C
- Submit with text: cache add, then `didSubmitText`; if the delegate returned NO or is missing and `closesOnSubmit`, the view closes; otherwise, when results are not visible, suggestions are dismissed (1288-1294). C
- Navigation button: if the delegate responds, only the delegate is called and the view stays open; otherwise closes (1300-1306). C
- Cancel closes. Voice button only forwards to the delegate. Focus begin/end forwards `didChangeFocus`. C
- Selecting a suggestion (tap on row or tag): sets field text, calls `didSelectSuggestion`, then `queryChanged` (which calls `textDidChange`), then submits when `submitsOnSuggestionSelection` (1425-1437). Order of delegate calls: didSelectSuggestion before textDidChange. C

### 2.3 CYLSearchViewSettings (1446-1612)

- Purpose: apply a plain dictionary to a `CYLSearchView` for bridged hosts (the comment names the Flutter and React Native packages). `init(view:loadImage:)`, `apply(_ map: [String: Any])`, `state() -> [String: Any]`. C
- Supported keys in `apply`: dividerColor, backgroundColor, resultsHeaderTextColor, suggestionImageTintColor, suggestionBackgroundColor, suggestionTextColor, suggestionLineBreakMode, suggestionCacheFooterTitle, showsEmptySuggestionsPlaceholder, emptySuggestionsScenario, animationDuration, closesOnSubmit, showsVoiceButton, suggestionFilter (boolean true plus a `suggestionMatches` string array), resultsHeaderTitle with resultsHeaderQuery, suggestionImage (location string; empty string shows no icon). Any other key is ignored. C
- A key that is absent (or unparseable) restores the value the view had before the key was first applied (1578-1583). C
- Colors: ARGB number or "#RRGGBB" / "#AARRGGBB" (1471), parsed by `CYLSearchBarItem.look(color:)` (1596, defined elsewhere: U for the exact formats).
- Line break names: wordwrapping, charwrapping, clipping, truncatinghead, truncatingtail, truncatingmiddle, with optional "by" prefix, case-insensitive (1599-1611). C
- The doc says Android keys `showsSuggestionsLaunchView` and `alwaysShowsSearchResultsController` are ignored on iOS (1442-1444). C
- `state()` keys: isActive, searchOpen, isRefreshing, isEmptyViewShowing, searchBarMaxY, filteredSuggestions, listsContent, history (1521-1533). `searchBarMaxY` is 0 when the view has no window. C
- `emptySuggestionsScenario` name resolves through `CYLPlaceholderScenarioCatalog.scenario(named:)`; `.count` means unknown and yields nil (1497-1498). C

### 2.4 Surprises and defects

1. C. `cellForRowAt` for suggestions indexes `filteredSuggestions[indexPath.row]` without a bounds guard (1363), while the results branch guards (1356). Rows are bounded by `numberOfRowsInSection` so this is probably safe; a crash needs a stale reload.
2. C. `showSearch` returns silently with no key window (833-836); no error, no delegate event.
3. C. The `finish` closures capture `self` strongly (858, 973); they are short-lived UIView animation completions, so no lasting cycle.
4. C. `showCopiedTextMessage` adds a label to `self` using the width of `bounds` and removes it after 2 s (1409-1420); it is not tied to layout, so rotation in the 2 s leaves it mis-sized (U).
5. C. `CYLSearchViewSettings` is `@MainActor` but `CYLSearchView` carries no `@MainActor` annotation; main-thread use of the view is by convention (UIView). The comment and annotation are inconsistent.
6. C. The section marker "MARK: - Opening and closing" appears twice (590 and 796).
7. C. The comment at 341 reads "`the system search controller`" with stray backticks (cosmetic).
8. C. `refilter()` runs on many setters (e.g. changing `showsEmptyResultsPlaceholder`) and calls the results data source each time; with a heavy data source this can be costly and, because it is synchronous, can call `resultsForQuery` during `init` paths only if `resultsDataSource` is set early (it is weak and nil in `commonInit`, so no).
9. U. The class is not annotated for Swift 6 concurrency; `DispatchQueue.main.asyncAfter` and UIKit calls assume main thread.
10. C. `attach(to:)` assigns `item.target = self` (1079); UIBarButtonItem holds target weakly, so the host must keep the search view alive (U on UIKit semantic).

## 3. Integrator facts

- Create with `CYLSearchView(frame:)` or from a storyboard (`init?(coder:)`); it starts hidden (CYLSearchView.swift:660-674, 674). C
- Open with `showSearch()`; if it has no superview it installs itself in the key window's root view, otherwise call `install(in:)` or `showSearch(in:animated:)` first (803, 824-838, 883). C
- Close with `closeSearch()`; after a submit it closes by default unless the delegate returns YES from `searchView(_:didSubmitText:)` or `closesOnSubmit` is NO (637, 1288-1294). C
- Provide suggestions via `suggestions` and/or results via `resultsDataSource` (both protocol methods required); results replace suggestions for a non-blank query (249, 1134). C
- Defaults that surprise: suggestions show as tags (196), the history cache is on and persists to a local database (498), the empty-suggestions placeholder is on (556), the field is focused on show (578), the navigation bar is not hidden (901), swipe-to-dismiss is off (619). C
- Pull to refresh on `resultsTableView` via `refreshHandler`; call `endRefreshing()` on every path; capture the controller weakly (315, 363). It needs CYLTableViewPlaceHolder (imports at lines 1-3: CollectionViewClassifyMenu, CYLTableViewPlaceHolder, UIKit). C
- Dependencies imported: `CollectionViewClassifyMenu` (tag list), `CYLTableViewPlaceHolder` (placeholders, refresh header). C
- The class is `final` and requires iOS 14 or later at minimum because of `UIListContentConfiguration` and `UIBackgroundConfiguration` (1364, 1372); the project minimum is iOS 15 per AGENTS.md, not this file. U for the exact minimum.
- The view should be used on the main thread only (UIKit). U
- The tag "Text that you copied" is reserved text for the copied-text suggestion (162). C
- Class names in Objective-C: `CYLSearchView`, `CYLSearchViewDelegate`, `CYLSearchViewDataSource`, `CYLSearchSuggestionStyle` (`CYLSearchSuggestionStyleTags/List`), `CYLSearchViewSettings`. C

## 4. Hand-offs

- The suggestion matching, history resolve rules (`CYLSearchSuggestionArea.resolve`), `CYLSearchSuggestionStore`, `CYLSearchSuggestionCachePolicy`, `CYLSearchMirroredSuggestionCache`, `CYLSearchHistoryObserver`: other ios-core note (files defining these).
- `CYLSearchBarView` (props `isPlacedByCore`, `navigationIcon`, `showsVoiceButton`, `submit()`, `showKeyboard()`): the note of the file that defines it.
- `CYLSearchPresentationState`, `CYLSearchEdgeSwipe`, `CYLSearchKeyboardOverlap`, `CYLSearchHeaderSnapper`, `CYLSearchEmptyViewSlot`, `CYLSearchResultHighlight`, `CYLSearchDimmingView`: same.
- `CYLSearchViewSettings` key list and `state()` keys: the Flutter and React Native bridge notes (keys must match the Dart and TypeScript sides); the Android option names `showsSuggestionsLaunchView` and `alwaysShowsSearchResultsController` belong to the `CYLSearchController` note.
- Skills: .agents/skills/cyl-docs (public integration steps for `CYLSearchView`), .agents/skills/cyl-api-map (defaults and symbol list), .agents/skills/cyl-verify (refresh handler and keyboard-overlap checks).
