// CYLSearchPageLoadState.kt for the mini program: the state machine of a page load, without views. The events keep the
// names of the Android `CYLSearchPageLoadCoordinator` (pageStarted, progressChanged, pageFinished, pageFailed, pageLeft,
// addressChanged, refreshStarted, retryStarted); a page (a `<web-view>` bindload / binderror) reports them.
'use strict';

const CYLSearchPageLoadPhase = Object.freeze({
  Idle: 'Idle',
  Loading: 'Loading',
  Finished: 'Finished',
  Failed: 'Failed',
});

class CYLSearchPageLoadState {
  observers = [];

  nextToken = 1;

  constructor() {
    this.pageLeft();
  }

  /** Where the load stands (a `CYLSearchPageLoadPhase` value). */
  get phase() { return this.phaseValue; }

  /** The load progress, 0 to 1. */
  get progress() { return this.progressValue; }

  /**
   * Calls `handler(state)` after `phase` or `progress` changed, or a second failure replaced the text or address (iOS `addChangeObserver(_:)`); any number of observers.
   * Returns the token for `removeChangeObserver`.
   */
  addChangeObserver(handler) {
    const token = this.nextToken;
    this.nextToken += 1;
    this.observers.push({ token, handler });
    return token;
  }

  /** Stops the calls of the observer that `addChangeObserver` returned `token` for. */
  removeChangeObserver(token) {
    this.observers = this.observers.filter((entry) => entry.token !== token);
  }

  setPhase(value) {
    const changed = this.phaseValue !== value;
    this.phaseValue = value;
    if (changed) this.notifyObservers();
  }

  setProgress(value) {
    const changed = this.progressValue !== value;
    this.progressValue = value;
    if (changed) this.notifyObservers();
  }

  // A copy: an observer may add or remove observers while it is called.
  notifyObservers() {
    this.observers.slice().forEach((entry) => entry.handler(this));
  }

  /** Whether the field shows its stop button: a page is loading. */
  get isLoading() { return this.phase === CYLSearchPageLoadPhase.Loading; }

  /** Whether the progress shows: loading, not at the end yet, and no pull to refresh shows its own indicator. */
  get showsProgress() { return this.isLoading && !this.isRefreshing && this.progress < 1; }

  /** Whether the error page shows. */
  get showsFailure() { return this.phase === CYLSearchPageLoadPhase.Failed; }

  pageStarted(url) {
    const keepsFailure = this.phase === CYLSearchPageLoadPhase.Failed && url != null && url === this.failedBeforeStart;
    this.failedBeforeStart = null;
    this.startReported = true;
    if (keepsFailure) return;
    if (this.phase !== CYLSearchPageLoadPhase.Loading) this.setProgress(0);
    this.setPhase(CYLSearchPageLoadPhase.Loading);
    this.failureDescription = null;
    if (url != null) this.url = url;
  }

  progressChanged(progress) {
    if (this.phase === CYLSearchPageLoadPhase.Failed) return;
    const value = Number.isNaN(progress) ? 0 : Math.min(1, Math.max(0, progress));
    if (value < 1 && this.phase !== CYLSearchPageLoadPhase.Loading) {
      this.setPhase(CYLSearchPageLoadPhase.Loading);
      this.startReported = false;
    }
    if (this.phase === CYLSearchPageLoadPhase.Loading) this.setProgress(value);
  }

  pageFinished(url) {
    this.failedBeforeStart = null;
    this.startReported = false;
    this.isRefreshing = false;
    if (this.phase === CYLSearchPageLoadPhase.Failed) return;
    this.setPhase(CYLSearchPageLoadPhase.Finished);
    this.setProgress(1);
    if (url != null) this.url = url;
  }

  pageFailed(url, description) {
    // A second failure changes no phase, so the observers are told here.
    const replaced = this.phase === CYLSearchPageLoadPhase.Failed &&
      (this.failureDescription !== description || (url != null && url !== this.url));
    this.failedBeforeStart = this.startReported && (url == null || url === this.url) ? null : url ?? null;
    this.startReported = false;
    this.isRefreshing = false;
    // The text and the address first: an observer called by the phase change reads both (as on iOS).
    this.failureDescription = description == null ? null : description;
    if (url != null) this.url = url;
    this.setPhase(CYLSearchPageLoadPhase.Failed);
    if (replaced) {
      this.notifyObservers();
    }
  }

  pageLeft() {
    this.setPhase(CYLSearchPageLoadPhase.Idle);
    this.url = null;
    this.setProgress(0);
    this.failureDescription = null;
    this.isRefreshing = false;
    this.startReported = false;
    this.failedBeforeStart = null;
  }

  addressChanged(url) {
    if (url != null) this.url = url;
  }

  refreshStarted() {
    this.isRefreshing = true;
    this.failedBeforeStart = null;
  }

  retryStarted() {
    this.setPhase(CYLSearchPageLoadPhase.Loading);
    this.setProgress(0);
    this.failureDescription = null;
    this.failedBeforeStart = null;
    this.startReported = false;
  }
}

module.exports = { CYLSearchPageLoadPhase, CYLSearchPageLoadState };
