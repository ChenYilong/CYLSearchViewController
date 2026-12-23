// The coordinator of a page load, ported from the Android `CYLSearchPageLoadCoordinator` (iOS `CYLSearchPageLoadCoordinator`). It
// reuses `CYLSearchPageLoadState`, `CYLSearchLoadProgressHUD` and `CYLSearchLoadErrorPage` of CYLSearchPageLoad.ets; the page places
// `CYLSearchLoadProgressHUDView` and `CYLSearchLoadErrorPageView` over its content in a `Stack`.
import { CYLSearchBarView } from './CYLSearchBarView';
import {
  CYLSearchLoadErrorPage, CYLSearchLoadProgressHUD, CYLSearchPageLifecycle, CYLSearchPageLoadState
} from './CYLSearchPageLoad';
import { CYLSearchView } from './CYLSearchView';

// MARK: - Pure logic (begin)

/** Whether this coordinator installed the refresh handler; the teardown reads it without holding the coordinator. */
class CYLSearchRefreshInstalled {
  value: boolean = false;
}

/**
 * Drives what a page shows while it loads, together: the address field (`CYLSearchBarView`: its text, its stop button, its
 * back and forward buttons), the progress (`CYLSearchLoadProgressHUD`), the error page (`CYLSearchLoadErrorPage`, with Retry)
 * and pull to refresh (`CYLSearchView.setRefreshHandler`). The owner of the page reports the page's events: `pageStarted`,
 * `progressChanged`, `pageFinished`, `pageFailed`, `pageLeft`, and `addressChanged` / `historyChanged` for the field. The
 * owner stays the field's delegate and reloads or stops in `retryHandler`, `refreshHandler` and `searchBarViewStopButtonClicked`.
 * ArkUI has no views to add children to: the page draws `progressHUD` and `errorPage` with `CYLSearchLoadProgressHUDView` and
 * `CYLSearchLoadErrorPageView`. When `container` is collected the HUD, the error page and the refresh handler stop
 * (`CYLSearchPageLifecycle`).
 *
 * Ported from the Android sources. Built with hvigor at commit 7ce2010 (without `stop()`), not run on a device.
 */
export class CYLSearchPageLoadCoordinator {
  /**
   * The object around the page (its page component model): the progress bar and the error page are drawn over it, and its
   * collection ends the coordinator's observers.
   *
   * Not run on a device.
   */
  readonly container: object;
  /**
   * The scroller of the page, for pull to refresh; undefined for a page without it.
   *
   * Not run on a device.
   */
  readonly scrollView: Scroller | undefined;
  /**
   * The state the views show: the phase, the address, the progress, the failure.
   *
   * Not run on a device.
   */
  readonly state: CYLSearchPageLoadState = new CYLSearchPageLoadState();
  /**
   * The progress bar of the page: draw it with `CYLSearchLoadProgressHUDView`.
   *
   * Not run on a device.
   */
  readonly progressHUD: CYLSearchLoadProgressHUD;
  /**
   * The error page, shown while the load failed (`CYLSearchLoadErrorPage.isShowing`): draw it with `CYLSearchLoadErrorPageView`.
   *
   * Not run on a device.
   */
  readonly errorPage: CYLSearchLoadErrorPage;
  /**
   * Called by the error page's Retry button and by `retry()`: load the failed address again here (a web view's `reload`).
   *
   * Not run on a device.
   */
  retryHandler: (() => void) | undefined = undefined;
  private searchBar: CYLSearchBarView | undefined = undefined;
  private refreshAction: (() => void) | undefined = undefined;
  private shownURL: string | null = null;
  private stopped: boolean = false;
  private readonly refreshInstalled: CYLSearchRefreshInstalled = new CYLSearchRefreshInstalled();

