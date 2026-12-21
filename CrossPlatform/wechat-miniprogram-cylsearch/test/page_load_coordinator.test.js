// UNVERIFIED (static): the cases of the Android CYLSearchPageLoadCoordinatorTest and the iOS
// CYLSearchPageLoadCoordinatorTests, with stand-ins for the field and the refresh target.
'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const { CYLSearchPageLoadCoordinator, CYLSearchPageLoadState } = require('../src/index');

const page = 'https://example.com/';

function make() {
  const bar = { text: '', isLoading: false, canGoBack: true, canGoForward: true, isEditing: false };
  const target = {
    refreshHandler: undefined,
    isRefreshing: false,
    setRefreshHandler(handler) { this.refreshHandler = handler; },
    beginRefreshing() { this.isRefreshing = true; this.refreshHandler(); },
    endRefreshing() { this.isRefreshing = false; },
  };
  return { bar, target, coordinator: new CYLSearchPageLoadCoordinator(target, bar) };
}

test('a load drives the field and the progress together', () => {
  const { bar, coordinator } = make();
  coordinator.pageStarted(page);
  assert.equal(bar.text, page);
  assert.equal(bar.isLoading, true);
  assert.equal(coordinator.progressHUD.visible, true);
  coordinator.progressChanged(0.5);
  assert.equal(coordinator.progressHUD.fraction, 0.5);
  coordinator.pageFinished(page);
  assert.equal(bar.isLoading, false);
  assert.equal(coordinator.progressHUD.visible, false);
});

test('the field keeps what the person types and a submitted address', () => {
  const { bar, coordinator } = make();
  coordinator.pageStarted(page);
  coordinator.pageFinished(page);
  bar.text = 'https://example.com/slow';
  coordinator.progressChanged(0.1);
  assert.equal(bar.text, 'https://example.com/slow');
  bar.isEditing = true;
  bar.text = 'exam';
  coordinator.addressChanged('https://example.com/redirected');
  assert.equal(bar.text, 'exam');
});

test('retry calls the handler once on both paths', () => {
  const { coordinator } = make();
  let retries = 0;
  coordinator.retryHandler = () => { retries += 1; };
  coordinator.pageFailed(page, 'offline');
  assert.equal(coordinator.errorPage.isShowing, true);
  coordinator.errorPage.retry();
  assert.equal(retries, 1);
  assert.equal(coordinator.errorPage.isShowing, false);
  coordinator.pageFailed(page, 'offline');
  coordinator.retry();
  assert.equal(retries, 2);
  assert.equal(coordinator.state.isLoading, true);
});

test('leaving the page clears everything and keeps the text', () => {
  const { bar, coordinator } = make();
  coordinator.pageStarted(page);
  coordinator.pageFailed(page, 'refused');
  coordinator.pageLeft();
  assert.equal(coordinator.errorPage.isShowing, false);
  assert.equal(bar.isLoading, false);
  assert.equal(bar.text, page);
});

test('the history enables back and forward', () => {
  const { bar, coordinator } = make();
  coordinator.historyChanged(true, false);
  assert.equal(bar.canGoBack, true);
  assert.equal(bar.canGoForward, false);
});

test('a pull refreshes and the end of the load ends it', () => {
  const { target, coordinator } = make();
  let pulls = 0;
  coordinator.refreshHandler = () => { pulls += 1; };
  coordinator.beginRefreshing();
  assert.equal(pulls, 1);
  coordinator.pageStarted(page);
  assert.equal(coordinator.state.showsProgress, false);
  assert.equal(target.isRefreshing, true);
  coordinator.pageFinished(page);
  assert.equal(target.isRefreshing, false);
});

test('stop removes only a handler it installed', () => {
  const installed = make();
  installed.coordinator.refreshHandler = () => {};
  installed.coordinator.stop();
  assert.equal(installed.target.refreshHandler, undefined);
  const own = make();
  const handler = () => {};
  own.target.refreshHandler = handler;
  own.coordinator.stop();
  assert.equal(own.target.refreshHandler, handler);
});

test('it works without a field and without a scroll view', () => {
  const coordinator = new CYLSearchPageLoadCoordinator();
  coordinator.refreshHandler = () => {};
  coordinator.pageStarted(page);
  coordinator.historyChanged(true, true);
  coordinator.beginRefreshing();
  coordinator.pageFailed(page, null);
  assert.equal(coordinator.errorPage.isShowing, true);
  coordinator.pageLeft();
  assert.equal(coordinator.errorPage.isShowing, false);
});

test('the failure text is ready when the phase changes', () => {
  const state = new CYLSearchPageLoadState();
  let seen;
  state.addChangeObserver((value) => { seen = value.failureDescription; });
  state.pageFailed(page, 'offline');
  assert.equal(seen, 'offline');
});
