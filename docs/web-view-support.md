# Web view support: URL field, page load coordinator (Android)

What CYLWebViewController needs from this library so that its core can depend on CYLSearch only: a URL field, scheme
completion, a loading state with a stop button, and one object that drives the field, the progress HUD, the error page and
pull to refresh together while a page loads. Android core only in this task; the other platforms are `TODO` rows below.

## TODO (2026-12-13, round 4): the URL field and the address page's launch view on HarmonyOS, the mini program, Flutter and React Native

- Branch: `feat/webview-support` (worktree `C:/w/cylsearch-webview`), pull request 60 (draft, base `feat/url-back-forward-buttons`). Before the
  work: fetched over HTTP/1.1; the branch equals its remote (`5c071776`), the base (`cb16d029`) is already merged, the tree is clean.
- Context: the URL field API (`applyURLFieldInput()`, `selectsAllOnFocus`, `isLoading` with the stop button and
  `searchBarViewStopButtonClicked`, `isURLField`) and the built-in launch view of the address page
  (`showsHistoryAndSuggestionsLaunchView`, `launchTagView`, `suggestionsSectionTitle`, `showsLaunchViewUntilTextChanges`) exist on the
  Android core only (the two entries below). CYLWebViewController's examples work around the gaps on the other platforms; the rule is that
  a missing capability goes into this library's core. `CYLSearchURLCompletion` and `CYLSearchPageLoadState` are already on every platform.
- Prompt of the owner (verbatim, 2026-12-13, the fourth time): "continue fix TODO". (The prompt is English; no translation needed.)
- Requirements (from the session that coordinates the web view work, 2026-12-13), core first, the same public names as Android wherever
  the platform's naming rules allow:
  1. HarmonyOS core (`harmonyos/cylsearch`): `applyURLFieldInput()` (`keyboardType = InputType.URL`, `returnKeyType = EnterKeyType.Go`
     and what else the platform offers), `selectsAllOnFocus`, `isLoading` with the stop button and its callback, the history and
     suggestions launch view of the second-level page with the same property names, `showsLaunchViewUntilTextChanges` (read whether the
     launch view is replaced correctly while the field holds text), the completed address in the history of a URL field; and a
     first-level bar with `pushesOnTap` that is not inside `CYLSearchNavigationTitleBar` resets its back button by itself when the
     second-level page closes (today the host must call `hideBackButton(false)`).
  2. Mini program (`cyl-search-bar`, `cyl-search`): a Go key through a URL field property, URL completion, select all on focus
     (`selection-start` / `selection-end`), the loading state with stop, the history and suggestions sections of the launch view. Node tests.
  3. Flutter and React Native packages: the Android core's URL field and launch view API through the wrappers, with the packages' tests;
     the iOS sides stay `TODO` for the Mac session and must keep compiling.
  4. Find why `node android/merged/scripts/ios-alignment.mjs --check` fails on this branch; record or report.
  5. Verify: the HarmonyOS build (hvigor) and, if quick, one run of this library's HarmonyOS example on the emulator; the Android unit
     tests still pass; the React Native and Flutter package tests pass; the pull request's CI after the push.
  6. Order when the work is too large for one pass: HarmonyOS and the mini program first (they unblock CYLWebViewController), then Flutter
     and React Native; say exactly what is left.
- Acceptance:
  - Full marks (100): HarmonyOS URL field, select all, loading state with stop, with host tests (15); HarmonyOS two-section launch view,
    the launch view over a text, the completed address in the history, with host tests (20); the first-level bar resets its back button,
    with a host test (5); the HarmonyOS library and example built with hvigor (10) and the URL field seen on the HarmonyOS emulator (5);
    the mini program bar and page with node tests (15); Flutter (8) and React Native (8) with their package tests; the alignment check
    explained (4); the Android unit tests still green (3); documents, parity rows, CHANGELOG, the pull request body (4); commits pushed
    and the CI results reported (3).
  - Pass (60): the HarmonyOS core and the mini program have the API with green host and node tests, the HarmonyOS build passes, the work
    is pushed, and the documents say exactly what is missing.
- Status (2026-12-13): HarmonyOS and the mini program are done and pushed first (requirement 6). Ran: `node harmonyos/scripts/host-logic-test.mjs`
  175 of 175 (three new suites with the Android case names); hvigor `assembleHap` of `entry@emulator` (`emulatorTest`): BUILD SUCCESSFUL in
  21 s 922 ms; `bash scripts/ci-platforms.sh harmonyos` and `miniprogram` pass; the mini program's node tests 253 of 253 with Node 22.23.5 (19 new: 18 in
  `test/url_field_launch_view.test.js`, and one in `test/components.test.js` that runs the `cyl-search` component with the two sections on); the HarmonyOS and mini program alignment tables regenerated (508 rows, 100). Not run: any device
  (the HarmonyOS example has no page with a URL field yet), WeChat DevTools. Deviations: on HarmonyOS the default look of
  `suggestionsTagView` is unchanged and `selectsAllOnFocus` works in the single mode only; the bar's reset uses its visible area, so a
  second-level page drawn as an overlay of the same page does not trigger it; the mini program has no `launchTagView` and no URL keyboard
  (WeChat).
- Status (2026-12-13, second part): Flutter and React Native expose the same API on the Android host (two helper agents wrote them; reviewed
  here). Ran: `flutter test` 104 of 104 (3 new); `bash scripts/ci-platforms.sh react-native` passes, jest 92 of 92 (14 new, lint 0 errors);
  the six alignment generators (Flutter reverse 91, React Native reverse 95: the new names have no iOS counterpart yet);
  `:cylsearch:testDebugUnitTest` BUILD SUCCESSFUL, 225 tests, 0 failures (up to date: the Android core did not change). The stop
  button of a search page is not exposed in the wrappers: the core's page does not forward `searchBarViewStopButtonClicked`.
- The alignment check (requirement 4): `node android/merged/scripts/ios-alignment.mjs --check` fails because of section B only. The
  checkout `android/merged/.cyl-deps/CollectionViewClassifyMenu` is sparse (`android` only), so the script finds none of that library's
  iOS sources and turns 746 matched rows of section B into `TODO` (score 96 to 35). Section A, this library's rows, is byte-equal after
  a run: the names of this branch are already there as `TODO` rows, which is the script's only "not yet on iOS" mechanism (`MANUAL` maps
  names that do exist). No CI job runs this script. The regenerated file was not kept. To make the check pass: add the iOS folders to
  that sparse checkout, as the note above the table says.
- Status (2026-12-13, third part): the two Kotlin bridges compile. React Native: `./gradlew :cyl-search-view-controller-react-native:compileDebugKotlin`
  in `example/android`, BUILD SUCCESSFUL in 48 s. Flutter: `flutter build apk --debug` of the example, built in 73.5 s. Neither app was
  started. Score by the rubric above (self-scored): 15 + 20 + 5 + 10 + 0 (no device) + 15 + 8 + 8 + 4 + 3 + 4 + 3 = 95 of 100.
