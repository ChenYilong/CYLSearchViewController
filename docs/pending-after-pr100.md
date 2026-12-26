# Pending after pull request 100

## TODO (2026-12-23): the work left after PR 100

- Context: the owner decided at 22:54 NZDT (verbatim: "1、2、3、5 同意") to merge the code of pull request 100 first and to
  move its open items to a new tracking pull request
  ([#103](https://github.com/ChenYilong/CYLSearchViewController/pull/103), merged on 2026-12-24). What was left open then
  is now tracked in [#107](https://github.com/ChenYilong/CYLSearchViewController/pull/107) (#104 carried it until its merge on
  2026-12-24).
- Requirements: the items are in the description of #107, tagged `[Windows]`, `[WeChat DevTools]` or
  `[device]`. The owner decided three more rows on 2026-12-24: the `child` row of the Flutter reverse table and the
  `children` row of the React Native reverse table are N/A, and `runPending` of the Android core is `internal`.
- Prompt (verbatim): "Move the open items of #100 to a new tracking pull request and merge the code first." (English
  already; the owner's question 2, agreed in Chinese as quoted above.)
- Acceptance: 100: every item done with evidence; 60: the Windows items done.
- Status: open. 2026-12-24, on the Mac: the items "Left from #101" and the React Native iOS compile are done except iOS
  15, 16 and 18 (no runtime that runs here). The React Native same-tag fix was tried in the running app (iPhone 17,
  iOS 27.2). Windows, WeChat DevTools and device rows are open.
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

## DONE (2026-12-24): third review of #103 (ten findings)

- Context: third independent review at `6ff06d5`, 99.2 of 100; table in the comment "Third independent review, at
  6ff06d5" on #103.
- Requirements: rows 1 to 10, the swipe back item tried with `axe`, one final run; #103 stays a draft, no merge.
- Prompt (verbatim, in English already):

  > Your run at 6ff06d5 is accepted. The third independent review scored it 99.2 of 100, no blocker, all eleven earlier
  > findings fixed. Ten small findings are left; the owner asked for 100. Same branch
  > (chore/pending-tasks-after-pr100), #103 stays a draft, do not merge.
  >
  > Read the table first: the comment "Third independent review, at 6ff06d5" on
  > https://github.com/ChenYilong/CYLSearchViewController/pull/103. Numbers below are its rows.
  >
  > A. Product code
  > - 1 and 2 are one place, outerTabBarTop in CYLSearchBottomBar.swift. Failing tests first: (1) nested tab bar
  >   controllers, inner tab bar hidden, a page that names a coveredHeight of 200: the fade must end at the top of that
  >   cover and a tap in the cover must reach it; (2) the same on an iPad with the tabs at the top: the fade's height
  >   stays above 0 and a tap above the bar reaches the page. Then use the outer tab bar only if the host names no cover,
  >   no toolbar shows, the tab bar is in the host's window and its top is at or below the bar's bottom edge. If that
  >   cannot be done in a few lines, take outerTabBarTop out again and write the iOS 17.5 strip down in
  >   docs/bottom-search-bar.md as a known limit: a rare strip is better than more special cases.
  > - 3 (plausible, run it before you change anything): rotate with the keyboard up, portrait to landscape and back, on
  >   an iPhone and an iPad. The bar must end 8 pt above the keyboard each time. Keep the test. If it passes, change no
  >   product code and record the run.
  > - 5: owningController stops at the first view controller.
  >
  > B. Tests: 4 (post the floating frame again while the bar is on screen) and 6 (the else branch for the iPad).
  >
  > C. Documents and long lines: 7, 8, 9, 10.
  >
  > D. The open item "interactive swipe back with the keyboard up": try it with `axe` on the simulator, as you did with
  > `axe tap`. One long swipe from the left edge (the pop finishes) and one short one (the pop is cancelled), on iOS 27.2
  > and 17.5: a pushed page with focusesOnAppear in the navigation bar, and a page with the bottom bar. After a cancelled
  > swipe the bar must be in its right place and the keyboard must not come up on the wrong page; the new completion
  > block in layoutSubviews does not look at isCancelled. If axe cannot drive the gesture after a few tries, say so and
  > leave the box open.
  >
  > E. One run at the end, on a clean export and your own simulators: iOS 27.2 whole unit suite, iOS 17.5 whole unit
  > suite, iPad CYLSearchBottomBarTests, core build. Do not run them all at once on this machine. Put the counts, commit
  > and date in the documents and the description of #103, then report: the head, the counts, which of 1, 2 and 3 were
  > real, and the result of D.

- Acceptance: 100: rows 1 to 10 closed, D on both iOS versions, the run green; 60: rows 1 and 2 fixed and tested.
- Status: DONE (2026-12-24), run at `71ab7fe` (counts in docs/bottom-search-bar.md). Row 3: no product change. Open:
  D on iOS 17.5.

## DONE (2026-12-24): fourth review of #103, and two owner decisions

- Context: fourth independent review at `7a10532`, 99.85 of 100, tests only; then two decisions of the owner.
- Requirements: rows 1 to 3 of the review's table, one look at the iPad limit with a real rotation, a final run;
  `runPending` internal on Android; `child` / `children` N/A. #103 stays a draft; this session does not merge.
- Prompt (verbatim, in English already):

  > Your run at 7a10532 is accepted: the fourth independent review scored it 99.85 of 100, no product bug, no blocker.
  > This is the last small batch, tests only. Same branch (chore/pending-tasks-after-pr100), #103 stays a draft, do not
  > merge.
  >
  > Table: comment "Fourth independent review, at 7a10532" on
  > https://github.com/ChenYilong/CYLSearchViewController/pull/103.
  >
  > 1. Row 1: the two SonarCloud annotations at CYLSearchBottomBarTests.swift:960 (unused parameter names).
  > 2. Row 2: the rotation test takes landscape back in its defer (a static mask that the added method reads), asserts
  >    after the turn back that the window is taller than wide, and skips only in the landscape step.
  > 3. Row 3: the "tab bar gone" step must fail without the window guard. Prove it once by taking the guard out locally,
  >    then put it back.
  > 4. The iPad limit you wrote down (keyboardLayoutGuide stays turned) was only seen with the test's own delegate change
  >    and a rotation asked for in code. Look at it once without both: a temporary build of the example (not committed)
  >    whose Info.plist allows landscape, on the iPad simulator, keyboard up in the bottom bar page, then a real device
  >    rotation with the Simulator's own rotate command (Device > Rotate Left; `orca computer` may click it if no command
  >    line tool does it). Take a screenshot in landscape and one back in portrait. Then correct the "Known limit"
  >    paragraph in docs/bottom-search-bar.md to what you saw: either the limit also holds for a real rotation, or it
  >    exists only for a rotation asked for in code. If you cannot make a real rotation after a few tries, say "not tried
  >    by a real rotation" in that paragraph. If the bar is wrong after a real rotation while a plain view pinned to the
  >    guide is right, that is a product bug: report it before you fix it.
  > 5. One run on the final head from a clean export, on your own simulator: the whole unit suite on iPhone iOS 27.2 (row
  >    2 is about later tests, so the whole suite), and CYLSearchBottomBarTests on iOS 17.5. Core build only if a file
  >    under Sources changed.
  >
  > At most one xcodebuild at a time: a second worker builds the wrappers' iOS examples on this Mac now. Report: head,
  > counts, what item 4 showed.

- Second prompt (verbatim, the coordinator's message):

  > Two decisions of the owner from today (24 Dec 2026) for the same branch. They close the two boxes under "Parity
  > tables" on #103. Do them next to your current batch; they change no iOS file, so your iOS runs stay valid.
  >
  > 1. Android: make CYLSearchPageLifecycle.runPending non-public (`internal`) in
  >    android/merged/cylsearch/src/main/kotlin/com/cyl/search/CYLSearchPageLifecycle.kt. The unit test is in the same
  >    module and keeps working. Then regenerate docs/ios-api-alignment.md with android/merged/scripts/ios-alignment.mjs
  >    (it needs the CollectionViewClassifyMenu checkout that the script names; the row disappears) and add the change to
  >    its history and to CHANGELOG.md, next to the line about Flutter and React Native. It is a removal from the public
  >    Android API: say so in that line.
  > 2. Reverse tables: CYLSearchLoadErrorPage.child (Flutter) and CYLSearchLoadErrorPage.children (React Native) are N/A,
  >    because iOS takes a `container` view and needs no parameter of that name. Change
  >    scripts/wrapper-reverse-alignment.py, regenerate both tables, and correct the places that still count or name the
  >    TODO row (docs/web-view-support.md:378, docs/pending-after-pr100.md:10, the score lines).
  >
  > Android is compiled and tested by the job "Android build and unit tests" on the pull request: wait for it on the final
  > head, and for `tables`. Run the table scripts' own tests locally (scripts/test_wrapper_api_alignment.py and what
  > .github/workflows/api-alignment.yml runs).
  > Tick the two boxes on #103 with the evidence. The owner has also agreed to merge #103 after your final run; I do the
  > merge, you do not. Put both results into the same worker_done report.

- Acceptance: 100: all rows and both decisions with runs; 60: the three rows fixed.
- Status: DONE (2026-12-24), run at `d002bfa`; Android job and `tables` passed at `7fc1499`. Open: a real rotation on
  the iPad.


## TODO (2026-12-24): the open items of the rotation fix's review

- Context: #106 took the rotation fix to `master` (`fcc0d69`); its review left items in the description of #104.
- Requirements: write them without a build (another worker uses the Mac).
- Prompt (verbatim, English): "a. A bar installed, or installed again, while the guide is already turned: in
  readBottomBarKeyboard also reload when nothing was reported and the guide is turned [...] b. A host that ends above the
  window's bottom: first a test that prints the turned guide [...] Do not change isTurned before that run shows the
  numbers. c. The second raiseKeyboard of the rotation test must fail, not skip. d. [...] the portrait frame that the iPhone
  printed is (539, 472, 335, 402). e. pinToKeyboard(in:) of the core uses the same guide: say whether the editing bar has
  the same fault, by reading; the run settles it later."
- Acceptance: 100: a, b and e run on iPhone 17 iOS 26.5 and the class on iOS 17.5; 60: the code written and compiled.
- Status: run 2026-12-24 (`CYLSearchBottomBarTests`: iPhone 17 iOS 26.5, 41 tests, 0 failures; iPhone 15 iOS 17.5,
  41 tests, 1 skipped, 0 failures). a, b, c, d done; the numbers are in docs/bottom-search-bar.md. Open: e, the editing bar
  of `pinToKeyboard(in:)` is off its place while the guide is turned (not changed: the owner decides).
