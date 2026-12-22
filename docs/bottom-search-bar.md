# BottomSearchBar style of `CYLSearchBarView` (iOS)

A search bar that floats at the bottom of a page, above the tab bar, and rides on the keyboard. The default style (in the
navigation bar) is unchanged. The design follows Orca's
[`BottomSearchBar.tsx`](https://github.com/stablyai/orca/blob/main/mobile/src/components/nav-bar/BottomSearchBar.tsx) (MIT),
written anew in UIKit; no code is copied.

## Screenshots

- ![BottomSearchBar, keyboard down and up](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-ios-20261222.png) iOS Simulator, iPhone 17, iOS 26.5, Xcode 27.2, host macOS 27.4; commit 484e553, 2026-12-22.
- ![Design reference, keyboard down and up](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-reference-20261222.png) The owner's reference screenshots of Orca mobile (device and OS not recorded); compared with commit 484e553, 2026-12-22.
- ![BottomSearchBar on iOS 17.5 and iPad](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-devices-20261223.png) iOS Simulator: iPhone 15 (iOS 17.5), iPad Pro 11-inch M4 (iPadOS 26.5), Xcode 27.2, host macOS 27.4; commit a845e8c (library and example), 2026-12-23 NZDT.
- ![BottomSearchBar in liquid glass and flat](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-glass-20261223.png) iOS Simulator: iPhone 17 (iOS 26.5), iPad Pro 11-inch M4 (iPadOS 26.5), Xcode 27.2, host macOS 27.4; commit 072efd1, 2026-12-23 NZDT.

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
| Fade | 36 pt above the bar into `bottomFadeColor` (`systemBackground` by default; set the page's color, or nil for none) |
| List | `scrollView` gets a bottom content inset, so the last row scrolls clear of the bar |

- Interactive dismissal: give the list `keyboardDismissMode = .interactive` and set `dismissesKeyboardOnOutsideTouch = false`,
  else the start of a drag hides the keyboard at once.
- **Raised plus button, flat style only (open, owner to decide)**: the example's plus button (64 x 84 pt) takes taps over
  the bottom of the field in the flat style (iOS 17.5, taps at y = 743, 748 and 752; field 709 to 753). In liquid glass the
  bar now rests clear of it (below).

## Room for the tab bar: `CYLSearchBottomBarGeometry`

The core imports no tab bar. A view controller, or its tab bar controller, that conforms tells the bar its room at every
layout; without it the bar keeps 16 / 12 and the safe area.

```swift
extension MyTabBarController: CYLSearchBottomBarGeometry {
    func bottomBarRestingGap(in view: UIView) -> CGFloat { 21 }     // above whatever covers the bottom
    func bottomBarSideInset(in view: UIView) -> CGFloat { 21 }      // from the safe area's sides
    func bottomBarCoveredHeight(in view: UIView) -> CGFloat { 0 }   // from the view's bottom, when the safe area is not enough
}
```

The example's conformance for `CYLTabBarController` is in `CYLSearchBottomBarDemoViewController.swift`:

| | Flat (and below iOS 26) | Liquid glass |
|:---|:---|:---|
| Side margin | 12 pt | 21 pt, as the glass platter |
| Gap | 16 pt above the safe area | 21 pt above the platter, and never lower than the raised button's frame |
| Result on iPhone 17, iOS 26.5 | bar bottom 16 pt above the tab bar | platter top y = 791, button frame top y = 760: bar bottom y = 760, so 31 pt above the platter |

Content still runs under the glass; `scrollView` is inset so the last row scrolls clear of the bar. A CocoaPods or SwiftPM
trait was not used: the tab bar package has no trait that removes the tab bar, and CocoaPods has no traits.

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

## Verified in liquid glass (2026-12-23, simulators)

- `CYLSearchBottomBarTests`, 11 of 11 on iOS 26.5 (iPhone 17) and iPadOS 26.5; on iOS 17.5, 10 and the glass test skipped.
- The glass test uses the example's real `CYLTabBarController`: a hit test across the whole bar, the margins, the last row
  and the list running under the glass.
- Light and dark, keyboard up, and minimize on scroll (`cyl_tabBarMinimizeBehavior = .onScrollDown`, switched on only for
  the check): the tab bar shrinks, the plus button and the safe area stay, so the bar stays where it was.
- The position is the only guarantee of order: the tab bar's container is above the page, so the bar must not overlap it.

UNVERIFIED in liquid glass: a tab bar hidden or a page pushed with `hidesBottomBarWhenPushed`, rotation, interactive
keyboard dismissal, a second iPhone width, a physical device.

## Verified (2026-12-23, simulators)

- `CYLSearchBottomBarTests`, 9 of 9 on iOS 17.5 (iPhone 15), iOS 26.5 (iPhone 17) and iPadOS 26.5 (iPad Pro 11-inch).
- Real interface rotation to landscape and back on the same three, with a temporary test and a temporary landscape entry in
  `Info.plist` (the example itself is portrait only): the bar keeps the safe area width and the 16 pt gap.
- Interactive dismissal on iOS 17.5 with a slow real-pointer drag: the bar follows the keyboard mid-drag and ends at rest. One
  recorded frame shows a list row between the bar and the lagging keyboard.
- Accessibility tree on iOS 17.5 and iPad: at rest the round button ("Reverse order" in the example) then the field; while
  searching the field then "Cancel", and the hidden round button is not exposed.
- Raised plus button, flat style: see above; its visible circle is below the bar, its tap area is not.

## TODO: iOS not verified

- iOS 15, 16 and 18, iPad floating and split keyboards, a physical device.
- VoiceOver on a device.
