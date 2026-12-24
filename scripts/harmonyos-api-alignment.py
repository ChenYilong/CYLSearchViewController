#!/usr/bin/env python3
"""Builds the iOS-to-HarmonyOS API table (docs/harmonyos-api-alignment.md, between the generated markers).

One row per public declaration of Sources/CYLSearchBar/*.swift, parsed as for the Android table
(android/merged/scripts/api-alignment.py): the iOS API, its doc comment, and the HarmonyOS counterpart. The third
column is TODO by default. A row is filled when the ArkTS sources (harmonyos/cylsearch/src/main/ets) declare the
counterpart: the type, the enum case, or the member inside the type's body, under the same name as on Android. A
row that is UIKit only gets `TODO: N/A on HarmonyOS: <reason>` (handled: it counts as done) from the rules below. A third column written by hand in the document is
kept. Score: rows not TODO / rows x 100.

Usage: python3 scripts/harmonyos-api-alignment.py [--check]
"""
import importlib.util, os, re, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
DOC = os.path.join(ROOT, 'docs', 'harmonyos-api-alignment.md')
BEGIN, END = '<!-- harmonyos-api-alignment:begin -->', '<!-- harmonyos-api-alignment:end -->'

spec = importlib.util.spec_from_file_location('android_alignment', os.path.join(ROOT, 'android', 'merged', 'scripts', 'api-alignment.py'))
android = importlib.util.module_from_spec(spec)
spec.loader.exec_module(android)


ETS = os.path.join(ROOT, 'harmonyos', 'cylsearch', 'src', 'main', 'ets')

# UIKit-only API: no counterpart in ArkUI, where a component is declared, not laid out or archived by hand.
NOT_APPLICABLE = {
    'init(coder:)': 'no archives in ArkUI (the state is restored with `decodeRestorableState`)',
    'init(nibName:bundle:)': 'not available on iOS either (`@available(*, unavailable)`)',
    'init(style:)': 'not available on iOS either (`@available(*, unavailable)`)',
    'layoutSubviews()': 'ArkUI lays a component out from its declaration',
    'point(inside:with:)': 'ArkUI sets a touch area in the declaration',
    'sizeThatFits(_:)': 'ArkUI measures a component from its declaration (`intrinsicContentSize` gives the height)',
    'traitCollectionDidChange(_:)': 'system colors (`sys.color.*`) follow the color mode by themselves',
}
# View objects iOS exposes for customization: ArkUI has none; the component draws them from the model's properties.
VIEW_OBJECTS = {
    ('CYLSearchBarView', n) for n in ('fieldView', 'searchIconView', 'cancelButton', 'backButton', 'forwardButton', 'placeholderLabel',
                                      'navigationButton', 'voiceButton', 'submitButton', 'iconButton')
} | {('CYLSearchBarItemView', 'imageView'), ('CYLSearchBarItemView', 'titleLabel'),
     ('CYLSearchBarItemView', 'badgeLabel')}


