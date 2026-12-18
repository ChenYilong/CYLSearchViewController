# Example demos (tag: `example-demos`)

Details of the `example-demos` tag of [AGENTS.md](../../AGENTS.md) and [instructions.md](../../instructions.md).

## Grouped demo lists use CollectionViewClassifyMenu's tag list (added 2026-11-25)

- Original prompt (verbatim, history only; its more / less fold wording is SUPERSEDED by the 2026-11-25 owner directive below): "deme example演示，如果遇到需要使用类似 tableview 包含section分组功能的样式，优先使用以下样式替换。为example引入并使用CollectionViewClassifyMenu 的taglist 展示提取主标题与icon，使用具有section样式。可以显示more less 折叠展开按钮，点击tag后维持与点击cell相同效果。长按cell显示副标题，小的悬浮框带有箭头。小的悬浮显示副标题。按照taglist中长按自定义API以实现该功能。设置 taglist允许换行，设置的是tag里面的title lable的文字允许换行，没有只能一行的限制， CollectionViewClassifyMen 允许换行的API。 本次执行max 在example。 。本example可以设置为3行。tag宽度采用自适应样式。预期是一行尽可能显示更多tag。section heder 必须有title内容。超出最多行数限制，展示展开按钮。展开按钮显示more或者less 并附带内置icon"
- Original prompt (English, history only; the more/less fold wording is SUPERSEDED, see the tail control rule): "In a demo or example, when a screen needs a table-view-like style with grouped sections, replace it with
  the following: bring CollectionViewClassifyMenu's tag list into the example and show each cell's main title and icon
  as a tag, in the sectioned style. It may show a fold control; tapping a tag behaves exactly like tapping the
  cell. Long-pressing a cell shows its subtitle in a small floating bubble with an arrow, built with the tag list's
  long-press customization API. The tag list allows wrapping: the tag's title label may wrap (no single-line limit), using
  ClassifyMenu's wrapping API. Here the maximum in the example is 3 rows. Tag width is adaptive, so a row shows as many tags
  as possible. A section header must have title text. Beyond the maximum rows the fold control shows (superseded wording: labelled `more` or
  `less` with its built-in icon)."
