const test = require('node:test');
const assert = require('node:assert/strict');
const { CYLSearchBar } = require('../src/core/CYLSearchBar');
const { CYLSearchBarView } = require('../src/core/CYLSearchBarView');

test('wrapping a bar keeps the default look of the core', () => {
  const view = new CYLSearchBarView();
  const look = () => [view.searchBarStyle, view.navigationFieldStyle, view.fieldCornerRadius, view.fieldBackgroundColor, view.appearanceStyle];
  const before = look();
  const bar = new CYLSearchBar(view);
  assert.equal(bar.barView, view);
  assert.deepEqual(look(), before);
});
