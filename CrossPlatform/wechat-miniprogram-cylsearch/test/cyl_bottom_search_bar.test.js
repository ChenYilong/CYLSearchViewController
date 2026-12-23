// The bottom search bar (bottomSearchBarStyle): its place above the keyboard or the page's bottom, its template and the
// demo's rows. The component itself on a device is not covered here.
const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { cylSearchBottomBarOffset } = require('../src/core/CYLSearchBarView');
const { cylBottomDemoRows } = require('../example/miniprogram/utils/cyl_demo_bottom_bar');

const read = (file) => fs.readFileSync(path.join(__dirname, '..', 'src', 'cyl-search-bar', file), 'utf8');

test('16 above the bottom inset at rest, 8 above the keyboard while it is up', () => {
  assert.equal(cylSearchBottomBarOffset(0, 34), 50);
  assert.equal(cylSearchBottomBarOffset(300, 84), 308);
  // A floating tab bar asks for its own resting gap; the keyboard gap stays.
  assert.equal(cylSearchBottomBarOffset(0, 83, 21), 104);
  assert.equal(cylSearchBottomBarOffset(300, 83, 21), 308);
});

test('the template fixes the bar, hides the leading button while searching and keeps the page still', () => {
  const wxml = read('index.wxml');
  assert.match(wxml, /cyl-bar-bottom/);
  assert.match(wxml, /adjust-position="\{\{!pinsToKeyboard && !bottomSearchBarStyle\}\}"/);
  assert.match(wxml, /class="cyl-navigation-image"/);
  assert.match(read('index.wxss'), /\.cyl-bar-bottom \{ position: fixed/);
});

test('the default bar is not the bottom one', () => {
  assert.match(read('index.js'), /bottomSearchBarStyle: \{ type: Boolean, value: false \}/);
});

test('the demo rows filter and reverse', () => {
  assert.equal(cylBottomDemoRows('Row ', '', false).length, 30);
  assert.deepEqual(cylBottomDemoRows('Row ', 'row 3', true), ['Row 30', 'Row 3']);
});

test('a keyboard lower than the resting place leaves the bar there', () => {
  assert.equal(cylSearchBottomBarOffset(55, 83, 21), 104);
});

test('the room above the tab bar, by style and safe area', () => {
  const { cylBottomSearchBarRoom } = require('../src/core/cyl-bottom-tab-bar');
  assert.deepEqual(cylBottomSearchBarRoom('liquidGlass', 0), { bottomInset: 70, bottomRestingGap: 21, bottomSideInset: 21 });
  assert.equal(cylBottomSearchBarRoom('liquidGlass', 34).bottomInset, 83);
  assert.deepEqual(cylBottomSearchBarRoom('flatDesign', 34), { bottomInset: 82, bottomRestingGap: 16, bottomSideInset: 12 });
  assert.equal(cylBottomSearchBarRoom('flatDesign', 0).bottomInset, 48);
  assert.equal(cylBottomSearchBarRoom(undefined, 34).bottomInset, 34);
});
