#!/usr/bin/env python3
"""Builds the iOS-to-Flutter API table (docs/flutter-api-alignment.md, between the generated markers).

The index is the public Dart API of CrossPlatform/flutter_cylsearch/lib: types, enum values, top-level constants,
fields, getters, methods and named constructors. See scripts/wrapper_api_alignment.py for the rules.

Usage: python3 scripts/flutter-api-alignment.py [--check] [--todo] [--unused]
"""
import os, re, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.dont_write_bytecode = True
import wrapper_api_alignment as wrapper

PACKAGE = os.path.join(wrapper.ROOT, 'CrossPlatform', 'flutter_cylsearch')
LIB = os.path.join(PACKAGE, 'lib', 'src')
DOC = os.path.join(wrapper.ROOT, 'docs', 'flutter-api-alignment.md')
# Each platform's bridge files, read together.
BRIDGES = {
    'iOS': os.path.join(PACKAGE, 'ios', 'cyl_search_view_controller', 'Sources', 'cyl_search_view_controller', 'FlutterCylsearchPlugin.swift'),
    'Android': os.path.join(PACKAGE, 'android', 'src', 'main', 'kotlin', 'com', 'cyl', 'search', 'flutter_cylsearch',
                            'FlutterCylsearchPlugin.kt'),
}
ANDROID_OPTIONS = os.path.join(os.path.dirname(BRIDGES['Android']), 'CYLFlutterBarOptions.kt')
# The cores' parsers of an item map.
ITEM_PARSERS = {
    'iOS': os.path.join(wrapper.ROOT, 'Sources', 'CYLSearchBar', 'CYLSearchBarView.swift'),
    'Android': os.path.join(wrapper.ROOT, 'android', 'merged', 'cylsearch', 'src', 'main', 'kotlin', 'com', 'cyl', 'search',
                            'CYLSearchBarView.kt'),
}
# Declarations for tests of the package itself: not part of its API.
INTERNAL = {'CYLSearchViewTypes'}


def dart_index():
    """Maps each public name (`Type`, `Type.member`, `topLevelConstant`) to its kind."""
    index = {}
    for name in sorted(os.listdir(LIB)):
        if not name.endswith('.dart') or name.startswith('._'):
            continue
        owner, kind, braces, parens = None, None, 0, 0
        for line in wrapper.code_lines(wrapper.read(os.path.join(LIB, name))):
            text = line.strip()
            if braces == 0 and parens == 0:
                m = re.match(r'^(?:abstract )?(?:final )?(class|enum) (\w+)', text)
                if m:
                    kind, owner = m.group(1), m.group(2)
                    if not owner.startswith('_') and owner not in INTERNAL:
                        index[owner] = kind
                    else:
                        owner = None
                elif text and not text.startswith(('@', '}', ')', '{')):
                    owner = None  # a top-level function or constant: what follows belongs to no type
                    m = re.match(r'^const \w+ (\w+) =', text)
                    if m and not m.group(1).startswith('_'):
                        index[m.group(1)] = 'constant'
            elif braces == 1 and parens == 0 and owner:
                if kind == 'enum':
                    m = re.match(r'^(\w+),?$', text)
                    if m:
                        index[f'{owner}.{m.group(1)}'] = 'value'
                else:
                    constructor = re.match(r'^(?:const |factory )?' + owner + r'(?:\.(\w+))?\(', text)
                    member = (re.match(r'^(?:static )?(?:final )?[^=;]*?\bFunction\(.*\)\?? (\w+);', text)
                              or re.match(r'^(?:static )?(?:final |const )?[\w<>?, .]+?[\w>?] (?:get )?(\w+)\s*(?:;|\(|=>|=|\{|<)', wrapper.without_function_types(text)))
                    if constructor:
                        index[f'{owner}.{constructor.group(1) or "new"}'] = 'constructor'
                    elif member and not member.group(1).startswith('_') and not text.startswith(('return ', '@')):
                        index[f'{owner}.{member.group(1)}'] = 'method' if re.search(re.escape(member.group(1)) + r'\s*[(<]', text) else 'field'
            braces += line.count('{') - line.count('}')
            parens += line.count('(') - line.count(')')
    for lifecycle in ('createState', 'initState', 'dispose', 'build', 'didUpdateWidget', 'attach', 'isAttached', 'toMap'):
        for key in [key for key in index if key.endswith('.' + lifecycle)]:
            del index[key]
    return index


def dart_events():
    """Maps each widget callback to the channel event that calls it, from the two dispatch functions."""
    text = wrapper.read(os.path.join(LIB, 'cyl_search_view.dart'))
    events = {}
    for function, owner in (('cylSearchViewDispatch', 'CYLSearchView'), ('cylSearchBarViewDispatch', 'CYLSearchBarView')):
        body = re.search(r'^void ' + function + r'\(.*?^\}', text, re.M | re.S).group(0)
        for part in re.split(r"\n\s*case '", body)[1:]:
            event = part.split("'")[0]
            for callback in re.findall(r'widget\.(\w+)\??\.call', part):
                events[f'{owner}.{callback}'] = event
            if 'item.onTap' in part:
                events['CYLSearchBarItem.onTap'] = event
    return events


