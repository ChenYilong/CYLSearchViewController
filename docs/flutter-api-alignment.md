# Flutter API alignment

Every public declaration of the iOS core (`Sources/CYLSearchBar`) next to its counterpart in the Dart API of
[`flutter_cylsearch`](../CrossPlatform/flutter_cylsearch). The package shows the native iOS and Android views, so what
the core inside does without a Dart member cannot be called or configured from Flutter and stays `TODO`. Task entry:
[task-log.md](task-log.md), 2026-11-29.

Run `python3 scripts/flutter-api-alignment.py` (`--check` fails when the table is out of date, `--todo` lists the open
rows, `--unused` the Dart members no row names). The tests: `python3 scripts/test_wrapper_api_alignment.py`. CI
(`.github/workflows/api-alignment.yml`) regenerates every table, fails when a committed one differs, and runs these tests.

## How to read the third column

- A name: a Dart type or member. The script reads it from `lib/src` and fails on a name that is not declared there. A row
  filled this way says that the member exists and, for most rows, that its channel key appears in the native bridges.
  It does not say that it behaves like iOS; nothing was run for this table.
- Some counterparts are Dart code and never reach a native view, so no bridge note applies to them: `CYLSearchListView`
  (a Flutter list of its own, not `CYLSearchTableViewController`), the leading and trailing accessory widgets,
  `launchViewBuilder` and the controller's `isActive`.
- `(…)`: how the counterpart differs.
- `[Android only: …]` or `[iOS only: …]`: a text search of the two native bridges found the key in one of them only.
- `N/A: …`: no wrapper can offer it (a native view or view controller handle, a UIKit override or conformance), or
  there is nothing to set (`pageDepth`, which the widget derives from its route). "Not wrapped yet" is never `N/A`.
- `TODO`: open. Most are settings of the search bar and its items that the core has and the Dart API does not pass.

Type aliases have no row: the one public alias, `CYLSearchBarViewMarginsProvider`, is only the type of `textFieldMarginsProvider` and `cancelButtonMarginsProvider`, which have their own rows, so a row for it would count the same API again (decided 2026-11-29).

## Score log

Score = (counterpart + N/A) / rows × 100. `N/A` rows count, so the summary line under this log also gives the number of
rows with a Dart counterpart.

| Date | Change | Score |
| :--- | :--- | ---: |
| 2026-11-29 | First table, 462 rows; no wrapper API added | 61 |
| 2026-11-29 | Batch 1: the optional settings of the search bar (field, buttons, keyboard, iconified, several searches) and its editing, voice, navigation and iconified events, on the Android bridge only; iOS is open (docs/todo/20261129) | 73 |
| 2026-11-29 | Batch 2: the look of a bar item (17 properties), parsed by the Android core's item map; the iOS parser does not read them yet (docs/todo/20261129) | 78 |

<!-- flutter-api-alignment:begin -->
Rows: 462; counterpart 289, N/A 73, TODO 100; score 78/100 (counterpart or N/A / rows).

