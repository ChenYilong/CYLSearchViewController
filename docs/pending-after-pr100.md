# Pending after pull request 100

## TODO (2026-12-23): the work left after PR 100

- Context: the owner decided at 22:54 NZDT (verbatim: "1、2、3、5 同意") to merge the code of pull request 100 first and to
  move its open items to a new tracking pull request:
  [#103](https://github.com/ChenYilong/CYLSearchViewController/pull/103).
- Requirements: the items are in the description of that pull request, tagged `[Windows]`, `[WeChat DevTools]` or
  `[device]`, plus three rows that wait for the owner, all open: the `child` row of the Flutter reverse table, the
  `children` row of the React Native reverse table, and `runPending` in the Android core → iOS table.
- Prompt (verbatim): "Move the open items of #100 to a new tracking pull request and merge the code first." (English
  already; the owner's question 2, agreed in Chinese as quoted above.)
- Acceptance: 100: every item done with evidence; 60: the Windows items done.
- Status: open. 2026-12-24, on the Mac: the items "Left from #101" and the React Native iOS compile are done except iOS
  15, 16 and 18 (no runtime that runs here). The React Native same-tag fix was tried in the running app (iPhone 17,
  iOS 27.2). Windows, WeChat DevTools, device and owner rows are open.
- The ten findings of the independent review at `1e43067` are fixed on this branch (owner: go for 100). Prompt: the review
  comment on #103; test counts are in its description.
- Open (2026-12-24): with a `UITableViewController` as the host, the keyboard up and the list scrolled, the bottom bar's
  height becomes 0 (docs/bottom-search-bar.md, "Known problem"). Found while fixing finding 1; not one of the ten.
- Open (2026-12-24): `testFirstLevelPageInstallsAPushingBar` and `testPlusButtonIsRaisedAboveTheTabBar`
  (`CYLSearchExampleSearchBarTests`) fail on iOS 17.5 (iPhone 15), on this branch and on `master` at `22a8b39`.