# iOS type -> the Dart types that stand for it, searched in this order for a member with the same name.
OWNERS = {
    'CYLSearchView': ['CYLSearchView', 'CYLSearchViewWidgetController'],
    'CYLSearchBarView': ['CYLSearchBarView', 'CYLSearchBarWidgetController'],
    'CYLSearchController': ['CYLSearchView', 'CYLSearchViewWidgetController', 'CYLSearchListView'],
    'CYLSearchTableViewController': ['CYLSearchListView', 'CYLSearchListViewState'],
}

# Hand mappings: (iOS type, Swift declaration) -> ([Dart names], note), or 'N/A: reason' / 'TODO: note'.
MANUAL = {}


def to(owner, swift, refs, note=''):
    MANUAL[(owner, swift)] = (refs.split(), note)


MANUAL.update(wrapper.native_only('Dart'))
MANUAL[('CYLSearchBarView', 'pageDepth')] = 'N/A: nothing to set; the widget derives it from its Flutter route (`ModalRoute`) and sends it to the native bar'


# The look of an item.
to('CYLSearchBarItem', 'init(title:image:selectedImage:)', 'CYLSearchBarItem.title CYLSearchBarItem.image CYLSearchBarItem.selectedImage')
to('CYLSearchBarItem', 'automaticCornerRadius', 'CYLSearchBarItem.cornerRadius', 'leave it unset')
to('CYLSearchBarItem', 'index', 'CYLSearchBarView.onItemSelected', 'passed with a tap')
MANUAL[('CYLSearchBarItem', 'searchBarView')] = 'N/A: a native view; no native view handle crosses to Dart'

# The search bar.
bar = 'CYLSearchBarView'
to('CYLSearchBarViewDelegate', 'CYLSearchBarViewDelegate', 'CYLSearchBarView', 'its callbacks')
to(bar, 'delegate', 'CYLSearchBarView.onTextChanged CYLSearchBarView.onSubmitted CYLSearchBarView.onCancel CYLSearchBarView.onItemSelected', 'callbacks')
for selector, ref in (('-searchBarView:textDidChange:', 'onTextChanged'), ('-searchBarViewSearchButtonClicked:', 'onSubmitted'),
                      ('-searchBarViewCancelButtonClicked:', 'onCancel'), ('-searchBarViewBackButtonClicked:', 'onBackButtonClicked'),
                      ('-searchBarViewForwardButtonClicked:', 'onForwardButtonClicked'), ('-searchBarView:didSelectItem:', 'onItemSelected'),
                      ('-searchBarView:textDidChange:atIndex:', 'onTextChange'), ('-searchBarView:didCompleteSearch:atIndex:', 'onCompleteSearch'),
                      ('-searchBarView:didRemoveSearchAtIndex:', 'onRemoveSearch'), ('-searchBarView:didSelectSearch:atIndex:', 'onSelectSearch')):
    to('CYLSearchBarViewDelegate', selector, f'{bar}.{ref}')
to('CYLSearchBarViewDelegate', '-searchBarViewNavigationButtonClicked:', f'{bar}.onNavigationButtonTap {bar}.onBackPressed',
   'the button of `navigationIcon`, and the back button of `embedsInNavigationBar`')
to('CYLSearchBarViewDelegate', '-searchBarViewShouldBeginEditing:', f'{bar}.isEditable', 'a fixed answer, not a callback')
for selector, ref in (('-searchBarViewDidTapWhileNotEditable:', 'onTapWhileNotEditable'), ('-searchBarViewDidBeginEditing:', 'onBeginEditing'),
                      ('-searchBarViewDidEndEditing:', 'onEndEditing'), ('-searchBarViewVoiceButtonClicked:', 'onVoiceButtonTap'),
                      ('-searchBarView:didChangeIconified:', 'onIconifiedChanged')):
    to('CYLSearchBarViewDelegate', selector, f'{bar}.{ref}')
to(bar, 'navigationHandler', f'{bar}.onBackPressed', 'the back button of `embedsInNavigationBar` only')
to(bar, 'textFieldMarginsProvider', f'{bar}.textFieldMargins {bar}.activeTextFieldMargins', 'two values instead of a closure')
to(bar, 'cancelButtonMarginsProvider', f'{bar}.cancelButtonMargins {bar}.activeCancelButtonMargins', 'two values instead of a closure')
to(bar, 'cancelButtonFont', f'{bar}.cancelButtonFontSize', 'the size only')
to(bar, 'font', f'{bar}.fontSize', 'the size only')
to('CYLSearchTableViewController', 'CYLSearchTableViewController', 'CYLSearchListView')
to(bar, 'cancelButtonTitle', 'CYLSearchBarAppearance.cancelTitle')
to(bar, 'appearanceStyle', f'{bar}.appearance')
for name in ('fieldBackgroundColor', 'fieldCornerRadius', 'fieldBorderColor'):
    to(bar, name, f'CYLSearchBarAppearance.{name}')
