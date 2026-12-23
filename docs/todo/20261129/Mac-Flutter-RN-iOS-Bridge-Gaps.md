# Mac session: the iOS halves of the Flutter and React Native bridges

Written 2026-11-29 by a Windows session on `feat/harmonyos-parity`. A Windows session does not write or verify iOS
code ([workflow.md](../../instructions/workflow.md), "Sessions by platform"), so no Swift or Objective-C changed for
anything below. Tables: [flutter-api-alignment.md](../../flutter-api-alignment.md),
[react-native-api-alignment.md](../../react-native-api-alignment.md). A row marked
`[Android only: the iOS bridge does not read …]` belongs to this list.

How this list was made: the generators search the text of each bridge for the name. That search was not run on a
device, and a name found in the iOS text does not prove the iOS side behaves like the Android side.

## 1. Gaps that were there before this work

| Package | The iOS bridge ignores |
|:---|:---|
| React Native | `searchButtonImage`, `animatesBackButton`, `CYLSearchListView`'s `hidesSearchBarWhenEmptyViewShowing` |
| Flutter | `animatesBackButton` (it reads `searchButtonImage`) |

## 2. The look of a bar item: the Swift core first

`CYLSearchBarItem.item(dictionary:)` (`Sources/CYLSearchBar/CYLSearchBarView.swift`) must read these keys, as the
Android `CYLSearchBarItem.fromMap` now does: `selectedImage`, `itemAccessibilityLabel`, `tintColor`, `backgroundColor`, `selectedBackgroundColor`, `borderColor`, `badgeColor`, `cornerRadius`, `borderWidth`, `itemHeight`, `badgeSize`, `imageSize`, `contentInsets`, `badgeContentInsets`, `imagePositionAdjustment`, `titlePositionAdjustment`, `badgePositionAdjustment`.
A key that is left out keeps the item's default. Both iOS bridges already pass each whole item map to the core
(`setItemsWithDictionaries:` in `CylsearchBarView.mm`, `setItems(dictionaries:)` in `FlutterCylsearchPlugin.swift`),
so this part needs the Swift parser only.

| Keys | Value |
|:---|:---|
| `selectedImage` | An image name, resolved as `image` is |
| `itemAccessibilityLabel` | String |
| `tintColor`, `backgroundColor`, `selectedBackgroundColor`, `borderColor`, `badgeColor` | Flutter sends an ARGB number; React Native sends `"#RRGGBB"` or `"#AARRGGBB"` |
| `cornerRadius`, `borderWidth`, `itemHeight`, `badgeSize` | Number, in points |
| `imageSize` | `[width, height]` |
| `contentInsets`, `badgeContentInsets` | `[left, top, right, bottom]`, in both packages |
| `imagePositionAdjustment`, `titlePositionAdjustment`, `badgePositionAdjustment` | `[x, y]` |

To check on iOS: the Android core documents its item insets as start, top, end, bottom, and both packages send
`left` first. In a right-to-left layout the two readings differ; match what the Swift properties do and say so.

## 3. Search bar settings

Flutter sends them in the `options` map of the `update` call and of the creation parameters; React Native sends them
in the `optionsJSON` prop. The names are the iOS property names.

