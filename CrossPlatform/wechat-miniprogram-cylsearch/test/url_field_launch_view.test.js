// The URL field of the bar (applyURLFieldInput, selectsAllOnFocus, isURLField, isLoading and its stop button) and the
// address page's launch view of the search page (showsHistoryAndSuggestionsLaunchView, suggestionsSectionTitle,
// showsLaunchViewUntilTextChanges, the completed address in the history): the Android API, with the cases of
// CYLSearchBarURLFieldTest.kt and CYLSearchLaunchSectionsTest.kt.
const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('fs');
const path = require('path');
const {
  CYLSearchBarView, CYLSearchBarViewDelegate, cylSearchStopButtonTapAction, cylSearchStopButtonLook, cylSearchButtonLook,
  cylSearchURLFieldInput, cylSearchSelectionOnFocus,
} = require('../src/core/CYLSearchBarView');
const {
  CYLSearchView, cylSearchLaunchHoldsText, cylSearchLaunchSections, cylSearchLaunchTagIndex, cylSearchRecordedQuery,
} = require('../src/core/CYLSearchView');
const { CYLSearchResources } = require('../src/core/CYLSearchResources');

const root = path.join(__dirname, '..');
const read = (...parts) => fs.readFileSync(path.join(root, ...parts), 'utf8');

function installWx() {
  const store = {};
  global.wx = {
    getStorageSync: (key) => store[key], setStorageSync: (key, value) => { store[key] = value; }, removeStorageSync: (key) => { delete store[key]; },
    getAppBaseInfo: () => ({ language: 'en' }), nextTick: (fn) => fn(),
  };
}

function loadComponent(folder) {
  let definition;
  installWx();
  global.Component = (options) => { definition = options; };
  const file = path.join(root, 'src', folder, 'index.js');
  delete require.cache[require.resolve(file)];
  require(file);
  return definition;
}

