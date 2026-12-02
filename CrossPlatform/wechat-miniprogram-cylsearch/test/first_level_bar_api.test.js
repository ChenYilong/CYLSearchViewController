// The first-level tap, the bar's own back button, the auto-focus rule and the outside-tap keyboard rule on the core
// `CYLSearchBarView` (iOS names), each followed through `<cyl-search-bar>`.
const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('fs');
const path = require('path');

global.wx = {
  getStorageSync: () => undefined,
  setStorageSync: () => {},
  getAppBaseInfo: () => ({ language: 'en' }),
  nextTick: (fn) => fn(),
};

const { CYLSearchBarView } = require('../src/core/CYLSearchBarView');

const root = path.join(__dirname, '..');
const read = (...parts) => fs.readFileSync(path.join(root, ...parts), 'utf8');

function loadBar(properties = {}) {
  let definition;
  global.Component = (options) => { definition = options; };
  const file = path.join(root, 'src', 'cyl-search-bar', 'index.js');
  delete require.cache[require.resolve(file)];
  require(file);
  const instance = { data: JSON.parse(JSON.stringify(definition.data)), properties: {}, events: [] };
  Object.entries(definition.properties).forEach(([key, spec]) => {
    instance.properties[key] = key in properties ? properties[key] : spec.value;
    instance.data[key] = instance.properties[key];
  });
  Object.assign(instance, definition.methods);
  instance.setData = (values) => {
    Object.entries(values).forEach(([key, value]) => {
      instance.data[key] = value;
      if (key in instance.properties) instance.properties[key] = value;
    });
  };
  instance.triggerEvent = (type, detail) => instance.events.push([type, detail]);
  instance.selectComponent = () => null;
  instance.createSelectorQuery = () => {
    const query = { selectAll: () => query, select: () => query, boundingClientRect: () => query, exec() {} };
    return query;
  };
  definition.lifetimes.created.call(instance);
  definition.lifetimes.attached.call(instance);
  return instance;
}

function withPages(count, body) {
  global.getCurrentPages = () => new Array(count).fill({});
  try {
    body();
  } finally {
    delete global.getCurrentPages;
  }
}

test('performFirstLevelTap runs onFirstLevelTap with the bar; pushesOnTap is off by default', () => {
  const model = new CYLSearchBarView();
  assert.equal(model.pushesOnTap, false);
  assert.equal(model.onFirstLevelTap, undefined);
  model.performFirstLevelTap();
  const calls = [];
  model.onFirstLevelTap = (bar) => calls.push(bar);
  model.performFirstLevelTap();
  assert.deepEqual(calls, [model]);
});

test('cyl-search-bar: the field tap and the method performFirstLevelTap go through the model hook to firstleveltap', () => {
  const bar = loadBar({ pushesOnTap: true });
  assert.equal(bar.model.pushesOnTap, true);
  bar.onNotEditableTap();
  bar.performFirstLevelTap();
  assert.deepEqual(bar.events, [['firstleveltap', {}], ['firstleveltap', {}]]);
  const plain = loadBar();
  plain.onNotEditableTap();
  assert.deepEqual(plain.events, [['tapwhilenoteditable', undefined]]);
});

test('the back button is the navigation arrow before the field: shown, hidden, and as a progress of 0 or 1', () => {
  const model = new CYLSearchBarView();
  assert.equal(model.isBackButtonShown, false, 'no navigation icon');
  assert.equal(model.backButtonProgress, 0);
  model.showBackButton(false);
  assert.equal(model.navigationIcon, 'arrow');
  assert.equal(model.isBackButtonShown, true);
  assert.equal(model.backButtonProgress, 1);
  model.hideBackButton(false);
  assert.equal(model.isBackButtonShown, false);
  model.backButtonProgress = 0.5;
  assert.equal(model.isBackButtonShown, true);
  model.backButtonProgress = 0.4;
  assert.equal(model.backButtonProgress, 0);
  model.showBackButton(false);
  model.iconified = true;
  assert.equal(model.isBackButtonShown, false, 'an iconified bar shows only its search button');
});

