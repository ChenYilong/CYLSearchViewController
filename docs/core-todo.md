# Core TODO

Features of the core (`Sources/CYLSearchBar`, Swift; mirrored in `android/merged/cylsearch` and wrapped by
the cross-platform packages) that are planned but not built yet. Implement them in the core first; the examples only
pass parameters.

## Core behavior rules

Rules every implementation of the core follows (iOS, Android, and the native views behind the cross-platform
packages). A test checks each rule.

1. **Focus alone changes nothing below the search bar (2026-11-13).** Focusing the search field (cursor shown, keyboard up) without typing changes nothing below the search bar: the area under it (the cached queries and their header, the suggestions, the empty placeholder) looks exactly as it does while the field is not focused. That area is updated only when the person changes the text (typing, deleting, pasting, the clear button, a selected suggestion) or when its data changes (a submitted query, the cache cleared).

## DONE (2026-11-13): focusing the field without typing must not change the suggestion area

- Context: the screenshot below (Android example, Tag style tab, after the cache work): the search opens with focus
  off; the person then taps the field (cursor and keyboard) without typing. The area below the bar must stay as it was
  before the tap; the core must not refresh it on focus, only on text changes (rule 1 above).

  ![Report: focus without typing](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/focus-without-typing-report.png) (commit 3a45eac, 2026-11-13)

- Requirements:
  1. Record the bug as a TODO with the screenshot (this entry).
  2. Write the rule into the instructions and the docs, in a core behavior section (created above).
  3. Fix it in the core on iOS and Android: focus and blur never change the list, the header or the placeholder; only
     text changes and data changes do. Add a test per platform.
- Prompt (verbatim): "全英文记录该内容为TODO 并附带截图：这个截图里有一个bug，只聚焦光标 调出键盘 不输入任何文字的时候，下方搜索框备选区 显示应该和未调出键盘，光标未聚焦时保持一致。只在用户有输入内容时 更新搜索框下方显示内容，将该规则记入instructions相关和docs相关文件，core核心逻辑实现章节，没有就新建。continue"
- Prompt (English): "Record this in English as a TODO with the screenshot: there is a bug in this screenshot. When the
  cursor is only focused and the keyboard raised, without typing any text, the suggestion area under the search field
  should look the same as when the keyboard is not raised and the cursor not focused. Update the content under the
  search field only when the person enters something. Write this rule into the instructions and docs files, in the core
  logic implementation section; create one if there is none."
- Result (2026-11-13):
  - Finding: neither core refreshes the area on focus. On iOS, `searchBarViewDidBeginEditing` / `DidEndEditing` only report
    focus to the delegate; on Android, focus runs `textStateChanged()`, which only updates the bar's own placeholder and
    clear button, without reporting a text change. In the report, the field in the second and third pictures had been
    focused by the verification script (it tapped the field to delete the text); the third picture is the correct
    empty-cache state after the trash button, not a change caused by focus.
  - The rule is now enforced by a test on each platform, with and without cached queries: before focus, while focused
    and after losing focus, the list, its header, the empty placeholder and the list's frame are identical
    (`testFocusAloneChangesNothingBelowTheSearchBar`, iOS 24/24; `focusAloneChangesNothingBelowTheSearchBar`, Android
    14/14).
- Status: DONE.

## DONE (2026-11-14; TODO 2026-11-13): a cache for the suggestion list, with cache policies

- Context (survey of the core and every example, 2026-11-13):
  - The Swift core has no cache: `CYLSearchView.suggestions` is set by the app, and the Discover pages (iOS, Android,
    Flutter) keep their recent searches in memory only (loaded from `search-discover.json`, lost on relaunch).
  - The only persistent store in the repository is the legacy Objective-C `CYLSearchController`
    (`CYLSearchViewController/Class/Controller/CYLSearchController.m`): the search history in `NSUserDefaults` under
    `kSearchHistory`, newest first, written after each search and after deleting a row (per-row delete icons
    `search_history_delete_icon_*`, history icon `SearchHistory`). It is the code to extract first.
  - No database is used anywhere (no SQLite, Core Data, Room or `SQLiteOpenHelper` in the core, the examples or the
    Android ports); no example offers more than one cache policy. So the best existing form is `NSUserDefaults` with
    a single policy; this task adds a database and a policy enum.