function loadBar(properties = {}) {
  const definition = loadComponent('cyl-search-bar');
  const instance = { data: JSON.parse(JSON.stringify(definition.data)), properties: {}, events: [] };
  Object.keys(definition.properties).forEach((key) => { instance.properties[key] = definition.properties[key].value; });
  Object.assign(instance.properties, properties);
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

function searchView() {
  installWx();
  const view = new CYLSearchView();
  view.animationDuration = 0;
  return view;
}

// MARK: the URL field (CYLSearchBarURLFieldTest.kt)

test('the URL field preset: Go key, select all on focus, Cancel while editing, marked as an address field', () => {
  assert.deepEqual(cylSearchURLFieldInput(),
    { keyboardType: 'text', returnKeyType: 'go', selectsAllOnFocus: true, showsCancelButtonWhenEditing: true, isURLField: true });
  const bar = new CYLSearchBarView();
  assert.equal(bar.isURLField, false);
  assert.equal(bar.selectsAllOnFocus, false);
  assert.equal(bar.isLoading, false);
  assert.equal(bar.returnKeyType, 'search');
  bar.applyURLFieldInput();
  assert.equal(bar.isURLField, true);
  assert.equal(bar.selectsAllOnFocus, true);
  assert.equal(bar.returnKeyType, 'go');
  assert.equal(bar.showsCancelButtonWhenEditing, true);
});

test('the preset sets input behaviour only: the look stays', () => {
  const bar = new CYLSearchBarView();
  bar.applyNavigationFieldStyle();
  const height = bar.fieldHeight;
  const radius = bar.fieldCornerRadius;
  bar.applyURLFieldInput();
  assert.equal(bar.fieldHeight, height);
  assert.equal(bar.fieldCornerRadius, radius);
});

test('select all on focus: the whole text, nothing for an empty text or with the option off', () => {
  assert.deepEqual(cylSearchSelectionOnFocus(true, 19), [0, 19]);
  assert.equal(cylSearchSelectionOnFocus(true, 0), undefined);
  assert.equal(cylSearchSelectionOnFocus(false, 19), undefined);
});

test('the stop button: a tap while loading tells only searchBarViewStopButtonClicked', () => {
  assert.equal(cylSearchStopButtonTapAction(true, 'example.com'), 2);
  assert.equal(cylSearchStopButtonTapAction(true, ''), 2);
  assert.equal(cylSearchStopButtonTapAction(false, 'example.com'), 1);
  assert.equal(cylSearchStopButtonTapAction(false, ''), 0);
  assert.equal(new CYLSearchBarViewDelegate().searchBarViewStopButtonClicked, undefined);
  const bar = new CYLSearchBarView();
  const calls = [];
  bar.delegate = {
    searchBarViewStopButtonClicked: (b) => calls.push(['stop', b === bar]),
    searchBarViewSearchButtonClicked: () => calls.push(['search']),
  };
  bar.searchButtonHandler = () => calls.push(['handler']);
  bar.setText('example.com', false);
  bar.isLoading = true;
  bar.searchButtonTapped();
  assert.deepEqual(calls, [['stop', true]]);
  calls.length = 0;
  bar.isLoading = false;
  bar.searchButtonTapped();
  assert.deepEqual(calls.map((call) => call[0]), ['search', 'handler']);
});

test('the stop button look: the style of the search button, "Stop" as its title, the clear icon, never the custom title', () => {
  const icon = cylSearchStopButtonLook('icon', 'Stop');
  assert.deepEqual(icon, cylSearchButtonLook('icon', undefined, 'Stop', false));
  assert.equal(icon.usesBuiltInImage, true);
  const text = cylSearchStopButtonLook('text', 'Stop');
  assert.equal(text.title, 'Stop');
  const bar = new CYLSearchBarView();
  bar.showsSearchButton = true;
  bar.searchButtonTitle = 'Go';
  const search = bar.searchButtonItem;
  assert.match(String(search.image), /search/);
  bar.isLoading = true;
  const stop = bar.searchButtonItem;
  assert.notEqual(stop, search);
  assert.equal(stop.image, bar.clearImage);
  assert.equal(stop.title, 'Stop');
  // one button, rebuilt only when the state changes
  assert.equal(bar.searchButtonItem, stop);
  bar.isLoading = false;
  assert.equal(bar.searchButtonItem.title, 'Go');
});

test('the strings: Stop and Popular searches in the four languages', () => {
  const s = (key, language) => CYLSearchResources.localizedString(undefined, key, language);
  assert.deepEqual(['en', 'ja', 'zh-Hans', 'zh-Hant'].map((language) => s('search.stop', language)), ['Stop', '中止', '停止', '停止']);
  assert.deepEqual(['en', 'ja', 'zh-Hans', 'zh-Hant'].map((language) => s('search.popular', language)),
    ['Popular searches', '人気の検索', '热门搜索', '熱門搜尋']);
});

test('cyl-search-bar: urlFieldInput gives the Go key, Cancel while editing, select all and the address mark', () => {
  const plain = loadBar();
  assert.equal(plain.definition.properties.urlFieldInput.value, false);
  assert.equal(plain.definition.properties.isLoading.value, false);
  assert.equal(plain.definition.properties.selectsAllOnFocus.value, null);
  assert.equal(plain.definition.properties.isURLField.value, null);
  assert.equal(plain.instance.model.isURLField, false);
  assert.equal(plain.instance.model.selectsAllOnFocus, false);
  const { instance } = loadBar({ urlFieldInput: true });
  assert.equal(instance.model.isURLField, true);
  assert.equal(instance.model.selectsAllOnFocus, true);
  assert.equal(instance.data.returnKeyType, 'go');
  assert.equal(instance.data.showsCancelButtonWhenEditing, true);
  // a set value wins over the preset
  const off = loadBar({ urlFieldInput: true, selectsAllOnFocus: false, isURLField: false }).instance;
  assert.equal(off.model.selectsAllOnFocus, false);
  assert.equal(off.model.isURLField, false);
  assert.equal(off.data.returnKeyType, 'go');
  // the properties alone, without the preset
  const alone = loadBar({ selectsAllOnFocus: true }).instance;
  assert.equal(alone.model.selectsAllOnFocus, true);
  assert.equal(alone.model.isURLField, false);
  assert.notEqual(alone.data.returnKeyType, 'go');
  // the method of the Android name
  const later = loadBar().instance;
  later.applyURLFieldInput();
  assert.equal(later.model.isURLField, true);
  assert.equal(later.data.returnKeyType, 'go');
});

test('cyl-search-bar: the focus selects the whole text, typing and blur end the selection', () => {
  const { instance } = loadBar({ urlFieldInput: true, value: 'https://example.com' });
  instance.model.setText('https://example.com', false);
  instance.onFocus();
  assert.equal(instance.data.selectionStart, 0);
  assert.equal(instance.data.selectionEnd, 19);
  assert.equal(instance.data.inputFocus, true);
  instance.onInput({ detail: { value: 'e' } });
  assert.equal(instance.data.selectionStart, -1);
  assert.equal(instance.data.selectionEnd, -1);
  instance.onFocus();
  instance.onBlur();
  assert.equal(instance.data.selectionEnd, -1);
  const plain = loadBar().instance;
  plain.model.setText('abc', false);
  plain.onFocus();
  assert.equal(plain.data.selectionEnd, -1);
  const markup = read('src', 'cyl-search-bar', 'index.wxml');
  assert.match(markup, /selection-start="\{\{selectionStart\}\}" selection-end="\{\{selectionEnd\}\}"/);
  assert.match(markup, /confirm-type="\{\{editingBar \? 'done' : returnKeyType\}\}"/);
});

test('cyl-search-bar: isLoading turns the search button into the stop button, which sends stopbuttonclicked and no submit', () => {
  const { instance } = loadBar({ showsSearchButton: true, isLoading: true });
  assert.equal(instance.model.isLoading, true);
  assert.equal(instance.model.defaultStopButtonTitle, 'Stop');
  instance.model.setText('example.com', false);
  instance.events.length = 0;
  instance.model.searchButtonTapped();
  assert.deepEqual(instance.events, ['stopbuttonclicked']);
  instance.properties.isLoading = false;
  instance.onLoadingChange(false);
  instance.events.length = 0;
  instance.model.searchButtonTapped();
  assert.ok(instance.events.includes('submit'));
  assert.ok(!instance.events.includes('stopbuttonclicked'));
});

// MARK: the launch view of an address page (CYLSearchLaunchSectionsTest.kt)

test('both sections: the history first, then the suggestions, each under its title', () => {
  const sections = cylSearchLaunchSections('Recent searches', ['b.com', 'a.com'], 'Popular searches', ['x', 'y', 'z']);
  assert.deepEqual(sections, [
    { title: 'Recent searches', tags: ['b.com', 'a.com'], isHistory: true },
    { title: 'Popular searches', tags: ['x', 'y', 'z'], isHistory: false },
  ]);
});

test('an empty section is left out; both empty give no launch view', () => {
  assert.deepEqual(cylSearchLaunchSections('R', [], 'P', ['x']).map((section) => section.title), ['P']);
  assert.deepEqual(cylSearchLaunchSections('R', ['a'], 'P', []).map((section) => section.title), ['R']);
  assert.deepEqual(cylSearchLaunchSections('R', [], 'P', []), []);
});

test('a tapped tag reports its index counted through the sections', () => {
  const sections = cylSearchLaunchSections('R', ['a', 'b'], 'P', ['x', 'y', 'z']);
  assert.equal(cylSearchLaunchTagIndex(sections, 0, 1), 1);
  assert.equal(cylSearchLaunchTagIndex(sections, 1, 0), 2);
  assert.equal(cylSearchLaunchTagIndex(sections, 1, 2), 4);
  assert.equal(cylSearchLaunchTagIndex(sections, 2, 0), -1);
  assert.equal(cylSearchLaunchTagIndex(sections, 0, 2), -1);
  assert.equal(cylSearchLaunchTagIndex(sections, -1, 0), -1);
});

test('the launch view holds a text only with the option on and until the person changes it', () => {
  assert.equal(cylSearchLaunchHoldsText(true, 'https://example.com', true, false), true);
  assert.equal(cylSearchLaunchHoldsText(true, 'https://example.com', true, true), false);
  assert.equal(cylSearchLaunchHoldsText(true, 'https://example.com', false, false), false);
  assert.equal(cylSearchLaunchHoldsText(false, 'https://example.com', true, false), false);
  assert.equal(cylSearchLaunchHoldsText(true, '  ', true, false), false);
});

test('a URL field records the completed address, another field the text as typed', () => {
  assert.equal(cylSearchRecordedQuery('example.com', true), 'https://example.com');
  assert.equal(cylSearchRecordedQuery('https://example.com', true), 'https://example.com');
  assert.equal(cylSearchRecordedQuery('example.com', false), 'example.com');
  const view = searchView();
  view.searchBarView.applyURLFieldInput();
  view.showSearch(false);
  view.setQuery('example.com', true);
  view.setQuery('https://example.com', true);
  assert.deepEqual(view.history, ['https://example.com']);
});

test('the model: the two sections show for an empty query and win over the other launch views', () => {
  const view = searchView();
  view.resultsDataSource = { searchViewResultsForQuery: () => ['r'] };
  view.suggestions = ['x', 'y'];
  view.showsHistoryAndSuggestionsLaunchView = true;
  view.showsSuggestionsLaunchView = true;
  view.showsLaunchView = true;
  view.showSearch(false);
  assert.deepEqual(view.launchSections.map((section) => section.title), ['Popular searches']);
  assert.equal(view.showsHistoryAndSuggestionsLaunch, true);
  assert.equal(view.showsLaunch, false);
  assert.equal(view.showsDimming, false);
  view.suggestionsSectionTitle = 'Top sites';
  view.suggestionCache.addQuery('a.com');
  assert.deepEqual(view.launchSections.map((section) => section.title), ['Recent searches', 'Top sites']);
  const lists = view.launchTagConfigurations();
  assert.equal(lists.length, 2);
  assert.equal(lists[0].isHistory, true);
  assert.deepEqual(lists[0].configuration.sections[0].items, [{ title: 'a.com' }]);
  assert.equal(lists[1].configuration.selectionMode, 'none');
  assert.equal(lists[1].configuration.style.backgroundStyle, 'liquidGlass');
  assert.equal(lists[1].configuration.style.sectionBackgroundStyle, 'liquidGlass');
  // the clear button of the history empties it: its section goes
  view.clearSuggestionCache();
  assert.deepEqual(view.launchSections.map((section) => section.title), ['Top sites']);
  // off: nothing
  view.showsHistoryAndSuggestionsLaunchView = false;
  assert.deepEqual(view.launchSections, []);
  assert.equal(view.showsHistoryAndSuggestionsLaunch, false);
});

test('the model: the launch view is replaced by the results once the person changes the held text', () => {
  const view = searchView();
  view.resultsDataSource = { searchViewResultsForQuery: () => ['r'] };
  view.suggestions = ['x', 'y'];
  view.showsHistoryAndSuggestionsLaunchView = true;
  view.showsLaunchViewUntilTextChanges = true;
  view.setQuery('https://example.com');
  view.showSearch(false);
  assert.equal(view.launchHoldsText, true);
  assert.equal(view.showsHistoryAndSuggestionsLaunch, true);
  assert.equal(view.showsResults, false);
  assert.equal(view.showsEmptyResults, false);
  view.textChanged('https://example.co');
  assert.equal(view.launchHoldsText, false);
  assert.equal(view.showsHistoryAndSuggestionsLaunch, false);
  assert.equal(view.showsResults, true);
  // the next opening holds the text again
  view.closeSearch(false);
  view.showSearch(false);
  assert.equal(view.launchHoldsText, true);
  // a tapped tag is the person's change
  view.suggestionSelected('x', 0);
  assert.equal(view.launchHoldsText, false);
  assert.equal(view.query, 'x');
  // without the option the text shows the results at once
  const plain = searchView();
  plain.resultsDataSource = { searchViewResultsForQuery: () => ['r'] };
  plain.suggestions = ['x'];
  plain.showsHistoryAndSuggestionsLaunchView = true;
  plain.setQuery('abc');
  plain.showSearch(false);
  assert.equal(plain.launchHoldsText, false);
  assert.equal(plain.showsResults, true);
});

test('the model: the page\'s own launch view (the slot) also holds a text', () => {
  const view = searchView();
  view.showsLaunchView = true;
  view.showsLaunchViewUntilTextChanges = true;
  view.setQuery('https://example.com');
  view.showSearch(false);
  assert.equal(view.showsLaunch, true);
  view.textChanged('h');
  assert.equal(view.showsLaunch, false);
});

test('cyl-search: the properties, the three bars and the sections markup', () => {
  const definition = loadComponent('cyl-search');
  const p = definition.properties;
  assert.equal(p.showsHistoryAndSuggestionsLaunchView.value, false);
  assert.equal(p.suggestionsSectionTitle.value, '');
  assert.equal(p.showsLaunchViewUntilTextChanges.value, false);
  assert.equal(p.urlFieldInput.value, false);
  assert.equal(p.isLoading.value, false);
  assert.equal(p.selectsAllOnFocus.value, null);
  assert.equal(p.isURLField.value, null);
  assert.equal(typeof definition.methods.onLaunchTagTap, 'function');
  assert.equal(typeof definition.methods.onStopButtonClicked, 'function');
  const markup = read('src', 'cyl-search', 'index.wxml');
  const bars = markup.match(/<cyl-search-bar[\s\S]*?\/>/g);
  assert.equal(bars.length, 3);
  bars.forEach((bar) => {
    assert.match(bar, /urlFieldInput="\{\{urlFieldInput\}\}" selectsAllOnFocus="\{\{selectsAllOnFocus\}\}" isURLField="\{\{isURLField\}\}" isLoading="\{\{isLoading\}\}"/);
    assert.match(bar, /bind:stopbuttonclicked="onStopButtonClicked"/);
  });
  assert.match(markup, /wx:elif="\{\{launchSections\.length > 0\}\}"/);
  assert.match(markup, /wx:if="\{\{item\.isHistory\}\}" class="cyl-clear"[^>]*bindtap="onClear"/);
  assert.match(markup, /<cyl-tag-list configuration="\{\{item\.configuration\}\}" data-section="\{\{index\}\}" bind:tagtap="onLaunchTagTap"/);
  // the sections come before the page's own launch view
  assert.ok(markup.indexOf('launchSections.length > 0') < markup.indexOf('wx:elif="{{showsLaunch}}"'));
});