- CI (2026-12-13): Platforms, 6 of 6 jobs green on `e0a11948` and on `4d1cc210` (Android build and unit tests, HarmonyOS logic and text
  checks, mini program tests, Flutter analyze and tests, React Native lint and tests, Platform changes); API alignment and Screenshot
  labels green; iOS green on `e0a11948`, still running on the later commits when the wait ended. SonarCloud fails on one condition,
  the Security Rating of new code (B): four open S5332 findings, all in `harmonyos/scripts/host-logic-test.mjs` lines 1076 to 1084, the
  `http://` and `ftp://` test vectors of commit `e7705292` (2026-12-12); this round added none and did not touch them (owner's rule).
- The HarmonyOS emulator (`127.0.0.1:5555`) was up, but the CYLWebViewController example of another session was in the foreground, so
  this library's example was not started: nothing of this round was seen on a device, the back button reset of `FirstLevel` and
  `Discover` included.
- Two defects reported by the CYLWebViewController React Native example at `5c071776` (coordinator, 2026-12-13), fixed after the ports:
  1. Android core: one hardware Enter submitted twice when `returnKeyType` was `IME_ACTION_UNSPECIFIED`. Key down and key up both reach
     the editor action listener with the action `IME_NULL` (0, the same value), so the key up matched `returnKeyType`. Now
     `cylSearchEditorAction` decides: with a key event only Enter key down submits, Enter key up is consumed. New
     `CYLSearchBarHardwareEnterTest` (5 cases); `:cylsearch:testDebugUnitTest`: 230 tests, 0 failures. Not repeated with `adb`.
  2. React Native package: a layout request made inside `CylsearchView` (or `CylsearchBarView`) during the manual measure and layout pass
     stopped at an ancestor that was still marked as requested, so no new pass was posted and the view kept its request (a list at
     0,0-0,0 until a host layout). `cylMeasureAndLayout()` (`CylsearchSupport.kt`) now repeats the pass, at most 4 times, while a
     visible view inside still waits, after `forceLayout()` on the views above it. Compiled (`compileDebugKotlin`); the package has no
     Android unit test setup, so there is no test, and it was not run on a device.
- TODO: see the URL field, the stop button and the two sections on the HarmonyOS emulator (the example needs a page for them) and in
  WeChat DevTools; the glass default of `suggestionsTagView` on HarmonyOS and the mini program; `selectsAllOnFocus` in the multiple mode
  on HarmonyOS; the stop button of a search page in the wrappers; the React Native layout fix on a device, with a test; example rows for Flutter and React Native; every iOS row (Mac session).

## DONE (2026-12-13): the four defects of the built-in launch view the web view's address page met (Android core)

- Branch: `feat/webview-support` (worktree `C:/w/cylsearch-webview`), pull request 60 (draft, base `feat/url-back-forward-buttons`). Before the
  work: fast-forwarded to `377f9462` (another session's fix of the React Native mock type) and merged the base again (`cb16d029`, merge
  `d7bd25b9`).
- Context: CYLWebViewController's Android example built its second-level address page with `CYLSearchView` and recorded four defects of
  this library (its `docs/Examples.md`, the bullet "TODO: CYLSearchViewController, Android, seen while building the second-level page";
  the use is in its `Example-Android/.../CYLExamplePages.kt`, class `CYLExampleAddressPage`, which builds a `launchView` of its own and
  opens with an empty field because of them).
- Prompt of the owner (verbatim, 2026-12-13): "continue fix TODO", with the list: "The library changes are Android only; HarmonyOS has no
  thin top bar, so its progress is a centred box. / The title-gap fix and the default Liquid Glass are not yet on HarmonyOS, Flutter, React
  Native or the Mini Program." (The prompt is English; no translation needed.)
- Requirements (from the session that coordinates the web view work, 2026-12-13), Android core `:cylsearch`, additive API:
  1. The built-in launch view lists the history or else the suggestions, never both: give it the two sections (recent with its clear
     button, popular) as one CollectionViewClassifyMenu tag list, so an app needs no `launchView` of its own.
  2. The page cannot open with the current text in the field, selected (`selectsAllOnFocus`), while the launch view shows: allow it; the
     launch view stays until the person edits the text.
  3. For a URL field (`applyURLFieldInput`) the history records the completed address (`CYLSearchURLCompletion`), not the text as typed.
  4. The tags listed while typing (`suggestionsTagView`) and the launch view's tags use CollectionViewClassifyMenu's default style with
     its default Liquid Glass, unless the app set a style.
  5. `harmonyos/oh-package.json5`: the CollectionViewClassifyMenu pin moves to `da21687617f3f5cd7b0156d9941638c9a8abe52f` (its pull request
     78); `ci-platforms.sh harmonyos`.
  6. The job "React Native lint and tests" of the pull request failed after the merge of the base (`rnMocks.ts`, the bob build): see
     whether the base fixed it, merge it, else find the cause.
  7. Defaults stay where an existing app would notice; each default is named with its reason. Unit tests in the module's style, the
     Android unit tests and the repository's checks, each defect shown in this repository's Android example on the emulator with
     screenshots.
- Acceptance:
  - Full marks (100): the two-section launch view with tests (20); the launch view over a field that has text, selected, with tests (15);
    the completed address in the history with tests (10); the default Liquid Glass style of both tag lists, an app's style kept, with tests
    (15); `:cylsearch:testDebugUnitTest` and the local CI green (10); the HarmonyOS pin moved and `ci-platforms.sh harmonyos` green (5); the
    React Native job explained and green locally (5); each of the four seen on the emulator in this repository's example, screenshots looked
    at (10); documents, parity rows, CHANGELOG, the pull request body (5); commits pushed (5).
  - Pass (60): the four changes exist in the Android core with green unit tests, pushed, and the documents say what is missing.
- Status (2026-12-13): done on Android, score 96 of 100 by the rubric above (self-scored): 20 + 15 + 10 + 15 + 10 + 3 (the pin moved and the
  host checks pass, but they do not build `da216876`: no hvigor build) + 4 (the React Native job passes locally and on GitHub; its cause is
  inferred from the fixes, the failed log was not read) + 9 (seen on the emulator in light and dark; the flat look not) + 5 + 5. What
  changed, every default with its reason, the usage, what ran and the open items: "The address page: what the built-in launch view got"
  below. The advisor's review found one defect that was fixed before the push (the `noResultsText` placeholder showed together with a
  launch view that holds a text; a ninth test covers it).

## DONE (2026-12-12, a pass with missing points; TODO 2026-12-12): close the CYLSearch gaps the web view needs (Android core)

- Branch: `feat/webview-support` (worktree `C:/w/cylsearch-webview`), based on `feat/url-back-forward-buttons` (pull request 59,
  commit `5804fbfa`: the back and forward buttons of the URL style), which is the base of this branch's pull request.
- Context: the owner's rules of 2026-12-12 in CYLWebViewController (`docs/instructions/lifecycle.md` there, tag `lifecycle`):
  the visuals of a page load come from CYLTableViewPlaceHolder, CYLSearch coordinates them, and the web view's core depends on
  CYLSearch only. Order of updates: cylplaceholder first (done: CYLTableViewPlaceHolder draft pull request 82, commit
  `1b728942a143e0671ae7b54c73c11efd0fce9b40` on its branch `feat/webview-support`: `CYLPlaceholderHUDProgressStyle.TopBar`,
  `CYLPlaceholderHUD.progressStyle` / `topBarHeight`, `CYLPlaceholderScenario.PageLoadFailed`,
  `CYLPlaceholderScenarioCatalog.componentsForPageLoadFailed(context, detail)`, `CYLRefreshTriggerMode.OnEdge` for any content
  view), then CYLSearch (this task), then the web view pins CYLSearch. The gaps are listed in CYLWebViewController's
  `docs/Lifecycle.md`, "Gaps to close in the libraries", under CYLSearch.
- Prompt of the owner (verbatim, 2026-12-12, from CYLWebViewController `docs/instructions/lifecycle.md`): "webview 里面的网页加载生命周期， 视觉展示， 包括进度应使用 cylplaceholder 库， 如有必要修改，  cylplaceholder 库里的样式以满足该项目需求。
  最优解为使用CYLSearch库，协调webview搜索（CYLSearchBarView），以及加载进度提示（使用 cylplaceholder 库HUD）， 以及webview加载异常（使用 cylplaceholder 库异常页面展示），以及webiew支持下拉刷新（使用 cylplaceholder 库CYLRefresh），
  webview 里面的网页加载生命周期 ， html JS 生命周期， 应通过CYLDealloc库进行管理， 如有必要更新 CYLDealloc 来支持 对 html JS 生命周期的管理。
  所以为了更新cylplaceholder 以支持webview的视觉展示， 应先后更新， cylplaceholder  与CYLSearch。 而本项目core代码库直接依赖的应该是 CYLSearch， 而CYLSearch core内部依赖了 cylplaceholder  。"
