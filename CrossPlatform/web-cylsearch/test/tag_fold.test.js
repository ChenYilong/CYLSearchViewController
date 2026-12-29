import test from 'node:test';
import assert from 'node:assert/strict';
import { CYLSearchTagFold } from '../src/core/CYLSearchTagFold.js';

test('tags that fit in the rows need no fold control', () => {
  assert.deepEqual(CYLSearchTagFold.fold([50, 50], 108, 8, 44, 1), { visibleCount: 2, needsFold: false });
  assert.deepEqual(CYLSearchTagFold.fold([], 100, 8, 44, 3), { visibleCount: 0, needsFold: false });
});

test('beyond the rows the last shown place is the fold control', () => {
  // Three rows of two; the seventh tag does not fit, so the control takes the sixth tag's place.
  assert.deepEqual(CYLSearchTagFold.fold(Array(7).fill(50), 108, 8, 44, 3), { visibleCount: 5, needsFold: true });
});

test('a tag wider than the list takes a row of its own', () => {
  assert.deepEqual(CYLSearchTagFold.fold([200, 50, 50], 100, 8, 44, 2), { visibleCount: 1, needsFold: true });
});
