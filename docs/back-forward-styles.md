# Back and forward: two styles side by side / 前进后退：两种并列样式

## TODO (2026-12-13): one navigation style choice, search bar or tab bar

### Prompt / 原始指令

> 将https://github.com/ChenYilong/CYLSearchViewController/pull/61 合并到https://github.com/ChenYilong/CYLSearchViewController/pull/63 。改造现有代码实现，封装在CYLSearch上增加前进后退，为一种样式，与cyltabbar管理前进后退，作为并列的样式选择。

English: Merge pull request 61 into pull request 63. Rework the existing code: back and forward on CYLSearch, wrapped up as
one style, offered next to the style where CYLTabBar manages back and forward.

- **[EN]** Done: pull request 61 is merged into this branch (`6af1bb5b`).
- **[CN]** 已完成：pull request 61 已合并进本分支（`6af1bb5b`）。
- **[EN]** TODO: a public navigation style with two values. `searchBar`: the back and forward buttons of
  `CYLSearchBarView` (`showsBackForwardButtons`, pull requests 59 and 61). `tabBar`: items 1 and 2 of CYLTabBarController's
  flat tab bar, the search bar shows none. Never both at once. The choice belongs to the container that has both
  (CYLWebViewController pull request 9), so CYLSearch gets no CYLTabBarController dependency for it.
- **[CN]** TODO：公开的导航样式，两个取值。`searchBar`：`CYLSearchBarView` 自带的前进后退按钮（`showsBackForwardButtons`，
  pull request 59 与 61）。`tabBar`：CYLTabBarController 扁平 TabBar 的第 1、2 项，搜索栏不显示按钮。两者不同时出现。
  该选择属于同时拥有二者的容器（CYLWebViewController pull request 9），CYLSearch 不因此新增 CYLTabBarController 依赖。

## Dependency rule / 依赖原则 (owner, 2026-12-13)

- **[EN]** CYLWebViewController depends on CYLTabBarController and CYLSearch. CYLSearch does not depend on the
  CYLTabBarController component. It may keep using CYLBadge and CYLAnimatedItem, which are separate products of the same
  repository and do not contain the tab bar.
- **[CN]** CYLWebViewController 依赖 CYLTabBarController 与 CYLSearch；CYLSearch 不依赖 CYLTabBarController 组件。可继续使用
  CYLBadge 与 CYLAnimatedItem：它们是同一仓库中的独立产品，不包含 TabBar。