- Flutter (39): `isEditable`, `cursorColor`, `fieldHeight`, `contentInsets`, `fieldBorderWidth`, `searchIconTintColor`, `itemTintColor`, `fieldBackgroundImage`, `cancelButtonEndsEditing`, `clearsTextOnCancel`, `clearsTextOnEndEditing`, `navigationIcon`, `navigationImage`, `navigationAccessibilityLabel`, `navigationBackgroundColor`, `navigationShadowOpacity`, `showsVoiceButton`, `voiceImage`, `showsSubmitButton`, `submitImage`, `clearImage`, `keyboardType`, `returnKeyType`, `autocapitalizationType`, `autocorrectionType`, `isSecureTextEntry`, `maximumTextLength`, `isIconified`, `iconifiedByDefault`, `expansionAnimation`, `iconPosition`, `animationDuration`, `minimumTextLength`, `searchIndicatorColor`, `unselectedSearchAlpha`, `searchFieldWidth`, `newSearchImage`, `removeSearchImage`, `dismissesKeyboardOnOutsideTouch`.
- React Native (38): `isEditable`, `cursorColor`, `fieldHeight`, `contentInsets`, `fieldBorderWidth`, `searchIconTintColor`, `itemTintColor`, `fieldBackgroundImage`, `cancelButtonEndsEditing`, `clearsTextOnCancel`, `clearsTextOnEndEditing`, `navigationIcon`, `navigationImage`, `navigationAccessibilityLabel`, `navigationBackgroundColor`, `navigationShadowOpacity`, `showsVoiceButton`, `voiceImage`, `showsSubmitButton`, `submitImage`, `clearImage`, `keyboardType`, `returnKeyType`, `autocapitalizationType`, `autocorrectionType`, `isSecureTextEntry`, `maximumTextLength`, `isIconified`, `iconifiedByDefault`, `expansionAnimation`, `iconPosition`, `animationDuration`, `searchIndicatorColor`, `unselectedSearchAlpha`, `searchFieldWidth`, `newSearchImage`, `removeSearchImage`, `dismissesKeyboardOnOutsideTouch`.
  `minimumTextLength` is not in this list: it is a native prop that `CylsearchBarView.mm` already reads.

| Value | Flutter `options` | React Native `optionsJSON` |
|:---|:---|:---|
| Colors | ARGB number | `"#RRGGBB"` or `"#AARRGGBB"` |
| The bar's `contentInsets` | `[left, top, right, bottom]` | `[top, left, bottom, right]` |
| Images | An asset key of the app (`cylFlutterAssetImage`) | A URL, a file URI or a resource name |
| `animationDuration` | Seconds | Seconds |
| `navigationIcon` | `none`, `arrow`, `search` | The same |
| `iconPosition` | `trailing`, `center`, `leading` | The same |
| `expansionAnimation` | `fade`, `circularReveal` | The same |
| `keyboardType` | `text`, `emailAddress`, `url`, `phone`, `number`, `decimal` | The same (`CYLSearchKeyboardType`) |
| `returnKeyType` | A Dart `TextInputAction` name; Android reads `search`, `go`, `done`, `send`, `next` | `search`, `go`, `done`, `send`, `next` |
| `autocapitalizationType` | `none`, `words`, `sentences`, `characters` | The same four |
| `autocorrectionType` | `systemDefault`, `no`, `yes` | `default`, `no`, `yes` |
| `isEditable` | Sent only as `false` | A boolean |

Behaviour to match (`CYLFlutterBarOptions.kt`, `CylsearchBarOptions.kt`):

1. A key that was never sent leaves the core's own value, including what a preset set.
2. A key that was sent and then left out gets back the value the bar had before the first one. A value that cannot be
   read does the same.
3. An image is loaded once for each location, a load that finishes after another value was sent is dropped, and taking
   it back sets `nil` (the getters of some images answer the built-in icon, so writing the read value back would pin it).
4. `isIconified` is applied only when the host sends a new value, because the user changes it too.
5. The options are applied after the other settings, so a value sent here wins over a preset.
6. `isEditable: false` answers `searchBarViewShouldBeginEditing` with `false`.

## 4. Events

| Delegate call | Flutter channel method | React Native event |
|:---|:---|:---|
| Did begin editing | `didBeginEditing` | Part of `onActiveChange` |
| Did end editing | `didEndEditing` | Part of `onActiveChange` |
| Tap while not editable | `didTapWhileNotEditable` | `onTapWhileNotEditable` |
| Voice button | `didTapVoiceButton` | `onVoiceButtonTap` |
| Navigation button | `didTapNavigationButton` | `onNavigationButtonTap` |
| Iconified changed | `didChangeIconified` with `iconified` (boolean) | `onIconifiedChange` with `iconified` |

## 5. Calls, state, submit question and appearance (batch 3)

Core first, the Swift core already has the members; this is bridge work. The Android core gained three members for it:
`submitFromKeyboard()`, `setSearchButtonLook(_)` and `CYLSearchBarAppearance.defaultChanges`. iOS needs the
first two behaviours in its bridges (an editing bar's held submit must still run `editingSubmitHandler`; the search
button look must survive a rebuild of the button); iOS `CYLSearchBarAppearance.default` is already changeable.