| iOS public API | Doc comment | Flutter (Dart API) |
| :--- | :--- | :--- |
| `CYLSearchBarAppearance` | The style of a `CYLSearchBar`: the values QMUI reads from its configuration template for `qmui_styledAsQMthe system search bar` (`SearchBarFont`, `SearchBarTextColor`, `SearchBarPlaceholderColor`, `SearchBarTintColor`, the icons, the fie… | `CYLSearchBarAppearance` |
| `CYLSearchBarAppearance.font` | The font of the text and of the placeholder (QMUI `SearchBarFont`); `nil` keeps UIKit's. | TODO |
| `CYLSearchBarAppearance.textColor` | The color of the typed text (QMUI `SearchBarTextColor`); `nil` keeps UIKit's. | `CYLSearchBarView.textColor` |
| `CYLSearchBarAppearance.placeholderColor` | The color of the placeholder (QMUI `SearchBarPlaceholderColor`, default `UIColor.secondaryLabel`). | `CYLSearchBarView.placeholderColor` |
| `CYLSearchBarAppearance.placeholder` | The placeholder (legacy CYLSearchBar: "搜索"), by default the core's localized "Search". | `CYLSearchBarView.placeholder` |
| `CYLSearchBarAppearance.cancelTitle` | The title of the Cancel button (legacy CYLSearchBar: "取消"), by default the core's localized "Cancel". It is the button's accessibility label, and its title where the system draws one (iOS 26 and later draw an xmark). | `CYLSearchBarAppearance.cancelTitle` |
| `CYLSearchBarAppearance.tintColor` | The tint of the bar and the controls on it (QMUI `SearchBarTintColor`; legacy CYLSearchBar: RGB 0, 104, 248). | `CYLSearchBarAppearance.tintColor` |
| `CYLSearchBarAppearance.searchIconImage` | The magnifier icon (QMUI `SearchBarSearchIconImage`, best 14 x 14); `nil` keeps UIKit's. | TODO |
| `CYLSearchBarAppearance.clearIconImage` | The clear button icon (QMUI `SearchBarClearIconImage`); `nil` keeps UIKit's. | TODO |
| `CYLSearchBarAppearance.textFieldBackgroundColor` | The color of the text field (legacy CYLSearchBar: RGB 187, 186, 193 in light mode). It is drawn as the field's background image (`CYLSearchBar.textFieldBackgroundImage(color:)`), which also decides the field height. | `CYLSearchBarAppearance.fieldBackgroundColor` |
| `CYLSearchBarAppearance.textFieldBackgroundImage` | The background image of the text field (QMUI `SearchBarTextFieldBackgroundImage`); wins over `textFieldBackgroundColor`. | TODO |
| `CYLSearchBarAppearance.textFieldBorderColor` | The border color of the text field (QMUI `SearchBarTextFieldBorderColor`), one pixel wide; `nil` is no border. | `CYLSearchBarAppearance.fieldBorderColor` |
| `CYLSearchBarAppearance.textFieldCornerRadius` | The corner radius of the text field (QMUI `SearchBarTextFieldCornerRadius`): 0 keeps UIKit's, a negative value is half of the field's height. The default is -1, the pill of the legacy CYLSearchBar. | `CYLSearchBarAppearance.fieldCornerRadius` |
| `CYLSearchBarAppearance.barBackgroundImage` | The background image of the whole bar (QMUI `SearchBarBackgroundImage`); wins over the color and the border. | TODO |
| `CYLSearchBarAppearance.barBackgroundColor` | The background color of the bar; `barBackgroundImage` is generated from it (a background image rather than `barTintColor`, so that the bottom border's color can change as well). | `CYLSearchBarAppearance.barBackgroundColor` |
| `CYLSearchBarAppearance.barBorderColor` | The color of the bar's bottom border, one pixel wide. | TODO |
| `CYLSearchBarAppearance.hidesBarBackground` | Whether a bar without any background image, color or border draws no background at all (the legacy CYLSearchBar deleted the system's `the system bar background`). Default `true`. | TODO |
| `CYLSearchBarAppearance.default` | The app-wide default style, merged from QMUI's template and the legacy CYLSearchBar. A change affects bars created afterwards. | TODO |
| `CYLSearchBarAppearance.init()` | A style with the merged defaults. | TODO |
| `CYLSearchBarAppearance.copy(with:)` | Returns an independent copy of this style. | TODO |
| `CYLSearchBarMode` | What a `CYLSearchBarView` holds: one field, or several searches side by side. | `CYLSearchBarMode` |
| `CYLSearchBarMode.single` | One search field (the default). | `CYLSearchBarMode.single` |
| `CYLSearchBarMode.multiple` | Several searches side by side (iammert `MultiSearchView`): `newSearchButton` starts a new search, a completed search becomes an entry of `searches` in a horizontally scrolling row, with an indicator under the selected one and a remove bu… | `CYLSearchBarMode.multiple` |
| `CYLSearchBarNavigationIcon` | The icon of the navigation button before the field (lapism `NavigationIconCompat`). | `CYLSearchBarNavigationIcon` |
| `CYLSearchBarNavigationIcon.none` | No navigation button. | `CYLSearchBarNavigationIcon.none` |
| `CYLSearchBarNavigationIcon.arrow` | A back arrow (`chevron.backward`). | `CYLSearchBarNavigationIcon.arrow` |
| `CYLSearchBarNavigationIcon.search` | A magnifier (`magnifyingglass`). | `CYLSearchBarNavigationIcon.search` |
| `CYLSearchBarIconPosition` | Where the search button sits while the bar is iconified. | `CYLSearchBarIconPosition` |
| `CYLSearchBarIconPosition.trailing` | At the trailing end, like an Android `SearchView` in a toolbar. | `CYLSearchBarIconPosition.trailing` |
| `CYLSearchBarIconPosition.center` | In the middle, like a floating action button that opens a search card. | `CYLSearchBarIconPosition.center` |
| `CYLSearchBarIconPosition.leading` | At the leading end. | `CYLSearchBarIconPosition.leading` |
| `CYLSearchBarExpansionAnimation` | How the field opens and closes when `iconified` changes with animation. | `CYLSearchBarExpansionAnimation` |
| `CYLSearchBarExpansionAnimation.fade` | The field grows from the icon and fades in. | `CYLSearchBarExpansionAnimation.fade` |
| `CYLSearchBarExpansionAnimation.circularReveal` | A circle grows from the icon until it uncovers the whole field (Material circular reveal). | `CYLSearchBarExpansionAnimation.circularReveal` |
| `CYLSearchBarItemStyle` | How an item appended to a search bar looks, like the FlatDesign tab bar's item appearance. | `CYLSearchBarItemStyle` |
| `CYLSearchBarItemStyle.icon` | An icon button with a 36 pt touch area (a camera, a filter). | `CYLSearchBarItemStyle.icon` |
| `CYLSearchBarItemStyle.divider` | A thin vertical line between two items; it takes no taps and VoiceOver skips it. | `CYLSearchBarItemStyle.divider` |
| `CYLSearchBarItemStyle.text` | A text button (a "Search" button); an image, when set, comes before the title. | `CYLSearchBarItemStyle.text` |
| `CYLSearchBarSearchButtonStyle` | What the default search button of a bar shows. | `CYLSearchBarSearchButtonStyle` |
| `CYLSearchBarSearchButtonStyle.text` | The button shows a title, "Search" localized by default (`searchButtonTitle` changes it). | `CYLSearchBarSearchButtonStyle.text` |
| `CYLSearchBarSearchButtonStyle.icon` | The button shows an icon in a filled capsule, the core's built-in magnifier by default (`searchButtonImage` changes it). The default. | `CYLSearchBarSearchButtonStyle.icon` |
| `CYLSearchBarStyle` | The fixed look of the whole bar: the field on the left stays, the items are appended after its text. | `CYLSearchBarStyle` |
| `CYLSearchBarStyle.plain` | The field as configured by its own properties (the default; nothing is changed). | `CYLSearchBarStyle.plain` |
| `CYLSearchBarStyle.bordered` | A capsule with a 1 pt secondary-label-colored border on the system background, the field and its items inside one outline (the Discover search bar). | `CYLSearchBarStyle.bordered` |
| `CYLSearchBarViewDelegate` | Events of a `CYLSearchBarView`. | `CYLSearchBarView` (its callbacks) |
| `CYLSearchBarViewDelegate.-searchBarViewShouldBeginEditing:` | Asks whether a tap may start editing. Return NO to use the bar as a button that opens another search page (lapism `MaterialSearchBar.setOnClickListener`); `-searchBarViewDidTapWhileNotEditable:` is called instead. | `CYLSearchBarView.isEditable` (a fixed answer, not a callback) [Android only: the iOS bridge does not read `isEditable`] |
| `CYLSearchBarViewDelegate.-searchBarViewDidTapWhileNotEditable:` | The bar was tapped while `-searchBarViewShouldBeginEditing:` refused editing. | `CYLSearchBarView.onTapWhileNotEditable` [Android only: the iOS bridge does not read `onTapWhileNotEditable`] |
| `CYLSearchBarViewDelegate.-searchBarViewDidBeginEditing:` | Editing started. | `CYLSearchBarView.onBeginEditing` [Android only: the iOS bridge does not read `onBeginEditing`] |
| `CYLSearchBarViewDelegate.-searchBarViewDidEndEditing:` | Editing ended. | `CYLSearchBarView.onEndEditing` [Android only: the iOS bridge does not read `onEndEditing`] |
| `CYLSearchBarViewDelegate.-searchBarView:textDidChange:` | The text changed (typing, the clear button, Cancel with `clearsTextOnCancel`). | `CYLSearchBarView.onTextChanged` |
| `CYLSearchBarViewDelegate.-searchBarViewSearchButtonClicked:` | The keyboard's Search key. | `CYLSearchBarView.onSubmitted` |
| `CYLSearchBarViewDelegate.-searchBarViewCancelButtonClicked:` | Cancel was tapped. | `CYLSearchBarView.onCancel` |
| `CYLSearchBarViewDelegate.-searchBarViewNavigationButtonClicked:` | The navigation button before the field (`navigationIcon`, `navigationImage`). | `CYLSearchBarView.onNavigationButtonTap`, `CYLSearchBarView.onBackPressed` (the button of `navigationIcon`, and the back button of `embedsInNavigationBar`) [Android only: the iOS bridge does not read `onNavigationButtonTap`] |
| `CYLSearchBarViewDelegate.-searchBarViewVoiceButtonClicked:` | The voice button (`showsVoiceButton`). Start speech recognition here and pass the result to `-setText:submit:`. | `CYLSearchBarView.onVoiceButtonTap` [Android only: the iOS bridge does not read `onVoiceButtonTap`] |
| `CYLSearchBarViewDelegate.-searchBarView:shouldSubmitText:` | Asks whether the query may be submitted (the Search key, the submit button or `-setText:submit:` with YES). Return NO to keep it. Without this method, every non-empty query is submitted. | TODO |
| `CYLSearchBarViewDelegate.-searchBarView:didChangeIconified:` | The field opened or closed (`iconified`). | `CYLSearchBarView.onIconifiedChanged` [Android only: the iOS bridge does not read `onIconifiedChanged`] |
| `CYLSearchBarViewDelegate.-searchBarView:didSelectItem:` | An appended item was tapped (`-[CYLSearchBarView addItem:]`), like `-tabBar:didSelectItem:`. | `CYLSearchBarView.onItemSelected` |
| `CYLSearchBarViewDelegate.-searchBarView:textDidChange:atIndex:` | `CYLSearchBarModeMultiple`: the text of the search being typed changed (MultiSearchView `onTextChanged`). `CYLSearchBarModeSingle` reports `-searchBarView:textDidChange:` instead. | `CYLSearchBarView.onTextChange` |
| `CYLSearchBarViewDelegate.-searchBarView:didCompleteSearch:atIndex:` | `CYLSearchBarModeMultiple`: a search was completed and became an entry of `searches` (`onSearchComplete`). | `CYLSearchBarView.onCompleteSearch` |
| `CYLSearchBarViewDelegate.-searchBarView:didRemoveSearchAtIndex:` | `CYLSearchBarModeMultiple`: a search was removed by its remove button or `-removeSearchAtIndex:` (`onSearchItemRemoved`). | `CYLSearchBarView.onRemoveSearch` |
| `CYLSearchBarViewDelegate.-searchBarView:didSelectSearch:atIndex:` | `CYLSearchBarModeMultiple`: a search was selected by a tap or `-selectSearchAtIndex:` (`onItemSelected`). | `CYLSearchBarView.onSelectSearch` |
| `CYLSearchBarView` | A configurable search bar: a rounded field with a magnifier, text and clear button, views of the host inside the field after the text (a camera, a "Search" button) or before the field (a back button), and an optional Cancel button. Use i… | `CYLSearchBarView` |
| `CYLSearchBarView.delegate` | Receives the events. | `CYLSearchBarView.onTextChanged`, `CYLSearchBarView.onSubmitted`, `CYLSearchBarView.onCancel`, `CYLSearchBarView.onItemSelected` (callbacks) |
| `CYLSearchBarView.textField` | The text field inside the field. | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchBarView.fieldView` | The rounded field that holds the magnifier, the text and `trailingAccessoryViews`. | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchBarView.searchIconView` | The magnifier at the start of the field (decorative: hidden from VoiceOver). | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchBarView.cancelButton` | The Cancel button after the field (`showsCancelButton`). | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchBarView.placeholderLabel` | Draws the placeholder at the full font size, cut off with an ellipsis when it does not fit. | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchBarView.navigationButton` | The button before the field. It is shown when `navigationIcon` is not none or `navigationImage` is set, and `leadingView` is nil; taps call `-searchBarViewNavigationButtonClicked:` and `navigationHandler`. | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchBarView.voiceButton` | A microphone inside the field, shown while the text is empty; it calls `-searchBarViewVoiceButtonClicked:`. | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchBarView.submitButton` | A submit button inside the field, shown while there is text; it submits the query like the Search key. | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchBarView.iconButton` | The button shown while `iconified` is YES. VoiceOver reads it as "Search". | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchBarView.text` | The text of the field. | `CYLSearchBarView.text` |
| `CYLSearchBarView.placeholder` | The placeholder, drawn by `placeholderLabel` and kept on the text field for VoiceOver. | `CYLSearchBarView.placeholder` |
| `CYLSearchBarView.font` | The font of the text, the placeholder and Cancel. The body text style by default, following Dynamic Type; a custom font is used as given (pass a `UIFontMetrics` font to scale it). | `CYLSearchBarView.fontSize` (the size only) |
| `CYLSearchBarView.textColor` | The text color. `labelColor` by default. | `CYLSearchBarView.textColor` |
| `CYLSearchBarView.placeholderColor` | The placeholder color. `UIColor.secondaryLabel` when nil (readable in dark mode). | `CYLSearchBarView.placeholderColor` |
| `CYLSearchBarView.cursorColor` | The color of the text cursor (MaterialSearchView `setCursorDrawable`). The tint color by default. | `CYLSearchBarView.cursorColor` [Android only: the iOS bridge does not read `cursorColor`] |
| `CYLSearchBarView.fieldHeight` | The height of the field; it grows when the scaled text needs more. 36 by default. | `CYLSearchBarView.fieldHeight` [Android only: the iOS bridge does not read `fieldHeight`] |
| `CYLSearchBarView.contentInsets` | The space around the field. (6, 16, 6, 16) by default: the same 16 pt as the tag list's section insets and section header (CollectionViewClassifyMenu), so a bar placed edge to edge lines up with the suggestions below it. | `CYLSearchBarView.contentInsets` [Android only: the iOS bridge does not read `contentInsets`] |
| `CYLSearchBarView.textFieldMarginsProvider` | The content insets for the bar's state (`true` while editing); wins over `contentInsets`, the resting value (the same knob as `CYLSearchBar.textFieldMarginsProvider`). The bar's height is measured with `contentInsets`, so it does not jum… | `CYLSearchBarView.textFieldMargins`, `CYLSearchBarView.activeTextFieldMargins` (two values instead of a closure) |
| `CYLSearchBarView.centersPlaceholder` | Whether the magnifier and the placeholder are centered in the field while the bar is not editing and has no text (the same knob as `CYLSearchBar.centersPlaceholder`). NO by default. | `CYLSearchBarView.centersPlaceholder` |
| `CYLSearchBarView.appearanceStyle` | The style of the field, one `CYLSearchBarAppearance` for this bar and `CYLSearchBar`; nil by default (the bar keeps its own look). Assigning a style maps it onto `font`, `textColor`, `placeholderColor`, `placeholder`, `tintColor`, `searc… | `CYLSearchBarView.appearance` |
| `CYLSearchBarView.applyDefaultAppearance()` | Applies `CYLSearchBarAppearance.defaultAppearance` (the same method as `CYLSearchBar`). | TODO |
| `CYLSearchBarView.fieldBackgroundColor` | The field's background. `tertiarySystemFillColor` by default. | `CYLSearchBarAppearance.fieldBackgroundColor` |
| `CYLSearchBarView.fieldCornerRadius` | The field's corner radius; negative makes a capsule. -1 by default. | `CYLSearchBarAppearance.fieldCornerRadius` |
| `CYLSearchBarView.fieldBorderColor` | The field's border color; nil draws no border. | `CYLSearchBarAppearance.fieldBorderColor` |
| `CYLSearchBarView.fieldBorderWidth` | The field's border width, used with `fieldBorderColor`. 0 by default. | `CYLSearchBarView.fieldBorderWidth` [Android only: the iOS bridge does not read `fieldBorderWidth`] |
| `CYLSearchBarView.fieldShadowOpacity` | The field's shadow, 0 to 1. 0 by default. | `CYLSearchBarView.fieldShadowOpacity` |
| `CYLSearchBarView.searchIcon` | The magnifier; nil shows none. `magnifyingglass` by default. | `CYLSearchBarView.showsSearchIcon` (shown or hidden only; no custom image) |
| `CYLSearchBarView.searchIconTintColor` | The magnifier's tint. `secondaryLabelColor` by default. | `CYLSearchBarView.searchIconTintColor` [Android only: the iOS bridge does not read `searchIconTintColor`] |
| `CYLSearchBarView.trailingAccessoryViews` | Views of yours inside the field after the text, scaled down when they would squeeze it. | `CYLSearchBarView.trailingAccessoryViews` |
| `CYLSearchBarView.showsTrailingAccessoryViews` | Whether `trailingAccessoryViews` are shown, without animation. YES by default; hidden views give their room to the text. | `CYLSearchBarView.showsTrailingAccessoryViews` |
| `CYLSearchBarView.setShowsTrailingAccessoryViews(_:animated:)` | Shows or hides `trailingAccessoryViews`, optionally fading them with the text taking or giving up their room (QMUI `qmui_setShowsRightAccessoryView:animated:`, the same knob as `CYLSearchBar`). Toggling quickly ends in the last requested… | `CYLSearchBarWidgetController.setShowsTrailingAccessoryViews` |
| `CYLSearchBarView.items` | The appended items, in order, after the text and after `trailingAccessoryViews` (like the FlatDesign tab bar's `items`). The field stays; only items are appended. | `CYLSearchBarView.items` |
| `CYLSearchBarView.showsSearchButton` | Whether the bar shows its default search button, after the field and the items: YES by default (an editing bar and a bar in `CYLSearchBarModeMultiple` never show it). A tap calls `searchButtonHandler`, else submits the text (`submit()`),… | `CYLSearchBarView.showsSearchButton` |
| `CYLSearchBarView.searchButtonStyle` | Whether the default search button shows an icon in a filled capsule (`.icon`, the default) or a title (`.text`). | `CYLSearchBarView.searchButtonStyle` |
| `CYLSearchBarView.searchButtonTitle` | The title of the default search button (also its accessibility label in the icon style); nil is the localized "Search". | `CYLSearchBarView.searchButtonTitle` |
| `CYLSearchBarView.searchButtonImage` | The icon of the default search button in the `.icon` style; nil is the core's built-in magnifier (SF Symbol `magnifyingglass`). | `CYLSearchBarView.searchButtonImage` |
| `CYLSearchBarView.searchButtonHandler` | Called instead of the default action when the default search button is tapped. | `CYLSearchBarView.searchButtonHandler` |
| `CYLSearchBarView.searchButtonItem` | The default search button as an item, for its tint, its badge or its accessibility identifier. It is not in `items`. Replaced (with the tint and identifier kept) when the style, title or icon changes. | TODO |
| `CYLSearchBarView.itemViews` | The views of `items` (`CYLTagButton`s), in the same order. | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchBarView.itemTintColor` | The icon and title color of every item without its own `tintColor`; nil uses the label color. | `CYLSearchBarView.itemTintColor` [Android only: the iOS bridge does not read `itemTintColor`] |
| `CYLSearchBarView.searchBarStyle` | The fixed look of the bar. `.bordered` draws the field and its items inside one capsule outline. | `CYLSearchBarView.searchBarStyle` |
| `CYLSearchBarView.fieldBackgroundImage` | An image drawn behind the field's content, clipped to its corners. | `CYLSearchBarView.fieldBackgroundImage` [Android only: the iOS bridge does not read `fieldBackgroundImage`] |
| `CYLSearchBarView.selectedItem` | The first selected item (an item with `selectable` YES that was tapped on), or nil. | TODO |
| `CYLSearchBarView.selectedIndex` | The index of `selectedItem`, or `NSNotFound`. | TODO |
| `CYLSearchBarView.addItem(_:)` | Appends an item after the others. | `CYLSearchBarView.items` (declarative: rebuild the widget with the new list) |
| `CYLSearchBarView.insertItem(_:at:)` | Inserts an item at an index (clamped to `items`); an item already in a bar moves here. | `CYLSearchBarView.items` (declarative: rebuild the widget with the new list) |
| `CYLSearchBarView.addItem(style:title:image:index:handler:)` | Creates an item and inserts it at an index; `NSNotFound` or a larger index appends it. Mirrors `-addItemWithTitle:tabBarItemImage:tabBarItemSelectedImage:index:`. | TODO |
| `CYLSearchBarView.removeItem(_:)` | Removes an item from the bar. | `CYLSearchBarView.items` (declarative: rebuild the widget with the new list) |
| `CYLSearchBarView.removeAllItems()` | Removes every item. | `CYLSearchBarView.items` (declarative: rebuild the widget with the new list) |
| `CYLSearchBarView.setItems(dictionaries:)` | Replaces the items with the ones the dictionaries describe (`+itemWithDictionary:`), as the cross-platform bridges send them. When only `animationLoops` and `animationSpeed` differ from the last call, the items stay and take the two valu… | `CYLSearchBarView.items` (declarative: rebuild the widget with the new list) |
| `CYLSearchBarView.hasItem(of:)` | YES when an item of the style was appended (a text "Search" button), like `-hasPlusButton`. | TODO |
| `CYLSearchBarView.leadingView` | A view of yours before the field (a back button); it wins over the navigation button. | `CYLSearchBarView.leadingView` |
| `CYLSearchBarView.showsLeadingView` | Whether the view before the field (`leadingView`, or the navigation button) is shown, without animation. YES by default; a hidden view gives its room to the field. | `CYLSearchBarView.showsLeadingView` |
| `CYLSearchBarView.setShowsLeadingView(_:animated:)` | Shows or hides the view before the field, optionally sliding it in from or out to the left edge while the field takes or gives up its room (QMUI `qmui_setShowsLeftAccessoryView:animated:`). Toggling quickly ends in the last requested state. | `CYLSearchBarWidgetController.setShowsLeadingView` |
| `CYLSearchBarView.showsCancelButton` | Shows the Cancel button after the field. NO by default. | `CYLSearchBarView.showsCancelButton` |
| `CYLSearchBarView.setShowsCancelButton(_:animated:)` | Shows or hides the Cancel button, optionally sliding and fading it while the field takes or gives up its room (UIKit `setShowsCancelButton:animated:`, the same method as `CYLSearchBar`). Toggling quickly ends in the last requested state. | `CYLSearchBarWidgetController.setShowsCancelButton` |
| `CYLSearchBarView.cancelButtonMarginsProvider` | Returns the margins applied to the Cancel button's frame for the bar's state (`true` while editing); a negative left value moves it left and widens it (the same knob as `CYLSearchBar.cancelButtonMarginsProvider`). | `CYLSearchBarView.cancelButtonMargins`, `CYLSearchBarView.activeCancelButtonMargins` (two values instead of a closure) |
| `CYLSearchBarView.cancelButtonFont` | The font of the Cancel button's title; `font` when nil (the same knob as `CYLSearchBar.cancelButtonFont`). | `CYLSearchBarView.cancelButtonFontSize` (the size only) |
| `CYLSearchBarView.cancelButtonTitle` | The Cancel title. The localized "Cancel" by default. | `CYLSearchBarAppearance.cancelTitle` |
| `CYLSearchBarView.cancelButtonEndsEditing` | Taps on Cancel also end editing and clear nothing. YES by default. | `CYLSearchBarView.cancelButtonEndsEditing` [Android only: the iOS bridge does not read `cancelButtonEndsEditing`] |
| `CYLSearchBarView.clearsTextOnCancel` | Taps on Cancel also clear the text (lapism `setTextClearOnBackPressed`). NO by default. | `CYLSearchBarView.clearsTextOnCancel` [Android only: the iOS bridge does not read `clearsTextOnCancel`] |
| `CYLSearchBarView.isEditingBar` | Whether the bar is an editing bar (`editingBar(placeholder:actionTitle:)`): an edit field in the search bar's look, whose trailing button submits instead of cancelling. | `CYLSearchBarView.editingBar` |
| `CYLSearchBarView.editingSubmitHandler` | An editing bar's submit: the trimmed text, when its action button or the return key is tapped (after `-searchBarView:shouldSubmitText:` and `-searchBarViewSearchButtonClicked:`). Empty text submits nothing. | `CYLSearchBarView.onEditingSubmitted` |
| `CYLSearchBarView.editingBar(placeholder:actionTitle:)` | An editing bar: the search bar's field and look for editing a name (a tag, a title), without the magnifier, with `actionTitle` ("Add", "Done") as its trailing button, which submits through `editingSubmitHandler`, as the return key does.… | `CYLSearchBarView.editingBar`, `CYLSearchBarView.actionTitle` |
| `CYLSearchBarView.pinToKeyboard(in:)` | Pins the bar to the top of the keyboard in `view` (its keyboard layout guide, iOS 15): full width within the safe area, at the bottom while the keyboard is down, riding on the keyboard while it is up, docked or not. | TODO |
| `CYLSearchBarView.clearsTextOnEndEditing` | Ending editing also clears the text (lapism `setTextClearOnClearFocus`). NO by default. | `CYLSearchBarView.clearsTextOnEndEditing` [Android only: the iOS bridge does not read `clearsTextOnEndEditing`] |
| `CYLSearchBarView.navigationIcon` | A built-in navigation icon. `CYLSearchBarNavigationIconNone` by default. | `CYLSearchBarView.navigationIcon` [Android only: the iOS bridge does not read `navigationIcon`] |
| `CYLSearchBarView.navigationImage` | A custom navigation icon; it wins over `navigationIcon`. | `CYLSearchBarView.navigationImage` [Android only: the iOS bridge does not read `navigationImage`] |
| `CYLSearchBarView.navigationAccessibilityLabel` | What VoiceOver reads for the navigation button. Defaults to "Back" for the arrow and "Search" for the magnifier. | `CYLSearchBarView.navigationAccessibilityLabel` [Android only: the iOS bridge does not read `navigationAccessibilityLabel`] |
| `CYLSearchBarView.navigationBackgroundColor` | A circle drawn behind the navigation icon. Nil (none) by default. | `CYLSearchBarView.navigationBackgroundColor` [Android only: the iOS bridge does not read `navigationBackgroundColor`] |
| `CYLSearchBarView.navigationShadowOpacity` | The shadow of that circle, 0 to 1 (lapism `setNavigationElevation`). 0 by default. | `CYLSearchBarView.navigationShadowOpacity` [Android only: the iOS bridge does not read `navigationShadowOpacity`] |
| `CYLSearchBarView.navigationHandler` | Called on taps on the navigation button, after the delegate. | `CYLSearchBarView.onBackPressed` (the back button of `embedsInNavigationBar` only) |
| `CYLSearchBarView.showsVoiceButton` | Shows `voiceButton` while the text is empty. NO by default. | `CYLSearchBarView.showsVoiceButton` [Android only: the iOS bridge does not read `showsVoiceButton`] |
| `CYLSearchBarView.voiceImage` | The voice button's icon. `mic` by default. | `CYLSearchBarView.voiceImage` [Android only: the iOS bridge does not read `voiceImage`] |
| `CYLSearchBarView.showsSubmitButton` | Shows `submitButton` while there is text (Android `isSubmitButtonEnabled`). NO by default. | `CYLSearchBarView.showsSubmitButton` [Android only: the iOS bridge does not read `showsSubmitButton`] |
| `CYLSearchBarView.submitImage` | The submit button's icon. `arrow.forward.circle.fill` by default. | `CYLSearchBarView.submitImage` [Android only: the iOS bridge does not read `submitImage`] |
| `CYLSearchBarView.clearImage` | A custom clear button icon, shown while editing with text. Nil keeps the system clear button. | `CYLSearchBarView.clearImage` [Android only: the iOS bridge does not read `clearImage`] |
| `CYLSearchBarView.keyboardType` | The keyboard type (Android `inputType`). `UIKeyboardTypeDefault` by default. | `CYLSearchBarView.keyboardType` [Android only: the iOS bridge does not read `keyboardType`] |
| `CYLSearchBarView.returnKeyType` | The return key (Android `imeOptions`). `UIReturnKeySearch` by default. | `CYLSearchBarView.returnKeyType` [Android only: the iOS bridge does not read `returnKeyType`] |
| `CYLSearchBarView.autocapitalizationType` | Automatic capitalization. `UITextAutocapitalizationTypeSentences` by default. | `CYLSearchBarView.autocapitalizationType` [Android only: the iOS bridge does not read `autocapitalizationType`] |
| `CYLSearchBarView.autocorrectionType` | Automatic correction. `UITextAutocorrectionTypeDefault` by default. | `CYLSearchBarView.autocorrectionType` [Android only: the iOS bridge does not read `autocorrectionType`] |
| `CYLSearchBarView.isSecureTextEntry` | Hides the typed characters (Android `inputType="textPassword"`). NO by default. | `CYLSearchBarView.isSecureTextEntry` [Android only: the iOS bridge does not read `isSecureTextEntry`] |
| `CYLSearchBarView.maximumTextLength` | The longest text a person can type (Android `maxLength`); 0 means no limit. 0 by default. | `CYLSearchBarView.maximumTextLength` [Android only: the iOS bridge does not read `maximumTextLength`] |
| `CYLSearchBarView.isIconified` | Shows only a search button instead of the field (Android `SearchView.isIconified`). Tapping the button opens the field and starts editing. NO by default. | `CYLSearchBarView.isIconified` [Android only: the iOS bridge does not read `isIconified`] |
| `CYLSearchBarView.iconifiedByDefault` | When YES, the field closes back to its icon when editing ends with no text (Android `setIconifiedByDefault`). NO by default. | `CYLSearchBarView.iconifiedByDefault` [Android only: the iOS bridge does not read `iconifiedByDefault`] |
| `CYLSearchBarView.expansionAnimation` | How the field opens and closes. `CYLSearchBarExpansionAnimationFade` by default. | `CYLSearchBarView.expansionAnimation` [Android only: the iOS bridge does not read `expansionAnimation`] |
| `CYLSearchBarView.iconPosition` | Where `iconButton` sits while iconified; the field opens from there. `CYLSearchBarIconPositionTrailing` by default. | `CYLSearchBarView.iconPosition` [Android only: the iOS bridge does not read `iconPosition`] |
| `CYLSearchBarView.animationDuration` | The length of the opening and closing animations, in seconds. 0.3 by default. | `CYLSearchBarView.animationDuration` [Android only: the iOS bridge does not read `animationDuration`] |
| `CYLSearchBarView.mode` | One field (`CYLSearchBarModeSingle`, the default) or several searches side by side (`CYLSearchBarModeMultiple`, iammert `MultiSearchView`). The text style (`placeholder`, `font`, `textColor`, `placeholderColor`, the keyboard options, `ma… | `CYLSearchBarView.mode` |
| `CYLSearchBarView.searches` | `CYLSearchBarModeMultiple`: the texts of the searches, completed searches first, then the one being typed. | `CYLSearchBarView.searches` |
| `CYLSearchBarView.selectedSearchIndex` | `CYLSearchBarModeMultiple`: the index of the selected search in `searches`, or `NSNotFound` when none is selected. | `CYLSearchBarWidgetController.selectedSearchIndex` |
| `CYLSearchBarView.isEditingNewSearch` | `CYLSearchBarModeMultiple`: YES while a new search is being typed (MultiSearchView `isInSearchMode`). | TODO |
| `CYLSearchBarView.newSearchButton` | `CYLSearchBarModeMultiple`: the button at the trailing end; it starts a new search, or completes the one being typed. VoiceOver reads it as "New search". | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchBarView.minimumTextLength` | `CYLSearchBarModeMultiple`: a search shorter than this is dropped by `-completeSearch`. 3 by default, as in MultiSearchView. | `CYLSearchBarView.minimumTextLength` [Android only: the iOS bridge does not read `minimumTextLength`] |
| `CYLSearchBarView.searchIndicatorColor` | `CYLSearchBarModeMultiple`: the color of the indicator under the selected search and of `newSearchButton`; the tint color when nil. | `CYLSearchBarView.searchIndicatorColor` [Android only: the iOS bridge does not read `searchIndicatorColor`] |
| `CYLSearchBarView.unselectedSearchAlpha` | `CYLSearchBarModeMultiple`: the opacity of the searches that are not selected, 0 to 1. 0.5 by default. | `CYLSearchBarView.unselectedSearchAlpha` [Android only: the iOS bridge does not read `unselectedSearchAlpha`] |
| `CYLSearchBarView.searchFieldWidth` | `CYLSearchBarModeMultiple`: the width of the field of a new search, in points (at least 44). 160 by default. | `CYLSearchBarView.searchFieldWidth` [Android only: the iOS bridge does not read `searchFieldWidth`] |
| `CYLSearchBarView.newSearchImage` | `CYLSearchBarModeMultiple`: the icon of `newSearchButton`. `magnifyingglass` by default. | `CYLSearchBarView.newSearchImage` [Android only: the iOS bridge does not read `newSearchImage`] |
| `CYLSearchBarView.removeSearchImage` | `CYLSearchBarModeMultiple`: the icon of the remove button on the selected search. `xmark.circle.fill` by default. | `CYLSearchBarView.removeSearchImage` [Android only: the iOS bridge does not read `removeSearchImage`] |
| `CYLSearchBarView.beginNewSearch()` | `CYLSearchBarModeMultiple`: starts a new search and shows the keyboard (MultiSearchView `search`). Does nothing while a search is being typed, or in `CYLSearchBarModeSingle`. | `CYLSearchBarWidgetController.beginNewSearch` |
| `CYLSearchBarView.completeSearch()` | `CYLSearchBarModeMultiple`: completes the search being typed (`completeSearch`). It becomes the selected search, or is dropped when shorter than `minimumTextLength`. | `CYLSearchBarWidgetController.completeSearch` |
| `CYLSearchBarView.addSearch(_:)` | `CYLSearchBarModeMultiple`: adds a completed search without typing it, and selects it. An empty text is ignored. | `CYLSearchBarWidgetController.addSearch` |
| `CYLSearchBarView.selectSearch(at:)` | `CYLSearchBarModeMultiple`: selects a search, like a tap on it. | `CYLSearchBarWidgetController.selectSearch` |
| `CYLSearchBarView.removeSearch(at:)` | `CYLSearchBarModeMultiple`: removes a search, like a tap on its remove button. The next search is selected, or the previous one when the last search went away. | `CYLSearchBarWidgetController.removeSearch` |
| `CYLSearchBarView.init(frame:)` | — | `CYLSearchBarView.new` |
| `CYLSearchBarView.init(coder:)` | Creates the bar from an archive (a storyboard or a XIB). | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchBarView.setText(_:submit:)` | Sets the text and, when `submit` is YES and the text is not empty, submits it as if the Search key were tapped (MaterialSearchView `setQuery`, lapism `setTextQuery`). | TODO |
| `CYLSearchBarView.submit()` | Submits the current text: asks `-searchBarView:shouldSubmitText:`, then calls `-searchBarViewSearchButtonClicked:`. Returns NO when the text is empty or the delegate refused it. | TODO |
| `CYLSearchBarView.showKeyboard()` | Starts editing and shows the keyboard. | `CYLSearchBarWidgetController.showKeyboard` |
| `CYLSearchBarView.pushesOnTap` | Whether a tap on the field does not edit but calls `onFirstLevelTap` (and `performFirstLevelTap()`): the bar of a first-level page (a tab root) shows the whole search look and a tap pushes the second-level search page. NO by default; no… | `CYLSearchBarView.pushesOnTap` |
| `CYLSearchBarView.onFirstLevelTap` | Called when the field of a `pushesOnTap` bar is tapped: push the second-level search page. The second-level page's bar brings its back button in and shrinks alongside the push (`embedInNavigationBar(of:)` does it), so the host only pushes. | `CYLSearchBarView.onFirstLevelTap` |
| `CYLSearchBarView.performFirstLevelTap()` | The tap of a first-level bar, also callable from code: runs `onFirstLevelTap`. | TODO |
| `CYLSearchBarView.isBackButtonShown` | Whether the back button (the navigation arrow before the field) is shown. | TODO |
| `CYLSearchBarView.backButtonProgress` | 1 while the bar's own back button (its navigation arrow before the field) is shown, 0 while it is hidden. It is for a host that puts the bar where no navigation controller supplies a back button (a plain view, a sheet); in a navigation b… | TODO |
| `CYLSearchBarView.showBackButton(animated:)` | Brings the back button (the navigation arrow) in from the left, the field shrinking to make room. | `CYLSearchBarView.showsBackButton`, `CYLSearchBarView.animatesBackButton` (read when the native view is created) [Android only: the iOS bridge does not read `animatesBackButton`] |
| `CYLSearchBarView.hideBackButton(animated:)` | Takes the back button out to the left, the field growing back. | TODO |
| `CYLSearchBarView.focusesOnAppear` | Whether the field takes focus (and the keyboard, with the search key, shows) every time the bar appears on screen, like a `viewDidAppear`: the first time its page is entered, after a push and pop, and after the app returns from the backg… | `CYLSearchBarView.focusesOnAppear` |
| `CYLSearchBarView.pageDepth` | The depth of the page the bar is on, set by a host that has no navigation controller to read: 0 is a first-level page, 1 or more a second-level or deeper one. -1 (the default) reads the navigation stack (`isOnSecondLevelOrDeeperPage`). | N/A: nothing to set; the widget derives it from its Flutter route (`ModalRoute`) and sends it to the native bar |
| `CYLSearchBarView.dismissesKeyboardOnOutsideTouch` | Whether a touch anywhere in the window outside this bar (a tap, or the start of a scroll or drag in any container) hides the keyboard while the field is editing: CYLDeallocBlockExecutor's `didTouchOutside`, observed only while editing. Y… | `CYLSearchBarView.dismissesKeyboardOnOutsideTouch` [Android only: the iOS bridge does not read `dismissesKeyboardOnOutsideTouch`] |
| `CYLSearchBarView.hideKeyboard()` | Ends editing and hides the keyboard. | TODO |
| `CYLSearchBarView.setIconified(_:animated:)` | Opens or closes the field, with `expansionAnimation` when `animated` is YES. Opening also starts editing. | TODO |
| `CYLSearchBarView.encodeRestorableState(with:)` | Saves the text, whether it is editing and whether it is iconified (`onSaveInstanceState`). | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchBarView.decodeRestorableState(with:)` | Restores the text, the iconified state and editing (`onRestoreInstanceState`). | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchBarView.traitCollectionDidChange(_:)` | — | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchBarView.tintColorDidChange()` | — | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchBarView.isEmbeddedInNavigationBar` | True after `embedInNavigationBar(of:)`: the bar is the title view of a navigation bar and fills its width. | TODO |
| `CYLSearchBarView.intrinsicContentSize` | — | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchBarView.sizeThatFits(_:)` | — | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchBarView.layoutSubviews()` | — | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchBarView.textFieldShouldBeginEditing(_:)` | Asks the delegate whether editing may start; a refusal reports a tap instead. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchBarView.textFieldShouldReturn(_:)` | The return key submits the text. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchBarView.textField(_:shouldChangeCharactersIn:replacementString:)` | Enforces `maximumTextLength`; deleting is always allowed. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchBarView.textFieldDidBeginEditing(_:)` | Reports the start of editing. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchBarView.textFieldDidEndEditing(_:)` | Clears the text and closes to the icon when configured, then reports the end of editing. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchBarView.becomeFirstResponder()` | Starts editing in the text field. | `CYLSearchBarWidgetController.showKeyboard` |
| `CYLSearchBarView.resignFirstResponder()` | Ends editing; the bar itself also gives up first responder as UIKit expects. | TODO |
| `CYLSearchBarItem` | One element after the text of a `CYLSearchBarView`: a model independent of its view, like `CYLFlatDesignTabBarItem`. Append it with `-[CYLSearchBarView addItem:]`; its view is `itemView`. | `CYLSearchBarItem` |
| `CYLSearchBarItem.style` | How the item looks (icon, divider or text); set when the item is created. | `CYLSearchBarItem.style` |
| `CYLSearchBarItem.title` | The text of a text item, and the VoiceOver label of an icon item without `accessibilityLabel`. | `CYLSearchBarItem.title` |
| `CYLSearchBarItem.image` | The icon (a template image is tinted with `tintColor`). | `CYLSearchBarItem.image` |
| `CYLSearchBarItem.selectedImage` | The icon while `selected` is YES; nil uses `image`. | `CYLSearchBarItem.selectedImage` [Android only: the iOS bridge does not read `selectedImage`] |
| `CYLSearchBarItem.animatedImage` | An animated icon (`+[UIImage animatedImageWithImages:duration:]`), drawn instead of `image` when set. | TODO |
| `CYLSearchBarItem.animationURL` | An animated icon file (Lottie .json, .pag, .riv, .svga, .gif), drawn by the item's `CYLTagButton` (a `CYLAnimatedItemView`) when the app adds the engine of its type (`CYLAnimatedItem/<Type>`; the core adds none) and played on each tap. O… | `CYLSearchBarItem.animationURL` |
| `CYLSearchBarItem.animationLoops` | Whether `animationURL` plays again after each pass; NO plays once on each tap. The same on every platform. | `CYLSearchBarItem.animationLoops` |
| `CYLSearchBarItem.animationSpeed` | The playback speed of `animationURL`; 1 is the file's own. An engine without speed ignores it. The same on every platform. | `CYLSearchBarItem.animationSpeed` |
| `CYLSearchBarItem.restartAnimation()` | Plays `animationURL` again from the start, as a tap does. Does nothing without an animation. The same on every platform. | `CYLSearchBarWidgetController.restartItemAnimation` (by index) |
| `CYLSearchBarItem.imageSize` | The icon size; zero uses 20 x 20 pt. | `CYLSearchBarItem.imageSize` [Android only: the iOS bridge does not read `imageSize`] |
| `CYLSearchBarItem.itemAccessibilityLabel` | What VoiceOver reads; nil reads `title`. | `CYLSearchBarItem.itemAccessibilityLabel` [Android only: the iOS bridge does not read `itemAccessibilityLabel`] |
| `CYLSearchBarItem.itemAccessibilityIdentifier` | A test identifier for the item view. | `CYLSearchBarItem.accessibilityIdentifier` |
| `CYLSearchBarItem.isEnabled` | NO dims the item and ignores taps. YES by default. | `CYLSearchBarItem.isEnabled` |
| `CYLSearchBarItem.isSelectable` | YES makes each tap toggle `selected` (a filter that stays on). NO by default. | `CYLSearchBarItem.isSelectable` |
| `CYLSearchBarItem.isSelected` | The selected state (drawn with `selectedImage`, `selectedBackgroundColor` and the selected title attributes). | `CYLSearchBarItem.isSelected` |
| `CYLSearchBarItem.tintColor` | The icon and title color; nil uses the bar's `itemTintColor`. | `CYLSearchBarItem.tintColor` [Android only: the iOS bridge does not read `tintColor`] |
| `CYLSearchBarItem.backgroundColor` | The item background; nil is clear. | `CYLSearchBarItem.backgroundColor` [Android only: the iOS bridge does not read `backgroundColor`] |
| `CYLSearchBarItem.selectedBackgroundColor` | The item background while selected; nil uses `backgroundColor`. | `CYLSearchBarItem.selectedBackgroundColor` [Android only: the iOS bridge does not read `selectedBackgroundColor`] |
| `CYLSearchBarItem.contentInsets` | Space around the icon and title inside the item; `UIEdgeInsetsZero` uses the style's default. | `CYLSearchBarItem.contentInsets` [Android only: the iOS bridge does not read `contentInsets`] |
| `CYLSearchBarItem.automaticCornerRadius` | `cornerRadius` that follows the item: 10 pt with a background, square without one. | `CYLSearchBarItem.cornerRadius` (leave it unset) [Android only: the iOS bridge does not read `cornerRadius`] |
| `CYLSearchBarItem.cornerRadius` | The corner radius of the item's background and border, in points: 0 is square, `CYLAnimatedItemCornerRadiusCapsule` a capsule, `automaticCornerRadius` (the default) 10 pt with a background and square without one. The icon, the background… | `CYLSearchBarItem.cornerRadius` [Android only: the iOS bridge does not read `cornerRadius`] |
| `CYLSearchBarItem.borderColor` | The border color of the item's own outline; nil (the default) draws none. | `CYLSearchBarItem.borderColor` [Android only: the iOS bridge does not read `borderColor`] |
| `CYLSearchBarItem.borderWidth` | The width of the item's own outline, in points; 0 by default. | `CYLSearchBarItem.borderWidth` [Android only: the iOS bridge does not read `borderWidth`] |
| `CYLSearchBarItem.itemHeight` | The height of the item in points; 0 (the default) is the 36 pt touch size. | `CYLSearchBarItem.itemHeight` [Android only: the iOS bridge does not read `itemHeight`] |
| `CYLSearchBarItem.imagePositionAdjustment` | Moves the icon without changing the item's size. | `CYLSearchBarItem.imagePositionAdjustment` [Android only: the iOS bridge does not read `imagePositionAdjustment`] |
| `CYLSearchBarItem.titlePositionAdjustment` | Moves the title without changing the item's size. | `CYLSearchBarItem.titlePositionAdjustment` [Android only: the iOS bridge does not read `titlePositionAdjustment`] |
| `CYLSearchBarItem.badgeValue` | The badge text; nil hides the badge, an empty string draws a dot. | `CYLSearchBarItem.badgeValue` |
| `CYLSearchBarItem.badgeColor` | The badge background; nil is system red. | `CYLSearchBarItem.badgeColor` [Android only: the iOS bridge does not read `badgeColor`] |
| `CYLSearchBarItem.badgeSize` | The smallest badge size; zero uses 16 x 16 pt (a dot is 8 x 8 pt). | `CYLSearchBarItem.badgeSize` [Android only: the iOS bridge does not read `badgeSize`] |
| `CYLSearchBarItem.badgeContentInsets` | Space around the badge text. | `CYLSearchBarItem.badgeContentInsets` [Android only: the iOS bridge does not read `badgeContentInsets`] |
| `CYLSearchBarItem.badgePositionAdjustment` | Moves the badge from the icon's top trailing corner. | `CYLSearchBarItem.badgePositionAdjustment` [Android only: the iOS bridge does not read `badgePositionAdjustment`] |
| `CYLSearchBarItem.handler` | Called on each tap, after `-searchBarView:didSelectItem:`. | `CYLSearchBarItem.onTap` |
| `CYLSearchBarItem.searchBarView` | The bar the item was appended to; nil before `-addItem:` and after `-removeItem:`. | N/A: a native view; no native view handle crosses to Dart |
| `CYLSearchBarItem.index` | The item's position in its bar's `items`; `NSNotFound` when it is in no bar. | `CYLSearchBarView.onItemSelected` (passed with a tap) |
| `CYLSearchBarItem.itemView` | The item's view, a `CYLTagButton` (CollectionViewClassifyMenu) created on first use. The bar adds it inside its field and sends its taps to `-searchBarView:didSelectItem:` and `handler`. | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchBarItem.init(style:title:image:)` | An item of the given style with a title and an icon. | `CYLSearchBarItem.new` |
| `CYLSearchBarItem.init(title:image:)` | An icon item, or a text item when the title is set and the image is nil. | `CYLSearchBarItem.icon`, `CYLSearchBarItem.text` |
| `CYLSearchBarItem.init(title:image:selectedImage:)` | Like `-initWithTitle:image:`, with an icon for the selected state. | `CYLSearchBarItem.title`, `CYLSearchBarItem.image`, `CYLSearchBarItem.selectedImage` [Android only: the iOS bridge does not read `selectedImage`] |
| `CYLSearchBarItem.iconItem(image:title:handler:)` | An icon item: the title is what VoiceOver reads. | `CYLSearchBarItem.icon` |
| `CYLSearchBarItem.textItem(title:handler:)` | A text item (a "Search" button). | `CYLSearchBarItem.text` |
| `CYLSearchBarItem.divider()` | A divider between two items. | `CYLSearchBarItem.divider` |
| `CYLSearchBarItem.item(dictionary:)` | An item from plain values, for the cross-platform wrappers (Flutter, React Native): `style` (`icon`, `divider`, `text`), `title`, `image` (`camera`, `mic`, `search`, `back`, else an asset or SF Symbol name), `accessibilityIdentifier`, `i… | `CYLSearchBarItem.new` (the widget sends plain values to the native view, which builds the item) |
| `CYLSearchBarItem.setTitleTextAttributes(_:for:)` | The title attributes for a state (`UIControlStateNormal`, `UIControlStateSelected`, `UIControlStateDisabled`). | TODO |
| `CYLSearchBarItem.titleTextAttributes(for:)` | The title attributes set for a state, or nil. | TODO |
| `CYLSearchBarItem.setBadgeTextAttributes(_:for:)` | The badge text attributes for a state. | TODO |
| `CYLSearchBarItem.badgeTextAttributes(for:)` | The badge text attributes set for a state, or nil. | TODO |
| `CYLSearchBarItem.actualBadgeSuperView()` | The view the badge is drawn in (the item view). | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchControllerDelegate` | What a `CYLSearchController` asks of its owner (QMUI `QMthe system search controllerDelegate`): the search results (called on every text change) and the data source and delegate of the results table view, plus optional life cycle callbacks. | `CYLSearchView.onTextChanged`, `CYLSearchView.results` |
| `CYLSearchControllerDelegate.-searchController:updateResultsForSearchString:` | Called when the text of the search bar changes, also with "" (the first activation, all text deleted, the clear button), as UIKit does. Reload `searchController.tableView` here. | `CYLSearchView.onTextChanged`, `CYLSearchView.results` |
| `CYLSearchControllerDelegate.-searchController:didLoadSearchResultsTableView:` | Called once when the results table view is created, to register cells or change its style. | N/A: hands over a native table view to configure; no native view handle crosses to Dart |
| `CYLSearchControllerDelegate.-searchController:willShowEmptyView:` | Called before the empty view is shown, to change its look. | TODO |
| `CYLSearchController` | A search over `contentsViewController`: the core's search field `searchBar` (`CYLSearchBarView`), and, while the search is active, a page below the field with the launch view (recent searches or suggestions) while the text is empty, the… | `CYLSearchView` (the page is the search UI) |
| `CYLSearchController.searchResultsDelegate` | The owner of the results: its data source and delegate drive the results table view, and it is told about the text and the life cycle. Held weakly. | `CYLSearchView.results`, `CYLSearchView.onSelectResult` |
| `CYLSearchController.searchResultsController` | The view controller that shows the results: a table view controller unless the controller was created with `init(contentsViewController:resultsViewController:)`. | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchController.searchBar` | The search field, the core's `CYLSearchBarView`; use it as a table header or in a navigation item. | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchController.tableView` | The results table view; `nil` unless the results controller is a `UITableViewController`. | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchController.highlightsResultMatches` | Gives the first match of the search text in each row of the results table `resultMatchHighlightColor` (the tint color by default), after `searchResultsDelegate` configured the row. While it is on, the table's `dataSource` is a forwarding… | `CYLSearchView.highlightsResultMatches` |
| `CYLSearchController.resultMatchHighlightColor` | The color of the highlighted match; nil uses the tint color. | `CYLSearchView.resultMatchHighlightColor` |
| `CYLSearchController.launchView` | A view shown over the contents below the field while the search is active and the text is empty (QMUI `launchView`); nil shows none. | `CYLSearchView.launchViewBuilder` |
| `CYLSearchController.showsSuggestionsLaunchView` | Whether `launchView` is the built-in one (the recent searches of `historyStore`, else `suggestions`, as tags). | TODO |
| `CYLSearchController.suggestions` | The suggestions of the built-in launch view. | `CYLSearchView.suggestions` |
| `CYLSearchController.dimmingColor` | The color of a dimming view over the contents while the search is active and the text is empty (no launch view); a tap on it leaves the search. nil shows none. | `CYLSearchView.scrimColor` |
| `CYLSearchController.isActive` | Whether the search is active; setting it does not animate. | `CYLSearchViewWidgetController.isActive` |
| `CYLSearchController.alwaysShowsSearchResultsController` | Shows the results view controller even while the text is empty (QMUI `qmui_alwaysShowsSearchResultsController`); the launch view is dropped. | TODO |
| `CYLSearchController.supportsSwipeToDismissSearch` | Whether a swipe from the left screen edge leaves the search while it is active. NO by default. | `CYLSearchView.supportsSwipeToDismissSearch` |
| `CYLSearchController.swipeGestureRecognizer` | The recognizer of the swipe; nil until the search was first active with `supportsSwipeToDismissSearch`. | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchController.searchBarMaxY` | The bottom edge of the search field in the coordinates of its window; 0 while it is not in a window. | TODO |
| `CYLSearchController.isEmptyViewShowing` | Whether an empty view is showing. | TODO |
| `CYLSearchController.noResultsText` | The text of the empty view `CYLSearchController` shows by itself when the text is not empty and the results table has no row; nil shows none. | `CYLSearchView.noResultsText` |
| `CYLSearchController.historyStore` | The history of submitted queries the built-in launch view shows; a return key or a tapped tag submits. | `CYLSearchViewWidgetController.history`, `CYLSearchViewWidgetController.clearHistory` |
| `CYLSearchController.historyDidChangeNotification` | Posted when a submitted query is added to `historyStore`; `userInfo["query"]` is the query. | `CYLSearchView.onHistoryChanged` |
| `CYLSearchController.init(contentsViewController:resultsViewController:)` | Creates a search controller for `contentsViewController` that shows its results in `resultsViewController` (QMUI `initWithContentsViewController:resultsViewController:`). | `CYLSearchView.new` (push it as a route) |
| `CYLSearchController.init(contentsViewController:resultsTableViewStyle:)` | Creates a search controller whose results are a table view of `resultsTableViewStyle` (QMUI `initWithContentsViewController:resultsTableViewStyle:`). | `CYLSearchView.new` (push it as a route) |
| `CYLSearchController.init(contentsViewController:)` | Creates a search controller with a plain results table view (QMUI `initWithContentsViewController:`). | `CYLSearchView.new` (push it as a route) |
| `CYLSearchController.init(coder:)` | Not available: create the controller with its contents view controller. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchController.setActive(_:animated:)` | Enters or leaves the search (QMUI `setActive:animated:`). | `CYLSearchViewWidgetController.setActive` |
| `CYLSearchController.searchOpen` | Whether the search is active (`CYLSearchView.searchOpen`); the same as `isActive`. | `CYLSearchViewWidgetController.isActive` |
| `CYLSearchController.showSearch(animated:)` | Starts the search with animation (`CYLSearchView.showSearch(animated:)`); `setActive(true, animated:)`. | `CYLSearchViewWidgetController.setActive` |
| `CYLSearchController.closeSearch(animated:)` | Leaves the search (`CYLSearchView.closeSearch(animated:)`); `setActive(false, animated:)`. | `CYLSearchViewWidgetController.setActive` |
| `CYLSearchController.installSearchBar(asHeaderOf:)` | Shows the search field as the table view's header (QMUI `qmui_usedAsTableHeaderView`) and keeps this controller alive as long as the table view lives. It also sets the table's estimated row, header and footer heights to 0, adds the botto… | `CYLSearchListView.searchBar` |
| `CYLSearchController.install(in:)` | Puts the search field into `navigationItem` as its title view (`embedInNavigationBar(of:)` of the core), and keeps this controller alive with the contents view controller (a caller who drops its own reference does not crash on the first… | `CYLSearchView.new` (placed in the widget tree) |
| `CYLSearchController.snapsHeaderSearchBar` | Whether a header search field settles fully shown or fully hidden when a drag ends. YES by default. | `CYLSearchListView.snapsHeaderSearchBar` |
| `CYLSearchController.showEmptyView(text:detailText:buttonTitle:buttonAction:)` | Shows an empty view with a text, a detail text and a button over the results (QMUI `showEmptyViewWithText:detailText:buttonTitle:buttonAction:`); nothing happens while the text is empty. | TODO |
| `CYLSearchController.showEmptyView(scenario:)` | Shows one of CYLTableViewPlaceHolder's scenarios over the results; nothing happens while the text is empty. | TODO |
| `CYLSearchController.hideEmptyView()` | Removes the empty view. | TODO |
| `CYLSearchController.searchBarViewDidBeginEditing(_:)` | The field began editing: the search becomes active. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchController.searchBarView(_:textDidChange:)` | The text changed: the results update. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchController.searchBarViewCancelButtonClicked(_:)` | Cancel was tapped: the search ends. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchController.gestureRecognizerShouldBegin(_:)` | The swipe begins only while the search is active. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchController.gestureRecognizer(_:shouldBeRequiredToFailBy:)` | The navigation controller's pop gestures wait for the search swipe to fail. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchNavigationBar` | A navigation bar the core creates for a view controller that has none, holding the search bar as its title view, attached to the top edge so its background reaches under the status bar. | `CYLSearchBarView.embedsInNavigationBar` |
| `CYLSearchNavigationBar.standardHeight` | The height of a navigation bar below the status bar, 44 pt. | TODO |
| `CYLSearchNavigationBar.init(frame:)` | — | `CYLSearchBarView.embedsInNavigationBar` |
| `CYLSearchNavigationBar.backHandler` | Called when the back button is tapped (a bar made with `showsBackButton`); the bar itself never pops, the host decides (a Flutter route pops, a React Native screen closes). | `CYLSearchBarView.onBackPressed` |
| `CYLSearchNavigationBar.holding(_:)` | A navigation bar holding `searchBar` as its title view, with the bar set up for it (36 pt field, no side inset of its own, `isEmbeddedInNavigationBar`). The bridges use it as the content of their native view. | `CYLSearchBarView.embedsInNavigationBar` |
| `CYLSearchNavigationBar.holding(_:showsBackButton:)` | As `holding(_:)`, and with `showsBackButton` the bar has the back button of a second-level page on its leading side (a root item titled "Back" below the item of the search bar); the search bar takes the width that is left. A tap on it ca… | `CYLSearchBarView.embedsInNavigationBar`, `CYLSearchBarView.showsBackButton` |
| `CYLSearchNavigationBar.navigationBar(_:shouldPop:)` | The back button was tapped: the host's `backHandler` runs, the bar keeps its items. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchNavigationBar.position(for:)` | Attached to the top edge: the background extends under the status bar. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchBarView.embedInNavigationBar(of:)` | Puts this bar into the navigation bar of `viewController` and returns that navigation bar; a navigation bar always exists afterwards. With a `navigationController` the bar becomes the `navigationItem`'s title view and the controller's ow… | `CYLSearchBarView.embedsInNavigationBar` |
| `CYLSearchBarView.applyNavigationFieldStyle()` | The look of the input box of a navigation bar, the one every screen uses: a bordered capsule (`.bordered`, corner radius 18) with a soft shadow, an opaque white (light) or black (dark) fill, no magnifier, 16 pt text that scales with Dyna… | `CYLSearchBarView.navigationFieldStyle` |
| `CYLSearchBarPreset` | The looks of a search bar the core ships, one per tab of the example (`CYLSearchBarView.applyPreset(_:)`); the same names on every platform. | TODO |
| `CYLSearchBarPreset.navigationField` | The navigation field, the Discover look (bordered capsule radius 18, soft shadow, no magnifier, opaque fill). | `CYLSearchBarView.navigationFieldStyle` |
| `CYLSearchBarPreset.pill` | A borderless full capsule with a magnifier. | TODO |
| `CYLSearchBarPreset.rounded` | A borderless rounded rectangle (radius 10) with a magnifier. | TODO |
| `CYLSearchBarPreset.outlined` | A bordered rounded rectangle (radius 8) with a magnifier. | TODO |
| `CYLSearchBarPreset.centeredCapsule` | A bordered full capsule with a magnifier, a soft shadow and a centered placeholder. | TODO |
| `CYLSearchBarView.applyPreset(_:)` | Applies one of the core's looks. Every preset starts from the plain look, so applying another one replaces the first. Call it before `addItem(_:)` and `embedInNavigationBar(of:)`. | `CYLSearchBarView.navigationFieldStyle` (the `navigationField` preset only) |
| `CYLSearchResources` | Images and localized strings of `CYLSearchViewController.bundle`, the resource bundle of this pod. | TODO |
| `CYLSearchResources.resourceBundle` | The resource bundle, found next to this class's framework or in the main bundle; nil when it is missing. | N/A: a native resource bundle; no handle crosses to Dart |
| `CYLSearchResources.historyDidChangeNotification` | Posted after a built-in history store changed (a query was added or removed, or the history cleared), whoever changed it: the object is the store, and `userInfo` holds `"policy"` (the raw value of `CYLSearchSuggestionCachePolicy`) and `"… | `CYLSearchView.onHistoryChanged` |
| `CYLSearchResources.suggestionCache(policy:name:)` | The built-in store of submitted queries (database, `NSUserDefaults` or file, newest first, no duplicates) that `CYLSearchView` uses, for other search screens such as `CYLSearchController.historyStore`; nil for the policy none. | TODO |
| `CYLSearchResources.image(named:)` | An image of the resource bundle, or nil (logged) when it is missing. | TODO |
| `CYLSearchResources.localizedString(forKey:)` | The text of `key` in the language the app shows (the preferred languages), English when the key has no translation, or the key itself (logged) when it is missing everywhere. | TODO |
| `CYLSearchResources.localizedString(forKey:language:)` | The text of `key` in `language` (for example "zh-Hans"), or in the preferred languages when `language` is nil. | TODO |
| `CYLSearchSuggestionCachePolicy` | Where the suggestion cache keeps the submitted queries. More policies can be added later; an app can also plug in its own store through `CYLSearchSuggestionCache`. | `CYLSearchSuggestionCachePolicy` |
| `CYLSearchSuggestionCachePolicy.none` | No cache: the suggestion list shows only `suggestions`. | `CYLSearchSuggestionCachePolicy.none` |
| `CYLSearchSuggestionCachePolicy.database` | A SQLite database in the app's Application Support folder (the local cache, the default). | `CYLSearchSuggestionCachePolicy.database` |
| `CYLSearchSuggestionCachePolicy.userDefaults` | `NSUserDefaults`, as the legacy `CYLSearchController` did. | `CYLSearchSuggestionCachePolicy.userDefaults` |
| `CYLSearchSuggestionCachePolicy.sandboxFile` | A JSON file in the app's sandbox (Application Support). | `CYLSearchSuggestionCachePolicy.sandboxFile` |
| `CYLSearchSuggestionCache` | A store of submitted queries, newest first. `CYLSearchView` makes the built-in store of its `suggestionCachePolicy`; implement this protocol and set `CYLSearchView.suggestionCache` to use another store. | TODO |
| `CYLSearchSuggestionCache.cachedQueries` | The cached queries, newest first. | TODO |
| `CYLSearchSuggestionCache.addQuery` | Adds `query` at the front; an equal query already cached moves to the front instead of being repeated. | TODO |
| `CYLSearchSuggestionCache.removeQuery` | Removes `query`. | TODO |
| `CYLSearchSuggestionCache.removeAllQueries` | Removes every cached query. | TODO |
| `CYLSearchTableViewController` | A table view controller that can show a `CYLSearchBarView` as its table header, with the `CYLSearchController` that drives it (QMUI's `QMUICommonTableViewController (Search)`). Set `showsSearchBar`; configure the bar in `setUpSearchBar()… | `CYLSearchListView` |
| `CYLSearchTableViewController.showsSearchBar` | Whether the search bar is shown as the table header (QMUI `shouldShowSearchBar`, default `false`). The controller and the bar are created, or removed, once the view is loaded: a value set before `viewDidLoad` takes effect in `viewDidLoad… | `CYLSearchListView.showsSearchBar` |
| `CYLSearchTableViewController.searchController` | The search controller, `nil` while `showsSearchBar` is off or the view is not loaded (QMUI `searchController`). | TODO |
| `CYLSearchTableViewController.searchBar` | The search bar that is the table header, `nil` while `showsSearchBar` is off or the view is not loaded (QMUI `searchBar`). | `CYLSearchListView.searchBar` |
| `CYLSearchTableViewController.hidesSearchBarWhenEmptyViewShowing` | Whether the search bar leaves the table header while an empty view shows and returns when it is hidden (QMUI `shouldHideSearchBarWhenEmptyViewShowing`, default `false`). | `CYLSearchListView.hidesSearchBarWhenEmptyViewShowing` |
| `CYLSearchTableViewController.hidesSearchBarInitially` | Whether the table is scrolled so that the search bar is out of sight when it is first shown (QMUI `shouldHideTableHeaderViewInitial`, default `false`), and again each time the bar returns after an empty view. | `CYLSearchListView.hidesSearchBarInitially` |
| `CYLSearchTableViewController.isEmptyViewShowing` | Whether the empty view is on screen. | TODO |
| `CYLSearchTableViewController.viewDidLoad()` | — | TODO |
| `CYLSearchTableViewController.viewWillAppear(_:)` | — | TODO |
| `CYLSearchTableViewController.viewDidLayoutSubviews()` | — | TODO |
| `CYLSearchTableViewController.setUpSearchBar()` | Called once after the search controller and the bar are created and before the bar becomes the table header: set the bar's style, margins and accessory views here (QMUI `initSearchController`, which subclasses extend). | TODO |
| `CYLSearchTableViewController.searchController(_:updateResultsFor:)` | Called with every text change of the search, also with "" (QMUI `searchController:updateResultsForSearchString:`); does nothing by default. | `CYLSearchView.onTextChanged`, `CYLSearchView.results` |
| `CYLSearchTableViewController.showEmptyView(text:detailText:)` | Shows CYLTableViewPlaceHolder's placeholder with a title and an optional detail over the table (QMUI `showEmptyViewWithText:detailText:buttonTitle:buttonAction:`, without the button). With `hidesSearchBarWhenEmptyViewShowing` the search… | `CYLSearchListView.emptyView` (any widget) |
| `CYLSearchTableViewController.showEmptyView(scenario:)` | Shows one of CYLTableViewPlaceHolder's scenarios over the table (the placeholder `CYLSearchView` shows for empty results). | TODO |
| `CYLSearchTableViewController.hideEmptyView()` | Removes the empty view; with `hidesSearchBarWhenEmptyViewShowing` the search bar returns to the header, hidden again if `hidesSearchBarInitially` is on (issue #128). | `CYLSearchListView.emptyView` (set it to null) |
| `CYLSearchTagListHeader` | The refresh icon and text of a tag list's section header, one place for every bridge. | TODO |
| `CYLSearchTagListHeader.refreshImage` | The refresh icon, the SF Symbol "arrow.clockwise": the icon is the default, not a text button. | TODO |
| `CYLSearchTagListHeader.refreshAccessibilityLabel` | The VoiceOver label of the refresh icon, in the language the app shows ("Refresh", 更新, 刷新, 重新整理). | TODO |
| `CYLSearchTagListHeader.applyRefreshIcon(to:)` | Sets the refresh icon as the icon of `list`'s header More button (`menuShowsMoreButton(inSection:)`), in place of the three dots. | TODO |
| `CYLSearchTagListStyle` | The search bar core's default style of a tag list, the look of the iOS example's recent searches. | TODO |
| `CYLSearchTagListStyle.tagCornerRadius` | The corner radius of every tag, in points. The default `CYLAnimatedItemCornerRadiusCapsule` (CYLAnimatedItem's one named constant, 1000; pass it, never the literal) is a capsule, as in the iOS example's recent searches; 0 is square corne… | TODO |
| `CYLSearchTagListStyle.tagBackgroundStyle` | The background of every tag, handed to CollectionViewClassifyMenu's `CYLMenuStyle.backgroundStyle`: `.flat` by default (the tag's own colors), `.liquidGlass` for the glass material (flat below iOS 26). | TODO |
| `CYLSearchTagListStyle.styleCustomizer` | Called with the style after the defaults are set, to change any value of it. nil by default. | TODO |
| `CYLSearchTagListStyle.applyDefaults(to:)` | Sets the defaults on `style`: white tags with a 1 pt separator border and `tagCornerRadius`, 17 pt text, 36 pt high, 12 pt apart, a 16 pt section inset, a bold 20 pt section header and a clear list background (the page's color shows thro… | TODO |
| `CYLSearchTagListStyle.applyDefaultStyle(to:)` | Sets the defaults on `list`'s style (a copy, so the list's other values stay), and the refresh icon of its header (`CYLSearchTagListHeader`). | TODO |
| `CYLSearchTagListStyle.applyGrid(columns:to:)` | Turns `list` into a grid of `columns` plain titles per row (CollectionViewClassifyMenu's `gridStyle(itemsPerRow:)`, 17 pt medium text, 36 pt rows 16 pt apart, a tag's own image at its own size), the look of the iOS example's discover top… | `CYLTagListView.columns` |
| `CYLSearchTagListStyle.applyBackgroundStyle(named:to:)` | Sets the background of every tag of `list` by name, the one parameter of a Liquid Glass list: "liquidGlass" (case-insensitive) is the glass material (flat below iOS 26), anything else, "" or "flat" is flat. The list's other style values… | `CYLTagListView.backgroundStyle` |
| `CYLSearchSuggestionStyle` | How the suggestions are shown under the search bar (`CYLSearchView.suggestionStyle`). | `CYLSearchSuggestionStyle` |
| `CYLSearchSuggestionStyle.list` | One suggestion per row with its icon, in `suggestionsTableView`. | `CYLSearchSuggestionStyle.list` |
| `CYLSearchSuggestionStyle.tags` | Tags that wrap like words, in `suggestionsTagView` (CollectionViewClassifyMenu's `CYLTagListView`). | `CYLSearchSuggestionStyle.tags` |
| `CYLSearchViewDelegate` | Events of a `CYLSearchView`: opening and closing, the query, focus, suggestions and the voice button. | `CYLSearchView` (its callbacks) |
| `CYLSearchViewDelegate.-searchViewWillShow:` | The search view is about to open, before the animation starts (`CYLSearchControllerDelegate`'s `willPresentSearchController:`). | `CYLSearchView.onWillShow` |
| `CYLSearchViewDelegate.-searchViewWillClose:` | The search view is about to close, before the animation starts (`CYLSearchControllerDelegate`'s `willDismissSearchController:`). | `CYLSearchView.onWillClose` |
| `CYLSearchViewDelegate.-searchViewDidShow:` | The search view finished opening (MaterialSearchView `onSearchViewShown`). | `CYLSearchView.onDidShow` |
| `CYLSearchViewDelegate.-searchViewDidClose:` | The search view finished closing (MaterialSearchView `onSearchViewClosed`). | `CYLSearchView.onClose` |
| `CYLSearchViewDelegate.-searchView:textDidChange:` | The query changed (`onQueryTextChange`). | `CYLSearchView.onTextChanged` |
| `CYLSearchViewDelegate.-searchView:didSubmitText:` | The query was submitted (`onQueryTextSubmit`). Return YES when you handled it and the search view stays open; return NO (or leave this method out) to let the search view close. | `CYLSearchView.onSubmitted` (the "handled" return value is not offered) |
| `CYLSearchViewDelegate.-searchView:didChangeFocus:` | The field started or stopped editing (lapism `OnFocusChangeListener`). | TODO |
| `CYLSearchViewDelegate.-searchView:didSelectSuggestion:atIndex:` | A suggestion was tapped (MaterialSearchView `setOnItemClickListener`). The field shows it first, and it is submitted when `submitsOnSuggestionSelection` is YES. | `CYLSearchView.onSuggestionSelected` |
| `CYLSearchViewDelegate.-searchViewVoiceButtonClicked:` | The voice button was tapped. Start speech recognition and pass the result to `-setQuery:submit:`. | TODO |
| `CYLSearchViewDelegate.-searchViewNavigationButtonClicked:` | The navigation button (the back arrow by default) was tapped. Without this method it closes the search view. | TODO |
| `CYLSearchViewDelegate.-searchView:didSelectResult:` | A row of `resultsTableView` was tapped (was `-searchResultsViewController:didSelectResult:`). | `CYLSearchView.onSelectResult` |
| `CYLSearchViewDataSource` | Supplies the results of a `CYLSearchView` and configures their cells (was `CYLSearchResultsDataSource`). While it is set and the query is not empty, `resultsTableView` lists the results under the search bar instead of the suggestions. | `CYLSearchView.results` (a list of strings instead of a data source) |
| `CYLSearchViewDataSource.-searchView:resultsForQuery:` | The results for `query` (never empty: an empty query shows the suggestions instead). | `CYLSearchView.results`, `CYLSearchView.onTextChanged` (update the list as the query changes) |
| `CYLSearchViewDataSource.-searchView:configureResultCell:withResult:` | Shows `result` in `cell`, a row of `resultsTableView`. | TODO |
| `CYLSearchView` | A search page that opens over its host view: a `CYLSearchBarView` at the top of the safe area, a divider, a list of suggestions filtered as you type, the results of `resultsDataSource`, and an optional content view of yours below (Miguel… | `CYLSearchView` |
| `CYLSearchView.delegate` | Receives the events of the search view. | `CYLSearchView.onTextChanged`, `CYLSearchView.onSubmitted`, `CYLSearchView.onSuggestionSelected`, `CYLSearchView.onClose` (callbacks) |
| `CYLSearchView.searchBarView` | The search bar at the top. Style it directly (placeholder, colors, icons, keyboard, voice button). | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchView.dividerView` | The line under the search bar. | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchView.suggestionsTableView` | The table that lists the suggestions. | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchView.suggestionsTagView` | The tags that show the suggestions when `suggestionStyle` is `CYLSearchSuggestionStyleTags` (CollectionViewClassifyMenu's `CYLTagListView`). Style it directly: `style`, spacing, rows, colors. | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchView.suggestionsFoldControl` | The fold control of the tag suggestions (CollectionViewClassifyMenu's `CYLMenuFoldControl`). An inline chevron as the last tag by default, as in the example's Discover page: tap it to show every row, again to fold. Position `CYLMenuFoldC… | `CYLSearchView.suggestionsFoldControlPosition`, `CYLSearchView.suggestionsFoldControlContent` |
| `CYLSearchView.suggestionsFoldedRowCount` | The rows of tag suggestions shown while folded. 2 by default; 0 shows every row. | `CYLSearchView.suggestionsFoldedRowCount` |
| `CYLSearchView.suggestionStyle` | How the suggestions are shown: tags (`CYLSearchSuggestionStyleTags`, the default, folded to `suggestionsFoldedRowCount` rows with the fold control as the last tag) or a list (`CYLSearchSuggestionStyleList`). A tapped tag works like a tap… | `CYLSearchView.suggestionStyle` |
| `CYLSearchView.showsEmptyResultsPlaceholder` | Shows CYLTableViewPlaceHolder's placeholder for `emptyResultsScenario` under the search bar while a non-empty query matches no suggestion, in both suggestion styles, or `resultsDataSource` returns no result. NO by default. | `CYLSearchView.showsEmptyResultsPlaceholder` |
| `CYLSearchView.noResultsText` | The title of the empty results placeholder, with the bundled "no results" animation (the component `CYLSearchController.noResultsText` shows). A text that is not empty also turns the placeholder on, as `showsEmptyResultsPlaceholder` does… | `CYLSearchView.noResultsText` |
| `CYLSearchView.emptyResultsScenario` | The CYLTableViewPlaceHolder scenario of that placeholder. `CYLPlaceholderScenarioNoSearchResults` (an icon, a title and a hint) by default; `CYLPlaceholderScenarioNoContent` shows the plain empty state. | `CYLSearchView.emptyResultsScenario` |
| `CYLSearchView.emptyResultsView` | The placeholder shown for empty results (CYLTableViewPlaceHolder's `CYLPlaceholderStackView`), created the first time it is shown; nil before. Style it after it appears, or change `emptyResultsScenario`. | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchView.resultsDataSource` | Supplies the results (was `CYLSearchController`'s and `CYLSearchResultsViewController`'s `searchDataSource`). While it is set and the query is not empty, `resultsTableView` lists them under the search bar and the suggestions are hidden;… | `CYLSearchView.results` |
| `CYLSearchView.resultsTableView` | The table that lists `searchResults` (was `CYLSearchResultsViewController.tableView`). Style it directly; its data source and delegate are the search view. | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchView.searchResults` | The results of the current query, from `resultsDataSource`; empty while the suggestions are shown. | `CYLSearchView.results` |
| `CYLSearchView.highlightsResultMatches` | Gives the first match of the query in each result row `resultMatchHighlightColor` (the tint color by default), after `resultsDataSource` configured the row; the text label and a list content configuration are both highlighted. `CYLSearch… | `CYLSearchView.highlightsResultMatches` |
| `CYLSearchView.resultMatchHighlightColor` | The color of the highlighted match. Nil (the default) uses the tint color. | `CYLSearchView.resultMatchHighlightColor` |
| `CYLSearchView.resultsHeaderTitleProvider` | Titles the results: while results show, a header above the first row says what this closure returns for the query (a footnote, `resultsHeaderTextColor`, a header trait for VoiceOver); nil from the closure, or no closure (the default), sh… | TODO |
| `CYLSearchView.resultsHeaderTextColor` | The color of the results header text. Nil (the default) is the secondary label color. | TODO |
| `CYLSearchView.refreshHandler` | Pull-to-refresh of `resultsTableView` (CYLTableViewPlaceHolder's normal header inside): non-nil adds it, nil removes it. Call `-endRefreshing` on every completion path, and do not capture the view controller strongly. | `CYLSearchView.refreshEnabled`, `CYLSearchView.onRefresh` |
| `CYLSearchView.isRefreshing` | YES while `resultsTableView` refreshes. | `CYLSearchViewWidgetController.isRefreshing` |
| `CYLSearchView.beginRefreshing()` | Starts the refresh of `resultsTableView`, as a pull would; calls `refreshHandler`. | `CYLSearchViewWidgetController.beginRefreshing` |
| `CYLSearchView.endRefreshing()` | Stops the refresh of `resultsTableView`. | `CYLSearchViewWidgetController.endRefreshing` |
| `CYLSearchView.setRefreshHandler(_:)` | The same pull-to-refresh on a scroll view of yours, such as the table of a screen whose navigation item holds a `the system search controller` (the Issue #1317 page): non-nil adds CYLTableViewPlaceHolder's normal header with the handler,… | N/A: takes a native scroll view of the caller; a Dart app has none to pass |
| `CYLSearchView.beginRefreshing(in:)` | Starts the refresh of a scroll view set up with `+setRefreshHandler:forScrollView:`. | N/A: takes a native scroll view of the caller; a Dart app has none to pass |
| `CYLSearchView.endRefreshing(in:)` | Stops the refresh of a scroll view set up with `+setRefreshHandler:forScrollView:`. Call it on every completion path of the handler. | N/A: takes a native scroll view of the caller; a Dart app has none to pass |
| `CYLSearchView.isRefreshing(in:)` | YES while a scroll view set up with `+setRefreshHandler:forScrollView:` refreshes. | N/A: takes a native scroll view of the caller; a Dart app has none to pass |
| `CYLSearchView.dividerColor` | The color of `dividerView` (lapism `setDividerColor`). `separatorColor` by default; clear hides it. | TODO |
| `CYLSearchView.contentView` | A view of yours shown under the divider, behind the suggestions (lapism `addView`): a results list, a history, anything. Nil by default. | TODO |
| `CYLSearchView.scrimColor` | The color behind the page while it is open (lapism `setScrimColor`). Nil (none) by default; the page itself uses `backgroundColor`, `systemBackgroundColor` by default. | `CYLSearchView.scrimColor` |
| `CYLSearchView.suggestions` | The suggestions to filter as the text changes (MaterialSearchView `setSuggestions`). | `CYLSearchView.suggestions` |
| `CYLSearchView.suggestionFilter` | Decides whether a suggestion matches the query. Nil uses a case- and diacritic-insensitive "contains" test. An empty query matches nothing unless `showsSuggestionsForEmptyQuery` is YES. | TODO |
| `CYLSearchView.showsSuggestionsForEmptyQuery` | Lists every suggestion while the query is empty. NO by default. | `CYLSearchView.showsSuggestionsForEmptyQuery` |
| `CYLSearchView.filteredSuggestions` | The suggestions that match the current query, in their original order. | TODO |
| `CYLSearchView.suggestionImage` | The icon before each suggestion (MaterialSearchView `setSuggestionIcon`). `magnifyingglass` by default; nil shows none. | TODO |
| `CYLSearchView.suggestionImageTintColor` | The tint of `suggestionImage`. `secondaryLabelColor` by default. | TODO |
| `CYLSearchView.suggestionBackgroundColor` | The background of the suggestion rows (`setSuggestionBackground`). Nil keeps the page background. | TODO |
| `CYLSearchView.suggestionTextColor` | The color of the suggestion text. `labelColor` by default. | TODO |
| `CYLSearchView.suggestionLineBreakMode` | How a long suggestion is cut (MaterialSearchView `setEllipsize`). `NSLineBreakByWordWrapping` by default (whole text on several lines); `NSLineBreakByTruncatingTail` keeps one line with an ellipsis. | TODO |
| `CYLSearchView.submitsOnSuggestionSelection` | Submits a suggestion as soon as it is tapped (`setSubmitOnClick`). NO by default: the field shows it and the person can edit it. | `CYLSearchView.submitsOnSuggestionSelection` |
| `CYLSearchView.suggestionCellConfiguration` | Configures each suggestion cell after the defaults (a custom adapter's `getView`). Optional. | TODO |
| `CYLSearchView.suggestionCachePolicy` | Where submitted queries are cached for the suggestion list (`CYLSearchSuggestionCachePolicyDatabase`, a local SQLite database, by default). While the query is empty, the list shows the cached queries, newest first, under a header whose d… | `CYLSearchView.suggestionCachePolicy` |
| `CYLSearchView.suggestionCacheName` | Separates the caches of different search screens. "CYLSearchView" by default. | `CYLSearchView.suggestionCacheName` |
| `CYLSearchView.suggestionCache` | The cache in use: the built-in store of `suggestionCachePolicy`, or a store of yours (set it after the policy). Nil when the policy is `CYLSearchSuggestionCachePolicyNone`. | TODO |
| `CYLSearchView.suggestionCacheHeaderView` | The header above the cached queries: a title and, at its trailing edge, `clearSuggestionCacheButton`. | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchView.showsSuggestionCacheHeader` | Whether `suggestionCacheHeaderView` (the title and the trash icon) shows above the cached queries. YES by default; NO takes the header away, for a host that clears the history with its own control, for example a button in `suggestionsTab… | `CYLSearchView.showsSuggestionCacheHeader` |
| `CYLSearchView.suggestionCacheFooterTitle` | A text button under the cached queries and the suggestions of the list style that clears the cache, with this title (a bordered footnote button centered below the last row). Nil (the default) shows none; with it, set `showsSuggestionCach… | TODO |
| `CYLSearchView.suggestionCacheTitleLabel` | The title of `suggestionCacheHeaderView` ("Recent searches"). | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchView.clearSuggestionCacheButton` | Clears the whole cache (a trash icon at the top right of the suggestion list). | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchView.showsEmptySuggestionsPlaceholder` | Shows CYLTableViewPlaceHolder's placeholder for `emptySuggestionsScenario` while the query is empty and the cache holds nothing, so an open search is never a blank page. YES by default. | TODO |
| `CYLSearchView.emptySuggestionsScenario` | The scenario of that placeholder. `CYLPlaceholderScenarioNoContent` by default. | TODO |
| `CYLSearchView.emptySuggestionsView` | The placeholder shown for an empty cache, created the first time it is shown; nil before. | N/A: an iOS view object; no native view handle crosses to Dart (its settings are their own rows) |
| `CYLSearchView.focusesSearchFieldOnShow` | Focuses the search field when the search opens, which raises the keyboard. YES by default. NO opens the search with the suggestion list (or the empty placeholder) and the keyboard down; the field is focused when the person taps it. | `CYLSearchView.focusesSearchFieldOnShow` |
| `CYLSearchView.searchOpen` | YES while the search view is open (MaterialSearchView `isSearchOpen`). | `CYLSearchViewWidgetController.isActive` |
| `CYLSearchView.isActive` | Whether the search is active, changed without animation (`CYLSearchController.isActive`); the same state as `searchOpen`: YES opens the search view, NO closes it. | `CYLSearchViewWidgetController.isActive` |
| `CYLSearchView.setActive(_:animated:)` | Opens or closes the search view (`CYLSearchController.setActive(_:animated:)`), like `showSearch(animated:)` and `closeSearch(animated:)`. | `CYLSearchViewWidgetController.setActive` |
| `CYLSearchView.supportsSwipeToDismissSearch` | Whether a swipe from the left screen edge leaves the search, as `CYLSearchController.supportsSwipeToDismissSearch` does: the page follows the finger and the search closes when it was dragged past a quarter of the width, moving right. NO… | `CYLSearchView.supportsSwipeToDismissSearch` |
| `CYLSearchView.animationDuration` | The length of the open and close animations, in seconds (`setAnimationDuration`). 0.25 by default. | TODO |
| `CYLSearchView.closesOnSubmit` | Closes the search view after a submitted query that the delegate did not handle. YES by default. | TODO |
| `CYLSearchView.query` | The current query (lapism `getTextQuery`). | `CYLSearchView.query` |
| `CYLSearchView.backgroundColor` | The page background (the view itself only shows the scrim). `systemBackgroundColor` by default. | TODO |
| `CYLSearchView.init(frame:)` | — | `CYLSearchView.new` |
| `CYLSearchView.init(coder:)` | Creates the search view from an archive (a storyboard or a XIB). | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchView.layoutSubviews()` | — | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchView.safeAreaInsetsDidChange()` | — | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchView.install(in:)` | Adds the search view over `view` (pinned to its edges) without opening it. `-showSearch` calls it with the key window's root view when the search view has no superview. | `CYLSearchView.new` (placed in the widget tree) |
| `CYLSearchView.showSearch()` | Opens the search view with animation and starts editing (`showSearch`). | `CYLSearchView.new`, `CYLSearchViewWidgetController.setActive` (push the widget as a route; `setActive(true)` reopens it) |
| `CYLSearchView.showSearch(animated:)` | Opens the search view and starts editing (`showSearch(animate)`). | `CYLSearchView.new`, `CYLSearchViewWidgetController.setActive` (push the widget as a route; `setActive(true)` reopens it) |
| `CYLSearchView.showSearch(in:animated:)` | Installs the search view in `controller`'s view when it is elsewhere (pinned to its edges), then opens it like `-showSearchAnimated:` (was `-[CYLSearchController showInViewController:]`). Pass a navigation controller to open the page ove… | `CYLSearchView.new`, `CYLSearchViewWidgetController.setActive` (push the widget as a route; `setActive(true)` reopens it) |
| `CYLSearchView.closeSearch()` | Closes the search view with animation and ends editing (`closeSearch`). | `CYLSearchViewWidgetController.setActive`, `CYLSearchView.onClose` (`setActive(false)`; `onClose` follows the close) |
| `CYLSearchView.closeSearch(animated:)` | Closes the search view and ends editing. | `CYLSearchViewWidgetController.setActive`, `CYLSearchView.onClose` (`setActive(false)`; `onClose` follows the close) |
| `CYLSearchView.closeSearch(animated:completion:)` | Closes the search view and ends editing, then calls `completion` once the view is hidden; at once when it is already closed (was `-[CYLSearchController hide:]`). | `CYLSearchViewWidgetController.setActive`, `CYLSearchView.onClose` (`setActive(false)`; `onClose` follows the close) |
| `CYLSearchView.encodeRestorableState(with:)` | Saves whether the search view is open and its query (`onSaveInstanceState`). UIKit calls it for a view with a `restorationIdentifier` inside a restored view controller. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchView.decodeRestorableState(with:)` | Restores the query and reopens the search view when it was open (`onRestoreInstanceState`). | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchView.accessibilityPerformEscape()` | — | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchView.attach(to:)` | Makes a bar button item open the search view (`setMenuItem`). | N/A: takes a UIBarButtonItem, a native object a Dart app does not have |
| `CYLSearchView.setSnapsHeader(_:for:in:)` | Keeps `header`, a search bar that is the header of `tableView`, scrollable out of sight above a short list and settles it fully shown or fully hidden when a drag ends, while this search view is not open (what `CYLSearchController.snapsHe… | `CYLSearchListView.snapsHeaderSearchBar` |
| `CYLSearchView.setQuery(_:submit:)` | Sets the query and submits it when `submit` is YES (`setQuery`, `setTextQuery`). | `CYLSearchViewWidgetController.setQuery` |
| `CYLSearchView.showSuggestions()` | Lists the suggestions that match the current query (`showSuggestions`). | TODO |
| `CYLSearchView.reloadResults()` | Queries `resultsDataSource` again for the current query and reloads `resultsTableView` (was `reloadSearchResults` and `reloadResultsTableView`). Call it when the results changed, for example after a refresh. | `CYLSearchViewWidgetController.reloadResults` |
| `CYLSearchView.dismissSuggestions()` | Hides the suggestions and the results (`dismissSuggestions`). | TODO |
| `CYLSearchView.clearSuggestionCache()` | Removes every cached query (the delete button of `suggestionCacheHeaderView`) and shows the list again. | `CYLSearchViewWidgetController.clearHistory` |
| `CYLSearchView.searchBarView(_:textDidChange:)` | Filters the suggestions and reports the change. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchView.searchBarViewSearchButtonClicked(_:)` | Reports the submitted query and closes unless the delegate handled it. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchView.searchBarViewNavigationButtonClicked(_:)` | Reports the navigation button, or closes the search view. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchView.searchBarViewVoiceButtonClicked(_:)` | Reports the voice button. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchView.searchBarViewCancelButtonClicked(_:)` | Cancel closes the search view. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchView.searchBarViewDidBeginEditing(_:)` | Reports focus. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchView.searchBarViewDidEndEditing(_:)` | Reports the loss of focus. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchView.tableView(_:numberOfRowsInSection:)` | One row per result in `resultsTableView`, one row per matching suggestion while the suggestions are shown. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchView.tableView(_:cellForRowAt:)` | A result row configured by `resultsDataSource`, or a suggestion row: icon, text, background, then `suggestionCellConfiguration`. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
| `CYLSearchView.tableView(_:didSelectRowAt:)` | Reports a tapped result (`-searchView:didSelectResult:`); for a suggestion, fills the field with it, reports it, and submits it when `submitsOnSuggestionSelection` is YES. | N/A: a UIKit override or conformance; the embedded native view runs it itself |
<!-- flutter-api-alignment:end -->
