// CYLSearchPageLoadCoordinator for the mini program (iOS `CYLSearchPageLoadCoordinator`, Android `CYLSearchPageLoadCoordinator.kt`).
// UNVERIFIED (static, not run in the WeChat developer tool). A mini program has no view objects: `container` is the page (or
// component) whose `setData` gets the values of the progress bar and the error page, and `scrollView` is the refresh target.
'use strict';

const { CYLSearchPageLoadState } = require('./CYLSearchPageLoadState');
const { CYLSearchLoadProgressHUD } = require('./CYLSearchLoadProgressHUD');
const { CYLSearchLoadErrorPage } = require('./CYLSearchLoadErrorPage');
const { CYLSearchView } = require('./CYLSearchView');

/**
 * UNVERIFIED (static, not run in the WeChat developer tool): drives what a page shows while it loads: the address field, the progress, the error page, pull to refresh.
 */
class CYLSearchPageLoadCoordinator {
  /**
   * UNVERIFIED (static, not run in the WeChat developer tool): a coordinator for the page `container` (its `setData` gets
   * `loadProgressVisible`, `loadProgressFraction`, `loadErrorShowing`, `loadErrorHint`, and for the field `searchBarText`,
   * `searchBarIsLoading`, `searchBarCanGoBack`, `searchBarCanGoForward`), with the refresh target and the address field.
   */
  constructor(container, scrollView, searchBarView) {
    /** UNVERIFIED (static, not run in the WeChat developer tool): the page whose `setData` gets the progress bar and error page values. */
    this.container = container;
    /** UNVERIFIED (static, not run in the WeChat developer tool): the refresh target (a `<cyl-search>` instance or a `CYLSearchView`), or undefined. */
    this.scrollView = scrollView;
    /** UNVERIFIED (static, not run in the WeChat developer tool): the state the views show: the phase, the address, the progress, the failure. */
    this.state = new CYLSearchPageLoadState();
    /** UNVERIFIED (static, not run in the WeChat developer tool): the progress bar values (`visible`, `fraction`), passed to `container.setData`. */
    this.progressHUD = new CYLSearchLoadProgressHUD(this.state, (hud) => this.setContainerData({
      loadProgressVisible: hud.visible,
      loadProgressFraction: hud.fraction,
    }));
    /** UNVERIFIED (static, not run in the WeChat developer tool): the error page model, shown while the load failed (`isShowing`). */
    this.errorPage = new CYLSearchLoadErrorPage(this.state, (page) => this.setContainerData({
      loadErrorShowing: page.isShowing,
      loadErrorHint: page.failureDescription || '',
    }));
    this.errorPage.retryHandler = () => {
      this.render();
      if (typeof this.retryHandler === 'function') this.retryHandler();
    };
    /** UNVERIFIED (static, not run in the WeChat developer tool): called by the error page's Retry and by `retry()`: load the failed address again here. */
    this.retryHandler = undefined;
    this.refreshHandlerValue = undefined;
    this.shownURL = undefined;
    this.sentBarValues = {};
    this.stopped = false;
    this.searchBarViewValue = undefined;
    this.searchBarView = searchBarView;
  }

  /** UNVERIFIED (static, not run in the WeChat developer tool): the address field, or undefined: its text follows the address, its `isLoading` the load. */
  get searchBarView() {
    return this.searchBarViewValue;
  }

  set searchBarView(bar) {
    if (this.stopped) return;
    if (this.searchBarViewValue) this.searchBarViewValue.unbindLoadState();
    this.searchBarViewValue = bar;
    if (bar) bar.bindLoadState(this.state);
    this.shownURL = undefined;
    this.render();
  }

  /** UNVERIFIED (static, not run in the WeChat developer tool): non-undefined adds pull to refresh to `scrollView`, undefined removes it; called on each pull. */
  get refreshHandler() {
    return this.refreshHandlerValue;
  }

  set refreshHandler(handler) {
    this.refreshHandlerValue = handler;
    if (!this.scrollView) return;
    CYLSearchView.setRefreshHandler(handler ? () => this.pulled() : undefined, this.scrollView);
  }

  /** UNVERIFIED (static, not run in the WeChat developer tool): a page starts to load, a reload too: the error page goes away, the field shows `url`, the progress starts. */
  pageStarted(url) {
    this.state.pageStarted(url);
    this.render();
  }

