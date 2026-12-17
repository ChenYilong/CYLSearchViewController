> **UNVERIFIED.** Static reading of commit e2b43c20 on 2026-12-16 by a subagent; nothing was built, run or tested. Claims are the subagent's own and unchecked unless marked "checked in source".

# Area ios-example: the iOS example app, its Xcode project, the SPM example apps, the shared resource folder, the root README

Scope read: `CYLSearchExample/` (33 Swift files, 1 plist, 3 tab bar JSON files, 4 localized bundles, SVGA files, a local package), `CYLSearchExample.xcodeproj/`, `Examples/`, `CYLSearchViewController/` (shared resources only) and `README.md`. Core sources (`Sources/CYLSearchBar`), the tests (`CYLSearchExampleTests/`) and `docs/` belong to other readers; they are cited only to anchor a claim.

## 1. Big picture

- The example is one iOS app target, `CYLSearchExample` (bundle id `com.chenyilong.CYLSearchExample`), in the root project `CYLSearchExample.xcodeproj`. All Swift, no Objective-C in the app (one Objective-C file lives in the test target: `CYLSearchExampleTests/CYLSearchCoreObjectiveCSmokeTests.m`). checked in source: `project.pbxproj` source phase lists only `.swift` files for the app (2FA9722B... Sources) and the tests phase has the one `.m`.
- It consumes the core as a LOCAL Swift package (`XCLocalSwiftPackageReference "."`, `relativePath = .`, product `CYLSearchViewController`), and four other libraries through remote packages and one local helper package. There is no Podfile and no CocoaPods workspace (checked in source: no `Podfile*` at the root; `.gitignore` still names `Pods/`, `CYLSearchExample.xcworkspace/` and `*.Podfile.previous`).
- The app's root screen is a `CYLTabBarController` with 4 tabs plus a plus button, built from a JSON file or from code, with a page registry that maps page identifiers to view controllers. The Examples tab lists 13 demo screens.
- The folder `CYLSearchViewController/` does NOT contain the Issue 1317 reproduction. It holds only the shared resources (asset catalog and launch screen). The "Issue 1317 reproduction" is the first Examples row, "Search and refresh" (`demo.reproduction`), implemented by `CYLSearchExample/CYLSearchExampleViewController.swift` (section 5).

## 2. Integration steps an app would copy (what the example does, in order)