- Requirements:
  1. When the search field is focused, the suggestion list shows; by default its items come from the local cache.
  2. Each new query submitted (search tapped) is added to the cache, newest first, without duplicates; the next time
     the list opens, the query is there.
  3. A delete icon at the top right of the suggestion list clears the whole cache (with confirmation for
     accessibility: an announcement such as "Recent searches cleared").
  4. The cache lives in the core as public API, not in the examples.
  5. The cache policy is an enum, default the local cache. Storage forms ranked as asked: a database first (SQLite,
     available on every platform without a third-party dependency: `libsqlite3` on iOS, `SQLiteOpenHelper` on
     Android, `sqflite` or the native store through the plugin on Flutter, the native store on React Native,
     `@ohos.data.relationalStore` on HarmonyOS), then other forms (`NSUserDefaults` / `SharedPreferences`, a file in
     the app's sandbox).
  6. Several policies, at least one defined in a way that leaves room for more: for example
     `CYLSearchSuggestionCachePolicy` with `.none`, `.database` (default, the local cache), `.userDefaults`,
     `.sandboxFile`, and a protocol (`CYLSearchSuggestionCache`: load, add, remove, clear) so an app can plug in its own
     store; a maximum count; a key or table name so several search screens keep separate caches.
  7. Extract the code that exists in the repository first (the `CYLSearchController` history logic, the Discover
     pages' recent-search handling) instead of writing it again.
  8. Same API on Android (API alignment table) and in the cross-platform packages.
- Progress (2026-11-13):
  - iOS core: `Sources/CYLSearchViewController/CYLSearchSuggestionCache.swift`: `CYLSearchSuggestionCachePolicy`
    (`none`, `database` default, `userDefaults`, `sandboxFile`), the `CYLSearchSuggestionCache` protocol (load, add,
    remove, clear) and `CYLSearchSuggestionStore` (the built-in stores; SQLite through the system `libsqlite3`, linked by
    the podspec; `maximumCount` 20; `name` separates caches). `CYLSearchView`: `suggestionCachePolicy`,
    `suggestionCacheName`, `suggestionCache` (a store of yours), `suggestionCacheHeaderView` with
    `suggestionCacheTitleLabel` ("Recent searches") and `clearSuggestionCacheButton` (trash, top right),
    `clearSuggestionCache()`, `showsEmptySuggestionsPlaceholder` / `emptySuggestionsScenario` / `emptySuggestionsView`.
    Every submitted query is cached; an empty query lists the cache under the header; typing puts cached matches
    before `suggestions`. Strings in four languages. Unit tests: every policy, the view's cache and clear button.
  - Android: the same API in `cylsearch` (`CYLSearchSuggestionCache.kt`: `SQLiteOpenHelper`, `SharedPreferences`, a JSON
    file), Robolectric tests 3/3 (13/13 in the module), API alignment 100 at 323 rows.
  - Flutter: `CYLSearchView(suggestionCachePolicy:, suggestionCacheName:, focusesSearchFieldOnShow:)`, passed to both
    native views; plugin tests 7/7.
  - Examples pass the parameters: iOS MaterialSearchView samples (cache "MaterialSearchView"; the "Tag style" tab with
    focus off), Android `CYLSuggestionStyleFragment` / `CYLSearchPortsFragment`, the Flutter example (cache
    "FlutterExample"; Tag style with focus off).
  - Verified on the Android emulator (Android 15, API 35; 2026-11-13 15:2x NZDT), top to bottom: the Tag style search
    opens with the keyboard down and the empty placeholder; after two searches, "Recent searches" lists them newest
    first with the trash button; the trash button clears them and the placeholder comes back.

    ![Android: focus off, empty cache](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-cache-empty-focus-off.png) (commit 59d01d3, 2026-11-13)

    ![Android: recent searches](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-cache-recent-searches.png) (commit 59d01d3, 2026-11-13)

    ![Android: cleared](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-cache-cleared.png) (commit 59d01d3, 2026-11-13)

  - Animated placeholder, iOS (2026-11-13): CYLTableViewPlaceHolder is pinned at `9d49d16` (`feat/android-refresh-port`,
    the newest code commit; the only newer commit, `92a8a00`, is the automatic `ci-screenshots` branch). There every
    scenario's icon is a bundled animation with its still image as the fallback (`componentWithBundledAnimation:`,
    `animationFileNames(for:)`), and it plays when an animation engine subspec is installed. The core podspec now
    depends on `CYLTableViewPlaceHolder/Lottie` (bringing `lottie-ios` >= 4.5.1, 4.6.1 installed), so the empty
    suggestions placeholder and the empty results placeholder animate by default; without the engine they fall back
    to the still image. Pins moved in the `Podfile`, the Flutter example's `ios/Podfile` and
    `android/merged/gradle.properties`. Note: a stale CocoaPods cache entry for that commit installed only CYLRefresh
    (no placeholder headers); `pod cache clean CYLTableViewPlaceHolder --all` fixed it.
    Verified (iPhone 17 simulator, iOS 26.3, 2026-11-13 21:01 NZDT): the Tag style sample opens with focus off and an
    empty cache, and shows the animated cactus (`CYLPlaceholderNoDrafts.json`) with "Nothing here yet"; three frames
    0.6 s apart differ (below: the page, then the three frames side by side). iOS tests 25/25.

    ![iOS: animated empty-cache placeholder](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-empty-cache-animated-placeholder.png) (commit 3a74cb3, 2026-11-13)

    ![iOS: three frames of the animation](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-empty-cache-animation-frames.png) (commit 3a74cb3, 2026-11-13)

  - Pin update (2026-11-14): CYLTableViewPlaceHolder is pinned at `bdd78c7` everywhere (main `Podfile`, the Flutter
    and React Native example Podfiles, `android/merged/gradle.properties`): the newest commit on any branch, a merge of
    `feat/android-refresh-port` (`3514839`) into the privacy-manifest fix (`a96e9d2`, PR #29), so the privacy manifest
    ships in its own `CYLTableViewPlaceHolderPrivacy.bundle` and no longer clashes with an app's own
    `PrivacyInfo.xcprivacy`. Verified: iOS tests 25/25, Android unit tests 16/16 (JDK 17). The Flutter example's
    `Podfile.lock` updates on its next `pod install`.
  - Still open: Android's placeholder module (CYLTableViewPlaceHolder `android/placeholder`, at `9d49d16`) has no
    animation support yet (only still images), so Android shows the still image; adding animated icons there is a
    CYLTableViewPlaceHolder task (sub-repository rule). React Native and HarmonyOS with the cross-platform work.
- Prompt (verbatim): "找到docs中关于core功能TODO 相关描述。如果没有就新建一个，加入以下core核心代码，全英文写入：总结现在所有example以及core核心代码，为搜索备选列表加入缓存策略。每次搜索框光标处于聚焦状态，那么就开始显示搜索备选列表，备选列表默认从本地缓存中获取。每次输入新的内容点击搜索后，都更新本地缓存，下一次进入搜索备选列表可以看到原有数据加入了缓存中。点击搜索备选框右上角的删除图标可以全部清理缓存。具体缓存实现在总结现在所有example以及core核心代码，放入到core核心代码中。形成api接口。缓存策略可以是一个枚举。默认为本地缓存。也可能是本地数据 沙河中的数据。总结现在所有example以及core核心代码中缓存形式做的最好的，最好是数据库，其次才是其他形式缓存格式。以及缓存策略总结现在所有example以及core核心代码中缓存策略形式做的最好的，最好是多个缓存策略，如果没有我们自己新增，至少定义一个保证以后新增缓存策略。优先提取现在仓库中已经存在的代码。 第二个TODO是光标聚焦功能，该功能含义是进入搜索界面，后自动聚焦光标，目的是唤起键盘，以及显示搜索备选框。新增接口默认实现聚焦，同时允许用户自定义 不使用聚焦。只显示搜索备选框，搜索备选框为空的时候，也就是本地缓存或者数据库空的时候展示CYLPlaceholder提示。只有在用户点击搜索框才手动聚焦。该参数应该是一个bool值。这个参数决定键盘唤起的时间。优先在core层面实现上面功能，example层负责新增参数传入。CYLPlaceholder 优先使用动图效果，其次才是静态图片。"
- Prompt (English): "Find the core feature TODO description in docs; if there is none, create one and add the following
  core work, written in English. Survey all examples and the core, and add a cache policy for the search suggestion
  list. Whenever the search field's cursor is focused, show the suggestion list; by default it comes from the local
  cache. Each time new text is entered and search is tapped, update the local cache, so the next time the list opens
  the earlier data is in the cache. Tapping the delete icon at the top right of the suggestion list clears the whole
  cache. Put the cache implementation, after surveying all examples and the core, into the core as an API. The cache
  policy can be an enum, default the local cache; it may also be local data in the sandbox. Find the best cache form
  among the examples and the core: a database is best, other formats come second. Likewise for the cache policy: best
  is several policies; if there are none, add our own, at least one defined so that more can be added later. Extract
  code that already exists in the repository first. The second TODO is the focus feature: entering the search screen
  focuses the cursor automatically, to raise the keyboard and show the suggestion list. The new API focuses by
  default and lets the app choose not to: then only the suggestion list shows, and when it is empty (the local cache
  or database is empty) a CYLPlaceholder message shows; the field is focused only when the user taps it. The
  parameter is a Bool; it decides when the keyboard appears. Implement these in the core first; the examples pass the
  new parameters. CYLPlaceholder prefers an animated image, a still image second."
- Status: DONE (2026-11-14) on iOS, Android, Flutter and React Native: `suggestionCachePolicy` (none, database
  default, user defaults, sandbox file; `CYLSearchSuggestionCache` for more), `suggestionCacheName`, the "Recent
  searches" header with its clear button, and the empty-cache placeholder. Tests: iOS 26/26, Android 16/16, Flutter
  Dart 8/8. Two follow-ups live in their own entries: the animated placeholder on Android waits for
  CYLTableViewPlaceHolder's Android port (its PR #28). State at `c202b8c` (2026-11-14): that module now has the
  animation infrastructure (`CYLPlaceholderItemAnimationFactory`, the animator registry, `CYLPlaceholderAnimationView`,
  a GIF animator) but no Lottie animator and no animation in `CYLPlaceholderStackView`, and the scenarios' Lottie
  JSON files are not in its assets (`android/scripts/import-ios-resources.py` imports images and strings only). Open
  there, in this order: a Lottie animator (`com.airbnb.android:lottie`), the JSON assets (iOS
  `Animations/CYLPlaceholder<Name>.json` per scenario, the table is `+animationFileNamesForScenario:`), and the stack
  view playing its scenario's animation with the still image as the fallback; then nothing changes in `cylsearch`,
  which already shows `CYLPlaceholderStackView`.
  DONE on Android (2026-11-15): CYLTableViewPlaceHolder PR #30, merged into PR #28's branch at `af23ea0`, adds
  `android/placeholder-lottie` (`CYLLottiePlaceholderItemAnimator`, lottie-android 6.6.2, registered at app start),
  the scenarios' JSON and GIF files in `assets/CYLPlaceholderAnimations`, and `CYLPlaceholderStackView.animationView`
  (the still image stays the fallback). Here: `cylsearch` depends on `:placeholder-lottie`; the Android pin moved to
  `af23ea0` (the iOS pins stay at `c202b8c`, PR #29's privacy-manifest fix on another branch). Tests: placeholder
  36/36, placeholder-lottie 3/3, cylsearch 16/16. Verified on the Android 15 emulator: the Tag style search with an
  empty cache shows the animated cactus; three frames 0.6 s apart differ in the face.

  ![Android: animated empty-cache placeholder](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-empty-cache-lottie-placeholder.png) (commit f117574, 2026-11-15)

  HarmonyOS: done, see its entry
  ([harmonyos-api-alignment.md](harmonyos-api-alignment.md)).

## DONE (2026-11-14; TODO 2026-11-13): focus the search field on entry, as a Bool, with a placeholder for an empty list

- Context: `CYLSearchView.showSearch(animated:)` focuses the field today, so the keyboard always rises when the
  search opens (the Flutter platform view calls it on creation). There is no way to open the search with the
  suggestion list shown and the keyboard down. The empty-results placeholder
  (`showsEmptyResultsPlaceholder`, CYLTableViewPlaceHolder's `CYLPlaceholderStackView`) covers a query without
  results, not an empty suggestion list.
- Requirements:
  1. A Bool on the core (for example `focusesSearchFieldOnShow`, default `true`): `true` focuses the field when the
     search screen opens, which raises the keyboard and shows the suggestion list; `false` shows the suggestion list
     without focusing, and the field is focused only when the user taps it. The Bool decides when the keyboard
     appears.
  2. While the suggestion list is empty (the cache or database is empty), a CYLPlaceholder message shows in its
     place, through CYLTableViewPlaceHolder; prefer an animated placeholder (its `CYLPlaceholderItemAnimation`
     subspec: Lottie, PAG, GIF), a still image second.
  3. In the core first, on iOS and Android and through the cross-platform packages; the examples only pass the new
     parameter (at least one example with focus off).
- Prompt: the same prompt as the entry above (its second part).
- Status: DONE (2026-11-14) on iOS, Android, Flutter and React Native: `focusesSearchFieldOnShow` (default on);
  with it off the suggestion list shows without the keyboard, and an empty list shows the CYLTableViewPlaceHolder
  placeholder (animated on iOS and, since 2026-11-15, on Android). The Tag style samples pass
  `false`. Tests: `testFocusesSearchFieldOnShowDecidesWhenTheKeyboardAppears`, Android `CYLSearchBehaviorTest`.

## TODO (2026-11-19): the empty-results placeholder sits under the keyboard

- Sweep (2026-12-09): 90: iOS, Android, React Native and HarmonyOS fixed or pass; the placeholder fix `d19120f` is pinned. Left: the mini program on a phone (DevTools draws no keyboard).
- **Branch**: `feat/harmonyos-parity`.
- **Bug**: with the keyboard up, the search core centres the empty-results placeholder in the whole list area, so the
  keyboard covers its subtitle ("Try different keywords"). Seen on React Native Android
  ([assets/android-medium-phone-api37-20261119-rn-placeholder-keyboard.png](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-medium-phone-api37-20261119-rn-placeholder-keyboard.png), Android API 37 Medium Phone emulator, React Native 0.88.0, Windows 11, CYLTableViewPlaceHolder 8dc39c3, 2026-11-19 10:14 +13:00)
  and on the iOS native app and React Native iOS by the macOS session (iPhone 18 Pro, iOS 27.2); Flutter keeps it above
  the keyboard.
- **Owner**: the search core (`CYLSearchView` lays the placeholder out in the list area; CYLTableViewPlaceHolder only
  draws it), so the fix belongs here, on every platform: centre the placeholder in the part of the list the keyboard
  leaves visible (as Flutter does).
- **Acceptance**: full marks (100) = the placeholder (icon, title, subtitle) fully visible above the keyboard on iOS,
  Android, React Native, Flutter, HarmonyOS and the mini program, with screenshots; pass (60) = iOS and Android fixed in
  the core with screenshots.
- **Prompt** (verbatim, relayed): "继续完成TODO 完成评分不到100的任务，一直到满分为止" (English: continue the TODOs; keep
  working on tasks below 100 until they reach 100). Found while checking the CYLTableViewPlaceHolder 8dc39c3 pin.
- **Status**: Android fixed (2026-11-19): `CYLSearchView.kt` pads both placeholders by the keyboard inset, as its two lists
  already were, so `CYLPlaceholderStackView` (a `FrameLayout` centring its content) centres within the visible part ([assets/android-medium-phone-api37-20261119-placeholder-above-keyboard.png](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-medium-phone-api37-20261119-placeholder-above-keyboard.png), Android API 37 Medium Phone emulator, React Native 0.88.0, Windows 11, 2026-11-19 10:19 +13:00; unit tests pass).
  React Native Android uses this core. iOS fixed (2026-11-19, macOS session): `CYLSearchView.swift` frames both
  placeholders (`emptyResultsView`, `emptySuggestionsView`) above the keyboard's part of the page, the same part its two
  lists already took as their bottom inset, so they centre in the visible part; without a keyboard nothing changes. Test
  `testEmptyResultsPlaceholderStaysAboveTheKeyboard` (failed before: the placeholder ended at 874 pt, the keyboard
  starts at 538 pt; 29 tests pass after). Checked on the iPhone 18 Pro simulator in React Native iOS and the native
  app's search page ("Overlay")
  ([assets/ios-iphone18pro-20261119-placeholder-above-keyboard.png](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-20261119-placeholder-above-keyboard.png), iOS 27.2, iPhone 18 Pro simulator, macOS 27.3, Xcode 27.2 (27B52), CYLTableViewPlaceHolder 8dc39c3, 2026-11-19).
  Not this core: the native Search tab (the Issue #1317 page) is a plain `UISearchController` whose table shows
  CYLTableViewPlaceHolder's own placeholder (`cyl_reloadData`), which CYLTableViewPlaceHolder centres in the whole
  table; it still sits under the keyboard there (a CYLTableViewPlaceHolder TODO). Rechecked with CYLTableViewPlaceHolder
  `f7e0c4d` (its keyboard fix, 2026-11-19): still on the keyboard on that tab
  ([assets/ios-iphone18pro-20261119-search-tab-placeholder-keyboard-f7e0c4d.png](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-20261119-search-tab-placeholder-keyboard-f7e0c4d.png)); (commit 49d1f38, 2026-11-19)
  reported back to that session (the delegate's `makePlaceHolderView` path). Fixed in CYLTableViewPlaceHolder `d19120f` (keyboard
  tracking from launch; the legacy frame loses the top inset under a raised keyboard), pinned on every platform: the
  placeholder is centred above the keyboard
  ([assets/ios-iphone18pro-20261119-search-tab-placeholder-keyboard-d19120f.png](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-20261119-search-tab-placeholder-keyboard-d19120f.png), before f7e0c4d and after d19120f). Left: HarmonyOS and the mini program (commit 5a72ac9, 2026-11-19)
  checks. Score: 70/100 (iOS, Android, React Native on both, Flutter already right).
  HarmonyOS passes without a code change (2026-11-19): the system keyboard avoidance lifts the page, so the placeholder stays whole above the keyboard ([assets/harmonyos-mate70pro-20261119-placeholder-above-keyboard.png](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-mate70pro-20261119-placeholder-above-keyboard.png), HarmonyOS 6 Mate 70 Pro emulator, DevEco Studio 6, Windows 11, 2026-11-19 +13:00, at d7651e0).
  Mini program: WeChat DevTools draws no keyboard, so it cannot be checked there; the `<input>` keeps WeChat's default `adjust-position` (the page is pushed up as on HarmonyOS). It needs a real phone (WeChat preview). Score: 90/100; TODO: the mini program on a phone (2026-11-21: still open; it
  needs the user's phone, since neither the DevTools simulator nor automation draws the keyboard).

## DONE (2026-11-21): `showsSuggestionCacheHeader` on every platform

- **Context**: iOS added `CYLSearchView.showsSuggestionCacheHeader` for the Swift rebuild of the original demo
  (`swift-migration.md`, step 2: its history clears with a text button below the list, not the header's trash icon),
  and left "the other platforms' row" here. Task: `task-log.md`, "fix every open TODO in docs".
- **Result** (`efb3b78`): true by default; false hides the "Recent searches" header and its trash button, the cached
  queries stay.

  | Platform | API | Evidence |
  |:---|:---|:---|
  | iOS | `CYLSearchView.showsSuggestionCacheHeader` | `testOriginalDemoRebuiltOnTheCore` (macOS session) |
  | Android | `CYLSearchView.showsSuggestionCacheHeader` | `CYLSearchSuggestionCacheTest`, `:cylsearch` 26 of 26 (JDK 17) |
  | HarmonyOS | `CYLSearchView.showsSuggestionCacheHeader` (`@Trace`) | builds; hypium 29 of 29 on the Mate 70 Pro emulator |
  | Mini program | core `showsSuggestionCacheHeader`, `<cyl-search showsSuggestionCacheHeader>` | `npm test` 61 of 61 |
  | Flutter | `CYLSearchView(showsSuggestionCacheHeader:)` (Android and iOS plugins) | `flutter test` 18 of 18 |
  | React Native | `<CylsearchView showsSuggestionCacheHeader>` (Android and iOS) | the Android example builds (`1a2a7cb`) |

  Not compiled here: the iOS sides of Flutter and React Native (one line each, no Xcode on Windows).
  API tables: Android, HarmonyOS and mini program 289 of 289.

## DONE (2026-11-19): the editing bar, the search bar as an edit field above the keyboard

- **Branch**: `feat/harmonyos-parity`.
- **Prompt** (verbatim): "这个编辑框复用seachbar样式，为seachbar样式增加新的编辑样式初始化，该样式应固定fix跟随在键盘顶部完成core代码，后调用接口完成example"
  (English: the edit field reuses the search bar's style: add a new editing-style initializer to the search bar, pinned
  to the top of the keyboard, in the core; then use it in the example.)
- **Status**: DONE (2026-11-19). `CYLSearchBarView.editingBar(placeholder:actionTitle:)` (Objective-C
  `+editingBarWithPlaceholder:actionTitle:`): the search bar's field and look without the magnifier, its trailing button
  (`cancelButton`, `cancelButtonTitle`) the action ("Add", "Done"), which submits through `editingSubmitHandler` as the
  return key does (after the delegate's `-searchBarView:shouldSubmitText:`); words capitalized, no autocorrection; an
  opaque background. `pinToKeyboard(in:)` pins it to the view's `keyboardLayoutGuide` (undocked keyboards too): at the
  bottom while the keyboard is down, on its top while it is up. `isEditingBar`. Test
  `testEditingBarSubmitsAndRidesOnTheKeyboard`. Used by the contact tags example's "Manage" mode
  (`docs/CYLTabBarController-Integration.md`, "renaming tags by id"). Android, HarmonyOS, Flutter, React Native and
  the mini program: for the Windows session.
  Android (2026-11-19, 2fee101): `CYLSearchBarView.editingBar(context, placeholder, actionTitle)` (no magnifier, the
  trailing button and the action key submit the trimmed text through `editingSubmitHandler` after the delegate's
  `searchBarViewShouldSubmitText`; words capitalized, no autocorrection), `isEditingBar`, `pinToKeyboard(container)` (the
  container's bottom; the bar rides on the keyboard through the IME inset when the window is not resized) and
  `keyboardOverlapHandler` (how far the keyboard covers the container, for the host's own content). Test
  `CYLSearchBarEditingBarTest`; used by the Android contact tags example's Manage mode
  ([assets/android-medium-phone-api37-20261119-contact-tags.png](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-medium-phone-api37-20261119-contact-tags.png), Android API 37 Medium Phone emulator, Windows 11, 2026-11-19 +13:00, after 2fee101).
  HarmonyOS (2026-11-19): `CYLSearchBarView.editingBar(placeholder, actionTitle)`, `isEditingBar`, `editingSubmitHandler`,
  `enterKeyTapped()` (the enter key and the action button submit) and `pinToKeyboard(uiContext)`
  (`KeyboardAvoidMode.RESIZE`: a bar at the bottom of the page rides on the keyboard); ArkUI's TextInput has no
  capitalization setting. Used by the HarmonyOS contact tags example
  ([assets/harmonyos-mate70pro-20261119-contact-tags.png](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-mate70pro-20261119-contact-tags.png), HarmonyOS 6 Mate 70 Pro emulator, DevEco Studio 6, Windows 11, 2026-11-19 +13:00, after 0391f5f).
  Mini program (2026-11-19): `CYLSearchBarView.editingBar(placeholder, actionTitle)`, `isEditingBar`, `editingSubmitHandler`,
  `submitEditing()` (Cancel and the confirm key submit the trimmed text); the cyl-search-bar component's `editingBar` (event
  `editingsubmit` {text}) and `pinsToKeyboard` (fixed at the page's bottom, lifted by `wx.onKeyboardHeightChange`, the field
  does not push the page) properties. Test `editing bar submits the trimmed text…` (test/cyl_search_bar_view.test.js); used by
  the mini program contact tags example ([assets/wechat-devtools-20261119-contact-tags.png](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/wechat-devtools-20261119-contact-tags.png), WeChat DevTools simulator, base library 3.6.6, Windows 11, 2026-11-19 +13:00, after 34b8cd3).
  Flutter and React Native: DONE (2026-11-19): Flutter `CYLSearchView(editingBar: true)` (`8989d69`), React Native
  `<CylsearchBarView editingBar>` (`274ba00`), both on the native cores above; used by their contact tags examples.

## DONE (2026-11-19; TODO 2026-11-19): the mini program editing bar focuses every rename, not only the first

- **Branch**: `feat/harmonyos-parity`. Platform: WeChat mini program (the user's phone).
- **Prompt (verbatim)**: "自动聚焦功能，需要默认启动。在联系人example中点击编辑后第一次可以自动聚焦输入框，唤起键盘。当点击done后。点击其他tag编辑时不再自动聚焦。我的测试平台是微信小程序"
  (English: auto-focus must be on by default. In the contact tags example, the first edit focuses the field and raises
  the keyboard; after tapping Done, editing another tag no longer focuses it. Tested on the WeChat mini program.)
- **Cause**: WeChat focuses an `<input>` only when its `focus` goes from false to true. The page set `editingFocus`
  to true for each rename and false only in `onEditingSubmit`, and the bar kept `inputFocus` true when the keyboard
  closed without a blur reaching it; the second rename set true over true, which WeChat ignores.
- **Fix (core, `src/cyl-search-bar`)**: `requestInputFocus()` clears `inputFocus` and sets it again on the next frame
  when it is still true; an editing bar given a new non-empty `value` (the page's answer to a rename request) calls it,
  every time, as the editing bar does on iOS, Android, React Native and Flutter; the `focus` property and the model's
  keyboard requests use it too. The contact tags page no longer sets `editingFocus` for a rename (one request per
  rename). Test: `cyl-search-bar editing bar: every new title takes the keyboard, also when focus is already set`
  (`test/components.test.js`); `npm test` 58 of 58.
- **DevTools check (2026-11-19, Windows, WeChat DevTools 2.02.2609250, base library 3.6.6)**: two renames in a row as a
  user does them (a touch tap on the pencil, type, the bar's Done, the next pencil; miniprogram-automator): each pencil
  puts the title in the bar with the input focused (`bindfocus` fired) and Done renames by id (Family to Family A, then
  Friends to Friends B)
  ([assets/miniprogram-devtools-20261119-two-renames-focus.png](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/miniprogram-devtools-20261119-two-renames-focus.png), WeChat DevTools 2.02.2609250, Windows 11, 2026-11-19 +13:00, after a0fdc9e).
- **Left**: the user's check on the phone (WeChat preview).

## iOS position on "the core owns the content below the search bar and its scrolling" (2026-11-20)

- **Rule** (written by the Windows session, `ad8ee04`): the core creates the content page below the search bar, listens to the
  tag list's drag / smear and holds its own scrolling only while a drag is active; examples never create, find or switch a
  scroller. The mini program implements it in `cyl-search`'s content slot (`7757f9c`, with ClassifyMenu `8c141d8c`).
- **iOS (macOS session)**: no content-page lock is wired, and none is needed by design for the tag list: `CYLTagListView`'s drag
  is `UICollectionView` interactive movement (`beginInteractiveMovementForItem` from a long press) on the very collection
  view that scrolls, so UIKit suspends that scroll view's pan while an item is dragged; there is no second scroller to
  hold. `CYLSearchView.contentView` hosts whatever view the host gives it; a host scroll view inside it (a case iOS examples
  do not have today) would need the same core-owned lock: add it when such a drag gesture is wired. The pin `bbf854ce`
  does not contain `8c141d8c` (mini program only), which is expected.
- **Not checked**: a physical iPhone drag in Manage (this repository's iOS evidence is the simulator and the unit tests). If a
  drag still scrolls the list on a device, record it here and fix it in `CYLTagListView` (core first).