to(bar, 'searchIcon', f'{bar}.showsSearchIcon', 'shown or hidden only; no custom image')
to(bar, 'applyNavigationFieldStyle()', f'{bar}.navigationFieldStyle')
to(bar, 'applyPreset(_:)', f'{bar}.navigationFieldStyle', 'the `navigationField` preset only')
to('CYLSearchBarPreset', 'CYLSearchBarPreset.navigationField', f'{bar}.navigationFieldStyle')
to(bar, 'embedInNavigationBar(of:)', f'{bar}.embedsInNavigationBar')
to(bar, 'showBackButton(animated:)', f'{bar}.showsBackButton {bar}.animatesBackButton', 'read when the native view is created')
to(bar, 'isEditingBar', f'{bar}.editingBar')
# The geometry protocol of the BottomSearchBar style.
GEOMETRY = 'CYLSearchBottomBarGeometry'
to(GEOMETRY, GEOMETRY, f'{bar}.installAtBottom', 'arguments of the page; Android; iOS needs a release with the component; for a CYLTabBar the optional package '
   '`cyl_search_bottom_bar` gives them (`cylBottomSearchBarRoom`, `CYLTabBar.bottomSearchBarRoom`)')
for member, argument in (('bottomBarRestingGap', 'restingGap'), ('bottomBarSideInset', 'sideInset'),
                         ('bottomBarCoveredHeight', 'coveredHeight')):
    to(GEOMETRY, member, f'{bar}.installAtBottom', f'the `{argument}` argument; Android; iOS needs a release with the component')
to(bar, 'bottomSearchBar(placeholder:)', f'{bar}.bottomSearchBar', 'Android; iOS needs a release with the component')
to(bar, 'bottomFadeColor', f'{bar}.installAtBottom', 'the `bottomFadeColor` argument; Android; iOS needs a release with the component')
to(bar, 'installAtBottom(of:scrollView:)', f'{bar}.installAtBottom', 'returns the page widget; Android; iOS needs a release with the component')
to(bar, 'editingBar(placeholder:actionTitle:)', f'{bar}.editingBar {bar}.actionTitle')
to(bar, 'editingSubmitHandler', f'{bar}.onEditingSubmitted')
for name in ('items', ):
    for swift in ('addItem(_:)', 'insertItem(_:at:)', 'removeItem(_:)', 'removeAllItems()', 'setItems(dictionaries:)'):
        to(bar, swift, f'{bar}.items', 'declarative: rebuild the widget with the new list')
to(bar, 'init(frame:)', 'CYLSearchBarView.new')
to(bar, 'becomeFirstResponder()', 'CYLSearchBarWidgetController.showKeyboard')

# Bar items and appearance.
item = 'CYLSearchBarItem'
to(item, 'handler', f'{item}.onTap')
to(item, 'itemAccessibilityIdentifier', f'{item}.accessibilityIdentifier')
to(item, 'restartAnimation()', 'CYLSearchBarWidgetController.restartItemAnimation', 'by index')
to(item, 'init(style:title:image:)', f'{item}.new')
to(item, 'init(title:image:)', f'{item}.icon {item}.text')
to(item, 'iconItem(image:title:handler:)', f'{item}.icon')
to(item, 'textItem(title:handler:)', f'{item}.text')
to(item, 'item(dictionary:)', f'{item}.new', 'the widget sends plain values to the native view, which builds the item')
look = 'CYLSearchBarAppearance'
to(look, 'textColor', f'{bar}.textColor')
to(look, 'placeholderColor', f'{bar}.placeholderColor')
to(look, 'placeholder', f'{bar}.placeholder')
for ios, dart in (('textFieldBackgroundColor', 'fieldBackgroundColor'), ('textFieldBorderColor', 'fieldBorderColor'),
                  ('textFieldCornerRadius', 'fieldCornerRadius')):
    to(look, ios, f'{look}.{dart}')

# The calls and the state of the search bar.
calls = 'CYLSearchBarWidgetController'
KEPT = {(bar, 'selectedSearchIndex')}
SUBMIT_NOTE = 'false while `shouldSubmitText` is still to answer'
to(bar, 'setText(_:submit:)', f'{calls}.setText')
to(bar, 'submit()', f'{calls}.submit', SUBMIT_NOTE)
to(bar, 'performFirstLevelTap()', f'{calls}.performFirstLevelTap')
to(bar, 'hideBackButton(animated:)', f'{calls}.hideBackButton')
to(bar, 'hideKeyboard()', f'{calls}.hideKeyboard')
to(bar, 'resignFirstResponder()', f'{calls}.hideKeyboard')
to(bar, 'setIconified(_:animated:)', f'{calls}.setIconified')
for name in ('selectedIndex', 'selectedSearchIndex', 'isEditingNewSearch', 'isBackButtonShown', 'backButtonProgress',
             'isEmbeddedInNavigationBar'):
    if (bar, name) not in KEPT:
        to(bar, name, f'CYLSearchBarState.{name}', f'from `{calls}.state()`')
to(bar, 'selectedItem', 'CYLSearchBarState.selectedIndex', 'the item is the one at that index of `items`')
to(bar, 'addItem(style:title:image:index:handler:)', f'{bar}.items', 'put the item in the list at that index')
MANUAL[(bar, 'pinToKeyboard(in:)')] = ('N/A: pins the native view with a native constraint, but the framework lays out the '
                                      'embedded view; pad by the keyboard inset (MediaQuery.viewInsets)')
