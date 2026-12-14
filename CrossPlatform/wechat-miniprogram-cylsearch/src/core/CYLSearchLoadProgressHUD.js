// CYLSearchLoadProgressHUD for the mini program: the progress bar of a page load (iOS `CYLSearchLoadProgressHUD`). It
// follows a `CYLSearchPageLoadState` and says whether the bar shows and how far it is; the page draws a bar from it.
'use strict';

/**
 * Follows a `CYLSearchPageLoadState`: `visible` (loading, not at the end, no pull to refresh) and `fraction` (0 to 1);
 * `onChange(hud)` runs after each change, for the page's `setData`.
 */
class CYLSearchLoadProgressHUD {
  constructor(state, onChange) {
    this.visible = false;
    this.fraction = 0;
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
      this.visible = value.showsProgress;
      this.fraction = value.progress;
      if (typeof this.onChange === 'function') this.onChange(this);
    };
    this.token = state.addChangeObserver(apply);
    apply(state);
  }

  /** Stops following the state and hides the bar. */
  stop() {
    if (this.state) this.state.removeChangeObserver(this.token);
    this.state = undefined;
    this.token = -1;
    this.visible = false;
    this.fraction = 0;
    if (typeof this.onChange === 'function') this.onChange(this);
  }
}

module.exports = { CYLSearchLoadProgressHUD };