# Counterparts that are not a member of the model class (the component's builder parameters, struct parameters), and
# UIKit lifecycle or text traits ArkUI has no equivalent for.
MANUAL = {
    ('CYLSearchView', 'setRefreshHandler(_:)'): '`CYLSearchView.setRefreshHandler` (no `triggerMode` argument: the pull gesture is in CYLTableViewPlaceHolder, see docs/web-view-support.md)',
    ('CYLSearchBarAppearance', 'default'): '`CYLSearchBarAppearance.defaultAppearance`',
    ('CYLSearchBarAppearance', 'init()'): '`new CYLSearchBarAppearance()`',
    ('CYLSearchTableViewController', 'viewWillAppear(_:)'): 'N/A: a UIKit view life cycle override (iOS clears the tapped result\'s selection on return; the result rows here keep none)',
    ('CYLSearchTableViewController', 'viewDidLayoutSubviews()'): 'N/A: a UIKit layout pass override (iOS hides the bar the first time and places the empty view there; the list component lays both out itself)',
    # The parser puts it on CYLSearchNavigationBar because the Swift file declares it there, in an extension of CYLSearchBarView.
    ('CYLSearchBarView', 'trailingAccessoryViews'): '`CYLSearchBarComponent.trailingAccessoryViews` (a `@BuilderParam`)',
    ('CYLSearchBarView', 'leadingView'): '`CYLSearchBarComponent.leadingView` (a `@BuilderParam`)',
    ('CYLSearchBarItem', 'actualBadgeSuperView()'): '`CYLSearchBarItem.itemView` (the item\'s `CYLTagButton`, which draws the badge)',
    ('CYLSearchBarItemView', 'init(item:)'): '`CYLSearchBarItemView({ item })` (the `@Param item`)',
    ('CYLSearchPageLoadPhase', 'CYLSearchPageLoadPhase.idle'): '`CYLSearchPageLoadPhase.Idle`',
    ('CYLSearchPageLoadPhase', 'CYLSearchPageLoadPhase.loading'): '`CYLSearchPageLoadPhase.Loading`',
    ('CYLSearchPageLoadPhase', 'CYLSearchPageLoadPhase.finished'): '`CYLSearchPageLoadPhase.Finished`',
    ('CYLSearchPageLoadPhase', 'CYLSearchPageLoadPhase.failed'): '`CYLSearchPageLoadPhase.Failed`',
    ('CYLSearchLoadErrorPage', 'scenario'): '`CYLSearchLoadErrorPageView.scenario` (not run on a device: a `@Param` of the view that draws the error page; the model has no placeholder import)',
    ('CYLSearchLoadErrorPage', 'init(state:container:)'): '`new CYLSearchLoadErrorPage(state)` (no container: the page places `CYLSearchLoadErrorPageView`)',
    ('CYLSearchLoadProgressHUD', 'hud'): '`CYLSearchLoadProgressHUD.visible` and `CYLSearchLoadProgressHUD.fraction` (ArkUI has no HUD view object; `CYLSearchLoadProgressHUDView` draws them as a 3 vp bar)',
    ('CYLSearchLoadProgressHUD', 'init(state:container:)'): '`new CYLSearchLoadProgressHUD(state)` (no container: the page places `CYLSearchLoadProgressHUDView`)',
    ('CYLSearchBarView', 'didMoveToSuperview()'): 'N/A: a UIKit view life cycle override (iOS resumes the icon animation there; ArkUI builds the component from the model, so the engine view of the item starts with it)',
    ('CYLSearchBarView', 'didMoveToWindow()'): 'N/A: a UIKit view life cycle override (iOS resumes the icon animation there; ArkUI builds the component from the model, so the engine view of the item starts with it)',
    ('CYLSearchBarItemView', 'intrinsicContentSize'): 'TODO: N/A on HarmonyOS: ArkUI measures `CYLSearchBarItemView` from its content (36 vp minimum)',
    ('CYLSearchBottomBarGeometry', 'CYLSearchBottomBarGeometry'): (
        'parameters of `CYLSearchBottomBarContainer`; the optional HAR `cyl-search-bottom-bar` fills them for a tab bar '
        '(`CYLTabBarSearchBottomBarContainer`, `cylTabBarBottomSearchBar`, `cylTabBarSearchBottomBarCoveredHeight`, '
        '`cylTabBarSearchBottomBarRestingGap`, `cylTabBarSearchBottomBarSideInset`)'),
    ('CYLSearchBottomBarGeometry', 'bottomBarRestingGap'): '`CYLSearchBottomBarContainer.restingGap`',
    ('CYLSearchBottomBarGeometry', 'bottomBarSideInset'): '`CYLSearchBottomBarContainer.sideInset`',
    ('CYLSearchBottomBarGeometry', 'bottomBarCoveredHeight'): '`CYLSearchBottomBarContainer.coveredHeight`',
    ('CYLSearchBarView', 'installAtBottom(of:scrollView:)'): '`CYLSearchBottomBarContainer` (the page component; give the list `contentEndOffset(bottomContentInset)`)',
('CYLSearchBarView', 'embedsInNavigationBar'): 'TODO: N/A on HarmonyOS: ArkUI cannot move a component into the title of a page at run time, so there is no default move; `CYLSearchNavigationPage` (the title builder of a `NavDestination`, or a `Navigation` it creates) is the entry and a page declares it',
    ('CYLSearchBarView', 'autocapitalizationType'): 'TODO: N/A on HarmonyOS: ArkUI `TextInput` has no capitalization trait',
    ('CYLSearchBarView', 'autocorrectionType'): 'TODO: N/A on HarmonyOS: ArkUI `TextInput` has no autocorrection trait',
    ('CYLSearchView', 'safeAreaInsetsDidChange()'): 'TODO: N/A on HarmonyOS: ArkUI keeps the page inside the safe area by itself',
    ('CYLSearchView', 'dividerView'): 'TODO: N/A on HarmonyOS: ArkUI has no view objects; `CYLSearchComponent` draws the divider (`dividerColor`)',
    ('CYLSearchView', 'suggestionsTableView'): 'TODO: N/A on HarmonyOS: ArkUI has no view objects; `CYLSearchComponent` draws the list (`suggestionCellConfiguration`)',
    ('CYLSearchView', 'suggestionCacheHeaderView'): 'TODO: N/A on HarmonyOS: ArkUI has no view objects; `CYLSearchComponent.cacheHeader` draws it',
    ('CYLSearchView', 'suggestionCacheTitleLabel'): '`CYLSearchView.suggestionCacheTitle`',
    ('CYLSearchBarView', 'newSearchButton'): 'TODO: N/A on HarmonyOS: ArkUI has no view objects; `CYLSearchBarComponent` draws it in `CYLSearchBarModeMultiple` (`newSearchImage`)',
    ('CYLSearchBarView', 'tintColorDidChange()'): 'TODO: N/A on HarmonyOS: system colors follow the theme by themselves (`searchIndicatorColor` overrides)',
    ('CYLSearchView', 'clearSuggestionCacheButton'): '`CYLSearchView.clearSuggestionCache()` (the header button calls it)',
    ('CYLSearchBar', 'cancelButton'): 'TODO: N/A on HarmonyOS: ArkUI has no view objects; `CYLSearchBarComponent` draws Cancel (`cancelButtonTitle`, `cancelButtonFont`, `cancelButtonMarginsProvider`)',
    # The QMUI-shaped members moved from CYLSearchBar to CYLSearchBarView in the Swift core.
    ('CYLSearchBarView', 'backgroundView'): 'TODO: N/A on HarmonyOS: ArkUI has no view objects; `CYLSearchBarComponent` draws the bar\'s background from `barBackgroundColor`, `barBackgroundImage` and `barBorderColor`',
    ('CYLSearchBarView', 'segmentedControl'): 'TODO: N/A on HarmonyOS: ArkUI has no view objects; `CYLSearchBarComponent` draws the scope bar from `scopeButtonTitles`, the selection is `selectedScopeButtonIndex` (`scopeButtonHandler` on a tap)',
    # Renamed counterparts (the names HarmonyOS shipped first, as on Android).
    ('CYLSearchBarView', 'trailingAccessoryViewsMargins'): '`CYLSearchBarView.trailingAccessoryViewMargins` (the space around the `trailingAccessoryViews` builder)',
    ('CYLSearchBarView', 'leadingViewMargins'): '`CYLSearchBarView.leadingAccessoryViewMargins` (the space around `leadingView`)',
    ('CYLSearchBarView', 'submitFromKeyboard()'): '`CYLSearchBarView.enterKeyTapped` (`submit()`, or the editing submit of an editing bar)',
    ('CYLSearchView', 'willMove(toWindow:)'): 'TODO: N/A on HarmonyOS: the page reads `CYLSearchController.navigationBarHidden` while it is built; nothing is hidden outside the page, so a removed page leaves no bar hidden',
    ('CYLSearchView', 'hidesNavigationBarDuringPresentation'): '`CYLSearchController.hidesNavigationBarDuringPresentation` (the controller owns the page\'s navigation bar on HarmonyOS; true by default as on Android, iOS NO: the default waits for the owner)',
    ('CYLSearchBar', 'textFieldBackgroundImage(color:)'): 'TODO: N/A on HarmonyOS: ArkUI draws the field from a color (`fieldBackgroundColor`), so no resizable image is generated',
    ('CYLSearchBar', 'backgroundImage(color:borderColor:)'): 'TODO: N/A on HarmonyOS: ArkUI draws the bar from colors (`barBackgroundColor`, `barBorderColor`), so no resizable image is generated',
    ('CYLSearchController', 'swipeGestureRecognizer'): 'TODO: N/A on HarmonyOS: ArkUI declares the gesture in `CYLSearchComponent` (a `PanGesture`, enabled by `supportsSwipeToDismissSearch`), there is no recognizer object',
    ('CYLSearchBarView', 'embedInNavigationBar(of:)'): '`CYLSearchNavigationBar.embedInNavigationBar(searchBarView, hostsNavigationBar)` (a static method that takes the bar)',
    ('CYLSearchView', 'showSearch(in:animated:)'): '`CYLSearchView.showSearch` (ArkUI is declarative: the page places `CYLSearchComponent`; nothing is installed into another controller at run time)',
    ('CYLSearchController', 'gestureRecognizer(_:shouldBeRequiredToFailBy:)'): 'N/A: ArkUI gives a page no navigation pop gesture recognizer to order against; the search swipe is a `parallelGesture` and the system back gesture arrives as a back event',
    ('CYLSearchController', 'showEmptyView(scenario:)'): '`CYLSearchController.showEmptyViewScenario`',
    ('CYLSearchTableViewController', 'showEmptyView(scenario:)'): '`CYLSearchTableViewController.showEmptyViewScenario`',
    ('CYLSearchTableViewController', 'searchController(_:updateResultsFor:)'): '`CYLSearchTableViewController.searchControllerUpdateResultsForSearchString`',
    ('CYLSearchTagListHeader', 'applyRefreshIcon(to:)'): 'TODO: N/A on HarmonyOS: the page draws a tag list header (title and `CYLSearchRefreshButton`), so there is no More button to change; use `CYLSearchTagListHeader.refreshImage`',
}