- Rules (every platform's example):
  1. Replace a grouped list (a table view with sections, a settings-style list of rows) in a demo or example with the tag
     list. Each cell becomes a tag with its main title and icon; each section is a tag-list section whose header always
     has a non-empty title.
  2. Use the tag list's default initialization first; the tag width is adaptive (content width), so a row holds as many tags
     as fit. Allow the tag title to wrap (ClassifyMenu's title wrapping API; no one-line limit).
  3. Fold at 3 rows in examples. The fold control is the TAIL CONTROL (owner directive 2026-11-25, latest, supersedes every earlier fold wording): the last tag of the list acts as the expand/collapse button and shows ONLY the chevron icon (content `icon`), never title text, no `more` / `less` labels, no header trailing button. Examples set position tail and content icon EXPLICITLY on every platform whose pinned core default is not already tail + icon (Android: `CYLMenuFoldControlPosition.TAIL` + `CYLMenuFoldControlContentIcon`; HarmonyOS: `CYLMenuFoldControlPosition.tail` + `.icon`; Flutter and React Native: `foldControlPosition` inline (the last tag) + `foldControlContent` icon; mini program: `foldControlContent="icon"`, its chevron is always the last tag). Never set `iconAndTitle`, `titleAndIcon` or `title`; `bash scripts/check-example-fold.sh` enforces it.
  4. A tag tap does exactly what tapping the cell did. A long press shows the cell's subtitle in a small floating bubble with an
     arrow, built with the tag list's long-press customization API (`longPressAction`, `menuSubtitleForItem`).
  5. Never work around a missing tag-list capability in the example: add the API to the core (the Flutter and React Native
     bridges, the ClassifyMenu libraries) first and call it from the example (see `core`, tag file `core.md`).
- Added 2026-11-25, prompt (verbatim): "将本example中的taglist改为液态玻璃样式。并找到example相关instructions文件，全英文写入样式要求。"
  Prompt (English): "Change the tag list in this example to the Liquid Glass style, and write the style requirement, in English, into the example
  instructions file."
  6. Every tag list in an example prefers the Liquid Glass background; the flat style appears only through the look switch
     of "Liquid Glass first" below (until 2026-11-30 this rule said "uses"). Liquid Glass here means `backgroundStyle` `liquidGlass` on Flutter and React Native,
     `CYLTagBackgroundStyleLiquidGlass` / `tagBackgroundStyle` on iOS, Android and HarmonyOS, the glass tag style of the mini program).
     Set it through the core's one parameter, never with custom fills or borders in the example. Where a device draws no glass
     (below Android 12) the core falls back to flat tags; that is expected. The default content inset (14) comes from the core.
- Owner directive 2026-11-25 (latest, supersedes all earlier fold wording; the header-trailing icon-and-title idea is dropped): "Example tag lists must use the TAIL CONTROL as the expand/collapse button: the last tag acts as the expand button and shows ONLY the icon (chevron, no text)." See rule 3.
- Status of the long-press bubble and title wrapping per platform lives in `docs/task-log.md`. Skill: `cyl-example-taglist`.
- Owner directive 2026-11-25 (latest), prompt (English): "In the examples, the tag list's background board uses the Liquid Glass style, and the main page background of the whole demo is a GRADIENT colour, so that the glass's liquid see-through (refraction/blur of the backdrop) can be tested. If it cannot be implemented in the example, do NOT hack around it: list exactly what the core lacks."
  7. Every example page that shows a glass tag list puts a gradient behind it, on every platform: the page background is a gradient (light and dark variants), the list's own background is transparent / clear so the backdrop shows through, and the glass board and glass tags sample it (the core's glass style; `backdropSource` outside the list where the platform needs one; below Android 12 the flat fallback is expected). Never fake the refraction with custom views or per-tag patches in the example: if the core cannot sample the gradient, record the missing API in `docs/task-log.md` as a core gap (rule 5).
- Owner directive 2026-11-26, prompt (English): "Examples may not use a system search bar; replace it with CYLSearchBarView."
  8. An example's search or text field in a navigation bar or page header is `CYLSearchBarView` with the navigation field preset
     (see `core`, "One search field, no system search bar"); never a system search bar, a text field of its own or a copy of
     the preset's values. Skill: `cyl-search-field`.
