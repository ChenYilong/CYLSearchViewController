// The back and forward buttons of the URL (navigation field) bar: showsBackForwardButtons, canGoBack / canGoForward,
// the Flat and LiquidGlass looks, and the delegate callbacks (same API as the Android CYLSearchBarView).
const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('fs');
const path = require('path');
const {
  CYLSearchBarView, CYLSearchBarViewDelegate, CYLSearchBarBackForwardButtonStyle, cylBackForwardButtonLook,
} = require('../src/core/CYLSearchBarView');

const root = path.join(__dirname, '..');
const read = (...parts) => fs.readFileSync(path.join(root, ...parts), 'utf8');

function loadBar() {
  let definition;
  global.wx = { getStorageSync: () => undefined, setStorageSync: () => {}, getAppBaseInfo: () => ({ language: 'en' }), nextTick: (fn) => fn() };
  global.Component = (options) => { definition = options; };
  const file = path.join(root, 'src', 'cyl-search-bar', 'index.js');
  delete require.cache[require.resolve(file)];
  require(file);
  const instance = { data: JSON.parse(JSON.stringify(definition.data)), properties: {}, events: [] };
  Object.keys(definition.properties).forEach((key) => { instance.properties[key] = definition.properties[key].value; });
  Object.keys(definition.methods).forEach((key) => { instance[key] = definition.methods[key]; });
  instance.setData = (values) => Object.keys(values).forEach((key) => {
    instance.data[key] = values[key];
    if (key in instance.properties) instance.properties[key] = values[key];
  });
  instance.triggerEvent = (name) => { instance.events.push(name); };
  instance.createSelectorQuery = () => { const q = { selectAll: () => q, select: () => q, boundingClientRect: () => q, exec() {} }; return q; };
  definition.lifetimes.created.call(instance);
  definition.lifetimes.attached.call(instance);
  return { instance, definition };
}

test('the style constant has Flat and LiquidGlass with the Android values', () => {
  assert.deepEqual({ ...CYLSearchBarBackForwardButtonStyle }, { Flat: 'flat', LiquidGlass: 'liquidGlass' });
});

test('defaults: hidden, both enabled, flat', () => {
  const bar = new CYLSearchBarView();
  assert.equal(bar.showsBackForwardButtons, false);
  assert.equal(bar.canGoBack, true);
  assert.equal(bar.canGoForward, true);
  assert.equal(bar.backForwardButtonStyle, 'flat');
  const { definition } = loadBar();
  const p = definition.properties;
  assert.equal(p.showsBackForwardButtons.value, false);
  assert.equal(p.canGoBack.value, true);
  assert.equal(p.canGoForward.value, true);
  assert.equal(p.backForwardButtonStyle.value, 'flat');
});

test('the flat look: solid fill, light #F2F2F7 and dark #2C2C2E, no border, 36 circle, chevrons', () => {
  const light = cylBackForwardButtonLook('flat', false);
  const dark = cylBackForwardButtonLook('flat', true);
  assert.equal(light.fill, '#F2F2F7');
  assert.equal(dark.fill, '#2C2C2E');
  assert.equal(light.glass, false);
  assert.equal(light.borderWidth, 0);
  assert.equal(light.size, 36);
  assert.equal(light.backChevron, '‹');
  assert.equal(light.forwardChevron, '›');
  assert.equal(light.disabledAlpha, 0.35);
});

test('the liquid glass look: translucent white 0.45 / 0.25 with a 1 px border', () => {
  const light = cylBackForwardButtonLook('liquidGlass', false);
  const dark = cylBackForwardButtonLook('liquidGlass', true);
  assert.equal(light.fill, 'rgba(255, 255, 255, 0.45)');
  assert.equal(dark.fill, 'rgba(255, 255, 255, 0.25)');
  assert.equal(light.glass, true);
  assert.equal(light.borderWidth, 1);
});