- Prompt (English): "What the web view shows during the load lifecycle of a page, progress included, uses the cylplaceholder
  library (CYLTableViewPlaceHolder); change its styles if this project needs it. The best solution uses the CYLSearch library to
  coordinate the search of the web view (CYLSearchBarView), the loading progress (the HUD of cylplaceholder), a failed load
  (the error page of cylplaceholder) and pull to refresh (CYLRefresh of cylplaceholder). The load lifecycle of the page and
  the lifecycle of its HTML and JavaScript are managed through the CYLDealloc library (CYLDeallocBlockExecutor); update
  CYLDealloc if that is needed to manage the HTML and JavaScript lifecycle. So, to make cylplaceholder support the visuals of
  the web view, update cylplaceholder first and CYLSearch second. The core of this project depends directly on CYLSearch;
  CYLSearch's core depends on cylplaceholder."
- Requirements (from the session that coordinates the web view work, 2026-12-12):
  1. Pin CYLTableViewPlaceHolder to `1b728942` on Android (`android/merged/gradle.properties`, `cyl.placeholder.commit`).
  2. Android core `:cylsearch`, additive only (no rename, no behaviour change for existing users):
     - a URL field preset for `CYLSearchBarView`: URL keyboard, no capitalisation, no correction, return key Go, select all on
       focus, Cancel while editing;
     - scheme completion as a small public pure function, documented and unit-tested;
     - a loading state on the field: a public property that shows a stop affordance in place of the search button while true and
       reports a stop tap through the delegate.
  3. A public class in the core that the web view container drives with page started / progress / finished / failed / left and that
     drives together the field (text, loading state, `canGoBack` / `canGoForward`), the progress HUD (top bar style), the
     `PageLoadFailed` error page with Retry, and pull to refresh (`OnEdge`) on the scroll view registered through the existing
     `CYLSearchView.setRefreshHandler`. It must not know `android.webkit`. Unit tests for its state machine.
  4. HarmonyOS library: re-export from `harmonyos/cylsearch/Index.ets` what the web view core needs from the library's own
     dependencies (the placeholder HUD, the lifecycle registry of CYLDeallocBlockExecutor); only public symbols that exist.
  5. Not in this task: ports to iOS, HarmonyOS, Flutter, React Native and the mini program (rows `TODO` below); emulator
     screenshots.
- Acceptance:
  - Full marks (100): pin moved and built (10); URL field preset, select all on focus, loading state with stop, with tests (20);
    scheme completion with its documented rule and tests (10); the coordinator with state machine tests and view tests (30);
    `:cylsearch:testDebugUnitTest` green (10); HarmonyOS re-exports built with hvigor (5); documents, parity rows and CHANGELOG (5);
    commits pushed with a draft pull request (5); emulator screenshot of the field, top bar and error page with labels (5).
  - Pass (60): pin, the URL field, scheme completion and the coordinator exist with green unit tests, and the documents say what is
    missing.
- Status (2026-12-12): implemented on Android, unit tests green. Draft pull request 60 (base `feat/url-back-forward-buttons`) was opened with
  the task record (`2da872a0`); the commits after it (`f809039b`, `ad043829`, the merge `99ea409e` and this one) are NOT pushed: when they were
  ready, three pull requests were open (59, 60, 61), and the rule "more than two open: ask first" applies. Local CI
  (`bash scripts/local-ci.sh --quick` on `99ea409e`): 23 passed, 0 failed, 0 not run; the macOS jobs were not run.
  Score 87 of 100: pin moved and built 10; URL field, select all on focus, loading state 20; scheme completion 10; coordinator 30;
  `:cylsearch:testDebugUnitTest` green 10 (216 tests, 0 failures, JDK 17, Gradle 9.4.1, Windows; 46 of them new); documents, parity rows
  and CHANGELOG 5; draft pull request opened, code not pushed 2 of 5.
  - DONE (checked 2026-12-25): pull request 60 is merged (2026-12-13).
  - DONE (checked 2026-12-25): the re-exports were built and run on 2026-12-13 through CYLWebViewController's HarmonyOS
    package (docs/instructions/dependencies.md, "Sub-repositories"), and this repository's example ran on the emulator at
    commit `a9bcf637` with the same pins (docs/bottom-search-bar.md).
  - TODO (5 points): no emulator run and no screenshot of the field, the top bar and the error page (the rules ask for a labelled
    screenshot of a visible change; not taken in this task).

## What was added (Android core, `com.cyl.search`)

All additive: no existing name, default or behaviour changed.

| API | What it does |
|:---|:---|
| `CYLSearchBarView.applyURLFieldInput()` | The URL field preset: URL keyboard, no capitalization, no correction, return key Go, select all on focus, Cancel while editing. Input behaviour only; it keeps the look, so call `applyPreset(CYLSearchBarPreset.NavigationField)` first. |
| `CYLSearchBarView.selectsAllOnFocus` | The whole text is selected when the field gets the focus. False by default. |
| `CYLSearchBarView.isLoading` | While true the default search button is a stop button (the clear icon, or the localized "Stop" in the text style). False by default. |
| `CYLSearchBarViewDelegate.searchBarViewStopButtonClicked` | The stop button was tapped. `searchButtonHandler` and the search are not called while loading. |
| `CYLSearchURLCompletion.completedURL(text)`, `hasScheme(text)` | Scheme completion, a pure function (rule below). |
| `CYLSearchPageLoadCoordinator(container, scrollView, searchBarView)` | Drives the field, the progress HUD, the error page and pull to refresh together: `pageStarted(url)`, `progressChanged(0..1)`, `pageFinished(url)`, `pageFailed(url, description)`, `pageLeft()`, `addressChanged(url)`, `historyChanged(canGoBack, canGoForward)`, `retry()`, `beginRefreshing()`; `retryHandler`, `refreshHandler`, `progressHUD`, `failureView`, `state`, `searchBarView`. |
| `CYLSearchPageLoadState`, `CYLSearchPageLoadPhase` | The state machine without views (`phase`, `url`, `progress`, `failureDescription`, `isRefreshing`, `isLoading`, `showsProgress`, `showsFailure`); read only, the coordinator changes it. |
| `CYLSearchView.setRefreshHandler(handler, scrollView, triggerMode)` | The existing refresh API with `CYLRefreshTriggerMode`; `OnEdge` lets only a drag that started at the top become a pull. The two-parameter form is unchanged (`Anywhere`). |

Why a function and not a new `CYLSearchBarPreset` value: the presets are looks (each starts from `resetFieldLook()` and none touches the
keyboard), an address field needs a look and the URL input together, and a new enum value would reach every `when` over the presets
and the Flutter and React Native bridges, which map preset names.

Why the stop button is the default search button: every field keeps one built-in search button and never a second one
(`docs/instructions/core.md`, rule 5), so the loading state changes that button's look and action. Its icon is the core's existing
`cyl_search_ic_clear`; no new image was added (tag `resources`). The text "Stop" (en, ja, zh-Hans, zh-Hant) is in
`res/values*/cyl_search_page_load_strings.xml`, written by hand: the generated `cyl_search_strings.xml` comes from the iOS bundle, which
has no such key until iOS gets the loading state (TODO below).

### Scheme completion: the rule

`CYLSearchURLCompletion.completedURL(text)`, in order:

