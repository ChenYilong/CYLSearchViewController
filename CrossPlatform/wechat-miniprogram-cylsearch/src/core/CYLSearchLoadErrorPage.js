// CYLSearchLoadErrorPage for the mini program: the error page of a page that failed to load (iOS `CYLSearchLoadErrorPage`).
// UNVERIFIED (static, not run in WeChat DevTools). It follows a `CYLSearchPageLoadState` and says whether the page draws its
// error page; the Retry action leaves the failure at once (`retryStarted()`), then calls `retryHandler`, where the app reloads.
'use strict';

class CYLSearchLoadErrorPage {
  /** Called after the Retry action started the retry; the app reloads the page here. */
  retryHandler = undefined;

  /** The scenario of a failed load, by the name of a `cyl-placeholder` style (iOS `scenario`); set it before the failure. */
  scenario = 'empty';

  isShowing = false;

  /** `onChange(page)` runs after `isShowing` changed, for the page's `setData`. */
  constructor(state, onChange) {
    this.onChange = onChange;
    this.state = state;
    this.token = -1;
    if (state) this.bind(state);
  }

  /** Follows `state`; a second call replaces the first. */
  bind(state) {
    this.stop();
    this.state = state;
    const apply = (value) => {
      const showing = Boolean(value.showsFailure);
      // Also a second failure while the page shows: its text changed.
      const description = showing ? value.failureDescription : undefined;
      const changed = showing !== this.isShowing || description !== this.shownDescription;
      this.isShowing = showing;
      this.shownDescription = description;
      if (changed && typeof this.onChange === 'function') this.onChange(this);
    };
    this.token = state.addChangeObserver(apply);
    apply(state);
  }

  /** The description of the failure, a hint above the Retry button; else undefined. */
  get failureDescription() {
    return this.state && this.isShowing ? this.state.failureDescription || undefined : undefined;
  }

  /** The Retry action: the state leaves the failure, then `retryHandler` runs. Nothing happens while no error page shows. */
  retry() {
    if (!this.state || !this.isShowing) return;
    this.state.retryStarted();
    if (typeof this.retryHandler === 'function') this.retryHandler();
  }

  /** Stops following the state and removes the error page. */
  stop() {
    if (this.state) this.state.removeChangeObserver(this.token);
    const changed = this.isShowing;
    this.state = undefined;
    this.token = -1;
    this.isShowing = false;
    if (changed && typeof this.onChange === 'function') this.onChange(this);
  }
}

module.exports = { CYLSearchLoadErrorPage };
