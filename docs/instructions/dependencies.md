# Sub-repositories and CYLTabBarController (tag: `dependencies`)

Details of the `dependencies` tag of [AGENTS.md](../../AGENTS.md) and [instructions.md](../../instructions.md). Moved here unchanged on 2026-11-22 (the instruction files keep a short summary per tag); where `AGENTS.md` and `instructions.md` worded a section differently, both wordings are kept. Code wins over the text, as before.

## CYLTabBarController

This project integrates CYLTabBarController by default. Rules adapted from
CYLTabBarController's `AGENTS.md` and `cyl-*` skills at its latest commit
(`caf3c92`, branch `feat/cross-platform-components`, 2026-11-11); see
`docs/CYLTabBarController-Integration.md` for the source and the status.

- **Default integration in the example layer.** Unless a task says otherwise,
  every `CYLTabBarController` in the example (`CYLSearchExample/`) is created
  from a **local configuration file** in the app bundle, and has a **plus
  button with a plus child view controller**. Never write tabs, the plus
  button or a `CYLPlusButton` subclass only in code for the default demo.
  - The file (for example `CYLSearchExample/CYLTabBarConfiguration.json`) holds
    `CYLTabBarControllerTabBarItemsAttributes` (an even number of tabs, each
    with `CYLTabBarItemIdentifier` / `CYLTabBarItemPageIdentifier`) and
    `CYLTabBarControllerPlusButton` with `CYLTabBarItemTitle`,
    `CYLTabBarItemImage` and `CYLTabBarItemPageIdentifier`. The page found for
    the plus button's page ID becomes the plus child view controller.
  - Register a page provider for every page ID in
    `CYLTabBarPageRegistry.sharedRegistry` (or a registry passed as
    `CYLTabBarControllerPageRegistry`), then create the controller with
    `+[CYLTabBarController tabBarControllerWithConfigurationFile:error:]`.
    Handle the error: never leave the window without a root view controller.
  - Plus button taps that need code use `CYLTabBarControllerPlusButtonAction`
    (code only); read the configuration with
    `+configurationWithContentsOfFile:error:` and add the action before
    `-initWithConfiguration:`.
  - Full recipe: the `cyl-tabbar-integration` skill. Plus button limits: the
    `cyl-plus-button` skill.
- **Depend on the latest commit, through CocoaPods.** Before every build, run
  `scripts/latest-cyl-commit.sh --podfile`; it prints the newest commit on any
  branch by commit timestamp. Put that line into the Podfile:
  `pod 'CYLTabBarController', :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => '<sha>'`.
  Never a version number, branch or tag. Run `pod install`, then build. Name
  the commit (sha, date, branch) in the report; if it cannot be fetched, say
  so and keep the sha already in the Podfile.
  Exception: A pull request branch that is already merged into the newest branch does not count, even when it gets a newer commit afterwards: pin the newest branch's tip, and move once that newer commit is merged there (owner's decision, 2026-11-17: `9a54e26`, the merge of PR #814 into PR #788, not `47aec88`). CYLSearchViewController and CollectionViewClassifyMenu pin the same commit.
- **Imports.** The example imports only
  `#import <CYLTabBarController/CYLTabBarController.h>`, like the other pods'
  umbrella headers.
- **Search inside tabs.** A tab page that shows search embeds its view
  controller in a `UINavigationController`, so
  `navigationItem.searchController` and the Issue #1317 workaround keep
  working. Do not put the search bar on the tab bar controller itself.
- **Reading CYLTabBarController docs.** Its `docs/` and comments are
  bilingual: read the `[EN]` part and skip the `[CN]` part; in a
  `中文 | English` table read the right column. Code wins over `docs/`, and
  `docs/` over `README.md`.
- **Accessibility.** Tabs, the plus button, badges and every control in the
  example have meaningful accessibility labels; tests find elements by label
  or identifier before coordinates.
- **Clean builds.** Build into an empty derived data folder after a
  dependency change, so the app does not run stale pod code.