1. Add packages (section 4): the core, `CYLTabBarController-Swift` (products CYLTabBarController, CYLAnimatedItem, CYLBadge, CYLUtilsKit), `CYLTableViewPlaceHolder-Swift`, `CollectionViewClassifyMenu-Swift`. Because an Xcode project cannot name package traits, add a tiny local package (`CYLSearchExample/Packages/ExampleDependencies`) that depends on the tab bar mirror with `traits: ["Lottie", "Rive", "SVGA"]` and link its product into the app.
2. Use `@main` on an app delegate class (`CYLSearchExampleAppDelegate`, `@objc(CYLSearchExampleAppDelegate)`), whose `application(_:didFinishLaunchingWithOptions:)` only returns `true` (`CYLSearchExampleAppDelegate.swift:27-33`).
3. Adopt the scene life cycle: `Info.plist` has `UIApplicationSceneManifest` with `UISceneDelegateClassName = CYLSearchExampleSceneDelegate`, and `UIApplicationSupportsMultipleScenes = false`. The scene delegate (`CYLSearchExampleSceneDelegate.swift:20-27`) creates the `UIWindow(windowScene:)`, sets `rootViewController` to `CYLSearchExampleAppDelegate.rootViewController()` (or to `CYLAnimationEngineDemoViewController` when the user default `CYLAnimationEngineDemo` is true), and calls `makeKeyAndVisible()`. The source comments say apps built with the iOS 27 SDK must adopt scenes (unverified claim by the example's author).
4. Register a page provider for every page identifier BEFORE creating the tab bar controller: `registerPages(CYLTabBarPageRegistry.shared)` is the first call of `rootViewController()` (`CYLSearchExampleAppDelegate.swift:40`). Pages registered (lines 138-158): `search`, `examples`, `plus`, `tagStyle`, `discover`. Search pages sit inside a `UINavigationController` (project rule in `CYLSearchExample/instructions.md`).
5. Create the controller from a configuration file: `CYLTabBarController(configurationFile: "CYLTabBarConfiguration.json")` is the fallback path; the normal path (`tabBarController(jsonFile:)`, lines 122-133) reads the JSON from `Bundle.main`, injects `cylTabBarControllerStyleType` and the plus-button tweak in code, then calls `CYLTabBarController(configuration:)`. If creation throws, the app falls back to the Examples menu in a navigation controller (lines 51-54).
6. Style the tab bar: `cylTabBarControllerStyleType` is `"liquidGlass"` or `"flatDesign"` (`CYLDemoAppearance.tabBarStyle`, `CYLSearchDemoMenuViewController.swift:288`); launch argument or default `CYLDemoTabBarStyle` (for example `default`/`system`) overrides it (`CYLSearchExampleAppDelegate.swift:108-110`).
7. Resources in the app bundle: `CYLTabBarConfiguration*.json`, `CYLSearchTabs.bundle` (tab titles; the JSON names it via `CYLTabBarControllerLocalization` with `CYLTabBarLocalizationTableName` and `CYLTabBarLocalizationBundleName`), `.svga` files, `Images.xcassets` (`CYLPlusButton` is the plus button image).

### Tab bar and plus button details (checked in source)

- Tabs (`CYLSearchExample/CYLTabBarConfiguration.json`, 30 lines): `search`, `examples`, `tagStyle`, `discover`, each with title key `tab.*`, SF Symbol image given as `"system:<name>"`, identifier and page identifier. `tagStyle` uses `system:tag` and `system:tag.fill` as selected image.
- `CYLTabBarControllerTitlePositionAdjustment` is `"{0, -2}"`; context string is `"CYLSearchExample"` (the SwiftUI variant uses `"CYLSearchExampleSwiftUI"`).
- Plus button (`CYLTabBarControllerPlusButton`): title key `tab.searchBar`, image `CYLPlusButton`, id and page id `plus`, `CYLPlusButtonSize "{64, 84}"`, `CYLPlusButtonCenterYMultiplier 0.3` ("Raised plus button", `AGENTS.md`). The plus page is `CYLSearchBarDemoViewController` inside a navigation controller with a first-level search bar.
- Flat style quirk: the flat tab bar ignores the center multiplier and draws the plus button over its title, so code merges `cylPlusButtonCenterYOffset: -16` into the plus dictionary only when not Liquid Glass (`CYLSearchExampleAppDelegate.swift:112-117`, merged at lines 101 and 129).
- Three icon sources, chosen by user default / launch argument `CYLDemoTabIconSource`: 0 SF Symbols (`CYLTabBarConfiguration.json`); 1 SVGA through initialization keys in code (`CYLTabBarSVGAURL`, `CYLTabBarSVGASize`, dark file `CYLTabBarSVGADarkURL` for search and discover); 2 SVGA through `CYLTabBarConfiguration_svga.json` (`CYLTabBarSVGAFilePath`, `CYLTabBarSVGASize "{28, 28}"`, `CYLTabBarSVGADarkFilePath`). The Examples tab header can cycle the source and rebuild the root (`CYLSVGADemoHeaderView.switchSource`, `CYLSearchDemoMenuViewController.swift:94-106`: sets `CYLDemoTab=1`, replaces `window.rootViewController`, removes `CYLDemoTab`).
- Launch arguments (user defaults) the example reads: `CYLDemoTab` (select tab), `CYLDemoTabIconSource`, `CYLDemoTabBarStyle`, `CYLDemoFlatStyle`, `CYLDemoRow` (open an Examples row once), `CYLAnimationEngineDemo`, `CYLContactTagsEmpty`, `CYLContactTagsResetCache`, `CYLContactTagsEditor`, `CYLContactTagsLoadPolicy` (`cacheFirst` | `networkFirst`), `CYLContactTagsServerLatency` (seconds, default 5).
- The SVGA JSON variant for SwiftUI (`CYLTabBarConfiguration_svga_swiftui.json`) is identical to `CYLTabBarConfiguration_svga.json` except for the context string (checked in source by reading both).

## 3. Resolution of the first-level / second-level search bar pattern (rule 10 of `docs/instructions/example-demos.md`, cited by the code)

- `UIViewController.cylInstallFirstLevelSearchBar(placeholder:)` (`CYLSearchDemoMenuViewController.swift:629-646`) puts a whole `CYLSearchBarView` in the navigation bar with `pushesOnTap = true` and `onFirstLevelTap` pushing `CYLSearchSecondLevelViewController` (a glass tag list with "Recent" and "Discover" sections whose own bar has `focusesOnAppear = true`).
- Core semantics (checked in source, `Sources/CYLSearchBar/CYLSearchBarView.swift:2323-2333`): `focusesOnAppear` takes effect only on a page that is not the first view controller of its navigation controller; so a tab root never focuses itself.
- `CYLSearchExampleViewController` sets `focusesOnAppear = true` at line 106 although its comment says the bar never focuses itself on a tab root. These agree: it is a no-op as a tab root and active when the same class is pushed from the Examples row (row 0). Not a defect.

## 4. Swift package references and platform settings (checked in source: `CYLSearchExample.xcodeproj/project.pbxproj`)

| Reference | Kind | Requirement | Products linked to the app target |
|:---|:---|:---|:---|
| `.` (repository root `Package.swift`) | local | none | `CYLSearchViewController` |
| `https://github.com/ChenYilong/CYLTabBarController-Swift.git` | remote | up to next major from 1.100.6 | `CYLTabBarController`, `CYLAnimatedItem`, `CYLBadge`, `CYLUtilsKit` |
| `https://github.com/ChenYilong/CYLTableViewPlaceHolder-Swift.git` | remote | up to next major from 2.0.4 | `CYLTableViewPlaceHolder` |
| `https://github.com/ChenYilong/CollectionViewClassifyMenu-Swift.git` | remote | up to next major from 1.0.1 | `CollectionViewClassifyMenu` |
| `CYLSearchExample/Packages/ExampleDependencies` | local | none | `ExampleDependencies` (empty target) |

- `CYLSearchExample/Packages/ExampleDependencies/Package.swift`: tools version 6.1, `platforms: [.iOS(.v15)]`, depends on `CYLTabBarController-Swift` `from: "1.100.6"` with `traits: ["Lottie", "Rive", "SVGA"]`; its single source file is a comment line ("Empty on purpose").
- Committed pins (`CYLSearchExample.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`, version 3): CollectionViewClassifyMenu-Swift 1.0.1, CYLDeallocBlockExecutor-Swift 1.4.0, CYLTabBarController-Swift 1.100.6, CYLTableViewPlaceHolder-Swift 2.0.4, lottie-spm 4.6.1, rive-ios 6.32.0, svgaplayer-lite 1.0.8 (a fork under the `jfyGiveMeFive` account, `1.0.8`), ZipArchive 2.4.3. The pins list the engine packages, which shows the traits were enabled in the last resolve.
- The root `Package.swift` (read only for context) asks for the tab bar with `traits: []`, `from: "1.100.2"`, and has `platforms: [.iOS(.v15)]`, `swiftLanguageModes: [.v5]`, excludes `CYLSearchExample`, `CYLSearchExampleTests`, `CYLSearchExample.xcodeproj`, `CYLSearchViewController` and `Examples` from the core target. So the core module never contains the example sources or the shared asset catalog.
- Deployment target `IPHONEOS_DEPLOYMENT_TARGET = 15.0` for app and tests; `SWIFT_VERSION = 5.0`; `TARGETED_DEVICE_FAMILY = "1,2"` (iPhone and iPad) for the app while `Info.plist` allows only `UIInterfaceOrientationPortrait`. `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon`; `ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor`. unverified: the asset catalog has no `AccentColor` colorset (the folder lists AppIcon, CYLLaunchImage, CYLPlusButton, CYLTabBar, SearchHistory, icon_question_search, icon_question_search_rect, image3, two search_history_delete_icon sets), which usually produces an Xcode warning.
- `objectVersion = 60`, `preferredProjectObjectVersion = 100`, `knownRegions = (en, Base)` only: localization is done by the four hand-made `.bundle` folders (en, zh-Hans, zh-Hant, ja) and `CFBundleLocalizations` in `Info.plist`, not by Xcode localization.
- The two `Foundation.framework` file references point at `iPhoneOS26.0.sdk` (a generated leftover; harmless).
- Targets: `CYLSearchExample` (app) and `CYLSearchExampleTests` (unit test bundle, `TEST_HOST` the app, `HEADER_SEARCH_PATHS` includes `$(SRCROOT)/CYLSearchExample` and DerivedSources for the Swift-to-Objective-C header used by the one `.m` smoke test). The test bundle has 18 source entries (17 Swift, 1 `.m`); the test files are another reader's area.
- Shared scheme `CYLSearchExample.xcscheme` (111 lines): build entries for app and tests, TestAction with the test bundle, Launch Debug, Profile/Archive Release; no launch arguments or environment variables are stored in the scheme (checked in source).
- Resources phase of the app: `Images.xcassets` and `CYLLaunchScreen.storyboard` (both referenced from `CYLSearchViewController/`), the three `CYLTabBarConfiguration*.json`, `CYLSearchTabs.bundle`, `CYLSearchDiscover.bundle`, `CYLContactTags.bundle`, `CYLOriginalDemo.bundle` and the six `.svga` files. The group path of the app group is `CYLSearchExample`.
- Info.plist (34 lines): `UILaunchStoryboardName = CYLLaunchScreen`, microphone and speech usage strings for the voice sample (English only, not localized), version 1.0 (1).

## 5. The Issue 1317 reproduction ("Search and refresh")

Where it lives: Examples tab, row 0 (`CYLSearchDemoMenuViewController.tableView(_:didSelectRowAt:)` case 0, creating `CYLSearchExampleViewController(searchDataSource:refreshProvider:)` with one `CYLSearchExampleDataSource`); the Search tab (`search` page) opens the same page as its root. Row title key `demo.reproduction` = "Search and refresh" (`Resources/CYLSearchViewController.bundle/en.lproj/CYLSearchViewController.strings:8`).

What the page does (`CYLSearchExampleViewController.swift`, 250 lines):
- `CYLSearchExampleDataSource` (lines 20-47): 40 localized strings from the core's string `sample.result`; filters case-insensitively; `reload(completion:)` calls back with `nil` after 0.4 s on the main queue. It is both `CYLSearchViewDataSource` and `CYLSearchExampleRefreshing`.
- `CYLSearchExampleViewController` is a `UITableViewController` (plain), with `CYLSearchBarViewDelegate` and `CYLTableViewPlaceHolderDelegate`.
- The search field is the core's `CYLSearchBarView` embedded in the navigation bar (`searchBar.embedInNavigationBar(of: self)`, from `viewDidLoad` and again in `viewWillAppear` while `navigationItem.titleView !== searchBar`). `edgesForExtendedLayout.remove(.top)` keeps the list below the bar ("a search bar never covers a view").
- Pull to refresh goes only through the core: `CYLSearchView.setRefreshHandler(_:for:)` and `CYLSearchView.endRefreshing(in:)` (lines 152-180). The handler captures the page and the table weakly; every path ends the refresh (page gone, success, error), and an error shows an alert titled with core string `refresh.error`. This is the "refresh callbacks must not retain the controller and must always stop the refresh" rule of `docs/instructions/issue-1317.md` (checked in source).
- Empty state: `makePlaceHolderView()` returns `CYLPlaceholderView(style: .noResults, message: .noResults)`; `enableScrollWhenPlaceHolderViewShowing()` is `true`; the table is reloaded with `tableView.cylReloadData()` (CYLTableViewPlaceHolder).
- "Overlay" button (the table header): `overlaySearchView.showSearch(in: navigationController ?? self, animated: true)` with the same data source, `showsEmptyResultsPlaceholder`, `scrimColor` black 0.4 and `highlightsResultMatches`.
- Tab root only: `pushesOnTap` and `onFirstLevelTap` push `CYLSearchSecondLevelViewController`.
- Accessibility identifiers for tests: `CYLSearchResultsField`, `CYLSearchOverlayButton`, `CYLSearchEmptyState`.

Differences from the old text (checked in source):
- The reproduction no longer uses `UISearchController` and has NO "Repro: OFF/ON" toggle and no `navigationItem.hidesSearchBarWhenScrolling` switch. A grep of `CYLSearchExample/` for `Repro`, `repro.` and `UISearchController` found nothing (only comments elsewhere). The strings `repro.on` and `repro.off` still exist in `Resources/CYLSearchViewController.bundle/en.lproj/CYLSearchViewController.strings` (lines 19-20) and are unused by the example (unverified for other platforms, which may still use them).
- Stale text that still describes the old design (checked in source): `README.md` lines 119-134 ("The app demonstrates `UISearchController` in a navigation item's search bar ... Tap **Repro: OFF**"), `README.md` lines 262-274 (example "owns ... reproduction switch"; "tap **Repro: OFF**"), `docs/instructions/issue-1317.md` (talks about `UISearchController`, `CYLRefreshNormalHeader`, `hidesSearchBarWhenScrolling = NO`), and the intro of `CYLSearchViewController/instructions.md`, which also says the folder holds `it_is_effect_show__SearchBar.gif` (that file is not in the folder; the README links the GIF in a separate image repository). The old notes already flagged this (`docs-knowledge/F-rules-skills-readmes-part2.md` item 5); it is still not fixed at e2b43c20.
- The other `UISearchController` issue repros are rows 9-12 of the Examples menu: navigation item (#1229), bar in a view (#1251), short list (#1160, #1207), collection view (#1313), all built with the core's `CYLSearchController` wrapper (`install(in:)`, `installSearchBar(asHeaderOf:)`), not the system class, per their header comments.

## 6. The Discover demo

Entry: tab `discover` -> `CYLSuggestionDemoPages.discoverViewController()` -> `CYLSearchDiscoverEntryViewController` (an inset-grouped table with one row "Discover" and a first-level search bar with a camera item; tap on the bar, the search button or the row pushes `CYLSearchDiscoverViewController`, so Discover is always second-level with a back button).

`CYLSearchDiscoverViewController.swift` (649 lines):
- Copied from CollectionViewClassifyMenu's `CYLMenuExample` (commit e550a01, per the header). Two `CYLTagListView`s: `recentList` (fold control `.tail`, content `.icon`, `defaultVisibleRows = 2`, header accessory = trash button) and `discoverList` (`CYLMenuStyle.gridStyle(itemsPerRow: 2)`, the core's More button refreshes topics; `CYLSearchTagListHeader.applyRefreshIcon(to:)`).
- Search bar: `CYLSearchBarView` with `applyNavigationFieldStyle()`, `focusesOnAppear = true`, a camera `CYLSearchBarItem.iconItem` with a Lottie `animationURL` (`CYLSearchDiscover.bundle/search_camera.json`, `animationLoops = false`, `animationSpeed = 1`), the core's default search button (`searchButtonHandler`), `embedInNavigationBar(of:)` in `layOut()`.
- Playback controls row below the lists: loop switch, speed slider 0.25-3x, "Play again" (`restartAnimation()`).
- Mic button with long-press gesture (`holdToAsk`) only changes a hint label and posts VoiceOver announcements; the camera tap shows an "unavailable" alert. No real voice or image search.
- Accessibility: Large Content Viewer interaction, announcements, dark/contrast-aware layer colors (`updateLayerColors`, observed via `darkerSystemColorsStatusDidChangeNotification`).
- Data: `CYLSearchDiscoverData.swift` (121 lines) decodes `CYLSearchDiscover.bundle/<lang>.lproj/search-discover.json` (`version`, `discoverCount` 6, `recentSearches`, `discover` topics with optional `icon: "hot"`); `pageCount = discover.count / discoverCount`; `nextPage(after:)` cycles. The header comment names `scripts/sync-discover-data.py --check` (a script outside this area; unverified that it exists at this commit). `CYLSearchDiscoverLocalization.stringsBundle` picks the `.lproj` by `Locale.preferredLanguages`, falling back to `en`. `cylDiscoverText(_:_:)` is the lookup used by other files too (`CYLSearchSecondLevelViewController`).
- Recent-search behavior: `search(for:)` trims, moves the query to the front of `recentSource.searches`, reloads, announces; nothing is persisted (in memory only, unverified for persistence beyond the view controller lifetime: the data struct is re-read each time).
- unverified lead: `CYLSearchDiscoverViewController.init` has a default argument built from `try? CYLSearchDiscoverData.bundled()`, silently falling back to empty data if the bundle is missing, so a missing resource shows an empty page without an error.

## 7. File-by-file map

Line counts from `wc -l`; "read" = lines read in full (all files read in full; exceptions noted).

### `CYLSearchExample/` Swift files (33)

| File | Lines (read) | Role and key types |
|:---|:---|:---|
| `CYLSearchExampleAppDelegate.swift` | 177 (177) | `@main` app delegate; `cylSearchTabTitle(_:)`; `rootViewController()`, `tabBarControllerForIconSource()`, `tabBarController(jsonFile:)`, `registerPages(_:)`, navigation helpers |
| `CYLSearchExampleSceneDelegate.swift` | 28 (28) | scene delegate creating the window |
| `CYLSearchExampleViewController.swift` | 250 (250) | Issue 1317 page: `CYLSearchExampleDataSource`, `CYLSearchExampleRefreshing`, `CYLSearchExampleViewController` |
| `CYLSearchDemoMenuViewController.swift` | 647 (647) | Examples menu (13 rows), `CYLSVGADemoHeaderView`, `CYLDemoGradientView` (gradient with two moving waves, honors Reduce Motion), `CYLDemoAppearance` (Liquid Glass or flat), `CYLDemoTagListViewController` (sectioned `CYLTagListView`), `CYLSearchPlaceholderGalleryViewController`, `CYLSearchSecondLevelViewController`, `cylInstallFirstLevelSearchBar` |
| `CYLSearchDiscoverViewController.swift` | 649 (649) | Discover page, `CYLRecentSearchSource`, `CYLDiscoverSource`, `CYLAskBackgroundView`, `CYLSearchDiscoverEntryViewController` |
| `CYLSearchDiscoverData.swift` | 121 (121) | discover data model and localization helpers |
| `CYLSuggestionDemoPages.swift` | 31 (31) | `tagStyleViewController()` (MaterialSearchView samples with `.tags` suggestions, keyboard down) and `discoverViewController()` |
| `CYLSearchBarDemoViewController.swift` | 110 (110) | plus page: bar with Cancel, camera accessory, two badged items (CYLBadge) |
| `CYLSearchPortsViewController.swift` | 83 (83) | `cylDemoText`, `CYLSnackbar`, tag list of the five ported libraries |
| `CYLLapismSearchViewController.swift` | 108 (108) | port of lapism/search |
| `CYLMaterialSearchMenuViewController.swift` | 318 (318) | port of MiguelCatalan/MaterialSearchView: six samples, `CYLSpeechRecognizer` (Speech framework, 5 s) |
| `CYLYechaoaSearchViewController.swift` | 68 (68) | port of yechaoa/MaterialDesign `SearchViewActivity` (iconified bar in a bar button item) |
| `CYLRevealSearchViewController.swift` | 57 (57) | port of android-cjj/MaterialSearchView (circular reveal) |
| `CYLMultiSearchDemoViewController.swift` | 74 (74) | port of iammert/MultiSearchView (`mode = .multiple`, event log) |
| `CYLOriginalSearchDemoViewController.swift` | 194 (194) | the original README GIF demo rebuilt on `CYLSearchView` (Ken Burns sky, history with `.userDefaults` cache named `CYLOriginalDemo`) |
| `CYLKenBurnsView.swift` | 73 (73) | zoom/drift animation, off with Reduce Motion |
| `CYLSearchBarStylesViewController.swift` | 159 (159) | replica of QMUI QDSearchBarViewController |
| `CYLSearchControllerDemoViewController.swift` | 98 (98) | replica of QMUI QDSearchViewController; `keywords`, `suggestions`, `historyName` |
| `CYLSearchNavigationItemDemoViewController.swift` | 74 (74) | issue #1229 |
| `CYLSearchBarInViewDemoViewController.swift` | 97 (97) | issue #1251 |
| `CYLSearchShortListDemoViewController.swift` | 55 (55) | issues #1160, #1207 |
| `CYLSearchCollectionViewDemoViewController.swift` | 161 (161) | issue #1313, `CYLSearchBarContainerView` |
| `CYLSVGADemoTagButton.swift` | 94 (94) | `CYLSVGADemoTagButton`, `CYLAnimationEngineDemoViewController` (Lottie, GIF, Rive sample files found by scanning the app bundle) |
| `CYLSVGASwiftUIDemo.swift` | 56 (56) | SwiftUI host of the SVGA tab bar (`UIViewControllerRepresentable`) |
| `CYLContactTagStore.swift` | 400 (400) | tag model/store, JSON data, localization, `CYLContactTagsDemo` entry |
| `CYLContactTagEditorViewController.swift` | 911 (911, read in two pages) | "Edit Tags" sheet: sections recent/mine/results, manage mode, rename via editing bar, cache and simulated sync |
| `CYLContactRemarkViewController.swift` | 236 (236) | "Edit Remarks" screen presenting the editor as a page sheet (custom detent 78 % on iOS 16+) |
| `CYLContactListViewController.swift` | 95 (95) | contacts of a tag, placeholder when none |
| `CYLContactTagServer.swift` | 125 (125) | simulated server (`CYLTagListRemoteSource`), 5 s latency, HUD |

Other files in `CYLSearchExample/`: `Info.plist` 34 (34); `instructions.md` 39 (39, folder rules: says "local CocoaPods dependencies" and "Podfile remain at the repository root", both stale, see section 9); `CYLSearchExample.base` (Obsidian base view, 168 bytes; ignored by git via `*.base`, but present in the checkout, read via `cat`); `CYLTabBarConfiguration.json` 30 (30), `CYLTabBarConfiguration_svga.json` 55 (55), `CYLTabBarConfiguration_svga_swiftui.json` 55 (55); `SVGA/NOTICE.md` 15 (15); `Packages/ExampleDependencies/Package.swift` 16 (16) and `.../ExampleDependencies.swift` 1 (1).

### Bundles (text content sampled, binary assets listed by name only)

- `CYLSearchTabs.bundle/<en|zh-Hans|zh-Hant|ja>.lproj/CYLSearchTabs.strings` (26 lines each; English file read in full, the other three have equal length, not read line by line): tab titles `tab.*`, SVGA demo, style switch and badge item strings.
- `CYLOriginalDemo.bundle/<lang>.lproj/CYLOriginalDemo.strings` (9 lines each; English read) and `CYLOriginalDemo.bundle/clouds-1.png` (binary, the sky).
- `CYLSearchDiscover.bundle/<lang>.lproj/` each with `CYLSearchDiscover.strings` (22 lines; English read), `search-discover.json` (95 lines; head read: comment, version 1, `discoverCount` 6, recent searches, topics), `discover-hot.png`, `discover-hot@2x.png`, `discover-hot@3x.png` (binary); plus `CYLSearchDiscover.bundle/search_camera.json` (one-line Lottie, name `cyl-search-camera`, 36x36, 60 frames at 30 fps; head read).
- `CYLContactTags.bundle/<lang>.lproj/CYLContactTags.strings` (39 lines; English read) and `contact-tags.json` (403 lines; head read: version 2, tags with ids `t01...`).
- `SVGA/tab_activity.svga`, `tab_chat.svga`, `tab_home.svga`, `tab_list.svga`, `tab_profile.svga`, `tab_search.svga`: binary, skipped (copies from a third-party Apache-2.0 repository per `SVGA/NOTICE.md`; the notice itself says the icons "look like they were taken from a shipping app" and their original author is not named; the notice suggests replacing them if the origin is disputed: a licensing lead).

### `CYLSearchExample.xcodeproj/`

`project.pbxproj` 806 lines (read in two pages, 397 + 409 = all), `xcshareddata/xcschemes/CYLSearchExample.xcscheme` 111, `project.xcworkspace/xcshareddata/swiftpm/Package.resolved` 78. Notes in section 4.

### `CYLSearchViewController/` (shared resources only, no source)

- `CYLLaunchScreen.storyboard` 39 lines (read): one full-screen aspect-fill image view `CYLLaunchImage` on an orange background (sRGB 0.99, 0.76, 0.42); iPhone 6.12" canvas.
- `instructions.md` 11 lines (read), `CYLSearchViewController.base` (Obsidian view, 179 bytes, read).
- `Images.xcassets/`: 10 sets (names in section 4) with PNG files; PNGs and `Contents.json` skipped (binary; `Contents.json` of AppIcon 153 lines, others about 13-23 lines each, not read). Large files by line count only because they are binary: `Icon-1024.png`, `CYLLaunchImage.png`, `clouds-1.png` (also an asset in `image3.imageset`) and `CYLTabBar.png`.

### `Examples/` (SPM-only apps)

| Path | Lines | Role |
|:---|:---|:---|
| `Examples/CYLSearchSPM/generate.rb` | 77 | regenerates `CYLSearchSPM.xcodeproj` with the `xcodeproj` gem; env `CYL_CORE=local|remote`, `CYL_CORE_VERSION`, `CYL_GRAPH=full`, `CYL_DEALLOC_LOCAL`, `CYL_PLACEHOLDER_LOCAL`, `CYL_TABBAR_LOCAL`; app id `com.cyl.CYLSearchSPM`, iOS 15.0, iPhone only |
| `Examples/CYLSearchSPM/App/AppDelegate.swift` | 137 | smallest app on the core: `AppDelegate`, `SceneDelegate`, `SearchPageViewController` (bar, image `CYLSearchEmpty`, label), launch arguments `-CYLTags` (search view with 8 tag suggestions) and `-CYLSelfCheck` (checks every image and every string key of the core bundle for en, zh-Hans, ja via `Bundle.module`; prints `CYLSPM-SELFCHECK ...` and exits 0 or 1) |
| `Examples/CYLSearchSPM/.gitignore` | 1 | ignores the generated project |
| `Examples/CYLTabBarSPM/generate.rb` | 39 | regenerates `CYLTabBarSPM.xcodeproj`; pins `VERSION = '1.100.6'` of `CYLTabBarController-Swift`; products `CYLTabBarController`, `CYLBadge` |
| `Examples/CYLTabBarSPM/App/AppDelegate.swift` | 82 | 3-tab `CYLTabBarController` built with the code initializer `CYLTabBarController(viewControllers:tabBarItemsAttributes:imageInsets:titlePositionAdjustment:context:)`, a badge on tab 2 |
| `Examples/CYLTabBarSPM/CYLTabBarSPM.xcodeproj/project.pbxproj` | 362 (130 read in full, rest checked with grep for settings, versions and URLs) | generated; iOS 15.0, Swift 5.0, `com.cyl.CYLTabBarSPM`, package `from 1.100.6` |
| `.../xcshareddata/xcschemes/CYLTabBarSPM.xcscheme` | 87 (30 read, rest grep) | single-target scheme, no tests |
| `.../project.xcworkspace/xcshareddata/swiftpm/Package.resolved` | 33 (read) | pins CYLDeallocBlockExecutor-Swift 1.4.0, CYLTabBarController-Swift 1.100.6, lottie-spm 4.6.1 |

`Examples/CYLSearchSPM/CYLSearchSPM.xcodeproj` is not committed (ignored); only the generator is. `Examples/CYLTabBarSPM/CYLTabBarSPM.xcodeproj` is committed.

Lines-read check: every source file above was read to its last line, in one pass except where noted; the Obsidian `.base` files and `.gitignore` were read with `cat`.

## 8. Data flow, threading, lifecycle

- Startup: `main` (from `@main`) -> scene connects -> scene delegate -> `rootViewController()` -> `registerPages` -> JSON/config -> `CYLTabBarController`. Pages are created lazily by the registry provider closures (the tab bar library decides when; unverified).
- All UI code assumes the main thread. `CYLContactTagServer` uses `DispatchQueue.main.asyncAfter` for its simulated latency; `CYLSpeechRecognizer.recognize` hops to the main queue. `CYLSearchExampleDataSource.reload` calls its completion on the main queue.
- Persistence: contact tags use the tab list's `CYLTagListStore` database policy (name `CYLContactTags`) plus a sandbox JSON file for the server copy (`CYLContactTagsServer`); the original demo history uses `UserDefaults` (cache name `CYLOriginalDemo`); the Material samples use a database cache named `MaterialSearchView`; the Search controller demo history is a `userDefaults` cache `CYLSearchControllerDemo`. Preference state: `CYLDemoFlatStyle`, `CYLDemoTabIconSource`.
- Appearance switch: `CYLDemoAppearance.usesLiquidGlass` is read on each construction; the Examples header's "Style" button flips `CYLDemoFlatStyle` and rebuilds the whole root (`rebuildRoot`). `CYLSearchTagListStyle.tagBackgroundStyle` is set once in `rootViewController()` (line 42) from the same flag.
- `CYLDemoGradientView.allowsMotion` is false under XCTest (`XCTestConfigurationFilePath` present) so tests do not depend on running animations.
- Retention rules shown by the code: `CYLSearchNavigationItemDemoViewController` holds the `CYLSearchController` weakly because `install(in:)` retains it; the other issue demos and the controller demo hold it strongly.

## 9. Open leads and suspicious spots (all unverified unless stated)

1. checked in source: the README Issue 1317 section and the Example app section still describe a `UISearchController` and a "Repro: OFF/ON" button that the code no longer has (section 5). Same for `docs/instructions/issue-1317.md` and `CYLSearchViewController/instructions.md`.
2. checked in source: `CYLSearchExample/instructions.md` says to integrate the search component and a placeholder library "as local CocoaPods dependencies" and that "The Xcode project and Podfile remain at the repository root"; there is no Podfile and the project uses Swift packages (remote mirrors plus a local root package). `CYLSVGADemoTagButton.swift` header comment also mentions "the example's Podfile" and `CYLSearchDemoMenuViewController.m` (Objective-C era); its class doc says the SVGA engine subspec `CYLAnimatedItem/SVGA` is added by the Podfile, while the current mechanism is the `SVGA` trait of `ExampleDependencies`. `CYLSuggestionDemoPages.swift` header says "for the Objective-C app delegate". `CYLContactTagStore.swift` says "Objective-C Examples menu (row 6)" although the row index is 5 (row 6 is the original demo). The code comment in `CYLSearchDemoMenuViewController.swift:506-513` numbers rows loosely ("fifth", "sixth"...) against 0-based `case` values.
3. checked in source: README says the example's root tab bar has "Search, Examples and a plus button" (README line 309-311); the configuration actually has four tabs (search, examples, tagStyle, discover) plus the plus button.
4. checked in source: README example text names `scripts/ci-build-example.sh`; not read (outside this area).
5. The README SPM text says `from: "1.100.2"` and `traits: ["Lottie"]` for apps; the example uses 1.100.6 with Lottie, Rive and SVGA. SVGA needs mirror 1.100.3 or newer per README line 165. Consistent, but the minimum in the example project (1.100.6) is what is exercised.
6. The plus page may show two search bars: `registerPages` wraps `CYLSearchBarDemoViewController` with `navigationController(root:placeholder:)`, which calls `cylInstallFirstLevelSearchBar` (a whole bar in the navigation bar), and the controller itself also adds its own in-page `CYLSearchBarView` (`embedsInNavigationBar = false`, `CYLSearchBarDemoViewController.swift:57`). unverified whether this is intended (the first-level bar is "the whole bar, a tap pushes the second-level page"); worth a look at a screenshot.
7. `CYLContactTagEditorViewController.clearRecent()` is `@objc private` and still referenced? It is only defined and reachable through `menu(_:didTapClearButtonInSection:)` (line 897); not dead. No finding.
8. The `Foundation.framework` references name `iPhoneOS26.0.sdk`; `README.md` says the Xcode/SDK used for screenshots are 27.2 and the example assumes iOS 27 scene rules. unverified whether the project builds on Xcode below 27 (the scene comment claims iOS 27 requires scenes).
9. `TARGETED_DEVICE_FAMILY = "1,2"` plus portrait-only `UISupportedInterfaceOrientations`: iPad is supported by the target but the plist has no iPad orientation keys. unverified effect (Xcode normally warns about iPad multitasking orientations).
10. `CYLSearchExample.xcodeproj` `knownRegions` lists only `en` and `Base`, so the system language selection of the main bundle is driven by `CFBundleLocalizations` only; the `.bundle` lookups use `Bundle.preferredLocalizations(from:forPreferences:)` against `Locale.preferredLanguages` (the system list, not the per-app language set in Settings; unverified difference).
11. `CYLSearchDiscoverViewController` fallback to an empty data set when the JSON is missing; and `cylSearchTabTitle` returns the key when the bundle is missing (silent). Both are by design but hide packaging mistakes.
12. `SVGA/NOTICE.md`: the origin and licence of the six `.svga` files is uncertain by the notice's own words (licensing lead for the maintainer).
13. `CYLSearchExampleSceneDelegate` registers via `UISceneDelegateClassName` only; no `application(_:configurationForConnecting:)` (unlike the two SPM sample apps, which implement it in code). Two integration styles exist side by side; either should work (unverified).

## 10. Tests that cover this area (not read here; from `project.pbxproj` and file names)

`CYLSearchExampleTests/` (18 entries in the test target): `CYLSearchExampleSearchTests`, `CYLSearchExampleSearchBarTests` (1494 lines), `CYLSearchExampleContactTagsTests`, `CYLSearchExampleCacheFocusItemTests`, `CYLSearchExampleParityTests`, `CYLSearchReverseParityTests`, `CYLSearchIssueScenarioTests` (the issue demos), `CYLSearchControllerDemoTests`, `CYLSearchControllerSwipeTests`, `CYLSearchControllerLaunchViewTests`, `CYLSearchControllerLifecycleTests`, `CYLSearchTableViewControllerTests`, `CYLSearchWebSupportTests`, `CYLSearchAPIFenceTests`, `CYLSearchCancelIconLayoutTests`, `CYLSearchCoreObjectiveCSmokeTests.m`, plus support files. Accessibility identifiers set by the example (for example `CYLSearchResultsField`, `CYLSearchOverlayButton`, `CYLSearchEmptyState`, `CYLDemoRow<n>`, `CYLSearchDiscoverField`, `CYLContactTagsList`) are the hooks UI/unit tests use (names only; tests not read). The SPM sample apps have no tests; `-CYLSelfCheck` is their resource check (`scripts/ci-spm.sh` runs it per README, script not read).

## 11. Hand-off lines for skills this reader does not own

- `docs/skills/cyl-search-integration/SKILL.md` and `.agents/skills/cyl-tabbar-integration/SKILL.md`: example integration facts (checked in source) at `CYLSearchExample/Packages/ExampleDependencies/Package.swift:8-12` (traits `["Lottie","Rive","SVGA"]`, `from: "1.100.6"`, tools 6.1, iOS 15), `CYLSearchExample.xcodeproj/project.pbxproj` (local package `.` plus three remote mirrors, minimums 1.100.6, 2.0.4, 1.0.1; deployment 15.0), `CYLSearchExample/CYLSearchExampleAppDelegate.swift:40` (register pages before creating the controller) and `:122-133` (config JSON plus code-injected style type).
- `.agents/skills/cyl-tabbar-integration/SKILL.md` (and any skill that mentions the Issue 1317 page): the "Search and refresh" page uses no `UISearchController` and no Repro toggle (checked in source, `CYLSearchExample/CYLSearchExampleViewController.swift`; zero grep hits for `Repro` and `UISearchController` in `CYLSearchExample/`).
- Whoever owns `README.md`, `docs/instructions/issue-1317.md`, `CYLSearchViewController/instructions.md`, `CYLSearchExample/instructions.md`: stale statements listed in section 9, items 1-3.
