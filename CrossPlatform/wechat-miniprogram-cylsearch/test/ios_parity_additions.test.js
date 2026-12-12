// The iOS APIs that Android, Flutter and React Native had first, on the mini program core (docs/miniprogram-api-alignment.md):
// Cancel while editing and its enabled state, the scope bar, the keyboard overlap, the keyboard submit, goBack, the saved field
// look, the search button look, the mirrored suggestion cache, the list screen's in-place editing, clearsQueryOnClose,
// listsContent, the hidden part of the header bar and the tag list style helpers.
const test = require('node:test');
const assert = require('node:assert/strict');
const { CYLSearchBarView, CYLSearchBarStyle } = require('../src/core/CYLSearchBarView');
const { CYLSearchView, cylSearchBarHiddenHeight } = require('../src/core/CYLSearchView');
const { CYLSearchMirroredSuggestionCache, CYLSearchResources } = require('../src/core/CYLSearchResources');
const { CYLSearchNavigationBar } = require('../src/core/CYLSearchNavigationBar');
const { CYLSearchTableViewController } = require('../src/core/CYLSearchTableViewController');
const { CYLSearchBar } = require('../src/core/CYLSearchBar');
const { CYLSearchTagListStyle } = require('../src/core/CYLSearchTagListStyle');

global.wx = {
  getStorageSync: () => undefined,
  setStorageSync: () => {},
  getAppBaseInfo: () => ({ language: 'en' }),
  getWindowInfo: () => ({ windowWidth: 400 }),
  getSystemInfoSync: () => ({ statusBarHeight: 20, windowWidth: 400 }),
  getMenuButtonBoundingClientRect: () => ({ top: 24, bottom: 56, left: 300, right: 387, height: 32, width: 87 }),
};

const memory = () => {
  const values = {};
  return { getSync: (key) => values[key], setSync: (key, value) => { values[key] = value; } };
};

test('Cancel shows while editing with showsCancelButtonWhenEditing, and is enabled per alwaysEnablesCancelButton', () => {
  const bar = new CYLSearchBarView();
  assert.equal(bar.showsCancelButtonNow(true), false);
  bar.showsCancelButtonWhenEditing = true;
  assert.equal(bar.showsCancelButtonNow(true), true);
  assert.equal(bar.showsCancelButtonNow(false), false);
  assert.equal(bar.isCancelButtonEnabled(false), true);
  const wrapper = new CYLSearchBar(bar);
  wrapper.alwaysEnablesCancelButton = false;
  assert.equal(bar.alwaysEnablesCancelButton, false, 'the wrapper and the bar view share one flag');
  assert.equal(bar.isCancelButtonEnabled(false), false);
  assert.equal(bar.isCancelButtonEnabled(true), true);
  wrapper.usedAsTableHeaderView = true;
  assert.equal(bar.usedAsTableHeaderView, true);
});

test('the scope bar selects its first title and reports a new selection', () => {
  const bar = new CYLSearchBarView();
  assert.equal(bar.segmentedControl, undefined);
  const told = [];
  bar.delegate = { searchBarViewSelectedScopeButtonIndexDidChange: (_, index) => told.push(index) };
  bar.scopeButtonTitles = ['All', 'Docs', 'Images'];
  assert.deepEqual(bar.segmentedControl, { titles: ['All', 'Docs', 'Images'], numberOfSegments: 3, selectedSegmentIndex: 0 });
  assert.equal(bar.selectScopeButton(2), true);
  assert.equal(bar.selectScopeButton(2), false, 'the selected one does nothing');
  assert.equal(bar.selectScopeButton(5), false);
  assert.deepEqual(told, [2]);
  bar.scopeButtonTitles = [];
  assert.equal(bar.segmentedControl, undefined);
});

test('keyboardOverlapHandler hears the keyboard height; submitFromKeyboard submits an editing bar', () => {
  const bar = new CYLSearchBarView();
  const heights = [];
  bar.keyboardOverlapHandler = (height) => heights.push(height);
  bar.keyboardOverlapChanged(300);
  bar.keyboardOverlapChanged(-1);
  assert.deepEqual(heights, [300, 0]);
  const editing = CYLSearchBarView.editingBar('Name', 'Add');
  const submitted = [];
  editing.editingSubmitHandler = (_, text) => submitted.push(text);
  editing.text = '  tag  ';
  editing.submitFromKeyboard();
  assert.deepEqual(submitted, ['tag']);
  const plain = new CYLSearchBarView();
  let clicked = 0;
  plain.delegate = { searchBarViewSearchButtonClicked: () => { clicked += 1; } };
  plain.text = 'query';
  plain.submitFromKeyboard();
  assert.equal(clicked, 1);
});

