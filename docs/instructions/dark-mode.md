# Dark mode [`dark-mode`]

Added 2026-11-30.

- Prompt (verbatim): "找到本项目instructions 相关文件（可能包含根目录的agent Claude文件instructions 文件， 首先确认下面内容的归类。如果agent Claude文件文件超出每个文件200行限制，则优先放入docs 里的instructions文件夹合适文件，）以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入，并且在本次任务中就执行一次下面的指令：
更新或者新建暗黑模式tag
这个占位图 overlay 使用的组件为cylanimateditemview 本core核心代码应使用已经有默认auto的tint逻辑并需要检查为何没有正确tint 以适配暗黑模式。"
- Prompt (English): "Find the instruction and skill files, write in English, and carry this out once in this task: update
  or create a dark mode tag. The overlay placeholder uses CYLAnimatedItemView; this core must use its existing default
  automatic tint logic, and check why it did not tint, to adapt to dark mode."

## Rules

1. Check every screen of the core, and every picture and animation on it, in light and in dark before calling it done.
   Evidence is a labeled screenshot of both.
2. Animated art of one color relies on `CYLAnimatedItemView`'s default rendering mode (`automatic`): it tints the file
   with the item's effective icon color. The core sets no `animationTint`, `alwaysTemplate` or color override to make
   a file work.
3. `automatic` tints a file only when it detects one color: Lottie JSON with every fill and stroke within +-2/255 and no
   gradient or image layer, or a GIF whose first frame is 98% one color. PAG, SVGA and Rive keep their own colors.
4. Art that should be tinted but is treated as multi-color is fixed in the file by its owner (for placeholder art:
   CYLTableViewPlaceHolder), then pinned here.
5. The core's own icon images are templates (`.alwaysTemplate`) so that they take the tint. Core colors are dynamic
   system colors.
6. The default color of a picture is the base component's built-in color (`CYLAnimatedItemView`: `UIColor.label` in the
   normal state, so black in light and white in dark). A subclass or this core adds no default color of its own, such
   as the app tint (added 2026-11-30, the owner: reuse the default dark mode tint, no special customization).

## When art is invisible or not tinted in dark mode

1. Find the file the screen shows and list its fill and stroke colors (and any gradient or image layer).
2. Apply rule 3 to see what `automatic` decides.
3. Prove the cause with a local, uncommitted change to the file, with light and dark screenshots, then restore it.
4. Report the cause to the owner of the file.

## Record

- 2026-11-30, first use: the `.noContent` placeholder (`CYLPlaceholderEmpty.json`, CYLTableViewPlaceHolder
  `a96b71e7`) is nearly invisible in dark mode. Cause: it has five fills (0, 0, 0) and one fill (58, 58, 58), the ground
  shadow, so `automatic` treats it as multi-color and keeps its black. It is also not in the library's
  `scenarioLineIcons`, so it gets no gray override. The core turns nothing off. With that one fill set to (0, 0, 0)
  locally, `automatic` tinted the cactus with the app tint in light and dark. Evidence: the task log entry
  "tint the placeholder in dark mode". TODO: CYLTableViewPlaceHolder makes the file one color (or states another fix),
  then the iOS pin moves and the screenshots are taken again. Not checked on other platforms.
- 2026-11-30, why light mode was tinted too: `CYLPlaceholderView` passes `tintColor` (the app tint) to
  `CYLAnimatedItemView` as the subclass color, which outranks the built-in `UIColor.label`. The "tinted with the app
  tint" result above was this customization, not the default. A trial with the one-color file and without that default
  gave black in light and white in dark (`docs/assets/ios-sim-iphone18pro-ios272-20261130-dark-placeholder-default-color-trial-at-cfe1ae8.png`). Needed in CYLTableViewPlaceHolder: both changes. Its
  `fa4664a8` has the file only; the color change waits for its owner. The pin here has not moved.
- 2026-11-30, fixed on iOS at `49464b7`: CYLTableViewPlaceHolder `3c196dd9` has both changes (its owner chose the label
  color, reported by its macOS session). The cactus is black in light and white in dark; a selected icon keeps the tint
  color and an explicit icon color still wins (the last two reported, not checked here). On iOS every template
  placeholder icon without an explicit color now uses the label color instead of the app tint. Before and after:
  `docs/assets/ios-sim-iphone18pro-ios272-20261130-dark-placeholder-fixed-at-49464b7.png`. Android, HarmonyOS and the mini program keep their pins.
