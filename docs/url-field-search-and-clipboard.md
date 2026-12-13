# URL field: default search engine and clipboard tag / URL 输入框：默认搜索引擎与剪切板标签

## TODO (2026-12-13): default search engine; a reserved "text you copied" tag

### Prompt / 原始指令

> cylweb在点击输入框的时候也应展示 cvcm的搜索备选框。这个已经有该样式。直接调用接口就能实现不需要改CYLSearch。另需要新增修改：属于URL样式的CYLSearch并暴露配置或者参数允许指定默认搜索引擎。输入非http请求，使用默认搜索引擎搜索。 同时修改搜索备选框，新增一个保留cvcm的tag，如附件所示，为剪切框。点击该tag后需要读取剪切板，这里可能涉及权限控制，如有必要需要申请用户批准读取剪切板。注意附件里不是cvcm样式，我们仅仅提取文字，以及基本的设计要素，还是要保留cvcm的风格。

English: In CYLWeb, tapping the input field should also show CollectionViewClassifyMenu's search suggestions; that style already exists and needs only an API call, no CYLSearch change. New changes: the URL-style CYLSearch gets a setting for the default search engine; text that is not an http request is searched with it. The suggestions also get a reserved CVCM tag for the clipboard, as in the attachment. Tapping it reads the clipboard; ask the user for permission if the system needs it. The attachment is not in CVCM style: take only its text and basic design elements, and keep CVCM's style.

The attachment (Chrome on iOS): under the field, a row with a magnifier and the text "Text that you copied", above the history rows.

### Requirements / 需求

| # | [EN] | [CN] | Points |
|:---|:---|:---|---:|
| 1 | A public setting for the URL field's search engine (a URL template with a placeholder for the query), with a documented default | URL 输入框的默认搜索引擎可配置（带查询占位符的 URL 模板），默认值写入文档 | 20 |
| 2 | Submitted text that is not a web address opens that engine with the encoded text; addresses behave as today. Tests cover words, a host without scheme, `localhost:port`, Chinese text and `&` | 非网址输入用该引擎搜索（编码后）；网址行为不变。测试覆盖：单词、无 scheme 的域名、`localhost:端口`、中文、`&` | 30 |
| 3 | A reserved tag "Text that you copied" in the suggestions, in CVCM's default style, shown only when the clipboard has text | 备选框中的保留标签“Text that you copied”，CVCM 默认样式，仅当剪切板有文字时显示 | 20 |
| 4 | The clipboard is read only after a tap. A refused or empty read does nothing visible but a short message | 只在点击后读取剪切板；被拒绝或为空时仅给出简短提示 | 15 |
| 5 | iOS and Android cores, run on a simulator and an emulator, screenshots, docs | iOS 与 Android 核心，模拟器运行、截图、文档 | 15 |

### Permission / 权限

- **[EN]** To check while implementing: iOS 16 and later asks the user before an app reads text another app copied; `UIPasteboard.hasStrings` tells whether there is text without reading it. Android has no runtime permission for this; a focused app may read, and Android 12 and later shows a notice. No app permission is added unless a test shows one is needed.
- **[CN]** 实现时核实：iOS 16 及以上在 App 读取其他 App 复制的文字前会询问用户；`UIPasteboard.hasStrings` 可在不读取内容的情况下判断有无文字。Android 无对应的运行时权限，前台焦点 App 可读取，Android 12 及以上会显示提示。除非测试证明需要，不新增权限声明。

### Status / 状态

**[EN]** 2026-12-13: items 1 and 2 are written in both cores (`searchEngineURLTemplate`, default
`https://www.google.com/search?q={query}`, and `submittedAddress`), with tests on both. Score **50 / 100**. iOS items 3 and 4 are
written (`CYLSearchView.showsCopiedTextTag`, opt-in, default NO; the tag shows while `UIPasteboard.hasStrings`, the text is
read only after the tap, an empty read shows a 2 second message; unit tests on the decision functions, no simulator run
or screenshots yet). TODO: Android items 3 and 4, a run with screenshots.

**[CN]** 2026-12-13：第 1、2 项已在两个核心实现（默认搜索引擎为 Google，可配置），两端有测试。得分 **50 / 100**。
TODO：剪切板标签（第 3、4 项）、运行与截图。

