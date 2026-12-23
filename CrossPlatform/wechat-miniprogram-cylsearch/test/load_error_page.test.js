// the error page model and the page lifecycle's deterministic part, case by case like the HarmonyOS tests.
'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const { CYLSearchPageLoadState, CYLSearchPageLoadPhase, CYLSearchLoadErrorPage, CYLSearchPageLifecycle } = require('../src/index');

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

test('cancelling one teardown of a page leaves the other teardown registered', () => {
  const registrations = [];
  const unregistered = [];
  const original = global.FinalizationRegistry;
  global.FinalizationRegistry = class {
    register(target, held, token) { registrations.push({ held, token }); }
    unregister(token) { unregistered.push(token); }
  };
  try {
    // A fresh module instance, so the registry is created from the fake.
    const modulePath = require.resolve('../src/core/CYLSearchPageLifecycle.js');
    delete require.cache[modulePath];
    const { CYLSearchPageLifecycle: Lifecycle } = require(modulePath);
    const page = {};
    let calls = 0;
    const first = Lifecycle.onPageDealloc(page, () => { calls += 1; });
    const second = Lifecycle.onPageDealloc(page, () => { calls += 10; });
    assert.equal(registrations.length, 2);
    assert.notEqual(registrations[0].token, registrations[1].token, 'one token per teardown');
    assert.equal(Lifecycle.cancelTeardown(page, first), true);
    assert.deepEqual(unregistered, [registrations[0].token], 'only the first registration is dropped');
    assert.equal(Lifecycle.runPending(second), true);
    assert.equal(calls, 10);
  } finally {
    global.FinalizationRegistry = original;
  }
});

test('without FinalizationRegistry the teardown is kept nowhere and cancel reports false', () => {
  const original = global.FinalizationRegistry;
  delete global.FinalizationRegistry;
  try {
    const modulePath = require.resolve('../src/core/CYLSearchPageLifecycle.js');
    delete require.cache[modulePath];
    const { CYLSearchPageLifecycle: Lifecycle } = require(modulePath);
    const page = {};
    const id = Lifecycle.onPageDealloc(page, () => { throw new Error('must not run'); });
    assert.equal(Lifecycle.runPending(id), false);
    assert.equal(Lifecycle.cancelTeardown(page, id), false);
  } finally {
    global.FinalizationRegistry = original;
  }
});

test('collecting the page runs its teardown once', async () => {
  require('node:v8').setFlagsFromString('--expose-gc');
  const collect = require('node:vm').runInNewContext('gc');
  let calls = 0;
  // The page is only reachable inside this function, so a collection can take it.
  (() => { CYLSearchPageLifecycle.onPageDealloc({}, () => { calls += 1; }); })();
  for (let attempt = 0; attempt < 50 && calls === 0; attempt += 1) {
    collect();
    await new Promise((resolve) => setTimeout(resolve, 10));
  }
  assert.equal(calls, 1);
});

test('the failure text and address are set before an observer sees the failed phase', () => {
  const state = new CYLSearchPageLoadState();
  let seen = null;
  state.addChangeObserver((s) => {
    if (s.phase === CYLSearchPageLoadPhase.Failed) seen = [s.failureDescription, s.url];
  });
  state.pageFailed('https://a.b/', 'offline');
  assert.deepEqual(seen, ['offline', 'https://a.b/']);
});

test('a second failure redraws the error page with its text', () => {
  const { CYLSearchPageLoadState, CYLSearchLoadErrorPage } = require('../src/index');
  const state = new CYLSearchPageLoadState();
  const seen = [];
  new CYLSearchLoadErrorPage(state, (page) => seen.push(page.failureDescription));
  state.pageFailed('https://a.b/', 'first');
  state.pageFailed('https://a.b/', 'second');
  state.pageFailed('https://a.b/', 'second');
  assert.deepEqual(seen, ['first', 'second']);
});
