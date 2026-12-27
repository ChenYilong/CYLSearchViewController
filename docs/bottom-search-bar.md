# BottomSearchBar style of `CYLSearchBarView`

A search bar that floats at the bottom of a page, above the tab bar, and rides on the keyboard. The default style (in the
navigation bar) is unchanged. The design follows Orca's
[`BottomSearchBar.tsx`](https://github.com/stablyai/orca/blob/main/mobile/src/components/nav-bar/BottomSearchBar.tsx) (MIT),
written anew in UIKit; no code is copied.

## Screenshots

- Superseded capture of the placement before 21 pt in glass (commit 484e553, 2026-12-22): [bottom-search-bar-ios-20261222.png](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-ios-20261222.png).
- ![Design reference, keyboard down and up](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-reference-20261222.png) The owner's reference screenshots of Orca mobile (device and OS not recorded); compared with commit 484e553, 2026-12-22.
- Superseded capture (older margins and gaps): [iOS 17.5 and iPad](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-devices-20261223.png). iOS Simulator: iPhone 15, iOS 17.5, and iPad Pro 11-inch (M4), iPadOS 26.5; Xcode 27.2, host macOS 27.4; commit a845e8c, 2026-12-23 NZDT.
- Superseded capture (older margins and gaps): [liquid glass and flat](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-glass-20261223-b.png). iOS Simulator: iPhone 17, iOS 26.5, and iPad Pro 11-inch (M4), iPadOS 26.5; Xcode 27.2, host macOS 27.4; commit 0dd7821, 2026-12-23 NZDT.

![BottomSearchBar states](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-states-20261223.png) iOS Simulator: iPhone 17, iOS 26.5, Xcode 27.2, host macOS 27.4; commit a651cfc plus temporary screenshot test code (not committed), 2026-12-23 NZDT.

### States

| Part of the picture | State | What to look at |
|:---|:---|:---|
| 1 | Rest | the bar floats above the tab bar; the last visible row fades under it |
| 2 | Scrolled | rows run under the bar and the glass tab bar; the bar does not move |
| 3 | End of list | the last row scrolls clear of the bar and its fade |
| 4 | Keyboard, "1" typed | the bar rides on the keyboard; a close button takes the round button's place; the list is filtered |
| 5 | Dark | field fill, border and fade follow dark mode |
| 6 | Landscape | the bar keeps the safe area width; the plus button overlaps it (expected) |
| 7 | Flat, rest | 12 pt sides, 16 pt above the tab bar |
| 8 | Flat, keyboard | the same as 4, in the flat style |

### Default style and bottom style

![Default style](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-sim-ios27.2-20261126-one-navigation-search-field-stitched.png) Default style, for comparison: iOS Simulator: iPhone 18 Pro, iOS 27.2, Xcode 27.2, host macOS 27; commit 9103ae5, 2026-11-26 NZDT.

| | Default style | BottomSearchBar style |
|:---|:---|:---|
| Position | top, in the navigation bar | floats over the list, above CYLTabBar |
| Search button | yes | none; the keyboard's Search key submits |
| Look | white with a dark border | light gray with a thin border |
| Side margins and gap to the tab bar | not applicable (in the navigation bar) | liquid glass: 21 pt and 21 pt; flat: 12 pt and 16 pt |
| Page background of the example | gradient | plain |

### Other platforms, seen running (PR #102)

| Platform | State |
|:---|:---|
| Android | At cdb9ee1b on API 34 with three-button navigation: in Liquid Glass 16 dp sides and 21 dp above the glass capsule, flat 12 dp sides; keyboard open and close recorded, the bar 8 dp above the raised tab bar (8 dp above the flat bar), the raised + button over about 3 dp of the field in glass; light and dark, the new round button art; font scale 2 does not cut the field's text; with the tab bar hidden the bar stands above the system bar and 8 dp above the keyboard; Fade and Slide return transitions on pop, no crash (a temporary build). In landscape with the keyboard up only 26 dp of the 44 dp field shows below the toolbar (the tab bar rising above the keyboard; the fix belongs in CYLTabBarController). On API 37 (gesture navigation) at cdb9ee1b: glass, flat and dark at rest and with the keyboard, the field above the keyboard with no overlap, the whole field in landscape with the keyboard, font scale 2. At 90023df4 on API 34 (2026-12-27): at rest, keyboard open and close, and 200% font with the keyboard up are as above; the first visible frames of a push already show the bar above the tab bar; while the keyboard rises the bar and the tab bar are behind it for about 0.17 s and then appear in place; after it closes the bar stays raised for about 0.7 s (software renderer, the times are indicative); landscape with the keyboard up is still clipped; rotating the screen rebuilds the example on the tab root and the pushed page is lost. The hidden tab bar and the transitions were not rerun: `CYLSearchBottomBar.kt` is unchanged since cdb9ee1b. On API 37 at 90023df4 (with temporary changes, not committed): the first visible frame of a push shows the bar above the tab bar; with the tab bar hidden the bar stands above the gesture handle, moves above the keyboard and comes back; Fade and Slide return transitions finished with no crash, and the field kept its width in the Fade. At 84e2acc5 on API 34, three-button navigation (2026-12-27, build of its sources, `web.apk`): flat style, pages after a scroll: the address page's row 60 and the search controller's rows end above the tab bar, and the bottom search bar's list (rows 20 to 30) scrolls with its bar above the tab bar; the list's own end is not confirmed in flat, and the "Search and refresh" results list did not scroll in that run. The field's width while a page is dragged sideways was seen on a temporary two-page build (not committed; the committed example has no pager): the field stays 429 px wide at rest and while the page is dragged, and the bar stays put. Not rerun in flat: the hidden tab bar and Fade/Slide. The committed example has no pager, so a swipe back does not move the page before it pops; `aPageSlidingOutToTheLeftKeepsItsSideMargins` covers the sliding page in unit tests. |
| HarmonyOS | Seen with the add-on: at rest in Liquid Glass and flat, keyboard up, the end of the list, and dark with the floating glass tab bar (at rest and keyboard up). The side margins are the same at rest, with the keyboard up and while it closes (a9bcf637). At 004ab31b plus a temporary build (not committed: rows with a tap action, `fontSizeScale` `followSystem`): taps beside and under the field started no row, a tap on the field focused it and a tap on a visible row above the fade worked; at the largest system font size (特大) the row and field text is not cut and the last row scrolls clear of the bar. The committed demo has no tap action and does not follow the system font size. At cdb9ee1b (DevEco Studio 6.0.1): the HAR and the HAPs build; the round button shows the three sliders in light and dark, a system symbol is drawn as before, and `navigationButtonTellsSymbolsFromImages` and `bottomSearchBarListFollowsTextSetFromCode` pass |
| Flutter (Android) | At cdb9ee1b on API 34 behind the tab bar: 16 dp sides in Liquid Glass, 12 dp flat; 8 dp above the keyboard, in portrait and in landscape; a light/dark switch while the page is open recolors the field both ways; the new round button art in light and dark; font scale 2 does not cut the field's text; in the flat style, taps on the opaque strip below and beside the bar reached no row. In the flat style, 5 s after a font scale change with the app running the example's tab bar was drawn partly below the screen, also on a page without this bar. Not seen: strip taps in Liquid Glass, API 35 and later at this commit |
| React Native (Android) | At cdb9ee1b on API 34 behind the tab bar: 16 dp sides in Liquid Glass, 12 dp flat; 8 dp above the keyboard in glass and flat, light, dark and landscape; taps on the opaque strip reached no row; a page without a tab bar stands above three-button navigation; at font scale 2 (the page opened after the change) the field's text is not cut. The example crashes (SIGSEGV in libart) when the system font size changes while it runs, on the home page too; the master build of 2026-12-25 crashes with the same signal, fault address and top frame. At 90023df4 (2026-12-27): flat 12 dp and glass 16 dp sides, light, dark and landscape again; the crash came on the fourth font change, and the first change returned the app to the tab root; with the keyboard the bar does not ease but moves in one step, both ways, on API 34 and API 37 alike, because React Native 0.88 ships the feature flag `enableLayoutAnimationsOnAndroid` off, so the bar's `LayoutAnimation` does nothing on Android (on API 34 the window also resizes before the keyboard event); in landscape the raised + button of the tab bar is cut at its top, also on a tab root (CYLTabBarController). Strip taps and the page without a tab bar were not rerun: the bar's host is unchanged since cdb9ee1b. On API 37: a dark cold start, at rest and with the keyboard. Not seen: the other states on API 35 and later |
| Mini program | DevTools simulator: at rest and searching; keyboard-up position UNVERIFIED (the simulator draws no keyboard) |

With the keyboard, the bar moves over 0.25 s on HarmonyOS and in the mini program. On React Native on Android it moves
in one step: the `LayoutAnimation` it asks for is off by default in React Native 0.88. React
Native on iOS moves it in the keyboard's own animation (`CylsearchKeyboardRiderView`, because Fabric's LayoutAnimation
has no keyboard curve). The opaque strip takes its own taps on every platform. The mini program's animation and strip tap handling are
UNVERIFIED on a running build, and so are React Native's strip taps on Android since cdb9ee1b. On HarmonyOS, snapshot
bursts (no video; the duration was not measured) caught one mid-move frame as the keyboard opened and one as it
closed; in the opening frame the keyboard covered the lower part of the field and the tab bar was also drawn at the top left
of the screen. The iOS move is measured below.

