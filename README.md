# CYLSearchViewController
模仿iPhone短信聊天里的搜索框样式，点击搜索后，搜索框平滑移动到导航栏上。

## Quick start: integrate with the AI agent skills (recommended, first choice)

The repository ships agent skills that tell your AI agent (Claude Code and others) how to add this library, CYLTabBarController,
CollectionViewClassifyMenu and CYLTableViewPlaceHolder to your own iOS app through Swift Package Manager. Integrators read them from the
**mirror repository** [`CYLSearchViewController-Swift`](https://github.com/ChenYilong/CYLSearchViewController-Swift), which also holds the
package itself (a few megabytes, not the whole source repository). The manual steps further down ("Swift Package Manager", "The iOS
core") are the alternative.

Requirements: an iOS app (Swift, UIKit, iOS 15.0 or later), Xcode with Swift 6.1 or newer (the manifest uses `swift-tools-version:6.1`),
and Claude Code for the plugin route. Nothing below was run in a real third-party app yet: check the result yourself.

**Route A: install the skills as a Claude Code plugin (best for Claude Code)**

1. Find the newest tag of the mirror: `git ls-remote --tags https://github.com/ChenYilong/CYLSearchViewController-Swift.git`.
   Tags `0.1.0` to `0.1.5` were cut before the skills existed and carry no `.claude-plugin`; use the first tag cut after the skills were
   synced (expected `0.1.6`). Until it exists, use the branch: `#master` instead of `#<tag>` in step 2.
2. Add the marketplace once, pinned to that tag (run anywhere; `--scope project` writes it into the app's own settings):
   `claude plugin marketplace add ChenYilong/CYLSearchViewController-Swift#<tag>`
3. Install the plugin: `claude plugin install cylsearchviewcontroller-skills@cylsearchviewcontroller`, then check it with
   `claude plugin list`. Restart Claude Code in your app's folder so the skills load.
4. Ask for the integration. Typed as a command the skills appear as `/cylsearchviewcontroller-skills:<skill>`; Claude also picks one by
   its description:
   - `cyl-search-integration`: "Use the cyl-search-integration skill to add the search page and the tab bar to this app."
   - `cyl-api-map`: "Which API gives me pull-to-refresh on the search results page?"
   - `cyl-accessibility-i18n`: "Check that every tappable control of my search page has an accessibility label in my app's language."
5. Review what the agent did: it should add the package `https://github.com/ChenYilong/CYLSearchViewController-Swift.git` (product
   `CYLSearchViewController`) to your project, import it where the search page lives, and register the pages and the tab bar
   configuration. Build for a simulator and open the search page; the skill says which steps are still unverified.
6. After every library upgrade bump the package tag, then update the skills: `claude plugin marketplace update cylsearchviewcontroller`
   and `claude plugin update cylsearchviewcontroller-skills@cylsearchviewcontroller`. Remove them with
   `claude plugin uninstall cylsearchviewcontroller-skills@cylsearchviewcontroller`.

**Route B: copy the skill files (any agent that reads a skills folder)**

1. In your app's folder, install the integration skill: `mkdir -p .claude/skills/cyl-search-integration && curl -fsSL -o
   .claude/skills/cyl-search-integration/SKILL.md
   https://raw.githubusercontent.com/ChenYilong/CYLSearchViewController-Swift/master/docs/skills/cyl-search-integration/SKILL.md`
   (use `.agents/skills/` instead of `.claude/skills/` for agents that read that folder).
2. Optional: copy `cyl-api-map` and `cyl-accessibility-i18n` the same way from `.agents/skills/<name>/SKILL.md` of the mirror (same tag
   or branch as your package). The other folders in `.agents/skills` are maintainer material for this repository, not for an app.
3. Ask your agent: "Use the cyl-search-integration skill to add the search page and the tab bar."

Each skill states the commit it was last checked against; if it is far older than the tag you use, trust the code and the example app
(`CYLSearchExample/`) over the skill.

## 功能展示
![Example screenshot](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/it_is_effect_show__SearchBar.gif)

## Screenshots

The core features of the iOS example, stacked top to bottom: the search bar in the navigation bar with its results list; the
search bar variants (plain, and with a camera accessory, two badges and Cancel); the tag style menu behind its search bar.

![Core features of the iOS example](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-sim-iphone18pro-ios272-20261203-readme-core-features-at-5a9a1368.png) (commit 5a9a1368, 2026-12-03)

| Field | Value |
|:---|:---|
| Platform | iOS (Swift core, Swift 5 language mode) |
| Host | macOS build 26C5047e, Xcode 27.2 (27B52) |
| Simulator | iPhone 18 Pro, iOS 27.2 |
| SDK | iOS SDK 27.2, deployment target iOS 15.0 |
| Repository | [`5a9a1368`](https://github.com/ChenYilong/CYLSearchViewController/commit/5a9a1368) on `master` |
| Taken | 2026-12-03 15:23 NZDT, `scripts/example-screenshots.sh`, originals cropped below the status bar and stitched |

The earlier set of 2026-11-12 (suggestions, multiple mode, Issue #1317) stays in the image repository as `readme-ios-key-details.png`.

### BottomSearchBar style

Android, HarmonyOS, Flutter, React Native and the mini program: see [docs/bottom-search-bar.md](docs/bottom-search-bar.md#other-platforms). On iOS, add the product `CYLBottomSearchBar`, which brings CYLTabBarController.
`CYLSearchBarView.bottomSearchBar(placeholder:)` makes a bar that floats above the tab bar and rides on the keyboard; the
default style is unchanged. Use and layout: [docs/bottom-search-bar.md](docs/bottom-search-bar.md).

With a liquid glass tab bar (iOS 26) and in the flat style:

![BottomSearchBar states](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-states-20261223.png) iOS Simulator: iPhone 17, iOS 26.5, Xcode 27.2, host macOS 27.4; commit a651cfc plus temporary screenshot test code (not committed), 2026-12-23 NZDT.

Each state, and the difference from the default style: [the tables in docs/bottom-search-bar.md](docs/bottom-search-bar.md#states).

On Android and HarmonyOS (the other platforms' status is in [docs/bottom-search-bar.md](docs/bottom-search-bar.md), "Other platforms, seen running"):

![BottomSearchBar on Android](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-android-pr102-20261224.png) Android 17 (API 37) emulator, medium phone 1080x2400, JDK 17 Gradle build, host Windows 11 Pro 10.0.22631; commit 6609c7c2, 2026-12-24 NZDT.

![BottomSearchBar on HarmonyOS](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/bottom-search-bar-harmonyos-tabbar-pr102-20261224.png) HarmonyOS 6.0.1 (API 21) emulator 1316x2832, DevEco Studio 6.0.1, host Windows 11 Pro 10.0.22631; commit 5b7b3118 (the two dark images: a temporary build, not committed), 2026-12-24 NZDT.

### iOS milestone (2026-11-22): Swift migration 100/100, raised plus button

The example app and its tests are Swift; one Objective-C smoke test keeps the core's Objective-C surface checked
(`docs/swift-migration.md`). The original demo (the GIF above) is rebuilt on `CYLSearchView`: the page, the history
with "清除搜索历史" and Cancel, the results under "与Gf有关的咨询", a result's page.

![The original demo rebuilt on CYLSearchView, compared with the GIF](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-20261121-original-demo-vs-gif.png)

The plus button rises above the Liquid Glass tab bar, its title on the tab titles' line
(`docs/CYLTabBarController-Integration.md`, "Raised plus button"): before, after, and its page selected.

![The plus button raised above the tab bar](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-iphone18pro-20261121-plus-button-raised.png)

| Field | Value |
|:---|:---|
| Platform | iOS (Swift core, Swift example and tests) |
| Host | macOS 27, Xcode 27.2 (27B52) |
| Simulator | iPhone 18 Pro, iOS 27.2 |
| SDK | iOS SDK 27.2, Swift 5 language mode, deployment target iOS 15.0 |
| Repository | [`726a2da`](https://github.com/ChenYilong/CYLSearchViewController/commit/726a2da) (demo) and [`a5158b8`](https://github.com/ChenYilong/CYLSearchViewController/commit/a5158b8) (plus button) on `fix/ios-swift-todos` |
| Taken | 2026-11-21 23:29–23:50 +13:00 |

### WeChat Mini Program

The example is a 1:1 copy of the iOS example (`docs/miniprogram-api-alignment.md`). Two columns, left to right then
top to bottom: the Search tab (the Issue #1317 reproduction); the Examples tab; a MaterialSearchView sample with the
suggestions as tags folded to two rows, the chevron as the last tag; the Discover tab; the Themed sample; the
placeholder styles.

![Key details of the mini program example](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/readme-miniprogram-ios-replica-20261217-at-369a14ff.png) (commit 369a14ff, 2026-12-17)

| Field | Value |
|:---|:---|
| Platform | Mini program (`CrossPlatform/wechat-miniprogram-cylsearch`) |
| Host | Windows 11 Pro 10.0.22631 |
| Simulator | WeChat DevTools 2.02.2609250 simulator (390 x 844 window; screenshots at the simulator's 289 x 625 px) |
| SDK | Mini program base library 3.6.6 |
| Repository | [`d19e0bb`](https://github.com/ChenYilong/CYLSearchViewController/commit/d19e0bb) on `feat/swift-core-next` |
| Taken | 2026-11-15 13:22–13:38 NZDT (UTC+13) |

More screenshots, one state per row: `docs/search-api-comparison.md` (the Swift ports of five search libraries'
examples) and `docs/CYLTabBarController-Integration.md`.

## Android

`android/` holds the Kotlin translations of the five search libraries and `android/merged`, one Gradle project with
all of them, the `cylsearch` module (`com.cyl.search`: the same CYLSearchBar core as iOS in Kotlin, under the same
names, in `CYLSearchBarView.kt`, `CYLSearchView.kt` and `CYLSearchResources.kt`; pull-to-refresh from
CYLTableViewPlaceHolder's `:placeholder-refresh` module) and an example app that ports the iOS example. The app uses CYLTabBarController's Android tab bar from a configuration file, with a raised plus
button; CYLTabBarController and CollectionViewClassifyMenu are pinned by commit. Build:
`cd android/merged && ./gradlew assembleDebug` (JDK 17). Details: `docs/android-and-cross-platform.md`, the API
table `docs/android-api-alignment.md`.

`CYLSearchView.suggestionStyle` shows suggestions as tags from CollectionViewClassifyMenu (the default since
2026-11-22: folded to two rows, the fold control as the last tag) or as a list (top: list, bottom: tags); both tabs of the example filter the same suggestions for "a":

![Android suggestion styles: list and tags](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-suggestion-styles-readme.png) (commit 79cf4b6, 2026-11-12)

| Field | Value |
|:---|:---|
| Platform | Android (Kotlin, `android/merged`) |
| Host | macOS 27.3 (26C5035r), JDK 17.0.21, Gradle 9.3.1, AGP 8.7.3, Kotlin 2.0.21 |
| Emulator | `CYL_API35_arm64`, Android 15 (API 35), arm64-v8a, 1080 × 2400 |
| SDK | compileSdk / targetSdk 35, minSdk 23 |
| Repository | [`ffac758`](https://github.com/ChenYilong/CYLSearchViewController/commit/ffac758) on `feat/swift-core`; CYLTabBarController `f410fa7`, CollectionViewClassifyMenu `eb3590e` |
| Taken | 2026-11-12 21:30–21:40 NZDT |





[我的微博][1]


  [1]: http://weibo.com/luohanchenyilong/

## Issue #1317 reproduction

The app demonstrates `UISearchController` in a navigation item's search bar
with pull-to-refresh and the `CYLTableViewPlaceHolder` empty-state API.

1. Open `CYLSearchExample.xcodeproj`; Xcode resolves the Swift packages.
2. Run the `CYLSearchExample` scheme.
3. Select **Search and refresh**, then pull down on the results table to refresh, or search for text with no
   matching results to show the placeholder.
4. The search bar is pinned by default with
   `navigationItem.hidesSearchBarWhenScrolling = NO`. Tap **Repro: OFF** to
   enable the original scrolling behavior on affected iOS versions; tap again
   to restore the workaround.

The reported repeated inset updates were observed with iOS 12.3 and
`UISearchController`. Whether the issue reproduces depends on the UIKit version.

## The iOS core

The iOS core, CYLSearchBar, lives in `Sources/CYLSearchBar` (module `CYLSearchViewController`, iOS 15 or later):
three Swift files and four public classes.

| File | Public API |
|:---|:---|
| `CYLSearchBarView.swift` | `CYLSearchBarView` (one field, or several searches with `mode = CYLSearchBarModeMultiple`), `CYLSearchBarItem` (drawn by CollectionViewClassifyMenu's `CYLTagButton`; `animationURL` shows an animated icon), `CYLSearchBarViewDelegate` |
| `CYLSearchView.swift` | `CYLSearchView` (suggestions, results, empty placeholders, pull-to-refresh), `CYLSearchViewDelegate`, `CYLSearchViewDataSource` |
| `CYLSearchResources.swift` | `CYLSearchResources` (bundle images and strings), `CYLSearchSuggestionCache`, `CYLSearchSuggestionCachePolicy` |

It depends only on CollectionViewClassifyMenu (tag suggestions), CYLTableViewPlaceHolder (placeholders and
pull-to-refresh) and the shared animated icon + title component, the product `CYLAnimatedItem`
(from CYLTabBarController's repository, without CYLTabBarController); no other search library and no animation engine. Use these APIs on the main
thread.

Animated icons. The search bar items are CollectionViewClassifyMenu's `CYLTagButton`, a subclass of
CYLTabBarController's `CYLAnimatedItemView`
([guide](https://github.com/ChenYilong/CYLTabBarController/blob/feat/cross-platform-components/docs/Animated-Item.md)).
The core plays no animation by itself, and it asks for the tab bar with `traits: []`. An app that wants animated icons names the
engine's trait in a package manifest of its own (`Lottie`, or `Rive`):

```swift
.package(url: "https://github.com/ChenYilong/CYLTabBarController-Swift.git", from: "1.100.2", traits: ["Lottie"]),
```

An Xcode project cannot name a trait on its package reference: add a small local package that does, as the example's
`CYLSearchExample/Packages/ExampleDependencies`.

SVGA through Swift Package Manager needs the tab bar mirror `1.100.3` or newer and its trait `SVGA` (off by default), as
the example's `ExampleDependencies` names it.

On Android the core gets `io.github.chenyilong:cyl-animated-item` through CollectionViewClassifyMenu;
the app adds the animation libraries (SVGAPlayer, Lottie, libpag, rive-android) and CYLTableViewPlaceHolder's
`placeholder-lottie`. What an item (`CYLSearchBarItem`) shows, by the component's rules:

1. its animation (`animationURL`), when it can play;
2. otherwise its static `image` / `selectedImage`, with the layout of the image alone: without an engine or library,
   for an unknown type, a missing, empty or corrupted file, a failed download, and while a remote file downloads;
3. the component's placeholder, sized like the item's icon, only for an item with an animation file and no static
   image; a text item without an icon never shows one.

Without an engine `playAnimation()` does nothing and `animationURL` is kept. Remote files are read by the engines:
on iOS Rive and SVGA read URLs, Lottie (Swift), PAG and GIF local files only (a remote URL shows the static image at
once); on Android every engine reads URLs. HarmonyOS and the mini program have no such component yet (TODO in
CYLTabBarController): their items keep their own animated icon code.

Results: set `resultsDataSource` (a `CYLSearchViewDataSource`) and, while the query is not empty,
`resultsTableView` lists `searchResults` below the search bar instead of the suggestions. Call `reloadResults` when
the data changes; `-searchView:didSelectResult:` reports a tapped row. Open the page in a view controller with
`showSearchInViewController:animated:` and close it with `closeSearchAnimated:completion:`.

```swift
let searchView = CYLSearchView()
searchView.resultsDataSource = dataSource
searchView.showsEmptyResultsPlaceholder = true
searchView.showSearch(in: navigationController ?? self)
```

Several searches side by side (iammert `MultiSearchView`):

```swift
let bar = CYLSearchBarView()
bar.mode = .multiple
bar.delegate = self // searchBarView(_:didCompleteSearch:at:), didSelectSearch, didRemoveSearchAt, textDidChange(_:at:)
bar.addSearch("Rive")
```

Pull-to-refresh is the core's only refresh API (CYLTableViewPlaceHolder's header inside): `refreshHandler`,
`beginRefreshing`, `endRefreshing` and `isRefreshing` for `resultsTableView`, and the class methods
`setRefreshHandler(_:for:)`, `beginRefreshing(in:)`, `endRefreshing(in:)` and `isRefreshing(in:)` for a scroll
view of yours. End the refresh on every completion path and capture the view controller weakly:

```swift
CYLSearchView.setRefreshHandler({ [weak self] in
    self?.reload { CYLSearchView.endRefreshing(in: table) }
}, for: table)
```

For local development, add the repository folder as a local package in Xcode (File > Add Package Dependencies > Add Local).

## Swift Package Manager (iOS core, added 2026-12-02)

The iOS core (`CYLSearchBar`) has a `Package.swift` at the root, product `CYLSearchViewController`. Every dependency is the newest
published release of a thin source mirror (a few megabytes instead of the 261 MB, 291 MB and 1.1 GB main repositories): a cold resolve
and build of the SPM-only app `Examples/CYLSearchSPM` takes under two minutes and 9 MB of package cache. Status, the scoring rubric, the
acceptance criteria and the measurements: [docs/Swift-Package-Manager.md](docs/Swift-Package-Manager.md). Add the source mirror of this
repository, `CYLSearchViewController-Swift` (the same sources, tagged with the same version as this repository, from 0.1.0):

```swift
dependencies: [
    .package(url: "https://github.com/ChenYilong/CYLSearchViewController-Swift.git", from: "0.1.0"),
],
targets: [
    .target(name: "App", dependencies: [
        .product(name: "CYLSearchViewController", package: "CYLSearchViewController-Swift"),
    ]),
]
```

The tab bar comes in through the mirror `CYLTabBarController-Swift` (`from: "1.100.2"`, with `traits: []`: no animation engine);
an app that also uses the tab bar adds `.package(url: "https://github.com/ChenYilong/CYLTabBarController-Swift.git", from: "1.100.2")`
with the same URL.

In Xcode: File > Add Package Dependencies, the same URLs, "Up to Next Major Version". Limits: Xcode cannot turn on the `SVGA` trait there (see above), and one app must not link a second copy of the same libraries (duplicate classes).

### SPM-only app (`Examples/CYLTabBarSPM`)

A small app that takes CYLTabBarController through Swift Package Manager only, no CocoaPods: products
`CYLTabBarController` and `CYLBadge` of the mirror `CYLTabBarController-Swift` `from: "1.100.1"` (`Package.resolved` is committed), a 3-tab
CYLTabBarController and one CYLBadge. It builds and launches
([screenshot](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-sim-iphone18pro-ios272-20261202-spm-only-tabbar-at-e81181fc.png): iOS Simulator iPhone 18
Pro, iOS 27.2, Xcode 27.2, tree of `e81181fc` plus the app, 2026-12-02 12:10 NZDT). Open
`Examples/CYLTabBarSPM/CYLTabBarSPM.xcodeproj`; `ruby generate.rb` in that folder rebuilds the project.

### SPM-only app of this core (`Examples/CYLSearchSPM`)

Takes the `CYLSearchViewController` product through Swift Package Manager only and shows the search bar and the placeholder from the
core's resource bundle. `sh scripts/ci-spm.sh --udid <your simulator>` generates the project (`ruby generate.rb`), builds it with a cold
package cache, runs the resource self-check (`-CYLSelfCheck`: every image and string through `Bundle.module`) and prints the size of every
fetched repository. Status and the open row: [docs/Swift-Package-Manager.md](docs/Swift-Package-Manager.md).
([screenshot, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-sim-iphone18pro-ios272-20261202-spm-search-app-light-dark-at-fe52454a.png): iOS Simulator iPhone 18 Pro, iOS 27.2, Xcode 27.2, tree of `fe52454a` plus the app, 2026-12-02 16:02 NZDT)

## Example app

The root `CYLSearchExample.xcodeproj` uses app sources in `CYLSearchExample/` and integration tests in `CYLSearchExampleTests/`. It takes
this repository as a local Swift package and the other libraries as packages by version (the committed `Package.resolved`). The example
owns the refresh provider, empty-state view, and reproduction switch; its refresh goes through `CYLSearchView`'s refresh class methods,
never CYLTableViewPlaceHolder's refresh API directly.

```sh
open CYLSearchExample.xcodeproj
```

Run the `CYLSearchExample` scheme, select **Search and refresh**, pull down to refresh, and tap **Repro: OFF**
to allow the navigation search bar to scroll. Tap **Repro: ON** to restore the
pinned-bar workaround. Tap **Overlay** to open a `CYLSearchView` that searches the same injected data source. This builds the affected interaction, but iOS 15 is
the minimum for this example and the original iOS 12.3 report has not been
reproduced by these tests.

From the repository root, `scripts/ci-build-example.sh` builds the example.

## Placeholder resources and localization

The empty states come from CYLTableViewPlaceHolder: `CYLPlaceholderView` (a style, a message, or your own image and
text) and `CYLPlaceholderStackView` scenarios, which `CYLSearchView` shows through `emptyResultsScenario` and
`emptySuggestionsScenario` (`emptyResultsView`, `emptySuggestionsView`). Apps that need a placeholder of their own
use `CYLPlaceholderView` directly. `CYLSearchViewController.bundle` holds the core's offline images and strings,
which the other platforms import too.

```objc
CYLPlaceholderView *view =
    [[CYLPlaceholderView alloc] initWithStyle:CYLPlaceholderStyleNoResults message:CYLPlaceholderMessageNoInternet];
CYLPlaceholderView *customText =
    [[CYLPlaceholderView alloc] initWithStyle:CYLPlaceholderStyleEmpty text:@"Your message"];
CYLPlaceholderView *customBoth = [[CYLPlaceholderView alloc] initWithImage:yourImage text:@"Your message"];
```

In the example, select **Placeholder styles** to explore every `CYLPlaceholderStyle` with four messages, and three
custom-input cases.

`CYLSearchResources` loads images from its resource bundle and resolves localized
strings using preferred languages, falling back to English. English, Simplified
Chinese, Traditional Chinese and Japanese are included; callers can also
request a specific language. Attribution and licenses for the bundled icons
are included in the bundle's `NOTICE` and license files.

## CYLTabBarController (default integration)

The example integrates CYLTabBarController by default: each tab bar controller
is created from a local configuration file and has a plus button with a plus
child view controller. The example takes it as a Swift package by version; the rules are
in `AGENTS.md` and the `cyl-tabbar-integration` skill. The example's root is a
tab bar built from `CYLSearchExample/CYLTabBarConfiguration.json`: Search,
Examples and a plus button that opens the search bar demo, with titles in
English, Simplified and Traditional Chinese and Japanese. Details and
screenshots: `docs/CYLTabBarController-Integration.md`.

## License

CYLSearchViewController is released under the MIT License: see [LICENSE](LICENSE). Every published package carries
the same file inside its resource bundle (`CYLSearchViewController.bundle`, the Android library's
`META-INF/cylsearch/` in its AAR, HarmonyOS `rawfile/CYLSearchViewController.bundle` and package root, the mini
program's `src/`, and the npm and pub.dev package roots), next to the notices of the third-party icons it ships ([docs/licenses.md](docs/licenses.md)).

> Swift Package Manager: animated icons also need the `CYLTabBarController` product of CYLTabBarController-Swift linked into the app
> (with the `Lottie` or `Rive` trait for those formats); `CYLAnimatedItem` alone shows still images.