to('CYLSearchBarViewDelegate', '-searchBarView:shouldSubmitText:', f'{bar}.shouldSubmitText',
   'asynchronous: the native view holds the submit until the answer')
to(bar, 'applyDefaultAppearance()', f'{bar}.usesDefaultAppearance')
to(bar, 'hasItem(of:)', f'{bar}.hasItem')
to(look, 'default', f'{look}.defaultAppearance',
   'a bar takes it when it is created; on iOS only the keys its appearance parser reads arrive')
to(look, 'init()', f'{look}.new')
to(look, 'copy(with:)', f'{look}.copyWith')
# Members whose iOS half is missing and that the text search of the bridges cannot tell.
ANDROID_ONLY = {'CYLSearchBarState', 'CYLSearchBarView.usesDefaultAppearance', 'CYLSearchBarView.shouldSubmitText',
                'CYLSearchBarView.searchButtonItem', 'CYLSearchBarView.fieldBorderWidth',
                'CYLSearchBarView.fieldBackgroundImage'} | {
    f'{calls}.{name}' for name in ('submit', 'performFirstLevelTap', 'hideBackButton', 'hideKeyboard',
                                   'setIconified')} | {
    f'{look}.{name}' for name in ('font', 'searchIconImage', 'clearIconImage', 'textFieldBackgroundImage', 'barBackgroundImage', 'barBorderColor', 'hidesBarBackground')}

# The search page: its settings, calls and state.
page_settings = ('resultsHeaderTitleProvider', 'resultsHeaderTextColor', 'dividerColor', 'contentView', 'suggestionFilter', 'suggestionImage', 'suggestionImageTintColor', 'suggestionBackgroundColor', 'suggestionTextColor', 'suggestionLineBreakMode', 'suggestionCacheFooterTitle', 'showsEmptySuggestionsPlaceholder', 'emptySuggestionsScenario', 'animationDuration', 'closesOnSubmit', 'backgroundColor', 'showsSuggestionsLaunchView', 'alwaysShowsSearchResultsController')
to('CYLSearchView', 'contentView', 'CYLSearchView.contentView', 'drawn over the native view where nothing is listed under the bar')
for name in ('showsSuggestionsLaunchView', 'alwaysShowsSearchResultsController'):
    to('CYLSearchController', name, f'CYLSearchView.{name}')
MANUAL[('CYLSearchView', 'suggestionCellConfiguration')] = ('N/A: configures each native cell; no native view handle '
                                                           'crosses to Dart. suggestionTextColor, suggestionImage, '
                                                           'suggestionLineBreakMode and suggestionFilter cross')
MANUAL[('CYLSearchViewDataSource', '-searchView:configureResultCell:withResult:')] = (
    'N/A: fills a native cell; no native view handle crosses to Dart, whose results are strings')
to('CYLSearchView', 'suggestionFilter', 'CYLSearchView.suggestionFilter', 'asked as the query changes, not while the native list filters')
to('CYLSearchControllerDelegate', '-searchController:willShowEmptyView:', 'CYLSearchView.onWillShowEmptyView',
   'reports only: the native view cannot be styled from Dart')
to('CYLSearchViewDelegate', '-searchView:didChangeFocus:', 'CYLSearchView.onFocusChanged')
to('CYLSearchViewDelegate', '-searchViewVoiceButtonClicked:', 'CYLSearchView.onVoiceButtonTap', 'with `showsVoiceButton`')
to('CYLSearchViewDelegate', '-searchViewNavigationButtonClicked:', 'CYLSearchView.onNavigationButtonTap',
   'with it the search stays open')
for swift in ('showSuggestions()', 'dismissSuggestions()'):
    to('CYLSearchView', swift, f'CYLSearchViewWidgetController.{swift[:-2]}')
to('CYLSearchView', 'filteredSuggestions', 'CYLSearchViewWidgetController.filteredSuggestions')
for swift in ('searchBarMaxY', 'isEmptyViewShowing', 'hideEmptyView()'):
    to('CYLSearchController', swift, f'CYLSearchViewWidgetController.{swift.split("(")[0]}')
for swift in ('showEmptyView(text:detailText:buttonTitle:buttonAction:)', 'showEmptyView(scenario:)'):
    to('CYLSearchController', swift, 'CYLSearchViewWidgetController.showEmptyView')
PAGE_ANDROID_ONLY = {f'CYLSearchView.{name}' for name in page_settings + (
    'onWillShowEmptyView', 'onFocusChanged', 'onVoiceButtonTap', 'onNavigationButtonTap')} | {
    f'CYLSearchViewWidgetController.{name}' for name in (
        'showSuggestions', 'dismissSuggestions', 'filteredSuggestions', 'searchBarMaxY', 'isEmptyViewShowing',
        'showEmptyView', 'hideEmptyView')}
ANDROID_ONLY |= PAGE_ANDROID_ONLY

# Items' text attributes and animated image, the presets and the navigation bar's height.
for swift, name in (('setTitleTextAttributes(_:for:)', 'titleTextAttributes'), ('titleTextAttributes(for:)', 'titleTextAttributes'),
                    ('setBadgeTextAttributes(_:for:)', 'badgeTextAttributes'), ('badgeTextAttributes(for:)', 'badgeTextAttributes')):
    to('CYLSearchBarItem', swift, f'CYLSearchBarItem.{name}', 'a map by state')
