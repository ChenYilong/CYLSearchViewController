// UNVERIFIED (static, not built): the page load coordinator (iOS and Android `CYLSearchPageLoadCoordinator`) as plain
// TypeScript. A bar, a refresh control and the error page are props and components here, so the coordinator hands out their
// props and calls `onChange` when the app has to render again.
import { CYLSearchPageLoadState } from './CYLSearchWebSupport';

/**
 * UNVERIFIED (static, not built).
 *
 * Drives what a page shows while it loads, together: the address field (spread `searchBarView` on a `CYLSearchBarView`), the
 * progress (spread `progressHUD` on a `CYLSearchLoadProgressHUD`), the error page (spread `errorPage` on a
 * `CYLSearchLoadErrorPage`) and pull to refresh (give `refreshControl` to the `RefreshControl` of your scroll view). The
 * container is the children of those two components. The app reports the web view's events: `pageStarted`,
 * `progressChanged`, `pageFinished`, `pageFailed`, `pageLeft`, and `addressChanged` / `historyChanged` for the field.
 * `onChange` runs after a change of the props (re-render there). Call `stop()` when the page goes away.
 */
export class CYLSearchPageLoadCoordinator {
  /** The state the views show: the phase, the address, the progress, the failure. */
  readonly state = new CYLSearchPageLoadState();

  /** Called by the error page's Retry button and by `retry()`: load the failed address again here. */
  retryHandler: (() => void) | undefined;

  private handler: (() => void) | undefined;
  private readonly onChange: (() => void) | undefined;
  private shownURL: string | null = null;
  private text: string | undefined;
  private editing = false;
  private canGoBack = true;
  private canGoForward = true;

  constructor({ onChange }: { onChange?: () => void } = {}) {
    this.onChange = onChange;
  }

  /** The props of the address field. Its text follows the address, except while the person edits it. */
  get searchBarView() {
    return {
      text: this.text,
      isLoading: this.state.isLoading,
      canGoBack: this.canGoBack,
      canGoForward: this.canGoForward,
      onActiveChange: this.activeChanged,
    };
  }

  /** The props of the progress bar. */
  get progressHUD() {
    return { state: this.state };
  }

  /** The props of the error page: its Retry button leaves the failure, then `retryHandler` runs. */
  get errorPage() {
    return { state: this.state, onRetry: this.retried };
  }

  /** The props of the scroll view's `RefreshControl`; undefined without a `refreshHandler`. */
  get refreshControl() {
    return this.handler
      ? { refreshing: this.state.isRefreshing, onRefresh: this.pulled }
      : undefined;
  }

  /**
   * A function adds pull to refresh (`refreshControl`), undefined removes it. Called on each pull: reload the page here; the
   * indicator ends with `pageFinished`, `pageFailed` or `pageLeft`.
   */
  get refreshHandler(): (() => void) | undefined {
    return this.handler;
  }

  set refreshHandler(value: (() => void) | undefined) {
    this.handler = value;
    this.onChange?.();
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
    this.canGoBack = canGoBack;
    this.canGoForward = canGoForward;
    this.onChange?.();
  }

  /** What the error page's Retry button does: the loading state starts, `retryHandler` is called. */
  retry(): void {
    this.state.retryStarted();
    this.retried();
  }

  /** Shows the refresh indicator and calls `refreshHandler`, like a pull. Nothing without a handler or while refreshing. */
  beginRefreshing(): void {
    if (this.handler && !this.state.isRefreshing) this.pulled();
  }

  /** Removes the refresh handler, so `refreshControl` is gone (iOS does this in `deinit`). */
  stop(): void {
    this.handler = undefined;
  }

  private readonly retried = (): void => {
    this.render();
    this.retryHandler?.();
  };

  private readonly pulled = (): void => {
    this.state.refreshStarted();
    this.render();
    this.handler?.();
  };

  // The field gained or lost the focus: while it has it, the person's text stays.
  private readonly activeChanged = (event: {
    nativeEvent: { active: boolean };
  }): void => {
    this.editing = event.nativeEvent.active;
  };

  private render(): void {
    // Only an address the field has not shown yet: between a submit and the start of its page the state still holds the old
    // address, and the text the person or the app put into the field stays.
    const url = this.state.url;
    if (url != null && url !== this.shownURL && !this.editing) {
      this.shownURL = url;
      this.text = url;
    }
    this.onChange?.();
  }
}
