import test from 'node:test';
import assert from 'node:assert/strict';
import { CYLSearchBarState } from '../src/core/CYLSearchBarState.js';

test('at rest the round button leads and no close button shows', () => {
  const state = new CYLSearchBarState();
  state.hasNavigationButton = true;
  assert.equal(state.showsNavigationButton, true);
  assert.equal(state.showsCloseButton, false);
});

test('focus or a query swaps the round button for the close button', () => {
  for (const change of [{ focused: true }, { value: 'a' }]) {
    const state = Object.assign(new CYLSearchBarState(), { hasNavigationButton: true }, change);
    assert.equal(state.showsNavigationButton, false);
    assert.equal(state.showsCloseButton, true);
  }
});

test('a bar without a round button never shows one', () => {
  assert.equal(new CYLSearchBarState().showsNavigationButton, false);
});

test('background-style is flat or, by default, liquid glass', () => {
  assert.equal(CYLSearchBarState.backgroundStyle('flat'), 'flat');
  assert.equal(CYLSearchBarState.backgroundStyle('FLAT'), 'flat');
  for (const value of ['liquidGlass', 'liquidglass', null, undefined, 'other']) {
    assert.equal(CYLSearchBarState.backgroundStyle(value), 'liquidGlass');
  }
});

test('the keyboard inset is what the visual viewport lost at the bottom, not a pinch zoom', () => {
  assert.equal(CYLSearchBarState.keyboardInset(844, 844, 0), 0);
  assert.equal(CYLSearchBarState.keyboardInset(844, 508, 0), 336);
  assert.equal(CYLSearchBarState.keyboardInset(844, 508, 100), 236);
  assert.equal(CYLSearchBarState.keyboardInset(844, 422, 0, 2), 0);
});

test('the page is held where it was on focus, within what is left of it', () => {
  assert.equal(CYLSearchBarState.restScrollY(300, 1800, 714), 300);
  assert.equal(CYLSearchBarState.restScrollY(900, 852, 714), 138);
  assert.equal(CYLSearchBarState.restScrollY(900, 714, 714), 0);
});

test('the keyboard is up also when a panned page reads no inset', () => {
  assert.equal(CYLSearchBarState.keyboardShown(337, true, 714, 377), true);
  assert.equal(CYLSearchBarState.keyboardShown(0, true, 714, 307), true);
  assert.equal(CYLSearchBarState.keyboardShown(0, true, 714, 712), false);
  assert.equal(CYLSearchBarState.keyboardShown(0, false, 714, 307), false);
  assert.equal(CYLSearchBarState.keyboardShown(0, true, 714, 357, 2), false);
});

test('a swipe past the page end with the keyboard up is scrolled back, nothing else is', () => {
  assert.equal(CYLSearchBarState.overscrollBack(416, 714, 298, 298, 377), 337);
  assert.equal(CYLSearchBarState.overscrollBack(337, 714, 377, 377, 377), undefined);
  assert.equal(CYLSearchBarState.overscrollBack(200, 714, 514, 377, 377), undefined);
  assert.equal(CYLSearchBarState.overscrollBack(0, 714, 714, 340, 377), undefined);
});

test('an offset that only repeats the scroll does not count (a panned iOS Safari)', () => {
  assert.equal(CYLSearchBarState.keyboardInset(632, 377, 83, 1, 83), 255);
  assert.equal(CYLSearchBarState.keyboardInset(377, 377, 337, 1, 337), 0);
  assert.equal(CYLSearchBarState.keyboardInset(844, 508, 100, 1, 0), 236);
});
