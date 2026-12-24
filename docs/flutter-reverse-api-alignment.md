# Flutter reverse API alignment

Every public name of [`flutter_cylsearch`](../CrossPlatform/flutter_cylsearch) next to its iOS counterpart: the iOS core
(`Sources/CYLSearchBar`) declarations whose row of [flutter-api-alignment.md](flutter-api-alignment.md) names
it, or a hand entry of the script. A name in a sub-repository (CollectionViewClassifyMenu, CYLTableViewPlaceHolder) says
so; it was read from the iOS sources at the pinned commit. `N/A` marks what only a wrapper needs. `TODO` marks what
the iOS code lacks. A filled row says that the counterpart is declared; it does not say that the two behave alike.

Run `python3 scripts/wrapper-reverse-alignment.py` (`--check` fails when a table is out of date, `--todo` lists the
open rows). Sub-repository names are checked only where their checkouts exist (`android/merged/.cyl-deps` or
`CYL_DEPS_DIR`), which CI does not have. This file is generated; edit the script.

| Date | Change | Score |
| :--- | :--- | ---: |
| 2026-11-29 | First table: only the names the forward table's rows hold | 75 |
| 2026-11-30 | Hand entries for the rest, checked against the iOS sources | 99 |
| 2026-12-23 | The page load coordinator's names, checked against this table | 99 |
| 2026-12-24 | The wrapped view of the error page is N/A (owner's decision) | 100 |

Rows: 542; counterpart 532, N/A 10, TODO 0; score 100/100 (counterpart or N/A / rows).

| Flutter public API | Doc comment | iOS core |
| :--- | :--- | :--- |
| `CYLLineBreakMode` | How a long suggestion is cut (iOS `NSLineBreakMode`, Android `CYLLineBreakMode`). | `CYLSearchView.suggestionLineBreakMode` (`NSLineBreakMode`) |
| `CYLLineBreakMode.charWrapping` | The whole text on several lines, wrapped at any character. | `CYLSearchView.suggestionLineBreakMode` (`NSLineBreakMode.byCharWrapping`) |
| `CYLLineBreakMode.clipping` | One line, cut off at the edge. | `CYLSearchView.suggestionLineBreakMode` (`NSLineBreakMode.byClipping`) |
| `CYLLineBreakMode.truncatingHead` | One line with an ellipsis at the start. | `CYLSearchView.suggestionLineBreakMode` (`NSLineBreakMode.byTruncatingHead`) |
| `CYLLineBreakMode.truncatingMiddle` | One line with an ellipsis in the middle. | `CYLSearchView.suggestionLineBreakMode` (`NSLineBreakMode.byTruncatingMiddle`) |
| `CYLLineBreakMode.truncatingTail` | One line with an ellipsis at the end. | `CYLSearchView.suggestionLineBreakMode` (`NSLineBreakMode.byTruncatingTail`) |
| `CYLLineBreakMode.wordWrapping` | The whole text on several lines, wrapped at word boundaries. | `CYLSearchView.suggestionLineBreakMode` (`NSLineBreakMode.byWordWrapping`) |
| `CYLPlaceholderScenario` | The CYLTableViewPlaceHolder scenario of the empty results placeholder (iOS `CYLPlaceholderScenario`). | `CYLPlaceholderScenario` (CYLTableViewPlaceHolder) |
| `CYLPlaceholderScenario.noContent` | Nothing to show: an illustration and "Nothing here yet". | `CYLPlaceholderScenario.noContent` (CYLTableViewPlaceHolder) |
| `CYLPlaceholderScenario.noSearchResults` | A search found nothing: an icon, "No matching results" and a hint. | `CYLPlaceholderScenario.noSearchResults` (CYLTableViewPlaceHolder) |
| `CYLPlaceholderStyle` | The image of a [CYLPlaceholderView] (CYLTableViewPlaceHolder's `CYLPlaceholderStyle`). | `CYLPlaceholderStyle` (CYLTableViewPlaceHolder) |
| `CYLPlaceholderStyle.empty` | An empty tray. | `CYLPlaceholderStyle.empty` (CYLTableViewPlaceHolder) |
| `CYLPlaceholderStyle.noResults` | A magnifier with a cross. | `CYLPlaceholderStyle.noResults` (CYLTableViewPlaceHolder) |
| `CYLPlaceholderStyle.personOff` | A person with a slash (no contacts). | `CYLPlaceholderStyle.personOff` (CYLTableViewPlaceHolder) |
| `CYLPlaceholderView` | CYLTableViewPlaceHolder's placeholder (iOS and Android `CYLPlaceholderView`): the image of a [CYLPlaceholderStyle] above a text, centred in the size it is given. | `CYLPlaceholderView` (CYLTableViewPlaceHolder) |
| `CYLPlaceholderView.new` | Creates the placeholder. | `CYLPlaceholderView` (CYLTableViewPlaceHolder) (`init(style:text:)`) |
| `CYLPlaceholderView.placeholderStyle` | The image. | `CYLPlaceholderStyle` (CYLTableViewPlaceHolder) (the first argument of `init(style:text:)`) |
| `CYLPlaceholderView.text` | The text under the image. | `CYLPlaceholderView.textLabel` (CYLTableViewPlaceHolder) (or `init(style:text:)`) |
| `CYLRefreshTriggerMode` | Where a pull to refresh may start (iOS and Android `CYLRefreshTriggerMode`). | `CYLSearchView.setRefreshHandler(_:)` (CYLTableViewPlaceHolder type of its `triggerMode` argument) |
| `CYLRefreshTriggerMode.anywhere` | Also a drag that started below the top of the list and reaches it. | `CYLSearchView.setRefreshHandler(_:)` (CYLTableViewPlaceHolder type of its `triggerMode` argument) |
| `CYLRefreshTriggerMode.onEdge` | Only a drag that started at the top. | `CYLSearchView.setRefreshHandler(_:)` (CYLTableViewPlaceHolder type of its `triggerMode` argument) |
| `CYLSearchBarAnimatedImage` | An animated icon from its frames (iOS `UIImage.animatedImage(with:duration:)`). | `CYLSearchBarItem.animatedImage` (an animated `UIImage`) |
| `CYLSearchBarAnimatedImage.duration` | The seconds of one pass. | `CYLSearchBarItem.animatedImage` (`UIImage.duration`) |
| `CYLSearchBarAnimatedImage.images` | The names of the frames. | `CYLSearchBarItem.animatedImage` (`UIImage.images`) |
| `CYLSearchBarAnimatedImage.new` | The frames, each named as [CYLSearchBarItem.image] is, shown over [duration] seconds, again and again. | `CYLSearchBarItem.animatedImage` (`UIImage.animatedImage(with:duration:)`) |
| `CYLSearchBarAppearance` | The merged default style of a [CYLSearchBarView] (iOS `CYLSearchBarAppearance`, Android `CYLSearchBarAppearance`): the field's colors and corners, the tint and the Cancel title. A null value leaves the native default of that property. | `CYLSearchBarAppearance` |
| `CYLSearchBarAppearance.barBackgroundColor` | The color behind the whole bar (iOS `barBackgroundColor`). | `CYLSearchBarAppearance.barBackgroundColor` |
| `CYLSearchBarAppearance.barBackgroundImage` | An asset key for the background of the whole bar (iOS `barBackgroundImage`); it wins over the color and the border. | `CYLSearchBarAppearance.barBackgroundImage` |
| `CYLSearchBarAppearance.barBorderColor` | The color of the line under the bar (iOS `barBorderColor`). | `CYLSearchBarAppearance.barBorderColor` |
| `CYLSearchBarAppearance.cancelTitle` | The Cancel button's title (iOS `cancelTitle`). | `CYLSearchBarAppearance.cancelTitle`, `CYLSearchBarView.cancelButtonTitle` |
| `CYLSearchBarAppearance.clearIconImage` | An asset key for the clear button (iOS `clearIconImage`). | `CYLSearchBarAppearance.clearIconImage` |
| `CYLSearchBarAppearance.copyWith` | A copy of this style with the given values in place of its own (iOS `copy(with:)`). | `CYLSearchBarAppearance.copy(with:)` |
| `CYLSearchBarAppearance.defaultAppearance` | The app-wide style of the bars with [CYLSearchBarView.usesDefaultAppearance] (iOS `CYLSearchBarAppearance.default`). A bar takes the value there is when it is created, so a change affects bars created afterwards; what stays null keeps th… | `CYLSearchBarAppearance.default` |
| `CYLSearchBarAppearance.fieldBackgroundColor` | The field's background (iOS `textFieldBackgroundColor`). | `CYLSearchBarAppearance.textFieldBackgroundColor`, `CYLSearchBarView.fieldBackgroundColor` |
| `CYLSearchBarAppearance.fieldBorderColor` | The field's border (iOS `textFieldBorderColor`). | `CYLSearchBarAppearance.textFieldBorderColor`, `CYLSearchBarView.fieldBorderColor` |
| `CYLSearchBarAppearance.fieldCornerRadius` | The field's corner radius; negative makes a capsule (iOS `textFieldCornerRadius`). | `CYLSearchBarAppearance.textFieldCornerRadius`, `CYLSearchBarView.fieldCornerRadius` |
| `CYLSearchBarAppearance.font` | The font of the text and of the placeholder (iOS `font`). | `CYLSearchBarAppearance.font` |
| `CYLSearchBarAppearance.hidesBarBackground` | False draws the window background behind a bar that has no background of its own (iOS `hidesBarBackground`). | `CYLSearchBarAppearance.hidesBarBackground` |
| `CYLSearchBarAppearance.new` | An appearance; every value is optional. | `CYLSearchBarAppearance.init()` |
| `CYLSearchBarAppearance.searchIconImage` | An asset key for the magnifier (iOS `searchIconImage`). | `CYLSearchBarAppearance.searchIconImage` |
| `CYLSearchBarAppearance.textFieldBackgroundImage` | An asset key for the background of the field (iOS `textFieldBackgroundImage`); it wins over [fieldBackgroundColor]. | `CYLSearchBarAppearance.textFieldBackgroundImage` |
| `CYLSearchBarAppearance.tintColor` | The color of Cancel and of the cursor (iOS `tintColor`). | `CYLSearchBarAppearance.tintColor`, `CYLSearchBarView.tintColor` |
| `CYLSearchBarBackForwardButtonStyle` | The look of the back and forward buttons of [CYLSearchBarView.showsBackForwardButtons] (Android `CYLSearchBarBackForwardButtonStyle`, iOS `.liquidGlass`). | `CYLSearchBarBackForwardButtonStyle` |
| `CYLSearchBarBackForwardButtonStyle.flat` | A solid circle. | `CYLSearchBarBackForwardButtonStyle.flat` |
| `CYLSearchBarBackForwardButtonStyle.liquidGlass` | A translucent, lightly bordered circle that lets the page behind show through. | `CYLSearchBarBackForwardButtonStyle.liquidGlass` |
| `CYLSearchBarCancelButtonStyle` | The look of the Cancel button (Android `CYLSearchBarCancelButtonStyle`, iOS `CYLSearchBarCancelButtonStyle`). | `CYLSearchBarCancelButtonStyle` |
| `CYLSearchBarCancelButtonStyle.icon` | A cross in a grey circle after the field, as tall as the field. | `CYLSearchBarCancelButtonStyle.icon` |
| `CYLSearchBarCancelButtonStyle.text` | The word of the cancel button's title (the default). | `CYLSearchBarCancelButtonStyle.text` |
| `CYLSearchBarExpansionAnimation` | How the field of an iconified bar opens and closes (iOS `CYLSearchBarExpansionAnimation`). | `CYLSearchBarExpansionAnimation` |
| `CYLSearchBarExpansionAnimation.circularReveal` | A circle grows from the icon until it uncovers the field. | `CYLSearchBarExpansionAnimation.circularReveal` |
| `CYLSearchBarExpansionAnimation.fade` | The field grows from the icon and fades in. | `CYLSearchBarExpansionAnimation.fade` |
| `CYLSearchBarFont` | A font of the system family for [CYLSearchBarAppearance.font]. | `CYLSearchBarAppearance.font` (a `UIFont`) |
| `CYLSearchBarFont.new` | A size, a weight or both. | `CYLSearchBarAppearance.font` (`UIFont.systemFont(ofSize:weight:)`) |
| `CYLSearchBarFont.size` | The size; null keeps the bar's own. | `CYLSearchBarAppearance.font` (`pointSize`) |
| `CYLSearchBarFont.weight` | The weight; null keeps the bar's own. | `CYLSearchBarAppearance.font` (the font's weight) |
| `CYLSearchBarIconPosition` | Where the button of an iconified bar sits (iOS `CYLSearchBarIconPosition`). | `CYLSearchBarIconPosition` |
| `CYLSearchBarIconPosition.center` | In the middle. | `CYLSearchBarIconPosition.center` |
| `CYLSearchBarIconPosition.leading` | At the start. | `CYLSearchBarIconPosition.leading` |
| `CYLSearchBarIconPosition.trailing` | At the end. | `CYLSearchBarIconPosition.trailing` |
| `CYLSearchBarItem` | One element after the text of a [CYLSearchBarView] (iOS and Android `CYLSearchBarItem`, like the FlatDesign tab bar's items). The field stays; the bar only appends items. | `CYLSearchBarItem` |
| `CYLSearchBarItem.accessibilityIdentifier` | A test identifier of the item view (iOS `itemAccessibilityIdentifier`). | `CYLSearchBarItem.itemAccessibilityIdentifier` |
| `CYLSearchBarItem.animatedImage` | An animated icon drawn instead of [image] (iOS `animatedImage`). | `CYLSearchBarItem.animatedImage` |
| `CYLSearchBarItem.animationLoops` | Whether [animationURL] plays again after each pass (iOS and Android `animationLoops`); false plays once on each tap. | `CYLSearchBarItem.animationLoops` |
| `CYLSearchBarItem.animationSpeed` | The playback speed of [animationURL] (iOS and Android `animationSpeed`); 1 is the file's own. | `CYLSearchBarItem.animationSpeed` |
| `CYLSearchBarItem.animationURL` | The animated file of the icon (iOS and Android `animationURL`): Lottie `.json`, `.pag`, `.riv`, `.svga` or `.gif`, with `#` options; null shows [image] still. It plays on each tap, and again after each pass with [animationLoops]. | `CYLSearchBarItem.animationURL` |
| `CYLSearchBarItem.backgroundColor` | The background of the item (iOS `backgroundColor`). | `CYLSearchBarItem.backgroundColor` |
| `CYLSearchBarItem.badgeColor` | The badge background (iOS `badgeColor`). | `CYLSearchBarItem.badgeColor` |
| `CYLSearchBarItem.badgeContentInsets` | The space around the badge text (iOS `badgeContentInsets`). | `CYLSearchBarItem.badgeContentInsets` |
| `CYLSearchBarItem.badgePositionAdjustment` | Moves the badge from its corner (iOS `badgePositionAdjustment`). | `CYLSearchBarItem.badgePositionAdjustment` |
| `CYLSearchBarItem.badgeSize` | The smallest badge size (iOS `badgeSize`). | `CYLSearchBarItem.badgeSize` |
| `CYLSearchBarItem.badgeTextAttributes` | The badge text attributes per state (iOS `setBadgeTextAttributes(_:for:)` and `badgeTextAttributes(for:)`). | `CYLSearchBarItem.setBadgeTextAttributes(_:for:)`, `CYLSearchBarItem.badgeTextAttributes(for:)` |
| `CYLSearchBarItem.badgeValue` | The badge text; an empty string draws a dot (iOS `badgeValue`). | `CYLSearchBarItem.badgeValue` |
| `CYLSearchBarItem.borderColor` | The color of the outline of the item (iOS `borderColor`). | `CYLSearchBarItem.borderColor` |
| `CYLSearchBarItem.borderWidth` | The width of the outline (iOS `borderWidth`). | `CYLSearchBarItem.borderWidth` |
| `CYLSearchBarItem.contentInsets` | The space around the icon and title (iOS `contentInsets`). | `CYLSearchBarItem.contentInsets` |
| `CYLSearchBarItem.cornerRadius` | The corner radius; null follows the item (iOS `cornerRadius` and `automaticCornerRadius`). | `CYLSearchBarItem.automaticCornerRadius`, `CYLSearchBarItem.cornerRadius` |
| `CYLSearchBarItem.divider` | A divider between two items. | `CYLSearchBarItem.divider()` |
| `CYLSearchBarItem.icon` | An icon item; [title] is what screen readers read. | `CYLSearchBarItem.init(title:image:)`, `CYLSearchBarItem.iconItem(image:title:handler:)` |
| `CYLSearchBarItem.image` | The icon: `camera`, `mic`, `search` or `back` (drawn by the core on both platforms), else an image of the app (an iOS asset or SF Symbol name, an Android drawable name). | `CYLSearchBarItem.image`, `CYLSearchBarItem.init(title:image:selectedImage:)` |
| `CYLSearchBarItem.imagePositionAdjustment` | Moves the icon without resizing the item (iOS `imagePositionAdjustment`). | `CYLSearchBarItem.imagePositionAdjustment` |
| `CYLSearchBarItem.imageSize` | The icon size (iOS `imageSize`). | `CYLSearchBarItem.imageSize` |
| `CYLSearchBarItem.isEnabled` | False dims the item and ignores taps (iOS `isEnabled`). | `CYLSearchBarItem.isEnabled` |
| `CYLSearchBarItem.isSelectable` | Each tap toggles [isSelected] on the native side (iOS `isSelectable`). | `CYLSearchBarItem.isSelectable` |
| `CYLSearchBarItem.isSelected` | The selected state (iOS `isSelected`). | `CYLSearchBarItem.isSelected` |
| `CYLSearchBarItem.itemAccessibilityLabel` | What a screen reader reads; null reads [title] (iOS `itemAccessibilityLabel`). | `CYLSearchBarItem.itemAccessibilityLabel` |
| `CYLSearchBarItem.itemHeight` | The height of the item (iOS `itemHeight`). | `CYLSearchBarItem.itemHeight` |
| `CYLSearchBarItem.new` | An item of the given style. | `CYLSearchBarItem.init(style:title:image:)`, `CYLSearchBarItem.item(dictionary:)` |
| `CYLSearchBarItem.onTap` | Called on each tap with the selected state after the tap (iOS `handler`). | `CYLSearchBarItem.handler` |
| `CYLSearchBarItem.selectedBackgroundColor` | The background while selected (iOS `selectedBackgroundColor`). | `CYLSearchBarItem.selectedBackgroundColor` |
| `CYLSearchBarItem.selectedImage` | The icon while the item is selected, named as [image] is (iOS `selectedImage`). | `CYLSearchBarItem.selectedImage`, `CYLSearchBarItem.init(title:image:selectedImage:)` |
| `CYLSearchBarItem.style` | The look (iOS `style`). | `CYLSearchBarItem.style` |
| `CYLSearchBarItem.text` | A text item (a "Search" button). | `CYLSearchBarItem.init(title:image:)`, `CYLSearchBarItem.textItem(title:handler:)` |
| `CYLSearchBarItem.tintColor` | The icon and title color (iOS `tintColor`). | `CYLSearchBarItem.tintColor` |
| `CYLSearchBarItem.title` | The text of a text item, and the screen reader label of an icon item (iOS `title`). | `CYLSearchBarItem.title`, `CYLSearchBarItem.init(title:image:selectedImage:)` |
| `CYLSearchBarItem.titlePositionAdjustment` | Moves the title without resizing the item (iOS `titlePositionAdjustment`). | `CYLSearchBarItem.titlePositionAdjustment` |
| `CYLSearchBarItem.titleTextAttributes` | The title attributes per state (iOS `setTitleTextAttributes(_:for:)` and `titleTextAttributes(for:)`). | `CYLSearchBarItem.setTitleTextAttributes(_:for:)`, `CYLSearchBarItem.titleTextAttributes(for:)` |
| `CYLSearchBarItemState` | A state of an item (iOS `UIControlState`, Android `CYLSearchBarItemState`). | `CYLSearchBarItem.setTitleTextAttributes(_:for:)` (`UIControl.State`) |
| `CYLSearchBarItemState.disabled` | Disabled. | `CYLSearchBarItem.setTitleTextAttributes(_:for:)` (`UIControl.State.disabled`) |
| `CYLSearchBarItemState.normal` | At rest. | `CYLSearchBarItem.setTitleTextAttributes(_:for:)` (`UIControl.State.normal`) |
| `CYLSearchBarItemState.selected` | Selected. | `CYLSearchBarItem.setTitleTextAttributes(_:for:)` (`UIControl.State.selected`) |
| `CYLSearchBarItemStyle` | How an item appended to a search bar looks (iOS and Android `CYLSearchBarItemStyle`). | `CYLSearchBarItemStyle` |
| `CYLSearchBarItemStyle.divider` | A thin vertical line between two items; screen readers skip it. | `CYLSearchBarItemStyle.divider` |
| `CYLSearchBarItemStyle.icon` | An icon button with a 36-point touch area (a camera, a filter). | `CYLSearchBarItemStyle.icon` |
| `CYLSearchBarItemStyle.text` | A text button (a "Search" button). | `CYLSearchBarItemStyle.text` |
| `CYLSearchBarItemTextAttributes` | How an item draws its title or badge text in one state (Android `CYLSearchBarItemTextAttributes`). | `CYLSearchBarItem.setTitleTextAttributes(_:for:)`, `CYLSearchBarItem.setBadgeTextAttributes(_:for:)` (a `[NSAttributedString.Key: Any]` dictionary) |
| `CYLSearchBarItemTextAttributes.color` | The text color. | `CYLSearchBarItem.setTitleTextAttributes(_:for:)`, `CYLSearchBarItem.setBadgeTextAttributes(_:for:)` (`.foregroundColor`) |
| `CYLSearchBarItemTextAttributes.fontSize` | The text size. | `CYLSearchBarItem.setTitleTextAttributes(_:for:)`, `CYLSearchBarItem.setBadgeTextAttributes(_:for:)` (the size of `.font`) |
| `CYLSearchBarItemTextAttributes.new` | Attributes; a null value keeps the item's own. | `CYLSearchBarItem.setTitleTextAttributes(_:for:)`, `CYLSearchBarItem.setBadgeTextAttributes(_:for:)` (a dictionary literal) |
| `CYLSearchBarItemTextAttributes.weight` | The font weight. | `CYLSearchBarItem.setTitleTextAttributes(_:for:)`, `CYLSearchBarItem.setBadgeTextAttributes(_:for:)` (the weight of `.font`) |
| `CYLSearchBarMode` | What a [CYLSearchBarView] holds (iOS and Android `CYLSearchBarMode`). | `CYLSearchBarMode` |
| `CYLSearchBarMode.multiple` | Several searches side by side: the new search button starts one, and a completed search becomes an entry of `searches`, with an indicator under the selected one and a remove button on it. | `CYLSearchBarMode.multiple` |
| `CYLSearchBarMode.single` | One search field (the default). | `CYLSearchBarMode.single` |
| `CYLSearchBarNavigationIcon` | The built-in navigation button before the field (iOS `CYLSearchBarNavigationIcon`). | `CYLSearchBarNavigationIcon` |
| `CYLSearchBarNavigationIcon.arrow` | A back arrow. | `CYLSearchBarNavigationIcon.arrow` |
| `CYLSearchBarNavigationIcon.none` | No button. | `CYLSearchBarNavigationIcon.none` |
| `CYLSearchBarNavigationIcon.search` | A magnifier. | `CYLSearchBarNavigationIcon.search` |
| `CYLSearchBarPreset` | The looks of a search bar the core ships (iOS and Android `CYLSearchBarPreset`). | `CYLSearchBarPreset` |
| `CYLSearchBarPreset.centeredCapsule` | A bordered full capsule with a magnifier, a soft shadow and a centered placeholder. | `CYLSearchBarPreset.centeredCapsule` |
| `CYLSearchBarPreset.navigationField` | The navigation field, the Discover look. | `CYLSearchBarPreset.navigationField` |
| `CYLSearchBarPreset.outlined` | A bordered rounded rectangle with a magnifier. | `CYLSearchBarPreset.outlined` |
| `CYLSearchBarPreset.pill` | A borderless full capsule with a magnifier. | `CYLSearchBarPreset.pill` |
| `CYLSearchBarPreset.rounded` | A borderless rounded rectangle with a magnifier. | `CYLSearchBarPreset.rounded` |
| `CYLSearchBarSearchButtonStyle` | What the default search button of a bar shows (iOS and Android `CYLSearchBarSearchButtonStyle`). | `CYLSearchBarSearchButtonStyle` |
| `CYLSearchBarSearchButtonStyle.icon` | An icon, the core's built-in magnifier, in a filled capsule in the inverse color (28 high, black in light mode, white in dark mode). | `CYLSearchBarSearchButtonStyle.icon` |
| `CYLSearchBarSearchButtonStyle.text` | A title, the localized "Search" by default ([CYLSearchBarView.searchButtonTitle] changes it). | `CYLSearchBarSearchButtonStyle.text` |
| `CYLSearchBarState` | What a [CYLSearchBarView] shows now, read from its native view with [CYLSearchBarWidgetController.state]. | `CYLSearchBarView` (iOS reads the properties of the view) |
| `CYLSearchBarState.backButtonProgress` | 1 while that button is in, 0 while it is out (iOS `backButtonProgress`). | `CYLSearchBarView.backButtonProgress` |
| `CYLSearchBarState.isBackButtonShown` | Whether the back button before the field is shown (iOS `isBackButtonShown`). | `CYLSearchBarView.isBackButtonShown` |
| `CYLSearchBarState.isEditingNewSearch` | "multiple" mode: whether a new search is being typed (iOS `isEditingNewSearch`). | `CYLSearchBarView.isEditingNewSearch` |
| `CYLSearchBarState.isEmbeddedInNavigationBar` | Whether the native bar is the title of a native navigation bar (iOS `isEmbeddedInNavigationBar`). | `CYLSearchBarView.isEmbeddedInNavigationBar` |
| `CYLSearchBarState.new` | A state from the values of the native view. | N/A: builds the snapshot a Dart caller reads; iOS has no snapshot, it reads the view |
| `CYLSearchBarState.selectedIndex` | The index in [CYLSearchBarView.items] of the first selected item, -1 when none is (iOS `selectedIndex`). | `CYLSearchBarView.selectedItem`, `CYLSearchBarView.selectedIndex` |
| `CYLSearchBarState.selectedSearchIndex` | "multiple" mode: the index of the selected search, -1 when none is (iOS `selectedSearchIndex`). | `CYLSearchBarView.selectedSearchIndex` |
| `CYLSearchBarStyle` | The fixed look of the whole bar (iOS and Android `CYLSearchBarStyle`). | `CYLSearchBarStyle` |
| `CYLSearchBarStyle.bordered` | A capsule with a 1-point outline: the field and its items inside one outline. | `CYLSearchBarStyle.bordered` |
| `CYLSearchBarStyle.plain` | The field as configured by its own parameters. | `CYLSearchBarStyle.plain` |
| `CYLSearchBarView` | The search bar of CYLSearchViewController (iOS and Android `CYLSearchBarView`) as a widget: a rounded field with a magnifier, the text, a clear button, appended [items] and an optional Cancel button. With [mode] set to [CYLSearchBarMode.… | `CYLSearchBarViewDelegate`, `CYLSearchBarView` |
| `CYLSearchBarView.actionTitle` | [editingBar]: the action button's title. | `CYLSearchBarView.editingBar(placeholder:actionTitle:)` |
| `CYLSearchBarView.activeCancelButtonMargins` | The space around the Cancel button while the bar is active (iOS `cancelButtonMarginsProvider(bar, true)`); null uses [cancelButtonMargins]. | `CYLSearchBarView.cancelButtonMarginsProvider` |
| `CYLSearchBarView.activeTextFieldMargins` | The space around the field while the bar is active, that is edited (iOS `textFieldMarginsProvider(bar, true)`); null uses [textFieldMargins] in both states. | `CYLSearchBarView.textFieldMarginsProvider` |
| `CYLSearchBarView.alwaysEnablesCancelButton` | Whether Cancel stays enabled while the field is not being edited (iOS and Android `alwaysEnablesCancelButton`, QMUI `qmui_alwaysEnableCancelButton`); false disables it until the field has the focus. | `CYLSearchBarView.alwaysEnablesCancelButton` |
| `CYLSearchBarView.animatesBackButton` | With [showsBackButton]: the bar starts whole (no back button) and the back button slides in while the width shrinks, the continuation of the first-level bar that pushed this page (native `CYLSearchBarView.showBackButton(animated)`); a la… | `CYLSearchBarView.showBackButton(animated:)` |
| `CYLSearchBarView.animationDuration` | The length of the opening and closing animations (iOS `animationDuration`). | `CYLSearchBarView.animationDuration` |
| `CYLSearchBarView.appearance` | The merged default style (iOS `appearanceStyle`); null keeps the native default. | `CYLSearchBarView.appearanceStyle` |
| `CYLSearchBarView.autocapitalizationType` | Automatic capitalization (iOS `autocapitalizationType`). | `CYLSearchBarView.autocapitalizationType` |
| `CYLSearchBarView.autocorrectionType` | Autocorrection (iOS `autocorrectionType`). | `CYLSearchBarView.autocorrectionType` |
| `CYLSearchBarView.backForwardButtonStyle` | The look of the back and forward buttons: [CYLSearchBarBackForwardButtonStyle.flat] (default) or [CYLSearchBarBackForwardButtonStyle.liquidGlass]. | `CYLSearchBarView.backForwardButtonStyle` |
| `CYLSearchBarView.bottomSearchBar` | A search bar of the BottomSearchBar style (iOS `bottomSearchBar(placeholder:)`). Place it with [installAtBottom]. | `CYLSearchBarView.bottomSearchBar(placeholder:)` |
| `CYLSearchBarView.bottomSearchBarStyle` | The BottomSearchBar style (iOS `bottomSearchBar(placeholder:)`, docs/bottom-search-bar.md): a 44 pt capsule with a magnifier, a round button before the field when [navigationImage] is set, and a round close button after it while searchin… | `CYLSearchBarView.bottomSearchBar(placeholder:)` |
| `CYLSearchBarView.canGoBack` | Whether the back button is enabled (a web view's `canGoBack`). A disabled button is dimmed and sends no click. Default true. | `CYLSearchBarView.canGoBack` |
| `CYLSearchBarView.canGoForward` | Whether the forward button is enabled (a web view's `canGoForward`). A disabled button is dimmed and sends no click. Default true. | `CYLSearchBarView.canGoForward` |
| `CYLSearchBarView.cancelButtonEndsEditing` | Whether Cancel ends editing (iOS `cancelButtonEndsEditing`). | `CYLSearchBarView.cancelButtonEndsEditing` |
| `CYLSearchBarView.cancelButtonFontSize` | The Cancel button's text size (iOS `cancelButtonFont`); null uses the text's. | `CYLSearchBarView.cancelButtonFont` |
| `CYLSearchBarView.cancelButtonMargins` | The space around the Cancel button at rest (iOS `cancelButtonMarginsProvider(bar, false)`). A negative left value pulls Cancel toward the field. | `CYLSearchBarView.cancelButtonMarginsProvider` |
| `CYLSearchBarView.cancelButtonStyle` | The look of the Cancel button: its title (the default) or a cross in a grey circle. | `CYLSearchBarView.cancelButtonStyle` |
| `CYLSearchBarView.centersPlaceholder` | Draws the magnifier and the placeholder in the middle of the field while the bar is not edited and has no text, and at the start otherwise (iOS `centersPlaceholder`, QMUI `qmui_centerPlaceholder`). | `CYLSearchBarView.centersPlaceholder` |
| `CYLSearchBarView.clearImage` | An asset for the clear button (iOS `clearImage`). | `CYLSearchBarView.clearImage` |
| `CYLSearchBarView.clearsTextOnCancel` | Whether Cancel clears the text (iOS `clearsTextOnCancel`). | `CYLSearchBarView.clearsTextOnCancel` |
| `CYLSearchBarView.clearsTextOnEndEditing` | Whether ending editing clears the text (iOS `clearsTextOnEndEditing`). | `CYLSearchBarView.clearsTextOnEndEditing` |
| `CYLSearchBarView.contentInsets` | The space around the field (iOS `contentInsets`). | `CYLSearchBarView.contentInsets` |
| `CYLSearchBarView.controller` | Calls the native bar's multiple-search methods; optional. | N/A: connects a Dart caller to the native view; iOS code holds the view |
| `CYLSearchBarView.cursorColor` | The color of the text cursor (iOS `cursorColor`; Android needs API 29). | `CYLSearchBarView.cursorColor` |
| `CYLSearchBarView.dismissesKeyboardOnOutsideTouch` | Whether a touch outside the bar hides the keyboard (iOS `dismissesKeyboardOnOutsideTouch`). | `CYLSearchBarView.dismissesKeyboardOnOutsideTouch` |
| `CYLSearchBarView.editingBar` | The core's editing bar (iOS and Android `CYLSearchBarView.editingBar`) in place of the search bar: a field and an action button ("Add", "Done") to put above the keyboard. Read when the native view is created; give the widget another key… | `CYLSearchBarView.isEditingBar`, `CYLSearchBarView.editingBar(placeholder:actionTitle:)` |
| `CYLSearchBarView.embedsInNavigationBar` | The bar sits in a navigation bar the core creates (`CYLSearchNavigationBar`, 44 pt high, the field 36 pt) instead of being a plain view: the page always has its search bar in a navigation bar. Place it as the `Scaffold.appBar` of a `Pref… | `CYLSearchBarView.embedsInNavigationBar`, `CYLSearchNavigationBar`, `CYLSearchNavigationBar.init(frame:)`, `CYLSearchNavigationBar.holding(_:)` and 2 more |
| `CYLSearchBarView.expansionAnimation` | How the field opens and closes (iOS `expansionAnimation`). | `CYLSearchBarView.expansionAnimation` |
| `CYLSearchBarView.fieldBackgroundImage` | An asset drawn behind the content of the field (iOS `fieldBackgroundImage`). | `CYLSearchBarView.fieldBackgroundImage` |
| `CYLSearchBarView.fieldBorderWidth` | The width of the field border (iOS `fieldBorderWidth`). | `CYLSearchBarView.fieldBorderWidth` |
| `CYLSearchBarView.fieldHeight` | The height of the field (iOS `fieldHeight`). | `CYLSearchBarView.fieldHeight` |
| `CYLSearchBarView.fieldShadowOpacity` | The field's shadow, 0 to 1 (iOS `fieldShadowOpacity`). | `CYLSearchBarView.fieldShadowOpacity` |
| `CYLSearchBarView.focusesOnAppear` | The field focuses itself (and the keyboard shows) every time the bar appears on screen, like a `viewDidAppear`: the first entry, a tab switch, a push and pop and the return from the background. The native core handles attach, visibility… | `CYLSearchBarView.focusesOnAppear` |
| `CYLSearchBarView.fontSize` | The text and placeholder size in logical pixels (iOS `font`); null keeps the native default. | `CYLSearchBarView.font` |
| `CYLSearchBarView.hasItem` | Whether [items] holds an item of [style] (iOS `hasItem(of:)`). | `CYLSearchBarView.hasItem(of:)` |
| `CYLSearchBarView.iconPosition` | Where the button of an iconified bar sits (iOS `iconPosition`). | `CYLSearchBarView.iconPosition` |
| `CYLSearchBarView.iconifiedByDefault` | Whether the field closes to its icon when editing ends with no text (iOS `iconifiedByDefault`). | `CYLSearchBarView.iconifiedByDefault` |
| `CYLSearchBarView.installAtBottom` | Puts a BottomSearchBar at the bottom of a page (iOS `installAtBottom(of:scrollView:)`): 16 pt above the bottom safe area (the tab bar, or the home indicator) and 8 pt above the keyboard. [scrollView], the page's list, is padded so that t… | `CYLSearchBottomBarGeometry`, `CYLSearchBottomBarGeometry.bottomBarRestingGap`, `CYLSearchBottomBarGeometry.bottomBarSideInset`, `CYLSearchBottomBarGeometry.bottomBarCoveredHeight` and 2 more |
| `CYLSearchBarView.isEditable` | Whether a tap may start editing; false uses the bar as a button, reported by [onTapWhileNotEditable] (a fixed answer to iOS `searchBarViewShouldBeginEditing(_:)`). Default true. | `CYLSearchBarViewDelegate.-searchBarViewShouldBeginEditing:` |
| `CYLSearchBarView.isIconified` | Shows only a search button instead of the field (iOS `isIconified`). The native view follows a new value; the user opens and closes the field in between, reported by [onIconifiedChanged]. | `CYLSearchBarView.isIconified` |
| `CYLSearchBarView.isLoading` | Whether the page of the field's address is loading (Android `isLoading`): while true the default search button is a stop button and a tap calls [onStopButtonClicked] instead of searching ([searchButtonHandler] is not called). A bar witho… | `CYLSearchBarView.isLoading` |
| `CYLSearchBarView.isSecureTextEntry` | Hides the typed characters (iOS `isSecureTextEntry`). | `CYLSearchBarView.isSecureTextEntry` |
| `CYLSearchBarView.isURLField` | Whether the field holds an address (Android `isURLField`); a [CYLSearchView] records a submitted text of such a field as its completed address. Null (the default) keeps the core's value: false, or true with [urlFieldInput]. Android and iOS. | `CYLSearchBarView.isURLField` |
| `CYLSearchBarView.itemTintColor` | The icon and title color of items without their own (iOS `itemTintColor`). | `CYLSearchBarView.itemTintColor` |
| `CYLSearchBarView.items` | The items appended after the text, in order (iOS `addItem(_:)`). | `CYLSearchBarView.items`, `CYLSearchBarView.addItem(_:)`, `CYLSearchBarView.insertItem(_:at:)`, `CYLSearchBarView.addItem(style:title:image:index:handler:)` and 3 more |
| `CYLSearchBarView.keyboardType` | The keyboard (iOS `keyboardType`). Sent: text, e-mail address, URL, phone, number and decimal number; any other type is sent as text. | `CYLSearchBarView.keyboardType` |
| `CYLSearchBarView.leadingView` | A widget of yours beside the field, before it (iOS `leadingView`), centered on the field. Dart only, on purpose: the native `leadingView` is a native view, and a platform view cannot host a Flutter widget, so the bar lays this widget out… | `CYLSearchBarView.leadingView`, `CYLSearchBarView.leadingAccessoryView` |
| `CYLSearchBarView.leadingViewMargins` | The space around [leadingView]; this widget lays it out (the iOS bar has no such property). | `CYLSearchBarView.leadingViewMargins`, `CYLSearchBarView.leadingAccessoryViewMargins` |
| `CYLSearchBarView.maximumTextLength` | The longest text a person can type, 0 for no limit (iOS `maximumTextLength`). | `CYLSearchBarView.maximumTextLength` |
| `CYLSearchBarView.minimumTextLength` | [CYLSearchBarMode.multiple]: a shorter search is dropped (iOS `minimumTextLength`). | `CYLSearchBarView.minimumTextLength` |
| `CYLSearchBarView.mode` | One field, or several searches side by side (iOS and Android `mode`). | `CYLSearchBarView.mode` |
| `CYLSearchBarView.navigationAccessibilityLabel` | What a screen reader reads for the navigation button (iOS `navigationAccessibilityLabel`). | `CYLSearchBarView.navigationAccessibilityLabel` |
| `CYLSearchBarView.navigationBackgroundColor` | A circle behind the navigation icon (iOS `navigationBackgroundColor`). | `CYLSearchBarView.navigationBackgroundColor` |
| `CYLSearchBarView.navigationFieldStyle` | The core navigation field preset (iOS `applyNavigationFieldStyle()`): bordered capsule radius 18, soft shadow 0.06, no magnifier, 16 text that scales, an opaque white (light) or black (dark) fill. It wins over [searchBarStyle], [fieldSha… | `CYLSearchBarView.applyNavigationFieldStyle()`, `CYLSearchBarView.applyPreset(_:)` |
| `CYLSearchBarView.navigationIcon` | A built-in navigation button before the field (iOS `navigationIcon`). | `CYLSearchBarView.navigationIcon` |
| `CYLSearchBarView.navigationImage` | An asset for the navigation button; it wins over [navigationIcon] (iOS `navigationImage`). | `CYLSearchBarView.navigationImage` |
| `CYLSearchBarView.navigationShadowOpacity` | The shadow of that circle, 0 to 1 (iOS `navigationShadowOpacity`). | `CYLSearchBarView.navigationShadowOpacity` |
| `CYLSearchBarView.new` | Creates the search bar. | `CYLSearchBarView.init(frame:)` |
| `CYLSearchBarView.newSearchImage` | [CYLSearchBarMode.multiple]: an asset for the new search button (iOS `newSearchImage`). | `CYLSearchBarView.newSearchImage` |
| `CYLSearchBarView.onBackButtonClicked` | The back button was tapped (Android `searchBarViewBackButtonClicked`): call the web view's `goBack`. | `CYLSearchBarViewDelegate.-searchBarViewBackButtonClicked:` |
| `CYLSearchBarView.onBackPressed` | The back button of the navigation bar was tapped ([showsBackButton]): pop the route. | `CYLSearchBarViewDelegate.-searchBarViewNavigationButtonClicked:`, `CYLSearchBarView.navigationHandler`, `CYLSearchNavigationBar.backHandler` |
| `CYLSearchBarView.onBeginEditing` | Editing started (iOS `searchBarViewDidBeginEditing(_:)`). | `CYLSearchBarViewDelegate.-searchBarViewDidBeginEditing:` |
| `CYLSearchBarView.onCancel` | Cancel was tapped (iOS `searchBarViewCancelButtonClicked(_:)`). | `CYLSearchBarViewDelegate.-searchBarViewCancelButtonClicked:`, `CYLSearchBarView.delegate` |
| `CYLSearchBarView.onCompleteSearch` | [CYLSearchBarMode.multiple]: a search was completed and became an entry of the searches, with its index (iOS `searchBarView(_:didCompleteSearch:at:)`). | `CYLSearchBarViewDelegate.-searchBarView:didCompleteSearch:atIndex:` |
| `CYLSearchBarView.onEditingSubmitted` | [editingBar]: the action button or the return key, with the trimmed text; the field is cleared after it and [onSubmitted] is not called. | `CYLSearchBarView.editingSubmitHandler` |
| `CYLSearchBarView.onEndEditing` | Editing ended (iOS `searchBarViewDidEndEditing(_:)`). | `CYLSearchBarViewDelegate.-searchBarViewDidEndEditing:` |
| `CYLSearchBarView.onFirstLevelTap` | The first-level field was tapped ([pushesOnTap]): push the second-level search page. | `CYLSearchBarView.onFirstLevelTap` |
| `CYLSearchBarView.onForwardButtonClicked` | The forward button was tapped (Android `searchBarViewForwardButtonClicked`): call the web view's `goForward`. | `CYLSearchBarViewDelegate.-searchBarViewForwardButtonClicked:` |
| `CYLSearchBarView.onIconifiedChanged` | The field opened or closed (iOS `searchBarView(_:didChangeIconified:)`; see [isIconified]). | `CYLSearchBarViewDelegate.-searchBarView:didChangeIconified:` |
| `CYLSearchBarView.onItemSelected` | An item was tapped, with its index (iOS `searchBarView(_:didSelect:)`), after the item's own `onTap`. | `CYLSearchBarViewDelegate.-searchBarView:didSelectItem:`, `CYLSearchBarView.delegate`, `CYLSearchBarItem.index` |
| `CYLSearchBarView.onNavigationButtonTap` | The button of [navigationIcon] or [navigationImage] was tapped (iOS `searchBarViewNavigationButtonClicked(_:)`). | `CYLSearchBarViewDelegate.-searchBarViewNavigationButtonClicked:` |
| `CYLSearchBarView.onRemoveSearch` | [CYLSearchBarMode.multiple]: a search was removed by its remove button or [CYLSearchBarWidgetController.removeSearch] (iOS `searchBarView(_:didRemoveSearchAt:)`). | `CYLSearchBarViewDelegate.-searchBarView:didRemoveSearchAtIndex:` |
| `CYLSearchBarView.onScopeButtonSelected` | A scope button of [scopeButtonTitles] was selected, by index (the value-changed event of iOS `segmentedControl`, Android `segmentedControl`'s checked-change listener). | `CYLSearchBarView.segmentedControl` |
| `CYLSearchBarView.onSelectSearch` | [CYLSearchBarMode.multiple]: a search was selected by a tap or [CYLSearchBarWidgetController.selectSearch] (iOS `searchBarView(_:didSelectSearch:at:)`). | `CYLSearchBarViewDelegate.-searchBarView:didSelectSearch:atIndex:` |
| `CYLSearchBarView.onStopButtonClicked` | The stop button was tapped (Android `searchBarViewStopButtonClicked`): the default search button while [isLoading] is true; call the web view's `stopLoading`. Android and iOS. | `CYLSearchBarViewDelegate.-searchBarViewStopButtonClicked:` |
| `CYLSearchBarView.onSubmitted` | The search key or the submit button (iOS `searchBarViewSearchButtonClicked(_:)`), with the text. | `CYLSearchBarViewDelegate.-searchBarViewSearchButtonClicked:`, `CYLSearchBarView.delegate` |
| `CYLSearchBarView.onTapWhileNotEditable` | The bar was tapped while [isEditable] is false (iOS `searchBarViewDidTapWhileNotEditable(_:)`). | `CYLSearchBarViewDelegate.-searchBarViewDidTapWhileNotEditable:` |
| `CYLSearchBarView.onTextChange` | [CYLSearchBarMode.multiple]: the text of the search being typed changed, with its index (iOS `searchBarView(_:textDidChange:at:)`). [CYLSearchBarMode.single] reports [onTextChanged] instead. | `CYLSearchBarViewDelegate.-searchBarView:textDidChange:atIndex:` |
| `CYLSearchBarView.onTextChanged` | [CYLSearchBarMode.single]: the text changed (iOS `searchBarView(_:textDidChange:)`). | `CYLSearchBarViewDelegate.-searchBarView:textDidChange:`, `CYLSearchBarView.delegate` |
| `CYLSearchBarView.onVoiceButtonTap` | The voice button was tapped (iOS `searchBarViewVoiceButtonClicked(_:)`); [showsVoiceButton] shows it. | `CYLSearchBarViewDelegate.-searchBarViewVoiceButtonClicked:` |
| `CYLSearchBarView.pageFadeColor` | The `bottomFadeColor` of [installAtBottom] that stands for the page's own color (the theme's scaffold background). | `CYLSearchBarView.bottomFadeColor` |
| `CYLSearchBarView.placeholder` | The placeholder (iOS `placeholder`). | `CYLSearchBarAppearance.placeholder`, `CYLSearchBarView.placeholder` |
| `CYLSearchBarView.placeholderColor` | The placeholder's color (iOS `placeholderColor`); null keeps the native default. | `CYLSearchBarAppearance.placeholderColor`, `CYLSearchBarView.placeholderColor` |
| `CYLSearchBarView.preferredSearchIconEngine` | The animation engine that plays the search icon, one of [CYLSearchIconEngines] (Android `preferredSearchIconEngine`). Null takes the engine the app loaded; when the app loaded several, name one here, else none plays. Android only so far. | `CYLSearchBarView.preferredSearchIconEngine` |
| `CYLSearchBarView.preset` | One of the looks the core ships (iOS `applyPreset(_:)`). While it is set it decides the field's look: [searchBarStyle], [fieldShadowOpacity], [showsSearchIcon], [centersPlaceholder] and [navigationFieldStyle] are not applied. Android onl… | `CYLSearchBarView.saveFieldLook()` |
| `CYLSearchBarView.pushesOnTap` | First-level page (with [embedsInNavigationBar]): the bar is shown whole and a tap on its field does not edit. The native core brings the back button in (animated) and calls [onFirstLevelTap], where the page pushes the second-level search… | `CYLSearchBarView.pushesOnTap` |
| `CYLSearchBarView.removeSearchImage` | [CYLSearchBarMode.multiple]: an asset for the remove button (iOS `removeSearchImage`). | `CYLSearchBarView.removeSearchImage` |
| `CYLSearchBarView.returnKeyType` | The return key (iOS `returnKeyType`). Android knows search, go, done, send and next; another value keeps the key the core has. | `CYLSearchBarView.returnKeyType` |
| `CYLSearchBarView.scopeButtonTitles` | The titles of the scope bar under the field (iOS `scopeButtonTitles`, Android `scopeButtonTitles`); null or empty has none. The first title is selected. The native bar grows by the scope bar's height (36 on Android), so give the widget t… | `CYLSearchBarView.scopeButtonTitles`, `CYLSearchBarView.segmentedControl` |
| `CYLSearchBarView.searchBarStyle` | The fixed look of the bar (iOS `searchBarStyle`). | `CYLSearchBarView.searchBarStyle` |
| `CYLSearchBarView.searchButtonHandler` | Called with the text instead of the default submit when the default search button is tapped (`searchButtonHandler`). | `CYLSearchBarView.searchButtonHandler` |
| `CYLSearchBarView.searchButtonImage` | The Flutter asset key of the default search button's icon in the icon style; null (the default) or empty is the core's built-in magnifier (`searchButtonImage`). | `CYLSearchBarView.searchButtonImage` |
| `CYLSearchBarView.searchButtonItem` | The look of the default search button (iOS `searchButtonItem`): the look values of the item, its `badgeValue` and its `accessibilityIdentifier`; the rest is not used. Android only so far. | `CYLSearchBarView.searchButtonItem`, `CYLSearchBarView.setSearchButtonLook(_:)` |
| `CYLSearchBarView.searchButtonStyle` | Whether the default search button shows an icon in a filled capsule (the default) or a title (`searchButtonStyle`). | `CYLSearchBarView.searchButtonStyle` |
| `CYLSearchBarView.searchButtonTitle` | The title of the default search button; null is the localized "Search" (`searchButtonTitle`). | `CYLSearchBarView.searchButtonTitle` |
| `CYLSearchBarView.searchEngineURLTemplate` | The search engine of `submittedAddress`: a URL with `{query}` for the encoded text. Default `https://www.google.com/search?q={query}`. | `CYLSearchBarView.searchEngineURLTemplate` |
| `CYLSearchBarView.searchFieldWidth` | [CYLSearchBarMode.multiple]: the width of the field of a new search (iOS `searchFieldWidth`). | `CYLSearchBarView.searchFieldWidth` |
| `CYLSearchBarView.searchIconAnimatesFramesWithoutEngine` | Whether, when no engine plays the icon, the static magnifier is drawn frame by frame while the page loads (Android `searchIconAnimatesFramesWithoutEngine`; native default true). Android only so far. | `CYLSearchBarView.searchIconAnimatesFramesWithoutEngine` |
| `CYLSearchBarView.searchIconLoadProgress` | The progress of a page load, 0 to 1, that animates the search icon (Android `searchIconLoadProgress`): from the start of the load (above 0) to its end (1) the icon plays, and at 0 or 1 it rests. To follow a [CYLSearchPageLoadState] leave… | `CYLSearchBarView.searchIconLoadProgress` |
| `CYLSearchBarView.searchIconTintColor` | The tint of the magnifier (iOS `searchIconTintColor`). | `CYLSearchBarView.searchIconTintColor` |
| `CYLSearchBarView.searchIndicatorColor` | [CYLSearchBarMode.multiple]: the color of the indicator (iOS `searchIndicatorColor`). | `CYLSearchBarView.searchIndicatorColor` |
| `CYLSearchBarView.searches` | [CYLSearchBarMode.multiple]: the completed searches (iOS and Android `searches`, filled with `addSearch(_:)`). The native bar takes a list that differs from its own completed searches, unless a search is being typed; keep it in sync thro… | `CYLSearchBarView.searches` |
| `CYLSearchBarView.selectsAllOnFocus` | Whether the whole text is selected when the field gets the focus, as a browser's address field does (Android `selectsAllOnFocus`). Null (the default) keeps the core's value: false, or true with [urlFieldInput]. Android and iOS. | `CYLSearchBarView.selectsAllOnFocus` |
| `CYLSearchBarView.shouldSubmitText` | Asks whether a text may be submitted, before [onSubmitted] (iOS `searchBarView(_:shouldSubmitText:)`). The native view holds the submit and runs it once the answer is true; a text changed in the meantime is not submitted. Android only so… | `CYLSearchBarViewDelegate.-searchBarView:shouldSubmitText:` |
| `CYLSearchBarView.showsBackButton` | With [embedsInNavigationBar]: the navigation bar has the back button of a second-level page on its leading side and the search bar takes the width that is left; a tap calls [onBackPressed]. Read when the platform view is created. Default… | `CYLSearchBarView.showBackButton(animated:)`, `CYLSearchNavigationBar.holding(_:showsBackButton:)` |
| `CYLSearchBarView.showsBackForwardButtons` | Shows a back button before the bar and a forward button after it, for a web view's `goBack` / `goForward` (Android `showsBackForwardButtons`); meant for the [navigationFieldStyle] bar. Default false. | `CYLSearchBarView.showsBackForwardButtons` |
| `CYLSearchBarView.showsCancelButton` | Shows Cancel after the field (iOS `showsCancelButton`). | `CYLSearchBarView.showsCancelButton` |
| `CYLSearchBarView.showsCancelButtonWhenEditing` | Shows Cancel while the bar is being edited, also when [showsCancelButton] is false (iOS and Android `showsCancelButtonWhenEditing`). | `CYLSearchBarView.showsCancelButtonWhenEditing` |
| `CYLSearchBarView.showsLeadingView` | Whether [leadingView] is shown (iOS `showsLeadingView`); true by default. | `CYLSearchBarView.showsLeadingView`, `CYLSearchBarView.showsLeadingAccessoryView` |
| `CYLSearchBarView.showsSearchButton` | The core's default search button after the field and the items (iOS and Android `showsSearchButton`): true by default; an editing bar ([editingBar]) and [CYLSearchBarMode.multiple] never show it. A tap submits the text ([onSubmitted]), a… | `CYLSearchBarView.showsSearchButton` |
| `CYLSearchBarView.showsSearchIcon` | Draws the magnifier at the start of the field (iOS `searchIcon` set or nil). | `CYLSearchBarView.searchIcon`, `CYLSearchBarView.defaultSearchIcon` |
| `CYLSearchBarView.showsSubmitButton` | Shows the submit button while there is text (iOS `showsSubmitButton`). | `CYLSearchBarView.showsSubmitButton` |
| `CYLSearchBarView.showsTrailingAccessoryViews` | Whether [trailingAccessoryViews] is shown (iOS `showsTrailingAccessoryViews`); true by default. | `CYLSearchBarView.showsTrailingAccessoryViews`, `CYLSearchBarView.showsTrailingAccessoryView` |
| `CYLSearchBarView.showsVoiceButton` | Shows the voice button while the text is empty (iOS `showsVoiceButton`). | `CYLSearchBarView.showsVoiceButton` |
| `CYLSearchBarView.submitImage` | An asset for the submit button (iOS `submitImage`). | `CYLSearchBarView.submitImage` |
| `CYLSearchBarView.text` | The text (iOS `text`); null keeps what the user typed. A value is applied once, when it changes: to put the same value back after the person typed, call [CYLSearchBarWidgetController.setText]. | `CYLSearchBarView.text` |
| `CYLSearchBarView.textColor` | The text's color (iOS `textColor`); null keeps the native default. | `CYLSearchBarAppearance.textColor`, `CYLSearchBarView.textColor` |
| `CYLSearchBarView.textFieldMargins` | The space around the field at rest, on top of the native margins (iOS `textFieldMargins`). | `CYLSearchBarView.textFieldMarginsProvider`, `CYLSearchBarView.textFieldMargins` |
| `CYLSearchBarView.trailingAccessoryViews` | Widgets of yours beside the field, after it, in order (iOS `trailingAccessoryViews`); Dart only like [leadingView]. | `CYLSearchBarView.trailingAccessoryViews`, `CYLSearchBarView.trailingAccessoryView` |
| `CYLSearchBarView.trailingAccessoryViewsMargins` | The space around [trailingAccessoryViews]; this widget lays them out (the iOS bar has no such property). | `CYLSearchBarView.trailingAccessoryViewsMargins`, `CYLSearchBarView.trailingAccessoryViewMargins` |
| `CYLSearchBarView.unselectedSearchAlpha` | [CYLSearchBarMode.multiple]: the opacity of unselected searches (iOS `unselectedSearchAlpha`). | `CYLSearchBarView.unselectedSearchAlpha` |
| `CYLSearchBarView.urlFieldInput` | The URL field preset, for a field that holds an address (Android `applyURLFieldInput()`): the URL keyboard, no capitalization, no correction, Go as the return key, the whole text selected on focus, Cancel shown while editing and [isURLFi… | `CYLSearchBarView.applyURLFieldInput()` |
| `CYLSearchBarView.usedAsTableHeaderView` | Whether the bar is a list's header item (iOS and Android `usedAsTableHeaderView`, QMUI `qmui_usedAsTableHeaderView`), such as the [CYLSearchListView.searchBar]. | `CYLSearchBarView.usedAsTableHeaderView` |
| `CYLSearchBarView.usesDefaultAppearance` | The bar starts from [CYLSearchBarAppearance.defaultAppearance] (iOS `applyDefaultAppearance()`); what [appearance] sets wins over it. | `CYLSearchBarView.applyDefaultAppearance()` |
| `CYLSearchBarView.voiceImage` | An asset for the voice button (iOS `voiceImage`). | `CYLSearchBarView.voiceImage` |
| `CYLSearchBarWidgetController` | Drives a [CYLSearchBarView] in [CYLSearchBarMode.multiple] from code (iOS and Android `CYLSearchBarView`). Pass it as [CYLSearchBarView.controller]; one controller serves one search bar at a time. | `CYLSearchBarView` (iOS calls the view itself) |
| `CYLSearchBarWidgetController.addSearch` | Adds a completed search without typing it, and selects it (`addSearch(_:)`). | `CYLSearchBarView.addSearch(_:)` |
| `CYLSearchBarWidgetController.availableSearchIconEngines` | The engines the app loaded, among [CYLSearchIconEngines.all] (iOS and Android `availableSearchIconEngines`); empty without a native view. | `CYLSearchBarView.availableSearchIconEngines` |
| `CYLSearchBarWidgetController.beginNewSearch` | Starts a new search and shows the keyboard (`beginNewSearch()`). | `CYLSearchBarView.beginNewSearch()` |
| `CYLSearchBarWidgetController.bindLoadState` | Makes the search icon follow [state]: its progress while a page loads, at rest in every other phase (iOS and Android `bindLoadState`). Null unbinds the bar. A state can have other observers ([CYLSearchPageLoadState.addChangeObserver]). F… | `CYLSearchBarView.bindLoadState(_:hudContainer:)`, `CYLSearchBarView.bindLoadState(_:)` |
| `CYLSearchBarWidgetController.completeSearch` | Completes the search being typed (`completeSearch()`): it becomes the selected search, or is dropped when it is too short. | `CYLSearchBarView.completeSearch()` |
| `CYLSearchBarWidgetController.goBack` | Does what a tap on the back arrow does (iOS and Android `goBack()`): with [CYLSearchBarView.embedsInNavigationBar] a shown arrow slides out first, then [CYLSearchBarView.onBackPressed] is called; otherwise the navigation button's tap, [C… | `CYLSearchBarView.goBack()` |
| `CYLSearchBarWidgetController.hideBackButton` | Takes the back button before the field out (iOS `hideBackButton(animated:)`). | `CYLSearchBarView.hideBackButton(animated:)`, `CYLSearchBarView.hideBackButton(animated:completion:)` |
| `CYLSearchBarWidgetController.hideKeyboard` | Ends editing and hides the keyboard (iOS `hideKeyboard()`). | `CYLSearchBarView.hideKeyboard()`, `CYLSearchBarView.resignFirstResponder()` |
| `CYLSearchBarWidgetController.performFirstLevelTap` | What a tap on the field of a first-level bar does (iOS `performFirstLevelTap()`). | `CYLSearchBarView.performFirstLevelTap()` |
| `CYLSearchBarWidgetController.removeSearch` | Removes a search, like a tap on its remove button (`removeSearch(at:)`). | `CYLSearchBarView.removeSearch(at:)` |
| `CYLSearchBarWidgetController.resolvedSearchIconEngine` | The engine the icon plays with now ([CYLSearchBarView.preferredSearchIconEngine], or the only one loaded), null when none plays it (iOS and Android `resolvedSearchIconEngine`). | `CYLSearchBarView.resolvedSearchIconEngine` |
| `CYLSearchBarWidgetController.restartItemAnimation` | Plays the animation of the item at [index] of [CYLSearchBarView.items] again from the start (iOS and Android `CYLSearchBarItem.restartAnimation()`); nothing happens for an item without [CYLSearchBarItem.animationURL]. | `CYLSearchBarItem.restartAnimation()` |
| `CYLSearchBarWidgetController.searches` | The texts of the searches, completed searches first, then the one being typed (`searches`). | `CYLSearchBarView.searches` |
| `CYLSearchBarWidgetController.selectSearch` | Selects a search, like a tap on it (`selectSearch(at:)`). | `CYLSearchBarView.selectSearch(at:)` |
| `CYLSearchBarWidgetController.selectedSearchIndex` | The index of the selected search, or -1 when none is selected (`selectedSearchIndex`; iOS `NSNotFound`). | `CYLSearchBarView.selectedSearchIndex` |
| `CYLSearchBarWidgetController.setIconified` | Opens or closes the field of an iconified bar (iOS `setIconified(_:animated:)`). | `CYLSearchBarView.setIconified(_:animated:)` |
| `CYLSearchBarWidgetController.setShowsCancelButton` | Shows or hides Cancel, with an animation when [animated] is true (iOS `setShowsCancelButton(_:animated:)`, Android `setShowsCancelButton`). The last call decides: two quick calls end in the state of the second. | `CYLSearchBarView.setShowsCancelButton(_:animated:)` |
| `CYLSearchBarWidgetController.setShowsLeadingView` | Shows or hides [CYLSearchBarView.leadingView], with an animation when [animated] is true (iOS `setShowsLeadingView(_:animated:)`). The last call decides. | `CYLSearchBarView.setShowsLeadingView(_:animated:)`, `CYLSearchBarView.setShowsLeadingAccessoryView(_:animated:)` |
| `CYLSearchBarWidgetController.setShowsTrailingAccessoryViews` | Shows or hides [CYLSearchBarView.trailingAccessoryViews], with an animation when [animated] is true (iOS `setShowsTrailingAccessoryViews(_:animated:)`). The last call decides. | `CYLSearchBarView.setShowsTrailingAccessoryViews(_:animated:)`, `CYLSearchBarView.setShowsTrailingAccessoryView(_:animated:)` |
| `CYLSearchBarWidgetController.setText` | Sets the text; with [submit], a text that is not empty is submitted as if the search key were tapped (iOS `setText(_:submit:)`). Android and iOS. | `CYLSearchBarView.setText(_:submit:)` |
| `CYLSearchBarWidgetController.showKeyboard` | Focuses the field and raises the keyboard (iOS and Android `showKeyboard()`). | `CYLSearchBarView.showKeyboard()`, `CYLSearchBarView.becomeFirstResponder()` |
| `CYLSearchBarWidgetController.state` | What the native bar shows now; null before the native view exists. | N/A: asks the native view across the channel; iOS reads its properties |
| `CYLSearchBarWidgetController.submit` | Submits the current text (iOS `submit()`). False when the text is empty, or while [CYLSearchBarView.shouldSubmitText] is still to answer. | `CYLSearchBarView.submit()` |
| `CYLSearchBarWidgetController.submitFromKeyboard` | What the keyboard's search key does (iOS and Android `submitFromKeyboard()`): [submit], and on an [CYLSearchBarView.editingBar] the editing submit ([CYLSearchBarView.onEditingSubmitted]). | `CYLSearchBarView.submitFromKeyboard()` |
| `CYLSearchBarWidgetController.submittedAddress` | The address the bar's text stands for (iOS and Android `submittedAddress`): a web address completed, any other text searched with [CYLSearchBarView.searchEngineURLTemplate]; empty when the field is empty. | `CYLSearchBarView.submittedAddress` |
| `CYLSearchBarWidgetController.viewGeneration` | Counts the native views this controller was given, for the package's page load coordinator. | N/A: tells the package's coordinator that the native view was replaced |
| `CYLSearchIconEngines` | The animation engines that can play the animated search icon, by the type names of CYLAnimatedItem (iOS `CYLSearchIconEngines`). An engine is in the app when the app adds its animation library (Android: the Gradle dependency of the engin… | `CYLSearchIconEngines` |
| `CYLSearchIconEngines.all` | Every engine type, in the order the bar prefers one when the app names none and only one is in the build. | `CYLSearchIconEngines.all` |
| `CYLSearchIconEngines.available` | The engines the app loaded (iOS and Android `available`); GIF is decoded by the platform, so it is always in the list. Empty where the native half is missing. | `CYLSearchIconEngines.available` |
| `CYLSearchIconEngines.gif` | The GIF engine. | `CYLSearchIconEngines.gif` |
| `CYLSearchIconEngines.lottie` | The Lottie engine (a `.json` or `.lottie` file). | `CYLSearchIconEngines.lottie` |
| `CYLSearchIconEngines.pag` | The PAG engine. | `CYLSearchIconEngines.pag` |
| `CYLSearchIconEngines.rive` | The Rive engine (`CYLSearchIcon.riv`: artboard `SEARCH`, state machine `SEARCH_Interactivity`, input `active`). | `CYLSearchIconEngines.rive` |
| `CYLSearchIconEngines.svga` | The SVGA engine. | `CYLSearchIconEngines.svga` |
| `CYLSearchListView` | A list whose first item is a search bar (iOS `CYLSearchTableViewController` with `showsSearchBar`, Android `CYLSearchListView`): the bar scrolls with the rows, can start hidden, can give way to an empty view, and a bar dragged half way s… | `CYLSearchTableViewController` |
| `CYLSearchListView.controller` | The scroll controller of the list; optional. | `CYLSearchTableViewController` (the table's own scrolling (`tableView.contentOffset`)) |
| `CYLSearchListView.emptyView` | A widget that replaces the rows, such as a placeholder (iOS `showEmptyView`); null shows the rows. | `CYLSearchTableViewController.isEmptyViewShowing`, `CYLSearchTableViewController.showEmptyView(text:detailText:)`, `CYLSearchTableViewController.showEmptyView(scenario:)`, `CYLSearchTableViewController.hideEmptyView()` |
| `CYLSearchListView.hidesSearchBarInitially` | Scrolls the bar out of sight at first, so a pull down shows it (iOS `hidesSearchBarInitially`). | `CYLSearchTableViewController.hidesSearchBarInitially` |
| `CYLSearchListView.hidesSearchBarWhenEmptyViewShowing` | Takes the bar away while [emptyView] shows, and puts it back hidden when the empty view goes (iOS `hidesSearchBarWhenEmptyViewShowing`). | `CYLSearchTableViewController.hidesSearchBarWhenEmptyViewShowing` |
| `CYLSearchListView.itemBuilder` | Builds a row. | `CYLSearchTableViewController` (the table's `UITableViewDataSource` cells) |
| `CYLSearchListView.itemCount` | The number of rows under the bar. | `CYLSearchTableViewController` (the table's `UITableViewDataSource` row count) |
| `CYLSearchListView.new` | Creates the list. | `CYLSearchTableViewController` |
| `CYLSearchListView.onSearchBarTap` | The bar was tapped (Android `opensSearchViewOnTap`); the bar's own field then does not take the tap. | `CYLSearchTableViewController.opensSearchViewOnTap` |
| `CYLSearchListView.searchBar` | The bar, the list's first item; give it no height of its own, [searchBarHeight] sets it. | `CYLSearchController.installSearchBar(asHeaderOf:)`, `CYLSearchTableViewController.searchBar`, `CYLSearchTableViewController.setUpSearchBar()` |
| `CYLSearchListView.searchBarHeight` | The height of the bar's row. | `CYLSearchTableViewController.searchBar` (the table's header; its frame has the height) |
| `CYLSearchListView.showsSearchBar` | Whether the bar is the first item (iOS `showsSearchBar`); false removes it. | `CYLSearchTableViewController.showsSearchBar` |
| `CYLSearchListView.snapsHeaderSearchBar` | Settles the bar fully shown or hidden when scrolling ends, and lets a short list scroll it out (iOS `snapsHeaderSearchBar`, issue #1160). | `CYLSearchController.snapsHeaderSearchBar`, `CYLSearchView.setSnapsHeader(_:for:in:)` |
| `CYLSearchListViewState` | The state of a [CYLSearchListView]; reach it with a `GlobalKey<CYLSearchListViewState>` to read where the bar is and to settle it (iOS `CYLSearchTableViewController`, Android `CYLSearchListView`). | `CYLSearchTableViewController` (the controller itself; Flutter reaches the state with a `GlobalKey`) |
| `CYLSearchListViewState.footerHeight` | The height of the room below the last row, in logical pixels: the part of the bar that a short list could not scroll out (iOS and Android `footerHeight`). 0 while the bar is not shown or [CYLSearchListView.snapsHeaderSearchBar] is off; r… | `CYLSearchTableViewController.footerHeight` |
| `CYLSearchListViewState.searchBarHiddenHeight` | The part of the bar that is out of sight above the list, in logical pixels: 0 fully shown, the bar's height fully hidden (iOS and Android `searchBarHiddenHeight`). | `CYLSearchTableViewController.searchBarHiddenHeight` |
| `CYLSearchListViewState.settleSearchBar` | Settles the bar: when it is half scrolled out, scrolls the list until it is fully shown, or fully hidden once more than half of it is out (iOS `settleSearchBar()`, QMUI #1160). The list does it by itself when a drag ends. | `CYLSearchTableViewController.settleSearchBar()` |
| `CYLSearchLoadErrorPage` | The error page of a page that failed to load (iOS and Android `CYLSearchLoadErrorPage`). While [CYLSearchPageLoadState.showsFailure] it covers [child] (the widget that wraps the web page) with the placeholder image and [message] ([CYLPla… | `CYLSearchLoadErrorPage` |
| `CYLSearchLoadErrorPage.child` | The widget that wraps the web page. | N/A: the wrapped view; iOS takes a `container` view and needs no parameter of that name |
| `CYLSearchLoadErrorPage.message` | The text of a failed load; null for the package's text. | `CYLSearchLoadErrorPage.scenario` |
| `CYLSearchLoadErrorPage.new` | An error page over [child] that follows [state]. | `CYLSearchLoadErrorPage.init(state:container:)` |
| `CYLSearchLoadErrorPage.retryHandler` | Called after the Retry action started the retry; the app reloads the page here. | `CYLSearchBarView.loadRetryHandler`, `CYLSearchLoadErrorPage.retryHandler` |
| `CYLSearchLoadErrorPage.retryTitle` | The title of the Retry button, also its semantics label; null for the package's text. | `CYLSearchLoadErrorPage.scenario` |
| `CYLSearchLoadErrorPage.state` | The state the error page follows. | `CYLSearchLoadErrorPage.init(state:container:)` |
| `CYLSearchLoadProgressHUD` | Shows the load of a page as a thin bar along the top edge of [child] (the widget that wraps the web page): it fills with the state's progress while a page loads and ends when the page finishes, fails or is left (iOS and Android `CYLSearc… | `CYLSearchBarView.bindLoadState(_:hudContainer:)`, `CYLSearchLoadProgressHUD` |
| `CYLSearchLoadProgressHUD.child` | The widget that wraps the web page. | N/A: the widget own children and state; iOS `init(state:container:)` takes the state and the container the same way |
| `CYLSearchLoadProgressHUD.color` | The color of the bar; null takes the ambient text color. | `CYLSearchLoadProgressHUD.hud` |
| `CYLSearchLoadProgressHUD.new` | A bar over the top edge of [child] that follows [state]. | `CYLSearchLoadProgressHUD.init(state:container:)` |
| `CYLSearchLoadProgressHUD.state` | The state the bar follows. | N/A: the widget own children and state; iOS `init(state:container:)` takes the state and the container the same way |
| `CYLSearchLoadProgressHUD.topBarHeight` | The height of the bar in logical pixels; 3 by default. | `CYLSearchLoadProgressHUD.hud` |
| `CYLSearchNavigationBar` | The measures of the navigation bar that holds a search bar (iOS and Android `CYLSearchNavigationBar`). | `CYLSearchNavigationBar` |
| `CYLSearchNavigationBar.standardHeight` | The height of a navigation bar below the status bar: 44 on iOS, 56 on Android, as each native core has it. | `CYLSearchNavigationBar.standardHeight` |
| `CYLSearchPageLifecycle` | Runs a teardown when a page object (a controller, a state) is garbage collected (iOS `CYLSearchPageLifecycle`). It uses `Finalizer` (Dart 2.17+): the teardown runs asynchronously after the collection, not at once as on iOS, and not at al… | `CYLSearchPageLifecycle` |
| `CYLSearchPageLifecycle.cancelTeardown` | Cancels the teardown that [onPageDealloc] returned [identifier] for; false when it already ran or was cancelled. | `CYLSearchPageLifecycle.cancelTeardown(_:identifier:)` |
| `CYLSearchPageLifecycle.onPageDealloc` | Calls [teardown] once after [page] is collected; returns the identifier for [cancelTeardown]. | `CYLSearchPageLifecycle.onPageDealloc(_:teardown:)` |
| `CYLSearchPageLoadCoordinator` | Drives the address field, the progress bar, the error page and pull to refresh of a page together (iOS and Android `CYLSearchPageLoadCoordinator`); put [errorPage] in the tree. | `CYLSearchPageLoadCoordinator` |
| `CYLSearchPageLoadCoordinator.addressChanged` | The address changed without a new load being reported (a redirect, Back, a fragment): the field shows [url]. | `CYLSearchPageLoadCoordinator.addressChanged(_:)` |
| `CYLSearchPageLoadCoordinator.beginRefreshing` | Shows the refresh indicator and calls [refreshHandler], like a pull; nothing without [refreshHandler] and [scrollView]. | `CYLSearchPageLoadCoordinator.beginRefreshing()` |
| `CYLSearchPageLoadCoordinator.canGoBack` | Whether the page can go back, set by [historyChanged]; pass it to [CYLSearchBarView.canGoBack] and rebuild on this notifier. | `CYLSearchBarView.canGoBack` (the coordinator sets it on the field) |
| `CYLSearchPageLoadCoordinator.canGoForward` | Whether the page can go forward, set by [historyChanged]; pass it to [CYLSearchBarView.canGoForward]. | `CYLSearchBarView.canGoForward` (the coordinator sets it on the field) |
| `CYLSearchPageLoadCoordinator.container` | The widget around the page (the web view); the progress bar and the error page are laid over it. | `CYLSearchPageLoadCoordinator.container` |
| `CYLSearchPageLoadCoordinator.editingBegan` | Editing started: pass it to [CYLSearchBarView.onBeginEditing]. A new address does not replace what the person types. | N/A: Flutter cannot read the native focus synchronously, so the host reports it |
| `CYLSearchPageLoadCoordinator.editingEnded` | Editing ended: pass it to [CYLSearchBarView.onEndEditing]. The field shows the address of the page if it changed meanwhile. | N/A: Flutter cannot read the native focus synchronously, so the host reports it |
| `CYLSearchPageLoadCoordinator.errorMessage` | The app's own text of a failed load on [errorPage]; null for the package's localized text. | `CYLSearchLoadErrorPage.scenario` (the text of the failed load) |
| `CYLSearchPageLoadCoordinator.errorPage` | The error page over [progressHUD], shown while the load failed; its Retry button runs the steps of [retry]. | `CYLSearchPageLoadCoordinator.errorPage` |
| `CYLSearchPageLoadCoordinator.errorRetryTitle` | The app's own title of the Retry button on [errorPage]; null for the package's localized text. | `CYLSearchLoadErrorPage.scenario` (the text of the failed load) |
| `CYLSearchPageLoadCoordinator.historyChanged` | Whether the page can go back and forward in its history: sets [canGoBack] and [canGoForward] and notifies. | `CYLSearchPageLoadCoordinator.historyChanged(canGoBack:canGoForward:)` |
| `CYLSearchPageLoadCoordinator.isEditing` | Whether the person edits the address field now ([editingBegan] to [editingEnded]); the field's text stays as typed. | `CYLSearchBarView.textField` (its first responder state, kept here from the two callbacks) |
| `CYLSearchPageLoadCoordinator.new` | A coordinator for the page in [container], with the scroll controller of the page and the address field when it has them. | `CYLSearchPageLoadCoordinator.init(container:scrollView:searchBarView:)` |
| `CYLSearchPageLoadCoordinator.pageFailed` | The page could not be loaded: the error page covers [container] with [description]; its Retry button runs [retry]'s steps. | `CYLSearchPageLoadCoordinator.pageFailed(_:description:)` |
| `CYLSearchPageLoadCoordinator.pageFinished` | The load ended: the progress bar and the refresh indicator end; after [pageFailed] the error page stays. | `CYLSearchPageLoadCoordinator.pageFinished(_:)` |
| `CYLSearchPageLoadCoordinator.pageLeft` | The page is gone and nothing loads: the progress bar, the error page and the refresh indicator go away; the field keeps its text. | `CYLSearchPageLoadCoordinator.pageLeft()` |
| `CYLSearchPageLoadCoordinator.pageStarted` | A page starts to load, a reload too: the error page goes away, the field shows [url], the progress bar starts. | `CYLSearchPageLoadCoordinator.pageStarted(_:)` |
| `CYLSearchPageLoadCoordinator.progressChanged` | The load progress, 0 to 1; progress below 1 before [pageStarted] starts the loading state too; ignored while the error page shows. | `CYLSearchPageLoadCoordinator.progressChanged(_:)` |
| `CYLSearchPageLoadCoordinator.progressHUD` | The progress bar over [container] (a [CYLSearchLoadProgressHUD] that follows [state]). | `CYLSearchPageLoadCoordinator.progressHUD` |
| `CYLSearchPageLoadCoordinator.refreshHandler` | Non-null (with a [scrollView]) adds pull to refresh at the next build, null removes it; called on each pull, it reloads the page. | `CYLSearchPageLoadCoordinator.refreshHandler` |
| `CYLSearchPageLoadCoordinator.retry` | What the error page's Retry button does: the error page goes away, the loading state starts, [retryHandler] is called. | `CYLSearchPageLoadCoordinator.retry()` |
| `CYLSearchPageLoadCoordinator.retryHandler` | Called by the error page's Retry button and by [retry]: load the failed address again here (a web view's `reload`). | `CYLSearchPageLoadCoordinator.retryHandler` |
| `CYLSearchPageLoadCoordinator.scrollView` | The controller of the scrollable inside [container], for pull to refresh; null for a page without it. | `CYLSearchPageLoadCoordinator.scrollView` |
| `CYLSearchPageLoadCoordinator.searchBarView` | The address field, or null: its text follows the page's address; [state] `isLoading` and [canGoBack] feed its widget. | `CYLSearchPageLoadCoordinator.searchBarView` |
| `CYLSearchPageLoadCoordinator.state` | The state the views show: the phase, the address, the progress, the failure. | `CYLSearchPageLoadCoordinator.state` |
| `CYLSearchPageLoadPhase` | Where the load of a page stands ([CYLSearchPageLoadState.phase]). | `CYLSearchPageLoadPhase` |
| `CYLSearchPageLoadPhase.failed` | — | `CYLSearchPageLoadPhase.failed` |
| `CYLSearchPageLoadPhase.finished` | — | `CYLSearchPageLoadPhase.finished` |
| `CYLSearchPageLoadPhase.idle` | — | `CYLSearchPageLoadPhase.idle` |
| `CYLSearchPageLoadPhase.loading` | — | `CYLSearchPageLoadPhase.loading` |
| `CYLSearchPageLoadState` | The state machine of a page load, without views: feed it the events of a page and show what it says. | `CYLSearchPageLoadState` |
| `CYLSearchPageLoadState.addChangeObserver` | Calls [handler], on the thread of the event, after [phase] or [progress] changed, or a second failure replaced the text or address (iOS `addChangeObserver(_:)`). Any number of observers (the search icon of `CYLSearchBarWidgetController.b… | `CYLSearchPageLoadState.addChangeObserver(_:)` |
| `CYLSearchPageLoadState.addressChanged` | — | `CYLSearchPageLoadState.addressChanged(_:)` |
| `CYLSearchPageLoadState.failureDescription` | The description of the failure while [phase] is `failed`, else null. | `CYLSearchPageLoadState.failureDescription` |
| `CYLSearchPageLoadState.isLoading` | Whether the field shows its stop button: a page is loading. | `CYLSearchPageLoadState.isLoading` |
| `CYLSearchPageLoadState.isRefreshing` | True from a pull to refresh until the page finishes, fails or is left. | `CYLSearchPageLoadState.isRefreshing` |
| `CYLSearchPageLoadState.pageFailed` | — | `CYLSearchPageLoadState.pageFailed(_:description:)` |
| `CYLSearchPageLoadState.pageFinished` | — | `CYLSearchPageLoadState.pageFinished(_:)` |
| `CYLSearchPageLoadState.pageLeft` | — | `CYLSearchPageLoadState.pageLeft()` |
| `CYLSearchPageLoadState.pageStarted` | — | `CYLSearchPageLoadState.pageStarted(_:)` |
| `CYLSearchPageLoadState.phase` | Where the load stands. | `CYLSearchPageLoadState.phase` |
| `CYLSearchPageLoadState.progress` | The load progress, 0 to 1. | `CYLSearchPageLoadState.progress` |
| `CYLSearchPageLoadState.progressChanged` | — | `CYLSearchPageLoadState.progressChanged(_:)` |
| `CYLSearchPageLoadState.refreshStarted` | — | `CYLSearchPageLoadState.refreshStarted()` |
| `CYLSearchPageLoadState.removeChangeObserver` | Stops the calls of the observer that [addChangeObserver] returned [token] for (iOS `removeChangeObserver(_:)`). | `CYLSearchPageLoadState.removeChangeObserver(_:)` |
| `CYLSearchPageLoadState.retryStarted` | — | `CYLSearchPageLoadState.retryStarted()` |
| `CYLSearchPageLoadState.showsFailure` | Whether the error page shows. | `CYLSearchLoadErrorPage.isShowing`, `CYLSearchPageLoadState.showsFailure` |
| `CYLSearchPageLoadState.showsProgress` | Whether the progress shows: loading, not at the end yet, and no pull to refresh shows its own indicator. | `CYLSearchPageLoadState.showsProgress` |
| `CYLSearchPageLoadState.url` | The address of the page that loads, is shown or failed; null before the first page and after it was left. | `CYLSearchPageLoadState.url` |
| `CYLSearchResources` | The images, strings and built-in history stores of the native search library (iOS `CYLSearchResources`). Android only so far: elsewhere a string answers its key, an image null and a store stays empty. | `CYLSearchResources` |
| `CYLSearchResources.image` | An image of the native library by its iOS name ("CYLSearchNoResults") as PNG data, for `Image.memory`; null when it is missing (iOS `image(named:)`). | `CYLSearchResources.image(named:)`, `CYLSearchResources.imagePNGData(named:)` |
| `CYLSearchResources.localizedString` | The library's text of [key] in [language] (for example "zh-Hans"), or in the app's language without one; the key itself when it is missing (iOS `localizedString(forKey:)` and `localizedString(forKey:language:)`). | `CYLSearchResources.localizedString(forKey:)`, `CYLSearchResources.localizedString(forKey:language:)` |
| `CYLSearchResources.suggestionCache` | The built-in store of submitted queries that [CYLSearchSuggestionCachePolicy] names, for other screens: the same policy and name is the history a search page with them lists. Null for the policy none (iOS `suggestionCache(policy:name:)`). | `CYLSearchResources.suggestionCache(policy:name:)` |
| `CYLSearchSuggestionCache` | A store of submitted queries, newest first (iOS `CYLSearchSuggestionCache`). Implement it and pass it as `CYLSearchView.suggestionCache` to keep the history of a page in a store of your own. Android only so far. The native page cannot wa… | `CYLSearchSuggestionCache` |
| `CYLSearchSuggestionCache.addQuery` | Adds [query] at the front; an equal query already cached moves to the front instead of being repeated (iOS `addQuery(_:)`). | `CYLSearchSuggestionCache.addQuery`, `CYLSearchMirroredSuggestionCache.addQuery(_:)` |
| `CYLSearchSuggestionCache.cachedQueries` | The cached queries, newest first (iOS `cachedQueries()`). | `CYLSearchSuggestionCache.cachedQueries`, `CYLSearchMirroredSuggestionCache.cachedQueries()` |
| `CYLSearchSuggestionCache.removeAllQueries` | Removes every cached query (iOS `removeAllQueries()`). | `CYLSearchSuggestionCache.removeAllQueries`, `CYLSearchMirroredSuggestionCache.removeAllQueries()` |
| `CYLSearchSuggestionCache.removeQuery` | Removes [query] (iOS `removeQuery(_:)`). | `CYLSearchSuggestionCache.removeQuery`, `CYLSearchMirroredSuggestionCache.removeQuery(_:)` |
| `CYLSearchSuggestionCachePolicy` | Where the search page caches submitted queries for its suggestion list (iOS `CYLSearchSuggestionCachePolicy`). | `CYLSearchSuggestionCachePolicy` |
| `CYLSearchSuggestionCachePolicy.database` | A local SQLite database (the default). | `CYLSearchSuggestionCachePolicy.database` |
| `CYLSearchSuggestionCachePolicy.none` | No cache: the list shows only the suggestions. | `CYLSearchSuggestionCachePolicy.none` |
| `CYLSearchSuggestionCachePolicy.sandboxFile` | A JSON file in the app's sandbox. | `CYLSearchSuggestionCachePolicy.sandboxFile` |
| `CYLSearchSuggestionCachePolicy.userDefaults` | `NSUserDefaults` on iOS, `SharedPreferences` on Android. | `CYLSearchSuggestionCachePolicy.userDefaults` |
| `CYLSearchSuggestionStyle` | How the suggestions are shown under the search bar (iOS `CYLSearchSuggestionStyle`). | `CYLSearchSuggestionStyle` |
| `CYLSearchSuggestionStyle.list` | One suggestion per row with its icon. | `CYLSearchSuggestionStyle.list` |
| `CYLSearchSuggestionStyle.tags` | Tags that wrap like words (CollectionViewClassifyMenu's tag list). | `CYLSearchSuggestionStyle.tags` |
| `CYLSearchURLCompletion` | Turns what a person typed into a URL field into the address to load, and says whether a text names a scheme. | `CYLSearchURLCompletion` |
| `CYLSearchURLCompletion.address` | The address to load for a submitted [text] (iOS `address(forText:searchEngineURLTemplate:)`): a web address is completed as [completedURL] does; anything else is searched with [searchEngineURLTemplate]. An empty text stays empty. | `CYLSearchURLCompletion.address(forText:searchEngineURLTemplate:)` |
| `CYLSearchURLCompletion.completedURL` | The address for [text]: trimmed; an empty text stays empty; a text with a scheme stays; `//host` gets a scheme; `http://` for `localhost`, `*.localhost` and IP literals, else `https://`. | `CYLSearchURLCompletion.completedURL(_:)` |
| `CYLSearchURLCompletion.defaultSearchEngineURLTemplate` | The default search engine of [address]: `{query}` stands for the encoded text (iOS `defaultSearchEngineURLTemplate`). | `CYLSearchURLCompletion.defaultSearchEngineURLTemplate` |
| `CYLSearchURLCompletion.hasScheme` | Whether [text] already names a scheme: `name://…`, or `name:…` when what follows the colon is not a port number (`about:blank`, `mailto:a@b.c`); `localhost:8080` is a host with a port. | `CYLSearchURLCompletion.hasScheme(_:)` |
| `CYLSearchView` | The search page of CYLSearchViewController (iOS `CYLSearchView`, Android `CYLSearchView`) as a widget: its native search bar at the top of the safe area, the suggestions filtered as the user types (a list or tags), and CYLTableViewPlaceH… | `CYLSearchController`, `CYLSearchViewDelegate`, `CYLSearchView`, `CYLSearchViewSettings` |
| `CYLSearchView.alwaysShowsSearchResultsController` | Lists [results] even while the query is empty (iOS `alwaysShowsSearchResultsController`). | `CYLSearchController.alwaysShowsSearchResultsController` |
| `CYLSearchView.animationDuration` | The length of the open and close animations in seconds (iOS `animationDuration`). | `CYLSearchView.animationDuration` |
| `CYLSearchView.backgroundColor` | The page background (iOS `backgroundColor`). | `CYLSearchView.backgroundColor` |
| `CYLSearchView.clearsQueryOnClose` | Clears the query when the search closes and reports the empty text to [onTextChanged] (iOS and Android `clearsQueryOnClose`). Null keeps the native default, false. | `CYLSearchView.clearsQueryOnClose` |
| `CYLSearchView.closesOnSubmit` | Closes the search after a submitted query (iOS `closesOnSubmit`). In this package the page stays open by default. | `CYLSearchView.closesOnSubmit` |
| `CYLSearchView.contentView` | A widget of yours under the bar while the native page lists nothing there (iOS `contentView`, which sits behind the suggestions: it shows where nothing covers it). | `CYLSearchView.contentView` |
| `CYLSearchView.controller` | Calls the native view's refresh and results methods; optional. | N/A: connects a Dart caller to the native view; iOS code holds the view |
| `CYLSearchView.dividerColor` | The color of the divider under the bar (iOS `dividerColor`); transparent hides it. | `CYLSearchView.dividerColor` |
| `CYLSearchView.emptyResultsScenario` | The scenario of that placeholder (iOS `emptyResultsScenario`). | `CYLSearchView.emptyResultsScenario` |
| `CYLSearchView.emptySuggestionsScenario` | The scenario of that placeholder (iOS `emptySuggestionsScenario`). | `CYLSearchView.emptySuggestionsScenario` |
| `CYLSearchView.focusesSearchFieldOnShow` | Focuses the search field when the page opens, which raises the keyboard (iOS `focusesSearchFieldOnShow`). False shows the suggestion list (or an empty placeholder) with the keyboard down until the field is tapped. | `CYLSearchView.focusesSearchFieldOnShow` |
| `CYLSearchView.highlightsResultMatches` | Colors the first part of each result that matches the query, ignoring case and diacritics ("e" matches "É"), in [resultMatchHighlightColor] (iOS `highlightsResultMatches`). False lists plain texts. | `CYLSearchController.highlightsResultMatches`, `CYLSearchView.highlightsResultMatches` |
| `CYLSearchView.isURLField` | Whether the page's field holds an address (Android `searchBarView.isURLField`): a submitted text is recorded in the history as its completed address ([CYLSearchURLCompletion.completedURL]); [onSubmitted] still gets the text as typed. Nul… | `CYLSearchView.searchBarView`, `CYLSearchBarView.isURLField` |
| `CYLSearchView.launchViewBuilder` | A widget of yours under the search bar while the query is empty, in place of the core's launch area. The core already has a launch area, the ClassifyMenu tag list with the recent searches, their header and the trash button, folded with t… | `CYLSearchController.launchView`, `CYLSearchView.launchView` |
| `CYLSearchView.new` | Creates the search page. | `CYLSearchController.init(contentsViewController:resultsViewController:)`, `CYLSearchController.init(contentsViewController:resultsTableViewStyle:)`, `CYLSearchController.init(contentsViewController:)`, `CYLSearchController.install(in:)` and 7 more |
| `CYLSearchView.noResultsText` | The title of the empty results placeholder (iOS `CYLSearchController.noResultsText`): shown with [showsEmptyResultsPlaceholder] while a query has no result. Null keeps the placeholder's own title. | `CYLSearchController.noResultsText`, `CYLSearchView.noResultsText` |
| `CYLSearchView.onClose` | The search closed, by the back arrow, Cancel, a swipe or [CYLSearchViewWidgetController.setActive] (iOS `searchViewDidClose(_:)`): pop the route here. | `CYLSearchViewDelegate.-searchViewDidClose:`, `CYLSearchView.delegate`, `CYLSearchView.closeSearch()`, `CYLSearchView.closeSearch(animated:)` and 1 more |
| `CYLSearchView.onDidShow` | The search is open (iOS `searchViewDidShow(_:)`): the native page exists, or was opened again. | `CYLSearchViewDelegate.-searchViewDidShow:` |
| `CYLSearchView.onFocusChanged` | The field started or stopped editing (iOS `searchView(_:didChangeFocus:)`). | `CYLSearchViewDelegate.-searchView:didChangeFocus:` |
| `CYLSearchView.onHistoryChanged` | The submitted queries changed (iOS `historyDidChangeNotification`): after a submit and after [CYLSearchViewWidgetController.clearHistory], with the history, newest first. Also once when the page opens. | `CYLSearchController.historyDidChangeNotification`, `CYLSearchResources.historyDidChangeNotification` |
| `CYLSearchView.onNavigationButtonTap` | The back arrow was tapped (iOS `searchViewNavigationButtonClicked(_:)`). With it the search stays open: close it yourself. Without it the tap closes the search. | `CYLSearchViewDelegate.-searchViewNavigationButtonClicked:` |
| `CYLSearchView.onRefresh` | The results list was pulled to refresh (iOS and Android `refreshHandler`). Call [CYLSearchViewWidgetController.endRefreshing] on every completion path. | `CYLSearchView.refreshHandler` |
| `CYLSearchView.onSelectResult` | A result row was tapped (iOS `searchView(_:didSelectResult:)`), with the result and its index in [results]. | `CYLSearchController.searchResultsDelegate`, `CYLSearchViewDelegate.-searchView:didSelectResult:` |
| `CYLSearchView.onSubmitted` | The query was submitted (iOS `searchView(_:didSubmitText:)`); the page stays open. | `CYLSearchViewDelegate.-searchView:didSubmitText:`, `CYLSearchView.delegate` |
| `CYLSearchView.onSuggestionSelected` | A suggestion was tapped (iOS `searchView(_:didSelectSuggestion:at:)`), with its index. | `CYLSearchViewDelegate.-searchView:didSelectSuggestion:atIndex:`, `CYLSearchView.delegate` |
| `CYLSearchView.onTextChanged` | The query changed (iOS `searchView(_:textDidChange:)`). | `CYLSearchControllerDelegate`, `CYLSearchControllerDelegate.-searchController:updateResultsForSearchString:`, `CYLSearchTableViewController.searchController(_:updateResultsFor:)`, `CYLSearchViewDelegate.-searchView:textDidChange:` and 2 more |
| `CYLSearchView.onVoiceButtonTap` | The voice button was tapped (iOS `searchViewVoiceButtonClicked(_:)`): recognize speech, then call [CYLSearchViewWidgetController.setQuery]. | `CYLSearchViewDelegate.-searchViewVoiceButtonClicked:` |
| `CYLSearchView.onWillClose` | The search is about to close (iOS `searchViewWillClose(_:)`): [CYLSearchViewWidgetController.setActive] with false, Cancel, the back arrow or a swipe. [onClose] follows it. | `CYLSearchViewDelegate.-searchViewWillClose:` |
| `CYLSearchView.onWillShow` | The search is about to open (iOS `searchViewWillShow(_:)`): when the page is built, and when [CYLSearchViewWidgetController.setActive] opens it again. | `CYLSearchViewDelegate.-searchViewWillShow:` |
| `CYLSearchView.onWillShowEmptyView` | A placeholder of [CYLSearchViewWidgetController.showEmptyView] is about to show (iOS `searchController(_:willShowEmptyView:)`). It reports only: the native view cannot be styled from Dart. | `CYLSearchControllerDelegate.-searchController:willShowEmptyView:` |
| `CYLSearchView.placeholder` | The search bar's placeholder (iOS `searchBarView.placeholder`). | `CYLSearchView.searchBarView`, `CYLSearchBarView.placeholder` |
| `CYLSearchView.query` | The query to start with (iOS `query`). | `CYLSearchView.query` |
| `CYLSearchView.refreshEnabled` | Adds pull-to-refresh to the results list (iOS and Android `refreshHandler`, CYLTableViewPlaceHolder's normal header). A pull, or [CYLSearchViewWidgetController.beginRefreshing], calls [onRefresh]. | `CYLSearchView.refreshHandler` |
| `CYLSearchView.refreshTriggerMode` | Where a pull of the results list may start (iOS `setRefreshHandler(_:for:triggerMode:)`, Android `setRefreshHandler(handler, scrollView, triggerMode)`). [CYLRefreshTriggerMode.anywhere] by default. | `CYLSearchView.setRefreshHandler(_:)` (the `triggerMode` argument, for the page's own refresh) |
| `CYLSearchView.resultMatchHighlightColor` | The color of the highlighted match (iOS `resultMatchHighlightColor`); null uses the tint color. | `CYLSearchController.resultMatchHighlightColor`, `CYLSearchView.resultMatchHighlightColor` |
| `CYLSearchView.results` | The results of the current query, one row each (iOS and Android `resultsDataSource`, `searchResults`). Non-null lists them in `resultsTableView` while the query is not empty, instead of the suggestions; an empty list shows the empty resu… | `CYLSearchControllerDelegate`, `CYLSearchControllerDelegate.-searchController:updateResultsForSearchString:`, `CYLSearchController.searchResultsDelegate`, `CYLSearchTableViewController.searchController(_:updateResultsFor:)` and 4 more |
| `CYLSearchView.resultsHeaderTextColor` | The color of the results header text (iOS `resultsHeaderTextColor`). | `CYLSearchView.resultsHeaderTextColor` |
| `CYLSearchView.resultsHeaderTitleProvider` | What the header above the results says for a query (iOS `resultsHeaderTitleProvider`); null for a query shows no header. It is asked in Dart as the query changes, so the header follows the text by one message. | `CYLSearchView.resultsHeaderTitleProvider` |
| `CYLSearchView.scrimColor` | The color of the scrim under the bar while the query is empty (iOS `scrimColor`): the page below the bar is dimmed with it, and a tap on it ends the search. Null shows no scrim. The native overlay, one view for every platform. | `CYLSearchController.dimmingColor`, `CYLSearchView.scrimColor` |
| `CYLSearchView.selectsAllOnFocus` | Whether the whole text is selected when the page's field gets the focus (Android `searchBarView.selectsAllOnFocus`). Null (the default) keeps what the bar has: false, or true with [urlFieldInput]. Android and iOS. | `CYLSearchView.searchBarView`, `CYLSearchBarView.selectsAllOnFocus` |
| `CYLSearchView.showsCopiedTextTag` | Whether the tag suggestions start with the reserved tag "Text that you copied" while the clipboard holds text. The clipboard is only asked what it holds, never read; a tap reads it, puts the text in the field and submits it. Default false. | `CYLSearchView.showsCopiedTextTag` |
| `CYLSearchView.showsEmptyResultsPlaceholder` | Shows CYLTableViewPlaceHolder's placeholder while a query matches nothing (iOS `showsEmptyResultsPlaceholder`). | `CYLSearchView.showsEmptyResultsPlaceholder` |
| `CYLSearchView.showsEmptySuggestionsPlaceholder` | Whether a placeholder shows while the query is empty and nothing is cached (iOS `showsEmptySuggestionsPlaceholder`). | `CYLSearchView.showsEmptySuggestionsPlaceholder` |
| `CYLSearchView.showsHistoryAndSuggestionsLaunchView` | Whether the built-in launch view lists the history and [suggestions] together, as the two sections of one tag list (Android `showsHistoryAndSuggestionsLaunchView`): the submitted queries, newest first, under "Recent searches" with the li… | `CYLSearchView.showsHistoryAndSuggestionsLaunchView` |
| `CYLSearchView.showsLaunchViewUntilTextChanges` | Whether a launch view also shows while the field has text, until the person changes that text (Android `showsLaunchViewUntilTextChanges`): the page can open with [query] in the field, selected when [selectsAllOnFocus] is on, over the lau… | `CYLSearchView.showsLaunchViewUntilTextChanges` |
| `CYLSearchView.showsSuggestionCacheHeader` | Shows the header above the cached queries: the title and the trash button (iOS `showsSuggestionCacheHeader`). False takes it away, for a page that clears the history with its own control. | `CYLSearchView.showsSuggestionCacheHeader` |
| `CYLSearchView.showsSuggestionsForEmptyQuery` | Lists every suggestion while the query is empty (iOS `showsSuggestionsForEmptyQuery`). | `CYLSearchView.showsSuggestionsForEmptyQuery` |
| `CYLSearchView.showsSuggestionsLaunchView` | Makes the built-in launch view the launch view (iOS `showsSuggestionsLaunchView`): the history, else [suggestions], as folded tags while the query is empty. | `CYLSearchController.showsSuggestionsLaunchView` |
| `CYLSearchView.showsVoiceButton` | Shows the voice button in the search bar (iOS `searchBarView.showsVoiceButton`); see [onVoiceButtonTap]. | `CYLSearchView.searchBarView`, `CYLSearchBarView.showsVoiceButton` |
| `CYLSearchView.submitsOnSuggestionSelection` | Submits a suggestion as soon as it is tapped (iOS `submitsOnSuggestionSelection`). | `CYLSearchView.submitsOnSuggestionSelection` |
| `CYLSearchView.suggestionBackgroundColor` | The background of the suggestion rows (iOS `suggestionBackgroundColor`). | `CYLSearchView.suggestionBackgroundColor` |
| `CYLSearchView.suggestionCache` | A store of yours in place of the built-in one of [suggestionCachePolicy] (iOS `suggestionCache`). Keep one instance: a new one is read again. The page lists a copy of its queries, read again after each call the page makes; a change you m… | `CYLSearchMirroredSuggestionCache`, `CYLSearchMirroredSuggestionCache.init(onChange:String?:)`, `CYLSearchMirroredSuggestionCache.replace(_:)`, `CYLSearchView.suggestionCache` and 1 more |
| `CYLSearchView.suggestionCacheFooterTitle` | A text button under the cached queries that clears them (iOS `suggestionCacheFooterTitle`). | `CYLSearchView.suggestionCacheFooterTitle` |
| `CYLSearchView.suggestionCacheName` | Separates the caches of different search pages (iOS `suggestionCacheName`). | `CYLSearchView.suggestionCacheName` |
| `CYLSearchView.suggestionCachePolicy` | Where submitted queries are cached (iOS `suggestionCachePolicy`): an empty query lists them, newest first, under a header whose delete button clears them. A local database by default. | `CYLSearchView.suggestionCachePolicy` |
| `CYLSearchView.suggestionFilter` | Whether a suggestion matches the query (iOS `suggestionFilter`), in place of the native "contains" test. It runs in Dart over [suggestions] and the submitted queries as the query changes, so the list follows the text by one message. An e… | `CYLSearchView.suggestionFilter` |
| `CYLSearchView.suggestionImage` | An asset for the icon before each suggestion (iOS `suggestionImage`); "" shows none. | `CYLSearchView.suggestionImage` |
| `CYLSearchView.suggestionImageTintColor` | The tint of that icon (iOS `suggestionImageTintColor`). | `CYLSearchView.suggestionImageTintColor` |
| `CYLSearchView.suggestionLineBreakMode` | How a long suggestion is cut (iOS `suggestionLineBreakMode`). | `CYLSearchView.suggestionLineBreakMode` |
| `CYLSearchView.suggestionStyle` | How the suggestions are shown (iOS `suggestionStyle`): tags by default. | `CYLSearchView.suggestionStyle` |
| `CYLSearchView.suggestionTextColor` | The color of the suggestion text (iOS `suggestionTextColor`). | `CYLSearchView.suggestionTextColor` |
| `CYLSearchView.suggestions` | The suggestions to filter as the text changes (iOS `suggestions`). | `CYLSearchController.suggestions`, `CYLSearchView.suggestions` |
| `CYLSearchView.suggestionsFoldControlContent` | What that control shows (iOS `suggestionsFoldControl.content`). | `CYLSearchView.suggestionsFoldControl` |
| `CYLSearchView.suggestionsFoldControlPosition` | Where the tag suggestions' fold control is (iOS `suggestionsFoldControl.position`): a chevron as the last tag by default. | `CYLSearchView.suggestionsFoldControl` |
| `CYLSearchView.suggestionsFoldedRowCount` | The rows of tag suggestions shown while folded (iOS `suggestionsFoldedRowCount`); 0 shows every row. | `CYLSearchView.suggestionsFoldedRowCount` |
| `CYLSearchView.suggestionsSectionTitle` | The title of the suggestions section of that launch view (Android `suggestionsSectionTitle`). Null (the default) is the localized "Popular searches". Android and iOS. | `CYLSearchView.suggestionsSectionTitle` |
| `CYLSearchView.supportsSwipeToDismissSearch` | Lets a swipe from the left edge drag the page sideways and end the search when it passes a quarter of the width (iOS `supportsSwipeToDismissSearch`, the native gesture); a shorter swipe springs back. False by default. | `CYLSearchController.supportsSwipeToDismissSearch`, `CYLSearchView.supportsSwipeToDismissSearch` |
| `CYLSearchView.urlFieldInput` | The URL field preset on the page's bar (Android `searchBarView.applyURLFieldInput()`): the URL keyboard, no capitalization, no correction, Go as the return key, the whole text selected on focus, Cancel shown while editing and [isURLField… | `CYLSearchView.searchBarView`, `CYLSearchBarView.applyURLFieldInput()` |
| `CYLSearchViewWidgetController` | Drives a [CYLSearchView] from code (iOS and Android `CYLSearchView` methods): the refresh of its results and their reload. Pass it as [CYLSearchView.controller]; one controller serves one search view at a time. | `CYLSearchView` (iOS calls the view itself) |
| `CYLSearchViewWidgetController.addQuery` | Adds [query] at the front of that cache, as a submit does (iOS `historyStore.addQuery(_:)`). Android only so far. | `CYLSearchSuggestionCache.addQuery` |
| `CYLSearchViewWidgetController.beginRefreshing` | Starts the refresh of the results, as a pull would; the native view then calls [CYLSearchView.onRefresh] (iOS and Android `beginRefreshing()`). | `CYLSearchView.beginRefreshing()` |
| `CYLSearchViewWidgetController.clearHistory` | Clears that cache (iOS `historyStore.removeAllQueries()`); [CYLSearchView.onHistoryChanged] reports the empty list. | `CYLSearchController.historyStore`, `CYLSearchView.clearSuggestionCache()` |
| `CYLSearchViewWidgetController.dismissSuggestions` | Hides the suggestions (iOS `dismissSuggestions()`). | `CYLSearchView.dismissSuggestions()` |
| `CYLSearchViewWidgetController.endRefreshing` | Stops the refresh of the results (iOS and Android `endRefreshing()`). Call it on every completion path of [CYLSearchView.onRefresh]. | `CYLSearchView.endRefreshing()` |
| `CYLSearchViewWidgetController.filteredSuggestions` | The suggestions that match the current query, in their original order (iOS `filteredSuggestions`). | `CYLSearchView.filteredSuggestions`, `CYLSearchViewSettings.state()` |
| `CYLSearchViewWidgetController.hideEmptyView` | Removes the placeholder of [showEmptyView] (iOS `hideEmptyView()`). | `CYLSearchController.hideEmptyView()` |
| `CYLSearchViewWidgetController.history` | The submitted queries kept in the search page's cache, newest first (iOS `historyStore.cachedQueries()`); empty with [CYLSearchSuggestionCachePolicy.none]. | `CYLSearchController.historyStore`, `CYLSearchViewSettings.state()` |
| `CYLSearchViewWidgetController.isActive` | Whether the search is active, that is open (iOS `isActive`, Android `isActive`): true from the moment the page opens until a Cancel, the back arrow or [setActive] closes it. Listen to this controller to follow it. | `CYLSearchController.isActive`, `CYLSearchController.searchOpen`, `CYLSearchView.searchOpen`, `CYLSearchView.isActive` and 1 more |
| `CYLSearchViewWidgetController.isEmptyViewShowing` | Whether the placeholder of [showEmptyView] is on screen (iOS `isEmptyViewShowing`). | `CYLSearchController.isEmptyViewShowing`, `CYLSearchViewSettings.state()` |
| `CYLSearchViewWidgetController.isRefreshing` | Whether the results refresh (iOS and Android `isRefreshing`); false before the native view exists. | `CYLSearchView.isRefreshing`, `CYLSearchViewSettings.state()` |
| `CYLSearchViewWidgetController.listsContent` | Whether anything is listed under the bar: results, suggestions or a placeholder (iOS and Android `listsContent`); false while the page is only the search bar. True where the native view does not answer. | `CYLSearchView.listsContent`, `CYLSearchViewSettings.state()` |
| `CYLSearchViewWidgetController.reloadResults` | Queries the results again for the current query and reloads their list (iOS and Android `reloadResults()`). A new [CYLSearchView.results] list reloads them already. | `CYLSearchView.reloadResults()` |
| `CYLSearchViewWidgetController.removeQuery` | Removes [query] from that cache (iOS `historyStore.removeQuery(_:)`). Android only so far. | `CYLSearchSuggestionCache.removeQuery` |
| `CYLSearchViewWidgetController.searchBarMaxY` | The bottom edge of the search field in the native view, in logical pixels (iOS `searchBarMaxY`); 0 before the view exists. | `CYLSearchController.searchBarMaxY`, `CYLSearchViewSettings.state()` |
| `CYLSearchViewWidgetController.setActive` | Opens or closes the search from code (iOS `setActive(_:animated:)`, Android `setActive`). Closing ends with [CYLSearchView.onClose] (pop the route there); opening again shows the page as it was. | `CYLSearchController.setActive(_:animated:)`, `CYLSearchController.showSearch(animated:)`, `CYLSearchController.closeSearch(animated:)`, `CYLSearchView.setActive(_:animated:)` and 6 more |
| `CYLSearchViewWidgetController.setQuery` | Sets the query and, with [submit], submits it (iOS `setQuery(_:submit:)`, Android `setQuery`): the results follow through [CYLSearchView.onTextChanged], and a submit goes into the history and [CYLSearchView.onSubmitted]. A tapped recent… | `CYLSearchView.setQuery(_:submit:)` |
| `CYLSearchViewWidgetController.showEmptyView` | Shows CYLTableViewPlaceHolder's placeholder under the bar, over the results (iOS `showEmptyView`): the one of [scenario], else one with [text], [detailText] and a button titled [buttonTitle] that calls [buttonAction]. Nothing happens whi… | `CYLSearchController.showEmptyView(text:detailText:buttonTitle:buttonAction:)`, `CYLSearchController.showEmptyView(scenario:)` |
| `CYLSearchViewWidgetController.showSuggestions` | Lists the suggestions that match the current query (iOS `showSuggestions()`). | `CYLSearchView.showSuggestions()` |
| `CYLTagFoldControlContent` | What a tag list's fold control shows (CollectionViewClassifyMenu's `CYLMenuFoldControlContent`). | `CYLMenuFoldControlContent` (CollectionViewClassifyMenu) |
| `CYLTagFoldControlContent.icon` | An icon (the default). | `CYLMenuFoldControlContent.icon` (CollectionViewClassifyMenu) |
| `CYLTagFoldControlContent.iconAndTitle` | An icon and a title. | `CYLMenuFoldControlContent.iconAndTitle` (CollectionViewClassifyMenu) |
| `CYLTagFoldControlContent.title` | A title. | `CYLMenuFoldControlContent.title` (CollectionViewClassifyMenu) |
| `CYLTagFoldControlPosition` | Where a tag list's fold control is (CollectionViewClassifyMenu's `CYLMenuFoldControlPosition`). | `CYLMenuFoldControlPosition` (CollectionViewClassifyMenu) |
| `CYLTagFoldControlPosition.bottom` | Under the tags. | `CYLMenuFoldControlPosition.footer` (CollectionViewClassifyMenu) |
| `CYLTagFoldControlPosition.inline` | A chevron as the last tag (the default). | `CYLMenuFoldControlPosition.tail` (CollectionViewClassifyMenu) |
| `CYLTagFoldControlPosition.none` | No control: every tag shows. | `CYLMenuFoldControlPosition.none` (CollectionViewClassifyMenu) |
| `CYLTagFoldControlPosition.topLeading` | At the top leading corner. | `CYLMenuFoldControlPosition.headerLeading` (CollectionViewClassifyMenu) |
| `CYLTagFoldControlPosition.topTrailing` | At the top trailing corner. | `CYLMenuFoldControlPosition.headerTrailing` (CollectionViewClassifyMenu) |
| `CYLTagListView` | CollectionViewClassifyMenu's tag list (iOS and Android `CYLTagListView`, the view of `CYLSearchView`'s tag style) as a widget: the tags wrap like words. It takes the height its tags need at its width, so put it in a scrolling or unbounde… | `CYLSearchTagListStyle`, `CYLSearchTagListStyle.tagContentHorizontalInset`, `CYLSearchTagListStyle.applyDefaults(to:)`, `CYLSearchTagListStyle.applyDefaultStyle(to:)` |
| `CYLTagListView.backgroundStyle` | The background of every tag: 'liquidGlass' is the Liquid Glass material (flat where the system draws none), '' or 'flat' (default) the tag's own colors. The one parameter that turns a list into Liquid Glass tags (CollectionViewClassifyMe… | `CYLSearchTagListStyle.tagBackgroundStyle`, `CYLSearchTagListStyle.backgroundStyle(named:)`, `CYLSearchTagListStyle.applyBackgroundStyle(named:to:)` |
| `CYLTagListView.columns` | More than 0 shows the tags as a grid of that many plain titles per row (CollectionViewClassifyMenu's `gridStyle(itemsPerRow:)`, the iOS example's discover topics); 0 (default) is the flowing capsule tags. | `CYLSearchTagListStyle.applyGrid(columns:to:)` |
| `CYLTagListView.editing` | Editing mode (iOS `setEditing(_:animated:)`): a cross on each tag ([onTagDeleted]) and dragging ([onTagMoved]). | `CYLTagListView.setEditing(_:animated:)` (CollectionViewClassifyMenu), `CYLTagListView.isEditing` (CollectionViewClassifyMenu) |
| `CYLTagListView.foldControlContent` | What the fold control shows (`foldControl.content`). | `CYLMenuFoldControl.content` (CollectionViewClassifyMenu) |
| `CYLTagListView.foldControlPosition` | Where the fold control is (`foldControl.position`): a chevron as the last tag by default. | `CYLMenuFoldControl.position` (CollectionViewClassifyMenu) |
| `CYLTagListView.foldedRowCount` | The rows shown while folded (`defaultVisibleRows`); 0 shows every row. | `CYLTagListView.defaultVisibleRows` (CollectionViewClassifyMenu) |
| `CYLTagListView.new` | Creates the tag list. | `CYLTagListView` (CollectionViewClassifyMenu) |
| `CYLTagListView.onClearButtonTapped` | The header's clear button was tapped. | `CYLTagListView.clearButtonHandler` (CollectionViewClassifyMenu) |
| `CYLTagListView.onDraggingChanged` | A drag of a tag or a smear selection started (true) or ended or was cancelled (false), the counterpart of the mini program's `reorderingchange` and `smearingchange`. The list already keeps an ancestor scroll view from scrolling with the… | `CYLMenuDelegate.menu(_:didChangeReordering:)` (CollectionViewClassifyMenu), `CYLMenuDelegate.menu(_:didChangeSmearing:)` (CollectionViewClassifyMenu) |
| `CYLTagListView.onRefreshButtonTapped` | The refresh icon of the header was tapped ([showsRefreshButton]). | `CYLMenuDelegate.menu(_:didTapMoreButtonInSection:)` (CollectionViewClassifyMenu) |
| `CYLTagListView.onRenameRequested` | The edit icon or the title of a tag was tapped while [editing] with [supportsRenaming]. | `CYLTagListView.renameRequestHandler` (CollectionViewClassifyMenu) |
| `CYLTagListView.onTagDeleted` | A tag's cross was tapped; the list already dropped it: update [tags] and [tagIds]. | `CYLTagListView.tagDeleteHandler` (CollectionViewClassifyMenu) |
| `CYLTagListView.onTagMoved` | A tag was dragged from one index to another; the list already moved it. | `CYLTagListView.tagMoveHandler` (CollectionViewClassifyMenu) |
| `CYLTagListView.onTagSelected` | A tag was tapped (`tagClickHandler`), with its index and title. | `CYLTagListView.tagClickHandler` (CollectionViewClassifyMenu) |
| `CYLTagListView.onTagToggled` | A tag was tapped, with its index, id and whether it is now selected ([CYLTagSelectionMode.multiple]). | `CYLMenuDelegate.menu(_:didSelectItemAt:)` (CollectionViewClassifyMenu), `CYLMenuDelegate.menu(_:didDeselectItemAt:)` (CollectionViewClassifyMenu) |
| `CYLTagListView.sectionTitle` | The section's header title; with [showsClearButton] or a title, the header shows. | `CYLMenuDataSource.menuTitle` (CollectionViewClassifyMenu) |
| `CYLTagListView.selectedIds` | The ids of the selected tags ([CYLTagSelectionMode.multiple]). | `CYLTagListView.selectedIndexPaths` (CollectionViewClassifyMenu), `CYLMenuDataSource.menuIdentifierForItem` (CollectionViewClassifyMenu) (the identifiers of the items at those index paths) |
| `CYLTagListView.selectionMode` | Whether taps select tags (`selectionMode`). | `CYLTagListView.selectionMode` (CollectionViewClassifyMenu) |
| `CYLTagListView.showsClearButton` | A trash button in the header (iOS `menuShowsClearButton(forSection:)`): [onClearButtonTapped]. | `CYLMenuDataSource.menuShowsClearButton` (CollectionViewClassifyMenu) |
| `CYLTagListView.showsRefreshButton` | A refresh icon (the SF Symbol "arrow.clockwise", a localized VoiceOver label) at the trailing end of the header, in place of the three dots of the More button: [onRefreshButtonTapped]. One header action: it wins over [showsClearButton]. | `CYLSearchTagListHeader`, `CYLSearchTagListHeader.refreshAccessibilityLabel`, `CYLSearchTagListHeader.applyRefreshIcon(to:)` |
| `CYLTagListView.supportsRenaming` | While [editing], an edit icon before each cross; it and a title tap call [onRenameRequested] (rename by id and send the new [tags]). | `CYLMenuDataSource.menuRenameItem` (CollectionViewClassifyMenu), `CYLTagListView.renamesOnTitleTapWhileEditing` (CollectionViewClassifyMenu) (renaming is offered when the data source implements it) |
| `CYLTagListView.tagCornerRadius` | The corner radius of every tag of this list (iOS `CYLSearchTagListStyle.tagCornerRadius`, there for every list): null is the core's value, a capsule; 0 is square corners. Not used with [columns]. Android only so far. | `CYLSearchTagListStyle.tagCornerRadius` |
| `CYLTagListView.tagIds` | The tags' ids, one per title (iOS `menuIdentifierForItem(at:)`): kept by renaming and reordering, and reported by the callbacks. Empty: the titles are the ids. | `CYLMenuDataSource.menuIdentifierForItem` (CollectionViewClassifyMenu) |
| `CYLTagListView.tagImageLabels` | The accessibility label of each tag's image, localized, parallel to [tagImages] ('' for none): VoiceOver and TalkBack read it as the tag's value (for the hot icon, "Hot"). | `CYLMenuDataSource.menuImageForItem` (CollectionViewClassifyMenu) (the image's `accessibilityLabel`, which the tag reads) |
| `CYLTagListView.tagImages` | An image after each tag's title, one Flutter asset key per tag ('' for none), shown at its own size: the discover topics' hot icon. The 2.0x and 3.0x variants beside the asset are used as Flutter does. | `CYLMenuDataSource.menuImageForItem` (CollectionViewClassifyMenu), `CYLMenuStyle.imagePlacement` (CollectionViewClassifyMenu), `CYLMenuDataSource.menuKeepsImageSizeForItem` (CollectionViewClassifyMenu) (trailing, at the image's own size) |
| `CYLTagListView.tagSubtitles` | The subtitle of each tag, parallel to [tags] ('' none). A long press on a tag with one shows it in a small callout with an arrow (CollectionViewClassifyMenu's `longPressAction` callout, `menuSubtitleForItem`); a tap is unchanged. | `CYLMenuDataSource.menuSubtitleForItem` (CollectionViewClassifyMenu) |
| `CYLTagListView.tags` | The titles of the tags (`setTagsWithTitles`). | `CYLTagListView.setTags(withTitles:colors:)` (CollectionViewClassifyMenu) |
| `CYLTagListView.titleMaxLines` | The most lines a tag's title may wrap onto: [cylTagTitleSingleLine] (default, one line, truncated), [cylTagTitleUnlimited], or a count (ClassifyMenu's `titleMaxLines`). | `CYLMenuStyle.titleMaxLines` (CollectionViewClassifyMenu) |
| `CYLTagSelectionMode` | Whether taps on a tag list select tags (CollectionViewClassifyMenu's `CYLMenuSelectionMode`). | `CYLMenuSelectionMode` (CollectionViewClassifyMenu) |
| `CYLTagSelectionMode.multiple` | Taps select and deselect tags. | `CYLMenuSelectionMode.multiple` (CollectionViewClassifyMenu) |
| `CYLTagSelectionMode.none` | Taps report the tag and select nothing (the default). | `CYLMenuSelectionMode.none` (CollectionViewClassifyMenu) |
| `CYLTextAutocorrectionType` | Autocorrection in the field (iOS `UITextAutocorrectionType`, Android `CYLTextAutocorrectionType`). | `CYLSearchBarView.autocorrectionType` (`UITextAutocorrectionType`) |
| `CYLTextAutocorrectionType.no` | Off. | `CYLSearchBarView.autocorrectionType` (`UITextAutocorrectionType.no`) |
| `CYLTextAutocorrectionType.systemDefault` | The default of the keyboard. | `CYLSearchBarView.autocorrectionType` (`UITextAutocorrectionType.default`) |
| `CYLTextAutocorrectionType.yes` | On. | `CYLSearchBarView.autocorrectionType` (`UITextAutocorrectionType.yes`) |
| `cylTagTitleSingleLine` | [CYLTagListView.titleMaxLines]: one line, the default; a title too wide for its tag is truncated. | `CYLTagTitleMaxLines.single` (CollectionViewClassifyMenu) |
| `cylTagTitleUnlimited` | [CYLTagListView.titleMaxLines]: no limit, a title wraps onto as many lines as it needs. | `CYLTagTitleMaxLines.unlimited` (CollectionViewClassifyMenu) (the packages write 0, iOS `Int.max`) |