def ets_sources():
    texts = []
    if os.path.isdir(ETS):
        for name in sorted(os.listdir(ETS)):
            if name.endswith('.ets'):
                texts.append(open(os.path.join(ETS, name), encoding='utf-8').read())
    return '\n'.join(texts)


def body_of(sources, owner):
    # The text of `class|interface|enum|struct <owner> ... {` up to the closing brace in column 0.
    m = re.search(r'^(?:export\s+)?(?:class|interface|enum|struct)\s+' + re.escape(owner) + r'\b.*?^\}', sources, re.M | re.S)
    return m.group(0) if m else None


def detect(sources, owner, swift, kind, kotlin):
    body = body_of(sources, owner)
    if (owner, swift) in MANUAL:
        return MANUAL[(owner, swift)]
    if kind in ('class', 'protocol', 'enum'):
        return f'`{owner}`' if body else None
    if swift in NOT_APPLICABLE:
        return 'TODO: N/A on HarmonyOS: ' + NOT_APPLICABLE[swift]
    if (owner, swift) in VIEW_OBJECTS:
        return 'TODO: N/A on HarmonyOS: ArkUI has no view objects; `CYLSearchBarComponent` / `CYLSearchBarItemView` draw it from the properties'
    if kind == 'method' and android.CONFORMANCE.match(swift):
        return 'TODO: N/A on HarmonyOS: a UIKit protocol conformance (ArkUI reports the same events to the model)'
    if body is None:
        return None
    if kind == 'case':
        # A case is written `flat` on iOS and `Flat` where the enum follows the Android spelling.
        for name in dict.fromkeys([swift.split('.')[-1], swift.split('.')[-1][:1].upper() + swift.split('.')[-1][1:]]):
            if re.search(r'^\s+' + re.escape(name) + r'\b\s*(=|,|$)', body, re.M):
                return f'`{owner}.{name}`'
        return None
    if kind == 'initializer':
        return f'`new {owner}(…)`' if re.search(r'^\s+constructor\(', body, re.M) else None
    name = (kotlin or swift).split('(')[0]
    for candidate in dict.fromkeys([name, swift.split('(')[0]]):
        if re.search(r'^\s+(?:@\w+\s+)*(?:static\s+|readonly\s+|private\s+)*(?:get\s+|set\s+)?' + re.escape(candidate) + r'\b\s*[(:?=<]', body, re.M):
            return f'`{owner}.{candidate}`'
    return None


