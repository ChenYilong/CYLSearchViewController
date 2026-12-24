# WeChat Mini Program API alignment

The mini program core (`CrossPlatform/wechat-miniprogram-cylsearch`) is CYLSearchBar, like iOS
([search-core-merge.md](search-core-merge.md)): the components `cyl-search-bar` (`mode` single or multiple) and
`cyl-search` (suggestions, results through `setResultsDataSource` or `results`, empty placeholders from
CYLTableViewPlaceHolder's `cyl-placeholder`, pull-to-refresh through `setRefreshHandler`, `refresherEnabled` and
`bind:refresh`), on the core modules `src/core/CYLSearchBarView.js`, `CYLSearchView.js` and `CYLSearchResources.js`.
Dated task entries below record the work in their own time and name the components of that time.

## DONE (2026-11-15; TODO 2026-11-15): mini program core aligned with every iOS public API; example with CYLTabBarController's mini program tab bar

- Branch: `feat/swift-core` (PR #8). Package: `CrossPlatform/wechat-miniprogram-cylsearch`.
- Prompt (verbatim): "item1 完善 core核心代码 对标 iOS端所有公开API ，然后完善 example ，并使用CYLTabBarController 微信小程序端的组件用来做tabbar item2 你先帮我创建工程，我再用ide打开，然后再进行下一步使用模拟器打开项目"
- Prompt (English): "Item 1: complete the core code, matching every public iOS API; then complete the example, using
  CYLTabBarController's WeChat Mini Program component as the tab bar. Item 2: first create the project for me; I open
  it in the IDE, then the next step opens the project in the simulator."
- Requirements:
  1. The mini program core (`src/`) has a counterpart for every public declaration of
     `Sources/CYLSearchViewController/*.swift`, or a stated N/A; a generated table here, scored to 100.
  2. The example covers the features like the other platforms' examples (search, examples, search bar, list style,
     tag style, discover), one tab each.
  3. The example's tab bar is CYLTabBarController's mini program component (`cyl-tabbar-miniprogram`), pinned by
     commit.
  4. Item 2 (HarmonyOS): the project in a permanent folder the user opens in DevEco Studio:
     `~/develop/CYLSearchViewController-swift-core/harmonyos` (the `feat/swift-core` worktree, moved there on
     2026-11-15); signing and the emulator run come next.
- Context: the HarmonyOS models (`harmonyos/cylsearch/src/main/ets`) already match the iOS API at 397/397; the mini
  program core is ported from them to JavaScript. The table script follows `scripts/harmonyos-api-alignment.py`.
- Progress (2026-11-15): core DONE. `src/core/` holds the HarmonyOS models ported to CommonJS (the UI structs cut
  off, the types stripped by the TypeScript compiler, then edited by hand): storage on `wx.setStorageSync` (database:
  a key per cache; user defaults: one shared key) and `wx.getFileSystemManager()` (sandbox file);
  `CYLSearchResources` / `CYLSearchResourceReference` (`$r`) on generated string tables and `src/images/*.svg`;
  `CYLSearchPlatform` gives the ArkUI names the models use (`animateTo`, `TextInputController`, `focusControl`,
  `InputType`…). New component `cyl-search-bar-item` (iOS `CYLSearchBarItemView`); `cyl-search-bar` gets the
  `leading` / `trailing` slots and a default search icon. Table below: 397/397, 100/100. Node tests 14/14
  (`test/core.test.js` 6). Next: the example with CYLTabBarController's mini program tab bar.
- Progress (2026-11-15): example DONE. Five tab pages and the plus button's page (`pages/plus`, opened with
  `wx.navigateTo`, since a mini program has at most five tab pages). The tab bar is `cyl-tab-bar` of
  CYLTabBarController pinned at `a8e5305` (`package.json` `cylTabBarControllerCommit`, fetched by
  `scripts/sync-example.js`), configured with the iOS and Android examples' keys (`utils/cyl_search_tabs.js`), with a
  raised plus button. Verified in WeChat DevTools (base library 3.6.6) with `scripts/devtools-screenshots.js`: every
  tab, the empty-cache placeholder with the keyboard down, filtering, "No matching results", the Discover items, and
  the plus page's plain, bordered and slotted bars; no console errors. The script waits for the first page before
  relaunching (an earlier relaunch fails with "Uncaught").

  ![Mini program example with the CYLTabBarController tab bar](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/miniprogram-example-tabbar-devtools.png) (commit 503635b, 2026-11-15)

- Progress (2026-11-15, later): Lottie placeholders DONE. `cyl-search` has an optional abstract node
  `cyl-animation-view` (default: `cyl-search-animation-placeholder`, draws nothing) and the properties
  `emptySuggestionsAnimation` / `emptyResultsAnimation`. The example passes `cyl-lottie` (CYLTabBarController's
  `cyl-lottie-miniprogram`, same pinned commit, installed by `scripts/sync-example.js`) with
  `CYLPlaceholderNoDrafts.json` (Tag style, empty cache) and `CYLPlaceholderNoResults.json` (List style, no results),
  copied from CYLTableViewPlaceHolder with `LICENSE.lottie-ios`, `LICENSE.useanimations` and `NOTICE.animations`.
  Verified in WeChat DevTools: both draw above their text (screens 2 and 4 of the screenshot); single frames only, motion
  not measured. The screenshot script retries the first relaunch after a compile.
- Status: DONE (2026-11-15).

## DONE (2026-11-15): the example as on iOS, before publishing to npm

- Branch: `feat/swift-core-next` (PR #9).
- Prompt (verbatim): "先把本项目的example 丰富到与iOS端保持一致再考虑发布npm"
- Prompt (English): "First enrich this project's example until it is consistent with iOS, then consider publishing to
  npm."
- Gaps left by the first 1:1 copy, found by reading the iOS example and `CYLSearchView.swift` again:
  1. Empty placeholders. iOS `CYLSearchView` shows CYLTableViewPlaceHolder's `CYLPlaceholderStackView` for
     `emptyResultsScenario` (`CYLPlaceholderScenarioNoSearchResults`: icon, title, hint) and
     `emptySuggestionsScenario` (`CYLPlaceholderScenarioNoContent`), static (`componentsForScenario`, no animation).
     The mini program drew its own placeholder with Lottie animations and playback controls.
  2. Pull to refresh. iOS uses CYLTableViewPlaceHolder's `CYLRefreshNormalHeader` (arrow, state and last-updated
     texts); the mini program used the native scroll-view refresher.
  3. Dark mode. iOS follows the system; the mini program had `prefers-color-scheme` rules but no `"darkmode": true`,
     so they never applied.
- Done:
  1. Core: `cyl-search` has iOS's `emptyResultsScenario` / `emptySuggestionsScenario` (scenario names), drawn by the
     abstract node `cyl-empty-view` (default `cyl-search-empty-view`: the library's CYLSearchPlaceholderView, so the
     package keeps no dependency); `emptyPlaceholderAnimated` (off, as on iOS), `animationSpeed`, `animationLoops`
     and `playAnimationFromStart()` stay for a view that animates. Removed: `emptyResultsText`,
     `emptySuggestionsText`, `emptyResultsAnimation`, `emptySuggestionsAnimation`, the node `cyl-animation-view` and
     `cyl-search-animation-placeholder` (not published, no caller outside the example).
  2. Sub-repository: CYLTableViewPlaceHolder's mini program package (`cyl-placeholder`, `cyl-refresh`), pinned at its
     newest commit that has it, `8ee7013` (`cylTableViewPlaceHolderCommit`; the newest of all, `1cac0d1` on
     `ci-screenshots`, holds screenshots only), synced with its licenses by `scripts/sync-example.js` as the tab bar is.
     CYLTabBarController's mini program pin moves to its newest commit `c006143`, as the iOS Podfile did.
  3. Example: `demo-components/cyl-demo-empty-view` renders `<cyl-placeholder scenario>` and is passed to the
     MaterialSearchView samples (`generic:cyl-empty-view`); their Lottie files, the playback controls and
     `utils/cyl_animation_controls.js` are gone, as iOS has none (the "Animation examples: playback controls" rule
     covers pages that show animations; none does now). The reproduction uses `<cyl-refresh header="normal">`.
  4. Dark mode: `app.json` `"darkmode": true` with `theme.json` (status bar text, window background); dark rules added
     to `cyl-search-bar-item`, `cyl-search-placeholder`, the gallery's template images and the reveal page's indigo.