- Owner directive 2026-11-26, prompt (English): "Every example must follow the default search button rule: at least one kept, default search button must appear."
  9. Every search or text field of an example (a navigation bar field, a sheet's search, a name field) shows the core's default search
     button (the icon style by default; the example may choose the text style or a custom title or icon, never hide it with
     `showsSearchButton = false` except an editing bar). An example never adds a button of its own that does the same job.
- Owner directive 2026-11-26, prompt (Chinese, verbatim; screen recording of a shopping app as the reference): "改造我们的cylseachbarview core实现实现附件中的效果。作为一个默认样式。改造example所有的搜索框演示。example描述如下，searchbar如何展示在一级页面，要求一级页面的searhbar必须完成展示cylseachbarview全貌，全貌的意思是包含完整搜索样式，宽度与占满导航栏屏幕宽度（考虑安全区）而非一个button跳转下一个二级搜索页面。cyltabbar管理，一个tab一个搜索框样式。点击一级页面的cylseachbarview 可以平滑出现左侧返回按钮，自动调整搜索框宽度。总体是push事件，支持手势返回一级页面。"
  Prompt (English): "Rework the core CYLSearchBarView so it gives the effect of the attached recording, as a DEFAULT style, and rework every search bar demo in the examples. The examples: a first-level page must show the whole CYLSearchBarView (the complete search look, filling the navigation bar's full width within the safe area), not a button that jumps to a second-level search page. CYLTabBarController manages the tabs, one search bar style per tab. Tapping the first-level CYLSearchBarView smoothly brings in the back button on the left and adjusts the bar width automatically. Overall it is a push, and the swipe-back gesture returns to the first-level page."
  10. Primary-page search bar (the reference recording: field with a camera icon and a round black search button inside a bordered capsule):
     - On a first-level page (each tab root) the navigation bar holds the REAL, whole `CYLSearchBarView` (complete search look with its trailing items), full width within the safe area (also beside the tab's own leading/trailing items if any). Never a fake button that opens the search page.
     - Since 2026-11-30 every tab shows the core's default look: the example sets no look values on its tab bars, and a tab root's navigation bar holds only the search bar (docs/task-log.md, "one default look for CYLSearchBarView"). Before that, each tab had its own style. The tab bar controller still owns the tabs, each tab root its bar.
     - Tapping the field plays one push: the back button fades/slides in on the left, the bar's width shrinks smoothly to fit (the core adjusts it, the page never sets widths), the keyboard comes up, and the second-level search page (recent / popular tag lists, launch content) is pushed. The system back gesture (swipe back) and the back button return to the first-level page, running the transition in reverse (back button out, bar width back to full). The page-depth rule of `focusesOnAppear` still applies (auto-focus only on a second-level or deeper page, never on a first-level page).
     - This is the core's DEFAULT behaviour of the navigation-embedded bar (API name `CYLSearchBarView.embedInNavigation...` per platform; Android/HarmonyOS/mini program/Flutter/RN follow iOS naming set by the Mac session). An example calls the core, it never animates the back button or width itself.

## Discover demo: how the second-level page is entered (added 2026-11-30)

- Prompt (verbatim): "/private/tmp/xpr/csvc-badge/build/icons/cmp-light.png 关于本截图最后一张，discover 二级页面的进入方式请翻看之前的commit记录，我之前记录过一次如何进入discover页面还附赠过一个视频，描述如何进入，应该是点击一级页面顶部搜索框，搜索框自动调整宽度显示返回按钮，本质还是push支持手势返回。请找到commit记录，并将该演示写进agent文档的example演示tag ，如果没有就新建。"
- Prompt (English): "About the last panel of this screenshot: see the earlier commit records for how the second-level Discover page is
  entered. I recorded it once, with a video: tap the search bar at the top of the first-level page; the bar adjusts its
  width and shows the back button; it is a push and supports the swipe-back gesture. Find the commit record and write
  this demo into the example demo tag of the agent documents; create the tag when there is none."
- Source record: commit `c2682ab` (2026-11-26), the owner's prompt and rule 10 above. The recording (a shopping app) is
  not in this repository; rule 10 and this section are its written description.
- The demo, in order (every platform's example):
  1. The Discover tab's first-level page shows the whole `CYLSearchBarView` in the navigation bar: full width within the
     safe area, camera and default search button, no back button.
  2. Tapping that search bar is the way into the second-level Discover page. It does not edit on the first level
     (`pushesOnTap`; `onFirstLevelTap` pushes). In the iOS code the search button also opens the page (not tapped in this check).
  3. It is a navigation push: the back button comes in on the left and the bar adjusts its width smoothly to make room;
     the core does it (the example never sets widths or animates the back button).
  4. The swipe-back gesture and the back button both return to the first-level page, with the full-width bar and no back
     button.
- The iOS example also has a one-row "Discover" cell under the first-level bar
  (`CYLSearchDiscoverEntryViewController`, from `cd0fa09`, 2026-11-24, older than rule 10). It is not part of this demo.
  Removing it waits for the owner.
- Checked on iOS 27.2 at `9bb8543`: steps 1, 2 and 4 verified (tap, push, swipe back, back button). Step 3: the back
  button and the narrower bar are seen, but no in-place width animation. Evidence:
  `docs/assets/ios-sim-iphone18pro-ios272-20261130-discover-entry-push-and-back-at-9bb8543.png` (2026-11-30, `9bb8543`).
- Screenshots of the Discover page: launch with `-CYLDemoTab 4`, then tap the search field (not the row).
- Defects seen in the same recording, not compared with the owner's video: during the push the narrower bar slides in with the
  new page, with no visible in-place shrink; near the end of the swipe back (sheet panel 7), the back button covers the
  text of the first-level bar for a few frames, against `search-bar-placement` (no overlap in any state). Other platforms not checked here. Skills: `cyl-search-field`.

Update (2026-11-30): the back button over the first-level bar's text during the swipe back is the system navigation
bar's own button: UIKit holds it in place and dissolves it when the transition ends (`docs/assets/ios-sim-iphone18pro-ios272-20261130-swipe-back-system-back-button-at-0eb83b6.png`, 2026-11-30, `0eb83b6`). No
project code draws or animates it.

## Liquid Glass first, a flat switch and a two color gradient (added 2026-11-30)

- Prompt (verbatim): "更新或新增example tag : taglist优先使用液态玻璃样式。cyltabbar优先使用液态样式。允许example点击开关切换扁平与液态，优先展示液态。cyltabbar 对应的视图背景色使用渐变色，渐变色 颜色取 iterm2里的配置，也就是macos正在运行的进程的item2所使用的配置文件中的自定义颜色，主要为两个颜色。请macos获取windows系统转发任务给macos session完成背景色颜色获取。"
- Prompt (English): "Update or add the example tag: tag lists prefer the Liquid Glass style. CYLTabBarController prefers the Liquid
  style. The example may offer a switch, tapped to change between flat and liquid, and shows liquid first. The views behind
  CYLTabBarController use a gradient background; take the gradient's colors from iTerm2's settings, that is the custom
  colors of the profile used by the iTerm2 process running on macOS, mainly two colors. Windows forwards this task to the
  macOS session, which gets the background colors."
- Rules (every platform's example):
  11. Liquid Glass first: with the switch never touched, the CYLTabBarController tab bar and every example tag list use the
      Liquid Glass style. Where a system draws no glass, the core's fallback is expected.
  12. One switch in the example changes the tab bar and the tag lists together between liquid and flat, and the choice is
      kept. Both styles come from the cores' own style parameters, never from custom drawing in the example. On iOS: the
      "Style" button on the Examples page, user default `CYLDemoFlatStyle` (also a launch argument), the tab bar styles
      `liquidGlass` and `flatDesign`, and `CYLSearchTagListStyle` for tag lists. `-CYLDemoTabBarStyle default` still
      overrides the tab bar.
  13. The views behind the tab bar have a two color gradient, diagonal from the top left (0,0) to the bottom right (1,1),
      with a pale base in light mode and a deep base in dark mode. Copy these stops; do not compute or read colors:
      - Light: `#A6FFE8` to `#B8B8C9`.
      - Dark: `#00033F` to `#005B6B`.
      The two modes must stay clearly different, or the components cannot be tested over both backgrounds, and the
      example changes the background by itself when the system switches between light and dark, without a restart.
      Origin: `#00033F` and `#00FFBC`, read on 2026-11-30 from the owner's active iTerm2 profile (its background and
      text color); light mixes 35% of `#00FFBC` and 28% of `#00033F` into white, dark ends at 35% of `#00FFBC` over
      `#00033F`. The owner confirmed these backgrounds on 2026-11-30 with a screenshot of them (second prompt set below).
- Status: iOS done (`docs/task-log.md`, 2026-11-30). Android, HarmonyOS, the mini program, Flutter and React Native
  Android: the Windows session's work, not checked here. Flutter and React Native iOS: not done.
- Flat style, raised plus button (iOS): the flat tab bar does not follow `CYLPlusButtonCenterYMultiplier` (0.3 and -0.5
  drew the same, iOS 27.2, 2026-11-30), so the button covered its tab's title. The example sets
  `CYLPlusButtonCenterYOffset` to -16 in the flat style (`af88fc1`); the title is readable and the button stays raised.
  Skills: `cyl-example-taglist`, `cyl-tabbar-integration`.

## The gradient moves in waves (added 2026-11-30)

- Prompts (verbatim), in the order sent:

> 更新example tag ，文档，并 让渐变背景动起来，实现波动效果
> 更新example tag 文档，将目前的配色作为暗黑模式的背景色，白天模式使用本项目icon图片中两个占比最大的色块，在example切换白天黑夜模式时自动更换背景颜色。
> 更新example tag： 需要暗黑模式与白天模式的背景保持区别，否则无法测试白天模式与暗黑模式的背景色与我们组件叠加后的效果。 白天要浅色低，暗黑要深色底。这个是原则，最终想实现的效果参考本图：。/private/tmp/xpr/csvc-badge/build/look/chk-all.png
> 更换你白天模式背景色以下面截图的颜色为准：更新example tag： 需要暗黑模式与白天模式的背景保持区别，否则无法测试白天模式与暗黑模式的背景色与我们组件叠加后的效果。 白天要浅色低，暗黑要深色底。这个是原则，最终想实现的效果参考本图：。/private/tmp/xpr/csvc-badge/build/look/chk-all.png

- Prompts (English): (1) "Update the example tag and documents; make the gradient background move, with a wave effect."
  (2) "Document the current colors as the dark mode background; light mode uses the two largest color areas of this
  project's icon; the background changes automatically when the example switches between light and dark." (3) "The dark
  and light backgrounds must stay different, or our components cannot be tested over both. Pale base in light mode, deep
  base in dark mode: that is the principle; the wanted result is this picture." (4) "Change your light mode background to
  the colors of the screenshot below, which decides" (with prompt 3 and its picture again).
- Reading: prompt 4 is the latest and replaces the icon colors of prompt 2. The picture is a local contact sheet of the
  stops in rule 13; it is not committed.
- Rule (every platform's example):
  14. The gradient moves: two filled sine waves over it, each one view width long, moving by exactly one length so the
      motion repeats without a jump, in opposite directions.
      - Wave 1: baseline at 60% of the height, amplitude 22, period 9 s, moves left. Fill: light white at 35%, dark
        `#00FFBC` at 10%.
      - Wave 2: baseline at 72%, amplitude 28, period 14 s, moves right. Fill: light `#00FFBC` at 16%, dark `#00FFBC` at
        7%.
      - Use the platform's animation system (iOS: Core Animation, no timer). The fills change with light and dark too.
      - With the system's reduce motion setting on, the waves stand still. Keep them still in unit tests.
      - A backdrop behind a navigation bar, under the page's own gradient, has no waves: two sets would not line up.
- Status: iOS done (`91f90d7`). Other platforms: not done here. Skills: `cyl-example-taglist`, `cyl-tabbar-integration`.

## WeChat mini program: Windows sessions build it, with a locally stored AppID (added 2026-12-01)

- Prompt (verbatim): "写进agent example相关tag， 没有就新增， 微信小程序appid 本地存储路径在 这里， macos请转发给windows session完成小程序开发， > C:\w\cvcm-b\CrossPlatform\wechat-miniprogram\project.private.config.json APPID 用这个里面的，全英文"
- Prompt (English): "Write this into the example-related tag of the agent documents; create the tag when there is none. The local file that stores the WeChat mini program AppID is here; macOS, please forward mini program development to the Windows session to complete: `C:\w\cvcm-b\CrossPlatform\wechat-miniprogram\project.private.config.json`. Use the AppID in this file. All in English."
- Rules:
  15. Windows sessions complete mini program development. A macOS session that has mini program work (code, DevTools
      builds and runs, automation, screenshots) forwards it to a Windows session (`ListAgents` to find it,
      `SendMessage` to send the task).
  16. The AppID is stored on the Windows host, in
      `C:\w\cvcm-b\CrossPlatform\wechat-miniprogram\project.private.config.json`. Use the AppID in that file.
      - It goes only into the git-ignored `project.private.config.json` of the mini program project being run
        (here `CrossPlatform/wechat-miniprogram-cylsearch/project.private.config.json`). The committed
        `project.config.json` is not changed for it.
      - This repository is public: never print, log, commit or send the AppID, including in documents, screenshots,
        replies and messages to other sessions. A forwarded task names the path, never the value.
- File scope: that file is outside this project. With this prompt (2026-12-01) the owner named it as the AppID source,
  for reading its AppID only. It covers no other file in that folder or worktree (see `file-scope`).
- Build, run, automation and screenshots use `wechatide-skill` (see `miniprogram`).

## The iOS example and CI use SwiftPM, not CocoaPods (added 2026-12-04)

- Prompt (verbatim): "更新或新增example 的tag，要求iOS example 以及CI 使用SPM 替换cocoa pods 防止进行版本管理。CI和example 以及readme 需要移除cocoa pods 演示。改用spm"
- Prompt (English): Update or add the `example` tag: the iOS example and CI use SwiftPM instead of CocoaPods for version management. CI, the example and the README drop the CocoaPods demonstration and use SwiftPM.
- Rules (tags `example-demos` and `ci-cd`):
  1. `CYLSearchExample` takes every dependency through Swift Package Manager, by version (`from:`), from the thin `-Swift` mirrors; the core
     is the local package `.`. No `Podfile`, `Podfile.lock` or CocoaPods workspace for the iOS example. Commit `Package.resolved`.
  2. `ios.yml` builds, analyzes, tests and takes screenshots of the SwiftPM project (`-project`, no `pod install`). `pod lib lint` stays while
     releases ship the podspec.
  3. README shows no CocoaPods install or demo steps for iOS; it shows Swift Package Manager.
  4. Link the package products to the app target only, never also to the test bundle (duplicate classes).
  5. A demo that SwiftPM cannot provide keeps its code and gets a TODO here; never remove or hide it silently.
  6. Flutter and React Native iOS examples are outside this rule (their iOS builds need CocoaPods).

### Flutter on SwiftPM, React Native unchanged, missing packages (added 2026-12-04)

- Prompt (verbatim): "example tag 再追加Try Flutter's Swift Package Manager support and leave React Native as is (RN has no SwiftPM path yet). 在做cocoapods迁移过程中如果有任何依赖问题，询问advisor建议后如有必要可以新建仓库支持spm。比如：SVGA 演示在 SPM 下不会动，因为镜像缺 SVGAPlayer 依赖，找不到支持spm的版本，就新建仓库支持spm SVGAPlayer版本。"
- Prompt (English): Add to the `example` tag: try Flutter's Swift Package Manager support and leave React Native as is (it has no SwiftPM path yet). If any dependency problem appears while moving off CocoaPods, ask the advisor and, if needed, create a new repository that supports SwiftPM; for example, when no SwiftPM version of SVGAPlayer exists, create one.
- Rules (this replaces rule 6 above for Flutter):
  7. The Flutter iOS example uses Flutter's Swift Package Manager support where it works; record what does not.
  8. The React Native iOS example stays as it is (CocoaPods).
  9. A dependency without a SwiftPM package: ask the advisor first; if needed, create a repository that provides one (keep the upstream
     license and say where it came from), then depend on it by version.

### SVGA under SwiftPM (2026-12-04)

- Decision (agent after advisor, owner may overrule): no new repository. https://github.com/jfyGiveMeFive/SVGAPlayer-Lite `v1.0.8` (the
  source of the `SVGAPlayerLite` 1.0.8 pod, Apache-2.0) already has a `Package.swift`; a throwaway consumer resolved it cold and compiled.
- Missing part, in the tab bar package: no dependency on it, and `<SVGAPlayerLite/SVGA.h>` does not resolve under SwiftPM
  (`<SVGAPlayerLite.h>` does). Requested from the Mac-CYLTabBarController session on 2026-12-04.
- TODO: SVGA demos do not animate in the iOS example until a tab bar release carries both; keep their code.
- DONE 2026-12-06: tab bar mirror 1.100.3 has the trait `SVGA`; the example turns it on and the SVGA icons draw (docs/Swift-Package-Manager.md). The two lines above about the missing part describe 1.100.2.
- Not verified: linking an app against the static `ProtobufObjC.xcframework`; enabling a non-default trait from an Xcode project.

### Package traits of the iOS example (2026-12-04)

- The traits come from the example's local package `CYLSearchExample/Packages/ExampleDependencies` (`traits: ["Lottie"]`). Without it, the
  test build resolved the tab bar without the `lottie-spm` package (one test skipped, "no animation engine"), while the build action had it.
- Check after any dependency change: `Package.resolved` lists `lottie-spm`, and the unit tests skip 0 tests.
- When the tab bar mirror publishes the `SVGA` trait (announced 1.100.3), add it to this package.

### SwiftPM conversion: local verification (2026-12-04)

- Own simulator "iPhone 18 Pro (CYLSearch SPM)", Xcode 27.2, the CI scripts: build and analyze pass; unit tests 163 run, 0 skipped,
  0 failures; the ten screenshot screens compared by eye with master's iOS run 1043 (light mode only).
- Only differences, both SVGA (TODO above): the Examples tab's SVGA view shows the placeholder image, and the SwiftUI host's tab bar shows
  the SF Symbol icons instead of the SVGA icons. The other differences are the simulator's status bar and keyboard.
- TODO: dark mode not compared; the Flutter example on SwiftPM (rule 7) not tried yet; the analyze run was not on an empty build folder
  (removal failed once), so its warning count (0) is not comparable.

### Tab bar status, relayed by the owner (2026-12-04, not verified here)

- Traits `SVGA` and `PAG`, both default-off, using SVGAPlayer-Lite from 1.0.8. Naming traits replaces the defaults, so the example's
  package needs `traits: ["Lottie", "SVGA"]`.
- Mirror 1.100.3 is not published; SVGA playback is not yet verified there. After it is published: set `from: "1.100.3"` and the traits in
  `CYLSearchExample/Packages/ExampleDependencies`, then compare the SVGA screens again.
- Flutter (rule 7): their plugin does not build under SwiftPM yet (the relative path resolves wrongly through the symlink; with the mirror
  URL `CYLTabBarController/CYLTabBarController.h` is not found). TODO: blocked until the tab bar session reports a fix.
- Engine registration for a consumer of `CYLAnimatedItem` alone: not handled yet.

### Flutter on SwiftPM: plugin done, example blocked (2026-12-04)

- Plugin: `CrossPlatform/flutter_cylsearch/ios/cyl_search_view_controller/Package.swift` (releases by URL; the podspec stays). Verified with a
  throwaway app (Flutter 3.47.9, `flutter: config: enable-swift-package-manager: true` in its pubspec, never the global flag): no Podfile,
  `flutter build ios --simulator` succeeds, the app shows `CYLSearchView` with its placeholder image and text on an iOS 27.2 simulator.
- Decision (agent, owner may overrule): the plugin takes the published core mirror (`from: "0.1.0"`), not the working tree, because a
  relative path breaks when Flutter symlinks plugin folders. `Sources/` is unchanged since 0.1.0; a later core change needs a release first.
- Example (2026-12-06, builds pass, not launched (`docs/Swift-Package-Manager.md`)): Swift Package Manager
  (`enable-swift-package-manager: true`), no `Podfile`; `ios/CYLTabBarTraits` asks the tab bar mirror for the `Rive` and `SVGA`
  traits and `Runner.xcodeproj` depends on it. The tab bar fix (`06ad6e1f`) shipped in 1.100.5.
- TODO (not verified): animated items in the Flutter plugin under SwiftPM (the core asks for no traits); the engine-free probe showed none.

- 2026-12-04, later: rule 2's "`pod lib lint` stays" is overruled by the owner; see docs/instructions/ci-cd.md, "CI and release use Swift
  Package Manager, no CocoaPods command".

## Target names against package targets (2026-12-04, from CYLDeallocBlockExecutor)

- Target names: no target of an example project has the name of a target in a Swift package it depends on (name the app target `<Name>-App`). Xcode 26.6 gave both one intermediates folder and failed with `Multiple commands produce`; Xcode 27.2 did not, so a green local build does not clear it. Check after adding or renaming a target or a package.
- Prompt (verbatim): the cross-project task "排查任务：Xcode "Multiple commands produce" 同名 target 冲突（来自 CYLDeallocBlockExecutor 的经验，2026-12-04）" (check every project's
  target names against every package's targets, rename on a clash, append this rule).
- Prompt (English): Investigate the Xcode "Multiple commands produce" clash of equally named targets and add the rule.
- Checked at `1ddaa2b6`: **no clash**. Project targets: `CYLSearchExample`, `CYLSearchExampleTests`; Flutter `Runner`, `RunnerTests`;
  React Native `CylsearchExample`; `CYLTabBarSPM`; the generated `CYLSearchSPM`. Package targets (`swift package dump-package` of the
  checkouts and the local packages): the CYL mirrors, `Lottie`, `RiveRuntime`, `ExampleDependencies`, `flutter_cylsearch`: none equal.
  Not covered: packages only React Native or `Examples/CYLTabBarSPM` resolve beyond those checkouts, and Flutter's generated packages.
- CI run 47249119054 (Xcode 26.6) passed all jobs; no `Multiple commands produce` in its log.

## Read this file first; examples depend on the thin `-Swift` mirrors (added 2026-12-09)

- Prompt (verbatim and English): `docs/task-log.md`, "examples and sub-dependencies take the thin `-Swift` mirrors; slim the sync
  scripts" (2026-12-09). Reference: CYLTabBarController issue 826 (SwiftPM through the mirror: 2.8 MB instead of a 703 MB clone).
- Rules (every platform's example):
  17. Before any example operation (code, build, run, screenshots, a dependency change of an example) read this file in full,
      then do the operation.
  18. iOS: an example takes every sibling library from its thin mirror `<Library>-Swift` by version (`from:`), never from the
      main repository: CYLTabBarController-Swift, CollectionViewClassifyMenu-Swift, CYLTableViewPlaceHolder-Swift,
      CYLDeallocBlockExecutor-Swift, CYLSearchViewController-Swift. A mirror holds `Package.swift`, the iOS sources, LICENSE and
      README only. Full rule and the list of current SwiftPM dependencies: [dependencies.md](dependencies.md), "Sub-dependencies
      come from the `-Swift` mirrors".
  19. This prompt overrides rule 8 ("the React Native iOS example stays as it is (CocoaPods)"): its `Podfile` still fetches the main
      CollectionViewClassifyMenu and CYLTableViewPlaceHolder repositories with `:git`; it moves to the mirrors (React Native 0.88
      has `spm_dependency`) in its own step. TODO until then.
  20. The other platforms have no mirror (the mirrors carry none of their files). Their sync scripts fetch only the pinned commit,
      shallow and sparse ([dependencies.md](dependencies.md)); a script never clones a whole repository or its history.
  21. A simulator run of an iOS example inside a local CI dry run (build, launch, debug, screenshot) uses `simslim` first, as the
      `ci-cd` tag says (docs/instructions/ci-cd.md, "Simulators in a local CI dry run", 2026-12-18); the screenshot itself is
      `xcrun simctl io <udid> screenshot`.