to('CYLSearchBarItem', 'animatedImage', 'CYLSearchBarItem.animatedImage', 'its frames and duration')
ANDROID_ONLY_ITEMS = {f'CYLSearchBarItem.{name}' for name in ('animatedImage', 'titleTextAttributes', 'badgeTextAttributes')} | {
    'CYLSearchBarView.preset', 'CYLSearchBarPreset'}
ANDROID_ONLY |= ANDROID_ONLY_ITEMS
preset = 'CYLSearchBarPreset'
to(preset, preset, 'CYLSearchBarPreset', 'for CYLSearchBarView.preset')
for case in ('pill', 'rounded', 'outlined', 'centeredCapsule', 'navigationField'):
    to(preset, f'{preset}.{case}', f'{preset}.{case}')
to('CYLSearchNavigationBar', 'standardHeight', 'CYLSearchNavigationBar.standardHeight', '44 on iOS, 56 on Android')

# The tag list's default style and refresh header: both native tag lists apply them.
tag_list = 'CYLTagListView'
style, header = 'CYLSearchTagListStyle', 'CYLSearchTagListHeader'
to(style, style, tag_list, 'its native tag list takes the default style')
for swift in ('applyDefaults(to:)', 'applyDefaultStyle(to:)'):
    to(style, swift, tag_list, 'every one applies it')
to(style, 'tagBackgroundStyle', f'{tag_list}.backgroundStyle', 'per list')
to(style, 'tagCornerRadius', f'{tag_list}.tagCornerRadius', 'per list')
ANDROID_ONLY |= {f'{tag_list}.tagCornerRadius'}
MANUAL[(style, 'styleCustomizer')] = ('N/A: a closure over the native CYLMenuStyle object, which does not cross; '
                                      'the look is set with backgroundStyle and tagCornerRadius')
to(header, header, f'{tag_list}.showsRefreshButton', 'the native header')
to(header, 'applyRefreshIcon(to:)', f'{tag_list}.showsRefreshButton', 'applied when true')
to(header, 'refreshAccessibilityLabel', f'{tag_list}.showsRefreshButton', "the icon carries the core's localized label")
MANUAL[(header, 'refreshImage')] = ('N/A: the Material refresh icon (the SF Symbol on iOS), which the native header draws; '
                                     'a Dart view has it as Icons.refresh')
ANDROID_ONLY |= {'CYLSearchViewWidgetController.addQuery', 'CYLSearchViewWidgetController.removeQuery'}

# The app's own history store and the package's resources.
driver_name = 'CYLSearchViewWidgetController'
store, resources = 'CYLSearchSuggestionCache', 'CYLSearchResources'
to(store, store, store, "implement it; the page lists a copy of its queries")
for name, calls_of_page in (('cachedQueries', ''), ('addQuery', f' {driver_name}.addQuery'),
                            ('removeQuery', f' {driver_name}.removeQuery'), ('removeAllQueries', '')):
    to(store, name, f'{store}.{name}{calls_of_page}', 'asynchronous')
to('CYLSearchView', 'suggestionCache', 'CYLSearchView.suggestionCache', "a store of yours; the built-in one is suggestionCachePolicy's")
to(resources, resources, resources)
to(resources, 'suggestionCache(policy:name:)', f'{resources}.suggestionCache')
to(resources, 'image(named:)', f'{resources}.image', 'PNG data')
for swift in ('localizedString(forKey:)', 'localizedString(forKey:language:)'):
    to(resources, swift, f'{resources}.localizedString', 'asynchronous')
ANDROID_ONLY |= {store, 'CYLSearchView.suggestionCache', resources} | {
    f'{store}.{name}' for name in ('cachedQueries', 'addQuery', 'removeQuery', 'removeAllQueries')} | {
    f'{resources}.{name}' for name in ('suggestionCache', 'image', 'localizedString')}

# The list with a search bar (a Dart widget).
table = 'CYLSearchTableViewController'
LIFECYCLE = 'N/A: a UIKit view controller lifecycle method; the widget has Flutter\'s own State lifecycle'
for swift in ('viewDidLoad()', 'viewWillAppear(_:)', 'viewDidLayoutSubviews()'):
    MANUAL[(table, swift)] = LIFECYCLE
MANUAL[(table, 'searchController')] = ('N/A: the controller UIKit presents from the table; the Dart list has no search page of its own '
                                       '(onSearchBarTap pushes yours)')
to(table, 'setUpSearchBar()', 'CYLSearchListView.searchBar', 'build the bar yourself, with the values it should have')
to(table, 'isEmptyViewShowing', 'CYLSearchListView.emptyView', 'not null while it shows')
to(table, 'showEmptyView(scenario:)', 'CYLSearchListView.emptyView', 'a CYLPlaceholderView of the scenario')

