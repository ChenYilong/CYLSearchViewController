# iOS API Alignment (Android core → iOS)

The reverse of [android-api-alignment.md](android-api-alignment.md): every public API and feature of the Android core
(the code published to Maven / Gradle: `android/merged/cylsearch`, and the Android libraries of the sub-repositories
this project ships with, such as CollectionViewClassifyMenu's tag views) next to its iOS counterpart.

## DONE (2026-11-17): Android core → iOS table, score to 100, then iOS → Android

- Prompt (verbatim): "找到下面描述中相关的文档，如果没有就新建，如果有就插入：将iOS端与Android的core核心代码，制作一个表格，第一列为Android 端core核心代码的API以及功能列表，第二列为功能描述，第三列为iOS端对应的api或者功能。第三列默认为TODO。制作评分系统，第三列没有TODO 为满分，全部是TODO为0分。制作表格完成后，第一步 寻找iOS端对应的api和功能。第二：打分。第三步：开始实现iOS端没有的功能。和api。第三步：更新iOS端example 使用新增api 和功能，复刻Android的对应的example。我举例说明：android端有一个拖拽tag 的功能，以及诸多API。iOS端则完全没有。你需要标记todo，然后先实现core核心代码，然后复刻example。第二个例子，第一个的例子中其中的tag 结构比iOS端丰富。左侧为icon中间为title，右侧为总是固定保留的删除icon。iOS端缺少删除icon。你应该首选修改core核心代码，将iOS端的封装好的icon加title的组合再merge进android的逻辑，新增删除icon。并支持点击事件 允许拖拽事件。并保持iOS端与android的核心空间代码逻辑一致，API一致。并且taglist也应展示删除tag的演示。删除后更新list数据源后展示是否重新布局。100分后，再制作一个表格格式类似，第一列为iOS端api与功能，第二列描述，第三列为android端的对应，默认TODO，制作评分系统. 找到下面描述中相关的文档，如果没有就新建，如果有就插入：全英文写入：制作一个表格，第一列为，第二列为功能描述，第三列为 对应的api或者功能。第三列默认为TODO。制作评分系统，第三列没有TODO 为满分，全部是TODO为0分。制作表格以及评分系统完成后，第一步 尝试搜索现有代码，尝试匹配TODO项，寻找对应的api和功能。第二：打分。第三：。开始逐一处理TODO。并更新TODO为对应实现。第四步骤：打分。如此循环往复一直到满分为止。同样优先更新核心组件，使用example展示用法。"
- Prompt (English): "Find the related documents (create one if none) and insert: a table of the iOS and Android core
  code. Column 1: the Android core APIs and features; column 2: what each does; column 3: the iOS counterpart, `TODO`
  by default. Scoring: no `TODO` in column 3 is 100, all `TODO` is 0. Then (1) find the iOS counterparts, (2) score,
  (3) implement on iOS what it lacks, (4) update the iOS example to use the new APIs, copying the Android example.
  Example 1: Android has tag dragging and many APIs; iOS has none: mark TODO, implement the core first, then copy the
  example. Example 2: the Android tag is richer: icon on the left, title in the middle, an always-present delete icon on
  the right; iOS lacks the delete icon. Change the core first: merge iOS's icon + title tag into the Android logic, add
  the delete icon, support tap and drag, keep the iOS and Android core logic and API the same, and show tag deletion in
  the tag list demo (after deleting, update the data source and show the relayout). After 100, make the reverse table
  (column 1 iOS APIs, column 2 description, column 3 Android counterpart, `TODO` by default) with its score. Write the
  general process in English into the related documents: a table (column 1 an API or feature, column 2 its
  description, column 3 the counterpart, `TODO` by default), scored (no `TODO` = 100, all `TODO` = 0); then search the
  code to match the `TODO` rows, score, resolve the `TODO` rows one by one (each becomes its implementation), score,
  and repeat until 100. Core components first; examples show the usage."
- Rule written: `AGENTS.md`, "API parity tables"; skill `cyl-api-parity`.
- Status (2026-11-17, second pass): step 1 (match existing code) and step 2 (score) done again: 99 (923 of 924).
  - Section A (this repository's core): 100. The 27 `TODO` rows were Android stand-ins for UIKit types
    (`CYLSearchBarItemState` → `UIControl.State`, `CYLTextAutocapitalizationType` → `UITextAutocapitalizationType`,
    `CYLLineBreakMode` → `NSLineBreakMode`, `fontSize` → `UIFont.pointSize`, …) that the iOS API already takes, plus
    two cache policy cases the matcher missed (Kotlin `UserDefaults` vs Swift `userDefaults`). No iOS code was
    missing.
  - Section B (CollectionViewClassifyMenu): 99. Measured at that repository's newest commit (`41aec0d`,
    `feat/harmony`), where its iOS core became Swift and reached its own Android → iOS parity
    (`docs/android-ios-api.md` there, 611 / 611). The generator now reads that table, then `MANUAL` for the Swift
    renames of the selectors (`deleteItemAtIndexPath` → `deleteItem(at:)`, `scrollToSection` →
    `scroll(toSection:animated:)`, …).
  - The reverse table ([android-api-alignment.md](android-api-alignment.md)) is still 100: the two new rows,
    `viewDidLayoutSubviews()` of `CYLSearchController` and `CYLSearchResultsViewController`, are UIKit overrides
    (N/A), like `viewDidLoad()`.

### Follow-ups (all DONE, 2026-11-17)

- Status (2026-11-17, third pass): 99 (917 of 924); A 100, B 98. The generator now checks every bare name it takes
  from the sub-repository's table against the iOS sources it measures (`existsInIOS`): that table lags behind its own
  Swift migration. 38 of its names were missing: 23 lived in `TagCollectionView/` (now searched), 9 are Swift
  replacements now in `MANUAL` (`CYLMenuColorFromString` → `UIColor.cylMenuColor(from:)`, `CYLTagHeightForFont` →
  `CYLTagMetrics.tagHeight(for:minimumHeight:)`, `CYLMenuAnimationURLWithOptions` →
  `URL.cylAddingAnimationOptions(_:)`, `filterParamsArray` → `CYLMultipleFilterController.selectedIndexPaths()`, …),
  and 6 were removed from iOS (below). Rows matched only by name were reviewed (114): 2 were wrong
  (`CYLSearchSuggestionCell.imageView` / `textLabel` had matched `CYLSearchPlaceholderView`) and now name the
  suggestion row's `UIListContentConfiguration.image` / `.text`. Cells with prose are no longer wrapped in backticks.
- Result (2026-11-17, fourth pass): Android core → iOS 100 (924 of 924, CollectionViewClassifyMenu measured at
  `652e084`); iOS → Android 100 ([android-api-alignment.md](android-api-alignment.md), 397 rows). Follow-up: the
  CollectionViewClassifyMenu pin bump (items below), blocked by its Objective-C API, DONE below.
- DONE (generator review): see the third pass above.
- DONE (2026-11-17): the multiple filter's state object. Restored on iOS by CollectionViewClassifyMenu `a3c2e1f`
  (`CYLFilterParamsTool`, `CYLFilterBaseController.settingArray`, Swift, Android logic); the rows match again.
- DONE (2026-11-17): `CYLTag.resetColors()` on iOS, by CollectionViewClassifyMenu `f77cd48` (same logic as Android,
  `colors = CYLTagColors()`, tested in `CYLGeneralHelpersTests`). That commit also fixed its generator, which skipped
  every Kotlin class with a primary constructor over several lines (122 missing rows); its tables are now 733 / 733
  (Android → iOS) and 762 / 762 (iOS → Android). This session found and fixed the same parser bug in parallel; the
  other session's commit landed first, so this session's duplicate was dropped.
- DONE (2026-11-17, pending CI): the CollectionViewClassifyMenu pin bump, from `f972416` (2026-11-12) to
  `ec52480` (its newest commit, `feat/harmony`) in `Podfile`, `android/merged/gradle.properties` and both
  CrossPlatform example Podfiles.
  - Blocker removed in that repository: `477323d` made every Objective-C-representable `CYLTagListView` member
    `@objc` again (another session); `ec52480` (this session) added Objective-C's `tagClickHandler` (index and title),
    called for the same taps as the Swift `tagClickHandler`, whose `CYLTag` Objective-C cannot see.
  - Fold position rename (`inline` → `tail`, `bottom` → `footer`, `topTrailing` / `topLeading` → `headerTrailing` /
    `headerLeading`; the Objective-C factory became `-initWithPosition:content:`): iOS core and example, the
    Objective-C test (which now reads `suggestionsFoldControl` instead of the tag list's member), the Android core,
    test and example, the Flutter plugin (iOS and Android) and the React Native wrapper (iOS and Android). The
    React Native and Flutter wrappers keep their own strings (`"inline"`, `"bottom"`, `"topTrailing"`,
    `"topLeading"`) and also accept the library's new names.
  - React Native iOS: imports `CollectionViewClassifyMenu-Swift.h` (the pod ships no headers since its Swift
    migration) and reports taps through Objective-C's `tagClickHandler`.
  - Verified since: the macOS session's `pod install` and the iOS, Flutter and React Native builds of 2026-11-19
    ([animated-icon-component.md](animated-icon-component.md), rows 37 and 38). Original note: not verified here (Linux: no Xcode, no Android SDK; CocoaPods could not reach its spec CDN through this session's
    proxy, so the three `Podfile.lock` files still name `f972416` and CI's `pod install` re-resolves the pod). To
    verify: iOS CI (build, analyze, unit tests), the Android build and tests, and the React Native and Flutter
    examples on a Mac.

## Score log

Score = rows whose iOS column is not `TODO` / rows × 100 (no `TODO` = 100, all `TODO` = 0).

| Date | Step | Score |
| :--- | :--- | :--- |
| 2026-11-17 | Table generated; iOS counterparts matched from the iOS-to-Android table and by name | 82 (760 of 917) |
| 2026-11-17 | Regenerated against CollectionViewClassifyMenu's newest commit `41aec0d` (Swift iOS core, more rows; name matching found fewer) | 72 (668 of 924) |
| 2026-11-17 | Step 1: the sub-repository's own Android → iOS table read for section B | 94 (875 of 924) |
| 2026-11-17 | Step 1: `MANUAL` map (UIKit types for the Android stand-ins, Swift selector renames) and case-insensitive enum cases; A 100, B 99 | 99 (923 of 924) |
| 2026-11-17 | Review: sub-repository table names checked against the Swift sources (38 missing, 15 after adding `TagCollectionView/`) | 98 (908 of 924) |
| 2026-11-17 | Step 3: 9 Swift replacements mapped; 2 wrong name matches corrected; 7 rows left that need the sub-repository | 99 (917 of 924) |
| 2026-11-17 | Measured at CollectionViewClassifyMenu `652e084`: `CYLTag.resetColors()` and the filter state object exist on iOS | 100 (924 of 924) |
| 2026-12-12 | Regenerated after weeks without a run (no workflow runs this script): section A had 404 rows and 39 `TODO` (90); the iOS core got the counterparts (36 implemented, 2 existing names, 5 N/A with a reason): A 100. Section B measured at the pin `c8e913f`: 8 `TODO` (closed in CollectionViewClassifyMenu pull request 76, not merged) | 99 (1182 of 1190) |
| 2026-12-12 | Regenerated for the URL style and web view support of the Android core (docs/web-view-support.md; pull requests 59 and 60): 33 new rows in section A (back and forward buttons 12, URL field and page load coordinator 21). 29 are `TODO`; 4 members of `CYLSearchPageLoadState` (`phase`, `url`, `progress`, `isRefreshing`) are matched by name only and have no iOS counterpart either: the iOS port is the Mac session's. A 93, B 98 | 96 (1187 of 1224) |
| 2026-12-13 | Five new rows in section A for the address page (docs/web-view-support.md): `CYLSearchBarView.isURLField`, `CYLSearchView.launchTagView`, `showsHistoryAndSuggestionsLaunchView`, `suggestionsSectionTitle`, `showsLaunchViewUntilTextChanges`; all `TODO` (the iOS port is the Mac session's). The rows were inserted from the script's output; section B was not regenerated, because the sparse checkout of CollectionViewClassifyMenu in this worktree has no iOS sources (the script then scores B 4). A 92, B 98 | 96 (1187 of 1229) |
| 2026-12-18 | Regenerated section A at `861be0a8` (the generated table of 2026-12-12 and 2026-12-13 was stale: the back and forward buttons, `CYLSearchPageLoadPhase`, `CYLSearchPageLoadState` and `CYLSearchURLCompletion` exist in `Sources/CYLSearchBar`). Section B was not regenerated (this worktree has no CollectionViewClassifyMenu checkout: the script gave 0 rows) and is kept from 2026-12-12. `CYLSearchBarView.isLoading` is matched by name to `CYLSearchPageLoadState.isLoading` only; the bar has no such member yet. A 98 | 98 (1240 of 1257) |
| 2026-12-18 | Regenerated section A at `c6fd7da7` after the iOS port of the URL field input (`isLoading`, `isURLField`, `applyURLFieldInput`, `selectsAllOnFocus`, `searchBarViewStopButtonClicked`) and the launch view members of `CYLSearchView`. Section B kept from 2026-12-12 (no checkout). One `TODO` is left in A: `CYLSearchPageLoadCoordinator` (owner decision pending). A 99 | 99 (1248 of 1257) |

To regenerate: section B needs the tag library's iOS sources and its own table, which the Gradle checkout (sparse, `android` only) does
not hold. In `android/merged/.cyl-deps/CollectionViewClassifyMenu` run
`git -c http.version=HTTP/1.1 sparse-checkout set android CollectionViewClassifyMenu TagCollectionView docs`, then
`node android/merged/scripts/ios-alignment.mjs`. Without that checkout the script writes section B with 0 rows: do not commit that.

## Table

Rows: 1257; matched 1248, TODO 9; score 99/100 (generated by `android/merged/scripts/ios-alignment.mjs`).
Rows: 1257; matched 1240, TODO 17; score 98/100 (generated by `android/merged/scripts/ios-alignment.mjs`).

### A. CYLSearchViewController: `android/merged/cylsearch` → `Sources/CYLSearchBar`

Rows: 471; matched 470, TODO 1; score 99/100.

| Android API or feature | Description | iOS counterpart |
| :--- | :--- | :--- |
| **class `CYLSearchBarAppearance`** | The merged default style of a `CYLSearchBarView` (iOS `CYLSearchBarAppearance`): colors, placeholder and Cancel texts, icons and the field's background. | **class `CYLSearchBarAppearance`** |
| `CYLSearchBarAppearance.font` | The typeface of the text, the placeholder and Cancel. | `CYLSearchBarAppearance.font` |
| `CYLSearchBarAppearance.fontSize` | The text size in sp. | `CYLSearchBarAppearance.font` (`UIFont.pointSize`) |
| `CYLSearchBarAppearance.textColor` | The text color. | `CYLSearchBarAppearance.textColor` |
| `CYLSearchBarAppearance.placeholderColor` | The placeholder color. | `CYLSearchBarAppearance.placeholderColor` |
| `CYLSearchBarAppearance.placeholder` | The placeholder text. | `CYLSearchBarAppearance.placeholder` |
| `CYLSearchBarAppearance.cancelTitle` | The Cancel button's title. | `CYLSearchBarAppearance.cancelTitle` |
| `CYLSearchBarAppearance.tintColor` | The color of Cancel and of the cursor. | `CYLSearchBarAppearance.tintColor` |
| `CYLSearchBarAppearance.searchIcon` | The magnifier. | `CYLSearchBarAppearance.searchIconImage` |
| `CYLSearchBarAppearance.clearIcon` | The clear button's icon. | `CYLSearchBarAppearance.clearIconImage` |
| `CYLSearchBarAppearance.fieldBackgroundColor` | The field's background color. | `CYLSearchBarAppearance.textFieldBackgroundColor` |
| `CYLSearchBarAppearance.fieldBorderColor` | The field's border color. | `CYLSearchBarAppearance.textFieldBorderColor` |
| `CYLSearchBarAppearance.fieldCornerRadius` | The field's corner radius in dp; negative makes a capsule. | `CYLSearchBarAppearance.textFieldCornerRadius` |
| `CYLSearchBarAppearance.textFieldBackgroundImage` | The background image of the text field (QMUI `SearchBarTextFieldBackgroundImage`); wins over `fieldBackgroundColor`. | `CYLSearchBarAppearance.textFieldBackgroundImage` |
| `CYLSearchBarAppearance.barBackgroundImage` | The background image of the whole bar (QMUI `SearchBarBackgroundImage`); wins over `barBackgroundColor` and `barBorderColor`. | `CYLSearchBarAppearance.barBackgroundImage` |
| `CYLSearchBarAppearance.barBackgroundColor` | The color behind the whole bar; null leaves it transparent. | `CYLSearchBarAppearance.barBackgroundColor` |
| `CYLSearchBarAppearance.barBorderColor` | The color of the bar's bottom border, one pixel wide; null draws none. | `CYLSearchBarAppearance.barBorderColor` |
| `CYLSearchBarAppearance.hidesBarBackground` | Whether a bar without a background image, color or border draws no background at all (the bar stays transparent, as the legacy iOS CYLSearchBar did). | `CYLSearchBarAppearance.hidesBarBackground` |
| `CYLSearchBarAppearance.copy` | A copy that can change without changing this one (iOS `copy`). | `CYLSearchBarAppearance.copy(with:)` |
| `CYLSearchBarAppearance.applyTo` | Sets every value that is not null on `bar` (what `CYLSearchBarView.appearanceStyle` calls). | `CYLSearchBar.appearanceStyle` (assigning a style applies it) |
| **enum `CYLSearchBarBackForwardButtonStyle`** | The look of the back and forward buttons (`backForwardButtonStyle`): `Flat` is a solid circle, `LiquidGlass` a translucent, lightly bordered circle that lets the page behind show t | **enum `CYLSearchBarBackForwardButtonStyle`** |
| `CYLSearchBarBackForwardButtonStyle.Flat` | — | `CYLSearchBarBackForwardButtonStyle.flat` |
| `CYLSearchBarBackForwardButtonStyle.LiquidGlass` | — | `CYLSearchBarBackForwardButtonStyle.liquidGlass` |
| **enum `CYLSearchBarNavigationIcon`** | The icon of the navigation button before the field (lapism `NavigationIconCompat`). | **enum `CYLSearchBarNavigationIcon`** |
| `CYLSearchBarNavigationIcon.None` | No navigation button. | `CYLSearchBarNavigationIcon.none` |
| `CYLSearchBarNavigationIcon.Arrow` | A back arrow. | `CYLSearchBarNavigationIcon.arrow` |
| `CYLSearchBarNavigationIcon.Search` | A magnifier. | `CYLSearchBarNavigationIcon.search` |
| **enum `CYLSearchBarIconPosition`** | Where the search button sits while the bar is iconified. | **enum `CYLSearchBarIconPosition`** |
| `CYLSearchBarIconPosition.Trailing` | At the end, like an Android `SearchView` in a toolbar. | `CYLSearchBarIconPosition.trailing` |
| `CYLSearchBarIconPosition.Center` | In the middle, like a floating action button that opens a search card. | `CYLSearchBarIconPosition.center` |
| `CYLSearchBarIconPosition.Leading` | At the start. | `CYLSearchBarIconPosition.leading` |
| **enum `CYLSearchBarExpansionAnimation`** | How the field opens and closes when `iconified` changes with animation. | **enum `CYLSearchBarExpansionAnimation`** |
| `CYLSearchBarExpansionAnimation.Fade` | The field grows from the icon and fades in. | `CYLSearchBarExpansionAnimation.fade` |
| `CYLSearchBarExpansionAnimation.CircularReveal` | A circle grows from the icon until it uncovers the whole field (Material circular reveal). | `CYLSearchBarExpansionAnimation.circularReveal` |
| **enum `CYLSearchBarMode`** | Whether a `CYLSearchBarView` edits one query or several searches side by side. | **enum `CYLSearchBarMode`** |
| `CYLSearchBarMode.Single` | One query in the field (the default). | `CYLSearchBarMode.single` |
| `CYLSearchBarMode.Multiple` | Several searches side by side (iammert `MultiSearchView`): `newSearchButton` starts a search, a completed search becomes an entry in a horizontally scrolling row, with an indicator | `CYLSearchBarMode.multiple` |
| **enum `CYLTextAutocapitalizationType`** | Automatic capitalization of the typed text (iOS `UITextAutocapitalizationType`). | `UITextAutocapitalizationType` (`CYLSearchBarView.autocapitalizationType`, `CYLMultiSearchView.autocapitalizationType`; Android stand-in) |
| `CYLTextAutocapitalizationType.None` | No automatic capitalization. | `UITextAutocapitalizationType.none` |
| `CYLTextAutocapitalizationType.Words` | The first letter of each word. | `UITextAutocapitalizationType.words` |
| `CYLTextAutocapitalizationType.Sentences` | The first letter of each sentence. | `UITextAutocapitalizationType.sentences` |
| `CYLTextAutocapitalizationType.AllCharacters` | Every character. | `UITextAutocapitalizationType.allCharacters` |
| **enum `CYLTextAutocorrectionType`** | Automatic correction of the typed text (iOS `UITextAutocorrectionType`). | `UITextAutocorrectionType` (`CYLSearchBarView.autocorrectionType`; Android stand-in) |
| `CYLTextAutocorrectionType.Default` | The keyboard's default. | `UITextAutocorrectionType.default` |
| `CYLTextAutocorrectionType.No` | No correction. | `UITextAutocorrectionType.no` |
| `CYLTextAutocorrectionType.Yes` | Correction on. | `UITextAutocorrectionType.yes` |
| **interface `CYLSearchBarViewDelegate`** | Events of a `CYLSearchBarView`. | **protocol `CYLSearchBarViewDelegate`** |
| `CYLSearchBarViewDelegate.searchBarViewShouldBeginEditing` | Asks whether a tap may start editing. | `CYLSearchBarViewDelegate.-searchBarViewShouldBeginEditing:` |
| `CYLSearchBarViewDelegate.searchBarViewDidTapWhileNotEditable` | The bar was tapped while `searchBarViewShouldBeginEditing` refused editing. | `CYLSearchBarViewDelegate.-searchBarViewDidTapWhileNotEditable:` |
| `CYLSearchBarViewDelegate.searchBarViewDidBeginEditing` | Editing started. | `CYLSearchBarViewDelegate.-searchBarViewDidBeginEditing:` |
| `CYLSearchBarViewDelegate.searchBarViewDidEndEditing` | Editing ended. | `CYLSearchBarViewDelegate.-searchBarViewDidEndEditing:` |
| `CYLSearchBarViewDelegate.searchBarViewTextDidChange` | The text changed (typing, the clear button, Cancel with `clearsTextOnCancel`). | `CYLSearchBarViewDelegate.-searchBarView:textDidChange:` |
| `CYLSearchBarViewDelegate.searchBarViewSearchButtonClicked` | The keyboard's search key. | `CYLSearchBarViewDelegate.-searchBarViewSearchButtonClicked:` |
| `CYLSearchBarViewDelegate.searchBarViewStopButtonClicked` | The stop button was tapped: the default search button while `isLoading` is true (a web view's `stopLoading`). | `CYLSearchBarViewDelegate.searchBarViewStopButtonClicked` |
| `CYLSearchBarViewDelegate.searchBarViewCancelButtonClicked` | Cancel was tapped. | `CYLSearchBarViewDelegate.-searchBarViewCancelButtonClicked:` |
| `CYLSearchBarViewDelegate.searchBarViewNavigationButtonClicked` | The navigation button before the field (`navigationIcon`, `navigationImage`). | `CYLSearchBarViewDelegate.-searchBarViewNavigationButtonClicked:` |
| `CYLSearchBarViewDelegate.searchBarViewBackButtonClicked` | The back button of `showsBackForwardButtons` was tapped (a web view's `goBack`). | `CYLSearchBarViewDelegate.-searchBarViewBackButtonClicked:` |
| `CYLSearchBarViewDelegate.searchBarViewForwardButtonClicked` | The forward button of `showsBackForwardButtons` was tapped (a web view's `goForward`). | `CYLSearchBarViewDelegate.-searchBarViewForwardButtonClicked:` |
| `CYLSearchBarViewDelegate.searchBarViewVoiceButtonClicked` | The voice button (`showsVoiceButton`). | `CYLSearchBarViewDelegate.-searchBarViewVoiceButtonClicked:` |
| `CYLSearchBarViewDelegate.searchBarViewShouldSubmitText` | Asks whether the query may be submitted (the search key, the submit button or `setText(text, true)`). | `CYLSearchBarViewDelegate.-searchBarView:shouldSubmitText:` |
| `CYLSearchBarViewDelegate.searchBarViewDidChangeIconified` | The field opened or closed (`isIconified`). | `CYLSearchBarViewDelegate.-searchBarView:didChangeIconified:` |
| `CYLSearchBarViewDelegate.searchBarViewDidSelectItem` | An appended item was tapped (`CYLSearchBarView.addItem`), like `-tabBar:didSelectItem:` (iOS `-searchBarView:didSelectItem:`). | `CYLSearchBarViewDelegate.-searchBarView:didSelectItem:` |
| `CYLSearchBarViewDelegate.searchBarViewDidCompleteSearch` | `Multiple` mode: a search was completed and became an entry (MultiSearchView `onSearchComplete`). | `CYLSearchBarViewDelegate.-searchBarView:didCompleteSearch:atIndex:` |
| `CYLSearchBarViewDelegate.searchBarViewDidRemoveSearchAtIndex` | `Multiple` mode: a search was removed (MultiSearchView `onSearchItemRemoved`). | `CYLSearchBarViewDelegate.-searchBarView:didRemoveSearchAtIndex:` |
| `CYLSearchBarViewDelegate.searchBarViewDidSelectSearch` | `Multiple` mode: a search was selected by a tap (MultiSearchView `onItemSelected`). | `CYLSearchBarViewDelegate.-searchBarView:didSelectSearch:atIndex:` |
| **enum `CYLSearchBarCancelButtonStyle`** | The look of the Cancel button of `showsCancelButton` (iOS `CYLSearchBarCancelButtonStyle`). | **enum `CYLSearchBarCancelButtonStyle`** |
| **class `CYLSearchBarView`** | A configurable search bar (iOS `CYLSearchBarView`): a rounded field with a magnifier, text and clear button, views of the host inside the field after the text (a camera, a "Search" | **class `CYLSearchBarView`** |
| `CYLSearchBarView.delegate` | Receives the events. | `CYLSearchBarView.delegate` |
| `CYLSearchBarView.textField` | The text field inside the field. | `CYLSearchBarView.textField` |
| `CYLSearchBarView.fieldView` | The rounded field that holds the magnifier, the text and `trailingAccessoryViews`. | `CYLSearchBarView.fieldView` |
| `CYLSearchBarView.searchIconView` | The magnifier at the start of the field (decorative: hidden from TalkBack). | `CYLSearchBarView.searchIconView` |
| `CYLSearchBarView.cancelButton` | The Cancel button after the field (`showsCancelButton`). | `CYLSearchBarView.cancelButton` |
| `CYLSearchBarView.placeholderLabel` | Draws the placeholder, cut off with an ellipsis when it does not fit. | `CYLSearchBarView.placeholderLabel` |
| `CYLSearchBarView.navigationButton` | The button before the field. | `CYLSearchBarView.navigationButton` |
| `CYLSearchBarView.backButton` | The back button before the bar (`showsBackForwardButtons`); taps call `searchBarViewBackButtonClicked`. | `CYLSearchBarView.backButton` |
| `CYLSearchBarView.forwardButton` | The forward button after the bar (`showsBackForwardButtons`); taps call `searchBarViewForwardButtonClicked`. | `CYLSearchBarView.forwardButton` |
| `CYLSearchBarView.showsBackForwardButtons` | Shows the back button on the left and the forward button on the right of the bar (the URL style of a web view's address bar). | `CYLSearchBarView.showsBackForwardButtons` |
| `CYLSearchBarView.canGoBack` | Whether the back button is enabled (a web view's `canGoBack`). | `CYLSearchBarView.canGoBack` |
| `CYLSearchBarView.canGoForward` | Whether the forward button is enabled (a web view's `canGoForward`). | `CYLSearchBarView.canGoForward` |
| `CYLSearchBarView.backForwardButtonStyle` | The look of both buttons: `Flat` (default) or `LiquidGlass`. | `CYLSearchBarView.backForwardButtonStyle` |
| `CYLSearchBarView.voiceButton` | A microphone inside the field, shown while the text is empty; it calls `searchBarViewVoiceButtonClicked`. | `CYLSearchBarView.voiceButton` |
| `CYLSearchBarView.submitButton` | A submit button inside the field, shown while there is text; it submits the query like the search key. | `CYLSearchBarView.submitButton` |
| `CYLSearchBarView.iconButton` | The button shown while `isIconified` is true. | `CYLSearchBarView.iconButton` |
| `CYLSearchBarView.text` | The text of the field. | `CYLSearchBarView.text` |
| `CYLSearchBarView.placeholder` | The placeholder, drawn by `placeholderLabel` and kept as the field's content description for TalkBack. | `CYLSearchBarView.placeholder` |
| `CYLSearchBarView.font` | The typeface of the text, the placeholder and Cancel. | `CYLSearchBarView.font` |
| `CYLSearchBarView.fontSize` | The text size in sp (the iOS font's point size). | `CYLSearchBarView.font` (`UIFont.pointSize`) |
| `CYLSearchBarView.textColor` | The text color. | `CYLSearchBarView.textColor` |
| `CYLSearchBarView.placeholderColor` | The placeholder color. | `CYLSearchBarView.placeholderColor` |
| `CYLSearchBarView.cursorColor` | The color of the text cursor (MaterialSearchView `setCursorDrawable`). | `CYLSearchBarView.cursorColor` |
| `CYLSearchBarView.fieldHeight` | The height of the field in dp; it grows when the text needs more. | `CYLSearchBarView.fieldHeight` |
| `CYLSearchBarView.contentInsets` | The space around the field in dp (left, top, right, bottom). | `CYLSearchBarView.contentInsets` |
| `CYLSearchBarView.fieldBackgroundColor` | The field's background. | `CYLSearchBarView.fieldBackgroundColor` |
| `CYLSearchBarView.fieldCornerRadius` | The field's corner radius in dp; negative makes a capsule. | `CYLSearchBarView.fieldCornerRadius` |
| `CYLSearchBarView.fieldBorderColor` | The field's border color; null draws no border. | `CYLSearchBarView.fieldBorderColor` |
| `CYLSearchBarView.fieldBorderWidth` | The field's border width in dp, used with `fieldBorderColor`. | `CYLSearchBarView.fieldBorderWidth` |
| `CYLSearchBarView.fieldShadowOpacity` | The field's shadow, 0 to 1 (drawn as elevation). | `CYLSearchBarView.fieldShadowOpacity` |
| `CYLSearchBarView.searchIcon` | The magnifier before the text; null shows none, the default of a new bar. | `CYLSearchBarView.searchIcon` |
| `CYLSearchBarView.searchIconLoadProgress` | The progress of a page load, 0 to 1, that animates the search icon: from the start of the load (above 0) to its end (1) the icon plays, and at 0 or 1 it rests as `searchIcon`. | `CYLSearchBarView.searchIconLoadProgress` |
| `CYLSearchBarView.preferredSearchIconEngine` | The animation engine that plays the search icon, one of `CYLSearchIconEngines` ("Lottie", "GIF", "Rive", "PAG", "SVGA"). | `CYLSearchBarView.preferredSearchIconEngine` |
| `CYLSearchBarView.availableSearchIconEngines` | The engines the app loaded (`CYLSearchIconEngines.available`). | `CYLSearchBarView.availableSearchIconEngines` |
| `CYLSearchBarView.resolvedSearchIconEngine` | The engine the icon plays with now (`preferredSearchIconEngine`, or the only one loaded), null when none plays it. | `CYLSearchBarView.resolvedSearchIconEngine` |
| `CYLSearchBarView.searchIconAnimatesFramesWithoutEngine` | Whether, when no engine plays the icon (none loaded, or none named among several), the static `searchIcon` is drawn frame by frame while the page loads. | `CYLSearchBarView.searchIconAnimatesFramesWithoutEngine` |
| `CYLSearchBarView.bindLoadState` | As `bindLoadState(state)`, and a load progress bar (the `TopBar` HUD of CYLTableViewPlaceHolder) along the top edge of `hudContainer`, the view that wraps the web page, follows the | `CYLSearchBarView.bindLoadState(_:hudContainer:)` |
| `CYLSearchBarView.searchIconTintColor` | The magnifier's tint. | `CYLSearchBarView.searchIconTintColor` |
| `CYLSearchBarView.trailingAccessoryViews` | Views of yours inside the field after the text. | `CYLSearchBarView.trailingAccessoryViews` |
| `CYLSearchBarView.items` | The appended items, in order, after the text and after `trailingAccessoryViews` (like the FlatDesign tab bar's `items`). | `CYLSearchBarView.items` |
| `CYLSearchBarView.itemViews` | The views of `items` (`CYLTagButton`s), in the same order. | `CYLSearchBarView.itemViews` |
| `CYLSearchBarView.itemTintColor` | The icon and title color of every item without its own `tintColor`; null uses the primary text color. | `CYLSearchBarView.itemTintColor` |
| `CYLSearchBarView.searchBarStyle` | The fixed look of the bar. | `CYLSearchBarView.searchBarStyle` |
| `CYLSearchBarView.fieldBackgroundImage` | An image drawn behind the field's content, clipped to its corners. | `CYLSearchBarView.fieldBackgroundImage` |
| `CYLSearchBarView.selectedItem` | The first selected item (a `isSelectable` item that is on), or null. | `CYLSearchBarView.selectedItem` |
| `CYLSearchBarView.selectedIndex` | The index of `selectedItem`, or -1. | `CYLSearchBarView.selectedIndex` |
| `CYLSearchBarView.addItem` | Appends an item after the others. | `CYLSearchBarView.addItem(_:)` |
| `CYLSearchBarView.insertItem` | Inserts an item at an index (clamped to `items`); an item already in a bar moves here. | `CYLSearchBarView.insertItem(_:at:)` |
| `CYLSearchBarView.removeItem` | Removes an item from the bar. | `CYLSearchBarView.removeItem(_:)` |
| `CYLSearchBarView.removeAllItems` | Removes every item. | `CYLSearchBarView.removeAllItems()` |
| `CYLSearchBarView.setItems` | Replaces the items with the ones the maps describe (`CYLSearchBarItem.fromMap`), as the cross-platform bridges send them. | `CYLSearchBarView.setItems(dictionaries:)` |
| `CYLSearchBarView.hasItem` | True when an item of the style was appended (a text "Search" button), like `-hasPlusButton`. | `CYLSearchBarView.hasItem(of:)` |
| `CYLSearchBarView.showsSearchButton` | Whether the bar shows its default search button after the field and the items: true by default (an editing bar and a bar in `Multiple` mode never show it). | `CYLSearchBarView.showsSearchButton` |
| `CYLSearchBarView.searchButtonStyle` | Whether the default search button shows an icon (`Icon`, the default: a filled capsule 28 dp high in the inverse color) or a title (`Text`, opt-in; iOS `searchButtonStyle`). | `CYLSearchBarView.searchButtonStyle` |
| `CYLSearchBarView.searchButtonTitle` | The title of the default search button (also its TalkBack label in the icon style); null is the localized "Search". | `CYLSearchBarView.searchButtonTitle` |
| `CYLSearchBarView.searchButtonImage` | The icon of the default search button in the `Icon` style; null is the core's built-in magnifier. | `CYLSearchBarView.searchButtonImage` |
| `CYLSearchBarView.searchButtonHandler` | Called instead of the default action when the default search button is tapped. | `CYLSearchBarView.searchButtonHandler` |
| `CYLSearchBarView.isLoading` | Whether the page of the field's address is loading: false by default. | `CYLSearchBarView.isLoading` |
| `CYLSearchBarView.selectsAllOnFocus` | Whether the whole text is selected when the field gets the focus, as a browser's address field does, so typing replaces the address: false by default. | `CYLSearchBarView.selectsAllOnFocus` |
| `CYLSearchBarView.isURLField` | Whether the field holds an address; `applyURLFieldInput()` turns it on. | `CYLSearchBarView.isURLField` |
| `CYLSearchBarView.applyURLFieldInput` | The URL field preset, for a field that holds an address: the URL keyboard, no capitalization, no correction, Go as the return key, the whole text selected on focus and Cancel shown | `CYLSearchBarView.applyURLFieldInput` |
| `CYLSearchBarView.searchButtonItem` | The default search button as an item, for its tint, badge or accessibility identifier. | `CYLSearchBarView.searchButtonItem` |
| `CYLSearchBarView.setSearchButtonLook` | The look of the default search button from plain values, for the cross-platform wrappers: the keys of `CYLSearchBarItem.fromMap` for the look, `badgeValue` and `accessibilityIdenti | `CYLSearchBarView.setSearchButtonLook(_:)` |
| `CYLSearchBarView.applyNavigationFieldStyle` | The navigation field preset (the Discover look), the one look of every search or text field in a navigation bar or page header on every platform (iOS `applyNavigationFieldStyle()`) | `CYLSearchBarView.applyNavigationFieldStyle()` |
| `CYLSearchBarView.applyPreset` | Applies one of the core's looks (iOS `applyPreset(_:)`). | `CYLSearchBarView.applyPreset(_:)` |
| `CYLSearchBarView.saveFieldLook` | Takes the values a preset changes as they are now; calling the result puts them back (for a host whose preset can be taken back: the plain preset is not the look of a new bar, whic | `CYLSearchBarView.saveFieldLook()` |
| `CYLSearchBarView.leadingView` | A view of yours before the field (a back button); it wins over the navigation button. | `CYLSearchBarView.leadingView` |
| `CYLSearchBarView.showsCancelButton` | Shows the Cancel button after the field. | `CYLSearchBarView.showsCancelButton` |
| `CYLSearchBarView.cancelButtonStyle` | The look of the Cancel button: its title (the default) or a cross in a grey circle. | `CYLSearchBarView.cancelButtonStyle` |
| `CYLSearchBarView.searchEngineURLTemplate` | The search engine of `submittedAddress`: a URL with `{query}` for the encoded text. | `CYLSearchBarView.searchEngineURLTemplate` |
| `CYLSearchBarView.submittedAddress` | The address to load for the field's text: a web address is completed, anything else is searched with `searchEngineURLTemplate`. | `CYLSearchBarView.submittedAddress` |
| `CYLSearchBarView.cancelButtonTitle` | The Cancel title. | `CYLSearchBarView.cancelButtonTitle` |
| `CYLSearchBarView.cancelButtonEndsEditing` | Taps on Cancel also end editing. | `CYLSearchBarView.cancelButtonEndsEditing` |
| `CYLSearchBarView.clearsTextOnCancel` | Taps on Cancel also clear the text (lapism `setTextClearOnBackPressed`). | `CYLSearchBarView.clearsTextOnCancel` |
| `CYLSearchBarView.isEditingBar` | Whether the bar is an editing bar (`editingBar`): an edit field in the search bar's look, whose trailing button submits instead of cancelling (iOS `isEditingBar`). | `CYLSearchBarView.isEditingBar` |
| `CYLSearchBarView.editingSubmitHandler` | An editing bar's submit: the trimmed text, when its action button or the action key is tapped (after `searchBarViewShouldSubmitText` and `searchBarViewSearchButtonClicked`). | `CYLSearchBarView.editingSubmitHandler` |
| `CYLSearchBarView.keyboardOverlapHandler` | After `pinToKeyboard`: how far the keyboard covers the container's bottom, in pixels (0 while it is down), on every change; a host uses it to keep its own content above the keyboar | `CYLSearchBarView.keyboardOverlapHandler` |
| `CYLSearchBarView.pinToKeyboard` | — | `CYLSearchBarView.pinToKeyboard(in:)` |
| `CYLSearchBarView.clearsTextOnEndEditing` | Ending editing also clears the text (lapism `setTextClearOnClearFocus`). | `CYLSearchBarView.clearsTextOnEndEditing` |
| `CYLSearchBarView.navigationIcon` | A built-in navigation icon. | `CYLSearchBarView.navigationIcon` |
| `CYLSearchBarView.navigationImage` | A custom navigation icon; it wins over `navigationIcon`. | `CYLSearchBarView.navigationImage` |
| `CYLSearchBarView.navigationAccessibilityLabel` | What TalkBack reads for the navigation button. | `CYLSearchBarView.navigationAccessibilityLabel` |
| `CYLSearchBarView.navigationBackgroundColor` | A circle drawn behind the navigation icon. | `CYLSearchBarView.navigationBackgroundColor` |
| `CYLSearchBarView.navigationShadowOpacity` | The shadow of that circle, 0 to 1 (lapism `setNavigationElevation`). | `CYLSearchBarView.navigationShadowOpacity` |
| `CYLSearchBarView.navigationHandler` | Called on taps on the navigation button, after the delegate. | `CYLSearchBarView.navigationHandler` |
| `CYLSearchBarView.showsVoiceButton` | Shows `voiceButton` while the text is empty. | `CYLSearchBarView.showsVoiceButton` |
| `CYLSearchBarView.voiceImage` | The voice button's icon. | `CYLSearchBarView.voiceImage` |
| `CYLSearchBarView.showsSubmitButton` | Shows `submitButton` while there is text (Android `isSubmitButtonEnabled`). | `CYLSearchBarView.showsSubmitButton` |
| `CYLSearchBarView.submitImage` | The submit button's icon. | `CYLSearchBarView.submitImage` |
| `CYLSearchBarView.clearImage` | The clear button's icon, shown while editing with text. | `CYLSearchBarView.clearImage` |
| `CYLSearchBarView.keyboardType` | The keyboard (an `InputType` class, iOS `keyboardType`). | `CYLSearchBarView.keyboardType` |
| `CYLSearchBarView.returnKeyType` | The action key (an `EditorInfo.IME_ACTION_*`, iOS `returnKeyType`). | `CYLSearchBarView.returnKeyType` |
| `CYLSearchBarView.autocapitalizationType` | Automatic capitalization. | `CYLSearchBarView.autocapitalizationType` |
| `CYLSearchBarView.autocorrectionType` | Automatic correction. | `CYLSearchBarView.autocorrectionType` |
| `CYLSearchBarView.isSecureTextEntry` | Hides the typed characters (Android `inputType="textPassword"`). | `CYLSearchBarView.isSecureTextEntry` |
| `CYLSearchBarView.maximumTextLength` | The longest text a person can type (Android `maxLength`); 0 means no limit. | `CYLSearchBarView.maximumTextLength` |
| `CYLSearchBarView.isIconified` | Shows only a search button instead of the field (Android `SearchView.isIconified`). | `CYLSearchBarView.isIconified` |
| `CYLSearchBarView.iconifiedByDefault` | When true, the field closes back to its icon when editing ends with no text (Android `setIconifiedByDefault`). | `CYLSearchBarView.iconifiedByDefault` |
| `CYLSearchBarView.expansionAnimation` | How the field opens and closes. | `CYLSearchBarView.expansionAnimation` |
| `CYLSearchBarView.iconPosition` | Where `iconButton` sits while iconified; the field opens from there. | `CYLSearchBarView.iconPosition` |
| `CYLSearchBarView.animationDuration` | The length of the opening and closing animations, in seconds. | `CYLSearchBarView.animationDuration` |
| `CYLSearchBarView.mode` | Whether the bar edits one query (`Single`, the default) or several searches side by side (`Multiple`). | `CYLSearchBarView.mode` |
| `CYLSearchBarView.newSearchButton` | In `Multiple` mode, the button at the end: it starts a new search, or completes the one being typed. | `CYLSearchBarView.newSearchButton` |
| `CYLSearchBarView.searches` | The texts of the searches in `Multiple` mode, completed searches first, then the one being typed. | `CYLSearchBarView.searches` |
| `CYLSearchBarView.selectedSearchIndex` | The selected search in `Multiple` mode, or -1 (iOS `NSNotFound`) when there is none. | `CYLSearchBarView.selectedSearchIndex` |
| `CYLSearchBarView.isEditingNewSearch` | True while a new search is being typed in `Multiple` mode. | `CYLSearchBarView.isEditingNewSearch` |
| `CYLSearchBarView.minimumTextLength` | A search shorter than this is dropped by `completeSearch`. | `CYLSearchBarView.minimumTextLength` |
| `CYLSearchBarView.searchIndicatorColor` | The color of the indicator under the selected search and of `newSearchButton`. | `CYLSearchBarView.searchIndicatorColor` |
| `CYLSearchBarView.unselectedSearchAlpha` | The opacity of the searches that are not selected. | `CYLSearchBarView.unselectedSearchAlpha` |
| `CYLSearchBarView.searchFieldWidth` | The width of the field of a new search, in dp. | `CYLSearchBarView.searchFieldWidth` |
| `CYLSearchBarView.newSearchImage` | The icon of `newSearchButton`. | `CYLSearchBarView.newSearchImage` |
| `CYLSearchBarView.removeSearchImage` | The icon of the remove button on the selected search. | `CYLSearchBarView.removeSearchImage` |
| `CYLSearchBarView.beginNewSearch` | Starts a new search and shows the keyboard (MultiSearchView `search`). | `CYLSearchBarView.beginNewSearch()` |
| `CYLSearchBarView.completeSearch` | Completes the search being typed: it becomes the selected search, or is dropped when shorter than `minimumTextLength`. | `CYLSearchBarView.completeSearch()` |
| `CYLSearchBarView.addSearch` | Adds a completed search without typing it and selects it. | `CYLSearchBarView.addSearch(_:)` |
| `CYLSearchBarView.selectSearch` | Selects a search, like a tap on it. | `CYLSearchBarView.selectSearch(at:)` |
| `CYLSearchBarView.removeSearch` | Removes a search, like a tap on its remove button. | `CYLSearchBarView.removeSearch(at:)` |
| `CYLSearchBarView.dismissesKeyboardOnOutsideTouch` | Whether a touch anywhere in the window outside this bar (a tap, or the start of a scroll or drag in any container) hides the keyboard while the field is editing (iOS `dismissesKeyb | `CYLSearchBarView.dismissesKeyboardOnOutsideTouch` |
| `CYLSearchBarView.focusesOnAppear` | Whether the field takes focus (and the soft keyboard shows) every time the bar appears on screen, like a `viewDidAppear`: the first time its page is entered, after a tab switch or  | `CYLSearchBarView.focusesOnAppear` |
| `CYLSearchBarView.pageDepth` | The depth of the page that holds the bar: 0 is a first-level page (a root tab, the first page of a stack), 1 or more a second-level or deeper page. | `CYLSearchBarView.pageDepth` |
| `CYLSearchBarView.isOnSecondLevelOrDeeperPage` | True on a second-level or deeper page: `pageDepth` above 0, else the fragment back stack has entries. | `CYLSearchBarView.isOnSecondLevelOrDeeperPage` |
| `CYLSearchBarView.isActive` | Whether the bar is being edited (the field has the focus): the "active" state of `textFieldMarginsProvider`, `cancelButtonMarginsProvider` and `centersPlaceholder` (iOS: the search | `CYLSearchBarView.isActive` |
| `CYLSearchBarView.centersPlaceholder` | Draws the placeholder (and the magnifier) in the middle of the field while the bar is not being edited and the text is empty, and at the start otherwise (QMUI `qmui_centerPlacehold | `CYLSearchBarView.centersPlaceholder` |
| `CYLSearchBarView.textFieldMargins` | The space around the field in dp (left, top, right, bottom) on top of `contentInsets`, in both states. | `CYLSearchBarView.textFieldMargins` |
| `CYLSearchBarView.textFieldMarginsProvider` | The field's margins in dp for each state: the bar and whether it is active (iOS `textFieldMarginsProvider`). | `CYLSearchBarView.textFieldMarginsProvider` |
| `CYLSearchBarView.cancelButtonMargins` | The space around the Cancel button in dp (left, top, right, bottom) on top of the 8 dp gap. | `CYLSearchBarView.cancelButtonMarginsProvider` |
| `CYLSearchBarView.cancelButtonMarginsProvider` | Cancel's margins in dp for each state (iOS `cancelButtonMarginsProvider`), see `cancelButtonMargins`. | `CYLSearchBarView.cancelButtonMarginsProvider` |
| `CYLSearchBarView.cancelButtonFont` | The typeface of the Cancel button. | `CYLSearchBarView.cancelButtonFont` |
| `CYLSearchBarView.cancelButtonFontSize` | The text size of the Cancel button in sp, the size half of iOS `cancelButtonFont` (a `UIFont` has both). | `CYLSearchBarView.cancelButtonFont` (`UIFont.pointSize`) |
| `CYLSearchBarView.showsCancelButtonWhenEditing` | Shows Cancel while the bar is being edited, as a `UISearchBar` does in a search (also when `showsCancelButton` is false). | `CYLSearchBarView.showsCancelButtonWhenEditing` |
| `CYLSearchBarView.tintColor` | The color of Cancel and of the cursor (iOS `tintColor`). | `CYLSearchBarView.tintColor` |
| `CYLSearchBarView.showsLeadingView` | Whether the view before the field (`leadingView`, or the navigation button) is shown (iOS `showsLeadingView`). | `CYLSearchBarView.showsLeadingView` |
| `CYLSearchBarView.showsTrailingAccessoryViews` | Whether `trailingAccessoryViews` are shown (iOS `showsTrailingAccessoryViews`). | `CYLSearchBarView.showsTrailingAccessoryViews` |
| `CYLSearchBarView.leadingAccessoryView` | The same view as `leadingView` (QMUI `qmui_leftAccessoryView`). | `CYLSearchBarView.leadingAccessoryView` |
| `CYLSearchBarView.showsLeadingAccessoryView` | The same flag as `showsLeadingView`. | `CYLSearchBarView.showsLeadingAccessoryView` |
| `CYLSearchBarView.leadingAccessoryViewMargins` | The space around the view before the field in dp (left, top, right, bottom), as padding of its slot. | `CYLSearchBarView.leadingViewMargins` |
| `CYLSearchBarView.trailingAccessoryView` | The first of `trailingAccessoryViews` (QMUI `qmui_rightAccessoryView`); setting it makes it the only one. | `CYLSearchBarView.trailingAccessoryView` |
| `CYLSearchBarView.showsTrailingAccessoryView` | The same flag as `showsTrailingAccessoryViews`. | `CYLSearchBarView.showsTrailingAccessoryView` |
| `CYLSearchBarView.trailingAccessoryViewMargins` | The space around each of `trailingAccessoryViews` in dp (left, top, right, bottom), on top of the 8 dp gap. | `CYLSearchBarView.trailingAccessoryViewsMargins` |
| `CYLSearchBarView.usedAsTableHeaderView` | Whether the bar is a list's header item (QMUI `qmui_usedAsTableHeaderView`). | `CYLSearchBarView.usedAsTableHeaderView` |
| `CYLSearchBarView.alwaysEnablesCancelButton` | Whether the Cancel button stays enabled while the field is not being edited (QMUI `qmui_alwaysEnableCancelButton`). | `CYLSearchBarView.alwaysEnablesCancelButton` |
| `CYLSearchBarView.backgroundView` | The view that draws the bar's background (QMUI `qmui_backgroundView`): the bar itself, whose `background` is the bar's image, color and border (`CYLSearchBarAppearance.barBackgroun | `CYLSearchBarView.backgroundView` |
| `CYLSearchBarView.scopeButtonTitles` | The titles of the scope bar under the field (iOS `UISearchBar.scopeButtonTitles`); empty (the default) has none. | `CYLSearchBarView.scopeButtonTitles` |
| `CYLSearchBarView.segmentedControl` | The scope bar, a segmented `RadioGroup` under the field (QMUI `qmui_segmentedControl`); null without `scopeButtonTitles`. | `CYLSearchBarView.segmentedControl` |
| `CYLSearchBarView.appearanceStyle` | The merged default style (iOS `appearanceStyle`): applying it sets the properties it covers; a property set after it wins. | `CYLSearchBarView.appearanceStyle` |
| `CYLSearchBarView.applyDefaultAppearance` | Applies `CYLSearchBarAppearance.defaultAppearance` (iOS `applyDefaultAppearance`). | `CYLSearchBarView.applyDefaultAppearance()` |
| `CYLSearchBarView.setShowsLeadingView` | Shows or hides the view before the field, with an animation when `animated` is true (iOS `setShowsLeadingView(_:animated:)`). | `CYLSearchBarView.setShowsLeadingView(_:animated:)` |
| `CYLSearchBarView.setShowsTrailingAccessoryViews` | Shows or hides `trailingAccessoryViews`, with an animation when `animated` is true (iOS `setShowsTrailingAccessoryViews(_:animated:)`). | `CYLSearchBarView.setShowsTrailingAccessoryViews(_:animated:)` |
| `CYLSearchBarView.setShowsLeadingAccessoryView` | The same as `setShowsLeadingView`. | `CYLSearchBarView.setShowsLeadingAccessoryView(_:animated:)` |
| `CYLSearchBarView.setShowsTrailingAccessoryView` | The same as `setShowsTrailingAccessoryViews`. | `CYLSearchBarView.setShowsTrailingAccessoryView(_:animated:)` |
| `CYLSearchBarView.setShowsCancelButton` | Shows or hides Cancel, with an animation when `animated` is true (iOS `setShowsCancelButton(_:animated:)`). | `CYLSearchBarView.setShowsCancelButton(_:animated:)` |
| `CYLSearchBarView.setText` | Sets the text and, when `submit` is true and the text is not empty, submits it as if the search key were tapped (MaterialSearchView `setQuery`, lapism `setTextQuery`). | `CYLSearchBarView.setText(_:submit:)` |
| `CYLSearchBarView.submit` | Submits the current text: asks `searchBarViewShouldSubmitText`, then calls `searchBarViewSearchButtonClicked`. | `CYLSearchBarView.submit()` |
| `CYLSearchBarView.submitFromKeyboard` | What the keyboard's search key does: `submit()`, and on an editing bar also `editingSubmitHandler` with the trimmed text. | `CYLSearchBarView.submitFromKeyboard()` |
| `CYLSearchBarView.showKeyboard` | Starts editing and shows the keyboard. | `CYLSearchBarView.showKeyboard()` |
| `CYLSearchBarView.hideKeyboard` | Ends editing and hides the keyboard. | `CYLSearchBarView.hideKeyboard()` |
| `CYLSearchBarView.setIconified` | Opens or closes the field, with `expansionAnimation` when `animated` is true. | `CYLSearchBarView.setIconified(_:animated:)` |
| `CYLSearchBarView.embedInToolbar` | Puts this bar into `toolbar` as a custom view that FILLS the space between the navigation icon (the back arrow) and the end of the toolbar: the core sizes it (match parent width in | `CYLSearchNavigationBar.embedInNavigationBar(of:)` |
| `CYLSearchBarView.backButtonProgress` | How far the back button is in, 0 (first-level page: no back button, the bar fills the whole width) to 1 (second-level page: the back button at the start, the bar narrowed). | `CYLSearchBarView.backButtonProgress` |
| `CYLSearchBarView.isBackButtonShown` | True while the back button is fully in (`backButtonProgress` is 1). | `CYLSearchBarView.isBackButtonShown` |
| `CYLSearchBarView.backButtonHandler` | Called when the back button is tapped. | `CYLSearchBarView.navigationHandler` |
| `CYLSearchBarView.backButtonDrawable` | The back button's drawable. | `CYLSearchBarView.navigationImage` |
| `CYLSearchBarView.onFirstLevelTap` | Makes this bar the push trigger of a first-level page (the default behaviour of a navigation-embedded bar, iOS `onFirstLevelTap`): a tap on the field (not on its items or the searc | `CYLSearchBarView.onFirstLevelTap` |
| `CYLSearchBarView.pushesOnTap` | True when `onFirstLevelTap` is set and no back button is shown, so a tap on the field pushes. | `CYLSearchBarView.pushesOnTap` |
| `CYLSearchBarView.respectsSafeArea` | Follows the system safe area (system bars and display cutout at the left and right) with the toolbar's padding when the bar is in a toolbar, so the whole bar fills the width inside | N/A: a `UINavigationBar` always lays its title view out inside the safe area; there is nothing to switch |
| `CYLSearchBarView.showBackButton` | Brings the back button in (iOS `showBackButton(animated:)`): the navigation icon fades and slides in at the start of the toolbar while the bar's start inset and width follow, 0.25  | `CYLSearchBarView.showBackButton(animated:)` |
| `CYLSearchBarView.hideBackButton` | Takes the back button out (iOS `hideBackButton(animated:)`), the reverse of `showBackButton`: the bar's width back to full. | `CYLSearchBarView.hideBackButton(animated:)` |
| `CYLSearchBarView.goBack` | Does what a tap on the back arrow does (iOS `goBack()`, the React Native `goBack` command): while the arrow is shown it slides out first, then the back-button tap callback runs; wi | `CYLSearchBarView.goBack()` |
| `CYLSearchBarView.setBackButtonProgress` | Sets the back button's progress by hand, 0 to 1, for an interactive gesture (predictive back drives it with the gesture's progress); `showBackButton` / `hideBackButton` finish it. | `CYLSearchBarView.backButtonProgress` (the setter; a value between 0 and 1 slides the arrow) |
| `CYLSearchBarView.backPressedCallback` | A back-press callback for the second-level page of this bar (iOS: the interactive pop): with predictive back the back button and the bar's width follow the gesture, a cancel brings | N/A: the interactive pop of `UINavigationController` is the back gesture; the bar follows it through `backButtonProgress`, `showBackButton` and `hideBackButton` |
| `CYLSearchBarView.performFirstLevelTap` | What a tap on the first-level field does (also for a test or an accessibility action): `showBackButton(true)`, then `onFirstLevelTap`. | `CYLSearchBarView.performFirstLevelTap()` |
| `CYLSearchBarView.embedsInToolbar` | True once `embedInToolbar` put this bar into a toolbar. | `CYLSearchBarView.isEmbeddedInNavigationBar` |
| `CYLSearchBarView.embedsInNavigationBar` | Whether a bar placed directly in an activity's content moves to the toolbar when it is attached (iOS `embedsInNavigationBar`). | `CYLSearchBarView.embedsInNavigationBar` |
| **enum `CYLSearchBarItemStyle`** | How an item appended to a search bar looks (iOS `CYLSearchBarItemStyle`). | **enum `CYLSearchBarItemStyle`** |
| `CYLSearchBarItemStyle.Icon` | An icon button with a 36 dp touch area (a camera, a filter). | `CYLSearchBarItemStyle.icon` |
| `CYLSearchBarItemStyle.Divider` | A thin vertical line between two items; it takes no taps and TalkBack skips it. | `CYLSearchBarItemStyle.divider` |
| `CYLSearchBarItemStyle.Text` | A text button (a "Search" button); an image, when set, comes before the title. | `CYLSearchBarItemStyle.text` |
| **enum `CYLSearchBarSearchButtonStyle`** | What the default search button of a bar shows (iOS `CYLSearchBarSearchButtonStyle`). | **enum `CYLSearchBarSearchButtonStyle`** |
| `CYLSearchBarSearchButtonStyle.Text` | A title, the localized "Search" by default (`searchButtonTitle` changes it). | `CYLSearchBarSearchButtonStyle.text` |
| `CYLSearchBarSearchButtonStyle.Icon` | An icon in a filled capsule, the core's built-in magnifier by default (`searchButtonImage` changes it). | `CYLSearchBarSearchButtonStyle.icon` |
| **enum `CYLSearchBarStyle`** | The fixed look of the whole bar (iOS `CYLSearchBarStyle`): the field stays, the items are appended after its text. | **enum `CYLSearchBarStyle`** |
| `CYLSearchBarStyle.Plain` | The field as configured by its own properties (the default; nothing is changed). | `CYLSearchBarStyle.plain` |
| `CYLSearchBarStyle.Bordered` | A capsule with a 1 dp outline on the surface color, the field and its items inside one outline. | `CYLSearchBarStyle.bordered` |
| **enum `CYLSearchBarItemState`** | The item states for text attributes (iOS `UIControlState`). | `UIControl.State` (`CYLSearchBarItem.setTitleTextAttributes(_:for:)`; Android stand-in) |
| `CYLSearchBarItemState.Normal` | Enabled and not selected. | `UIControl.State.normal` |
| `CYLSearchBarItemState.Selected` | Selected (`isSelected`). | `UIControl.State.selected` |
| `CYLSearchBarItemState.Disabled` | Disabled (`isEnabled` false). | `UIControl.State.disabled` |
| **class `CYLSearchBarItemTextAttributes`** | Title or badge text attributes (iOS `NSAttributedString` attributes): a color in ARGB, a size in sp, a typeface. | `[NSAttributedString.Key: Any]` (`CYLSearchBarItem.setTitleTextAttributes(_:for:)`, `setBadgeTextAttributes(_:for:)`; Android stand-in) |
| **class `CYLSearchBarItem`** | One element after the text of a `CYLSearchBarView`: a model independent of its view (iOS `CYLSearchBarItem`, like `CYLFlatDesignTabBarItem`). | **class `CYLSearchBarItem`** |
| **object `CYLSearchIconEngines`** | The animation engines that can play the animated search icon, by the type names of CYLAnimatedItem (iOS `CYLSearchIconEngines`). | **class `CYLSearchIconEngines`** |
| `CYLSearchIconEngines.lottie` | The Lottie engine (a `.json` or `.lottie` file). | `CYLSearchIconEngines.lottie` |
| `CYLSearchIconEngines.gif` | The GIF engine. | `CYLSearchIconEngines.gif` |
| `CYLSearchIconEngines.rive` | The Rive engine (`CYLSearchIcon.riv`: artboard `SEARCH`, state machine `SEARCH_Interactivity`, input `active`). | `CYLSearchIconEngines.rive` |
| `CYLSearchIconEngines.pag` | The PAG engine. | `CYLSearchIconEngines.pag` |
| `CYLSearchIconEngines.svga` | The SVGA engine. | `CYLSearchIconEngines.svga` |
| `CYLSearchIconEngines.all` | Every engine type, in the order the bar prefers one when the app names none and only one is in the build. | `CYLSearchIconEngines.all` |
| `CYLSearchIconEngines.available` | The engines the app loaded: those whose animation library is in the app (`CYLAnimationEngines.isAvailable`); GIF is decoded by the platform, so it is always in the list. | `CYLSearchIconEngines.available` |
| `CYLSearchIconEngines.resolve` | What the bar plays with: `preferred` when it is loaded; else the only engine besides GIF (GIF is built in, not a loaded library, so it plays only when named); else null (none, or s | `CYLSearchIconEngines.resolve` |
| **class `CYLSearchListView`** | A list screen with a built-in search bar (iOS `CYLSearchTableViewController`; QMUI `QMUICommonTableViewController` with `shouldShowSearchBar`): a `RecyclerView` whose first item is | **class `CYLSearchTableViewController`** |
| `CYLSearchListView.recyclerView` | The list (iOS `tableView`). | `CYLSearchTableViewController.tableView` (`UITableViewController.tableView`) |
| `CYLSearchListView.searchBarView` | The search bar, the first item of the list (iOS `searchBar`). | `CYLSearchTableViewController.searchBar` |
| `CYLSearchListView.searchView` | The search page that opens over the list when the bar is tapped (iOS `searchController`). | `CYLSearchTableViewController.searchController` |
| `CYLSearchListView.adapter` | The rows between the bar and the room below them. | N/A: the rows come from the `UITableViewDataSource` of `CYLSearchTableViewController.tableView` |
| `CYLSearchListView.showsSearchBar` | Shows the bar as the first item of the list (iOS `showsSearchBar`). | `CYLSearchTableViewController.showsSearchBar` |
| `CYLSearchListView.hidesSearchBarInitially` | Scrolls the bar out when the list first shows rows, and again after `hideEmptyView` (iOS `hidesSearchBarInitially`); a pull down or a drag reveals it. | `CYLSearchTableViewController.hidesSearchBarInitially` |
| `CYLSearchListView.hidesSearchBarWhenEmptyViewShowing` | Removes the bar from the list while `showEmptyView`'s placeholder shows, and puts it back after (iOS `hidesSearchBarWhenEmptyViewShowing`, QMUI #128). | `CYLSearchTableViewController.hidesSearchBarWhenEmptyViewShowing` |
| `CYLSearchListView.opensSearchViewOnTap` | A tap on the bar opens `searchView` instead of editing the bar in place. | `CYLSearchTableViewController.opensSearchViewOnTap` |
| `CYLSearchListView.snapsHeaderSearchBar` | Settles the bar fully shown or fully hidden when scrolling ends, and keeps room below the last row so a short list can scroll the bar out (iOS `snapsHeaderSearchBar`, I4). | `CYLSearchListView.snapsHeaderSearchBar` |
| `CYLSearchListView.isEmptyViewShowing` | True while `showEmptyView` has its placeholder over the list (iOS `isEmptyViewShowing`). | `CYLSearchTableViewController.isEmptyViewShowing` |
| `CYLSearchListView.footerHeight` | The height of the room below the last row, in pixels: the part of the bar that a short list could not scroll out. | `CYLSearchTableViewController.footerHeight` |
| `CYLSearchListView.searchBarHiddenHeight` | The part of the bar that is out of sight above the list, in pixels: 0 fully shown, the bar's height fully hidden. | `CYLSearchTableViewController.searchBarHiddenHeight` |
| `CYLSearchListView.setUpSearchBar` | Called once, when the list is first attached to a window, after the default setup of `searchBarView` (appearance, Cancel, tap to open `searchView`): override it to configure the ba | `CYLSearchTableViewController.setUpSearchBar()` |
| `CYLSearchListView.updateResultsForSearchString` | Called on every text change of `searchView`, also with "" (iOS `searchController(_:updateResultsFor:)`, QMUI `searchController:updateResultsForSearchString:`): override it to fill  | `CYLSearchTableViewController.searchController(_:updateResultsFor:)` |
| `CYLSearchListView.settleSearchBar` | Settles the bar: when it is half scrolled out, scrolls the list until it is fully shown, or fully hidden once more than half of it is out (QMUI #1160). | `CYLSearchTableViewController.settleSearchBar()` |
| `CYLSearchListView.showEmptyView` | Puts CYLTableViewPlaceHolder's "no results" placeholder over the list, with a title, an optional detail and an optional button (iOS `showEmptyView`); the bar leaves the list when ` | `CYLSearchTableViewController.showEmptyView(text:detailText:)` |
| `CYLSearchListView.hideEmptyView` | Removes the placeholder; the bar comes back hidden when `hidesSearchBarInitially` is true. | `CYLSearchTableViewController.hideEmptyView()` |
| **class `CYLSearchLoadProgressHUD`** | Shows the load of a page as a thin bar along the top edge of `container` (the view that wraps the web page): it fills with the state's progress while a page loads and ends when the | **class `CYLSearchLoadProgressHUD`** |
| `CYLSearchLoadProgressHUD.hud` | The HUD that draws the bar (`progressStyle` is `TopBar`): set its `topBarHeight` to restyle it. | `CYLSearchLoadProgressHUD.hud` |
| `CYLSearchLoadProgressHUD.stop` | Stops following the state and ends the bar. | `CYLSearchLoadProgressHUD.stop()` |
| **class `CYLSearchNavigationBar`** | A toolbar the core creates for a screen that has none, holding the search bar in the space the navigation icon leaves (iOS `CYLSearchNavigationBar`, a `UINavigationBar` holding the | **class `CYLSearchNavigationBar`** |
| `CYLSearchNavigationBar.backHandler` | Called when the back button is tapped (a bar made with `showsBackButton`); the bar itself never navigates, the host decides (a Flutter route pops, a React Native screen closes). | `CYLSearchNavigationBar.backHandler` |
| **enum `CYLSearchBarPreset`** | The looks of a search bar the core ships, one per tab of the example (`CYLSearchBarView.applyPreset`); the same names on every platform (iOS `CYLSearchBarPreset`). | **enum `CYLSearchBarPreset`** |
| **class `CYLSearchPageLoadCoordinator`** | Drives what a page shows while it loads, together: the address field (`CYLSearchBarView`: its text, its stop button, its back and forward buttons), the progress (CYLTableViewPlaceH | TODO |
| **enum `CYLSearchPageLoadPhase`** | Where the load of a page stands (`CYLSearchPageLoadState.phase`). | **enum `CYLSearchPageLoadPhase`** |
| `CYLSearchPageLoadPhase.Idle` | No page: nothing was loaded yet, or the page was left. | `CYLSearchPageLoadPhase.idle` |
| `CYLSearchPageLoadPhase.Loading` | A page is loading. | `CYLSearchPageLoadPhase.loading` |
| `CYLSearchPageLoadPhase.Finished` | The page finished loading. | `CYLSearchPageLoadPhase.finished` |
| `CYLSearchPageLoadPhase.Failed` | The page could not be loaded. | `CYLSearchPageLoadPhase.failed` |
| **class `CYLSearchPageLoadState`** | The state machine of a page load, without views: `CYLSearchPageLoadCoordinator` feeds it the events of a page and shows what it says. | **class `CYLSearchPageLoadState`** |
| `CYLSearchPageLoadState.phase` | Where the load stands. | `CYLSearchPageLoadState.phase` |
| `CYLSearchPageLoadState.addChangeObserver` | Calls `handler`, on the thread of the event, after `phase` or `progress` changed. | `CYLSearchPageLoadState.addChangeObserver(_:)` |
| `CYLSearchPageLoadState.removeChangeObserver` | Stops the calls of the observer that `addChangeObserver` returned `token` for. | `CYLSearchPageLoadState.removeChangeObserver(_:)` |
| `CYLSearchPageLoadState.url` | The address of the page that loads, is shown or failed; null before the first page and after the page was left. | `CYLSearchPageLoadState.url` |
| `CYLSearchPageLoadState.progress` | The load progress, 0 to 1. | `CYLSearchPageLoadState.progress` |
| `CYLSearchPageLoadState.failureDescription` | The description of the failure while `phase` is `Failed`, else null. | `CYLSearchPageLoadState.failureDescription` |
| `CYLSearchPageLoadState.isRefreshing` | True from a pull to refresh until the page finishes, fails or is left. | `CYLSearchPageLoadState.isRefreshing` |
| `CYLSearchPageLoadState.isLoading` | Whether the field shows its stop button: a page is loading. | `CYLSearchPageLoadState.isLoading` |
| `CYLSearchPageLoadState.showsProgress` | Whether the progress shows: a page is loading, is not at the end yet, and no pull to refresh shows its own indicator. | `CYLSearchPageLoadState.showsProgress` |
| `CYLSearchPageLoadState.showsFailure` | Whether the error page shows. | `CYLSearchPageLoadState.showsFailure` |
| **object `CYLSearchResources`** | Images and localized strings of this library (iOS `CYLSearchResources`, the `CYLSearchViewController.bundle`). | **class `CYLSearchResources`** |
| `CYLSearchResources.resourceBundle` | The resources that hold the images and strings (iOS `resourceBundle`): the app's resources, which include this library's. | `CYLSearchResources.resourceBundle` |
| `CYLSearchResources.observeHistoryDidChange` | Calls `listener` after the history of `cache` changed (iOS `historyDidChangeNotification`): a query was added or removed, or the history cleared, whoever changed it. | `CYLSearchResources.historyDidChangeNotification` |
| `CYLSearchResources.suggestionCache` | The built-in store of submitted queries (database, `SharedPreferences` or file, newest first, no duplicates) that `CYLSearchView` uses, for other screens; null for the policy none  | `CYLSearchResources.suggestionCache(policy:name:)` |
| `CYLSearchResources.imagePNGData` | The image of [imageNamed] drawn at its own size and encoded as PNG, for a host that sends plain values (the Flutter and React Native packages); null when the image is missing or ha | `CYLSearchResources.imagePNGData(named:)` |
| `CYLSearchResources.imageNamed` | An image of this library by its iOS name ("CYLSearchNoResults"), or null (logged) when it is missing. | `CYLSearchResources.image(named:)` |
| `CYLSearchResources.localizedString` | The text of `key` in the language the app shows, English when the key has no translation, or the key itself (logged) when it is missing everywhere. | `CYLSearchResources.localizedString(forKey:)` |
| **enum `CYLSearchSuggestionCachePolicy`** | Where the suggestion cache keeps the submitted queries (iOS `CYLSearchSuggestionCachePolicy`). | **enum `CYLSearchSuggestionCachePolicy`** |
| `CYLSearchSuggestionCachePolicy.None` | No cache: the suggestion list shows only `suggestions`. | `CYLSearchSuggestionCachePolicy.none` |
| `CYLSearchSuggestionCachePolicy.Database` | A SQLite database in the app's database folder (the local cache, the default). | `CYLSearchSuggestionCachePolicy.database` |
| `CYLSearchSuggestionCachePolicy.UserDefaults` | `SharedPreferences` (iOS `NSUserDefaults`). | `CYLSearchSuggestionCachePolicy.userDefaults` |
| `CYLSearchSuggestionCachePolicy.SandboxFile` | A JSON file in the app's files folder (the sandbox). | `CYLSearchSuggestionCachePolicy.sandboxFile` |
| **class `CYLSearchMirroredSuggestionCache`** | A [CYLSearchSuggestionCache] for a store that cannot answer at once, such as one written in Dart or JavaScript: it keeps a copy of the queries, which the list reads, and reports ev | **class `CYLSearchMirroredSuggestionCache`** |
| `CYLSearchMirroredSuggestionCache.replace` | Takes the list of the store behind this one, newest first, and tells the screens that show it to list it again, also when it equals the copy (a change made through this cache reach | `CYLSearchMirroredSuggestionCache.replace(_:)` |
| **interface `CYLSearchSuggestionCache`** | A store of submitted queries, newest first (iOS `CYLSearchSuggestionCache`). | **protocol `CYLSearchSuggestionCache`** |
| `CYLSearchSuggestionCache.cachedQueries` | The cached queries, newest first. | `CYLSearchSuggestionCache.cachedQueries` |
| `CYLSearchSuggestionCache.addQuery` | Adds `query` at the front; an equal query already cached moves to the front instead of being repeated. | `CYLSearchSuggestionCache.addQuery` |
| `CYLSearchSuggestionCache.removeQuery` | Removes `query`. | `CYLSearchSuggestionCache.removeQuery` |
| `CYLSearchSuggestionCache.removeAllQueries` | Removes every cached query. | `CYLSearchSuggestionCache.removeAllQueries` |
| **object `CYLSearchTagListHeader`** | The built-in look of a tag list section header (docs/animated-icon-component.md, "Refresh, hot data and navigation bar contract", A): the refresh action is an icon, never the three | **class `CYLSearchTagListHeader`** |
| `CYLSearchTagListHeader.refreshImage` | The refresh icon, the Material "refresh" icon of this library (iOS `refreshImage`, the SF Symbol "arrow.clockwise"). | `CYLSearchTagListHeader.refreshImage` |
| `CYLSearchTagListHeader.applyRefreshIcon` | Puts the refresh icon on the More button of the header of `style` (`CYLMenuStyle.moreButtonImage`). | `CYLSearchTagListHeader.applyRefreshIcon(to:)` |
| `CYLSearchTagListHeader.refreshLabel` | The localized accessibility label of the refresh icon, for `menuAccessibilityLabelForMoreButtonInSection`. | `CYLSearchTagListHeader.refreshAccessibilityLabel` |
| **object `CYLSearchTagListStyle`** | The search bar core's default style of a tag list, the look of the iOS example's recent searches and discover topics: capsule tags with a light border, a bold section header, one 1 | **class `CYLSearchTagListStyle`** |
| `CYLSearchTagListStyle.CAPSULE_CORNER_RADIUS` | The corner radius of a capsule: the corners are as round as the tag's height allows (ClassifyMenu limits a radius to half the height). | `CYLAnimatedItemCornerRadiusCapsule` (CYLAnimatedItem, 1000) |
| `CYLSearchTagListStyle.TAG_CONTENT_HORIZONTAL_INSET` | The default horizontal inner inset of a tag, in dp (the iOS 14 of a drawn Liquid Glass tag), on the list and the grid style. | `CYLSearchTagListStyle.tagContentHorizontalInset` |
| `CYLSearchTagListStyle.tagCornerRadius` | The corner radius of every tag, in dp. | `CYLSearchTagListStyle.tagCornerRadius` |
| `CYLSearchTagListStyle.styleCustomizer` | Called with the style after the defaults are set, to change any value of it. | `CYLSearchTagListStyle.styleCustomizer` |
| `CYLSearchTagListStyle.tagBackgroundStyle` | The background of every tag, handed to CollectionViewClassifyMenu's `CYLMenuStyle.backgroundStyle`: flat by default (the tag's own colors), Liquid Glass for the glass background (f | `CYLSearchTagListStyle.tagBackgroundStyle` |
| `CYLSearchTagListStyle.applyDefaults` | Sets the defaults on `style`: white tags with a 1 dp light border and `tagCornerRadius`, 17 sp text, 36 dp high, 12 dp apart, a 16 dp section inset and a bold 20 sp section header, | `CYLSearchTagListStyle.applyDefaults(to:)` |
| `CYLSearchTagListStyle.applyDefaultStyle` | Sets the defaults on `list`'s style (a copy, so the list's other values stay), and the refresh icon of its header (`CYLSearchTagListHeader`; iOS `applyDefaultStyle(to:)`). | `CYLSearchTagListStyle.applyDefaultStyle(to:)` |
| `CYLSearchTagListStyle.applyBackgroundStyle` | Sets the background of every tag of `list` by name (iOS `applyBackgroundStyle(named:to:)`): "liquidGlass" (any case) is Liquid Glass, any other name, "" and "flat" too, is flat. | `CYLSearchTagListStyle.applyBackgroundStyle(named:to:)` |
| `CYLSearchTagListStyle.backgroundStyleNamed` | The background style for `name`: Liquid Glass for "liquidGlass" (any case), flat for any other name. | `CYLSearchTagListStyle.backgroundStyle(named:)` |
| `CYLSearchTagListStyle.applyGrid` | Turns `style` (made by `CYLMenuStyle.gridStyleWithNumberOfItemsPerRow(columns)`) into the discover topics' look: 17 sp medium titles, 36 dp rows 16 dp apart, a tag's own image at i | `CYLSearchTagListStyle.applyGrid(columns:to:)` |
| **object `CYLSearchURLCompletion`** | Turns what a person typed into a URL field into the address to load (scheme completion), for a `CYLSearchBarView` with `applyURLFieldInput()`. | **class `CYLSearchURLCompletion`** |
| `CYLSearchURLCompletion.completedURL` | The address for `text`. | `CYLSearchURLCompletion.completedURL(_:)` |
| `CYLSearchURLCompletion.DEFAULT_SEARCH_ENGINE_URL_TEMPLATE` | The default search engine of `addressFor`: `{query}` stands for the encoded text. | `CYLSearchURLCompletion.defaultSearchEngineURLTemplate` |
| `CYLSearchURLCompletion.addressFor` | The address to load for a submitted `text`: a web address is completed as `completedURL` does; anything else is searched with `searchEngineURLTemplate`. | `CYLSearchURLCompletion.address(forText:searchEngineURLTemplate:)` |
| `CYLSearchURLCompletion.hasScheme` | Whether `text` already names a scheme (rule 2 of `completedURL`). | `CYLSearchURLCompletion.hasScheme(_:)` |
| **enum `CYLLineBreakMode`** | How a long suggestion is cut (iOS `NSLineBreakMode`). | `NSLineBreakMode` (`CYLSearchView.suggestionLineBreakMode`; Android stand-in) |
| `CYLLineBreakMode.WordWrapping` | The whole text on several lines, wrapped at word boundaries. | `NSLineBreakMode.byWordWrapping` |
| `CYLLineBreakMode.CharWrapping` | The whole text on several lines, wrapped at any character. | `NSLineBreakMode.byCharWrapping` |
| `CYLLineBreakMode.Clipping` | One line, cut off at the edge. | `NSLineBreakMode.byClipping` |
| `CYLLineBreakMode.TruncatingHead` | One line with an ellipsis at the start. | `NSLineBreakMode.byTruncatingHead` |
| `CYLLineBreakMode.TruncatingTail` | One line with an ellipsis at the end. | `NSLineBreakMode.byTruncatingTail` |
| `CYLLineBreakMode.TruncatingMiddle` | One line with an ellipsis in the middle. | `NSLineBreakMode.byTruncatingMiddle` |
| **enum `CYLSearchSuggestionStyle`** | How the suggestions are shown under the search bar (`CYLSearchView.suggestionStyle`). | **enum `CYLSearchSuggestionStyle`** |
| `CYLSearchSuggestionStyle.List` | One suggestion per row with its icon (`suggestionsTableView`; iOS table view). | `CYLSearchSuggestionStyle.list` |
| `CYLSearchSuggestionStyle.Tags` | Tags that wrap like words (`suggestionsTagView`, CollectionViewClassifyMenu's `CYLTagListView`; iOS collection view). | `CYLSearchSuggestionStyle.tags` |
| **interface `CYLSearchViewDelegate`** | Events of a `CYLSearchView`: opening and closing, the query, focus, suggestions and the voice button. | **protocol `CYLSearchControllerDelegate`** |
| `CYLSearchViewDelegate.searchViewDidShow` | The search view finished opening (MaterialSearchView `onSearchViewShown`). | `CYLSearchViewDelegate.-searchViewDidShow:` |
| `CYLSearchViewDelegate.searchViewDidClose` | The search view finished closing (MaterialSearchView `onSearchViewClosed`). | `CYLSearchViewDelegate.-searchViewDidClose:` |
| `CYLSearchViewDelegate.searchViewWillShow` | The search view is about to open (iOS `willPresentSearchController`). | `CYLSearchViewDelegate.-searchViewWillShow:` |
| `CYLSearchViewDelegate.searchViewWillClose` | The search view is about to close (iOS `willDismissSearchController`). | `CYLSearchViewDelegate.-searchViewWillClose:` |
| `CYLSearchViewDelegate.searchViewUpdateResults` | Update the results for `searchString`: called on every text change, also with "" (the first opening, all text deleted, the clear button, the close with `clearsQueryOnClose`), as UI | `CYLSearchControllerDelegate.-searchController:updateResultsForSearchString:` |
| `CYLSearchViewDelegate.searchViewWillShowEmptyView` | `showEmptyView` is about to put its placeholder under the bar (QMUI `willShowEmptyView`). | `CYLSearchControllerDelegate.-searchController:willShowEmptyView:` |
| `CYLSearchViewDelegate.searchViewDidLoadResultsTableView` | Called once, before the first opening or results, when `resultsTableView` is ready to be configured: set its layout manager, decorations or an adapter wrapper here (iOS `searchCont | `CYLSearchControllerDelegate.-searchController:didLoadSearchResultsTableView:` |
| `CYLSearchViewDelegate.searchViewTextDidChange` | The query changed (`onQueryTextChange`). | `CYLSearchViewDelegate.-searchView:textDidChange:` |
| `CYLSearchViewDelegate.searchViewDidSubmitText` | The query was submitted (`onQueryTextSubmit`). | `CYLSearchViewDelegate.-searchView:didSubmitText:` |
| `CYLSearchViewDelegate.searchViewDidChangeFocus` | The field started or stopped editing (lapism `OnFocusChangeListener`). | `CYLSearchViewDelegate.-searchView:didChangeFocus:` |
| `CYLSearchViewDelegate.searchViewDidSelectSuggestion` | A suggestion was tapped (MaterialSearchView `setOnItemClickListener`). | `CYLSearchViewDelegate.-searchView:didSelectSuggestion:atIndex:` |
| `CYLSearchViewDelegate.searchViewVoiceButtonClicked` | The voice button was tapped. | `CYLSearchViewDelegate.-searchViewVoiceButtonClicked:` |
| `CYLSearchViewDelegate.searchViewNavigationButtonClicked` | The navigation button (the back arrow by default) was tapped. | `CYLSearchViewDelegate.-searchViewNavigationButtonClicked:` |
| `CYLSearchViewDelegate.searchViewDidSelectResult` | A result of `resultsDataSource` was tapped in `resultsTableView`. | `CYLSearchViewDelegate.-searchView:didSelectResult:` |
| **interface `CYLSearchViewDataSource`** | Supplies the results a `CYLSearchView` lists in `resultsTableView` and configures their cells (was `CYLSearchResultsDataSource`). | **protocol `CYLSearchViewDataSource`** |
| `CYLSearchViewDataSource.searchViewResultsForQuery` | The results for `query`, the current text of the search bar (never blank: a blank query shows the suggestions). | `CYLSearchViewDataSource.-searchView:resultsForQuery:` |
| `CYLSearchViewDataSource.searchViewConfigureResultCell` | Shows `result` in `cell`, a row of `resultsTableView` (its icon is hidden by default). | `CYLSearchViewDataSource.-searchView:configureResultCell:withResult:` |
| **class `CYLSearchSuggestionCell`** | A suggestion row of a `CYLSearchView`: an icon and a text (iOS `UITableViewCell` with a list content configuration). | the `CYLSearchView` suggestion row: a `UITableViewCell` (reuse identifier `CYLSearchSuggestionCell`) with a `UIListContentConfiguration` (icon and text) |
| `CYLSearchSuggestionCell.imageView` | The icon before the text (`suggestionImage`). | the suggestion row's `UIListContentConfiguration.image` (`CYLSearchView.suggestionImage`) |
| `CYLSearchSuggestionCell.textLabel` | The suggestion text. | the suggestion row's `UIListContentConfiguration.text` (the suggestion) |
| **class `CYLSearchView`** | A search page that opens over its host view (iOS `CYLSearchView`; MiguelCatalan and lapism `MaterialSearchView`): a `CYLSearchBarView` below the status bar, a divider, a list of su | **class `CYLSearchController`** |
| `CYLSearchView.delegate` | Receives the events of the search view. | `CYLSearchController.searchResultsDelegate` |
| `CYLSearchView.searchBarView` | The search bar at the top. | `CYLSearchController.searchBar` |
| `CYLSearchView.dividerView` | The line under the search bar. | `CYLSearchView.dividerView` |
| `CYLSearchView.suggestionsTableView` | The list of suggestions (iOS `suggestionsTableView`). | `CYLSearchView.suggestionsTableView` |
| `CYLSearchView.suggestionsTagView` | The tags that show the suggestions when `suggestionStyle` is `Tags` (CollectionViewClassifyMenu's `CYLTagListView`). | `CYLSearchView.suggestionsTagView` |
| `CYLSearchView.launchTagView` | The tag list of the built-in launch view with two sections (`showsHistoryAndSuggestionsLaunchView`; CollectionViewClassifyMenu's `CYLTagListView`), created the first time it is rea | `CYLSearchView.launchTagView` |
| `CYLSearchView.suggestionsFoldControl` | The fold control of the tag suggestions (CollectionViewClassifyMenu's `CYLMenuFoldControl`; iOS `suggestionsFoldControl`). | `CYLSearchView.suggestionsFoldControl` |
| `CYLSearchView.suggestionsFoldedRowCount` | The rows of tag suggestions shown while folded (iOS `suggestionsFoldedRowCount`). | `CYLSearchView.suggestionsFoldedRowCount` |
| `CYLSearchView.suggestionStyle` | How the suggestions are shown: tags (`Tags`, the default, folded to `suggestionsFoldedRowCount` rows with the fold control as the last tag) or a list (`List`). | `CYLSearchView.suggestionStyle` |
| `CYLSearchView.showsEmptyResultsPlaceholder` | Shows CYLTableViewPlaceHolder's placeholder for `emptyResultsScenario` under the search bar while a non-empty query matches no suggestion, in both suggestion styles. | `CYLSearchView.showsEmptyResultsPlaceholder` |
| `CYLSearchView.emptyResultsScenario` | The CYLTableViewPlaceHolder scenario of that placeholder. | `CYLSearchView.emptyResultsScenario` |
| `CYLSearchView.emptyResultsView` | The placeholder shown for empty results (CYLTableViewPlaceHolder's `CYLPlaceholderStackView`), created the first time it is shown; null before. | `CYLSearchView.emptyResultsView` |
| `CYLSearchView.suggestionCachePolicy` | Where submitted queries are cached for the suggestion list (iOS `suggestionCachePolicy`): `Database`, a local SQLite database, by default. | `CYLSearchView.suggestionCachePolicy` |
| `CYLSearchView.suggestionCacheName` | Separates the caches of different search screens. | `CYLSearchView.suggestionCacheName` |
| `CYLSearchView.suggestionCache` | The cache in use: the built-in store of `suggestionCachePolicy`, or a store of yours (set it after the policy). | `CYLSearchController.historyStore` |
| `CYLSearchView.useMirroredSuggestionCache` | Makes `cache` the store of this view, or with null gives the view the built-in store of `suggestionCachePolicy` back. | `CYLSearchView.useMirroredSuggestionCache(_:)` |
| `CYLSearchView.suggestionCacheHeaderView` | The header above the cached queries: a title and, at its end, `clearSuggestionCacheButton`. | `CYLSearchView.suggestionCacheHeaderView` |
| `CYLSearchView.suggestionCacheTitleLabel` | The title of `suggestionCacheHeaderView` ("Recent searches"). | `CYLSearchView.suggestionCacheTitleLabel` |
| `CYLSearchView.clearSuggestionCacheButton` | Clears the whole cache (a delete icon at the top right of the suggestion list). | `CYLSearchView.clearSuggestionCacheButton` |
| `CYLSearchView.showsEmptySuggestionsPlaceholder` | Shows CYLTableViewPlaceHolder's placeholder for `emptySuggestionsScenario` while the query is empty and the cache holds nothing. | `CYLSearchView.showsEmptySuggestionsPlaceholder` |
| `CYLSearchView.emptySuggestionsScenario` | The scenario of that placeholder. | `CYLSearchView.emptySuggestionsScenario` |
| `CYLSearchView.emptySuggestionsView` | The placeholder shown for an empty cache, created the first time it is shown; null before. | `CYLSearchView.emptySuggestionsView` |
| `CYLSearchView.focusesSearchFieldOnShow` | Focuses the search field when the search opens, which raises the keyboard (iOS `focusesSearchFieldOnShow`). | `CYLSearchView.focusesSearchFieldOnShow` |
| `CYLSearchView.showsSuggestionCacheHeader` | Shows `suggestionCacheHeaderView` (the title and `clearSuggestionCacheButton`) above the cached queries (iOS `showsSuggestionCacheHeader`). | `CYLSearchView.showsSuggestionCacheHeader` |
| `CYLSearchView.dividerColor` | The color of `dividerView` (lapism `setDividerColor`). | `CYLSearchView.dividerColor` |
| `CYLSearchView.contentView` | A view of yours shown under the divider, behind the suggestions (lapism `addView`): a results list, a history, anything. | `CYLSearchView.contentView` |
| `CYLSearchView.scrimColor` | The color behind the page while it is open (lapism `setScrimColor`). | `CYLSearchView.scrimColor` |
| `CYLSearchView.pageBackgroundColor` | The page background. | `CYLSearchView.backgroundColor` (the page background; the view itself only shows the scrim) |
| `CYLSearchView.suggestions` | The suggestions to filter as the text changes (MaterialSearchView `setSuggestions`). | `CYLSearchController.suggestions` |
| `CYLSearchView.suggestionFilter` | Decides whether a suggestion matches the query: `(suggestion, query) -> Boolean`. | `CYLSearchView.suggestionFilter` |
| `CYLSearchView.showsSuggestionsForEmptyQuery` | Lists every suggestion while the query is empty. | `CYLSearchView.showsSuggestionsForEmptyQuery` |
| `CYLSearchView.filteredSuggestions` | The suggestions that match the current query, in their original order. | `CYLSearchView.filteredSuggestions` |
| `CYLSearchView.suggestionImage` | The icon before each suggestion (MaterialSearchView `setSuggestionIcon`). | `CYLSearchView.suggestionImage` |
| `CYLSearchView.suggestionImageTintColor` | The tint of `suggestionImage`. | `CYLSearchView.suggestionImageTintColor` |
| `CYLSearchView.suggestionBackgroundColor` | The background of the suggestion rows (`setSuggestionBackground`). | `CYLSearchView.suggestionBackgroundColor` |
| `CYLSearchView.suggestionTextColor` | The color of the suggestion text. | `CYLSearchView.suggestionTextColor` |
| `CYLSearchView.suggestionLineBreakMode` | How a long suggestion is cut (MaterialSearchView `setEllipsize`). | `CYLSearchView.suggestionLineBreakMode` |
| `CYLSearchView.submitsOnSuggestionSelection` | Submits a suggestion as soon as it is tapped (`setSubmitOnClick`). | `CYLSearchView.submitsOnSuggestionSelection` |
| `CYLSearchView.showsCopiedTextTag` | Whether the tag suggestions start with the reserved tag "Text that you copied" while the clipboard holds text. | `CYLSearchView.showsCopiedTextTag` |
| `CYLSearchView.suggestionCellConfiguration` | Configures each suggestion cell after the defaults (a custom adapter's `getView`): `(cell, suggestion, index)`. | `CYLSearchView.suggestionCellConfiguration` |
| `CYLSearchView.resultsDataSource` | Supplies the results (was `CYLSearchController(searchDataSource:)` and `searchDataSource`). | `CYLSearchView.resultsDataSource` |
| `CYLSearchView.resultsTableView` | The list of results (was the results controller's `tableView`). | `CYLSearchController.searchResultsController` |
| `CYLSearchView.searchResults` | The results of the current query, as `resultsDataSource` returned them; empty while the query is blank. | `CYLSearchView.searchResults` |
| `CYLSearchView.reloadResults` | Queries `resultsDataSource` again for the current query and reloads `resultsTableView` (was `reloadSearchResults()` and `reloadResultsTableView()`). | `CYLSearchView.reloadResults()` |
| `CYLSearchView.refreshHandler` | Non-null adds pull-to-refresh to `resultsTableView` (CYLTableViewPlaceHolder's `CYLRefreshNormalHeader`); null removes it. | `CYLSearchView.refreshHandler` |
| `CYLSearchView.isRefreshing` | True while `resultsTableView` shows its refresh indicator. | `CYLSearchView.isRefreshing` |
| `CYLSearchView.beginRefreshing` | Shows the refresh indicator of `resultsTableView` and calls `refreshHandler`, like a pull. | `CYLSearchView.beginRefreshing()` |
| `CYLSearchView.endRefreshing` | Hides the refresh indicator of `resultsTableView`. | `CYLSearchView.endRefreshing()` |
| `CYLSearchView.isSearchOpen` | True while the search view is open (MaterialSearchView `isSearchOpen`). | `CYLSearchController.searchOpen` |
| `CYLSearchView.animationDuration` | The length of the open and close animations, in seconds (`setAnimationDuration`). | `CYLSearchView.animationDuration` |
| `CYLSearchView.launchView` | A view of yours under the search bar while the query is empty (QMUI `launchView`): recent searches, hot topics. | `CYLSearchController.launchView` |
| `CYLSearchView.dimmingColor` | The same overlay as `scrimColor` (QMUI `dimmingColor`): one view dims the host below the page for the whole time the search is open, and a tap on it ends the search. | `CYLSearchController.dimmingColor` |
| `CYLSearchView.showsHistoryAndSuggestionsLaunchView` | Whether the built-in launch view lists the history and the suggestions together, as the two sections of one tag list (`launchTagView`): the submitted queries of `suggestionCache`,  | `CYLSearchView.showsHistoryAndSuggestionsLaunchView` |
| `CYLSearchView.suggestionsSectionTitle` | The title of the suggestions section of that launch view. | `CYLSearchView.suggestionsSectionTitle` |
| `CYLSearchView.showsLaunchViewUntilTextChanges` | Whether a launch view also shows while the field has text, until the person changes that text (typing, deleting, the clear button, a tapped suggestion): the search can open with a  | `CYLSearchView.showsLaunchViewUntilTextChanges` |
| `CYLSearchView.highlightsResultMatches` | Gives the first match of the query in the text of each result row `resultMatchHighlightColor` (the tint color by default), after `searchViewConfigureResultCell` configured the row  | `CYLSearchController.highlightsResultMatches` |
| `CYLSearchView.resultMatchHighlightColor` | The color of the highlighted match (iOS `resultMatchHighlightColor`). | `CYLSearchController.resultMatchHighlightColor` |
| `CYLSearchView.noResultsText` | The text of the "no results" empty view that the search view manages itself (iOS `noResultsText`): after each update of the results it shows the empty view with this text while the | `CYLSearchController.noResultsText` |
| `CYLSearchView.clearsQueryOnClose` | Clears the query when the search view closes and reports the empty text to `searchViewUpdateResults`, as `UISearchController` does when Cancel is tapped. | `CYLSearchView.clearsQueryOnClose` |
| `CYLSearchView.supportsSwipeToDismissSearch` | Lets the back swipe (predictive back, API 34 and later with `android:enableOnBackInvokedCallback`) drag the page sideways and ends the search when it is completed (QMUI `supportsSw | `CYLSearchController.supportsSwipeToDismissSearch` |
| `CYLSearchView.showsSuggestionsLaunchView` | Whether the built-in launch view is the launch view: the suggestion area (the tags folded to `suggestionsFoldedRowCount` rows with the fold control as the last tag, and, over the s | `CYLSearchController.showsSuggestionsLaunchView` |
| `CYLSearchView.hidesNavigationBarDuringPresentation` | Whether the activity's action bar is hidden while the search is open (iOS `hidesNavigationBarDuringPresentation`); it comes back when the search closes. | `CYLSearchView.hidesNavigationBarDuringPresentation` |
| `CYLSearchView.alwaysShowsSearchResultsController` | Whether the results are listed even while the query is empty (iOS `alwaysShowsSearchResultsController`). | `CYLSearchController.alwaysShowsSearchResultsController` |
| `CYLSearchView.prefersStatusBarHiddenProvider` | Returns whether the status bar is hidden while the search is open (iOS `prefersStatusBarHiddenProvider`); null (the default) leaves the status bar alone. | N/A: UIKit asks the controller that owns the screen; the search page is a view in the host's view (`CYLSearchController` is neither a child nor a presented controller), so the host overrides `prefersStatusBarHidden` and reads `isActive` |
| `CYLSearchView.preferredStatusBarStyleProvider` | Returns whether the status bar icons are dark while the search is open, for a light status bar background (iOS `preferredStatusBarStyleProvider`, `darkContent`); null (the default) | N/A: UIKit asks the controller that owns the screen; the search page is a view in the host's view (`CYLSearchController` is neither a child nor a presented controller), so the host overrides `preferredStatusBarStyle` and reads `isActive` |
| `CYLSearchView.snapsHeaderSearchBar` | Whether a header search bar of `installSearchBar` is kept scrollable out of sight, even above a short list, and settles fully shown or fully hidden when scrolling ends (iOS `snapsH | `CYLSearchController.snapsHeaderSearchBar` |
| `CYLSearchView.resultsHeaderTitleProvider` | Titles the results: while results show, a header above the first row says what this function returns for the query (a footnote in `resultsHeaderTextColor`, a heading for TalkBack); | `CYLSearchView.resultsHeaderTitleProvider` |
| `CYLSearchView.resultsHeaderTextColor` | The color of the results header text. | `CYLSearchView.resultsHeaderTextColor` |
| `CYLSearchView.suggestionCacheFooterTitle` | A text button under the cached queries and the suggestions of the list style that clears the cache, with this title (a bordered footnote button centered below the last row). | `CYLSearchView.suggestionCacheFooterTitle` |
| `CYLSearchView.installSearchBar` | Makes this search view the search of `recyclerView`: a search bar becomes the first item of its list (iOS `installSearchBar(asHeaderOf:)`), `usedAsTableHeaderView` is true, and a t | `CYLSearchController.installSearchBar(asHeaderOf:)` |
| `CYLSearchView.setSnapsHeader` | Keeps `header`, the first item of `recyclerView` (a search bar), scrollable out of sight above a short list and settles it fully shown or fully hidden when scrolling ends, while th | `CYLSearchView.setSnapsHeader(_:for:in:)` |
| `CYLSearchView.isActive` | True while the search view is open (iOS `isActive`); the same as `isSearchOpen`. | `CYLSearchController.isActive` |
| `CYLSearchView.setActive` | Opens or closes the search view (iOS `setActive(_:animated:)`): `showSearch` and `closeSearch`. | `CYLSearchController.setActive(_:animated:)` |
| `CYLSearchView.searchBarMaxY` | The bottom edge of the search bar in this view, in pixels (iOS `searchBarMaxY`): the content starts here. | `CYLSearchController.searchBarMaxY` |
| `CYLSearchView.emptyView` | The placeholder shown by `showEmptyView`, or null (iOS `emptyView`). | `CYLSearchView.emptyView` |
| `CYLSearchView.isEmptyViewShowing` | True while `showEmptyView` has put its placeholder under the bar (iOS `isEmptyViewShowing`). | `CYLSearchController.isEmptyViewShowing` |
| `CYLSearchView.showEmptyView` | Shows CYLTableViewPlaceHolder's placeholder with a title, an optional detail and an optional button under the bar, over the results (QMUI `showEmptyViewWithText:detailText:buttonTi | `CYLSearchController.showEmptyView(text:detailText:buttonTitle:buttonAction:)` |
| `CYLSearchView.hideEmptyView` | Removes the placeholder of `showEmptyView` (closing the search view always does). | `CYLSearchController.hideEmptyView()` |
| `CYLSearchView.addHistoryDidChangeListener` | Calls `listener` after the history changed (iOS `historyDidChangeNotification`): a submitted query went into the suggestion cache, the cache was cleared, or another search view cha | `CYLSearchController.historyDidChangeNotification` |
| `CYLSearchView.removeHistoryDidChangeListener` | Stops calling `listener`. | `CYLSearchController.historyDidChangeNotification` (`NotificationCenter.removeObserver`) |
| `CYLSearchView.closesOnSubmit` | Closes the search view after a submitted query that the delegate did not handle. | `CYLSearchView.closesOnSubmit` |
| `CYLSearchView.query` | The current query (lapism `getTextQuery`). | `CYLSearchView.query` |
| `CYLSearchView.installInView` | Adds the search view over `view` (filling it) without opening it. | `CYLSearchController.install(in:)` |
| `CYLSearchView.showSearch` | Opens the search view with animation and starts editing (`showSearch`). | `CYLSearchController.showSearch(animated:)` |
| `CYLSearchView.closeSearch` | Closes the search view and ends editing; `completion` runs once it is gone, after `searchViewDidClose`, and right away when it is not open (was `CYLSearchController.hide(completion | `CYLSearchController.closeSearch(animated:)` |
| `CYLSearchView.attachToMenuItem` | Makes a toolbar menu item open the search view (`setMenuItem`; iOS `attachToBarButtonItem:`). | `CYLSearchView.attach(to:)` |
| `CYLSearchView.setQuery` | Sets the query and submits it when `submit` is true (`setQuery`, `setTextQuery`). | `CYLSearchView.setQuery(_:submit:)` |
| `CYLSearchView.showSuggestions` | Lists the suggestions that match the current query (`showSuggestions`). | `CYLSearchView.showSuggestions()` |
| `CYLSearchView.dismissSuggestions` | Hides the suggestions (`dismissSuggestions`). | `CYLSearchView.dismissSuggestions()` |
| `CYLSearchView.clearSuggestionCache` | Removes every cached query (the delete button of `suggestionCacheHeaderView`) and shows the list again (iOS `clearSuggestionCache`). | `CYLSearchView.clearSuggestionCache()` |
| **class `CYLSearchViewSettings`** | The optional settings of a `CYLSearchView` as one map, for a host that sends plain values (the Flutter and React Native packages): a key that is left out gives the view back what i | **class `CYLSearchViewSettings`** |
| `CYLSearchViewSettings.apply` | Applies the map. | `CYLSearchViewSettings.apply(_:)` |
| `CYLSearchViewSettings.state` | What the view shows now, as plain values: `isActive`, `searchOpen`, `isRefreshing`, `isEmptyViewShowing`, `searchBarMaxY` (dp), `filteredSuggestions` and `listsContent` (false whil | `CYLSearchViewSettings.state()` |
| `CYLSearchViewSettings.showEmptyView` | `showEmptyView` from plain values: `scenario` (a `CYLPlaceholderScenario` name) shows that placeholder, else `text`, `detailText` and `buttonTitle` do; `buttonAction` runs on a tap | `CYLSearchViewSettings.showEmptyView` |

### B. CollectionViewClassifyMenu (tag views): `com.cyl.classifymenu` → its iOS library (measured at `c8e913f 2026-12-09`)

Rows: 786; matched 778, TODO 8; score 98/100.

| Android API or feature | Description | iOS counterpart |
| :--- | :--- | :--- |
| **class `CYLIndexPathButton`** | `CYLIndexPathButton`: a tag that knows the item it shows (`section`, `row`): a `CYLTagButton`, as on iOS, drawn from its `style` (for example `CYLMenuStyle.classifyMenuTag()`, `CYL | `CYLIndexPathButton` |
| `CYLIndexPathButton.section` | The section of the item the button shows. | `CYLIndexPathButton.section` |
| `CYLIndexPathButton.row` | The row (item) of the item the button shows. | `CYLIndexPathButton.row` |
| `CYLIndexPathButton.cyl_imageTitleSpacing` | The space between the image and the title, dp: `style.imageTitleSpacing`. | `CYLIndexPathButton.style.imageTitleSpacing` (a `CYLTagButton` since 2026-11-17; `CYLMenuStyle.classifyMenuTag()` sets 5) |
| `CYLIndexPathButton.cyl_titleLeadingInset` | The space before the content (the icon, or the title alone), dp: the leading content inset of every state of `style`, as `CYLMenuStyle.sectionTitle(leadingInset = …)` sets it. | `CYLMenuStyle.sectionTitle(leadingInset:)` (the leading content inset of a `CYLTagButton`'s style) |
| `CYLIndexPathButton.gravity` | The horizontal gravity of the icon and title: `Gravity.CENTER_HORIZONTAL` (or `Gravity.CENTER`) centers them (`style.contentAlignment` center), any other value puts them at the lea | `CYLMenuStyle.contentAlignment` (the style of a `CYLTagButton`) |
| `CYLIndexPathButton.currentImage` | `currentImage`: the static icon of the current state, `selectedImage` while selected (when set), else `image`. | `CYLTagButton.image` / `selectedImage` (`CYLIndexPathButton` is a `CYLTagButton`) |
| **class `CYLRightImageButton`** | `CYLRightImageButton`: the "more" button of a menu section: a `CYLTagButton`, as on iOS, showing `expandTitle` or, while selected (the section is expanded), `collapseTitle`, with t | `CYLRightImageButton` |
| `CYLRightImageButton.expandTitle` | The title while not selected (the section is folded); "Expand", localized, by default. | `CYLRightImageButton.expandTitle` |
| `CYLRightImageButton.collapseTitle` | The title while selected (the section is expanded); "Collapse", localized, by default. | `CYLRightImageButton.collapseTitle` |
| **class `CYLCollectionViewCell`** | `CYLCollectionViewCell`: the classify menu's cell: a `CYLIndexPathButton` filling it, in `CYLMenuStyle.classifyMenuTag(CYLCollectionCellButtonStyle.chengNi)`. | `CYLCollectionViewCell` |
| `CYLCollectionViewCell.button` | — | `CYLCollectionViewCell.button` |
| `CYLCollectionViewCell.section` | — | `CYLCollectionViewCell.section` |
| `CYLCollectionViewCell.row` | — | `CYLCollectionViewCell.row` |
| `CYLCollectionViewCell.shouldShow` | — | `CYLCollectionViewCell.shouldShow` |
| **interface `CYLFilterHeaderViewDelegate`** | `CYLFilterHeaderViewDelegate`: the More button of a section header was tapped. | `CYLFilterHeaderViewDelegate` |
| `CYLFilterHeaderViewDelegate.filterHeaderViewDidTapMoreButton` | `-filterHeaderViewDidTapMoreButton:`: `sender` is the header's More button. | `CYLFilterHeaderViewDelegate.filterHeaderView(_:didTapMoreButton:)` |
| **class `CYLFilterHeaderView`** | `CYLFilterHeaderView`: a section header of the classify menu: the title (with the section's image), the More button at the trailing edge (hidden unless the section folds) and a sep | `CYLFilterHeaderView` |
| `CYLFilterHeaderView.titleButton` | The section's title (and image): a `CYLTagButton` in `CYLMenuStyle.sectionTitle(leadingInset = 16f)`, read by TalkBack as a heading, not a control. | `CYLFilterHeaderView.titleButton` |
| `CYLFilterHeaderView.moreButton` | Expands or folds the section (a `CYLTagButton`); hidden by default. | `CYLFilterHeaderView.moreButton` |
| `CYLFilterHeaderView.delegate` | — | `CYLFilterHeaderView.delegate` |
| `CYLFilterHeaderView.moreButtonTapped` | `-moreButtonTapped:`: tells the delegate. | `moreButtonTapped` (same name in the iOS core) |
| **class `CYLClassifyMenuViewController`** | `CYLClassifyMenuViewController`: the original classify menu: sections of tags in left-aligned rows, folded to `defaultVisibleRows` with an Expand / Collapse button per section, a h | `CYLClassifyMenuViewController` |
| `CYLClassifyMenuViewController.menuDataSource` | — | `CYLClassifyMenuViewController.menuDataSource` |
| `CYLClassifyMenuViewController.menuDelegate` | — | `CYLClassifyMenuViewController.menuDelegate` |
| `CYLClassifyMenuViewController.menuHeaderView` | A view above the sections. | `CYLClassifyMenuViewController.menuHeaderView` |
| `CYLClassifyMenuViewController.menuFooterView` | A view below the sections. | `CYLClassifyMenuViewController.menuFooterView` |
| `CYLClassifyMenuViewController.selectedIndexPath` | The selected item, shown selected. | `CYLClassifyMenuViewController.selectedIndexPath` |
| `CYLClassifyMenuViewController.defaultVisibleRows` | Rows a folded section shows, at least 1. | `CYLClassifyMenuViewController.defaultVisibleRows` |
| `CYLClassifyMenuViewController.menuTitle` | The menu's title ("Categories", localized): `self.title` on iOS. | `menuTitle` (same name in the iOS core) |
| `CYLClassifyMenuViewController.title` | — | `title` (same name in the iOS core) |
| `CYLClassifyMenuViewController.image` | — | `image` (same name in the iOS core) |
| `CYLClassifyMenuViewController.badge` | — | `badge` (same name in the iOS core) |
| `CYLClassifyMenuViewController.badgeAttributes` | — | `badgeAttributes` (same name in the iOS core) |
| `CYLClassifyMenuViewController.badgeLabel` | — | TODO |
| `CYLClassifyMenuViewController.reloadMenuData` | `-reloadMenuData`: reads the data source again; every section folds again. | `CYLClassifyMenuViewController.reloadMenuData()` |
| `CYLClassifyMenuViewController.updateMenuLayout` | `-updateMenuLayout`: lays the menu out again (after the header or footer changed size). | `CYLClassifyMenuViewController.updateMenuLayout()` |
| `CYLClassifyMenuViewController.numberOfVisibleItemsInSection` | The number of items a section shows now, and whether its More button shows (for tests and the example). | `CYLClassifyMenuViewController.numberOfVisibleItems(inSection:)` (`-numberOfVisibleItemsInSection:`) |
| `CYLClassifyMenuViewController.isSectionExpanded` | Whether a section is expanded. | `isSectionExpanded` (same name in the iOS core) |
| `CYLClassifyMenuViewController.setSectionExpanded` | Expands or folds a section, as its More button does. | `CYLClassifyMenuViewController.setSection(_:expanded:)` (`-setSection:expanded:`; the More button calls it) |
| **class `CYLCollectionViewLeftAlignedLayout`** | `CYLCollectionViewLeftAlignedLayout`: a flow layout whose rows start at the leading edge (or are centered / at the trailing edge, `rowAlignment`): items in order, a new row when th | `CYLCollectionViewLeftAlignedLayout` |
| `CYLCollectionViewLeftAlignedLayout.rowAlignment` | A `CYLTagRowAlignment` raw value: 0 leading, 1 center, 2 trailing. | `CYLCollectionViewLeftAlignedLayout.rowAlignment` |
| `CYLCollectionViewLeftAlignedLayout.frames` | The frames of items of `sizes` in a section that starts at `top`, `width` wide, with `insets`, the spacing between items and between rows. | `CYLCollectionViewLeftAlignedLayout.layoutAttributesForElements(in:)` (UIKit computes the frames; Android's helper returns them for its own list view) |
| **interface `UICollectionViewDelegateLeftAlignedLayout`** | `UICollectionViewDelegateLeftAlignedLayout`: the delegate protocol of the left-aligned layout; on Android the list view computes the sizes itself, so it declares nothing. | `UICollectionViewDelegateLeftAlignedLayout` |
| `cyl_setWidth` | `-cyl_setWidth:`, dp. | `UIView.cylSetWidth(_:)` |
| `cyl_setHeight` | `-cyl_setHeight:`, dp. | `UIView.cylSetHeight(_:)` |
| `cyl_setX` | `-cyl_setX:`, dp. | `UIView.cylSetX(_:)` |
| `cyl_setY` | `-cyl_setY:`, dp. | `UIView.cylSetY(_:)` |
| `cyl_setSize` | `-cyl_setSize:`, dp. | `UIView.cylSetSize(_:)` |
| `cyl_height` | `-cyl_height`, dp. | `UIView (CYLGeneral).cylHeight` |
| `cyl_width` | `-cyl_width`, dp. | `UIView (CYLGeneral).cylWidth` |
| `cyl_x` | `-cyl_x`, dp. | `UIView (CYLGeneral).cylX` |
| `cyl_y` | `-cyl_y`, dp. | `UIView (CYLGeneral).cylY` |
| `cyl_maxY` | `-cyl_maxY`, dp. | `UIView (CYLGeneral).cylMaxY` |
| `cyl_maxX` | `-cyl_maxX`, dp. | `UIView (CYLGeneral).cylMaxX` |
| `cyl_horizontalCenterWithWidth` | `-cyl_horizontalCenterWithWidth:`: centers the view in `width` dp. | `UIView.cylHorizontalCenter(withWidth:)` |
| `cyl_verticalCenterWithHeight` | `-cyl_verticalCenterWithHeight:`: centers the view in `height` dp. | `UIView.cylVerticalCenter(withHeight:)` |
| `cyl_verticalCenterInSuperView` | `-cyl_verticalCenterInSuperView`. | `UIView.cylVerticalCenterInSuperview()` |
| `cyl_horizontalCenterInSuperView` | `-cyl_horizontalCenterInSuperView`. | `UIView.cylHorizontalCenterInSuperview()` |
| `cyl_setBorderWidth` | `-cyl_setBorderWidth:color:`: a border of `width` dp in `color`. | `UIView.cylSetBorderWidth(_:color:)` |
| `cyl_setCornerRadius` | `-cyl_setCornerRadius:`: rounds the view (and clips it) with `radius` dp. | `UIView.cylSetCornerRadius(_:)` |
| `cyl_addSubLayerWithFrame` | `-cyl_addSubLayerWithFrame:color:`: a colored rectangle drawn over the view (its overlay), at `frame` dp; change its bounds later to move it, as iOS changes the layer's frame. | `UIView.cylAddLineLayer(frame:color:)` |
| `cyl_setTarget` | `-cyl_setTarget:action:`: runs `action` when the view is tapped. | `UIView.cylAddTapTarget(_:action:)` |
| `cyl_capture` | `-cyl_capture`: the view drawn into a bitmap 270 dp wide. | `UIView.cylSnapshot()` |
| `cyl_captureWithWidth` | `-cyl_captureWithWidth:`: the view drawn into a bitmap `width` dp wide and as high as the view. | `UIView.cylSnapshot(width:)` |
| `cyl_blurredImageWithRadius` | `-cyl_blurredImageWithRadius:iterations:tintColor:`: `iterations` box blurs of `radius` px (made odd, as vImage), then the tint at 25 % added on top; an empty bitmap is returned as | `UIImage.cylBlurred(radius:iterations:tintColor:)` |
| `List` | `-cyl_descriptionWithLocale:`: "count (" then one tab-indented item per line, then ")". | `List` (same name in the iOS core) |
| `Map` | `-cyl_descriptionWithLocale:`: "{" then one tab-indented "key = value;" per line, then "}". | `NSDictionary.cyl_descriptionWithLocale(_:)` (`NSDictionary+CYLLog.swift`; the Android row is the `Map<*, *>.cyl_descriptionWithLocale` extension) |
| **enum `CYLCollectionCellButtonStyle`** | `CYLCollectionCellButtonStyle`: the looks of a classify-menu tag (`CYLTagButton.cylApply`, `CYLMenuStyle.classifyMenuTag`; for a plain `TextView`, `cyl_generalStyle` / `cyl_homeSty | `CYLCollectionCellButtonStyle` |
| `CYLCollectionCellButtonStyle.general` | White with a 1 dp border and 5 dp corners. | `CYLCollectionCellButtonStyle.general` |
| `CYLCollectionCellButtonStyle.home` | Green text and border; filled green while pressed. | `CYLCollectionCellButtonStyle.home` |
| `CYLCollectionCellButtonStyle.red` | Red text and border; filled green while pressed. | `CYLCollectionCellButtonStyle.red` |
| `CYLCollectionCellButtonStyle.chengNi` | A light green capsule; the app's tint while selected or pressed (the menu's default). | `CYLCollectionCellButtonStyle.chengNi` |
| `cylApply` | `-[CYLTagButton cylApply:]`: applies one of the classify menu's tag looks: `style` becomes `CYLMenuStyle.classifyMenuTag(look)`. | `CYLTagButton.cylApply(_:)` |
| `cyl_generalStyle` | `-cyl_generalStyle`: white, 1 dp border, 5 dp corners. | `UIButton.cylApply(_:)` |
| `cyl_homeStyle` | `-cyl_homeStyle`: green title (lighter when selected, white when pressed on green) and a green border. | `CYLCollectionCellButtonStyle` |
| `cyl_redStyle` | `-cyl_redStyle`: red title (white when pressed on green) and a red border. | `CYLCollectionCellButtonStyle` |
| `cyl_chengNiStyle` | `-cyl_chengNiStyle`: the classify menu's tag: a light green pill with the tint color, the highlighted background and white title when pressed or selected. | `UIButton.cylApply(_:)` |
| **enum `CYLImageTagDirection`** | `CYLImageTagDirection`: where a tag sits around its group's dot (TagViewGroup's DIRECTION). | `CYLImageTagDirection` |
| `CYLImageTagDirection.CYLImageTagDirectionLeftCenter` | — | `CYLImageTagDirection.leftCenter` |
| `CYLImageTagDirection.CYLImageTagDirectionLeftTop` | — | `CYLImageTagDirection.leftTop` |
| `CYLImageTagDirection.CYLImageTagDirectionLeftTopStraight` | — | `CYLImageTagDirection.leftTopStraight` |
| `CYLImageTagDirection.CYLImageTagDirectionLeftBottom` | — | `CYLImageTagDirection.leftBottom` |
| `CYLImageTagDirection.CYLImageTagDirectionLeftBottomStraight` | — | `CYLImageTagDirection.leftBottomStraight` |
| `CYLImageTagDirection.CYLImageTagDirectionRightCenter` | — | `CYLImageTagDirection.rightCenter` |
| `CYLImageTagDirection.CYLImageTagDirectionRightTop` | — | `CYLImageTagDirection.rightTop` |
| `CYLImageTagDirection.CYLImageTagDirectionRightTopStraight` | — | `CYLImageTagDirection.rightTopStraight` |
| `CYLImageTagDirection.CYLImageTagDirectionRightBottom` | — | `CYLImageTagDirection.rightBottom` |
| `CYLImageTagDirection.CYLImageTagDirectionRightBottomStraight` | — | `CYLImageTagDirection.rightBottomStraight` |
| `CYLImageTagDirection.CYLImageTagDirectionCenter` | — | `CYLImageTagDirection.center` |
| `CYLImageTagDirectionNext` | `CYLImageTagDirectionNext`: the next direction, the last one (and Center) wrapping to LeftCenter. | `CYLImageTagDirection.next` |
| **interface `CYLImageTagItem`** | `CYLImageTagItem`: a view shown as a tag of a group. | `CYLImageTagItem` |
| `CYLImageTagItem.tagDirection` | Where the view sits around the dot. | `CYLImageTagItem.tagDirection` |
| **class `CYLImageTag`** | `CYLImageTag`: a tag of a picture: its title, direction, link and user info. | `CYLImageTag` |
| `CYLImageTag.link` | A link the tag opens, if any. | `CYLImageTag.link` |
| `CYLImageTag.userInfo` | Anything the app attaches. | `CYLImageTag.userInfo` |
| `CYLImageTag.copy` | `-copy`. | `CYLImageTag.copy()` |
| **class `CYLImageTagGroup`** | `CYLImageTagGroup`: the tags around one dot, at a position given in fractions of the picture (0…1). | `CYLImageTagGroup` |
| `CYLImageTagGroup.copy` | `-copy`: the tags are copied too. | `CYLImageTagGroup.copy()` |
| **class `CYLImageTagLabel`** | `CYLImageTagLabel`: the default tag view: white 13 sp text with a shadow, inside `contentInsets`. | `CYLImageTagLabel` |
| `CYLImageTagLabel.contentInsets` | The space around the text, dp (4, 12, 4, 12 by default). | `CYLImageTagLabel.contentInsets` |
| **class `CYLImageTagRippleView`** | `CYLImageTagRippleView`: a circle growing and fading from the dot, repeated every second (not with Reduce Motion). | `CYLImageTagRippleView` |
| `CYLImageTagRippleView.maximumRadius` | The radius the ripple grows to, dp. | `CYLImageTagRippleView.maximumRadius` |
| `CYLImageTagRippleView.startAlpha` | The opacity the ripple starts with (100 / 255 by default). | `CYLImageTagRippleView.startAlpha` |
| `CYLImageTagRippleView.color` | The ripple's color (white by default). | `CYLImageTagRippleView.color` |
| `CYLImageTagRippleView.startAnimating` | `-startAnimating`. | `CYLImageTagRippleView.startAnimating()` |
| `CYLImageTagRippleView.stopAnimating` | `-stopAnimating`. | `CYLImageTagRippleView.stopAnimating()` |
| `CYLImageTagRippleView.isAnimating` | Whether the ripple is animating. | `CYLImageTagRippleView.isAnimating` |
| **interface `CYLImageTagGroupViewDataSource`** | `CYLImageTagGroupViewDataSource`: custom tag views instead of `tags`. | `CYLImageTagGroupViewDataSource` |
| `CYLImageTagGroupViewDataSource.numberOfTagsInGroupView` | The number of tags (at most `CYLImageTagGroupMaximumTagCount` are shown). | `CYLImageTagGroupViewDataSource.numberOfTags(in:)` |
| `CYLImageTagGroupViewDataSource.groupViewViewForTagAtIndex` | The view of a tag. | `CYLImageTagGroupViewDataSource.groupView(_:viewForTagAt:)` |
| **interface `CYLImageTagGroupViewDelegate`** | `CYLImageTagGroupViewDelegate`: taps, long press and drags of a group; every method is optional. | `CYLImageTagGroupViewDelegate` |
| `CYLImageTagGroupViewDelegate.groupViewDidTapCircle` | `-groupViewDidTapCircle:`. | `groupViewDidTapCircle` (same name in the iOS core) |
| `CYLImageTagGroupViewDelegate.groupViewDidTapTagAtIndex` | `-groupView:didTapTagAtIndex:`. | `CYLImageTagGroupViewDelegate.groupView(_:didTapTagAt:)` |
| `CYLImageTagGroupViewDelegate.groupViewDidLongPress` | `-groupViewDidLongPress:`. | `groupViewDidLongPress` (same name in the iOS core) |
| `CYLImageTagGroupViewDelegate.groupViewDidDragToPercentPosition` | `-groupView:didDragToPercentPosition:`. | `CYLImageTagGroupViewDelegate.groupView(_:didDragToPercentPosition:)` |
| `CYLImageTagGroupViewDelegate.handlesLongPress` | Whether `groupViewDidLongPress` is implemented (respondsToSelector on iOS). | `CYLImageTagGroupViewDelegate.groupViewDidLongPress(_:)` (a Swift protocol method with a default; Android needs a flag instead of `respondsToSelector:`) |
| **class `CYLImageTagGroupView`** | `CYLImageTagGroupView`: a dot on a picture with up to six tags around it, joined by lines (TagViewGroup): position in fractions of the view, ripple, show / hide animations, tap, lo | `CYLImageTagGroupView` |
| `CYLImageTagGroupView.circleRadius` | — | `CYLImageTagGroupView.circleRadius` |
| `CYLImageTagGroupView.circleInnerRadius` | — | `CYLImageTagGroupView.circleInnerRadius` |
| `CYLImageTagGroupView.lineWidth` | — | `CYLImageTagGroupView.lineWidth` |
| `CYLImageTagGroupView.verticalDistance` | — | `CYLImageTagGroupView.verticalDistance` |
| `CYLImageTagGroupView.tiltDistance` | — | `CYLImageTagGroupView.tiltDistance` |
| `CYLImageTagGroupView.circleColor` | — | `CYLImageTagGroupView.circleColor` |
| `CYLImageTagGroupView.circleInnerColor` | — | `CYLImageTagGroupView.circleInnerColor` |
| `CYLImageTagGroupView.lineColor` | — | `CYLImageTagGroupView.lineColor` |
| `CYLImageTagGroupView.percentPosition` | The dot's position in fractions of the view, each clamped to 0…1. | `CYLImageTagGroupView.percentPosition` |
| `CYLImageTagGroupView.setPercentX` | `-setPercentX:percentY:`. | `CYLImageTagGroupView.setPercentPosition(x:y:)` |
| `CYLImageTagGroupView.centerPoint` | The dot's center after layout, dp. | `CYLImageTagGroupView.centerPoint` |
| `CYLImageTagGroupView.displayOffset` | An offset added to the dot (the picture view moves groups apart with it), dp. | `CYLImageTagGroupView.displayOffset` |
| `CYLImageTagGroupView.occupiedFrame` | The dot and the tags' frames together, dp. | `CYLImageTagGroupView.occupiedFrame` |
| `CYLImageTagGroupView.tags` | The tags (a copy); setting them rebuilds the tag views. | `CYLImageTagGroupView.tags` |
| `CYLImageTagGroupView.dataSource` | — | `CYLImageTagGroupView.dataSource` |
| `CYLImageTagGroupView.tagViews` | The tag views, in order. | `CYLImageTagGroupView.tagViews` |
| `CYLImageTagGroupView.tagLabelConfiguration` | Called for every default label, to style it. | `CYLImageTagGroupView.tagLabelConfiguration` |
| `CYLImageTagGroupView.reloadData` | `-reloadData`: rebuilds the tag views from the data source or from `tags`. | `CYLImageTagGroupView.reloadData()` |
| `CYLImageTagGroupView.showsRipple` | — | `CYLImageTagGroupView.showsRipple` |
| `CYLImageTagGroupView.rippleMaxRadius` | — | `CYLImageTagGroupView.rippleMaxRadius` |
| `CYLImageTagGroupView.rippleAlpha` | — | `CYLImageTagGroupView.rippleAlpha` |
| `CYLImageTagGroupView.rippleView` | — | `CYLImageTagGroupView.rippleView` |
| `CYLImageTagGroupView.linesProgress` | How much of each line is drawn, 0…1. | `CYLImageTagGroupView.linesProgress` |
| `CYLImageTagGroupView.tagAlpha` | The tags' opacity, 0…1. | `CYLImageTagGroupView.tagAlpha` |
| `CYLImageTagGroupView.animateValueForKey` | `-animateValueForKey:values:duration:completion:`: animates one of the `CYLImageTagGroupKey…` values through `values` (eased out); with Reduce Motion, or no duration, it jumps to t | `CYLImageTagGroupView.animate(_:values:duration:completion:)` (the key is the `AnimatableValue` case) |
| `CYLImageTagGroupView.isGroupHidden` | Whether the group is hidden by `hideAnimated`. | `isGroupHidden` (same name in the iOS core) |
| `CYLImageTagGroupView.groupHidden` | `groupHidden`. | `CYLImageTagGroupView.isGroupHidden` |
| `CYLImageTagGroupView.showAnimation` | — | `CYLImageTagGroupView.showAnimation` |
| `CYLImageTagGroupView.hideAnimation` | — | `CYLImageTagGroupView.hideAnimation` |
| `CYLImageTagGroupView.showAnimated` | `-showAnimated:completion:`: the dot bounces, the lines draw, then the tags fade in. | `CYLImageTagGroupView.show(animated:completion:)` |
| `CYLImageTagGroupView.hideAnimated` | `-hideAnimated:completion:`: the dot bounces, the tags fade and the lines retract, then the group hides. | `CYLImageTagGroupView.hide(animated:completion:)` |
| `CYLImageTagGroupView.delegate` | — | `CYLImageTagGroupView.delegate` |
| `CYLImageTagGroupView.draggable` | — | `CYLImageTagGroupView.isDraggable` |
| `CYLImageTagGroupView.isDraggable` | `isDraggable`. | `isDraggable` (same name in the iOS core) |
| `CYLImageTagGroupView.circleAccessibilityElement` | The dot as an accessibility element ("Tag group: …"), with the long press and move actions. | `CYLImageTagGroupView.circleAccessibilityElement` |
| `CYLImageTagGroupView.longPressAccessibilityActionName` | — | `CYLImageTagGroupView.longPressAccessibilityActionName` |
| `CYLImageTagGroupView.tagAccessibilityHint` | — | `CYLImageTagGroupView.tagAccessibilityHint` |
| `CYLImageTagGroupView.accessibilityMoveStep` | How far a move action moves the dot, in fractions of the view (0.05). | `CYLImageTagGroupView.accessibilityMoveStep` |
| `CYLImageTagGroupView.tagSpaceUsed` | `-tagSpaceUsed`: how far the tags reach from the dot on each side, dp. | `CYLImageTagGroupView.tagSpaceUsed()` |
| `CYLImageTagGroupView.originForTagOfSize` | `-originForTagOfSize:direction:`: the top-left corner of a tag of `size` in `direction`, dp. | `CYLImageTagGroupView.originForTag(of:direction:)` |
| `CYLImageTagGroupView.layoutGroup` | Lays the dot and the tags out now (`-layoutIfNeeded` on iOS); the picture view calls it to move groups apart. | `UIView.layoutIfNeeded()` on the group view |
| `CYLImageTagGroupView.frameOfTagView` | The frame of a tag view after layout, dp. | `UIView.frame` of the tag view (after `layoutIfNeeded()`) |
| `CYLImageTagGroupView.pointInside` | `-pointInside:withEvent:`: only the dot and the tags take touches (dp). | `CYLImageTagGroupView.point(inside:with:)` (only the dot and the tags take touches) |
| **class `CYLImageTagView`** | `CYLImageTagView`: a picture with tag groups (TagViewGroup's sample): groups from models, edit mode (drag the dots, tap a tag to turn it), show / hide all groups, groups moved apar | `CYLImageTagView` |
| `CYLImageTagView.imageView` | The picture, filling the view (center crop). | `CYLImageTagView.imageView` |
| `CYLImageTagView.image` | The picture (`imageView`'s drawable). | `CYLImageTagView.image` |
| `CYLImageTagView.tagGroups` | The groups (copies); setting them replaces every group. | `CYLImageTagView.tagGroups` |
| `CYLImageTagView.addTagGroup` | `-addTagGroup:`: adds a copy of the group and its view. | `CYLImageTagView.addTagGroup(_:)` |
| `CYLImageTagView.removeTagGroupAtIndex` | `-removeTagGroupAtIndex:`. | `CYLImageTagView.removeTagGroup(at:)` |
| `CYLImageTagView.removeAllTagGroups` | `-removeAllTagGroups`. | `CYLImageTagView.removeAllTagGroups()` |
| `CYLImageTagView.groupViews` | The group views, in order. | `CYLImageTagView.groupViews` |
| `CYLImageTagView.editing` | Edit mode: dots can be dragged and a tap turns a tag; no ripple. | `CYLImageTagView.isEditing` |
| `CYLImageTagView.isEditing` | `isEditing`. | `isEditing` (same name in the iOS core) |
| `CYLImageTagView.toggleTagGroupsAnimated` | `-toggleTagGroupsAnimated:`: shows hidden groups and hides shown ones. | `CYLImageTagView.toggleTagGroups(animated:)` |
| `CYLImageTagView.groupConfiguration` | Called for every new group view, to style it. | `CYLImageTagView.groupConfiguration` |
| `CYLImageTagView.imageTapHandler` | — | `CYLImageTagView.imageTapHandler` |
| `CYLImageTagView.circleTapHandler` | — | `CYLImageTagView.circleTapHandler` |
| `CYLImageTagView.tagTapHandler` | — | `CYLImageTagView.tagTapHandler` |
| `CYLImageTagView.longPressHandler` | — | `CYLImageTagView.longPressHandler` |
| `CYLImageTagView.dragHandler` | — | `CYLImageTagView.dragHandler` |
| `CYLImageTagView.imageAccessibilityHint` | — | `CYLImageTagView.imageAccessibilityHint` |
| `CYLImageTagView.longPressAccessibilityActionName` | — | `CYLImageTagView.longPressAccessibilityActionName` |
| `CYLMenuColorFromString` | `CYLMenuColorFromString`: "#RGB", "#RRGGBB", "#RRGGBBAA" (alpha last, as on iOS), or the name of a UIColor class property ("systemBlue", "systemBlueColor", "red"…); null when it is | `UIColor.cylMenuColor(from:)` |
| `CYLMenuColorLuminance` | The relative luminance (WCAG 2.x, 0 black ... | `CYLTintContrast.relativeLuminance(red:green:blue:)` (the WCAG relative luminance of an opaque color, the contrast rule of the default tint; iOS takes the components in 0...1, Android the color as an Int) |
| **enum `CYLMenuItemType`** | `CYLMenuItemType`: a tag, or the "+ New tag" item that asks for a name. | `CYLMenuItemType` |
| **interface `CYLMenuDataSource`** | `CYLMenuDataSource`: the sections and items of a tag list. | `CYLMenuDataSource` |
| `CYLMenuDataSource.numberOfSectionsInMenu` | — | `CYLMenuDataSource.numberOfSectionsInMenu()` |
| `CYLMenuDataSource.menuNumberOfItemsInSection` | — | `CYLMenuDataSource.menuNumberOfItems(inSection:)` |
| `CYLMenuDataSource.menuTitleForSection` | — | `CYLMenuDataSource.menuTitle(forSection:)` |
| `CYLMenuDataSource.menuTitleForItemAtIndexPath` | — | `CYLMenuDataSource.menuTitleForItem(at:)` |
| `CYLMenuDataSource.menuImageForItemAtIndexPath` | — | `CYLMenuDataSource.menuImageForItem(at:)` |
| `CYLMenuDataSource.menuSelectedImageForItemAtIndexPath` | — | `CYLMenuDataSource.menuSelectedImageForItem(at:)` |
| `CYLMenuDataSource.menuAnimationURLForItemAtIndexPath` | — | `CYLMenuDataSource.menuAnimationURLForItem(at:)` |
| `CYLMenuDataSource.menuBadgeValueForItemAtIndexPath` | The item's badge (CYLTabBarController's `CYLAnimatedItemView.badgeValue`): null (the default) none, "" a dot, otherwise the text, drawn by CYLBadge on the icon's trailing top corne | `CYLMenuDataSource.menuBadgeValueForItem(at:)` |
| `CYLMenuDataSource.menuBadgeAttributesForItemAtIndexPath` | The badge's style, the keys of CYLBadge's `CYLBadgeAttributeKey`; null is CYLBadge's own look. | `CYLMenuDataSource.menuBadgeAttributesForItem(at:)` |
| `CYLMenuDataSource.menuBadgeAccessibilityLabelForItemAtIndexPath` | What a screen reader says for the badge instead of CYLBadge's description of its value; null keeps that. | `CYLMenuDataSource.menuBadgeAccessibilityLabelForItem(at:)` |
| `CYLMenuDataSource.menuSubtitleForItemAtIndexPath` | The item's subtitle, shown in a callout with an arrow on a long press when the list's `longPressAction` includes `CYLTagLongPressActions.callout` (a longer description of a short t | `CYLMenuDataSource.menuSubtitleForItem(at:)` |
| `CYLMenuDataSource.menuAnimationRestingProgressForItemAtIndexPath` | — | `CYLMenuDataSource.menuAnimationRestingProgressForItem(at:)` |
| `CYLMenuDataSource.menuStyleForSection` | — | `CYLMenuDataSource.menuStyle(forSection:)` |
| `CYLMenuDataSource.menuStyleForItemAtIndexPath` | — | `CYLMenuDataSource.menuStyleForItem(at:)` |
| `CYLMenuDataSource.menuImageForSection` | — | `CYLMenuDataSource.menuImage(forSection:)` |
| `CYLMenuDataSource.menuAccessoryViewForSection` | — | `CYLMenuDataSource.menuAccessoryView(forSection:)` |
| `CYLMenuDataSource.menuItemIsEnabledAtIndexPath` | — | `CYLMenuDataSource.menuItemIsEnabled(at:)` |
| `CYLMenuDataSource.menuItemIsExclusiveAtIndexPath` | — | `CYLMenuDataSource.menuItemIsExclusive(at:)` |
| `CYLMenuDataSource.menuItemIsSelectableAtIndexPath` | — | `CYLMenuDataSource.menuItemIsSelectable(at:)` |
| `CYLMenuDataSource.menuItemTypeAtIndexPath` | — | `CYLMenuDataSource.menuItemType(at:)` |
| `CYLMenuDataSource.menuAccessibilityHintForItemAtIndexPath` | — | `CYLMenuDataSource.menuAccessibilityHintForItem(at:)` |
| `CYLMenuDataSource.menuShowsMoreButtonInSection` | — | `CYLMenuDataSource.menuShowsMoreButton(inSection:)` |
| `CYLMenuDataSource.menuAccessibilityLabelForMoreButtonInSection` | — | `CYLMenuDataSource.menuAccessibilityLabelForMoreButton(inSection:)` |
| `CYLMenuDataSource.menuItemIsDeletableAtIndexPath` | — | `CYLMenuDataSource.menuItemIsDeletable(at:)` |
| `CYLMenuDataSource.menuRemoveItemAtIndexPath` | — | `CYLMenuDataSource.menuRemoveItem(at:)` |
| `CYLMenuDataSource.menuMoveItemAtIndexPath` | Optional on iOS: a list may only reorder items when its data source moves them. | `CYLMenuDataSource.menuMoveItem(at:to:)` |
| `CYLMenuDataSource.supportsMovingItems` | Whether `menuMoveItemAtIndexPath` is implemented (`respondsToSelector:` on iOS). | `responds(to: #selector(CYLMenuDataSource.menuMoveItem(at:to:)))` (optional Objective-C method; `CYLTagListView` checks it) |
| `CYLMenuDataSource.decidesDeletableItems` | Whether `menuItemIsDeletableAtIndexPath` is implemented (`respondsToSelector:` on iOS). | respondsToSelector: of -menuItemIsDeletableAtIndexPath: (CYLTagListView's editing mode) |
| `CYLMenuDataSource.menuSectionAllowsEditing` | `menuSectionAllowsEditing:`: whether a section takes part in `CYLTagListView`'s editing mode (delete indicators, reordering); true by default. | `CYLMenuDataSource.menuSectionAllowsEditing(_:)` |
| `CYLMenuDataSource.menuCacheKeyForSection` | `menuCacheKeyForSection:`: the key `CYLTagListView` saves a section's titles under in its cache (`cachePolicy`), stable when sections come and go (e.g. | `CYLMenuDataSource.menuCacheKey(forSection:)` |
| `CYLMenuDataSource.menuIdentifierForItemAtIndexPath` | `menuIdentifierForItemAtIndexPath:`: the item's stable identifier (a database id), kept by `CYLTagListView`'s cache and sync so a reorder or a rename never loses what the item stan | `CYLMenuDataSource.menuIdentifierForItem(at:)` |
| `CYLMenuDataSource.menuRenameItemAtIndexPath` | `menuRenameItemAtIndexPath:toTitle:`: rename the item in your data. | `CYLMenuDataSource.menuRenameItem(at:to:)` |
| `CYLMenuDataSource.supportsRenamingItems` | Whether `menuRenameItemAtIndexPath` is implemented (`respondsToSelector:` on iOS). | respondsToSelector: of -menuRenameItemAtIndexPath:toTitle: (the rename indicator) |
| `CYLMenuDataSource.menuShowsClearButtonForSection` | `menuShowsClearButtonForSection:`: shows a clear button (the trash icon, `CYLMenuStyle.clearButtonImage`) at the trailing end of the section's header; a tap calls `menuDidTapClearB | `CYLMenuDataSource.menuShowsClearButton(forSection:)` |
| **interface `CYLMenuDelegate`** | `CYLMenuDelegate`: selection, new items, folding, height, the More button, deletion, long press, reordering and dragging of a tag list. | `CYLMenuDelegate` |
| `CYLMenuDelegate.menuShouldSelectItemAtIndexPath` | — | `CYLMenuDelegate.menu(_:shouldSelectItemAt:)` |
| `CYLMenuDelegate.menuDidSelectItemAtIndexPath` | — | `CYLMenuDelegate.menu(_:didSelectItemAt:)` |
| `CYLMenuDelegate.menuDidRequestNewItemWithName` | — | `CYLMenuDelegate.menu(_:didRequestNewItemWithName:at:)` |
| `CYLMenuDelegate.menuDidDeselectItemAtIndexPath` | — | `CYLMenuDelegate.menu(_:didDeselectItemAt:)` |
| `CYLMenuDelegate.menuDidChangeSelectedItems` | — | `CYLMenuDelegate.menu(_:didChangeSelectedItems:)` |
| `CYLMenuDelegate.menuDidChangeReordering` | `menuDidChangeReordering(_:reordering:)`: a drag (reordering) started (true) or ended (false: a drop or a cancelled touch), once per change, as the mini program's `reorderingchange | CYLMenuDelegate -menu:didChangeReordering: (Swift menu(_:didChangeReordering:)) |
| `CYLMenuDelegate.menuDidChangeSmearing` | `menuDidChangeSmearing(_:smearing:)`: a word picker smear (`allowsSmearSelection`) started (true) or ended (false), once per change, as the mini program's `smearingchange`. | CYLMenuDelegate -menu:didChangeSmearing: (Swift menu(_:didChangeSmearing:)) |
| `CYLMenuDelegate.menuDidConfirmSelectedItems` | — | `CYLMenuDelegate.menu(_:didConfirmSelectedItems:)` |
| `CYLMenuDelegate.menuDidChangeExpanded` | — | `CYLMenuDelegate.menu(_:didChangeExpanded:inSection:)` |
| `CYLMenuDelegate.menuDidChangeContentHeight` | — | `CYLMenuDelegate.menu(_:didChangeContentHeight:)` |
| `CYLMenuDelegate.menuDidTapMoreButtonInSection` | — | `CYLMenuDelegate.menu(_:didTapMoreButtonInSection:)` |
| `CYLMenuDelegate.menuDidDeleteItemAtIndexPath` | — | `CYLMenuDelegate.menu(_:didDeleteItemAt:)` |
| `CYLMenuDelegate.menuDidLongPressItemAtIndexPath` | — | `CYLMenuDelegate.menu(_:didLongPressItemAt:)` |
| `CYLMenuDelegate.menuDidMoveItemAtIndexPath` | — | `CYLMenuDelegate.menu(_:didMoveItemAt:to:)` |
| `CYLMenuDelegate.menuDidBeginDraggingSelectedItemAtIndexPath` | — | `CYLMenuDelegate.menu(_:didBeginDraggingSelectedItemAt:)` |
| `CYLMenuDelegate.menuDidChangeEditing` | `menu:didChangeEditing:`: `CYLTagListView` entered (true) or left (false) editing mode (`setEditing`). | `CYLMenuDelegate.menu(_:didChangeEditing:)` |
| `CYLMenuDelegate.menuDidFinishEditingWithTitles` | `menu:didFinishEditingWithTitles:`: `CYLTagListView`'s editing ended; the edited sections' titles by cache key (`cacheKeyForSection`), in their new order, already saved to its cach | `CYLMenuDelegate.menu(_:didFinishEditingWithTitles:)` |
| `CYLMenuDelegate.menuDidFinishEditingWithItems` | `menu:didFinishEditingWithItems:`: the same edited sections as items (stable identifier and title, `menuIdentifierForItemAtIndexPath`): upload these when your items have ids. | `CYLMenuDelegate.menu(_:didFinishEditingWithItems:)` |
| `CYLMenuDelegate.menuDidRenameItemAtIndexPath` | `menu:didRenameItemAtIndexPath:toTitle:`: the list renamed an item in editing mode, already saved to its cache. | `CYLMenuDelegate.menu(_:didRenameItemAt:to:)` |
| `CYLMenuDelegate.menuDidTapClearButtonInSection` | `menu:didTapClearButtonInSection:`: the section header's clear button was tapped: clear the section's data. | `CYLMenuDelegate.menu(_:didTapClearButtonInSection:)` |
| `CYLMenuDelegate.handlesLongPress` | Whether the long press is handled (`respondsToSelector:` of `menu:didLongPressItemAtIndexPath:`). | `responds(to: #selector(CYLMenuDelegate.menu(_:didLongPressItemAt:)))` (optional Objective-C method; `CYLTagListView` checks it) |
| **enum `CYLMenuFoldControlPosition`** | `CYLMenuFoldControlPosition`: where a section's fold control sits. | `CYLMenuFoldControlPosition` |
| `CYLMenuFoldControlPosition.NONE` | — | `CYLMenuFoldControlPositionNone` |
| `CYLMenuFoldControlPosition.FOOTER` | — | `CYLMenuFoldControlPositionFooter` |
| `CYLMenuFoldControlPosition.HEADER_TRAILING` | — | `CYLMenuFoldControlPositionHeaderTrailing` |
| `CYLMenuFoldControlPosition.HEADER_LEADING` | — | `CYLMenuFoldControlPositionHeaderLeading` |
| `CYLMenuFoldControlPosition.TAIL` | — | `CYLMenuFoldControlPositionTail` |
| **enum `CYLMenuFoldControlContent`** | `CYLMenuFoldControlContent`: what a fold control shows. | `CYLMenuFoldControlContent` |
| `CYLMenuFoldControlContent.CYLMenuFoldControlContentIconAndTitle` | — | `CYLMenuFoldControlContentIconAndTitle` |
| `CYLMenuFoldControlContent.CYLMenuFoldControlContentTitle` | — | `CYLMenuFoldControlContentTitle` |
| `CYLMenuFoldControlContent.CYLMenuFoldControlContentIcon` | — | `CYLMenuFoldControlContentIcon` |
| `CYLMenuFoldControlContent.CYLMenuFoldControlContentTitleAndIcon` | — | `CYLMenuFoldControlContentTitleAndIcon` |
| **class `CYLMenuFoldControl`** | `CYLMenuFoldControl`: the control that expands or collapses a folded section: its position, content, titles, image (a chevron by default, turned when expanded), color and font. | `CYLMenuFoldControl` |
| `CYLMenuFoldControl.position` | — | `CYLMenuFoldControl.position` |
| `CYLMenuFoldControl.content` | The chevron icon only, on every platform: the title ("More") is opt-in (`iconAndTitle`), as the header presets do. | `CYLMenuFoldControl.content` |
| `CYLMenuFoldControl.title` | null_resettable: "Expand" (localized) by default. | `CYLMenuFoldControl.title` |
| `CYLMenuFoldControl.collapseTitle` | null_resettable: "Collapse" (localized) by default. | `CYLMenuFoldControl.collapseTitle` |
| `CYLMenuFoldControl.image` | null_resettable: a chevron by default. | `CYLMenuFoldControl.image` |
| `CYLMenuFoldControl.usesDefaultImage` | Whether `image` is the default chevron. | `CYLMenuFoldControl.usesDefaultImage` |
| `CYLMenuFoldControl.color` | — | `CYLMenuFoldControl.color` |
| `CYLMenuFoldControl.font` | — | `CYLMenuFoldControl.font` |
| `CYLMenuFoldControl.rotatesImageWhenExpanded` | — | `CYLMenuFoldControl.rotatesImageWhenExpanded` |
| `CYLMenuFoldControl.showsImageWhenExpanded` | — | `CYLMenuFoldControl.showsImage(whenExpanded:)` |
| `CYLMenuFoldControl.showsTitleWhenExpanded` | — | `CYLMenuFoldControl.showsTitle(whenExpanded:)` |
| `CYLMenuFoldControl.titleWhenExpanded` | — | `CYLMenuFoldControl.title(whenExpanded:)` |
| `CYLMenuFoldControl.copy` | NSCopying. | `CYLMenuFoldControl.copy(with:)` |
| **class `CYLMenuIconDrawable`** | The core's default icons, drawn in code (SF Symbols on iOS): the fold chevron ("chevron.down"), the plus of the "+ New tag" item ("plus") and the More button ("ellipsis"). | the bundle images `cyl_fold_chevron`, `cyl_tag_plus`, `cyl_more` (`CYLMenuResources.image(named:)`, SF Symbol fallback); Android draws them |
| **enum `Kind`** | — | `CYLMenuIconDrawable.Kind` → the bundle images `cyl_fold_chevron` (CHEVRON_DOWN), `cyl_tag_plus` (PLUS), `cyl_more` (ELLIPSIS) |
| **object `CYLMenuResources`** | The core's localized strings and images: the same `<language>.lproj/CYLClassifyMenu.strings` tables as iOS (`CYLClassifyMenuResources.bundle`), packaged as Java resources under `CY | `CYLMenuResources` |
| `CYLMenuResources.imagesBundle` | `imagesBundle`: the core's image folder, `CYLClassifyMenuImages.bundle` (new images live there as files, e.g. | `CYLMenuResources.imagesBundle` |
| `CYLMenuResources.bundle` | `+bundle`: the resource folder's name in the library's Java resources. | `CYLMenuResources.bundle` |
| `CYLMenuResources.imageNamed` | `+imageNamed:`: a drawable of the bundle's images (`CYLClassifyMenuResources/<name>@3x.png`, `@2x` or 1x, copied from the iOS asset catalog), scaled like the iOS image (3x as xxhdp | `CYLMenuResources.image(named:)` |
| `CYLMenuResources.availableLanguages` | `+availableLanguages`, sorted. | `CYLMenuResources.availableLanguages` |
| `CYLMenuResources.preferredLanguage` | `preferredLanguage`: a language of `availableLanguages()` used instead of the system's; null for the system's. | `CYLMenuResources.preferredLanguage` |
| `CYLMenuResources.currentLanguage` | `+currentLanguage`: the preferred language when set, else the system language, else English. | `CYLMenuResources.currentLanguage` |
| `CYLMenuResources.localizedStringForKey` | `+localizedStringForKey:`. | `CYLMenuResources.localizedString(forKey:)` |
| `CYLMenuLocalizedStringForKey` | `CYLMenuLocalizedStringForKey` / the macro `CYLMenuLocalizedString(key, comment)`. | `CYLMenuLocalizedString(_:)` |
| `CYLMenuLocalizedString` | The macro `CYLMenuLocalizedString(key, comment)`: the comment only documents the key. | `CYLMenuLocalizedString` |
| `CYLMenuImage` | The macro `CYLMenuImage(name)`. | `CYLMenuResources.image(named:)` |
| **enum `CYLTagImagePlacement`** | `CYLTagImagePlacement`: the icon before or after the title, or above (`Top`, raw value 2) or below (`Bottom`, 3) it, both centered. | `CYLTagImagePlacement` |
| `CYLTagImagePlacement.CYLTagImagePlacementLeading` | — | `CYLTagImagePlacementLeading` |
| `CYLTagImagePlacement.CYLTagImagePlacementTrailing` | — | `CYLTagImagePlacement.trailing` |
| `CYLTagImagePlacement.CYLTagImagePlacementTop` | — | `CYLTagImagePlacement.top` |
| `CYLTagImagePlacement.CYLTagImagePlacementBottom` | — | `CYLTagImagePlacement.bottom` |
| `CYLTagImagePlacement.isVertical` | True for `Top` and `Bottom`: the icon and the title are stacked. | `imagePlacement == .top || imagePlacement == .bottom` (`CYLTagImagePlacement.cylIsVertical`, internal to the Swift core) |
| **enum `CYLTagContentAlignment`** | `CYLTagContentAlignment`: the icon and title centered in the tag, or at its leading edge. | `CYLTagContentAlignment` |
| **enum `CYLTagBackgroundStyle`** | `CYLTagBackgroundStyle`: a tag's flat color, or a Liquid Glass background where the device draws one (`CYLLiquidGlass.isActive()`). | `CYLTagBackgroundStyle` |
| **enum `CYLTagRowAlignment`** | `CYLTagRowAlignment`: where a row of tags sits in the list's width. | `CYLTagRowAlignment` |
| **enum `CYLSectionStyle`** | `CYLSectionStyle`: how a section's tags sit in the list: `insetGrouped` (the default) inside a rounded card (UITableView's inset grouped look), the header above it; `plain` on the  | `CYLSectionStyle` |
| **enum `CYLHeaderSeparatorStyle`** | `CYLHeaderSeparatorStyle`: the line at the bottom of a section header: `none` (the default) or a `line`. | `CYLHeaderSeparatorStyle` |
| **object `CYLSectionStyleMetrics`** | The named lengths of the section style, dp. | `CYLSectionStyleMetrics` |
| `CYLSectionStyleMetrics.CARD_CORNER_RADIUS` | The corner radius of a section card. | `CYLSectionStyleMetrics.cardCornerRadius` |
| `CYLSectionStyleMetrics.CARD_PADDING` | The padding between a section card and its tags. | `CYLSectionStyleMetrics.cardPadding` |
| `CYLSectionStyleMetrics.HEADER_BAND_PADDING` | The padding between a header band and its title, leading and trailing. | `CYLSectionStyleMetrics.headerBandPadding` |
| `CYLSectionStyleMetrics.SEPARATOR_THICKNESS` | The thickness of the header divider: one hairline. | `CYLSectionStyleMetrics.separatorThickness` |
| `CYLSectionStyleMetrics.HEADER_FONT_SIZE` | The default size of a section header title (the table header look; its weight is [CYLFont.WEIGHT_SEMIBOLD]). | TODO |
| **object `CYLSectionStyleColors`** | The colors of the section style, each following the color mode (as `CYLSystemColors`): a style whose color is null resolves to them; an app can also set one itself, for example [HE | `CYLSectionStyleColors` |
| `CYLSectionStyleColors.CARD` | The section card in light mode: white. | `CYLSectionStyleColors.card` (the light value of the dynamic color) |
| `CYLSectionStyleColors.CARD_DARK` | The section card in dark mode: #1C1C1E (the secondary system background). | `CYLSectionStyleColors.card` (the dark value of the dynamic color) |
| `CYLSectionStyleColors.HEADER_BAND` | The header band in light mode: #EFEFF4 (the TagCollectionView header). | `CYLSectionStyleColors.headerBand` (the light value of the dynamic color) |
| `CYLSectionStyleColors.HEADER_BAND_DARK` | The header band in dark mode: #2C2C2E. | `CYLSectionStyleColors.headerBand` (the dark value of the dynamic color) |
| `CYLSectionStyleColors.GROUPED_BACKGROUND` | The list background under `insetGrouped` in light mode: #F2F2F7. | `CYLSectionStyleColors.groupedBackground` (the light value of the dynamic color) |
| `CYLSectionStyleColors.GROUPED_BACKGROUND_DARK` | The list background under `insetGrouped` in dark mode: black. | `CYLSectionStyleColors.groupedBackground` (the dark value of the dynamic color) |
| `CYLSectionStyleColors.SEPARATOR` | The header divider in light mode: the system separator (#3C3C43 at 29 %). | `CYLSectionStyleColors.separator` (the light value of the dynamic color) |
| `CYLSectionStyleColors.SEPARATOR_DARK` | The header divider in dark mode: the system separator (#545458 at 60 %). | `CYLSectionStyleColors.separator` (the dark value of the dynamic color) |
| `CYLSectionStyleColors.card` | — | `CYLSectionStyleColors.card` |
| `CYLSectionStyleColors.headerBand` | — | `CYLSectionStyleColors.headerBand` |
| `CYLSectionStyleColors.groupedBackground` | — | `CYLSectionStyleColors.groupedBackground` |
| `CYLSectionStyleColors.separator` | — | `CYLSectionStyleColors.separator` |
| **enum `CYLTagDeleteIndicatorPlacement`** | `CYLTagDeleteIndicatorPlacement`: the delete indicator after or before the title. | `CYLTagDeleteIndicatorPlacement` |
| **enum `CYLTagBadgePlacement`** | `CYLTagBadgePlacement`: where a tag's badge (CYLBadge) sits. | TODO |
| **class `CYLMenuStyle`** | `CYLMenuStyle`: the look of a tag list: the tags in each state (`CYLTagAppearance`), the delete indicator, the touch ripple, titles, rows, icons, layout spacing, section headers, f | `CYLMenuStyle` |
| `CYLMenuStyle.normalAppearance` | — | `CYLMenuStyle.normalAppearance` |
| `CYLMenuStyle.selectedAppearance` | — | `CYLMenuStyle.selectedAppearance` |
| `CYLMenuStyle.disabledAppearance` | — | `CYLMenuStyle.disabledAppearance` |
| `CYLMenuStyle.highlightedBackgroundColor` | — | `CYLMenuStyle.highlightedBackgroundColor` |
| `CYLMenuStyle.deleteIndicatorTitle` | — | `CYLMenuStyle.deleteIndicatorTitle` |
| `CYLMenuStyle.deleteIndicatorColor` | — | `CYLMenuStyle.deleteIndicatorColor` |
| `CYLMenuStyle.deleteIndicatorFont` | — | `CYLMenuStyle.deleteIndicatorFont` |
| `CYLMenuStyle.deleteIndicatorLineWidth` | — | `CYLMenuStyle.deleteIndicatorLineWidth` |
| `CYLMenuStyle.deleteIndicatorWidth` | — | `CYLMenuStyle.deleteIndicatorWidth` |
| `CYLMenuStyle.deleteIndicatorPadding` | — | `CYLMenuStyle.deleteIndicatorPadding` |
| `CYLMenuStyle.editingIndicatorSpacing` | `editingIndicatorSpacing`: the space between the two editing icons of a renamable tag in `CYLTagListView`'s editing mode (the edit icon and the delete icon, `CYLTagButton.editingIn | `CYLMenuStyle.editingIndicatorSpacing` |
| `CYLMenuStyle.editingIndicatorInsets` | `editingIndicatorInsets`: the margins around the two editing icons as a whole: left from the title, right to the tag's padding, top and bottom within the tag, dp. | `CYLMenuStyle.editingIndicatorInsets` |
| `CYLMenuStyle.clearButtonImage` | `clearButtonImage`: the image of a section header's clear button; null: the core's trash icon ("cyl_trash"). | `CYLMenuStyle.clearButtonImage` |
| `CYLMenuStyle.clearButtonColor` | `clearButtonColor`: the color of the clear button; null: `headerTextColor`. | `CYLMenuStyle.clearButtonColor` |
| `CYLMenuStyle.deleteIndicatorPlacement` | — | `CYLMenuStyle.deleteIndicatorPlacement` |
| `CYLMenuStyle.badgePlacement` | `badgePlacement`: where the tags' badges sit, on the icon's or title's trailing top corner (the default) or inside the tag after the title ([CYLTagBadgePlacement]). | TODO |
| `CYLMenuStyle.rippleColor` | — | `CYLMenuStyle.rippleColor` |
| `CYLMenuStyle.rippleAlpha` | — | `CYLMenuStyle.rippleAlpha` |
| `CYLMenuStyle.rippleDuration` | Seconds, as `NSTimeInterval`. | `CYLMenuStyle.rippleDuration` |
| `CYLMenuStyle.maximumTitleLength` | — | `CYLMenuStyle.maximumTitleLength` |
| `CYLMenuStyle.reversesTitleCharacters` | — | `CYLMenuStyle.reversesTitleCharacters` |
| `CYLMenuStyle.rowAlignment` | — | `CYLMenuStyle.rowAlignment` |
| `CYLMenuStyle.headerIndicatorColor` | — | `CYLMenuStyle.headerIndicatorColor` |
| `CYLMenuStyle.headerIndicatorSize` | — | `CYLMenuStyle.headerIndicatorSize` |
| `CYLMenuStyle.imageCornerRadius` | — | `CYLMenuStyle.imageCornerRadius` |
| `CYLMenuStyle.imageTitleSpacing` | — | `CYLMenuStyle.imageTitleSpacing` |
| `CYLMenuStyle.imageSize` | — | `CYLMenuStyle.imageSize` |
| `CYLMenuStyle.imageInsets` | — | `CYLMenuStyle.imageInsets` |
| `CYLMenuStyle.titlePositionAdjustment` | — | `CYLMenuStyle.titlePositionAdjustment` |
| `CYLMenuStyle.imagePositionAdjustment` | — | `CYLMenuStyle.imagePositionAdjustment` |
| `CYLMenuStyle.imagePlacement` | — | `CYLMenuStyle.imagePlacement` |
| `CYLMenuStyle.layoutCentered` | — | `CYLMenuStyle.layoutCentered` |
| `CYLMenuStyle.contentAlignment` | — | `CYLMenuStyle.contentAlignment` |
| `CYLMenuStyle.backgroundStyle` | The tag background: flat (the default) is the solid color of each state's appearance; Liquid Glass draws a glass background behind the content, tinted with the state's `backgroundC | `CYLMenuStyle.backgroundStyle` |
| `CYLMenuStyle.resolvedBackgroundStyle` | The background style a tag really draws: `backgroundStyle`, or flat when `CYLLiquidGlass.isActive()` (`CYLAnimatedItemView.isLiquidGlassActive()`, the rule of CYLTabBarController:  | `CYLMenuStyle.resolvedBackgroundStyle` |
| `CYLMenuStyle.minimumTagSize` | The smallest size of a tag, dp: a tag narrower or shorter than it grows to it, its content staying where `contentAlignment` puts it. | `CYLMenuStyle.minimumTagSize` |
| `CYLMenuStyle.animationSize` | — | `CYLMenuStyle.animationSize` |
| `CYLMenuStyle.animationSpeed` | — | `CYLMenuStyle.animationSpeed` |
| `CYLMenuStyle.adjustsFontForContentSizeCategory` | — | `CYLMenuStyle.adjustsFontForContentSizeCategory` |
| `CYLMenuStyle.maximumFontScale` | The largest system font scale this style's texts follow when `adjustsFontForContentSizeCategory`: the text grows with the system font size up to this factor. | `maximumFontScale` (same name in the iOS core) |
| `CYLMenuStyle.itemHeight` | — | `CYLMenuStyle.itemHeight` |
| `CYLMenuStyle.titleMaxLines` | The most lines a title may take: a title too wide for its tag wraps onto more lines, up to this number, and the tag grows taller; beyond it the title is truncated. | `CYLMenuStyle.titleMaxLines` |
| `CYLMenuStyle.numberOfItemsPerRow` | — | `CYLMenuStyle.numberOfItemsPerRow` |
| `CYLMenuStyle.interitemSpacing` | — | `CYLMenuStyle.interitemSpacing` |
| `CYLMenuStyle.lineSpacing` | — | `CYLMenuStyle.lineSpacing` |
| `CYLMenuStyle.sectionInsets` | — | `CYLMenuStyle.sectionInsets` |
| `CYLMenuStyle.backgroundColor` | The list's background color. | `CYLMenuStyle.backgroundColor` |
| `CYLMenuStyle.sectionStyle` | `insetGrouped` (the default): the section's tags inside a rounded card; `plain` opts out (the tags on the list's background). | `CYLMenuStyle.sectionStyle` |
| `CYLMenuStyle.sectionBackgroundColor` | The card's color; null resolves to the system card color ([resolvedSectionBackgroundColor]). | `CYLMenuStyle.sectionBackgroundColor` |
| `CYLMenuStyle.sectionBackgroundStyle` | The card's background: flat (the default) is the solid [sectionBackgroundColor]; Liquid Glass draws the library's glass behind the tags with the card's corners, tinted with [sectio | `CYLMenuStyle.sectionBackgroundStyle` |
| `CYLMenuStyle.resolvedSectionBackgroundStyle` | The card background really drawn: [sectionBackgroundStyle], or flat when `CYLLiquidGlass.isActive()` is false. | `CYLMenuStyle.resolvedSectionBackgroundStyle` |
| `CYLMenuStyle.sectionCornerRadius` | — | `CYLMenuStyle.sectionCornerRadius` |
| `CYLMenuStyle.sectionContentInsets` | The padding inside the card around the tags (`insetGrouped`), dp. | `CYLMenuStyle.sectionContentInsets` |
| `CYLMenuStyle.sectionBoardInset` | How far the board (the card, the header band and the divider) extends beyond the tag column on the leading and trailing sides, one value for both, dp. | `CYLMenuStyle.sectionBoardInset` |
| `CYLMenuStyle.headerBackgroundColor` | The header band's color; null: no band (today's look). | `CYLMenuStyle.headerBackgroundColor` |
| `CYLMenuStyle.headerCornerRadius` | — | `CYLMenuStyle.headerCornerRadius` |
| `CYLMenuStyle.headerContentInsets` | A plain header's title and fold control inset from the band's edges (left and right), dp. | `CYLMenuStyle.headerContentInsets` |
| `CYLMenuStyle.headerSeparatorStyle` | — | `CYLMenuStyle.headerSeparatorStyle` |
| `CYLMenuStyle.headerSeparatorColor` | The divider's color; null resolves to the system separator color ([resolvedHeaderSeparatorColor]). | `CYLMenuStyle.headerSeparatorColor` |
| `CYLMenuStyle.headerSeparatorThickness` | — | `CYLMenuStyle.headerSeparatorThickness` |
| `CYLMenuStyle.headerSeparatorInsets` | The divider's leading (left) and trailing (right) inset from the column's edges, dp; null (the default) is 0 and 0: the divider has the same left and right edges as the card and th | `CYLMenuStyle.headerSeparatorInsets` |
| `CYLMenuStyle.isInsetGrouped` | True when the section style draws the cards. | `CYLMenuStyle.isInsetGrouped` |
| `CYLMenuStyle.resolvedBackgroundColor` | The list background in use: [backgroundColor] when the app set it (even transparent); else the grouped background under `insetGrouped`, else the system background (white in light m | `CYLMenuStyle.resolvedBackgroundColor` |
| `CYLMenuStyle.resolvedSectionBackgroundColor` | The card's color in use. | `CYLMenuStyle.resolvedSectionBackgroundColor` |
| `CYLMenuStyle.resolvedHeaderSeparatorColor` | The divider's color in use. | `CYLMenuStyle.resolvedHeaderSeparatorColor` |
| `CYLMenuStyle.headerHeight` | The fixed header height, dp (default 36). | `CYLMenuStyle.headerHeight` |
| `CYLMenuStyle.isHeaderHeightSet` | Whether the app set [headerHeight] (the default 36 does not count). | TODO |
| `CYLMenuStyle.headerMaxLines` | The most lines a section header's title may take: a title too wide for the room beside the fold control wraps onto more lines, up to this number, and the header grows taller than [ | `CYLMenuStyle.headerMaxLines` |
| `CYLMenuStyle.headerFont` | The section header title: 17 dp semibold ([CYLSectionStyleMetrics.HEADER_FONT_SIZE], weight 600), the table header look. | `CYLMenuStyle.headerFont` |
| `CYLMenuStyle.headerTextColor` | null (the default): [tintColor], else its default by the background luminance ([resolvedHeaderTextColor]). | `CYLMenuStyle.headerTextColor` |
| `CYLMenuStyle.headerHorizontalInset` | — | `CYLMenuStyle.headerHorizontalInset` |
| `CYLMenuStyle.foldControlColor` | null (the default): the tint (see [headerTextColor]); a control's own color wins. | `CYLMenuStyle.foldControlColor` |
| `CYLMenuStyle.expandTitle` | — | `CYLMenuStyle.expandTitle` |
| `CYLMenuStyle.foldChevronImage` | — | `CYLMenuStyle.foldChevronImage` |
| `CYLMenuStyle.collapseTitle` | — | `CYLMenuStyle.collapseTitle` |
| `CYLMenuStyle.moreButtonImage` | — | `CYLMenuStyle.moreButtonImage` |
| `CYLMenuStyle.moreButtonColor` | null (the default): the tint (see [headerTextColor]). | `CYLMenuStyle.moreButtonColor` |
| `CYLMenuStyle.tintColor` | The one color of every built-in view that is not a tag (header title, section icon, fold / More / clear controls); null (the default): black or white by the luminance of the backgr | `CYLMenuStyle.tintColor` |
| `CYLMenuStyle.resolvedTintColor` | The tint as drawn: [tintColor], else the default against what is behind the view: the band color when `onBand` (a header with a band) and a band is set, else the list's own backgro | `CYLMenuStyle.resolvedTintColor(onHeaderBand:)` |
| `CYLMenuStyle.resolvedHeaderTextColor` | The header title color in use: [headerTextColor], else the tint. | `CYLMenuStyle.resolvedHeaderTextColor` |
| `CYLMenuStyle.resolvedFoldControlColor` | The fold controls' color in use: [foldControlColor], else the tint (a control's own color still wins). | `CYLMenuStyle.resolvedFoldControlColor(inHeader:)` |
| `CYLMenuStyle.resolvedMoreButtonColor` | The More button's color in use: [moreButtonColor], else the tint. | `CYLMenuStyle.resolvedMoreButtonColor` |
| `CYLMenuStyle.resolvedClearButtonColor` | The clear button's color in use: [clearButtonColor], else the header title's. | `CYLMenuStyle.resolvedClearButtonColor` |
| `CYLMenuStyle.tagContentInsets` | The content insets of every state; reads the normal state's. | `CYLMenuStyle.tagContentInsets` |
| `CYLMenuStyle.appearanceForState` | `-appearanceForState:`: disabled wins over selected, which wins over normal. | `CYLMenuStyle.appearance(for:)` |
| `CYLMenuStyle.displayedTitleForTitle` | `-displayedTitleForTitle:`: at most `maximumTitleLength` characters (whole grapheme clusters) then "...", and reversed character by character when `reversesTitleCharacters`. | `CYLMenuStyle.displayedTitle(forTitle:)` |
| `CYLMenuStyle.setTitleTextAttributes` | `-setTitleTextAttributes:forState:`: the font and text color of `state` (null resets them). | `CYLMenuStyle.setTitleTextAttributes(_:for:)` |
| `CYLMenuStyle.titleTextAttributesForState` | `-titleTextAttributesForState:`: the font and text color of `state`. | `CYLMenuStyle.titleTextAttributes(for:)` |
| `CYLMenuStyle.setIconColor` | `-setIconColor:forState:`. | `CYLMenuStyle.setIconColor(_:for:)` |
| `CYLMenuStyle.iconColorForState` | `-iconColorForState:`: the icon color, else the text color. | `CYLMenuStyle.iconColor(for:)` |
| `CYLMenuStyle.titleFontForState` | `-titleFontForState:traitCollection:`; the trait collection is the font scale and Bold Text. | `CYLMenuStyle.titleFont(for:traitCollection:)` |
| `CYLMenuStyle.deleteIndicatorFontForState` | `-deleteIndicatorFontForState:traitCollection:`: `deleteIndicatorFont`, else the title font. | `CYLMenuStyle.deleteIndicatorFont(for:traitCollection:)` |
| `CYLMenuStyle.headerFontForTraitCollection` | `-headerFontForTraitCollection:`. | `CYLMenuStyle.headerFont(for:)` |
| `CYLMenuStyle.copy` | NSCopying. | `CYLMenuStyle.copy(with:)` |
| **object `CYLHeaderTitleMaxLines`** | The line limits of a section header's title ([CYLMenuStyle.headerMaxLines]): named values, never a literal at a call site. | `CYLHeaderTitleMaxLines` |
| `CYLHeaderTitleMaxLines.SINGLE` | One line: a title too wide for its header is truncated and the header keeps its fixed height. | TODO |
| `CYLHeaderTitleMaxLines.UNLIMITED` | No limit, the default: a title wraps onto as many lines as it needs and the header grows with it. | TODO |
| **object `CYLTagTitleMaxLines`** | The line limits of a tag's title ([CYLMenuStyle.titleMaxLines]): named values, never a literal at a call site. | `CYLTagTitleMaxLines` |
| `CYLTagTitleMaxLines.SINGLE` | One line, the default: a title too wide for its tag is truncated. | `CYLTagTitleMaxLines.single` |
| `CYLTagTitleMaxLines.UNLIMITED` | No limit: a title wraps onto as many lines as it needs (the MAX of the line counts). | `CYLTagTitleMaxLines.unlimited` |
| **class `CYLFilterParamsTool`** | `CYLFilterParamsTool`: the state of the multiple filter: the titles per section (`dataSources`) and a selected flag per item (`filterParamsArray`, the first item of each section se | `CYLFilterParamsTool` |
| `CYLFilterParamsTool.dataSources` | The titles, one list per section. | `CYLFilterParamsTool.dataSources` |
| `CYLFilterParamsTool.filterParamsArray` | One selected flag per item; made from `dataSources` (first item selected) on first use. | `CYLMultipleFilterController.selectedIndexPaths()` / `setSelectedIndexPaths(_:)` (index paths instead of flags) |
| `CYLFilterParamsTool.filterParamsDictionary` | The settings and the modified flag. | `CYLFilterParamsTool.filterParamsDictionary` |
| `CYLFilterParamsTool.filterParamsContentDictionary` | Free-form content of the filter ("skilled" by default, as on iOS). | `CYLFilterParamsTool.filterParamsContentDictionary` |
| `CYLFilterParamsTool.filename` | Where the settings are saved: `kMultipleFilterSetting` in the app's files folder (the documents folder on iOS), once `filesDir` is known; set it to choose another file. | `CYLFilterParamsTool.filename` |
| `CYLFilterParamsTool.filesDir` | The folder `filename` defaults to (an app sets `context.filesDir`). | N/A on iOS: `CYLFilterParamsTool` was removed in the Swift migration (`70dcc816`); `CYLMultipleFilterController` keeps its state (`selectedIndexPaths()` / `setSelectedIndexPaths(_:)`) |
| **class `CYLFilterCollectionCell`** | `CYLFilterCollectionCell`: an item of the multiple filter: a tag (`CYLIndexPathButton`, a `CYLTagButton` in `CYLMenuStyle.filterTag()`: the slide backgrounds, a green title that tu | `CYLFilterCollectionCell` |
| `CYLFilterCollectionCell.titleButton` | — | `CYLFilterCollectionCell.titleButton` |
| **class `CYLMultipleFilterHeaderView`** | `CYLMultipleFilterHeaderView`: a section header of the multiple filter: the section's title (`titleButton`, a `CYLTagButton`, half-transparent black, 50 dp in), with an optional ic | `CYLMultipleFilterHeaderView` |
| `CYLMultipleFilterHeaderView.titleButton` | The section's title, and its icon (`image`, or `animationURL`) when it has one: a `CYLTagButton` in a section-title style, read by TalkBack as a heading labeled with the title. | `CYLMultipleFilterHeaderView.titleButton` |
| `CYLMultipleFilterHeaderView.imageView` | The icon of `titleButton` (its `imageView`); set it with `titleButton.image`. | `titleButton.imageView` (`CYLTagButton.imageView`) |
| `CYLMultipleFilterHeaderView.titleLabel` | The label of `titleButton` (its `titleLabel`); set the text with `titleButton.title`. | `titleButton.titleLabel` (`CYLTagButton.titleLabel`) |
| **interface `CYLFilterControllerDelegate`** | `CYLFilterControllerDelegate`: the filter panel closed after Apply or Reset. | `CYLFilterControllerDelegate` |
| `CYLFilterControllerDelegate.filterControllerDidComplete` | `-filterControllerDidComplete:`. | `CYLFilterControllerDelegate.filterControllerDidComplete(_:)` |
| **class `CYLFilterBaseController`** | `CYLFilterBaseController`: a panel that slides in from the leading edge over a dimmed screen, on a blurred capture of the screen, with Reset and Apply buttons at the bottom; tappin | `CYLFilterBaseController` |
| `CYLFilterBaseController.collectionView` | The panel's scrolling content (the collection view on iOS). | `CYLFilterBaseController.collectionView` |
| `CYLFilterBaseController.contentView` | The dimmed area beside the panel. | `CYLFilterBaseController.contentView` |
| `CYLFilterBaseController.restoreButton` | — | `CYLFilterBaseController.restoreButton` |
| `CYLFilterBaseController.okButton` | — | `CYLFilterBaseController.okButton` |
| `CYLFilterBaseController.dataSource` | Free-form data of a subclass. | `dataSource` (same name in the iOS core) |
| `CYLFilterBaseController.settingArray` | Free-form settings of a subclass. | `CYLFilterBaseController.settingArray` |
| `CYLFilterBaseController.delegate` | — | `CYLFilterBaseController.delegate` |
| `CYLFilterBaseController.showInView` | `-showInView:`: captures and blurs `view` as the panel's background, adds the panel over it and slides it in. | `CYLFilterBaseController.show(in:)` |
| `CYLFilterBaseController.hide` | Closes the panel without applying (a tap on the dimmed area). | `hide` (same name in the iOS core) |
| `CYLFilterBaseController.itemButtonClicked` | `-itemButtonClicked:`: a subclass's item was tapped (nothing in the base class). | `itemButtonClicked` (same name in the iOS core) |
| `CYLFilterBaseController.confirmButtonClicked` | `-confirmButtonClicked:`: closes the panel, then tells the delegate. | `CYLFilterBaseController.confirmButtonClicked(_:)` |
| `CYLFilterBaseController.restoreButtonClicked` | `-restoreButtonClicked:`: closes like Apply (a subclass resets first). | `CYLFilterBaseController.restoreButtonClicked(_:)` |
| `CYLFilterBaseController.isShowing` | Whether the panel is on screen. | `CYLFilterBaseController.isShowing` |
| **class `CYLMultipleFilterController`** | `CYLMultipleFilterController`: the multiple-choice filter: sections of items from a `CYLMenuDataSource`, one or more selected per section, an exclusive item ("All") selected alone; | `CYLMultipleFilterController` |
| `CYLMultipleFilterController.menuDataSource` | — | `CYLMultipleFilterController.menuDataSource` |
| `CYLMultipleFilterController.menuDelegate` | — | `CYLMultipleFilterController.menuDelegate` |
| `CYLMultipleFilterController.refreshFilterParams` | `-refreshFilterParams`: shows the current selection again. | `CYLMultipleFilterController.refreshFilterParams()` |
| `CYLMultipleFilterController.reloadMenuData` | `-reloadMenuData`: reads the data source again; each section selects its first exclusive item. | `CYLMultipleFilterController.reloadMenuData()` |
| `CYLMultipleFilterController.selectedIndexPaths` | `-selectedIndexPaths`. | `CYLMultipleFilterController.selectedIndexPaths()` |
| `CYLMultipleFilterController.setSelectedIndexPaths` | `-setSelectedIndexPaths:`: throws for an invalid item, or an exclusive item selected with another in its section. | `CYLMultipleFilterController.setSelectedIndexPaths(_:)` |
| `CYLMultipleFilterController.selectItemAtIndexPath` | Selects or deselects an item as a tap does (the collection view's `didSelectItemAtIndexPath:`). | `CYLMultipleFilterController.collectionView(_:didSelectItemAt:)` (a tap) |
| `CYLScaledSystemFont` | `CYLScaledSystemFont`: the system font of `pointSize` scaled by `fontScale` (the system font scale, 1 by default), at most `CYLMaximumFontScale` times. | `CYLTagMetrics.scaledSystemFont(ofSize:traitCollection:)` |
| `CYLTagHeightForFont` | `CYLTagHeightForFont`: at least `minimumHeight`, else the font's line height plus 10. | `CYLTagMetrics.tagHeight(for:minimumHeight:)` |
| `CYLTagTitleFontForTraitCollection` | `CYLTagTitleFontForTraitCollection`: the scaled title font. | `CYLTagMetrics.titleFont(for:)` |
| **class `CYLTag`** | `CYLTag`: one tag of a `CYLTagDataSource`: its title, identifier, icons, badge, state, and the look it changes over the list's style (android-tagview's `Tag`). | `CYLTag` |
| `CYLTag.title` | The title; null becomes "". | `CYLTag.title` |
| `CYLTag.subtitle` | A longer description, shown in a callout on a long press (`CYLTagLongPressActions.callout`). | `CYLTag.subtitle` |
| `CYLTag.image` | — | `CYLTag.image` |
| `CYLTag.selectedImage` | — | `CYLTag.selectedImage` |
| `CYLTag.animationURL` | — | `CYLTag.animationURL` |
| `CYLTag.isEnabled` | — | `CYLTag.isEnabled` |
| `CYLTag.isDeletable` | — | `CYLTag.isDeletable` |
| `CYLTag.badgeValue` | The badge on the tag's icon: null (the default) none, "" a dot, otherwise the text; as `menuBadgeValueForItemAtIndexPath`. | `CYLTag.badgeValue` |
| `CYLTag.badgeAttributes` | The badge's style, the keys of `CYLBadgeAttributeKey`; as `menuBadgeAttributesForItemAtIndexPath`. | `CYLTag.badgeAttributes` |
| `CYLTag.badgeText` | — | `CYLTag.badgeText` |
| `CYLTag.badgeColor` | — | `CYLTag.badgeColor` |
| `CYLTag.badgeAccessibilityLabel` | — | `CYLTag.badgeAccessibilityLabel` |
| `CYLTag.userInfo` | — | `CYLTag.userInfo` |
| `CYLTag.style` | — | `CYLTag.style` |
| `CYLTag.textColor` | — | `CYLTag.textColor` |
| `CYLTag.font` | — | `CYLTag.font` |
| `CYLTag.textSize` | — | `CYLTag.textSize` |
| `CYLTag.highlightedBackgroundColor` | — | `CYLTag.highlightedBackgroundColor` |
| `CYLTag.selectedBackgroundColor` | — | `CYLTag.selectedBackgroundColor` |
| `CYLTag.backgroundImage` | — | `CYLTag.backgroundImage` |
| `CYLTag.cornerRadius` | — | `CYLTag.cornerRadius` |
| `CYLTag.borderWidth` | — | `CYLTag.borderWidth` |
| `CYLTag.borderColor` | — | `CYLTag.borderColor` |
| `CYLTag.deleteIndicatorTitle` | — | `CYLTag.deleteIndicatorTitle` |
| `CYLTag.deleteIndicatorColor` | — | `CYLTag.deleteIndicatorColor` |
| `CYLTag.deleteIndicatorSize` | — | `CYLTag.deleteIndicatorSize` |
| `CYLTag.colors` | The four colors of the tag; setting it sets them. | `CYLTag.colors` |
| `CYLTag.resetColors` | Resets `colors` (null_resettable): all four colors to the list's. | `CYLTag.resetColors()` |
| `CYLTag.hasCustomStyle` | Whether the tag changes anything of the list's style. | `CYLTag.hasCustomStyle` |
| `CYLTag.styleWithBaseStyle` | `-styleWithBaseStyle:`: the tag's style over `baseStyle` (its own `style` when set). | `CYLTag.style(basedOn:)` |
| `CYLTag.copy` | NSCopying. | `CYLTag.copy()` |
| **class `CYLOriginalImageDrawable`** | `-[UIImage imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]` for tags: `drawable` drawn in its own colors. | `UIImage.withRenderingMode(.alwaysOriginal)` |
| `cyl_imageWithRenderingModeAlwaysOriginal` | `imageWithRenderingMode(.alwaysOriginal)`: this drawable, drawn in its own colors by tags (see `CYLOriginalImageDrawable`). | `UIImage.withRenderingMode(.alwaysOriginal)` (`-imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal`) |
| **class `CYLTagDataSource`** | `CYLTagDataSource`: a one-section `CYLMenuDataSource` of `CYLTag`s, with a section title and the list's base style; each tag's style is computed once and cached until it or the bas | `CYLTagDataSource` |
| `CYLTagDataSource.tags` | The tags, a copy; setting it replaces them and clears the cached styles. | `CYLTagDataSource.tags` |
| `CYLTagDataSource.sectionTitle` | — | `CYLTagDataSource.sectionTitle` |
| `CYLTagDataSource.baseStyle` | The list's style the tags change; the default style when null (null_resettable). | `CYLTagDataSource.baseStyle` |
| `CYLTagDataSource.addTag` | — | `CYLTagDataSource.addTag(_:)` |
| `CYLTagDataSource.addTags` | — | `CYLTagDataSource.addTags(_:)` |
| `CYLTagDataSource.insertTag` | — | `CYLTagDataSource.insertTag(_:at:)` |
| `CYLTagDataSource.removeTagAtIndex` | — | `CYLTagDataSource.removeTag(at:)` |
| `CYLTagDataSource.removeAllTags` | — | `CYLTagDataSource.removeAllTags()` |
| `CYLTagDataSource.moveTagAtIndex` | — | `CYLTagDataSource.moveTag(at:to:)` |
| `CYLTagDataSource.invalidateStyles` | — | `CYLTagDataSource.invalidateStyles()` |
| **class `CYLTagAppearance`** | `CYLTagAppearance`: the box and text of a tag in one state (normal, selected, disabled). | `CYLTagAppearance` |
| `CYLTagAppearance.backgroundColor` | null_resettable: white by default. | `CYLTagAppearance.backgroundColor` |
| `CYLTagAppearance.textColor` | null_resettable: dark gray (white 0.25) by default. | `CYLTagAppearance.textColor` |
| `CYLTagAppearance.resolvedBackgroundColor` | The background in use: [backgroundColor] when set, else white, or the secondary system background in night mode (iOS: the dynamic default). | `resolvedBackgroundColor` (same name in the iOS core) |
| `CYLTagAppearance.explicitBackgroundColor` | The background the app (or a style) set for this state, null while it was never set: the built-in default (white, or the secondary system background in night mode) does not count. | `CYLTagAppearance.explicitBackgroundColor` |
| `CYLTagAppearance.explicitTextColor` | The text color the app (or a style) set for this state, null while it was never set: the built-in default (dark gray, or the list's primary tint in night mode) does not count. | `CYLTagAppearance.explicitTextColor` |
| `CYLTagAppearance.resolvedTextColor` | The title color in use: [textColor] when set, else dark gray, or the list's primary tint in night mode. | N/A on iOS: `CYLTagAppearance.textColor` is a dynamic `UIColor` (`defaultTextColor`) that UIKit resolves with the view's traits; Android has no dynamic colors, so it resolves the night-mode default from a `Context` |
| `CYLTagAppearance.font` | null_resettable: the 14 sp system font by default. | `CYLTagAppearance.font` |
| `CYLTagAppearance.iconColor` | — | `CYLTagAppearance.iconColor` |
| `CYLTagAppearance.cornerRadius` | — | `CYLTagAppearance.cornerRadius` |
| `CYLTagAppearance.borderColor` | The border color in use: the built-in default of the style until one is set (setter, configuration key, preset). | `CYLTagAppearance.borderColor` |
| `CYLTagAppearance.borderWidth` | The border width in use (dp): the built-in default of the style until one is set. | `CYLTagAppearance.borderWidth` |
| `CYLTagAppearance.hasExplicitBorder` | Whether the app (a setter, a configuration key or a preset) set the border COLOR of this state (a width alone draws no border under glass, as on HarmonyOS and the mini program; the | TODO |
| `CYLTagAppearance.isBorderColorSet` | Whether the border COLOR was set by the app, a configuration or a preset (not the style's built-in default); as iOS `isBorderColorSet`. | `CYLTagAppearance.isBorderColorSet` |
| `CYLTagAppearance.isBorderWidthSet` | Whether the border WIDTH was set by the app, a configuration or a preset (not the style's built-in default); as iOS `isBorderWidthSet`. | `CYLTagAppearance.isBorderWidthSet` |
| `CYLTagAppearance.glassBorderColor` | The border drawn under Liquid Glass: the EXPLICIT color decides. | `CYLTagAppearance.glassBorderColor` |
| `CYLTagAppearance.glassBorderWidth` | The width (dp) of [glassBorderColor]: the effective width while there is a glass border color, else 0. | `CYLTagAppearance.glassBorderWidth` |
| `CYLTagAppearance.isBackgroundColorSet` | Whether the background color was set (and not reset); as iOS `isBackgroundColorSet`. | `CYLTagAppearance.isBackgroundColorSet` |
| `CYLTagAppearance.isTextColorSet` | Whether the text color was set (and not reset); as iOS `isTextColorSet`. | `CYLTagAppearance.isTextColorSet` |
| `CYLTagAppearance.isIconColorSet` | Whether the icon color was set (and not reset); as iOS `isIconColorSet`. | `CYLTagAppearance.isIconColorSet` |
| `CYLTagAppearance.margin` | The larger of the left and right content insets; setting it sets both. | `CYLTagAppearance.margin` |
| `CYLTagAppearance.contentInsets` | — | `CYLTagAppearance.contentInsets` |
| `CYLTagAppearance.backgroundImage` | — | `CYLTagAppearance.backgroundImage` |
| `CYLTagAppearance.reset` | Resets the colors and font to null (the defaults) and the lengths to their defaults. | `CYLTagAppearance.reset()` |
| `CYLTagAppearance.resetBackgroundColor` | Resets the background color to its default (null_resettable). | `CYLTagAppearance.defaultBackgroundColor` |
| `CYLTagAppearance.resetTextColor` | Resets the text color to its default (null_resettable). | `CYLTagAppearance.defaultTextColor` |
| `CYLTagAppearance.resetFont` | Resets the font to its default (null_resettable). | `CYLTagAppearance.defaultFont` |
| **class `CYLTagButton`** | `CYLTagButton`: one tag, built on CYLTabBarController's shared animated icon + title component `CYLAnimatedItemView` (module `:cylanimateditem`, Maven `io.github.chenyilong:cyl-ani | `CYLTagButton` |
| `CYLTagButton.imageView` | The icon: the base class's `iconView`. | `CYLTagButton.imageView` |
| `CYLTagButton.titleLabel` | The title: the base class's `titleView`. | `CYLTagButton.titleLabel` |
| `CYLTagButton.deleteIndicatorLabel` | The delete indicator (a title, or empty under a drawn cross), shown while `showsDeleteIndicator`: the base class's `accessoryView`, so a tap on it calls `gestureListener.onAccessor | `CYLTagButton.deleteIndicatorLabel` |
| `CYLTagButton.liquidGlassView` | The Liquid Glass layer behind the content (CYLAnimatedItemView's `itemLiquidGlassView`) while `style.resolvedBackgroundStyle` is Liquid Glass and the device draws it; null while th | `CYLTagButton.liquidGlassView` |
| `CYLTagButton.deleteIndicatorHitFrame` | The delete indicator's touch area in this view, dp (`CGRectZero` when hidden). | `CYLTagButton.deleteIndicatorHitFrame` |
| `CYLTagButton.style` | The style (a copy); null resets it to the default style (null_resettable). | `CYLTagButton.style` |
| `CYLTagButton.resetAnimationSpeed` | `-resetAnimationSpeed`: follows `style.animationSpeed` again after `animationSpeed` was set. | `CYLTagButton.resetAnimationSpeed()` |
| `CYLTagButton.showsDeleteIndicator` | — | `CYLTagButton.showsDeleteIndicator` |
| `CYLTagButton.showsRenameIndicator` | `showsRenameIndicator`: shows a rename indicator (a square and pencil) before the delete indicator, for a tag that can be renamed; the two icons are then drawn by `editingIndicator | `CYLTagButton.showsRenameIndicator` |
| `CYLTagButton.renameIndicatorHitFrame` | `renameIndicatorHitFrame`: the area a tap on the rename indicator should cover, dp; empty while it is hidden. | `CYLTagButton.renameIndicatorHitFrame` |
| `CYLTagButton.editingIndicatorsView` | `editingIndicatorsView`: the two editing icons while `showsRenameIndicator` (a pencil, then a cross), a `CYLAnimatedItemStackView` in a row (`axis` Horizontal) of two icon-only `CY | `CYLTagButton.editingIndicatorsView` |
| `CYLTagButton.isHighlighted` | `isHighlighted`: pressed. | `isHighlighted` (same name in the iOS core) |
| **object `CYLAccessibility`** | The system accessibility settings the core follows: Reduce Motion (Remove animations) and Increase Contrast (High contrast text). | `UIAccessibility` (UIKit) |
| `CYLAccessibility.isReduceMotionEnabled` | `UIAccessibilityIsReduceMotionEnabled()`: the animator duration scale is 0. | `UIAccessibility.isReduceMotionEnabled` (`UIAccessibilityIsReduceMotionEnabled()`) |
| `CYLAccessibility.isIncreaseContrastEnabled` | `UIAccessibilityDarkerSystemColorsEnabled()`: High contrast text. | `UIAccessibility.isDarkerSystemColorsEnabled` (`UIAccessibilityDarkerSystemColorsEnabled()`) |
| **enum `CYLTagColorTheme`** | `CYLTagColorTheme`: AndroidTagView's `tag_theme`. | `CYLTagColorTheme` |
| `CYLTagColorTheme.CYLTagColorThemeNone` | — | `CYLTagColorThemeNone` |
| `CYLTagColorTheme.CYLTagColorThemeRandom` | — | `CYLTagColorThemeRandom` |
| `CYLTagColorTheme.CYLTagColorThemePureCyan` | — | `CYLTagColorThemePureCyan` |
| `CYLTagColorTheme.CYLTagColorThemePureTeal` | — | `CYLTagColorThemePureTeal` |
| **class `CYLTagColors`** | `CYLTagColors`: the four colors of a tag (background, border, text, selected background), AndroidTagView's ColorFactory: a theme, a random palette color, or your own. | `CYLTagColors` |
| `CYLTagColors.styleByApplyingToStyle` | `-styleByApplyingToStyle:`: a copy of `style` (the default style when null) with these colors. | `CYLTagColors.styleByApplying(to:)` |
| **class `CYLTagCreateCell`** | `CYLTagCreateCell`: the "+ New tag" item: an outlined tag with a plus; it shows the typed name ("+ New tag "name""). | `CYLTagCreateCell` |
| `CYLTagCreateCell.configureWithName` | `-configureWithName:style:enabled:`. | `CYLTagCreateCell.configure(name:style:isEnabled:)` |
| **class `CYLTagFoldButton`** | `CYLTagFoldButton`: a section's fold control as a tag button: its title and chevron, turned when expanded. | `CYLTagFoldButton` |
| `CYLTagFoldButton.foldControl` | — | `CYLTagFoldButton.foldControl` |
| `CYLTagFoldButton.isExpanded` | — | `CYLTagFoldButton.isExpanded` |
| `CYLTagFoldButton.applyInlineFoldControl` | — | `applyInlineFoldControl` (same name in the iOS core) |
| `CYLTagFoldButton.applyFoldControl` | — | `CYLTagFoldButton.applyFoldControl(_:color:expanded:animated:)` |
| **class `CYLTagFoldCell`** | `CYLTagFoldCell`: the inline fold control of a section, as the last item of its folded rows. | `CYLTagFoldCell` |
| `CYLTagFoldCell.foldButton` | — | `CYLTagFoldCell.foldButton` |
| `CYLTagFoldCell.configureWithFoldControl` | `-configureWithFoldControl:itemStyle:expanded:animated:`. | `CYLTagFoldCell.configure(foldControl:itemStyle:expanded:animated:)` |
| **class `CYLAccessibilityAction`** | `UIAccessibilityCustomAction`: a named action TalkBack, Switch Access and Voice Access offer on a view. | `UIAccessibilityCustomAction` |
| `cyl_viewsWithAccessibilityIdentifier` | Finds the descendants (and this view) whose `cyl_accessibilityIdentifier` is `identifier`. | `UIView.cyl_viewsWithAccessibilityIdentifier(_:)` |
| **class `CYLTagListAddItemView`** | `CYLTagListAddItemView`: the "add tag" control of `CYLTagListView` in editing mode, a text field and an Add button. | `CYLTagListAddItemView` |
| `CYLTagListAddItemView.textField` | The name field. | `CYLTagListAddItemView.textField` |
| `CYLTagListAddItemView.addButton` | The Add button (`CYLMenuAddTag`); it is enabled while the field has a name. | `CYLTagListAddItemView.addButton` |
| `CYLTagListAddItemView.submitHandler` | Called with the trimmed name when the Add button or the keyboard's Done key is tapped; the field is cleared. | `CYLTagListAddItemView.submitHandler` |
| `CYLTagListAddItemView.preferredHeight` | The height of the control, px: 44 dp by default, larger with a larger font scale. | `CYLTagListAddItemView.preferredHeight` |
| `CYLTagListAddItemView.name` | The trimmed name in the field. | `CYLTagListAddItemView.name` |
| `CYLTagListAddItemView.isRenaming` | `isRenaming`: whether the control renames a tag (`beginRenamingWithTitle`) instead of adding one. | `CYLTagListAddItemView.isRenaming` |
| `CYLTagListAddItemView.beginRenamingWithTitle` | `-beginRenamingWithTitle:`: renames a tag; the field shows `title` with the keyboard up, the button reads "Done" (`CYLMenuRenameDone`); the next submit reports the new name, then t | `CYLTagListAddItemView.beginRenaming(title:)` |
| `CYLTagListAddItemView.endRenaming` | `-endRenaming`: leaves renaming without a change; the field is cleared and adds tags again. | `CYLTagListAddItemView.endRenaming()` |
| `CYLTagListAddItemView.submit` | `submit`: submits the name in the field (as the Add button does): calls `submitHandler` and clears the field. | `CYLTagListAddItemView.submit()` |
| **enum `CYLTagListCachePolicy`** | `CYLTagListCachePolicy`: where `CYLTagListView` keeps the titles of its edited sections (`cachePolicy`), so an order changed in editing mode (a drag), a deleted tag or an added one | `CYLTagListCachePolicy` |
| **interface `CYLTagListCache`** | `CYLTagListCache`: a store of the ordered titles of a tag list's sections. | `CYLTagListCache` |
| `CYLTagListCache.cachedTitlesForSection` | `cachedTitlesForSection:`: the titles saved for `section`, in order; null when nothing was saved for it. | `CYLTagListCache.cachedTitles(forSection:)` |
| `CYLTagListCache.saveTitles` | `saveTitles:forSection:`: saves `titles` (in this order) as the contents of `section`, replacing what was saved. | `CYLTagListCache.saveTitles(_:forSection:)` |
| `CYLTagListCache.removeTitlesForSection` | `removeTitlesForSection:`: removes what was saved for `section`. | `CYLTagListCache.removeTitles(forSection:)` |
| `CYLTagListCache.removeAllTitles` | `removeAllTitles`: removes every section of this cache. | `CYLTagListCache.removeAllTitles()` |
| `CYLTagListCache.cachedItemsForSection` | `cachedItemsForSection:`: the items (stable identifier and title) saved for `section`, in order; null when none were saved. | `CYLTagListCache.cachedItems(forSection:)` |
| `CYLTagListCache.supportsItems` | Whether `saveItems` is implemented (`respondsToSelector:` on iOS); false for a cache that keeps titles only. | respondsToSelector: of -saveItems:forSection: (an optional CYLTagListCache method) |
| `CYLTagListCache.saveItems` | `saveItems:forSection:`: saves `items` (in this order) as the contents of `section`; `cachedTitlesForSection` then returns their titles. | `CYLTagListCache.saveItems(_:forSection:)` |
| **class `CYLTagListCacheItem`** | `CYLTagListCacheItem`: one saved item of a tag list, its stable identifier (a database id; the title when the item has none) and its current title. | `CYLTagListCacheItem` |
| **class `CYLTagListStore`** | `CYLTagListStore`: the built-in caches (a database, `SharedPreferences` or a file) behind one class, as iOS. | `CYLTagListStore` |
| `CYLTagListStore.name` | Separates the caches of different lists ("CYLTagListView" when empty). | `CYLTagListStore.name` |
| **enum `CYLTagListLoadPolicy`** | `CYLTagListLoadPolicy`: in what order `CYLTagListView.loadSectionsWithKeys` reads the cache and the remote source. | `CYLTagListLoadPolicy` |
| **enum `CYLTagListDataOrigin`** | `CYLTagListDataOrigin`: where the titles reported by `CYLTagListView.loadSectionsWithKeys` come from. | `CYLTagListDataOrigin` |
| **interface `CYLTagListRemoteSource`** | `CYLTagListRemoteSource`: a server that keeps a tag list's sections, shared by the user's devices. | `CYLTagListRemoteSource` |
| `CYLTagListRemoteSource.fetchSectionsWithKeys` | `fetchSectionsWithKeys:completion:`: downloads the sections saved under `keys`; calls `completion` once, on any thread, with the titles by key (a missing key: nothing on the server | `CYLTagListRemoteSource.fetchSections(withKeys:completion:)` |
| `CYLTagListRemoteSource.fetchItemsWithKeys` | `fetchItemsWithKeys:completion:`: downloads the sections saved under `keys` as items (stable identifier and title), for `CYLTagListView.loadItemsWithKeys`. | `CYLTagListRemoteSource.fetchItems(withKeys:completion:)` |
| **class `CYLTagListCell`** | `CYLTagListCell`: the cell of a tag in a `CYLTagListView`: a `CYLTagButton` filling it, a delete control over the button's delete indicator, the touch ripple of the style (AndroidT | `CYLTagListCell` |
| `CYLTagListCell.button` | — | `CYLTagListCell.button` |
| `CYLTagListCell.appliedStyle` | The style last applied to `button` (held weakly on iOS: compared by identity only). | `CYLTagListCell.appliedStyle` |
| `CYLTagListCell.deletable` | — | `CYLTagListCell.isDeletable` |
| `CYLTagListCell.deleteHandler` | — | `CYLTagListCell.deleteHandler` |
| `CYLTagListCell.isRenamable` | `isRenamable`: shows the rename indicator (a pencil before the cross, `CYLTagButton.showsRenameIndicator`) and makes it tappable; also adds a TalkBack "Edit" action. | `CYLTagListCell.isRenamable` |
| `CYLTagListCell.renameHandler` | `renameHandler`: called when the rename indicator is tapped (or the TalkBack action), and on a title tap while `renamesOnTitleTap`. | `CYLTagListCell.renameHandler` |
| `CYLTagListCell.renamesOnTitleTap` | `renamesOnTitleTap`: a tap on the title (outside the editing icons) renames too. | `CYLTagListCell.renamesOnTitleTap` |
| `CYLTagListCell.additionalAccessibilityActions` | — | `CYLTagListCell.additionalAccessibilityActions` |
| `CYLTagListCell.accessibilityHint` | `accessibilityHint` of the cell. | `UIView.accessibilityHint` of the cell |
| `CYLTagListCell.showRippleAtPoint` | `-showRippleAtPoint:`: the style's ripple from `point` (dp), unless there is no ripple color or Reduce Motion. | `CYLTagListCell.showRipple(at:)` |
| `CYLTagListCell.prepareForReuse` | `-prepareForReuse`. | `prepareForReuse` (same name in the iOS core) |
| `CYLTagListCell.configureWithTitle` | `-configureWithTitle:image:selectedImage:animationURL:style:selected:enabled:`. | `CYLTagListCell.configure(title:image:selectedImage:animationURL:style:isSelected:isEnabled:)` |
| **enum `CYLMenuSelectionMode`** | `CYLMenuSelectionMode`. | `CYLMenuSelectionMode` |
| **enum `CYLMenuTitlePosition`** | `CYLMenuTitlePosition`: where the list's title sits. | `CYLMenuTitlePosition` |
| **enum `CYLMenuFoldStyle`** | `CYLMenuFoldStyle`: the older form of `CYLMenuFoldControl`, and truncation (AndroidTagView's max lines). | `CYLMenuFoldStyle` |
| **class `CYLTagListView`** | `CYLTagListView`: a list of tags in sections (a `CYLMenuDataSource`) or of `CYLTag`s (`addTag…`, android-tagview's TagView and AndroidTagView's TagContainerLayout): flowing rows, s | `CYLTagListView` |
| `CYLTagListView.titleView` | The title of the list (`titleView`), hidden when there is neither title nor title image. | `CYLTagListView.titleView` |
| `CYLTagListView.titleLabel` | The label of `titleView`. | `CYLTagListView.titleLabel` |
| `CYLTagListView.backdropSource` | `backdropSource` (Android only): the view the Liquid Glass of this list's tags, fold controls and section boards blurs and refracts. | N/A on iOS: Android only. iOS draws real glass that samples what is behind it by itself (`UIGlassEffect`), so no source view is needed; on Android the glass samples its backdrop source (default: the window root, which contains the list, so a tag in a list draws only tint and rim) and `backdropSource` names a sibling plate behind the list (docs/tag-section-style.md "Android backdropSource") |
| `CYLTagListView.menuDataSource` | — | `CYLTagListView.menuDataSource` |
| `CYLTagListView.menuDelegate` | — | `CYLTagListView.menuDelegate` |
| `CYLTagListView.style` | The list's style (a copy); null resets it (null_resettable). | `CYLTagListView.style` |
| `CYLTagListView.selectionMode` | — | `CYLTagListView.selectionMode` |
| `CYLTagListView.allowsEmptySelection` | — | `CYLTagListView.allowsEmptySelection` |
| `CYLTagListView.showsSectionHeaders` | — | `CYLTagListView.showsSectionHeaders` |
| `CYLTagListView.foldControl` | The fold control (a copy); null resets it to no control (null_resettable). | `CYLTagListView.foldControl` |
| `CYLTagListView.foldStyle` | — | `CYLTagListView.foldStyle` |
| `CYLTagListView.title` | — | `CYLTagListView.title` |
| `CYLTagListView.titleImage` | — | `CYLTagListView.titleImage` |
| `CYLTagListView.titlePosition` | — | `CYLTagListView.titlePosition` |
| `CYLTagListView.titleStyle` | The title's style (a copy); null resets it to `defaultTitleStyle()` (null_resettable). | `CYLTagListView.titleStyle` |
| `CYLTagListView.defaultVisibleRows` | Rows a folded section shows (1 by default). | `CYLTagListView.defaultVisibleRows` |
| `CYLTagListView.isScrollEnabled` | Whether the list scrolls (off inside another scrolling container: it then reports its height). | `CYLTagListView.isScrollEnabled` |
| `CYLTagListView.bottomOverlayInset` | How much of the list's bottom edge its host covers with something the list does not know about, for example a tab bar drawn by Flutter over it, in dp from the view's bottom edge, t | `CYLTagListView.bottomOverlayInset` |
| `CYLTagListView.contentHeight` | The height of all sections and the title for the current width, dp. | `CYLTagListView.contentHeight` |
| `CYLTagListView.isEditing` | `isEditing`: whether the list is in editing mode (`setEditing`). | `CYLTagListView.isEditing` |
| `CYLTagListView.showsAddItemViewWhileEditing` | `showsAddItemViewWhileEditing`: shows `addItemView` below the last section while editing. | `CYLTagListView.showsAddItemViewWhileEditing` |
| `CYLTagListView.addItemView` | `addItemView`: the "add tag" control shown while editing, a text field and an Add button. | `CYLTagListView.addItemView` |
| `CYLTagListView.cachePolicy` | `cachePolicy`: where the list saves its editable sections after an edit (a drag, a delete or an added tag in editing mode), so the order survives a relaunch: none (the default), a  | `CYLTagListView.cachePolicy` |
| `CYLTagListView.cacheName` | `cacheName`: separates the caches of different lists ("CYLTagListView" by default); set it before `cachePolicy`. | `CYLTagListView.cacheName` |
| `CYLTagListView.cache` | `cache`: the store the list saves to, the built-in store of `cachePolicy` or one of yours; null: no cache. | `CYLTagListView.cache` |
| `CYLTagListView.remoteSource` | `remoteSource`: the server the sections are also kept on, for `loadSectionsWithKeys`; null: the cache only. | `CYLTagListView.remoteSource` |
| `CYLTagListView.loadPolicy` | `loadPolicy`: how `loadSectionsWithKeys` combines the cache and `remoteSource`; `CacheThenNetwork` (the cache at once, then a refresh from the server) by default. | `CYLTagListView.loadPolicy` |
| `CYLTagListView.editingFinishHandler` | `editingFinishHandler`: called when editing ends (`setEditing(false, …)`) with the edited sections by cache key, after `menuDidFinishEditingWithTitles`: the place to upload them. | `CYLTagListView.editingFinishHandler` |
| `CYLTagListView.editableSectionTitles` | `-editableSectionTitles`: the titles of every editable section by cache key (`cacheKeyForSection`), without "+ New tag" items: what the list saves and what `menuDidFinishEditingWit | `CYLTagListView.editableSectionTitles()` |
| `CYLTagListView.loadSectionsWithKeys` | `-loadSectionsWithKeys:completion:`: reads the sections saved under `keys` from the cache and `remoteSource`, in the order of `loadPolicy`, and calls `completion` on the main threa | `CYLTagListView.loadSections(withKeys:completion:)` |
| `CYLTagListView.cachedTitlesInSection` | `-cachedTitlesInSection:`: the titles saved for `section`, in order; null when nothing was saved or no cache. | `CYLTagListView.cachedTitles(inSection:)` |
| `CYLTagListView.cacheKeyForSection` | `-cacheKeyForSection:`: the data source's `menuCacheKeyForSection`, else the section's index. | `CYLTagListView.cacheKey(forSection:)` |
| `CYLTagListView.saveEditableSectionsToCache` | `-saveEditableSectionsToCache`: saves the current titles of every editable section to `cache` (after each edit). | `CYLTagListView.saveEditableSectionsToCache()` |
| `CYLTagListView.setEditing` | `-setEditing:animated:`: enters or leaves editing mode; the delete indicators, reordering, the selection rules, folding and `addItemView` change together; then `menuDidChangeEditin | `CYLTagListView.setEditing(_:animated:)` |
| `CYLTagListView.sectionAllowsEditing` | `-sectionAllowsEditing:`: the data source's `menuSectionAllowsEditing`, else true. | `CYLTagListView.sectionAllowsEditing(_:)` |
| `CYLTagListView.renamingIndexPath` | `renamingIndexPath`: the item being renamed in editing mode (its rename indicator was tapped); null otherwise. | `CYLTagListView.renamingIndexPath` |
| `CYLTagListView.renamesOnTitleTapWhileEditing` | `renamesOnTitleTapWhileEditing`: in editing mode, a tap on a renamable item's title (outside its pencil and cross) renames it too; a tap elsewhere still calls `menuDidSelectItemAtI | `CYLTagListView.renamesOnTitleTapWhileEditing` |
| `CYLTagListView.renameRequestHandler` | `renameRequestHandler`: your own editor for renaming: when set, a pencil or title tap calls it with the item and its title instead of filling `addItemView`; finish with `finishRena | `CYLTagListView.renameRequestHandler` |
| `CYLTagListView.clearButtonHandler` | `clearButtonHandler`: called with the section when its header's clear button (`menuShowsClearButtonForSection`) is tapped, after `menuDidTapClearButtonInSection`. | `CYLTagListView.clearButtonHandler` |
| `CYLTagListView.editableSectionItems` | `-editableSectionItems`: the items (identifier from `menuIdentifierForItemAtIndexPath`, else the title; and title) of every editable section, by cache key, without "+ New tag" item | `CYLTagListView.editableSectionItems()` |
| `CYLTagListView.beginRenamingItemAtIndexPath` | `-beginRenamingItemAtIndexPath:`: starts renaming (the rename indicator does this): `addItemView` shows the title with the keyboard up; its submit renames the item through the data | `CYLTagListView.beginRenaming(at:)` |
| `CYLTagListView.cancelRenaming` | `-cancelRenaming`: ends renaming without a change. | `CYLTagListView.cancelRenaming()` |
| `CYLTagListView.submitNewItemNamed` | `-submitNewItemNamed:`: adds an item named `name` from your own editor, as `addItemView`'s submit does: reported through `menuDidRequestNewItemWithName` at the end of the first edi | `CYLTagListView.submitNewItem(named:)` |
| `CYLTagListView.finishRenamingToTitle` | `-finishRenamingToTitle:`: renames the item being renamed to `title` (trimmed; an empty or unchanged one only ends renaming): the data source renames it, the list reloads, saves it | `CYLTagListView.finishRenaming(to:)` |
| `CYLTagListView.loadItemsWithKeys` | `-loadItemsWithKeys:completion:`: `loadSectionsWithKeys` with identifiers: the cache's items (`cachedItemsForSection`) and the remote source's (`fetchItemsWithKeys`, by default its | CYLTagListView -loadItemsWithKeys:completion: |
| `CYLTagListView.reloadMenuData` | `-reloadMenuData`: reads the data source again and lays the list out. | `CYLTagListView.reloadMenuData()` |
| `CYLTagListView.maxItemHeight` | The tallest a tag may be, for every tag of the list; `Float.MAX_VALUE` (the default) sets no limit. | `CYLTagListView.maxItemHeight` |
| `CYLTagListView.boardColumn` | The board's column at the current layout width (see [boardColumnAt]). | `boardColumn` (same name in the iOS core) |
| `CYLTagListView.contentColumn` | The section's column at the current layout width (`sectionInsets` taken off the list width). | `CYLTagListView.contentColumn(inSection:)` |
| `CYLTagListView.tagColumn` | The column the tags are laid in: [contentColumn], narrowed by the card's padding under `insetGrouped`. | `CYLTagListView.tagColumn(inSection:)` |
| `CYLTagListView.section` | — | `section` (same name in the iOS core) |
| `CYLTagListView.top` | — | `top` (same name in the iOS core) |
| `CYLTagListView.height` | — | `height` (same name in the iOS core) |
| `CYLTagListView.headerHeight` | — | `headerHeight` (same name in the iOS core) |
| `CYLTagListView.card` | — | `card` (same name in the iOS core) |
| `CYLTagListView.headerBand` | — | `headerBand` (same name in the iOS core) |
| `CYLTagListView.headerSeparator` | — | N/A on iOS: a field of Android's internal `CYLTagListSectionFrame` (the layout pass records the frames it paints itself); iOS draws the divider in the header view (`header.separatorThickness`) and the card in the `CYLTagListCardSpec` decoration, no public frame |
| `CYLTagListView.headerInsetLeft` | — | N/A on iOS: a field of Android's internal `CYLTagListSectionFrame` (see `headerSeparator`); the header's insets are laid out by UIKit |
| `CYLTagListView.headerInsetRight` | — | N/A on iOS: a field of Android's internal `CYLTagListSectionFrame` (see `headerSeparator`); the header's insets are laid out by UIKit |
| `CYLTagListView.heightThatFitsWidth` | `-heightThatFitsWidth:`: the height of the title and every section at `width` dp. | `CYLTagListView.heightThatFitsWidth(_:)` |
| `CYLTagListView.lineSpacing` | — | `CYLTagListView.lineSpacing` |
| `CYLTagListView.interitemSpacing` | — | `CYLTagListView.interitemSpacing` |
| `CYLTagListView.tagContentInsets` | — | `CYLTagListView.tagContentInsets` |
| `CYLTagListView.tagContentInsetTop` | — | `CYLTagListView.tagContentInsetTop` |
| `CYLTagListView.tagContentInsetLeft` | — | `CYLTagListView.tagContentInsetLeft` |
| `CYLTagListView.tagContentInsetBottom` | — | `CYLTagListView.tagContentInsetBottom` |
| `CYLTagListView.tagContentInsetRight` | — | `CYLTagListView.tagContentInsetRight` |
| `CYLTagListView.tagDataSource` | The `CYLTagDataSource` the `addTag…` methods fill (made on first use). | `CYLTagListView.tagDataSource` |
| `CYLTagListView.tags` | The tags of `tagDataSource`. | `CYLTagListView.tags` |
| `CYLTagListView.addTag` | — | `CYLTagListView.addTag(_:)` |
| `CYLTagListView.addTags` | — | `CYLTagListView.addTags(_:)` |
| `CYLTagListView.addTagsWithTitles` | — | `CYLTagListView.addTags(withTitles:)` |
| `CYLTagListView.insertTag` | — | `CYLTagListView.insertTag(_:at:)` |
| `CYLTagListView.removeTagAtIndex` | — | `CYLTagListView.removeTag(at:)` |
| `CYLTagListView.removeAllTags` | — | `CYLTagListView.removeAllTags()` |
| `CYLTagListView.tagClickHandler` | — | `CYLTagListView.tagClickHandler` |
| `CYLTagListView.tagDeleteHandler` | — | `CYLTagListView.tagDeleteHandler` |
| `CYLTagListView.deleteItemAtIndexPath` | `-deleteItemAtIndexPath:`: removes it (when `removesItemsOnDelete`) and tells the delegate. | `CYLTagListView.deleteItem(at:)` |
| `CYLTagListView.containerBorderWidth` | — | `CYLTagListView.containerBorderWidth` |
| `CYLTagListView.containerBorderColor` | — | `CYLTagListView.containerBorderColor` |
| `CYLTagListView.containerCornerRadius` | — | `CYLTagListView.containerCornerRadius` |
| `CYLTagListView.maximumNumberOfRows` | At most this many rows, the others cut (truncation); 0 for no limit. | `CYLTagListView.maximumNumberOfRows` |
| `CYLTagListView.colorTheme` | — | `CYLTagListView.colorTheme` |
| `CYLTagListView.allowsTapping` | — | `CYLTagListView.allowsTapping` |
| `CYLTagListView.defaultTagImage` | — | `CYLTagListView.defaultTagImage` |
| `CYLTagListView.removesItemsOnDelete` | — | `CYLTagListView.removesItemsOnDelete` |
| `CYLTagListView.tagButtonAtIndexPath` | `-tagButtonAtIndexPath:`: the button of a visible tag, or null. | `CYLTagListView.tagButton(at:)` |
| `CYLTagListView.animationSpeed` | `animationSpeed`: the playback speed of every animated icon, applied at once, also to animations that are playing, without reloading the list. | `CYLTagListView.animationSpeed` |
| `CYLTagListView.animationLoops` | `animationLoops`: true repeats the animated icons after they start playing (a tap, `playAllAnimations()`) until it is false; false (the default) plays them once. | `CYLTagListView.animationLoops` |
| `CYLTagListView.playAllAnimations` | `-playAllAnimations`: plays the animated icon of every tag from its start (progress 0), whatever its selection. | `CYLTagListView.playAllAnimations()` |
| `CYLTagListView.tagLongPressHandler` | — | `CYLTagListView.tagLongPressHandler` |
| `CYLTagListView.longPressAccessibilityActionName` | — | `CYLTagListView.longPressAccessibilityActionName` |
| `CYLTagListView.allowsReordering` | — | `CYLTagListView.allowsReordering` |
| `CYLTagListView.reorderingSensitivity` | Higher is quicker: the long press before a drag lasts 0.5 s / sensitivity. | `CYLTagListView.reorderingSensitivity` |
| `CYLTagListView.reordering` | — | `CYLTagListView.isReordering` |
| `CYLTagListView.isReordering` | `isReordering`. | `isReordering` (same name in the iOS core) |
| `CYLTagListView.tagMoveHandler` | — | `CYLTagListView.tagMoveHandler` |
| `CYLTagListView.selectedTagDragHandler` | — | `CYLTagListView.selectedTagDragHandler` |
| `CYLTagListView.canMoveItemAtIndexPath` | `collectionView(_:canMoveItemAt:)`: whether an item can be dragged, while reordering (`allowsReordering`) or editing (an editable section), and never the "+ New tag" item. | CYLTagListView -collectionView:canMoveItemAtIndexPath: (UICollectionViewDataSource) |
| `CYLTagListView.moveItemAtIndexPath` | `collectionView(_:moveItemAt:to:)`: moves an item as a drag does (the data source moves it, the delegate is told, the list saves its editable sections when it has a cache). | CYLTagListView -collectionView:moveItemAtIndexPath:toIndexPath: (UICollectionViewDataSource) |
| `CYLTagListView.longPressAction` | What a long press on an item does: `CYLTagLongPressActions.first(reorder, report)` by default (reordering where the list can reorder, else the long press is reported). | `CYLTagListView.longPressAction` |
| `CYLTagListView.replaceTags` | — | `CYLTagListView.replaceTags(_:)` |
| `CYLTagListView.setTagsWithTitles` | — | `CYLTagListView.setTags(withTitles:colors:)` |
| `CYLTagListView.setTagsWithCharactersOfText` | `-setTagsWithCharactersOfText:`: one tag per character of `text`, in order: each grapheme (a letter, a Chinese character, an emoji, a space) is one tag, as the word picker's cells  | `CYLTagListView.setTags(withCharactersOf:)` |
| `CYLTagListView.selectedText` | `selectedText`: the titles of the selected items joined in item order (a word picker's picked characters). | `CYLTagListView.selectedText` |
| `CYLTagListView.selectItemsFromIndexPath` | `-selectItemsFromIndexPath:throughIndexPath:`: selects every selectable item from `start` through `end` (either order), in item order across sections, as a smear over them does, wi | `CYLTagListView.selectItems(from:through:)` |
| `CYLTagListView.allowsSmearSelection` | `allowsSmearSelection`: a finger dragged across the items selects them ("smearing", as WeChat's 涂抹选择填入词): the drag starts on the item it touched down on and selects every item from | `CYLTagListView.allowsSmearSelection` |
| `CYLTagListView.addTagWithTitle` | — | `CYLTagListView.addTag(withTitle:)` |
| `CYLTagListView.insertTagWithTitle` | — | `CYLTagListView.insertTag(withTitle:at:)` |
| `CYLTagListView.removeTagsAtIndexes` | `-removeTagsAtIndexes:`. | `CYLTagListView.removeTags(at:)` |
| `CYLTagListView.toggleSelectionOfItemAtIndexPath` | — | `CYLTagListView.toggleSelection(at:)` |
| `CYLTagListView.selectedTitles` | — | `CYLTagListView.selectedTitles` |
| `CYLTagListView.selectedIndexPaths` | The selected items, sorted; setting an invalid one throws, as on iOS. | `CYLTagListView.selectedIndexPaths` |
| `CYLTagListView.selectItemAtIndexPath` | — | `CYLTagListView.selectItem(at:)` |
| `CYLTagListView.deselectItemAtIndexPath` | — | `CYLTagListView.deselectItem(at:)` |
| `CYLTagListView.deselectAllItems` | — | `CYLTagListView.deselectAllItems()` |
| `CYLTagListView.canFoldSection` | — | `CYLTagListView.canFoldSection(_:)` |
| `CYLTagListView.numberOfRowsInSection` | — | `CYLTagListView.numberOfRows(inSection:)` |
| `CYLTagListView.isSectionExpanded` | — | `CYLTagListView.isSectionExpanded(_:)` |
| `CYLTagListView.numberOfVisibleItemsInSection` | — | `CYLTagListView.numberOfVisibleItems(inSection:)` |
| `CYLTagListView.setExpanded` | — | `CYLTagListView.setExpanded(_:forSection:animated:)` |
| `CYLTagListView.scrollToSection` | `-scrollToSection:animated:`. | `CYLTagListView.scroll(toSection:animated:)` |
| `CYLTagListView.scrollToItemAtIndexPath` | `-scrollToItemAtIndexPath:animated:`: centers a visible item. | `CYLTagListView.scrollToItem(at:animated:)` |
| **enum `CYLMenuConfigurationError`** | `CYLMenuConfigurationError`: why a configuration file could not be read. | `CYLMenuConfigurationError` |
| `CYLMenuConfigurationError.CYLMenuConfigurationErrorFileNotFound` | — | `Code.fileNotFound` |
| `CYLMenuConfigurationError.CYLMenuConfigurationErrorInvalidContents` | — | `Code.invalidContents` |
| `CYLMenuConfigurationError.CYLMenuConfigurationErrorUnsupportedFormat` | — | `Code.unsupportedFormat` |
| **class `CYLMenuConfigurationException`** | The exception thrown where iOS returns an `NSError` of `CYLMenuConfigurationErrorDomain`. | `CYLMenuConfigurationError` thrown as `NSError` (domain `CYLMenuConfigurationErrorDomain`) |
| `CYLMenuConfigurationException.domain` | Always `CYLMenuConfigurationErrorDomain`. | `CYLMenuConfigurationError.errorDomain` (`"CYLMenuConfigurationErrorDomain"`) |
| `CYLMenuAnimationURLWithOptions` | `CYLMenuAnimationURLWithOptions`: `fileURL` with `options` as its fragment ("name=value&…", names sorted, percent encoded), which the animation engine reads (Rive's artboard and st | `URL.cylAddingAnimationOptions(_:)` |
| `foldControlWithConfiguration` | `CYLMenuFoldControl (CYLConfiguration) +foldControlWithConfiguration:`: a copy of a fold control, a control for a position name (with the position's usual content), or one built fr | `CYLMenuFoldControl(configuration:)` |
| `applyConfiguration` | `CYLMenuFoldControl (CYLConfiguration) -applyConfiguration:`: sets the values the dictionary holds. | `CYLMenuFoldControl.applyConfiguration(_:)` |
| `styleWithConfiguration` | `CYLMenuStyle (CYLConfiguration) +styleWithConfiguration:`: the default style with the dictionary applied. | `CYLMenuStyle(configuration:)` |
| `tagWithConfiguration` | `CYLTag (CYLConfiguration) +tagWithConfiguration:`: a tag from an item dictionary (id, title, images, animation, enabled, deletable, style). | `CYLTag(configuration:)` |
| `tagListViewWithConfiguration` | `-initWithConfiguration:` / `+tagListViewWithConfiguration:`: a list with the configuration applied. | `CYLTagListView(configuration:)` |
| `configurationWithContentsOfFile` | `+configurationWithContentsOfFile:error:`: reads a JSON file or an XML property list (a path, a `file:` / `content:` URI, or a path inside the app's assets). | `CYLTagListView.configuration(contentsOfFile:)` |
| `tagListViewWithConfigurationFile` | `-initWithConfigurationFile:error:` / `+tagListViewWithConfigurationFile:error:`. | `CYLTagListView(configurationFile:)` (`throws`) |
| **interface `CYLTagLongPressHost`** | The list as an action sees it: the primitives the built-in and the custom actions are made of. | `CYLTagLongPressHost` |
| `CYLTagLongPressHost.subtitleForItem` | The item's subtitle from the data source (`menuSubtitleForItemAtIndexPath`), or null. | `CYLTagLongPressHost.subtitleForItem(at:)` |
| `CYLTagLongPressHost.showCallout` | Shows a small callout with an arrow, pointing at the item, with [text]. | `CYLTagLongPressHost.showCallout(_:at:)` |
| `CYLTagLongPressHost.dismissCallout` | Hides the callout. | `CYLTagLongPressHost.dismissCallout()` |
| `CYLTagLongPressHost.canReorderItem` | Whether the list can reorder this item now. | `CYLTagLongPressHost.canReorderItem(at:)` |
| `CYLTagLongPressHost.beginReordering` | Starts reordering with the item picked up (a selected item's drag is reported). | `CYLTagLongPressHost.beginReordering(at:)` |
| `CYLTagLongPressHost.endReordering` | Ends reordering: the data source moves the item to [destination] when [moved]; a press that did not move is reported as a long press. | `CYLTagLongPressHost.endReordering(destination:moved:)` |
| `CYLTagLongPressHost.cancelReordering` | Ends reordering without moving anything. | `CYLTagLongPressHost.cancelReordering()` |
| `CYLTagLongPressHost.reportLongPress` | Reports a long press: `menuDidLongPressItemAtIndexPath`, then `tagLongPressHandler`. | `CYLTagLongPressHost.reportLongPress(at:)` |
| **interface `CYLTagLongPressAction`** | What a long press on an item does. | `CYLTagLongPressAction` |
| `CYLTagLongPressAction.canBegin` | Whether this action takes the press on this item (reorder: the list can reorder; callout: the item has a subtitle). | `CYLTagLongPressAction.canBegin(host:at:)` |
| `CYLTagLongPressAction.begin` | The press was recognized. | `CYLTagLongPressAction.begin(host:at:)` |
| `CYLTagLongPressAction.end` | The finger lifted over [destination] (null: outside the list); [moved] tells whether it left the item. | `CYLTagLongPressAction.end(host:destination:moved:)` |
| `CYLTagLongPressAction.cancel` | The gesture was cancelled. | `CYLTagLongPressAction.cancel(host:)` |
| **object `CYLTagLongPressActions`** | The built-in long-press actions, and the ways to combine them or write your own. | `CYLTagLongPressActions` |
| `CYLTagLongPressActions.reorder` | Picks the item up to reorder it, where the list can reorder (the data source moves the item). | `CYLTagLongPressActions.reorder` |
| `CYLTagLongPressActions.report` | Only reports the long press (`menuDidLongPressItemAtIndexPath`, `tagLongPressHandler`). | `CYLTagLongPressActions.report` |
| `CYLTagLongPressActions.callout` | Shows the item's subtitle in a callout with an arrow, where the item has one, and reports the long press. | `CYLTagLongPressActions.callout` |
| `CYLTagLongPressActions.none` | Does nothing (not even a report). | `CYLTagLongPressActions.none` |
| `CYLTagLongPressActions.handler` | Runs [handler] instead of a built-in behavior; it can use the host's primitives, such as `showCallout`. | `CYLTagLongPressActions.handler(_:)` |
| `CYLTagLongPressActions.first` | The first of [actions] that can begin takes the press, as "reorder where editable, a callout elsewhere". | `CYLTagLongPressActions.first(_:)` |
| `CYLTagLongPressActions.makeDefault` | The default of a list: `first(reorder, report)`, the behavior before this API existed. | `CYLTagLongPressActions.makeDefault()` |
| **class `CYLEdgeInsets`** | The Android forms of the UIKit value types the iOS API uses. | `UIEdgeInsets` (UIKit; Android stand-in) |
| **class `CYLSize`** | `CGSize` in dp. | `CGSize` (Core Graphics; Android stand-in) |
| **class `CYLOffset`** | `UIOffset` in dp. | `UIOffset` (UIKit; Android stand-in) |
| **class `CYLPoint`** | `CGPoint` / `CGRect` in dp (view coordinates). | `CGPoint` (Core Graphics; Android stand-in) |
| **class `CYLRect`** | `CGRect` in dp. | `CGRect` (Core Graphics; Android stand-in) |
| `CYLRect.maxX` | — | `CGRect.maxX` (`CGRectGetMaxX`) |
| `CYLRect.maxY` | — | `CGRect.maxY` (`CGRectGetMaxY`) |
| `CYLRect.intersects` | — | `CGRect.intersects(_:)` (`CGRectIntersectsRect`) |
| **class `CYLIndexPath`** | `NSIndexPath` of a list: an item in a section. | `IndexPath` / `NSIndexPath` (`item`, `section`; Android stand-in) |
| **class `CYLFont`** | `UIFont`: a size in sp and a typeface. | `UIFont` (UIKit; Android stand-in) |
| `CYLFont.isBold` | — | `UIFont.fontDescriptor.symbolicTraits.contains(.traitBold)` |
| `CYLFont.bold` | The same font in bold (Bold Text). | `bold` (same name in the iOS core) |
| `CYLFont.withSize` | — | `UIFont.withSize(_:)` (`-fontWithSize:`) |
| **object `CYLControlState`** | `UIControlState`: bit flags, `NORMAL` being none of them. | `UIControl.State` (`UIControlState`; Android stand-in) |
| `CYLControlState.NORMAL` | — | `UIControl.State.normal` |
| `CYLControlState.HIGHLIGHTED` | — | `UIControl.State.highlighted` |
| `CYLControlState.DISABLED` | — | `UIControl.State.disabled` |
| `CYLControlState.SELECTED` | — | `UIControl.State.selected` |
| **object `CYLColor`** | Colors as ARGB ints, the Android form of `UIColor`. | `UIColor` (UIKit; Android stand-in: colors as ARGB ints) |
| `CYLColor.white` | `+[UIColor colorWithWhite:alpha:]`. | `UIColor(white:alpha:)` (`+colorWithWhite:alpha:`) |
| `CYLColor.rgb` | `+[UIColor colorWithRed:green:blue:alpha:]` with components 0...1. | `rgb` (same name in the iOS core) |
| `CYLColor.withAlpha` | `-[UIColor colorWithAlphaComponent:]`. | `UIColor.withAlphaComponent(_:)` (`-colorWithAlphaComponent:`) |
| `CYLColor.fromHex` | A "RRGGBB" or "#RRGGBB" hex string with `alpha`, or null when it does not parse. | `UIColor.cylMenuColor(from:)` (`CYLTagListView+CYLConfiguration.swift`: "RRGGBB", "#RRGGBB" or a color name) |
| `CYLColor.APP_TINT` | `CYLAppTintColor` (42, 185, 160). | `UIColor.cylAppTint` (`+[UIColor cyl_appTintColor]`) |
| `CYLColor.CLEAR` | `+[UIColor clearColor]`. | `UIColor.clear` (`+clearColor`) |
<!-- ios-alignment:end -->

## Table

<!-- ios-alignment:begin -->
Rows: 481; matched 479, TODO 2; score 99/100 (generated by `android/merged/scripts/ios-alignment.mjs`).

### A. CYLSearchViewController: `android/merged/cylsearch` → `Sources/CYLSearchBar`

Rows: 481; matched 479, TODO 2; score 99/100.

| Android API or feature | Description | iOS counterpart |
| :--- | :--- | :--- |
| **class `CYLSearchBarAppearance`** | The merged default style of a `CYLSearchBarView` (iOS `CYLSearchBarAppearance`): colors, placeholder and Cancel texts, icons and the field's background. | **class `CYLSearchBarAppearance`** |
| `CYLSearchBarAppearance.font` | The typeface of the text, the placeholder and Cancel. | `CYLSearchBarAppearance.font` |
| `CYLSearchBarAppearance.fontSize` | The text size in sp. | `CYLSearchBarAppearance.font` (`UIFont.pointSize`) |
| `CYLSearchBarAppearance.textColor` | The text color. | `CYLSearchBarAppearance.textColor` |
| `CYLSearchBarAppearance.placeholderColor` | The placeholder color. | `CYLSearchBarAppearance.placeholderColor` |
| `CYLSearchBarAppearance.placeholder` | The placeholder text. | `CYLSearchBarAppearance.placeholder` |
| `CYLSearchBarAppearance.cancelTitle` | The Cancel button's title. | `CYLSearchBarAppearance.cancelTitle` |
| `CYLSearchBarAppearance.tintColor` | The color of Cancel and of the cursor. | `CYLSearchBarAppearance.tintColor` |
| `CYLSearchBarAppearance.searchIcon` | The magnifier. | `CYLSearchBarAppearance.searchIconImage` |
| `CYLSearchBarAppearance.clearIcon` | The clear button's icon. | `CYLSearchBarAppearance.clearIconImage` |
| `CYLSearchBarAppearance.fieldBackgroundColor` | The field's background color. | `CYLSearchBarAppearance.textFieldBackgroundColor` |
| `CYLSearchBarAppearance.fieldBorderColor` | The field's border color. | `CYLSearchBarAppearance.textFieldBorderColor` |
| `CYLSearchBarAppearance.fieldCornerRadius` | The field's corner radius in dp; negative makes a capsule. | `CYLSearchBarAppearance.textFieldCornerRadius` |
| `CYLSearchBarAppearance.textFieldBackgroundImage` | The background image of the text field (QMUI `SearchBarTextFieldBackgroundImage`); wins over `fieldBackgroundColor`. | `CYLSearchBarAppearance.textFieldBackgroundImage` |
| `CYLSearchBarAppearance.barBackgroundImage` | The background image of the whole bar (QMUI `SearchBarBackgroundImage`); wins over `barBackgroundColor` and `barBorderColor`. | `CYLSearchBarAppearance.barBackgroundImage` |
| `CYLSearchBarAppearance.barBackgroundColor` | The color behind the whole bar; null leaves it transparent. | `CYLSearchBarAppearance.barBackgroundColor` |
| `CYLSearchBarAppearance.barBorderColor` | The color of the bar's bottom border, one pixel wide; null draws none. | `CYLSearchBarAppearance.barBorderColor` |
| `CYLSearchBarAppearance.hidesBarBackground` | Whether a bar without a background image, color or border draws no background at all (the bar stays transparent, as the legacy iOS CYLSearchBar did). | `CYLSearchBarAppearance.hidesBarBackground` |
| `CYLSearchBarAppearance.copy` | A copy that can change without changing this one (iOS `copy`). | `CYLSearchBarAppearance.copy(with:)` |
| `CYLSearchBarAppearance.applyTo` | Sets every value that is not null on `bar` (what `CYLSearchBarView.appearanceStyle` calls). | `CYLSearchBar.appearanceStyle` (assigning a style applies it) |
| **enum `CYLSearchBarBackForwardButtonStyle`** | The look of the back and forward buttons (`backForwardButtonStyle`): `Flat` is a solid circle, `LiquidGlass` a translucent, lightly bordered circle that lets the page behind show t | **enum `CYLSearchBarBackForwardButtonStyle`** |
| `CYLSearchBarBackForwardButtonStyle.Flat` | — | `CYLSearchBarBackForwardButtonStyle.flat` |
| `CYLSearchBarBackForwardButtonStyle.LiquidGlass` | — | `CYLSearchBarBackForwardButtonStyle.liquidGlass` |
| **enum `CYLSearchBarNavigationIcon`** | The icon of the navigation button before the field (lapism `NavigationIconCompat`). | **enum `CYLSearchBarNavigationIcon`** |
| `CYLSearchBarNavigationIcon.None` | No navigation button. | `CYLSearchBarNavigationIcon.none` |
| `CYLSearchBarNavigationIcon.Arrow` | A back arrow. | `CYLSearchBarNavigationIcon.arrow` |
| `CYLSearchBarNavigationIcon.Search` | A magnifier. | `CYLSearchBarNavigationIcon.search` |
| **enum `CYLSearchBarIconPosition`** | Where the search button sits while the bar is iconified. | **enum `CYLSearchBarIconPosition`** |
| `CYLSearchBarIconPosition.Trailing` | At the end, like an Android `SearchView` in a toolbar. | `CYLSearchBarIconPosition.trailing` |
| `CYLSearchBarIconPosition.Center` | In the middle, like a floating action button that opens a search card. | `CYLSearchBarIconPosition.center` |
| `CYLSearchBarIconPosition.Leading` | At the start. | `CYLSearchBarIconPosition.leading` |
| **enum `CYLSearchBarExpansionAnimation`** | How the field opens and closes when `iconified` changes with animation. | **enum `CYLSearchBarExpansionAnimation`** |
| `CYLSearchBarExpansionAnimation.Fade` | The field grows from the icon and fades in. | `CYLSearchBarExpansionAnimation.fade` |
| `CYLSearchBarExpansionAnimation.CircularReveal` | A circle grows from the icon until it uncovers the whole field (Material circular reveal). | `CYLSearchBarExpansionAnimation.circularReveal` |
| **enum `CYLSearchBarMode`** | Whether a `CYLSearchBarView` edits one query or several searches side by side. | **enum `CYLSearchBarMode`** |
| `CYLSearchBarMode.Single` | One query in the field (the default). | `CYLSearchBarMode.single` |
| `CYLSearchBarMode.Multiple` | Several searches side by side (iammert `MultiSearchView`): `newSearchButton` starts a search, a completed search becomes an entry in a horizontally scrolling row, with an indicator | `CYLSearchBarMode.multiple` |
| **enum `CYLTextAutocapitalizationType`** | Automatic capitalization of the typed text (iOS `UITextAutocapitalizationType`). | `UITextAutocapitalizationType` (`CYLSearchBarView.autocapitalizationType`, `CYLMultiSearchView.autocapitalizationType`; Android stand-in) |
| `CYLTextAutocapitalizationType.None` | No automatic capitalization. | `UITextAutocapitalizationType.none` |
| `CYLTextAutocapitalizationType.Words` | The first letter of each word. | `UITextAutocapitalizationType.words` |
| `CYLTextAutocapitalizationType.Sentences` | The first letter of each sentence. | `UITextAutocapitalizationType.sentences` |
| `CYLTextAutocapitalizationType.AllCharacters` | Every character. | `UITextAutocapitalizationType.allCharacters` |
| **enum `CYLTextAutocorrectionType`** | Automatic correction of the typed text (iOS `UITextAutocorrectionType`). | `UITextAutocorrectionType` (`CYLSearchBarView.autocorrectionType`; Android stand-in) |
| `CYLTextAutocorrectionType.Default` | The keyboard's default. | `UITextAutocorrectionType.default` |
| `CYLTextAutocorrectionType.No` | No correction. | `UITextAutocorrectionType.no` |
| `CYLTextAutocorrectionType.Yes` | Correction on. | `UITextAutocorrectionType.yes` |
| **interface `CYLSearchBarViewDelegate`** | Events of a `CYLSearchBarView`. | **protocol `CYLSearchBarViewDelegate`** |
| `CYLSearchBarViewDelegate.searchBarViewShouldBeginEditing` | Asks whether a tap may start editing. | `CYLSearchBarViewDelegate.-searchBarViewShouldBeginEditing:` |
| `CYLSearchBarViewDelegate.searchBarViewDidTapWhileNotEditable` | The bar was tapped while `searchBarViewShouldBeginEditing` refused editing. | `CYLSearchBarViewDelegate.-searchBarViewDidTapWhileNotEditable:` |
| `CYLSearchBarViewDelegate.searchBarViewDidBeginEditing` | Editing started. | `CYLSearchBarViewDelegate.-searchBarViewDidBeginEditing:` |
| `CYLSearchBarViewDelegate.searchBarViewDidEndEditing` | Editing ended. | `CYLSearchBarViewDelegate.-searchBarViewDidEndEditing:` |
| `CYLSearchBarViewDelegate.searchBarViewTextDidChange` | The text changed (typing, the clear button, Cancel with `clearsTextOnCancel`). | `CYLSearchBarViewDelegate.-searchBarView:textDidChange:` |
| `CYLSearchBarViewDelegate.searchBarViewSearchButtonClicked` | The keyboard's search key. | `CYLSearchBarViewDelegate.-searchBarViewSearchButtonClicked:` |
| `CYLSearchBarViewDelegate.searchBarViewStopButtonClicked` | The stop button was tapped: the default search button while `isLoading` is true (a web view's `stopLoading`). | `CYLSearchBarViewDelegate.-searchBarViewStopButtonClicked:` |
| `CYLSearchBarViewDelegate.searchBarViewCancelButtonClicked` | Cancel was tapped. | `CYLSearchBarViewDelegate.-searchBarViewCancelButtonClicked:` |
| `CYLSearchBarViewDelegate.searchBarViewNavigationButtonClicked` | The navigation button before the field (`navigationIcon`, `navigationImage`). | `CYLSearchBarViewDelegate.-searchBarViewNavigationButtonClicked:` |
| `CYLSearchBarViewDelegate.searchBarViewBackButtonClicked` | The back button of `showsBackForwardButtons` was tapped (a web view's `goBack`). | `CYLSearchBarViewDelegate.-searchBarViewBackButtonClicked:` |
| `CYLSearchBarViewDelegate.searchBarViewForwardButtonClicked` | The forward button of `showsBackForwardButtons` was tapped (a web view's `goForward`). | `CYLSearchBarViewDelegate.-searchBarViewForwardButtonClicked:` |
| `CYLSearchBarViewDelegate.searchBarViewVoiceButtonClicked` | The voice button (`showsVoiceButton`). | `CYLSearchBarViewDelegate.-searchBarViewVoiceButtonClicked:` |
| `CYLSearchBarViewDelegate.searchBarViewShouldSubmitText` | Asks whether the query may be submitted (the search key, the submit button or `setText(text, true)`). | `CYLSearchBarViewDelegate.-searchBarView:shouldSubmitText:` |
| `CYLSearchBarViewDelegate.searchBarViewDidChangeIconified` | The field opened or closed (`isIconified`). | `CYLSearchBarViewDelegate.-searchBarView:didChangeIconified:` |
| `CYLSearchBarViewDelegate.searchBarViewDidSelectItem` | An appended item was tapped (`CYLSearchBarView.addItem`), like `-tabBar:didSelectItem:` (iOS `-searchBarView:didSelectItem:`). | `CYLSearchBarViewDelegate.-searchBarView:didSelectItem:` |
| `CYLSearchBarViewDelegate.searchBarViewDidCompleteSearch` | `Multiple` mode: a search was completed and became an entry (MultiSearchView `onSearchComplete`). | `CYLSearchBarViewDelegate.-searchBarView:didCompleteSearch:atIndex:` |
| `CYLSearchBarViewDelegate.searchBarViewDidRemoveSearchAtIndex` | `Multiple` mode: a search was removed (MultiSearchView `onSearchItemRemoved`). | `CYLSearchBarViewDelegate.-searchBarView:didRemoveSearchAtIndex:` |
| `CYLSearchBarViewDelegate.searchBarViewDidSelectSearch` | `Multiple` mode: a search was selected by a tap (MultiSearchView `onItemSelected`). | `CYLSearchBarViewDelegate.-searchBarView:didSelectSearch:atIndex:` |
| **enum `CYLSearchBarCancelButtonStyle`** | The look of the Cancel button of `showsCancelButton` (iOS `CYLSearchBarCancelButtonStyle`). | **enum `CYLSearchBarCancelButtonStyle`** |
| **class `CYLSearchBarView`** | A configurable search bar (iOS `CYLSearchBarView`): a rounded field with a magnifier, text and clear button, views of the host inside the field after the text (a camera, a "Search" | **class `CYLSearchBarView`** |
| `CYLSearchBarView.delegate` | Receives the events. | `CYLSearchBarView.delegate` |
| `CYLSearchBarView.textField` | The text field inside the field. | `CYLSearchBarView.textField` |
| `CYLSearchBarView.fieldView` | The rounded field that holds the magnifier, the text and `trailingAccessoryViews`. | `CYLSearchBarView.fieldView` |
| `CYLSearchBarView.searchIconView` | The magnifier at the start of the field (decorative: hidden from TalkBack). | `CYLSearchBarView.searchIconView` |
| `CYLSearchBarView.cancelButton` | The Cancel button after the field (`showsCancelButton`). | `CYLSearchBarView.cancelButton` |
| `CYLSearchBarView.placeholderLabel` | Draws the placeholder, cut off with an ellipsis when it does not fit. | `CYLSearchBarView.placeholderLabel` |
| `CYLSearchBarView.navigationButton` | The button before the field. | `CYLSearchBarView.navigationButton` |
| `CYLSearchBarView.backButton` | The back button before the bar (`showsBackForwardButtons`); taps call `searchBarViewBackButtonClicked`. | `CYLSearchBarView.backButton` |
| `CYLSearchBarView.forwardButton` | The forward button after the bar (`showsBackForwardButtons`); taps call `searchBarViewForwardButtonClicked`. | `CYLSearchBarView.forwardButton` |
| `CYLSearchBarView.showsBackForwardButtons` | Shows the back button on the left and the forward button on the right of the bar (the URL style of a web view's address bar). | `CYLSearchBarView.showsBackForwardButtons` |
| `CYLSearchBarView.canGoBack` | Whether the back button is enabled (a web view's `canGoBack`). | `CYLSearchBarView.canGoBack` |
| `CYLSearchBarView.canGoForward` | Whether the forward button is enabled (a web view's `canGoForward`). | `CYLSearchBarView.canGoForward` |
| `CYLSearchBarView.backForwardButtonStyle` | The look of both buttons: `Flat` (default) or `LiquidGlass`. | `CYLSearchBarView.backForwardButtonStyle` |
| `CYLSearchBarView.voiceButton` | A microphone inside the field, shown while the text is empty; it calls `searchBarViewVoiceButtonClicked`. | `CYLSearchBarView.voiceButton` |
| `CYLSearchBarView.submitButton` | A submit button inside the field, shown while there is text; it submits the query like the search key. | `CYLSearchBarView.submitButton` |
| `CYLSearchBarView.iconButton` | The button shown while `isIconified` is true. | `CYLSearchBarView.iconButton` |
| `CYLSearchBarView.text` | The text of the field. | `CYLSearchBarView.text` |
| `CYLSearchBarView.placeholder` | The placeholder, drawn by `placeholderLabel` and kept as the field's content description for TalkBack. | `CYLSearchBarView.placeholder` |
| `CYLSearchBarView.font` | The typeface of the text, the placeholder and Cancel. | `CYLSearchBarView.font` |
| `CYLSearchBarView.fontSize` | The text size in sp (the iOS font's point size). | `CYLSearchBarView.font` (`UIFont.pointSize`) |
| `CYLSearchBarView.textColor` | The text color. | `CYLSearchBarView.textColor` |
| `CYLSearchBarView.placeholderColor` | The placeholder color. | `CYLSearchBarView.placeholderColor` |
| `CYLSearchBarView.cursorColor` | The color of the text cursor (MaterialSearchView `setCursorDrawable`). | `CYLSearchBarView.cursorColor` |
| `CYLSearchBarView.fieldHeight` | The height of the field in dp; it grows when the text needs more. | `CYLSearchBarView.fieldHeight` |
| `CYLSearchBarView.contentInsets` | The space around the field in dp (left, top, right, bottom). | `CYLSearchBarView.contentInsets` |
| `CYLSearchBarView.fieldBackgroundColor` | The field's background. | `CYLSearchBarView.fieldBackgroundColor` |
| `CYLSearchBarView.fieldCornerRadius` | The field's corner radius in dp; negative makes a capsule. | `CYLSearchBarView.fieldCornerRadius` |
| `CYLSearchBarView.fieldBorderColor` | The field's border color; null draws no border. | `CYLSearchBarView.fieldBorderColor` |
| `CYLSearchBarView.fieldBorderWidth` | The field's border width in dp, used with `fieldBorderColor`. | `CYLSearchBarView.fieldBorderWidth` |
| `CYLSearchBarView.fieldShadowOpacity` | The field's shadow, 0 to 1 (drawn as elevation). | `CYLSearchBarView.fieldShadowOpacity` |
| `CYLSearchBarView.searchIcon` | The magnifier before the text; null shows none, the default of a new bar. | `CYLSearchBarView.searchIcon` |
| `CYLSearchBarView.searchIconLoadProgress` | The progress of a page load, 0 to 1, that animates the search icon: from the start of the load (above 0) to its end (1) the icon plays, and at 0 or 1 it rests as `searchIcon`. | `CYLSearchBarView.searchIconLoadProgress` |
| `CYLSearchBarView.preferredSearchIconEngine` | The animation engine that plays the search icon, one of `CYLSearchIconEngines` ("Lottie", "GIF", "Rive", "PAG", "SVGA"). | `CYLSearchBarView.preferredSearchIconEngine` |
| `CYLSearchBarView.availableSearchIconEngines` | The engines the app loaded (`CYLSearchIconEngines.available`). | `CYLSearchBarView.availableSearchIconEngines` |
| `CYLSearchBarView.resolvedSearchIconEngine` | The engine the icon plays with now (`preferredSearchIconEngine`, or the only one loaded), null when none plays it. | `CYLSearchBarView.resolvedSearchIconEngine` |
| `CYLSearchBarView.searchIconAnimatesFramesWithoutEngine` | Whether, when no engine plays the icon (none loaded, or none named among several), the static `searchIcon` is drawn frame by frame while the page loads. | `CYLSearchBarView.searchIconAnimatesFramesWithoutEngine` |
| `CYLSearchBarView.loadRetryHandler` | UNVERIFIED (static, not compiled): called when the Retry button of the error page of a failed load was tapped (after `CYLSearchPageLoadState.retryStarted()`): the app reloads the p | `CYLSearchBarView.loadRetryHandler` |
| `CYLSearchBarView.bindLoadState` | As `bindLoadState(state)`, and a load progress bar (the `TopBar` HUD of CYLTableViewPlaceHolder) along the top edge of `hudContainer`, the view that wraps the web page, follows the | `CYLSearchBarView.bindLoadState(_:hudContainer:)` |
| `CYLSearchBarView.searchIconTintColor` | The magnifier's tint. | `CYLSearchBarView.searchIconTintColor` |
| `CYLSearchBarView.trailingAccessoryViews` | Views of yours inside the field after the text. | `CYLSearchBarView.trailingAccessoryViews` |
| `CYLSearchBarView.items` | The appended items, in order, after the text and after `trailingAccessoryViews` (like the FlatDesign tab bar's `items`). | `CYLSearchBarView.items` |
| `CYLSearchBarView.itemViews` | The views of `items` (`CYLTagButton`s), in the same order. | `CYLSearchBarView.itemViews` |
| `CYLSearchBarView.itemTintColor` | The icon and title color of every item without its own `tintColor`; null uses the primary text color. | `CYLSearchBarView.itemTintColor` |
| `CYLSearchBarView.searchBarStyle` | The fixed look of the bar. | `CYLSearchBarView.searchBarStyle` |
| `CYLSearchBarView.fieldBackgroundImage` | An image drawn behind the field's content, clipped to its corners. | `CYLSearchBarView.fieldBackgroundImage` |
| `CYLSearchBarView.selectedItem` | The first selected item (a `isSelectable` item that is on), or null. | `CYLSearchBarView.selectedItem` |
| `CYLSearchBarView.selectedIndex` | The index of `selectedItem`, or -1. | `CYLSearchBarView.selectedIndex` |
| `CYLSearchBarView.addItem` | Appends an item after the others. | `CYLSearchBarView.addItem(_:)` |
| `CYLSearchBarView.insertItem` | Inserts an item at an index (clamped to `items`); an item already in a bar moves here. | `CYLSearchBarView.insertItem(_:at:)` |
| `CYLSearchBarView.removeItem` | Removes an item from the bar. | `CYLSearchBarView.removeItem(_:)` |
| `CYLSearchBarView.removeAllItems` | Removes every item. | `CYLSearchBarView.removeAllItems()` |
| `CYLSearchBarView.setItems` | Replaces the items with the ones the maps describe (`CYLSearchBarItem.fromMap`), as the cross-platform bridges send them. | `CYLSearchBarView.setItems(dictionaries:)` |
| `CYLSearchBarView.hasItem` | True when an item of the style was appended (a text "Search" button), like `-hasPlusButton`. | `CYLSearchBarView.hasItem(of:)` |
| `CYLSearchBarView.showsSearchButton` | Whether the bar shows its default search button after the field and the items: true by default (an editing bar and a bar in `Multiple` mode never show it). | `CYLSearchBarView.showsSearchButton` |
| `CYLSearchBarView.searchButtonStyle` | Whether the default search button shows an icon (`Icon`, the default: a filled capsule 28 dp high in the inverse color) or a title (`Text`, opt-in; iOS `searchButtonStyle`). | `CYLSearchBarView.searchButtonStyle` |
| `CYLSearchBarView.searchButtonTitle` | The title of the default search button (also its TalkBack label in the icon style); null is the localized "Search". | `CYLSearchBarView.searchButtonTitle` |
| `CYLSearchBarView.searchButtonImage` | The icon of the default search button in the `Icon` style; null is the core's built-in magnifier. | `CYLSearchBarView.searchButtonImage` |
| `CYLSearchBarView.searchButtonHandler` | Called instead of the default action when the default search button is tapped. | `CYLSearchBarView.searchButtonHandler` |
| `CYLSearchBarView.isLoading` | Whether the page of the field's address is loading: false by default. | `CYLSearchBarView.isLoading` |
| `CYLSearchBarView.selectsAllOnFocus` | Whether the whole text is selected when the field gets the focus, as a browser's address field does, so typing replaces the address: false by default. | `CYLSearchBarView.selectsAllOnFocus` |
| `CYLSearchBarView.isURLField` | Whether the field holds an address; `applyURLFieldInput()` turns it on. | `CYLSearchBarView.isURLField` |
| `CYLSearchBarView.applyURLFieldInput` | The URL field preset, for a field that holds an address: the URL keyboard, no capitalization, no correction, Go as the return key, the whole text selected on focus and Cancel shown | `CYLSearchBarView.applyURLFieldInput()` |
| `CYLSearchBarView.searchButtonItem` | The default search button as an item, for its tint, badge or accessibility identifier. | `CYLSearchBarView.searchButtonItem` |
| `CYLSearchBarView.setSearchButtonLook` | The look of the default search button from plain values, for the cross-platform wrappers: the keys of `CYLSearchBarItem.fromMap` for the look, `badgeValue` and `accessibilityIdenti | `CYLSearchBarView.setSearchButtonLook(_:)` |
| `CYLSearchBarView.applyNavigationFieldStyle` | The navigation field preset (the Discover look), the one look of every search or text field in a navigation bar or page header on every platform (iOS `applyNavigationFieldStyle()`) | `CYLSearchBarView.applyNavigationFieldStyle()` |
| `CYLSearchBarView.applyPreset` | Applies one of the core's looks (iOS `applyPreset(_:)`). | `CYLSearchBarView.applyPreset(_:)` |
| `CYLSearchBarView.saveFieldLook` | Takes the values a preset changes as they are now; calling the result puts them back (for a host whose preset can be taken back: the plain preset is not the look of a new bar, whic | `CYLSearchBarView.saveFieldLook()` |
| `CYLSearchBarView.leadingView` | A view of yours before the field (a back button); it wins over the navigation button. | `CYLSearchBarView.leadingView` |
| `CYLSearchBarView.showsCancelButton` | Shows the Cancel button after the field. | `CYLSearchBarView.showsCancelButton` |
| `CYLSearchBarView.cancelButtonStyle` | The look of the Cancel button: its title (the default) or a cross in a grey circle. | `CYLSearchBarView.cancelButtonStyle` |
| `CYLSearchBarView.searchEngineURLTemplate` | The search engine of `submittedAddress`: a URL with `{query}` for the encoded text. | `CYLSearchBarView.searchEngineURLTemplate` |
| `CYLSearchBarView.submittedAddress` | The address to load for the field's text: a web address is completed, anything else is searched with `searchEngineURLTemplate`. | `CYLSearchBarView.submittedAddress` |
| `CYLSearchBarView.cancelButtonTitle` | The Cancel title. | `CYLSearchBarView.cancelButtonTitle` |
| `CYLSearchBarView.cancelButtonEndsEditing` | Taps on Cancel also end editing. | `CYLSearchBarView.cancelButtonEndsEditing` |
| `CYLSearchBarView.clearsTextOnCancel` | Taps on Cancel also clear the text (lapism `setTextClearOnBackPressed`). | `CYLSearchBarView.clearsTextOnCancel` |
| `CYLSearchBarView.isEditingBar` | Whether the bar is an editing bar (`editingBar`): an edit field in the search bar's look, whose trailing button submits instead of cancelling (iOS `isEditingBar`). | `CYLSearchBarView.isEditingBar` |
| `CYLSearchBarView.editingSubmitHandler` | An editing bar's submit: the trimmed text, when its action button or the action key is tapped (after `searchBarViewShouldSubmitText` and `searchBarViewSearchButtonClicked`). | `CYLSearchBarView.editingSubmitHandler` |
| `CYLSearchBarView.keyboardOverlapHandler` | After `pinToKeyboard`: how far the keyboard covers the container's bottom, in pixels (0 while it is down), on every change; a host uses it to keep its own content above the keyboar | `CYLSearchBarView.keyboardOverlapHandler` |
| `CYLSearchBarView.pinToKeyboard` | — | `CYLSearchBarView.pinToKeyboard(in:)` |
| `CYLSearchBarView.clearsTextOnEndEditing` | Ending editing also clears the text (lapism `setTextClearOnClearFocus`). | `CYLSearchBarView.clearsTextOnEndEditing` |
| `CYLSearchBarView.navigationIcon` | A built-in navigation icon. | `CYLSearchBarView.navigationIcon` |
| `CYLSearchBarView.navigationImage` | A custom navigation icon; it wins over `navigationIcon`. | `CYLSearchBarView.navigationImage` |
| `CYLSearchBarView.navigationAccessibilityLabel` | What TalkBack reads for the navigation button. | `CYLSearchBarView.navigationAccessibilityLabel` |
| `CYLSearchBarView.navigationBackgroundColor` | A circle drawn behind the navigation icon. | `CYLSearchBarView.navigationBackgroundColor` |
| `CYLSearchBarView.navigationShadowOpacity` | The shadow of that circle, 0 to 1 (lapism `setNavigationElevation`). | `CYLSearchBarView.navigationShadowOpacity` |
| `CYLSearchBarView.navigationHandler` | Called on taps on the navigation button, after the delegate. | `CYLSearchBarView.navigationHandler` |
| `CYLSearchBarView.showsVoiceButton` | Shows `voiceButton` while the text is empty. | `CYLSearchBarView.showsVoiceButton` |
| `CYLSearchBarView.voiceImage` | The voice button's icon. | `CYLSearchBarView.voiceImage` |
| `CYLSearchBarView.showsSubmitButton` | Shows `submitButton` while there is text (Android `isSubmitButtonEnabled`). | `CYLSearchBarView.showsSubmitButton` |
| `CYLSearchBarView.submitImage` | The submit button's icon. | `CYLSearchBarView.submitImage` |
| `CYLSearchBarView.clearImage` | The clear button's icon, shown while editing with text. | `CYLSearchBarView.clearImage` |
| `CYLSearchBarView.keyboardType` | The keyboard (an `InputType` class, iOS `keyboardType`). | `CYLSearchBarView.keyboardType` |
| `CYLSearchBarView.returnKeyType` | The action key (an `EditorInfo.IME_ACTION_*`, iOS `returnKeyType`). | `CYLSearchBarView.returnKeyType` |
| `CYLSearchBarView.autocapitalizationType` | Automatic capitalization. | `CYLSearchBarView.autocapitalizationType` |
| `CYLSearchBarView.autocorrectionType` | Automatic correction. | `CYLSearchBarView.autocorrectionType` |
| `CYLSearchBarView.isSecureTextEntry` | Hides the typed characters (Android `inputType="textPassword"`). | `CYLSearchBarView.isSecureTextEntry` |
| `CYLSearchBarView.maximumTextLength` | The longest text a person can type (Android `maxLength`); 0 means no limit. | `CYLSearchBarView.maximumTextLength` |
| `CYLSearchBarView.isIconified` | Shows only a search button instead of the field (Android `SearchView.isIconified`). | `CYLSearchBarView.isIconified` |
| `CYLSearchBarView.iconifiedByDefault` | When true, the field closes back to its icon when editing ends with no text (Android `setIconifiedByDefault`). | `CYLSearchBarView.iconifiedByDefault` |
| `CYLSearchBarView.expansionAnimation` | How the field opens and closes. | `CYLSearchBarView.expansionAnimation` |
| `CYLSearchBarView.iconPosition` | Where `iconButton` sits while iconified; the field opens from there. | `CYLSearchBarView.iconPosition` |
| `CYLSearchBarView.animationDuration` | The length of the opening and closing animations, in seconds. | `CYLSearchBarView.animationDuration` |
| `CYLSearchBarView.mode` | Whether the bar edits one query (`Single`, the default) or several searches side by side (`Multiple`). | `CYLSearchBarView.mode` |
| `CYLSearchBarView.newSearchButton` | In `Multiple` mode, the button at the end: it starts a new search, or completes the one being typed. | `CYLSearchBarView.newSearchButton` |
| `CYLSearchBarView.searches` | The texts of the searches in `Multiple` mode, completed searches first, then the one being typed. | `CYLSearchBarView.searches` |
| `CYLSearchBarView.selectedSearchIndex` | The selected search in `Multiple` mode, or -1 (iOS `NSNotFound`) when there is none. | `CYLSearchBarView.selectedSearchIndex` |
| `CYLSearchBarView.isEditingNewSearch` | True while a new search is being typed in `Multiple` mode. | `CYLSearchBarView.isEditingNewSearch` |
| `CYLSearchBarView.minimumTextLength` | A search shorter than this is dropped by `completeSearch`. | `CYLSearchBarView.minimumTextLength` |
| `CYLSearchBarView.searchIndicatorColor` | The color of the indicator under the selected search and of `newSearchButton`. | `CYLSearchBarView.searchIndicatorColor` |
| `CYLSearchBarView.unselectedSearchAlpha` | The opacity of the searches that are not selected. | `CYLSearchBarView.unselectedSearchAlpha` |
| `CYLSearchBarView.searchFieldWidth` | The width of the field of a new search, in dp. | `CYLSearchBarView.searchFieldWidth` |
| `CYLSearchBarView.newSearchImage` | The icon of `newSearchButton`. | `CYLSearchBarView.newSearchImage` |
| `CYLSearchBarView.removeSearchImage` | The icon of the remove button on the selected search. | `CYLSearchBarView.removeSearchImage` |
| `CYLSearchBarView.beginNewSearch` | Starts a new search and shows the keyboard (MultiSearchView `search`). | `CYLSearchBarView.beginNewSearch()` |
| `CYLSearchBarView.completeSearch` | Completes the search being typed: it becomes the selected search, or is dropped when shorter than `minimumTextLength`. | `CYLSearchBarView.completeSearch()` |
| `CYLSearchBarView.addSearch` | Adds a completed search without typing it and selects it. | `CYLSearchBarView.addSearch(_:)` |
| `CYLSearchBarView.selectSearch` | Selects a search, like a tap on it. | `CYLSearchBarView.selectSearch(at:)` |
| `CYLSearchBarView.removeSearch` | Removes a search, like a tap on its remove button. | `CYLSearchBarView.removeSearch(at:)` |
| `CYLSearchBarView.dismissesKeyboardOnOutsideTouch` | Whether a touch anywhere in the window outside this bar (a tap, or the start of a scroll or drag in any container) hides the keyboard while the field is editing (iOS `dismissesKeyb | `CYLSearchBarView.dismissesKeyboardOnOutsideTouch` |
| `CYLSearchBarView.focusesOnAppear` | Whether the field takes focus (and the soft keyboard shows) every time the bar appears on screen, like a `viewDidAppear`: the first time its page is entered, after a tab switch or  | `CYLSearchBarView.focusesOnAppear` |
| `CYLSearchBarView.pageDepth` | The depth of the page that holds the bar: 0 is a first-level page (a root tab, the first page of a stack), 1 or more a second-level or deeper page. | `CYLSearchBarView.pageDepth` |
| `CYLSearchBarView.isOnSecondLevelOrDeeperPage` | True on a second-level or deeper page: `pageDepth` above 0, else the fragment back stack has entries. | `CYLSearchBarView.isOnSecondLevelOrDeeperPage` |
| `CYLSearchBarView.isActive` | Whether the bar is being edited (the field has the focus): the "active" state of `textFieldMarginsProvider`, `cancelButtonMarginsProvider` and `centersPlaceholder` (iOS: the search | `CYLSearchBarView.isActive` |
| `CYLSearchBarView.centersPlaceholder` | Draws the placeholder (and the magnifier) in the middle of the field while the bar is not being edited and the text is empty, and at the start otherwise (QMUI `qmui_centerPlacehold | `CYLSearchBarView.centersPlaceholder` |
| `CYLSearchBarView.textFieldMargins` | The space around the field in dp (left, top, right, bottom) on top of `contentInsets`, in both states. | `CYLSearchBarView.textFieldMargins` |
| `CYLSearchBarView.textFieldMarginsProvider` | The field's margins in dp for each state: the bar and whether it is active (iOS `textFieldMarginsProvider`). | `CYLSearchBarView.textFieldMarginsProvider` |
| `CYLSearchBarView.cancelButtonMargins` | The space around the Cancel button in dp (left, top, right, bottom) on top of the 8 dp gap. | `CYLSearchBarView.cancelButtonMarginsProvider` |
| `CYLSearchBarView.cancelButtonMarginsProvider` | Cancel's margins in dp for each state (iOS `cancelButtonMarginsProvider`), see `cancelButtonMargins`. | `CYLSearchBarView.cancelButtonMarginsProvider` |
| `CYLSearchBarView.cancelButtonFont` | The typeface of the Cancel button. | `CYLSearchBarView.cancelButtonFont` |
| `CYLSearchBarView.cancelButtonFontSize` | The text size of the Cancel button in sp, the size half of iOS `cancelButtonFont` (a `UIFont` has both). | `CYLSearchBarView.cancelButtonFont` (`UIFont.pointSize`) |
| `CYLSearchBarView.showsCancelButtonWhenEditing` | Shows Cancel while the bar is being edited, as a `UISearchBar` does in a search (also when `showsCancelButton` is false). | `CYLSearchBarView.showsCancelButtonWhenEditing` |
| `CYLSearchBarView.tintColor` | The color of Cancel and of the cursor (iOS `tintColor`). | `CYLSearchBarView.tintColor` |
| `CYLSearchBarView.showsLeadingView` | Whether the view before the field (`leadingView`, or the navigation button) is shown (iOS `showsLeadingView`). | `CYLSearchBarView.showsLeadingView` |
| `CYLSearchBarView.showsTrailingAccessoryViews` | Whether `trailingAccessoryViews` are shown (iOS `showsTrailingAccessoryViews`). | `CYLSearchBarView.showsTrailingAccessoryViews` |
| `CYLSearchBarView.leadingAccessoryView` | The same view as `leadingView` (QMUI `qmui_leftAccessoryView`). | `CYLSearchBarView.leadingAccessoryView` |
| `CYLSearchBarView.showsLeadingAccessoryView` | The same flag as `showsLeadingView`. | `CYLSearchBarView.showsLeadingAccessoryView` |
| `CYLSearchBarView.leadingAccessoryViewMargins` | The space around the view before the field in dp (left, top, right, bottom), as padding of its slot. | `CYLSearchBarView.leadingViewMargins` |
| `CYLSearchBarView.trailingAccessoryView` | The first of `trailingAccessoryViews` (QMUI `qmui_rightAccessoryView`); setting it makes it the only one. | `CYLSearchBarView.trailingAccessoryView` |
| `CYLSearchBarView.showsTrailingAccessoryView` | The same flag as `showsTrailingAccessoryViews`. | `CYLSearchBarView.showsTrailingAccessoryView` |
| `CYLSearchBarView.trailingAccessoryViewMargins` | The space around each of `trailingAccessoryViews` in dp (left, top, right, bottom), on top of the 8 dp gap. | `CYLSearchBarView.trailingAccessoryViewsMargins` |
| `CYLSearchBarView.usedAsTableHeaderView` | Whether the bar is a list's header item (QMUI `qmui_usedAsTableHeaderView`). | `CYLSearchBarView.usedAsTableHeaderView` |
| `CYLSearchBarView.alwaysEnablesCancelButton` | Whether the Cancel button stays enabled while the field is not being edited (QMUI `qmui_alwaysEnableCancelButton`). | `CYLSearchBarView.alwaysEnablesCancelButton` |
| `CYLSearchBarView.backgroundView` | The view that draws the bar's background (QMUI `qmui_backgroundView`): the bar itself, whose `background` is the bar's image, color and border (`CYLSearchBarAppearance.barBackgroun | `CYLSearchBarView.backgroundView` |
| `CYLSearchBarView.scopeButtonTitles` | The titles of the scope bar under the field (iOS `UISearchBar.scopeButtonTitles`); empty (the default) has none. | `CYLSearchBarView.scopeButtonTitles` |
| `CYLSearchBarView.segmentedControl` | The scope bar, a segmented `RadioGroup` under the field (QMUI `qmui_segmentedControl`); null without `scopeButtonTitles`. | `CYLSearchBarView.segmentedControl` |
| `CYLSearchBarView.appearanceStyle` | The merged default style (iOS `appearanceStyle`): applying it sets the properties it covers; a property set after it wins. | `CYLSearchBarView.appearanceStyle` |
| `CYLSearchBarView.applyDefaultAppearance` | Applies `CYLSearchBarAppearance.defaultAppearance` (iOS `applyDefaultAppearance`). | `CYLSearchBarView.applyDefaultAppearance()` |
| `CYLSearchBarView.setShowsLeadingView` | Shows or hides the view before the field, with an animation when `animated` is true (iOS `setShowsLeadingView(_:animated:)`). | `CYLSearchBarView.setShowsLeadingView(_:animated:)` |
| `CYLSearchBarView.setShowsTrailingAccessoryViews` | Shows or hides `trailingAccessoryViews`, with an animation when `animated` is true (iOS `setShowsTrailingAccessoryViews(_:animated:)`). | `CYLSearchBarView.setShowsTrailingAccessoryViews(_:animated:)` |
| `CYLSearchBarView.setShowsLeadingAccessoryView` | The same as `setShowsLeadingView`. | `CYLSearchBarView.setShowsLeadingAccessoryView(_:animated:)` |
| `CYLSearchBarView.setShowsTrailingAccessoryView` | The same as `setShowsTrailingAccessoryViews`. | `CYLSearchBarView.setShowsTrailingAccessoryView(_:animated:)` |
| `CYLSearchBarView.setShowsCancelButton` | Shows or hides Cancel, with an animation when `animated` is true (iOS `setShowsCancelButton(_:animated:)`). | `CYLSearchBarView.setShowsCancelButton(_:animated:)` |
| `CYLSearchBarView.setText` | Sets the text and, when `submit` is true and the text is not empty, submits it as if the search key were tapped (MaterialSearchView `setQuery`, lapism `setTextQuery`). | `CYLSearchBarView.setText(_:submit:)` |
| `CYLSearchBarView.submit` | Submits the current text: asks `searchBarViewShouldSubmitText`, then calls `searchBarViewSearchButtonClicked`. | `CYLSearchBarView.submit()` |
| `CYLSearchBarView.submitFromKeyboard` | What the keyboard's search key does: `submit()`, and on an editing bar also `editingSubmitHandler` with the trimmed text. | `CYLSearchBarView.submitFromKeyboard()` |
| `CYLSearchBarView.showKeyboard` | Starts editing and shows the keyboard. | `CYLSearchBarView.showKeyboard()` |
| `CYLSearchBarView.hideKeyboard` | Ends editing and hides the keyboard. | `CYLSearchBarView.hideKeyboard()` |
| `CYLSearchBarView.setIconified` | Opens or closes the field, with `expansionAnimation` when `animated` is true. | `CYLSearchBarView.setIconified(_:animated:)` |
| `CYLSearchBarView.embedInToolbar` | Puts this bar into `toolbar` as a custom view that FILLS the space between the navigation icon (the back arrow) and the end of the toolbar: the core sizes it (match parent width in | `CYLSearchNavigationBar.embedInNavigationBar(of:)` |
| `CYLSearchBarView.backButtonProgress` | How far the back button is in, 0 (first-level page: no back button, the bar fills the whole width) to 1 (second-level page: the back button at the start, the bar narrowed). | `CYLSearchBarView.backButtonProgress` |
| `CYLSearchBarView.isBackButtonShown` | True while the back button is fully in (`backButtonProgress` is 1). | `CYLSearchBarView.isBackButtonShown` |
| `CYLSearchBarView.backButtonHandler` | Called when the back button is tapped. | `CYLSearchBarView.navigationHandler` |
| `CYLSearchBarView.backButtonDrawable` | The back button's drawable. | `CYLSearchBarView.navigationImage` |
| `CYLSearchBarView.onFirstLevelTap` | Makes this bar the push trigger of a first-level page (the default behaviour of a navigation-embedded bar, iOS `onFirstLevelTap`): a tap on the field (not on its items or the searc | `CYLSearchBarView.onFirstLevelTap` |
| `CYLSearchBarView.pushesOnTap` | True when `onFirstLevelTap` is set and no back button is shown, so a tap on the field pushes. | `CYLSearchBarView.pushesOnTap` |
| `CYLSearchBarView.respectsSafeArea` | Follows the system safe area (system bars and display cutout at the left and right) with the toolbar's padding when the bar is in a toolbar, so the whole bar fills the width inside | N/A: a `UINavigationBar` always lays its title view out inside the safe area; there is nothing to switch |
| `CYLSearchBarView.showBackButton` | Brings the back button in (iOS `showBackButton(animated:)`): the navigation icon fades and slides in at the start of the toolbar while the bar's start inset and width follow, 0.25  | `CYLSearchBarView.showBackButton(animated:)` |
| `CYLSearchBarView.hideBackButton` | Takes the back button out (iOS `hideBackButton(animated:)`), the reverse of `showBackButton`: the bar's width back to full. | `CYLSearchBarView.hideBackButton(animated:)` |
| `CYLSearchBarView.goBack` | Does what a tap on the back arrow does (iOS `goBack()`, the React Native `goBack` command): while the arrow is shown it slides out first, then the back-button tap callback runs; wi | `CYLSearchBarView.goBack()` |
| `CYLSearchBarView.setBackButtonProgress` | Sets the back button's progress by hand, 0 to 1, for an interactive gesture (predictive back drives it with the gesture's progress); `showBackButton` / `hideBackButton` finish it. | `CYLSearchBarView.backButtonProgress` (the setter; a value between 0 and 1 slides the arrow) |
| `CYLSearchBarView.backPressedCallback` | A back-press callback for the second-level page of this bar (iOS: the interactive pop): with predictive back the back button and the bar's width follow the gesture, a cancel brings | N/A: the interactive pop of `UINavigationController` is the back gesture; the bar follows it through `backButtonProgress`, `showBackButton` and `hideBackButton` |
| `CYLSearchBarView.performFirstLevelTap` | What a tap on the first-level field does (also for a test or an accessibility action): `showBackButton(true)`, then `onFirstLevelTap`. | `CYLSearchBarView.performFirstLevelTap()` |
| `CYLSearchBarView.embedsInToolbar` | True once `embedInToolbar` put this bar into a toolbar. | `CYLSearchBarView.isEmbeddedInNavigationBar` |
| `CYLSearchBarView.embedsInNavigationBar` | Whether a bar placed directly in an activity's content moves to the toolbar when it is attached (iOS `embedsInNavigationBar`). | `CYLSearchBarView.embedsInNavigationBar` |
| **enum `CYLSearchBarItemStyle`** | How an item appended to a search bar looks (iOS `CYLSearchBarItemStyle`). | **enum `CYLSearchBarItemStyle`** |
| `CYLSearchBarItemStyle.Icon` | An icon button with a 36 dp touch area (a camera, a filter). | `CYLSearchBarItemStyle.icon` |
| `CYLSearchBarItemStyle.Divider` | A thin vertical line between two items; it takes no taps and TalkBack skips it. | `CYLSearchBarItemStyle.divider` |
| `CYLSearchBarItemStyle.Text` | A text button (a "Search" button); an image, when set, comes before the title. | `CYLSearchBarItemStyle.text` |
| **enum `CYLSearchBarSearchButtonStyle`** | What the default search button of a bar shows (iOS `CYLSearchBarSearchButtonStyle`). | **enum `CYLSearchBarSearchButtonStyle`** |
| `CYLSearchBarSearchButtonStyle.Text` | A title, the localized "Search" by default (`searchButtonTitle` changes it). | `CYLSearchBarSearchButtonStyle.text` |
| `CYLSearchBarSearchButtonStyle.Icon` | An icon in a filled capsule, the core's built-in magnifier by default (`searchButtonImage` changes it). | `CYLSearchBarSearchButtonStyle.icon` |
| **enum `CYLSearchBarStyle`** | The fixed look of the whole bar (iOS `CYLSearchBarStyle`): the field stays, the items are appended after its text. | **enum `CYLSearchBarStyle`** |
| `CYLSearchBarStyle.Plain` | The field as configured by its own properties (the default; nothing is changed). | `CYLSearchBarStyle.plain` |
| `CYLSearchBarStyle.Bordered` | A capsule with a 1 dp outline on the surface color, the field and its items inside one outline. | `CYLSearchBarStyle.bordered` |
| **enum `CYLSearchBarItemState`** | The item states for text attributes (iOS `UIControlState`). | `UIControl.State` (`CYLSearchBarItem.setTitleTextAttributes(_:for:)`; Android stand-in) |
| `CYLSearchBarItemState.Normal` | Enabled and not selected. | `UIControl.State.normal` |
| `CYLSearchBarItemState.Selected` | Selected (`isSelected`). | `UIControl.State.selected` |
| `CYLSearchBarItemState.Disabled` | Disabled (`isEnabled` false). | `UIControl.State.disabled` |
| **class `CYLSearchBarItemTextAttributes`** | Title or badge text attributes (iOS `NSAttributedString` attributes): a color in ARGB, a size in sp, a typeface. | `[NSAttributedString.Key: Any]` (`CYLSearchBarItem.setTitleTextAttributes(_:for:)`, `setBadgeTextAttributes(_:for:)`; Android stand-in) |
| **class `CYLSearchBarItem`** | One element after the text of a `CYLSearchBarView`: a model independent of its view (iOS `CYLSearchBarItem`, like `CYLFlatDesignTabBarItem`). | **class `CYLSearchBarItem`** |
| **object `CYLSearchIconEngines`** | The animation engines that can play the animated search icon, by the type names of CYLAnimatedItem (iOS `CYLSearchIconEngines`). | **class `CYLSearchIconEngines`** |
| `CYLSearchIconEngines.lottie` | The Lottie engine (a `.json` or `.lottie` file). | `CYLSearchIconEngines.lottie` |
| `CYLSearchIconEngines.gif` | The GIF engine. | `CYLSearchIconEngines.gif` |
| `CYLSearchIconEngines.rive` | The Rive engine (`CYLSearchIcon.riv`: artboard `SEARCH`, state machine `SEARCH_Interactivity`, input `active`). | `CYLSearchIconEngines.rive` |
| `CYLSearchIconEngines.pag` | The PAG engine. | `CYLSearchIconEngines.pag` |
| `CYLSearchIconEngines.svga` | The SVGA engine. | `CYLSearchIconEngines.svga` |
| `CYLSearchIconEngines.all` | Every engine type, in the order the bar prefers one when the app names none and only one is in the build. | `CYLSearchIconEngines.all` |
| `CYLSearchIconEngines.available` | The engines the app loaded: those whose animation library is in the app (`CYLAnimationEngines.isAvailable`); GIF is decoded by the platform, so it is always in the list. | `CYLSearchIconEngines.available` |
| `CYLSearchIconEngines.resolve` | What the bar plays with: `preferred` when it is loaded; else the only engine besides GIF (GIF is built in, not a loaded library, so it plays only when named); else null (none, or s | `CYLSearchIconEngines.resolve` |
| **class `CYLSearchListView`** | A list screen with a built-in search bar (iOS `CYLSearchTableViewController`; QMUI `QMUICommonTableViewController` with `shouldShowSearchBar`): a `RecyclerView` whose first item is | **class `CYLSearchTableViewController`** |
| `CYLSearchListView.recyclerView` | The list (iOS `tableView`). | `CYLSearchTableViewController.tableView` (`UITableViewController.tableView`) |
| `CYLSearchListView.searchBarView` | The search bar, the first item of the list (iOS `searchBar`). | `CYLSearchTableViewController.searchBar` |
| `CYLSearchListView.searchView` | The search page that opens over the list when the bar is tapped (iOS `searchController`). | `CYLSearchTableViewController.searchController` |
| `CYLSearchListView.adapter` | The rows between the bar and the room below them. | N/A: the rows come from the `UITableViewDataSource` of `CYLSearchTableViewController.tableView` |
| `CYLSearchListView.showsSearchBar` | Shows the bar as the first item of the list (iOS `showsSearchBar`). | `CYLSearchTableViewController.showsSearchBar` |
| `CYLSearchListView.hidesSearchBarInitially` | Scrolls the bar out when the list first shows rows, and again after `hideEmptyView` (iOS `hidesSearchBarInitially`); a pull down or a drag reveals it. | `CYLSearchTableViewController.hidesSearchBarInitially` |
| `CYLSearchListView.hidesSearchBarWhenEmptyViewShowing` | Removes the bar from the list while `showEmptyView`'s placeholder shows, and puts it back after (iOS `hidesSearchBarWhenEmptyViewShowing`, QMUI #128). | `CYLSearchTableViewController.hidesSearchBarWhenEmptyViewShowing` |
| `CYLSearchListView.opensSearchViewOnTap` | A tap on the bar opens `searchView` instead of editing the bar in place. | `CYLSearchTableViewController.opensSearchViewOnTap` |
| `CYLSearchListView.snapsHeaderSearchBar` | Settles the bar fully shown or fully hidden when scrolling ends, and keeps room below the last row so a short list can scroll the bar out (iOS `snapsHeaderSearchBar`, I4). | `CYLSearchListView.snapsHeaderSearchBar` |
| `CYLSearchListView.isEmptyViewShowing` | True while `showEmptyView` has its placeholder over the list (iOS `isEmptyViewShowing`). | `CYLSearchTableViewController.isEmptyViewShowing` |
| `CYLSearchListView.footerHeight` | The height of the room below the last row, in pixels: the part of the bar that a short list could not scroll out. | `CYLSearchTableViewController.footerHeight` |
| `CYLSearchListView.searchBarHiddenHeight` | The part of the bar that is out of sight above the list, in pixels: 0 fully shown, the bar's height fully hidden. | `CYLSearchTableViewController.searchBarHiddenHeight` |
| `CYLSearchListView.setUpSearchBar` | Called once, when the list is first attached to a window, after the default setup of `searchBarView` (appearance, Cancel, tap to open `searchView`): override it to configure the ba | `CYLSearchTableViewController.setUpSearchBar()` |
| `CYLSearchListView.updateResultsForSearchString` | Called on every text change of `searchView`, also with "" (iOS `searchController(_:updateResultsFor:)`, QMUI `searchController:updateResultsForSearchString:`): override it to fill  | `CYLSearchTableViewController.searchController(_:updateResultsFor:)` |
| `CYLSearchListView.settleSearchBar` | Settles the bar: when it is half scrolled out, scrolls the list until it is fully shown, or fully hidden once more than half of it is out (QMUI #1160). | `CYLSearchTableViewController.settleSearchBar()` |
| `CYLSearchListView.showEmptyView` | Puts CYLTableViewPlaceHolder's "no results" placeholder over the list, with a title, an optional detail and an optional button (iOS `showEmptyView`); the bar leaves the list when ` | `CYLSearchTableViewController.showEmptyView(text:detailText:)` |
| `CYLSearchListView.hideEmptyView` | Removes the placeholder; the bar comes back hidden when `hidesSearchBarInitially` is true. | `CYLSearchTableViewController.hideEmptyView()` |
| **class `CYLSearchLoadErrorPage`** | UNVERIFIED (static, not compiled: written without a Gradle run; the CI `android` job compiles it). | **class `CYLSearchLoadErrorPage`** |
| `CYLSearchLoadErrorPage.retryHandler` | Called after the Retry action started the retry; the app reloads the page here. | `CYLSearchLoadErrorPage.retryHandler` |
| `CYLSearchLoadErrorPage.scenario` | The error page's view while it shows, else null: the placeholder with the failure's description and address as detail. | `CYLSearchLoadErrorPage.scenario` |
| `CYLSearchLoadErrorPage.isShowing` | Whether the error page shows now. | `CYLSearchLoadErrorPage.isShowing` |
| `CYLSearchLoadErrorPage.stop` | Stops following the state and removes the error page. | `CYLSearchLoadErrorPage.stop()` |
| **class `CYLSearchLoadProgressHUD`** | Shows the load of a page as a thin bar along the top edge of `container` (the view that wraps the web page): it fills with the state's progress while a page loads and ends when the | **class `CYLSearchLoadProgressHUD`** |
| `CYLSearchLoadProgressHUD.hud` | The HUD that draws the bar (`progressStyle` is `TopBar`): set its `topBarHeight` to restyle it. | `CYLSearchLoadProgressHUD.hud` |
| `CYLSearchLoadProgressHUD.stop` | Stops following the state and ends the bar. | `CYLSearchLoadProgressHUD.stop()` |
| **class `CYLSearchNavigationBar`** | A toolbar the core creates for a screen that has none, holding the search bar in the space the navigation icon leaves (iOS `CYLSearchNavigationBar`, a `UINavigationBar` holding the | **class `CYLSearchNavigationBar`** |
| `CYLSearchNavigationBar.backHandler` | Called when the back button is tapped (a bar made with `showsBackButton`); the bar itself never navigates, the host decides (a Flutter route pops, a React Native screen closes). | `CYLSearchNavigationBar.backHandler` |
| **enum `CYLSearchBarPreset`** | The looks of a search bar the core ships, one per tab of the example (`CYLSearchBarView.applyPreset`); the same names on every platform (iOS `CYLSearchBarPreset`). | **enum `CYLSearchBarPreset`** |
| **object `CYLSearchPageLifecycle`** | UNVERIFIED (static, not compiled). | **class `CYLSearchPageLifecycle`** |
| `CYLSearchPageLifecycle.onPageDealloc` | Calls `teardown` once after `page` is collected; returns the identifier for `cancelTeardown`. | `CYLSearchPageLifecycle.onPageDealloc(_:teardown:)` |
| `CYLSearchPageLifecycle.cancelTeardown` | Cancels the teardown that `onPageDealloc` returned `identifier` for; false when it already ran or was cancelled. | `CYLSearchPageLifecycle.cancelTeardown(_:identifier:)` |
| `CYLSearchPageLifecycle.runPending` | The watcher's callback: runs the teardown of `identifier` if it is still pending, at most once. | TODO |
| **class `CYLSearchPageLoadCoordinator`** | Drives what a page shows while it loads, together: the address field (`CYLSearchBarView`: its text, its stop button, its back and forward buttons), the progress (CYLTableViewPlaceH | TODO |
| **enum `CYLSearchPageLoadPhase`** | Where the load of a page stands (`CYLSearchPageLoadState.phase`). | **enum `CYLSearchPageLoadPhase`** |
| `CYLSearchPageLoadPhase.Idle` | No page: nothing was loaded yet, or the page was left. | `CYLSearchPageLoadPhase.idle` |
| `CYLSearchPageLoadPhase.Loading` | A page is loading. | `CYLSearchPageLoadPhase.loading` |
| `CYLSearchPageLoadPhase.Finished` | The page finished loading. | `CYLSearchPageLoadPhase.finished` |
| `CYLSearchPageLoadPhase.Failed` | The page could not be loaded. | `CYLSearchPageLoadPhase.failed` |
| **class `CYLSearchPageLoadState`** | The state machine of a page load, without views: `CYLSearchPageLoadCoordinator` feeds it the events of a page and shows what it says. | **class `CYLSearchPageLoadState`** |
| `CYLSearchPageLoadState.phase` | Where the load stands. | `CYLSearchPageLoadState.phase` |
| `CYLSearchPageLoadState.addChangeObserver` | Calls `handler`, on the thread of the event, after `phase` or `progress` changed. | `CYLSearchPageLoadState.addChangeObserver(_:)` |
| `CYLSearchPageLoadState.removeChangeObserver` | Stops the calls of the observer that `addChangeObserver` returned `token` for. | `CYLSearchPageLoadState.removeChangeObserver(_:)` |
| `CYLSearchPageLoadState.url` | The address of the page that loads, is shown or failed; null before the first page and after the page was left. | `CYLSearchPageLoadState.url` |
| `CYLSearchPageLoadState.progress` | The load progress, 0 to 1. | `CYLSearchPageLoadState.progress` |
| `CYLSearchPageLoadState.failureDescription` | The description of the failure while `phase` is `Failed`, else null. | `CYLSearchPageLoadState.failureDescription` |
| `CYLSearchPageLoadState.isRefreshing` | True from a pull to refresh until the page finishes, fails or is left. | `CYLSearchPageLoadState.isRefreshing` |
| `CYLSearchPageLoadState.isLoading` | Whether the field shows its stop button: a page is loading. | `CYLSearchPageLoadState.isLoading` |
| `CYLSearchPageLoadState.showsProgress` | Whether the progress shows: a page is loading, is not at the end yet, and no pull to refresh shows its own indicator. | `CYLSearchPageLoadState.showsProgress` |
| `CYLSearchPageLoadState.showsFailure` | Whether the error page shows. | `CYLSearchPageLoadState.showsFailure` |
| **object `CYLSearchResources`** | Images and localized strings of this library (iOS `CYLSearchResources`, the `CYLSearchViewController.bundle`). | **class `CYLSearchResources`** |
| `CYLSearchResources.resourceBundle` | The resources that hold the images and strings (iOS `resourceBundle`): the app's resources, which include this library's. | `CYLSearchResources.resourceBundle` |
| `CYLSearchResources.observeHistoryDidChange` | Calls `listener` after the history of `cache` changed (iOS `historyDidChangeNotification`): a query was added or removed, or the history cleared, whoever changed it. | `CYLSearchResources.historyDidChangeNotification` |
| `CYLSearchResources.suggestionCache` | The built-in store of submitted queries (database, `SharedPreferences` or file, newest first, no duplicates) that `CYLSearchView` uses, for other screens; null for the policy none  | `CYLSearchResources.suggestionCache(policy:name:)` |
| `CYLSearchResources.imagePNGData` | The image of [imageNamed] drawn at its own size and encoded as PNG, for a host that sends plain values (the Flutter and React Native packages); null when the image is missing or ha | `CYLSearchResources.imagePNGData(named:)` |
| `CYLSearchResources.imageNamed` | An image of this library by its iOS name ("CYLSearchNoResults"), or null (logged) when it is missing. | `CYLSearchResources.image(named:)` |
| `CYLSearchResources.localizedString` | The text of `key` in the language the app shows, English when the key has no translation, or the key itself (logged) when it is missing everywhere. | `CYLSearchResources.localizedString(forKey:)` |
| **enum `CYLSearchSuggestionCachePolicy`** | Where the suggestion cache keeps the submitted queries (iOS `CYLSearchSuggestionCachePolicy`). | **enum `CYLSearchSuggestionCachePolicy`** |
| `CYLSearchSuggestionCachePolicy.None` | No cache: the suggestion list shows only `suggestions`. | `CYLSearchSuggestionCachePolicy.none` |
| `CYLSearchSuggestionCachePolicy.Database` | A SQLite database in the app's database folder (the local cache, the default). | `CYLSearchSuggestionCachePolicy.database` |
| `CYLSearchSuggestionCachePolicy.UserDefaults` | `SharedPreferences` (iOS `NSUserDefaults`). | `CYLSearchSuggestionCachePolicy.userDefaults` |
| `CYLSearchSuggestionCachePolicy.SandboxFile` | A JSON file in the app's files folder (the sandbox). | `CYLSearchSuggestionCachePolicy.sandboxFile` |
| **class `CYLSearchMirroredSuggestionCache`** | A [CYLSearchSuggestionCache] for a store that cannot answer at once, such as one written in Dart or JavaScript: it keeps a copy of the queries, which the list reads, and reports ev | **class `CYLSearchMirroredSuggestionCache`** |
| `CYLSearchMirroredSuggestionCache.replace` | Takes the list of the store behind this one, newest first, and tells the screens that show it to list it again, also when it equals the copy (a change made through this cache reach | `CYLSearchMirroredSuggestionCache.replace(_:)` |
| **interface `CYLSearchSuggestionCache`** | A store of submitted queries, newest first (iOS `CYLSearchSuggestionCache`). | **protocol `CYLSearchSuggestionCache`** |
| `CYLSearchSuggestionCache.cachedQueries` | The cached queries, newest first. | `CYLSearchSuggestionCache.cachedQueries` |
| `CYLSearchSuggestionCache.addQuery` | Adds `query` at the front; an equal query already cached moves to the front instead of being repeated. | `CYLSearchSuggestionCache.addQuery` |
| `CYLSearchSuggestionCache.removeQuery` | Removes `query`. | `CYLSearchSuggestionCache.removeQuery` |
| `CYLSearchSuggestionCache.removeAllQueries` | Removes every cached query. | `CYLSearchSuggestionCache.removeAllQueries` |
| **object `CYLSearchTagListHeader`** | The built-in look of a tag list section header (docs/animated-icon-component.md, "Refresh, hot data and navigation bar contract", A): the refresh action is an icon, never the three | **class `CYLSearchTagListHeader`** |
| `CYLSearchTagListHeader.refreshImage` | The refresh icon, the Material "refresh" icon of this library (iOS `refreshImage`, the SF Symbol "arrow.clockwise"). | `CYLSearchTagListHeader.refreshImage` |
| `CYLSearchTagListHeader.applyRefreshIcon` | Puts the refresh icon on the More button of the header of `style` (`CYLMenuStyle.moreButtonImage`). | `CYLSearchTagListHeader.applyRefreshIcon(to:)` |
| `CYLSearchTagListHeader.refreshLabel` | The localized accessibility label of the refresh icon, for `menuAccessibilityLabelForMoreButtonInSection`. | `CYLSearchTagListHeader.refreshAccessibilityLabel` |
| **object `CYLSearchTagListStyle`** | The search bar core's default style of a tag list, the look of the iOS example's recent searches and discover topics: capsule tags with a light border, a bold section header, one 1 | **class `CYLSearchTagListStyle`** |
| `CYLSearchTagListStyle.CAPSULE_CORNER_RADIUS` | The corner radius of a capsule: the corners are as round as the tag's height allows (ClassifyMenu limits a radius to half the height). | `CYLAnimatedItemCornerRadiusCapsule` (CYLAnimatedItem, 1000) |
| `CYLSearchTagListStyle.TAG_CONTENT_HORIZONTAL_INSET` | The default horizontal inner inset of a tag, in dp (the iOS 14 of a drawn Liquid Glass tag), on the list and the grid style. | `CYLSearchTagListStyle.tagContentHorizontalInset` |
| `CYLSearchTagListStyle.tagCornerRadius` | The corner radius of every tag, in dp. | `CYLSearchTagListStyle.tagCornerRadius` |
| `CYLSearchTagListStyle.styleCustomizer` | Called with the style after the defaults are set, to change any value of it. | `CYLSearchTagListStyle.styleCustomizer` |
| `CYLSearchTagListStyle.tagBackgroundStyle` | The background of every tag, handed to CollectionViewClassifyMenu's `CYLMenuStyle.backgroundStyle`: flat by default (the tag's own colors), Liquid Glass for the glass background (f | `CYLSearchTagListStyle.tagBackgroundStyle` |
| `CYLSearchTagListStyle.applyDefaults` | Sets the defaults on `style`: white tags with a 1 dp light border and `tagCornerRadius`, 17 sp text, 36 dp high, 12 dp apart, a 16 dp section inset and a bold 20 sp section header, | `CYLSearchTagListStyle.applyDefaults(to:)` |
| `CYLSearchTagListStyle.applyDefaultStyle` | Sets the defaults on `list`'s style (a copy, so the list's other values stay), and the refresh icon of its header (`CYLSearchTagListHeader`; iOS `applyDefaultStyle(to:)`). | `CYLSearchTagListStyle.applyDefaultStyle(to:)` |
| `CYLSearchTagListStyle.applyBackgroundStyle` | Sets the background of every tag of `list` by name (iOS `applyBackgroundStyle(named:to:)`): "liquidGlass" (any case) is Liquid Glass, any other name, "" and "flat" too, is flat. | `CYLSearchTagListStyle.applyBackgroundStyle(named:to:)` |
| `CYLSearchTagListStyle.backgroundStyleNamed` | The background style for `name`: Liquid Glass for "liquidGlass" (any case), flat for any other name. | `CYLSearchTagListStyle.backgroundStyle(named:)` |
| `CYLSearchTagListStyle.applyGrid` | Turns `style` (made by `CYLMenuStyle.gridStyleWithNumberOfItemsPerRow(columns)`) into the discover topics' look: 17 sp medium titles, 36 dp rows 16 dp apart, a tag's own image at i | `CYLSearchTagListStyle.applyGrid(columns:to:)` |
| **object `CYLSearchURLCompletion`** | Turns what a person typed into a URL field into the address to load (scheme completion), for a `CYLSearchBarView` with `applyURLFieldInput()`. | **class `CYLSearchURLCompletion`** |
| `CYLSearchURLCompletion.completedURL` | The address for `text`. | `CYLSearchURLCompletion.completedURL(_:)` |
| `CYLSearchURLCompletion.DEFAULT_SEARCH_ENGINE_URL_TEMPLATE` | The default search engine of `addressFor`: `{query}` stands for the encoded text. | `CYLSearchURLCompletion.defaultSearchEngineURLTemplate` |
| `CYLSearchURLCompletion.addressFor` | The address to load for a submitted `text`: a web address is completed as `completedURL` does; anything else is searched with `searchEngineURLTemplate`. | `CYLSearchURLCompletion.address(forText:searchEngineURLTemplate:)` |
| `CYLSearchURLCompletion.hasScheme` | Whether `text` already names a scheme (rule 2 of `completedURL`). | `CYLSearchURLCompletion.hasScheme(_:)` |
| **enum `CYLLineBreakMode`** | How a long suggestion is cut (iOS `NSLineBreakMode`). | `NSLineBreakMode` (`CYLSearchView.suggestionLineBreakMode`; Android stand-in) |
| `CYLLineBreakMode.WordWrapping` | The whole text on several lines, wrapped at word boundaries. | `NSLineBreakMode.byWordWrapping` |
| `CYLLineBreakMode.CharWrapping` | The whole text on several lines, wrapped at any character. | `NSLineBreakMode.byCharWrapping` |
| `CYLLineBreakMode.Clipping` | One line, cut off at the edge. | `NSLineBreakMode.byClipping` |
| `CYLLineBreakMode.TruncatingHead` | One line with an ellipsis at the start. | `NSLineBreakMode.byTruncatingHead` |
| `CYLLineBreakMode.TruncatingTail` | One line with an ellipsis at the end. | `NSLineBreakMode.byTruncatingTail` |
| `CYLLineBreakMode.TruncatingMiddle` | One line with an ellipsis in the middle. | `NSLineBreakMode.byTruncatingMiddle` |
| **enum `CYLSearchSuggestionStyle`** | How the suggestions are shown under the search bar (`CYLSearchView.suggestionStyle`). | **enum `CYLSearchSuggestionStyle`** |
| `CYLSearchSuggestionStyle.List` | One suggestion per row with its icon (`suggestionsTableView`; iOS table view). | `CYLSearchSuggestionStyle.list` |
| `CYLSearchSuggestionStyle.Tags` | Tags that wrap like words (`suggestionsTagView`, CollectionViewClassifyMenu's `CYLTagListView`; iOS collection view). | `CYLSearchSuggestionStyle.tags` |
| **interface `CYLSearchViewDelegate`** | Events of a `CYLSearchView`: opening and closing, the query, focus, suggestions and the voice button. | **protocol `CYLSearchControllerDelegate`** |
| `CYLSearchViewDelegate.searchViewDidShow` | The search view finished opening (MaterialSearchView `onSearchViewShown`). | `CYLSearchViewDelegate.-searchViewDidShow:` |
| `CYLSearchViewDelegate.searchViewDidClose` | The search view finished closing (MaterialSearchView `onSearchViewClosed`). | `CYLSearchViewDelegate.-searchViewDidClose:` |
| `CYLSearchViewDelegate.searchViewWillShow` | The search view is about to open (iOS `willPresentSearchController`). | `CYLSearchViewDelegate.-searchViewWillShow:` |
| `CYLSearchViewDelegate.searchViewWillClose` | The search view is about to close (iOS `willDismissSearchController`). | `CYLSearchViewDelegate.-searchViewWillClose:` |
| `CYLSearchViewDelegate.searchViewUpdateResults` | Update the results for `searchString`: called on every text change, also with "" (the first opening, all text deleted, the clear button, the close with `clearsQueryOnClose`), as UI | `CYLSearchControllerDelegate.-searchController:updateResultsForSearchString:` |
| `CYLSearchViewDelegate.searchViewWillShowEmptyView` | `showEmptyView` is about to put its placeholder under the bar (QMUI `willShowEmptyView`). | `CYLSearchControllerDelegate.-searchController:willShowEmptyView:` |
| `CYLSearchViewDelegate.searchViewDidLoadResultsTableView` | Called once, before the first opening or results, when `resultsTableView` is ready to be configured: set its layout manager, decorations or an adapter wrapper here (iOS `searchCont | `CYLSearchControllerDelegate.-searchController:didLoadSearchResultsTableView:` |
| `CYLSearchViewDelegate.searchViewTextDidChange` | The query changed (`onQueryTextChange`). | `CYLSearchViewDelegate.-searchView:textDidChange:` |
| `CYLSearchViewDelegate.searchViewDidSubmitText` | The query was submitted (`onQueryTextSubmit`). | `CYLSearchViewDelegate.-searchView:didSubmitText:` |
| `CYLSearchViewDelegate.searchViewDidChangeFocus` | The field started or stopped editing (lapism `OnFocusChangeListener`). | `CYLSearchViewDelegate.-searchView:didChangeFocus:` |
| `CYLSearchViewDelegate.searchViewDidSelectSuggestion` | A suggestion was tapped (MaterialSearchView `setOnItemClickListener`). | `CYLSearchViewDelegate.-searchView:didSelectSuggestion:atIndex:` |
| `CYLSearchViewDelegate.searchViewVoiceButtonClicked` | The voice button was tapped. | `CYLSearchViewDelegate.-searchViewVoiceButtonClicked:` |
| `CYLSearchViewDelegate.searchViewNavigationButtonClicked` | The navigation button (the back arrow by default) was tapped. | `CYLSearchViewDelegate.-searchViewNavigationButtonClicked:` |
| `CYLSearchViewDelegate.searchViewDidSelectResult` | A result of `resultsDataSource` was tapped in `resultsTableView`. | `CYLSearchViewDelegate.-searchView:didSelectResult:` |
| **interface `CYLSearchViewDataSource`** | Supplies the results a `CYLSearchView` lists in `resultsTableView` and configures their cells (was `CYLSearchResultsDataSource`). | **protocol `CYLSearchViewDataSource`** |
| `CYLSearchViewDataSource.searchViewResultsForQuery` | The results for `query`, the current text of the search bar (never blank: a blank query shows the suggestions). | `CYLSearchViewDataSource.-searchView:resultsForQuery:` |
| `CYLSearchViewDataSource.searchViewConfigureResultCell` | Shows `result` in `cell`, a row of `resultsTableView` (its icon is hidden by default). | `CYLSearchViewDataSource.-searchView:configureResultCell:withResult:` |
| **class `CYLSearchSuggestionCell`** | A suggestion row of a `CYLSearchView`: an icon and a text (iOS `UITableViewCell` with a list content configuration). | the `CYLSearchView` suggestion row: a `UITableViewCell` (reuse identifier `CYLSearchSuggestionCell`) with a `UIListContentConfiguration` (icon and text) |
| `CYLSearchSuggestionCell.imageView` | The icon before the text (`suggestionImage`). | the suggestion row's `UIListContentConfiguration.image` (`CYLSearchView.suggestionImage`) |
| `CYLSearchSuggestionCell.textLabel` | The suggestion text. | the suggestion row's `UIListContentConfiguration.text` (the suggestion) |
| **class `CYLSearchView`** | A search page that opens over its host view (iOS `CYLSearchView`; MiguelCatalan and lapism `MaterialSearchView`): a `CYLSearchBarView` below the status bar, a divider, a list of su | **class `CYLSearchController`** |
| `CYLSearchView.delegate` | Receives the events of the search view. | `CYLSearchController.searchResultsDelegate` |
| `CYLSearchView.searchBarView` | The search bar at the top. | `CYLSearchController.searchBar` |
| `CYLSearchView.dividerView` | The line under the search bar. | `CYLSearchView.dividerView` |
| `CYLSearchView.suggestionsTableView` | The list of suggestions (iOS `suggestionsTableView`). | `CYLSearchView.suggestionsTableView` |
| `CYLSearchView.suggestionsTagView` | The tags that show the suggestions when `suggestionStyle` is `Tags` (CollectionViewClassifyMenu's `CYLTagListView`). | `CYLSearchView.suggestionsTagView` |
| `CYLSearchView.launchTagView` | The tag list of the built-in launch view with two sections (`showsHistoryAndSuggestionsLaunchView`; CollectionViewClassifyMenu's `CYLTagListView`), created the first time it is rea | `CYLSearchView.launchTagView` |
| `CYLSearchView.suggestionsFoldControl` | The fold control of the tag suggestions (CollectionViewClassifyMenu's `CYLMenuFoldControl`; iOS `suggestionsFoldControl`). | `CYLSearchView.suggestionsFoldControl` |
| `CYLSearchView.suggestionsFoldedRowCount` | The rows of tag suggestions shown while folded (iOS `suggestionsFoldedRowCount`). | `CYLSearchView.suggestionsFoldedRowCount` |
| `CYLSearchView.suggestionStyle` | How the suggestions are shown: tags (`Tags`, the default, folded to `suggestionsFoldedRowCount` rows with the fold control as the last tag) or a list (`List`). | `CYLSearchView.suggestionStyle` |
| `CYLSearchView.showsEmptyResultsPlaceholder` | Shows CYLTableViewPlaceHolder's placeholder for `emptyResultsScenario` under the search bar while a non-empty query matches no suggestion, in both suggestion styles. | `CYLSearchView.showsEmptyResultsPlaceholder` |
| `CYLSearchView.emptyResultsScenario` | The CYLTableViewPlaceHolder scenario of that placeholder. | `CYLSearchView.emptyResultsScenario` |
| `CYLSearchView.emptyResultsView` | The placeholder shown for empty results (CYLTableViewPlaceHolder's `CYLPlaceholderStackView`), created the first time it is shown; null before. | `CYLSearchView.emptyResultsView` |
| `CYLSearchView.suggestionCachePolicy` | Where submitted queries are cached for the suggestion list (iOS `suggestionCachePolicy`): `Database`, a local SQLite database, by default. | `CYLSearchView.suggestionCachePolicy` |
| `CYLSearchView.suggestionCacheName` | Separates the caches of different search screens. | `CYLSearchView.suggestionCacheName` |
| `CYLSearchView.suggestionCache` | The cache in use: the built-in store of `suggestionCachePolicy`, or a store of yours (set it after the policy). | `CYLSearchController.historyStore` |
| `CYLSearchView.useMirroredSuggestionCache` | Makes `cache` the store of this view, or with null gives the view the built-in store of `suggestionCachePolicy` back. | `CYLSearchView.useMirroredSuggestionCache(_:)` |
| `CYLSearchView.suggestionCacheHeaderView` | The header above the cached queries: a title and, at its end, `clearSuggestionCacheButton`. | `CYLSearchView.suggestionCacheHeaderView` |
| `CYLSearchView.suggestionCacheTitleLabel` | The title of `suggestionCacheHeaderView` ("Recent searches"). | `CYLSearchView.suggestionCacheTitleLabel` |
| `CYLSearchView.clearSuggestionCacheButton` | Clears the whole cache (a delete icon at the top right of the suggestion list). | `CYLSearchView.clearSuggestionCacheButton` |
| `CYLSearchView.showsEmptySuggestionsPlaceholder` | Shows CYLTableViewPlaceHolder's placeholder for `emptySuggestionsScenario` while the query is empty and the cache holds nothing. | `CYLSearchView.showsEmptySuggestionsPlaceholder` |
| `CYLSearchView.emptySuggestionsScenario` | The scenario of that placeholder. | `CYLSearchView.emptySuggestionsScenario` |
| `CYLSearchView.emptySuggestionsView` | The placeholder shown for an empty cache, created the first time it is shown; null before. | `CYLSearchView.emptySuggestionsView` |
| `CYLSearchView.focusesSearchFieldOnShow` | Focuses the search field when the search opens, which raises the keyboard (iOS `focusesSearchFieldOnShow`). | `CYLSearchView.focusesSearchFieldOnShow` |
| `CYLSearchView.showsSuggestionCacheHeader` | Shows `suggestionCacheHeaderView` (the title and `clearSuggestionCacheButton`) above the cached queries (iOS `showsSuggestionCacheHeader`). | `CYLSearchView.showsSuggestionCacheHeader` |
| `CYLSearchView.dividerColor` | The color of `dividerView` (lapism `setDividerColor`). | `CYLSearchView.dividerColor` |
| `CYLSearchView.contentView` | A view of yours shown under the divider, behind the suggestions (lapism `addView`): a results list, a history, anything. | `CYLSearchView.contentView` |
| `CYLSearchView.scrimColor` | The color behind the page while it is open (lapism `setScrimColor`). | `CYLSearchView.scrimColor` |
| `CYLSearchView.pageBackgroundColor` | The page background. | `CYLSearchView.backgroundColor` (the page background; the view itself only shows the scrim) |
| `CYLSearchView.suggestions` | The suggestions to filter as the text changes (MaterialSearchView `setSuggestions`). | `CYLSearchController.suggestions` |
| `CYLSearchView.suggestionFilter` | Decides whether a suggestion matches the query: `(suggestion, query) -> Boolean`. | `CYLSearchView.suggestionFilter` |
| `CYLSearchView.showsSuggestionsForEmptyQuery` | Lists every suggestion while the query is empty. | `CYLSearchView.showsSuggestionsForEmptyQuery` |
| `CYLSearchView.filteredSuggestions` | The suggestions that match the current query, in their original order. | `CYLSearchView.filteredSuggestions` |
| `CYLSearchView.suggestionImage` | The icon before each suggestion (MaterialSearchView `setSuggestionIcon`). | `CYLSearchView.suggestionImage` |
| `CYLSearchView.suggestionImageTintColor` | The tint of `suggestionImage`. | `CYLSearchView.suggestionImageTintColor` |
| `CYLSearchView.suggestionBackgroundColor` | The background of the suggestion rows (`setSuggestionBackground`). | `CYLSearchView.suggestionBackgroundColor` |
| `CYLSearchView.suggestionTextColor` | The color of the suggestion text. | `CYLSearchView.suggestionTextColor` |
| `CYLSearchView.suggestionLineBreakMode` | How a long suggestion is cut (MaterialSearchView `setEllipsize`). | `CYLSearchView.suggestionLineBreakMode` |
| `CYLSearchView.submitsOnSuggestionSelection` | Submits a suggestion as soon as it is tapped (`setSubmitOnClick`). | `CYLSearchView.submitsOnSuggestionSelection` |
| `CYLSearchView.showsCopiedTextTag` | Whether the tag suggestions start with the reserved tag "Text that you copied" while the clipboard holds text. | `CYLSearchView.showsCopiedTextTag` |
| `CYLSearchView.suggestionCellConfiguration` | Configures each suggestion cell after the defaults (a custom adapter's `getView`): `(cell, suggestion, index)`. | `CYLSearchView.suggestionCellConfiguration` |
| `CYLSearchView.resultsDataSource` | Supplies the results (was `CYLSearchController(searchDataSource:)` and `searchDataSource`). | `CYLSearchView.resultsDataSource` |
| `CYLSearchView.resultsTableView` | The list of results (was the results controller's `tableView`). | `CYLSearchController.searchResultsController` |
| `CYLSearchView.searchResults` | The results of the current query, as `resultsDataSource` returned them; empty while the query is blank. | `CYLSearchView.searchResults` |
| `CYLSearchView.reloadResults` | Queries `resultsDataSource` again for the current query and reloads `resultsTableView` (was `reloadSearchResults()` and `reloadResultsTableView()`). | `CYLSearchView.reloadResults()` |
| `CYLSearchView.refreshHandler` | Non-null adds pull-to-refresh to `resultsTableView` (CYLTableViewPlaceHolder's `CYLRefreshNormalHeader`); null removes it. | `CYLSearchView.refreshHandler` |
| `CYLSearchView.isRefreshing` | True while `resultsTableView` shows its refresh indicator. | `CYLSearchView.isRefreshing` |
| `CYLSearchView.beginRefreshing` | Shows the refresh indicator of `resultsTableView` and calls `refreshHandler`, like a pull. | `CYLSearchView.beginRefreshing()` |
| `CYLSearchView.endRefreshing` | Hides the refresh indicator of `resultsTableView`. | `CYLSearchView.endRefreshing()` |
| `CYLSearchView.isSearchOpen` | True while the search view is open (MaterialSearchView `isSearchOpen`). | `CYLSearchController.searchOpen` |
| `CYLSearchView.animationDuration` | The length of the open and close animations, in seconds (`setAnimationDuration`). | `CYLSearchView.animationDuration` |
| `CYLSearchView.launchView` | A view of yours under the search bar while the query is empty (QMUI `launchView`): recent searches, hot topics. | `CYLSearchController.launchView` |
| `CYLSearchView.dimmingColor` | The same overlay as `scrimColor` (QMUI `dimmingColor`): one view dims the host below the page for the whole time the search is open, and a tap on it ends the search. | `CYLSearchController.dimmingColor` |
| `CYLSearchView.showsHistoryAndSuggestionsLaunchView` | Whether the built-in launch view lists the history and the suggestions together, as the two sections of one tag list (`launchTagView`): the submitted queries of `suggestionCache`,  | `CYLSearchView.showsHistoryAndSuggestionsLaunchView` |
| `CYLSearchView.suggestionsSectionTitle` | The title of the suggestions section of that launch view. | `CYLSearchView.suggestionsSectionTitle` |
| `CYLSearchView.showsLaunchViewUntilTextChanges` | Whether a launch view also shows while the field has text, until the person changes that text (typing, deleting, the clear button, a tapped suggestion): the search can open with a  | `CYLSearchView.showsLaunchViewUntilTextChanges` |
| `CYLSearchView.highlightsResultMatches` | Gives the first match of the query in the text of each result row `resultMatchHighlightColor` (the tint color by default), after `searchViewConfigureResultCell` configured the row  | `CYLSearchController.highlightsResultMatches` |
| `CYLSearchView.resultMatchHighlightColor` | The color of the highlighted match (iOS `resultMatchHighlightColor`). | `CYLSearchController.resultMatchHighlightColor` |
| `CYLSearchView.noResultsText` | The text of the "no results" empty view that the search view manages itself (iOS `noResultsText`): after each update of the results it shows the empty view with this text while the | `CYLSearchController.noResultsText` |
| `CYLSearchView.clearsQueryOnClose` | Clears the query when the search view closes and reports the empty text to `searchViewUpdateResults`, as `UISearchController` does when Cancel is tapped. | `CYLSearchView.clearsQueryOnClose` |
| `CYLSearchView.supportsSwipeToDismissSearch` | Lets the back swipe (predictive back, API 34 and later with `android:enableOnBackInvokedCallback`) drag the page sideways and ends the search when it is completed (QMUI `supportsSw | `CYLSearchController.supportsSwipeToDismissSearch` |
| `CYLSearchView.showsSuggestionsLaunchView` | Whether the built-in launch view is the launch view: the suggestion area (the tags folded to `suggestionsFoldedRowCount` rows with the fold control as the last tag, and, over the s | `CYLSearchController.showsSuggestionsLaunchView` |
| `CYLSearchView.hidesNavigationBarDuringPresentation` | Whether the activity's action bar is hidden while the search is open (iOS `hidesNavigationBarDuringPresentation`); it comes back when the search closes. | `CYLSearchView.hidesNavigationBarDuringPresentation` |
| `CYLSearchView.alwaysShowsSearchResultsController` | Whether the results are listed even while the query is empty (iOS `alwaysShowsSearchResultsController`). | `CYLSearchController.alwaysShowsSearchResultsController` |
| `CYLSearchView.prefersStatusBarHiddenProvider` | Returns whether the status bar is hidden while the search is open (iOS `prefersStatusBarHiddenProvider`); null (the default) leaves the status bar alone. | N/A: UIKit asks the controller that owns the screen; the search page is a view in the host's view (`CYLSearchController` is neither a child nor a presented controller), so the host overrides `prefersStatusBarHidden` and reads `isActive` |
| `CYLSearchView.preferredStatusBarStyleProvider` | Returns whether the status bar icons are dark while the search is open, for a light status bar background (iOS `preferredStatusBarStyleProvider`, `darkContent`); null (the default) | N/A: UIKit asks the controller that owns the screen; the search page is a view in the host's view (`CYLSearchController` is neither a child nor a presented controller), so the host overrides `preferredStatusBarStyle` and reads `isActive` |
| `CYLSearchView.snapsHeaderSearchBar` | Whether a header search bar of `installSearchBar` is kept scrollable out of sight, even above a short list, and settles fully shown or fully hidden when scrolling ends (iOS `snapsH | `CYLSearchController.snapsHeaderSearchBar` |
| `CYLSearchView.resultsHeaderTitleProvider` | Titles the results: while results show, a header above the first row says what this function returns for the query (a footnote in `resultsHeaderTextColor`, a heading for TalkBack); | `CYLSearchView.resultsHeaderTitleProvider` |
| `CYLSearchView.resultsHeaderTextColor` | The color of the results header text. | `CYLSearchView.resultsHeaderTextColor` |
| `CYLSearchView.suggestionCacheFooterTitle` | A text button under the cached queries and the suggestions of the list style that clears the cache, with this title (a bordered footnote button centered below the last row). | `CYLSearchView.suggestionCacheFooterTitle` |
| `CYLSearchView.installSearchBar` | Makes this search view the search of `recyclerView`: a search bar becomes the first item of its list (iOS `installSearchBar(asHeaderOf:)`), `usedAsTableHeaderView` is true, and a t | `CYLSearchController.installSearchBar(asHeaderOf:)` |
| `CYLSearchView.setSnapsHeader` | Keeps `header`, the first item of `recyclerView` (a search bar), scrollable out of sight above a short list and settles it fully shown or fully hidden when scrolling ends, while th | `CYLSearchView.setSnapsHeader(_:for:in:)` |
| `CYLSearchView.isActive` | True while the search view is open (iOS `isActive`); the same as `isSearchOpen`. | `CYLSearchController.isActive` |
| `CYLSearchView.setActive` | Opens or closes the search view (iOS `setActive(_:animated:)`): `showSearch` and `closeSearch`. | `CYLSearchController.setActive(_:animated:)` |
| `CYLSearchView.searchBarMaxY` | The bottom edge of the search bar in this view, in pixels (iOS `searchBarMaxY`): the content starts here. | `CYLSearchController.searchBarMaxY` |
| `CYLSearchView.emptyView` | The placeholder shown by `showEmptyView`, or null (iOS `emptyView`). | `CYLSearchView.emptyView` |
| `CYLSearchView.isEmptyViewShowing` | True while `showEmptyView` has put its placeholder under the bar (iOS `isEmptyViewShowing`). | `CYLSearchController.isEmptyViewShowing` |
| `CYLSearchView.showEmptyView` | Shows CYLTableViewPlaceHolder's placeholder with a title, an optional detail and an optional button under the bar, over the results (QMUI `showEmptyViewWithText:detailText:buttonTi | `CYLSearchController.showEmptyView(text:detailText:buttonTitle:buttonAction:)` |
| `CYLSearchView.hideEmptyView` | Removes the placeholder of `showEmptyView` (closing the search view always does). | `CYLSearchController.hideEmptyView()` |
| `CYLSearchView.addHistoryDidChangeListener` | Calls `listener` after the history changed (iOS `historyDidChangeNotification`): a submitted query went into the suggestion cache, the cache was cleared, or another search view cha | `CYLSearchController.historyDidChangeNotification` |
| `CYLSearchView.removeHistoryDidChangeListener` | Stops calling `listener`. | `CYLSearchController.historyDidChangeNotification` (`NotificationCenter.removeObserver`) |
| `CYLSearchView.closesOnSubmit` | Closes the search view after a submitted query that the delegate did not handle. | `CYLSearchView.closesOnSubmit` |
| `CYLSearchView.query` | The current query (lapism `getTextQuery`). | `CYLSearchView.query` |
| `CYLSearchView.installInView` | Adds the search view over `view` (filling it) without opening it. | `CYLSearchController.install(in:)` |
| `CYLSearchView.showSearch` | Opens the search view with animation and starts editing (`showSearch`). | `CYLSearchController.showSearch(animated:)` |
| `CYLSearchView.closeSearch` | Closes the search view and ends editing; `completion` runs once it is gone, after `searchViewDidClose`, and right away when it is not open (was `CYLSearchController.hide(completion | `CYLSearchController.closeSearch(animated:)` |
| `CYLSearchView.attachToMenuItem` | Makes a toolbar menu item open the search view (`setMenuItem`; iOS `attachToBarButtonItem:`). | `CYLSearchView.attach(to:)` |
| `CYLSearchView.setQuery` | Sets the query and submits it when `submit` is true (`setQuery`, `setTextQuery`). | `CYLSearchView.setQuery(_:submit:)` |
| `CYLSearchView.showSuggestions` | Lists the suggestions that match the current query (`showSuggestions`). | `CYLSearchView.showSuggestions()` |
| `CYLSearchView.dismissSuggestions` | Hides the suggestions (`dismissSuggestions`). | `CYLSearchView.dismissSuggestions()` |
| `CYLSearchView.clearSuggestionCache` | Removes every cached query (the delete button of `suggestionCacheHeaderView`) and shows the list again (iOS `clearSuggestionCache`). | `CYLSearchView.clearSuggestionCache()` |
| **class `CYLSearchViewSettings`** | The optional settings of a `CYLSearchView` as one map, for a host that sends plain values (the Flutter and React Native packages): a key that is left out gives the view back what i | **class `CYLSearchViewSettings`** |
| `CYLSearchViewSettings.apply` | Applies the map. | `CYLSearchViewSettings.apply(_:)` |
| `CYLSearchViewSettings.state` | What the view shows now, as plain values: `isActive`, `searchOpen`, `isRefreshing`, `isEmptyViewShowing`, `searchBarMaxY` (dp), `filteredSuggestions` and `listsContent` (false whil | `CYLSearchViewSettings.state()` |
| `CYLSearchViewSettings.showEmptyView` | `showEmptyView` from plain values: `scenario` (a `CYLPlaceholderScenario` name) shows that placeholder, else `text`, `detailText` and `buttonTitle` do; `buttonAction` runs on a tap | `CYLSearchViewSettings.showEmptyView` |

### B. CollectionViewClassifyMenu (tag views): `com.cyl.classifymenu` → its iOS library (measured at `unknown commit`)

Rows: 0; matched 0, TODO 0; score 100/100.

| Android API or feature | Description | iOS counterpart |
| :--- | :--- | :--- |

<!-- ios-alignment:end -->