- **Raised plus button.** Example layer, raised plus button: when an example demonstrates a plus button, always prefer the raised effect, where the top of the plus button rises above the top edge of the tab bar (for example `CYLPlusButtonCenterYMultiplier` below 0.5 with a button taller than half the bar, or `CYLPlusButtonCenterYOffset`); keep it fully tappable (`touchableRect`) and never let it cover the page content above the bar.

## CYLTabBarController (instructions.md wording)

Adapted from CYLTabBarController's instruction files at its latest commit
(`caf3c92`, branch `feat/cross-platform-components`). Details and the status
(the example integration is done): `docs/CYLTabBarController-Integration.md`.

- Pin: the newest commit on any branch, by timestamp. A pull request branch that is already merged into the newest branch does not count, even when it gets a newer commit afterwards: pin the newest branch's tip, and move once that newer commit is merged there (owner's decision, 2026-11-17: `9a54e26`, the merge of PR #814 into PR #788, not `47aec88`). CYLSearchViewController and CollectionViewClassifyMenu pin the same commit.

- This project integrates CYLTabBarController by default. Unless a task says
  otherwise, every `CYLTabBarController` in the example layer:
  1. is created from a local configuration file shipped in the app bundle,
     with `+[CYLTabBarController tabBarControllerWithConfigurationFile:error:]`;
  2. has a plus button declared in that file under
     `CYLTabBarControllerPlusButton`, whose `CYLTabBarItemPageIdentifier`
     resolves to the plus child view controller;
  3. gets its pages from providers registered in `CYLTabBarPageRegistry` for
     each `CYLTabBarItemPageIdentifier`, not from a hard-coded array.
- Keep an even number of normal tabs so the plus button sits in the middle;
  set `CYLPlusButtonIndexInTabBar` otherwise. The plus button is not counted
  in the tab items.
- Give the plus button a title when titles are aligned with the tab titles.
- Depend on the newest CYLTabBarController commit on any branch:
  `scripts/latest-cyl-commit.sh --podfile` prints the Podfile line
  (`:git => …, :commit => '<sha>'`). Refresh it before every build; never use
  a version number, branch or tag.
- Import only `<CYLTabBarController/CYLTabBarController.h>`.
- Put search pages inside a `UINavigationController` tab so the
  navigation-item search controller and its Issue #1317 workaround still
  apply.
- Example layer, raised plus button: when an example demonstrates a plus button, always prefer the raised effect, where the top of the plus button rises above the top edge of the tab bar (for example `CYLPlusButtonCenterYMultiplier` below 0.5 with a button taller than half the bar, or `CYLPlusButtonCenterYOffset`); keep it fully tappable (`touchableRect`) and never let it cover the page content above the bar.
- Follow the `cyl-tabbar-integration` and `cyl-plus-button` skills.

## Sub-repositories (CollectionViewClassifyMenu, CYLTableViewPlaceHolder)

Sibling projects in the same local folder (`../<Name>`) that this library uses are sub-repositories. The rules were
set for CollectionViewClassifyMenu (the tag-view suggestion style, `docs/tag-view-suggestions.md`) and apply to every
sub-repository:

- **Dependency.** iOS: through the sub-repository's root podspec, as a sub-dependency of this pod (podspec
  `s.dependency`, Podfile `:git` + `:commit`). Android and the other platforms: through their package manager by
  commit; when that is not possible, the build checks out that commit and builds the module from source
  (`android/merged/settings.gradle.kts`, `pinnedCheckout`).
- **Newest commit.** Pin the newest commit on any branch (`git fetch` then `git log --remotes -1`); it may not be on
  `main` or `master`. A local path is allowed only while developing: remove it before committing and commit the
  commit-based dependency.
- **Core first.** Add the feature to this library's core with an enum or a parameter that chooses it. When the
  sub-repository lacks an interface, add it there, commit and push it there, then update this repository's pinned
  commit and continue.
- **Example.** The example shows every style the option offers; it passes only data, style parameters and click
  handling.

CollectionViewClassifyMenu shows the suggestions under the search bar as tags instead of a list
(`CYLSearchSuggestionStyle`; Android done, iOS `TODO` in `docs/tag-view-suggestions.md`).