test('the switch changes the look and nothing else', () => {
  const flat = cylBackForwardButtonLook(CYLSearchBarBackForwardButtonStyle.Flat, false);
  const glass = cylBackForwardButtonLook(CYLSearchBarBackForwardButtonStyle.LiquidGlass, false);
  assert.notEqual(flat.fill, glass.fill);
  assert.equal(flat.size, glass.size);
  assert.equal(flat.disabledAlpha, glass.disabledAlpha);
  assert.equal(cylBackForwardButtonLook(undefined, false).fill, flat.fill);
});

test('the model calls the delegate callbacks and gates them on canGo*', () => {
  const bar = new CYLSearchBarView();
  assert.equal(new CYLSearchBarViewDelegate().searchBarViewBackButtonClicked, undefined);
  const calls = [];
  bar.delegate = {
    searchBarViewBackButtonClicked: (b) => calls.push(['back', b === bar]),
    searchBarViewForwardButtonClicked: (b) => calls.push(['forward', b === bar]),
  };
  bar.backButtonTapped();
  bar.forwardButtonTapped();
  assert.deepEqual(calls, [['back', true], ['forward', true]]);
  calls.length = 0;
  bar.canGoBack = false;
  bar.backButtonTapped();
  bar.forwardButtonTapped();
  assert.deepEqual(calls, [['forward', true]]);
  calls.length = 0;
  bar.canGoBack = true;
  bar.canGoForward = false;
  bar.backButtonTapped();
  bar.forwardButtonTapped();
  assert.deepEqual(calls, [['back', true]]);
});

test('the component triggers backbuttonclicked / forwardbuttonclicked, not while disabled', () => {
  const { instance } = loadBar();
  instance.onBackTap();
  instance.onForwardTap();
  assert.deepEqual(instance.events, ['backbuttonclicked', 'forwardbuttonclicked']);
  instance.events.length = 0;
  instance.properties.canGoBack = false;
  instance.onBackTap();
  instance.onForwardTap();
  assert.deepEqual(instance.events, ['forwardbuttonclicked']);
  instance.events.length = 0;
  instance.properties.canGoBack = true;
  instance.properties.canGoForward = false;
  instance.onBackTap();
  instance.onForwardTap();
  assert.deepEqual(instance.events, ['backbuttonclicked']);
});

test('the markup and styles draw both buttons: shown by the property, looks, disabled 0.35, dark colors', () => {
  const markup = read('src', 'cyl-search-bar', 'index.wxml');
  assert.match(markup, /wx:if="\{\{showsBackForwardButtons\}\}"[^>]*cyl-bf-back/);
  assert.match(markup, /wx:if="\{\{showsBackForwardButtons\}\}"[^>]*cyl-bf-forward/);
  assert.match(markup, /bindtap="onBackTap">&#x2039;/);
  assert.match(markup, /bindtap="onForwardTap">&#x203A;/);
  assert.match(markup, /backForwardButtonStyle === 'liquidGlass' \? 'glass' : 'flat'/);
  assert.match(markup, /canGoBack \? '' : 'cyl-bf-disabled'/);
  assert.match(markup, /canGoForward \? '' : 'cyl-bf-disabled'/);
  // back before the field, forward after it
  assert.ok(markup.indexOf('onBackTap') < markup.indexOf('class="cyl-field') && markup.indexOf('class="cyl-field') < markup.indexOf('onForwardTap'));
  const style = read('src', 'cyl-search-bar', 'index.wxss');
  assert.match(style, /\.cyl-bf \{[^}]*width: 36px; height: 36px; border-radius: 18px/);
  assert.match(style, /\.cyl-bf-flat \{ background: #f2f2f7; \}/);
  assert.match(style, /\.cyl-bf-glass \{ background: rgba\(255, 255, 255, 0\.45\); border: 1px solid[^}]*backdrop-filter: blur/);
  assert.match(style, /\.cyl-bf-disabled \{ opacity: 0\.35; \}/);
  assert.match(style, /prefers-color-scheme: dark[\s\S]*\.cyl-bf-flat \{ background: #2c2c2e; \}/);
  assert.match(style, /prefers-color-scheme: dark[\s\S]*\.cyl-bf-glass \{ background: rgba\(255, 255, 255, 0\.25\)/);
});
