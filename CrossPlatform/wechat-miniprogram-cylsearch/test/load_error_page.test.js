// UNVERIFIED (static): the error page model and the page lifecycle's deterministic part, case by case like the HarmonyOS tests.
'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const { CYLSearchPageLoadState, CYLSearchLoadErrorPage, CYLSearchPageLifecycle } = require('../src/index');

test('the error page shows only while the load has failed', () => {
  const state = new CYLSearchPageLoadState();
  const page = new CYLSearchLoadErrorPage(state);
  assert.equal(page.isShowing, false);
  state.pageStarted('https://a.b/');
  state.pageFailed('https://a.b/', 'offline');
  assert.equal(page.isShowing, true);
  assert.equal(page.failureDescription, 'offline');
  state.pageStarted('https://c.d/');
  assert.equal(page.isShowing, false);
});

test('retry leaves the failure, then calls the handler', () => {
  const state = new CYLSearchPageLoadState();
  const page = new CYLSearchLoadErrorPage(state);
  const seen = [];
  page.retryHandler = () => seen.push(state.phase);
  page.retry();
  assert.deepEqual(seen, []);
  state.pageFailed('https://a.b/', null);
  page.retry();
  assert.deepEqual(seen, ['Loading']);
});

test('stop follows the state no more', () => {
  const state = new CYLSearchPageLoadState();
  const page = new CYLSearchLoadErrorPage(state);
  page.stop();
  state.pageFailed(null, null);
  assert.equal(page.isShowing, false);
});

test('the page lifecycle runs a teardown at most once and cancels', () => {
  let calls = 0;
  const target = {};
  const id = CYLSearchPageLifecycle.onPageDealloc(target, () => { calls += 1; });
  assert.equal(CYLSearchPageLifecycle.runPending(id), true);
  assert.equal(CYLSearchPageLifecycle.runPending(id), false);
  assert.equal(CYLSearchPageLifecycle.cancelTeardown(target, id), false);
  const other = {};
  const id2 = CYLSearchPageLifecycle.onPageDealloc(other, () => { calls += 10; });
  assert.equal(CYLSearchPageLifecycle.cancelTeardown(other, id2), true);
  assert.equal(CYLSearchPageLifecycle.runPending(id2), false);
  assert.equal(calls, 1);
});