CYLTableViewPlaceHolder is integrated as a sub-repository under all the requirements above. Requirement: when a search
has no results (the content is empty), show CYLTableViewPlaceHolder's empty-content placeholder style. This applies to
every platform: iOS, Android, React Native, Flutter, HarmonyOS and mini programs. CYLTableViewPlaceHolder is the
placeholder sub-dependency: `CYLSearchView` shows its `CYLPlaceholderView` / `CYLPlaceholderStackView` for empty
results and empty suggestions, and wraps its pull-to-refresh header in the refresh API; every platform pins the
same commit, `62e40c0` (its newest commit, on `CYLAnimatedItem`). Status: done on iOS, Android, HarmonyOS, the mini program, React Native and Flutter. Tracked in `docs/sub-repositories.md` and `docs/search-core-merge.md`. Use
the `cyl-sub-repositories` skill.

### Pins on Android, HarmonyOS, the mini program, Flutter and React Native (2026-11-30)

The shared commit named above (`62e40c0`) is history. Current pins of these platforms (task log, CYLBadge repin):

- CYLTabBarController `e7bb672ede94742794ad52b208f812d6befbbb7f` (with its `cylbadge` and `cylutils` modules).
- CollectionViewClassifyMenu `fd5b804a47283b67f40fc2428d7dcdd8352b8b25`.
- CYLTableViewPlaceHolder: Android and HarmonyOS `3c196dd919bcb71f74bf4b75ff02a731873b283a`, the iOS commit. Its Android
  `:placeholder` depends on `io.github.chenyilong:cyltabbarcontroller-badge` (substitute it with `:cylbadge` in every
  host build); its HarmonyOS `cylplaceholder` depends on `cylbadge`. The mini program stays on
  `f4cf978567e43288b44f6ddc266510fa837a0e72` (its badge is not migrated there): a known exception to "every platform
  pins the same commit".
