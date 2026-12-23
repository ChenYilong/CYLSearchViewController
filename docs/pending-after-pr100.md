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


## DONE (2026-12-24): three open items of #103

- Context: after `d8cd056`; #103 stays a draft, no merge.
- Requirements: (1) fix the bottom bar collapsing over a `UITableViewController` (and check a
  `UICollectionViewController`), failing test first; (2) the two iOS 17.5 failures of `CYLSearchExampleSearchBarTests`;
  (3) an iPad run of `CYLSearchBottomBarTests` from one build-for-testing product.
- Prompt (verbatim, in English already):

  > Next on #103 (branch chore/pending-tasks-after-pr100, head d8cd056): three open items that a user can meet or that
  > hide a result. Keep #103 a draft; do not merge. An independent review of 1e43067..d8cd056 runs at the same time; its
  > findings come in a second message.
  >
  > 1. The bottom bar disappears with a UITableViewController host (keyboard up, list scrolled: height 0, iOS 17.5 and
  >    27.2). This is a product bug in code already on master, so it needs a fix, not a note.
  >    - First a failing test: UITableViewController host, keyboard up (decided by UIKit's notification), scroll to
  >      several offsets with and without animation, and after each check on screen, not in the constraint: height 44,
  >      bottom edge 8 pt above the keyboard, both side edges. Also: the keyboard goes down again after scrolling, and the
  >      bar rests at its normal gap; and a text field in a row that has the focus instead of the bar.
  >    - Find the cause before you choose the fix. A lead, not a decision: the host view is itself the scroll view, so
  >      keyboardLayoutGuide and safeAreaLayoutGuide live in its scrolling coordinates and their order can turn round
  >      while it scrolls. For a host view that is a UIScrollView, anchoring to frameLayoutGuide with the bottom taken
  >      from the keyboard notification state may be steadier. Other hosts keep keyboardLayoutGuide.
  >    - The same check for a UICollectionViewController host.
  >    - If interactive dismissal behaves differently for such a host after the fix, say so in the public comment and in
  >      docs/bottom-search-bar.md.
  >    - Strengthen testTableViewControllerWithTheKeyboardUpEndsTheLastRowAboveTheFade so that it cannot pass with a
  >      collapsed bar, and find out why it was once 4 pt off on iOS 17.5.
  > 2. testFirstLevelPageInstallsAPushingBar and testPlusButtonIsRaisedAboveTheTabBar fail on iOS 17.5, on master too.
  >    Find out for each whether the product or the test is wrong on 17.5. Fix it in this repository. If the cause is in
  >    CYLTabBarController, change nothing there: write the evidence into the open box on #103.
  > 3. An iPad run of all CYLSearchBottomBarTests (the build hung twice). Reuse one build-for-testing product for all
  >    devices with test-without-building, so nothing is compiled per device. If it hangs again, report where (process
  >    sample), and go on.
  >
  > Then, on the final head from a clean export on the internal disk: the full unit suite once on iOS 27.2, all of
  > CYLSearchBottomBarTests and the two tests of item 2 on iOS 17.5, and the iPad run. Tick or update the boxes on #103
  > with commands and results. Commit and push after each numbered item. If an item fails twice, stop it and report what
  > you know. Delete your own simulators and derived data at the end.
  >
  > Report with worker_done: final head, the cause of the collapse and the fix, results per device with counts, and what
  > is still open.

- Acceptance: 100: all three with tests on iOS 27.2, 17.5 and iPad; 60: item 1 fixed and tested.
- Status: DONE (2026-12-24), tested at `fdcb35e`; counts in docs/bottom-search-bar.md and on #103. Item 1: no product
  bug, the collapse was made by a test probe; tests added.
