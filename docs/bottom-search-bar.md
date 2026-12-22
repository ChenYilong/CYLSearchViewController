# BottomSearchBar style of `CYLSearchBarView` (iOS)

A search bar that floats at the bottom of a page, above the tab bar, and rides on the keyboard. The default style (in the
navigation bar) is unchanged. The design follows Orca's
[`BottomSearchBar.tsx`](https://github.com/stablyai/orca/blob/main/mobile/src/components/nav-bar/BottomSearchBar.tsx) (MIT),
written anew in UIKit; no code is copied.

## Screenshots

- ![BottomSearchBar, keyboard down and up](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-ios-20261222.png) iOS Simulator, iPhone 17, iOS 26.5, Xcode 27.2, host macOS 27.4; commit 484e553, 2026-12-22.
- ![Design reference, keyboard down and up](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-reference-20261222.png) The owner's reference screenshots of Orca mobile (device and OS not recorded); compared with commit 484e553, 2026-12-22.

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
| Field and round buttons | 44 pt high, 12 pt side margins, 8 pt between them |
| Gap at rest | 16 pt above the bottom safe area (the tab bar, or the home indicator when the tab bar is hidden) |
| Gap over the keyboard | 8 pt |
| Searching (focus or a query) | the round button gives way to a round close button after the field; the field's own clear button is off |
| Fade | 36 pt above the bar into `bottomFadeColor` (`systemBackground` by default; set the page's color, or nil for none) |
| List | `scrollView` gets a bottom content inset, so the last row scrolls clear of the bar |

- Interactive dismissal: give the list `keyboardDismissMode = .interactive` and set `dismissesKeyboardOnOutsideTouch = false`,
  else the start of a drag hides the keyboard at once.
- CYLTabBarController needs no change. With the example's raised plus button the screenshot shows a small gap below the
  bar (about 6 pt, judged by eye on iPhone 17, iOS 26; not measured by a test). A taller plus button would overlap it.

## Rules this style departs from (owner to confirm)

The owner asked for a floating bar that looks like the reference. That request implies these departures; the owner has not
named the rules themselves.

- "A search bar never covers any view": the bar floats over its list, which it insets.
- "Every `CYLSearchBarView` keeps the default search button" (core.md, "One search field"; example-demos.md, rule 9): the
  reference has none, so this style turns it off. The keyboard's Search key submits.
- "One look, the navigation field preset": this is a second look.
- example-demos.md, rule 13 (gradient behind the tab bar): the demo page is plain, so the fade into the page color shows.

## TODO: other platforms

None of them has this style yet. Each needs, in its core:

| Platform | Needs |
|:---|:---|
| Android | the factory and install call on `CYLSearchBarView`; placement above the tab bar; `WindowInsetsAnimation` to ride the keyboard; list bottom padding; round buttons; fade |
| HarmonyOS | the same, with `keyboardAvoidMode` or the keyboard height event and ArkUI V2 |
| Flutter, React Native | the style passed through the bridge; keyboard insets of the host framework |
| WeChat mini program | a `cyl-search-bar` mode, `wx.onKeyboardHeightChange`, safe area padding |

## TODO: iOS not verified

- iOS 15 to 18 (flat tab bar), iPad (docked, floating and split keyboards), a device, and a real rotation: the test only
  resizes the window.
- VoiceOver order of the bar and the list.