  /** UNVERIFIED (static, not run in the WeChat developer tool): the load progress, 0 to 1; ignored while the error page shows. */
  progressChanged(progress) {
    this.state.progressChanged(progress);
    this.render();
  }

  /** UNVERIFIED (static, not run in the WeChat developer tool): the load ended: the progress and the refresh indicator end; after `pageFailed` the error page stays. */
  pageFinished(url) {
    this.state.pageFinished(url);
    this.render();
  }

  /** UNVERIFIED (static, not run in the WeChat developer tool): the page could not be loaded: the error page shows `description`. */
  pageFailed(url, description) {
    this.state.pageFailed(url, description);
    this.render();
  }

  /** UNVERIFIED (static, not run in the WeChat developer tool): the page is gone: the progress, the error page and the refresh indicator go away. */
  pageLeft() {
    this.state.pageLeft();
    this.render();
  }

  /** UNVERIFIED (static, not run in the WeChat developer tool): the address changed without a new load (a redirect, Back): the field shows it, unless the person is editing. */
  addressChanged(url) {
    this.state.addressChanged(url);
    this.render();
  }

  /** UNVERIFIED (static, not run in the WeChat developer tool): whether the page can go back and forward: enables the field's back and forward buttons. */
  historyChanged(canGoBack, canGoForward) {
    if (this.stopped) return;
    const bar = this.searchBarView;
    if (!bar) return;
    bar.canGoBack = canGoBack;
    bar.canGoForward = canGoForward;
    this.sendBarValues();
  }

  /** UNVERIFIED (static, not run in the WeChat developer tool): what the Retry button does: the error page goes away, the loading state starts, `retryHandler` is called. */
  retry() {
    if (this.stopped) return;
    this.state.retryStarted();
    this.render();
    if (typeof this.retryHandler === 'function') this.retryHandler();
  }

  /** UNVERIFIED (static, not run in the WeChat developer tool): shows the refresh indicator of `scrollView` and calls `refreshHandler`, like a pull. */
  beginRefreshing() {
    if (this.stopped) return;
    if (this.scrollView) CYLSearchView.beginRefreshing(this.scrollView);
  }

  /**
   * Compiled and unit tested, not run in the WeChat developer tool: ends the coordinator before its page does (iOS does it
   * in `deinit`): the progress and the error page stop, and the refresh handler this coordinator installed is removed.
   */
  stop() {
    // Also after an earlier stop(): a handler set since then goes too.
    if (this.refreshHandlerValue) this.refreshHandler = undefined;
    if (this.stopped) return;
    // The page is left first: the error page hides and the field leaves its loading state.
    this.state.pageLeft();
    this.render();
    this.stopped = true;
    this.progressHUD.stop();
    this.errorPage.stop();
    if (this.searchBarViewValue) this.searchBarViewValue.unbindLoadState();
  }

  pulled() {
    if (this.stopped) return;
    this.state.refreshStarted();
    this.render();
    if (typeof this.refreshHandlerValue === 'function') this.refreshHandlerValue();
  }

  setContainerData(values) {
    if (this.container && typeof this.container.setData === 'function') this.container.setData(values);
  }

  // The field's text and the refresh indicator; the progress, the error page and the field's `isLoading` follow the state themselves.
  render() {
    if (this.stopped) return;
    const bar = this.searchBarView;
    const url = this.state.url;
    if (bar && url != null && url !== this.shownURL && !bar.isEditing) {
      this.shownURL = url;
      bar.text = url;
    }
    if (this.scrollView && !this.state.isRefreshing && CYLSearchView.isRefreshing(this.scrollView)) {
      CYLSearchView.endRefreshing(this.scrollView);
    }
    this.sendBarValues();
  }

  // The field is a plain model: the page draws these. Only a changed value is sent, so that an event of the load does not
  // put an old text back over what the person typed.
  sendBarValues() {
    const bar = this.searchBarView;
    if (!bar) return;
    const values = {
      searchBarText: bar.text,
      searchBarIsLoading: bar.isLoading,
      searchBarCanGoBack: bar.canGoBack,
      searchBarCanGoForward: bar.canGoForward,
    };
    const changed = {};
    Object.keys(values).forEach((key) => {
      if (values[key] !== this.sentBarValues[key]) changed[key] = values[key];
    });
    this.sentBarValues = values;
    if (Object.keys(changed).length) this.setContainerData(changed);
  }
}

module.exports = { CYLSearchPageLoadCoordinator };