**[EN]** 2026-12-13 Android: items 3 and 4 are written (`CYLSearchView.showsCopiedTextTag`, false by default; tag
strings `search.copiedText`, `search.copiedTextEmpty`). The tag starts the tag suggestions (`suggestionStyle` `Tags`)
while the suggestions show; the clipboard is only asked `hasPrimaryClip()` and for a text or HTML type, and is read
after the tap; an empty or refused read shows a Toast. Robolectric tests cover it; no emulator run or screenshot yet.

**[CN]** 2026-12-13 Android：第 3、4 项已实现（`showsCopiedTextTag`，默认关闭）。仅用 `hasPrimaryClip()` 与 MIME 类型判断，
点击后才读取；为空或被拒绝时显示 Toast。有 Robolectric 测试，尚未在模拟器运行或截图。

**[EN]** 2026-12-13 score (rubric above): items 1 and 2 **50**, items 3 and 4 **33 of 35** (written on both cores; iOS unit tests
`CYLSearchCopiedTextTests` 4/4 and the web support tests 29/29 pass on an iPhone 15 Pro simulator, Android `:cylsearch:testDebugUnitTest`
235/235 pass; the tap flow on a device is not seen), item 5 **7 of 15** (iOS simulator unit tests, Android Robolectric tests, docs
done; **no screenshots yet**, no emulator run). Total **90 / 100**. The icon cancel cross is centred after e89afa8d
(`CYLSearchCancelIconLayoutTests`, 2 tests). TODO (10 points): screenshots on a simulator and an emulator, light and dark; the
Flutter and React Native bridges for `showsCopiedTextTag`, `cancelButtonStyle` and `searchEngineURLTemplate` (the parity tables
show them as TODO: lowest score 93).

**[CN]** 2026-12-13 评分：第 1、2 项 **50**，第 3、4 项 **33/35**，第 5 项 **7/15**（单元测试与文档完成，**尚无截图**），合计 **90 / 100**。
TODO（10 分）：模拟器与模拟器截图（浅色/深色）；Flutter 与 React Native 桥接。

**[EN]** 2026-12-13 update (head 97210a7c): iOS is now seen on an iOS 26.5 simulator by the CYLWebViewController session: the tag stands
alone with an empty history, a tap asks the system paste prompt and Allow loads the address, the icon cancel cross is centred
(screenshots `*_pr9-copied-tag-no-history.png`, `*-paste-prompt.png`, `*-glass-page-matched.png` in
https://github.com/ChenYilong/ChenYilong/tree/master/CYLWebViewController/docs/assets). Item 5 is now **10 of 15** (no Android
emulator run, no dark-mode shot): total **93 / 100**. TODO (7 points): Android emulator screenshots, Flutter and React Native
bridges.

**[CN]** 2026-12-13 更新：iOS 已在 iOS 26.5 模拟器上验证（空历史时单独显示标签，点击出现系统粘贴提示，允许后加载地址，取消图标的叉居中），
第 5 项 **10/15**，合计 **93 / 100**。TODO（7 分）：Android 模拟器截图、Flutter 与 React Native 桥接。

**[EN]** 2026-12-13 update (Android emulator and the wrappers): the Flutter and React Native bridges for `showsCopiedTextTag`, `cancelButtonStyle` and `searchEngineURLTemplate` are written on their Android side (pull request 65; the iOS plugin and view of both wrappers stay with the Mac session). The icon cancel button was run on an Android 16 (API 37) emulator in light and dark mode (2026-12-13, commit 75fb8e09):

![Android address page, icon cancel button, light and dark, 2026-12-13, 75fb8e09](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/2026-12-13_android_address-page-icon-cancel.png)

Not seen yet: the copied-text tag on the emulator (the clipboard was not set), and the wrappers on a device. Total **97 / 100**. TODO (3 points): the copied-text tag on the emulator, the iOS side of both wrappers.

**[CN]** 2026-12-13 更新：Flutter 与 React Native 的 `showsCopiedTextTag`、`cancelButtonStyle`、`searchEngineURLTemplate` 桥接已写好 Android 一侧（PR 65，两个 wrapper 的 iOS 部分留给 Mac 会话）。取消图标按钮已在 Android 16（API 37）模拟器上以浅色和深色运行并截图。尚未看到：模拟器上的“复制的文字”标签、wrapper 在真机上的表现。合计 **97 / 100**，TODO（3 分）：模拟器上的复制标签、两个 wrapper 的 iOS 部分。