  /**
   * A coordinator for the page in `container`, with the scroller of the page and the address field when it has them.
   *
   * Not run on a device.
   */
  constructor(container: object, scrollView?: Scroller, searchBarView?: CYLSearchBarView) {
    this.container = container;
    this.scrollView = scrollView;
    this.searchBar = searchBarView;
    const hud: CYLSearchLoadProgressHUD = new CYLSearchLoadProgressHUD(this.state);
    const errorPage: CYLSearchLoadErrorPage = new CYLSearchLoadErrorPage(this.state);
    this.progressHUD = hud;
    this.errorPage = errorPage;
    // Weak: the registry's teardown and the scroller's header outlive the coordinator and must not keep it, or `container`, alive.
    const weak: WeakRef<CYLSearchPageLoadCoordinator> = new WeakRef<CYLSearchPageLoadCoordinator>(this);
    errorPage.retryHandler = (): void => {
      weak.deref()?.retried();
    };
    const installed: CYLSearchRefreshInstalled = this.refreshInstalled;
    CYLSearchPageLifecycle.onPageDealloc(container, (): void => {
      hud.stop();
      errorPage.stop();
      if (installed.value && scrollView !== undefined) {
        CYLSearchView.setRefreshHandler(undefined, scrollView);
      }
    });
    this.render();
  }

  /**
   * The address field, or undefined: its text follows the page's address (not while the person edits it), its `isLoading` the
   * load, and `historyChanged` sets its `canGoBack` and `canGoForward`.
   *
   * Not run on a device.
   */
  get searchBarView(): CYLSearchBarView | undefined {
    return this.searchBar;
  }

  set searchBarView(value: CYLSearchBarView | undefined) {
    this.searchBar = value;
    this.shownURL = null;
    this.render();
  }

  /**
   * Non-undefined adds pull to refresh to `scrollView`, undefined removes it. Called on each pull: reload the page here; the
   * indicator ends with `pageFinished`, `pageFailed` or `pageLeft`. No progress bar shows during a pull.
   *
   * Not run on a device.
   */
  get refreshHandler(): (() => void) | undefined {
    return this.refreshAction;
  }

  set refreshHandler(value: (() => void) | undefined) {
    this.refreshAction = value;
    const scroller: Scroller | undefined = this.scrollView;
    if (scroller === undefined) {
      return;
    }
    if (value === undefined) {
      CYLSearchView.setRefreshHandler(undefined, scroller);
      this.refreshInstalled.value = false;
    } else {
      const weak: WeakRef<CYLSearchPageLoadCoordinator> = new WeakRef<CYLSearchPageLoadCoordinator>(this);
      CYLSearchView.setRefreshHandler((): void => {
        weak.deref()?.pulled();
      }, scroller);
      this.refreshInstalled.value = true;
    }
  }

  /**
   * A page starts to load, a reload too (a web view's `onPageBegin`): the error page goes away, the field shows `url` and its
   * stop button, the progress bar starts. A start that follows a failure of the same address reported before it keeps the
   * error page.
   *
   * Not run on a device.
   */
  pageStarted(url: string | null): void {
    this.state.pageStarted(url);
    this.render();
  }

  /**
   * The load progress, 0 to 1 (a web view's `onProgressChange` divided by 100). Progress below 1 that arrives before
   * `pageStarted` starts the loading state too. Ignored while the error page shows.
   *
   * Not run on a device.
   */
  progressChanged(progress: number): void {
    this.state.progressChanged(progress);
    this.render();
  }

  /**
   * The load ended (a web view's `onPageEnd`): the progress bar and the refresh indicator end, the field shows its search
   * button again. After `pageFailed` the error page stays.
   *
   * Not run on a device.
   */
  pageFinished(url: string | null): void {
    this.state.pageFinished(url);
    this.render();
  }

  /**
   * The page could not be loaded (a web view's `onErrorReceive` or `onHttpErrorReceive` for the main frame): the error page
   * covers the page with `description`; its Retry button calls `retry()`'s steps.
   *
   * Not run on a device.
   */
  pageFailed(url: string | null, description: string | null): void {
    this.state.pageFailed(url, description);
    this.render();
  }