- ![BottomSearchBar on Android at cdb9ee1b](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-android-api34-pr107-20261224.png) Android 14 (API 34) emulator 1080x2400, three-button navigation, JDK 17 Gradle build, host Windows 11 Pro 10.0.22631; commit cdb9ee1b, 2026-12-24 NZDT.
- ![BottomSearchBar on Android, font scale 2 and hidden tab bar](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-android-api34-font-hidden-pr107-20261224.png) Android 14 (API 34) emulator 1080x2400, three-button navigation, JDK 17 Gradle build (hidden tab bar: a temporary build, not committed), host Windows 11 Pro 10.0.22631; commit cdb9ee1b, 2026-12-24 NZDT.
- ![BottomSearchBar on Android, landscape with the keyboard](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-android-api34-landscape-keyboard-pr107-20261224.png) Android 14 (API 34) emulator 2400x1080, three-button navigation, JDK 17 Gradle build, host Windows 11 Pro 10.0.22631; commit cdb9ee1b, 2026-12-24 NZDT.
- ![BottomSearchBar in Flutter, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-flutter-api34-pr107-20261224.png) Android 14 (API 34) emulator 1080x2400, three-button navigation, Flutter 3.50.0 debug build, host Windows 11 Pro 10.0.22631; commit cdb9ee1b, 2026-12-24 NZDT.
- ![BottomSearchBar in Flutter, flat and font scale 2](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-flutter-api34-flat-font-pr107-20261224.png) Android 14 (API 34) emulator 1080x2400, three-button navigation, Flutter 3.50.0 debug build (rows log their taps: a temporary change, not committed), host Windows 11 Pro 10.0.22631; commit cdb9ee1b, 2026-12-24 NZDT.
- ![BottomSearchBar in Flutter, landscape](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-flutter-api34-landscape-pr107-20261224.png) Android 14 (API 34) emulator 2400x1080, three-button navigation, Flutter 3.50.0 debug build, host Windows 11 Pro 10.0.22631; commit cdb9ee1b, 2026-12-24 NZDT.
- ![BottomSearchBar in Flutter, flat style, keyboard open and close](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-flutter-flat-keyboard-pr107-20261225.png) Android 14 (API 34) emulator 1080x2400, three-button navigation, Flutter 3.50.0 debug build (rows log their taps: a temporary change, not committed), host Windows 11 Pro 10.0.22631; commit cdb9ee1b, 2026-12-25 NZDT.
- ![BottomSearchBar on Android, API 34](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-bottom-bar-api34-pr107-20261227.png) Android SDK build, Android 14 (API 34) emulator, three-button navigation, host Windows 11 Pro 10.0.22631; commit 90023df4, 2026-12-27 NZDT.
- ![BottomSearchBar in React Native, API 34](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/rn-bottom-bar-api34-pr107-20261227.png) React Native 0.88.0 debug APK with the bundle embedded (not dev), Android 14 (API 34) emulator, three-button navigation, host Windows 11 Pro 10.0.22631; commit 90023df4, 2026-12-27 NZDT.
- ![React Native bottom bar and tab bar in landscape](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/rn-bottom-bar-landscape-api34-pr107-20261227.png) React Native 0.88.0 debug APK with the bundle embedded (not dev), Android 14 (API 34) emulator, three-button navigation, host Windows 11 Pro 10.0.22631; commit 90023df4, 2026-12-27 NZDT.
- ![BottomSearchBar on Android, API 37: push, transitions, hidden tab bar](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-bottom-bar-api37-transitions-pr107-20261227.png) Android SDK build with temporary changes (not committed), Android 17 (API 37) emulator 1080x2400, gesture navigation, host Windows 11 Pro 10.0.22631; commit 90023df4, 2026-12-27 NZDT.
- ![BottomSearchBar on Android, flat style: pages after a scroll](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-flat-scrolled-pr107-20261227-v2.png) Android 14 (API 34) emulator 1080x2400, three-button navigation, JDK 17 Gradle build, host Windows 11 Pro 10.0.22631; build of commit 84e2acc5 sources, 2026-12-27 NZDT.
- ![BottomSearchBar on Android, the field while a page is dragged sideways](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-bottom-bar-pager-pr107-20261227-v2.png) Android 14 (API 34) emulator 1080x2400, three-button navigation, host Windows 11 Pro 10.0.22631; temporary two-page build (not committed) from commit 90023df4 with the address-page changes of 69ca2e60, 2026-12-27 NZDT.
- ![BottomSearchBar in React Native, API 37, dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/rn-bottom-bar-api37-dark-pr107-20261227.png) React Native 0.88.0 debug APK with the bundle embedded (not dev), Android 17 (API 37) emulator 1080x2400, gesture navigation, host Windows 11 Pro 10.0.22631; commit 90023df4, 2026-12-27 NZDT.
- ![BottomSearchBar on HarmonyOS at the largest system font size](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-bottom-bar-large-text-pr107-20261227.png) HarmonyOS 6.0.1 (API 21) emulator 1316x2832, DevEco Studio 6.0.1, host Windows 11 Pro 10.0.22631, zh_CN; commit 004ab31b plus a temporary build, not committed, 2026-12-27 NZDT.
- ![BottomSearchBar on HarmonyOS: strip taps and the keyboard move](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-bottom-bar-taps-motion-pr107-20261227.png) HarmonyOS 6.0.1 (API 21) emulator 1316x2832, DevEco Studio 6.0.1, host Windows 11 Pro 10.0.22631, zh_CN; commit 004ab31b plus a temporary build, not committed, 2026-12-27 NZDT.
- ![BottomSearchBar in React Native, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-rn-api34-pr107-20261225.png) React Native 0.88.0 release bundle (rows log their taps: a temporary change, not committed), Android 14 (API 34) emulator 1080x2400, three-button navigation, host Windows 11 Pro 10.0.22631; commit cdb9ee1b, 2026-12-25 NZDT.
- ![BottomSearchBar in React Native, flat and without a tab bar](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-rn-api34-flat-notab-pr107-20261225.png) React Native 0.88.0 release bundle (the page without a tab bar: a temporary build, not committed), Android 14 (API 34) emulator 1080x2400, three-button navigation, host Windows 11 Pro 10.0.22631; commit cdb9ee1b, 2026-12-25 NZDT.
- ![BottomSearchBar in React Native, font scale 2](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-rn-api34-font-pr107-20261225.png) React Native 0.88.0 release bundle (rows log their taps: a temporary change, not committed), Android 14 (API 34) emulator 1080x2400, three-button navigation, host Windows 11 Pro 10.0.22631; commit cdb9ee1b, 2026-12-25 NZDT.
- ![BottomSearchBar in React Native, landscape](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-rn-api34-landscape-pr107-20261225.png) React Native 0.88.0 release bundle (rows log their taps: a temporary change, not committed), Android 14 (API 34) emulator 2400x1080, three-button navigation, host Windows 11 Pro 10.0.22631; commit cdb9ee1b, 2026-12-25 NZDT.
- ![BottomSearchBar on HarmonyOS, the sliders button](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-harmonyos-button-pr107-20261225.png) HarmonyOS 6.0.1 (API 21) emulator 1316x2832, DevEco Studio 6.0.1, host Windows 11 Pro 10.0.22631; commit cdb9ee1b, 2026-12-25 NZDT.
- ![BottomSearchBar on Android API 37](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-android-api37-pr107-20261225.png) Android 17 (API 37) emulator 1080x2400, gesture navigation, JDK 17 Gradle build, host Windows 11 Pro 10.0.22631; commit cdb9ee1b, 2026-12-25 NZDT.
- ![BottomSearchBar on Android API 37, landscape](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-android-api37-landscape-pr107-20261225.png) Android 17 (API 37) emulator 2400x1080, gesture navigation, JDK 17 Gradle build, host Windows 11 Pro 10.0.22631; commit cdb9ee1b, 2026-12-25 NZDT.
- ![BottomSearchBar on Android](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-android-pr102-20261224.png) Android 17 (API 37) emulator, medium phone 1080x2400, JDK 17 Gradle build, host Windows 11 Pro 10.0.22631; commit 6609c7c2, 2026-12-24 NZDT.
- ![BottomSearchBar on Android 14, before and after](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-android-api34-pr102-20261224.png) Android 14 (API 34) emulator, 1080x2400, three-button navigation, JDK 17 Gradle build, host Windows 11 Pro 10.0.22631; commits 50a85af0 (before) and ac60bd27 (after), 2026-12-24 NZDT.
- ![BottomSearchBar on Android, landscape](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-android-landscape-pr102-20261224.png) Android 17 (API 37) emulator, medium phone 2400x1080, JDK 17 Gradle build, host Windows 11 Pro 10.0.22631; commit 6609c7c2, 2026-12-24 NZDT.
- ![HarmonyOS example: the last row above the tab bar](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-tabbar-covers-last-row-pr107-20261225.png) HarmonyOS 6.0.1 (API 21) emulator 1316x2832, DevEco Studio 6.0.1, host Windows 11 Pro 10.0.22631, zh_CN; before: commit d32e5099, after: d32e5099 plus the end offset change that adds this line, 2026-12-25 NZDT.
- ![HarmonyOS example: search overlay, contact list, plus page and tag editor above the tab bar](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-last-row-checks-pr107-20261225.png) HarmonyOS 6.0.1 (API 21) emulator 1316x2832, DevEco Studio 6.0.1, host Windows 11 Pro 10.0.22631, zh_CN; before: commit 9950f666, after: 9950f666 plus the change that adds this line (contact lists with 30 temporary test contacts), 2026-12-25 NZDT.
- ![HarmonyOS example: every page at its end, Liquid Glass](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-sweep-glass-pr107-20261225.png) HarmonyOS 6.0.1 (API 21) emulator 1316x2832, DevEco Studio 6.0.1, host Windows 11 Pro 10.0.22631, zh_CN; commit 12a9f9ff plus temporary long data (150 suggestions, 30 contacts), not committed, 2026-12-25 NZDT. No page or overlay list ends under the tab bar.
- ![HarmonyOS example: every page at its end, flat](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-sweep-flat-pr107-20261225.png) HarmonyOS 6.0.1 (API 21) emulator 1316x2832, DevEco Studio 6.0.1, host Windows 11 Pro 10.0.22631, zh_CN; commit 12a9f9ff plus the same temporary data, 2026-12-25 NZDT. No page or overlay list ends under the tab bar.
- ![HarmonyOS MaterialSearchView sticky sample at its end, Liquid Glass and flat](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-sticky-sample-pr107-20261226.png) HarmonyOS 6.0.1 (API 21) emulator 1316x2832, DevEco Studio 6.0.1, host Windows 11 Pro 10.0.22631, zh_CN; commit 102039b7, 2026-12-26 NZDT. Added to the page sweep: the 60-row list ends above the tab bar.
- ![Android example: pages end above the tab bar](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-tabbar-last-row-pr107-20261226.png) Android 17 (API 37) emulator 1080x2400, gesture navigation, host Windows 11 Pro 10.0.22631, Liquid Glass; before: commit 102039b7, after: the change committed as 6333c5cf, 2026-12-26 NZDT. Before it, the results list, the lapism list, the placeholder styles, the "Hold to ask" button and the editing bar of the tag editor ended under the tab bar. Flat style not checked.
- ![Flutter and React Native on Android: the address page](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-wrappers-address-pr107-20261226.png) Android 17 (API 37) emulator 1080x2400, gesture navigation, Flutter 3.50.0, React Native 0.88.0, host Windows 11 Pro 10.0.22631, 2026-12-26 NZDT, commit bc8eb312. The URL keyboard, the selected address, history and popular searches, the progress bar with the stop button and the failed page with Retry. Tapping stop and pull to refresh on this page: UNVERIFIED.
- ![Flutter and React Native on Android: the new tag bar](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-wrappers-tagbar-pr107-20261226.png) Android 17 (API 37) emulator 1080x2400, gesture navigation, Flutter 3.50.0, React Native 0.88.0, host Windows 11 Pro 10.0.22631, 2026-12-26 NZDT; before: commit bc8eb312, after: the change committed as 4cfa4be8. The Flutter bar lay under the system gesture handle (after the fix, not looked at with the keyboard up). React Native pages looked at: the "List style" and "Tag style" tab roots, the end of a result list, the tag editor; its other pages are UNVERIFIED.
- ![Flutter and React Native on Android: refreshTriggerMode](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-wrappers-trigger-pr107-20261226.png) Android 17 (API 37) emulator 1080x2400, gesture navigation, Flutter 3.50.0, React Native 0.88.0, host Windows 11 Pro 10.0.22631, 2026-12-26 NZDT, commit bc8eb312, screen size 1080x1400 for a long list. One drag from mid-list past the top refreshes with `anywhere` (React Native) and does not with `onEdge` (both); from the top, `onEdge` refreshes. Flutter `anywhere` was not run with this long drag.
- ![HarmonyOS tag editor, manage mode: titles in Liquid Glass and flat](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-tag-titles-manage-pr107-20261225.png) HarmonyOS 6.0.1 (API 21) emulator 1316x2832, DevEco Studio 6.0.1, host Windows 11 Pro 10.0.22631, zh_CN; commit 12a9f9ff, 2026-12-25 NZDT. In Liquid Glass some titles are blank or cut; the fix belongs in CollectionViewClassifyMenu (PR #107).
- ![BottomSearchBar on HarmonyOS with the add-on](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-harmonyos-tabbar-pr102-20261224.png) HarmonyOS 6.0.1 (API 21) emulator 1316x2832, DevEco Studio 6.0.1, host Windows 11 Pro 10.0.22631; commit 5b7b3118 (the two dark images: a temporary build, not committed), 2026-12-24 NZDT.
- ![BottomSearchBar on HarmonyOS: keyboard, dark and flat](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-harmonyos-emulator-pr102-a9bcf637-20261224.png) HarmonyOS 6.0.1 (API 21) emulator 1316x2832, DevEco Studio 6.0.1, host Windows 11 Pro 10.0.22631; commit a9bcf637, 2026-12-24 NZDT. The hypium test `bottomSearchBarListFollowsTextSetFromCode` passed there (1 of 1).
- Superseded capture (before the add-on): ![BottomSearchBar on HarmonyOS](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-harmonyos-pr102-20261223.png) HarmonyOS 6.0.1 (API 21) emulator Mate 70 Pro, DevEco Studio 6.0.1, host Windows 11 Pro 10.0.22631; commit 0e22a5fb (before the rebase onto #101), 2026-12-23 NZDT.
- ![BottomSearchBar in the WeChat mini program](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-miniprogram-pr102-20261223.png) WeChat DevTools simulator, iPhone 12/13 (Pro) 390x844, base library 3.6.6, WeChat 8.0.5, host Windows 11 Pro 10.0.22631; commit 13860029, 2026-12-23 NZDT.
- ![BottomSearchBar in Flutter and React Native behind the tab bar](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-wrappers-api34-pr102-20261224.png) Flutter 3.50.0 and React Native 0.88.0 on Android 14 (API 34) emulator, 1080x2400, three-button navigation, host Windows 11 Pro 10.0.22631; commit dd17f80a, 2026-12-24 NZDT.
- ![BottomSearchBar in Flutter](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-flutter-pr102-20261224.png) Flutter 3.50.0 on Android 17 (API 37) emulator, medium phone 1080x2400, host Windows 11 Pro 10.0.22631; commit 724849e8, 2026-12-24 NZDT.
- ![BottomSearchBar in React Native](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-react-native-pr102-20261224.png) React Native 0.88.0 on Android 17 (API 37) emulator, medium phone 1080x2400, host Windows 11 Pro 10.0.22631; commit 6609c7c2, 2026-12-24 NZDT.
- ![BottomSearchBar in React Native on iOS](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-ios-rn-final-20261224.png) React Native 0.88.0, iPhone 17 Simulator, iOS 26.5, Xcode 27.2, host macOS 27.4; commit 4c6766b, 2026-12-24 NZDT.
- ![BottomSearchBar in React Native on iOS, keyboard rise](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-ios-rn-final-keyboard-rise-20261224.png) React Native 0.88.0, iPhone 17 Simulator, iOS 26.5, Xcode 27.2, host macOS 27.4; commit 4c6766b, 2026-12-24 NZDT.
- ![BottomSearchBar in Flutter on iOS](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-ios-fl-final-20261224.png) Flutter 3.47.9 (a build copy with the demo shown and a local path override), iPhone 17 Simulator, iOS 26.5, Xcode 27.2, host macOS 27.4; commit 4c6766b, 2026-12-24 NZDT.

## Use

```swift
let bar = CYLSearchBarView.bottomSearchBar(placeholder: "Search")
bar.navigationImage = UIImage(systemName: "slider.horizontal.3")   // optional round button; none by default
bar.navigationAccessibilityLabel = "Filter"
bar.navigationHandler = { _ in /* show the filters */ }
bar.delegate = self
bar.installAtBottom(of: self, scrollView: tableView)               // in viewDidLoad
```

The example page is Examples, "Bottom search bar" (`CYLSearchBottomBarDemoViewController`).

## Layout and behavior

| Item | Value |
|:---|:---|
| Field and round buttons | 44 pt high, 12 pt side margins (a host geometry may change them), 8 pt between them |
| Gap at rest | 16 pt above the bottom safe area (the tab bar, or the home indicator); see `CYLSearchBottomBarGeometry` |
| Gap over the keyboard | 8 pt |
| Searching (focus or a query) | the round button gives way to a round close button after the field; the field's own clear button is off |
| Fade | 36 pt above the bar into `bottomFadeColor` (`systemBackground` by default; set the page's color, or nil for none), opaque down to the top of what covers the bottom (a tab bar or toolbar in the safe area, or the height the host names), else to the page's bottom; taps in the opaque area, under and beside the bar, are the bar's |
| List | `scrollView` gets a bottom content inset, so the last row scrolls clear of the bar and its fade |
| VoiceOver | set `navigationAccessibilityLabel` with `navigationImage`; without it UIKit names the button from the image |

- Interactive dismissal: give the list `keyboardDismissMode = .interactive` and set `dismissesKeyboardOnOutsideTouch = false`,
  else the start of a drag hides the keyboard at once.
- **Raised plus button (expected, owner 2026-12-23)**: the button may overlap the bottom of the search bar and handles its
  own taps there, in both styles. The bar sits fully above the tab bar itself.

## Install: the optional `CYLBottomSearchBar` component

The style needs CYLTabBarController for its default height and gaps (owner, 2026-12-23), so it is a separate component. The
core alone brings no tab bar and does not have `bottomSearchBar(placeholder:)`.

- SwiftPM (and Xcode "Add Package Dependencies"): add the product `CYLBottomSearchBar`, then
  `import CYLBottomSearchBar` and `import CYLSearchViewController`.
- CocoaPods: `pod 'CYLSearchViewController/BottomBar'`; `import CYLSearchViewController`. The podspec names no version,
  so the Podfile names by `:git` and `:tag` every pod that the trunk lacks or holds too old. CYLTabBarController must be
  named that way, at 1.100 or later: the trunk's 1.99.72 has no `CYLUtils` class and the component does not compile with it.
  A `flatDesign` tab bar also needs `pod 'CYLTabBarController/CYLFlatDesignTabBar'` from the same `:git` and `:tag` (it
  brings Lottie); without it iOS 26 and later draw the default glass bar, which the flat room does not fit.
  Objective-C++ (`.mm`, where C++ modules are off) that imports the Swift header must import these two first, each on its
  own line: `#import <CYLTableViewPlaceHolder/CYLTableViewPlaceHolder.h>` and, with `BottomBar`,
  `#import <CYLTabBarController/CYLTabBarController.h>`, then `#import <CYLSearchViewController/CYLSearchViewController-Swift.h>`.
  Plain Objective-C with modules needs neither: the header imports them itself (checked by compiling each case against the
  React Native example's CocoaPods build, Xcode 27.2, 2026-12-24).
- A separate product, not a SwiftPM trait: any consumer can select a product. Whether Xcode's UI can enable a trait of a
  package was not verified, and CocoaPods has no traits.
- The tab bar is the product `CYLTabBarController` of CYLTabBarController-Swift, with `traits: []` (no Lottie). It does not
  depend on this package.

## Room for the tab bar: `CYLSearchBottomBarGeometry`

A `CYLTabBarController` answers by default; the bar finds it from the page given to `installAtBottom`. A page or a tab bar
controller of your own that conforms overrides it (the page first). Without either, the bar keeps 16 / 12 and the safe area.
A `CYLTabBarController` subclass already conforms: override the methods there instead of declaring the conformance again.

```swift
extension MyTabBarController: CYLSearchBottomBarGeometry {
    func bottomBarRestingGap(in view: UIView) -> CGFloat { 21 }     // above whatever covers the bottom
    func bottomBarSideInset(in view: UIView) -> CGFloat { 21 }      // from the safe area's sides
    func bottomBarCoveredHeight(in view: UIView) -> CGFloat { 0 }   // from the view's bottom, when the safe area is not enough
}
```

| | Flat (and without liquid glass) | Liquid glass |
|:---|:---|:---|
| Side margin | 12 pt | 21 pt |
| Gap | 16 pt above the safe area | 21 pt above the tab bar |
| Result on iPhone 17, iOS 26.5 | bar bottom 16 pt above the tab bar | tab bar top y = 791: bar bottom y = 770; the raised button's frame (top y = 760) overlaps 10 pt |

The 21 pt is a value measured on iOS 26.5 and 27.2 (iPhone 17): neither UIKit nor CYLTabBarController has an API for the glass platter's inset.
The covered height comes from `tabBar.frame`, and glass is detected with `CYLUtils.isLiquidGlassActive()`. Content runs
under the glass; `scrollView` is inset so the last row scrolls clear of the bar.

## Rules this style departs from (accepted by the owner)

The owner asked for a floating bar that looks like the reference, and on 2026-12-23 (22:50 NZDT) answered "A": accept
the style as it is, with a plain page background. The answer covers these departures and no merge.

- "A search bar never covers any view": the bar floats over its list, which it insets.
- "Every `CYLSearchBarView` keeps the default search button" (core.md, "One search field"; example-demos.md, rule 9): the
  reference has none, so this style turns it off. The keyboard's Search key submits.
- "One look, the navigation field preset": this is a second look.
- example-demos.md, rule 13 (gradient behind the tab bar): the demo page is plain, so the fade into the page color shows.

## Other platforms

Added 2026-12-23. The default bar is unchanged everywhere. The status of each platform's build and tests is in
[task-log.md](task-log.md); what was seen running is in "Other platforms, seen running" above.

| Platform | Use | Placement |
|:---|:---|:---|
| Android | above a tab bar, `cylsearch-bottombar`: `CYLTabBarBottomSearchBar.create(context, placeholder)`, `.install(bar, controller, frameLayout, list)`; without the module, opt in to `CYLBottomSearchBarComponentApi` for `bottomSearchBar` and `installAtBottom` | insets and `WindowInsetsAnimation`; the list gets bottom padding |
| HarmonyOS | `CYLSearchBarView.bottomSearchBar(placeholder)` in `CYLSearchBottomBarContainer` | keyboard height event with avoidance `NONE` while shown; give the list `contentEndOffset(bar.bottomContentInset)` |
| Flutter (Android; iOS needs a release with the component) | `CYLSearchBarView.bottomSearchBar(...).installAtBottom(scrollView: list)` | `MediaQuery` insets; the list's bottom padding is in `MediaQuery` |
| React Native (Android; iOS with the `BottomBar` subspec) | `CYLSearchBarView.installAtBottom(CYLSearchBarView.bottomSearchBar(props), list, options)` | `Keyboard` events (on iOS `CylsearchKeyboardRiderView` moves the bar); the list gets `contentContainerStyle` padding |
| WeChat mini program | `<cyl-search-bar bottomSearchBarStyle bottomInset="{{...}}">` | `wx.onKeyboardHeightChange`; `bind:bottominsetchange` gives the list its inset |

### Room for a floating tab bar: the optional add-ons

As on iOS, the room above CYLTabBarController comes from an optional add-on, and the core does not depend on a tab bar.
An app that uses the style above a tab bar takes the add-on; its values can be overridden. None of the add-ons is
published.

| Platform | Add-on | How the tab bar is read |
|:---|:---|:---|
| Android | module `cylsearch-bottombar`: `CYLTabBarBottomSearchBar.create` and `install(bar, controller, container, list)` | the controller's style; the covered height is what the shown tab bar overlaps the page, so a hidden bar leaves no room |
| HarmonyOS | HAR `cyl-search-bottom-bar`: `cylTabBarBottomSearchBar` in `CYLTabBarSearchBottomBarContainer` | the app passes `styleType`; the covered height from `CYLBottomOverlayInsetStorageKey`, in the floating styles only |
| Flutter | package `cyl_search_bottom_bar`: `tabBar.bottomSearchBarRoom(...)` | the tab bar's `styleType`, its height (64 by default, 49 on iOS) and the bottom inset |
| React Native | `cyl-search-view-controller-react-native/bottom-tab-bar`: `cylBottomSearchBarRoom` | the app passes the style, the safe area's bottom and a height (64 by default, 49 on iOS) |
| Mini program | `core/cyl-bottom-tab-bar`: `cylBottomSearchBarRoom` | the app passes the style, the safe area's bottom and a height (48 by default) |

| | Flat | Liquid glass |
|:---|:---|:---|
| Side margin | 12 (the mini program and HarmonyOS), 12 dp (Android) | 16 dp on Android; 21 on iOS, HarmonyOS and the mini program |
| Gap above the tab bar | 16 | 21 |

Android's glass values follow iOS's rule with that capsule's own numbers: its side margin is 16 dp, so the bar lines up
with it; the gap above it is 21 dp (owner, 2026-12-23). The Android add-on is the public way to the style: the core's
factory and `installAtBottom` carry the opt-in mark `CYLBottomSearchBarComponentApi`. On the other platforms the core's
calls stay public, so the add-on is how to get the room right and nothing enforces it.

On Flutter, React Native and the mini program the bar draws 12 of the side distance itself, so a smaller `sideInset` has
no effect. On iOS the Flutter and React Native add-ons take UIKit's
tab bar (49 plus the safe area) as the covered height, and the Flutter demo is not offered until a release has the
component. Measured on 2026-12-24 (commit 3f51051, iPhone 17 iOS 26.5 Simulator, React Native and Flutter, light and
dark; the Flutter values come from a build copy with the demo shown and `flutter_cylsearch`'s own package linking the product through a local path
override): sides 21 in glass and 12 flat, gap above the tab bar 21 and 16, gap above the keyboard 8. The React Native
keyboard rider on iOS (2026-12-24, iPhone 17 iOS 26.5, liquid glass, notification duration 0.383 s, curve 7): in every
recorded frame of a rise the bar is at least 8.3 pt above the keyboard, also with the JavaScript thread blocked for
500 ms (the strip then comes late); in a fall the gap grows with the keyboard's way out, to 100.7 pt at most (104 at
rest), so the bar does not hang; in landscape and back with the keyboard up it stands 8 pt above it; the field and the
close button take taps while lifted. On the way down the strip shortens at once, so list rows show under the falling
bar (as in the core). Touches through the full-page rider (2026-12-24, commit 4ef2571's build with a temporary tap action
on the rows, iPhone 17 iOS 26.5, liquid glass), with the keyboard down and up: a row takes its tap, a drag from a row or
from the fade scrolls the list, the back button works, and a tap on the opaque strip beside the bar does not reach the row
under it; with the keyboard up each touch outside the bar also hides the keyboard. With the list at its end, showing and
hiding the keyboard does not move the rows, and the last row ends above the fade. After filtering while
scrolled to the end (30 rows, then `1`, 12 rows), hiding the keyboard by a tap or a drag moves the rows with the bar (the
rider view moves the list to its new end; seen in recordings on iPhone 17, iOS 26.5, Release build of 585cf24 plus this
change, 2026-12-25; before it they moved about 240 pt in one frame). Inside a `KeyboardAvoidingView` (`behavior="padding"`) the bar is not lifted twice: it stood at the same place as without
one, 8 pt above the docked keyboard (iPhone 17, iOS 26.5, Release build of 8b23942 with a temporary page, 2026-12-25).
UNVERIFIED: a floating iPad keyboard and Slide Over (they need an iPad with a real pointer). Interactive dismissal cannot happen while the React Native iOS bar's own field has the focus: the start of a drag
hides the keyboard at once, and the iOS bridge ignores `dismissesKeyboardOnOutsideTouch` (by the code). Two limits of
React Native on iOS, both by the code: inside a sheet (a `Modal` with `pageSheet` or `formSheet`) the list's bottom
padding is too small by the sheet's top offset while the keyboard is up, though the bar is placed correctly; and a page
that mounts while the keyboard is already up starts with its bar behind the keyboard. The React Native flat values of 3f51051 were measured over CYLTabBarController's default
bar, a glass capsule on iOS 26: the example's Podfile lacked `CYLTabBarController/CYLFlatDesignTabBar`, which an app with
CocoaPods needs for `flatDesign`. With it (2026-12-24, iPhone 17 iOS 26.5): the flat bar is full width and 83 pt high,
sides 12, gap above it 16, gap above the keyboard 8, and the switch goes flat, glass, flat, glass, flat. In flat on iOS both
wrapper examples raise the plus button by 16 (`CYLPlusButtonCenterYOffset`, as the iOS example does): its tab's title is no
longer covered; the button's top overlaps the search field's lower edge by about 3 pt, and in Flutter the title's first and
last letters are cut off (React Native shows it whole). The React Native overlap with the
keyboard needs
React Native 0.86 or later in an edge-to-edge app.

TODO:

- Flutter on iOS: publish a release with `CYLBottomSearchBar`, then let the optional package
  `flutter_cylsearch_bottombar` link it with an iOS plugin of its own (not `flutter_cylsearch`, which would link the tab
  bar into every app); the plugin looks for the component at run time (the lookup found it on 2026-12-24 with the product
  linked by `flutter_cylsearch`'s own package through a local override; UNVERIFIED when the optional package or the app
  links it).
- The round button of the Android, HarmonyOS, Flutter, React Native (Android) and mini program demos shows three sliders
  drawn for them after the iOS `slider.horizontal.3` (owner, 2026-12-24; not exported or traced). On HarmonyOS the library
  draws a system symbol as a symbol and any other resource as an image in the text color. Seen on Android, Flutter, React Native and HarmonyOS
  (API 34, cdb9ee1b, light and dark); not yet seen in the mini program.
- Publishing the add-ons, and their names, are the owner's decision.
- React Native on Android: ease the bar with the keyboard (a native rider as on iOS, or `Animated`, which would not help
  where the window resizes).
- Per platform, not seen on a running build: HarmonyOS a video of the keyboard move (only snapshot bursts);
  Flutter (Android) strip taps in Liquid Glass and API 35 and later; React Native (Android) API 35 and later beyond the dark cold start; large system text in the mini program; the mini program on a phone.
- Seen on iOS (iPhone 17, iOS 26.5, commit 8b23942, 2026-12-25): a temporary React Native page set left a page with a bottom bar and
  opened one with an ordinary bar three times with the right look each time, and a 28 pt appearance font was set and removed
  with the normal font back. `RunnerTests` covers the same font reset in Flutter. Later the same day the core was changed so that a removed appearance also
  gives the fill, the border and the other looks it drew back (unit tests; not seen on screen).
- Seen on iOS 27.2 (iPhone 17 Simulator, Xcode 27.2, host macOS 27.4, commit 9950f66, 2026-12-25; the Flutter build a copy
  with the demo shown), Liquid Glass, both wrappers: sides 21 pt, 20 pt above the tab bar (measured to the edge of the glass),
  8 pt above the keyboard. Large text (`accessibility-large`, page opened after the change): the field's text grows and is not
  cut, the field is 47 pt high instead of 44; gap above the tab bar 23 pt (Flutter) and 25 pt (React Native), above the
  keyboard 10 and 12 pt. A page already open keeps its field text size (Flutter). Flutter in landscape (`Info.plist` limited to
  landscape): sides 21 pt from the safe area, 26 pt above the tab bar; two tries did not bring up the keyboard (host load above
  700), so the keyboard gap in landscape is UNVERIFIED, cause unknown.
- Seen on an iPad (A16 Simulator, iPadOS 26.5, portrait, commit 9950f66, same builds, 2026-12-25), both wrappers: sides
  23 pt, **13 pt above the tab bar** (20 to 21 pt on the iPhone; the 21 pt glass inset was measured on iPhones), 8 to 9 pt
  above the docked keyboard. Large text: sides 23.5 pt, 18 pt above the tab bar (React Native), 12 pt above the keyboard,
  the field's text grows and is not cut.
- Seen on iOS 17.5 (iPhone 15 Simulator, commit 9950f66, same builds, 2026-12-25), both wrappers: sides 21 pt, 21 pt above
  the tab bar's frame, 8 pt above the keyboard. Flutter in landscape there: sides 21 pt from the safe area, 8 pt above the
  keyboard. **The tab bar of both examples is invisible on iOS 17.5, on every page**: its 83 pt frame is there, nothing is
  drawn in it and rows show through. In the flat style the React Native example crashes there
  (`setSelectedViewController:`), and again at each launch, because the style is saved. Cause, in CYLTabBarController at
  b10d4702 (not this repository): `CYLTabBarHostView.swift:669` puts a Swift `@convention(block)` closure into the
  configuration, `cylIsBlock` (`CYLTabBarController+CYLConfiguration.swift:1255-1258`) is false for it on 17.5 and lines
  1282-1285 drop the page resolver, so every tab is skipped and line 676 of the host view returns before the bar is added.
  Proposed fix (tried in a build copy, not here): `unsafeBitCast(resolver, to: AnyObject.self)` at line 669, the same for
  `action` at line 672, and at `CYLTabBarController+CYLSetUp.swift:111` read the action as a block, as `cylPageProvider`
  does, instead of `as?`. With it the bar shows in both styles, tabs switch and flat does not crash. TODO: the plus button
  highlights but its page does not open on 17.5, cause not found.
- 2026-12-25, both wrappers with newer CYLTabBarController (pull request 898), build copies only, our pins unchanged. The
  two lines named above are at `CYLTabBarHostView.swift:669` and `:673` in `1.101.1` too, the tag the React Native example
  builds on macOS (`b10d4702` is Flutter's pin). `b7791ed7`, unchanged, iOS 17.5: the tab bar is still missing, and FlatDesign
  still crashes at launch. `d591ae28`
  stores both blocks as block objects (the two casts) and both examples build with it unchanged. On iPhone 15 iOS 17.5,
  React Native and Flutter, the bar shows in liquid glass and FlatDesign, liquid glass tabs switch, and a tap on the plus
  button highlights its title but opens no page. On iOS 26.5 (React Native) the plus page opens in liquid glass, and the
  title under the plus button is whole in FlatDesign. ![React Native tab bar on iOS 17.5, before and after](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/tabbar-ios175-rn-pr898-20261225.png)
  The picture shows the React Native example only: iOS Simulator, iPhone 15, iOS 17.5; Xcode 27.2, host macOS 27.4; commit 100404d with
  CYLTabBarController b7791ed7 and d591ae28; 2026-12-25 NZDT.
  In liquid glass on 17.5 the plus button covers the top of its title.
- TODO, FlatDesign, not only iOS 17.5: a tap on a tab or the plus button moves the highlight but the page stays. Also with
  the pinned `1.101.1`, so not from pull request 898; not compared with its master or the native example. Seen on iOS 17.5
  (both wrappers, `d591ae28`) and iOS 26.5 (React Native with the pinned `1.101.1`, style saved at launch or switched while
  running). This replaces "tabs switch" above for FlatDesign. Cause and repository not located. As with the plus page on
  17.5, the native highlight moves while the example's page stays, in both wrappers (an observation, not a cause).
- For the change of the pin: the Flutter plugin takes the native library from the `CYLTabBarController-Swift` mirror
  (`from: "1.100.4"`), so a Dart path override alone does not change it, and the example's `ios/CYLTabBarTraits` package
  turns on the Rive and SVGA traits on that same URL. The `d591ae28` Flutter build pointed both manifests at a local
  checkout; `CollectionViewClassifyMenu-Swift` and `CYLTableViewPlaceHolder-Swift` also name the mirror, so SwiftPM warns
  of a conflicting package identity.
- 2026-12-25, a failed page load on the address page ends at the bottom safe area in all three examples (Flutter, React
  Native, native iOS `CYLSearchAddressDemoViewController.swift`, `safeAreaLayoutGuide.bottomAnchor`): no change.

- 2026-12-25, the two faults above found and tried with a patched `CYLTabBarHostView.swift` in a build copy of
  CYLTabBarController `bdcb4527` (nothing committed there, pins unchanged). This answers "cause not located": FlatDesign
  reports a tap before it selects the page, so the host sent the previous tab (seen with the pinned `1.101.1` on iOS 26.5:
  each tap showed the page of the tap before); before iOS 26 `cylIsTabButton` is also false for a FlatDesign tab button, so
  no tab tap was reported at all on 17.5; and a plus button that selects its page in code gets no
  `didSelectViewController:`, so -1 never arrived. With the patch, React Native and Flutter on iPhone 15 iOS 17.5 and on
  iOS 26.5, liquid glass and FlatDesign, send one event with the tapped index for each tab tap, -1 for each plus tap, and no
  event for a tab made to need login (test hook in the build copy). One exception, open: in the Flutter example on iOS 26.5
  in liquid glass a tap on the plus button gives no highlight, no page and no log line from `didSelectControl:` or from the
  plus page branch of `didSelectViewController:` (also at the centre of its accessibility frame), while FlatDesign, iOS 17.5
  and React Native work; not compared with an unpatched build. Not checked: VoiceOver, a plus button
  that does not report taps, disabled tabs, iPad, a real device, the library's tests. ![Tap results on iOS 17.5 with the patched host view](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/tabbar-ios175-step2-20261225.png)
  React Native and Flutter examples, iOS Simulator, iPhone 15, iOS 17.5; Xcode 27.2, host macOS 27.4; commit ef6feb4 with
  CYLTabBarController bdcb4527 plus the patch; 2026-12-25 NZDT.

## Verified in liquid glass (2026-12-23, simulators)

- 2026-12-24, `6cbf4fe`, iPhone 17 iOS 26.5, a clean export: the whole unit test target, 300 tests, 1 skipped, 0 failures.
- 2026-12-24, `7b07d40` with the iPad skip of the rotation test removed (`6cbf4fe` differs in frames of one rule test and
  in documents), `CYLSearchBottomBarTests`, 38 tests, 0 failures: iPhone 17 iOS 26.5, iPhone 17 iOS 27.2, iPhone 17 Pro
  Max iOS 27.2 (440 pt); iPad Pro 11-inch iPadOS 26.5, 38 tests, 1 skipped (tabs at the top), 0 failures. Not run on
  iOS 17.5 since the guide fallback.
- 2026-12-24, `d002bfa`, a clean export, one build-for-testing, tests only changed since `71ab7fe` on iOS: the whole unit
  suite on iPhone 17 iOS 27.2, 299 tests, 1 skipped, 0 failures; `CYLSearchBottomBarTests` on iPhone 15 iOS 17.5, 37 tests,
  0 failures. With the window guard taken out locally, `testAnOuterTabBarNeverShrinksTheFadeAboveTheBar` fails on 17.5 in
  its "tab bar gone" step (769, not 720).
- 2026-12-24, `71ab7fe`, a clean export, one build-for-testing, one run after the other: the whole unit suite on iPhone 17
  iOS 27.2 and on iPhone 15 iOS 17.5, 299 tests, 1 skipped, 0 failures each; `CYLSearchBottomBarTests` on iPad Pro 11-inch
  iPadOS 26.5, 37 tests, 2 skipped (tabs at the top; rotation, see the known limit below), 0 failures;
  `scripts/ci-build-core.sh` exit 0. The app launch on the iPad simulator hung twice before that run.
- 2026-12-24, iPhone 15 iOS 17.5, the build of `fdcb35e`: the whole unit suite, 295 tests, 1 skipped, 0 failures. The
  focus of a pushed page's bar is checked by the unit test `testFirstLevelPageInstallsAPushingBar` only, not by hand in the running example.
- 2026-12-24, `fdcb35e`, one build-for-testing: iPhone 17 iOS 27.2, the whole unit suite, 295 tests, 1 skipped, 0
  failures; iPhone 15 iOS 17.5, `CYLSearchBottomBarTests` 33 and `testFirstLevelPageInstallsAPushingBar` and `testPlusButtonIsRaisedAboveTheTabBar` of
  `CYLSearchExampleSearchBarTests`, 0 failures;
  iPad Pro 11-inch iPadOS 26.5, 33 tests, 1 skipped (tabs at the top), 0 failures. The app launch on the iPad simulator hung
  in some attempts (`SimDevice launchApplicationWithID` never returned) and passed on a new device.
- 2026-12-24, `33504ae`: only a docked keyboard counts for the bar, so an iPad's floating keyboard does not lift it (tested
  with its notification frame, not a real floating keyboard); a bar that arrives after the keyboard came up rests over it on
  iOS 17.5; under a hidden inner tab bar the fade reaches a visible outer one.
- 2026-12-24, `d8cd056`: `CYLSearchBottomBarTests` on iPhone 15 iOS 17.5, 27 tests, 0 failures; on iPhone 17 iOS 27.2 in the
  full run of 289, 0 failures; iPad not rerun then.
- 2026-12-24, `a45282f`, iOS 27.2: after popping a page whose keyboard was up, the bar below kept the 8 pt keyboard gap, because
  the guide still showed that keyboard. The bar now takes what UIKit's keyboard notifications last said, and decides from
  the guide only before the first one; since `33504ae` it also checks the guide after a report that the keyboard is up, to
  repair a stale one (`testPoppingAPageWithTheKeyboardUpLeavesTheBarAtRest`, passed on 17.5 and 27.2).
- 2026-12-24, `99df7de`, keyboard tests, now skipped by UIKit's own keyboard notification: on iOS 17.5 (iPhone 15) a keyboard was up
  and the view's `keyboardLayoutGuide`, first read then, still said it was down, so a bar installed at that moment rested
  16 pt above the home indicator, under the keyboard. The bar now calls `reloadInputViews()` on the focused text field when
  the guide reports no keyboard, and reaches its place on the next turn of the run loop. The 3 keyboard tests pass on iOS
  17.5; the 2 install tests fail without that call. The call also happens when a field has the focus and no keyboard covers
  the page (a hardware keyboard; a floating iPad keyboard UIKit has not reported yet), and never while the field composes
  marked text.
- 2026-12-24, `df2e71e`, `CYLSearchBottomBarTests` (24 tests): iPhone 17 iOS 27.2, 24 passed (at `79992fa`, comments only
  since); iPad Pro 11-inch iPadOS 26.5, 24 passed; iPhone 15 iOS 17.5 (flat), 22 passed, the 2 keyboard install tests
  skipped. The skip reason recorded then (no software keyboard) was wrong: see the entry above. A real tap on the strip under the field of a `UITableViewController` selected no row.
- `8d29646`, fresh export, iPhone 17 iOS 27.2: 24 passed in liquid glass and 24 passed with the example's flat style.
- At `a234b34` (#101, fourth review fixes): `CYLSearchBottomBarTests`, 22 of 22 on iPhone 17, iOS 26.5, once in liquid glass
  and once in the flat style.
- `CYLSearchBottomBarTests`, 16 of 16 on iOS 17.5 (iPhone 15, flat), 26.5 and 27.2 (iPhone 17, glass), with the fade,
  inset, tap strip, keyboard and VoiceOver label fixes. The push with `hidesBottomBarWhenPushed` is animated; a
  `UITableViewController` host takes its own taps.
- At `0bd2eba`, 12 of 12 on iOS 26.5, on iPhone 17 (402 pt wide) and iPhone 17 Pro Max (440 pt).
- A pushed page with `hidesBottomBarWhenPushed`: the bar takes the flat room, 16 pt above the home indicator, 12 pt sides.
- Real interface rotation to landscape and back on both, with a temporary test and landscape entry in `Info.plist`: the bar
  keeps the safe area width and stays 21 pt above the tab bar.
- The glass test uses the example's real `CYLTabBarController`: a hit test across the bar (the raised button answers where it overlaps), the margins, the last row
  and the list running under the glass.
- Light and dark and keyboard up (`0dd7821`).
- Minimize on scroll (`43102a4`, `.onScrollDown` switched on only for the check): the tab bar shrinks, the plus button and
  the safe area stay, so the bar stays where it was.
- The position is the only guarantee of order: the tab bar's container is above the page, so the bar stays above the tab bar itself.

- Component off and on: `scripts/ci-build-core.sh` (SwiftPM, in CI) builds a core-only consumer without CYLTabBarController,
  checks `bottomSearchBar` does not compile there, then builds the component consumer without Lottie. CocoaPods 1.17.0, local
  only, static frameworks: a plain pod and `/BottomBar` both build; no `CYLTabBarController` in the plain `Podfile.lock`, no
  `lottie-ios` with `/BottomBar`.

`tabBar.isHidden` set alone on a page already shown (iOS 17.5 and 27.2): the safe area stays; the bar follows the change
by itself and takes the flat room (16 pt gap, 12 pt sides), and the fade reaches the bottom of the page. A visible outer tab
bar, a toolbar or additional insets still count as a cover. A toolbar shown over that room moves no safe area, so the host
calls `setNeedsLayout()` on the bar, and after hiding or showing an outer tab bar. An app with a bar of its own in that room returns its height from
`bottomBarCoveredHeight`.

A list that is itself the host (`UITableViewController`, `UICollectionViewController`): the bar stays on screen, 44 pt
high, at every offset, keyboard up or down (iOS 17.5 and 27.2 simulators). An earlier note here said its height became 0.
That was made by a temporary test probe which read `keyboardLayoutGuide` of the bar's own field view: that read adds
UIKit constraints inside the bar. Do not read `keyboardLayoutGuide` of the bar or of its subviews.

Known limit (2026-12-24, iPad Pro 11-inch M4, iPadOS 26.5): after a rotation asked for in code (`requestGeometryUpdate`)
with the keyboard up, `view.keyboardLayoutGuide` stays turned by 90 degrees (in landscape `(0, -376, 428, 1210)` in a
1210 x 834 window), and a plain view pinned to it, with no code of this library, is off its place. A bar that only
follows the guide is off too: since the fallback described below it stands on the reported keyboard frame. Whether a
host meets this outside the test's rotation is open: not tried by a real rotation (2026-12-24: `devicectl device
orientation` timed out waiting for CoreDeviceService, Device Hub listed no device, `axe rotate` does not drive this
simulator). On iPhone 17 (iOS 27.2) and iPhone 15 (iOS 17.5) the bar stays 8 pt above the keyboard
(`testRotatingWithTheKeyboardUpKeepsTheBarOverIt`).

The same shape on iPhone 17, iOS 26.5, Xcode 26.6, in [the CI job on `master`
`f07e8ae`](https://github.com/ChenYilong/CYLSearchViewController/actions/runs/51446138765/job/158976393979): the bar's
bottom edge was -480 in landscape (expected 186) and 464 back in portrait (expected 531), which puts the guide's top at
-472 and 472. The window had turned and the reported keyboard frame was right. The guide is not only late: [a second CI
job](https://github.com/ChenYilong/CYLSearchViewController/actions/runs/51448541732), at `7ce0e15`, whose test waits for
the window to turn and 1.5 s more, failed with the same -480 and 464 (the other 298 tests: 1 skipped, 0 failures). While
a docked keyboard is reported and the guide has the turned shape (as high as the window is wide, and not as wide as the
host view), the bar stands on the reported keyboard frame (`CYLSearchBottomBar.isTurned`). With that,
`testRotatingWithTheKeyboardUpKeepsTheBarOverIt` passes (at `7b07d40` with the iPad skip then removed): iPhone 17 and
iPad Pro 11-inch on iOS 26.5, iPhone 17 and iPhone 17 Pro Max on iOS 27.2. On 26.5 the iPhone printed the guide `(0,
-472, 204, 874)` in landscape and `(539, 472, 335, 402)` back in portrait, and a plain view stayed on it; with the
keyboard dismissed while turned the guide was right again. On iOS 27.2 the guide was not turned. UNVERIFIED for a
rotation by hand.

A bar installed while the guide is already turned reloads the focused field's input views, so that UIKit reports the
frame (2026-12-24, iPhone 17 iOS 26.5, `testInstallingOnATurnedGuideRestsOverTheKeyboard`: bar bottom 186, expected 186;
with that condition removed it was at -480). Focusing another field while turned also put the guide right.

A host that ends above the window's bottom (`edgesForExtendedLayout = []` over an opaque tab bar, iPhone 17 iOS 26.5,
2026-12-24): in landscape the host was `(0, 54, 874, 284)` in an 874 x 402 window, the guide turned `(0, -526, 204, 874)`,
so its height is the window's width, not less the 64 pt below the host. `isTurned` counts it and the bar was on the keyboard
(bottom 186, keyboard top 194). For a form sheet see below. While the guide is turned the bar does not follow an
interactive drag of the keyboard, UNVERIFIED in a run.

2026-12-25, iPhone 17 simulator, iOS 26.5, a temporary build of the example with landscape allowed: with the keyboard up,
a turn to landscape and back asked for in code left the guide with its normal shape both times (landscape `(0, 198, 874,
204)`, portrait `(0, 539, 402, 335)`), and a 6 s drag down the list took the keyboard and the bar down together to rest.
So the turned case did not come up, and what the bar does during a drag while turned is still unverified.

The device itself turned (2026-12-25, `XCUIDevice.shared.orientation` from a temporary UI test, iPad Pro 11-inch (M4)
iPadOS 26.5 and iPhone 17 iOS 26.5, `dc5cc76`): the known limit above did not happen. The guide kept its normal shape in
landscape and back in portrait, the bar and a plain view pinned to the guide agreed, and a slow drag of the list took the
keyboard down and left the bar at rest, in landscape and in portrait. The limit is seen only after a rotation asked for
in code.

![iPad bottom search bar, the device turned](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-ipad-bottom-bar-device-rotation-2026-12-25.png) iPad Pro 11-inch (M4) simulator, iPadOS 26.5, Xcode 27.2, host macOS 27.4; commit dc5cc76 with a temporary readout, 2026-12-25 NZDT.

Swipe back with the keyboard up on iOS 17.5 (2026-12-25, iPhone 15 simulator, `dc5cc76`, XCUITest
`press(forDuration:thenDragTo:)` from x = 1; without a keyboard the same swipe pops the page):

- "Bottom search bar": a cancelled swipe leaves the keyboard up and the bar 8 pt above it (bar 464 to 508, guide top 516,
  as before the swipe); a finished one leaves no keyboard on the page below.
- The page behind the Discover search bar: a cancelled swipe leaves the field in its place and the keyboard, dismissed by
  the drag, down; a finished one leaves no keyboard.

![iOS 17.5 swipe back with the keyboard up](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios17-swipe-back-keyboard-2026-12-25.png) iPhone 15 simulator, iOS 17.5, Xcode 27.2, host macOS 27.4; commit dc5cc76 with a temporary readout, 2026-12-25 NZDT.

The editing bar pinned with `pinToKeyboard(in:)` met the same fault (iPhone 17 iOS 26.5: y -520 to -472 in landscape,
keyboard top 194). It now stands on the reported keyboard frame while the guide is turned. 2026-12-24,
`testRotatingKeepsTheBarPinnedToTheKeyboardOverIt` on iPhone 17 iOS 26.5 and 27.2, iPhone 15 iOS 17.5 and iPad Pro
11-inch (M4) iPadOS 26.5: its bottom was the keyboard's top in landscape and back in portrait, and the safe area's bottom
with the keyboard down, turned or not. Its pin keeps the host weakly (`testAPageWithAPinnedBarIsFreed`, which failed with
a strong reference). The example's contact tag editor still reads the guide itself for its placeholder's frame.

A bar in a form sheet on an iPad (fixed 2026-12-24): back in portrait with the keyboard up, the sheet ends above the
keyboard while the guide is still turned (`dockedOverlap` 0), and the bar was left on that guide: bottom at 360. A turned
guide is now ignored whether or not the keyboard reaches the host; the bar rests 16 pt above the sheet's own bottom (739 on
iPad Pro 11-inch iPadOS 26.5), and the pinned editing bar stands on the sheet's safe area (755). The sheet also moves after
the keyboard's report, so the overlap is read once more at `keyboardDidChangeFrame` (before that the bar stood 8 pt, not
16, above the sheet's bottom). Tests: `testRotatingKeepsTheBarOfAFormSheetOverTheKeyboard` and
`testRotatingKeepsThePinnedBarOfAFormSheetOverTheKeyboard`, iPad as above and iPhone 17 iOS 26.5.

Interactive keyboard dismissal in liquid glass (2026-12-25, iPhone 17 simulator iOS 26.5, the example at `a10317b`,
Examples, "Bottom search bar", a 5 s `axe swipe` down the list, screen recorded): the bar followed the keyboard down, no
list row showed between them, and it ended at rest 21 pt above the tab bar. A swipe released partway into the keyboard
dismissed it too, so a drag halfway and back up is still unverified.

Largest accessibility text size (same build and simulator): at rest the placeholder is cut ("Filter resu..."), the round
button's icon fills the button and the last row clears the bar; with the keyboard up the placeholder is whole. The last
row with the keyboard up was not checked.

Fixed (2026-12-25): the round button stays a circle as high as the field at every text size, and its symbol stops growing
at `extraExtraExtraLarge`, while it still fits (the large content viewer shows the title). Before, the button was 84 x 44 pt
with the symbol outside it. `testTheRoundButtonStaysRoundAtTheLargestTextSize` failed without the fix (2 failures) and
passes with it (44 x 44, symbol 27 x 22 pt at large and at the largest size). On an iPhone 17 simulator, iOS 26.5, at the
largest size: the placeholder is whole at rest, and with the keyboard up and the list scrolled to its end the last row
stands above the bar. Whole test target there: 309 tests, 1 skipped, 0 failures.
The change is for the bottom style only; `testTheDefaultBarKeepsItsButtonAndFieldFrames` holds the button and field frames
of the bar in the navigation bar to what they were before. That bar has the same overflow at the largest size (button
84 x 44 pt, symbol 84 x 68 pt); it is not changed.

![iOS bottom search bar at the largest text size](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-bottom-bar-largest-text-2026-12-25.png) iPhone simulator (iPhone 17), iOS 26.5, Xcode 27.2, host macOS 27.4; commit 91d230b (built from the same changes on 045abe4), 2026-12-25 NZDT.

UNVERIFIED in liquid glass: a physical device.

Interactive swipe back with the keyboard up (2026-12-24, `aa46f0e`, iPhone 17 iOS 27.2, `axe swipe` from the left edge,
screenshots during and after the gesture):

- A pushed page whose navigation bar has `focusesOnAppear` (Discover): a finished swipe pops and no keyboard comes up on
  the page below; a cancelled one leaves the bar in its place, and the keyboard, dismissed by the drag, stays down.
- The bottom bar page: a finished swipe pops and no keyboard is left; a cancelled one brings the page back with the
  keyboard up and the bar over it.

Open: the same on iOS 17.5. There `axe` delivers a swipe from the edge as a plain touch (a row is highlighted), so no
swipe back was driven (`axe swipe` and `axe gesture swipe-from-left-edge`). Closed on 2026-12-25 with XCUITest, see "Swipe back with the keyboard up on iOS 17.5".

A pushed page's search bar takes the focus on iOS 17.5 (2026-12-25, iPhone 15 simulator, the example built at
`a10317b`, driven with `axe`): on the Discover tab one tap on the search bar opened the page with the keyboard up, and a
letter typed without a second tap went into the field.

## Verified (2026-12-23, simulators)

- `CYLSearchBottomBarTests` on iPadOS 26.5 (iPad Pro 11-inch): 12 of 12 at `0bd2eba`.
- Real interface rotation to landscape and back on iOS 17.5 (iPhone 15), iOS 26.5 (iPhone 17) and iPadOS 26.5, with a temporary test and a temporary landscape entry in
  `Info.plist` (the example itself is portrait only): the bar keeps the safe area width and the 16 pt gap.
- Interactive dismissal on iOS 17.5 with a slow real-pointer drag: the bar follows the keyboard mid-drag and ends at rest. One
  recorded frame shows a list row between the bar and the lagging keyboard.
- Accessibility tree on iOS 17.5 and iPad: at rest the round button ("Reverse order" in the example) then the field; while
  searching the field then "Cancel", and the hidden round button is not exposed.
- Raised plus button: see above.

## TODO: iOS not verified

- iOS 15, 16 and 18 (no iOS 18 runtime installed; iOS 15.0 does not run on this host), a second width since the fade
  fixes, iPad floating and split keyboards, a physical device.
- VoiceOver on a device.

## Check the wrappers on iOS

`bash scripts/ci-ios-wrappers.sh <simulator udid>` builds the React Native example and runs the Flutter example's
`RunnerTests` against this checkout, with the BottomSearchBar component linked. `scripts/local-ci.sh` runs it on macOS; no
GitHub workflow does. The React Native package has no native iOS test: its bottom bar stays a check by hand.