# The search page, the controller and the table.
page, driver = 'CYLSearchView', 'CYLSearchViewWidgetController'
to('CYLSearchViewDelegate', 'CYLSearchViewDelegate', page, 'its callbacks')
to(page, 'delegate', f'{page}.onTextChanged {page}.onSubmitted {page}.onSuggestionSelected {page}.onClose', 'callbacks')
for selector, ref, note in (('-searchViewWillShow:', 'onWillShow', ''), ('-searchViewWillClose:', 'onWillClose', ''),
                            ('-searchViewDidShow:', 'onDidShow', ''), ('-searchViewDidClose:', 'onClose', ''),
                            ('-searchView:textDidChange:', 'onTextChanged', ''),
                            ('-searchView:didSubmitText:', 'onSubmitted', 'the "handled" return value is not offered'),
                            ('-searchView:didSelectSuggestion:atIndex:', 'onSuggestionSelected', ''),
                            ('-searchView:didSelectResult:', 'onSelectResult', '')):
    to('CYLSearchViewDelegate', selector, f'{page}.{ref}', note)
to('CYLSearchViewDataSource', 'CYLSearchViewDataSource', f'{page}.results', 'a list of strings instead of a data source')
to('CYLSearchViewDataSource', '-searchView:resultsForQuery:', f'{page}.results {page}.onTextChanged', 'update the list as the query changes')
to(page, 'resultsDataSource', f'{page}.results')
to(page, 'searchResults', f'{page}.results')
to(page, 'refreshHandler', f'{page}.refreshEnabled {page}.onRefresh')
to(page, 'suggestionsFoldControl', f'{page}.suggestionsFoldControlPosition {page}.suggestionsFoldControlContent')
to(page, 'clearSuggestionCache()', f'{driver}.clearHistory')
to(page, 'searchOpen', f'{driver}.isActive')
for swift in ('showSearch()', 'showSearch(animated:)', 'showSearch(in:animated:)'):
    to(page, swift, f'{page}.new {driver}.setActive', 'push the widget as a route; `setActive(true)` reopens it')
for swift in ('closeSearch()', 'closeSearch(animated:)', 'closeSearch(animated:completion:)'):
    to(page, swift, f'{driver}.setActive {page}.onClose', '`setActive(false)`; `onClose` follows the close')
to(page, 'init(frame:)', f'{page}.new')
to(page, 'install(in:)', f'{page}.new', 'placed in the widget tree')
to(page, 'setSnapsHeader(_:for:in:)', 'CYLSearchListView.snapsHeaderSearchBar')

search = 'CYLSearchController'
to(search, search, page, 'the page is the search UI')
to(search, 'searchResultsDelegate', f'{page}.results {page}.onSelectResult')
to('CYLSearchControllerDelegate', 'CYLSearchControllerDelegate', f'{page}.onTextChanged {page}.results')
to('CYLSearchControllerDelegate', '-searchController:updateResultsForSearchString:', f'{page}.onTextChanged {page}.results')
to('CYLSearchTableViewController', 'searchController(_:updateResultsFor:)', f'{page}.onTextChanged {page}.results')
to(search, 'launchView', f'{page}.launchViewBuilder')
to('CYLSearchView', 'launchView', f'{page}.launchViewBuilder')
to(search, 'dimmingColor', f'{page}.scrimColor')
to(search, 'historyStore', f'{driver}.history {driver}.clearHistory')
to(search, 'historyDidChangeNotification', f'{page}.onHistoryChanged')
to('CYLSearchResources', 'historyDidChangeNotification', f'{page}.onHistoryChanged')
for swift in ('init(contentsViewController:resultsViewController:)', 'init(contentsViewController:resultsTableViewStyle:)', 'init(contentsViewController:)'):
    to(search, swift, f'{page}.new', 'push it as a route')
to(search, 'showSearch(animated:)', f'{driver}.setActive')
to(search, 'closeSearch(animated:)', f'{driver}.setActive')
to(search, 'searchOpen', f'{driver}.isActive')
to(search, 'installSearchBar(asHeaderOf:)', 'CYLSearchListView.searchBar')
to(search, 'install(in:)', f'{page}.new', 'placed in the widget tree')
to('CYLSearchTableViewController', 'showEmptyView(text:detailText:)', 'CYLSearchListView.emptyView', 'any widget')
to('CYLSearchTableViewController', 'hideEmptyView()', 'CYLSearchListView.emptyView', 'set it to null')
to('CYLSearchNavigationBar', 'CYLSearchNavigationBar', f'{bar}.embedsInNavigationBar')
to('CYLSearchNavigationBar', 'backHandler', f'{bar}.onBackPressed')
to('CYLSearchNavigationBar', 'holding(_:)', f'{bar}.embedsInNavigationBar')
to('CYLSearchNavigationBar', 'holding(_:showsBackButton:)', f'{bar}.embedsInNavigationBar {bar}.showsBackButton')
to('CYLSearchNavigationBar', 'init(frame:)', f'{bar}.embedsInNavigationBar')
to('CYLSearchTagListStyle', 'applyGrid(columns:to:)', 'CYLTagListView.columns')
to('CYLSearchTagListStyle', 'applyBackgroundStyle(named:to:)', 'CYLTagListView.backgroundStyle')

