'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const {
  CYLSearchIconEngines, CYLSearchLoadProgressHUD, CYLSearchPageLoadState, CYLSearchURLCompletion,
} = require('../src');
const { CYLSearchBarView, CYLSearchBarCancelButtonStyle } = require('../src/core/CYLSearchBarView');
const { CYLSearchView } = require('../src/core/CYLSearchView');

test('resolves the preferred engine or the only loaded one', () => {
  assert.equal(CYLSearchIconEngines.resolve('Rive', ['GIF', 'Rive']), 'Rive');
  assert.equal(CYLSearchIconEngines.resolve('Lottie', ['GIF']), undefined);
  assert.equal(CYLSearchIconEngines.resolve('', ['GIF', 'Lottie']), 'Lottie');
  assert.equal(CYLSearchIconEngines.resolve(undefined, ['GIF', 'Lottie', 'Rive']), undefined);
  CYLSearchIconEngines.setRegisteredEngines(['rive']);
  assert.deepEqual(CYLSearchIconEngines.available(), ['GIF', 'Rive']);
  assert.equal(CYLSearchIconEngines.fileOf('PAG'), undefined);
  CYLSearchIconEngines.setRegisteredEngines([]);
});

test('observers hear changes only and the HUD follows the state', () => {
  const state = new CYLSearchPageLoadState();
  const seen = [];
  const token = state.addChangeObserver((s) => seen.push(`${s.phase}:${s.progress}`));
  const hud = new CYLSearchLoadProgressHUD(state);
  state.pageStarted('https://a.b/');
  state.progressChanged(0.5);
  state.progressChanged(0.5);
  assert.deepEqual(seen, ['Loading:0', 'Loading:0.5']);
  assert.equal(hud.visible, true);
  assert.equal(hud.fraction, 0.5);
  state.removeChangeObserver(token);
  state.pageFinished(null);
  assert.equal(seen.length, 2);
  assert.equal(hud.visible, false);
  hud.stop();
});

test('a submitted text that is no address is searched', () => {
  assert.equal(CYLSearchURLCompletion.address('  '), '');
  assert.equal(CYLSearchURLCompletion.address('example.com'), 'https://example.com');
  assert.equal(CYLSearchURLCompletion.address('hello world'), 'https://www.google.com/search?q=hello%20world');
  assert.equal(CYLSearchURLCompletion.address("it's", 'https://x.y/?q={query}'), 'https://x.y/?q=it%27s');
  assert.equal(CYLSearchURLCompletion.completedURL('localhost:8080'), 'http://localhost:8080');
});

test('the bar follows a load state and builds its address', () => {
  const bar = new CYLSearchBarView();
  const state = new CYLSearchPageLoadState();
  bar.bindLoadState(state);
  state.pageStarted('https://a.b/');
  state.progressChanged(0.25);
  assert.equal(bar.isLoading, true);
  assert.equal(bar.searchIconLoadProgress, 0.25);
  state.pageFinished(null);
  assert.equal(bar.isLoading, false);
  bar.unbindLoadState();
  bar.text = 'swift ui';
  assert.equal(bar.submittedAddress(), 'https://www.google.com/search?q=swift%20ui');
  assert.equal(bar.cancelButtonStyle, CYLSearchBarCancelButtonStyle.text);
  assert.ok(CYLSearchBarView.defaultSearchIcon);
});

test('the copied text tag leads the tags of an empty field', () => {
  const view = new CYLSearchView();
  view.suggestionStyle = 'tags';
  view.showsCopiedTextTag = true;
  view.copiedText = '  pasted ';
  assert.equal(view.copiedTagShown, true);
  assert.equal(view.suggestionTagTitles()[0], 'Text that you copied');
  view.showsCopiedTextTag = false;
  assert.equal(view.copiedTagShown, false);
});
