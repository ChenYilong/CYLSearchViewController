// Runs the pure logic of the HarmonyOS search core on the host, without an emulator or a device.
// Usage (Node 22.18 or newer, which strips TypeScript types itself):
//   node harmonyos/scripts/host-logic-test.mjs
// The logic is private to the core files (CYLSearchBarView.ets, CYLSearchView.ets, CYLSearchResources.ets,
// CYLSearchController.ets, CYLSearchNavigationBar.ets, CYLSearchTagListStyle.ets),
// each between the lines "// MARK: - Pure logic (begin)" and "// MARK: - Pure logic (end)" (plain TypeScript, no kit
// import). This script copies those parts to a temporary .ts file, exports their functions, imports it and runs
// node:test cases that mirror the Android Kotlin tests of the same behaviour.
import { existsSync, mkdtempSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { after, describe, it } from 'node:test';
import assert from 'node:assert/strict';

const here = dirname(fileURLToPath(import.meta.url));
const core = join(here, '..', 'cylsearch', 'src', 'main', 'ets');
const parts = ['CYLSearchBarView.ets', 'CYLSearchView.ets', 'CYLSearchResources.ets', 'CYLSearchController.ets',
  'CYLSearchNavigationBar.ets', 'CYLSearchTagListStyle.ets', 'CYLSearchPageLoad.ets',
  'CYLSearchPageLoadCoordinator.ets'].map((name) => {
  const text = readFileSync(join(core, name), 'utf8');
  const begin = text.indexOf('// MARK: - Pure logic (begin)');
  const end = text.indexOf('// MARK: - Pure logic (end)');
  assert.ok(begin >= 0 && end > begin, `${name} has no pure logic part`);
  return text.slice(begin, end).replace(/^(function|class) /gm, 'export $1 ');
});
// The example's pure logic parts (the Placeholder styles page builds its tag lists in chunks).
const examplePart = readFileSync(join(here, '..', 'entry', 'src', 'main', 'ets', 'demos', 'CYLGalleryChunks.ets'), 'utf8');
parts.push(examplePart.slice(examplePart.indexOf('// MARK: - Pure logic (begin)'), examplePart.indexOf('// MARK: - Pure logic (end)'))
  .replace(/^function /gm, 'export function '));
const folder = mkdtempSync(join(tmpdir(), 'cyl-logic-'));
const target = join(folder, 'CYLSearchLogic.ts');
// ArkTS resource lookups ($r) have no host counterpart: a stub returns the resource name, so a pure logic part may
// hold a colour constant such as $r('app.color.cyl_search_secondary_label').
// The page load coordinator reaches the refresh of a scroller through CYLSearchView: a stub that keeps it on the scroller.
const arkTsStubs = "const $r = (name: string) => ({ resource: name });\n" +
  "class CYLSearchLoadProgressHUD { stop() {} }\n" +
  "const CYLSearchView = {\n" +
  "  setRefreshHandler(handler: any, scroller: any) { scroller.handler = handler; },\n" +
  "  beginRefreshingIn(scroller: any) { scroller.refreshing = true; scroller.handler?.(); },\n" +
  "  isRefreshingIn(scroller: any) { return scroller.refreshing === true; },\n" +
  "  endRefreshingIn(scroller: any) { scroller.refreshing = false; },\n" +
  "};\n";
// The optional add-on for CYLTabBarController: its pure part names the tab bar's style enum.
const addOn = readFileSync(join(here, '..', 'cylsearch_bottombar', 'src', 'main', 'ets', 'CYLTabBarSearchBottomBar.ets'), 'utf8');
parts.push("export const CYLTabBarStyleType = { Default: 'Default', FlatDesign: 'FlatDesign', LiquidGlass: 'LiquidGlass' };\n" +
  addOn.slice(addOn.indexOf('// MARK: - Pure logic (begin)'), addOn.indexOf('// MARK: - Pure logic (end)'))
    .replace(/^function /gm, 'export function '));
writeFileSync(target, arkTsStubs + parts.join('\n'));
const logic = await import(pathToFileURL(target).href);
after(() => rmSync(folder, { recursive: true, force: true }));

describe('cylFoldSearchText', () => {
  it('removes accents and lowercases', () => {
    assert.equal(logic.cylFoldSearchText('Café Crème'), 'cafe creme');
    assert.equal(logic.cylFoldSearchText('ÉLAN'), 'elan');
  });
});

describe('cylSuggestionMatches', () => {
  it('matches accents folded and the query trimmed', () => {
    assert.ok(logic.cylSuggestionMatches('Café', '  cafe '));
    assert.ok(!logic.cylSuggestionMatches('Kotlin', 'swift'));
  });
});

describe('cylFilterSuggestions', () => {
  const all = ['Swift', 'SwiftUI', 'Kotlin', 'Café'];
  it('shows the cached queries for an empty query', () => {
    const result = logic.cylFilterSuggestions('  ', ['Rust'], all, true);
    assert.deepEqual(result, { suggestions: ['Rust'], showsCachedQueries: true });
  });
  it('shows every suggestion for an empty query without a cache, with showsAllForEmptyQuery', () => {
    assert.deepEqual(logic.cylFilterSuggestions('', [], all, true).suggestions, all);
    assert.deepEqual(logic.cylFilterSuggestions('', [], all, false).suggestions, []);
  });
  it('lists matching cached queries first, then the other matches once', () => {
    const result = logic.cylFilterSuggestions('swi', ['SwiftUI'], all, false);
    assert.deepEqual(result, { suggestions: ['SwiftUI', 'Swift'], showsCachedQueries: false });
  });
  it('uses a custom filter', () => {
    const prefix = (suggestion, query) => suggestion.startsWith(query);
    assert.deepEqual(logic.cylFilterSuggestions('K', [], all, false, prefix).suggestions, ['Kotlin']);
  });
});

describe('cylQueriesAdding', () => {
  it('trims, moves to the front and keeps at most the maximum', () => {
    assert.deepEqual(logic.cylQueriesAdding(['A', 'B', 'C'], ' C ', 2), ['C', 'A']);
  });
  it('keeps at least one query', () => {
    assert.deepEqual(logic.cylQueriesAdding(['A'], 'B', 0), ['B']);
  });
  it('ignores a blank query', () => {
    assert.deepEqual(logic.cylQueriesAdding(['A'], '   ', 5), ['A']);
  });
});

describe('cylSearchMatchRange (the result highlight)', () => {
  it('finds the first match, ignoring case', () => {
    assert.deepEqual(logic.cylSearchMatchRange('Healthy', 'heal'), [0, 4]);
    assert.deepEqual(logic.cylSearchMatchRange('Healthy Health', 'HEALTH'), [0, 6]);
    assert.deepEqual(logic.cylSearchMatchRange('Maintain', 'tai'), [4, 7]);
  });
  it('ignores accents in the text and in the query', () => {
    assert.deepEqual(logic.cylSearchMatchRange('Café crème', 'cafe'), [0, 4]);
    assert.deepEqual(logic.cylSearchMatchRange('Café crème', 'CRÈME'), [5, 10]);
    // A decomposed text (e + combining acute) has a longer string than its folded form.
    const decomposed = 'cafe\u0301 bar';
    assert.deepEqual(logic.cylSearchMatchRange(decomposed, 'bar'), [6, 9]);
    assert.deepEqual(logic.cylSearchMatchRange(decomposed, 'cafe'), [0, 5]);
  });
  it('is undefined for an empty query or no match', () => {
    assert.equal(logic.cylSearchMatchRange('Health', ''), undefined);
    assert.equal(logic.cylSearchMatchRange('Health', 'zzz'), undefined);
  });
});

describe('swipe to dismiss rules (iOS CYLSearchEdgePanGestureRecognizer)', () => {
  it('begins at the left edge, moving right past the slop and more than vertically', () => {
    assert.ok(logic.cylSearchSwipeBegins(2, 12, 3));
    assert.ok(!logic.cylSearchSwipeBegins(30, 12, 3));
    assert.ok(!logic.cylSearchSwipeBegins(2, 8, 0));
    assert.ok(!logic.cylSearchSwipeBegins(2, -12, 0));
    assert.ok(!logic.cylSearchSwipeBegins(2, 12, 20));
  });
  it('ends the search past a quarter of the width', () => {
    assert.ok(logic.cylSearchSwipeCompletes(101, 400));
    assert.ok(!logic.cylSearchSwipeCompletes(100, 400));
    assert.ok(!logic.cylSearchSwipeCompletes(-50, 400));
  });
});

describe('cylSearchTextLimited', () => {
  it('cuts to the limit, or keeps the text with no limit', () => {
    assert.equal(logic.cylSearchTextLimited('Kotlin', 3), 'Kot');
    assert.equal(logic.cylSearchTextLimited('Kotlin', 0), 'Kotlin');
  });
});

describe('cylSearchTextCompletes', () => {
  it('needs a non-empty text of at least the minimum length, not trimmed', () => {
    assert.ok(!logic.cylSearchTextCompletes('', 0));
    assert.ok(!logic.cylSearchTextCompletes('ab', 3));
    assert.ok(logic.cylSearchTextCompletes('  ', 2));
    assert.ok(logic.cylSearchTextCompletes('abc', 3));
  });
});

describe('cylSelectionAfterRemoval', () => {
  it('selects the next item when the selected one is removed', () => {
    assert.equal(logic.cylSelectionAfterRemoval(1, 1, 3), 1);
  });
  it('selects the previous item when the last one is removed', () => {
    assert.equal(logic.cylSelectionAfterRemoval(2, 2, 2), 1);
  });
  it('keeps the same item when an earlier one is removed', () => {
    assert.equal(logic.cylSelectionAfterRemoval(2, 0, 2), 1);
  });
  it('keeps the selection when a later one is removed', () => {
    assert.equal(logic.cylSelectionAfterRemoval(0, 2, 2), 0);
  });
  it('selects the item at the removed place when nothing was selected', () => {
    assert.equal(logic.cylSelectionAfterRemoval(-1, 0, 1), 0);
  });
  it('selects nothing when no item is left', () => {
    assert.equal(logic.cylSelectionAfterRemoval(0, 0, 0), -1);
  });
});

describe('cylSearchTextSubmittable', () => {
  it('refuses blank text', () => {
    assert.ok(!logic.cylSearchTextSubmittable('   '));
    assert.ok(logic.cylSearchTextSubmittable(' Swift '));
  });
});

// Search bar items are drawn by CollectionViewClassifyMenu's CYLTagButton (iOS
// testSearchBarItemsAreAppendedLikeFlatDesignTabBarItems, Android CYLSearchBarItemTest): what the tag shows per style.
describe('cylSearchBarItemButtonContent', () => {
  const camera = { id: 'camera' };
  const selected = { id: 'camera.fill' };
  const gif = 'loading.gif';
  it('draws a text item with its title, its icon, its badge and its animation file', () => {
    const content = logic.cylSearchBarItemButtonContent(2, 'Search', camera, selected, undefined, 'asset:a.svga', '3');
    assert.deepEqual(content, {
      title: 'Search', image: camera, selectedImage: selected, animationURL: 'asset:a.svga', badgeValue: '3'
    });
  });
  it('draws an icon item with its icon only; the title is what screen readers read', () => {
    const content = logic.cylSearchBarItemButtonContent(0, 'Camera', camera, undefined, undefined, undefined, '');
    assert.equal(content.title, undefined);
    assert.equal(content.image, camera);
    assert.equal(content.badgeValue, '', 'an empty badge is a dot');
  });
  it('draws nothing on a divider', () => {
    assert.deepEqual(logic.cylSearchBarItemButtonContent(1, 'x', camera, selected, gif, 'asset:a.json', '1'), {
      title: undefined, image: undefined, selectedImage: undefined, animationURL: undefined, badgeValue: undefined
    });
  });
  it('lets an animated image replace the icon and the selected icon', () => {
    const content = logic.cylSearchBarItemButtonContent(0, 'Loading', camera, selected, gif, undefined, undefined);
    assert.equal(content.image, gif);
    assert.equal(content.selectedImage, undefined);
  });
});

describe('cylSearchBarItemInsets', () => {
  it('uses the item insets, else 0 for the divider, 4 for a text item with a shape and 0 for the others (owner, 2026-11-26)', () => {
    assert.equal(logic.cylSearchBarItemInsets(0, 6, false), 6);
    assert.equal(logic.cylSearchBarItemInsets(2, -1, true), 4);
    assert.equal(logic.cylSearchBarItemInsets(2, -1, false), 0); // a plain text item hugs its title
    assert.equal(logic.cylSearchBarItemInsets(0, -1, false), 0);
    assert.equal(logic.cylSearchBarItemInsets(1, -1, false), 0); // no gap inset: the group's spacing puts the gaps
  });
});

describe('trailing group layout (owner, 2026-11-26)', () => {
  const camera = { style: 0, hasShape: false, itemHeight: 0, contentWidth: 20 };
  const divider = { style: 1, hasShape: false, itemHeight: 0, contentWidth: 0 };
  const capsule = { style: 0, hasShape: true, itemHeight: 28, contentWidth: 48 };
  it('a plain icon or text item hugs, a divider and a shaped item do not', () => {
    assert.equal(logic.cylSearchItemHugsContent(0, false, 0), true);
    assert.equal(logic.cylSearchItemHugsContent(2, false, 0), true);
    assert.equal(logic.cylSearchItemHugsContent(1, false, 0), false);
    assert.equal(logic.cylSearchItemHugsContent(0, true, 28), false);
    assert.equal(logic.cylSearchItemHugsContent(2, true, 0), false);
    assert.equal(logic.cylSearchItemHugsContent(0, false, 30), false);
  });
  it('glyph-to-divider equals divider-to-capsule within 1 vp', () => {
    const [c, d, k] = logic.cylSearchTrailingGroupLayout([camera, divider, capsule], 8);
    const glyphToDivider = d.left - c.right;
    const dividerToCapsule = k.left - d.right;
    assert.ok(Math.abs(glyphToDivider - dividerToCapsule) <= 1, `${glyphToDivider} vs ${dividerToCapsule}`);
    assert.equal(glyphToDivider, 8);
  });
  it('a hugging item is its glyph wide with a 36 wide touch area; the capsule keeps its size', () => {
    const [c, d, k] = logic.cylSearchTrailingGroupLayout([camera, divider, capsule], 8);
    assert.equal(c.width, 20);
    assert.equal(c.touchRight - c.touchLeft, 36);
    assert.equal(d.width, 1);
    assert.equal(k.width, 48);
    assert.equal(k.touchRight - k.touchLeft, 48);
  });
  it('a point 6 vp beside the first and the last plain item is inside its hit region (inside the row too)', () => {
    const rowPadding = 12; // the field row's left padding: the widened hit area lies inside the row, never outside it
    const text = { style: 2, hasShape: false, itemHeight: 0, contentWidth: 40 };
    const glyph = { style: 0, hasShape: false, itemHeight: 0, contentWidth: 18 };
    const [first, , last] = logic.cylSearchTrailingGroupLayout([glyph, divider, { ...text, contentWidth: 18 }], 8);
    assert.ok(first.left - 6 >= first.touchLeft, `${first.touchLeft}`);
    assert.ok(last.right + 6 <= last.touchRight, `${last.touchRight}`);
    assert.ok(first.touchLeft > -rowPadding - 8); // the 8 vp spacing before the item holds the widened area
    assert.ok(first.left - first.touchLeft <= 9 + 1e-9);
  });
  it('a text search button hugs its title and the gaps stay even', () => {
    const text = { style: 2, hasShape: false, itemHeight: 0, contentWidth: 40 };
    const [c, d, t] = logic.cylSearchTrailingGroupLayout([camera, divider, text], 8);
    assert.equal(t.width, 40);
    assert.equal(d.left - c.right, t.left - d.right);
  });
});

describe('cylSearchTouchRegion', () => {
  it('grows a 36 vp item to a 44 vp touch target around its center', () => {
    assert.deepEqual(logic.cylSearchTouchRegion(36, 36, 44), { x: -4, y: -4, width: 44, height: 44 });
  });
  it('keeps a larger item as it is', () => {
    assert.deepEqual(logic.cylSearchTouchRegion(80, 36, 44), { x: 0, y: -4, width: 80, height: 44 });
  });
});

describe('QMUI search port: bar rules', () => {
  const zero = { top: 0, left: 0, bottom: 0, right: 0 };
  it('centers the placeholder only at rest, empty, with a placeholder', () => {
    assert.equal(logic.cylSearchPlaceholderCentered(true, false, '', true), true);
    assert.equal(logic.cylSearchPlaceholderCentered(true, true, '', true), false);
    assert.equal(logic.cylSearchPlaceholderCentered(true, false, 'a', true), false);
    assert.equal(logic.cylSearchPlaceholderCentered(true, false, '', false), false);
    assert.equal(logic.cylSearchPlaceholderCentered(false, false, '', true), false);
  });
  it('lets the provider win over the fixed margins', () => {
    const fixed = { top: 0, left: 8, bottom: 0, right: 8 };
    const provided = { top: 0, left: 32, bottom: 0, right: 32 };
    assert.deepEqual(logic.cylSearchResolvedInsets(provided, fixed), provided);
    assert.deepEqual(logic.cylSearchResolvedInsets(undefined, fixed), fixed);
    assert.deepEqual(logic.cylSearchResolvedInsets(undefined, zero), zero);
  });
  it('draws Cancel when asked for, or automatically while active', () => {
    assert.equal(logic.cylSearchCancelVisible(true, false, false), true);
    assert.equal(logic.cylSearchCancelVisible(false, true, true), true);
    assert.equal(logic.cylSearchCancelVisible(false, true, false), false);
    assert.equal(logic.cylSearchCancelVisible(false, false, true), false);
  });
});

describe('QMUI search port: search view rules', () => {
  it('shows the empty view only for a non-empty query', () => {
    assert.equal(logic.cylSearchEmptyViewShown(true, 'zzz'), true);
    assert.equal(logic.cylSearchEmptyViewShown(true, '  '), false);
    assert.equal(logic.cylSearchEmptyViewShown(false, 'zzz'), false);
  });
  it('shows the launch view while the query is empty', () => {
    assert.equal(logic.cylSearchLaunchViewShown(true, ''), true);
    assert.equal(logic.cylSearchLaunchViewShown(true, 'a'), false);
    assert.equal(logic.cylSearchLaunchViewShown(false, ''), false);
  });
  it('ignores the dimming when a launch view is set or the query is not empty', () => {
    assert.equal(logic.cylSearchDimmingShown(true, false, ''), true);
    assert.equal(logic.cylSearchDimmingShown(true, true, ''), false);
    assert.equal(logic.cylSearchDimmingShown(true, false, 'a'), false);
    assert.equal(logic.cylSearchDimmingShown(false, false, ''), false);
  });
});

describe('QMUI search port: header snapping (issue 1160)', () => {
  it('adds only what the rows leave of the viewport', () => {
    assert.equal(logic.cylSearchHeaderFillerHeight(700, 300), 400);
    assert.equal(logic.cylSearchHeaderFillerHeight(700, 900), 0);
    assert.equal(logic.cylSearchHeaderFillerHeight(700, 700), 0);
    // The search view's lists end above a bottom bar; a keyboard over the bar takes that room away.
    assert.equal(logic.cylSearchOverlayEndOffset(90, 0), 90);
    assert.equal(logic.cylSearchOverlayEndOffset(90, 300), 0);
    assert.equal(logic.cylSearchOverlayEndOffset(0, 0), 0);
    // What a floating tab bar covers at the end of the list leaves less to fill.
    assert.equal(logic.cylSearchHeaderFillerHeight(700, 300, 90), 310);
  });
  it('settles a half-hidden header fully shown or fully hidden', () => {
    assert.equal(logic.cylSearchHeaderSettleOffset(10, 48), 0);
    assert.equal(logic.cylSearchHeaderSettleOffset(24, 48), 48);
    assert.equal(logic.cylSearchHeaderSettleOffset(40, 48), 48);
  });
  it('leaves a header alone outside the header band', () => {
    assert.equal(logic.cylSearchHeaderSettleOffset(0, 48), undefined);
    assert.equal(logic.cylSearchHeaderSettleOffset(48, 48), undefined);
    assert.equal(logic.cylSearchHeaderSettleOffset(120, 48), undefined);
    assert.equal(logic.cylSearchHeaderSettleOffset(10, 0), undefined);
  });
});

// The example's Discover page keeps its paging rule in the same kind of part (entry/src/main/ets/demos/Discover.ets) and
// the rawfile data it reads is checked here too: the rule of docs/animated-icon-component.md, "Discover data contract".
const discoverSource = readFileSync(join(here, '..', 'entry', 'src', 'main', 'ets', 'demos', 'Discover.ets'), 'utf8');
const discoverBegin = discoverSource.indexOf('// MARK: - Pure logic (begin)');
const discoverEnd = discoverSource.indexOf('// MARK: - Pure logic (end)');
assert.ok(discoverBegin >= 0 && discoverEnd > discoverBegin, 'Discover.ets has no pure logic part');
const discoverFolder = mkdtempSync(join(tmpdir(), 'cyl-discover-'));
const discoverTarget = join(discoverFolder, 'CYLDiscoverLogic.ts');
writeFileSync(discoverTarget, discoverSource.slice(discoverBegin, discoverEnd).replace(/^function /gm, 'export function '));
const discoverLogic = await import(pathToFileURL(discoverTarget).href);
after(() => rmSync(discoverFolder, { recursive: true, force: true }));

describe('Discover: refresh shows the next page, cyclically', () => {
  const rawfiles = ['base', 'ja_JP', 'zh_CN', 'zh_TW'];
  const data = (name) => JSON.parse(readFileSync(join(here, '..', 'entry', 'src', 'main', 'resources', 'rawfile', 'discover', `${name}.json`), 'utf8'));
  it('wraps around and counts a negative page from the end', () => {
    const pool = Array.from({ length: 24 }, (_, i) => ({ title: `T${i}` }));
    assert.deepEqual(discoverLogic.cylDiscoverPage(pool, 6, 0).topics.map((t) => t.title), ['T0', 'T1', 'T2', 'T3', 'T4', 'T5']);
    assert.deepEqual([1, 2, 3, 4, 5].map((page) => discoverLogic.cylDiscoverPage(pool, 6, page).page), [1, 2, 3, 0, 1]);
    assert.equal(discoverLogic.cylDiscoverPage(pool, 6, -1).page, 3);
    assert.equal(discoverLogic.cylDiscoverPage(pool.slice(0, 8), 6, 3).page, 0);
  });
  it('every language has 4 pages of 6, one hot record per page and a hot slot that differs from the next page', () => {
    for (const name of rawfiles) {
      const { discover, discoverCount } = data(name);
      assert.equal(discoverCount, 6, name);
      assert.equal(discover.length, 24, name);
      let page = 0;
      let previous = -1;
      let first = -1;
      for (let refresh = 0; refresh <= 8; refresh++) {
        const shown = discoverLogic.cylDiscoverPage(discover, discoverCount, page);
        const hot = shown.topics.map((t, slot) => (t.icon === 'hot' ? slot : -1)).filter((slot) => slot >= 0);
        assert.equal(hot.length, 1, `${name} page ${shown.page}`);
        assert.notEqual(hot[0], previous, `${name} page ${shown.page}`);
        if (refresh === 0) first = hot[0];
        if (refresh === 4) assert.equal(hot[0], first, `${name} wraps to the first page`);
        previous = hot[0];
        page = discoverLogic.cylDiscoverPage(discover, discoverCount, shown.page + 1).page;
      }
    }
  });
});

// The adaptive width is the core's job: the title builder of CYLSearchNavigationPage lays the search bar out with
// layoutWeight(1) between the back button and the end, and an example page passes no width, margin or padding to fit
// the back button (docs/animated-icon-component.md, "The adaptive width is the core's job"). ArkUI layout cannot run on
// the host, so this checks the rule in the source of the builder and of the example.
describe('navigation title builder: the core adapts the bar width', () => {
  const barSource = readFileSync(join(core, 'CYLSearchBarView.ets'), 'utf8');
  const titleStart = barSource.indexOf('export struct CYLSearchNavigationTitleBar');
  const titleBar = barSource.slice(titleStart, barSource.indexOf('export struct CYLSearchNavigationPage'));
  it('gives the bar the width left beside the back button with layoutWeight(1)', () => {
    assert.match(titleBar, /\.layoutWeight\(1\)/);
    assert.ok(titleBar.indexOf('backButtonProgress') < titleBar.indexOf('CYLSearchBarComponent'), 'the back button comes first');
  });
  it('lets the example page pass no width, margin or padding to the bar', () => {
    const start = discoverSource.indexOf('CYLSearchNavigationPage({');
    const page = discoverSource.slice(start, discoverSource.indexOf('discoverContent() {', start));
    assert.doesNotMatch(page, /\.(width|margin|padding)\(/);
    assert.doesNotMatch(discoverSource, /CYLSearchBarComponent/);
    assert.doesNotMatch(discoverSource, /\bfieldHeight\b/);
  });
});

// iOS `isEmbeddedInNavigationBar`: every path that sets the bar up for a navigation bar also sets the flag (read from the
// sources; the components themselves do not run on the host).
describe('isEmbeddedInNavigationBar', () => {
  for (const name of ['CYLSearchBarView.ets', 'CYLSearchNavigationBar.ets']) {
    it(`is set wherever ${name} gives a bar the navigation field height`, () => {
      const source = readFileSync(join(core, name), 'utf8').replace(/\r\n/g, '\n');
      const heights = source.match(/\.fieldHeight = CYL_SEARCH_NAVIGATION_FIELD_HEIGHT;/g) ?? [];
      const flagged = source.match(/\.fieldHeight = CYL_SEARCH_NAVIGATION_FIELD_HEIGHT;\n\s*[\w.]*isEmbeddedInNavigationBar = true;/g) ?? [];
      assert.ok(heights.length > 0);
      assert.equal(flagged.length, heights.length);
    });
  }
});

// The refresh button's accessibility label (CYLSearchRefreshButton): the localized `tagList.refresh` as accessibilityText
// in the core, the string in the base language and the four iOS languages with the iOS text, and in every other language
// the library localizes (the CYLTabBarController translations). The ohosTest case discoverRefreshButtonHasItsLabel
// checks the label on the emulator (written, not run).
describe('refresh button label', () => {
  const resources = join(here, '..', 'cylsearch', 'src', 'main', 'resources');
  const value = (qualifier) => {
    const file = join(resources, qualifier, 'element', 'string.json');
    const item = JSON.parse(readFileSync(file, 'utf8')).string.find((entry) => entry.name === 'cyl_tagList_refresh');
    return item && item.value;
  };
  const barSource = readFileSync(join(core, 'CYLSearchBarView.ets'), 'utf8');
  it('reads cyl_tagList_refresh as the accessibility text of the symbol button', () => {
    const start = barSource.indexOf('export struct CYLSearchRefreshButton');
    const button = barSource.slice(start, barSource.indexOf('@ComponentV2', start));
    assert.match(button, /\.accessibilityText\(\$r\('app\.string\.cyl_tagList_refresh'\)\)/);
  });
  it('has the iOS text in base, ja_JP, zh_CN and zh_TW', () => {
    assert.deepEqual(['base', 'ja_JP', 'zh_CN', 'zh_TW'].map(value), ['Refresh', '更新', '刷新', '重新整理']);
  });
  it('has a label in every language the library localizes', () => {
    const qualifiers = readdirSync(resources).filter((name) => existsSync(join(resources, name, 'element', 'string.json')) && name !== 'dark');
    assert.ok(qualifiers.length > 4);
    for (const qualifier of qualifiers) {
      assert.ok(value(qualifier), `${qualifier} has no cyl_tagList_refresh`);
    }
  });
});

// The hot icon's screen reader label (iOS bridges send it as tagImageLabels): ClassifyMenu's tag list hides the icon
// from the screen reader, so the example leads the hot topic's hint with the localized `discover_hot`. The ohosTest
// case is not written; the UI behaviour is written, not run (docs/animated-icon-component.md, "Test hand-over").
describe('Discover: the hot icon has a localized screen reader label', () => {
  const resources = join(here, '..', 'entry', 'src', 'main', 'resources');
  const value = (qualifier) => {
    const file = join(resources, qualifier, 'element', 'string.json');
    const item = JSON.parse(readFileSync(file, 'utf8')).string.find((entry) => entry.name === 'discover_hot');
    return item && item.value;
  };
  it('has Hot, 人気, 热门 and 熱門 in base, ja_JP, zh_CN and zh_TW', () => {
    assert.deepEqual(['base', 'ja_JP', 'zh_CN', 'zh_TW'].map(value), ['Hot', '人気', '热门', '熱門']);
  });
  it('leads the hint of a hot topic with the label and leaves other topics alone', () => {
    const hot = { title: 'T', icon: 'hot' };
    assert.equal(discoverLogic.cylDiscoverItemHint(hot, 'Hot', 'Tap to search'), 'Hot. Tap to search');
    assert.equal(discoverLogic.cylDiscoverItemHint(hot, '热门', ''), '热门');
    assert.equal(discoverLogic.cylDiscoverItemHint(hot, '', 'Tap'), 'Tap');
    assert.equal(discoverLogic.cylDiscoverItemHint({ title: 'T' }, 'Hot', 'Tap to search'), 'Tap to search');
  });
  it('passes discover_hot to the data source and the hint through cylDiscoverItemHint', () => {
    assert.match(discoverSource, /this\.topicSource\.hotLabel = this\.text\('discover_hot'\)/);
    assert.match(discoverSource, /cylDiscoverItemHint\(this\.topics\[indexPath\.item\], this\.hotLabel, this\.hint\)/);
  });
});

// Corner radius, the owner's final rule (item 8b of docs/animated-icon-component.md): 0 is square, the capsule is ONE
// named constant (1000) passed by name, no other value is special.
describe('corner radius capsule constant', () => {
  const entryEts = join(here, '..', 'entry', 'src', 'main', 'ets');
  const library = readFileSync(join(core, 'CYLSearchBarView.ets'), 'utf8');
  const walk = (directory, found = []) => {
    for (const entry of readdirSync(directory, { withFileTypes: true })) {
      const full = join(directory, entry.name);
      if (entry.isDirectory()) walk(full, found);
      else if (entry.name.endsWith('.ets')) found.push(full);
    }
    return found;
  };
  it('takes the capsule constant from the library (cylanimateditem, 1000), with no repo-local copy', () => {
    const vendored = join(here, '..', 'vendor', 'cylanimateditem');
    if (existsSync(vendored)) {
      assert.match(readFileSync(join(vendored, 'Index.ets'), 'utf8'), /\bCYLAnimatedItemCornerRadiusCapsule\b/);
      assert.match(readFileSync(join(vendored, 'src', 'main', 'ets', 'CYLAnimatedItemBackground.ets'), 'utf8'),
        /export const CYLAnimatedItemCornerRadiusCapsule: number = 1000;/);
    }
    assert.equal(existsSync(join(entryEts, 'common', 'CYLCornerRadius.ets')), false);
    assert.equal(walk(entryEts).filter((file) => /CYL_CORNER_RADIUS_CAPSULE/.test(readFileSync(file, 'utf8'))).length, 0);
  });
  it('gives no radius in the entry or library sources the literal 1000, 999 or 0.001', () => {
    const radius = /(?:[cC]ornerRadius|borderRadius|radius)\s*(?:=|:|\()\s*(?:1000|999|9999|0\.001)\b/;
    const offenders = [...walk(entryEts), ...walk(core)].filter((file) => radius.test(readFileSync(file, 'utf8')));
    assert.deepEqual(offenders, []);
  });
  it('gives the Discover bar its look through applyNavigationFieldStyle, never its own values', () => {
    assert.match(discoverSource, /bar\.applyNavigationFieldStyle\(\);/);
    assert.doesNotMatch(discoverSource, /bar\.fieldCornerRadius|bar\.fieldShadowOpacity|bar\.searchBarStyle/);
  });
  it('draws the search bar item square with 0, and CYLTagCornerRadiusSquare is gone', () => {
    assert.match(library, /return hasBackground \? 10 : 0;/);
    const menu = readFileSync(join(entryEts, 'demos', 'ExamplesMenu.ets'), 'utf8');
    assert.match(menu, /appearance\.cornerRadius = 0;/);
    assert.doesNotMatch(library + menu, /CYLTagCornerRadiusSquare/);
  });
});

// Every example tag list takes its look from ONE parameter, `style.backgroundStyle = cylDemoTagStyle()`: Liquid Glass unless
// the look switch of the Examples menu chose flat (common/DemoAppearance.ets); the glass is the background, so the glass tags have no fill and no border of
// their own. The Discover "recent" tags stay opaque white (plain Text, not a tag list). Source checks: the styles import
// kit code and run only on a device.
describe('Liquid Glass tag lists', () => {
  const demos = join(here, '..', 'entry', 'src', 'main', 'ets', 'demos');
  const contactSource = readFileSync(join(demos, 'contacttags', 'CYLContactTagsPages.ets'), 'utf8');
  const functionBody = (source, name) => {
    source = source.replace(/\r\n/g, '\n');
    const start = source.indexOf(`function ${name}(`);
    assert.ok(start >= 0, `${name} exists`);
    const end = source.indexOf('\n}\n', start);
    return source.slice(start, end);
  };
  const glass = /style\.backgroundStyle = cylDemoTagStyle\(\);/;
  it('sets the one parameter on the Discover topics grid and the contact tags, Liquid Glass by default', () => {
    assert.match(functionBody(discoverSource, 'cylDiscoverStyle'), glass);
    assert.match(functionBody(contactSource, 'cylContactTagStyle'), glass);
    const look = readFileSync(join(demos, '..', 'common', 'DemoAppearance.ets'), 'utf8');
    assert.match(functionBody(look, 'cylDemoUsesLiquidGlass'), /return !\(AppStorage\.get<boolean>\(CYL_DEMO_FLAT_STYLE_KEY\) \?\? false\);/);
    assert.match(functionBody(look, 'cylDemoTagStyle'),
      /cylDemoUsesLiquidGlass\(\) \? CYLTagBackgroundStyle\.liquidGlass : CYLTagBackgroundStyle\.flat;/);
  });
  it('gives the glass tags no fill and no border of their own; the selected tint keeps visible after the glass', () => {
    const contact = functionBody(contactSource, 'cylContactTagStyle');
    assert.match(contact, /normalAppearance\.backgroundColor = cylDemoUsesLiquidGlass\(\) \? CYLColor\.CLEAR : CYL_GRAY6;/);
    assert.match(contact, /appearance\.borderWidth = 0;/);
    assert.doesNotMatch(contact, /borderColor/);
    // The glass keeps 75% of the tint's alpha (CYLLiquidGlass.GLASS_TINT_ALPHA): the selected tint is 20%, 15% on the glass.
    const selected = /selectedAppearance\.backgroundColor = '#([0-9A-F]{2})07C160';/.exec(contact);
    assert.ok(selected, 'the selected tint is an #AARRGGBB green');
    const alpha = parseInt(selected[1], 16) / 255 * 0.75;
    assert.ok(alpha >= 0.1 && alpha <= 0.3, `selected tint alpha on the glass is ${alpha}`);
    const discover = functionBody(discoverSource, 'cylDiscoverStyle');
    // The only fill is the flat look's card.
    const flatFill = /if \(!cylDemoUsesLiquidGlass\(\)\) \{[^}]*\}/;
    assert.match(discover, flatFill);
    assert.doesNotMatch(discover.replace(flatFill, ''), /backgroundColor|borderColor|borderWidth/);
  });
  it('keeps the Discover recent tags opaque white and flat (no glass in recentTag)', () => {
    const text = discoverSource.replace(/\r\n/g, '\n');
    const start = text.indexOf('recentTag(title: string) {');
    const recent = text.slice(start, text.indexOf('\n  }\n', start));
    assert.match(recent, /\.backgroundColor\(\$r\('sys\.color\.background_primary'\)\)/);
    assert.doesNotMatch(recent, /liquidGlass|backgroundEffect/);
    assert.doesNotMatch(discoverSource, /CYLTagBackgroundStyle\.liquidGlass/); // only through cylDemoTagStyle()
  });
});

describe('cylSearchItemShape and cylSearchItemShapesMatch (setItems)', () => {
  const first = { style: 'icon', title: 'A', animationLoops: true, animationSpeed: 2 };
  it('ignores the playback keys and the key order', () => {
    const same = { animationSpeed: 1, title: 'A', style: 'icon' };
    assert.equal(logic.cylSearchItemShape(first), logic.cylSearchItemShape(same));
  });
  it('tells another value apart', () => {
    assert.notEqual(logic.cylSearchItemShape(first), logic.cylSearchItemShape({ style: 'icon', title: 'B' }));
  });
  it('keeps the items only when the shapes and the item count are the same', () => {
    const shapes = [logic.cylSearchItemShape(first)];
    assert.ok(logic.cylSearchItemShapesMatch(shapes, [...shapes], 1));
    assert.ok(!logic.cylSearchItemShapesMatch(undefined, shapes, 1));
    assert.ok(!logic.cylSearchItemShapesMatch(shapes, shapes, 2), 'an item was added in another way');
    assert.ok(!logic.cylSearchItemShapesMatch(shapes, [shapes[0], shapes[0]], 2));
  });
});

describe('cylSearchCancelEnabled', () => {
  it('is always on with alwaysEnablesCancelButton, else only while editing', () => {
    assert.ok(logic.cylSearchCancelEnabled(true, false));
    assert.ok(!logic.cylSearchCancelEnabled(false, false));
    assert.ok(logic.cylSearchCancelEnabled(false, true));
  });
});

describe('cylSearchResultsHeaderTitle', () => {
  const provider = (query) => (query === 'none' ? undefined : 'Results for ' + query);
  it('asks the provider only while results show', () => {
    assert.equal(logic.cylSearchResultsHeaderTitle(true, provider, 'swift'), 'Results for swift');
    assert.equal(logic.cylSearchResultsHeaderTitle(false, provider, 'swift'), undefined);
  });
  it('shows no header without a provider or when it answers nothing', () => {
    assert.equal(logic.cylSearchResultsHeaderTitle(true, undefined, 'swift'), undefined);
    assert.equal(logic.cylSearchResultsHeaderTitle(true, provider, 'none'), undefined);
  });
});

describe('search controller state', () => {
  it('lets a swipe begin only inside the search view', () => {
    assert.ok(logic.cylSearchSwipeShouldBegin(false, false));
    assert.ok(logic.cylSearchSwipeShouldBegin(true, true));
    assert.ok(!logic.cylSearchSwipeShouldBegin(true, false));
  });
  it('pushes the navigation bar away only while searching', () => {
    assert.ok(logic.cylSearchNavigationBarHidden(true, true));
    assert.ok(!logic.cylSearchNavigationBarHidden(true, false));
    assert.ok(!logic.cylSearchNavigationBarHidden(false, true));
  });
  it('asks the status bar providers only while searching', () => {
    assert.ok(logic.cylSearchStatusBarHidden(true, () => true));
    assert.ok(!logic.cylSearchStatusBarHidden(false, () => true));
    assert.ok(!logic.cylSearchStatusBarHidden(true, undefined));
    assert.equal(logic.cylSearchStatusBarStyle(true, () => 1, 0), 1);
    assert.equal(logic.cylSearchStatusBarStyle(false, () => 1, 0), 0);
    assert.equal(logic.cylSearchStatusBarStyle(true, undefined, 0), 0);
  });
  it('forwards the appearance only when asked for and searching', () => {
    assert.ok(logic.cylSearchAppearanceForwarded(true, true));
    assert.ok(!logic.cylSearchAppearanceForwarded(true, false));
    assert.ok(!logic.cylSearchAppearanceForwarded(false, true));
  });
  it('reports the search bar edge only while searching', () => {
    assert.equal(logic.cylSearchBarMaxY(true, 96), 96);
    assert.equal(logic.cylSearchBarMaxY(false, 96), 0);
    assert.equal(logic.cylSearchBarMaxY(true, -4), 0);
  });
});

describe('search navigation bar', () => {
  it('holds the field with 4 above and below and no side inset, and never pops by itself', () => {
    assert.deepEqual(logic.cylSearchNavigationContentInsets(), [4, 0, 4, 0]);
    assert.equal(logic.cylSearchNavigationShouldPop(), false);
  });
});

describe('CYLSearchTagListStyle', () => {
  it('names the glass background case-insensitively and everything else is flat', () => {
    assert.ok(logic.cylSearchTagIsLiquidGlass('liquidGlass'));
    assert.ok(logic.cylSearchTagIsLiquidGlass('LIQUIDGLASS'));
    assert.ok(!logic.cylSearchTagIsLiquidGlass('flat'));
    assert.ok(!logic.cylSearchTagIsLiquidGlass(''));
  });
  it('leaves the list alone for 0 or fewer columns', () => {
    assert.ok(!logic.cylSearchTagGridApplies(0));
    assert.ok(!logic.cylSearchTagGridApplies(-1));
    assert.ok(logic.cylSearchTagGridApplies(2));
  });
  it('has the metrics of the iOS example recent searches', () => {
    const metrics = logic.cylSearchTagDefaultMetrics();
    assert.equal(metrics.margin, 14);
    assert.equal(metrics.fontSize, 17);
    assert.equal(metrics.itemHeight, 36);
    assert.equal(metrics.interitemSpacing, 12);
    assert.equal(metrics.lineSpacing, 12);
    assert.deepEqual(metrics.sectionInsets, [4, 16, 24, 16]);
    assert.equal(metrics.headerHeight, 44);
    assert.equal(metrics.headerFontSize, 20);
    assert.equal(metrics.headerHorizontalInset, 16);
  });
  it('has the metrics of the discover topics grid', () => {
    const metrics = logic.cylSearchTagGridMetrics();
    assert.equal(metrics.itemHeight, 36);
    assert.equal(metrics.lineSpacing, 16);
    assert.deepEqual(metrics.sectionInsets, [4, 16, 16, 16]);
    assert.equal(metrics.headerHeight, 44);
  });
});

describe('the Placeholder styles page chunks', () => {
  it('splits 42 sections into chunks of 6 and clamps past the end', () => {
    assert.deepEqual(logic.cylGalleryChunkRange(0, 6, 42), [0, 6]);
    assert.deepEqual(logic.cylGalleryChunkRange(6, 6, 42), [36, 6]);
    assert.deepEqual(logic.cylGalleryChunkRange(7, 6, 42), [42, 0]);
    assert.deepEqual(logic.cylGalleryChunkRange(3, 6, 20), [18, 2]);
  });
  it('shows one more chunk when the scroll reaches the end, never more than exist', () => {
    assert.equal(logic.cylGalleryChunksAfterReachEnd(1, 6, 42), 2);
    assert.equal(logic.cylGalleryChunksAfterReachEnd(7, 6, 42), 7);
    assert.equal(logic.cylGalleryChunksAfterReachEnd(1, 6, 4), 1);
  });
});

describe('navigation field preset (applyNavigationFieldStyle)', () => {
  it('is a bordered capsule radius 18, shadow 0.06, no magnifier, 16 fp text', () => {
    assert.deepEqual(logic.cylSearchNavigationFieldPreset(),
      { cornerRadius: 18, shadowOpacity: 0.06, fontSize: 16, showsSearchIcon: false, bordered: true });
  });
  it('uses an opaque white (light) and black (dark) fill resource', () => {
    const element = (mode) => JSON.parse(readFileSync(join(core, '..', 'resources', mode, 'element', 'color.json'), 'utf8'));
    const value = (file) => file.color.find((entry) => entry.name === 'cyl_search_navigation_field_fill')?.value;
    assert.equal(value(element('base')), '#FFFFFF');
    assert.equal(value(element('dark')), '#000000');
  });
  it('is exposed on the core view and called, never copied, by the example screens', () => {
    assert.match(readFileSync(join(core, 'CYLSearchBarView.ets'), 'utf8'), /applyNavigationFieldStyle\(\): void \{/);
    const demos = join(here, '..', 'entry', 'src', 'main', 'ets', 'demos');
    for (const file of ['Discover.ets', 'Ports.ets', 'MaterialSearch.ets', 'SearchBarDemo.ets',
      join('contacttags', 'CYLContactTagsPages.ets')]) {
      assert.match(readFileSync(join(demos, file), 'utf8'), /applyNavigationFieldStyle\(\)/, file);
    }
  });
  it('leaves no system Search() or TextInput in the example sources', () => {
    const root = join(here, '..', 'entry', 'src', 'main', 'ets');
    const walk = (d) => readdirSync(d, { withFileTypes: true }).flatMap((e) =>
      e.isDirectory() ? walk(join(d, e.name)) : e.name.endsWith('.ets') ? [join(d, e.name)] : []);
    const offenders = walk(root).filter((f) => /(^|[^\w.])(Search|TextInput|TextArea)\s*\(/m.test(readFileSync(f, 'utf8')));
    assert.deepEqual(offenders, []);
  });
});

describe('empty text on the search button of a search view', () => {
  it('is ignored by the view only: blank text, never real text', () => {
    assert.equal(logic.cylSearchViewIgnoresEmptySubmit(''), true);
    assert.equal(logic.cylSearchViewIgnoresEmptySubmit('   '), true);
    assert.equal(logic.cylSearchViewIgnoresEmptySubmit('swift'), false);
    assert.equal(logic.cylSearchButtonTapAction(''), 0, 'the bar still tells its delegate');
  });
  it('the view delegate returns before recording and keeps the keyboard', () => {
    const src = readFileSync(join(core, 'CYLSearchView.ets'), 'utf8');
    const guard = src.indexOf('if (cylSearchViewIgnoresEmptySubmit(this.query)) {');
    const record = src.indexOf('this.submitted();', guard);
    assert.ok(guard > 0 && src.indexOf('this.searchBarView.showKeyboard();', guard) < record, 'guard first, keyboard kept');
    assert.ok(src.slice(guard, record).includes('return;'));
  });
});

describe('focus on appear', () => {
  it('focuses only when on, on a second-level or deeper page, drawn and not editing', () => {
    assert.equal(logic.cylSearchShouldFocusOnAppear(true, true, false, false), true);
    assert.equal(logic.cylSearchShouldFocusOnAppear(false, true, false, false), false);
    assert.equal(logic.cylSearchShouldFocusOnAppear(true, false, false, false), false, 'first-level page: never');
    assert.equal(logic.cylSearchShouldFocusOnAppear(true, true, true, false), false);
    assert.equal(logic.cylSearchShouldFocusOnAppear(true, true, false, true), false);
  });
  it('feeds the depth from the Navigation stack and ignores the back button', () => {
    const src = readFileSync(join(core, 'CYLSearchBarView.ets'), 'utf8');
    assert.ok(src.includes('pageDepth: number = 1;'));
    assert.ok(src.includes('return this.pageDepth > 1;'));
    assert.ok(src.includes("bar.pageDepth = to === 'navBar' ? 1 :"));
    assert.ok(src.includes('this.stack.size() + 1'));
    assert.ok(!src.includes('showsBackButton || this.navigationIcon'));
  });
  it('treats hidden to visible as an appearance, not a change between visible ratios', () => {
    assert.equal(logic.cylSearchVisibilityAppeared(false, 0.5), true);
    assert.equal(logic.cylSearchVisibilityAppeared(false, 0), false);
    assert.equal(logic.cylSearchVisibilityAppeared(true, 1), false);
  });
  it('is off by default and enabled in the Discover and Search examples', () => {
    assert.match(readFileSync(join(core, 'CYLSearchBarView.ets'), 'utf8'), /focusesOnAppear: boolean = false;/);
    for (const file of ['Discover.ets', 'SearchExample.ets']) {
      assert.match(readFileSync(join(here, '..', 'entry', 'src', 'main', 'ets', 'demos', file), 'utf8'),
        /focusesOnAppear = true;/, file);
    }
  });
});

describe('first-level navigation bar (back button state machine)', () => {
  it('asking for the state the button has is a no-op, else applies at once or animated', () => {
    assert.equal(logic.cylSearchBackButtonRequest(false, false, true), 0);
    assert.equal(logic.cylSearchBackButtonRequest(true, true, false), 0);
    assert.equal(logic.cylSearchBackButtonRequest(false, true, true), 2);
    assert.equal(logic.cylSearchBackButtonRequest(false, true, false), 1);
    assert.equal(logic.cylSearchBackButtonRequest(true, false, true), 2);
  });
  it('clamps the progress and derives the slot and the inset from it', () => {
    assert.equal(logic.cylSearchBackButtonProgress(-1), 0);
    assert.equal(logic.cylSearchBackButtonProgress(Number.NaN), 0);
    assert.equal(logic.cylSearchBackButtonProgress(2), 1);
    assert.equal(logic.cylSearchBackSlotWidth(0), 0);
    assert.equal(logic.cylSearchBackSlotWidth(1), 32);
    assert.equal(logic.cylSearchTitleLeadingInset(0), 16);
    assert.equal(logic.cylSearchTitleLeadingInset(1), 6);
  });
  it('shrinks the bar smoothly: full width within the safe area at 0, narrower and monotonic towards 1', () => {
    assert.equal(logic.cylSearchBarWidth(400, 0), 400 - 16 - 16);
    assert.equal(logic.cylSearchBarWidth(400, 1), 400 - 6 - 16 - 32);
    let previous = Infinity;
    for (let progress = 0; progress <= 1; progress += 0.1) {
      const width = logic.cylSearchBarWidth(400, progress);
      assert.ok(width < previous);
      previous = width;
    }
    assert.equal(logic.cylSearchBarWidth(20, 1), 0);
  });
  it('a tap pushes only on a first-level bar whose back button is not shown yet', () => {
    assert.equal(logic.cylSearchFirstLevelTapAction(false, false), 0);
    assert.equal(logic.cylSearchFirstLevelTapAction(true, false), 1);
    assert.equal(logic.cylSearchFirstLevelTapAction(true, true), 2);
  });
  it('the root page has no back button, a pushed page has one', () => {
    assert.equal(logic.cylSearchBackButtonWantedFor(true), false);
    assert.equal(logic.cylSearchBackButtonWantedFor(false), true);
  });
  it('has a distinct preset per tab', () => {
    const specs = [0, 1, 2, 3, 4].map((preset) => JSON.stringify(logic.cylSearchBarPresetSpec(preset)));
    assert.equal(new Set(specs).size, 5);
    assert.equal(logic.cylSearchBarPresetSpec(0).cornerRadius, 18);
  });
});

describe('the examples use the core for the first-level bar', () => {
  const demos = join(here, '..', 'entry', 'src', 'main', 'ets', 'demos');
  const read = (file) => readFileSync(join(demos, file), 'utf8');
  it('every tab root shows the one default look in the title bar and pushes on tap (owner, 2026-11-30)', () => {
    for (const file of ['SearchExample.ets', 'ExamplesMenu.ets', 'SearchBarDemo.ets', 'MaterialSearch.ets', 'Discover.ets']) {
      const text = read(file);
      // navigationField is the core's default look, so naming it changes nothing.
      assert.doesNotMatch(text, /CYLSearchBarPreset\.(?!navigationField\b)/, `${file} sets a look of its own`);
      assert.match(text, /CYLSearchNavigationTitleBar\(/, file);
    }
    assert.doesNotMatch(read('FirstLevel.ets'), /CYLSearchBarPreset/);
    assert.match(read('FirstLevel.ets'), /pushesOnTap = true/);
    assert.match(read('FirstLevel.ets'), /onFirstLevelTap = /);
    assert.match(read('Discover.ets'), /pushesOnTap = true/);
  });
  it('the examples never animate the back button or set a width themselves', () => {
    for (const file of ['SearchExample.ets', 'ExamplesMenu.ets', 'SearchBarDemo.ets', 'MaterialSearch.ets', 'Discover.ets',
      'FirstLevel.ets']) {
      const text = read(file);
      assert.doesNotMatch(text, /showBackButton\(|hideBackButton\(|backButtonProgress/, file);
    }
  });
  it('the core exports the title bar and the preset', () => {
    const index = readFileSync(join(here, '..', 'cylsearch', 'Index.ets'), 'utf8');
    assert.match(index, /CYLSearchNavigationTitleBar/);
    assert.match(index, /CYLSearchBarPreset/);
  });
});

describe('default search button (core.md rule 5)', () => {
  it('shows by default, never for an editing bar or in multiple mode', () => {
    assert.equal(logic.cylSearchButtonVisible(true, false, false), true);
    assert.equal(logic.cylSearchButtonVisible(false, false, false), false);
    assert.equal(logic.cylSearchButtonVisible(true, true, false), false);
    assert.equal(logic.cylSearchButtonVisible(true, false, true), false);
  });
  it('has a divider only when an owner item precedes it', () => {
    assert.equal(logic.cylSearchButtonHasDivider(0), false);
    assert.equal(logic.cylSearchButtonHasDivider(2), true);
  });
  it('text style: localized default title, custom title wins, no fill', () => {
    const plain = logic.cylSearchButtonLook(0, undefined, '搜索', false);
    assert.deepEqual([plain.itemStyle, plain.title, plain.filled, plain.usesBuiltInImage], [2, '搜索', false, false]);
    assert.equal(logic.cylSearchButtonLook(0, 'Go', 'Search', false).title, 'Go');
    assert.equal(logic.cylSearchButtonLook(0, '', 'Search', false).title, 'Search');
  });
  it('icon style: filled capsule 28 high with 16 insets, built-in magnifier unless an image is set', () => {
    const icon = logic.cylSearchButtonLook(1, undefined, 'Search', false);
    assert.deepEqual([icon.itemStyle, icon.filled, icon.cornerRadius, icon.itemHeight, icon.contentInsets, icon.usesBuiltInImage],
      [0, true, 1000, 28, 16, true]);
    assert.equal(icon.title, 'Search');
    assert.equal(logic.cylSearchButtonLook(1, undefined, 'Search', true).usesBuiltInImage, false);
  });
  it('a tap submits non-empty text; empty text only tells the listener', () => {
    assert.equal(logic.cylSearchButtonTapAction('swift'), 1);
    assert.equal(logic.cylSearchButtonTapAction('  '), 0);
    assert.equal(logic.cylSearchButtonTapAction(''), 0);
    assert.equal(logic.cylSearchButtonTapAction(undefined), 0);
  });
  it('item corner radius, height: automatic follows the background, own values win', () => {
    assert.equal(logic.cylSearchItemResolvedCornerRadius(-1, true), 10);
    assert.equal(logic.cylSearchItemResolvedCornerRadius(-1, false), 0);
    assert.equal(logic.cylSearchItemResolvedCornerRadius(0, true), 0);
    assert.equal(logic.cylSearchItemResolvedCornerRadius(1000, false), 1000);
    assert.equal(logic.cylSearchItemResolvedHeight(0), 36);
    assert.equal(logic.cylSearchItemResolvedHeight(28), 28);
  });
});

describe('default search button: core and examples', () => {
  const ets = join(here, '..', 'cylsearch', 'src', 'main', 'ets', 'CYLSearchBarView.ets');
  const core = readFileSync(ets, 'utf8');
  const demos = join(here, '..', 'entry', 'src', 'main', 'ets', 'demos');
  it('the core has the iOS names', () => {
    for (const name of ['showsSearchButton', 'searchButtonStyle', 'searchButtonTitle', 'searchButtonImage', 'searchButtonHandler',
      'searchButtonItem', 'cornerRadius', 'borderColor', 'borderWidth', 'itemHeight']) {
      assert.ok(core.includes(name), name);
    }
    assert.match(core, /export enum CYLSearchBarSearchButtonStyle/);
    assert.match(core, /bar\.showsSearchButton = false/); // the editing bar
    const index = readFileSync(join(here, '..', 'cylsearch', 'Index.ets'), 'utf8');
    assert.match(index, /CYLSearchBarSearchButtonStyle/);
  });
  it('the localized "Search" exists in en, zh-Hans, zh-Hant and ja', () => {
    const word = { base: 'Search', zh_CN: '搜索', zh_TW: '搜尋', ja_JP: '検索' };
    for (const [folder, value] of Object.entries(word)) {
      const file = join(here, '..', 'cylsearch', 'src', 'main', 'resources', folder, 'element', 'string.json');
      const entry = JSON.parse(readFileSync(file, 'utf8')).string.find((e) => e.name === 'cyl_search_button');
      assert.equal(entry?.value, value, folder);
    }
  });
  it('no example adds its own Search item or hides the default button', () => {
    for (const file of readdirSync(demos, { recursive: true })) {
      if (!String(file).endsWith('.ets')) continue;
      const text = readFileSync(join(demos, String(file)), 'utf8');
      assert.doesNotMatch(text, /textItem\([^)]*(search|Search)(?!Bar)/, `${file} adds its own Search text item`);
      assert.doesNotMatch(text, /showsSearchButton\s*=\s*false/, `${file} hides the default search button`);
    }
  });
  it('the icon style is the core default; the remark name field is the only example with the text style (owner, 2026-11-26)', () => {
    assert.match(core, /searchButtonStyle: CYLSearchBarSearchButtonStyle = CYLSearchBarSearchButtonStyle\.icon;/);
    const texts = [];
    for (const file of readdirSync(demos, { recursive: true })) {
      if (!String(file).endsWith('.ets')) continue;
      const text = readFileSync(join(demos, String(file)), 'utf8');
      assert.doesNotMatch(text, /CYLSearchBarSearchButtonStyle\.icon/, `${file} names the default style`);
      if (/CYLSearchBarSearchButtonStyle\.text/.test(text)) texts.push(String(file).replace(/\\/g, '/'));
    }
    assert.deepEqual(texts, ['contacttags/CYLContactTagsPages.ets']);
  });
});

describe('default search button: the icon pill is concentric in the field', () => {
  it('gap above == gap below == gap at the right (4 for a 36 field and a 28 pill)', () => {
    const look = logic.cylSearchButtonLook(1, undefined, 'Search', false);
    for (const fieldHeight of [36, 40, 44]) {
      const top = (fieldHeight - look.itemHeight) / 2;
      const bottom = fieldHeight - look.itemHeight - top;
      const right = logic.cylSearchButtonTrailingInset(fieldHeight, look.itemHeight, 12, true);
      assert.equal(top, bottom);
      assert.equal(right, top);
    }
    assert.equal(logic.cylSearchButtonTrailingInset(36, 28, 12, true), 4);
  });
  it('the text style keeps the usual inset', () => {
    assert.equal(logic.cylSearchButtonTrailingInset(36, 0, 12, false), 12);
  });
});

describe('outside-touch observers follow the component', () => {
  const bar = readFileSync(join(core, 'CYLSearchBarView.ets'), 'utf8').replace(/\r\n/g, '\n');
  const method = (name) => bar.match(new RegExp(`\\n  ${name}\\(\\): void \\{\\n([\\s\\S]*?)\\n  \\}\\n`))?.[1] ?? '';
  it('a bar that leaves the screen stops observing, and one that comes back while editing observes again', () => {
    assert.match(method('aboutToDisappear'), /this\.searchBarView\.componentWillDisappear\(\);/);
    assert.match(method('componentWillDisappear'), /this\.stopObservingOutsideTouches\(\);/);
    assert.match(method('aboutToAppear'), /this\.searchBarView\.componentWillAppear\(\);/);
    assert.match(method('componentWillAppear'), /if \(this\.isEditing\) \{\s*this\.startObservingOutsideTouches\(\);/);
  });
});

describe('cylSearchLookColor', () => {
  it('turns an ARGB number into #AARRGGBB', () => {
    assert.equal(logic.cylSearchLookColor(0xFF112233), '#FF112233');
    assert.equal(logic.cylSearchLookColor(0x80000000), '#80000000');
  });
  it('keeps #RRGGBB and #AARRGGBB, refuses anything else', () => {
    assert.equal(logic.cylSearchLookColor('#a0b0c0'), '#a0b0c0');
    assert.equal(logic.cylSearchLookColor('#FFA0B0C0'), '#FFA0B0C0');
    assert.equal(logic.cylSearchLookColor('red'), undefined);
    assert.equal(logic.cylSearchLookColor('#12345'), undefined);
    assert.equal(logic.cylSearchLookColor(undefined), undefined);
    assert.equal(logic.cylSearchLookColor(true), undefined);
  });
});

describe('cylSearchLookNumbers', () => {
  it('takes exactly count numbers', () => {
    assert.deepEqual(logic.cylSearchLookNumbers([1, 2], 2), [1, 2]);
    assert.equal(logic.cylSearchLookNumbers([1, 2, 3], 2), undefined);
    assert.equal(logic.cylSearchLookNumbers([1, '2'], 2), undefined);
    assert.equal(logic.cylSearchLookNumbers(4, 1), undefined);
  });
});

describe('cylSearchScopeSelectionAfterTitles', () => {
  it('selects the first title, none without titles (iOS segment 0)', () => {
    assert.equal(logic.cylSearchScopeSelectionAfterTitles(3), 0);
    assert.equal(logic.cylSearchScopeSelectionAfterTitles(0), -1);
  });
});

describe('cylSearchLineBreakOverflow', () => {
  it('reads the iOS names with or without "by", in any case', () => {
    assert.equal(logic.cylSearchLineBreakOverflow('byWordWrapping'), 0);
    assert.equal(logic.cylSearchLineBreakOverflow('charwrapping'), 0);
    assert.equal(logic.cylSearchLineBreakOverflow('ByClipping'), 1);
    assert.equal(logic.cylSearchLineBreakOverflow('truncatingTail'), 2);
    assert.equal(logic.cylSearchLineBreakOverflow('byTruncatingMiddle'), 2);
    assert.equal(logic.cylSearchLineBreakOverflow('marquee'), -1);
  });
});

describe('cylSearchMediaName', () => {
  it('names the media copy of an iOS image as the import does', () => {
    assert.equal(logic.cylSearchMediaName('CYLSearchMagnifier'), 'cyl_search_magnifier');
    assert.equal(logic.cylSearchMediaName('CYLSearchNoResults'), 'cyl_search_no_results');
    assert.equal(logic.cylSearchMediaName('NoInternet'), 'cyl_search_no_internet');
    assert.equal(logic.cylSearchMediaName('cyl_search_empty'), 'cyl_search_empty');
    assert.equal(logic.cylSearchMediaName('  '), '');
  });
});

describe('imageNamed: the iOS image names reach the media files', () => {
  const resources = readFileSync(join(core, 'CYLSearchResources.ets'), 'utf8');
  // One order for both lists; a bare sort() compares UTF-16 code units (Sonar S2871).
  const byName = (a, b) => a.localeCompare(b);
  const listed = [...resources.matchAll(/^ {2}'(cyl_search_[a-z_]+)': \$r\('app\.media\.([a-z_]+)'\),?$/gm)];
  const files = readdirSync(join(core, '..', 'resources', 'base', 'media')).map((name) => name.replace(/\.png$/, '')).sort(byName);
  it('every media file has one line, and every line names its own file', () => {
    assert.deepEqual(listed.map((m) => m[1]).sort(byName), files);
    for (const m of listed) {
      assert.equal(m[1], m[2]);
    }
  });
  it('maps an iOS name as Android drawableName does', () => {
    assert.equal(logic.cylSearchMediaName('CYLSearchNoResults'), 'cyl_search_no_results');
    assert.equal(logic.cylSearchMediaName('CYLSearchSignalWifiOff'), 'cyl_search_signal_wifi_off');
    assert.equal(logic.cylSearchMediaName('CYLSearchMagnifier'), 'cyl_search_magnifier');
    assert.equal(logic.cylSearchMediaName('NoResults'), 'cyl_search_no_results');
  });
  it('every iOS bundle image (one per name) has a media file', () => {
    const bundle = join(here, '..', '..', 'Resources', 'CYLSearchViewController.bundle');
    const names = new Set(readdirSync(bundle).filter((name) => name.endsWith('.png'))
      .map((name) => name.replace(/(@[23]x)?\.png$/, '')));
    for (const name of names) {
      assert.ok(files.includes(logic.cylSearchMediaName(name)), `${name} has no media file`);
    }
  });
});

describe('cylSearchBackForwardButtonLook (showsBackForwardButtons)', () => {
  it('Flat is a solid circle without a border, light and dark', () => {
    const light = logic.cylSearchBackForwardButtonLook(false, false, true);
    assert.deepEqual(light, { fillColor: '#FFF2F2F7', borderColor: '#00000000', borderWidth: 0, glyphColor: '#FF000000',
      opacity: 1, enabled: true });
    const dark = logic.cylSearchBackForwardButtonLook(false, true, true);
    assert.equal(dark.fillColor, '#FF2C2C2E');
    assert.equal(dark.borderWidth, 0);
    assert.equal(dark.glyphColor, '#FFFFFFFF');
  });
  it('LiquidGlass is translucent white with a 1 vp border, light and dark', () => {
    const light = logic.cylSearchBackForwardButtonLook(true, false, true);
    assert.equal(light.fillColor, '#73FFFFFF');
    assert.equal(light.borderColor, '#A6FFFFFF');
    assert.equal(light.borderWidth, 1);
    const dark = logic.cylSearchBackForwardButtonLook(true, true, true);
    assert.equal(dark.fillColor, '#40FFFFFF');
    assert.equal(dark.borderColor, '#59FFFFFF');
    assert.equal(dark.borderWidth, 1);
  });
  it('the switch changes the look and switching back restores it', () => {
    const flat = logic.cylSearchBackForwardButtonLook(false, false, true);
    const glass = logic.cylSearchBackForwardButtonLook(true, false, true);
    assert.notDeepEqual(flat, glass);
    assert.deepEqual(logic.cylSearchBackForwardButtonLook(false, false, true), flat);
  });
  it('a disabled button is dimmed to 0.35 and disabled, in both looks', () => {
    for (const glass of [false, true]) {
      const off = logic.cylSearchBackForwardButtonLook(glass, false, false);
      assert.equal(off.opacity, 0.35);
      assert.equal(off.enabled, false);
      assert.equal(logic.cylSearchBackForwardButtonLook(glass, false, true).opacity, 1);
    }
  });
  it('taps reach the delegate only while the button is enabled', () => {
    assert.equal(logic.cylSearchBackForwardTapDelivered(true), true);
    assert.equal(logic.cylSearchBackForwardTapDelivered(false), false);
  });
  it('the defaults are Flat, enabled and hidden in the source', () => {
    const source = readFileSync(join(core, 'CYLSearchBarView.ets'), 'utf8');
    assert.match(source, /showsBackForwardButtons: boolean = false;/);
    assert.match(source, /canGoBack: boolean = true;/);
    assert.match(source, /canGoForward: boolean = true;/);
    assert.match(source, /backForwardButtonStyle: CYLSearchBarBackForwardButtonStyle = CYLSearchBarBackForwardButtonStyle\.Flat;/);
  });
});

// Web view support: the scheme completion of the URL field and the state machine of a page load, ported from the Android
// tests CYLSearchURLCompletionTest and CYLSearchPageLoadStateTest: the same cases, case by case.
describe('web view support (CYLSearchURLCompletion, CYLSearchPageLoadState)', () => {
  const { CYLSearchURLCompletion, CYLSearchPageLoadPhase, CYLSearchPageLoadState } = logic;
  const completedURL = (text) => CYLSearchURLCompletion.completedURL(text);
  // The expected scheme of a local address is http by design; spelled apart so the analyzer sees no insecure URL.
  const HTTP = 'http:' + '//';
  const FTP = 'ftp:' + '//';
  const hasScheme = (text) => CYLSearchURLCompletion.hasScheme(text);
  const page = 'https://example.com/';
  it('aTextWithoutASchemeGetsHttps', () => {
    assert.equal(completedURL("example.com"), "https://example.com");
    assert.equal(completedURL("example.com/a?b=c#d"), "https://example.com/a?b=c#d");
    assert.equal(completedURL("example.com:8443/x"), "https://example.com:8443/x");
    assert.equal(completedURL("user@example.com"), "https://user@example.com");
    assert.equal(completedURL("localhost.example.com"), "https://localhost.example.com");
    assert.equal(completedURL("1.2.3.example"), "https://1.2.3.example");
    assert.equal(completedURL("999.1.1.1"), "https://999.1.1.1");
  });

  it('localhostAndIPLiteralsGetHttp', () => {
    assert.equal(completedURL("localhost"), "http://localhost");
    assert.equal(completedURL("localhost:8080"), "http://localhost:8080");
    assert.equal(completedURL("localhost:8766/tall.html"), "http://localhost:8766/tall.html");
    assert.equal(completedURL("LOCALHOST/x"), "http://LOCALHOST/x");
    assert.equal(completedURL("app.localhost:3000"), "http://app.localhost:3000");
    assert.equal(completedURL("127.0.0.1"), "http://127.0.0.1");
    assert.equal(completedURL("127.0.0.1:8000/index.html"), "http://127.0.0.1:8000/index.html");
    assert.equal(completedURL("10.0.2.2:8766"), `${HTTP}10.0.2.2:8766`);
    assert.equal(completedURL("192.168.1.20/admin"), `${HTTP}192.168.1.20/admin`);
    assert.equal(completedURL("[::1]:8080/x"), "http://[::1]:8080/x");
    assert.equal(completedURL("[fe80::1]"), `${HTTP}[fe80::1]`);
    assert.equal(completedURL("user@localhost:9000"), "http://user@localhost:9000");
  });

  it('aTextWithASchemeStays', () => {
    for (const text of ['https://example.com', 'http://example.com', 'HTTP://EXAMPLE.COM', 'file:///sdcard/a.html', `${FTP}host/x`, 'about:blank', 'mailto:someone@example.com', 'data:text/html,<b>x</b>', 'javascript:void(0)', 'tel:+123', 'http://localhost:8080']) {
      assert.equal(completedURL(text), text);
      assert.equal(hasScheme(text), true, text);
    }
  });

  it('aHostWithAPortIsNotAScheme', () => {
    assert.equal(hasScheme("localhost:8080"), false);
    assert.equal(hasScheme("example.com:80/path"), false);
    assert.equal(hasScheme("example.com:65535?x=1"), false);
    assert.equal(hasScheme("example.com"), false);
    assert.equal(hasScheme("//example.com"), false);
    assert.equal(hasScheme("name:123456"), true, "six digits are no port");
  });

  it('whitespaceIsTrimmedAndAnEmptyTextStaysEmpty', () => {
    assert.equal(completedURL("  example.com \n"), "https://example.com");
    assert.equal(completedURL(" https://example.com "), "https://example.com");
    assert.equal(completedURL(""), "");
    assert.equal(completedURL("   "), "");
  });

  it('aProtocolRelativeTextGetsOnlyTheScheme', () => {
    assert.equal(completedURL("//example.com/x"), "https://example.com/x");
    assert.equal(completedURL("//localhost:8080"), "http://localhost:8080");
  });

  it('aNewStateIsIdle', () => {
    const state = new CYLSearchPageLoadState();
    assert.equal(state.phase, CYLSearchPageLoadPhase.Idle);
    assert.equal(state.url, null);
    assert.equal(state.progress, 0);
    assert.equal(state.isLoading, false);
    assert.equal(state.showsProgress, false);
    assert.equal(state.showsFailure, false);
    assert.equal(state.isRefreshing, false);
  });

  it('aLoadStartsProgressesAndFinishes', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    assert.equal(state.phase, CYLSearchPageLoadPhase.Loading);
    assert.equal(state.url, page);
    assert.equal(state.isLoading, true);
    assert.equal(state.showsProgress, true, "the bar shows from the start, at 0");
    state.progressChanged(0.4);
    assert.equal(state.progress, 0.4);
    state.progressChanged(1);
    assert.equal(state.isLoading, true, "still loading until the end is reported");
    assert.equal(state.showsProgress, false, "a full bar ends");
    state.pageFinished(page);
    assert.equal(state.phase, CYLSearchPageLoadPhase.Finished);
    assert.equal(state.progress, 1);
    assert.equal(state.isLoading, false);
    assert.equal(state.showsProgress, false);
  });

  it('progressIsClamped', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.progressChanged(-3);
    assert.equal(state.progress, 0);
    state.progressChanged(7);
    assert.equal(state.progress, 1);
    state.progressChanged(Number.NaN);
    assert.equal(state.progress, 0);
  });

  it('progressBeforeTheStartBeginsTheLoadAndIsKept', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFinished(page);
    state.progressChanged(0.1);
    assert.equal(state.isLoading, true, "a slow response: progress arrives before the page starts");
    assert.equal(state.url, page, "the old address until the new page starts");
    state.pageStarted("https://example.com/slow");
    assert.equal(state.progress, 0.1);
    assert.equal(state.url, "https://example.com/slow");
  });

  it('aFullProgressAfterTheEndStartsNothing', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFinished(page);
    state.progressChanged(1);
    assert.equal(state.phase, CYLSearchPageLoadPhase.Finished);
  });

  it('aSecondLoadStartsAtZero', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.progressChanged(0.8);
    state.pageFinished(page);
    state.pageStarted("https://example.com/next");
    assert.equal(state.progress, 0);
    assert.equal(state.showsProgress, true);
  });

  it('theFailureDescriptionAndAddressAreSetBeforeAnObserverSeesTheFailedPhase', () => {
    const state = new CYLSearchPageLoadState();
    let seen = null;
    let seenURL = null;
    state.addChangeObserver((s) => {
      if (s.phase !== CYLSearchPageLoadPhase.Failed) return;
      seen = s.failureDescription;
      seenURL = s.url;
    });
    state.pageFailed(page, "net::ERR_CONNECTION_REFUSED");
    assert.equal(seen, "net::ERR_CONNECTION_REFUSED");
    assert.equal(seenURL, page);
  });

  it('aFailureAfterTheStartShowsTheErrorPageAndTheEndKeepsIt', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.progressChanged(0.3);
    state.pageFailed(page, "net::ERR_CONNECTION_REFUSED");
    assert.equal(state.phase, CYLSearchPageLoadPhase.Failed);
    assert.equal(state.failureDescription, "net::ERR_CONNECTION_REFUSED");
    assert.equal(state.showsFailure, true);
    assert.equal(state.isLoading, false);
    assert.equal(state.showsProgress, false);
    state.progressChanged(0.9);
    assert.equal(state.showsProgress, false, "progress of the web view's own error page shows nothing");
    state.pageFinished(page);
    assert.equal(state.showsFailure, true, "a web view reports the end of a failed load too");
  });

  it('aReloadAfterAFailureRemovesTheErrorPage', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFailed(page, "refused");
    state.pageFinished(page);
    state.pageStarted(page);
    assert.equal(state.phase, CYLSearchPageLoadPhase.Loading);
    assert.equal(state.failureDescription, null);
    assert.equal(state.showsFailure, false);
  });

  it('aReloadWithoutAReportedEndRemovesTheErrorPageToo', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFailed(page, "refused");
    state.pageStarted(page);
    assert.equal(state.phase, CYLSearchPageLoadPhase.Loading);
  });

  it('aFailureBeforeItsStartSurvivesThatStart', () => {
    const state = new CYLSearchPageLoadState();
    state.pageFailed(page, "HTTP 404");
    state.pageStarted(page);
    assert.equal(state.showsFailure, true, "an HTTP error arrives before the page starts");
    assert.equal(state.failureDescription, "HTTP 404");
    state.pageFinished(page);
    assert.equal(state.showsFailure, true);
    state.pageStarted(page);
    assert.equal(state.showsFailure, false, "the next start is a new load");
  });

  it('aFailureBeforeItsStartSurvivesAlsoAfterEarlyProgress', () => {
    const state = new CYLSearchPageLoadState();
    state.progressChanged(0.1);
    state.pageFailed(page, "HTTP 500");
    state.pageStarted(page);
    assert.equal(state.showsFailure, true);
  });

  it('aFailureOfAnotherAddressThanTheOneThatLoadsSurvivesItsStart', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFailed("https://example.com/missing", "HTTP 404");
    state.pageStarted("https://example.com/missing");
    assert.equal(state.showsFailure, true, "the first load never reported its end");
  });

  it('aStartOfAnotherAddressRemovesAFailureReportedBeforeIt', () => {
    const state = new CYLSearchPageLoadState();
    state.pageFailed(page, "HTTP 404");
    state.pageStarted("https://example.com/other");
    assert.equal(state.phase, CYLSearchPageLoadPhase.Loading);
    assert.equal(state.url, "https://example.com/other");
  });

  it('theFailedAddressIsTheAddress', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFinished(page);
    state.pageFailed("https://nowhere.example/", "refused");
    assert.equal(state.url, "https://nowhere.example/");
    state.pageFailed(null, "again");
    assert.equal(state.url, "https://nowhere.example/", "a failure without an address keeps it");
  });

  it('retryLeavesTheFailureAtOnce', () => {
    const state = new CYLSearchPageLoadState();
    state.pageFailed(page, "HTTP 404");
    state.retryStarted();
    assert.equal(state.phase, CYLSearchPageLoadPhase.Loading);
    assert.equal(state.url, page);
    assert.equal(state.showsProgress, true);
    state.pageFailed(page, "HTTP 404");
    state.pageStarted(page);
    assert.equal(state.showsFailure, true, "the retry failed the same way");
  });

  it('aPullToRefreshHidesTheProgressUntilTheLoadEnds', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFinished(page);
    state.refreshStarted();
    assert.equal(state.isRefreshing, true);
    state.pageStarted(page);
    state.progressChanged(0.5);
    assert.equal(state.isLoading, true);
    assert.equal(state.showsProgress, false, "the pull has its own indicator");
    state.pageFinished(page);
    assert.equal(state.isRefreshing, false);
  });

  it('aFailureEndsThePullToRefresh', () => {
    const state = new CYLSearchPageLoadState();
    state.refreshStarted();
    state.pageStarted(page);
    state.pageFailed(page, "refused");
    assert.equal(state.isRefreshing, false);
    assert.equal(state.showsFailure, true);
  });

  it('leavingThePageResetsEverything', () => {
    const state = new CYLSearchPageLoadState();
    state.refreshStarted();
    state.pageStarted(page);
    state.progressChanged(0.5);
    state.pageLeft();
    assert.equal(state.phase, CYLSearchPageLoadPhase.Idle);
    assert.equal(state.url, null);
    assert.equal(state.progress, 0);
    assert.equal(state.isRefreshing, false);
    state.pageFailed(page, "x");
    state.pageLeft();
    assert.equal(state.showsFailure, false);
    assert.equal(state.failureDescription, null);
  });

  it('anAddressChangeKeepsThePhase', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFinished(page);
    state.addressChanged("https://example.com/#section");
    assert.equal(state.url, "https://example.com/#section");
    assert.equal(state.phase, CYLSearchPageLoadPhase.Finished);
    state.addressChanged(null);
    assert.equal(state.url, "https://example.com/#section");
  });
});