# The members the iOS core took from Android, Flutter and React Native.
# The accessory aliases: the Flutter bar has the plural names only.
for swift, ref in (('trailingAccessoryView', f'{bar}.trailingAccessoryViews'),
                   ('showsTrailingAccessoryView', f'{bar}.showsTrailingAccessoryViews'),
                   ('setShowsTrailingAccessoryView(_:animated:)', f'{calls}.setShowsTrailingAccessoryViews'),
                   ('trailingAccessoryViewMargins', f'{bar}.trailingAccessoryViewsMargins'),
                   ('leadingAccessoryView', f'{bar}.leadingView'),
                   ('showsLeadingAccessoryView', f'{bar}.showsLeadingView'),
                   ('setShowsLeadingAccessoryView(_:animated:)', f'{calls}.setShowsLeadingView'),
                   ('leadingAccessoryViewMargins', f'{bar}.leadingViewMargins')):
    to(bar, swift, ref, 'the same member under its Flutter name')
to(bar, 'setSearchButtonLook(_:)', f'{bar}.searchButtonItem', 'the look values of an item; the plugin sends them as that map')
to(bar, 'tintColor', 'CYLSearchBarAppearance.tintColor', 'set through the bar appearance')
to(bar, 'saveFieldLook()', f'{bar}.preset', 'declarative: a preset set back to null gives the field its look back')
to(bar, 'segmentedControl', f'{bar}.scopeButtonTitles {bar}.onScopeButtonSelected', 'the selection crosses as an index')
MANUAL[(bar, 'backgroundView')] = ('N/A: a native view; no native view handle crosses to Dart. Its color is '
                                   'CYLSearchBarAppearance.barBackgroundColor')
MANUAL[('CYLSearchView', 'willMove(toWindow:)')] = ('N/A: a UIKit override of the embedded native view, which gives the navigation bar back itself; the Flutter route owns its own app bar')
MANUAL[(bar, 'keyboardOverlapHandler')] = ('N/A: reports the keyboard over the view of pinToKeyboard(in:), which is N/A; '
                                           'Flutter reports the keyboard as MediaQuery.viewInsets')
to(table, 'opensSearchViewOnTap', 'CYLSearchListView.onSearchBarTap',
   'null edits the bar in place; a callback opens your search page')
MANUAL[(page, 'hidesNavigationBarDuringPresentation')] = (
    "N/A: a Flutter app's navigation bar is a widget of its own route (AppBar), which the native search view cannot hide")
to(page, 'useMirroredSuggestionCache(_:)', f'{page}.suggestionCache', 'a store of yours, or null for the built-in one')
to('CYLSearchResources', 'imagePNGData(named:)', f'{resources}.image', 'PNG data')
to('CYLSearchTagListStyle', 'tagContentHorizontalInset', tag_list, 'its native tag list takes the default inset')
to('CYLSearchTagListStyle', 'backgroundStyle(named:)', f'{tag_list}.backgroundStyle', 'by name')
# The native copy of a store that answers late: the plugin keeps one for a Dart CYLSearchSuggestionCache.
mirror = 'CYLSearchMirroredSuggestionCache'
for swift in (mirror, 'init(onChange:String?:)', 'replace(_:)'):
    to(mirror, swift, f'{page}.suggestionCache', 'the plugin keeps the native copy of a Dart store and its changes')
for name in ('cachedQueries', 'addQuery', 'removeQuery', 'removeAllQueries'):
    to(mirror, f'{name}()' if name in ('cachedQueries', 'removeAllQueries') else f'{name}(_:)', f'{store}.{name}',
       'the Dart store answers; asynchronous')
# The plain-value settings of the search view: in Dart each key is a widget parameter.
settings = 'CYLSearchViewSettings'
to(settings, settings, page, 'its parameters; the plugin applies them as this dictionary')
to(settings, 'init(view:loadImage:@escaping:)', f'{page}.new', 'images are asset keys')
to(settings, 'apply(_:)', f'{page}.new', 'rebuild the widget with other parameters')
to(settings, 'state()', f'{driver}.isActive {driver}.isRefreshing {driver}.isEmptyViewShowing {driver}.searchBarMaxY '
   f'{driver}.filteredSuggestions {driver}.listsContent {driver}.history', 'one call per value')
# The page's address: the iOS plugin has the string "url" as a keyboard type, which the text search takes for this member.
ANDROID_ONLY |= {f'{bar}.{name}' for name in ('alwaysEnablesCancelButton', 'usedAsTableHeaderView', 'scopeButtonTitles')} | {
    f'{calls}.goBack', f'{calls}.submitFromKeyboard', f'{driver}.listsContent', f'{page}.clearsQueryOnClose',
    'CYLSearchPageLoadState.url'}

