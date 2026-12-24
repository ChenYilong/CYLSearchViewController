# React Native reverse API alignment

Every public name of [`react-native-cylsearch`](../CrossPlatform/react-native-cylsearch) next to its iOS counterpart: the iOS core
(`Sources/CYLSearchBar`) declarations whose row of [react-native-api-alignment.md](react-native-api-alignment.md) names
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

Rows: 482; counterpart 450, N/A 32, TODO 0; score 100/100 (counterpart or N/A / rows).

| React Native public API | Doc comment | iOS core |
| :--- | :--- | :--- |
| `CYLEdgeInsets` | Margins in points (iOS) or dp (Android): `UIEdgeInsets` order. | `CYLSearchBarView.textFieldMarginsProvider`, `CYLSearchBarView.cancelButtonMarginsProvider` (a `UIEdgeInsets`) |
| `CYLEdgeInsets.bottom` | — | `CYLSearchBarView.textFieldMarginsProvider`, `CYLSearchBarView.cancelButtonMarginsProvider` (a `UIEdgeInsets`) |
| `CYLEdgeInsets.left` | — | `CYLSearchBarView.textFieldMarginsProvider`, `CYLSearchBarView.cancelButtonMarginsProvider` (a `UIEdgeInsets`) |
| `CYLEdgeInsets.right` | — | `CYLSearchBarView.textFieldMarginsProvider`, `CYLSearchBarView.cancelButtonMarginsProvider` (a `UIEdgeInsets`) |
| `CYLEdgeInsets.top` | — | `CYLSearchBarView.textFieldMarginsProvider`, `CYLSearchBarView.cancelButtonMarginsProvider` (a `UIEdgeInsets`) |
| `CYLFont` | The font of Cancel's title (`cancelButtonFont`): a size in points / sp and a weight. | `CYLSearchBarView.cancelButtonFont` (a `UIFont`) |
| `CYLFont.size` | — | `CYLSearchBarView.cancelButtonFont` (a `UIFont`) |
| `CYLFont.weight` | — | `CYLSearchBarView.cancelButtonFont` (a `UIFont`) |
| `CYLPlaceholderView` | CYLTableViewPlaceHolder's placeholder (`CYLPlaceholderView`): the image of `placeholderStyle` ("empty", "noResults", "personOff", …) above `text`, at its content size (give it a height or let flex size it). | `CYLPlaceholderView` (CYLTableViewPlaceHolder) |
| `CYLPlaceholderView.colorScheme` | "light" or "dark". | N/A: carries React Native's color scheme to the native view; an iOS view follows its trait collection |
| `CYLPlaceholderView.placeholderStyle` | CYLTableViewPlaceHolder's `CYLPlaceholderStyle`, by name: "empty", "noResults", "personOff", … (the image). | `CYLPlaceholderStyle` (CYLTableViewPlaceHolder) (the first argument of `init(style:text:)`) |
| `CYLPlaceholderView.text` | The text under the image. | `CYLPlaceholderView.textLabel` (CYLTableViewPlaceHolder) (or `init(style:text:)`) |
| `CYLSearchBarAccessory` | A view beside the field (`leadingAccessoryView` / `trailingAccessoryView`): a rounded square with a stroke, drawn by the core's wrapper (QDSearchBarViewController's 30 x 30 accessory). | `CYLSearchBarView.leadingView`, `CYLSearchBarView.trailingAccessoryViews` (iOS takes any `UIView`: its kind, tint, size and accessibility label are your view's) |
| `CYLSearchBarAccessory.color` | "#RRGGBB" or "#AARRGGBB". | `CYLSearchBarView.leadingView`, `CYLSearchBarView.trailingAccessoryViews` (iOS takes any `UIView`: its kind, tint, size and accessibility label are your view's) |
| `CYLSearchBarAccessory.kind` | — | `CYLSearchBarView.leadingView`, `CYLSearchBarView.trailingAccessoryViews` (iOS takes any `UIView`: its kind, tint, size and accessibility label are your view's) |
| `CYLSearchBarAccessory.label` | The screen reader label. | `CYLSearchBarView.leadingView`, `CYLSearchBarView.trailingAccessoryViews` (iOS takes any `UIView`: its kind, tint, size and accessibility label are your view's) |
| `CYLSearchBarAccessory.size` | Width and height; 30 by default. | `CYLSearchBarView.leadingView`, `CYLSearchBarView.trailingAccessoryViews` (iOS takes any `UIView`: its kind, tint, size and accessibility label are your view's) |
| `CYLSearchBarAppearance` | `CYLSearchBarAppearance`: the values that are set replace the default style's (colors "#RRGGBB" or "#AARRGGBB"). | `CYLSearchBarAppearance` |
| `CYLSearchBarAppearance.barBackgroundColor` | The color behind the whole bar (iOS `barBackgroundColor`). | `CYLSearchBarAppearance.barBackgroundColor` |
| `CYLSearchBarAppearance.barBackgroundImage` | The background of the whole bar (iOS `barBackgroundImage`); it wins over the color and the border. | `CYLSearchBarAppearance.barBackgroundImage` |
| `CYLSearchBarAppearance.barBorderColor` | The color of the line under the bar (iOS `barBorderColor`). | `CYLSearchBarAppearance.barBorderColor` |
| `CYLSearchBarAppearance.cancelTitle` | — | `CYLSearchBarAppearance.cancelTitle`, `CYLSearchBarView.cancelButtonTitle` |
| `CYLSearchBarAppearance.clearIconImage` | The clear button (iOS `clearIconImage`). | `CYLSearchBarAppearance.clearIconImage` |
| `CYLSearchBarAppearance.fieldBackgroundColor` | — | `CYLSearchBarAppearance.textFieldBackgroundColor`, `CYLSearchBarView.fieldBackgroundColor` |
| `CYLSearchBarAppearance.fieldBorderColor` | The border of the field (iOS `textFieldBorderColor`). "#RRGGBB" or "#AARRGGBB", as the other colors. | `CYLSearchBarAppearance.textFieldBorderColor` |
| `CYLSearchBarAppearance.fieldCornerRadius` | Negative makes a capsule. | `CYLSearchBarAppearance.textFieldCornerRadius`, `CYLSearchBarView.fieldCornerRadius` |
| `CYLSearchBarAppearance.font` | The font of the text and of the placeholder (iOS `font`). The members from here on are Android only so far. | `CYLSearchBarAppearance.font` |
| `CYLSearchBarAppearance.fontSize` | — | `CYLSearchBarView.font` |
| `CYLSearchBarAppearance.hidesBarBackground` | False draws the window background behind a bar that has no background of its own (iOS `hidesBarBackground`). | `CYLSearchBarAppearance.hidesBarBackground` |
| `CYLSearchBarAppearance.placeholderColor` | — | `CYLSearchBarAppearance.placeholderColor` |
| `CYLSearchBarAppearance.searchIconImage` | The magnifier: a URL, a file URI or a resource name (iOS `searchIconImage`), as the next three images. | `CYLSearchBarAppearance.searchIconImage` |
| `CYLSearchBarAppearance.textColor` | — | `CYLSearchBarAppearance.textColor` |
| `CYLSearchBarAppearance.textFieldBackgroundImage` | The background of the field (iOS `textFieldBackgroundImage`); it wins over `fieldBackgroundColor`. | `CYLSearchBarAppearance.textFieldBackgroundImage` |
| `CYLSearchBarAppearance.tintColor` | — | `CYLSearchBarAppearance.tintColor`, `CYLSearchBarView.tintColor` |
| `CYLSearchBarExpansionAnimation` | How the field of an iconified bar opens and closes (`CYLSearchBarExpansionAnimation`). | `CYLSearchBarExpansionAnimation` |
| `CYLSearchBarExpansionAnimation.circularReveal` | — | `CYLSearchBarExpansionAnimation.circularReveal` |
| `CYLSearchBarExpansionAnimation.fade` | — | `CYLSearchBarExpansionAnimation.fade` |
| `CYLSearchBarIconPosition` | Where the button of an iconified bar sits (`CYLSearchBarIconPosition`). | `CYLSearchBarIconPosition` |
| `CYLSearchBarIconPosition.center` | — | `CYLSearchBarIconPosition.center` |
| `CYLSearchBarIconPosition.leading` | — | `CYLSearchBarIconPosition.leading` |
| `CYLSearchBarIconPosition.trailing` | — | `CYLSearchBarIconPosition.trailing` |
| `CYLSearchBarItem` | One element after the text of a search bar (iOS and Android `CYLSearchBarItem`, like the FlatDesign tab bar's items). The field stays; the bar only appends items. | `CYLSearchBarItem`, `CYLSearchBarItem.init(style:title:image:)`, `CYLSearchBarItem.init(title:image:)`, `CYLSearchBarItem.item(dictionary:)` |
| `CYLSearchBarItem.accessibilityIdentifier` | A test identifier of the item view. | `CYLSearchBarItem.itemAccessibilityIdentifier` |
| `CYLSearchBarItem.animatedImage` | An animated icon drawn instead of `image` (iOS `animatedImage`). | `CYLSearchBarItem.animatedImage` |
| `CYLSearchBarItem.animationLoops` | Whether `animationURL` plays again after each pass; false plays once on each tap. | `CYLSearchBarItem.animationLoops` |
| `CYLSearchBarItem.animationSpeed` | The playback speed of `animationURL`; 1 is the file's own. | `CYLSearchBarItem.animationSpeed` |
| `CYLSearchBarItem.animationURL` | The animated file of the item: Lottie `.json`, `.pag`, `.riv`, `.svga` or `.gif`, with `#` options. | `CYLSearchBarItem.animationURL` |
| `CYLSearchBarItem.backgroundColor` | The background of the item (iOS `backgroundColor`). "#RRGGBB" or "#AARRGGBB". | `CYLSearchBarItem.backgroundColor` |
| `CYLSearchBarItem.badgeColor` | The badge background (iOS `badgeColor`). "#RRGGBB" or "#AARRGGBB". | `CYLSearchBarItem.badgeColor` |
| `CYLSearchBarItem.badgeContentInsets` | The space around the badge text (iOS `badgeContentInsets`). | `CYLSearchBarItem.badgeContentInsets` |
| `CYLSearchBarItem.badgePositionAdjustment` | Moves the badge from its corner (iOS `badgePositionAdjustment`). | `CYLSearchBarItem.badgePositionAdjustment` |
| `CYLSearchBarItem.badgeSize` | The smallest badge size (iOS `badgeSize`). | `CYLSearchBarItem.badgeSize` |
| `CYLSearchBarItem.badgeTextAttributes` | The badge text attributes per state (iOS `setBadgeTextAttributes(_:for:)` and `badgeTextAttributes(for:)`). | `CYLSearchBarItem.setBadgeTextAttributes(_:for:)`, `CYLSearchBarItem.badgeTextAttributes(for:)` |
| `CYLSearchBarItem.badgeValue` | The badge text; "" draws a dot. | `CYLSearchBarItem.badgeValue` |
| `CYLSearchBarItem.borderColor` | The color of the outline of the item (iOS `borderColor`). "#RRGGBB" or "#AARRGGBB". | `CYLSearchBarItem.borderColor` |
| `CYLSearchBarItem.borderWidth` | The width of the outline (iOS `borderWidth`). | `CYLSearchBarItem.borderWidth` |
| `CYLSearchBarItem.contentInsets` | The space around the icon and title (iOS `contentInsets`). | `CYLSearchBarItem.contentInsets` |
| `CYLSearchBarItem.cornerRadius` | The corner radius; null follows the item (iOS `cornerRadius` and `automaticCornerRadius`). | `CYLSearchBarItem.automaticCornerRadius`, `CYLSearchBarItem.cornerRadius` |
| `CYLSearchBarItem.image` | `camera`, `mic`, `search` or `back` (drawn by the core), else an app image (iOS asset or SF Symbol, Android drawable). | `CYLSearchBarItem.image`, `CYLSearchBarItem.init(title:image:selectedImage:)` |
| `CYLSearchBarItem.imagePositionAdjustment` | Moves the icon without resizing the item (iOS `imagePositionAdjustment`). | `CYLSearchBarItem.imagePositionAdjustment` |
| `CYLSearchBarItem.imageSize` | The icon size (iOS `imageSize`). | `CYLSearchBarItem.imageSize` |
| `CYLSearchBarItem.isEnabled` | False dims the item and ignores taps. | `CYLSearchBarItem.isEnabled` |
| `CYLSearchBarItem.isSelectable` | Each tap toggles the selected state on the native side. | `CYLSearchBarItem.isSelectable` |
| `CYLSearchBarItem.isSelected` | The selected state. | `CYLSearchBarItem.isSelected` |
| `CYLSearchBarItem.itemAccessibilityLabel` | What a screen reader reads; null reads `title` (iOS `itemAccessibilityLabel`). | `CYLSearchBarItem.itemAccessibilityLabel` |
| `CYLSearchBarItem.itemHeight` | The height of the item (iOS `itemHeight`). | `CYLSearchBarItem.itemHeight` |
| `CYLSearchBarItem.onPress` | Called on each tap with the selected state after the tap. | `CYLSearchBarItem.handler` |
| `CYLSearchBarItem.selectedBackgroundColor` | The background while selected (iOS `selectedBackgroundColor`). "#RRGGBB" or "#AARRGGBB". | `CYLSearchBarItem.selectedBackgroundColor` |
| `CYLSearchBarItem.selectedImage` | The icon while the item is selected, named as `image` is (iOS `selectedImage`). | `CYLSearchBarItem.selectedImage`, `CYLSearchBarItem.init(title:image:selectedImage:)` |
| `CYLSearchBarItem.style` | "icon" (36-point touch area), "divider" (skipped by screen readers) or "text" (a "Search" button). | `CYLSearchBarItemStyle`, `CYLSearchBarItemStyle.icon`, `CYLSearchBarItemStyle.divider`, `CYLSearchBarItemStyle.text` and 4 more |
| `CYLSearchBarItem.tintColor` | The icon and title color (iOS `tintColor`). "#RRGGBB" or "#AARRGGBB". | `CYLSearchBarItem.tintColor` |
| `CYLSearchBarItem.title` | The text of a text item, and the screen reader label of an icon item. | `CYLSearchBarItem.title`, `CYLSearchBarItem.init(title:image:selectedImage:)` |
| `CYLSearchBarItem.titlePositionAdjustment` | Moves the title without resizing the item (iOS `titlePositionAdjustment`). | `CYLSearchBarItem.titlePositionAdjustment` |
| `CYLSearchBarItem.titleTextAttributes` | The title attributes per state (iOS `setTitleTextAttributes(_:for:)` and `titleTextAttributes(for:)`). | `CYLSearchBarItem.setTitleTextAttributes(_:for:)`, `CYLSearchBarItem.titleTextAttributes(for:)` |
| `CYLSearchBarMode` | One field (`single`, the default) or several searches side by side (`multiple`): iOS and Android `CYLSearchBarMode`. | `CYLSearchBarMode` |
| `CYLSearchBarMode.multiple` | — | `CYLSearchBarMode.multiple` |
| `CYLSearchBarMode.single` | — | `CYLSearchBarMode.single` |
| `CYLSearchBarNavigationIcon` | The built-in navigation button before the field (`CYLSearchBarNavigationIcon`). | `CYLSearchBarNavigationIcon` |
| `CYLSearchBarNavigationIcon.arrow` | — | `CYLSearchBarNavigationIcon.arrow` |
| `CYLSearchBarNavigationIcon.none` | — | `CYLSearchBarNavigationIcon.none` |
| `CYLSearchBarNavigationIcon.search` | — | `CYLSearchBarNavigationIcon.search` |
| `CYLSearchBarPreset` | One of the looks of a search bar the core ships (`CYLSearchBarPreset`). | `CYLSearchBarPreset` |
| `CYLSearchBarPreset.centeredCapsule` | — | `CYLSearchBarPreset.centeredCapsule` |
| `CYLSearchBarPreset.navigationField` | — | `CYLSearchBarPreset.navigationField` |
| `CYLSearchBarPreset.outlined` | — | `CYLSearchBarPreset.outlined` |
| `CYLSearchBarPreset.pill` | — | `CYLSearchBarPreset.pill` |
| `CYLSearchBarPreset.rounded` | — | `CYLSearchBarPreset.rounded` |
| `CYLSearchBarState` | What a search bar shows now, as its native view reports it to `getState()`. | `CYLSearchBarView` (iOS reads the properties of the view) |
| `CYLSearchBarState.backButtonProgress` | 1 while that button is in, 0 while it is out (iOS `backButtonProgress`). | `CYLSearchBarView.backButtonProgress` |
| `CYLSearchBarState.isBackButtonShown` | Whether the back button before the field is shown (iOS `isBackButtonShown`). | `CYLSearchBarView.isBackButtonShown` |
| `CYLSearchBarState.isEditingNewSearch` | "multiple" mode: whether a new search is being typed (iOS `isEditingNewSearch`). | `CYLSearchBarView.isEditingNewSearch` |
| `CYLSearchBarState.isEmbeddedInNavigationBar` | Whether the native bar is the title of a native navigation bar (iOS `isEmbeddedInNavigationBar`). | `CYLSearchBarView.isEmbeddedInNavigationBar` |
| `CYLSearchBarState.selectedIndex` | The index in `items` of the first selected item, -1 when none is (iOS `selectedIndex`). | `CYLSearchBarView.selectedItem`, `CYLSearchBarView.selectedIndex` |
| `CYLSearchBarState.selectedSearchIndex` | "multiple" mode: the selected search, -1 when none is (iOS `selectedSearchIndex`). | `CYLSearchBarView.selectedSearchIndex` |
| `CYLSearchBarView` | The search bar of CYLSearchViewController (iOS and Android `CYLSearchBarView`): the field, then the appended `items`, or several searches side by side with `mode="multiple"` (`searches`, `onCompleteSearch`, `onRemoveSearch`, `onSelectSea… | `CYLSearchBarViewDelegate`, `CYLSearchBarView`, `CYLSearchBarView.init(frame:)` |
| `CYLSearchBarView.actionTitle` | — | `CYLSearchBarView.editingBar(placeholder:actionTitle:)` |
| `CYLSearchBarView.alwaysEnablesCancelButton` | Whether Cancel stays enabled while the field is not being edited (iOS `alwaysEnablesCancelButton`, QMUI `qmui_alwaysEnableCancelButton`); false disables it until the field has the focus. The core's default is true. | `CYLSearchBarView.alwaysEnablesCancelButton` |
| `CYLSearchBarView.animatesBackButton` | With `showsBackButton`: the bar starts whole and the back button slides in while the width shrinks (the continuation of the first-level bar that pushed this page; Android core `showBackButton(animated)`); a later change of `showsBackButt… | `CYLSearchBarView.showBackButton(animated:)` |
| `CYLSearchBarView.animatesChanges` | Cancel and the accessories change with an animation (`setShowsCancelButton(_:animated:)`); false changes at once. | `CYLSearchBarView.setShowsTrailingAccessoryViews(_:animated:)`, `CYLSearchBarView.setShowsTrailingAccessoryView(_:animated:)`, `CYLSearchBarView.setShowsLeadingView(_:animated:)`, `CYLSearchBarView.setShowsLeadingAccessoryView(_:animated:)` and 1 more |
| `CYLSearchBarView.animationDuration` | The length of the opening and closing animations (iOS `animationDuration`). In seconds. | `CYLSearchBarView.animationDuration` |
| `CYLSearchBarView.appearanceStyle` | `CYLSearchBarAppearance` values (`appearanceStyle`). | `CYLSearchBarView.appearanceStyle` |
| `CYLSearchBarView.autocapitalizationType` | Automatic capitalization (iOS `autocapitalizationType`). | `CYLSearchBarView.autocapitalizationType` |
| `CYLSearchBarView.autocorrectionType` | Autocorrection (iOS `autocorrectionType`). | `CYLSearchBarView.autocorrectionType` |
| `CYLSearchBarView.backForwardButtonStyle` | The look of both buttons (`backForwardButtonStyle`): "flat" (default, a solid circle) or "liquidGlass" (a translucent, lightly bordered circle). Can be switched at any time. | `CYLSearchBarBackForwardButtonStyle`, `CYLSearchBarBackForwardButtonStyle.flat`, `CYLSearchBarBackForwardButtonStyle.liquidGlass`, `CYLSearchBarView.backForwardButtonStyle` |
| `CYLSearchBarView.beginNewSearch` | "multiple" mode: starts a new search (`beginNewSearch()`). Android only so far: it does nothing on iOS. | `CYLSearchBarView.beginNewSearch()` |
| `CYLSearchBarView.bottomSearchBar` | — | `CYLSearchBarView.bottomSearchBar(placeholder:)` |
| `CYLSearchBarView.bottomSearchBarStyle` | The BottomSearchBar style (iOS `bottomSearchBar(placeholder:)`, docs/bottom-search-bar.md): a 44 pt capsule with a magnifier and a round close button while searching. Place it with `CYLSearchBarView.installAtBottom`. On iOS it needs the… | `CYLSearchBarView.bottomSearchBar(placeholder:)` |
| `CYLSearchBarView.canGoBack` | Whether the back button is enabled (a web view's `canGoBack`): a disabled button is dimmed and ignores taps. Default true. | `CYLSearchBarView.canGoBack` |
| `CYLSearchBarView.canGoForward` | Whether the forward button is enabled (a web view's `canGoForward`). Default true. | `CYLSearchBarView.canGoForward` |
| `CYLSearchBarView.cancelButtonEndsEditing` | Whether Cancel ends editing (iOS `cancelButtonEndsEditing`). | `CYLSearchBarView.cancelButtonEndsEditing` |
| `CYLSearchBarView.cancelButtonFont` | The font of Cancel's title (`cancelButtonFont`). | `CYLSearchBarView.cancelButtonFont` |
| `CYLSearchBarView.cancelButtonStyle` | The look of the Cancel button: its title (the default, "text") or a cross in a grey circle ("icon"). | `CYLSearchBarCancelButtonStyle`, `CYLSearchBarCancelButtonStyle.text`, `CYLSearchBarCancelButtonStyle.icon`, `CYLSearchBarView.cancelButtonStyle` |
| `CYLSearchBarView.cancelMargins` | Cancel's margins, [top, left, bottom, right], at rest and while searching (`cancelButtonMarginsProvider(bar, active)`); a negative left pulls Cancel toward the field. | `CYLSearchBarView.cancelButtonMarginsProvider` |
| `CYLSearchBarView.centersPlaceholder` | The placeholder and its magnifier sit in the middle of the field at rest and at the start while editing (`centersPlaceholder`). | `CYLSearchBarView.centersPlaceholder` |
| `CYLSearchBarView.clearImage` | An image (a URL, a file URI or a resource name) for the clear button (iOS `clearImage`). | `CYLSearchBarView.clearImage` |
| `CYLSearchBarView.clearsTextOnCancel` | Whether Cancel clears the text (iOS `clearsTextOnCancel`). | `CYLSearchBarView.clearsTextOnCancel` |
| `CYLSearchBarView.clearsTextOnEndEditing` | Whether ending editing clears the text (iOS `clearsTextOnEndEditing`). | `CYLSearchBarView.clearsTextOnEndEditing` |
| `CYLSearchBarView.colorScheme` | "light" or "dark". | N/A: carries React Native's color scheme to the native view; an iOS view follows its trait collection |
| `CYLSearchBarView.completeSearch` | "multiple" mode: completes the search being typed (`completeSearch()`). Android only so far: it does nothing on iOS. | `CYLSearchBarView.completeSearch()` |
| `CYLSearchBarView.contentInsets` | The space around the field (iOS `contentInsets`). | `CYLSearchBarView.contentInsets` |
| `CYLSearchBarView.cursorColor` | The color of the text cursor (iOS `cursorColor`; Android needs API 29). "#RRGGBB" or "#AARRGGBB". | `CYLSearchBarView.cursorColor` |
| `CYLSearchBarView.dismissesKeyboardOnOutsideTouch` | Whether a touch outside the bar hides the keyboard (iOS `dismissesKeyboardOnOutsideTouch`). | `CYLSearchBarView.dismissesKeyboardOnOutsideTouch` |
| `CYLSearchBarView.editingBar` | The editing bar (iOS `CYLSearchBarView.editingBar(placeholder:actionTitle:)`): no magnifier, `actionTitle` ("Add", "Done") as the trailing button, which submits the trimmed text as the return key does (`onEditingSubmit`). The host keeps… | `CYLSearchBarView.isEditingBar`, `CYLSearchBarView.editingBar(placeholder:actionTitle:)` |
| `CYLSearchBarView.embedsInNavigationBar` | The bar sits in a navigation bar the core creates (`CYLSearchNavigationBar`, 44 pt high, the field 36 pt) instead of being a plain view: the page always has its search bar in a navigation bar. Default true, as on iOS; pass false to keep… | `CYLSearchBarView.embedsInNavigationBar`, `CYLSearchNavigationBar`, `CYLSearchNavigationBar.init(frame:)`, `CYLSearchNavigationBar.holding(_:)` and 2 more |
| `CYLSearchBarView.expansionAnimation` | How the field opens and closes (iOS `expansionAnimation`). | `CYLSearchBarView.expansionAnimation` |
| `CYLSearchBarView.fieldBackgroundImage` | An image (a URL, a file URI or a resource name) drawn behind the content of the field (iOS `fieldBackgroundImage`). | `CYLSearchBarView.fieldBackgroundImage` |
| `CYLSearchBarView.fieldBorderColor` | The border color of the field (`fieldBorderColor`). "#RRGGBB" or "#AARRGGBB". Android only so far. | `CYLSearchBarView.fieldBorderColor` |
| `CYLSearchBarView.fieldBorderWidth` | The width of the field border (iOS `fieldBorderWidth`). | `CYLSearchBarView.fieldBorderWidth` |
| `CYLSearchBarView.fieldHeight` | The height of the field (iOS `fieldHeight`). | `CYLSearchBarView.fieldHeight` |
| `CYLSearchBarView.fieldMargins` | The field's margins in points / dp, [top, left, bottom, right], at rest and while searching (`textFieldMarginsProvider(bar, active)`); empty means none. | `CYLSearchBarView.textFieldMarginsProvider`, `CYLSearchBarView.textFieldMargins` |
| `CYLSearchBarView.fieldShadowOpacity` | The field's shadow, 0 to 1. | `CYLSearchBarView.fieldShadowOpacity` |
| `CYLSearchBarView.focusesOnAppear` | The field focuses itself (and the keyboard shows) every time the bar appears on screen, like a `viewDidAppear`: the first entry, a tab switch, a push and pop and the return from the background. Default false. Page-depth rule (owner, 2026… | `CYLSearchBarView.focusesOnAppear` |
| `CYLSearchBarView.getState` | What the bar shows now; null before the native view exists and on iOS, which does not answer yet. | N/A: React's way to the native view (a ref and an asked-for snapshot); iOS code holds the view |
| `CYLSearchBarView.goBack` | Does what a tap on the back arrow does: the arrow slides out, then `onBackButtonTap` (call it from the hardware back key). | `CYLSearchBarView.goBack()` |
| `CYLSearchBarView.hideBackButton` | Takes the back button before the field out (`hideBackButton(animated:)`). Android only so far: it does nothing on iOS. | `CYLSearchBarView.hideBackButton(animated:)`, `CYLSearchBarView.hideBackButton(animated:completion:)` |
| `CYLSearchBarView.hideKeyboard` | Ends editing and hides the keyboard (`hideKeyboard()`). Android only so far: it does nothing on iOS. | `CYLSearchBarView.hideKeyboard()`, `CYLSearchBarView.resignFirstResponder()` |
| `CYLSearchBarView.iconPosition` | Where the button of an iconified bar sits (iOS `iconPosition`). | `CYLSearchBarView.iconPosition` |
| `CYLSearchBarView.iconifiedByDefault` | Whether the field closes to its icon when editing ends with no text (iOS `iconifiedByDefault`). | `CYLSearchBarView.iconifiedByDefault` |
| `CYLSearchBarView.installAtBottom` | — | `CYLSearchBottomBarGeometry`, `CYLSearchBottomBarGeometry.bottomBarRestingGap`, `CYLSearchBottomBarGeometry.bottomBarSideInset`, `CYLSearchBottomBarGeometry.bottomBarCoveredHeight` and 2 more |
| `CYLSearchBarView.isEditable` | Whether a tap may start editing; false uses the bar as a button, reported by `onTapWhileNotEditable` (a fixed answer to `searchBarViewShouldBeginEditing(_:)`). Default true. | `CYLSearchBarViewDelegate.-searchBarViewShouldBeginEditing:` |
| `CYLSearchBarView.isIconified` | Shows only a search button instead of the field (iOS `isIconified`). The native view follows a new value; the user opens and closes the field in between, reported by `onIconifiedChange`. | `CYLSearchBarView.isIconified` |
| `CYLSearchBarView.isLoading` | Whether the page of the field's address is loading (`isLoading`): while true the default search button is a stop button and a tap sends `onStopButtonClicked` instead of `onSubmit` or `onSearchButtonTap`. A bar without the default search… | `CYLSearchBarView.isLoading` |
| `CYLSearchBarView.isSecureTextEntry` | Hides the typed characters (iOS `isSecureTextEntry`). | `CYLSearchBarView.isSecureTextEntry` |
| `CYLSearchBarView.isURLField` | Whether the field holds an address (`isURLField`); the search page then records a submitted text in its history as the completed address (`CYLSearchURLCompletion.completedURL`). The native bar writes the value it gets; the `CYLSearchBarV… | `CYLSearchBarView.isURLField` |
| `CYLSearchBarView.itemTintColor` | The icon and title color of items without their own (iOS `itemTintColor`). "#RRGGBB" or "#AARRGGBB". | `CYLSearchBarView.itemTintColor` |
| `CYLSearchBarView.items` | The items appended after the text, in order. | `CYLSearchBarView.items`, `CYLSearchBarView.addItem(_:)`, `CYLSearchBarView.insertItem(_:at:)`, `CYLSearchBarView.addItem(style:title:image:index:handler:)` and 3 more |
| `CYLSearchBarView.keyboardType` | The keyboard (iOS `keyboardType`). | `CYLSearchBarView.keyboardType` |
| `CYLSearchBarView.leadingView` | The view before the field (`leadingView`) and the views after the text (`trailingAccessoryViews`); give the specs to have the views and `showsLeadingView` / `showsTrailingAccessoryViews` to show them, animated unless `animatesChanges` is… | `CYLSearchBarView.leadingView`, `CYLSearchBarView.leadingAccessoryView` |
| `CYLSearchBarView.leadingViewMargins` | The space around the view before the field, on top of its 8 pt gap (iOS `leadingViewMargins`, Android `leadingAccessoryViewMargins`). | `CYLSearchBarView.leadingViewMargins`, `CYLSearchBarView.leadingAccessoryViewMargins` |
| `CYLSearchBarView.maximumTextLength` | The longest text a person can type, 0 for no limit (iOS `maximumTextLength`). | `CYLSearchBarView.maximumTextLength` |
| `CYLSearchBarView.minimumTextLength` | "multiple" mode: a search shorter than this is dropped when it is completed (3 by default). | `CYLSearchBarView.minimumTextLength` |
| `CYLSearchBarView.mode` | "single" (one field, the default) or "multiple" (several searches side by side, `CYLSearchBarMode`). | `CYLSearchBarView.mode` |
| `CYLSearchBarView.navigationAccessibilityLabel` | What a screen reader reads for the navigation button (iOS `navigationAccessibilityLabel`). | `CYLSearchBarView.navigationAccessibilityLabel` |
| `CYLSearchBarView.navigationBackgroundColor` | A circle behind the navigation icon (iOS `navigationBackgroundColor`). "#RRGGBB" or "#AARRGGBB". | `CYLSearchBarView.navigationBackgroundColor` |
| `CYLSearchBarView.navigationFieldStyle` | The core navigation field preset (iOS `applyNavigationFieldStyle()`): bordered capsule radius 18, soft shadow 0.06, no magnifier, 16 text that scales, an opaque white (light) or black (dark) fill. It wins over `searchBarStyle`, `fieldSha… | `CYLSearchBarView.applyNavigationFieldStyle()`, `CYLSearchBarView.applyPreset(_:)` |
| `CYLSearchBarView.navigationIcon` | A built-in navigation button before the field (iOS `navigationIcon`). | `CYLSearchBarView.navigationIcon` |
| `CYLSearchBarView.navigationImage` | An image (a URL, a file URI or a resource name) for the navigation button; it wins over `navigationIcon` (iOS `navigationImage`). iOS takes an http(s) or file URL, a file path, an image name or an SF Symbol name, and shows it as a templa… | `CYLSearchBarView.navigationImage` |
| `CYLSearchBarView.navigationShadowOpacity` | The shadow of that circle, 0 to 1 (iOS `navigationShadowOpacity`). | `CYLSearchBarView.navigationShadowOpacity` |
| `CYLSearchBarView.newSearchImage` | "multiple" mode: an image (a URL, a file URI or a resource name) for the new search button (iOS `newSearchImage`). | `CYLSearchBarView.newSearchImage` |
| `CYLSearchBarView.onActiveChange` | The field gained or lost the focus (iOS: the bar is editing; `searchController.isActive` once a controller owns it). | `CYLSearchBarViewDelegate.-searchBarViewDidBeginEditing:`, `CYLSearchBarViewDelegate.-searchBarViewDidEndEditing:`, `CYLSearchBarView.delegate` |
| `CYLSearchBarView.onBackButtonClicked` | The back button was tapped (`searchBarViewBackButtonClicked`): the host calls its web view's `goBack`. Not sent while `canGoBack` is false. | `CYLSearchBarViewDelegate.-searchBarViewBackButtonClicked:` |
| `CYLSearchBarView.onBackButtonTap` | The back button of the navigation bar was tapped (`showsBackButton`): the host closes the page. | `CYLSearchBarViewDelegate.-searchBarViewNavigationButtonClicked:`, `CYLSearchBarView.navigationHandler`, `CYLSearchNavigationBar.backHandler` |
| `CYLSearchBarView.onCancel` | — | `CYLSearchBarViewDelegate.-searchBarViewCancelButtonClicked:`, `CYLSearchBarView.delegate` |
| `CYLSearchBarView.onCompleteSearch` | "multiple" mode: a typed search was completed and became the search at `index`. | `CYLSearchBarViewDelegate.-searchBarView:didCompleteSearch:atIndex:` |
| `CYLSearchBarView.onEditingSubmit` | The editing bar's action button or return key, with the trimmed text (not sent for empty text); the field clears after it. | `CYLSearchBarView.editingSubmitHandler` |
| `CYLSearchBarView.onFirstLevelTap` | The first-level field was tapped (`pushesOnTap`): push the second-level search page. | `CYLSearchBarView.onFirstLevelTap` |
| `CYLSearchBarView.onForwardButtonClicked` | The forward button was tapped (`searchBarViewForwardButtonClicked`): the host calls `goForward`. Not sent while `canGoForward` is false. | `CYLSearchBarViewDelegate.-searchBarViewForwardButtonClicked:` |
| `CYLSearchBarView.onIconifiedChange` | The field of an iconified bar opened or closed (`searchBarView(_:didChangeIconified:)`). Android only so far. | `CYLSearchBarViewDelegate.-searchBarView:didChangeIconified:` |
| `CYLSearchBarView.onItemSelect` | An item was tapped, with its index, after the item's own `onPress`. | `CYLSearchBarViewDelegate.-searchBarView:didSelectItem:`, `CYLSearchBarView.delegate`, `CYLSearchBarItem.index` |
| `CYLSearchBarView.onNavigationButtonTap` | The button of `navigationIcon` or `navigationImage` was tapped (`searchBarViewNavigationButtonClicked(_:)`). iOS has the button of `navigationImage` only. | `CYLSearchBarViewDelegate.-searchBarViewNavigationButtonClicked:` |
| `CYLSearchBarView.onRemoveSearch` | "multiple" mode: the search at `index` was removed. | `CYLSearchBarViewDelegate.-searchBarView:didRemoveSearchAtIndex:` |
| `CYLSearchBarView.onScopeChange` | The scope bar of `scopeButtonTitles` selected the title at `index` (iOS `segmentedControl`, its value-changed event). Android only so far. | `CYLSearchBarView.segmentedControl` |
| `CYLSearchBarView.onSelectSearch` | "multiple" mode: the search at `index` was selected by a tap. | `CYLSearchBarViewDelegate.-searchBarView:didSelectSearch:atIndex:` |
| `CYLSearchBarView.onStopButtonClicked` | The stop button was tapped (`searchBarViewStopButtonClicked`): the host calls its web view's `stopLoading`. Sent only while `isLoading` is true. | `CYLSearchBarViewDelegate.-searchBarViewStopButtonClicked:` |
| `CYLSearchBarView.onSubmit` | — | `CYLSearchBarViewDelegate.-searchBarViewSearchButtonClicked:`, `CYLSearchBarView.delegate` |
| `CYLSearchBarView.onTapWhileNotEditable` | The bar was tapped while `isEditable` is false (`searchBarViewDidTapWhileNotEditable(_:)`). Android only so far. | `CYLSearchBarViewDelegate.-searchBarViewDidTapWhileNotEditable:` |
| `CYLSearchBarView.onTextChange` | The text changed: `index` is the search being typed in "multiple" mode, -1 in "single" mode. | `CYLSearchBarViewDelegate.-searchBarView:textDidChange:`, `CYLSearchBarViewDelegate.-searchBarView:textDidChange:atIndex:`, `CYLSearchBarView.delegate` |
| `CYLSearchBarView.onVoiceButtonTap` | The voice button was tapped (`searchBarViewVoiceButtonClicked(_:)`; `showsVoiceButton`). Android only so far. | `CYLSearchBarViewDelegate.-searchBarViewVoiceButtonClicked:` |
| `CYLSearchBarView.pageDepth` | The depth of the page that holds the bar for the `focusesOnAppear` page-depth rule: 0 is a first-level page (a root tab, the first page of a stack), 1 or more a second-level or deeper page; pass the navigator stack index (React Navigatio… | `CYLSearchBarView.pageDepth` |
| `CYLSearchBarView.performFirstLevelTap` | What a tap on the field of a first-level bar does (`performFirstLevelTap()`). Android only so far: it does nothing on iOS. | `CYLSearchBarView.performFirstLevelTap()` |
| `CYLSearchBarView.placeholder` | The placeholder. | `CYLSearchBarAppearance.placeholder`, `CYLSearchBarView.placeholder` |
| `CYLSearchBarView.placeholderColor` | Colors as "#RRGGBB" or "#AARRGGBB"; empty keeps the appearance's. | `CYLSearchBarView.placeholderColor` |
| `CYLSearchBarView.preferredSearchIconEngine` | The animation engine that plays the search icon, one of `CYLSearchIconEngines` (`preferredSearchIconEngine`). Empty takes the engine the app loaded; when the app loaded several, name one here, else none plays. Android only so far. | `CYLSearchBarView.preferredSearchIconEngine` |
| `CYLSearchBarView.preset` | One of the looks the core ships (`applyPreset(_:)`): "navigationField", "pill", "rounded", "outlined" or "centeredCapsule". While it is set it decides the field's look: `searchBarStyle`, `fieldShadowOpacity`, `centersPlaceholder` and `na… | `CYLSearchBarView.saveFieldLook()`, `CYLSearchBarPreset` |
| `CYLSearchBarView.pushesOnTap` | First-level page (with `embedsInNavigationBar`): the bar is shown whole and a tap on its field does not edit. The native core brings the back button in (animated) and sends `onFirstLevelTap`, where the page pushes the second-level search… | `CYLSearchBarView.pushesOnTap` |
| `CYLSearchBarView.ref` | The handle: `setActive(true)` starts the search (focus, the keyboard rises), `setActive(false)` ends it; `restartItemAnimation(index)` plays that item's animation again from the start. | N/A: React's way to the native view (a ref and an asked-for snapshot); iOS code holds the view |
| `CYLSearchBarView.removeSearchImage` | "multiple" mode: an image (a URL, a file URI or a resource name) for the remove button (iOS `removeSearchImage`). | `CYLSearchBarView.removeSearchImage` |
| `CYLSearchBarView.restartItemAnimation` | Plays the animation of the item at `index` again from the start (`CYLSearchBarItem.restartAnimation()`). | `CYLSearchBarItem.restartAnimation()` |
| `CYLSearchBarView.returnKeyType` | The return key (iOS `returnKeyType`). | `CYLSearchBarView.returnKeyType` |
| `CYLSearchBarView.scopeButtonTitles` | The titles of a scope bar under the field (iOS `scopeButtonTitles`, `UISearchBar.scopeButtonTitles`); empty has none. The first title is selected; `onScopeChange` reports a new selection (iOS `segmentedControl`). | `CYLSearchBarView.scopeButtonTitles`, `CYLSearchBarView.segmentedControl` |
| `CYLSearchBarView.searchBarStyle` | The fixed look of the bar: "plain" (default) or "bordered". | `CYLSearchBarStyle`, `CYLSearchBarStyle.plain`, `CYLSearchBarStyle.bordered`, `CYLSearchBarView.searchBarStyle` |
| `CYLSearchBarView.searchButtonHandler` | Called with the text instead of the default submit when the default search button is tapped (`searchButtonHandler`); without it a tap sends `onSubmit`, also for empty text. | `CYLSearchBarView.searchButtonHandler` |
| `CYLSearchBarView.searchButtonImage` | The icon of the default search button in the "icon" style (`searchButtonImage`): a URL, a file URI or an image resource name; empty (the default) is the core's built-in magnifier. Android; the iOS side does not read it yet. | `CYLSearchBarView.searchButtonImage` |
| `CYLSearchBarView.searchButtonItem` | The look of the default search button (`searchButtonItem`). Android only so far. | `CYLSearchBarView.searchButtonItem`, `CYLSearchBarView.setSearchButtonLook(_:)` |
| `CYLSearchBarView.searchButtonStyle` | What the default search button shows (`searchButtonStyle`): "icon" (default, the core's magnifier in a filled capsule, 28 high, inverse color). | `CYLSearchBarSearchButtonStyle`, `CYLSearchBarSearchButtonStyle.text`, `CYLSearchBarSearchButtonStyle.icon`, `CYLSearchBarView.searchButtonStyle` |
| `CYLSearchBarView.searchButtonTitle` | The title of the default search button (`searchButtonTitle`); empty is the localized "Search". | `CYLSearchBarView.searchButtonTitle` |
| `CYLSearchBarView.searchEngineURLTemplate` | The search engine a typed phrase is sent to in the URL style: a URL with `{query}` where the phrase goes. Default Google. | `CYLSearchBarView.searchEngineURLTemplate` |
| `CYLSearchBarView.searchFieldWidth` | "multiple" mode: the width of the field of a new search (iOS `searchFieldWidth`). | `CYLSearchBarView.searchFieldWidth` |
| `CYLSearchBarView.searchIconAnimatesFramesWithoutEngine` | Whether, when no engine plays the icon, the static magnifier is drawn frame by frame while the page loads (`searchIconAnimatesFramesWithoutEngine`). Android only so far. | `CYLSearchBarView.searchIconAnimatesFramesWithoutEngine` |
| `CYLSearchBarView.searchIconLoadProgress` | The progress of a page load, 0 to 1, that animates the search icon (`searchIconLoadProgress`): from the start of the load (above 0) to its end (1) the icon plays, and at 0 or 1 it rests. Android only so far. | `CYLSearchBarView.searchIconLoadProgress` |
| `CYLSearchBarView.searchIconTintColor` | The tint of the magnifier (iOS `searchIconTintColor`). "#RRGGBB" or "#AARRGGBB". | `CYLSearchBarView.searchIconTintColor` |
| `CYLSearchBarView.searchIndicatorColor` | "multiple" mode: the color of the indicator (iOS `searchIndicatorColor`). "#RRGGBB" or "#AARRGGBB". | `CYLSearchBarView.searchIndicatorColor` |
| `CYLSearchBarView.searches` | "multiple" mode: the completed searches; a new list replaces the native ones, the last one selected. | `CYLSearchBarView.searches`, `CYLSearchBarView.addSearch(_:)`, `CYLSearchBarView.removeSearch(at:)` |
| `CYLSearchBarView.searchingCancelMargins` | — | `CYLSearchBarView.cancelButtonMarginsProvider` |
| `CYLSearchBarView.searchingFieldMargins` | — | `CYLSearchBarView.textFieldMarginsProvider`, `CYLSearchBarView.textFieldMargins` |
| `CYLSearchBarView.selectSearch` | "multiple" mode: selects a search (`selectSearch(at:)`). Android only so far: it does nothing on iOS. | `CYLSearchBarView.selectSearch(at:)` |
| `CYLSearchBarView.selectsAllOnFocus` | Whether the whole text is selected when the field gets the focus, as a browser's address field does (`selectsAllOnFocus`). The native bar writes the value it gets; the `CYLSearchBarView` component sends the value of `urlFieldInput` while… | `CYLSearchBarView.selectsAllOnFocus` |
| `CYLSearchBarView.setActive` | Starts (focus, the keyboard rises) or ends the search from code (`isActive`). | `CYLSearchBarView.showKeyboard()`, `CYLSearchBarView.becomeFirstResponder()` |
| `CYLSearchBarView.setIconified` | Opens or closes the field of an iconified bar (`setIconified(_:animated:)`). Android only so far: it does nothing on iOS. | `CYLSearchBarView.setIconified(_:animated:)` |
| `CYLSearchBarView.setText` | Sets the text and, with `submit`, submits it as if the search key were tapped (`setText(_:submit:)`). An editing bar (`editingBar`) reports no submit. | `CYLSearchBarView.setText(_:submit:)` |
| `CYLSearchBarView.shouldSubmitText` | Asks whether a text may be submitted, before `onSubmitted` (`searchBarView(_:shouldSubmitText:)`). The native view holds the submit and runs it once the answer is true; a text changed in the meantime is not submitted. Android only so far. | `CYLSearchBarViewDelegate.-searchBarView:shouldSubmitText:`, `CYLSearchBarView.submitFromKeyboard()` |
| `CYLSearchBarView.showsBackButton` | With `embedsInNavigationBar`: the navigation bar has the back button of a second-level page on its leading side and the search bar takes the width that is left; a tap reports `onBackButtonTap` (the host closes the page). Default false. | `CYLSearchBarView.showBackButton(animated:)`, `CYLSearchNavigationBar.holding(_:showsBackButton:)` |
| `CYLSearchBarView.showsBackForwardButtons` | The URL (navigation field) style of a web view's address bar: the back button on the left and the forward button on the right of the bar (`showsBackForwardButtons`, Android core). Each reports its own tap (`onBackButtonClicked`, `onForwa… | `CYLSearchBarView.showsBackForwardButtons` |
| `CYLSearchBarView.showsCancelButton` | Shows Cancel after the field. | `CYLSearchBarView.showsCancelButton`, `CYLSearchBarView.setShowsCancelButton(_:animated:)` |
| `CYLSearchBarView.showsCancelButtonWhenEditing` | Shows Cancel while the bar is being edited, also when `showsCancelButton` is false (iOS `showsCancelButtonWhenEditing`, as a `UISearchBar` in a search). The core's default is false. | `CYLSearchBarView.showsCancelButtonWhenEditing` |
| `CYLSearchBarView.showsLeadingView` | — | `CYLSearchBarView.showsLeadingView`, `CYLSearchBarView.setShowsLeadingView(_:animated:)`, `CYLSearchBarView.showsLeadingAccessoryView`, `CYLSearchBarView.setShowsLeadingAccessoryView(_:animated:)` |
| `CYLSearchBarView.showsSearchButton` | The core's default search button after the field and the items (iOS and Android `showsSearchButton`): true by default; an editing bar (`editingBar`) and `mode="multiple"` never show it. A tap submits the text (`onSubmit`), also when the… | `CYLSearchBarView.showsSearchButton` |
| `CYLSearchBarView.showsSearchIcon` | Draws the magnifier at the start of the field. | `CYLSearchBarView.searchIcon`, `CYLSearchBarView.defaultSearchIcon` |
| `CYLSearchBarView.showsSubmitButton` | Shows the submit button while there is text (iOS `showsSubmitButton`). | `CYLSearchBarView.showsSubmitButton` |
| `CYLSearchBarView.showsTrailingAccessoryViews` | — | `CYLSearchBarView.showsTrailingAccessoryViews`, `CYLSearchBarView.setShowsTrailingAccessoryViews(_:animated:)`, `CYLSearchBarView.showsTrailingAccessoryView`, `CYLSearchBarView.setShowsTrailingAccessoryView(_:animated:)` |
| `CYLSearchBarView.showsVoiceButton` | Shows the voice button while the text is empty (iOS `showsVoiceButton`). | `CYLSearchBarView.showsVoiceButton` |
| `CYLSearchBarView.submit` | Submits the current text (`submit()`). It answers nothing; `onSubmitted` tells. Android only so far: it does nothing on iOS. | `CYLSearchBarView.submit()` |
| `CYLSearchBarView.submitImage` | An image (a URL, a file URI or a resource name) for the submit button (iOS `submitImage`). | `CYLSearchBarView.submitImage` |
| `CYLSearchBarView.text` | The text; "" keeps what the person typed. | `CYLSearchBarView.text` |
| `CYLSearchBarView.textColor` | — | `CYLSearchBarView.textColor` |
| `CYLSearchBarView.trailingAccessoryViews` | — | `CYLSearchBarView.trailingAccessoryViews`, `CYLSearchBarView.trailingAccessoryView` |
| `CYLSearchBarView.trailingAccessoryViewsMargins` | The space around each of `trailingAccessoryViews`, on top of the 8 pt gap (iOS `trailingAccessoryViewsMargins`, Android `trailingAccessoryViewMargins`). | `CYLSearchBarView.trailingAccessoryViewsMargins`, `CYLSearchBarView.trailingAccessoryViewMargins` |
| `CYLSearchBarView.unselectedSearchAlpha` | "multiple" mode: the opacity of unselected searches (iOS `unselectedSearchAlpha`). | `CYLSearchBarView.unselectedSearchAlpha` |
| `CYLSearchBarView.urlFieldInput` | The URL field preset of a field that holds an address (Android core `applyURLFieldInput()`): the URL keyboard, no capitalization, no correction, Go as the return key, `selectsAllOnFocus`, `showsCancelButtonWhenEditing` and `isURLField`.… | `CYLSearchBarView.applyURLFieldInput()` |
| `CYLSearchBarView.usesDefaultAppearance` | Applies `CYLSearchBarAppearance.default` (`applyDefaultAppearance()`) before the other style options. The options below (`centersPlaceholder` to `onActiveChange`) are members of `CYLSearchBarView` on iOS and Android. | `CYLSearchBarView.applyDefaultAppearance()` |
| `CYLSearchBarView.voiceImage` | An image (a URL, a file URI or a resource name) for the voice button (iOS `voiceImage`). | `CYLSearchBarView.voiceImage` |
| `CYLSearchIconEngines` | The animation engines that can play the animated search icon, by the type names of CYLAnimatedItem (`CYLSearchIconEngines`). An engine is in the app when the app adds its animation library. Android only so far. | `CYLSearchIconEngines` |
| `CYLSearchIconEngines.all` | Every engine type, in the order the bar prefers one when the app names none and only one is in the build. | `CYLSearchIconEngines.all` |
| `CYLSearchIconEngines.available` | The engines the app loaded; GIF is decoded by the platform, so it is always in the list. Empty where the native half is missing. | `CYLSearchBarView.availableSearchIconEngines`, `CYLSearchIconEngines.available` |
| `CYLSearchIconEngines.gif` | The GIF engine. | `CYLSearchIconEngines.gif` |
| `CYLSearchIconEngines.lottie` | The Lottie engine (a `.json` or `.lottie` file). | `CYLSearchIconEngines.lottie` |
| `CYLSearchIconEngines.pag` | The PAG engine. | `CYLSearchIconEngines.pag` |
| `CYLSearchIconEngines.resolve` | What the bar plays with: `preferred` when it is loaded; else the only engine besides GIF (GIF is built in, not a loaded library, so it plays only when named); else null (none, or several and none named). This is `resolvedSearchIconEngine… | `CYLSearchBarView.resolvedSearchIconEngine` |
| `CYLSearchIconEngines.rive` | The Rive engine (`CYLSearchIcon.riv`: artboard `SEARCH`, state machine `SEARCH_Interactivity`, input `active`). | `CYLSearchIconEngines.rive` |
| `CYLSearchIconEngines.svga` | The SVGA engine. | `CYLSearchIconEngines.svga` |
| `CYLSearchListView` | The list of CYLSearchViewController whose first item is the search bar (iOS: a table under a `CYLSearchBarView` that opens the core's `CYLSearchView`; Android: `CYLSearchListView`) with its search: the `rows`, the `results` of the text (… | `CYLSearchController`, `CYLSearchController.init(contentsViewController:resultsViewController:)`, `CYLSearchController.init(contentsViewController:resultsTableViewStyle:)`, `CYLSearchController.init(contentsViewController:)` and 2 more |
| `CYLSearchListView.centersPlaceholder` | The placeholder is centered at rest (`centersPlaceholder`). | `CYLSearchTableViewController.searchBar`, `CYLSearchBarView.centersPlaceholder` |
| `CYLSearchListView.clearHistory` | Removes every query of the history (the launch view's clear button). | `CYLSearchController.historyStore`, `CYLSearchView.clearSuggestionCache()` |
| `CYLSearchListView.colorScheme` | "light" or "dark". | N/A: carries React Native's color scheme to the native view; an iOS view follows its trait collection |
| `CYLSearchListView.hideEmptyView` | Removes that placeholder. Android only so far. | `CYLSearchTableViewController.hideEmptyView()` |
| `CYLSearchListView.hidesSearchBarInitially` | The list starts scrolled so that the bar is out of sight (`hidesSearchBarInitially`). | `CYLSearchTableViewController.hidesSearchBarInitially` |
| `CYLSearchListView.hidesSearchBarWhenEmptyViewShowing` | The bar leaves the list while the empty view shows (`hidesSearchBarWhenEmptyViewShowing`). | `CYLSearchTableViewController.hidesSearchBarWhenEmptyViewShowing` |
| `CYLSearchListView.highlightsResultMatches` | The first match of the text in each result is drawn in `resultMatchHighlightColor` (the tint color by default), case and diacritic insensitive (`highlightsResultMatches`). | `CYLSearchController.highlightsResultMatches` |
| `CYLSearchListView.isEmptyViewShowing` | Whether it is on screen (`isEmptyViewShowing`); false on iOS and before the native view exists. | `CYLSearchTableViewController.isEmptyViewShowing` |
| `CYLSearchListView.noResultsText` | The empty view's text ("No matching results") for a text whose results are empty; empty shows none (`noResultsText`). | `CYLSearchController.noResultsText`, `CYLSearchView.noResultsText` |
| `CYLSearchListView.onDidDismiss` | — | `CYLSearchViewDelegate.-searchViewDidClose:` |
| `CYLSearchListView.onDidPresent` | — | `CYLSearchViewDelegate.-searchViewDidShow:` |
| `CYLSearchListView.onHistoryChange` | A submitted query went into the history (`historyDidChangeNotification`). | `CYLSearchController.historyStore`, `CYLSearchController.historyDidChangeNotification`, `CYLSearchResources.historyDidChangeNotification` |
| `CYLSearchListView.onSelectResult` | — | `CYLSearchController.searchResultsDelegate` |
| `CYLSearchListView.onSelectRow` | — | `CYLSearchTableViewController` (its `UITableViewDelegate`) |
| `CYLSearchListView.onSubmit` | A query was submitted: the return key or a tapped tag. | `CYLSearchViewDelegate.-searchView:didSubmitText:` |
| `CYLSearchListView.onUpdateResults` | The text changed, also "" (`updateResultsFor`): send the `results` of it. | `CYLSearchControllerDelegate`, `CYLSearchControllerDelegate.-searchController:updateResultsForSearchString:`, `CYLSearchTableViewController.searchController(_:updateResultsFor:)` |
| `CYLSearchListView.onWillDismiss` | — | `CYLSearchViewDelegate.-searchViewWillClose:` |
| `CYLSearchListView.onWillPresent` | — | `CYLSearchViewDelegate.-searchViewWillShow:` |
| `CYLSearchListView.opensSearchViewOnTap` | A tap on the bar opens the search page over the list (iOS `opensSearchViewOnTap` of `CYLSearchTableViewController`, `CYLSearchController.activatesOnEditing`); false edits the bar in place, with the page closed. Default true. Android only… | `CYLSearchTableViewController.opensSearchViewOnTap` |
| `CYLSearchListView.placeholder` | The placeholder of the search bar; empty keeps the localized default. | `CYLSearchTableViewController.searchBar`, `CYLSearchBarView.placeholder` |
| `CYLSearchListView.resultMatchHighlightColor` | — | `CYLSearchController.resultMatchHighlightColor` |
| `CYLSearchListView.results` | The results of `resultsQuery`, listed while the search has that text; the match is drawn in the tint color. Answer `onUpdateResults` with them: results of another text are not shown (a late answer never fills the list of a newer text). | `CYLSearchControllerDelegate`, `CYLSearchControllerDelegate.-searchController:updateResultsForSearchString:`, `CYLSearchController.searchResultsDelegate`, `CYLSearchTableViewController.searchController(_:updateResultsFor:)` |
| `CYLSearchListView.resultsQuery` | The text `results` belong to. | N/A: drops results that arrive late across the bridge; the iOS data source is asked with the query |
| `CYLSearchListView.rows` | The rows of the list under the bar (iOS: a table under a `CYLSearchBarView` that opens the core's `CYLSearchView`; Android: `CYLSearchListView`). | `CYLSearchTableViewController` (its `UITableViewDataSource`) |
| `CYLSearchListView.scrimColor` | The color behind the open search, as "#RRGGBB" or "#AARRGGBB"; a tap on it ends the search (`scrimColor`). | `CYLSearchController.dimmingColor`, `CYLSearchView.scrimColor` |
| `CYLSearchListView.setActive` | Starts or ends the search from code (`setActive(_:animated:)`). | `CYLSearchController.setActive(_:animated:)`, `CYLSearchController.showSearch(animated:)`, `CYLSearchController.closeSearch(animated:)` |
| `CYLSearchListView.showEmptyView` | Shows CYLTableViewPlaceHolder's placeholder over the list (`showEmptyView`). Android only so far. | `CYLSearchTableViewController.showEmptyView(text:detailText:)`, `CYLSearchTableViewController.showEmptyView(scenario:)` |
| `CYLSearchListView.showsSearchBar` | The bar is the first item of the list (`showsSearchBar`). | `CYLSearchController.installSearchBar(asHeaderOf:)`, `CYLSearchTableViewController.showsSearchBar` |
| `CYLSearchListView.snapsHeaderSearchBar` | A bar above a short list settles fully shown or fully hidden when scrolling ends (`snapsHeaderSearchBar`, QMUI #1160). | `CYLSearchController.snapsHeaderSearchBar`, `CYLSearchView.setSnapsHeader(_:for:in:)` |
| `CYLSearchListView.submitsOnSuggestionSelection` | A tapped tag submits the query like the return key (`submitsOnSuggestionSelection`). | `CYLSearchView.submitsOnSuggestionSelection` (of the controller's search page) |
| `CYLSearchListView.suggestionCacheName` | Separates the histories of different screens (`suggestionCacheName`). | `CYLSearchView.suggestionCacheName` (of the controller's search page) |
| `CYLSearchListView.suggestionCachePolicy` | Where submitted queries are kept (`suggestionCachePolicy`): "none" (default), "userDefaults", "database" or "sandboxFile". | `CYLSearchView.suggestionCachePolicy` (of the controller's search page) |
| `CYLSearchListView.suggestions` | The launch area (the core's suggestion area, shown under the bar while the text is empty): these tags while there is no history, then the history, with its title and clear button (`suggestions`, `showsSuggestionsForEmptyQuery`). | `CYLSearchController.suggestions` |
| `CYLSearchListView.supportsSwipeToDismissSearch` | A swipe from the edge ends the search (`supportsSwipeToDismissSearch`; Android: the predictive back swipe). | `CYLSearchController.supportsSwipeToDismissSearch`, `CYLSearchView.supportsSwipeToDismissSearch` |
| `CYLSearchLoadErrorPage` | — | `CYLSearchLoadErrorPage`, `CYLSearchLoadErrorPage.init(state:container:)`, `CYLSearchPageLoadCoordinator.container`, `CYLSearchPageLoadCoordinator.errorPage` |
| `CYLSearchLoadErrorPage.children` | — | N/A: the wrapped view; iOS takes a `container` view and needs no parameter of that name |
| `CYLSearchLoadErrorPage.message` | — | `CYLSearchLoadErrorPage.scenario` (the text of the scenario) |
| `CYLSearchLoadErrorPage.onRetry` | — | `CYLSearchBarView.loadRetryHandler`, `CYLSearchLoadErrorPage.retryHandler` |
| `CYLSearchLoadErrorPage.placeholderStyle` | — | `CYLSearchLoadErrorPage.scenario` |
| `CYLSearchLoadErrorPage.retryTitle` | — | `CYLSearchLoadErrorPage.scenario` (the text of the scenario) |
| `CYLSearchLoadErrorPage.state` | — | `CYLSearchLoadErrorPage.init(state:container:)` |
| `CYLSearchLoadProgressHUD` | — | `CYLSearchBarView.bindLoadState(_:hudContainer:)`, `CYLSearchLoadProgressHUD`, `CYLSearchLoadProgressHUD.hud`, `CYLSearchLoadProgressHUD.init(state:container:)` and 2 more |
| `CYLSearchPageLifecycle` | — | `CYLSearchPageLifecycle` |
| `CYLSearchPageLifecycle.cancelTeardown` | — | `CYLSearchPageLifecycle.cancelTeardown(_:identifier:)` |
| `CYLSearchPageLifecycle.onPageDealloc` | — | `CYLSearchPageLifecycle.onPageDealloc(_:teardown:)` |
| `CYLSearchPageLoadCoordinator` | — | `CYLSearchPageLoadCoordinator`, `CYLSearchPageLoadCoordinator.init(container:scrollView:searchBarView:)` |
| `CYLSearchPageLoadCoordinator.addressChanged` | — | `CYLSearchPageLoadCoordinator.addressChanged(_:)` |
| `CYLSearchPageLoadCoordinator.beginRefreshing` | — | `CYLSearchPageLoadCoordinator.beginRefreshing()` |
| `CYLSearchPageLoadCoordinator.historyChanged` | — | `CYLSearchPageLoadCoordinator.historyChanged(canGoBack:canGoForward:)` |
| `CYLSearchPageLoadCoordinator.pageFailed` | — | `CYLSearchPageLoadCoordinator.pageFailed(_:description:)` |
| `CYLSearchPageLoadCoordinator.pageFinished` | — | `CYLSearchPageLoadCoordinator.pageFinished(_:)` |
| `CYLSearchPageLoadCoordinator.pageLeft` | — | `CYLSearchPageLoadCoordinator.pageLeft()` |
| `CYLSearchPageLoadCoordinator.pageStarted` | — | `CYLSearchPageLoadCoordinator.pageStarted(_:)` |
| `CYLSearchPageLoadCoordinator.progressChanged` | — | `CYLSearchPageLoadCoordinator.progressChanged(_:)` |
| `CYLSearchPageLoadCoordinator.refreshHandler` | — | `CYLSearchPageLoadCoordinator.scrollView`, `CYLSearchPageLoadCoordinator.refreshHandler` |
| `CYLSearchPageLoadCoordinator.retry` | — | `CYLSearchPageLoadCoordinator.retry()` |
| `CYLSearchPageLoadCoordinator.retryHandler` | — | `CYLSearchPageLoadCoordinator.retryHandler` |
| `CYLSearchPageLoadCoordinator.searchBarView` | — | `CYLSearchPageLoadCoordinator.searchBarView` |
| `CYLSearchPageLoadCoordinator.state` | — | `CYLSearchPageLoadCoordinator.state` |
| `CYLSearchPageLoadPhase` | — | `CYLSearchPageLoadPhase` |
| `CYLSearchPageLoadPhase.Failed` | — | `CYLSearchPageLoadPhase.failed` |
| `CYLSearchPageLoadPhase.Finished` | — | `CYLSearchPageLoadPhase.finished` |
| `CYLSearchPageLoadPhase.Idle` | — | `CYLSearchPageLoadPhase.idle` |
| `CYLSearchPageLoadPhase.Loading` | — | `CYLSearchPageLoadPhase.loading` |
| `CYLSearchPageLoadState` | — | `CYLSearchPageLoadState` |
| `CYLSearchPageLoadState.addChangeObserver` | — | `CYLSearchPageLoadState.addChangeObserver(_:)` |
| `CYLSearchPageLoadState.addressChanged` | — | `CYLSearchPageLoadState.addressChanged(_:)` |
| `CYLSearchPageLoadState.failureDescription` | — | `CYLSearchPageLoadState.failureDescription` |
| `CYLSearchPageLoadState.isLoading` | — | `CYLSearchPageLoadState.isLoading` |
| `CYLSearchPageLoadState.isRefreshing` | — | `CYLSearchPageLoadState.isRefreshing` |
| `CYLSearchPageLoadState.pageFailed` | — | `CYLSearchPageLoadState.pageFailed(_:description:)` |
| `CYLSearchPageLoadState.pageFinished` | — | `CYLSearchPageLoadState.pageFinished(_:)` |
| `CYLSearchPageLoadState.pageLeft` | — | `CYLSearchPageLoadState.pageLeft()` |
| `CYLSearchPageLoadState.pageStarted` | — | `CYLSearchPageLoadState.pageStarted(_:)` |
| `CYLSearchPageLoadState.phase` | — | `CYLSearchPageLoadState.phase` |
| `CYLSearchPageLoadState.progress` | — | `CYLSearchPageLoadState.progress` |
| `CYLSearchPageLoadState.progressChanged` | — | `CYLSearchPageLoadState.progressChanged(_:)` |
| `CYLSearchPageLoadState.refreshStarted` | — | `CYLSearchPageLoadState.refreshStarted()` |
| `CYLSearchPageLoadState.removeChangeObserver` | — | `CYLSearchPageLoadState.removeChangeObserver(_:)` |
| `CYLSearchPageLoadState.retryStarted` | — | `CYLSearchPageLoadState.retryStarted()` |
| `CYLSearchPageLoadState.showsFailure` | — | `CYLSearchLoadErrorPage.isShowing`, `CYLSearchPageLoadState.showsFailure` |
| `CYLSearchPageLoadState.showsProgress` | — | `CYLSearchPageLoadState.showsProgress` |
| `CYLSearchPageLoadState.url` | — | `CYLSearchPageLoadState.url` |
| `CYLSearchResources` | The images, strings and built-in history stores of the native search library (`CYLSearchResources`). Android only so far: elsewhere a string answers its key, an image null and a store stays empty. | `CYLSearchResources` |
| `CYLSearchResources.image` | An image of the native library by its iOS name ("CYLSearchNoResults") as a data URI for `Image`; null when it is missing (`image(named:)`). | `CYLSearchResources.image(named:)`, `CYLSearchResources.imagePNGData(named:)` |
| `CYLSearchResources.localizedString` | The library's text of `key` in `language` (for example "zh-Hans"), or in the app's language without one; the key itself when it is missing (`localizedString(forKey:)` and `localizedString(forKey:language:)`). | `CYLSearchResources.localizedString(forKey:)`, `CYLSearchResources.localizedString(forKey:language:)` |
| `CYLSearchResources.suggestionCache` | The built-in store that `policy` and `name` choose, for other screens: the history a search page with them lists. Null for the policy "none" (`suggestionCache(policy:name:)`). | `CYLSearchResources.suggestionCache(policy:name:)` |
| `CYLSearchSuggestionCache` | A store of submitted queries, newest first (`CYLSearchSuggestionCache`). Pass one as `CYLSearchView`'s `suggestionCache` to keep the history of a page in a store of your own. The native page cannot wait for JavaScript, so it lists a copy… | `CYLSearchSuggestionCache`, `CYLSearchMirroredSuggestionCache` |
| `CYLSearchSuggestionCache.addQuery` | Adds `query` at the front; an equal query already cached moves to the front instead of being repeated. | `CYLSearchSuggestionCache.addQuery`, `CYLSearchMirroredSuggestionCache.addQuery(_:)` |
| `CYLSearchSuggestionCache.cachedQueries` | The cached queries, newest first. | `CYLSearchSuggestionCache.cachedQueries`, `CYLSearchMirroredSuggestionCache.cachedQueries()` |
| `CYLSearchSuggestionCache.removeAllQueries` | Removes every cached query. | `CYLSearchSuggestionCache.removeAllQueries`, `CYLSearchMirroredSuggestionCache.removeAllQueries()` |
| `CYLSearchSuggestionCache.removeQuery` | Removes `query`. | `CYLSearchSuggestionCache.removeQuery`, `CYLSearchMirroredSuggestionCache.removeQuery(_:)` |
| `CYLSearchURLCompletion` | — | `CYLSearchURLCompletion` |
| `CYLSearchURLCompletion.address` | — | `CYLSearchBarView.submittedAddress`, `CYLSearchURLCompletion.address(forText:searchEngineURLTemplate:)` |
| `CYLSearchURLCompletion.completedURL` | — | `CYLSearchURLCompletion.completedURL(_:)` |
| `CYLSearchURLCompletion.defaultSearchEngineURLTemplate` | — | `CYLSearchURLCompletion.defaultSearchEngineURLTemplate` |
| `CYLSearchURLCompletion.hasScheme` | — | `CYLSearchURLCompletion.hasScheme(_:)` |
| `CYLSearchView` | The search page of CYLSearchViewController (iOS `CYLSearchView`, Android `CYLSearchView`): its search bar at the top, the suggestions (a list or tags, the cached queries first), the `results` of the current query with pull-to-refresh (`r… | `CYLSearchViewDelegate`, `CYLSearchView`, `CYLSearchView.init(frame:)`, `CYLSearchView.install(in:)` and 5 more |
| `CYLSearchView.addQuery` | Adds a query at the front of the page's cache, as a submit does (`historyStore.addQuery(_:)`). Android only so far. | `CYLSearchSuggestionCache.addQuery`, `CYLSearchMirroredSuggestionCache.addQuery(_:)` |
| `CYLSearchView.alwaysShowsSearchResultsController` | Lists `results` even while the query is empty. | `CYLSearchController.alwaysShowsSearchResultsController` |
| `CYLSearchView.animationDuration` | The length of the open and close animations in seconds. | `CYLSearchView.animationDuration` |
| `CYLSearchView.backgroundColor` | The page background. | `CYLSearchView.backgroundColor`, `CYLSearchViewSettings.apply(_:)` |
| `CYLSearchView.clearHistory` | Clears that cache (`historyStore.removeAllQueries()`); `getState()` answers it in `history`. Android only so far. | `CYLSearchSuggestionCache.removeAllQueries`, `CYLSearchMirroredSuggestionCache.removeAllQueries()` |
| `CYLSearchView.clearsQueryOnClose` | Clears the query when the search closes and reports the empty text to `onTextChange` (iOS `clearsQueryOnClose`, as `UISearchController` does on Cancel). The cores' default is false. | `CYLSearchView.clearsQueryOnClose`, `CYLSearchViewSettings.apply(_:)` |
| `CYLSearchView.closeSearch` | Closes the search (`closeSearch(animated:completion:)`); resolves once it is hidden. | `CYLSearchView.closeSearch()`, `CYLSearchView.closeSearch(animated:)`, `CYLSearchView.closeSearch(animated:completion:)` |
| `CYLSearchView.closesOnSubmit` | Closes the search after a submitted query. In this package the page stays open by default. | `CYLSearchView.closesOnSubmit` |
| `CYLSearchView.colorScheme` | "light" or "dark": the native view follows the app's color scheme. | N/A: carries React Native's color scheme to the native view; an iOS view follows its trait collection |
| `CYLSearchView.contentView` | A view of yours under the bar while the page lists nothing there (iOS `contentView`, which sits behind the suggestions). It is drawn over the native view. Android only so far. | `CYLSearchView.contentView` |
| `CYLSearchView.dismissSuggestions` | Hides the suggestions. | `CYLSearchView.dismissSuggestions()` |
| `CYLSearchView.dividerColor` | The color of the divider under the bar; "#00000000" hides it. | `CYLSearchView.dividerColor`, `CYLSearchViewSettings.apply(_:)` |
| `CYLSearchView.emptyResultsScenario` | "noSearchResults" or "noContent". | `CYLSearchView.emptyResultsScenario` |
| `CYLSearchView.emptySuggestionsScenario` | The CYLTableViewPlaceHolder scenario of that placeholder, such as "noContent". | `CYLSearchView.emptySuggestionsScenario` |
| `CYLSearchView.focusesSearchFieldOnShow` | Focuses the field when the page opens (the keyboard rises); false waits for a tap. | `CYLSearchView.focusesSearchFieldOnShow` |
| `CYLSearchView.getState` | What the page shows now; null before the native view exists. | `CYLSearchSuggestionCache.cachedQueries`, `CYLSearchViewSettings.state()` |
| `CYLSearchView.hideEmptyView` | Removes that placeholder. | `CYLSearchController.hideEmptyView()` |
| `CYLSearchView.hidesNavigationBarDuringPresentation` | Hides the navigation bar (Android: the action bar) of the screen under the page while the search is open (iOS `hidesNavigationBarDuringPresentation`). Left out, each core keeps its own default (iOS false, Android true). | `CYLSearchView.hidesNavigationBarDuringPresentation` |
| `CYLSearchView.highlightsResultMatches` | The first match of the text in each result is drawn in `resultMatchHighlightColor` (the tint color by default), case and diacritic insensitive (`highlightsResultMatches`). | `CYLSearchView.highlightsResultMatches` |
| `CYLSearchView.isURLField` | Whether the field of the page's search bar holds an address (Android `searchBarView.isURLField`): a submitted text is recorded in the history as the completed address (`CYLSearchURLCompletion.completedURL`), while `onSubmit` still gets t… | `CYLSearchView.searchBarView`, `CYLSearchBarView.isURLField` |
| `CYLSearchView.launchView` | A view of yours under the bar while the query is empty, in place of what the page lists there (iOS `launchView`). It is drawn over the native view. Android only so far. | `CYLSearchController.launchView`, `CYLSearchView.launchView` |
| `CYLSearchView.onClose` | The back arrow or Cancel closed the search: pop the screen here. | `CYLSearchViewDelegate.-searchViewDidClose:`, `CYLSearchView.delegate` |
| `CYLSearchView.onFocusChange` | The field started or stopped editing. | `CYLSearchViewDelegate.-searchView:didChangeFocus:` |
| `CYLSearchView.onNavigationButtonTap` | The back arrow was tapped; with it the search stays open. | `CYLSearchViewDelegate.-searchViewNavigationButtonClicked:` |
| `CYLSearchView.onRefresh` | The person pulled the results list: refresh `results`, then set `refreshing` to false. | `CYLSearchView.refreshHandler` |
| `CYLSearchView.onSelectResult` | A row of the results list was tapped (`searchView:didSelectResult:`). | `CYLSearchViewDelegate.-searchView:didSelectResult:` |
| `CYLSearchView.onSubmit` | — | `CYLSearchViewDelegate.-searchView:didSubmitText:`, `CYLSearchView.delegate` |
| `CYLSearchView.onSuggestionSelect` | — | `CYLSearchViewDelegate.-searchView:didSelectSuggestion:atIndex:`, `CYLSearchView.delegate` |
| `CYLSearchView.onTextChange` | — | `CYLSearchViewDelegate.-searchView:textDidChange:`, `CYLSearchViewDataSource.-searchView:resultsForQuery:`, `CYLSearchView.delegate` |
| `CYLSearchView.onVoiceButtonTap` | The voice button was tapped. | `CYLSearchViewDelegate.-searchViewVoiceButtonClicked:` |
| `CYLSearchView.onWillShowEmptyView` | A placeholder of `showEmptyView` is about to show; it reports only. | `CYLSearchControllerDelegate.-searchController:willShowEmptyView:` |
| `CYLSearchView.placeholder` | The search bar's placeholder. | `CYLSearchView.searchBarView`, `CYLSearchBarView.placeholder` |
| `CYLSearchView.query` | The query to start with. | `CYLSearchView.query`, `CYLSearchView.setQuery(_:submit:)` |
| `CYLSearchView.ref` | — | N/A: React's way to the native view (a ref and an asked-for snapshot); iOS code holds the view |
| `CYLSearchView.refreshEnabled` | Adds pull-to-refresh to the results list (the core's `refreshHandler`, CYLTableViewPlaceHolder's header). | `CYLSearchView.refreshHandler` |
| `CYLSearchView.refreshTriggerMode` | Where a pull of the results list may start (the core's `setRefreshHandler` with a `triggerMode`): `onEdge` only a drag that started at the top, `anywhere` (the default) also one that reaches the top. | `CYLSearchView.setRefreshHandler(_:)` (the `triggerMode` argument, for the page's own refresh) |
| `CYLSearchView.refreshing` | True starts the refresh indicator (`beginRefreshing`), false stops it (`endRefreshing`); set it to false on every completion path of `onRefresh`. | `CYLSearchView.beginRefreshing()`, `CYLSearchView.endRefreshing()` |
| `CYLSearchView.removeQuery` | Removes a query from that cache (`historyStore.removeQuery(_:)`). Android only so far. | `CYLSearchSuggestionCache.removeQuery`, `CYLSearchMirroredSuggestionCache.removeQuery(_:)` |
| `CYLSearchView.resultMatchHighlightColor` | — | `CYLSearchView.resultMatchHighlightColor` |
| `CYLSearchView.results` | The results of the current query (the core's `resultsDataSource`): listed under the bar instead of the suggestions while the query is not empty. Update them in `onTextChange` / `onSubmit`. | `CYLSearchViewDataSource`, `CYLSearchViewDataSource.-searchView:resultsForQuery:`, `CYLSearchView.resultsDataSource`, `CYLSearchView.searchResults` and 1 more |
| `CYLSearchView.resultsHeaderTextColor` | The color of the results header text. | `CYLSearchView.resultsHeaderTextColor`, `CYLSearchViewSettings.apply(_:)` |
| `CYLSearchView.resultsHeaderTitleProvider` | What the header above the results says for a query (iOS `resultsHeaderTitleProvider`); null shows no header. It is asked in JavaScript as the query changes. | `CYLSearchView.resultsHeaderTitleProvider` |
| `CYLSearchView.selectsAllOnFocus` | Whether the whole text of the page's search bar is selected when the field gets the focus (Android `searchBarView.selectsAllOnFocus`). Left out, it is what `urlFieldInput` sets, else the core's default, false. | `CYLSearchView.searchBarView`, `CYLSearchBarView.selectsAllOnFocus` |
| `CYLSearchView.setActive` | Opens or closes the search (`setActive(_:animated:)`). | `CYLSearchView.setActive(_:animated:)` |
| `CYLSearchView.showEmptyView` | Shows CYLTableViewPlaceHolder's placeholder under the bar; nothing happens while the query is empty. | `CYLSearchController.showEmptyView(text:detailText:buttonTitle:buttonAction:)`, `CYLSearchController.showEmptyView(scenario:)` |
| `CYLSearchView.showSuggestions` | Lists the suggestions that match the query. | `CYLSearchView.showSuggestions()` |
| `CYLSearchView.showsCopiedTextTag` | Shows the reserved "Text that you copied" tag while the clipboard holds text (Android core). Default false. | `CYLSearchView.showsCopiedTextTag` |
| `CYLSearchView.showsEmptyResultsPlaceholder` | Shows CYLTableViewPlaceHolder's placeholder while a query matches nothing. | `CYLSearchView.showsEmptyResultsPlaceholder` |
| `CYLSearchView.showsEmptySuggestionsPlaceholder` | Whether a placeholder shows while the query is empty and nothing is cached. | `CYLSearchView.showsEmptySuggestionsPlaceholder` |
| `CYLSearchView.showsHistoryAndSuggestionsLaunchView` | Makes the built-in launch view one tag list with two sections (Android `showsHistoryAndSuggestionsLaunchView`): the submitted queries, newest first, with the clear button, then `suggestions` under `suggestionsSectionTitle`. A section wit… | `CYLSearchView.showsHistoryAndSuggestionsLaunchView` |
| `CYLSearchView.showsLaunchViewUntilTextChanges` | Whether a launch view also shows while the field has text, until the person changes that text (Android `showsLaunchViewUntilTextChanges`): the page can open with `query` in the field, selected with `selectsAllOnFocus`, over the launch vi… | `CYLSearchView.showsLaunchViewUntilTextChanges` |
| `CYLSearchView.showsResults` | Lists `results` (sets the core's `resultsDataSource`); false keeps the suggestions only. | `CYLSearchView.resultsDataSource` (set it, or leave it nil) |
| `CYLSearchView.showsSuggestionCacheHeader` | Shows the header above the cached queries (the title and the trash button); false takes it away, for a page that clears the history with its own control (iOS `showsSuggestionCacheHeader`). | `CYLSearchView.showsSuggestionCacheHeader` |
| `CYLSearchView.showsSuggestionsForEmptyQuery` | Lists every suggestion while the query is empty. | `CYLSearchView.showsSuggestionsForEmptyQuery` |
| `CYLSearchView.showsSuggestionsLaunchView` | Makes the built-in launch view the launch view: the history, else `suggestions`, as folded tags. | `CYLSearchController.showsSuggestionsLaunchView` |
| `CYLSearchView.showsVoiceButton` | Shows the voice button in the search bar; see `onVoiceButtonTap`. | `CYLSearchView.searchBarView`, `CYLSearchBarView.showsVoiceButton` |
| `CYLSearchView.submitsOnSuggestionSelection` | Submits a suggestion as soon as it is tapped. | `CYLSearchView.submitsOnSuggestionSelection` |
| `CYLSearchView.suggestionBackgroundColor` | The background of the suggestion rows. | `CYLSearchView.suggestionBackgroundColor` |
| `CYLSearchView.suggestionCache` | A store of yours in place of the built-in one of `suggestionCachePolicy` (`suggestionCache`). Keep one instance: a new one is read again. A change you make to the store yourself shows when the page gets another instance. Android only so… | `CYLSearchMirroredSuggestionCache`, `CYLSearchMirroredSuggestionCache.init(onChange:String?:)`, `CYLSearchMirroredSuggestionCache.replace(_:)`, `CYLSearchView.suggestionCache` and 1 more |
| `CYLSearchView.suggestionCacheFooterTitle` | A text button under the cached queries that clears them. | `CYLSearchView.suggestionCacheFooterTitle` |
| `CYLSearchView.suggestionCacheName` | Separates the caches of different search pages. | `CYLSearchView.suggestionCacheName` |
| `CYLSearchView.suggestionCachePolicy` | Where submitted queries are cached: "none", "database" (default), "userDefaults" or "sandboxFile". | `CYLSearchSuggestionCachePolicy`, `CYLSearchSuggestionCachePolicy.none`, `CYLSearchSuggestionCachePolicy.database`, `CYLSearchSuggestionCachePolicy.userDefaults` and 2 more |
| `CYLSearchView.suggestionFilter` | Whether a suggestion matches the query (iOS `suggestionFilter`), in place of the native "contains" test. It runs in JavaScript over `suggestions` and the submitted queries as the query changes. An empty query lists as without it. | `CYLSearchView.suggestionFilter` |
| `CYLSearchView.suggestionImage` | The icon before each suggestion: an image location; "" shows none. | `CYLSearchView.suggestionImage` |
| `CYLSearchView.suggestionImageTintColor` | The tint of that icon. | `CYLSearchView.suggestionImageTintColor` |
| `CYLSearchView.suggestionLineBreakMode` | How a long suggestion is cut. | `CYLSearchView.suggestionLineBreakMode` |
| `CYLSearchView.suggestionStyle` | "tags" (CollectionViewClassifyMenu's tag list, the default) or "list" (one row each). | `CYLSearchSuggestionStyle`, `CYLSearchSuggestionStyle.list`, `CYLSearchSuggestionStyle.tags`, `CYLSearchView.suggestionStyle` |
| `CYLSearchView.suggestionTextColor` | The color of the suggestion text. | `CYLSearchView.suggestionTextColor`, `CYLSearchViewSettings.apply(_:)` |
| `CYLSearchView.suggestions` | The suggestions to filter as the text changes (iOS `suggestions`). | `CYLSearchView.suggestions` |
| `CYLSearchView.suggestionsFoldControlContent` | What it shows: "icon" (default), "title" or "iconAndTitle". | `CYLSearchView.suggestionsFoldControl` |
| `CYLSearchView.suggestionsFoldControlPosition` | The tag suggestions' fold control: "none", "inline" (default), "bottom", "topTrailing" or "topLeading". | `CYLSearchView.suggestionsFoldControl` |
| `CYLSearchView.suggestionsFoldedRowCount` | The rows of tag suggestions shown while folded; 0 shows every row. | `CYLSearchView.suggestionsFoldedRowCount` |
| `CYLSearchView.suggestionsSectionTitle` | The title of the suggestions section of that launch view (Android `suggestionsSectionTitle`); left out, it is the localized "Popular searches". | `CYLSearchView.suggestionsSectionTitle` |
| `CYLSearchView.urlFieldInput` | The URL field preset on the page's search bar (Android `searchBarView.applyURLFieldInput()`): the URL keyboard, no capitalization, no correction, Go as the return key, `selectsAllOnFocus`, Cancel while editing and `isURLField`. It is app… | `CYLSearchView.searchBarView`, `CYLSearchBarView.applyURLFieldInput()` |
| `CYLSearchViewState` | What the native search page shows now (`getState()`). | `CYLSearchView` (iOS reads the properties of the view) |
| `CYLSearchViewState.filteredSuggestions` | The suggestions that match the current query. | `CYLSearchView.filteredSuggestions` |
| `CYLSearchViewState.history` | The submitted queries of the page's cache, newest first (`historyStore.cachedQueries()`). | `CYLSearchView.suggestionCache`, `CYLSearchSuggestionCache.cachedQueries` |
| `CYLSearchViewState.isActive` | Whether the search is open. | `CYLSearchController.isActive`, `CYLSearchView.isActive` |
| `CYLSearchViewState.isEmptyViewShowing` | Whether the placeholder of `showEmptyView` is on screen. | `CYLSearchController.isEmptyViewShowing` |
| `CYLSearchViewState.isRefreshing` | Whether the results refresh. | `CYLSearchView.isRefreshing` |
| `CYLSearchViewState.listsContent` | False while nothing is listed under the bar. | `CYLSearchView.listsContent` |
| `CYLSearchViewState.searchBarMaxY` | The bottom edge of the search field in the native view, in dp. | `CYLSearchController.searchBarMaxY` |
| `CYLSearchViewState.searchOpen` | The same state under its other iOS name. | `CYLSearchController.searchOpen`, `CYLSearchView.searchOpen` |
| `CYLTagListView` | CollectionViewClassifyMenu's tag list (the view of the tag style): it takes the height its tags need, folded to two rows behind a chevron by default. | `CYLSearchTagListStyle`, `CYLSearchTagListStyle.tagContentHorizontalInset`, `CYLSearchTagListStyle.applyDefaults(to:)`, `CYLSearchTagListStyle.applyDefaultStyle(to:)` |
| `CYLTagListView.allowsSmearSelection` | A drag that starts on a tag selects every tag it crosses (CollectionViewClassifyMenu `allowsSmearSelection`), with `selectionMode` "multiple" and not while editing; `onSmearingChange` reports it. Default false. | `CYLTagListView.allowsSmearSelection` (CollectionViewClassifyMenu) |
| `CYLTagListView.backgroundStyle` | The background of every tag: "liquidGlass" is the Liquid Glass material (flat where the system draws none), "flat" or "" (default) the tag's own colors. The one parameter that turns a list into Liquid Glass tags (CollectionViewClassifyMe… | `CYLSearchTagListStyle.tagBackgroundStyle`, `CYLSearchTagListStyle.backgroundStyle(named:)`, `CYLSearchTagListStyle.applyBackgroundStyle(named:to:)` |
| `CYLTagListView.colorScheme` | "light" or "dark". | N/A: carries React Native's color scheme to the native view; an iOS view follows its trait collection |
| `CYLTagListView.columns` | More than 0 shows the tags as a grid of that many plain titles per row (CollectionViewClassifyMenu's `gridStyle(itemsPerRow:)`, the iOS example's discover topics); 0 (default) is the flowing capsule tags. | `CYLSearchTagListStyle.applyGrid(columns:to:)` |
| `CYLTagListView.editing` | Editing mode (iOS `setEditing(_:animated:)`): a cross on each tag (`onTagDelete`) and dragging (`onTagMove`). | `CYLTagListView.setEditing(_:animated:)` (CollectionViewClassifyMenu), `CYLTagListView.isEditing` (CollectionViewClassifyMenu) |
| `CYLTagListView.foldControlContent` | What it shows: "icon" (default), "title" or "iconAndTitle". | `CYLMenuFoldControl.content` (CollectionViewClassifyMenu) |
| `CYLTagListView.foldControlPosition` | The fold control: "none", "inline" (default), "bottom", "topTrailing" or "topLeading". | `CYLMenuFoldControl.position` (CollectionViewClassifyMenu) |
| `CYLTagListView.foldedRowCount` | The rows shown while folded; 0 shows every row. | `CYLTagListView.defaultVisibleRows` (CollectionViewClassifyMenu) |
| `CYLTagListView.onClearButtonTap` | — | `CYLTagListView.clearButtonHandler` (CollectionViewClassifyMenu) |
| `CYLTagListView.onHeightChange` | The height the tags need at the view's width (folding and unfolding change it). | `CYLMenuDelegate.menu(_:didChangeContentHeight:)` (CollectionViewClassifyMenu), `CYLTagListView.contentHeight` (CollectionViewClassifyMenu) |
| `CYLTagListView.onRefreshButtonTap` | — | `CYLMenuDelegate.menu(_:didTapMoreButtonInSection:)` (CollectionViewClassifyMenu) |
| `CYLTagListView.onRenameRequest` | — | `CYLTagListView.renameRequestHandler` (CollectionViewClassifyMenu) |
| `CYLTagListView.onReorderingChange` | A drag to reorder started or ended (CollectionViewClassifyMenu `menuDidChangeReordering`; the mini program's `reorderingchange`). The native list already holds an ancestor scroll view during the drag; this reports the state. Android and… | `CYLMenuDelegate.menu(_:didChangeReordering:)` (CollectionViewClassifyMenu) |
| `CYLTagListView.onSmearingChange` | A smear selection started or ended (CollectionViewClassifyMenu `menuDidChangeSmearing`; the mini program's `smearingchange`). Android and iOS, as `onReorderingChange`. | `CYLMenuDelegate.menu(_:didChangeSmearing:)` (CollectionViewClassifyMenu) |
| `CYLTagListView.onTagDelete` | — | `CYLTagListView.tagDeleteHandler` (CollectionViewClassifyMenu) |
| `CYLTagListView.onTagMove` | — | `CYLTagListView.tagMoveHandler` (CollectionViewClassifyMenu) |
| `CYLTagListView.onTagSelect` | — | `CYLTagListView.tagClickHandler` (CollectionViewClassifyMenu) |
| `CYLTagListView.sectionTitle` | The section's header title; empty hides the header. | `CYLMenuDataSource.menuTitle` (CollectionViewClassifyMenu) |
| `CYLTagListView.selectedIds` | The ids of the selected tags (with `selectionMode` "multiple"). | `CYLTagListView.selectedIndexPaths` (CollectionViewClassifyMenu), `CYLMenuDataSource.menuIdentifierForItem` (CollectionViewClassifyMenu) (the identifiers of the items at those index paths) |
| `CYLTagListView.selectionMode` | "none" (default: taps report `onTagSelect` and select nothing) or "multiple". | `CYLTagListView.selectionMode` (CollectionViewClassifyMenu) |
| `CYLTagListView.showsClearButton` | A trash button in the header (iOS `menuShowsClearButton(forSection:)`): `onClearButtonTap`. | `CYLMenuDataSource.menuShowsClearButton` (CollectionViewClassifyMenu) |
| `CYLTagListView.showsRefreshButton` | A refresh icon (the SF Symbol "arrow.clockwise", a localized VoiceOver label) at the trailing end of the header, in place of the More button's three dots (iOS `menuShowsMoreButton(inSection:)`, the core's `CYLSearchTagListHeader`): `onRe… | `CYLSearchTagListHeader`, `CYLSearchTagListHeader.refreshAccessibilityLabel`, `CYLSearchTagListHeader.applyRefreshIcon(to:)` |
| `CYLTagListView.supportsRenaming` | While editing, an edit icon before each cross; it and a title tap send `onRenameRequest` (the host renames by id and sends the new `tags`). | `CYLMenuDataSource.menuRenameItem` (CollectionViewClassifyMenu), `CYLTagListView.renamesOnTitleTapWhileEditing` (CollectionViewClassifyMenu) (renaming is offered when the data source implements it) |
| `CYLTagListView.tagCornerRadius` | The corner radius of every tag of this list (`CYLSearchTagListStyle.tagCornerRadius`, on iOS one value for every list): left out (or below 0) is the core's value, a capsule; 0 is square corners. Not used with `columns`. Android only so far. | `CYLSearchTagListStyle.tagCornerRadius` |
| `CYLTagListView.tagIds` | The tags' ids, one per title (iOS `menuIdentifierForItem(at:)`): kept by renaming and reordering, and reported by the events. Empty: the titles are the ids. | `CYLMenuDataSource.menuIdentifierForItem` (CollectionViewClassifyMenu) |
| `CYLTagListView.tagImageLabels` | The accessibility label of each tag's image, localized, one entry per tag ("" for none): VoiceOver and TalkBack read it as the tag's value (for the hot icon, "Hot"). | `CYLMenuDataSource.menuImageForItem` (CollectionViewClassifyMenu) (the image's `accessibilityLabel`, which the tag reads) |
| `CYLTagListView.tagImages` | An image after each tag's title, one entry per tag (a file URL or path, "" for none), shown at its own size: the discover topics' hot icon. Empty means no images. | `CYLMenuDataSource.menuImageForItem` (CollectionViewClassifyMenu), `CYLMenuStyle.imagePlacement` (CollectionViewClassifyMenu), `CYLMenuDataSource.menuKeepsImageSizeForItem` (CollectionViewClassifyMenu) (trailing, at the image's own size) |
| `CYLTagListView.tagSubtitles` | The subtitle of each tag, one entry per tag ("" for none): a long press on a tag with one shows it in a small callout with an arrow (CollectionViewClassifyMenu's `longPressAction` callout, `menuSubtitleForItem`); a tap is unchanged. Andr… | `CYLMenuDataSource.menuSubtitleForItem` (CollectionViewClassifyMenu) |
| `CYLTagListView.tags` | The titles of the tags. | `CYLTagListView.setTags(withTitles:colors:)` (CollectionViewClassifyMenu) |
| `CYLTagListView.titleMaxLines` | The most lines a tag's title may wrap onto: 1 (default, truncated), 0 no limit, n at most n lines (ClassifyMenu's `titleMaxLines`). | `CYLMenuStyle.titleMaxLines` (CollectionViewClassifyMenu) |
| `CYL_SEARCH_BAR_OPTION_KEYS` | The props of the bar that cross to the native view as one JSON value (`optionsJSON`), under their iOS names. | N/A: sorts or renames the props the component sends to the native view |
| `CYL_SEARCH_VIEW_SETTING_KEYS` | The names of `CYLSearchViewSettings`, which the component takes out of its props. | N/A: sorts or renames the props the component sends to the native view |
| `CYL_TAG_TITLE_SINGLE_LINE` | `titleMaxLines` of a tag list: one line, the default; a title too wide for its tag is truncated. | `CYLTagTitleMaxLines.single` (CollectionViewClassifyMenu) |
| `CYL_TAG_TITLE_UNLIMITED` | `titleMaxLines` of a tag list: no limit, a title wraps onto as many lines as it needs. | `CYLTagTitleMaxLines.unlimited` (CollectionViewClassifyMenu) (the packages write 0, iOS `Int.max`) |
| `cylAccessoriesJSON` | The views after the text as the JSON array the native bar reads; "" for none. | N/A: turns a value into what crosses to the native view; iOS code passes the typed value |
| `cylAccessoryJSON` | The accessory as the JSON the native bar reads; "" for none. | N/A: turns a value into what crosses to the native view; iOS code passes the typed value |
| `cylAppearanceJSON` | The appearance as the JSON the native bar reads; "" for none. | N/A: turns a value into what crosses to the native view; iOS code passes the typed value |
| `cylBarForwards` | The native values of a bar's accessory, font and appearance props: the iOS names (`leadingView`, `trailingAccessoryViews`, `showsLeadingView`, `showsTrailingAccessoryViews`, `appearanceStyle`) win over the names of the first QMUI port (`… | N/A: sorts or renames the props the component sends to the native view |
| `cylDefaultSearchBarAppearance` | A copy of the style `setCylDefaultSearchBarAppearance` set. | `CYLSearchBarAppearance.default` |
| `cylFontJSON` | The font as the JSON the native bar reads; "" for none. | N/A: turns a value into what crosses to the native view; iOS code passes the typed value |
| `cylInsetsArray` | The margins as the native [top, left, bottom, right] array; undefined sends none. | N/A: turns a value into what crosses to the native view; iOS code passes the typed value |
| `cylListForwards` | The native values of a list's props that were renamed for the iOS names: `noResultsText` (was `emptyViewText`), `scrimColor` (`dimmingColor`), `suggestions` (`launchSuggestions`), `suggestionCachePolicy` (`historyPolicy`) and `suggestion… | N/A: sorts or renames the props the component sends to the native view |
| `cylResultsForQuery` | The results of a text for a list that stands for `resultsQuery`: results of another text are not shown (a late answer never fills the list of a newer text), as the native list does. | N/A: the logic of the TypeScript components, exported for their tests; the iOS core does this inside its views |
| `cylSearchBarAppearance` | The style a bar sends: its own, over `defaults` when it uses the default appearance. | N/A: the logic of the TypeScript components, exported for their tests; the iOS core does this inside its views |
| `cylSearchBarHasItem` | Whether `items` holds an item of the style (iOS `hasItem(of:)`). | `CYLSearchBarView.hasItem(of:)` |
| `cylSearchBarItemsJSON` | The items as the JSON the native bar reads (`CYLSearchBarItem itemWithDictionary:` / `fromMap`), without handlers. | N/A: turns a value into what crosses to the native view; iOS code passes the typed value |
| `cylSearchBarOptions` | Takes the `CYL_SEARCH_BAR_OPTION_KEYS` out of `props`: those that are set become `optionsJSON` ("" for none, which keeps what the native core has); `contentInsets` and the accessory margins are sent as [top, left, bottom, right]. `rest`… | N/A: sorts or renames the props the component sends to the native view |
| `cylSearchBarSelectedItem` | The tapped item for a native `onItemSelect` event, after calling its own `onPress`; undefined for an unknown index. | N/A: the logic of the TypeScript components, exported for their tests; the iOS core does this inside its views |
| `cylSearchBarStateRequests` | The open `getState()` questions of one bar: each has a number the native view sends back with its answer. | N/A: the logic of the TypeScript components, exported for their tests; the iOS core does this inside its views |
| `cylSearchButtonLookJSON` | The search button's look as the core's map has it; "" for none. | N/A: turns a value into what crosses to the native view; iOS code passes the typed value |
| `cylSearchNavigationBarStandardHeight` | The height of a navigation bar below the status bar (`CYLSearchNavigationBar.standardHeight`): 44 on iOS, 56 on Android, as each native core has it. | `CYLSearchNavigationBar.standardHeight` |
| `cylSearchViewSettingsJSON` | The settings as the JSON the Android core reads (`CYLSearchViewSettings`), "" when none is set. The filter and the header answer for `query`; the filter sees the submitted queries (`history`) and `suggestions`. | N/A: turns a value into what crosses to the native view; iOS code passes the typed value |
| `cylSearchViewShowsResults` | Whether the search page lists results: the explicit `showsResults`, else whether `results` is given. | N/A: the logic of the TypeScript components, exported for their tests; the iOS core does this inside its views |
| `cylSearchViewSplit` | Splits the settings off the other props of the search page. | N/A: sorts or renames the props the component sends to the native view |
| `cylSearchViewSuggestionStyle` | The suggestion style `CYLSearchView` sends to the core: `"tags"` (folded, the fold control as the last tag) unless the app asks for `"list"`, as the core's default. | N/A: the logic of the TypeScript components, exported for their tests; the iOS core does this inside its views |
| `cylSplitMatch` | The text split around the first match of `query`, case and diacritic insensitive like the core's `highlightsResultMatches` (`range(of:options: [.caseInsensitive, .diacriticInsensitive])`): `match` is the text of the result as written, no… | N/A: the logic of the TypeScript components, exported for their tests; the iOS core does this inside its views |
| `cylTagSubtitles` | The `tagSubtitles` of a tag list for `count` tags: one entry per tag, "" where a tag has no subtitle, so a list shorter or longer than the tags never misaligns the callouts. | N/A: the logic of the TypeScript components, exported for their tests; the iOS core does this inside its views |
| `setCylDefaultSearchBarAppearance` | Sets the app-wide style of the bars with `usesDefaultAppearance` (a change to iOS `CYLSearchBarAppearance.default`). A bar takes the value there is when it is created; what is left out keeps the core's own default. | `CYLSearchBarAppearance.default` |
| `useCYLSearchLoadState` | — | `CYLSearchBarView.bindLoadState(_:hudContainer:)`, `CYLSearchBarView.bindLoadState(_:)` |
