// UNVERIFIED (static, not built): the page load coordinator (iOS and Android `CYLSearchPageLoadCoordinator`). The class is in
// the pure part, so harmonyos/scripts/host-logic-test.mjs runs it with Node with stand-ins for the bar, the refresh and the
// progress HUD; `CYLSearchViewRefresh` below is the real refresh, `CYLSearchView`'s.

import { CYLSearchBarView } from './CYLSearchBarView';
import { CYLSearchLoadErrorPage, CYLSearchLoadProgressHUD, CYLSearchPageLoadState } from './CYLSearchPageLoad';
import { CYLSearchView } from './CYLSearchView';

// MARK: - Pure logic (begin): no ArkUI, no kit; harmonyos/scripts/host-logic-test.mjs runs it with Node.

/**
 * The pull to refresh the coordinator drives. UNVERIFIED (static, not built).
 */
interface CYLSearchPageRefresh {
  setRefreshHandler(handler: (() => void) | undefined, scroller: Scroller): void;
  beginRefreshing(scroller: Scroller): void;
  endRefreshing(scroller: Scroller): void;
  isRefreshing(scroller: Scroller): boolean;
}

/**
 * UNVERIFIED (static, not built).
 *
 * Drives what a page shows while it loads, together: the address field (its text, its stop button, its back and forward
 * buttons), the progress (`progressHUD`), the error page (`errorPage`, with Retry) and pull to refresh of `scrollView`. The
 * owner of the page (a `Web` component's host) reports the page's events: `pageStarted`, `progressChanged`, `pageFinished`,
 * `pageFailed`, `pageLeft`, and `addressChanged` / `historyChanged` for the field. There is no container: the page places
 * `CYLSearchLoadProgressHUDView` and `CYLSearchLoadErrorPageView` over its content. Call `stop()` when the page goes away.
 */
class CYLSearchPageLoadCoordinator {
  /** The state the views show: the phase, the address, the progress, the failure. */
  readonly state: CYLSearchPageLoadState = new CYLSearchPageLoadState();
  /** The progress bar: draw it with `CYLSearchLoadProgressHUDView`. */
  readonly progressHUD: CYLSearchLoadProgressHUD;
  /** The error page: draw it with `CYLSearchLoadErrorPageView`. */
  readonly errorPage: CYLSearchLoadErrorPage;
  /** The scroller of the page, for pull to refresh; undefined for a page without it. */
  readonly scrollView: Scroller | undefined;
  /** Called by the error page's Retry button and by `retry()`: load the failed address again here. */
  retryHandler: (() => void) | undefined = undefined;
  private readonly refresh: CYLSearchPageRefresh;
  private bar: CYLSearchBarView | undefined = undefined;
  private handler: (() => void) | undefined = undefined;
  private shownURL: string | null = null;

  constructor(scrollView?: Scroller, searchBarView?: CYLSearchBarView,
    refresh: CYLSearchPageRefresh = new CYLSearchViewRefresh(), progressHUD?: CYLSearchLoadProgressHUD) {
    this.scrollView = scrollView;
    this.refresh = refresh;
    this.progressHUD = progressHUD ?? new CYLSearchLoadProgressHUD();
    this.progressHUD.bind(this.state);
    this.errorPage = new CYLSearchLoadErrorPage(this.state);
    this.errorPage.retryHandler = (): void => this.retried();
    this.searchBarView = searchBarView;
  }

  /** The address field, or undefined: its text follows the address, except while the person edits it. */
  get searchBarView(): CYLSearchBarView | undefined {
    return this.bar;
  }

  set searchBarView(value: CYLSearchBarView | undefined) {
    this.bar = value;
    this.shownURL = null;
    this.render();
  }

  /**
   * Non-undefined adds pull to refresh to `scrollView`, undefined removes it. Called on each pull: reload the page here; the
   * indicator ends with `pageFinished`, `pageFailed` or `pageLeft`.
   */
  get refreshHandler(): (() => void) | undefined {
    return this.handler;
  }

