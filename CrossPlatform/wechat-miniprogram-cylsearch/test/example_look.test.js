// The example's look (docs/instructions/example-demos.md rules 11-14): one switch for the tab bar and the tag lists,
// the two color backdrop with two waves, in light and dark.
const test = require('node:test');
const assert = require('node:assert');
const fs = require('node:fs');
const path = require('node:path');

const root = path.join(__dirname, '..', 'example', 'miniprogram');
const look = require(path.join(root, 'utils', 'cyl_demo_appearance'));
const { CYLSearchTagListStyle } = require(path.join(root, 'components', 'core', 'CYLSearchTagListStyle'));
const read = (name) => fs.readFileSync(path.join(root, name), 'utf8');

test('one switch makes the tab bar and the tag lists flat and back, and keeps the choice', () => {
  const store = {};
  global.wx = { getStorageSync: (key) => store[key], setStorageSync: (key, value) => { store[key] = value; } };
  try {
    assert.strictEqual(look.cylDemoTagListStyle(), 'liquidGlass');
    assert.strictEqual(look.cylDemoTabBarStyle(), 'liquidGlass');
    look.cylSetDemoFlatStyle(true);
    assert.strictEqual(store[look.CYL_DEMO_FLAT_STYLE_KEY], true);
    assert.strictEqual(look.cylDemoTagListStyle(), 'flat');
    assert.strictEqual(look.cylDemoTabBarStyle(), 'flatDesign');
    assert.strictEqual(CYLSearchTagListStyle.tagBackgroundStyle, 'flat');
    look.cylSetDemoFlatStyle(false);
    assert.strictEqual(look.cylDemoTabBarStyle(), 'liquidGlass');
    assert.strictEqual(CYLSearchTagListStyle.tagBackgroundStyle, 'liquidGlass');
  } finally {
    delete global.wx;
  }
});

test('the backdrop has the light and dark gradients and two waves moving in opposite directions', () => {
  const wxss = read('demo-components/cyl-demo-backdrop/index.wxss');
  assert.match(wxss, /linear-gradient\(to bottom right, #a6ffe8, #b8b8c9\)/);
  assert.match(wxss, /prefers-color-scheme: dark[\s\S]*linear-gradient\(to bottom right, #00033f, #005b6b\)/);
  assert.match(wxss, /\.cyl-wave-1 \{ top: calc\(60% - 22px\); animation: cyl-wave-left 9s linear infinite; \}/);
  assert.match(wxss, /\.cyl-wave-2 \{ top: calc\(72% - 28px\); animation: cyl-wave-right 14s linear infinite; \}/);
  assert.match(wxss, /prefers-reduced-motion: reduce[\s\S]*animation: none/);
});

test('every page behind the tab bar shows the backdrop and the Examples page has the style button', () => {
  for (const name of ['pages/examples', 'pages/ports', 'pages/styles', 'pages/search', 'pages/discover', 'pages/discoverSearch']) {
    assert.match(read(`${name}/index.wxml`), /<cyl-demo-backdrop \/>/, name);
  }
  assert.match(read('pages/examples/index.wxml'), /id="CYLDemoStyleButton"/);
});