- iOS (root `Podfile`, the Flutter and React Native iOS examples), 2026-11-30: CYLTableViewPlaceHolder
  `3c196dd919bcb71f74bf4b75ff02a731873b283a` (default placeholder icons in the label color, one color
  `CYLPlaceholderEmpty.json`). Android and HarmonyOS moved to the same commit later that day (the owner's decision).
  Open: their library code does not have the iOS color change yet, so their static template icons still default to the
  accent color (reported by the library's Windows session: no port commit exists). Its pull request
  (CYLTableViewPlaceHolder 31) was not merged on that day.
- iOS, 2026-12-01 (replaces, for iOS only, the two CYLTabBarController and CollectionViewClassifyMenu pins above):
  CYLTabBarController `e46479509771b006e291576fafeb70288a8ba521` and CollectionViewClassifyMenu
  `5d40c0c7740d127c406ef94366faaa54f893dba0` in the root, Flutter and React Native iOS `Podfile`s, the Flutter example
  `pubspec.yaml` and `cyl.tabbar.ios.commit`.
- Android, HarmonyOS, the mini program and the Flutter and React Native Android hosts, 2026-12-01 (the owner's
  decision): the same two commits as iOS, so the first two bullets above are history. At this pair every badge is
  CYLBadge's; ClassifyMenu removed `CYLBadgeDrawable`, the tag button's own badge settings and the mini program's
  `cyl-tag-cloud` (`cyl-tag-list` takes its flat tags). CYLBadge has no picture badge on Android: the "hot" tag shows
  a text badge there until it has one.

- 2026-12-01, later: every platform moved from the pair above to CYLTabBarController
  `a707c1ff6a1de085c3288a83ee9be5234c5bcdc2` and CollectionViewClassifyMenu `f862e7407a046cbb7619bdcc004f35ddab450f48`
  (iOS first, then Android, HarmonyOS, the mini program and the Flutter and React Native Android hosts). The pinned tab
  bar draws clearer Liquid Glass with brighter edges by default. The React Native iOS `Podfile` follows
  `cyl.tabbar.ios.commit` and is the macOS session's; it moved to the same pair later that day.

- 2026-12-02: after the CYLTabBarController history rewrite every manifest of this repository names
  `09e923ae40b684ad41b21622d07c9f3ace01a705`, the head of its `feat/harmony-animated-item-engines`; the old pins can no longer
  be fetched. Since later that day CollectionViewClassifyMenu `f92e79e1f2917b294e83c6a8ffc38eebb52a487f` (its `feat/harmony`, which
  names `09e923ae`; 20 commits after `f862e740`, none in its iOS library) replaces `f862e740` in every manifest.

- Current (checked 2026-12-10; the bullets above are history): Android, the mini program and the Flutter and React Native Android
  hosts pin CYLTabBarController `ca4caa27e03347702916fb1f684b21394d123c52` (tag 1.101.1, new package names) and
  CollectionViewClassifyMenu `c8e913ff57d8039f0d9ef1aac4b5f38bb0609f8d` (its `master` after pull request 73; it bundles that tab bar commit;
  `scripts/check-nonios-pins.sh` compares them; no ClassifyMenu tag bundles 1.101.1 yet, 1.0.5 bundles 1.101.0). HarmonyOS
  alone pins CYLTabBarController `b10d47028f4a5e19f3ba60a362534cfe3fa86a4b` (tag 1.101.2, `cyl.tabbar.harmony.tag`): 1.101.1 does not compile
  there, and ClassifyMenu splits its pins the same way. CYLTableViewPlaceHolder: HarmonyOS
  `7dbe5e1fabb67daa4375a7b03641db1b37cfe18b` (its `master` with the renamed ohpm packages), Android
  `7ec0a0a6e633357b46342aa4404ec25fddea8089` (its `master`, new tab bar names; `97b6093b` asks for the old
  artifact names at 1.101.1, which do not exist), the mini program `8af9bfccd0df55bb14269a1c329a9b9b6ccc110e`. iOS takes released
  versions through Swift Package Manager (CYLTabBarController 1.100.6). Sources: `android/merged/gradle.properties`,
  `harmonyos/oh-package.json5`, `CrossPlatform/wechat-miniprogram-cylsearch/package.json`.
- 2026-12-17: Android, the mini program and the Flutter example move to CYLTabBarController `b10d47028f4a5e19f3ba60a362534cfe3fa86a4b` (tag 1.101.2, the same commit as HarmonyOS), so `cyl.tabbar.harmony.tag` is removed. `scripts/check-nonios-pins.sh` passes online since 2026-12-21 (next entry; before that its merge row P1 failed because CollectionViewClassifyMenu still bundled 1.101.1). The owner chose this on purpose. The iOS tag key (`cyl.tabbar.ios.tag`) is the Mac sessions' and stays 1.101.1.
- 2026-12-12, Android only (docs/web-view-support.md): CYLTableViewPlaceHolder `1b728942a143e0671ae7b54c73c11efd0fce9b40` replaces
  `7ec0a0a6` in `android/merged/gradle.properties` (its branch `feat/webview-support`, draft pull request 82, not on its `master`
  yet: the HUD top bar, the `PageLoadFailed` scenario, `OnEdge` for any content view). Built: `:cylsearch:testDebugUnitTest`.
  The Flutter and React Native Android hosts were not built against it. HarmonyOS (`7dbe5e1f`) and the mini program (`8af9bfcc`) keep
  their pins: the new styles exist on Android only. TODO: move the pin to the merge commit once pull request 82 is merged;
  `cyl.placeholder.maven=0.1.0` on Maven Central lacks the new API, so a published `cyl-search-view-controller` with the coordinator
  needs a new CYLTableViewPlaceHolder release first.
- 2026-12-13, HarmonyOS only (docs/web-view-support.md, "HarmonyOS: re-exports"): `harmonyos/oh-package.json5` names CYLTableViewPlaceHolder
  `5a3224d1d1c7b64ef69945d0d09a1d055668334f` (replaces `7dbe5e1f`; the same branch and pull request 82 as Android's `1b728942`, with the HarmonyOS
  port of the HUD top bar and of `PageLoadFailed`) and CollectionViewClassifyMenu `d2fd13bee3471e157421bbfa9630274a6887fd95` (replaces `c8e913ff`;
  its draft pull request 78: the list title is drawn, close to its board). CYLTabBarController stays `b10d4702`. Android, the mini program
  and the Flutter and React Native hosts keep their pins. TODO: move both to the merge commits once the pull requests are merged.
- 2026-12-13, HarmonyOS only, second move: CollectionViewClassifyMenu `da21687617f3f5cd7b0156d9941638c9a8abe52f` replaces `d2fd13be`
  in `harmonyos/oh-package.json5` (a later commit of the same branch, pull request 78, still unmerged). Checked with
  `bash scripts/ci-platforms.sh harmonyos` (host checks); the HarmonyOS example was not built with hvigor at this pin. Android keeps
  `c8e913ff`.

## Sub-repositories (CollectionViewClassifyMenu, CYLTableViewPlaceHolder) (instructions.md wording)

- A sibling project in the same local folder used by this library is a sub-repository. The requirements set for
  CollectionViewClassifyMenu apply to all of them: iOS depends on its root podspec as a sub-dependency; other
  platforms depend by commit (or build the commit from source); pin the newest commit on any branch; a local path
  only while developing, never committed; add the feature to the core with an enum or a parameter (add missing
  interfaces in the sub-repository, push them, then update the pin); the example shows every style and passes only
  data, style parameters and click handling.
- CollectionViewClassifyMenu: suggestions as tags (`docs/tag-view-suggestions.md`).
- CYLTableViewPlaceHolder is integrated as a sub-repository under all the requirements above: when a search has no
  results, show its empty-content placeholder style, on every platform (iOS, Android, React Native, Flutter,
  HarmonyOS, mini programs). It is the placeholder sub-dependency, pinned at `62e40c0` (its newest commit, on `CYLAnimatedItem`) on every platform:
  `CYLSearchView` shows its `CYLPlaceholderView` scenarios and wraps its pull-to-refresh header. Done on iOS, Android, HarmonyOS, the mini program, React Native and Flutter
  (`docs/sub-repositories.md`). Full rule: `AGENTS.md`, same section; skill `cyl-sub-repositories`.

> 2026-12-04: "Depend on the latest commit" and the Podfile steps no longer apply to the iOS example. It takes released versions through
> Swift Package Manager ([example-demos.md](example-demos.md), "The iOS example and CI use SwiftPM"); `scripts/pod-lint.sh` holds the lint pins.

## Sub-dependencies come from the `-Swift` mirrors (added 2026-12-09)

- Prompt (verbatim and English): `docs/task-log.md`, "examples and sub-dependencies take the thin `-Swift` mirrors; slim the sync
  scripts" (2026-12-09). Reference: CYLTabBarController issue 826.
- iOS (the core and every example): a sibling library comes from its mirror `<Library>-Swift` by version, never from the main
  repository. The mirrors: CYLTabBarController-Swift, CollectionViewClassifyMenu-Swift, CYLTableViewPlaceHolder-Swift,
  CYLDeallocBlockExecutor-Swift, CYLSearchViewController-Swift (`https://github.com/ChenYilong/<name>.git`). Each holds
  `Package.swift`, the iOS sources, LICENSE and README, so a cold SwiftPM download is a few MB instead of a full clone.
- Checked 2026-12-09 on `master` (`4c118b37`), every `.package(url:)` of the repository is a mirror:
  - `Package.swift` (the core): ClassifyMenu-Swift `from: "1.0.1"`, CYLTabBarController-Swift `from: "1.100.2"` (`traits: []`),
    CYLTableViewPlaceHolder-Swift `from: "2.0.0"`, CYLDeallocBlockExecutor-Swift `from: "1.4.0"`.
  - `CYLSearchExample/Packages/ExampleDependencies/Package.swift`: CYLTabBarController-Swift `from: "1.100.6"`.
  - `CrossPlatform/flutter_cylsearch/ios/cyl_search_view_controller/Package.swift`: CYLSearchViewController-Swift,
    CollectionViewClassifyMenu-Swift, CYLTableViewPlaceHolder-Swift.
  - `CrossPlatform/flutter_cylsearch/example/ios/CYLTabBarTraits/Package.swift`: CYLTabBarController-Swift `from: "1.100.6"`.
  - Not yet: the React Native iOS example's `Podfile` (`:git` to the main ClassifyMenu and PlaceHolder repositories; TODO in
    example-demos.md, rule 19).
- Other platforms (Android, HarmonyOS, the mini program, React Native JS, Flutter Dart): no mirror carries their files. Their sync
  scripts fetch only the pinned commit: `git init`, the sparse folders they read, `git fetch --depth 1 --filter=blob:none origin
  <commit>`, checkout. Never `git clone` of the whole repository, never its history (`--filter=blob:none` alone still downloads
  every commit and tree). Scripts: `CrossPlatform/wechat-miniprogram-cylsearch/scripts/sync-example.js`,
  `harmonyos/scripts/sync-sub-repositories.sh`, `android/merged/settings.gradle.kts` (`pinnedCheckout`),
  `CrossPlatform/react-native-cylsearch/example/scripts/fetch-cyltabbar.sh`.
- Package registries (npm, pub.dev, Maven Central, ohpm) are the thin path for those platforms, but they replace the commit pins
  only together with the package rename (draft pull request 42): old and new names are never mixed.
- Known full clone: the Flutter example's tab bar is a pub `git:` dependency (`CrossPlatform/flutter_cylsearch/example/pubspec.yaml`);
  pub always clones the whole repository, and on 2026-12-09 that clone failed (`curl 18 ... early EOF`, `exit code: 128`). Its thin
  replacement is the hosted pub.dev package, in pull request 42.
- Measured 2026-12-09 (this Mac, HTTP/1.1, a cold `example/vendor`): the mini program `npm run sync-example` took more than 900 s with
  `git clone --filter=blob:none` (two runs; the first was stopped while cloning ClassifyMenu); with the pinned commit fetched shallow it
  took 78 s, 1 commit per repository, `example/vendor` 11.8 MB (CYLTabBarController 5.6 MB, CYLTableViewPlaceHolder 4.1 MB,
  CollectionViewClassifyMenu 2.1 MB); `npm test` 189 pass, 0 fail.
- HarmonyOS (`sh harmonyos/scripts/sync-sub-repositories.sh`, cold `$TMPDIR`, 2026-12-09): with the blob filter every `git archive` fetched its
  blobs lazily, one request each; the run took 2596 s and the `cyltabbar` archive failed (`could not fetch ... from promisor remote`)
  while the script still exited 0 (`git archive | tar` without pipefail). Now one shallow fetch of the whole pinned commit per repository
  (no blob filter) and the archive goes through a file: 288 s, all 11 folders, caches 44 MB (tab bar), 24 MB (PlaceHolder), 19 MB
  (ClassifyMenu). The HarmonyOS build itself is the Windows session's and was not run here.
- Android (`android/merged`, cold `.cyl-deps`, JDK 17, Gradle 9.4.1, 2026-12-09): `./gradlew help` checked out the three pins in 71 s, 1 commit
  each (CYLTabBarController 14 MB, CYLTableViewPlaceHolder 7.6 MB, ClassifyMenu 6.3 MB); `:cylsearch:testDebugUnitTest` then passed (99 s).
  No cold time of the old clone was taken on this Mac.

- 2026-12-21: the pin of CollectionViewClassifyMenu (Android `cyl.classifymenu.commit`, mini program `collectionViewClassifyMenuCommit`) moves from `c8e913ff` to its `master` commit `3d09f5c7`, not to a branch: since its pull request 89 (merge `6f46f926`) that `master` bundles CYLTabBarController `b10d47028f4a5e19f3ba60a362534cfe3fa86a4b` (tag 1.101.2), so `sh scripts/check-nonios-pins.sh` passes, merge row P1 included. The earlier pin `115218cc` was a commit of the unmerged branch `chore/repin-cyltabbar-1.101.2` of that repository. TODO (not verified, no WeChat DevTools on this Mac): the owner reported on pull request 90 that in the mini program, after tapping the Discover tab, the back button cannot return and most buttons, ClassifyMenu components included, do not respond; retest it in WeChat DevTools at this pin and either record that it works or open an issue (the pins in this pull request are the only mini program change).