  set refreshHandler(value: (() => void) | undefined) {
    this.handler = value;
    if (this.scrollView === undefined) {
      return;
    }
    this.refresh.setRefreshHandler(value === undefined ? undefined : (): void => this.pulled(), this.scrollView);
  }

  /** A page starts to load, a reload too: the error page goes away, the field shows `url` and its stop button. */
  pageStarted(url: string | null): void {
    this.state.pageStarted(url);
    this.render();
  }

  /** The load progress, 0 to 1. Ignored while the error page shows. */
  progressChanged(progress: number): void {
    this.state.progressChanged(progress);
    this.render();
  }

  /** The load ended: the progress bar and the refresh indicator end. After `pageFailed` the error page stays. */
  pageFinished(url: string | null): void {
    this.state.pageFinished(url);
    this.render();
  }

  /** The page could not be loaded: the error page shows with `description`. */
  pageFailed(url: string | null, description: string | null): void {
    this.state.pageFailed(url, description);
    this.render();
  }

  /** The page is gone and nothing loads. The field keeps its text. */
  pageLeft(): void {
    this.state.pageLeft();
    this.render();
  }

  /** The address changed without a new load (a redirect, Back, a fragment). */
  addressChanged(url: string | null): void {
    this.state.addressChanged(url);
    this.render();
  }

  /** Enables the field's back and forward buttons. */
  historyChanged(canGoBack: boolean, canGoForward: boolean): void {
    if (this.bar === undefined) {
      return;
    }
    this.bar.canGoBack = canGoBack;
    this.bar.canGoForward = canGoForward;
  }

  /** What the error page's Retry button does: the loading state starts, `retryHandler` is called. */
  retry(): void {
    this.state.retryStarted();
    this.retried();
  }

  /** Shows the refresh indicator of `scrollView` and calls `refreshHandler`, like a pull. Nothing without a handler. */
  beginRefreshing(): void {
    if (this.scrollView !== undefined && this.handler !== undefined) {
      this.refresh.beginRefreshing(this.scrollView);
    }
  }

  /**
   * Stops following the state and removes the refresh header this coordinator installed (iOS does this in `deinit`); a
   * header the app set up itself stays.
   */
  stop(): void {
    this.progressHUD.stop();
    this.errorPage.stop();
    if (this.handler !== undefined) {
      this.refreshHandler = undefined;
    }
  }

  private retried(): void {
    this.render();
    if (this.retryHandler !== undefined) {
      this.retryHandler();
    }
  }

  private pulled(): void {
    this.state.refreshStarted();
    this.render();
    if (this.handler !== undefined) {
      this.handler();
    }
  }

  // Shows the state in the field and the refresh indicator; the progress bar and the error page follow the state themselves.
  private render(): void {
    const bar: CYLSearchBarView | undefined = this.bar;
    if (bar !== undefined) {
      bar.isLoading = this.state.isLoading;
      // Only an address the field has not shown yet: between a submit and the start of its page the state still holds the
      // old address, and the text the owner put into the field stays.
      const url: string | null = this.state.url;
      if (url !== null && url !== this.shownURL && !bar.isEditing) {
        this.shownURL = url;
        bar.text = url;
      }
    }
    if (this.scrollView !== undefined && !this.state.isRefreshing && this.refresh.isRefreshing(this.scrollView)) {
      this.refresh.endRefreshing(this.scrollView);
    }
  }
}

// MARK: - Pure logic (end)

/**
 * `CYLSearchView`'s pull to refresh. UNVERIFIED (static, not built).
 */
class CYLSearchViewRefresh implements CYLSearchPageRefresh {
  setRefreshHandler(handler: (() => void) | undefined, scroller: Scroller): void {
    CYLSearchView.setRefreshHandler(handler, scroller);
  }

  beginRefreshing(scroller: Scroller): void {
    CYLSearchView.beginRefreshingIn(scroller);
  }

  endRefreshing(scroller: Scroller): void {
    CYLSearchView.endRefreshingIn(scroller);
  }

  isRefreshing(scroller: Scroller): boolean {
    return CYLSearchView.isRefreshingIn(scroller);
  }
}

export { CYLSearchPageLoadCoordinator };
export type { CYLSearchPageRefresh };