# The search icon that follows a page load, the engines, the HUD and the address of the field (Android bridge and Dart only).
ICON = f'{bar}.searchIconLoadProgress'
to(bar, 'searchIconLoadProgress', ICON, 'a parameter; `bindLoadState` follows a `CYLSearchPageLoadState` instead')
to(bar, 'preferredSearchIconEngine', f'{bar}.preferredSearchIconEngine')
to(bar, 'searchIconAnimatesFramesWithoutEngine', f'{bar}.searchIconAnimatesFramesWithoutEngine')
to(bar, 'availableSearchIconEngines', f'{calls}.availableSearchIconEngines', 'asynchronous')
to(bar, 'resolvedSearchIconEngine', f'{calls}.resolvedSearchIconEngine', 'asynchronous')
to(bar, 'defaultSearchIcon', f'{bar}.showsSearchIcon', 'the core magnifier is the only icon a Dart bar can show')
to(bar, 'submittedAddress', f'{calls}.submittedAddress', 'asynchronous')
to(bar, 'bindLoadState(_:)', f'{calls}.bindLoadState')
to(bar, 'bindLoadState(_:hudContainer:)', f'{calls}.bindLoadState CYLSearchLoadProgressHUD', 'the container is the child of the HUD widget')
to('CYLSearchLoadProgressHUD', 'hud', 'CYLSearchLoadProgressHUD.topBarHeight CYLSearchLoadProgressHUD.color', 'the look of the bar')
to('CYLSearchLoadProgressHUD', 'init(state:container:)', 'CYLSearchLoadProgressHUD.new', 'the container is its `child`')
MANUAL[('CYLSearchLoadProgressHUD', 'stop()')] = ('N/A: the widget follows the state while it is in the tree and stops when it leaves '
                                                 '(`State.dispose`); a native HUD object has no widget counterpart to stop')
# The iOS URL field rows of PR 97: the wrappers' stop-button event and URL field preset.
to('CYLSearchBarViewDelegate', '-searchBarViewStopButtonClicked:', f'{bar}.onStopButtonClicked', 'the host calls its web view\'s `stopLoading`')
to(bar, 'applyURLFieldInput()', f'{bar}.urlFieldInput', 'a parameter; the page has the same one')
# Compiled and unit tested, not run on a device: the error page widget and the page lifecycle.
err = 'CYLSearchLoadErrorPage'
to(bar, 'loadRetryHandler', f'{err}.retryHandler', 'the error page is a widget placed over the web view, not a bar member')
to(err, 'retryHandler', f'{err}.retryHandler')
to(err, 'scenario', f'{err}.message {err}.retryTitle', 'the texts of the failed load; without them the package shows its own in the device language')
to(err, 'isShowing', 'CYLSearchPageLoadState.showsFailure', 'the widget follows the state you give it')
to(err, 'init(state:container:)', f'{err}.new {err}.state', 'the container is its `child`')
MANUAL[('CYLSearchView', 'launchTagView')] = 'N/A: no native view handle crosses the bridge'
MANUAL[(err, 'stop()')] = ('N/A: the widget follows the state while it is in the tree and stops when it leaves '
                           '(`State.dispose`); a native error page object has no widget counterpart to stop')
to('CYLSearchPageLifecycle', 'onPageDealloc(_:teardown:)', 'CYLSearchPageLifecycle.onPageDealloc', '`Finalizer`, asynchronous')
to('CYLSearchPageLoadCoordinator', 'init(container:scrollView:searchBarView:)', 'CYLSearchPageLoadCoordinator.new', '`container` is a widget, `scrollView` a `ScrollController`, `searchBarView` a `CYLSearchBarWidgetController`')
to('CYLSearchPageLifecycle', 'cancelTeardown(_:identifier:)', 'CYLSearchPageLifecycle.cancelTeardown')
to('CYLSearchURLCompletion', 'address(forText:searchEngineURLTemplate:)', 'CYLSearchURLCompletion.address')
ANDROID_ONLY |= {f'{bar}.searchIconLoadProgress', f'{bar}.preferredSearchIconEngine', f'{bar}.searchIconAnimatesFramesWithoutEngine',
                 f'{calls}.availableSearchIconEngines', f'{calls}.resolvedSearchIconEngine', f'{calls}.submittedAddress',
                 f'{calls}.bindLoadState', 'CYLSearchIconEngines.available'}


def main():
    index = dart_index()
    if '--index' in sys.argv:
        print('\n'.join(f'{key} {kind}' for key, kind in index.items()))
        return 0
    bridges = {side: wrapper.read(path) for side, path in BRIDGES.items()}
    bridges['Android'] += wrapper.read(ANDROID_OPTIONS)

    parsers = {side: wrapper.read(path) for side, path in ITEM_PARSERS.items()}
    events = dart_events()

    def check(ref, side, text):
        # An item crosses as one map that each core parses itself (iOS item(dictionary:), Android fromMap); a callback
        # comes back as the channel event the Dart dispatch names; anything else crosses under its own name.
        if ref.startswith('CYLSearchBarItem.') and ref not in events:
            text = parsers[side]
        name = events.get(ref, ref.split('.')[-1])
        return re.search(r'"' + re.escape(name) + r'"', text) is not None

    def bridge_note(refs):
        crossing = [ref for ref in refs if '.' in ref and (ref in events or index.get(ref) in ('field', 'method'))]
        # Widgets, slots and Dart-only members never cross the channel: no bridge names them.
        crossing = [ref for ref in crossing if ref in events or any(check(ref, side, text) for side, text in bridges.items())]
        return wrapper.one_sided(crossing, bridges, check)

    return wrapper.build('flutter', DOC, index, OWNERS, MANUAL, bridge_note, ANDROID_ONLY)


if __name__ == '__main__':
    sys.exit(main())