1. The text is trimmed. An empty text stays empty.
2. A text with a scheme is returned as it is: `name://…`, or `name:…` when what follows the colon is not a port number (`about:blank`,
   `mailto:a@b.c`, `data:…`). `localhost:8080` and `example.com:8080/x` are a host with a port, not a scheme.
3. A text that starts with `//` gets the scheme of rule 4 and a colon.
4. Any other text gets `http://` when its host is `localhost`, ends with `.localhost`, or is an IP literal (IPv4 such as `127.0.0.1`,
   `10.0.2.2`, `192.168.1.20`; IPv6 in brackets such as `[::1]`), with or without a port. Every other text gets `https://`.

It does no search: a text with spaces is completed like any other. Tests: `CYLSearchURLCompletionTest`.

### The coordinator's behaviour

- `pageStarted`: the error page goes away, the field shows the address and the stop button, the top bar starts. A start that follows a
  failure of the same address reported before it keeps the error page (an HTTP error arrives before the page starts).
- `progressChanged`: moves the top bar; below 1 before `pageStarted` it starts the loading state too (a slow response). Ignored while the
  error page shows. No bar during a pull to refresh, which has its own indicator.
- `pageFinished`: the bar fills and fades, the refresh indicator ends, the search button comes back. After a failure the error page stays.
- `pageFailed`: CYLTableViewPlaceHolder's `componentsForPageLoadFailed` with the description and the address, on the theme's background,
  over the container; Retry calls `retry()`, which removes the error page, starts the loading state and calls `retryHandler`.
- `pageLeft`: everything goes away; the field keeps its text.
- The field's text follows the address unless the person is editing (`isActive`); the coordinator writes an address once, so a text the
  owner puts into the field (a submitted address whose page has not started yet) stays. The coordinator sets no delegate.
- It imports nothing of `android.webkit`. The container must be a layout whose children overlap (a `FrameLayout`); the scroll view needs a
  parent before `refreshHandler` is set.
