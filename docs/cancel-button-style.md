# Cancel button style / 取消按钮样式

## TODO (2026-12-13): text and icon styles for the search bar's cancel button

### Context / 背景

- **[EN]** Asked from CYLWebViewController (its pull request 9, tab bar navigation that follows Chrome). This branch starts from `feat/webview-support` (pull request 60), the line that project pins.
- **[CN]** 由 CYLWebViewController（其 pull request 9，参考 Chrome 的 TabBar 导航）提出。本分支基于 `feat/webview-support`（pull request 60），即该项目当前锁定的分支线。

### Prompt / 原始指令

> 同时cylseach 中输入内容时候的，最右侧的取消按钮封装为取消的文字样式，新增内置取消icon，新增为icon取消样式模仿chrome设计 见图片。更新cylsearch core代码以支持本项目使用

English: In CYLSearch, while text is being entered, wrap the rightmost cancel button as a "text" cancel style. Add a built-in cancel icon and a new "icon" cancel style that follows Chrome's design (see the picture). Update the CYLSearch core so that this project can use it.

The picture (Chrome on iOS): a grey pill-shaped field; to its right, outside the field, a grey circle of about the field's secondary height with a grey `x`; a gap between the two.

### Requirements / 需求

| # | [EN] | [CN] | Points |
|:---|:---|:---|---:|
| 1 | A public cancel button style with two values, text and icon; text stays the default, so current apps do not change | 公开的取消按钮样式：text 与 icon；默认 text，现有 App 不受影响 | 25 |
| 2 | The icon style as in the picture: built-in icon, grey circle, outside the field, light and dark, an accessibility label "Cancel" | icon 样式与图片一致：内置图标、灰色圆底、位于输入框外、支持深浅色、无障碍标签“Cancel” | 30 |
| 3 | iOS and Android cores | iOS 与 Android 核心 | 25 |
| 4 | Tests, a run on a simulator and an emulator with screenshots, docs | 测试、模拟器运行与截图、文档 | 20 |

100 = all four; do not stop below 60. Flutter, React Native, HarmonyOS and the Mini Program are TODO. / 四项全部完成为 100 分；低于 60 分不停止。其余平台为 TODO。

### Status / 状态

**[EN]** 2026-12-13: written in the iOS core (`CYLSearchBarView.cancelButtonStyle`) and the Android core
(`CYLSearchBarView.cancelButtonStyle`, `CYLSearchBarCancelButtonStyle`), with an iOS test. Score **70 / 100**: style
setting 25, icon look 25 of 30 (not yet seen on a device), both cores 25, tests and docs 5 of 20 (no screenshots).
TODO: screenshots on a simulator and an emulator, light and dark.

**[CN]** 2026-12-13：iOS 与 Android 核心已实现，含 iOS 测试。得分 **70 / 100**。TODO：模拟器与仿真器的深浅色截图。
