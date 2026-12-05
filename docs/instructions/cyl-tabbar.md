# CYLTabBarController [`cyl-tabbar`]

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

## Plus button layout (moved from `instructions.md`, 2026-11-29)

- Keep an even number of normal tabs so the plus button sits in the middle; set `CYLPlusButtonIndexInTabBar` otherwise.
  The plus button is not counted in the tab items.
- Give the plus button a title when titles are aligned with the tab titles.

## No commit references; newest published release (added 2026-12-03, supersedes "Depend on the latest commit" above)

- Prompt (verbatim): "检查你的iOS core 所依赖的子仓库 避免使用commit引用 总是使用最新版依赖，也就是不指定版本方式依赖。我们默认你所依赖的库都已发布。重点检查spec文件和spm文件"
- Prompt (English): "Check the sub-repositories your iOS core depends on: avoid commit references; always use the newest release of the dependencies, that is, depend on them without naming a version. Assume that every library you depend on is published. Check the spec file and the SPM file first."
- Rules: the podspec names no dependency version (`s.dependency 'X'`). Podfiles name a published dependency by its release tag (`:git` plus `:tag`) while it is not on the trunk, and as a plain `pod 'X'` once it is (CYLDeallocBlockExecutor 1.4.0, CYLTabBarController 1.99.72 only; CYLBadge, CYLUtils, CYLAnimatedItem, CollectionViewClassifyMenu are not). `Package.swift` uses `from:` where SwiftPM allows it and `revision:` only for a dependency whose tag names a revision itself (SwiftPM refuses a version requirement on it).
- Exceptions in force (2026-12-03): CYLTableViewPlaceHolder stays on a commit in Podfiles (its tag 1.1.0 has no Core and Lottie subspecs; 2.0.0 will); ClassifyMenu-Swift and PlaceHolder-Swift stay on `revision:` in `Package.swift` until they publish tags with `from:` (docs/Swift-Package-Manager.md, Result 4).
- `scripts/latest-cyl-commit.sh` and its Podfile line are no longer used for the tab bar family.

> 2026-12-04: "Depend on the latest commit" and the Podfile steps no longer apply to the iOS example. It takes released versions through
> Swift Package Manager ([example-demos.md](example-demos.md), "The iOS example and CI use SwiftPM"); `scripts/pod-lint.sh` holds the lint pins.