test('goBack slides the arrow out first, then calls the navigation bar back handler or the navigation tap', async () => {
  const bar = new CYLSearchBarView();
  bar.animationDuration = 0;
  let tapped = 0;
  bar.navigationHandler = () => { tapped += 1; };
  bar.goBack();
  assert.equal(tapped, 1, 'without an arrow it fires at once');
  const held = new CYLSearchBarView();
  held.navigationIcon = 'arrow';
  held.animationDuration = 0.01;
  const navigationBar = CYLSearchNavigationBar.holding(held, true);
  let back = 0;
  navigationBar.backHandler = () => { back += 1; };
  assert.equal(held.isBackButtonShown, true);
  held.goBack();
  assert.equal(held.isBackButtonShown, false);
  assert.equal(back, 0, 'the arrow slides out first');
  await new Promise((resolve) => setTimeout(resolve, 30));
  assert.equal(back, 1);
});

test('saveFieldLook puts the look back; setSearchButtonLook survives a rebuild', () => {
  const bar = new CYLSearchBarView();
  const radius = bar.fieldCornerRadius;
  const restore = bar.saveFieldLook();
  bar.applyPreset('pill');
  bar.fieldShadowOpacity = 0.5;
  restore();
  assert.equal(bar.searchBarStyle, CYLSearchBarStyle.bordered);
  assert.equal(bar.fieldCornerRadius, radius);
  assert.notEqual(bar.fieldShadowOpacity, 0.5);
  bar.setSearchButtonLook({ backgroundColor: 0x80FF0000, cornerRadius: 6, contentInsets: [8, 0, 8, 0], imagePositionAdjustment: [1, 2], badgeValue: '3' });
  let item = bar.searchButtonItem;
  assert.equal(item.backgroundColor, 'rgba(255, 0, 0, 0.502)');
  assert.equal(item.cornerRadius, 6);
  assert.equal(item.contentInsets, 8);
  assert.deepEqual(item.imagePositionAdjustment, { x: 1, y: 2 });
  assert.equal(item.badgeValue, '3');
  bar.searchButtonStyle = 'text';
  item = bar.searchButtonItem;
  assert.equal(item.cornerRadius, 6, 'the look stays when the button is rebuilt');
  bar.setSearchButtonLook({});
  assert.notEqual(bar.searchButtonItem.cornerRadius, 6, 'an empty look takes it back');
});

test('CYLSearchMirroredSuggestionCache reports changes and lists the store\'s list on replace', () => {
  const calls = [];
  const cache = new CYLSearchMirroredSuggestionCache((name, query) => calls.push([name, query]));
  cache.addQuery('  a ');
  cache.addQuery('b');
  cache.addQuery('a');
  cache.addQuery('  ');
  assert.deepEqual(cache.cachedQueries(), ['a', 'b']);
  cache.removeQuery('b');
  cache.removeAllQueries();
  assert.deepEqual(calls, [['addQuery', 'a'], ['addQuery', 'b'], ['addQuery', 'a'], ['removeQuery', 'b'], ['removeAllQueries', undefined]]);
  const seen = [];
  const stop = CYLSearchResources.observeHistory((store) => seen.push(store));
  cache.replace(['x', 'y']);
  stop();
  assert.deepEqual(seen, [cache]);
  const view = new CYLSearchView(memory());
  view.useMirroredSuggestionCache(cache);
  assert.equal(view.suggestionCache, cache);
  assert.deepEqual(view.history, ['x', 'y']);
  view.useMirroredSuggestionCache(undefined);
  assert.notEqual(view.suggestionCache, cache, 'undefined gives the built-in store back');
});

test('clearsQueryOnClose empties the query after closing; listsContent follows what is listed', async () => {
  const view = new CYLSearchView(memory());
  const texts = [];
  view.delegate = { searchViewTextDidChange: (_, text) => texts.push(text) };
  view.showsEmptySuggestionsPlaceholder = false;
  view.showSearch(false);
  assert.equal(view.listsContent, false, 'only the bar');
  view.suggestions = ['apple'];
  view.setQuery('app');
  assert.equal(view.listsContent, true);
  view.clearsQueryOnClose = true;
  await new Promise((resolve) => view.closeSearch(false, resolve));
  assert.equal(view.query, '');
  assert.equal(texts[texts.length - 1], '');
});

test('opensSearchViewOnTap false edits the list screen bar in place', () => {
  const screen = new CYLSearchTableViewController(memory());
  assert.equal(screen.opensSearchViewOnTap, true);
  screen.showsSearchBar = true;
  screen.opensSearchViewOnTap = false;
  screen.viewDidLoad();
  assert.equal(screen.searchController.activatesOnEditing, false);
  const bar = screen.searchController.searchView.searchBarView;
  assert.equal(bar.showsCancelButtonWhenEditing, true);
  assert.equal(bar.clearsTextOnCancel, true);
  assert.equal(bar.usedAsTableHeaderView, true);
  screen.opensSearchViewOnTap = true;
  assert.equal(screen.searchController.searchView.activatesOnEditing, true);
});

