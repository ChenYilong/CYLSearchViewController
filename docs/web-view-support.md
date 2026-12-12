# Web view support: URL field, page load coordinator (Android)

What CYLWebViewController needs from this library so that its core can depend on CYLSearch only: a URL field, scheme
completion, a loading state with a stop button, and one object that drives the field, the progress HUD, the error page and
pull to refresh together while a page loads. Android core only in this task; the other platforms are `TODO` rows below.

## TODO (2026-12-12): close the CYLSearch gaps the web view needs (Android core)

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
- Status: 2026-12-12 task record written; nothing implemented yet.