  /**
   * The page is gone and nothing loads (the web view is released or hidden): the progress bar, the error page and the refresh
   * indicator go away and the field leaves its loading state. The field keeps its text.
   *
   * Not run on a device.
   */
  pageLeft(): void {
    this.state.pageLeft();
    this.render();
  }

  /**
   * The address of the page changed without a new load being reported (a redirect, Back, a change of the fragment): the field
   * shows it, unless the person is editing.
   *
   * Not run on a device.
   */
  addressChanged(url: string | null): void {
    this.state.addressChanged(url);
    this.render();
  }

  /**
   * Whether the page can go back and forward in its history (a web view's `accessBackward()` and `accessForward()`): enables the
   * field's back and forward buttons (`showsBackForwardButtons`).
   *
   * Not run on a device.
   */
  historyChanged(canGoBack: boolean, canGoForward: boolean): void {
    if (this.stopped) {
      return;
    }
    const bar: CYLSearchBarView | undefined = this.searchBar;
    if (bar === undefined) {
      return;
    }
    bar.canGoBack = canGoBack;
    bar.canGoForward = canGoForward;
  }

  /**
   * What the error page's Retry button does: the error page goes away, the loading state starts, `retryHandler` is called.
   *
   * Not run on a device.
   */
  retry(): void {
    if (this.stopped) {
      return;
    }
    this.state.retryStarted();
    this.retried();
  }

  /**
   * Shows the refresh indicator of `scrollView` and calls `refreshHandler`, like a pull. Nothing without `scrollView` and
   * `refreshHandler`.
   *
   * Not run on a device.
   */
  beginRefreshing(): void {
    if (this.stopped) {
      return;
    }
    if (this.scrollView !== undefined) {
      CYLSearchView.beginRefreshingIn(this.scrollView);
    }
  }

  /**
   * Ends the coordinator before `container` is collected (iOS does it in `deinit`): the progress bar and the error page
   * stop, and the refresh handler this coordinator installed is removed.
   *
   * Unit tested on the host, not built with hvigor.
   */
  stop(): void {
    // Also after an earlier stop(): a header installed since then goes too.
    if (this.refreshInstalled.value) {
      this.refreshHandler = undefined;
    }
    if (this.stopped) {
      return;
    }
    // The page is left first: the error page hides, and the observers of the host that draw it are told.
    this.state.pageLeft();
    this.render();
    this.stopped = true;
    this.progressHUD.stop();
    this.errorPage.stop();
  }

  // After the state left the failure (`retry()`, or the error page's Retry button, which calls `state.retryStarted()` itself).
  private retried(): void {
    if (this.stopped) {
      return;
    }
    this.render();
    this.retryHandler?.();
  }

  private pulled(): void {
    this.state.refreshStarted();
    this.render();
    this.refreshAction?.();
  }

  // Shows the state in the field and the refresh indicator; the progress bar and the error page follow the state themselves.
  private render(): void {
    if (this.stopped) {
      return;
    }
    const bar: CYLSearchBarView | undefined = this.searchBar;
    if (bar !== undefined) {
      bar.isLoading = this.state.isLoading;
      // Only an address the field has not shown yet: between a submit and the start of its page the state still holds the old
      // address, and the text the owner put into the field stays.
      const url: string | null = this.state.url;
      if (url !== null && url !== this.shownURL && !bar.isActive) {
        this.shownURL = url;
        bar.text = url;
      }
    }
    const scroller: Scroller | undefined = this.scrollView;
    if (scroller !== undefined && !this.state.isRefreshing && CYLSearchView.isRefreshingIn(scroller)) {
      CYLSearchView.endRefreshingIn(scroller);
    }
  }
}

// MARK: - Pure logic (end)
