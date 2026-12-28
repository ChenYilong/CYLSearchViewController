---
name: cyl-search-integration
description: Use when an iOS app (Swift, UIKit, iOS 15+) should integrate CYLSearchViewController (search bar, search page, suggestions, results, pull-to-refresh) together with CYLTabBarController (tab bar with a raised plus button), CollectionViewClassifyMenu (tag lists) and CYLTableViewPlaceHolder (empty-state placeholders) through Swift Package Manager.
---

# Integrating CYLSearchViewController and its sibling libraries (third-party guide)

Status: written on Linux on 2026-12-12 from the repository files and `git ls-remote`.
**Nothing here was built or run on a simulator.** Checked on Linux with Swift 6.1.3: the section 2 snippet and a `CYLTabBarController-Swift` 1.101.2 consumer with `traits: ["Lottie","Rive","SVGA"]` both pass `swift package resolve`. That proves only that the URLs and versions resolve: a negative control with a bogus product name and a bogus trait name also exited 0, so resolve does not check those names. The `CYLPlaceholderView`, `CYLTagListStore`, `CYLTagListCacheItem`, `CYLPlaceholderHUD` and `CYLTagButton` names come from the example's and the core's own use; UIKit code was not compiled. Steps marked UNVERIFIED must be checked by the integrator.
The working reference is the example app in this repository (`CYLSearchExample/`).
Checked against commit e2b43c20 (2026-12-16): `Package.swift`, `CYLSearchViewController.podspec`, `Sources/CYLSearchBar`, `CHANGELOG.md` and the newest mirror tags (`git ls-remote --tags`); still nothing built or run.

## 0. Install this skill

Copy this folder (`docs/skills/cyl-search-integration`) into your app project:

- Claude Code: `<your app>/.claude/skills/cyl-search-integration/`
- Other agents that read `.agents/skills`: `<your app>/.agents/skills/cyl-search-integration/`

Then ask the agent, for example: "Use the cyl-search-integration skill to add a search page and a tab bar."

Example request: "Use the cyl-search-integration skill to add a search page and a tab bar to my app."

## 1. What each library gives

| Library (SwiftPM mirror) | Product to link | Use it for |
|:---|:---|:---|
| `CYLSearchViewController-Swift` | `CYLSearchViewController` | `CYLSearchView` (search page), `CYLSearchBarView`, `CYLSearchBarItem`, suggestions, results, pull-to-refresh |
| `CYLSearchViewController-Swift` | `CYLBottomSearchBar` (optional) | the BottomSearchBar style at the bottom of a page; brings CYLTabBarController; `import` it and `CYLSearchViewController` |
| `CYLTabBarController-Swift` | `CYLTabBarController` | tab bar from a JSON file, raised plus button, animated tab icons |
| `CollectionViewClassifyMenu-Swift` | `CollectionViewClassifyMenu` | `CYLTagListView`: grouped tag lists with a fold control |
| `CYLTableViewPlaceHolder-Swift` | `CYLTableViewPlaceHolder` | `CYLPlaceholderView`, `CYLPlaceholderStackView`, empty-state scenarios |

`CYLSearchViewController` already depends on ClassifyMenu, PlaceHolder, `CYLAnimatedItem`, `CYLBadge` and
`CYLDeallocBlockExecutor`, so a search-only app adds one package (but see the size above). Add the others only when you use them directly.
The mirrors' own source is small (only `Package.swift`, the iOS sources, `LICENSE` and `README`), but their dependencies are not: on Swift 6.1.3 a cold resolve of a search-only consumer (section 2 snippet) fetched 10 packages and left a 2085244 KB `.build` (artifacts 935540 KB: Rive, PAG and Lottie binaries; repositories 516680 KB). Section 3 explains which toolchains avoid this.
Use the mirror URLs `https://github.com/ChenYilong/<name>.git`, never the main repository, and never mix both.

## 2. Add the packages

Find the newest tag first; do not copy a version from this file (the README snippet uses `from: "1.110.0"`, a floor that also resolves to the newest 1.x):

```sh
git ls-remote --tags https://github.com/ChenYilong/CYLSearchViewController-Swift.git
git ls-remote --tags https://github.com/ChenYilong/CYLTabBarController-Swift.git
```

