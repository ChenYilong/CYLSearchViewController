// CYLSearchPageLoadCoordinator for the mini program (iOS and Android `CYLSearchPageLoadCoordinator`).
// UNVERIFIED (static, not built): not run in WeChat DevTools when written.
'use strict';

const { CYLSearchPageLoadState } = require('./CYLSearchPageLoadState');
const { CYLSearchLoadProgressHUD } = require('./CYLSearchLoadProgressHUD');
const { CYLSearchLoadErrorPage } = require('./CYLSearchLoadErrorPage');
const { CYLSearchView } = require('./CYLSearchView');

/**
 * UNVERIFIED (static, not built).
 *
 * Drives what a page shows while it loads, together: the address field (a `CYLSearchBarView`: its text, its stop button, its
 * back and forward buttons), the progress (`progressHUD`), the error page (`errorPage`, with Retry) and pull to refresh of
 * `scrollView` (a `<cyl-search>` instance, a `CYLSearchView` or any target of `CYLSearchView.setRefreshHandler`). The page
 * reports its events (a `<web-view>` bindload / binderror): `pageStarted`, `progressChanged`, `pageFinished`, `pageFailed`,
 * `pageLeft`, and `addressChanged` / `historyChanged` for the field. There is no container: the page draws the progress bar
 * and the error page from `progressHUD` and `errorPage`, in `onChange(coordinator)`. Call `stop()` when the page goes away.
 */
class CYLSearchPageLoadCoordinator {
  /** Called by the error page's Retry button and by `retry()`: load the failed address again here. */
  retryHandler = undefined;

  constructor(scrollView, searchBarView, onChange) {
    this.scrollView = scrollView;
    this.handler = undefined;
    this.shownURL = null;
    this.bar = undefined;
    this.onChange = undefined;
    /** The state the views show: the phase, the address, the progress, the failure. */
    this.state = new CYLSearchPageLoadState();
    /** The progress bar model. */
    this.progressHUD = new CYLSearchLoadProgressHUD(this.state);
    /** The error page model. */
    this.errorPage = new CYLSearchLoadErrorPage(this.state);
    this.progressHUD.onChange = () => this.changed();
    this.errorPage.onChange = () => this.changed();
    this.errorPage.retryHandler = () => this.retried();
    this.searchBarView = searchBarView;
    this.onChange = onChange;
    this.changed();
  }

  /** The address field, or undefined: its text follows the address, except while the person edits it. */
  get searchBarView() { return this.bar; }

  set searchBarView(value) {
    this.bar = value;
    this.shownURL = null;
    this.render();
  }

  /**
   * A function adds pull to refresh to `scrollView`, undefined removes it. Called on each pull: reload the page here; the
   * indicator ends with `pageFinished`, `pageFailed` or `pageLeft`.
   */
  get refreshHandler() { return this.handler; }

  set refreshHandler(value) {
    this.handler = value;
    if (!this.scrollView) return;
    CYLSearchView.setRefreshHandler(typeof value === 'function' ? () => this.pulled() : undefined, this.scrollView);
  }

  /** A page starts to load, a reload too: the error page goes away, the field shows `url` and its stop button. */
  pageStarted(url) {
    this.state.pageStarted(url);
    this.render();
  }

  /** The load progress, 0 to 1. Ignored while the error page shows. */
  progressChanged(progress) {
    this.state.progressChanged(progress);
    this.render();
  }

  /** The load ended: the progress bar and the refresh indicator end. After `pageFailed` the error page stays. */
  pageFinished(url) {
    this.state.pageFinished(url);
    this.render();
  }

  /** The page could not be loaded: the error page shows with `description`. */
  pageFailed(url, description) {
    this.state.pageFailed(url, description);
    this.render();
  }

  /** The page is gone and nothing loads. The field keeps its text. */
  pageLeft() {
    this.state.pageLeft();
    this.render();
  }

  /** The address changed without a new load (a redirect, Back, a fragment). */
  addressChanged(url) {
    this.state.addressChanged(url);
    this.render();
  }

  /** Enables the field's back and forward buttons. */
  historyChanged(canGoBack, canGoForward) {
    if (!this.bar) return;
    this.bar.canGoBack = canGoBack;
    this.bar.canGoForward = canGoForward;
    this.changed();
  }

  /** What the error page's Retry button does: the loading state starts, `retryHandler` is called. */
  retry() {
    this.state.retryStarted();
    this.retried();
  }

  /** Shows the refresh indicator of `scrollView` and calls `refreshHandler`, like a pull. Nothing without a handler. */
  beginRefreshing() {
    if (this.scrollView && this.handler) CYLSearchView.beginRefreshing(this.scrollView);
  }

  /**
   * Stops following the state and removes the refresh handler this coordinator installed (iOS does this in `deinit`); a
   * handler the app set up itself stays.
   */
  stop() {
    this.onChange = undefined;
    this.progressHUD.stop();
    this.errorPage.stop();
    if (this.handler) this.refreshHandler = undefined;
  }

  retried() {
    this.render();
    if (typeof this.retryHandler === 'function') this.retryHandler();
  }

  pulled() {
    this.state.refreshStarted();
    this.render();
    if (this.handler) this.handler();
  }

  changed() {
    if (typeof this.onChange === 'function') this.onChange(this);
  }

  // Shows the state in the field and the refresh indicator; the progress bar and the error page follow the state themselves.
  render() {
    const bar = this.bar;
    if (bar) {
      bar.isLoading = this.state.isLoading;
      // Only an address the field has not shown yet: between a submit and the start of its page the state still holds the
      // old address, and the text the owner put into the field stays.
      const url = this.state.url;
      if (url != null && url !== this.shownURL && !bar.isEditing) {
        this.shownURL = url;
        bar.text = url;
      }
    }
    if (this.scrollView && !this.state.isRefreshing && CYLSearchView.isRefreshing(this.scrollView)) {
      CYLSearchView.endRefreshing(this.scrollView);
    }
    this.changed();
  }
}

module.exports = { CYLSearchPageLoadCoordinator };
