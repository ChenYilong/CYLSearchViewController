import test from 'node:test';
import assert from 'node:assert/strict';
import { CYLSearchPageLoadPhase, CYLSearchPageLoadState } from '../src/core/CYLSearchPageLoadState.js';

test('a load runs from idle through loading to finished', () => {
  const state = new CYLSearchPageLoadState();
  const phases = [];
  state.addChangeObserver(() => phases.push(state.phase));
  assert.equal(state.phase, CYLSearchPageLoadPhase.Idle);
  state.pageStarted('a');
  state.progressChanged(0.5);
  assert.equal(state.showsProgress, true);
  state.pageFinished('a');
  assert.equal(state.phase, CYLSearchPageLoadPhase.Finished);
  assert.equal(state.progress, 1);
  assert.equal(state.isLoading, false);
  assert.ok(phases.includes(CYLSearchPageLoadPhase.Loading));
});

test('a failure stays after the load ends, and a retry loads again', () => {
  const state = new CYLSearchPageLoadState();
  state.pageStarted('a');
  state.pageFailed('a', 'offline');
  state.pageFinished('a');
  assert.equal(state.showsFailure, true);
  state.retryStarted();
  assert.equal(state.isLoading, true);
  assert.equal(state.progress, 0);
});

test('leaving the page resets it, and a removed observer is not called', () => {
  const state = new CYLSearchPageLoadState();
  let calls = 0;
  const token = state.addChangeObserver(() => { calls += 1; });
  state.pageStarted('a');
  state.removeChangeObserver(token);
  const before = calls;
  state.pageLeft();
  assert.equal(state.phase, CYLSearchPageLoadPhase.Idle);
  assert.equal(state.url, null);
  assert.equal(calls, before);
});