On 2026-12-16 the newest tags were: CYLSearchViewController-Swift 0.1.5, CYLTabBarController-Swift 1.101.2,
CollectionViewClassifyMenu-Swift 1.0.5, CYLTableViewPlaceHolder-Swift 2.0.4, CYLDeallocBlockExecutor-Swift 1.5.2.
(On 2026-12-12: CYLSearchViewController-Swift 0.1.4 and CYLTableViewPlaceHolder-Swift 2.0.3.)
In the release rehearsal of 2026-12-27, release 1.110.0 resolved with CYLTabBarController-Swift 1.101.2,
CollectionViewClassifyMenu-Swift 1.0.5, CYLTableViewPlaceHolder-Swift 2.0.5 and CYLDeallocBlockExecutor-Swift 1.6.1.

Requirements: iOS 15.0 or later (`platforms: [.iOS(.v15)]`); the core manifest uses swift-tools 6.1 (`// swift-tools-version:6.1`) with `swiftLanguageModes: [.v5]`, so your toolchain must be Swift 6.1 or newer (check your Xcode's `swift --version`).
The core's own floors (`Package.swift` at e2b43c20): CollectionViewClassifyMenu-Swift `from: "1.0.1"`, CYLTabBarController-Swift `from: "1.100.2"` with `traits: []`, CYLTableViewPlaceHolder-Swift `from: "2.0.4"`, CYLDeallocBlockExecutor-Swift `from: "1.4.0"`. It links UIKit and `sqlite3` (the suggestion cache database).

```swift
// Package.swift of a local package or an app that uses a manifest
dependencies: [
    .package(url: "https://github.com/ChenYilong/CYLSearchViewController-Swift.git", from: "1.110.0"),
],
targets: [
    .target(name: "App", dependencies: [
        .product(name: "CYLSearchViewController", package: "CYLSearchViewController-Swift"),
    ]),
]
```

In Xcode: File > Add Package Dependencies, paste the URL, choose "Up to Next Major Version".
Then `import CYLSearchViewController`.

## 3. Tab bar animation engines (traits)

The tab bar mirror has the traits `Lottie` (default on), `Rive` and `SVGA` (`SVGA` needs mirror 1.100.3 or later).
Use the trait names exactly; they must match the mirror's `Package.swift`.

- An Xcode project cannot name traits on a package reference. Put the dependency in a small local package and add that package to the app. The example does this in `CYLSearchExample/Packages/ExampleDependencies/Package.swift`:
  `.package(url: ".../CYLTabBarController-Swift.git", from: "1.100.6", traits: ["Lottie", "Rive", "SVGA"])`, exposing the product `CYLTabBarController`.
- Engines register only if the app links the `CYLTabBarController` product. `CYLAnimatedItem` alone shows static images.
- The mirrors also pull in `pag-ios` (PAG player), `svgaplayer-lite` and `ZipArchive`; it was not determined whether a trait gates PAG (it appeared in resolves with and without traits on 6.1.3).
- For a lean build use `traits: []`. Measured on Linux (Swift 6.1.3, 6.2.3): 6.1.x prunes nothing, 6.2.3 skips binary artifacts but still clones lottie-spm. Reported by the CYLTabBarController session, not measured here: 6.3.1 and Xcode 27.2 are clean. The download size therefore depends on the toolchain.
- Xcode 26.6 cold resolve with Rive and Lottie traits failed once ("binary target 'Lottie' could not be mapped to an artifact") and succeeded on the second try. If the first resolve fails with that error, resolve again (File > Packages > Resolve Package Versions, or `xcodebuild -resolvePackageDependencies` twice). Cause unknown.

## 4. The search page

Put the search page in a `UINavigationController`. Issue #1317: set `hidesSearchBarWhenScrolling = false`.
The core owns the content below the search bar and its scrolling; do not add your own scroll container below it.
Use `CYLSearchBarView` (navigation field preset) for any search field, never a system search bar.

Main API (read `Sources/CYLSearchBar/CYLSearchView.swift` for the exact signatures):

- `suggestionStyle` (`.tags` default or `.list`), `suggestions`, `suggestionCachePolicy`, `suggestionsTagView`, `suggestionsFoldControl`
- `resultsDataSource`, `showsEmptyResultsPlaceholder`, `emptyResultsScenario`, `emptySuggestionsScenario`
- pull-to-refresh: `refreshHandler`, `beginRefreshing()`, `endRefreshing()`, `isRefreshing`
  (static form: `setRefreshHandler(_:for:)` for any `UIScrollView`)
- presentation: `showSearch(in:animated:)`, `focusesSearchFieldOnShow`

The README section "The iOS core" has a complete snippet. Main thread only.

## 5. The tab bar from a configuration file

1. Add `CYLTabBarConfiguration.json` to the app target (example: `CYLSearchExample/CYLTabBarConfiguration.json`). Keys:
   `CYLTabBarControllerContext`, `CYLTabBarControllerLocalization`, `CYLTabBarControllerTitlePositionAdjustment`,
   `CYLTabBarControllerTabBarItemsAttributes` (per tab: `CYLTabBarItemTitle`, `CYLTabBarItemImage` such as `"system:magnifyingglass"`,
   `CYLTabBarItemSelectedImage`, `CYLTabBarItemIdentifier`, `CYLTabBarItemPageIdentifier`) and `CYLTabBarControllerPlusButton`
   (title, image, `CYLPlusButtonSize` `"{64, 84}"`, `CYLPlusButtonCenterYMultiplier` `0.3`, `CYLTabBarItemPageIdentifier`).
2. Register one page per identifier, then create the controller:

```swift
CYLTabBarPageRegistry.shared.register({ _, _ in
    UINavigationController(rootViewController: MySearchViewController())
}, forPageIdentifier: "search")
// the initializer throws: call it in a throwing context or wrap it in do/catch
window.rootViewController = try CYLTabBarController(configurationFile: "CYLTabBarConfiguration.json")
```

Rules: an even number of normal tabs puts the plus button in the middle; give the plus button a title;
raise it with a multiplier below 0.5; every control needs accessibility labels and localized titles.
Style names: `liquidGlass` or `flatDesign` (the example switches in `CYLDemoAppearance`).

## 6. Tag lists and tag suggestions

- Search suggestions are tags by default; tune them through `suggestionsTagView` (and `suggestionsFoldControl`, `suggestionsFoldedRowCount`). `CYLSearchTagListStyle` is a helper you apply to a `CYLTagListView` of your own (`applyDefaultStyle(to:)`, `applyGrid(columns:to:)`, `applyBackgroundStyle(named:to:)`); `CYLSearchView` does not call it. Its statics: `tagBackgroundStyle` (`.flat` default or `.liquidGlass`), `tagCornerRadius`, `styleCustomizer`.
- A grouped list elsewhere: `CYLTagListView(foldControl: CYLMenuFoldControl(position: .tail, content: .icon))`, tags as `CYLTagButton`, persistence with `CYLTagListStore(policy:name:)` and `CYLTagListCacheItem`, look from `CYLMenuStyle.backgroundStyle`.
  Fold control is the last tag, icon only; long press shows a subtitle bubble.

## 7. Placeholders

`CYLPlaceholderView(style:text:)` (e.g. `.empty`, `.personOff`), `CYLPlaceholderView(style:message:)`,
`CYLPlaceholderStackView` (what the core shows for empty states), `CYLPlaceholderScenario`, `CYLPlaceholderHUD.show(status:)`. `CYLSearchView` shows `emptyResultsScenario` (default `.noSearchResults`) when `showsEmptyResultsPlaceholder` is on (off by default; a non-empty `noResultsText` also turns it on) and a non-empty query matches nothing; it shows `emptySuggestionsScenario` (default `.noContent`) when `showsEmptySuggestionsPlaceholder` (on by default) and the query is empty and the history cache is empty. Art is tinted automatically in dark mode;
do not override its colors.

## 8. CocoaPods (alternative, UNVERIFIED)

`pod 'CYLSearchViewController'` (the podspec says `s.platform = :ios, '15.0'` and `swift_version 5.0`; its version is 1.110.0 from release 1.110.0, while the 0.1.5 tag's podspec says 0.1.4). A git clone of the pods is far larger than SwiftPM
(measured on Linux: 899708 KB git clone vs 9208 KB SwiftPM; see `docs/Swift-Package-Manager.md`). Prefer SwiftPM.

## 9. Do and do not

- Do add each package once, by the mirror URL and a version tag.
- Do not vendor copies of the libraries, mix CocoaPods and SwiftPM for the same library, or use a system search bar.
- Do not rename public API; new app types need your own prefix.
- Check after integrating: resolve packages twice, build, open the search page, type, pull to refresh, switch tabs, tap the plus button, and view in light and dark mode.

## 10. Where to read more in this repository

`README.md` (core and tab bar sections), `docs/Swift-Package-Manager.md` (sizes, traits, toolchain measurements),
`docs/CYLTabBarController-Integration.md`, `docs/instructions/cyl-tabbar.md`, `docs/instructions/dependencies.md`,
`CYLSearchExample/` (working code).
