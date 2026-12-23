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
- Closed (2026-12-24): the collapsed bar over a `UITableViewController` was made by a test probe, not by the product
  (docs/bottom-search-bar.md, "A list that is itself the host").
- Closed (2026-12-24): the two iOS 17.5 failures of `CYLSearchExampleSearchBarTests`. Focus was a core bug (the pushed
  page's title view was last laid out while transparent); the plus title test read the wrong color.


## TODO (2026-12-24): three open items of #103

- Context: after `d8cd056`; #103 stays a draft, no merge.
- Requirements: (1) fix the bottom bar collapsing over a `UITableViewController` (and check a
  `UICollectionViewController`), failing test first; (2) the two iOS 17.5 failures of `CYLSearchExampleSearchBarTests`;
  (3) an iPad run of `CYLSearchBottomBarTests` from one build-for-testing product.
- Prompt (verbatim): "Next on #103 (branch chore/pending-tasks-after-pr100, head d8cd056): three open items that a user
  can meet or that hide a result. Keep #103 a draft; do not merge." (English already; full text in the dispatch.)
- Acceptance: 100: all three with tests on iOS 27.2, 17.5 and iPad; 60: item 1 fixed and tested.
- Status: DONE (2026-12-24), tested at `fdcb35e`; counts in docs/bottom-search-bar.md and on #103.