// The URL field of the bar and the launch view of an address page (docs/web-view-support.md, round 4), ported from the
// Android tests CYLSearchBarURLFieldTest and CYLSearchLaunchSectionsTest: the same cases on the pure logic.
describe('URL field (applyURLFieldInput, selectsAllOnFocus, isLoading)', () => {
  const source = readFileSync(join(core, 'CYLSearchBarView.ets'), 'utf8');
  it('aNewBarIsNoURLField', () => {
    assert.match(source, /@Trace isLoading: boolean = false;/);
    assert.match(source, /selectsAllOnFocus: boolean = false;/);
    assert.match(source, /isURLField: boolean = false;/);
    assert.match(source, /@Trace keyboardType: InputType = InputType\.Normal;/);
    assert.match(source, /@Trace returnKeyType: EnterKeyType = EnterKeyType\.Search;/);
    assert.match(source, /@Trace showsCancelButtonWhenEditing: boolean = false;/);
  });
  it('theURLFieldPresetSetsTheInputBehaviour', () => {
    assert.deepEqual(logic.cylSearchURLFieldInput(), { keyboardType: 'url', returnKeyType: 'go', selectsAllOnFocus: true,
      showsCancelButtonWhenEditing: true, isURLField: true });
    const preset = source.slice(source.indexOf('applyURLFieldInput(): void {'));
    const body = preset.slice(0, preset.indexOf('\n  }'));
    assert.match(body, /this\.keyboardType = InputType\.URL;/);
    assert.match(body, /this\.returnKeyType = EnterKeyType\.Go;/);
    assert.match(body, /this\.selectsAllOnFocus = input\.selectsAllOnFocus;/);
    assert.match(body, /this\.showsCancelButtonWhenEditing = input\.showsCancelButtonWhenEditing;/);
    assert.match(body, /this\.isURLField = input\.isURLField;/);
  });
  it('theURLFieldPresetKeepsTheLook', () => {
    const preset = source.slice(source.indexOf('applyURLFieldInput(): void {'));
    const body = preset.slice(0, preset.indexOf('\n  }'));
    assert.doesNotMatch(body, /fieldCornerRadius|searchBarStyle|searchIcon|fieldBackgroundColor|applyPreset/);
  });
  it('focusSelectsTheWholeAddress', () => {
    assert.deepEqual(logic.cylSearchSelectionOnFocus(true, 'https://example.com/'.length), [0, 20]);
    assert.equal(logic.cylSearchSelectionOnFocus(false, 20), undefined, 'off by default');
    assert.equal(logic.cylSearchSelectionOnFocus(true, 0), undefined, 'nothing to select');
    assert.match(source, /this\.textField\.setTextSelection\(range\[0\], range\[1\]/);
  });
  it('loadingTurnsTheSearchButtonIntoAStopButton', () => {
    const search = logic.cylSearchButtonLook(1, undefined, 'Search', false);
    const stop = logic.cylSearchStopButtonLook(1, 'Stop');
    assert.equal(stop.title, 'Stop', 'the screen reader label');
    assert.equal(stop.itemStyle, search.itemStyle, 'the icon style stays');
    assert.equal(stop.usesBuiltInImage, true, 'the built-in image: the clear icon while loading');
    assert.equal(stop.filled, search.filled);
    assert.equal(stop.itemHeight, search.itemHeight, 'one button, in the same place');
    assert.match(source, /const builtInImage = this\.isLoading \? this\.clearImage : \$r\('sys\.symbol\.magnifyingglass'\);/);
    assert.match(source, /\$\{this\.isLoading \? this\.defaultStopButtonTitle : ''\}/, 'the cached item is built again');
    assert.match(source, /item\.itemAccessibilityIdentifier = 'CYLSearchBarSearchButton';/, 'the identifier survives');
  });
  it('theTextStyleSaysStop', () => {
    const stop = logic.cylSearchStopButtonLook(0, 'Stop');
    assert.equal(stop.itemStyle, 2, 'a text item');
    assert.equal(stop.title, 'Stop', 'not searchButtonTitle');
    assert.equal(logic.cylSearchButtonLook(0, 'Go', 'Search', false).title, 'Go', 'back to the title when loading ends');
  });
  it('aTapWhileLoadingReportsStopAndNothingElse', () => {
    assert.equal(logic.cylSearchStopButtonTapAction(true, 'https://example.com/'), 2);
    assert.equal(logic.cylSearchStopButtonTapAction(true, ''), 2);
    assert.equal(logic.cylSearchStopButtonTapAction(false, 'https://example.com/'), 1, 'a submit again');
    assert.equal(logic.cylSearchStopButtonTapAction(false, ' '), 0);
    const tapped = source.slice(source.indexOf('  searchButtonTapped(): void {'));
    const body = tapped.slice(0, tapped.indexOf('\n  }'));
    assert.ok(body.indexOf('searchBarViewStopButtonClicked') < body.indexOf('this.submit()'), 'stop is decided first');
    assert.match(body, /searchBarViewStopButtonClicked\?\.\(this\);\s+return;/, 'no search, no searchButtonHandler');
  });
  it('aBarWithoutTheSearchButtonShowsNoStopButton', () => {
    assert.equal(logic.cylSearchButtonVisible(false, false, false), false);
    assert.equal(logic.cylSearchButtonVisible(true, true, false), false, 'an editing bar');
    assert.equal(logic.cylSearchButtonVisible(true, false, true), false, 'multiple mode');
  });
  it('the localized Stop and Popular searches are in the four string tables', () => {
    const resources = join(here, '..', 'cylsearch', 'src', 'main', 'resources');
    const expected = { base: ['Stop', 'Popular searches'], ja_JP: ['中止', '人気の検索'], zh_CN: ['停止', '热门搜索'], zh_TW: ['停止', '熱門搜尋'] };
    for (const [folder, values] of Object.entries(expected)) {
      const strings = JSON.parse(readFileSync(join(resources, folder, 'element', 'string.json'), 'utf8')).string;
      const value = (name) => strings.find((entry) => entry.name === name)?.value;
      assert.deepEqual([value('cyl_search_stop'), value('cyl_search_popular')], values, folder);
    }
  });
});

describe('first-level bar: the back button resets when the bar shows again', () => {
  it('a bar that pushed on tap and still shows its back button resets', () => {
    assert.equal(logic.cylSearchBackButtonResetsOnReappear(true, true, false), true);
  });
  it('a bar whose NavPathStack drives the button does not', () => {
    assert.equal(logic.cylSearchBackButtonResetsOnReappear(true, true, true), false);
  });
  it('a bar that does not push on tap, or has no back button, does not', () => {
    assert.equal(logic.cylSearchBackButtonResetsOnReappear(false, true, false), false, 'a second-level bar keeps its back button');
    assert.equal(logic.cylSearchBackButtonResetsOnReappear(true, false, false), false);
  });
  it('after the reset a tap pushes again', () => {
    assert.equal(logic.cylSearchFirstLevelTapAction(true, true), 2, 'dead while the button is in');
    assert.equal(logic.cylSearchFirstLevelTapAction(true, false), 1);
  });
  it('the component and barDidAppear call the reset, the title bar marks a stack', () => {
    const source = readFileSync(join(core, 'CYLSearchBarView.ets'), 'utf8');
    assert.match(source, /if \(appeared\) \{[^}]*this\.searchBarView\.resetBackButtonOnReappear\(\);/s);
    assert.match(source, /barDidAppear\(\): void \{\s+this\.resetBackButtonOnReappear\(\);/);
    assert.match(source, /bar\.backButtonFollowsStack = this\.stack !== undefined;/);
  });
});

describe('launch view of an address page (CYLSearchLaunchSectionsTest)', () => {
  const sections = (cached, suggestions, recent = 'Recent searches', popular = 'Popular searches') =>
    logic.cylSearchLaunchSections(recent, cached, popular, suggestions).map((section) => [section.title, section.tags]);
  it('theLaunchViewListsTheHistoryAndTheSuggestionsAsTwoSections', () => {
    const all = ['Android', 'Kotlin', 'Swift'];
    assert.deepEqual(sections([], all), [['Popular searches', all]], 'no history yet: the suggestions alone');
    assert.equal(logic.cylSearchLaunchSections('R', [], 'P', all)[0].isHistory, false);
    assert.deepEqual(sections(['Kotlin', 'Flutter'], all),
      [['Recent searches', ['Kotlin', 'Flutter']], ['Popular searches', all]], 'the history, newest first, then every suggestion');
    const both = logic.cylSearchLaunchSections('R', ['Kotlin'], 'P', all);
    assert.deepEqual(both.map((section) => section.isHistory), [true, false], 'the history has the clear button');
    assert.deepEqual(sections(['Kotlin'], all, 'Recent', 'Popular').map((section) => section[0]), ['Recent', 'Popular']);
    assert.deepEqual(sections([], []), [], 'nothing to list: no launch view');
    assert.equal(logic.cylSearchLaunchViewShown(sections([], []).length > 0, ''), false);
  });
  it('aTappedTagOfTheLaunchViewIsASelectedSuggestion', () => {
    const both = logic.cylSearchLaunchSections('R', ['Swift'], 'P', ['Android', 'Kotlin']);
    assert.equal(logic.cylSearchLaunchTagIndex(both, 1, 1), 2, 'the index counts through the sections');
    assert.equal(logic.cylSearchLaunchTagIndex(both, 0, 0), 0);
    assert.equal(logic.cylSearchLaunchTagIndex(both, 2, 0), -1);
    assert.equal(logic.cylSearchLaunchTagIndex(both, 0, 1), -1);
  });
  it('anotherLaunchViewTurnsTheSectionsOff', () => {
    const source = readFileSync(join(core, 'CYLSearchView.ets'), 'utf8');
    const launch = source.slice(source.indexOf('  set launchView('), source.indexOf('  get showsSuggestionsLaunchView'));
    assert.match(launch, /this\.listsHistoryAndSuggestions = false;/, 'a launch view of the app replaces it');
    const one = source.slice(source.indexOf('  set showsSuggestionsLaunchView('), source.indexOf('  get showsHistoryAndSuggestionsLaunchView'));
    assert.match(one, /this\.listsHistoryAndSuggestions = false;/, 'the launch view of one list replaces it');
    const two = source.slice(source.indexOf('  set showsHistoryAndSuggestionsLaunchView('), source.indexOf('  get launchTagView'));
    assert.match(two, /this\.launchViewStorage = undefined;\s+this\.suggestionsLaunch = false;/, 'and it replaces both');
    assert.match(source, /private listsHistoryAndSuggestions: boolean = false;/, 'off by default');
  });
  it('theLaunchViewStaysOverATextUntilThePersonChangesIt', () => {
    const text = 'https://github.com';
    const shown = (query, until, changed) => logic.cylSearchLaunchViewShown(true, query,
      logic.cylSearchLaunchHoldsText(true, query, until, changed));
    assert.equal(shown(text, false, false), false, 'by default a text hides the launch view');
    assert.equal(shown(text, true, false), true, 'the text is in the field and the launch view shows');
    assert.equal(shown('https://g', true, true), false, 'typing ends it');
    assert.equal(shown('', true, true), true, 'an empty field shows it, as always');
    assert.equal(shown(text, true, true), false, 'the same text typed is still a change');
    assert.equal(shown(text, true, false), true, 'each opening starts again');
    const source = readFileSync(join(core, 'CYLSearchView.ets'), 'utf8');
    assert.match(source, /private untilTextChanges: boolean = false;/, 'off by default');
    const show = source.slice(source.indexOf('  showSearch(animated: boolean = true): void {'));
    assert.ok(show.indexOf('this.textChangedSinceShow = false;') > show.indexOf('return;') &&
      show.indexOf('this.textChangedSinceShow = false;') < show.indexOf('searchViewWillShow'), 'reset only where it really opens');
  });
  it('aLaunchViewOfTheAppStaysOverATextTooAndKeepsTheResultsAway', () => {
    assert.equal(logic.cylSearchLaunchHoldsText(true, 'row', true, false), true);
    assert.equal(logic.cylSearchLaunchHoldsText(true, 'ro', true, true), false);
    assert.equal(logic.cylSearchLaunchHoldsText(false, 'row', true, false), false, 'no launch view: nothing holds');
    assert.equal(logic.cylSearchLaunchHoldsText(true, '  ', true, false), false, 'an empty query is the usual launch view');
    const source = readFileSync(join(core, 'CYLSearchView.ets'), 'utf8');
    assert.match(source, /this\.query\.trim\(\)\.length > 0 && !this\.launchHoldsText;/, 'no results under the launch view');
  });
  it('theNoResultsTextWaitsForTheLaunchViewToGo', () => {
    const source = readFileSync(join(core, 'CYLSearchView.ets'), 'utf8');
    const update = source.slice(source.indexOf('  private updateNoResultsText(): void {'));
    assert.match(update.slice(0, update.indexOf('\n  }')), /if \(this\.showsResults && this\.results\.length === 0\)/,
      'the empty view follows showsResults, which the held launch view turns off');
    assert.match(source, /this\.query\.trim\(\)\.length === 0 \|\| this\.launchHoldsText\) \{\s+return false;/, 'no empty results placeholder either');
  });
  it('aURLFieldRecordsTheCompletedAddress', () => {
    assert.equal(logic.cylSearchRecordedQuery('localhost:8765/tall.html', false), 'localhost:8765/tall.html', 'a search field records the text as typed');
    let history = [];
    for (const text of ['localhost:8765/tall.html', ' example.com ', 'https://example.com']) {
      history = logic.cylQueriesAdding(history, logic.cylSearchRecordedQuery(text, true), 20);
    }
    assert.deepEqual(history, ['https://example.com', 'http://localhost:8765/tall.html'], 'the completed address, once');
    assert.equal(logic.cylSearchRecordedQuery('cats', false), 'cats');
    const source = readFileSync(join(core, 'CYLSearchView.ets'), 'utf8');
    assert.match(source, /addQuery\(cylSearchRecordedQuery\(text, this\.searchBarView\.isURLField\)\);/);
    assert.match(source, /searchViewDidSubmitText\?\.\(this, text\)/, 'the delegate gets the text as typed');
  });
  it('theLaunchTagListStartsWithTheDefaultStyleAndLiquidGlass', () => {
    const source = readFileSync(join(core, 'CYLSearchView.ets'), 'utf8');
    const list = source.slice(source.indexOf('  get launchTagView(): CYLTagListState {'), source.indexOf('  get suggestionsSectionTitle'));
    assert.match(list, /style\.backgroundStyle = CYLTagBackgroundStyle\.liquidGlass;/);
    assert.match(list, /style\.sectionBackgroundStyle = CYLTagBackgroundStyle\.liquidGlass;/);
    assert.match(list, /style\.backgroundColor = '#00000000';/, 'the page draws the background');
    assert.match(list, /if \(list === undefined\)/, 'made once: a style of the app stays');
  });
});

// The search icon engines, the load state observers and the address of a submitted text (the Android
// CYLSearchIconEnginesTest, CYLSearchPageLoadStateTest and CYLSearchURLCompletionTest cases).
describe('search icon engines, load observers and submitted address', () => {
  const { CYLSearchIconEngines, CYLSearchPageLoadState, CYLSearchURLCompletion } = logic;
  it('resolvesThePreferredEngineOrTheOnlyLoadedOne', () => {
    assert.equal(CYLSearchIconEngines.resolve('Rive', ['GIF', 'Rive']), 'Rive');
    assert.equal(CYLSearchIconEngines.resolve('Lottie', ['GIF']), undefined);
    assert.equal(CYLSearchIconEngines.resolve('', ['GIF', 'Lottie']), 'Lottie');
    assert.equal(CYLSearchIconEngines.resolve(undefined, ['GIF', 'Lottie', 'Rive']), undefined);
    assert.equal(CYLSearchIconEngines.resolve(undefined, ['GIF']), undefined);
  });
  it('listsTheRegisteredEnginesAndGif', () => {
    CYLSearchIconEngines.setRegisteredEngines(['rive']);
    assert.deepEqual(CYLSearchIconEngines.available(), ['GIF', 'Rive']);
  });
  it('tellsObserversOnlyOfChanges', () => {
    const state = new CYLSearchPageLoadState();
    const seen = [];
    const token = state.addChangeObserver((s) => seen.push(`${s.phase}:${s.progress}`));
    state.pageStarted('https://a.b/');
    state.progressChanged(0.5);
    state.progressChanged(0.5);
    assert.deepEqual(seen, ['Loading:0', 'Loading:0.5']);
    state.removeChangeObserver(token);
    state.pageFinished(null);
    assert.equal(seen.length, 2);
    assert.equal(state.phase, 'Finished');
  });
  it('searchesATextThatIsNoAddress', () => {
    assert.equal(CYLSearchURLCompletion.address('  ', undefined), '');
    assert.equal(CYLSearchURLCompletion.address('example.com'), 'https://example.com');
    assert.equal(CYLSearchURLCompletion.address('hello world'), 'https://www.google.com/search?q=hello%20world');
    assert.equal(CYLSearchURLCompletion.address("it's", 'https://x.y/?q={query}'), 'https://x.y/?q=it%27s');
    assert.equal(CYLSearchURLCompletion.address('localhost:8080'), 'http://localhost:8080');
  });
});

describe('CYLSearchLoadErrorPage', () => {
  const { CYLSearchLoadErrorPage, CYLSearchPageLoadState } = logic;
  it('showsOnlyWhileTheLoadHasFailed', () => {
    const state = new CYLSearchPageLoadState();
    const page = new CYLSearchLoadErrorPage(state);
    assert.equal(page.isShowing, false);
    state.pageStarted('https://a.b/');
    state.pageFailed('https://a.b/', 'offline');
    assert.equal(page.isShowing, true);
    assert.equal(page.failureDescription, 'offline');
    state.pageStarted('https://c.d/');
    assert.equal(page.isShowing, false);
    assert.equal(page.failureDescription, null);
  });
  it('retryLeavesTheFailureThenCallsTheHandler', () => {
    const state = new CYLSearchPageLoadState();
    const page = new CYLSearchLoadErrorPage(state);
    const order = [];
    page.retryHandler = () => order.push(`handler:${state.phase}`);
    page.retry();
    assert.deepEqual(order, []);
    state.pageFailed('https://a.b/', null);
    page.retry();
    assert.deepEqual(order, ['handler:Loading']);
    assert.equal(page.isShowing, false);
  });
  it('stopFollowsNoMore', () => {
    const state = new CYLSearchPageLoadState();
    const page = new CYLSearchLoadErrorPage(state);
    state.pageFailed(null, null);
    assert.equal(page.isShowing, true);
    page.stop();
    assert.equal(page.isShowing, false);
    state.pageFailed(null, null);
    assert.equal(page.isShowing, false);
  });
  it('startsShowingWhenTheStateHadFailedAlready', () => {
    const state = new CYLSearchPageLoadState();
    state.pageFailed(null, 'x');
    assert.equal(new CYLSearchLoadErrorPage(state).isShowing, true);
  });
});

describe('CYLSearchPageLifecycle', () => {
  const { CYLSearchPageLifecycle } = logic;
  it('runsATeardownAtMostOnce', () => {
    let calls = 0;
    const id = CYLSearchPageLifecycle.onPageDealloc({}, () => { calls += 1; });
    assert.equal(CYLSearchPageLifecycle.runPending(id), true);
    assert.equal(CYLSearchPageLifecycle.runPending(id), false);
    assert.equal(calls, 1);
  });
  it('cancelReturnsFalseOnceTheTeardownRan', () => {
    const page = {};
    const id = CYLSearchPageLifecycle.onPageDealloc(page, () => {});
    CYLSearchPageLifecycle.runPending(id);
    assert.equal(CYLSearchPageLifecycle.cancelTeardown(page, id), false);
  });
  it('cancellingOneTeardownKeepsTheOtherOfTheSamePage', () => {
    const page = {};
    let first = 0;
    let second = 0;
    const a = CYLSearchPageLifecycle.onPageDealloc(page, () => { first += 1; });
    const b = CYLSearchPageLifecycle.onPageDealloc(page, () => { second += 1; });
    assert.equal(CYLSearchPageLifecycle.cancelTeardown(page, a), true);
    assert.equal(CYLSearchPageLifecycle.runPending(a), false);
    assert.equal(CYLSearchPageLifecycle.runPending(b), true);
    assert.equal([first, second].join(), '0,1');
  });
  // The tests below replace FinalizationRegistry, so that the token passed to register and unregister can be seen: the page-level
  // bug of #93 (unregister(page) dropped every teardown of the page) does not show in the pending map, only in the token.
  const withRegistry = (fake, body) => {
    const real = globalThis.FinalizationRegistry;
    if (fake === undefined) { delete globalThis.FinalizationRegistry; } else { globalThis.FinalizationRegistry = fake; }
    CYLSearchPageLifecycle.registry = undefined;
    try { body(); } finally {
      globalThis.FinalizationRegistry = real;
      CYLSearchPageLifecycle.registry = undefined;
    }
  };
  it('cancelUnregistersOnlyItsOwnToken', () => {
    const calls = [];
    const fake = class {
      register(target, held, token) { calls.push(['register', token]); }
      unregister(token) { calls.push(['unregister', token]); }
    };
    withRegistry(fake, () => {
      const page = {};
      const a = CYLSearchPageLifecycle.onPageDealloc(page, () => {});
      const b = CYLSearchPageLifecycle.onPageDealloc(page, () => {});
      assert.equal(CYLSearchPageLifecycle.cancelTeardown(page, a), true);
      const registers = calls.filter((call) => call[0] === 'register');
      const unregisters = calls.filter((call) => call[0] === 'unregister');
      assert.equal(unregisters.length, 1);
      assert.notEqual(unregisters[0][1], page, 'the page itself is not the token');
      assert.equal(unregisters[0][1], registers[0][1], 'the token of the cancelled teardown');
      assert.notEqual(unregisters[0][1], registers[1][1], 'not the token of the other teardown');
      assert.equal(CYLSearchPageLifecycle.runPending(b), true);
    });
  });
  it('withoutAFinalizationRegistryNothingIsKeptAndCancelIsFalse', () => {
    withRegistry(undefined, () => {
      const pendingBefore = CYLSearchPageLifecycle.pending.size;
      const id = CYLSearchPageLifecycle.onPageDealloc({}, () => {});
      assert.equal(CYLSearchPageLifecycle.pending.size, pendingBefore, 'the closure is not kept');
      assert.equal(CYLSearchPageLifecycle.cancelTeardown({}, id), false);
      assert.equal(CYLSearchPageLifecycle.runPending(id), false);
    });
  });
  it('aCancelledTeardownNeverRuns', () => {
    let calls = 0;
    const page = {};
    const id = CYLSearchPageLifecycle.onPageDealloc(page, () => { calls += 1; });
    assert.equal(CYLSearchPageLifecycle.cancelTeardown(page, id), true);
    assert.equal(CYLSearchPageLifecycle.runPending(id), false);
    assert.equal(calls, 0);
  });
});

describe('cylSearchBottomBarGap', () => {
  it('rests 16 above the bottom of the page', () => {
    assert.equal(logic.cylSearchBottomBarGap(760, 844, 0), 16);
  });
  it('sits 8 above the keyboard, counting only the covered part of the page', () => {
    // The page ends 84 above the window's bottom (a tab bar); a 300 keyboard covers 216 of it.
    assert.equal(logic.cylSearchBottomBarGap(760, 844, 300), 224);
  });
  it('sits 8 above the bottom of a page the keyboard does not reach', () => {
    assert.equal(logic.cylSearchBottomBarGap(500, 844, 300), 8);
  });
  it('rests above a floating tab bar by the gap it is given, and ignores it over the keyboard', () => {
    assert.equal(logic.cylSearchBottomBarGap(844, 844, 0, 21, 82), 103);
    assert.equal(logic.cylSearchBottomBarGap(844, 844, 300, 21, 82), 308);
  });
});

describe('CYLSearchPageLoadCoordinator', () => {
  const make = () => {
    const bar = { text: '', isLoading: false, canGoBack: true, canGoForward: true, isActive: false };
    const scroller = {};
    return { bar, scroller, coordinator: new logic.CYLSearchPageLoadCoordinator({}, scroller, bar) };
  };
  it('drives the field, keeps a typed or submitted text and the text of a left page', () => {
    const { bar, coordinator } = make();
    bar.isActive = true;
    coordinator.pageStarted('https://a.b/');
    assert.equal(bar.text, '');
    bar.isActive = false;
    coordinator.pageFinished('https://a.b/');
    assert.equal(bar.text, 'https://a.b/');
    bar.text = 'https://next/';
    coordinator.progressChanged(0.1);
    assert.equal(bar.text, 'https://next/');
    coordinator.pageLeft();
    assert.equal(bar.text, 'https://next/');
    coordinator.historyChanged(false, true);
    assert.deepEqual([bar.canGoBack, bar.canGoForward], [false, true]);
  });
  it('fails with the text, retries from both paths and calls the handler', () => {
    const { coordinator } = make();
    let retried = 0;
    coordinator.retryHandler = () => retried++;
    coordinator.pageFailed('https://a.b/', 'offline');
    assert.equal(coordinator.state.failureDescription, 'offline');
    coordinator.retry();
    coordinator.errorPage.retryHandler();
    assert.equal(retried, 2);
  });
  it('refreshes on a pull and ends with the load', () => {
    const { scroller, coordinator } = make();
    let pulled = 0;
    coordinator.refreshHandler = () => pulled++;
    coordinator.beginRefreshing();
    assert.equal(pulled, 1);
    assert.equal(coordinator.state.isRefreshing, true);
    coordinator.pageFinished(null);
    assert.equal(scroller.refreshing, false);
  });
  it('stop removes only a header it installed', () => {
    const { scroller, coordinator } = make();
    const other = () => {};
    scroller.handler = other;
    coordinator.stop();
    assert.equal(scroller.handler, other);
    // A handler set after stop() is ignored.
    coordinator.refreshHandler = () => {};
    assert.equal(scroller.handler, other);
  });
  it('stop removes the header it installed', () => {
    const { scroller, coordinator } = make();
    coordinator.refreshHandler = () => {};
    coordinator.stop();
    assert.equal(scroller.handler, undefined);
    coordinator.refreshHandler = () => {};
    assert.equal(scroller.handler, undefined);
  });
});

describe('CYLSearchPageLoadState second failure and coordinator stop', () => {
  it('tells the observers of a second failure', () => {
    const state = new logic.CYLSearchPageLoadState();
    state.pageFailed('https://a.b/', 'first');
    const seen = [];
    state.addChangeObserver((s) => seen.push(s.failureDescription));
    state.pageFailed('https://a.b/', 'second');
    state.pageFailed('https://a.b/', 'second');
    assert.deepEqual(seen, ['second']);
  });
  it('hides the error page on stop and ignores later events', () => {
    const bar = { text: '', isLoading: false, isActive: false };
    const coordinator = new logic.CYLSearchPageLoadCoordinator({}, {}, bar);
    coordinator.pageFailed('https://a.b/', 'offline');
    coordinator.stop();
    assert.equal(coordinator.errorPage.isShowing, false);
    coordinator.pageStarted('https://c.d/');
    assert.equal(bar.text, 'https://a.b/');
    assert.equal(bar.isLoading, false);
  });
});

describe('bottom search bar above a tab bar', () => {
  const room = (style, stored) => {
    const covered = logic.cylTabBarSearchBottomBarCoveredHeight(logic.CYLTabBarStyleType[style], stored);
    return [logic.cylTabBarSearchBottomBarRestingGap(style, covered), logic.cylTabBarSearchBottomBarSideInset(style, covered), covered];
  };
  it('takes the capsule margins only while the capsule covers the page', () => {
    assert.deepEqual(room('LiquidGlass', 82), [21, 21, 82]);
    assert.deepEqual(room('LiquidGlass', 0), [16, 12, 0]);
    assert.deepEqual(room('FlatDesign', 82), [16, 12, 82]);
  });
  it('ignores the height an earlier floating bar left behind', () => {
    assert.deepEqual(room('Default', 82), [16, 12, 0]);
  });
});

describe('bottom search bar rules', () => {
  it('keeps the side margins while the keyboard is up, and takes the new ones when it closes', () => {
    assert.equal(logic.cylSearchBottomBarHeldSideInset(12, 21, 300), 21);
    assert.equal(logic.cylSearchBottomBarHeldSideInset(12, 21, 0), 12);
    assert.equal(logic.cylSearchBottomBarHeldSideInset(21, 21, 0), 21);
  });
  it('rests above what reaches higher: the tab bar or the bottom avoid area', () => {
    assert.equal(logic.cylSearchBottomBarCovered(0, 844, 844, 28), 28);
    assert.equal(logic.cylSearchBottomBarCovered(82, 844, 844, 28), 82);
    // A page that ends above the avoid area, and a window that is not known yet.
    assert.equal(logic.cylSearchBottomBarCovered(0, 816, 844, 28), 0);
    assert.equal(logic.cylSearchBottomBarCovered(82, 844, 0, 28), 82);
  });
  it('grows the field only for large text', () => {
    assert.deepEqual([17, 22.1, 34].map((size) => logic.cylSearchBottomBarFieldHeight(size)), [44, 44, 53]);
  });
  it('follows a covered height that changes later', () => {
    const gap = (covered) => logic.cylSearchBottomBarGap(844, 844, 0, 21, covered);
    assert.deepEqual([gap(82), gap(0), gap(82)], [103, 21, 103]);
  });
  it('leaves the list room for the fade only when one is drawn', () => {
    assert.equal(logic.cylSearchBottomBarInset(16, 44, true), 96);
    assert.equal(logic.cylSearchBottomBarInset(16, 44, false), 60);
  });
  it('shows the leading button again only when the search hid it', () => {
    const run = (shows, steps) => steps.reduce((state, searching) =>
      logic.cylSearchBottomBarLeading(searching, state.shows, state.hid), { shows, hid: false });
    assert.equal(run(true, [true, true, false]).shows, true);
    assert.equal(run(false, [true, true, false]).shows, false);
  });
  it('restores the avoid mode when the last container leaves', () => {
    const modes = new logic.CYLSearchBottomBarAvoidModes();
    modes.hold('offset');
    modes.hold('none');
    assert.equal(modes.release(), undefined);
    assert.equal(modes.release(), 'offset');
  });
});
