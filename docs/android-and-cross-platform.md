# Android and Cross-Platform Support

This document tracks support for Android, HarmonyOS NEXT and the cross-platform frameworks (Flutter, then React
Native) for the CYLSearchViewController components.

The search core on every platform is CYLSearchBar ([search-core-merge.md](search-core-merge.md)): four public
classes, `CYLSearchBarView` (with `mode` single or multiple), `CYLSearchBarItem`, `CYLSearchView` (suggestions,
results, empty placeholders, the only refresh API) and `CYLSearchResources`. iOS `Sources/CYLSearchBar`; Android
`android/merged/cylsearch` (`CYLSearchBarView.kt`, `CYLSearchView.kt`, `CYLSearchResources.kt`, refresh from
CYLTableViewPlaceHolder's `:placeholder-refresh`); HarmonyOS `harmonyos/cylsearch` (`.ets`, the same three files);
mini program components `cyl-search-bar` and `cyl-search`; React Native components `CYLSearchBarView` and `CYLSearchView`
on the native cores, Flutter as well. Dated task entries below record the work in their own time and name the classes of that time.

### Flutter fails with "Unable to locate the Dart VM executable" (2026-11-18)

Both Flutter SDKs on the Windows machine (`C:cylbuildlutter`, `C:devlutter`) lost
`bincachedart-sdkindartvm.exe` on the same day (not Windows Defender; a system cleaner is suspected). Every `flutter`
command then fails with that message. Fix (ask the user first: the SDKs are shared): delete `bincachedart-sdk` and
`bincacheengine-dart-sdk.stamp` (with the stamp left, `flutter.bat` skips the download and fails with "The system
cannot find the path specified"), then run `flutter --version`, which downloads the Dart SDK again; check that
`dartvm.exe` is back. If it disappears again, look for the cleaner.

Watching for the deleter (2026-11-19, with the user's request to find it): no event log, Defender history or LuDaShi log
(not running, logs end in 2024) records the deletion, so delete auditing is on for both `dartvm.exe` files and their
`dart-sdkin` folders (`auditpol /set /subcategory:"{0CCE921D-69AE-11D9-BED3-505054503030}" /success:enable` plus an
`Everyone` / `Delete` audit rule on each). If the file goes again, the Security log names the process:
`Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4660,4663} | Where-Object { $_.Message -match 'dartvm' }`
(an elevated PowerShell). To undo: `auditpol /set /subcategory:"{0CCE921D-69AE-11D9-BED3-505054503030}" /success:disable`.

## DONE (2026-11-18; TODO 2026-11-17): React Native and Flutter environments on Windows, then test them and HarmonyOS

- Prompt (verbatim): "检查RN flutter环境是否符合要求，如果是开始测试这两端，以及鸿蒙。如果环境不符合，继续配置到何时为止。"
- Prompt (English): "Check whether the React Native and Flutter environments meet the requirements; if they do, start testing
  those two platforms and HarmonyOS. If not, keep configuring until they do."
- Plan: `flutter doctor` and `react-native doctor` until no blocking item (Android cmdline-tools and licenses; Visual Studio
  only for Windows desktop apps); then build and run the Flutter and React Native examples on the Android emulator
  (tab icons, raised plus button laid out by the core, search) and the HarmonyOS suite on its emulator, with screenshots.
- Environments (2026-11-18): React Native `react-native doctor` 0 errors (yarn 1.22.22 through corepack; JDK 17 from Gradle's
  toolchain folder as `JAVA_HOME`, 21 is above its supported range); Flutter 3.50.0 `flutter doctor`: Android toolchain
  complete (cmdline-tools, JDK 17, licenses accepted); Visual Studio missing, needed only for Windows desktop apps. The
  user confirmed both set.
- Results (pins CYLTabBarController `fe5c3ae3`, CollectionViewClassifyMenu `333b349`; Android emulator Medium Phone API 37,
  HarmonyOS emulator Mate 70 Pro API 21):
  - HarmonyOS: ohosTest 29 of 29; 2026-11-17 23:30 +13:00, CYLTabBarController fe5c3ae3 (`assets/harmonyos-mate70pro-api21-20261117-examples-at-fe5c3ae3.png`:
    HarmonyOS API 21, Mate 70 Pro emulator, DevEco Studio 6.0.1.251, Windows 11).
  - React Native: builds; Rive tab icons tinted (selected blue), plus button raised by the core
    (`assets/android-medium-phone-api37-20261118-rn-rive-tint-plus.png` (2026-11-18 00:05 +13:00, CYLTabBarController fe5c3ae3, Android API 37 Medium Phone emulator, Windows 11));
    search opens and filters as you type (`assets/android-medium-phone-api37-20261118-rn-search-filter.png` (2026-11-18 00:10 +13:00, CYLTabBarController fe5c3ae3, Android API 37 Medium Phone emulator, Windows 11)). Unit tests on a clean clone (CYLTableViewPlaceHolder's session): jest 5 of 5, tsc 0 errors.
  - Flutter: builds; after adding `tint: "title"` to its Rive tabs the icons are tinted and the plus button is raised by the
    core (`assets/android-medium-phone-api37-20261118-flutter-rive-tint-plus.png` (2026-11-18 00:01 +13:00, CYLTabBarController fe5c3ae3, Android API 37 Medium Phone emulator, Windows 11)); in this debug build the native tab bar appears about a minute after launch.
    flutter test 13 of 13 and analyze with 3 infos only (clean clone). The search check on the device waits for the
    shared emulator.
  - Bug recorded: the React Native example's status bar icons are white on its white page (as row 26 was on native
    Android); fixed in `src/App.tsx` with a `StatusBar` that follows light and dark mode; checked, dark icons now
    (`assets/android-medium-phone-api37-20261118-rn-status-bar-fixed.png` (2026-11-18 00:20 +13:00, CYLTabBarController fe5c3ae3, Android API 37 Medium Phone emulator, Windows 11)). Example-only: the core has no status bar code.
  - Flutter search on the device: opens and filters as you type ("sw" shows Swift; `assets/android-medium-phone-api37-20261118-flutter-search-filter.png` (2026-11-18 00:17 +13:00, CYLTabBarController fe5c3ae3, Android API 37 Medium Phone emulator, Windows 11)).
  - Windows build note (from CYLTableViewPlaceHolder's session): a clone at a deep path fails React Native's CMake step on
    260 characters; written into the React Native README ("Building the example on Windows").

## DONE (2026-11-16): the Android, React Native and Flutter TODO table ("Open TODOs", 5/5)

Collected from every cross-platform document. A row's TODO is removed when it is done; none is left, so the score is full.

| Found | Status |
|:---|:---|
| `android-and-cross-platform.md`, status line: "React Native DONE except the touch checks on iOS and the tab bar" (stale; both done 2026-11-15) | DONE: line updated |
| `android-and-cross-platform.md`, React Native entry: "Still open: touch checks on iOS … no tap tool exists" (stale; `axe` touch checks done, `a3f48b0`) | DONE: line updated |
| Android: system Back while typing in `CYLMultiSearchView` did not end the search (parity with the HarmonyOS fix) | DONE: `OnBackPressedCallback`, Robolectric test, 17/17 |
| `task-log.md`: "Android animated placeholder (waits for CYLTableViewPlaceHolder PR #28)" | DONE: PR #28 merged (`7bc27a1`), pin `6d8b264` |
| React Native iOS example: plus button not raised above the bar on iOS 26 (CYLTabBarController gap; skipped by the user 2026-11-15) | DONE 2026-11-16: `alignsTitle: false` keeps the title on the button, so `centerYMultiplier` applies; a 52 pt green PNG (`src/assets/plus-button*.png`; `imageSize` redrew the SF Symbol black), `size` 64×84, multiplier 0.3: the icon rises above the bar, the title sits on the tab-title line. No CYLTabBarController change. |

Score: 5/5 = 100.

![React Native iOS: raised plus button, title on the tab-title line; CYL 17Pro simulator, iOS 26.3, Release, base 0c8ae0f, 2026-11-16](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/rn-ios-raised-plus-button-iphone17pro-ios26.3.png)

## DONE (2026-11-16; TODO 2026-11-12): Android, HarmonyOS NEXT, Flutter, then React Native (Android, Flutter and React Native done; HarmonyOS runs on the Mate 70 Pro emulator, every tab and pushed page screenshotted in `d771c1f`, its open screenshot checks in `harmonyos-cross-platform.md`, Scorecard 3; mini programs run in WeChat DevTools)

- Context: CYLSearchViewController is iOS only today (Objective-C core in `Sources/CYLSearchViewController/`:
  `CYLSearchResultsViewController`, `CYLSearchController`, `CYLSearchBarView`, `CYLSearchView`,
  `CYLMultiSearchView`, `CYLSearchPlaceholderView`, `CYLSearchResources`). The search API parity task
  (`docs/search-api-comparison.md`, compared with five Android libraries) and the Swift migration of the core
  (`docs/swift-migration.md`) were asked earlier and come first, in the order the tasks were given. The repository
  had no Android document, so this one was created. CYLTabBarController (a sibling folder in the vault) already
  ships Android, React Native and Flutter components (`CrossPlatform/`, `Example-Android`) and can serve as the
  reference layout.
- Requirements:
  1. Support Android for the search components.
  2. Support the cross-platform frameworks: Flutter first; adapt React Native only after the Flutter version
     passes its tests.
  3. Adapt to the Android side of HarmonyOS NEXT (HarmonyOS NEXT compatibility for the Android and cross-platform
     builds).
  4. Written in English.
- Prompt (verbatim): "找到docs android相关文档写一个英文TODO：android 与跨端平台（REactNative flutter，先flutter，flutter测试通过后再适配 REactNative）支持适配 android 鸿蒙 NEXT系统。"
- Prompt (English): "Find the Android-related document in docs and write an English TODO: Android and
  cross-platform (React Native, Flutter; Flutter first, adapt React Native after Flutter passes its tests)
  support, adapted for Android and the HarmonyOS NEXT system."
- Status: logged, not started; waits for the search API parity task and the Swift migration.
- Mini programs (2026-11-14, first increment): `CrossPlatform/wechat-miniprogram-cylsearch` (npm `cyl-search-view-controller-miniprogram`):
  the `cyl-search-bar` component with appended items and the bordered style, the `cyl-search` page component, and
  view-free logic (`CYLSearchSuggestionStore` with the four policies on `wx` storage, `CYLSearchBarItem` /
  `CYLSearchBarItems`, `CYLSearchViewModel` with the cache-first list, `focusesSearchFieldOnShow`, the empty-cache and
  empty-results rules, and core rule 1). The logic has 8 Node tests, all passing (`node --test`). The components were
  never run in WeChat DevTools (not available here): their rendering is unverified; there is no example mini program
  yet, no animated placeholder, and no API table for this platform.
  - Update (2026-11-15): the components run in WeChat DevTools (base library 3.6.6) in the new example
    (`example/`, `scripts/sync-example.js`, `scripts/devtools-screenshots.js`). A bug found on the first run is fixed:
    `cyl-search` recursed without end because `sync()` wrote its own observed `suggestions` property. Verified, top to
    bottom: the bordered bar with the "Search" item; the search page with the empty-cache placeholder and the keyboard
    down (`focusesSearchFieldOnShow` false); the page after submitting "Swift". Still open: a search icon image, Lottie
    placeholders, an API table.

    ![WeChat Mini Program in DevTools](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/miniprogram-search-devtools.png) (commit 918a194, 2026-11-15)
  - TODO (2026-11-15): publish the mini program library to npm. Prompt (verbatim): "在跨端相关文档中标记TODO：小程序封装成库
    cyl- 开头的小程序库，用 npm 打包加「构建 npm」实际验证过。提醒我的话先运行 ! npm login。 然后继续你未完成的任务。"
    - Done: the mini program is packaged as the library `cyl-search-view-controller-miniprogram` (`cyl-` like CYLTableViewPlaceHolder's
      `cyl-placeholder-miniprogram` and CYLTabBarController's `cyl-tabbar-miniprogram`), checked as a library: `npm pack`,
      the tarball installed into a new mini program, WeChat DevTools' Build npm, the components rendered and
      `require('cyl-search-view-controller-miniprogram')` resolved (`docs/miniprogram-api-alignment.md`, "cyl-search-view-controller-miniprogram as a mini
      program library"). The example is consistent with iOS first, as the user asked (same document, "the example as on
      iOS, before publishing to npm").
    - Left: `npm publish` from `CrossPlatform/wechat-miniprogram-cylsearch`. Reminder for the user: run `! npm login`
      first (in the Claude Code prompt), then ask for the publish. Check before publishing: the name is free on npm
      (2026-11-15: `npm view cyl-search-view-controller-miniprogram` gives 404, so are `cyl-placeholder-miniprogram` and
      `cyl-tabbar-miniprogram`), the version (`0.1.0`), `npm pack --dry-run` lists only `src/`, `README.md` and `LICENSE`.
    - Also open: the dark appearance is configured but not seen (switch the DevTools simulator to dark mode); DevTools
      asks once in its own window before running the project's sync hooks.
- Status (2026-11-14): Android DONE (`android/merged`, API alignment 395 rows, 100/100); Flutter DONE
  (`CrossPlatform/flutter_cylsearch`, tests pass); React Native DONE (touch checks and tab bar included, its own entry below); HarmonyOS NEXT open (its own entry below, 0/323).
- Order of work: Android → HarmonyOS NEXT compatibility → Flutter (tests pass) → React Native.
- Decisions (user, 2026-11-13):
  - Flutter wraps the native core, like CYLTabBarController's `flutter_cyltabbar`: a plugin
    (`CrossPlatform/flutter_cylsearch`) shows the iOS Swift core and the Android `cylsearch` views as platform views,
    so the tag style, the empty results placeholder and every later core feature come with it. Dart is not a second
    implementation.
  - HarmonyOS NEXT waits: DevEco Studio 6.0.1 and its tools (`hvigorw`, `ohpm`, the bundled SDK) are installed, but
    no emulator image exists (it needs DevEco's Device Manager with a Huawei account sign-in). Flutter goes first, as
    the original prompt ordered; HarmonyOS is built and verified after an emulator is set up.
- Progress: Android done (the `android/` task below).
- Progress, Flutter (2026-11-13, [`c6ed2b3`](https://github.com/ChenYilong/CYLSearchViewController/commit/c6ed2b3)):
  the plugin works on both platforms; open items below.
  - `CrossPlatform/flutter_cylsearch` (Dart, Swift, Kotlin): `CYLSearchView` and `CYLSearchBarView` widgets show the
    native views as platform views (`UiKitView`; Android hybrid composition) with the iOS parameter names and events
    (`onTextChanged`, `onSubmitted`, `onSuggestionSelected`, `onClose`, `onCancel`). The native views use the Flutter
    app's theme brightness: on a dark-mode system with a light app the first Android run showed a black page and
    white text, now fixed (AppCompat Light / Dark theme on Android, `overrideUserInterfaceStyle` on iOS).
  - Android: the plugin depends on `io.github.chenyilong:cyl-search-view-controller`; the example includes `android/merged` as a composite
    build. A composite build allows one Android Gradle plugin, and Flutter 3.47 needs AGP 8.11.1 and Kotlin 2.2.20,
    so `android/merged` moved from AGP 8.7.3 / Kotlin 2.0.21 to those (it builds and its tests pass).
  - iOS: CocoaPods with the local core pod and the sub-repositories pinned by commit, static frameworks. Swift
    Package Manager is off in the example; Flutter warns that a plugin without SPM support will be an error in a
    future version (`TODO`: a `Package.swift` once the core and its sub-repositories can be Swift packages). Still blocked
    (2026-11-22, macOS session): this repository has no `Package.swift`, and CYLTabBarController's SwiftPM target is its
    migration's endgame (its session); the plugin follows when the core and CollectionViewClassifyMenu, CYLTableViewPlaceHolder
    and CYLTabBarController ship Swift packages. Owner: the macOS session, after those.
  - Tests: `flutter test` 6/6 (parameters with the iOS names and defaults, brightness, events, the platform view of
    each platform); `flutter analyze` clean. Verified by hand on the iOS 26.3 simulator and the Android 15 emulator:
    typing in the native bar reaches Dart ("Text: Rive"), the list and tag styles filter, "zzz" shows the empty
    results placeholder, Back closes the page and pops the route.
  - Screenshots (originals), top to bottom: iOS bar after typing; iOS list style; iOS tag style; iOS empty results;
    Android bar after typing; Android tag style; Android empty results.

    ![Flutter iOS search bar](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-ios-search-bar.png) (commit 8a80355, 2026-11-13)

    ![Flutter iOS list style](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-ios-search-list.png) (commit 8a80355, 2026-11-13)

    ![Flutter iOS tag style](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-ios-search-tags.png) (commit 8a80355, 2026-11-13)

    ![Flutter iOS empty results](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-ios-empty-results.png) (commit 8a80355, 2026-11-13)

    ![Flutter Android search bar](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-android-search-bar.png) (commit 8a80355, 2026-11-13)

    ![Flutter Android tag style](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-android-search-tags.png) (commit 8a80355, 2026-11-13)

    ![Flutter Android empty results](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-android-empty-results.png) (commit 8a80355, 2026-11-13)

    | Field | Value |
    |:---|:---|
    | Platform | Flutter 3.47.9 (Dart 3.13.7) on iOS and Android |
    | Host | macOS 27.3 (26C5035r), Xcode 27.2 (27B5028f), JDK 17.0.21 |
    | Simulator / emulator | iPhone 17, iOS 26.3; `CYL_API35_arm64`, Android 15 (API 35), system in dark mode |
    | SDK | iOS SDK 27.2 (deployment iOS 15.0); Android compileSdk 36 (Flutter), AGP 8.11.1, Kotlin 2.2.20 |
    | Repository | [`c6ed2b3`](https://github.com/ChenYilong/CYLSearchViewController/commit/c6ed2b3) on `feat/swift-core` |
    | Taken | 2026-11-13 03:12–04:52 NZDT |
  - DONE (2026-11-13, [`626763e`](https://github.com/ChenYilong/CYLSearchViewController/commit/626763e)): the example
    on CYLTabBarController's Flutter tab bar (`flutter_cyltabbar`, git dependency at its newest commit `74aa25e`).
    - The tab bar comes from `assets/cyl_tabbar_configuration.json` (a Flutter asset loaded in Dart and passed as
      `configuration`: `bundle:` routes do not reach Flutter's assets on iOS). One tab per demo: List style, Tag style,
      No results, No content; the search bar demo is the raised plus button's own page
      (`CYLTabBarItemPageIdentifier`). Icons rendered from SF Symbols as Flutter 1x / 2x / 3x variants
      (`tool/render_tab_icons.swift`); a single 3x image showed at three times its size on iOS.
    - `flutter_cyltabbar` did not build on Android at CYLTabBarController's newest commit (`50d9018`): ViewPager2 was
      not declared. Fixed there (sub-repository rule):
      [ChenYilong/CYLTabBarController#791](https://github.com/ChenYilong/CYLTabBarController/pull/791), commit
      `74aa25e`, now pinned in the Flutter example, its Podfile, `android/merged` and the repository's Podfile.
    - `flutter_cyltabbar` compiles CYLTabBarController's Kotlin with AGP 9's built-in Kotlin, so the composite build
      uses AGP 9.1.0: the Flutter example and plugin use the template's AGP 9.1.0 / Kotlin 2.4.0; `android/merged`
      uses AGP 9.1.0 with `android.builtInKotlin=false` and Kotlin 2.2.20 (its pinned sub-repositories still use
      `kotlinOptions`, an error in Kotlin 2.4). `android/merged` builds and its tests pass.
    - Android needs `MainActivity` to be a `FlutterFragmentActivity` for the tab bar.
    - Verified on both platforms: tab switching, the plus page (typing reaches Dart: "Text: Rive"), the tag style,
      "No results" (CYLTableViewPlaceHolder's "No matching results") and "No content" ("Nothing here yet"); the
      native iOS app's 20 tests pass on the new CYLTabBarController pin.
    - Finding, to verify (recorded in CYLTabBarController's `docs/Flutter-Component.md`): on iOS a UI-automation
      accessibility tap did not switch tabs while a real touch did; check VoiceOver's double tap on the native tabs
      inside Flutter.
    - Screenshots (originals), top to bottom: Android tab bar (cropped: the plus button rises above the bar); Android
      plus page; Android No content; iOS Tag style tab; iOS plus page; iOS No content.

      ![Flutter Android tab bar](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-android-tab-bar.png) (commit 0521fe2, 2026-11-13)

      ![Flutter Android plus page](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-android-plus-page.png) (commit 0521fe2, 2026-11-13)

      ![Flutter Android No content](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-android-no-content.png) (commit 0521fe2, 2026-11-13)

      ![Flutter iOS Tag style tab](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-ios-tab-bar.png) (commit 0521fe2, 2026-11-13)

      ![Flutter iOS plus page](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-ios-plus-page.png) (commit 0521fe2, 2026-11-13)

      ![Flutter iOS No content](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-ios-no-content.png) (commit 0521fe2, 2026-11-13)

      | Field | Value |
      |:---|:---|
      | Platform | Flutter 3.47.9 (Dart 3.13.7) on iOS and Android, flutter_cyltabbar at `74aa25e` |
      | Host | macOS 27.3 (26C5035r), Xcode 27.2 (27B5028f), JDK 17.0.21 |
      | Simulator / emulator | iPhone 17, iOS 26.3; `CYL_API35_arm64`, Android 15 (API 35), system in dark mode |
      | SDK | iOS SDK 27.2 (deployment iOS 15.0); AGP 9.1.0, Kotlin 2.4.0 (app), compileSdk 36 |
      | Repository | [`626763e`](https://github.com/ChenYilong/CYLSearchViewController/commit/626763e) on `feat/swift-core` |
      | Taken | 2026-11-13 06:58–07:50 NZDT |
  - DONE (2026-11-13): the Discover page of the tag-style demos, as on iOS and Android.
    - The plugin gained `CYLTagListView`: CollectionViewClassifyMenu's native tag list (the view of the tag style) as a
      widget. The native view reports the height its tags need at its width (`heightThatFitsWidth`), so the widget
      takes that height in a Flutter column; its background is clear so the Flutter page shows through.
    - The example's Discover tab (`lib/discover_page.dart`) uses the same data as the native examples
      (CYLSearchDiscover.bundle copied to `assets/discover/<language>/`: search-discover.json, the strings, the
      localized hot icon in 1x / 2x / 3x): the native search bar under the app bar, the recent searches as native
      tags (tap: search, it moves to the front; trash: clear), the topics in two columns with the hot icon, refresh.
    - iOS shows at most five tab bar items (a sixth becomes "More"), so "No results" and "No content" now share an
      "Empty results" tab with one button each: four tabs and the raised plus button.
    - Tests: plugin 7/7 (the tag list's parameters, taps and height), example 3/3 (language folder, .strings parsing,
      the bundled data and refresh); `flutter analyze` clean in both.
    - Screenshots (originals), top to bottom: Android Discover; Android after tapping the "Pomodoro technique" topic
      (bar text, the recent searches reordered, "Searching: …"); Android Empty results tab; iOS Discover; iOS after
      tapping the "Dark mode colors" tag (the tag list grew a row and the page followed).

      ![Flutter Android Discover](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-android-discover.png) (commit 40f9765, 2026-11-13)

      ![Flutter Android Discover after a topic tap](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-android-discover-search.png) (commit 40f9765, 2026-11-13)

      ![Flutter Android Empty results tab](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-android-empty-results-tab.png) (commit 40f9765, 2026-11-13)

      ![Flutter iOS Discover](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-ios-discover.png) (commit 40f9765, 2026-11-13)

      ![Flutter iOS Discover after a tag tap](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-ios-discover-search.png) (commit 40f9765, 2026-11-13)

      | Field | Value |
      |:---|:---|
      | Platform | Flutter 3.47.9 (Dart 3.13.7) on iOS and Android, flutter_cyltabbar at `74aa25e` |
      | Host | macOS 27.3 (26C5035r), Xcode 27.2 (27B5028f), JDK 17.0.21 |
      | Simulator / emulator | iPhone 17, iOS 26.3; `CYL_API35_arm64`, Android 15 (API 35) |
      | SDK | iOS SDK 27.2 (deployment iOS 15.0); AGP 9.1.0, Kotlin 2.4.0 (app), compileSdk 36 |
      | Repository | `feat/swift-core`, the commit that adds this entry |
      | Taken | 2026-11-13 11:00–12:08 NZDT |
    - Finding, not fixed: on iOS the "Searching: …" snack bar did not show in the screenshot taken 2 s after the tap
      (it shows on Android); check whether the floating tab bar covers it.
  - Deferred for Flutter (2026-11-13): Swift Package Manager support. The plugin's iOS side depends on
    CYLSearchViewController, CollectionViewClassifyMenu and CYLTableViewPlaceHolder (with Lottie), none of which has a
    `Package.swift` at its pinned commit; CollectionViewClassifyMenu's headers sit in two source roots and its
    resources are a bundle of xibs, assets and localizations loaded by bundle name, so each repository needs its own
    package (and SPM-aware resource loading) first. The plugin works through CocoaPods (the example sets
    `enable-swift-package-manager: false`). Not requested by the maintainer; React Native, which was requested, goes
    first. Then React Native, then HarmonyOS NEXT (the emulator image is
    downloaded; a device still has to be created in DevEco's Device Manager).

## DONE (2026-11-14; TODO 2026-11-13): React Native: `cyl-search-view-controller-react-native`, wrapping the native core

- Context: the third cross-platform step after Android and Flutter (first TODO of this document), with the same
  requirements as Flutter: the tag style, the Discover page and the empty placeholders, by wrapping the native core.
  Swift Package Manager for the Flutter plugin was deferred so React Native goes first.
- Progress (2026-11-13/14):
  - `CrossPlatform/react-native-cylsearch`, made with `create-react-native-library` (Fabric view, Kotlin and
    Objective-C++, a React Native 0.88 Community CLI example), laid out as CYLTabBarController's
    `react-native-cyltabbar`. Three Fabric components wrap the native core: `CylsearchView` (the search page:
    suggestions, list or tag style, cache policy and name, `focusesSearchFieldOnShow`, the fold control, the empty
    placeholders; events `onTextChange`, `onSubmit`, `onSuggestionSelect`, `onClose`), `CylsearchBarView` and
    `CylsearchTagListView` (sized by its `onHeightChange`, again after folding). JavaScript wrappers
    `CYLSearchView`, `CYLSearchBarView`, `CYLTagListView` pass the color scheme.
  - iOS: the podspec depends on CYLSearchViewController (static frameworks); the `.mm` views import
    CYLTableViewPlaceHolder's header before the generated Swift header (it uses `CYLPlaceholderScenario`).
  - Android: the module depends on `io.github.chenyilong:cyl-search-view-controller:0.1.3` (was `cylsearch:0.1.2`, renamed 2026-12-08); the example substitutes it with `android/merged`
    (`includeBuild`, as the Flutter example), which needed one AGP version: `android/merged` and the Flutter example
    moved to React Native 0.88's AGP 9.2.1 and Gradle 9.4.1 (`06865a5`). `CYLSearchBarView` is final, so the
    component wraps it in a `FrameLayout`.
  - Found and fixed on the way, in CYLTableViewPlaceHolder (sub-repository rule): its privacy manifest was copied to
    the app's root and clashed with the React Native app's own ("Multiple commands produce …/PrivacyInfo.xcprivacy");
    it is now in a resource bundle,
    [ChenYilong/CYLTableViewPlaceHolder#29](https://github.com/ChenYilong/CYLTableViewPlaceHolder/pull/29), `a96e9d2`,
    pinned in the React Native example.
  - The example: List style, Tag style (focus off), Empty results (two scenarios), Search bar and Discover (the native
    search bar, the recent searches as native tags folded behind the chevron, topics, refresh and clear), colors that
    follow the color scheme, `react-native-safe-area-context`.
  - Verified on Android (release build, the `CYL_API35_arm64` emulator, Android 15, 2026-11-14 07:1x NZDT), top to
    bottom: typing in the list style search; the tag style opens with the keyboard down and the empty-cache
    placeholder; "No content"; the search bar demo ("Text: Rive"); Discover folded, then unfolded. The host was very
    loaded (load average about 970): the emulator showed "isn't responding" dialogs at launch, and the debug build
    crashed once inside React Native's dev-tools inspector connection (`CxxInspectorPackagerConnection`, not this
    library), so the screenshots use the release build.

    ![React Native Android: list search](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/rn-android-list-typed.png) (commit d2c7aa1, 2026-11-14)

    ![React Native Android: tag style, keyboard down](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/rn-android-tags-history.png) (commit d2c7aa1, 2026-11-14)

    ![React Native Android: no content](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/rn-android-nocontent.png) (commit d2c7aa1, 2026-11-14)

    ![React Native Android: search bar](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/rn-android-bar.png) (commit d2c7aa1, 2026-11-14)

    ![React Native Android: Discover folded](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/rn-android-discover.png) (commit d2c7aa1, 2026-11-14)

    ![React Native Android: Discover unfolded](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/rn-android-unfolded.png) (commit d2c7aa1, 2026-11-14)

  - iOS (2026-11-14): the Debug and Release builds succeed and the Release app launched to the List style page, but
    under the host's load (load average 900 to 970 for hours, other sessions' builds) the simulator ignored taps and
    touches, and after a reboot `simctl launch` and UI snapshots no longer answered, so the search page, the tags and
    Discover are not verified on iOS yet. Found on the way: the example's tab row used a `tablist` container that hid
    the tabs from iOS accessibility; each tab is now its own element with its title (`fc55a2f`), to confirm in that run.
  - iOS, second run (2026-11-14, `abb19aa` plus the `-initialTab` example change): the Release app with the search
    bar items installs and runs on the iPhone 17 simulator (iOS 26.3.1, Xcode beta). No tap tool answered (`axe` is
    no longer installed; `xcodebuildmcp` UI automation times out after 30 s at this load), so the example reads an
    iOS launch argument, `-initialTab discover|bar|tags|empty|list`, through React Native's `Settings`, and each tab
    was opened with `simctl launch cylsearch.example -initialTab <tab>`. Discover shows the bordered search bar with
    the camera, the divider and Search appended inside it (core `CYLSearchBarItem`) and the recent searches folded to
    two rows behind the inline chevron; Search bar shows the plain bar with its magnifier and Cancel. Still to check
    by touch: typing, the search page, unfolding.

    ![React Native iOS: Discover (items inside the bordered bar), then Search bar; iPhone 17, iOS 26.3.1, Release, 2026-11-14 14:29 and 14:31](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/rn-ios-discover-and-search-bar-stitched.png) (commit 496ac41, 2026-11-14)

  - Tab bar (2026-11-14): DONE. The example uses CYLTabBarController's `react-native-cyltabbar`: four tabs and a plus
    button for the search bar page, `<CYLTabBar items plusButton tapAnimation="scale" onTabSelect>`.
    - Dependency: `example/scripts/fetch-cyltabbar.sh` checks CYLTabBarController out at the pinned commit
      (`cyl.tabbar.commit` in `android/merged/gradle.properties`) into `example/vendor/` (git-ignored); `package.json`
      depends on it by path (`portal:`); Metro reads its TypeScript sources (`metro.config.js`), TypeScript through the
      `react-native-cyltabbar-source` condition; the iOS Podfile uses the checkout as the `CYLTabBarController` pod, and
      `example/android/settings.gradle` points `cylAndroidRoot` at its `Example-Android`, so Android builds the Kotlin
      sources. (The package is not a yarn workspace, so a git dependency was not possible.) Run the script once before
      `yarn`.
    - Two bugs of CYLTabBarController found and fixed on the way (PR #793, `docs/Liquid-Glass-Robustness.md` there):
      15 C functions exported by its Swift code were declared twice, which Objective-C++ (every Fabric view) rejected
      (`2bd846a`), and `react-native-cyltabbar` lacked `androidx.viewpager2` for its source build on Android
      (`2a12582`).
    - Verified: iOS Release and Android release builds succeed; on the iPhone 17 simulator (iOS 26.3.1, Release,
      22:51) the floating glass tab bar shows four tabs and the plus button with its title, Discover selected.
      The plus button is not raised above the bar on iOS 26 (fixed 2026-11-16 with `alignsTitle: false`, see "Open TODOs").
      Note (2026-11-30): in the iOS example that switch made the title gray and is removed; see
      `CYLTabBarController-Integration.md`, "Superseded (2026-11-30)". The React Native result above is the 2026-11-16 one.

      ![React Native iOS: Discover with CYLTabBarController's tab bar; iPhone 17, iOS 26.3.1, Release, 2026-11-14 22:51](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/rn-ios-discover-cyltabbar-iphone17-ios26.3.1.png) (commit 94b6621, 2026-11-14)

  - Touch checks on iOS: DONE 2026-11-15 (next item). The pins are done: CYLTableViewPlaceHolder `bdd78c7`, CYLTabBarController `2a12582` on every
    platform.
- Touch checks on iOS (2026-11-15, iPhone 17, iOS 26.3.1, Release): `axe` bundled with xcodebuildmcp
  (`/opt/homebrew/Cellar/xcodebuildmcp/2.7.0/libexec/bundled/axe`) taps by accessibility label. "Open search" opens
  the native search page; typing "sw" filters the list to "Swift"; on Discover, "More" unfolds the recent searches and
  the chevron becomes the last tag.

  ![React Native iOS: typing filters the suggestions](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/rn-ios-typing-iphone17-ios26.3.1.png) (commit a3f48b0, 2026-11-15)

  ![React Native iOS: Discover unfolded](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/rn-ios-unfolded-iphone17-ios26.3.1.png) (commit a3f48b0, 2026-11-15)

- Status: DONE (2026-11-15): the library, its three views, the tab bar, the Android and iOS builds, touch checks and
  screenshots.

## DONE (2026-11-13): Flutter example on iOS: the plus button's title disappears once the plus page is selected

- Context: the Flutter example (`CrossPlatform/flutter_cylsearch/example`) uses CYLTabBarController's Flutter tab bar
  (`flutter_cyltabbar`, pinned at `74aa25e`), Liquid Glass on iOS 26. In the report below (top to bottom, left to
  right): the Tag style tab selected, the plus button's title "Search bar" under the "+"; the tag search; the plus
  button's own page selected: the Liquid Glass selection does not appear under the plus button and its title
  "Search bar" is gone (List style, Tag style, "+", No results, No content); the No content search.

  ![Report: the plus button's title disappears on its own page](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-ios-plus-title-missing-report.png) (commit 9a9af2e, 2026-11-13)

- Requirements:
  1. Record the bug here as a TODO (this entry).
  2. First direction: the plus button. `-[CYLPlusButton cyl_updateLiquidGlassMask]` is a known source of plus button
     bugs (CYLTabBarController AGENTS.md: on any plus button bug, set `CYL_PLUS_BUTTON_LENS_MASK_ENABLED` to 0 first
     and test again). Compare with the switch off; if the mask cannot be shown to be harmless, keep it off.
  3. Second direction: a CYLTabBarController commit fixed an icon that disappeared while a More tab existed (Home's
     icon after More editing); read the docs around it for the context, since the same kind of "hidden on purpose,
     never shown again" logic may hide the title.
  4. Fix in CYLTabBarController (sub-repository rule: worktree, branch, pull request), then update the pins here.
- Prompt (verbatim): "在跨端相关文件中记录 记录截图中的bug，标记TODO。CYLSearchViewController 的flutter example中，出现以下异常：flutter 的tabbar 实现iOS端异常。plus button title会在被选中后 液态玻璃遮罩消失，title异常消失。两个排查方向：第一个：plus button 问题，排查方向：cyl_updateLiquidGlassMask  实现导致plusbutton的 title 字体异常。	Switch: CYL_PLUS_BUTTON_LENS_MASK_ENABLED is now 1. Your rule still stands in AGENTS.md: on any plus button bug, set it to 0 first and retest. ，通过控制上面的key 禁用该实现查看差异。如无法保证不会引发异常，继续禁用cyl_updateLiquidGlassMask该方法实现。同时寻找CYLTabBarController ，，相关commit 里面有一个more按钮存在时 home button 相关icon消失的bug。搜索docs相关文档，查看上下文。continue  continue"
- Prompt (English): "Record the bug in the screenshot in the cross-platform documents and mark it TODO. In
  CYLSearchViewController's Flutter example, the Flutter tab bar misbehaves on iOS: once the plus button is
  selected, the Liquid Glass selection disappears and the plus button's title disappears. Two directions: first, the
  plus button: the `cyl_updateLiquidGlassMask` implementation has caused plus button title problems (switch:
  `CYL_PLUS_BUTTON_LENS_MASK_ENABLED` is now 1; the AGENTS.md rule stands: on any plus button bug, set it to 0 first
  and test again); toggle the switch to compare, and if it cannot be shown to be harmless, keep that method
  disabled. Second, find the CYLTabBarController commit about a bug where the Home button's icon disappeared while a
  More button existed; search the docs for the context."
- Findings so far (2026-11-13):
  - At the pinned commit `74aa25e`, `CYL_PLUS_BUTTON_LENS_MASK_ENABLED` is already 0 (`CYLPlusButton.m`; the
    maintainer switched it off again on 2026-11-12), so the bug happens with the mask off: the mask is not its cause.
    The switch stays 0.
  - The More commit is CYLTabBarController `d90802e` ("Home's icon comes back after More editing → Done", 2026-11-11):
    UIKit never calls `-[UITabBar endCustomizingAnimated:]`, so views hidden when editing began (Home's star) stayed
    hidden; the fix polls `isCustomizing` and restores them. It is in the pin. Context:
    CYLTabBarController `docs/Liquid-Glass-Robustness.md`.
- Result (2026-11-13): fixed in CYLTabBarController's core,
  [ChenYilong/CYLTabBarController#793](https://github.com/ChenYilong/CYLTabBarController/pull/793).
  - Cause: with `CYLPlusButtonAlignsTitle` on (the default with a title) the plus button's title is drawn by its tab
    item, and UIKit draws the selected tab's title inside the Liquid Glass lens. CYLTabBarController hid the lens on the
    plus page (`CYLPlusButtonShowsSelection` off, the plus button not layout-centered), so the title went with it.
    A runtime log confirmed it (`show=0` on the plus page; the plus button has no title label of its own), and the
    title came back with `CYLPlusButtonShowsSelection` on.
  - Fix (`8ae53a7`): the lens stays when the plus title is drawn by its tab item. The mask switch stays 0.
  - Pinned: `bc73220` (the fix merged with the newest `feat/cross-platform-components`, `bdf23ef`) in the Flutter
    example (`pubspec.yaml`, `ios/Podfile`), the repository's `Podfile` and `android/merged/gradle.properties`.
  - Verified with the example's default configuration: the plus page shows the lens and "Search bar" every time it is
    selected (below, top to bottom: List style, the plus button, Discover, the plus button again; cropped tab bars,
    then the full plus page). CYLTabBarController unit tests: 135, 0 failures, 2 skipped (iPhone 17, iOS 26.3).

    ![Fixed: the plus page shows its title](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-ios-plus-title-fixed.png) (commit 39b1c7d, 2026-11-13)

    ![Fixed: the full plus page](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/flutter-ios-plus-page-fixed-full.png) (commit 39b1c7d, 2026-11-13)

    | Field | Value |
    |:---|:---|
    | Platform | Flutter 3.47.9 on iOS, flutter_cyltabbar at `8ae53a7` |
    | Host | macOS 27.3 (26C5035r), Xcode 27.2 (27B5028f) |
    | Simulator | iPhone 17, iOS 26.3 |
    | SDK | iOS SDK 27.2 (deployment iOS 15.0) |
    | Taken | 2026-11-13 14:12 NZDT |
- Status: DONE.

## DONE (2026-11-16; TODO 2026-11-13): HarmonyOS: learn from FlexibleSearchBar, and a HarmonyOS API table scored to 100 (397/397 rows, see the score below)

- Context: HarmonyOS NEXT comes after Flutter and React Native (first TODO of this document); DevEco Studio 6.0.1 and
  the API 21 SDK are installed, an emulator device still has to be created. Android was aligned with a table
  ([android-api-alignment.md](android-api-alignment.md)).
- Rules:
  1. Before building the HarmonyOS search bar, study
     [Applib-HarmonyOS/FlexibleSearchBar](https://github.com/Applib-HarmonyOS/FlexibleSearchBar), an existing search
     bar for HarmonyOS: read how it is built (components, layout, input handling, animation) and reuse what fits
     this project's implementation; record what was taken and why in this document.
  2. Implement the HarmonyOS API completely, matched to the public API of the iOS side (the tab bar and its Liquid
     Glass API belong to CYLTabBarController and are aligned in that repository the same way).
  3. Make a table for HarmonyOS as for Android:
     [harmonyos-api-alignment.md](harmonyos-api-alignment.md). First column: the iOS public API; second column: its
     doc comment; third column: the HarmonyOS counterpart, `TODO` by default.
  4. A full match scores 100. After each API is implemented, replace that row's `TODO` with the HarmonyOS API and
     score again (`python3 scripts/harmonyos-api-alignment.py`); repeat until the score is 100.
- Prompt (verbatim): "找到docs文档中 跨端相关的文档，找到鸿蒙相关 描述，全英文写入以下规则：参考以下搜索框在鸿蒙上的实现，学习 https://github.com/Applib-HarmonyOS/FlexibleSearchBar  因为这个项目就是searchbar  借鉴一下searchbbar 的实现细节看下能不能用在本项目实现上：  ，然后对标iOS端接口完整实现tabbar 液态API。学习android 实现时候制作的表格。为鸿蒙也制作表格，第一列是iOS端 公开api接口，第二列是接口注释，第三列为鸿蒙对应接口。第三列默认填TODO。完全匹配视为满分，没实现一个接口，就更新第三列的一行把TODO换成对应ApI。打一次分，如此循环往复，一直到满分💯为止。"
- Prompt (English): "Find the cross-platform document in docs, find its HarmonyOS part, and write these rules in
  English: refer to this search bar implementation on HarmonyOS and study
  https://github.com/Applib-HarmonyOS/FlexibleSearchBar; since that project is a search bar, borrow its search bar
  implementation details and see whether they can be used in this project. Then implement the API completely,
  matched to the iOS interfaces (the tab bar Liquid Glass API). Learn from the table made for the Android
  implementation and make one for HarmonyOS too: first column the iOS public API, second column the API's comment,
  third column the HarmonyOS counterpart, `TODO` by default. A full match is a full score; each time an API is
  implemented, update that row's third column, replacing `TODO` with the API, and score once; repeat until the score
  is 100."
- FlexibleSearchBar, studied (2026-11-14, `eeb43c2`): it is a Java UI library (`SearchBarView extends Component
  implements DrawTask`, HarmonyOS 2), a framework HarmonyOS NEXT no longer runs, so no code is reused. What it does:
  one custom-drawn component with an open / closed state (`startOpen()`, `startClose()`, `chekOpen()`), two
  `AnimatorValue`s whose single fraction grows a rounded rectangle from an icon circle to the full bar, and the hint
  text drawn only once it is open. Taken: that model, as `CYLSearchBarView.isIconified` / `setIconified(_, animated)`
  with one animated `expansionFraction` (`CYLSearchBarExpansionAnimation.circularReveal`); not taken: custom canvas
  drawing (ArkUI's `TextInput`, `SymbolGlyph` and `Row` give editing, accessibility and dark mode for free).
- Module (2026-11-14): `harmonyos/` is a DevEco project (HarmonyOS 6.0.1, API 21; compatible with 5.0.0, API 12) with
  the library `cylsearch` (a HAR, ArkTS, state management V2). Each iOS class is a model class with the iOS names
  (`@ObservedV2`, properties `@Trace`) and a component that draws it (`CYLSearchBarComponent`,
  `CYLSearchBarItemView`). Build, no IDE needed:
  `DEVECO_SDK_HOME=/Applications/DevEco-Studio.app/Contents/sdk hvigorw assembleHar --mode module -p module=cylsearch@default -p product=default`
  (`hvigorw`, `ohpm` and `node` from `DevEco-Studio.app/Contents/tools`): BUILD SUCCESSFUL.
- Score: the script now fills a row only when the ArkTS sources declare the counterpart
  (`python3 scripts/harmonyos-api-alignment.py`); UIKit-only rows are `N/A` with the reason.
  - First increment (2026-11-14): `CYLSearchBarView` and its delegate, `CYLSearchBarItem`, `CYLSearchBarItemView`,
    the bar's enums, `CYLSearchSuggestionCache` and `CYLSearchSuggestionStore` (preferences store, shared preferences,
    JSON file): 49/100 (397 rows: 196 implemented or N/A, 201 TODO).
- Not possible yet: running it. No emulator device exists (create one in DevEco Studio's Device Manager); until then
  the library is verified by compiling only.
  - Second increment (2026-11-14): every remaining type: `CYLSearchView` (list and tag suggestions with the fold
    control, the cache and its "Recent searches" header, the empty-cache and empty-results placeholders,
    `focusesSearchFieldOnShow`), `CYLMultiSearchView`, `CYLSearchResultsViewController`, `CYLSearchController`
    (overlay), `CYLSearchPlaceholderView` with its 40 styles as system symbols, `CYLSearchResources` and the strings
    (generated from the Android library's, four languages: `harmonyos/scripts/import-android-strings.py`). UIKit-only
    rows (view objects, lifecycle, text traits) are `N/A` with a reason in
    [harmonyos-api-alignment.md](harmonyos-api-alignment.md). Score: 397/397 rows, 100/100 by the script; `assembleHar`
    BUILD SUCCESSFUL.
- Limits, said plainly: the library is verified by compiling, not by running or testing; no emulator device exists
  (create one in DevEco Studio's Device Manager), so nothing was run or screenshotted on HarmonyOS. The score counts
  declarations, as the Android table does; an example app and tests (`ohosTest`) are the next step, to prove the
  behavior. The cross-platform wrappers (Flutter, React Native) do not target HarmonyOS yet.
- Example app (2026-11-14): `harmonyos/entry` (a HAP, depends on `cylsearch` by `file:`): the Discover page as on the
  other platforms: the bordered search bar with the camera, divider and Search items, recent searches as tags folded to
  two rows, and the search page (`CYLSearchComponent`) over it. `hvigorw assembleHap --mode module -p
  module=entry@default -p product=default`: BUILD SUCCESSFUL (unsigned: no signing config is set up; sign it in DevEco
  Studio before installing).
- Tests: none yet. Local unit tests need `@ohos/hypium` from the OpenHarmony registry (not installed here) and
  `ohosTest` needs a device or emulator; ArkTS with `@ObservedV2` cannot run under Node, so the logic has no executable
  check. The mini program package (same logic in plain JavaScript) has 8 Node tests.
- Status: `IN PROGRESS` (2026-11-14): score 100/100 for the API table; the library and the example compile; nothing has
  run on HarmonyOS (no device, no tests, no screenshots).

- Run (2026-11-16, Mate 70 Pro emulator, HarmonyOS 6.0.1, unsigned HAP, base 7158911): the build with the accessibility
  labels and the 30 locales installs and starts; Examples tab (system language zh-CN):

  ![HarmonyOS Examples tab, emulator, 2026-11-16](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-examples-emulator-unsigned.png) (commit 329e50f, 2026-11-16)

  Search tab after the switch to CYLTabBarController's HarmonyOS tab bar (`vendor/cyltabbar` `8c56e0c`, raised plus
  button; Mate 70 Pro emulator, unsigned HAP, base de27d60, 2026-11-16 09:24 emulator time). Set-up before a build:
  `python3 harmonyos/scripts/sync-sub-repositories.py`, then `ohpm install --all`. The tab buttons have no `CYLTab<n>`
  ids any more, so `CYLSearchUI.test.ets` needs new locators (localized tab titles or the tab bar's ids); taps sent
  with `uitest uiInput click` did not reach the app in this run (the emulator is shared with another session).

  ![HarmonyOS Search tab with CYLTabBarController's tab bar](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-search-tab-cyltabbar-emulator-unsigned.png) (commit 85760c9, 2026-11-16)

- Not a bug (corrected 2026-11-16): taps did work. `uitest dumpLayout` returned a stale tree, so the check read the
  old screen; screenshots (`snapshot_display`) after each tap show the right page. Rule for checks: confirm with a
  screenshot, not with the layout dump alone. Pages after taps (Mate 70 Pro emulator, unsigned HAP, zh-CN, base 5a30019,
  vendor/cyltabbar `9fb874c`), top to bottom: Examples; its four pushed pages (Search and refresh, Placeholder styles,
  Search bar, Other libraries' examples); Tag style; Discover; the plus button's page (Search bar).

  ![Examples](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-examples-cyltabbar-emulator.png) (commit 4772c7f, 2026-11-16)
  ![Examples, Search and refresh](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-examples-1-search-refresh-emulator.png) (commit 4772c7f, 2026-11-16)
  ![Examples, Placeholder styles](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-examples-2-placeholder-styles-emulator.png) (commit 4772c7f, 2026-11-16)
  ![Examples, Search bar](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-examples-3-search-bar-emulator.png) (commit 4772c7f, 2026-11-16)
  ![Examples, Other libraries' examples](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-examples-4-other-libraries-emulator.png) (commit 4772c7f, 2026-11-16)
  ![Tag style tab](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-tag-style-tab-emulator.png) (commit 4772c7f, 2026-11-16)
  ![Discover tab](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-discover-tab-cyltabbar-emulator.png) (commit 4772c7f, 2026-11-16)
  ![Plus button page](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-plus-page-emulator.png) (commit 4772c7f, 2026-11-16)

  Tests: 13 run, 10–11 pass; the UI tests for the tag style sample and Discover error ("click of null"). Cause found:
  another session drives the same emulator (its apps `com.cyl.tabbar.harmony` and `com.cyl.classifymenu.rn` came to the
  front mid-test) and the first tap after launch only dismisses the search field's keyboard. Fixed in the tests: each
  tab test first goes back until the tab bar (`CYLTab0`) shows. Re-run needed with the emulator to itself.

## DONE (2026-11-12): android/ folder: five Kotlin transcriptions, a merged library and example

- Context: refines the TODO above. Android only; iOS code is not changed. The five reference projects were read in
  `docs/search-api-comparison.md`; three are Java or Kotlin libraries (MiguelCatalan Java, lapism and iammert
  Kotlin), yechaoa/MaterialDesign is a showcase app and android-cjj/MaterialSearchView a sample app.
  CYLTabBarController ships an Android tab bar library (`Example-Android` in the sibling folder).
- Requirements:
  1. Create `android/` with one folder per repository (lapism-search, MiguelCatalan-MaterialSearchView,
     yechaoa-MaterialDesign, android-cjj-MaterialSearchView, iammert-MultiSearchView) and a `merged` folder.
  2. Transcribe each project in its folder, all in Kotlin.
  3. Merge the Kotlin code into one project in `merged`, keeping every API; merge the examples into one example
     app that uses CYLTabBarController's Android tab bar, one tab per example; depend on CYLTabBarController's latest
     commit through Gradle or Maven by commit (for example JitPack), else a local path.
  4. In `docs/`, list every public iOS API with its counterpart in `merged` in a second column.
  5. Add the missing APIs to `merged`; mark every row that is not aligned `TODO`; full alignment = 100; score after
     every API added, until 100.
  6. Translate all iOS examples into `merged` (do not change iOS code), using the Android APIs of the table;
     screenshots in the docs and an Android section in README.
- Prompt (verbatim): "将下面的任务，找一个合适的文档，标注关键词TODO：注意本任务仅仅修改android代码，不要改iOS代码。在本项目中新建文件夹命名为 android ，下面的代码 每一个仓库 创建一个文件夹，并创建第四个文件夹命名为merged     https://github.com/lapism/search https://github.com/MiguelCatalan/MaterialSearchView https://github.com/yechaoa/MaterialDesign https://github.com/android-cjj/MaterialSearchView https://github.com/iammert/MultiSearchView 第二步骤：分别将这几个项目在各自文件夹中做代码转录，全部翻译为kotlin语言。第三步骤：将以上几个文件夹里的kotlin代码合并为一个项目，保留所有api接口，并将example合并为一个。使用CYLTabBarController 的android端tabbar 作为展示的功能划分，采用gradle或者maven指向CYLTabBarController 最新提交，找到gradle或者maven使用commit引用的方式集成，如果不行就采用本地路径引用。一个example一个tabbaritem区分。第四步骤：在docs在合适的文档或创建文档，列出iOS端所有的公开api，第二列 ，列出找到的在该merged文件夹下所有的公开api的对应项。第五步，将缺失merged文件夹缺失的API对齐。在该表格未对齐的地方标注TODO如果iOS端和android能完全对齐所有api就是满分，merged文件夹每次新增一个api就在该文档中打分，一直达到满分。第六步骤：将iOS端的example全部移植到merged文件夹，注意是翻译，不要改iOS代码。使用上面提到的表格中android的api实现。并截图更新文档，readme 在android章节。"
- Prompt (English): "Put the following task in a suitable document marked TODO. Only Android code changes; do not
  change iOS code. Create an android folder in this project, one folder per repository below, and a fourth folder
  named merged (the five links). Step 2: transcribe each project in its folder, all in Kotlin. Step 3: merge the
  Kotlin code of these folders into one project, keeping all APIs, and merge the examples into one; use
  CYLTabBarController's Android tab bar to divide the features, depend on CYLTabBarController's latest commit
  through Gradle or Maven by commit, else a local path; one tab item per example. Step 4: in a suitable doc (or a
  new one) list every public iOS API, and in the second column the counterpart found in merged. Step 5: add the
  APIs merged lacks; mark unaligned rows TODO; full alignment of iOS and Android is full marks; score each time an
  API is added to merged, until full marks. Step 6: port all iOS examples to merged (translate, do not change iOS
  code) with the Android APIs of the table, take screenshots, update the docs and README's Android section."
- Findings (2026-11-12, before any code):
  - Licenses: lapism/search, MiguelCatalan/MaterialSearchView and yechaoa/MaterialDesign ship an Apache 2.0
    `LICENSE`; iammert/MultiSearchView states Apache 2.0 in its README. Their code can be transcribed with the
    license and attribution kept. android-cjj/MaterialSearchView has no license, so its code may not be copied or
    translated; its folder would hold an independent Kotlin implementation of the same behavior (a floating button
    that opens a search card with a circular reveal), credited but not derived from its code. Waiting for the user's
    decision.
  - CYLTabBarController's Android library (`Example-Android/cyltabbar`, namespace `com.cyl.tabbar`) is not on Maven
    Central or JitPack, and Gradle source dependencies cannot pin a commit. Plan: `android/merged/settings.gradle.kts`
    checks out CYLTabBarController at the commit pinned in `gradle.properties` (newest commit on any branch, from
    `scripts/latest-cyl-commit.sh`) and includes its `Example-Android` build; a local path override for development.
  - Toolchain: JDK 17 (`~/develop/jdk/jdk-17.0.21+9`), Android SDK (`~/Library/Android/sdk`), Gradle 9.3.1; build
    outside the exFAT volume.
- Decision (user, 2026-11-12): android-cjj gets an original reimplementation, credited but not derived from its code.
- Progress:
  - Step 1 done: `android/` with `lapism-search`, `MiguelCatalan-MaterialSearchView`, `yechaoa-MaterialDesign`,
    `android-cjj-MaterialSearchView`, `iammert-MultiSearchView` and `merged` (next step); `android/README.md`.
  - Step 2 written: lapism, iammert and yechaoa (search screen) copied (already Kotlin); MiguelCatalan's library and
    sample translated from Java to Kotlin (AndroidX); android-cjj independently reimplemented
    (`CYLRevealSearchActivity`). Each folder has `TRANSCRIPTION.md` (source commit, license). No Java file is left.
    Not compiled yet: the folders hold sources only; compilation is checked when they join the Gradle project in
    `merged` (step 3).
  - Added by the rule "Open pull requests and issues of projects we translate" (2026-11-12): the translations are
    done, so each upstream's open pull requests are to be translated and merged into its folder, and each upstream's
    open issues listed in a table below (link, description, status `TODO`) and fixed in our code, scored until 100.
  - PRs and issues done: 22 open PRs merged or marked (table below); 166 open issues DONE or N/A with the reason,
    score 100 ([android-upstream-issues.md](android-upstream-issues.md)).
  - Step 3, first part done: `android/merged` is a Gradle project (Gradle 9.3.1, AGP 8.7.3, Kotlin 2.0.21,
    compileSdk / targetSdk 35, minSdk 23).
    - Modules: `search-lapism`, `search-materialsearchview`, `search-multisearchview` (the libraries, built from
      the folders next to `merged`, sources not copied); `sample-materialsearchview`, `sample-multisearchview`,
      `sample-yechaoa`, `sample-reveal` (the samples, unchanged); `cylsearch` (the CYL API, step 4); `app`.
    - CYLTabBarController: not on Maven and Gradle cannot pin a git dependency to a commit, so
      `settings.gradle.kts` checks out `cyl.tabbar.commit` (gradle.properties, from
      `CYLTabBarController/scripts/latest-cyl-commit.sh`) into `.cyl-deps/` and builds its `cyltabbar` and
      `tabpages` modules; `-Pcyl.tabbar.dir=<path>` or `CYL_TABBAR_DIR` uses a local checkout.
    - The app: `CYLTabBarController` with five tabs (lapism, Material, Multi, Reveal, yechaoa). The lapism tab
      hosts lapism's README usage; the others open the upstream sample activities.
    - Compile fixes found by the first build: lapism `dispatchDraw(Canvas)` and iammert's animator listener
      (non-null parameters of SDK 35); iammert's unused synthetic import; MiguelCatalan sample layouts moved to
      AndroidX class names (they still named `android.support.*` and crashed); the app enables data binding
      (iammert #10); the unused jcenter-only EasingInterpolator dependency dropped; samples keep their own theme
      and opt out of Android 15's edge-to-edge (their toolbars were under the status bar).
    - Verified on an Android 15 emulator (API 35, arm64): all nine sample activities and the lapism tab open with
      no crash; MaterialSearchView filters, wraps long suggestions and fills the query on a tap.
  - Steps 4 and 5 done: [android-api-alignment.md](android-api-alignment.md) lists all 294 public iOS
    declarations (types, enum cases, properties, methods, initializers, protocol requirements, UIKit overrides) with
    the upstream API the iOS doc comment cites and the Kotlin counterpart in the `cylsearch` module, which ports the
    seven iOS classes under the same names. Score 100 (261 DONE, 33 N/A), written by
    `android/merged/scripts/api-alignment.py`; 9 Robolectric behavior tests pass.
  - Step 6 done ([`ffac758`](https://github.com/ChenYilong/CYLSearchViewController/commit/ffac758)): the app ports
    the iOS example. CYLTabBarController from `assets/CYLTabBarConfiguration.json` (titles localized from
    `CYLSearchTabs.bundle`, as on iOS), a raised plus button (`CYLPlusButtonCenterYMultiplier` 0.3, 56 dp: its top
    is above the tab bar) for the search bar page, pages from `CYLTabBarPageRegistry`. Tabs: Search (the search
    example: results, pull to refresh, empty state, overlay), Examples (menu: search example, placeholder styles,
    search bar, ports of the five libraries' examples, original samples), plus, List style, Tag style
    ([tag-view-suggestions.md](tag-view-suggestions.md)). The iOS "Repro" button (a UIKit navigation-item setting
    of Issue #1317) has no Android counterpart. README has an Android section.
  - Verified on the emulator: all five tabs, every menu page, the five ports (MaterialSearchView's six samples)
    and the nine original samples open with no crash; reveal, yechaoa and MultiSearchView were exercised.
  - Screenshots (originals), top to bottom: search tab, examples menu, search bar page, placeholder styles,
    reveal port open, yechaoa port after a search, MultiSearchView port with two searches.

    ![Search tab](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-example-search.png) (commit 79cf4b6, 2026-11-12)

    ![Examples menu](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-example-menu.png) (commit 79cf4b6, 2026-11-12)

    ![Search bar page](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-example-search-bar.png) (commit 79cf4b6, 2026-11-12)

    ![Placeholder styles](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-example-placeholders.png) (commit 79cf4b6, 2026-11-12)

    ![Reveal port](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-port-reveal.png) (commit 79cf4b6, 2026-11-12)

    ![yechaoa port](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-port-yechaoa.png) (commit 79cf4b6, 2026-11-12)

    ![MultiSearchView port](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-port-multisearch.png) (commit 79cf4b6, 2026-11-12)

| Field | Value |
|:---|:---|
| Platform | Android (Kotlin, `android/merged`) |
| Host | macOS 27.3 (26C5035r), JDK 17.0.21, Gradle 9.3.1, AGP 8.7.3, Kotlin 2.0.21 |
| Emulator | `CYL_API35_arm64`, Android 15 (API 35), arm64-v8a, 1080 × 2400 |
| SDK | compileSdk / targetSdk 35, minSdk 23 |
| Repository | [`ffac758`](https://github.com/ChenYilong/CYLSearchViewController/commit/ffac758) on `feat/swift-core`; CYLTabBarController `f410fa7`, CollectionViewClassifyMenu `eb3590e` |
| Taken | 2026-11-12 21:30–21:40 NZDT |

## Open pull requests of the translated projects

Read 2026-11-12 (`AGENTS.md`, "Open pull requests and issues of projects we translate"). lapism/search,
yechaoa/MaterialDesign and android-cjj/MaterialSearchView have no open pull requests. The translations were already
done, so each pull request's changes were translated to Kotlin and merged into the project's folder in `android/`.

| Pull request | Status | What was merged |
|:---|:---|:---|
| [MiguelCatalan/MaterialSearchView#245](https://github.com/MiguelCatalan/MaterialSearchView/pull/245) | Merged (equivalent) | The translation already uses AndroidX. |
| [MiguelCatalan/MaterialSearchView#228](https://github.com/MiguelCatalan/MaterialSearchView/pull/228) | Merged (equivalent) | The translation already uses AndroidX. |
| [MiguelCatalan/MaterialSearchView#220](https://github.com/MiguelCatalan/MaterialSearchView/pull/220) | Merged (adapted) | White suggestion text became `setSuggestionTextColor(color)` / `SearchAdapter.textColor` instead of a hard-coded color. |
| [MiguelCatalan/MaterialSearchView#209](https://github.com/MiguelCatalan/MaterialSearchView/pull/209) | Merged | `useAdapter`: the search layout stays hidden when suggestions are set before the search opens. |
| [MiguelCatalan/MaterialSearchView#200](https://github.com/MiguelCatalan/MaterialSearchView/pull/200) | N/A | README wording only; our `TRANSCRIPTION.md` links the upstream README. |
| [MiguelCatalan/MaterialSearchView#176](https://github.com/MiguelCatalan/MaterialSearchView/pull/176) | Merged | `setSuggestions(suggestions, checkSuggestion)`, `SearchAdapter(…, checkWholeString)`. |
| [MiguelCatalan/MaterialSearchView#159](https://github.com/MiguelCatalan/MaterialSearchView/pull/159) | Merged | `isVoiceAvailable()` returns true when a speech recognizer exists. |
| [MiguelCatalan/MaterialSearchView#153](https://github.com/MiguelCatalan/MaterialSearchView/pull/153) | Merged (adapted) | `SuggestionItem`, `setSuggestions(Array<SuggestionItem>)`, `setSuggestions(suggestions, iconRes)`; `getItem()` still returns the text and `getSuggestionItem()` the item, and `setSuggestionIcon` is kept, so existing callers compile. |
| [MiguelCatalan/MaterialSearchView#146](https://github.com/MiguelCatalan/MaterialSearchView/pull/146) | Merged | Same fix as #159. |
| [MiguelCatalan/MaterialSearchView#130](https://github.com/MiguelCatalan/MaterialSearchView/pull/130) | Merged | `getQuery()`. |
| [MiguelCatalan/MaterialSearchView#127](https://github.com/MiguelCatalan/MaterialSearchView/pull/127) | Merged (via #176) | "Contains" matching is `checkWholeString = true`; the default stays "starts with" so existing behavior does not change. |
| [MiguelCatalan/MaterialSearchView#117](https://github.com/MiguelCatalan/MaterialSearchView/pull/117) | Merged (equivalent) | `setInputType` and the `android:inputType` attribute were already on master and are in the translation. |
| [MiguelCatalan/MaterialSearchView#114](https://github.com/MiguelCatalan/MaterialSearchView/pull/114) | Merged (partly) | `setSuggestionsWithDefault`, `SearchAdapter.setDefaultSuggestions` / `setSearchCovered`. Not merged: its "cover" behavior that makes Back and the tint keep the search open, which would change the existing close behavior. |
| [MiguelCatalan/MaterialSearchView#106](https://github.com/MiguelCatalan/MaterialSearchView/pull/106) | Merged (adapted) | `closeSearch(animate)` and `AnimationUtil.disappear`; `closeSearch()` keeps closing at once, as before. |
| [MiguelCatalan/MaterialSearchView#105](https://github.com/MiguelCatalan/MaterialSearchView/pull/105) | Merged | Same fix as #159. |
| [MiguelCatalan/MaterialSearchView#97](https://github.com/MiguelCatalan/MaterialSearchView/pull/97) | N/A | README wording only. |
| [MiguelCatalan/MaterialSearchView#92](https://github.com/MiguelCatalan/MaterialSearchView/pull/92) | N/A | No changes in the pull request. |
| [MiguelCatalan/MaterialSearchView#81](https://github.com/MiguelCatalan/MaterialSearchView/pull/81) | Merged | `SearchViewListener.onSearchViewAboutToShow()` / `onSearchViewAboutToClose()`, default methods so existing listeners compile. |
| [MiguelCatalan/MaterialSearchView#66](https://github.com/MiguelCatalan/MaterialSearchView/pull/66) | Merged | Same fix as #159. |
| [iammert/MultiSearchView#17](https://github.com/iammert/MultiSearchView/pull/17) | Merged | `selectedTabStyle` (line or dot), the `selectedTabStyle` attribute and `viewIndicator2`. |
| [iammert/MultiSearchView#16](https://github.com/iammert/MultiSearchView/pull/16) | Merged | `setSearchIconDrawable`, `setSearchIconColor`, the `searchIcon` and `searchIconColor` attributes. |
| [iammert/MultiSearchView#15](https://github.com/iammert/MultiSearchView/pull/15) | Merged | `MultiSearchContainerView` uses the binding fields (`it.editTextSearch`) instead of `root.<synthetic id>`, which master still had without the synthetic import; the Gradle and Kotlin versions are set by `android/merged`. |

All 22 open pull requests are handled (19 merged, fully or adapted to keep the existing API; 3 change no code).
Open issues: `docs/android-upstream-issues.md`.

## DONE (2026-11-16): HarmonyOS Rive crash fixes from the sibling libraries, and a check of every platform

- Prompt (verbatim): "CYLTabBarController andCollectionViewClassifyMenu文件夹CYLTableViewPlaceHolder 文件夹has Writing the Rive tab icon component.please learn from it update our 鸿蒙os core component library to fix crash on 鸿蒙os。please learn from it double check this is also fixed on other platform like iOS Android rect native and flutter 微信小程序  continue"
- Prompt (English): "CYLTabBarController, CollectionViewClassifyMenu and CYLTableViewPlaceHolder have written the Rive tab
  icon component; learn from them, update our HarmonyOS core component library to fix the crash on HarmonyOS, and
  double-check that it is fixed on the other platforms too (iOS, Android, React Native, Flutter, WeChat mini program)."
- What the sibling projects found (CYLTabBarController `c795d08`, docs/Rive-Animation.md): `@ohos/rive` 1.0.4 crashes
  (1) with its default GPU renderer on the emulator (`eglDestroySurface` on the EGL worker thread) and (2) when Rive views
  are disposed and recreated many times a second. Fixes: the Canvas renderer on the emulator
  (CYLTableViewPlaceHolder `1902852`, `cylRiveRendererType()`; CollectionViewClassifyMenu `3417e7e`) and no rebuild churn
  (one Rive view per item, kept across relayouts).
- This project: the search core itself has no Rive code on any platform; on HarmonyOS, Rive comes only through the
  vendored libraries. The pins in `harmonyos/oh-package.json5` moved:
  CYLTableViewPlaceHolder `5bcbdb5` → `76762c6` (has the Canvas renderer fix, plus the HUD page and GIF crash fixes),
  CYLTabBarController `ea5b989` → `c795d08` (its HarmonyOS tab bar has no Rive icon yet on the pushed branch).
- Verified (Mate 70 Pro emulator, unsigned HAP, base 7cc3d83): builds; Examples → Search and refresh (pull to refresh),
  Placeholder styles → a placeholder detail; the app keeps one process (no crash), the emulator stays up.

  ![HarmonyOS placeholder detail with the fixed library](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-placeholder-detail-rive-fix-emulator.png) (commit 73244ca, 2026-11-16)

| Platform | Rive in this project | Status |
|:---|:---|:---|
| HarmonyOS | through CYLTableViewPlaceHolder (refresh / placeholder animations) | DONE: pin with the Canvas renderer fix |
| iOS | none in the core; CYLTabBarController's Rive subspec not used (SVGA icons) | no change needed (RiveRuntime uses Metal, no EGL path) |
| Android | none; tab icons default or SVGA | no change needed; CYLTabBarController's Android Rive tap fix (`1cd86c2`) only matters with Rive icons |
| React Native | none (SVGA / symbols) | no change needed (native host views) |
| Flutter | none (SVGA config) | no change needed (native platform views) |
| WeChat mini program | none in cyl-search (Lottie, SVGA) | no change needed (`cyl-rive` is a Canvas renderer already) |
