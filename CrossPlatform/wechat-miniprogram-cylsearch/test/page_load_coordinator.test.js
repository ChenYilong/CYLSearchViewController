// The pure logic of CYLSearchPageLoadCoordinator, case by case like the iOS and Android coordinators.
'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const { CYLSearchPageLoadCoordinator, CYLSearchBarView } = require('../src/index');

function make() {
  const container = { data: {}, setData(values) { Object.assign(this.data, values); } };
  const bar = new CYLSearchBarView();
  const target = { refreshHandler: undefined, refreshing: false, isRefreshing: false, beginRefreshing() { this.refreshHandler(); }, endRefreshing() { this.isRefreshing = false; } };
  return { container, bar, target, coordinator: new CYLSearchPageLoadCoordinator(container, target, bar) };
}

test('a load drives the field, the progress and the error page', () => {
  const { container, bar, coordinator } = make();
  coordinator.pageStarted('https://a.b/');
  assert.equal(bar.isLoading, true);
  assert.equal(bar.text, 'https://a.b/');
  coordinator.progressChanged(0.5);
  assert.deepEqual([container.data.loadProgressVisible, container.data.loadProgressFraction], [true, 0.5]);
  coordinator.pageFailed('https://a.b/', 'offline');
  assert.deepEqual([container.data.loadErrorShowing, container.data.loadErrorHint], [true, 'offline']);
  assert.equal(bar.isLoading, false);
  coordinator.pageLeft();
  assert.equal(container.data.loadErrorShowing, false);
});

test('the field keeps what the person is typing', () => {
  const { bar, coordinator } = make();
  bar.isEditing = true;
  coordinator.addressChanged('https://c.d/');
  assert.equal(bar.text, '');
});

test('retry starts the loading state, then calls the handler', () => {
  const { container, coordinator } = make();
  const seen = [];
  coordinator.retryHandler = () => seen.push(coordinator.state.phase);
  coordinator.pageFailed('https://a.b/', null);
  coordinator.errorPage.retry();
  coordinator.retry();
  assert.deepEqual(seen, ['Loading', 'Loading']);
  assert.equal(container.data.loadErrorShowing, false);
});

test('history reaches the field; refresh ends with the load', () => {
  const { bar, target, coordinator } = make();
  coordinator.historyChanged(false, true);
  assert.deepEqual([bar.canGoBack, bar.canGoForward], [false, true]);
  const pulls = [];
  coordinator.refreshHandler = () => pulls.push(1);
  assert.equal(typeof target.refreshHandler, 'function');
  coordinator.beginRefreshing();
  assert.equal(pulls.length, 1);
  assert.equal(coordinator.state.isRefreshing, true);
  target.isRefreshing = true;
  coordinator.pageFinished(null);
  assert.equal(target.isRefreshing, false);
  coordinator.refreshHandler = undefined;
  assert.equal(target.refreshHandler, undefined);
});

test('the page hears of the field, and only of what changed', () => {
  const sent = [];
  const bar = new CYLSearchBarView();
  const coordinator = new CYLSearchPageLoadCoordinator({ setData: (values) => sent.push(values) }, undefined, bar);
  sent.length = 0;
  coordinator.addressChanged('https://a.b/');
  assert.deepEqual(sent, [{ searchBarText: 'https://a.b/' }]);
  coordinator.historyChanged(false, false);
  assert.deepEqual(sent[1], { searchBarCanGoBack: false, searchBarCanGoForward: false });
});

test('a submitted address stays until its page starts, and pageLeft keeps the text', () => {
  const { bar, coordinator } = make();
  coordinator.pageStarted('https://a.b/');
  coordinator.pageFinished('https://a.b/');
  bar.text = 'https://next/';
  coordinator.progressChanged(0.1);
  assert.equal(bar.text, 'https://next/');
  coordinator.pageLeft();
  assert.equal(bar.text, 'https://next/');
});

test('it works without a field and without a scroll view', () => {
  const coordinator = new CYLSearchPageLoadCoordinator({ setData() {} });
  coordinator.refreshHandler = () => {};
  coordinator.pageStarted('https://a.b/');
  coordinator.historyChanged(false, false);
  coordinator.beginRefreshing();
  coordinator.pageFinished('https://a.b/');
  assert.equal(coordinator.state.phase, 'Finished');
});

test('stop removes only a handler it installed', () => {
  const { target, coordinator } = make();
  const other = () => {};
  target.refreshHandler = other;
  coordinator.stop();
  assert.equal(target.refreshHandler, other);
  // A handler set after stop() is ignored.
  coordinator.refreshHandler = () => {};
  assert.equal(target.refreshHandler, other);
});

test('stop removes the handler it installed', () => {
  const { target, coordinator } = make();
  coordinator.refreshHandler = () => {};
  coordinator.stop();
  assert.equal(target.refreshHandler, undefined);
  coordinator.refreshHandler = () => {};
  assert.equal(target.refreshHandler, undefined);
});

test('after stop() a failed page is hidden and later events reach nothing', () => {
  const sent = [];
  const bar = new CYLSearchBarView();
  const coordinator = new CYLSearchPageLoadCoordinator({ setData: (values) => sent.push(values) }, undefined, bar);
  coordinator.pageFailed('https://a.b/', 'offline');
  coordinator.stop();
  assert.equal(coordinator.errorPage.isShowing, false);
  sent.length = 0;
  coordinator.pageStarted('https://c.d/');
  coordinator.historyChanged(false, false);
  coordinator.retry();
  assert.deepEqual(sent, []);
  assert.equal(bar.isLoading, false);
  assert.equal(bar.text, 'https://a.b/');
});