def label(owner, swift, kind):
    if kind in ('class', 'protocol', 'enum'):
        return f'**{kind} `{owner}`**'
    return f'`{swift}`' if kind == 'case' else f'`{owner}.{swift}`'


def existing(doc):
    # The third column of rows already in the document, by their first column.
    kept = {}
    for line in doc.split('\n'):
        cells = [c.strip() for c in re.split(r'(?<!\\)\|', line)[1:-1]]
        if len(cells) == 3 and cells[0] not in ('iOS public API', ':---'):
            kept[cells[0]] = cells[2]
    return kept


def main():
    doc = open(DOC, encoding='utf-8').read()
    kept = existing(doc)
    table = ['| iOS public API | Doc comment | HarmonyOS |', '| :--- | :--- | :--- |']
    done = total = 0
    sources = ets_sources()
    for owner, swift, kind, comment, kotlin in android.parse_swift():
        first = label(owner, swift, kind)
        note = re.sub(r'\s+', ' ', comment).replace('|', '\\|').strip() or '—'
        if len(note) > 240:
            note = note[:237].rstrip() + '…'
        third = kept.get(first, 'TODO')
        if third.startswith('N/A: '):
            third = 'TODO: N/A on HarmonyOS: ' + third[len('N/A: '):]
        if third == 'TODO' or third.startswith('`') or third.startswith('TODO: N/A on HarmonyOS: '):
            third = detect(sources, owner, swift, kind, kotlin) or 'TODO'
        total += 1
        done += third != 'TODO'
        table.append(f'| {first} | {note} | {third} |')
    score = done * 100 // total if total else 0
    summary = f'Rows: {total}; implemented or N/A {done}, TODO {total - done}; score {score}/100.'
    block = BEGIN + '\n' + summary + '\n\n' + '\n'.join(table) + '\n' + END
    doc = re.sub(re.escape(BEGIN) + '.*?' + re.escape(END), lambda _: block, doc, flags=re.S)
    if '--check' not in sys.argv:
        open(DOC, 'w', encoding='utf-8', newline='\n').write(doc)
    print(summary)


if __name__ == '__main__':
    main()