test('the hidden part of the header bar, and the tag list style helpers', () => {
  assert.equal(cylSearchBarHiddenHeight(-10, 56), 0);
  assert.equal(cylSearchBarHiddenHeight(20, 56), 20);
  assert.equal(cylSearchBarHiddenHeight(200, 56), 56);
  assert.equal(cylSearchBarHiddenHeight(20, 0), 0);
  assert.equal(CYLSearchTagListStyle.tagContentHorizontalInset, 14);
  assert.equal(CYLSearchTagListStyle.backgroundStyle('LIQUIDGLASS'), 'liquidGlass');
  assert.equal(CYLSearchTagListStyle.backgroundStyle('other'), 'flat');
  const style = CYLSearchTagListStyle.applyDefaults({});
  assert.equal(style.normal.contentInsets.left, CYLSearchTagListStyle.tagContentHorizontalInset);
});

// ---- The components, driven by the same stand-in of the mini program runtime as qmui_search_port.test.js ----

const path = require('path');

global.wx.nextTick = (fn) => fn();

function load(name) {
  let definition;
  global.Component = (options) => { definition = options; };
  const file = path.join(__dirname, '..', 'src', name, 'index.js');
  delete require.cache[require.resolve(file)];
  require(file);
  return (properties = {}, children = {}) => {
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
      if (definition.observers && !instance.inObserver) {
        instance.inObserver = true;
        Object.entries(definition.observers).forEach(([keys, fn]) => {
          if (keys.split(',').some((k) => k.trim() in values)) fn.call(instance);
        });
        instance.inObserver = false;
      }
    };
    instance.triggerEvent = (type, detail) => instance.events.push([type, detail]);
    instance.selectComponent = (selector) => children[selector] || null;
    instance.createSelectorQuery = () => {
      const query = { selectAll: () => query, select: () => query, boundingClientRect: () => query, exec() {} };
      return query;
    };
    definition.lifetimes.created.call(instance);
    definition.lifetimes.attached.call(instance);
    return instance;
  };
}

const names = (instance) => instance.events.map(([type]) => type);

test('<cyl-search-bar>: Cancel follows the focus with showsCancelButtonWhenEditing; a disabled Cancel ignores taps', () => {
  const editing = load('cyl-search-bar')({ showsCancelButtonWhenEditing: true });
  assert.equal(editing.data.cancelShown, false);
  editing.onFocus();
  assert.equal(editing.data.cancelShown, true);
  editing.onBlur();
  assert.equal(editing.data.cancelShown, false);
  const dimmed = load('cyl-search-bar')({ showsCancelButton: true, alwaysEnablesCancelButton: false });
  assert.equal(dimmed.data.cancelEnabled, false);
  dimmed.onCancel();
  assert.equal(names(dimmed).includes('cancel'), false);
  dimmed.onFocus();
  assert.equal(dimmed.data.cancelEnabled, true);
  dimmed.onCancel();
  assert.equal(names(dimmed).includes('cancel'), true);
});

test('<cyl-search-bar>: a scope tap sends scopechange; the search button look and saveFieldLook are drawn', () => {
  const bar = load('cyl-search-bar')({ scopeButtonTitles: ['All', 'Docs'] });
  assert.deepEqual(bar.data.scopeTitles, ['All', 'Docs']);
  assert.equal(bar.data.selectedScopeIndex, 0);
  bar.onScopeTap({ currentTarget: { dataset: { index: 1 } } });
  assert.deepEqual(bar.events.find(([type]) => type === 'scopechange')[1], { index: 1, title: 'Docs' });
  assert.equal(bar.data.selectedScopeIndex, 1);
  bar.setSearchButtonLook({ badgeValue: '2', accessibilityIdentifier: 'MySearch', backgroundColor: '#FF0000' });
  assert.equal(bar.data.searchButton.identifier, 'MySearch');
  assert.equal(bar.data.searchButton.button.badgeValue, '2');
  assert.equal(bar.data.searchButton.button.tagStyle.normal.backgroundColor, '#FF0000', 'the look wins over the icon colors');
  const radius = bar.data.fieldCornerRadius;
  const restore = bar.saveFieldLook();
  bar.onPreset('pill');
  restore();
  assert.equal(bar.data.fieldCornerRadius, radius);
  assert.equal(bar.data.searchBarStyle, 'bordered');
});

test('<cyl-search>: activatesOnEditing false edits the header bar in place; clearsQueryOnClose redraws the empty query', async () => {
  const screen = load('cyl-search')({ showsSearchBar: true, activatesOnEditing: false, results: [] });
  screen.onFocusChange({ detail: { focused: true } });
  assert.equal(screen.isSearchOpen(), false, 'no search page');
  screen.onTextChange({ detail: { text: 'He' } });
  screen.onBarClose();
  assert.equal(screen.model.query, '', 'Cancel clears the text');
  const search = load('cyl-search')({ clearsQueryOnClose: true });
  search.model.showSearch(false);
  search.model.setQuery('abc');
  search.sync();
  assert.equal(search.data.query, 'abc');
  search.model.closeSearch(false);
  await new Promise((resolve) => setTimeout(resolve, 20));
  assert.equal(search.model.query, '');
  assert.equal(search.data.query, '');
});