| What | Flutter (method channel) | React Native |
|:---|:---|:---|
| Calls | `setText` {text, submit}, `submit` (answers a boolean), `performFirstLevelTap`, `hideBackButton` {animated}, `hideKeyboard`, `setIconified` {iconified, animated} | Commands `setText`, `submit`, `performFirstLevelTap`, `hideBackButton`, `hideKeyboard`, `setIconified`, `beginNewSearch`, `completeSearch`, `selectSearch`, `approveSubmit`, `requestState` |
| State | `state` answers {selectedIndex, selectedSearchIndex, isEditingNewSearch, isBackButtonShown, backButtonProgress, isEmbeddedInNavigationBar}; indexes are -1 for none | `requestState(requestId)`, answered by the `onBarState` event with `requestId` and the same six values |
| Submit question | With `asksBeforeSubmit`, answer the delegate `false`, call Dart's `shouldSubmitText` {text} and, on `true`, run the keyboard's submit if the text is unchanged | With `asksBeforeSubmit`, send `onShouldSubmitText` {text}; `approveSubmit(text)` runs it |
| Default appearance | `usesDefaultAppearance`: apply the core default before the other settings | The prop exists on iOS |
| Search button | `searchButtonLook` map (item look keys, `badgeValue`, `accessibilityIdentifier`; empty takes it back) | `searchButtonLookJSON`, the same keys |
| Appearance keys | `font` {size, weight 100 to 900}, `searchIconImage`, `clearIconImage`, `textFieldBackgroundImage`, `barBackgroundImage`, `barBorderColor`, `hidesBarBackground` | The same, with `weight` as `regular`, `medium`, `semibold` or `bold`, plus `fieldBorderColor` and `barBackgroundColor` |
| Bar prop | — | `fieldBorderColor` in `optionsJSON` |

Until then:

- The React Native JavaScript does not send the new commands on iOS (`Platform.OS`), except `setText` (done
  2026-12-24), `getState()` answers null and `asksBeforeSubmit` is false. `CylsearchBarView.mm` does not implement the
  other new methods of the generated command protocol.
- The Flutter controller answers null or false when the iOS view has no such method.
- When the iOS half is done, remove the names from `ANDROID_ONLY` in the two generators.

## 6. Search page, list, items, presets and tag list (batch 4)

Android has these; the iOS halves are open. The Swift core has the underlying members unless the row says otherwise.
React Native's codegen protocols gained commands that `CylsearchView.mm` and `CylsearchListView.mm` do not
implement. The iOS build compiled on 2026-12-24 at `df2e71e`.