test('cyl-search-bar draws the arrow only while the model shows it', () => {
  const bar = loadBar({ navigationIcon: 'arrow' });
  assert.equal(bar.model.isBackButtonShown, true);
  bar.hideBackButton(true);
  assert.equal(bar.data.leadingShown, false);
  assert.equal(bar.data.accessoryAnimated, true);
  assert.equal(bar.model.isBackButtonShown, false);
  const none = loadBar();
  assert.equal(none.model.isBackButtonShown, false);
  none.showBackButton(false);
  assert.equal(none.data.navigationIcon, 'arrow');
  assert.equal(none.data.leadingShown, true);
  const wxml = read('src', 'cyl-search-bar', 'index.wxml');
  assert.match(wxml, /wx:if="\{\{navigationIcon !== 'none'\}\}" class="cyl-navigation-slot [^\n]*leadingShown \? '' : 'cyl-navigation-slot-hidden'/);
  assert.match(read('src', 'cyl-search-bar', 'index.wxss'), /\.cyl-navigation-slot-hidden \{ max-width: 0;/);
});

test('pageDepth: -1 reads the page stack, 0 is a first-level page, 1 or more is deeper', () => {
  const model = new CYLSearchBarView();
  assert.equal(model.pageDepth, -1);
  assert.equal(model.isOnSecondLevelOrDeeperPage(1), false);
  assert.equal(model.isOnSecondLevelOrDeeperPage(2), true);
  model.pageDepth = 0;
  assert.equal(model.isOnSecondLevelOrDeeperPage(3), false);
  model.pageDepth = 1;
  assert.equal(model.isOnSecondLevelOrDeeperPage(1), true);
});

test('cyl-search-bar focuses by the model focusesOnAppear and pageDepth', (t) => {
  t.mock.timers.enable({ apis: ['setTimeout'] });
  const focused = (properties, pages) => {
    let bar;
    withPages(pages, () => { bar = loadBar(properties); });
    t.mock.timers.tick(50);
    return bar.data.inputFocus;
  };
  assert.equal(focused({}, 2), false);
  assert.equal(focused({ focusesOnAppear: true }, 2), true);
  assert.equal(focused({ focusesOnAppear: true }, 1), false);
  assert.equal(focused({ focusesOnAppear: true, pageDepth: 1 }, 1), true);
  assert.equal(focused({ focusesOnAppear: true, pageDepth: 0 }, 2), false);
  assert.equal(loadBar({ focusesOnAppear: true }).model.focusesOnAppear, true);
});

test('dismissesKeyboardOnOutsideTouch (on by default) is the input hold-keyboard; an editing bar never dismisses', () => {
  assert.equal(new CYLSearchBarView().dismissesKeyboardOnOutsideTouch, true);
  assert.equal(loadBar().data.holdsKeyboard, false);
  assert.equal(loadBar({ dismissesKeyboardOnOutsideTouch: false }).data.holdsKeyboard, true);
  assert.equal(loadBar({ editingBar: true }).data.holdsKeyboard, true);
  const wxml = read('src', 'cyl-search-bar', 'index.wxml');
  assert.equal(wxml.split('hold-keyboard="{{holdsKeyboard}}"').length - 1, 2, 'both inputs');
});

test('cyl-search-bar keeps the model in step when these properties change', () => {
  const source = read('src', 'cyl-search-bar', 'index.js');
  assert.match(source, /'pushesOnTap, focusesOnAppear, pageDepth, dismissesKeyboardOnOutsideTouch, navigationIcon': function \(\) \{\s*this\.syncBarBehaviour\(\);/);
  const bar = loadBar();
  bar.setData({ dismissesKeyboardOnOutsideTouch: false, pageDepth: 2, navigationIcon: 'arrow' });
  bar.syncBarBehaviour();
  assert.equal(bar.data.holdsKeyboard, true);
  assert.equal(bar.model.pageDepth, 2);
  assert.equal(bar.model.isBackButtonShown, true);
});

test('CYLSearchController.showEmptyView shows the text empty view only while there is a search text', () => {
  const { CYLSearchController } = require('../src/core/CYLSearchController');
  const controller = new CYLSearchController();
  controller.showSearch(false);
  const retry = () => {};
  assert.equal(controller.showEmptyView('Nothing', 'Try again', 'Retry', retry), false, 'empty search text');
  assert.equal(controller.searchView.emptyView, undefined);
  const told = [];
  controller.searchResultsDelegate = { searchControllerWillShowEmptyView: (sender) => told.push(sender) };
  controller.searchView.query = 'swift';
  assert.equal(controller.showEmptyView('Nothing', 'Try again', 'Retry', retry), true);
  assert.deepEqual(controller.searchView.emptyView, { text: 'Nothing', detailText: 'Try again', buttonTitle: 'Retry', buttonAction: retry });
  assert.deepEqual(told, [controller]);
});