- Not done here: the lifecycle of the page through CYLDeallocBlockExecutor (rule 5 of the web view's lifecycle rules) stays in the web
  view's `CYLWebViewPageLifecycle`; the coordinator only reports `pageLeft`.

### How CYLWebViewController's `CYLWebViewContainer.kt` would use it

Read at its branch state of 2026-12-12 (not changed by this task). Today it builds the HUD, the error view, the refresh guard and the
address logic by hand; with this API:

- `createAddressBar()`: `applyPreset(NavigationField)`, then `applyURLFieldInput()` (replaces the six lines and
  `textField.setSelectAllOnFocus(true)`); optionally `showsBackForwardButtons = true`.
- `addressForInput(text)`: `CYLSearchURLCompletion.completedURL(text)` (replaces the two regular expressions; `10.0.2.2` and every other
  IP literal get `http://`).
- `createView()`: `coordinator = CYLSearchPageLoadCoordinator(pageContainer, webView, addressBar)`, `coordinator.retryHandler = { onRetryLoad() }`,
  `coordinator.refreshHandler = { onPullToRefresh() }`. This replaces `progressHUD`, `errorView`, `failedBeforeStart`, `dragStartedAtTop`,
  the `FrameLayout` subclass that records `ACTION_DOWN`, the `ScrollBoundaryDecider` and the direct `CYLSearchView.setRefreshHandler` call.
- `onPageStarted(url)`: `coordinator.pageStarted(url)` after the page lifecycle calls. `onLoadProgressChanged(progress)`:
  `coordinator.progressChanged(progress / 100f)`. `onPageFinished(url)`: `coordinator.pageFinished(url)`. `onPageLoadFailed(url, description)`:
  `coordinator.pageFailed(url, description)`. `onAddressChanged(url)` (from `doUpdateVisitedHistory`): `coordinator.addressChanged(url)` and
  `coordinator.historyChanged(webView.canGoBack(), webView.canGoForward())`. `destroy()`: `coordinator.pageLeft()`.
- The container stays the field's delegate: Go loads `completedURL`, Cancel and the end of editing put `coordinator.state.url` back, and
  the new `searchBarViewStopButtonClicked` calls `webView.stopLoading()`; `searchBarViewBackButtonClicked` / `…ForwardButtonClicked` call
  `goBack()` / `goForward()`.
- Visible differences from today: a thin bar at the top instead of the box in the centre, the error page names the error and the
  address, and Retry removes the error page at once.

## The address page: what the built-in launch view got (Android core, 2026-12-13)

The four defects CYLWebViewController recorded while building its second-level address page (the TODO entry at the top). All four
are in `CYLSearchView` and `CYLSearchBarView`; no new public class.

| API | What it does | Default, and why |
|:---|:---|:---|
| `CYLSearchView.showsHistoryAndSuggestionsLaunchView` | The built-in launch view as ONE tag list with two sections: the history (`suggestionCache`, newest first) under the title of `suggestionCacheTitleLabel` with the list's own clear button (it calls `clearSuggestionCache()`), then every one of `suggestions` under `suggestionsSectionTitle`. An empty section is left out; with both empty no launch view shows. A tapped tag is a selected suggestion (`searchViewDidSelectSuggestion` with the index counted through the sections, then `submitsOnSuggestionSelection`). | False. `showsSuggestionsLaunchView` (the history or else the suggestions, the iOS behaviour) stays what it was; an app that has it on sees no change. True replaces a `launchView` of the app and `showsSuggestionsLaunchView`; setting either turns it off. |
| `CYLSearchView.launchTagView` | That tag list (`CYLTagListView`), created on first read, for styling. | CollectionViewClassifyMenu's default style, Liquid Glass tags and boards, no background of its own. New view: nothing to keep. |
| `CYLSearchView.suggestionsSectionTitle` | The title of the suggestions section. | Null: the localized "Popular searches" (en, ja, zh-Hans, zh-Hant, hand-written in `res/values*/cyl_search_launch_sections_strings.xml` until the iOS bundle has `search.popular`). The history section's title is the existing `suggestionCacheTitleLabel.text` ("Recent searches"). |
| `CYLSearchView.showsLaunchViewUntilTextChanges` | A launch view (the built-in ones or the app's `launchView`) also shows while the field has text, until the person changes the text: typing, deleting, the clear button, a tapped suggestion. Results, suggestions and the `noResultsText` placeholder stay away until then. Set the text before `showSearch` (`setQuery(text, false)`); a text set from code is not a change; each opening starts again. With the bar's `selectsAllOnFocus` the text is selected when the search opens. | False: a launch view shows only while the query is empty, as before. An app that opens its search with a query (or restores one) expects its results. |
| `CYLSearchBarView.isURLField` | The field holds an address. A `CYLSearchView` then records a submitted text in its history as `CYLSearchURLCompletion.completedURL(text)`. The delegate's `searchViewDidSubmitText` still gets the text as typed. | False; `applyURLFieldInput()` turns it on. That preset is new in this pull request, so no released app changes; set `isURLField = false` after the preset to record the text as typed. |
| `suggestionsTagView` (existing), its starting style | CollectionViewClassifyMenu's default style with Liquid Glass tags and section boards (`backgroundStyle`, `sectionBackgroundStyle`), and a clear list background. Set once when the view is created; a style the app sets later (`suggestionsTagView.style = …`) is never replaced. | CHANGED DEFAULT, the only one of this task: before, the list kept the tag list's flat default on its grouped background. An existing app with tag suggestions sees glass tags on a glass board on Android 12 and later (flat below, where the device draws no glass). Reason: the owner's rule "Liquid Glass first" and the request (the tags look like the lists around them). To get the old look back: `suggestionsTagView.style = CYLMenuStyle.defaultStyle()`. |

Why the list background is clear: with the tag list's default grouped background the short list of matching tags drew a grey band on
the page (seen on the emulator, first run), and the launch list and the typing list had different page colours. The search page draws
the background (`pageBackgroundColor`), as `CYLSearchTagListStyle.applyDefaults` already does for the example's lists.

### Usage: a second-level address page

```kotlin
val searchView = CYLSearchView(activity).apply {
    delegate = this@AddressPage
    searchBarView.applyURLFieldInput()                 // URL keyboard, Go, select all on focus; history = completed addresses
    suggestionCacheName = "Addresses"                  // the history (a database, kept between launches)
    suggestions = popularAddresses                     // the Popular section, and the matches while typing
    submitsOnSuggestionSelection = true                // a tapped tag loads
    showsHistoryAndSuggestionsLaunchView = true        // Recent (with the clear button) and Popular, one tag list
    showsLaunchViewUntilTextChanges = true             // the two sections stay under the current address
    suggestionCacheTitleLabel.text = "Recent"          // optional: the section titles
    suggestionsSectionTitle = "Popular"
}

fun show(currentAddress: String) {
    searchView.setQuery(currentAddress, false)         // in the field, selected when the page opens
    searchView.showSearch(activity)
}

override fun searchViewDidSubmitText(searchView: CYLSearchView, text: String): Boolean {
    load(CYLSearchURLCompletion.completedURL(text))    // the text as typed; the history already holds the completed address
    return false                                       // lets the page close
}
```

No `launchView`, no `CYLMenuDataSource`, no `addHistoryDidChangeListener`, no `clearsQueryOnClose` and no tag style in the app. This
repository's example: `android/merged/app/.../CYLSearchAddressPageFragment.kt` (Examples tab, row "Address page";
`adb shell am start -n com.cyl.search.example/.MainActivity --ei CYLDemoTab 1 --es CYLDemoPage address`).

### What ran (2026-12-13, Windows host, JDK 17, Gradle 9.4.1)

- `:cylsearch:testDebugUnitTest`: 225 tests, 0 failures (216 before; 9 new in `CYLSearchLaunchSectionsTest`). `:app:testDebugUnitTest`:
  19 tests, 0 failures. `:app:assembleDebug`: built.
- Emulator `emulator-5558`, this repository's example, light mode, Liquid Glass look. Seen, in this order: the first-level field with the
  address; a tap opens the page with the address in the field, selected, over "Popular searches" (four tags on a glass board, no history
  yet); typing `localhost:8765/tall.html` replaces the selection and lists the one matching tag, glass, no grey band; Go closes the page
  and the first-level field shows `http://localhost:8765/tall.html`; a second tap opens the page with that address selected over "Recent
  searches" (one tag, `http://localhost:8765/tall.html`, the completed address, with the trash button) and "Popular searches"; the trash
  button empties the history and leaves "Popular searches". Second run, after the review: 14 long addresses submitted; the page opens
  with 14 tags under "Recent searches" (the long ones end in an ellipsis), the list scrolls, and "Popular searches" with its four tags
  is reached below them; in dark mode (the emulator's night mode turned on for two screenshots and turned off again) the titles, the
  trash button and the tags are light on dark glass boards, both in the launch list and in the list of matches while typing. The ten
  raw screenshots are on the Windows host only (the session's scratch folder, `search3-0` to `search3-9`).
- `bash scripts/ci-platforms.sh harmonyos` after the pin moved: 128 host tests pass, 0 accessibility problems, 711 of 711 parity
  rows, example tag list, fold and pin checks ok. These checks do not fetch or build CollectionViewClassifyMenu, so they say nothing
  about `da216876` itself (it is 6 commits after `d2fd13be` on the same line, by GitHub's compare). `bash scripts/ci-platforms.sh react-native` on the merged tree (system Node 22):
  lint 0 errors (2 warnings), typecheck, 53 tests in 6 suites, the package build: all pass.
- The React Native job of the pull request: it failed on `cd867e1d`. The cause is inferred from the two fixes, the failed log was not
  read: the shared test mocks (`src/testSupport/rnMocks.ts`, from the base branch) were compiled by the package's type build. The fixes: `377f9462` on
  this branch (the mock factory's result is typed) and `cb16d029` on the base (`tsconfig.build.json` keeps the mocks out of the type
  build), merged here as `d7bd25b9`. All 16 checks were green on `377f9462` before this task's first push.

### Web address settings on iOS in the wrappers

- ![Flutter on iOS: web address settings](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/web-address-flutter-ios-pr107-20261225.png) Flutter 3.47.9, Debug build. iOS Simulator: iPhone 17, iOS 26.5; Xcode 27.2, host macOS 27.4; commit 8b23942, 2026-12-25 NZDT; a temporary page, not in the repository.
- ![React Native on iOS: web address settings](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/web-address-rn-ios-pr107-20261225.png) React Native 0.88.0, Release build. iOS Simulator: iPhone 17, iOS 26.5; Xcode 27.2, host macOS 27.4; commit 8b23942, 2026-12-25 NZDT; a temporary page, not in the repository.
- ![Flutter on iOS: the address page](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/address-page-flutter-ios-pr107-20261225-b.png) Flutter 3.47.9, Debug build. iOS Simulator: iPhone 17, iOS 26.5; Xcode 27.2, host macOS 27.4; commit bce3e9f for the failed load and Retry, 61d6d99 for the other pictures, 2026-12-25 NZDT; the address page of the example.
- ![React Native on iOS: the address page](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/address-page-rn-ios-pr107-20261225.png) React Native 0.88.0, Release build. iOS Simulator: iPhone 17, iOS 26.5; Xcode 27.2, host macOS 27.4; commit 61d6d99 (built from the same changes before the commit), 2026-12-25 NZDT; the address page of the example.

Seen on those pages: the address selected on focus, both lists under it until the text changes, the progress bar, stop,
the failed load with Retry and pull to refresh. Retry was tapped in both examples (Flutter at bce3e9f, React Native at
e7b3cff): the error page goes at once, the progress bar starts and the sample address fails again. The two pictures above are from the earlier temporary pages; the
React Native one shows a focused bar without a clear button, which did not come back on 61d6d99 (cause not found).

## TODO

- TODO: the screenshots are not stitched, labelled or published to the image repository (tag `docs`); the flat look of the example's
  switch was not looked at on the emulator.
- TODO: `node android/merged/scripts/ios-alignment.mjs --check` reports `docs/ios-api-alignment.md` out of date: the five rows were
  inserted by hand from its output, because this worktree's sparse checkout of CollectionViewClassifyMenu has no iOS sources.
- TODO: after a state restore (`setQuery`, then `showSearch`) the launch view shows over the restored text again, also when the person
  had typed it: "changed since it opened" is not saved.
- The Android job of the pull request failed on `c1170847` and `f579b246` with Robolectric's `MavenArtifactFetcher` `IOException`
  (the runner could not download the android-all jar; every Robolectric test of the run failed the same way): not a code failure.
- DONE (checked 2026-12-25): the HarmonyOS example was built and ran on the emulator at commit `a9bcf637` (2026-12-24),
  whose `harmonyos/oh-package.json5` names `da216876` (docs/bottom-search-bar.md, the HarmonyOS picture).
- TODO: the Liquid Glass default of the suggestion tags is not on iOS (row below). iOS has `showsHistoryAndSuggestionsLaunchView`,
  `launchTagView`, `suggestionsSectionTitle`, `showsLaunchViewUntilTextChanges`, `isURLField` and the strings "Stop" and "Popular
  searches" in all four languages. The Flutter and React Native bridges set no style on `suggestionsTagView`, so their Android hosts are
  expected to show the new default look (not built, not run). The Android hosts pass the new properties through (except
  `launchTagView`), the iOS hosts do not yet.
- TODO: a suggestion that is both in the history and in `suggestions` shows in both sections (the Popular section is the whole list).
- The repository rule says to stop the emulator after a run; the task said the emulator is shared: only the app was force-stopped.

## Other platforms

Ported on 2026-12-12 (written on Linux): the pure logic, `CYLSearchURLCompletion` and the state machine `CYLSearchPageLoadState`, with the 25 cases of the Android tests (19 state, 6 URL) on every platform. The rest stays `TODO` by default (rule `cyl-api-parity`); the Android core → iOS table with these rows is
`docs/ios-api-alignment.md`, section A (regenerated 2026-12-12).

| Android API | iOS | HarmonyOS | Flutter | React Native | Mini program |
|:---|:---|:---|:---|:---|:---|
| `applyURLFieldInput()` | DONE (`CYLSearchBarView.swift`) | DONE 2026-12-13 (`InputType.URL`, `EnterKeyType.Go`; host test, hvigor build); seen on the emulator 2026-12-26 (API 21), see "HarmonyOS address page" | DONE 2026-12-13 on the Android host (Dart test; the Kotlin bridge compiles: `flutter build apk --debug` of the example); iOS host seen running 2026-12-25 (iPhone 17 simulator, iOS 26.5, 8b23942): the address selected on focus and Cancel; the URL keyboard and Go key were not looked at (asserted by Flutter's `RunnerTests`); the property `urlFieldInput`; on Android seen 2026-12-26 (API 37 emulator, bc8eb312) | DONE 2026-12-13 on the Android host (jest; the Kotlin bridge compiles: `compileDebugKotlin` in the example); iOS host seen running 2026-12-25 (iPhone 17 simulator, iOS 26.5, 8b23942): the address selected on focus and Cancel; the URL keyboard and Go key were not looked at (asserted by Flutter's `RunnerTests`); the prop `urlFieldInput`; on Android seen 2026-12-26 (API 37 emulator, bc8eb312) | DONE 2026-12-13 (property `urlFieldInput` and method `applyURLFieldInput()`; `confirm-type="go"`, WeChat has no URL keyboard; node test, DevTools not run) |
| `selectsAllOnFocus` | DONE (`CYLSearchBarView.swift`), seen 2026-12-25 on an iPhone simulator | DONE 2026-12-13 (`setTextSelection` 50 ms after the focus; single mode only); seen on the emulator 2026-12-26 (API 21), see "HarmonyOS address page" | DONE 2026-12-13 on the Android host (Dart test; the Kotlin bridge compiles: `flutter build apk --debug` of the example); iOS host seen running 2026-12-25 (iPhone 17 simulator, iOS 26.5, 8b23942); on Android seen 2026-12-26 (API 37 emulator, bc8eb312) | DONE 2026-12-13 on the Android host (jest; the Kotlin bridge compiles: `compileDebugKotlin` in the example); iOS host seen running 2026-12-25 (iPhone 17 simulator, iOS 26.5, 8b23942); on Android seen 2026-12-26 (API 37 emulator, bc8eb312) | DONE 2026-12-13 (`selection-start` / `selection-end`; node test, DevTools not run) |
| `isLoading`, `searchBarViewStopButtonClicked` | DONE (`CYLSearchBarView.swift`) | DONE 2026-12-13 (host test, hvigor build); seen on the emulator 2026-12-26 (API 21), see "HarmonyOS address page" | DONE 2026-12-13 on the Android host (Dart test; the Kotlin bridge compiles: `flutter build apk --debug` of the example); iOS host seen running 2026-12-25 (iPhone 17 simulator, iOS 26.5, 8b23942); `onStopButtonClicked`, on the bar only; on Android the button seen while loading 2026-12-26 (API 37 emulator, bc8eb312), tapping it UNVERIFIED | DONE 2026-12-13 on the Android host (jest; the Kotlin bridge compiles: `compileDebugKotlin` in the example); iOS host seen running 2026-12-25 (iPhone 17 simulator, iOS 26.5, 8b23942); `onStopButtonClicked`, on the bar only; on Android the button seen while loading 2026-12-26 (API 37 emulator, bc8eb312), tapping it UNVERIFIED | DONE 2026-12-13 (event `stopbuttonclicked`; node test) |
| `CYLSearchURLCompletion` | DONE 2026-12-12 (pull request 61, `CYLSearchURLCompletion.swift`; 25 XCTest cases run on Linux, Xcode not run) | DONE (`CYLSearchPageLoad.ets`, host test) | DONE (`cyl_search_web_support.dart`, Dart test) | DONE (`CYLSearchWebSupport.ts`, jest) | DONE (`core/CYLSearchURLCompletion.js`, node test) |
| `CYLSearchPageLoadState`, `CYLSearchPageLoadPhase` (the state machine, no views) | DONE 2026-12-12 (pull request 61, `CYLSearchPageLoadState.swift`) | DONE (host test) | DONE (Dart test) | DONE (jest) | DONE (node test) |
| `CYLSearchPageLoadCoordinator` (field, HUD, error page, refresh, history) | DONE (`CYLSearchPageLoadState.swift`, XCTest; example address page, seen 2026-12-25 on an iPhone simulator) | DONE (host test; hvigor build at `cdb9ee1b`, DevEco Studio 6.0.1; error page seen on the emulator 2026-12-25, see "HarmonyOS error page on the emulator"); seen on the emulator 2026-12-26 (API 21), see "HarmonyOS address page" | DONE (Dart test; iOS example builds on Flutter 3.50.4; example address page seen 2026-12-25 on an iPhone simulator, iOS 26.5, 61d6d99; not run on a device or an Android emulator) | DONE (jest; example address page seen 2026-12-25 on an iPhone simulator, iOS 26.5, 61d6d99; not run on a device or an Android emulator) | DONE (node test; DevTools not run) |
| `setRefreshHandler(handler, scrollView, triggerMode)` | DONE 2026-12-25 (`setRefreshHandler(_:for:triggerMode:)`; the page load coordinator pulls with `.onEdge`; unit tests; the gesture itself is not seen) | `setRefreshHandler(handler, scroller)` exists; no `triggerMode`: the pull gesture is in CYLTableViewPlaceHolder, and a drag that starts in the middle and reaches the top can pull (read in the source 2026-12-25, not run) | no static form; Android drag seen 2026-12-26, see "Wrapper address pages on Android"; DONE 2026-12-25 on iOS and Android (`refreshTriggerMode` of the view, `anywhere` by default; the coordinator is Flutter's own `RefreshIndicator`, already on edge) | no static form; DONE 2026-12-25 on iOS and Android (`refreshTriggerMode` of the view, `anywhere` by default) | `setRefreshHandler` exists; no `triggerMode`: the pull gesture is in CYLTableViewPlaceHolder (npm `cyl-placeholder-miniprogram` ^0.2.0), so it needs a change there and a new release |
| The text "Stop" in the shared string table (`search.stop`) | DONE (`CYLSearchViewController.bundle`, 4 languages) | DONE 2026-12-13 (`cyl_search_stop`, 4 languages, copied from Android) | By the Android core on the Android host | By the Android core on the Android host | DONE 2026-12-13 (copied by hand into `CYLSearchResources.js`: no generator in the repository) |
| `showsHistoryAndSuggestionsLaunchView`, `launchTagView`, `suggestionsSectionTitle` (2026-12-13) | DONE (`CYLSearchView.swift`), seen 2026-12-25 on an iPhone simulator | DONE 2026-12-13 (`launchTagView` is a `CYLTagListState`; host test, hvigor build); seen on the emulator 2026-12-26 (API 21), see "HarmonyOS address page" | DONE 2026-12-13 on the Android host (Dart test; the Kotlin bridge compiles: `flutter build apk --debug` of the example); iOS host seen running 2026-12-25 (iPhone 17 simulator, iOS 26.5, 8b23942); without `launchTagView`; on Android seen 2026-12-26 (API 37 emulator, bc8eb312) | DONE 2026-12-13 on the Android host (jest; the Kotlin bridge compiles: `compileDebugKotlin` in the example); iOS host seen running 2026-12-25 (iPhone 17 simulator, iOS 26.5, 8b23942); in `CYLSearchViewSettings`, without `launchTagView`; on Android seen 2026-12-26 (API 37 emulator, bc8eb312) | DONE 2026-12-13, without `launchTagView` (a component has no tag list object: one `cyl-tag-list` per section, title and clear button drawn by `cyl-search`; node test, DevTools not run) |
| `showsLaunchViewUntilTextChanges` (2026-12-13) | DONE (`CYLSearchView.swift`), seen 2026-12-25 on an iPhone simulator | DONE 2026-12-13 (host test); seen on the emulator 2026-12-26 (API 21), see "HarmonyOS address page" | DONE 2026-12-13 on the Android host (Dart test; the Kotlin bridge compiles: `flutter build apk --debug` of the example); iOS host seen 2026-12-25 on the example's address page (iPhone 17 simulator, iOS 26.5, 61d6d99); on Android seen 2026-12-26 (API 37 emulator, bc8eb312) | DONE 2026-12-13 on the Android host (jest; the Kotlin bridge compiles: `compileDebugKotlin` in the example); iOS host seen 2026-12-25 on the example's address page (iPhone 17 simulator, iOS 26.5, 61d6d99); on Android seen 2026-12-26 (API 37 emulator, bc8eb312) | DONE 2026-12-13 (node test) |
| `isURLField`: the completed address in the history (2026-12-13) | DONE (`CYLSearchBarView.swift`) | DONE 2026-12-13 (host test) | DONE 2026-12-13 on the Android host (Dart test; the Kotlin bridge compiles: `flutter build apk --debug` of the example; not run on a device); iOS host seen running 2026-12-25 (iPhone 17 simulator, iOS 26.5, 8b23942) | DONE 2026-12-13 on the Android host (jest; the Kotlin bridge compiles: `compileDebugKotlin` in the example; not run on a device); iOS host seen running 2026-12-25 (iPhone 17 simulator, iOS 26.5, 8b23942) | DONE 2026-12-13 (node test) |
| The default look of `suggestionsTagView`: the tag list's default style with Liquid Glass (2026-12-13) | TODO (Mac session) | TODO | TODO (Android host: by the core) | TODO (Android host: by the core) | TODO |
| The text "Popular searches" in the shared string table (`search.popular`) | DONE (`CYLSearchViewController.bundle`, 4 languages) | DONE 2026-12-13 (`cyl_search_popular`) | By the Android core on the Android host | By the Android core on the Android host | DONE 2026-12-13 (copied by hand) |

The Flutter reverse table (`docs/flutter-reverse-api-alignment.md`) scores 100 (534 rows, no `TODO`; the wrapped view of the
error page is N/A, owner 2026-12-24).

## HarmonyOS: re-exports

`harmonyos/cylsearch/Index.ets` re-exports, in a block of its own at the end, public symbols of the library's dependencies, so a module
that declares `cyl-search-view-controller` only can name them. Checked against the `Index.ets` of each module at the pinned commits
(`harmonyos/oh-package.json5`; since 2026-12-13: CYLTableViewPlaceHolder `5a3224d1`, its pull request 82 with the HarmonyOS port of the top bar
and of `PageLoadFailed`; CollectionViewClassifyMenu `da216876` since the second move of 2026-12-13 (`d2fd13be` before; both on the branch of its pull request 78: the list title is drawn, close to its board);
CYLTabBarController `b10d4702`, unchanged. Both new pins are commits of unmerged branches. Before: `7dbe5e1f` and `c8e913ff`.)

- From `cyl-table-view-place-holder`: `CYLPlaceholderHUD`, `CYLPlaceholderHUDStyle`, `CYLPlaceholderHUDMaskType`, `CYLPlaceholderHUDState`,
  `CYLPlaceholderHUDDismissCompletion`, `CYLPlaceholderHUDView`, `CYLPlaceholderHUDInstallOverlayPresenter`; since 2026-12-13 the top
  bar: `CYLPlaceholderHUDProgressStyle` (`Box`, `TopBar`; `progressStyle` and `topBarHeight` are members of the HUD) and
  `CYLPlaceholderHUDTopBarView` (a container puts it in its own `Stack`, after the content it covers); and for an error page with
  Retry: `CYLPlaceholderScenario` (with `PageLoadFailed`), `CYLPlaceholderScenarioCatalog` (since 2026-12-13, for
  `componentsForPageLoadFailed(detail)`), `CYLPlaceholderAction`, `CYLPlaceholderActions`, `CYLPlaceholderComponent`, `CYLPlaceholderStackView`,
  `CYLPlaceholderStackViewModel`, `CYLPlaceholderActionHandler`.
- From `cyl-utils` (which re-exports `cyl-dealloc-block-executor`): `LifecycleRegistry`, `LifecycleController`, `LifecycleCenter`,
  `LifecycleEvent`, `LifecycleTiming`, `CYLLifecycleBridge`, and the types `LifecycleCallback`, `LifecycleInfo`. For this,
  `harmonyos/cylsearch/oh-package.json5` declares `cyl-utils` (`file:../vendor/cylutils`, already synced by
  `harmonyos/scripts/sync-sub-repositories.sh`): `cyl-badge`, the declared way to it, does not re-export it.
- Do not exist on HarmonyOS at those commits, so nothing is re-exported for them: a refresh for content without a `Scroller`, event
  names for a web page in CYLDeallocBlockExecutor.
- Built and run 2026-12-13 through CYLWebViewController's HarmonyOS package (its `CrossPlatform/harmonyos-cylwebview`, which compiles
  this library's sources from the pins of this file): `hvigorw assembleHap` `BUILD SUCCESSFUL`; on the HarmonyOS emulator (API 21) its
  container showed the top bar over a `Web` component during a slow load and the `PageLoadFailed` page with the address, the error and
  Retry, and its check list (a `CYLTagListView`) drew its title. Details: that repository's `docs/Lifecycle.md`, "HarmonyOS".
  This repository's own example was built at the new pins too (`hvigorw assembleHap --mode module -p module=entry@emulator -p product=default
  -p buildMode=emulatorTest`, in the worktree after `sync-sub-repositories.sh`: `BUILD SUCCESSFUL`); it was not run on the emulator.
- DONE (checked 2026-12-25): this repository's HarmonyOS example ran on the emulator at commit `a9bcf637` with the pins of
  today (docs/bottom-search-bar.md). The run was for the bottom search bar; the tag lists and placeholders of the two moved
  libraries were not checked one by one.
- TODO: check the ohpm publishing form of the new `cyl-utils` dependency (docs/Publishing-Platforms.md). The HarmonyOS
  coordinator exists (`CYLSearchPageLoadCoordinator.ets`); the container of CYLWebViewController still drives the HUD and the
  error page itself.

## Shared files touched (for the rebase onto pull request 59's branch)

`android/merged/cylsearch/src/main/kotlin/com/cyl/search/CYLSearchBarView.kt` (the delegate method after
`searchBarViewSearchButtonClicked`; the block "URL field" after `searchButtonHandler`; three lines in `makeSearchButtonItem` and
`searchButtonTapped`), `CYLSearchView.kt` (the refresh helper and the companion), `harmonyos/cylsearch/Index.ets` (a block at the end),
`harmonyos/cylsearch/oh-package.json5`, `CHANGELOG.md` (an entry of its own), `docs/ios-api-alignment.md` (generated),
`docs/instructions/dependencies.md`, `android/merged/gradle.properties`.

## The address page in the iOS example (2026-12-25)

Examples, "Address page with a web view" (`CYLSearchExample/CYLSearchAddressDemoViewController.swift`): a `WKWebView` under an
address field, `CYLSearchPageLoadCoordinator`, and a search page on tap. No network is needed: its pages come from the
`cyl-demo` scheme in pieces over three seconds, one address fails as missing, and one is a closed local port.

Seen in one session on an iPhone simulator, not on a device:

- Launch view: the address selected on focus, "Recent searches" with the clear button (not tapped) over "Popular searches",
  both under the current address until it is changed.
- Loading: the address and a stop button (not tapped) in the field, the progress bar; pull to refresh ends with the load.
- Failure: the error page; a second failed address shows its own text (a new load starts between the two); Retry loads again.

The example opens only its `cyl-demo` pages and `http://127.0.0.1:59999`; any other address shows the error page with
"This example does not open this address." (`testTheAddressPageOpensOnlyItsOwnAddresses`).

WebKit showed a blank page, not an error, for `http://127.0.0.1:1/`; the example uses port 59999.

![iOS address page: the launch view](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-address-launch-view-2026-12-25.png) iPhone simulator (iPhone 17), iOS 26.5, Xcode 27.2, host macOS 27.4; commit 91d230b (built from the same changes on 045abe4), 2026-12-25 NZDT.

![iOS address page: the page load](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/ios-address-page-load-2026-12-25.png) iPhone simulator (iPhone 17), iOS 26.5, Xcode 27.2, host macOS 27.4; commit dc5cc76 plus the row number and first-load address fixes of the commit that adds this line, 2026-12-25 NZDT.

## HarmonyOS error page on the emulator

The demo page "Page load error" (`harmonyos/entry/src/main/ets/demos/PageLoadError.ets`) drives `CYLSearchPageLoadCoordinator`
and draws `CYLSearchLoadErrorPageView`. Seen on 2026-12-25: a failure shows the page, a second failure replaces its text,
Retry hides it and calls the reload handler once (also after the second failure), and `stop()` hides it.
`FinalizationRegistry` is a function at run time on API 21. With the screen reader on, the focus reaches Retry as one item and
a double tap starts the retry. UNVERIFIED: the words the screen reader speaks (not audible here, and the system log hides them).

![HarmonyOS load error page](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/harmonyos-load-error-pr107-20261225.png) HarmonyOS 6.0.1 (API 21) emulator 1316x2832, DevEco Studio 6.0.1, host Windows 11 Pro 10.0.22631; library at cdb9ee1b, demo page of d4805c90, 2026-12-25 NZDT.

## Android address page with a real WebView (2026-12-27)

The example's "Address page" (`CYLSearchAddressPageFragment`) is a port of the iOS page: a `WebView` under the URL field, driven
by `CYLSearchPageLoadCoordinator`, serving its own `cyl-demo://example/…` pages. Android 14 (API 34) emulator 1080x2400.

- Seen: the URL keyboard with "/", the selected address, a loaded page of 60 rows, a pull at the top (refresh header, then the
  load), the progress bar, the stop button (readable in light and dark; a tap stops the load), the error page for a 404 and for a
  closed port, and Retry (the recording shows the load start again and end in the 404 page).
- Limit: a `WebView` keeps its own "Webpage not available" page under the error page. It shows while a retry loads, and after a
  load that follows a failure is stopped before it shows anything.
- Fixed in the example: a pushed page was not sent the window insets, so its last rows lay under the tab bar.
- A drag that started with the page scrolled to row 8 and went past the top showed no refresh header and loaded nothing; the same drag
  from the top refreshed.

![Android address page with a WebView](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-address-webview-pr107-20261227.png) Android 14 (API 34) emulator 1080x2400, host Windows 11 Pro 10.0.22631, JDK 17; commit 84e2acc5, 2026-12-27 NZDT.

![Android: the pull starts only from the top](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/android-address-onedge-pr107-20261227.png) Android 14 (API 34) emulator 1080x2400, host Windows 11 Pro 10.0.22631, JDK 17; commit 84e2acc5, 2026-12-27 NZDT.

## TODO

`triggerMode` (2026-12-25): iOS, Flutter and React Native take it, and the iOS and Android page-load coordinators pull with
`OnEdge`, so that a drag from the middle of a web page does not refresh. HarmonyOS and the mini program do not have it (table above; Windows sessions).

- DONE (2026-12-27): the Android emulator run with a real `WebView`, see "Android address page with a real WebView".
- TODO: CYLWebViewController adopts the coordinator (its session), then pins this branch's commit.
- DONE (2026-12-25): `cyl.placeholder.commit` names `16bf80e6`, the merge commit of CYLTableViewPlaceHolder pull request 82
  (from `1b728942` only a library test file differs in `android/merged/library/src`).
- TODO: a Maven release of this core with the coordinator needs a CYLTableViewPlaceHolder release that has the new API
  (`cyl.placeholder.maven`; docs/Publishing-Platforms.md, "Dependencies that block the first publish").
- DONE (checked 2026-12-25): the Flutter and React Native Android hosts were built and run on the Android 17 emulator at
  commits `724849e8` and `6609c7c2` (2026-12-24), which pin `1b728942` (docs/bottom-search-bar.md, the two pictures).
- DONE in part (checked 2026-12-25): "Back", "Forward" and "Stop" are Android string resources in four languages
  (`cyl_search_back`, `cyl_search_forward`, `cyl_search_stop`), not text in code. They are still hand-written Android
  files, not rows of a shared string table.
- TODO: the other platforms (table above) and the HarmonyOS build.

## Wrapper address pages on Android (2026-12-26)

Android 17 (API 37) emulator 1080x2400, host Windows 11 Pro 10.0.22631, Flutter 3.50.0, React Native 0.88.0, commit bc8eb312.

- Both "Address page" examples: URL keyboard with "/" and Go key, the address selected on focus, popular searches and, after a load, recent searches, the progress bar, the stop button shown while loading (tapping it: UNVERIFIED), the failed page with Retry. Pull to refresh on the address page: UNVERIFIED. The React Native results list shows at once.
  [Picture](https://github.com/ChenYilong/ChenYilong/blob/master/CYLSearchViewController/docs/assets/android-wrappers-address-pr107-20261226.png).
- One drag from the middle of a long list past its top: React Native refreshes with `anywhere`; React Native and Flutter do not with `onEdge`, and do from the top. The `anywhere` control with the same drag was React Native only. A drag that passes the top by only a little did not refresh with `anywhere`. Flutter `anywhere` was not run with the long drag.
  [Picture](https://github.com/ChenYilong/ChenYilong/blob/master/CYLSearchViewController/docs/assets/android-wrappers-trigger-pr107-20261226.png).

## HarmonyOS address page (2026-12-26)

HarmonyOS 6.0.1 (API 21) emulator, host Windows 11 Pro 10.0.22631, DevEco Studio 6.0.1. Example: "Examples", "Address page" (`harmonyos/entry/src/main/ets/demos/AddressPage.ets`); no web view, a timer plays the load. [Picture](https://github.com/ChenYilong/ChenYilong/blob/master/CYLSearchViewController/docs/assets/harmonyos-address-page-pr107-20261226.png).

- Seen: the URL keyboard, the selected address, popular searches and, after a load, recent searches (kept over a restart), the progress bar, the stop button and a tap on it (the next page did not load), the failed page with Retry, pull to refresh.
- Found and fixed: the search button turned into the stop button and stayed one after the load, because `CYLTagButtonHost` keeps the button it is created with.
- Once, at the first opening right after an install, the keyboard did not come up; three later openings did.
- `selectsAllOnFocus` in the mode with several searches: not supported, a limit.