- Verified in WeChat DevTools 2.02.2609250 (base library 3.6.6, Windows 11 Pro 10.0.22631): the empty cache shows
  NoContent ("Nothing here yet"), a query without results NoSearchResults ("No matching results", "Try different
  keywords"), also on the Themed sample; `cyl-refresh` goes Refreshing (54 px normal header) and back to Idle with the
  last-updated time saved; the 18 pages and 11 interactions run again with the new tab bar; no console error. Node tests
  31/31. Not verified: the dark appearance (wechatide has no theme switch; switch the simulator to dark mode in
  DevTools to see it).

| Platform | Screenshot | Environment |
| :--- | :--- | :--- |
| Mini program | ![NoContent, NoSearchResults, Themed](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/miniprogram-example-placeholder-scenarios.png) | CYLTableViewPlaceHolder's NoContent (empty cache), NoSearchResults, the same on the Themed sample. Windows 11 Pro 10.0.22631; WeChat DevTools 2.02.2609250 simulator (screenshots at 289 x 625 px); base library 3.6.6; branch `feat/swift-core-next`; 2026-11-15 22:36 NZDT (UTC+13) |

## DONE (2026-11-15): cyl-search-miniprogram as a mini program library

- Branch: `feat/swift-core-next` (PR #9).
- Prompt (verbatim): "你也要将searchviewcontroller封装为一个小程序库。学习wechat-miniprogram-cylplaceholder他的封装过程"
- Prompt (English): "Also package SearchViewController as a mini program library, learning from how
  wechat-miniprogram-cylplaceholder was packaged."
- What cyl-placeholder-miniprogram (CYLTableViewPlaceHolder `CrossPlatform/wechat-miniprogram-cylplaceholder`) does,
  and what this package now does the same way:
  1. `project.config.json` at the package root, `miniprogramRoot` `example/miniprogram/`, the `beforeCompile` /
     `beforePreview` / `beforeUpload` hooks run `node scripts/sync-example.js` (`scriptsEnable`): the package folder
     opens in DevTools as is. Your AppID in the git-ignored `project.private.config.json` at the same place.
  2. `package.json`: `repository.directory`, `miniprogram: "src"` (what DevTools' Build npm copies), `main`, `files`
     (`src`, `README.md`, `LICENSE`), scripts `test` / `sync-example` / `import-ios`.
  3. `LICENSE` (MIT, the user's choice on 2026-11-15; the iOS podspec says "All rights reserved"), with the licenses of
     the bundled images next to them.
  4. `scripts/sync-example.js` copies with its own `copyDir` (`fs.cpSync` crashes Node 22 on Windows) and copies each
     installed library's `LICENSE`.
  5. The README in the same order: install, usage with the properties and events of each component, example,
     development, license.
- Beyond the model, checked as a library: `npm pack` (106 files, `src/`, `README.md`, `LICENSE` only), installed into a
  new mini program, DevTools Build npm, rendered. That found three faults that only a library build shows, all fixed
  and covered by `test/package.test.js`:
  1. `require('cyl-search-miniprogram')` loads the `index.js` of the built folder: the entry is `src/index.js`
     (`main`), which loads `src/cyl_search.js`.
  2. A mini program resolves no folder to its `index.js`: `require('./core')` failed; every relative require names a
     file (a test walks `src/`).
  3. DevTools' "filter unused files" does not see a `require` inside an object spread (`{ ...require('./core/index') }`)
     and drops that file ("module … is not defined"): the entry uses plain `Object.assign(module.exports, require(…))`.
  The same `main` fault exists in cyl-placeholder-miniprogram (`main` is `src/cyl-placeholder/cyl_placeholder.js`, so
  `require('cyl-placeholder-miniprogram')` finds no `index.js` after Build npm); its README uses paths, so it does not
  show there. Fixed there the same day, with its object-spread entry (fault 3), in
  [CYLTableViewPlaceHolder PR #32](https://github.com/ChenYilong/CYLTableViewPlaceHolder/pull/32) (`a72ff3f`).
- Verified in WeChat DevTools 2.02.2609250 (base library 3.6.6): the consumer page renders `cyl-search-bar` with items,
  `cyl-multi-search`, `cyl-search-placeholder` (its image path resolves inside `miniprogram_npm`) and opens
  `cyl-search`; `require('cyl-search-miniprogram')` gives 41 exports. The package folder opens and runs the example
  after `npm run sync-example`; the DevTools hooks did not run when the project was opened and refreshed through the
  CLI, neither with `simulator_refresh` nor with a full compile (`simulator_open_page`). cyl-placeholder-miniprogram's
  identical hooks do not run that way either (checked the same day): DevTools runs a project's custom commands only
  after you allow them in its own window. Run `npm run sync-example` when driving DevTools from the CLI. Node tests 30/30.

| Path (under `CrossPlatform/wechat-miniprogram-cylsearch/`) | Role |
| --- | --- |
| `package.json`, `LICENSE`, `README.md` | The npm package (`main` `src/index.js`, `miniprogram` `src`, `files`) |
| `project.config.json` (+ git-ignored `project.private.config.json`) | The DevTools project: the example, the sync hooks |
| `src/index.js`, `src/cyl_search.js` | The JavaScript entry: the core and the helpers |
| `src/core/` | The core: a counterpart of every public iOS API (ported from the HarmonyOS models) |
| `src/cyl-search-bar/`, `src/cyl-search-bar-item/`, `src/cyl-search/`, `src/cyl-search-controller/`, `src/cyl-multi-search/`, `src/cyl-search-placeholder/`, `src/cyl-search-animation-placeholder/` | The components |
| `src/cyl-search/*.js` | The components' logic: view model, items, suggestion cache, playback, tag fold, navigation metrics, format |
| `src/images/` | Icons; `placeholder/` holds the 41 placeholder images of the iOS bundle and their licenses |
| `scripts/import-ios-resources.js` | Re-imports the iOS images, texts and Discover data |
| `scripts/sync-example.js` | Copies `src/` and CYLTabBarController's tab bar and Lottie player into the example (DevTools hooks) |
| `scripts/devtools-screenshots.js` | Drives every page of the example with miniprogram-automator |
| `example/miniprogram/` | The example, a 1:1 copy of the iOS example |
| `test/*.test.js` | `node --test` unit tests |

## DONE (2026-11-15): the example is a 1:1 copy of the iOS example

- Branch: `feat/swift-core-next` (PR #9). Code: [`d19e0bb`](https://github.com/ChenYilong/CYLSearchViewController/commit/d19e0bb).
- Prompt (verbatim): "小程序example层要一比一复刻"
- Prompt (English): "The mini program's example layer must replicate [the iOS example] one to one."
- Reading: the reference is the iOS example (`CYLSearchExample`), the one every other port follows. Before, the mini
  program example had its own simplified pages (five tabs, one of them a List style tab iOS does not have).
- Requirements:
  1. The same tabs (`CYLTabBarConfiguration.json`: four tabs and the plus button's page), the same pages, the same
     texts in the same languages (en, ja, zh-Hans, zh-Hant), the same data and images, the same interactions.
  2. The example passes only data, style parameters and taps; what it needs that the core lacks goes into the core
     (`AGENTS.md`, "Swift core: examples adapt to the core", and "change the core when an example needs it").
- Resources: `scripts/import-ios-resources.js` reads `Resources/CYLSearchViewController.bundle` (texts, the 41
  placeholder images into `src/images/placeholder/` with their licenses), `CYLSearchTabs.bundle` and
  `CYLSearchDiscover.bundle` (texts, `search-discover.json`, the localized hot icons) into
  `example/miniprogram/utils/cyl_demo_resources.js`; `utils/cyl_demo_text.js` fills the iOS formats (`%@`, `%lu`,
  `%1$lu`).

| iOS (`CYLSearchExample`) | Mini program (`example/miniprogram`) |
| :--- | :--- |
| `CYLTabBarConfiguration.json`: Search, Examples, Tag style, Discover, plus button "Search bar" | `utils/cyl_search_tabs.js` (the same keys and titles); the plus button's `plus` page is a tab page, as on iOS |
| `CYLSearchExampleViewController` (Issue #1317: Overlay, Repro ON/OFF, pull to refresh, 40 sample results, "No matching results") | `demo-components/cyl-demo-reproduction` in `pages/search` (tab) and `pages/reproduction` (pushed) |
| `CYLSearchController` overlay | core `cyl-search-controller` |
| `CYLSearchDemoMenuViewController` (4 rows) | `pages/examples` |
| `CYLSearchPlaceholderGalleryViewController` (41 styles × 4 messages, 3 custom rows) and its detail | `pages/styles`, `pages/placeholderDetail`; core `cyl-search-placeholder` |
| `CYLSearchBarDemoViewController` (Cancel, shadow, camera, "Text: …", "Searched: …") | `demo-components/cyl-demo-search-bar` in `pages/plus` (tab) and `pages/searchBar` (pushed) |
| `CYLSearchPortsViewController` (5 rows) | `pages/ports` |
| `CYLLapismSearchViewController` | `pages/lapism` (bar as a button, results in `cyl-search`'s `content` slot) |
| `CYLMaterialSearchMenuViewController` and `CYLMaterialSearchSampleViewController` (Default, Themed, Voice, Sticky, Tabs, Input type) | `demo-components/cyl-demo-material-menu`, `pages/materialMenu`, `pages/materialSample`, `utils/cyl_material_samples.js` |
| `CYLSuggestionDemoPages.tagStyleViewController` (the same samples, tags, keyboard down) | `pages/tagStyle` |
| `CYLYechaoaSearchViewController` | `pages/yechaoa` (iconified bar in the navigation bar, submit button, snackbar, result) |
| `CYLRevealSearchViewController` | `pages/reveal` (circular reveal over 1 s from a centered button) |
| `CYLMultiSearchDemoViewController` | `pages/multiSearch`; core `cyl-multi-search` |
| `CYLSearchDiscoverViewController` (recent searches folded inline, discover grid, More, hold to ask) | `pages/discover`, `utils/cyl_discover_logic.js`; core `cyl_tag_fold.js` |
| `CYLSnackbar`, `UINavigationBar` items | `demo-components/cyl-demo-snackbar`, `demo-components/cyl-demo-nav` |

- Core changes for the example: `cyl-search-bar` (navigation button, voice, submit and clear buttons, field look,
  `editable`, iconified states with fade or circular reveal, `setText`, `setIconified`); `cyl-search` (back arrow
  instead of Cancel as on iOS, colors, voice, `content` slot, `closesOnSubmit`, `setQuery`, `coversNavigationBar`, the
  inline tag fold measured from the real tag widths); new `cyl-search-placeholder`, `cyl-search-controller`,
  `cyl-multi-search`.
- Platform differences (no iOS counterpart possible):
  - WeChat's menu button (the capsule) stays at the top trailing corner of every page. Pages use
    `"navigationStyle": "custom"`; a bar that takes the navigation bar's place (the search page, the overlay, the
    Discover bar) is centered on the capsule and ends before it (`cyl_navigation_metrics.js`).
  - Speech recognition needs a plugin: the Voice sample shows "Speech recognition is not available." as iOS does when
    recognition is unavailable. Hold to ask changes the hint only, as on iOS.
  - The camera of the Discover bar opens a modal with the iOS alert's texts.
  - `dismissesKeyboardOnOutsideTouch` is WeChat's own behaviour (a tap on the page collapses the keyboard); false, and an
    editing bar, set the input's `hold-keyboard` (base library 2.8.2). iOS also drops the keyboard when a scroll or a drag
    starts; whether WeChat does is not checked.
  - `onFirstLevelTap` is the model's hook; a page listens to the component's `firstleveltap` event.
- Verified in WeChat DevTools 2.02.2609250 (base library 3.6.6, Windows 11 Pro 10.0.22631) with `wechatide-skill`: all
  18 pages and 11 interactions (the overlay filtering, Repro ON with no results, the Themed sample's suggestions, the
  tags folded and unfolded, the snackbar after a submit, lapism's filtered content, yechaoa's expanded bar and result,
  the circular reveal, MultiSearchView's items and event log, the search bar's "Searched: …", Discover's search, More
  and fold). The console has no error. One warning stays after dozens of relaunches in a row: "21 listeners of event
  ThemeChange", from CYLTabBarController's `cyl-tab-bar` (it adds the listener when attached and removes it when
  detached); not fixed here. Node tests 26/26.

| Platform | Screenshot | Environment |
| :--- | :--- | :--- |
| Mini program | ![The tabs and the pushed reproduction](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/miniprogram-example-ios-replica-tabs.png) | Left to right, top to bottom: Search tab, Examples tab, Search bar tab after a search, Tag style tab, Discover tab, the pushed reproduction ("Overlay" in place of the back button). Windows 11 Pro 10.0.22631; WeChat DevTools 2.02.2609250 simulator (390 x 844 window, screenshots at 289 x 625 px); base library 3.6.6; [`d19e0bb`](https://github.com/ChenYilong/CYLSearchViewController/commit/d19e0bb); 2026-11-15 13:22–13:38 NZDT (UTC+13) |
| Mini program | ![The pages and interactions](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/miniprogram-example-ios-replica-pages.png) | Placeholder styles; custom image and text; NoInternet with the network message; Other libraries' examples; lapism filtered; Themed suggestions; tags folded; the overlay filtering; Repro ON with no results; yechaoa after a submit (snackbar); the circular reveal opened; MultiSearchView with its event log. Same environment (commit 30f9eda, 2026-11-15) |

## DONE (2026-11-15): playback controls on the animated placeholders; WeChat DevTools Skills

Update (2026-11-15, 1:1 example): the List style tab is gone (iOS has none); the playback controls are on every
MaterialSearchView sample (`pages/materialSample`), the pages that show the animated placeholders.

- Branch: `feat/swift-core-next` (based on `feat/swift-core` at `bab8444`).
- Prompt (verbatim): "基于新分支 开始下微信小程序开发。找到docs里面任何提及微信小程序的信息开始开发。找到crossplatorm
  相关文件夹，没有就新建，新建或者更微信小程序开发。微信小程序开发者工具Skills ，根据文档"
- Prompt (English): "On the new branch, start the WeChat Mini Program work: begin from everything in docs that
  mentions the mini program; find the CrossPlatform folder (create it if missing) and create or update the mini
  program there; use the WeChat DevTools Skills, following the documentation."
- Requirements, from the docs: `AGENTS.md`, "Animation examples: playback controls" (every example page that shows
  animations offers "Play all", a speed slider and a loop switch, applied live, with accessibility labels; change the
  core when an example needs it), and the `AGENTS.md` TODO to install the DevTools Skills
  (<https://developers.weixin.qq.com/miniprogram/dev/devtools/Skills.html>).
- Core: `cyl-search` gets `animationSpeed` (0.25 to 3, rounded to 0.25), `animationLoops`, `playAnimationFromStart()`
  and the slot `placeholder-footer` under the empty placeholder. The strategy without views is
  `src/cyl-search/cyl_search_animation_playback.js` (Node tests 3; all 17/17).
- Example: List style (no results) and Tag style (empty cache) put the controls in that slot
  (`utils/cyl_animation_controls.js`; the slider counts quarter steps 1 to 12).
- `scripts/sync-example.js` checks out only the two mini program folders of CYLTabBarController (sparse checkout):
  the full checkout failed on Windows with "Filename too long".
- DevTools Skills: `wechatide-skill` 0.3.11 ships with WeChat DevTools 2.02.2609250 and is linked into
  `~/.claude/skills`; `check_wechatide_status` gives `versionRelation: equal`. On Windows `wechatide` is not on `PATH`:
  call `C:\Program Files (x86)\Tencent\微信web开发者工具\wechatide.cmd` (the skill's own install check reports
  `cli_unavailable` because it does not quote that path). The CLI needs the service port on (Settings → Security)
  and a logged-in DevTools.
- Verified with the skill's automation tools: the slider set to 2x and the loop switched off reach the Lottie player
  (`playSpeed` 2, `loop` false); switching the loop on resumes playback; "Play all" plays again with the loop off;
  the console buffer has no line at all (no error, no warning).

| Platform | Screenshot | Environment |
| :--- | :--- | :--- |
| Mini program | ![Tag style: speed 2x, loop off](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/miniprogram-playback-controls-tag-style.png) | Windows 11 Pro 10.0.22631; WeChat DevTools 2.02.2609250 simulator (iPhone frame, original 289 x 625 px); base library 3.6.6; branch `feat/swift-core-next` on `bab8444`; 2026-11-15 12:05 NZDT (UTC+13) |
| Mini program | ![List style: no results, controls under the animation](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/miniprogram-playback-controls-list-style.png) | Same; 2026-11-15 12:05 NZDT (UTC+13) (commit f485062, 2026-11-15) |

2026-11-29: the shared Swift parser skipped 18 public declarations (`@objc public` types, `override` / `lazy` /
`internal(set)` members, `default`), so the table had 444 of 462 rows. With them it scores 99:
`isEmbeddedInNavigationBar` is open. It was added the same day (a getter that `CYLSearchNavigationBar.holding` sets), and
the score is 100 again. `<cyl-search-navigation-bar>` never receives a `CYLSearchBarView` object (the bar sits in its slot), so
only the `holding` path sets it.

Type aliases have no row: the one public alias, `CYLSearchBarViewMarginsProvider`, is only the type of `textFieldMarginsProvider` and `cancelButtonMarginsProvider`, which have their own rows, so a row for it would count the same API again (decided 2026-11-29).

<!-- miniprogram-api-alignment:begin -->
Rows: 627; implemented or N/A 627, TODO 0; score 100/100.

| iOS public API | Doc comment | Mini program |
| :--- | :--- | :--- |
| **class `CYLSearchBarAppearance`** | The style of a `CYLSearchBar`: the values QMUI reads from its configuration template for `qmui_styledAsQMthe system search bar` (`SearchBarFont`, `SearchBarTextColor`, `SearchBarPlaceholderColor`, `SearchBarTintColor`, the icons, the fie… | `CYLSearchBarAppearance` |
| `CYLSearchBarAppearance.font` | The font of the text and of the placeholder (QMUI `SearchBarFont`); `nil` keeps UIKit's. | `CYLSearchBarAppearance.font` |
| `CYLSearchBarAppearance.textColor` | The color of the typed text (QMUI `SearchBarTextColor`); `nil` keeps UIKit's. | `CYLSearchBarAppearance.textColor` |
| `CYLSearchBarAppearance.placeholderColor` | The color of the placeholder (QMUI `SearchBarPlaceholderColor`, default `UIColor.secondaryLabel`). | `CYLSearchBarAppearance.placeholderColor` |
| `CYLSearchBarAppearance.placeholder` | The placeholder (legacy CYLSearchBar: "搜索"), by default the core's localized "Search". | `CYLSearchBarAppearance.placeholder` |
| `CYLSearchBarAppearance.cancelTitle` | The title of the Cancel button (legacy CYLSearchBar: "取消"), by default the core's localized "Cancel". It is the button's accessibility label, and its title where the system draws one (iOS 26 and later draw an xmark). | `CYLSearchBarAppearance.cancelTitle` |
| `CYLSearchBarAppearance.tintColor` | The tint of the bar and the controls on it (QMUI `SearchBarTintColor`; legacy CYLSearchBar: RGB 0, 104, 248). | `CYLSearchBarAppearance.tintColor` |
| `CYLSearchBarAppearance.searchIconImage` | The magnifier icon (QMUI `SearchBarSearchIconImage`, best 14 x 14); `nil` keeps UIKit's. | `CYLSearchBarAppearance.searchIconImage` |
| `CYLSearchBarAppearance.clearIconImage` | The clear button icon (QMUI `SearchBarClearIconImage`); `nil` keeps UIKit's. | `CYLSearchBarAppearance.clearIconImage` |
| `CYLSearchBarAppearance.textFieldBackgroundColor` | The color of the text field (legacy CYLSearchBar: RGB 187, 186, 193 in light mode). It is drawn as the field's background image (`CYLSearchBar.textFieldBackgroundImage(color:)`), which also decides the field height. | `CYLSearchBarAppearance.textFieldBackgroundColor` |
| `CYLSearchBarAppearance.textFieldBackgroundImage` | The background image of the text field (QMUI `SearchBarTextFieldBackgroundImage`); wins over `textFieldBackgroundColor`. | `CYLSearchBarAppearance.textFieldBackgroundImage` |
| `CYLSearchBarAppearance.textFieldBorderColor` | The border color of the text field (QMUI `SearchBarTextFieldBorderColor`), one pixel wide; `nil` is no border. | `CYLSearchBarAppearance.textFieldBorderColor` |
| `CYLSearchBarAppearance.textFieldCornerRadius` | The corner radius of the text field (QMUI `SearchBarTextFieldCornerRadius`): 0 keeps UIKit's, a negative value is half of the field's height. The default is -1, the pill of the legacy CYLSearchBar. | `CYLSearchBarAppearance.textFieldCornerRadius` |
| `CYLSearchBarAppearance.barBackgroundImage` | The background image of the whole bar (QMUI `SearchBarBackgroundImage`); wins over the color and the border. | `CYLSearchBarAppearance.barBackgroundImage` |
| `CYLSearchBarAppearance.barBackgroundColor` | The background color of the bar; `barBackgroundImage` is generated from it (a background image rather than `barTintColor`, so that the bottom border's color can change as well). | `CYLSearchBarAppearance.barBackgroundColor` |
| `CYLSearchBarAppearance.barBorderColor` | The color of the bar's bottom border, one pixel wide. | `CYLSearchBarAppearance.barBorderColor` |
| `CYLSearchBarAppearance.hidesBarBackground` | Whether a bar without any background image, color or border draws no background at all (the legacy CYLSearchBar deleted the system's `the system bar background`). Default `true`. | `CYLSearchBarAppearance.hidesBarBackground` |
| `CYLSearchBarAppearance.default` | The app-wide default style, merged from QMUI's template and the legacy CYLSearchBar. A change affects bars created afterwards. | `CYLSearchBarAppearance.defaultAppearance` |
| `CYLSearchBarAppearance.init()` | A style with the merged defaults. | `new CYLSearchBarAppearance(…)` |
| `CYLSearchBarAppearance.copy(with:)` | Returns an independent copy of this style. | `CYLSearchBarAppearance.copy` |
| **enum `CYLSearchBarMode`** | What a `CYLSearchBarView` holds: one field, or several searches side by side. | `CYLSearchBarMode` |
| `CYLSearchBarMode.single` | One search field (the default). | `CYLSearchBarMode.single` |
| `CYLSearchBarMode.multiple` | Several searches side by side (iammert `MultiSearchView`): `newSearchButton` starts a new search, a completed search becomes an entry of `searches` in a horizontally scrolling row, with an indicator under the selected one and a remove bu… | `CYLSearchBarMode.multiple` |
| **enum `CYLSearchBarNavigationIcon`** | The icon of the navigation button before the field (lapism `NavigationIconCompat`). | `CYLSearchBarNavigationIcon` |
| `CYLSearchBarNavigationIcon.none` | No navigation button. | `CYLSearchBarNavigationIcon.none` |
| `CYLSearchBarNavigationIcon.arrow` | A back arrow (`chevron.backward`). | `CYLSearchBarNavigationIcon.arrow` |
| `CYLSearchBarNavigationIcon.search` | A magnifier (the core image `CYLSearchMagnifier`). | `CYLSearchBarNavigationIcon.search` |
| **enum `CYLSearchBarIconPosition`** | Where the search button sits while the bar is iconified. | `CYLSearchBarIconPosition` |
| `CYLSearchBarIconPosition.trailing` | At the trailing end, like an Android `SearchView` in a toolbar. | `CYLSearchBarIconPosition.trailing` |
| `CYLSearchBarIconPosition.center` | In the middle, like a floating action button that opens a search card. | `CYLSearchBarIconPosition.center` |
| `CYLSearchBarIconPosition.leading` | At the leading end. | `CYLSearchBarIconPosition.leading` |
| **enum `CYLSearchBarExpansionAnimation`** | How the field opens and closes when `iconified` changes with animation. | `CYLSearchBarExpansionAnimation` |
| `CYLSearchBarExpansionAnimation.fade` | The field grows from the icon and fades in. | `CYLSearchBarExpansionAnimation.fade` |
| `CYLSearchBarExpansionAnimation.circularReveal` | A circle grows from the icon until it uncovers the whole field (Material circular reveal). | `CYLSearchBarExpansionAnimation.circularReveal` |
| **enum `CYLSearchBarItemStyle`** | How an item appended to a search bar looks, like the FlatDesign tab bar's item appearance. | `CYLSearchBarItemStyle` |
| `CYLSearchBarItemStyle.icon` | An icon button with a 36 pt touch area (a camera, a filter). | `CYLSearchBarItemStyle.icon` |
| `CYLSearchBarItemStyle.divider` | A thin vertical line between two items; it takes no taps and VoiceOver skips it. | `CYLSearchBarItemStyle.divider` |
| `CYLSearchBarItemStyle.text` | A text button (a "Search" button); an image, when set, comes before the title. | `CYLSearchBarItemStyle.text` |
| **enum `CYLSearchBarSearchButtonStyle`** | What the default search button of a bar shows. | `CYLSearchBarSearchButtonStyle` |
| `CYLSearchBarSearchButtonStyle.text` | The button shows a title, "Search" localized by default (`searchButtonTitle` changes it). | `CYLSearchBarSearchButtonStyle.text` |
| `CYLSearchBarSearchButtonStyle.icon` | The button shows an icon in a filled capsule, the core's built-in magnifier by default (`searchButtonImage` changes it). The default. | `CYLSearchBarSearchButtonStyle.icon` |
| **enum `CYLSearchBarCancelButtonStyle`** | The look of the Cancel button of `showsCancelButton`. | `CYLSearchBarCancelButtonStyle` |
| `CYLSearchBarCancelButtonStyle.text` | The word `cancelButtonTitle` (the default). | `CYLSearchBarCancelButtonStyle.text` |
| `CYLSearchBarCancelButtonStyle.icon` | A cross in a grey circle after the field, as tall as the field; `cancelButtonTitle` is its accessibility label. | `CYLSearchBarCancelButtonStyle.icon` |
| **enum `CYLSearchBarBackForwardButtonStyle`** | The look of the back and forward buttons of `showsBackForwardButtons`. | `CYLSearchBarBackForwardButtonStyle` |
| `CYLSearchBarBackForwardButtonStyle.flat` | A solid circle (the default). | `CYLSearchBarBackForwardButtonStyle.Flat` |
| `CYLSearchBarBackForwardButtonStyle.liquidGlass` | A translucent, lightly bordered circle that lets the page behind show through: the Liquid Glass material on iOS 26 and later, flat below it. | `CYLSearchBarBackForwardButtonStyle.LiquidGlass` |
| **enum `CYLSearchBarStyle`** | The fixed look of the whole bar: the field on the left stays, the items are appended after its text. | `CYLSearchBarStyle` |
| `CYLSearchBarStyle.plain` | The field as configured by its own properties (the default; nothing is changed). | `CYLSearchBarStyle.plain` |
| `CYLSearchBarStyle.bordered` | A capsule with a 1 pt secondary-label-colored border on the system background, the field and its items inside one outline (the Discover search bar). | `CYLSearchBarStyle.bordered` |
| **protocol `CYLSearchBarViewDelegate`** | Events of a `CYLSearchBarView`. | `CYLSearchBarViewDelegate` |
| `CYLSearchBarViewDelegate.-searchBarViewShouldBeginEditing:` | Asks whether a tap may start editing. Return NO to use the bar as a button that opens another search page (lapism `MaterialSearchBar.setOnClickListener`); `-searchBarViewDidTapWhileNotEditable:` is called instead. | `CYLSearchBarViewDelegate.searchBarViewShouldBeginEditing` |
| `CYLSearchBarViewDelegate.-searchBarViewDidTapWhileNotEditable:` | The bar was tapped while `-searchBarViewShouldBeginEditing:` refused editing. | `CYLSearchBarViewDelegate.searchBarViewDidTapWhileNotEditable` |
| `CYLSearchBarViewDelegate.-searchBarViewDidBeginEditing:` | Editing started. | `CYLSearchBarViewDelegate.searchBarViewDidBeginEditing` |
| `CYLSearchBarViewDelegate.-searchBarViewDidEndEditing:` | Editing ended. | `CYLSearchBarViewDelegate.searchBarViewDidEndEditing` |
| `CYLSearchBarViewDelegate.-searchBarView:textDidChange:` | The text changed (typing, the clear button, Cancel with `clearsTextOnCancel`). | `CYLSearchBarViewDelegate.searchBarViewTextDidChange` |
| `CYLSearchBarViewDelegate.-searchBarViewSearchButtonClicked:` | The keyboard's Search key. | `CYLSearchBarViewDelegate.searchBarViewSearchButtonClicked` |
| `CYLSearchBarViewDelegate.-searchBarViewCancelButtonClicked:` | Cancel was tapped. | `CYLSearchBarViewDelegate.searchBarViewCancelButtonClicked` |
| `CYLSearchBarViewDelegate.-searchBarViewStopButtonClicked:` | The stop button was tapped: the default search button while `isLoading` is YES (a web view's `stopLoading`). | `CYLSearchBarViewDelegate.searchBarViewStopButtonClicked` |
| `CYLSearchBarViewDelegate.-searchBarViewBackButtonClicked:` | The back button of `showsBackForwardButtons` was tapped (a web view's `goBack`). Not called while `canGoBack` is false. | `CYLSearchBarViewDelegate.searchBarViewBackButtonClicked` |
| `CYLSearchBarViewDelegate.-searchBarViewForwardButtonClicked:` | The forward button of `showsBackForwardButtons` was tapped (a web view's `goForward`). Not called while `canGoForward` is false. | `CYLSearchBarViewDelegate.searchBarViewForwardButtonClicked` |
| `CYLSearchBarViewDelegate.-searchBarViewNavigationButtonClicked:` | The navigation button before the field (`navigationIcon`, `navigationImage`). | `CYLSearchBarViewDelegate.searchBarViewNavigationButtonClicked` |
| `CYLSearchBarViewDelegate.-searchBarViewVoiceButtonClicked:` | The voice button (`showsVoiceButton`). Start speech recognition here and pass the result to `-setText:submit:`. | `CYLSearchBarViewDelegate.searchBarViewVoiceButtonClicked` |
| `CYLSearchBarViewDelegate.-searchBarView:shouldSubmitText:` | Asks whether the query may be submitted (the Search key, the submit button or `-setText:submit:` with YES). Return NO to keep it. Without this method, every non-empty query is submitted. | `CYLSearchBarViewDelegate.searchBarViewShouldSubmitText` |
| `CYLSearchBarViewDelegate.-searchBarView:didChangeIconified:` | The field opened or closed (`iconified`). | `CYLSearchBarViewDelegate.searchBarViewDidChangeIconified` |
| `CYLSearchBarViewDelegate.-searchBarView:didSelectItem:` | An appended item was tapped (`-[CYLSearchBarView addItem:]`), like `-tabBar:didSelectItem:`. | `CYLSearchBarViewDelegate.searchBarViewDidSelectItem` |
| `CYLSearchBarViewDelegate.-searchBarView:textDidChange:atIndex:` | `CYLSearchBarModeMultiple`: the text of the search being typed changed (MultiSearchView `onTextChanged`). `CYLSearchBarModeSingle` reports `-searchBarView:textDidChange:` instead. | `CYLSearchBarViewDelegate.searchBarViewTextDidChange` |
| `CYLSearchBarViewDelegate.-searchBarView:didCompleteSearch:atIndex:` | `CYLSearchBarModeMultiple`: a search was completed and became an entry of `searches` (`onSearchComplete`). | `CYLSearchBarViewDelegate.searchBarViewDidCompleteSearch` |
| `CYLSearchBarViewDelegate.-searchBarView:didRemoveSearchAtIndex:` | `CYLSearchBarModeMultiple`: a search was removed by its remove button or `-removeSearchAtIndex:` (`onSearchItemRemoved`). | `CYLSearchBarViewDelegate.searchBarViewDidRemoveSearchAtIndex` |
| `CYLSearchBarViewDelegate.-searchBarView:didSelectSearch:atIndex:` | `CYLSearchBarModeMultiple`: a search was selected by a tap or `-selectSearchAtIndex:` (`onItemSelected`). | `CYLSearchBarViewDelegate.searchBarViewDidSelectSearch` |
| **class `CYLSearchBarView`** | A configurable search bar: a rounded field with a magnifier, text and clear button, views of the host inside the field after the text (a camera, a "Search" button) or before the field (a back button), and an optional Cancel button. Use i… | `CYLSearchBarView` |
| `CYLSearchBarView.delegate` | Receives the events. | `CYLSearchBarView.delegate` |
| `CYLSearchBarView.textField` | The text field inside the field. | N/A: the mini program has no view objects; `<cyl-search-bar>` draws its `<input>` from the properties |
| `CYLSearchBarView.fieldView` | The rounded field that holds the magnifier, the text and `trailingAccessoryViews`. | N/A: the mini program has no view objects; `<cyl-search-bar>` draws it from the properties |
| `CYLSearchBarView.searchIconView` | The magnifier at the start of the field (decorative: hidden from VoiceOver). | N/A: the mini program has no view objects; `<cyl-search-bar>` draws it from the properties |
| `CYLSearchBarView.backButton` | The back button before the bar (`showsBackForwardButtons`); a tap calls `searchBarViewBackButtonClicked`. | N/A: the mini program has no view objects; `<cyl-search-bar>` draws it from the properties |
| `CYLSearchBarView.forwardButton` | The forward button after the bar (`showsBackForwardButtons`); a tap calls `searchBarViewForwardButtonClicked`. | N/A: the mini program has no view objects; `<cyl-search-bar>` draws it from the properties |
| `CYLSearchBarView.showsBackForwardButtons` | Shows the back button before the bar and the forward button after it, the URL style of a web view's address bar (Android `showsBackForwardButtons`). Default false. | `CYLSearchBarView.showsBackForwardButtons` |
| `CYLSearchBarView.canGoBack` | Whether the back button is enabled (a web view's `canGoBack`). A disabled button is dimmed and ignores taps. Default true. | `CYLSearchBarView.canGoBack` |
| `CYLSearchBarView.canGoForward` | Whether the forward button is enabled (a web view's `canGoForward`). Default true. | `CYLSearchBarView.canGoForward` |
| `CYLSearchBarView.backForwardButtonStyle` | The look of both buttons: `.flat` (default) or `.liquidGlass` (flat below iOS 26). Can be switched at any time. | `CYLSearchBarView.backForwardButtonStyle` |
| `CYLSearchBarView.cancelButton` | The Cancel button after the field (`showsCancelButton`). | N/A: the mini program has no view objects; `<cyl-search-bar>` draws it from the properties |
| `CYLSearchBarView.placeholderLabel` | Draws the placeholder at the full font size, cut off with an ellipsis when it does not fit. | N/A: the mini program has no view objects; `<cyl-search-bar>` draws it from the properties |
| `CYLSearchBarView.navigationButton` | The button before the field. It is shown when `navigationIcon` is not none or `navigationImage` is set, and `leadingView` is nil; taps call `-searchBarViewNavigationButtonClicked:` and `navigationHandler`. | N/A: the mini program has no view objects; `<cyl-search-bar>` draws it from the properties |
| `CYLSearchBarView.voiceButton` | A microphone inside the field, shown while the text is empty; it calls `-searchBarViewVoiceButtonClicked:`. | N/A: the mini program has no view objects; `<cyl-search-bar>` draws it from the properties |
| `CYLSearchBarView.submitButton` | A submit button inside the field, shown while there is text; it submits the query like the Search key. | N/A: the mini program has no view objects; `<cyl-search-bar>` draws it from the properties |
| `CYLSearchBarView.iconButton` | The button shown while `iconified` is YES. VoiceOver reads it as "Search". | N/A: the mini program has no view objects; `<cyl-search-bar>` draws it from the properties |
| `CYLSearchBarView.searchEngineURLTemplate` | The search engine of `submittedAddress`: a URL with `{query}` for the encoded text. | `CYLSearchBarView.searchEngineURLTemplate` |
| `CYLSearchBarView.submittedAddress` | The address to load for the field's text: a web address is completed, anything else is searched with `searchEngineURLTemplate`. Empty when the field is empty. | `CYLSearchBarView.submittedAddress` |
| `CYLSearchBarView.text` | The text of the field. | `CYLSearchBarView.text` |
| `CYLSearchBarView.placeholder` | The placeholder, drawn by `placeholderLabel` and kept on the text field for VoiceOver. | `CYLSearchBarView.placeholder` |
| `CYLSearchBarView.font` | The font of the text, the placeholder and Cancel. The body text style by default, following Dynamic Type; a custom font is used as given (pass a `UIFontMetrics` font to scale it). | `CYLSearchBarView.font` |
| `CYLSearchBarView.textColor` | The text color. `labelColor` by default. | `CYLSearchBarView.textColor` |
| `CYLSearchBarView.placeholderColor` | The placeholder color. `UIColor.secondaryLabel` when nil (readable in dark mode). | `CYLSearchBarView.placeholderColor` |
| `CYLSearchBarView.cursorColor` | The color of the text cursor (MaterialSearchView `setCursorDrawable`). The tint color by default. | `CYLSearchBarView.cursorColor` |
| `CYLSearchBarView.fieldHeight` | The height of the field; it grows when the scaled text needs more. 36 by default. | `CYLSearchBarView.fieldHeight` |
| `CYLSearchBarView.contentInsets` | The space around the field. (6, 16, 6, 16) by default: the same 16 pt as the tag list's section insets and section header (CollectionViewClassifyMenu), so a bar placed edge to edge lines up with the suggestions below it. | `CYLSearchBarView.contentInsets` |
| `CYLSearchBarView.textFieldMarginsProvider` | The content insets for the bar's state (`true` while editing); wins over `contentInsets`, the resting value (the same knob as `CYLSearchBar.textFieldMarginsProvider`). The bar's height is measured with `contentInsets`, so it does not jum… | `CYLSearchBarView.textFieldMarginsProvider` |
| `CYLSearchBarView.textFieldMargins` | The space around the field in points on top of `contentInsets`, in both states (Android `textFieldMargins`). Zero by default; `textFieldMarginsProvider` wins when it is set. It counts in the bar's height. | `CYLSearchBarView.textFieldMargins` |
| `CYLSearchBarView.centersPlaceholder` | Whether the magnifier and the placeholder are centered in the field while the bar is not editing and has no text (the same knob as `CYLSearchBar.centersPlaceholder`). NO by default. | `CYLSearchBarView.centersPlaceholder` |
| `CYLSearchBarView.appearanceStyle` | The style of the field, one `CYLSearchBarAppearance` for this bar and `CYLSearchBar`; nil by default (the bar keeps its own look). Assigning a style maps it onto `font`, `textColor`, `placeholderColor`, `placeholder`, `tintColor`, `searc… | `CYLSearchBarView.appearanceStyle` |
| `CYLSearchBarView.tintColor` | — | `CYLSearchBarAppearance.tintColor` (set through the bar appearance) |
| `CYLSearchBarView.applyDefaultAppearance()` | Applies `CYLSearchBarAppearance.defaultAppearance` (the same method as `CYLSearchBar`). | `CYLSearchBarView.applyDefaultAppearance` |
| `CYLSearchBarView.fieldBackgroundColor` | The field's background. `tertiarySystemFillColor` by default. | `CYLSearchBarView.fieldBackgroundColor` |
| `CYLSearchBarView.fieldCornerRadius` | The field's corner radius; negative makes a capsule. 18 in a new bar (the navigation field look). | `CYLSearchBarView.fieldCornerRadius` |
| `CYLSearchBarView.fieldBorderColor` | The field's border color; nil draws no border. | `CYLSearchBarView.fieldBorderColor` |
| `CYLSearchBarView.fieldBorderWidth` | The field's border width, used with `fieldBorderColor`. 0 by default. | `CYLSearchBarView.fieldBorderWidth` |
| `CYLSearchBarView.fieldShadowOpacity` | The field's shadow, 0 to 1. 0.06 in a new bar (the navigation field look). | `CYLSearchBarView.fieldShadowOpacity` |
| `CYLSearchBarView.searchIcon` | The magnifier before the text; nil shows none, as in a new bar (the navigation field look). It stays hidden while the default search button shows (`showsSearchButton`), so a bar has one search affordance. | `CYLSearchBarView.searchIcon` |
| `CYLSearchBarView.defaultSearchIcon` | The core's magnifier, a template image that takes the tint: the icon of a bar that shows one (`searchIcon = CYLSearchBarView.defaultSearchIcon`). | `CYLSearchBarView.defaultSearchIcon` |
| `CYLSearchBarView.searchIconLoadProgress` | The progress of a page load, 0 to 1, that animates the search icon: from the start of the load (above 0) to its end (1) the icon plays, and at 0 or 1 it rests as `searchIcon`. Feed it from the web view's `estimatedProgress`, or follow a… | `CYLSearchBarView.searchIconLoadProgress` |
| `CYLSearchBarView.preferredSearchIconEngine` | The animation engine that plays the search icon, one of `CYLSearchIconEngines` ("Lottie", "GIF", "Rive", "PAG", "SVGA"). nil (the default) takes the engine the app loaded; when the app loaded several, name one here, else none plays. | `CYLSearchBarView.preferredSearchIconEngine` |
| `CYLSearchBarView.availableSearchIconEngines` | The engines the app loaded (`CYLSearchIconEngines.available`). | `CYLSearchBarView.availableSearchIconEngines` |
| `CYLSearchBarView.resolvedSearchIconEngine` | The engine the icon plays with now (`preferredSearchIconEngine`, or the only one loaded), nil when none plays it. | `CYLSearchBarView.resolvedSearchIconEngine` |
| `CYLSearchBarView.searchIconAnimatesFramesWithoutEngine` | Whether, when no engine plays the icon (none loaded, or none named among several), the static `searchIcon` is drawn frame by frame while the page loads. true by default. | `CYLSearchBarView.searchIconAnimatesFramesWithoutEngine` |
| `CYLSearchBarView.loadRetryHandler` | Called when the Retry button of the error page of a failed load was tapped (after `CYLSearchPageLoadState.retryStarted()`): the app reloads the page here. The error page shows only for a bar bound with `bindLoadState(_:hudContainer:)`. | `CYLSearchBarView.loadRetryHandler` |
| `CYLSearchBarView.bindLoadState(_:hudContainer:)` | As `bindLoadState(_:)`, and a load progress bar (the `.topBar` HUD of CYLTableViewPlaceHolder) along the top edge of `hudContainer`, the view that wraps the web page, follows the same state; a failed load also covers it with the error pa… | `CYLSearchBarView.bindLoadState` |
| `CYLSearchBarView.bindLoadState(_:)` | Makes the search icon follow `state`: its progress while a page loads, at rest in every other phase. nil unbinds the bar. A state can have other observers (`CYLSearchPageLoadState.addChangeObserver(_:)`): binding does not replace them. | `CYLSearchBarView.bindLoadState` |
| `CYLSearchBarView.searchIconTintColor` | The magnifier's tint. `secondaryLabelColor` by default. | `CYLSearchBarView.searchIconTintColor` |
| `CYLSearchBarView.trailingAccessoryViews` | Views of yours inside the field after the text, scaled down when they would squeeze it. | `<cyl-search-bar>` slot `trailing` (multiple slots) |
| `CYLSearchBarView.showsTrailingAccessoryViews` | Whether `trailingAccessoryViews` are shown, without animation. YES by default; hidden views give their room to the text. | `CYLSearchBarView.showsTrailingAccessoryViews` |
| `CYLSearchBarView.setShowsTrailingAccessoryViews(_:animated:)` | Shows or hides `trailingAccessoryViews`, optionally fading them with the text taking or giving up their room (QMUI `qmui_setShowsRightAccessoryView:animated:`, the same knob as `CYLSearchBar`). Toggling quickly ends in the last requested… | `CYLSearchBarView.setShowsTrailingAccessoryViews` |
| `CYLSearchBarView.trailingAccessoryViewsMargins` | The space around each of `trailingAccessoryViews` in points (the voice button, the submit button and the items are not affected), on top of the 8 pt gap. Zero by default. | `CYLSearchBarView.trailingAccessoryMargins` (`<cyl-search-bar trailingAccessoryMargins>`) |
| `CYLSearchBarView.trailingAccessoryView` | The first of `trailingAccessoryViews` (QMUI `qmui_rightAccessoryView`); setting it makes it the only one, nil removes them all. | `<cyl-search-bar>` slot `trailing` (multiple slots) |
| `CYLSearchBarView.showsTrailingAccessoryView` | The same flag as `showsTrailingAccessoryViews`. | `CYLSearchBarView.showsTrailingAccessoryView` |
| `CYLSearchBarView.setShowsTrailingAccessoryView(_:animated:)` | The same as `setShowsTrailingAccessoryViews(_:animated:)`. | `CYLSearchBarView.setShowsTrailingAccessoryView` |
| `CYLSearchBarView.trailingAccessoryViewMargins` | The same as `trailingAccessoryViewsMargins` (Android `trailingAccessoryViewMargins`). | `CYLSearchBarView.trailingAccessoryMargins` / `CYLSearchBar.trailingAccessoryViewMargins` (`<cyl-search-bar trailingAccessoryMargins>`) |
| `CYLSearchBarView.items` | The appended items, in order, after the text and after `trailingAccessoryViews` (like the FlatDesign tab bar's `items`). The field stays; only items are appended. | `CYLSearchBarView.items` |
| `CYLSearchBarView.showsSearchButton` | Whether the bar shows its default search button, after the field and the items: YES by default (an editing bar and a bar in `CYLSearchBarModeMultiple` never show it). A tap calls `searchButtonHandler`, else submits the text (`submit()`),… | `CYLSearchBarView.showsSearchButton` |
| `CYLSearchBarView.searchButtonStyle` | Whether the default search button shows an icon in a filled capsule (`.icon`, the default) or a title (`.text`). | `CYLSearchBarView.searchButtonStyle` |
| `CYLSearchBarView.searchButtonTitle` | The title of the default search button (also its accessibility label in the icon style); nil is the localized "Search". | `CYLSearchBarView.searchButtonTitle` |
| `CYLSearchBarView.searchButtonImage` | The icon of the default search button in the `.icon` style; nil is the core's built-in magnifier (the core image `CYLSearchMagnifier`). | `CYLSearchBarView.searchButtonImage` |
| `CYLSearchBarView.searchButtonHandler` | Called instead of the default action when the default search button is tapped. | `CYLSearchBarView.searchButtonHandler` |
| `CYLSearchBarView.isLoading` | Whether the page of the field's address is loading: NO by default. While YES the default search button is a stop button (a cross in the `.icon` style, the localized "Stop" in the `.text` style) and a tap tells the delegate `-searchBarVie… | `CYLSearchBarView.isLoading` |
| `CYLSearchBarView.selectsAllOnFocus` | Whether the whole text is selected when the field gets the focus, as a browser's address field does, so typing replaces the address: NO by default. | `CYLSearchBarView.selectsAllOnFocus` |
| `CYLSearchBarView.isURLField` | Whether the field holds an address; `applyURLFieldInput()` turns it on. A `CYLSearchView` then records a submitted text in its history as the completed address (`CYLSearchURLCompletion.completedURL(_:)`), not as typed; its delegate still… | `CYLSearchBarView.isURLField` |
| `CYLSearchBarView.applyURLFieldInput()` | The URL field preset, for a field that holds an address: the URL keyboard, no capitalization, no correction, Go as the return key, the whole text selected on focus and Cancel shown while editing. It sets input behaviour only, so it combi… | `CYLSearchBarView.applyURLFieldInput` |
| `CYLSearchBarView.searchButtonItem` | The default search button as an item, for its tint, its badge or its accessibility identifier. It is not in `items`. Replaced (with the tint and identifier kept) when the style, title or icon changes. | `CYLSearchBarView.searchButtonItem` |
| `CYLSearchBarView.setSearchButtonLook(_:)` | The look of the default search button from plain values, for the cross-platform wrappers: the keys of the look of `CYLSearchBarItem.item(dictionary:)` (colors as an ARGB number or "#RRGGBB" / "#AARRGGBB", lengths in points, insets `[left… | `CYLSearchBarView.setSearchButtonLook` |
| `CYLSearchBarView.itemViews` | The views of `items` (`CYLTagButton`s), in the same order. | N/A: the mini program has no view objects; `<cyl-search-bar>` draws each item of `items` with `<cyl-tag-button>` |
| `CYLSearchBarView.itemTintColor` | The icon and title color of every item without its own `tintColor`; nil uses the label color. | `CYLSearchBarView.itemTintColor` |
| `CYLSearchBarView.searchBarStyle` | The fixed look of the bar. `.bordered`, the style of a new bar, draws the field and its items inside one capsule outline. Setting the current style again changes nothing, so the field keeps its radius and fill. | `CYLSearchBarView.searchBarStyle` |
| `CYLSearchBarView.fieldBackgroundImage` | An image drawn behind the field's content, clipped to its corners. | `CYLSearchBarView.fieldBackgroundImage` |
| `CYLSearchBarView.selectedItem` | The first selected item (an item with `selectable` YES that was tapped on), or nil. | `CYLSearchBarView.selectedItem` |
| `CYLSearchBarView.selectedIndex` | The index of `selectedItem`, or `NSNotFound`. | `CYLSearchBarView.selectedIndex` |
| `CYLSearchBarView.addItem(_:)` | Appends an item after the others. | `CYLSearchBarView.addItem` |
| `CYLSearchBarView.insertItem(_:at:)` | Inserts an item at an index (clamped to `items`); an item already in a bar moves here. | `CYLSearchBarView.insertItem` |
| `CYLSearchBarView.addItem(style:title:image:index:handler:)` | Creates an item and inserts it at an index; `NSNotFound` or a larger index appends it. Mirrors `-addItemWithTitle:tabBarItemImage:tabBarItemSelectedImage:index:`. | `CYLSearchBarView.addItem` |
| `CYLSearchBarView.removeItem(_:)` | Removes an item from the bar. | `CYLSearchBarView.removeItem` |
| `CYLSearchBarView.removeAllItems()` | Removes every item. | `CYLSearchBarView.removeAllItems` |
| `CYLSearchBarView.setItems(dictionaries:)` | Replaces the items with the ones the dictionaries describe (`+itemWithDictionary:`), as the cross-platform bridges send them. When only `animationLoops` and `animationSpeed` differ from the last call, the items stay and take the two valu… | `CYLSearchBarView.setItems` |
| `CYLSearchBarView.hasItem(of:)` | YES when an item of the style was appended (a text "Search" button), like `-hasPlusButton`. | `CYLSearchBarView.hasItem` |
| `CYLSearchBarView.leadingView` | A view of yours before the field (a back button); it wins over the navigation button. | `<cyl-search-bar>` slot `leading` |
| `CYLSearchBarView.showsLeadingView` | Whether the view before the field (`leadingView`, or the navigation button) is shown, without animation. YES by default; a hidden view gives its room to the field. | `CYLSearchBarView.showsLeadingView` |
| `CYLSearchBarView.setShowsLeadingView(_:animated:)` | Shows or hides the view before the field, optionally sliding it in from or out to the left edge while the field takes or gives up its room (QMUI `qmui_setShowsLeftAccessoryView:animated:`). Toggling quickly ends in the last requested state. | `CYLSearchBarView.setShowsLeadingView` |
| `CYLSearchBarView.leadingViewMargins` | The space around the view before the field in points, as padding of its slot (the Flutter `leadingViewMargins`). Zero by default. | `CYLSearchBarView.leadingAccessoryMargins` (`<cyl-search-bar leadingAccessoryMargins>`) |
| `CYLSearchBarView.leadingAccessoryViewMargins` | The same as `leadingViewMargins` (Android `leadingAccessoryViewMargins`). | `CYLSearchBarView.leadingAccessoryMargins` / `CYLSearchBar.leadingAccessoryViewMargins` (`<cyl-search-bar leadingAccessoryMargins>`) |
| `CYLSearchBarView.leadingAccessoryView` | The same view as `leadingView` (QMUI `qmui_leftAccessoryView`). | `<cyl-search-bar>` slot `leading` |
| `CYLSearchBarView.showsLeadingAccessoryView` | The same flag as `showsLeadingView`. | `CYLSearchBarView.showsLeadingAccessoryView` |
| `CYLSearchBarView.setShowsLeadingAccessoryView(_:animated:)` | The same as `setShowsLeadingView(_:animated:)`. | `CYLSearchBarView.setShowsLeadingAccessoryView` |
| `CYLSearchBarView.showsCancelButton` | Shows the Cancel button after the field. NO by default. | `CYLSearchBarView.showsCancelButton` |
| `CYLSearchBarView.setShowsCancelButton(_:animated:)` | Shows or hides the Cancel button, optionally sliding and fading it while the field takes or gives up its room (UIKit `setShowsCancelButton:animated:`, the same method as `CYLSearchBar`). Toggling quickly ends in the last requested state. | `CYLSearchBarView.setShowsCancelButton` |
| `CYLSearchBarView.cancelButtonMarginsProvider` | Returns the margins applied to the Cancel button's frame for the bar's state (`true` while editing); a negative left value moves it left and widens it (the same knob as `CYLSearchBar.cancelButtonMarginsProvider`). | `CYLSearchBarView.cancelButtonMarginsProvider` |
| `CYLSearchBarView.cancelButtonFont` | The font of the Cancel button's title; `font` when nil (the same knob as `CYLSearchBar.cancelButtonFont`). | `CYLSearchBarView.cancelButtonFont` |
| `CYLSearchBarView.cancelButtonStyle` | The look of the Cancel button: its title (the default) or a cross in a grey circle. | `CYLSearchBarView.cancelButtonStyle` |
| `CYLSearchBarView.cancelButtonTitle` | The Cancel title. The localized "Cancel" by default. | `CYLSearchBarView.cancelButtonTitle` |
| `CYLSearchBarView.cancelButtonEndsEditing` | Taps on Cancel also end editing and clear nothing. YES by default. | `CYLSearchBarView.cancelButtonEndsEditing` |
| `CYLSearchBarView.clearsTextOnCancel` | Taps on Cancel also clear the text (lapism `setTextClearOnBackPressed`). NO by default. | `CYLSearchBarView.clearsTextOnCancel` |
| `CYLSearchBarView.showsCancelButtonWhenEditing` | Shows Cancel while the bar is being edited, as a `UISearchBar` does in a search (also when `showsCancelButton` is NO). NO by default. | `CYLSearchBarView.showsCancelButtonWhenEditing` |
| `CYLSearchBarView.alwaysEnablesCancelButton` | Whether the Cancel button stays enabled while the field is not being edited (QMUI `qmui_alwaysEnableCancelButton`). NO disables it until the field has the focus. YES by default. | `CYLSearchBarView.alwaysEnablesCancelButton` |
| `CYLSearchBarView.usedAsTableHeaderView` | Whether the bar is a list's header item (QMUI `qmui_usedAsTableHeaderView`). The screens that install the bar as a table header (`CYLSearchController.installSearchBar(asHeaderOf:)`, `CYLSearchTableViewController`) set it; NO by default. | `CYLSearchBarView.usedAsTableHeaderView` |
| `CYLSearchBarView.backgroundView` | The view that draws the bar's background (QMUI `qmui_backgroundView`): the bar itself, whose `backgroundColor` is the bar's color (`CYLSearchBarAppearance.barBackgroundColor`). | N/A: the mini program has no view objects; the bar background is CSS (`CYLSearchBarAppearance.styles(…).bar`) |
| `CYLSearchBarView.scopeButtonTitles` | The titles of the scope bar under the field (`UISearchBar.scopeButtonTitles`); empty (the default) has none. The bar grows by the scope bar's height. The first title is selected; read the selection from `segmentedControl`. | `CYLSearchBarView.scopeButtonTitles` |
| `CYLSearchBarView.segmentedControl` | The scope bar, a segmented control under the field (QMUI `qmui_segmentedControl`); nil without `scopeButtonTitles`. One segment per title. The bar has no selection callback of its own: the host reads `selectedSegmentIndex` and adds its t… | `CYLSearchBarView.segmentedControl` |
| `CYLSearchBarView.isEditingBar` | Whether the bar is an editing bar (`editingBar(placeholder:actionTitle:)`): an edit field in the search bar's look, whose trailing button submits instead of cancelling. | `CYLSearchBarView.isEditingBar` |
| `CYLSearchBarView.editingSubmitHandler` | An editing bar's submit: the trimmed text, when its action button or the return key is tapped (after `-searchBarView:shouldSubmitText:` and `-searchBarViewSearchButtonClicked:`). Empty text submits nothing. | `CYLSearchBarView.editingSubmitHandler` |
| `CYLSearchBarView.editingBar(placeholder:actionTitle:)` | An editing bar: the search bar's field and look for editing a name (a tag, a title), without the magnifier, with `actionTitle` ("Add", "Done") as its trailing button, which submits through `editingSubmitHandler`, as the return key does.… | `CYLSearchBarView.editingBar` |
| `CYLSearchBarView.keyboardOverlapHandler` | After `pinToKeyboard(in:)`: how far the keyboard covers the bottom of that view, in points (0 while it is down), on every change of the keyboard; a host uses it to keep its own content above the keyboard. | `CYLSearchBarView.keyboardOverlapHandler` |
| `CYLSearchBarView.pinToKeyboard(in:)` | Pins the bar to the top of the keyboard in `view` (its keyboard layout guide, iOS 15): full width within the safe area, at the bottom while the keyboard is down, riding on the keyboard while it is up, docked or not. | `<cyl-search-bar pinsToKeyboard>` (fixed at the page's bottom, lifted by `wx.onKeyboardHeightChange`) |
| `CYLSearchBarView.clearsTextOnEndEditing` | Ending editing also clears the text (lapism `setTextClearOnClearFocus`). NO by default. | `CYLSearchBarView.clearsTextOnEndEditing` |
| `CYLSearchBarView.navigationIcon` | A built-in navigation icon. `CYLSearchBarNavigationIconNone` by default. | `CYLSearchBarView.navigationIcon` |
| `CYLSearchBarView.navigationImage` | A custom navigation icon; it wins over `navigationIcon`. | `CYLSearchBarView.navigationImage` |
| `CYLSearchBarView.navigationAccessibilityLabel` | What VoiceOver reads for the navigation button. Defaults to "Back" for the arrow and "Search" for the magnifier; a BottomSearchBar with only a `navigationImage` has no default, so set it then. | `CYLSearchBarView.navigationAccessibilityLabel` |
| `CYLSearchBarView.navigationBackgroundColor` | A circle drawn behind the navigation icon. Nil (none) by default. | `CYLSearchBarView.navigationBackgroundColor` |
| `CYLSearchBarView.navigationShadowOpacity` | The shadow of that circle, 0 to 1 (lapism `setNavigationElevation`). 0 by default. | `CYLSearchBarView.navigationShadowOpacity` |
| `CYLSearchBarView.navigationHandler` | Called on taps on the navigation button, after the delegate. | `CYLSearchBarView.navigationHandler` |
| `CYLSearchBarView.showsVoiceButton` | Shows `voiceButton` while the text is empty. NO by default. | `CYLSearchBarView.showsVoiceButton` |
| `CYLSearchBarView.voiceImage` | The voice button's icon. `mic` by default. | `CYLSearchBarView.voiceImage` |
| `CYLSearchBarView.showsSubmitButton` | Shows `submitButton` while there is text (Android `isSubmitButtonEnabled`). NO by default. | `CYLSearchBarView.showsSubmitButton` |
| `CYLSearchBarView.submitImage` | The submit button's icon. `arrow.forward.circle.fill` by default. | `CYLSearchBarView.submitImage` |
| `CYLSearchBarView.clearImage` | A custom clear button icon, shown while editing with text. Nil keeps the system clear button. | `CYLSearchBarView.clearImage` |
| `CYLSearchBarView.keyboardType` | The keyboard type (Android `inputType`). `UIKeyboardTypeDefault` by default. | `CYLSearchBarView.keyboardType` |
| `CYLSearchBarView.returnKeyType` | The return key (Android `imeOptions`). `UIReturnKeySearch` by default. | `CYLSearchBarView.returnKeyType` |
| `CYLSearchBarView.autocapitalizationType` | Automatic capitalization. `UITextAutocapitalizationTypeSentences` by default. | `CYLSearchBarView.autocapitalizationType` |
| `CYLSearchBarView.autocorrectionType` | Automatic correction. `UITextAutocorrectionTypeDefault` by default. | N/A: the mini program `<input>` has no autocorrection trait |
| `CYLSearchBarView.isSecureTextEntry` | Hides the typed characters (Android `inputType="textPassword"`). NO by default. | `CYLSearchBarView.isSecureTextEntry` |
| `CYLSearchBarView.maximumTextLength` | The longest text a person can type (Android `maxLength`); 0 means no limit. 0 by default. | `CYLSearchBarView.maximumTextLength` |
| `CYLSearchBarView.isIconified` | Shows only a search button instead of the field (Android `SearchView.isIconified`). Tapping the button opens the field and starts editing. NO by default. | `CYLSearchBarView.isIconified` |
| `CYLSearchBarView.iconifiedByDefault` | When YES, the field closes back to its icon when editing ends with no text (Android `setIconifiedByDefault`). NO by default. | `CYLSearchBarView.iconifiedByDefault` |
| `CYLSearchBarView.expansionAnimation` | How the field opens and closes. `CYLSearchBarExpansionAnimationFade` by default. | `CYLSearchBarView.expansionAnimation` |
| `CYLSearchBarView.iconPosition` | Where `iconButton` sits while iconified; the field opens from there. `CYLSearchBarIconPositionTrailing` by default. | `CYLSearchBarView.iconPosition` |
| `CYLSearchBarView.animationDuration` | The length of the opening and closing animations, in seconds. 0.3 by default. | `CYLSearchBarView.animationDuration` |
| `CYLSearchBarView.mode` | One field (`CYLSearchBarModeSingle`, the default) or several searches side by side (`CYLSearchBarModeMultiple`, iammert `MultiSearchView`). The text style (`placeholder`, `font`, `textColor`, `placeholderColor`, the keyboard options, `ma… | `CYLSearchBarView.mode` |
| `CYLSearchBarView.searches` | `CYLSearchBarModeMultiple`: the texts of the searches, completed searches first, then the one being typed. | `CYLSearchBarView.searches` |
| `CYLSearchBarView.selectedSearchIndex` | `CYLSearchBarModeMultiple`: the index of the selected search in `searches`, or `NSNotFound` when none is selected. | `CYLSearchBarView.selectedSearchIndex` |
| `CYLSearchBarView.isEditingNewSearch` | `CYLSearchBarModeMultiple`: YES while a new search is being typed (MultiSearchView `isInSearchMode`). | `CYLSearchBarView.isEditingNewSearch` |
| `CYLSearchBarView.newSearchButton` | `CYLSearchBarModeMultiple`: the button at the trailing end; it starts a new search, or completes the one being typed. VoiceOver reads it as "New search". | N/A: the mini program has no view objects; `<cyl-search-bar mode="multiple">` draws it |
| `CYLSearchBarView.minimumTextLength` | `CYLSearchBarModeMultiple`: a search shorter than this is dropped by `-completeSearch`. 3 by default, as in MultiSearchView. | `CYLSearchBarView.minimumTextLength` |
| `CYLSearchBarView.searchIndicatorColor` | `CYLSearchBarModeMultiple`: the color of the indicator under the selected search and of `newSearchButton`; the tint color when nil. | `CYLSearchBarView.searchIndicatorColor` |
| `CYLSearchBarView.unselectedSearchAlpha` | `CYLSearchBarModeMultiple`: the opacity of the searches that are not selected, 0 to 1. 0.5 by default. | `CYLSearchBarView.unselectedSearchAlpha` |
| `CYLSearchBarView.searchFieldWidth` | `CYLSearchBarModeMultiple`: the width of the field of a new search, in points (at least 44). 160 by default. | `CYLSearchBarView.searchFieldWidth` |
| `CYLSearchBarView.newSearchImage` | `CYLSearchBarModeMultiple`: the icon of `newSearchButton`. The core image `CYLSearchMagnifier` by default. | `CYLSearchBarView.newSearchImage` |
| `CYLSearchBarView.removeSearchImage` | `CYLSearchBarModeMultiple`: the icon of the remove button on the selected search. `xmark.circle.fill` by default. | `CYLSearchBarView.removeSearchImage` |
| `CYLSearchBarView.beginNewSearch()` | `CYLSearchBarModeMultiple`: starts a new search and shows the keyboard (MultiSearchView `search`). Does nothing while a search is being typed, or in `CYLSearchBarModeSingle`. | `CYLSearchBarView.beginNewSearch` |
| `CYLSearchBarView.completeSearch()` | `CYLSearchBarModeMultiple`: completes the search being typed (`completeSearch`). It becomes the selected search, or is dropped when shorter than `minimumTextLength`. | `CYLSearchBarView.completeSearch` |
| `CYLSearchBarView.addSearch(_:)` | `CYLSearchBarModeMultiple`: adds a completed search without typing it, and selects it. An empty text is ignored. | `CYLSearchBarView.addSearch` |
| `CYLSearchBarView.selectSearch(at:)` | `CYLSearchBarModeMultiple`: selects a search, like a tap on it. | `CYLSearchBarView.selectSearch` |
| `CYLSearchBarView.removeSearch(at:)` | `CYLSearchBarModeMultiple`: removes a search, like a tap on its remove button. The next search is selected, or the previous one when the last search went away. | `CYLSearchBarView.removeSearch` |
| `CYLSearchBarView.init(frame:)` | — | `new CYLSearchBarView(…)` |
| `CYLSearchBarView.init(coder:)` | Creates the bar from an archive (a storyboard or a XIB). | N/A: no archives in the mini program (the state is restored with `decodeRestorableState`) |
| `CYLSearchBarView.setText(_:submit:)` | Sets the text and, when `submit` is YES and the text is not empty, submits it as if the Search key were tapped (MaterialSearchView `setQuery`, lapism `setTextQuery`). | `CYLSearchBarView.setText` |
| `CYLSearchBarView.submit()` | Submits the current text: asks `-searchBarView:shouldSubmitText:`, then calls `-searchBarViewSearchButtonClicked:`. Returns NO when the text is empty or the delegate refused it. | `CYLSearchBarView.submit` |
| `CYLSearchBarView.submitFromKeyboard()` | What the keyboard's search key does: `submit()`, and on an editing bar the editing submit (`editingSubmitHandler` with the trimmed text, after the delegate's checks). For a host that holds a submit back in `-searchBarView:shouldSubmitTex… | `CYLSearchBarView.submitFromKeyboard` |
| `CYLSearchBarView.showKeyboard()` | Starts editing and shows the keyboard. | `CYLSearchBarView.showKeyboard` |
| `CYLSearchBarView.pushesOnTap` | Whether a tap on the field does not edit but calls `onFirstLevelTap` (and `performFirstLevelTap()`): the bar of a first-level page (a tab root) shows the whole search look and a tap pushes the second-level search page. NO by default; no… | `CYLSearchBarView.pushesOnTap` |
| `CYLSearchBarView.onFirstLevelTap` | Called when the field of a `pushesOnTap` bar is tapped: push the second-level search page. The second-level page's bar brings its back button in and shrinks alongside the push (`embedInNavigationBar(of:)` does it), so the host only pushes. | `CYLSearchBarView.onFirstLevelTap` |
| `CYLSearchBarView.performFirstLevelTap()` | The tap of a first-level bar, also callable from code: runs `onFirstLevelTap`. | `CYLSearchBarView.performFirstLevelTap` |
| `CYLSearchBarView.isBackButtonShown` | Whether the back button (the navigation arrow before the field) is fully shown. | `CYLSearchBarView.isBackButtonShown` |
| `CYLSearchBarView.backButtonProgress` | How far the bar's own back button (its navigation arrow before the field) is in: 1 while it is shown, 0 while it is hidden, and in between while it is set by hand. It is for a host that puts the bar where no navigation controller supplie… | `CYLSearchBarView.backButtonProgress` |
| `CYLSearchBarView.showBackButton(animated:)` | Brings the back button (the navigation arrow) in from the left, the field shrinking to make room. | `CYLSearchBarView.showBackButton` |
| `CYLSearchBarView.hideBackButton(animated:)` | Takes the back button out to the left, the field growing back. | `CYLSearchBarView.hideBackButton` |
| `CYLSearchBarView.hideBackButton(animated:completion:)` | Takes the back button out to the left, the field growing back, then calls `completion` exactly once: when it is out (at once without animation or when it already is), or when a later call to show it again took over. | `CYLSearchBarView.hideBackButton` |
| `CYLSearchBarView.goBack()` | Does what a tap on the back arrow does (the React Native `goBack` command): while the arrow is shown it slides out first, then the back-button tap callback fires; without an arrow it fires at once. The callback is `backHandler` of the `C… | `CYLSearchBarView.goBack` |
| `CYLSearchBarView.saveFieldLook()` | Takes the values a preset changes as they are now; calling the result puts them back (for a host whose preset can be taken back: the plain preset is not the look of a new bar, which has the navigation field look). | `CYLSearchBarView.saveFieldLook` |
| `CYLSearchBarView.focusesOnAppear` | Whether the field takes focus (and the keyboard, with the search key, shows) every time the bar appears on screen, like a `viewDidAppear`: the first time its page is entered, after a push and pop, and after the app returns from the backg… | `CYLSearchBarView.focusesOnAppear` |
| `CYLSearchBarView.pageDepth` | The depth of the page the bar is on, set by a host that has no navigation controller to read: 0 is a first-level page, 1 or more a second-level or deeper one. -1 (the default) reads the navigation stack (`isOnSecondLevelOrDeeperPage`). | `CYLSearchBarView.pageDepth` |
| `CYLSearchBarView.dismissesKeyboardOnOutsideTouch` | Whether a touch anywhere in the window outside this bar (a tap, or the start of a scroll or drag in any container) hides the keyboard while the field is editing: CYLDeallocBlockExecutor's `didTouchOutside`, observed only while editing. Y… | `CYLSearchBarView.dismissesKeyboardOnOutsideTouch` |
| `CYLSearchBarView.hideKeyboard()` | Ends editing and hides the keyboard. | `CYLSearchBarView.hideKeyboard` |
| `CYLSearchBarView.setIconified(_:animated:)` | Opens or closes the field, with `expansionAnimation` when `animated` is YES. Opening also starts editing. | `CYLSearchBarView.setIconified` |
| `CYLSearchBarView.encodeRestorableState(with:)` | Saves the text, whether it is editing and whether it is iconified (`onSaveInstanceState`). | `CYLSearchBarView.encodeRestorableState` |
| `CYLSearchBarView.decodeRestorableState(with:)` | Restores the text, the iconified state and editing (`onRestoreInstanceState`). | `CYLSearchBarView.decodeRestorableState` |
| `CYLSearchBarView.traitCollectionDidChange(_:)` | — | N/A: system colors (the page styles) follow the color mode by themselves |
| `CYLSearchBarView.tintColorDidChange()` | — | N/A: no inherited tint in the mini program (`searchIndicatorColor` and the colors are properties) |
| `CYLSearchBarView.embedsInNavigationBar` | Whether a bar placed directly in a view controller's view moves to the navigation bar when it appears. true by default; set false to keep it where you put it. `embedInNavigationBar(of:)` moves it at once. | N/A: a component cannot give a page a navigation bar at run time (`"navigationStyle": "custom"` is page config), so there is no default move; `<cyl-search-navigation-bar>` is the entry and a page declares it |
| `CYLSearchBarView.didMoveToSuperview()` | — | N/A: a UIKit view life cycle override (iOS resumes the icon animation there; the mini program builds the component from the model, so the engine view of the item starts with it) |
| `CYLSearchBarView.didMoveToWindow()` | — | N/A: a UIKit view life cycle override (iOS resumes the icon animation there; the mini program builds the component from the model, so the engine view of the item starts with it) |
| `CYLSearchBarView.isEmbeddedInNavigationBar` | True after `embedInNavigationBar(of:)`: the bar is the title view of a navigation bar and fills its width. | `CYLSearchBarView.isEmbeddedInNavigationBar` |
| `CYLSearchBarView.intrinsicContentSize` | — | `CYLSearchBarView.intrinsicContentSize` |
| `CYLSearchBarView.sizeThatFits(_:)` | — | N/A: the mini program measures a component from its declaration (`intrinsicContentSize` gives the height) |
| `CYLSearchBarView.point(inside:with:)` | — | N/A: the mini program sets a touch area in the declaration |
| `CYLSearchBarView.layoutSubviews()` | — | N/A: the mini program lays a component out from its declaration |
| `CYLSearchBarView.textFieldShouldBeginEditing(_:)` | Asks the delegate whether editing may start; a refusal reports a tap instead. | N/A: a UIKit protocol conformance (the components report the same events to the model) |
| `CYLSearchBarView.textFieldShouldReturn(_:)` | The return key submits the text. | N/A: a UIKit protocol conformance (the components report the same events to the model) |
| `CYLSearchBarView.textField(_:shouldChangeCharactersIn:replacementString:)` | Enforces `maximumTextLength`; deleting is always allowed. | N/A: a UIKit protocol conformance (the components report the same events to the model) |
| `CYLSearchBarView.textFieldDidBeginEditing(_:)` | Reports the start of editing. | N/A: a UIKit protocol conformance (the components report the same events to the model) |
| `CYLSearchBarView.textFieldDidEndEditing(_:)` | Clears the text and closes to the icon when configured, then reports the end of editing. | N/A: a UIKit protocol conformance (the components report the same events to the model) |
| `CYLSearchBarView.becomeFirstResponder()` | Starts editing in the text field. | `CYLSearchBarView.becomeFirstResponder` |
| `CYLSearchBarView.resignFirstResponder()` | Ends editing; the bar itself also gives up first responder as UIKit expects. | `CYLSearchBarView.resignFirstResponder` |
| **class `CYLSearchBarItem`** | One element after the text of a `CYLSearchBarView`: a model independent of its view, like `CYLFlatDesignTabBarItem`. Append it with `-[CYLSearchBarView addItem:]`; its view is `itemView`. | `CYLSearchBarItem` |
| `CYLSearchBarItem.style` | How the item looks (icon, divider or text); set when the item is created. | `CYLSearchBarItem.style` |
| `CYLSearchBarItem.title` | The text of a text item, and the VoiceOver label of an icon item without `accessibilityLabel`. | `CYLSearchBarItem.title` |
| `CYLSearchBarItem.image` | The icon (a template image is tinted with `tintColor`). | `CYLSearchBarItem.image` |
| `CYLSearchBarItem.selectedImage` | The icon while `selected` is YES; nil uses `image`. | `CYLSearchBarItem.selectedImage` |
| `CYLSearchBarItem.animatedImage` | An animated icon (`+[UIImage animatedImageWithImages:duration:]`), drawn instead of `image` when set. | `CYLSearchBarItem.animatedImage` |
| `CYLSearchBarItem.animationURL` | An animated icon file (Lottie .json, .pag, .riv, .svga, .gif), drawn by the item's `CYLTagButton` (a `CYLAnimatedItemView`) when the app adds the engine of its type (`CYLAnimatedItem/<Type>`; the core adds none) and played on each tap. O… | `CYLSearchBarItem.animationURL` |
| `CYLSearchBarItem.animationLoops` | Whether `animationURL` plays again after each pass; NO plays once on each tap. The same on every platform. | `CYLSearchBarItem.animationLoops` |
| `CYLSearchBarItem.animationSpeed` | The playback speed of `animationURL`; 1 is the file's own. An engine without speed ignores it. The same on every platform. | `CYLSearchBarItem.animationSpeed` |
| `CYLSearchBarItem.restartAnimation()` | Plays `animationURL` again from the start, as a tap does. Does nothing without an animation. The same on every platform. | `CYLSearchBarItem.restartAnimation` |
| `CYLSearchBarItem.imageSize` | The icon size; zero uses 20 x 20 pt. | `CYLSearchBarItem.imageSize` |
| `CYLSearchBarItem.itemAccessibilityLabel` | What VoiceOver reads; nil reads `title`. | `CYLSearchBarItem.itemAccessibilityLabel` |
| `CYLSearchBarItem.itemAccessibilityIdentifier` | A test identifier for the item view. | `CYLSearchBarItem.itemAccessibilityIdentifier` |
| `CYLSearchBarItem.isEnabled` | NO dims the item and ignores taps. YES by default. | `CYLSearchBarItem.isEnabled` |
| `CYLSearchBarItem.isSelectable` | YES makes each tap toggle `selected` (a filter that stays on). NO by default. | `CYLSearchBarItem.isSelectable` |
| `CYLSearchBarItem.isSelected` | The selected state (drawn with `selectedImage`, `selectedBackgroundColor` and the selected title attributes). | `CYLSearchBarItem.isSelected` |
| `CYLSearchBarItem.tintColor` | The icon and title color; nil uses the bar's `itemTintColor`. | `CYLSearchBarItem.tintColor` |
| `CYLSearchBarItem.backgroundColor` | The item background; nil is clear. | `CYLSearchBarItem.backgroundColor` |
| `CYLSearchBarItem.selectedBackgroundColor` | The item background while selected; nil uses `backgroundColor`. | `CYLSearchBarItem.selectedBackgroundColor` |
| `CYLSearchBarItem.contentInsets` | Space around the icon and title inside the item; `UIEdgeInsetsZero` uses the style's default. | `CYLSearchBarItem.contentInsets` |
| `CYLSearchBarItem.automaticCornerRadius` | `cornerRadius` that follows the item: 10 pt with a background, square without one. | `CYLSearchBarItemCornerRadiusAutomatic` (exported with the bar item) |
| `CYLSearchBarItem.cornerRadius` | The corner radius of the item's background and border, in points: 0 is square, `cylAnimatedItemCornerRadiusCapsule` a capsule, `automaticCornerRadius` (the default) 10 pt with a background and square without one. The icon, the background… | `CYLSearchBarItem.cornerRadius` |
| `CYLSearchBarItem.borderColor` | The border color of the item's own outline; nil (the default) draws none. | `CYLSearchBarItem.borderColor` |
| `CYLSearchBarItem.borderWidth` | The width of the item's own outline, in points; 0 by default. | `CYLSearchBarItem.borderWidth` |
| `CYLSearchBarItem.itemHeight` | The height of the item in points; 0 (the default) is the 36 pt touch size. | `CYLSearchBarItem.itemHeight` |
| `CYLSearchBarItem.imagePositionAdjustment` | Moves the icon without changing the item's size. | `CYLSearchBarItem.imagePositionAdjustment` |
| `CYLSearchBarItem.titlePositionAdjustment` | Moves the title without changing the item's size. | `CYLSearchBarItem.titlePositionAdjustment` |
| `CYLSearchBarItem.badgeValue` | The badge text; nil hides the badge, an empty string draws a dot. | `CYLSearchBarItem.badgeValue` |
| `CYLSearchBarItem.badgeColor` | The badge background; nil is system red. | `CYLSearchBarItem.badgeColor` |
| `CYLSearchBarItem.badgeSize` | The smallest size of a text badge: width and height are floors, and the width stays at least the height. `.zero` (the default) leaves CYLBadge's size from the text. A dot ignores it. | `CYLSearchBarItem.badgeSize` |
| `CYLSearchBarItem.badgeContentInsets` | The space around a text badge's text, per edge; unequal sides move the text. A dot ignores it. The default is 4 on every edge, the size CYLBadge's horizontal margin of 8 drew before. | `CYLSearchBarItem.badgeContentInsets` |
| `CYLSearchBarItem.badgePositionAdjustment` | Moves the badge from the icon's top trailing corner. | `CYLSearchBarItem.badgePositionAdjustment` |
| `CYLSearchBarItem.handler` | Called on each tap, after `-searchBarView:didSelectItem:`. | `CYLSearchBarItem.handler` |
| `CYLSearchBarItem.searchBarView` | The bar the item was appended to; nil before `-addItem:` and after `-removeItem:`. | `CYLSearchBarItem.searchBarView` |
| `CYLSearchBarItem.index` | The item's position in its bar's `items`; `NSNotFound` when it is in no bar. | `CYLSearchBarItem.index` |
| `CYLSearchBarItem.itemView` | The item's view, a `CYLTagButton` (CollectionViewClassifyMenu) created on first use. The bar adds it inside its field and sends its taps to `-searchBarView:didSelectItem:` and `handler`. | N/A: the mini program has no view objects; `<cyl-search-bar>` draws the item with CollectionViewClassifyMenu's `<cyl-tag-button>` from `CYLSearchBarItem.tagButtonProperties()` |
| `CYLSearchBarItem.init(style:title:image:)` | An item of the given style with a title and an icon. | `new CYLSearchBarItem(…)` |
| `CYLSearchBarItem.init(title:image:)` | An icon item, or a text item when the title is set and the image is nil. | `new CYLSearchBarItem(…)` |
| `CYLSearchBarItem.init(title:image:selectedImage:)` | Like `-initWithTitle:image:`, with an icon for the selected state. | `new CYLSearchBarItem(…)` |
| `CYLSearchBarItem.iconItem(image:title:handler:)` | An icon item: the title is what VoiceOver reads. | `CYLSearchBarItem.iconItem` |
| `CYLSearchBarItem.textItem(title:handler:)` | A text item (a "Search" button). | `CYLSearchBarItem.textItem` |
| `CYLSearchBarItem.divider()` | A divider between two items. | `CYLSearchBarItem.divider` |
| `CYLSearchBarItem.item(dictionary:)` | An item from plain values, for the cross-platform wrappers (Flutter, React Native): `style` (`icon`, `divider`, `text`), `title`, `image` (`camera`, `mic`, `search`, `back`, else an asset or SF Symbol name), `accessibilityIdentifier`, `i… | `CYLSearchBarItem.item` |
| `CYLSearchBarItem.setTitleTextAttributes(_:for:)` | The title attributes for a state (`UIControlStateNormal`, `UIControlStateSelected`, `UIControlStateDisabled`). | `CYLSearchBarItem.setTitleTextAttributes` |
| `CYLSearchBarItem.titleTextAttributes(for:)` | The title attributes set for a state, or nil. | `CYLSearchBarItem.titleTextAttributes` |
| `CYLSearchBarItem.setBadgeTextAttributes(_:for:)` | The badge text attributes for a state. CYLBadge takes the font and the foreground color; other keys have no effect. | `CYLSearchBarItem.setBadgeTextAttributes` |
| `CYLSearchBarItem.badgeTextAttributes(for:)` | The badge text attributes set for a state, or nil. | `CYLSearchBarItem.badgeTextAttributes` |
| `CYLSearchBarItem.actualBadgeSuperView()` | The view the badge is drawn in (the item view). | N/A: the mini program has no view objects; the badge is drawn by the item's `<cyl-tag-button>` |
| **protocol `CYLSearchControllerDelegate`** | What a `CYLSearchController` asks of its owner (QMUI `QMthe system search controllerDelegate`): the search results (called on every text change) and the data source and delegate of the results table view, plus optional life cycle callbacks. | `CYLSearchControllerDelegate` |
| `CYLSearchControllerDelegate.-searchController:updateResultsForSearchString:` | Called when the text of the search bar changes, also with "" (the first activation, all text deleted, the clear button), as UIKit does. Reload `searchController.tableView` here. | `CYLSearchControllerDelegate.searchControllerUpdateResultsForSearchString` |
| `CYLSearchControllerDelegate.-searchController:didLoadSearchResultsTableView:` | Called once when the results table view is created, to register cells or change its style. | `CYLSearchControllerDelegate.searchControllerDidLoadSearchResultsTableView` |
| `CYLSearchControllerDelegate.-searchController:willShowEmptyView:` | Called before the empty view is shown, to change its look. | `CYLSearchControllerDelegate.searchControllerWillShowEmptyView` |
| **class `CYLSearchController`** | A search over `contentsViewController`: the core's search field `searchBar` (`CYLSearchBarView`), and, while the search is active, a page below the field with the launch view (recent searches or suggestions) while the text is empty, the… | `CYLSearchController` |
| `CYLSearchController.searchResultsDelegate` | The owner of the results: its data source and delegate drive the results table view, and it is told about the text and the life cycle. Held weakly. | `CYLSearchController.searchResultsDelegate` |
| `CYLSearchController.searchResultsController` | The view controller that shows the results: a table view controller unless the controller was created with `init(contentsViewController:resultsViewController:)`. | N/A: the mini program has no view controllers; `<cyl-search>` draws the results inside `cyl-refresh` |
| `CYLSearchController.searchBar` | The search field, the core's `CYLSearchBarView`; use it as a table header or in a navigation item. | `CYLSearchController.searchBar` |
| `CYLSearchController.tableView` | The results table view; `nil` unless the results controller is a `UITableViewController`. | N/A: the mini program has no view objects; `<cyl-search>` draws the results list from `CYLSearchView.searchResults` |
| `CYLSearchController.highlightsResultMatches` | Gives the first match of the search text in each row of the results table `resultMatchHighlightColor` (the tint color by default), after `searchResultsDelegate` configured the row. While it is on, the table's `dataSource` is a forwarding… | `CYLSearchController.highlightsResultMatches` |
| `CYLSearchController.resultMatchHighlightColor` | The color of the highlighted match; nil uses the tint color. | `CYLSearchController.resultMatchHighlightColor` |
| `CYLSearchController.launchView` | A view shown over the contents below the field while the search is active and the text is empty (QMUI `launchView`); nil shows none. | `CYLSearchController.launchView` |
| `CYLSearchController.showsSuggestionsLaunchView` | Whether `launchView` is the built-in one (the recent searches of `historyStore`, else `suggestions`, as tags). | `CYLSearchController.showsSuggestionsLaunchView` |
| `CYLSearchController.suggestions` | The suggestions of the built-in launch view. | `CYLSearchController.suggestions` |
| `CYLSearchController.dimmingColor` | The color of a dimming view over the contents while the search is active and the text is empty (no launch view); a tap on it leaves the search. nil shows none. | `CYLSearchController.dimmingColor` |
| `CYLSearchController.isActive` | Whether the search is active; setting it does not animate. | `CYLSearchController.isActive` |
| `CYLSearchController.alwaysShowsSearchResultsController` | Shows the results view controller even while the text is empty (QMUI `qmui_alwaysShowsSearchResultsController`); the launch view is dropped. | `CYLSearchController.alwaysShowsSearchResultsController` |
| `CYLSearchController.supportsSwipeToDismissSearch` | Whether a swipe from the left screen edge leaves the search while it is active. NO by default. | `CYLSearchController.supportsSwipeToDismissSearch` |
| `CYLSearchController.swipeGestureRecognizer` | The recognizer of the swipe; nil until the search was first active with `supportsSwipeToDismissSearch`. | N/A: the mini program has no gesture recognizers; `<cyl-search>` reads the touch events and asks `cylEdgeSwipeBegins` / `CYLSearchController.gestureRecognizerShouldBegin` |
| `CYLSearchController.searchBarMaxY` | The bottom edge of the search field in the coordinates of its window; 0 while it is not in a window. | `CYLSearchController.searchBarMaxY` |
| `CYLSearchController.isEmptyViewShowing` | Whether an empty view is showing. | `CYLSearchController.isEmptyViewShowing` |
| `CYLSearchController.noResultsText` | The text of the empty view `CYLSearchController` shows by itself when the text is not empty and the results table has no row; nil shows none. | `CYLSearchController.noResultsText` |
| `CYLSearchController.historyStore` | The history of submitted queries the built-in launch view shows; a return key or a tapped tag submits. | `CYLSearchController.historyStore` |
| `CYLSearchController.historyDidChangeNotification` | Posted when a submitted query is added to `historyStore`; `userInfo["query"]` is the query. | `CYLSearchController.historyDidChangeNotification` |
| `CYLSearchController.init(contentsViewController:resultsViewController:)` | Creates a search controller for `contentsViewController` that shows its results in `resultsViewController` (QMUI `initWithContentsViewController:resultsViewController:`). | `new CYLSearchController(…)` |
| `CYLSearchController.init(contentsViewController:resultsTableViewStyle:)` | Creates a search controller whose results are a table view of `resultsTableViewStyle` (QMUI `initWithContentsViewController:resultsTableViewStyle:`). | `new CYLSearchController(…)` |
| `CYLSearchController.init(contentsViewController:)` | Creates a search controller with a plain results table view (QMUI `initWithContentsViewController:`). | `new CYLSearchController(…)` |
| `CYLSearchController.init(coder:)` | Not available: create the controller with its contents view controller. | N/A: no archives in the mini program (the state is restored with `decodeRestorableState`) |
| `CYLSearchController.setActive(_:animated:)` | Enters or leaves the search (QMUI `setActive:animated:`). | `CYLSearchController.setActive` |
| `CYLSearchController.searchOpen` | Whether the search is active (`CYLSearchView.searchOpen`); the same as `isActive`. | `CYLSearchController.isSearchOpen` |
| `CYLSearchController.showSearch(animated:)` | Starts the search with animation (`CYLSearchView.showSearch(animated:)`); `setActive(true, animated:)`. | `CYLSearchController.showSearch` |
| `CYLSearchController.closeSearch(animated:)` | Leaves the search (`CYLSearchView.closeSearch(animated:)`); `setActive(false, animated:)`. | `CYLSearchController.closeSearch` |
| `CYLSearchController.installSearchBar(asHeaderOf:)` | Shows the search field as the table view's header (QMUI `qmui_usedAsTableHeaderView`) and keeps this controller alive as long as the table view lives. It also sets the table's estimated row, header and footer heights to 0, adds the botto… | `CYLSearchController.installSearchBar` |
| `CYLSearchController.install(in:)` | Puts the search field into `navigationItem` as its title view (`embedInNavigationBar(of:)` of the core), and keeps this controller alive with the contents view controller (a caller who drops its own reference does not crash on the first… | `<cyl-search inline>` (drawn in place, always open) |
| `CYLSearchController.snapsHeaderSearchBar` | Whether a header search field settles fully shown or fully hidden when a drag ends. YES by default. | `CYLSearchController.snapsHeaderSearchBar` |
| `CYLSearchController.showEmptyView(text:detailText:buttonTitle:buttonAction:)` | Shows an empty view with a text, a detail text and a button over the results (QMUI `showEmptyViewWithText:detailText:buttonTitle:buttonAction:`); nothing happens while the text is empty. | `CYLSearchController.showEmptyView` |
| `CYLSearchController.showEmptyView(scenario:)` | Shows one of CYLTableViewPlaceHolder's scenarios over the results; nothing happens while the text is empty. | `CYLSearchController.showEmptyViewForScenario` |
| `CYLSearchController.hideEmptyView()` | Removes the empty view. | `CYLSearchController.hideEmptyView` |
| `CYLSearchController.searchBarViewDidBeginEditing(_:)` | The field began editing: the search becomes active, unless `activatesOnEditing` is NO. | N/A: a UIKit protocol conformance (the components report the same events to the model) |
| `CYLSearchController.searchBarView(_:textDidChange:)` | The text changed: the results update. | N/A: a UIKit protocol conformance (the components report the same events to the model) |
| `CYLSearchController.searchBarViewCancelButtonClicked(_:)` | Cancel was tapped: the search ends. | N/A: a UIKit protocol conformance (the components report the same events to the model) |
| `CYLSearchController.gestureRecognizerShouldBegin(_:)` | The swipe begins only while the search is active. | `CYLSearchController.gestureRecognizerShouldBegin` |
| `CYLSearchController.gestureRecognizer(_:shouldBeRequiredToFailBy:)` | The navigation controller's pop gestures wait for the search swipe to fail. | N/A: WeChat's swipe back belongs to the client; a page cannot order its own gestures against it |
| **class `CYLSearchIconEngines`** | The animation engines that can play the animated search icon, by the type names of CYLAnimatedItem. An engine is in the app when the app adds its CYLAnimatedItem subspec (`CYLAnimatedItem/Lottie`, `/GIF`, `/Rive`, `/PAG`, `/SVGA`). | `CYLSearchIconEngines` |
| `CYLSearchIconEngines.lottie` | The Lottie engine (a `.json` or `.lottie` file). | `CYLSearchIconEngines.lottie` |
| `CYLSearchIconEngines.gif` | The GIF engine. | `CYLSearchIconEngines.gif` |
| `CYLSearchIconEngines.rive` | The Rive engine (`icons.riv`: artboard `SEARCH`, state machine `SEARCH_Interactivity`, input `active`). | `CYLSearchIconEngines.rive` |
| `CYLSearchIconEngines.pag` | The PAG engine. | `CYLSearchIconEngines.pag` |
| `CYLSearchIconEngines.svga` | The SVGA engine. | `CYLSearchIconEngines.svga` |
| `CYLSearchIconEngines.all` | Every engine type, in the order the bar prefers one when the app names none and only one is in the build. | `CYLSearchIconEngines.all` |
| `CYLSearchIconEngines.available` | The engines the app loaded: those registered with the animator registry (what plays a file at run time), or whose CYLAnimatedItem subspec is in the build. The build switch alone misses Rive, SVGA and GIF under Swift Package Manager. | `CYLSearchIconEngines.available` |
| **class `CYLSearchLoadErrorPage`** | Covers `container` (the view that wraps the web page) with a CYLTableViewPlaceHolder scenario while the state has failed (`CYLSearchPageLoadState.showsFailure`) and removes it when a load starts again or the page is left. Its Retry actio… | `CYLSearchLoadErrorPage` |
| `CYLSearchLoadErrorPage.retryHandler` | Called after the Retry action started the retry; the app reloads the page here. | `CYLSearchLoadErrorPage.retryHandler` |
| `CYLSearchLoadErrorPage.scenario` | The scenario shown for a failed load: a message with a Retry button by default, and the state's `failureDescription` as a hint above the button when there is one. Set it before the failure. | `CYLSearchLoadErrorPage.scenario` |
| `CYLSearchLoadErrorPage.isShowing` | Whether the error page shows now. | `CYLSearchLoadErrorPage.isShowing` |
| `CYLSearchLoadErrorPage.init(state:container:)` | An error page in `container` that follows `state` until `stop()` or until this object goes. | `new CYLSearchLoadErrorPage(…)` |
| `CYLSearchLoadErrorPage.stop()` | Stops following the state and removes the error page. | `CYLSearchLoadErrorPage.stop` |
| **class `CYLSearchLoadProgressHUD`** | Shows the load of a page as a thin bar along the top edge of `container` (the view that wraps the web page): it fills with the state's progress while a page loads and ends when the page finishes, fails or is left. It follows the state as… | `CYLSearchLoadProgressHUD` |
| `CYLSearchLoadProgressHUD.hud` | The HUD that draws the bar (`progressStyle` is `.topBar`): set its `foregroundColor` or `topBarHeight` to restyle it. | `CYLSearchLoadProgressHUD.visible` and `CYLSearchLoadProgressHUD.fraction` (no HUD view object; the page draws a bar from them, `onChange` runs `setData`) |
| `CYLSearchLoadProgressHUD.init(state:container:)` | A bar in `container` that follows `state` until `stop()` or until this object goes. | `new CYLSearchLoadProgressHUD(…)` |
| `CYLSearchLoadProgressHUD.stop()` | Stops following the state and ends the bar. | `CYLSearchLoadProgressHUD.stop` |
| **class `CYLSearchNavigationBar`** | A navigation bar the core creates for a view controller that has none, holding the search bar as its title view, attached to the top edge so its background reaches under the status bar. | `CYLSearchNavigationBar` |
| `CYLSearchNavigationBar.standardHeight` | The height of a navigation bar below the status bar, 44 pt. | `CYLSearchNavigationBar.standardHeight` |
| `CYLSearchNavigationBar.init(frame:)` | — | `new CYLSearchNavigationBar(…)` |
| `CYLSearchNavigationBar.backHandler` | Called when the back button is tapped (a bar made with `showsBackButton`); the bar itself never pops, the host decides (a Flutter route pops, a React Native screen closes). | `CYLSearchNavigationBar.backHandler` |
| `CYLSearchNavigationBar.holding(_:)` | A navigation bar holding `searchBar` as its title view, with the bar set up for it (36 pt field, no side inset of its own, `isEmbeddedInNavigationBar`). The bridges use it as the content of their native view. | `CYLSearchNavigationBar.holding` |
| `CYLSearchNavigationBar.holding(_:showsBackButton:)` | As `holding(_:)`, and with `showsBackButton` the bar has the back button of a second-level page on its leading side (a root item titled "Back" below the item of the search bar); the search bar takes the width that is left. A tap on it ca… | `CYLSearchNavigationBar.holding` |
| `CYLSearchNavigationBar.navigationBar(_:shouldPop:)` | The back button was tapped: the host's `backHandler` runs, the bar keeps its items. | `CYLSearchNavigationBar.navigationBar` |
| `CYLSearchNavigationBar.position(for:)` | Attached to the top edge: the background extends under the status bar. | N/A: WeChat's custom navigation bar always reaches under the status bar (`<cyl-search-navigation-bar>` pads by `statusBarHeight`) |
| `CYLSearchBarView.embedInNavigationBar(of:)` | Puts this bar into the navigation bar of `viewController` and returns that navigation bar; a navigation bar always exists afterwards. With a `navigationController` the bar becomes the `navigationItem`'s title view and the controller's ow… | `<cyl-search-navigation-bar>` (a page with `"navigationStyle": "custom"` declares it; a page cannot be given a bar at run time) |
| `CYLSearchBarView.applyNavigationFieldStyle()` | The look of the input box of a navigation bar, the one every screen uses and the look of a new bar: a bordered capsule (`.bordered`, corner radius 18) with a soft shadow, an opaque white (light) or black (dark) fill, no magnifier, 16 pt… | `CYLSearchBarView.applyNavigationFieldStyle` |
| **enum `CYLSearchBarPreset`** | The looks of a search bar the core ships, one per tab of the example (`CYLSearchBarView.applyPreset(_:)`); the same names on every platform. | `CYLSearchBarPreset` |
| `CYLSearchBarPreset.navigationField` | The navigation field, the Discover look (bordered capsule radius 18, soft shadow, no magnifier, opaque fill). | `CYLSearchBarPreset.navigationField` |
| `CYLSearchBarPreset.pill` | A borderless full capsule with a magnifier. | `CYLSearchBarPreset.pill` |
| `CYLSearchBarPreset.rounded` | A borderless rounded rectangle (radius 10) with a magnifier. | `CYLSearchBarPreset.rounded` |
| `CYLSearchBarPreset.outlined` | A bordered rounded rectangle (radius 8) with a magnifier. | `CYLSearchBarPreset.outlined` |
| `CYLSearchBarPreset.centeredCapsule` | A bordered full capsule with a magnifier, a soft shadow and a centered placeholder. | `CYLSearchBarPreset.centeredCapsule` |
| `CYLSearchBarView.applyPreset(_:)` | Applies one of the core's looks. Every preset starts from the plain look, so applying another one replaces the first. Call it before `addItem(_:)` and `embedInNavigationBar(of:)`. | `CYLSearchBarView.applyPreset` |
| **class `CYLSearchPageLifecycle`** | Runs a teardown when a page object (a web view, a page view controller) deallocates: remove its KVO observers, script handlers and refresh handler there. The teardown must not capture the page itself. | `CYLSearchPageLifecycle` |
| `CYLSearchPageLifecycle.onPageDealloc(_:teardown:)` | Calls `teardown` once, on the thread the page deallocates on; returns the identifier for `cancelTeardown(_:identifier:)`. | `CYLSearchPageLifecycle.onPageDealloc` |
| `CYLSearchPageLifecycle.cancelTeardown(_:identifier:)` | Cancels a teardown that `onPageDealloc(_:teardown:)` returned the identifier of; false when it already ran. | `CYLSearchPageLifecycle.cancelTeardown` |
| **enum `CYLSearchPageLoadPhase`** | Where the load of a page stands (`CYLSearchPageLoadState.phase`). | `CYLSearchPageLoadPhase` |
| `CYLSearchPageLoadPhase.idle` | No page: nothing was loaded yet, or the page was left. | `CYLSearchPageLoadPhase.Idle` |
| `CYLSearchPageLoadPhase.loading` | A page is loading. | `CYLSearchPageLoadPhase.Loading` |
| `CYLSearchPageLoadPhase.finished` | The page finished loading. | `CYLSearchPageLoadPhase.Finished` |
| `CYLSearchPageLoadPhase.failed` | The page could not be loaded. | `CYLSearchPageLoadPhase.Failed` |
| **class `CYLSearchPageLoadState`** | The state machine of a page load, without views: the events keep the names of the Android `CYLSearchPageLoadCoordinator`. | `CYLSearchPageLoadState` |
| `CYLSearchPageLoadState.phase` | Where the load stands. | `CYLSearchPageLoadState.phase` |
| `CYLSearchPageLoadState.addChangeObserver(_:)` | Calls `handler`, on the thread of the event, after `phase` or `progress` changed, or a second failure replaced the text or address. Any number of observers (the search icon of `CYLSearchBarView.bindLoadState(_:)`, a progress bar of the p… | `CYLSearchPageLoadState.addChangeObserver` |
| `CYLSearchPageLoadState.removeChangeObserver(_:)` | Stops the calls of the observer that `addChangeObserver(_:)` returned `token` for. | `CYLSearchPageLoadState.removeChangeObserver` |
| `CYLSearchPageLoadState.url` | The address of the page that loads, is shown or failed; nil before the first page and after the page was left. | `CYLSearchPageLoadState.url` |
| `CYLSearchPageLoadState.progress` | The load progress, 0 to 1. | `CYLSearchPageLoadState.progress` |
| `CYLSearchPageLoadState.failureDescription` | The description of the failure while `phase` is `.failed`, else nil. | `CYLSearchPageLoadState.failureDescription` |
| `CYLSearchPageLoadState.isRefreshing` | True from a pull to refresh until the page finishes, fails or is left. | `CYLSearchPageLoadState.isRefreshing` |
| `CYLSearchPageLoadState.isLoading` | Whether the field shows its stop button: a page is loading. | `CYLSearchPageLoadState.isLoading` |
| `CYLSearchPageLoadState.showsProgress` | Whether the progress shows: a page is loading, is not at the end yet, and no pull to refresh shows its own indicator. | `CYLSearchPageLoadState.showsProgress` |
| `CYLSearchPageLoadState.showsFailure` | Whether the error page shows. | `CYLSearchPageLoadState.showsFailure` |
| `CYLSearchPageLoadState.pageStarted(_:)` | A page started loading (`url` may be nil); keeps an error page whose failure arrived before this start. | `CYLSearchPageLoadState.pageStarted` |
| `CYLSearchPageLoadState.progressChanged(_:)` | The load progress changed (0 to 1, clamped); progress before the start begins the load. | `CYLSearchPageLoadState.progressChanged` |
| `CYLSearchPageLoadState.pageFinished(_:)` | The page finished loading; the end of a failed load keeps the error page. | `CYLSearchPageLoadState.pageFinished` |
| `CYLSearchPageLoadState.pageFailed(_:description:)` | The page could not be loaded; `description` is shown by the error page. | `CYLSearchPageLoadState.pageFailed` |
| `CYLSearchPageLoadState.pageLeft()` | The page was left: the state is idle again. | `CYLSearchPageLoadState.pageLeft` |
| `CYLSearchPageLoadState.addressChanged(_:)` | The address changed without a new load (a fragment, a history step); nil keeps the old one. | `CYLSearchPageLoadState.addressChanged` |
| `CYLSearchPageLoadState.refreshStarted()` | A pull to refresh started: the progress hides until the load ends. | `CYLSearchPageLoadState.refreshStarted` |
| `CYLSearchPageLoadState.retryStarted()` | The retry of a failed load started: the error page leaves at once. | `CYLSearchPageLoadState.retryStarted` |
| **class `CYLSearchPageLoadCoordinator`** | Drives what a page shows while it loads, together: the address field (`CYLSearchBarView`: its text, its stop button, its back and forward buttons), the progress (`CYLSearchLoadProgressHUD`, a bar along the top edge), the error page (`CYL… | `CYLSearchPageLoadCoordinator` |
| `CYLSearchPageLoadCoordinator.container` | The view around the page: the progress bar and the error page are added to it. | `CYLSearchPageLoadCoordinator.container` |
| `CYLSearchPageLoadCoordinator.scrollView` | The view that scrolls the page (the web view's scroll view), for pull to refresh; nil for a page without it. | `CYLSearchPageLoadCoordinator.scrollView` |
| `CYLSearchPageLoadCoordinator.searchBarView` | The address field, or nil: its text follows the page's address (not while the person edits it), its `isLoading` the load, and `historyChanged(canGoBack:canGoForward:)` sets its `canGoBack` and `canGoForward`. | `CYLSearchPageLoadCoordinator.searchBarView` |
| `CYLSearchPageLoadCoordinator.state` | The state the views show: the phase, the address, the progress, the failure. | `CYLSearchPageLoadCoordinator.state` |
| `CYLSearchPageLoadCoordinator.progressHUD` | The progress bar over `container` (the `.topBar` style of CYLTableViewPlaceHolder's HUD): change its look through its `hud`. | `CYLSearchPageLoadCoordinator.progressHUD` |
| `CYLSearchPageLoadCoordinator.errorPage` | The error page, shown over `container` while the load failed (`CYLSearchLoadErrorPage.isShowing`). | `CYLSearchPageLoadCoordinator.errorPage` |
| `CYLSearchPageLoadCoordinator.retryHandler` | Called by the error page's Retry button and by `retry()`: load the failed address again here (a web view's `reload`). | `CYLSearchPageLoadCoordinator.retryHandler` |
| `CYLSearchPageLoadCoordinator.refreshHandler` | Non-nil adds pull to refresh to `scrollView`, started by a drag that began at the top only, nil removes it. Called on each pull: reload the page here; the indicator ends with `pageFinished(_:)`, `pageFailed(_:description:)` or `pageLeft(… | `CYLSearchPageLoadCoordinator.refreshHandler` |
| `CYLSearchPageLoadCoordinator.init(container:scrollView:searchBarView:)` | A coordinator for the page in `container`, with the scroll view of the page and the address field when it has them. | `new CYLSearchPageLoadCoordinator(…)` |
| `CYLSearchPageLoadCoordinator.pageStarted(_:)` | A page starts to load, a reload too (a web view's `didStartProvisionalNavigation`): the error page goes away, the field shows `url` and its stop button, the progress bar starts. A start that follows a failure of the same address reported… | `CYLSearchPageLoadCoordinator.pageStarted` |
| `CYLSearchPageLoadCoordinator.progressChanged(_:)` | The load progress, 0 to 1 (a web view's `estimatedProgress`). Progress below 1 that arrives before `pageStarted(_:)` starts the loading state too. Ignored while the error page shows. | `CYLSearchPageLoadCoordinator.progressChanged` |
| `CYLSearchPageLoadCoordinator.pageFinished(_:)` | The load ended (a web view's `didFinish`): the progress bar and the refresh indicator end, the field shows its search button again. After `pageFailed(_:description:)` the error page stays. | `CYLSearchPageLoadCoordinator.pageFinished` |
| `CYLSearchPageLoadCoordinator.pageFailed(_:description:)` | The page could not be loaded (a web view's `didFail` or `didFailProvisionalNavigation` for the main frame): the error page covers `container` with `description`; its Retry button calls `retry()`'s steps. | `CYLSearchPageLoadCoordinator.pageFailed` |
| `CYLSearchPageLoadCoordinator.pageLeft()` | The page is gone and nothing loads (the web view is released or hidden): the progress bar, the error page and the refresh indicator go away and the field leaves its loading state. The field keeps its text. | `CYLSearchPageLoadCoordinator.pageLeft` |
| `CYLSearchPageLoadCoordinator.addressChanged(_:)` | The address of the page changed without a new load being reported (a redirect, Back, a change of the fragment): the field shows it, unless the person is editing. | `CYLSearchPageLoadCoordinator.addressChanged` |
| `CYLSearchPageLoadCoordinator.historyChanged(canGoBack:canGoForward:)` | Whether the page can go back and forward in its history (a web view's `canGoBack` and `canGoForward`): enables the field's back and forward buttons (`showsBackForwardButtons`). | `CYLSearchPageLoadCoordinator.historyChanged` |
| `CYLSearchPageLoadCoordinator.retry()` | What the error page's Retry button does: the error page goes away, the loading state starts, `retryHandler` is called. | `CYLSearchPageLoadCoordinator.retry` |
| `CYLSearchPageLoadCoordinator.beginRefreshing()` | Shows the refresh indicator of `scrollView` and calls `refreshHandler`, like a pull. Nothing without `refreshHandler`. | `CYLSearchPageLoadCoordinator.beginRefreshing` |
| **class `CYLSearchResources`** | Images and localized strings of `CYLSearchViewController.bundle`, the resource bundle of this pod. | `CYLSearchResources` |
| `CYLSearchResources.resourceBundle` | The resource bundle, found next to this class's framework or in the main bundle; nil when it is missing. | `CYLSearchResources.resourceBundle` |
| `CYLSearchResources.historyDidChangeNotification` | Posted after a built-in history store changed (a query was added or removed, or the history cleared), whoever changed it: the object is the store, and `userInfo` holds `"policy"` (the raw value of `CYLSearchSuggestionCachePolicy`) and `"… | `CYLSearchResources.historyDidChangeNotification` |
| `CYLSearchResources.suggestionCache(policy:name:)` | The built-in store of submitted queries (database, `NSUserDefaults` or file, newest first, no duplicates) that `CYLSearchView` uses, for other search screens such as `CYLSearchController.historyStore`; nil for the policy none. | `CYLSearchResources.suggestionCache` |
| `CYLSearchResources.image(named:)` | An image of the resource bundle, or nil (logged) when it is missing. | `CYLSearchResources.imageNamed` |
| `CYLSearchResources.imagePNGData(named:)` | The image of `imageNamed:` drawn at its own size and encoded as PNG, for a host that sends plain values (the Flutter and React Native packages); nil when the image is missing or has no size. | N/A: a mini program hands images over as paths (`CYLSearchResources.imageNamed`); no host in another language needs encoded PNG bytes |
| `CYLSearchResources.localizedString(forKey:)` | The text of `key` in the language the app shows (the preferred languages), English when the key has no translation, or the key itself (logged) when it is missing everywhere. | `CYLSearchResources.localizedString` |
| `CYLSearchResources.localizedString(forKey:language:)` | The text of `key` in `language` (for example "zh-Hans"), or in the preferred languages when `language` is nil. | `CYLSearchResources.localizedString` |
| **enum `CYLSearchSuggestionCachePolicy`** | Where the suggestion cache keeps the submitted queries. More policies can be added later; an app can also plug in its own store through `CYLSearchSuggestionCache`. | `CYLSearchSuggestionCachePolicy` |
| `CYLSearchSuggestionCachePolicy.none` | No cache: the suggestion list shows only `suggestions`. | `CYLSearchSuggestionCachePolicy.none` |
| `CYLSearchSuggestionCachePolicy.database` | A SQLite database in the app's Application Support folder (the local cache, the default). | `CYLSearchSuggestionCachePolicy.database` |
| `CYLSearchSuggestionCachePolicy.userDefaults` | `NSUserDefaults`, as the legacy `CYLSearchController` did. | `CYLSearchSuggestionCachePolicy.userDefaults` |
| `CYLSearchSuggestionCachePolicy.sandboxFile` | A JSON file in the app's sandbox (Application Support). | `CYLSearchSuggestionCachePolicy.sandboxFile` |
| **protocol `CYLSearchSuggestionCache`** | A store of submitted queries, newest first. `CYLSearchView` makes the built-in store of its `suggestionCachePolicy`; implement this protocol and set `CYLSearchView.suggestionCache` to use another store. | `CYLSearchSuggestionCache` |
| `CYLSearchSuggestionCache.cachedQueries` | The cached queries, newest first. | `CYLSearchSuggestionCache.cachedQueries` |
| `CYLSearchSuggestionCache.addQuery` | Adds `query` at the front; an equal query already cached moves to the front instead of being repeated. | `CYLSearchSuggestionCache.addQuery` |
| `CYLSearchSuggestionCache.removeQuery` | Removes `query`. | `CYLSearchSuggestionCache.removeQuery` |
| `CYLSearchSuggestionCache.removeAllQueries` | Removes every cached query. | `CYLSearchSuggestionCache.removeAllQueries` |
| **class `CYLSearchMirroredSuggestionCache`** | A `CYLSearchSuggestionCache` for a store that cannot answer at once, such as one written in Dart or JavaScript: it keeps a copy of the queries, which the list reads, and reports every change to `onChange` (the call name `addQuery`, `remo… | `CYLSearchMirroredSuggestionCache` |
| `CYLSearchMirroredSuggestionCache.init(onChange:String?:)` | Makes an empty copy that reports each change to `onChange`. | `new CYLSearchMirroredSuggestionCache(…)` |
| `CYLSearchMirroredSuggestionCache.cachedQueries()` | The copy of the queries, newest first. | `CYLSearchMirroredSuggestionCache.cachedQueries` |
| `CYLSearchMirroredSuggestionCache.addQuery(_:)` | Adds the trimmed `query` at the front, without repeating it, and reports `addQuery`; empty text is ignored. | `CYLSearchMirroredSuggestionCache.addQuery` |
| `CYLSearchMirroredSuggestionCache.removeQuery(_:)` | Removes `query` from the copy and reports `removeQuery`. | `CYLSearchMirroredSuggestionCache.removeQuery` |
| `CYLSearchMirroredSuggestionCache.removeAllQueries()` | Empties the copy and reports `removeAllQueries`. | `CYLSearchMirroredSuggestionCache.removeAllQueries` |
| `CYLSearchMirroredSuggestionCache.replace(_:)` | Takes the list of the store behind this one, newest first, and tells the screens that show it to list it again, also when it equals the copy (a change made through this cache reaches them only this way). | `CYLSearchMirroredSuggestionCache.replace` |
| **class `CYLSearchTableViewController`** | A table view controller that can show a `CYLSearchBarView` as its table header, with the `CYLSearchController` that drives it (QMUI's `QMUICommonTableViewController (Search)`). Set `showsSearchBar`; configure the bar in `setUpSearchBar()… | `CYLSearchTableViewController` |
| `CYLSearchTableViewController.showsSearchBar` | Whether the search bar is shown as the table header (QMUI `shouldShowSearchBar`, default `false`). The controller and the bar are created, or removed, once the view is loaded: a value set before `viewDidLoad` takes effect in `viewDidLoad… | `CYLSearchTableViewController.showsSearchBar` |
| `CYLSearchTableViewController.searchController` | The search controller, `nil` while `showsSearchBar` is off or the view is not loaded (QMUI `searchController`). | `CYLSearchTableViewController.searchController` |
| `CYLSearchTableViewController.searchBar` | The search bar that is the table header, `nil` while `showsSearchBar` is off or the view is not loaded (QMUI `searchBar`). | `CYLSearchTableViewController.searchBar` |
| `CYLSearchTableViewController.hidesSearchBarWhenEmptyViewShowing` | Whether the search bar leaves the table header while an empty view shows and returns when it is hidden (QMUI `shouldHideSearchBarWhenEmptyViewShowing`, default `false`). | `CYLSearchTableViewController.hidesSearchBarWhenEmptyViewShowing` |
| `CYLSearchTableViewController.hidesSearchBarInitially` | Whether the table is scrolled so that the search bar is out of sight when it is first shown (QMUI `shouldHideTableHeaderViewInitial`, default `false`), and again each time the bar returns after an empty view. | `CYLSearchTableViewController.hidesSearchBarInitially` |
| `CYLSearchTableViewController.opensSearchViewOnTap` | Whether a tap on the bar opens the search page over the list (the field edits and the page appears, Android `opensSearchViewOnTap`). YES by default; NO edits the bar in place, with Cancel while it is being edited and the text cleared by… | `CYLSearchTableViewController.opensSearchViewOnTap` |
| `CYLSearchTableViewController.footerHeight` | The height of the room below the last row, in points: the part of the bar that a short list could not scroll out (Android `footerHeight`). 0 while the bar is not the table header or `snapsHeaderSearchBar` is off. | `<cyl-search showsSearchBar>` `footerHeight()` (the component draws the list screen and measures its bar) |
| `CYLSearchTableViewController.searchBarHiddenHeight` | The part of the bar that is out of sight above the list, in points: 0 fully shown, the bar's height fully hidden (Android `searchBarHiddenHeight`). | `<cyl-search showsSearchBar>` `searchBarHiddenHeight()` (the component knows the scroll offset; `cylSearchBarHiddenHeight`) |
| `CYLSearchTableViewController.settleSearchBar()` | Settles the bar: when it is half scrolled out, scrolls the list until it is fully shown, or fully hidden once more than half of it is out (QMUI #1160). The list does it by itself when a drag ends; this is the same by hand. | `<cyl-search showsSearchBar>` `settleSearchBar()` (the component scrolls the list) |
| `CYLSearchTableViewController.isEmptyViewShowing` | Whether the empty view is on screen. | `CYLSearchTableViewController.isEmptyViewShowing` |
| `CYLSearchTableViewController.viewDidLoad()` | — | `CYLSearchTableViewController.viewDidLoad` |
| `CYLSearchTableViewController.viewWillAppear(_:)` | — | N/A: a UIKit view life cycle override (iOS clears the tapped result's selection on return; the result rows here keep none) |
| `CYLSearchTableViewController.viewDidLayoutSubviews()` | — | N/A: a UIKit layout pass override (iOS hides the bar the first time and places the empty view there; the list component lays both out itself) |
| `CYLSearchTableViewController.setUpSearchBar()` | Called once after the search controller and the bar are created and before the bar becomes the table header: set the bar's style, margins and accessory views here (QMUI `initSearchController`, which subclasses extend). | `CYLSearchTableViewController.setUpSearchBar` |
| `CYLSearchTableViewController.searchController(_:updateResultsFor:)` | Called with every text change of the search, also with "" (QMUI `searchController:updateResultsForSearchString:`); does nothing by default. | `CYLSearchTableViewController.searchControllerUpdateResultsFor` |
| `CYLSearchTableViewController.showEmptyView(text:detailText:)` | Shows CYLTableViewPlaceHolder's placeholder with a title and an optional detail over the table (QMUI `showEmptyViewWithText:detailText:buttonTitle:buttonAction:`, without the button). With `hidesSearchBarWhenEmptyViewShowing` the search… | `CYLSearchTableViewController.showEmptyView` |
| `CYLSearchTableViewController.showEmptyView(scenario:)` | Shows one of CYLTableViewPlaceHolder's scenarios over the table (the placeholder `CYLSearchView` shows for empty results). | `CYLSearchTableViewController.showEmptyViewForScenario` |
| `CYLSearchTableViewController.hideEmptyView()` | Removes the empty view; with `hidesSearchBarWhenEmptyViewShowing` the search bar returns to the header, hidden again if `hidesSearchBarInitially` is on (issue #128). | `CYLSearchTableViewController.hideEmptyView` |
| **class `CYLSearchTagListHeader`** | The refresh icon and text of a tag list's section header, one place for every bridge. | `CYLSearchTagListHeader` |
| `CYLSearchTagListHeader.refreshImage` | The refresh icon, the SF Symbol "arrow.clockwise": the icon is the default, not a text button. | `CYLSearchTagListHeader.refreshImage` |
| `CYLSearchTagListHeader.refreshAccessibilityLabel` | The VoiceOver label of the refresh icon, in the language the app shows ("Refresh", 更新, 刷新, 重新整理). | `CYLSearchTagListHeader.refreshAccessibilityLabel` |
| `CYLSearchTagListHeader.applyRefreshIcon(to:)` | Sets the refresh icon as the icon of `list`'s header More button (`menuShowsMoreButton(inSection:)`), in place of the three dots. | `CYLSearchTagListHeader.applyRefreshIcon` |
| **class `CYLSearchTagListStyle`** | The search bar core's default style of a tag list, the look of the iOS example's recent searches. | `CYLSearchTagListStyle` |
| `CYLSearchTagListStyle.tagCornerRadius` | The corner radius of every tag, in points. The default `cylAnimatedItemCornerRadiusCapsule` (CYLAnimatedItem's one named constant, 1000; pass it, never the literal) is a capsule, as in the iOS example's recent searches; 0 is square corne… | `CYLSearchTagListStyle.tagCornerRadius` |
| `CYLSearchTagListStyle.tagContentHorizontalInset` | The default horizontal inner inset of a tag, in points (the 14 of a drawn Liquid Glass tag), on the list style. It is the `margin` `applyDefaults(to:)` sets. | `CYLSearchTagListStyle.tagContentHorizontalInset` |
| `CYLSearchTagListStyle.tagBackgroundStyle` | The background of every tag, handed to CollectionViewClassifyMenu's `CYLMenuStyle.backgroundStyle`: `.flat` by default (the tag's own colors), `.liquidGlass` for the glass material (flat below iOS 26). | `CYLSearchTagListStyle.tagBackgroundStyle` |
| `CYLSearchTagListStyle.styleCustomizer` | Called with the style after the defaults are set, to change any value of it. nil by default. | `CYLSearchTagListStyle.styleCustomizer` |
| `CYLSearchTagListStyle.applyDefaults(to:)` | Sets the defaults on `style`: white tags with a 1 pt separator border and `tagCornerRadius`, 17 pt text, 36 pt high, 12 pt apart, a 16 pt section inset, a bold 20 pt section header and a clear list background (the page's color shows thro… | `CYLSearchTagListStyle.applyDefaults` |
| `CYLSearchTagListStyle.applyDefaultStyle(to:)` | Sets the defaults on `list`'s style (a copy, so the list's other values stay), and the refresh icon of its header (`CYLSearchTagListHeader`). | `CYLSearchTagListStyle.applyDefaultStyle` |
| `CYLSearchTagListStyle.applyGrid(columns:to:)` | Turns `list` into a grid of `columns` plain titles per row (CollectionViewClassifyMenu's `gridStyle(itemsPerRow:)`, 17 pt medium text, 36 pt rows 16 pt apart, a tag's own image at its own size), the look of the iOS example's discover top… | `CYLSearchTagListStyle.applyGrid` |
| `CYLSearchTagListStyle.backgroundStyle(named:)` | The background style for `name`: Liquid Glass for "liquidGlass" (any case), flat for any other name. | `CYLSearchTagListStyle.backgroundStyle` |
| `CYLSearchTagListStyle.applyBackgroundStyle(named:to:)` | Sets the background of every tag of `list` by name, the one parameter of a Liquid Glass list: "liquidGlass" (case-insensitive) is the glass material (flat below iOS 26), anything else, "" or "flat" is flat. The list's other style values… | `CYLSearchTagListStyle.applyBackgroundStyle` |
| **class `CYLSearchURLCompletion`** | Turns what a person typed into a URL field into the address to load (scheme completion), and says whether a text names a scheme. The same rule on every platform. | `CYLSearchURLCompletion` |
| `CYLSearchURLCompletion.completedURL(_:)` | The address for `text`: trimmed; an empty text stays empty; a text with a scheme stays (`localhost:8080` is a host with a port); `//host` gets a scheme; `http://` for `localhost`, `*.localhost` and IP literals, else `https://`. | `CYLSearchURLCompletion.completedURL` |
| `CYLSearchURLCompletion.defaultSearchEngineURLTemplate` | The default search engine of `address(forText:searchEngineURLTemplate:)`: `{query}` stands for the encoded text. | `CYLSearchURLCompletion.defaultSearchEngineURLTemplate` |
| `CYLSearchURLCompletion.address(forText:searchEngineURLTemplate:)` | The address to load for a submitted `text`: a web address is completed as `completedURL` does; anything else is searched with `searchEngineURLTemplate`. An empty text stays empty. | `CYLSearchURLCompletion.address` |
| `CYLSearchURLCompletion.hasScheme(_:)` | Whether `text` already names a scheme: `name://…`, or `name:…` when what follows the colon is not a port number. | `CYLSearchURLCompletion.hasScheme` |
| **enum `CYLSearchSuggestionStyle`** | How the suggestions are shown under the search bar (`CYLSearchView.suggestionStyle`). | `CYLSearchSuggestionStyle` |
| `CYLSearchSuggestionStyle.list` | One suggestion per row with its icon, in `suggestionsTableView`. | `CYLSearchSuggestionStyle.list` |
| `CYLSearchSuggestionStyle.tags` | Tags that wrap like words, in `suggestionsTagView` (CollectionViewClassifyMenu's `CYLTagListView`). | `CYLSearchSuggestionStyle.tags` |
| **protocol `CYLSearchViewDelegate`** | Events of a `CYLSearchView`: opening and closing, the query, focus, suggestions and the voice button. | `CYLSearchViewDelegate` |
| `CYLSearchViewDelegate.-searchViewWillShow:` | The search view is about to open, before the animation starts (`CYLSearchControllerDelegate`'s `willPresentSearchController:`). | `CYLSearchViewDelegate.searchViewWillShow` |
| `CYLSearchViewDelegate.-searchViewWillClose:` | The search view is about to close, before the animation starts (`CYLSearchControllerDelegate`'s `willDismissSearchController:`). | `CYLSearchViewDelegate.searchViewWillClose` |
| `CYLSearchViewDelegate.-searchViewDidShow:` | The search view finished opening (MaterialSearchView `onSearchViewShown`). | `CYLSearchViewDelegate.searchViewDidShow` |
| `CYLSearchViewDelegate.-searchViewDidClose:` | The search view finished closing (MaterialSearchView `onSearchViewClosed`). | `CYLSearchViewDelegate.searchViewDidClose` |
| `CYLSearchViewDelegate.-searchView:textDidChange:` | The query changed (`onQueryTextChange`). | `CYLSearchViewDelegate.searchViewTextDidChange` |
| `CYLSearchViewDelegate.-searchView:didSubmitText:` | The query was submitted (`onQueryTextSubmit`). Return YES when you handled it and the search view stays open; return NO (or leave this method out) to let the search view close. | `CYLSearchViewDelegate.searchViewDidSubmitText` |
| `CYLSearchViewDelegate.-searchView:didChangeFocus:` | The field started or stopped editing (lapism `OnFocusChangeListener`). | `CYLSearchViewDelegate.searchViewDidChangeFocus` |
| `CYLSearchViewDelegate.-searchView:didSelectSuggestion:atIndex:` | A suggestion was tapped (MaterialSearchView `setOnItemClickListener`). The field shows it first, and it is submitted when `submitsOnSuggestionSelection` is YES. | `CYLSearchViewDelegate.searchViewDidSelectSuggestion` |
| `CYLSearchViewDelegate.-searchViewVoiceButtonClicked:` | The voice button was tapped. Start speech recognition and pass the result to `-setQuery:submit:`. | `CYLSearchViewDelegate.searchViewVoiceButtonClicked` |
| `CYLSearchViewDelegate.-searchViewNavigationButtonClicked:` | The navigation button (the back arrow by default) was tapped. Without this method it closes the search view. | `CYLSearchViewDelegate.searchViewNavigationButtonClicked` |
| `CYLSearchViewDelegate.-searchView:didSelectResult:` | A row of `resultsTableView` was tapped (was `-searchResultsViewController:didSelectResult:`). | `CYLSearchViewDelegate.searchViewDidSelectResult` |
| **protocol `CYLSearchViewDataSource`** | Supplies the results of a `CYLSearchView` and configures their cells (was `CYLSearchResultsDataSource`). While it is set and the query is not empty, `resultsTableView` lists the results under the search bar instead of the suggestions. | `CYLSearchViewDataSource` |
| `CYLSearchViewDataSource.-searchView:resultsForQuery:` | The results for `query` (never empty: an empty query shows the suggestions instead). | `CYLSearchViewDataSource.searchViewResultsForQuery` |
| `CYLSearchViewDataSource.-searchView:configureResultCell:withResult:` | Shows `result` in `cell`, a row of `resultsTableView`. | `CYLSearchViewDataSource.searchViewConfigureResultCell` |
| **class `CYLSearchView`** | A search page that opens over its host view: a `CYLSearchBarView` at the top of the safe area, a divider, a list of suggestions filtered as you type, the results of `resultsDataSource`, and an optional content view of yours below (Miguel… | `CYLSearchView` |
| `CYLSearchView.delegate` | Receives the events of the search view. | `CYLSearchView.delegate` |
| `CYLSearchView.searchBarView` | The search bar at the top. Style it directly (placeholder, colors, icons, keyboard, voice button). | `CYLSearchView.searchBarView` |
| `CYLSearchView.dividerView` | The line under the search bar. | N/A: the mini program has no view objects; `<cyl-search>` draws the divider (`dividerColor`) |
| `CYLSearchView.suggestionsTableView` | The table that lists the suggestions. | N/A: the mini program has no view objects; `<cyl-search>` draws the suggestions list |
| `CYLSearchView.suggestionsTagView` | The tags that show the suggestions when `suggestionStyle` is `CYLSearchSuggestionStyleTags` (CollectionViewClassifyMenu's `CYLTagListView`). Style it directly: `style`, spacing, rows, colors. | N/A: the mini program has no view objects; `<cyl-search>` draws the tags (`suggestionsFoldControl`) |
| `CYLSearchView.showsCopiedTextTag` | Shows the reserved tag "Text that you copied" first among the tag suggestions while the pasteboard has text (judged without reading it). A tap reads the pasteboard, fills the field and submits like a tapped suggestion. NO by default. | `CYLSearchView.showsCopiedTextTag` |
| `CYLSearchView.suggestionsFoldControl` | The fold control of the tag suggestions (CollectionViewClassifyMenu's `CYLMenuFoldControl`). An inline chevron as the last tag by default, as in the example's Discover page: tap it to show every row, again to fold. Position `CYLMenuFoldC… | `CYLSearchView.suggestionsFoldControl` |
| `CYLSearchView.suggestionsFoldedRowCount` | The rows of tag suggestions shown while folded. 2 by default; 0 shows every row. | `CYLSearchView.suggestionsFoldedRowCount` |
| `CYLSearchView.suggestionStyle` | How the suggestions are shown: tags (`CYLSearchSuggestionStyleTags`, the default, folded to `suggestionsFoldedRowCount` rows with the fold control as the last tag) or a list (`CYLSearchSuggestionStyleList`). A tapped tag works like a tap… | `CYLSearchView.suggestionStyle` |
| `CYLSearchView.showsEmptyResultsPlaceholder` | Shows CYLTableViewPlaceHolder's placeholder for `emptyResultsScenario` under the search bar while a non-empty query matches no suggestion, in both suggestion styles, or `resultsDataSource` returns no result. NO by default. | `CYLSearchView.showsEmptyResultsPlaceholder` |
| `CYLSearchView.noResultsText` | The title of the empty results placeholder, with the bundled "no results" animation (the component `CYLSearchController.noResultsText` shows). A text that is not empty also turns the placeholder on, as `showsEmptyResultsPlaceholder` does… | `CYLSearchView.noResultsText` |
| `CYLSearchView.emptyResultsScenario` | The CYLTableViewPlaceHolder scenario of that placeholder. `CYLPlaceholderScenarioNoSearchResults` (an icon, a title and a hint) by default; `CYLPlaceholderScenarioNoContent` shows the plain empty state. | `CYLSearchView.emptyResultsScenario` |
| `CYLSearchView.emptyResultsView` | The placeholder shown for empty results (CYLTableViewPlaceHolder's `CYLPlaceholderStackView`), created the first time it is shown; nil before. Style it after it appears, or change `emptyResultsScenario`. | `<cyl-search>` `emptyResultsView()` (the `cyl-placeholder` of CYLTableViewPlaceHolder) |
| `CYLSearchView.resultsDataSource` | Supplies the results (was `CYLSearchController`'s and `CYLSearchResultsViewController`'s `searchDataSource`). While it is set and the query is not empty, `resultsTableView` lists them under the search bar and the suggestions are hidden;… | `CYLSearchView.resultsDataSource` |
| `CYLSearchView.resultsTableView` | The table that lists `searchResults` (was `CYLSearchResultsViewController.tableView`). Style it directly; its data source and delegate are the search view. | `<cyl-search>` results list, drawn from `results` / `setResultsDataSource()` inside `cyl-refresh` |
| `CYLSearchView.searchResults` | The results of the current query, from `resultsDataSource`; empty while the suggestions are shown. | `CYLSearchView.searchResults` |
| `CYLSearchView.highlightsResultMatches` | Gives the first match of the query in each result row `resultMatchHighlightColor` (the tint color by default), after `resultsDataSource` configured the row; the text label and a list content configuration are both highlighted. `CYLSearch… | `CYLSearchView.highlightsResultMatches` |
| `CYLSearchView.resultMatchHighlightColor` | The color of the highlighted match. Nil (the default) uses the tint color. | `CYLSearchView.resultMatchHighlightColor` |
| `CYLSearchView.resultsHeaderTitleProvider` | Titles the results: while results show, a header above the first row says what this closure returns for the query (a footnote, `resultsHeaderTextColor`, a header trait for VoiceOver); nil from the closure, or no closure (the default), sh… | `CYLSearchView.resultsHeaderTitleProvider` |
| `CYLSearchView.resultsHeaderTextColor` | The color of the results header text. Nil (the default) is the secondary label color. | `CYLSearchView.resultsHeaderTextColor` |
| `CYLSearchView.refreshHandler` | Pull-to-refresh of `resultsTableView` (CYLTableViewPlaceHolder's normal header inside): non-nil adds it, nil removes it. Call `-endRefreshing` on every completion path, and do not capture the view controller strongly. | `CYLSearchView.refreshHandler` |
| `CYLSearchView.isRefreshing` | YES while `resultsTableView` refreshes. | `CYLSearchView.isRefreshing` |
| `CYLSearchView.beginRefreshing()` | Starts the refresh of `resultsTableView`, as a pull would; calls `refreshHandler`. | `CYLSearchView.beginRefreshing` |
| `CYLSearchView.endRefreshing()` | Stops the refresh of `resultsTableView`. | `CYLSearchView.endRefreshing` |
| `CYLSearchView.setRefreshHandler(_:)` | The same pull-to-refresh on a scroll view of yours, such as the table of a screen whose navigation item holds a `the system search controller` (the Issue #1317 page): non-nil adds CYLTableViewPlaceHolder's normal header with the handler,… | `CYLSearchView.setRefreshHandler` (no `triggerMode` argument: the pull gesture is in CYLTableViewPlaceHolder, see docs/web-view-support.md) |
| `CYLSearchView.setRefreshHandler(_:)` | `+setRefreshHandler:forScrollView:` with the place where a pull may start: `CYLRefreshTriggerModeOnEdge` lets only a drag that started at the top become a pull, which a page that scrolls far (a web view) wants; `CYLRefreshTriggerModeAnyw… | `CYLSearchView.setRefreshHandler` (no `triggerMode` argument: the pull gesture is in CYLTableViewPlaceHolder, see docs/web-view-support.md) |
| `CYLSearchView.beginRefreshing(in:)` | Starts the refresh of a scroll view set up with `+setRefreshHandler:forScrollView:`. | `CYLSearchView.beginRefreshing` |
| `CYLSearchView.endRefreshing(in:)` | Stops the refresh of a scroll view set up with `+setRefreshHandler:forScrollView:`. Call it on every completion path of the handler. | `CYLSearchView.endRefreshing` |
| `CYLSearchView.isRefreshing(in:)` | YES while a scroll view set up with `+setRefreshHandler:forScrollView:` refreshes. | `CYLSearchView.isRefreshing` |
| `CYLSearchView.dividerColor` | The color of `dividerView` (lapism `setDividerColor`). `separatorColor` by default; clear hides it. | `CYLSearchView.dividerColor` |
| `CYLSearchView.contentView` | A view of yours shown under the divider, behind the suggestions (lapism `addView`): a results list, a history, anything. Nil by default. | `CYLSearchView.contentView` |
| `CYLSearchView.launchView` | A view of yours under the search bar while the query is empty (QMUI `launchView`): recent searches, hot topics. It fills the space under the bar, replaces the cached-query list and the empty placeholders while it shows, and is hidden as… | `<cyl-search>` slot `launch-view` (your own view under the bar while the query is empty) |
| `CYLSearchView.launchTagView` | The tag list of the built-in launch view with two sections (`showsHistoryAndSuggestionsLaunchView`; CollectionViewClassifyMenu's `CYLTagListView`), created the first time it is read. Style it directly; it has no background of its own (th… | `CYLSearchView.launchTagConfigurations()` (one `<cyl-tag-list>` configuration per section; the component draws the lists) |
| `CYLSearchView.showsHistoryAndSuggestionsLaunchView` | Whether the built-in launch view lists the history and the suggestions together, as the two sections of one tag list (`launchTagView`): the submitted queries of `suggestionCache`, newest first, under the title of `suggestionCacheTitleLab… | `CYLSearchView.showsHistoryAndSuggestionsLaunchView` |
| `CYLSearchView.suggestionsSectionTitle` | The title of the suggestions section of that launch view. Nil (the default) is the localized "Popular searches". | `CYLSearchView.suggestionsSectionTitle` |
| `CYLSearchView.showsLaunchViewUntilTextChanges` | Whether a launch view also shows while the field has text, until the person changes that text (typing, deleting, the clear button, a tapped suggestion): the search can open with a text in the field, selected when the bar's `selectsAllOnF… | `CYLSearchView.showsLaunchViewUntilTextChanges` |
| `CYLSearchView.scrimColor` | The color that dims the host below the search bar while the page has nothing to show (lapism `setScrimColor`). Nil (none) by default. Results, suggestions and placeholders fill the view instead, with `backgroundColor` (`systemBackgroundC… | `CYLSearchView.scrimColor` |
| `CYLSearchView.suggestions` | The suggestions to filter as the text changes (MaterialSearchView `setSuggestions`). | `CYLSearchView.suggestions` |
| `CYLSearchView.suggestionFilter` | Decides whether a suggestion matches the query. Nil uses a case- and diacritic-insensitive "contains" test. An empty query matches nothing unless `showsSuggestionsForEmptyQuery` is YES. | `CYLSearchView.suggestionFilter` |
| `CYLSearchView.showsSuggestionsForEmptyQuery` | Lists every suggestion while the query is empty. NO by default. | `CYLSearchView.showsSuggestionsForEmptyQuery` |
| `CYLSearchView.filteredSuggestions` | The suggestions that match the current query, in their original order. | `CYLSearchView.filteredSuggestions` |
| `CYLSearchView.suggestionImage` | The icon before each suggestion (MaterialSearchView `setSuggestionIcon`). The core image `CYLSearchMagnifier` by default; nil shows none. | `CYLSearchView.suggestionImage` |
| `CYLSearchView.suggestionImageTintColor` | The tint of `suggestionImage`. `secondaryLabelColor` by default. | `CYLSearchView.suggestionImageTintColor` |
| `CYLSearchView.suggestionBackgroundColor` | The background of the suggestion rows (`setSuggestionBackground`). Nil keeps the page background. | `CYLSearchView.suggestionBackgroundColor` |
| `CYLSearchView.suggestionTextColor` | The color of the suggestion text. `labelColor` by default. | `CYLSearchView.suggestionTextColor` |
| `CYLSearchView.suggestionLineBreakMode` | How a long suggestion is cut (MaterialSearchView `setEllipsize`). `NSLineBreakByWordWrapping` by default (whole text on several lines); `NSLineBreakByTruncatingTail` keeps one line with an ellipsis. | `CYLSearchView.suggestionLineBreakMode` |
| `CYLSearchView.submitsOnSuggestionSelection` | Submits a suggestion as soon as it is tapped (`setSubmitOnClick`). NO by default: the field shows it and the person can edit it. | `CYLSearchView.submitsOnSuggestionSelection` |
| `CYLSearchView.suggestionCellConfiguration` | Configures each suggestion cell after the defaults (a custom adapter's `getView`). Optional. | `CYLSearchView.suggestionCellConfiguration` |
| `CYLSearchView.suggestionCachePolicy` | Where submitted queries are cached for the suggestion list (`CYLSearchSuggestionCachePolicyDatabase`, a local SQLite database, by default). While the query is empty, the list shows the cached queries, newest first, under a header whose d… | `CYLSearchView.suggestionCachePolicy` |
| `CYLSearchView.suggestionCacheName` | Separates the caches of different search screens. "CYLSearchView" by default. | `CYLSearchView.suggestionCacheName` |
| `CYLSearchView.suggestionCache` | The cache in use: the built-in store of `suggestionCachePolicy`, or a store of yours (set it after the policy). Nil when the policy is `CYLSearchSuggestionCachePolicyNone`. | `CYLSearchView.suggestionCache` |
| `CYLSearchView.suggestionCacheHeaderView` | The header above the cached queries: a title and, at its trailing edge, `clearSuggestionCacheButton`. | N/A: the mini program has no view objects; `<cyl-search>` draws the cache header |
| `CYLSearchView.showsSuggestionCacheHeader` | Whether `suggestionCacheHeaderView` (the title and the trash icon) shows above the cached queries. YES by default; NO takes the header away, for a host that clears the history with its own control, for example a button in `suggestionsTab… | `CYLSearchView.showsSuggestionCacheHeader` |
| `CYLSearchView.suggestionCacheFooterTitle` | A text button under the cached queries and the suggestions of the list style that clears the cache, with this title (a bordered footnote button centered below the last row). Nil (the default) shows none; with it, set `showsSuggestionCach… | `CYLSearchView.suggestionCacheFooterTitle` |
| `CYLSearchView.suggestionCacheTitleLabel` | The title of `suggestionCacheHeaderView` ("Recent searches"). | `CYLSearchView.suggestionCacheTitle` |
| `CYLSearchView.clearSuggestionCacheButton` | Clears the whole cache (a trash icon at the top right of the suggestion list). | `CYLSearchView.clearSuggestionCache()` (the header button calls it) |
| `CYLSearchView.showsEmptySuggestionsPlaceholder` | Shows CYLTableViewPlaceHolder's placeholder for `emptySuggestionsScenario` while the query is empty and the cache holds nothing, so an open search is never a blank page. YES by default. | `CYLSearchView.showsEmptySuggestionsPlaceholder` |
| `CYLSearchView.emptySuggestionsScenario` | The scenario of that placeholder. `CYLPlaceholderScenarioNoContent` by default. | `CYLSearchView.emptySuggestionsScenario` |
| `CYLSearchView.emptySuggestionsView` | The placeholder shown for an empty cache, created the first time it is shown; nil before. | `<cyl-search>` `emptySuggestionsView()` (the `cyl-placeholder` of CYLTableViewPlaceHolder) |
| `CYLSearchView.focusesSearchFieldOnShow` | Focuses the search field when the search opens, which raises the keyboard. YES by default. NO opens the search with the suggestion list (or the empty placeholder) and the keyboard down; the field is focused when the person taps it. | `CYLSearchView.focusesSearchFieldOnShow` |
| `CYLSearchView.searchOpen` | YES while the search view is open (MaterialSearchView `isSearchOpen`). | `CYLSearchView.isSearchOpen` |
| `CYLSearchView.isActive` | Whether the search is active, changed without animation (`CYLSearchController.isActive`); the same state as `searchOpen`: YES opens the search view, NO closes it. | `CYLSearchView.isActive` |
| `CYLSearchView.setActive(_:animated:)` | Opens or closes the search view (`CYLSearchController.setActive(_:animated:)`), like `showSearch(animated:)` and `closeSearch(animated:)`. | `CYLSearchView.setActive` |
| `CYLSearchView.supportsSwipeToDismissSearch` | Whether a swipe from the left screen edge leaves the search, as `CYLSearchController.supportsSwipeToDismissSearch` does: the page follows the finger and the search closes when it was dragged past a quarter of the width, moving right. NO… | `CYLSearchView.supportsSwipeToDismissSearch` |
| `CYLSearchView.animationDuration` | The length of the open and close animations, in seconds (`setAnimationDuration`). 0.25 by default. | `CYLSearchView.animationDuration` |
| `CYLSearchView.closesOnSubmit` | Closes the search view after a submitted query that the delegate did not handle. YES by default. | `CYLSearchView.closesOnSubmit` |
| `CYLSearchView.query` | The current query (lapism `getTextQuery`). | `CYLSearchView.query` |
| `CYLSearchView.backgroundColor` | The page background (the view itself only shows the scrim). `systemBackgroundColor` by default. | `CYLSearchView.backgroundColor` |
| `CYLSearchView.init(frame:)` | — | `new CYLSearchView(…)` |
| `CYLSearchView.init(coder:)` | Creates the search view from an archive (a storyboard or a XIB). | N/A: no archives in the mini program (the state is restored with `decodeRestorableState`) |
| `CYLSearchView.layoutSubviews()` | — | N/A: the mini program lays a component out from its declaration |
| `CYLSearchView.safeAreaInsetsDidChange()` | — | N/A: `<cyl-search>` reads the safe area from the navigation metrics (`CYLSearchResources`) |
| `CYLSearchView.install(in:)` | Adds the search view over `view` (pinned to its edges) without opening it. `-showSearch` calls it with the key window's root view when the search view has no superview. | `<cyl-search inline>` (drawn in place, always open) |
| `CYLSearchView.showSearch()` | Opens the search view with animation and starts editing (`showSearch`). | `CYLSearchView.showSearch` |
| `CYLSearchView.showSearch(animated:)` | Opens the search view and starts editing (`showSearch(animate)`). | `CYLSearchView.showSearch` |
| `CYLSearchView.showSearch(in:animated:)` | Installs the search view in `controller`'s view when it is elsewhere (pinned to its edges), then opens it like `-showSearchAnimated:` (was `-[CYLSearchController showInViewController:]`). Pass a navigation controller to open the page ove… | `<cyl-search>` declared in the page, then `CYLSearchView.showSearch` (a component cannot be installed into a page at run time) |
| `CYLSearchView.clearsQueryOnClose` | Clears the query when the search view closes and reports the empty text to `-searchView:textDidChange:`, as `UISearchController` does when Cancel is tapped. NO by default. | `CYLSearchView.clearsQueryOnClose` |
| `CYLSearchView.hidesNavigationBarDuringPresentation` | Whether the navigation bar of the screen under the search view is hidden while the search is open (`UISearchController.hidesNavigationBarDuringPresentation`); it comes back when the search closes. NO by default, so a search view that cov… | `<cyl-search coversNavigationBar>` (the overlay reaches under the custom navigation bar; false by default, as on iOS) |
| `CYLSearchView.willMove(toWindow:)` | Gives the navigation bar back, without animation, when the view leaves its window while the search is open (the screen was popped or the view removed), so the bar never stays hidden. | N/A: `<cyl-search coversNavigationBar>` is an overlay inside the component; removing the component removes it, and the WeChat navigation bar is never hidden |
| `CYLSearchView.closeSearch()` | Closes the search view with animation and ends editing (`closeSearch`). | `CYLSearchView.closeSearch` |
| `CYLSearchView.closeSearch(animated:)` | Closes the search view and ends editing. | `CYLSearchView.closeSearch` |
| `CYLSearchView.closeSearch(animated:completion:)` | Closes the search view and ends editing, then calls `completion` once the view is hidden; at once when it is already closed (was `-[CYLSearchController hide:]`). | `CYLSearchView.closeSearch` |
| `CYLSearchView.encodeRestorableState(with:)` | Saves whether the search view is open and its query (`onSaveInstanceState`). UIKit calls it for a view with a `restorationIdentifier` inside a restored view controller. | `CYLSearchView.encodeRestorableState` |
| `CYLSearchView.decodeRestorableState(with:)` | Restores the query and reopens the search view when it was open (`onRestoreInstanceState`). | `CYLSearchView.decodeRestorableState` |
| `CYLSearchView.accessibilityPerformEscape()` | — | `CYLSearchView.accessibilityPerformEscape` |
| `CYLSearchView.attach(to:)` | Makes a bar button item open the search view (`setMenuItem`). | `CYLSearchView.attachToMenuItem` |
| `CYLSearchView.setSnapsHeader(_:for:in:)` | Keeps `header`, a search bar that is the header of `tableView`, scrollable out of sight above a short list and settles it fully shown or fully hidden when a drag ends, while this search view is not open (what `CYLSearchController.snapsHe… | `CYLSearchView.setSnapsHeader` |
| `CYLSearchView.setQuery(_:submit:)` | Sets the query and submits it when `submit` is YES (`setQuery`, `setTextQuery`). | `CYLSearchView.setQuery` |
| `CYLSearchView.listsContent` | Whether anything is listed under the bar: results, suggestions or an empty-results or empty-suggestions placeholder. NO while the page is only the search bar (a host may show a view of its own there). | `CYLSearchView.listsContent` |
| `CYLSearchView.showSuggestions()` | Lists the suggestions that match the current query (`showSuggestions`). | `CYLSearchView.showSuggestions` |
| `CYLSearchView.reloadResults()` | Queries `resultsDataSource` again for the current query and reloads `resultsTableView` (was `reloadSearchResults` and `reloadResultsTableView`). Call it when the results changed, for example after a refresh. | `CYLSearchView.reloadResults` |
| `CYLSearchView.dismissSuggestions()` | Hides the suggestions and the results (`dismissSuggestions`). | `CYLSearchView.dismissSuggestions` |
| `CYLSearchView.useMirroredSuggestionCache(_:)` | Makes `cache` the store of this view, or with nil gives the view the built-in store of `suggestionCachePolicy` back. For a host that applies its settings again and again: call it after the policy and the name, which each replace the store. | `CYLSearchView.useMirroredSuggestionCache` |
| `CYLSearchView.clearSuggestionCache()` | Removes every cached query (the delete button of `suggestionCacheHeaderView`) and shows the list again. | `CYLSearchView.clearSuggestionCache` |
| `CYLSearchView.searchBarView(_:textDidChange:)` | Filters the suggestions and reports the change. | N/A: a UIKit protocol conformance (the components report the same events to the model) |
| `CYLSearchView.searchBarViewSearchButtonClicked(_:)` | Reports the submitted query and closes unless the delegate handled it. | N/A: a UIKit protocol conformance (the components report the same events to the model) |
| `CYLSearchView.searchBarViewNavigationButtonClicked(_:)` | Reports the navigation button, or closes the search view. | N/A: a UIKit protocol conformance (the components report the same events to the model) |
| `CYLSearchView.searchBarViewVoiceButtonClicked(_:)` | Reports the voice button. | N/A: a UIKit protocol conformance (the components report the same events to the model) |
| `CYLSearchView.searchBarViewCancelButtonClicked(_:)` | Cancel closes the search view. | N/A: a UIKit protocol conformance (the components report the same events to the model) |
| `CYLSearchView.searchBarViewDidBeginEditing(_:)` | Reports focus. | N/A: a UIKit protocol conformance (the components report the same events to the model) |
| `CYLSearchView.searchBarViewDidEndEditing(_:)` | Reports the loss of focus. | N/A: a UIKit protocol conformance (the components report the same events to the model) |
| `CYLSearchView.tableView(_:numberOfRowsInSection:)` | One row per result in `resultsTableView`, one row per matching suggestion while the suggestions are shown. | N/A: a UIKit protocol conformance (the components report the same events to the model) |
| `CYLSearchView.tableView(_:cellForRowAt:)` | A result row configured by `resultsDataSource`, or a suggestion row: icon, text, background, then `suggestionCellConfiguration`. | N/A: a UIKit protocol conformance (the components report the same events to the model) |
| `CYLSearchView.tableView(_:didSelectRowAt:)` | Reports a tapped result (`-searchView:didSelectResult:`); for a suggestion, fills the field with it, reports it, and submits it when `submitsOnSuggestionSelection` is YES. | N/A: a UIKit protocol conformance (the components report the same events to the model) |
| **class `CYLSearchViewSettings`** | The optional settings of a `CYLSearchView` as one dictionary, for a host that sends plain values (the Flutter and React Native packages): a key that is left out gives the view back what it had before the key was first set. The Android ke… | N/A: a bridge for a host written in another language (Flutter, React Native); a mini program page sets the same plain values as `<cyl-search>` properties |
| `CYLSearchViewSettings.init(view:loadImage:@escaping:)` | Makes the settings of `view`; `loadImage` loads the image at a location (a name, a path or a URL of the host) and calls its completion with it, nil when it cannot. | N/A: no bridge to make (see the class); `<cyl-search>` takes images as paths, which need no loader |
| `CYLSearchViewSettings.apply(_:)` | Applies the dictionary. Keys are the property names of `CYLSearchView`: `dividerColor`, `backgroundColor`, `resultsHeaderTextColor`, `suggestionImageTintColor`, `suggestionBackgroundColor`, `suggestionTextColor` (colors as an ARGB number… | N/A: no bridge (see the class); the page's `setData` on the `<cyl-search>` properties applies the values, and a property left out keeps its default |
| `CYLSearchViewSettings.state()` | What the view shows now, as plain values: `isActive`, `searchOpen`, `isRefreshing`, `isEmptyViewShowing`, `searchBarMaxY` (points), `filteredSuggestions`, `listsContent` (false while nothing is listed under the bar, so a host may show a… | N/A: no bridge (see the class); a page reads the same state from `<cyl-search>` methods (`isActive()`, `isRefreshing()`, `isEmptyViewShowing()`) and `CYLSearchView` |
| **protocol `CYLSearchBottomBarGeometry`** | The room a BottomSearchBar leaves around itself. The bar asks its view controller, else that controller's tab bar controller, at every layout; `CYLTabBarController` answers by default. | properties of `<cyl-search-bar bottomSearchBarStyle>`; `cylBottomSearchBarRoom` gives them for a tab bar |
| `CYLSearchBottomBarGeometry.bottomBarRestingGap` | The gap between the bar at rest and what covers the bottom of `view`, in points; 16 without this protocol. Over the keyboard the bar keeps 8. | `<cyl-search-bar bottomRestingGap>` |
| `CYLSearchBottomBarGeometry.bottomBarSideInset` | The margin between the bar's controls and the left and right safe area edges, in points; 12 without this protocol. It replaces the bar's left and right `contentInsets`. | `<cyl-search-bar bottomSideInset>` |
| `CYLSearchBottomBarGeometry.bottomBarCoveredHeight` | The height from the bottom of `view` that is covered, such as by a floating tab bar. The bar rests above the larger of this and the bottom safe area; 0 leaves the safe area alone to decide. | `<cyl-search-bar bottomInset>` |
| `CYLSearchBarView.bottomSearchBar(placeholder:)` | A search bar of the BottomSearchBar style: a 44 pt capsule with a magnifier that floats at the bottom of a page, above the tab bar, and rides on the keyboard. Set `navigationImage`, `navigationAccessibilityLabel` and `navigationHandler`… | `<cyl-search-bar bottomSearchBarStyle>` |
| `CYLSearchBarView.bottomFadeColor` | The color of the fade behind a BottomSearchBar, the page's background (`systemBackground` by default); nil draws none. Other bars ignore it. | `<cyl-search-bar bottomFadeColor>` (the page color by default, "none" for none) |
| `CYLSearchBarView.installAtBottom(of:scrollView:)` | Puts a BottomSearchBar at the bottom of the view controller's view, above the tab bar (16 pt, 21 pt in liquid glass) or the home indicator, and 8 pt above the keyboard, following show, hide and interactive dismissal. `scrollView` gets a… | `<cyl-search-bar bottomSearchBarStyle bottomInset>` (fixes itself at the page's bottom; `bind:bottominsetchange` gives the list its inset) |
<!-- miniprogram-api-alignment:end -->