| What | Flutter (method channel) | React Native |
|:---|:---|:---|
| Search page settings | `pageSettings` map in the view parameters (keys: see Android `CYLSearchViewSettings.apply`); a key left out restores the previous value | `settingsJSON` prop, the same keys |
| Dart / JS functions | `suggestionFilter` is sent as `suggestionMatches`, `resultsHeaderTitleProvider` as `resultsHeaderTitle` and `resultsHeaderQuery`; re-sent when the text or the history changes | The same |
| Page reports | With `reportsContent`, send `didChangeContent` ({listsContent}); events `willShowEmptyView`, `didChangeFocus`, `voiceButtonClicked`; `navigationButtonClicked` only with `handlesNavigationButton` (else the default close) | With `reportsPage`, `onSearchPageChange` {barBottom, listsContent, historyJSON}; `onWillShowEmptyView`, `onFocusChange`, `onVoiceButtonTap`, `onNavigationButtonTap` (with `handlesNavigationButton`) |
| Page calls | `state`, `showSuggestions`, `dismissSuggestions`, `showEmptyView` (answer its button with `emptyViewButton`), `hideEmptyView` | Commands `setActive`, `closeSearch`, `showSuggestions`, `dismissSuggestions`, `showEmptyView`, `hideEmptyView`, `requestState` (answer: `onSearchViewState` {requestId, stateJSON}); `onEmptyViewButtonPress` |
| Page state | isActive, searchOpen, isRefreshing, isEmptyViewShowing, searchBarMaxY, filteredSuggestions, listsContent | The same |
| List empty view | — (a Dart widget) | Commands `showEmptyView` (JSON: scenario, or text, detailText, buttonTitle), `hideEmptyView`, `requestState` (answer: `onListState` {requestId, isEmptyViewShowing}); `onEmptyViewButtonPress` |
| Item look | Item keys `animatedImage` {images, duration}, `titleTextAttributes` and `badgeTextAttributes` {normal, selected, disabled: {color, fontSize, weight}}; the Swift item parser must read them (core first) | The same |
| Bar preset | `preset` (navigationField, pill, rounded, outlined, centeredCapsule): apply `applyPreset` only when it changes, then the appearance and options again; while set, skip searchBarStyle, fieldShadowOpacity, centersPlaceholder, navigationFieldStyle | `preset` prop, the same |
| Tag corner radius | `tagCornerRadius` of the tag list: set `CYLSearchTagListStyle.tagCornerRadius` for that list's defaults, then restore it | `tagCornerRadius` prop (below 0: the core's value) |
| History calls | `addQuery`, `removeQuery` on the page (`history`, `clearHistory` exist) | Commands `addQuery`, `removeQuery`, `clearHistory`; the state holds `history` |
| Taking a preset back | Restore the field values saved before the first preset (Android `saveFieldLook()`; the plain preset is not the look of a new bar) | The same, then write `fieldShadowOpacity`, `searchBarStyle` and `showsSearchIcon` again |

`CYLSearchViewSettings`, `CYLSearchListView.showEmptyView(scenario)` and the three new item keys are in the Android
core; `docs/ios-api-alignment.md` has not been regenerated since an older commit, so it does not list them.

## 7. App's own history store and CYLSearchResources (batch 5)

Android has these (core: public `CYLSearchResources.suggestionCache`, `imagePNGData`, `CYLSearchMirroredSuggestionCache`
and `CYLSearchView.useMirroredSuggestionCache`). The iOS halves are open; `CYLSearchSuggestionCache` is synchronous, so
the iOS bridge needs the same mirrored store (core first) that lists a copy and reports each change.

| What | Flutter | React Native |
|:---|:---|:---|
| Own store | With `ownsSuggestionCache` in the view parameters, set the mirrored store after the policy and the name; send `suggestionCacheCall` {call, query} for addQuery, removeQuery, removeAllQueries; take `setCachedQueries` (a list) | Prop `ownsSuggestionCache`, event `onSuggestionCacheCall` {call, query}, command `setCachedQueries` (a JSON array) |
| Package calls | Plugin channel `cyl_search/resources`: `localizedString` {key, language}, `image` {name} (PNG data or nil), `suggestionCache` {policy, name, call, query}, answering the queries | TurboModule `CylsearchResources` (`src/NativeCylsearchResources.ts`): `localizedString`, `image` (data URI or ""), `suggestionCache`; add it to `codegenConfig.ios.modulesProvider` in `package.json` |

Without a native half Dart catches `MissingPluginException` and TypeScript finds no module, so the calls answer a
string's key, a null image and an empty store.

## 8. Package members the iOS code lacks (the open rows of the reverse tables)

Core first: add each to `Sources/CYLSearchBar`, then name it in a hand entry of
`scripts/wrapper-reverse-alignment.py` (or in its forward row).

| Package member | What iOS needs |
|:---|:---|
| Flutter `CYLSearchBarView.leadingViewMargins`, `trailingAccessoryViewsMargins` | Margins around the bar's leading and trailing accessory views. The Dart widget lays its accessories out itself |
| React Native `CYLSearchBarHandle.goBack` | A call that does what a tap on the back arrow does (the arrow slides out, then the handler runs); the iOS bridge only sends the event |
| React Native `CYLSearchViewState.listsContent` | A property that tells whether the page lists anything under the bar |

## Done when

Every row above is read or sent by the iOS bridge (and the Swift core for section 2), a test or a screenshot on a
simulator shows it, `python3 scripts/flutter-api-alignment.py` and `python3 scripts/react-native-api-alignment.py`
write no `[Android only: …]` note, and the score logs say so.
