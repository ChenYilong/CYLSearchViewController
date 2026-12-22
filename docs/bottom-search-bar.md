# BottomSearchBar style of `CYLSearchBarView` (iOS)

A search bar that floats at the bottom of a page, above the tab bar, and rides on the keyboard. The default style (in the
navigation bar) is unchanged. The design follows Orca's
[`BottomSearchBar.tsx`](https://github.com/stablyai/orca/blob/main/mobile/src/components/nav-bar/BottomSearchBar.tsx) (MIT),
written anew in UIKit; no code is copied.

## Screenshots

- ![BottomSearchBar, keyboard down and up](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-ios-20261222.png) iOS Simulator, iPhone 17, iOS 26.5, Xcode 27.2, host macOS 27.4; commit 484e553, 2026-12-22.
- ![Design reference, keyboard down and up](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-reference-20261222.png) The owner's reference screenshots of Orca mobile (device and OS not recorded); compared with commit 484e553, 2026-12-22.
- ![BottomSearchBar on iOS 17.5 and iPad](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-devices-20261223.png) iOS Simulator: iPhone 15 (iOS 17.5), iPad Pro 11-inch M4 (iPadOS 26.5), Xcode 27.2, host macOS 27.4; commit a845e8c (library and example), 2026-12-23 NZDT.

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
- **Known defect, raised plus button**: the example's plus button (64 x 84 pt, raised) takes taps over the bottom of the
  field. On iOS 17.5, iPhone 15, taps at y = 743, 748 and 752 (field 709 to 753, x = 196) switch to the plus page instead of
  focusing the field. On iPad the two frames overlap by 15 pt (not tapped). The bar cannot override the tab bar's hit
  testing. Candidate fix, owner to decide: a shorter plus button touch area in the example's configuration.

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

## Verified (2026-12-23, simulators)

- `CYLSearchBottomBarTests`, 9 of 9 on iOS 17.5 (iPhone 15), iOS 26.5 (iPhone 17) and iPadOS 26.5 (iPad Pro 11-inch).
- Real interface rotation to landscape and back on the same three, with a temporary test and a temporary landscape entry in
  `Info.plist` (the example itself is portrait only): the bar keeps the safe area width and the 16 pt gap.
- Interactive dismissal on iOS 17.5 with a slow real-pointer drag: the bar follows the keyboard mid-drag and ends at rest. One
  recorded frame shows a list row between the bar and the lagging keyboard.
- Accessibility tree on iOS 17.5 and iPad: at rest the round button ("Reverse order" in the example) then the field; while
  searching the field then "Cancel", and the hidden round button is not exposed.
- Raised plus button: see the known defect above; its visible circle is below the bar, its tap area is not.

## TODO: iOS not verified

- iOS 15, 16 and 18, iPad floating and split keyboards, a physical device.
- VoiceOver on a device.
