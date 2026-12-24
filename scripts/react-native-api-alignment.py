#!/usr/bin/env python3
"""Builds the iOS-to-React-Native API table (docs/react-native-api-alignment.md, between the generated markers).

The index is the public TypeScript API of CrossPlatform/react-native-cylsearch/src: the components with the props of their
native specs (as SearchBarProps changes them), the methods of their handles, the types of CYLSearchProps.ts and the
exported constants. Deprecated names are left out. See scripts/wrapper_api_alignment.py for the rules.

Usage: python3 scripts/react-native-api-alignment.py [--check] [--todo] [--unused] [--index]
"""
import os, re, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.dont_write_bytecode = True
import wrapper_api_alignment as wrapper

PACKAGE = os.path.join(wrapper.ROOT, 'CrossPlatform', 'react-native-cylsearch')
SRC = os.path.join(PACKAGE, 'src')
IOS = os.path.join(PACKAGE, 'ios')
ANDROID = os.path.join(PACKAGE, 'android', 'src', 'main', 'java', 'com', 'cylsearch')
DOC = os.path.join(wrapper.ROOT, 'docs', 'react-native-api-alignment.md')
# Component -> the file stem of its native spec and bridges.
COMPONENTS = {
    'CYLSearchView': 'CylsearchView',
    'CYLSearchBarView': 'CylsearchBarView',
    'CYLSearchListView': 'CylsearchListView',
    'CYLTagListView': 'CylsearchTagListView',
    'CYLPlaceholderView': 'CylsearchPlaceholderView',
}
# The cores' parsers of an item.
ITEM_PARSERS = {
    'iOS': os.path.join(wrapper.ROOT, 'Sources', 'CYLSearchBar', 'CYLSearchBarView.swift'),
    'Android': os.path.join(wrapper.ROOT, 'android', 'merged', 'cylsearch', 'src', 'main', 'kotlin', 'com', 'cyl', 'search',
                            'CYLSearchBarView.kt'),
}
# TypeScript props that reach the native spec under another name.
NATIVE_NAMES = {
    'CYLSearchBarView.items': 'itemsJSON', 'CYLSearchBarView.leadingView': 'leadingViewJSON',
    'CYLSearchBarView.trailingAccessoryViews': 'trailingAccessoryViewsJSON',
    'CYLSearchBarView.appearanceStyle': 'appearanceStyleJSON', 'CYLSearchBarView.cancelButtonFont': 'cancelButtonFontJSON',
    'CYLSearchBarView.searchButtonHandler': 'onSearchButtonTap',
}


def members(block):
    """The names declared at the top level of a TypeScript object type body, without the deprecated ones."""
    found, doc, depth = [], '', 0
    for line in block.split('\n'):
        text = line.strip()
        if text.startswith(('/*', '*')):
            doc = ('' if text.startswith('/*') else doc) + ' ' + text
            continue
        if depth == 0:
            m = re.match(r'^(?:readonly )?(\w+)\??\s*[:(]', text)
            if m:
                if '@deprecated' not in doc:
                    found.append(m.group(1))
                doc = ''
        code = re.sub(r"'[^']*'", "''", re.split(r'(?:^|\s)//', text)[0])
        depth += sum(code.count(c) for c in '{(<[') - sum(code.count(c) for c in '})]') - len(re.findall(r'(?<!=)>', code))
    return found


def block_after(text, pattern, source):
    """The body between the braces that open at the end of `pattern`."""
    m = re.search(pattern, text)
    if not m:
        raise SystemExit(f'{source}: no match for {pattern}')
    depth, start = 1, m.end()
    for position in range(start, len(text)):
        depth += {'{': 1, '}': -1}.get(text[position], 0)
        if depth == 0:
            return text[start:position]
    raise SystemExit(f'{source}: unbalanced braces after {pattern}')


def typescript_index():
    """Maps each public name to its kind."""
    index = {}
    entry = wrapper.read(os.path.join(SRC, 'index.tsx'))
    types = wrapper.read(os.path.join(SRC, 'CYLSearchProps.ts'))
    for component, stem in COMPONENTS.items():
        if not re.search(r'^export function ' + component + r'\b', entry, re.M):
            raise SystemExit(f'index.tsx no longer exports {component}')
        index[component] = 'component'
        spec = wrapper.read(os.path.join(SRC, stem + 'NativeComponent.ts'))
        for name in members(block_after(spec, r'export interface NativeProps extends ViewProps \{', stem)):
            index[f'{component}.{name}'] = 'prop'
    # SearchBarProps: the native props without the omitted ones, plus its own.
    omitted = re.search(r'export type SearchBarProps = Omit<\s*NativeSearchBarProps,(.*?)> & \{', entry, re.S).group(1)
    for name in re.findall(r"'(\w+)'", omitted):
        index.pop(f'CYLSearchBarView.{name}', None)
    own = block_after(entry, r'export type SearchBarProps = Omit<[^&]*> & \{', 'SearchBarProps')
    for name in members(own):
        index[f'CYLSearchBarView.{name}'] = 'prop'
    # SearchViewProps: the native props without the omitted ones, plus the settings and its own.
    omitted = re.search(r'export type SearchViewProps = Omit<\s*NativeSearchViewProps,(.*?)> &', entry, re.S).group(1)
    for name in re.findall(r"'(\w+)'", omitted):
        index.pop(f'CYLSearchView.{name}', None)
    for member in members(block_after(types, r'export type CYLSearchViewSettings = \{', 'CYLSearchViewSettings')):
        index[f'CYLSearchView.{member}'] = 'prop'
    for name in members(block_after(entry, r'CYLSearchViewSettings & \{', 'SearchViewProps')):
        index[f'CYLSearchView.{name}'] = 'prop'
    for name in ('onListState', 'onEmptyViewButtonPress'):
        index.pop(f'CYLSearchListView.{name}', None)
    for handle, component in (('CYLSearchBarHandle', 'CYLSearchBarView'), ('CYLSearchListHandle', 'CYLSearchListView'),
                              ('CYLSearchViewHandle', 'CYLSearchView')):
        for name in members(block_after(entry, r'export type ' + handle + r' = \{', handle)):
            index[f'{component}.{name}'] = 'method'
    for name in ('CYLSearchBarItem', 'CYLSearchBarAppearance', 'CYLSearchBarAccessory', 'CYLFont', 'CYLEdgeInsets',
                 'CYLSearchBarState', 'CYLSearchViewState'):
        index[name] = 'type'
        for member in members(block_after(types, r'export type ' + name + r' = \{', name)):
            index[f'{name}.{member}'] = 'field'
    m = re.search(r'export type CYLSearchBarMode = ([^;]+);', types)
    index['CYLSearchBarMode'] = 'union'
    for value in re.findall(r"'(\w+)'", m.group(1)):
        index[f'CYLSearchBarMode.{value}'] = 'value'
    # The unions of index.tsx that stand for iOS enums of the search bar.
    index['cylSearchNavigationBarStandardHeight'] = 'export'
    for union in ('CYLSearchBarNavigationIcon', 'CYLSearchBarIconPosition', 'CYLSearchBarExpansionAnimation',
                  'CYLSearchBarPreset'):
        values = re.search(r'export type ' + union + r' =([^;]+);', entry).group(1)
        index[union] = 'union'
        for value in re.findall(r"'(\w+)'", values):
            index[f'{union}.{value}'] = 'value'
    stores = wrapper.read(os.path.join(SRC, 'CYLSearchResources.ts'))
    for name, kind, pattern in (('CYLSearchSuggestionCache', 'type', r'export interface CYLSearchSuggestionCache \{'),
                                ('CYLSearchResources', 'export', r'export const CYLSearchResources = \{')):
        index[name] = kind
        for member in members(block_after(stores, pattern, name)):
            index[f'{name}.{member}'] = 'field'
    for name in re.findall(r'^export (?:const|function) (\w+)', types, re.M):
        index[name] = 'export'
    # The search icon engines (CYLSearchResources.ts), the page load support and its components.
    index['CYLSearchIconEngines'] = 'export'
    for member in members(block_after(stores, r'export const CYLSearchIconEngines = \{', 'CYLSearchIconEngines')):
        index[f'CYLSearchIconEngines.{member}'] = 'field'
    web = wrapper.read(os.path.join(SRC, 'CYLSearchWebSupport.ts'))
    index['CYLSearchURLCompletion'] = 'export'
    for member in members(block_after(web, r'export const CYLSearchURLCompletion = \{', 'CYLSearchURLCompletion')):
        index[f'CYLSearchURLCompletion.{member}'] = 'field'
    index['CYLSearchPageLoadPhase'] = 'export'
    for value in re.findall(r'^ {2}(\w+): ', block_after(web, r'export const CYLSearchPageLoadPhase = \{', 'CYLSearchPageLoadPhase'), re.M):
        index[f'CYLSearchPageLoadPhase.{value}'] = 'value'
    index['CYLSearchPageLoadState'] = 'export'
    for member in re.findall(r'^ {2}(?!private)(?:get )?(\w+)\s*[(:=]', block_after(web, r'export class CYLSearchPageLoadState \{', 'CYLSearchPageLoadState'), re.M):
        index[f'CYLSearchPageLoadState.{member}'] = 'field'
    index['CYLSearchPageLoadCoordinator'] = 'export'
    for member in re.findall(r'^ {2}(?!private|constructor)(?:readonly |get )?(\w+)\s*[(:=]', block_after(web, r'export class CYLSearchPageLoadCoordinator \{', 'CYLSearchPageLoadCoordinator'), re.M):
        index[f'CYLSearchPageLoadCoordinator.{member}'] = 'field'
    progress = wrapper.read(os.path.join(SRC, 'CYLSearchLoadProgress.tsx'))
    for name in re.findall(r'^export (?:const|function) (\w+)', progress, re.M):
        index[name] = 'export'
    # Compiled and unit tested, not run on a device: the props of the error page component and the statics of the page lifecycle.
    for prop in ('state', 'onRetry', 'children', 'message', 'retryTitle', 'placeholderStyle'):
        if re.search(rf'^ {{2}}{prop}\??[:,= ]', progress.split('export function CYLSearchLoadErrorPage', 1)[-1], re.M):
            index[f'CYLSearchLoadErrorPage.{prop}'] = 'field'
    index['CYLSearchPageLifecycle'] = 'export'
    for member in re.findall(r'^ {2}static (\w+)\(', web, re.M):
        index[f'CYLSearchPageLifecycle.{member}'] = 'field'
    # The statics assigned to the components (`CYLSearchBarView.bottomSearchBar = ...`).
    for component, member in re.findall(r'^(CYLSearch\w+View)\.(\w+) =', entry, re.M):
        index[f'{component}.{member}'] = 'method'
    return index


def bridges_of(component):
    stem = COMPONENTS[component]
    shared = [name for name in os.listdir(IOS) if name.startswith('CYLRN') and name.endswith('.mm')]
    ios = [stem + '.mm'] + (shared if component == 'CYLSearchListView' else ['CYLRNSearchSupport.mm'])
    android = [stem + '.kt', stem + 'Manager.kt'] + (['CylsearchBarOptions.kt'] if component == 'CYLSearchBarView' else [])
    return {
        'iOS': '\n'.join(wrapper.read(os.path.join(IOS, name)) for name in ios if os.path.exists(os.path.join(IOS, name))),
        'Android': '\n'.join(wrapper.read(os.path.join(ANDROID, name)) for name in android if os.path.exists(os.path.join(ANDROID, name))),
    }


def code_only(text):
    return re.sub(r'/\*.*?\*/|//[^\n]*', ' ', text, flags=re.S)


def reads(ref, side, text):
    """Whether a native bridge names the prop, event or command behind `ref`."""
    name = NATIVE_NAMES.get(ref, ref.split('.')[-1])
    patterns = [r'\b' + name + r'\b', r'\bset' + name[0].upper() + name[1:] + r'\b']
    if name.startswith('on'):
        patterns.append(r'"top' + name[2:] + r'"')
    return any(re.search(pattern, text) for pattern in patterns)


# iOS type -> the components that stand for it, searched in this order for a member with the same name.
OWNERS = {
    'CYLSearchView': ['CYLSearchView'],
    'CYLSearchBarView': ['CYLSearchBarView'],
    'CYLSearchController': ['CYLSearchListView'],
    'CYLSearchTableViewController': ['CYLSearchListView'],
}

# Hand mappings: (iOS type, Swift declaration) -> ([TypeScript names], note), or 'N/A: reason' / 'TODO: note'.
MANUAL = {}


def to(owner, swift, refs, note=''):
    MANUAL[(owner, swift)] = (refs.split(), note)


# Enum values the TypeScript API writes as strings: (iOS type, iOS case) -> (prop, string). The string must be in the prop's
# declaration or in a native bridge.
VALUES = {}


def value(owner, case, ref, text):
    VALUES[(owner, f'{owner}.{case}')] = (ref, text)
    to(owner, f'{owner}.{case}', ref, f'"{text}"')


MANUAL.update(wrapper.native_only('TypeScript'))

# The look of an item.
to('CYLSearchBarItem', 'init(title:image:selectedImage:)', 'CYLSearchBarItem.title CYLSearchBarItem.image CYLSearchBarItem.selectedImage')
to('CYLSearchBarItem', 'automaticCornerRadius', 'CYLSearchBarItem.cornerRadius', 'leave it unset')
to('CYLSearchBarItem', 'index', 'CYLSearchBarView.onItemSelect', 'passed with a tap')
MANUAL[('CYLSearchBarItem', 'searchBarView')] = 'N/A: a native view; no native view handle crosses to TypeScript'

# The search bar.
bar, handle = 'CYLSearchBarView', 'CYLSearchBarView.setActive'
to('CYLSearchBarViewDelegate', 'CYLSearchBarViewDelegate', bar, 'its event props')
to(bar, 'delegate', f'{bar}.onTextChange {bar}.onSubmit {bar}.onCancel {bar}.onItemSelect {bar}.onActiveChange', 'event props')
for selector, ref, note in (('-searchBarView:textDidChange:', 'onTextChange', 'index -1 in single mode'),
                            ('-searchBarViewSearchButtonClicked:', 'onSubmit', ''), ('-searchBarViewCancelButtonClicked:', 'onCancel', ''),
                            ('-searchBarViewBackButtonClicked:', 'onBackButtonClicked', ''),
                            ('-searchBarViewForwardButtonClicked:', 'onForwardButtonClicked', ''),
                            ('-searchBarViewDidBeginEditing:', 'onActiveChange', 'active true'),
                            ('-searchBarViewDidEndEditing:', 'onActiveChange', 'active false'),
                            ('-searchBarViewDidTapWhileNotEditable:', 'onTapWhileNotEditable', ''),
                            ('-searchBarViewVoiceButtonClicked:', 'onVoiceButtonTap', ''),
                            ('-searchBarView:didChangeIconified:', 'onIconifiedChange', ''),
                            ('-searchBarView:didSelectItem:', 'onItemSelect', ''),
                            ('-searchBarView:textDidChange:atIndex:', 'onTextChange', ''),
                            ('-searchBarView:didCompleteSearch:atIndex:', 'onCompleteSearch', ''),
                            ('-searchBarView:didRemoveSearchAtIndex:', 'onRemoveSearch', ''),
                            ('-searchBarView:didSelectSearch:atIndex:', 'onSelectSearch', '')):
    to('CYLSearchBarViewDelegate', selector, f'{bar}.{ref}', note)
to('CYLSearchBarViewDelegate', '-searchBarViewShouldBeginEditing:', f'{bar}.isEditable', 'a fixed answer, not a callback')
to('CYLSearchBarViewDelegate', '-searchBarViewNavigationButtonClicked:', f'{bar}.onNavigationButtonTap {bar}.onBackButtonTap',
   'the button of `navigationIcon`, and the back button of `embedsInNavigationBar`')
to(bar, 'navigationHandler', f'{bar}.onBackButtonTap', 'the back button of `embedsInNavigationBar` only')
to(bar, 'textFieldMarginsProvider', f'{bar}.fieldMargins {bar}.searchingFieldMargins', 'two values instead of a closure')
to(bar, 'cancelButtonMarginsProvider', f'{bar}.cancelMargins {bar}.searchingCancelMargins', 'two values instead of a closure')
to(bar, 'font', 'CYLSearchBarAppearance.fontSize', 'the size only')
to(bar, 'cancelButtonTitle', 'CYLSearchBarAppearance.cancelTitle')
to(bar, 'fieldBackgroundColor', 'CYLSearchBarAppearance.fieldBackgroundColor')
to(bar, 'fieldCornerRadius', 'CYLSearchBarAppearance.fieldCornerRadius')
to(bar, 'applyDefaultAppearance()', f'{bar}.usesDefaultAppearance')
to(bar, 'searchIcon', f'{bar}.showsSearchIcon', 'shown or hidden only; no custom image')
to(bar, 'applyNavigationFieldStyle()', f'{bar}.navigationFieldStyle')
to(bar, 'applyPreset(_:)', f'{bar}.navigationFieldStyle', 'the `navigationField` preset only')
to('CYLSearchBarPreset', 'CYLSearchBarPreset.navigationField', f'{bar}.navigationFieldStyle')
to(bar, 'embedInNavigationBar(of:)', f'{bar}.embedsInNavigationBar')
to(bar, 'showBackButton(animated:)', f'{bar}.showsBackButton {bar}.animatesBackButton', 'set true')
to(bar, 'hideBackButton(animated:)', f'{bar}.showsBackButton', 'set false')
for name in ('setShowsLeadingView', 'setShowsTrailingAccessoryViews'):
    prop = 'showsLeadingView' if name == 'setShowsLeadingView' else 'showsTrailingAccessoryViews'
    to(bar, f'{name}(_:animated:)', f'{bar}.{prop} {bar}.animatesChanges')
to(bar, 'setShowsCancelButton(_:animated:)', f'{bar}.showsCancelButton {bar}.animatesChanges')
for name in ('showKeyboard()', 'becomeFirstResponder()'):
    to(bar, name, handle, '`setActive(true)` on the ref')
for name in ('hideKeyboard()', 'resignFirstResponder()'):
    to(bar, name, handle, '`setActive(false)` on the ref')
to(bar, 'isEditingBar', f'{bar}.editingBar')
to(bar, 'navigationImage', f'{bar}.navigationImage', 'on an ordinary bar it shows only with `showsLeadingView`')
# The geometry protocol of the BottomSearchBar style.
GEOMETRY = 'CYLSearchBottomBarGeometry'
to(GEOMETRY, GEOMETRY, f'{bar}.installAtBottom', 'options of the page; Android; iOS with the `BottomBar` subspec; `cylBottomSearchBarRoom` gives them '
   'for a tab bar')
for member, option in (('bottomBarRestingGap', 'restingGap'), ('bottomBarSideInset', 'sideInset'),
                       ('bottomBarCoveredHeight', 'bottomInset')):
    to(GEOMETRY, member, f'{bar}.installAtBottom', f'the `{option}` option; Android; iOS with the `BottomBar` subspec')
to(bar, 'bottomSearchBar(placeholder:)', f'{bar}.bottomSearchBar', 'Android; iOS with the `BottomBar` subspec')
to(bar, 'bottomFadeColor', f'{bar}.installAtBottom', 'the `bottomFadeColor` argument; Android; iOS with the `BottomBar` subspec')
to(bar, 'installAtBottom(of:scrollView:)', f'{bar}.installAtBottom', 'returns the page widget; Android; iOS with the `BottomBar` subspec')
to(bar, 'editingBar(placeholder:actionTitle:)', f'{bar}.editingBar {bar}.actionTitle')
to(bar, 'editingSubmitHandler', f'{bar}.onEditingSubmit')
for swift in ('addItem(_:)', 'insertItem(_:at:)', 'removeItem(_:)', 'removeAllItems()', 'setItems(dictionaries:)'):
    to(bar, swift, f'{bar}.items', 'declarative: render the new list')
for swift in ('addSearch(_:)', 'removeSearch(at:)'):
    to(bar, swift, f'{bar}.searches', 'declarative: render the new list; the selection is not set from code')
to(bar, 'init(frame:)', bar)

# Bar items, appearance and values written as strings.
item, look = 'CYLSearchBarItem', 'CYLSearchBarAppearance'
to(item, 'handler', f'{item}.onPress')
to(item, 'itemAccessibilityIdentifier', f'{item}.accessibilityIdentifier')
to(item, 'restartAnimation()', f'{bar}.restartItemAnimation', 'by index')
for swift in ('init(style:title:image:)', 'init(title:image:)', 'item(dictionary:)'):
    to(item, swift, item, 'an object literal')
to(item, 'iconItem(image:title:handler:)', f'{item}.style', 'an object with "icon"')
to(item, 'textItem(title:handler:)', f'{item}.style', 'an object with "text"')
to(item, 'divider()', f'{item}.style', 'an object with "divider"')
to(look, 'placeholder', f'{bar}.placeholder')
to(look, 'textFieldBackgroundColor', f'{look}.fieldBackgroundColor')
to(look, 'textFieldCornerRadius', f'{look}.fieldCornerRadius')
for owner, ref, cases in (('CYLSearchBarItemStyle', f'{item}.style', ('icon', 'divider', 'text')),
                          ('CYLSearchBarSearchButtonStyle', f'{bar}.searchButtonStyle', ('text', 'icon')),
                          ('CYLSearchBarBackForwardButtonStyle', f'{bar}.backForwardButtonStyle', ('flat', 'liquidGlass')),
                          ('CYLSearchBarStyle', f'{bar}.searchBarStyle', ('plain', 'bordered')),
                          ('CYLSearchBarCancelButtonStyle', f'{bar}.cancelButtonStyle', ('text', 'icon')),
                          ('CYLSearchSuggestionStyle', 'CYLSearchView.suggestionStyle', ('list', 'tags'))):
    to(owner, owner, ref, 'a string')
    for case in cases:
        value(owner, case, ref, case)

# The calls and the state of the search bar.
KEPT = set()
SUBMIT_NOTE = 'no return value; `onSubmit` tells'
to(bar, 'setText(_:submit:)', f'{bar}.setText')
to(bar, 'submit()', f'{bar}.submit', SUBMIT_NOTE)
to(bar, 'performFirstLevelTap()', f'{bar}.performFirstLevelTap')
to(bar, 'hideBackButton(animated:)', f'{bar}.hideBackButton')
to(bar, 'hideKeyboard()', f'{bar}.hideKeyboard')
to(bar, 'resignFirstResponder()', f'{bar}.hideKeyboard')
to(bar, 'setIconified(_:animated:)', f'{bar}.setIconified')
for name in ('selectedIndex', 'selectedSearchIndex', 'isEditingNewSearch', 'isBackButtonShown', 'backButtonProgress',
             'isEmbeddedInNavigationBar'):
    if (bar, name) not in KEPT:
        to(bar, name, f'CYLSearchBarState.{name}', 'from `getState()`')
to(bar, 'selectedItem', 'CYLSearchBarState.selectedIndex', 'the item is the one at that index of `items`')
to(bar, 'addItem(style:title:image:index:handler:)', f'{bar}.items', 'put the item in the list at that index')
MANUAL[('CYLSearchView', 'willMove(toWindow:)')] = ('N/A: a UIKit override of the embedded native view, which gives the navigation bar back itself; React Navigation owns the header')
to(bar, 'tintColor', 'CYLSearchBarAppearance.tintColor', 'set through the bar appearance')
MANUAL[(bar, 'pinToKeyboard(in:)')] = ('N/A: pins the native view with a native constraint, but the framework lays out the '
                                      'embedded view; pad by the keyboard inset (KeyboardAvoidingView)')
to('CYLSearchBarViewDelegate', '-searchBarView:shouldSubmitText:', f'{bar}.shouldSubmitText',
   'asynchronous: the native view holds the submit until the answer')
for name in ('beginNewSearch', 'completeSearch'):
    to(bar, f'{name}()', f'{bar}.{name}')
to(bar, 'selectSearch(at:)', f'{bar}.selectSearch')
to(bar, 'hasItem(of:)', 'cylSearchBarHasItem')
to(look, 'default', 'setCylDefaultSearchBarAppearance cylDefaultSearchBarAppearance',
   'a bar takes it when it is created; on iOS only the keys its appearance parser reads arrive')
MANUAL[(look, 'init()')] = "N/A: a plain object: `{}` is a style with the core's own defaults"
MANUAL[(look, 'copy(with:)')] = 'N/A: a plain object: `{ ...style }` copies it'
to(look, 'textFieldBorderColor', f'{look}.fieldBorderColor')
# Members whose iOS half is missing and that the text search of the bridges cannot tell.
ANDROID_ONLY = {'CYLSearchBarState', 'CYLSearchBarView.shouldSubmitText', 'CYLSearchBarView.searchButtonItem',
                'CYLSearchBarView.fieldBorderColor', 'CYLSearchBarView.fieldBorderWidth',
                'CYLSearchBarView.fieldBackgroundImage'} | {
    f'CYLSearchBarView.{name}' for name in ('submit', 'performFirstLevelTap', 'hideBackButton',
                                            'hideKeyboard', 'setIconified', 'beginNewSearch', 'completeSearch',
                                            'selectSearch')} | {
    f'{look}.{name}' for name in ('fieldBorderColor', 'barBackgroundColor', 'font', 'searchIconImage', 'clearIconImage', 'textFieldBackgroundImage', 'barBackgroundImage', 'barBorderColor', 'hidesBarBackground')}

# The search page: its settings, calls and state.
page_settings = ('resultsHeaderTitleProvider', 'resultsHeaderTextColor', 'dividerColor', 'contentView', 'suggestionFilter', 'suggestionImage', 'suggestionImageTintColor', 'suggestionBackgroundColor', 'suggestionTextColor', 'suggestionLineBreakMode', 'suggestionCacheFooterTitle', 'showsEmptySuggestionsPlaceholder', 'emptySuggestionsScenario', 'animationDuration', 'closesOnSubmit', 'backgroundColor', 'showsSuggestionsLaunchView', 'alwaysShowsSearchResultsController')
to('CYLSearchView', 'contentView', 'CYLSearchView.contentView', 'drawn over the native view where nothing is listed under the bar')
for name in ('showsSuggestionsLaunchView', 'alwaysShowsSearchResultsController'):
    to('CYLSearchController', name, f'CYLSearchView.{name}')
MANUAL[('CYLSearchView', 'suggestionCellConfiguration')] = ('N/A: configures each native cell; no native view handle '
                                                           'crosses to TypeScript. suggestionTextColor, suggestionImage, '
                                                           'suggestionLineBreakMode and suggestionFilter cross')
MANUAL[('CYLSearchViewDataSource', '-searchView:configureResultCell:withResult:')] = (
    'N/A: fills a native cell; no native view handle crosses to TypeScript, whose results are strings')
to('CYLSearchView', 'suggestionFilter', 'CYLSearchView.suggestionFilter', 'asked as the query changes, not while the native list filters')
to('CYLSearchControllerDelegate', '-searchController:willShowEmptyView:', 'CYLSearchView.onWillShowEmptyView',
   'reports only: the native view cannot be styled from TypeScript')
to('CYLSearchViewDelegate', '-searchView:didChangeFocus:', 'CYLSearchView.onFocusChange')
to('CYLSearchViewDelegate', '-searchViewVoiceButtonClicked:', 'CYLSearchView.onVoiceButtonTap', 'with `showsVoiceButton`')
to('CYLSearchViewDelegate', '-searchViewNavigationButtonClicked:', 'CYLSearchView.onNavigationButtonTap',
   'with it the search stays open')
for swift in ('showSuggestions()', 'dismissSuggestions()'):
    to('CYLSearchView', swift, f'CYLSearchView.{swift[:-2]}')
to('CYLSearchView', 'filteredSuggestions', 'CYLSearchViewState.filteredSuggestions', 'from `getState()`')
for name in ('isRefreshing', 'searchOpen', 'isActive'):
    to('CYLSearchView', name, f'CYLSearchViewState.{name}', 'from `getState()`')
to('CYLSearchView', 'setActive(_:animated:)', 'CYLSearchView.setActive')
for swift in ('closeSearch()', 'closeSearch(animated:)'):
    to('CYLSearchView', swift, 'CYLSearchView.closeSearch')
to('CYLSearchView', 'closeSearch(animated:completion:)', 'CYLSearchView.closeSearch', 'the promise is the completion')
to('CYLSearchController', 'launchView', 'CYLSearchView.launchView', 'drawn over the native view')
for name in ('isActive', 'searchOpen'):
    to('CYLSearchController', name, f'CYLSearchViewState.{name}', 'of `CYLSearchView`, from `getState()`')
for swift in ('searchBarMaxY', 'isEmptyViewShowing'):
    to('CYLSearchController', swift, f'CYLSearchViewState.{swift}', 'from `getState()`')
for swift in ('showEmptyView(text:detailText:buttonTitle:buttonAction:)', 'showEmptyView(scenario:)'):
    to('CYLSearchController', swift, 'CYLSearchView.showEmptyView')
to('CYLSearchController', 'hideEmptyView()', 'CYLSearchView.hideEmptyView')
ANDROID_ONLY |= {'CYLSearchViewState'} | {f'CYLSearchView.{name}' for name in page_settings + (
    'launchView', 'onWillShowEmptyView', 'onFocusChange', 'onVoiceButtonTap', 'onNavigationButtonTap', 'setActive',
    'closeSearch', 'showSuggestions', 'dismissSuggestions', 'showEmptyView', 'hideEmptyView')}

# Items' text attributes and animated image, the presets and the navigation bar's height.
for swift, name in (('setTitleTextAttributes(_:for:)', 'titleTextAttributes'), ('titleTextAttributes(for:)', 'titleTextAttributes'),
                    ('setBadgeTextAttributes(_:for:)', 'badgeTextAttributes'), ('badgeTextAttributes(for:)', 'badgeTextAttributes')):
    to('CYLSearchBarItem', swift, f'CYLSearchBarItem.{name}', 'a map by state')
to('CYLSearchBarItem', 'animatedImage', 'CYLSearchBarItem.animatedImage', 'its frames and duration')
ANDROID_ONLY_ITEMS = {f'CYLSearchBarItem.{name}' for name in ('animatedImage', 'titleTextAttributes', 'badgeTextAttributes')} | {
    'CYLSearchBarView.preset', 'CYLSearchBarPreset'}
ANDROID_ONLY |= ANDROID_ONLY_ITEMS
preset = 'CYLSearchBarPreset'
to(preset, preset, 'CYLSearchBarPreset CYLSearchBarView.preset', 'a string')
for case in ('pill', 'rounded', 'outlined', 'centeredCapsule', 'navigationField'):
    to(preset, f'{preset}.{case}', f'{preset}.{case}')
to('CYLSearchNavigationBar', 'standardHeight', 'cylSearchNavigationBarStandardHeight', '44 on iOS, 56 on Android')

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
ANDROID_ONLY |= {f'CYLSearchView.{name}' for name in ('addQuery', 'removeQuery', 'clearHistory', 'getState')}

# The app's own history store and the package's resources.
store, resources = 'CYLSearchSuggestionCache', 'CYLSearchResources'
to(store, store, store, "implement it; the page lists a copy of its queries")
for name, of_page in (('cachedQueries', 'getState'), ('addQuery', 'addQuery'), ('removeQuery', 'removeQuery'),
                      ('removeAllQueries', 'clearHistory')):
    to(store, name, f'{store}.{name} CYLSearchView.{of_page}')
to('CYLSearchView', 'suggestionCache', 'CYLSearchView.suggestionCache', "a store of yours; the built-in one is suggestionCachePolicy's")
to(resources, resources, resources)
to(resources, 'suggestionCache(policy:name:)', f'{resources}.suggestionCache')
to(resources, 'image(named:)', f'{resources}.image', 'a data URI')
for swift in ('localizedString(forKey:)', 'localizedString(forKey:language:)'):
    to(resources, swift, f'{resources}.localizedString', 'asynchronous')
ANDROID_ONLY |= {store, 'CYLSearchView.suggestionCache', resources} | {
    f'{store}.{name}' for name in ('cachedQueries', 'addQuery', 'removeQuery', 'removeAllQueries')} | {
    f'{resources}.{name}' for name in ('suggestionCache', 'image', 'localizedString')}
MANUAL[(header, 'refreshImage')] = 'N/A: a native image, drawn by the native header (showsRefreshButton); it does not cross to TypeScript'

# The list with a search bar (the core's CYLSearchListView).
table, listing_ref = 'CYLSearchTableViewController', 'CYLSearchListView'
LIFECYCLE = 'N/A: a UIKit view controller lifecycle method; the component has React\'s own lifecycle'
for swift in ('viewDidLoad()', 'viewWillAppear(_:)', 'viewDidLayoutSubviews()'):
    MANUAL[(table, swift)] = LIFECYCLE
for swift, what in (('searchController', 'drive the search with the props and the ref'),
                    ('searchBar', 'placeholder and centersPlaceholder style it'),
                    ('setUpSearchBar()', 'a subclass hook that styles the native bar; the props style it')):
    MANUAL[(table, swift)] = f'N/A: the native {"bar" if "Bar" in swift else "controller"} of the list; no native view handle crosses to TypeScript ({what})'
for swift in ('showEmptyView(text:detailText:)', 'showEmptyView(scenario:)'):
    to(table, swift, f'{listing_ref}.showEmptyView')
to(table, 'hideEmptyView()', f'{listing_ref}.hideEmptyView')
to(table, 'isEmptyViewShowing', f'{listing_ref}.isEmptyViewShowing')
ANDROID_ONLY |= {f'{listing_ref}.{name}' for name in ('showEmptyView', 'hideEmptyView', 'isEmptyViewShowing')}
policy = 'CYLSearchSuggestionCachePolicy'
to(policy, policy, 'CYLSearchView.suggestionCachePolicy', 'a string')
for case in ('none', 'database', 'userDefaults', 'sandboxFile'):
    value(policy, case, 'CYLSearchView.suggestionCachePolicy', case)

# The search page.
page, listing = 'CYLSearchView', 'CYLSearchListView'
to('CYLSearchViewDelegate', 'CYLSearchViewDelegate', page, 'its event props')
to(page, 'delegate', f'{page}.onTextChange {page}.onSubmit {page}.onSuggestionSelect {page}.onClose', 'event props')
for selector, ref, note in (('-searchViewWillShow:', f'{listing}.onWillPresent', 'the search page of the list'),
                            ('-searchViewDidShow:', f'{listing}.onDidPresent', 'the search page of the list'),
                            ('-searchViewWillClose:', f'{listing}.onWillDismiss', 'the search page of the list'),
                            ('-searchViewDidClose:', f'{page}.onClose', ''),
                            ('-searchView:textDidChange:', f'{page}.onTextChange', ''),
                            ('-searchView:didSubmitText:', f'{page}.onSubmit', 'the "handled" return value is not offered'),
                            ('-searchView:didSelectSuggestion:atIndex:', f'{page}.onSuggestionSelect', ''),
                            ('-searchView:didSelectResult:', f'{page}.onSelectResult', '')):
    to('CYLSearchViewDelegate', selector, ref, note)
to('CYLSearchViewDataSource', 'CYLSearchViewDataSource', f'{page}.results', 'a list of strings instead of a data source')
to('CYLSearchViewDataSource', '-searchView:resultsForQuery:', f'{page}.results {page}.onTextChange', 'update the list as the query changes')
to(page, 'resultsDataSource', f'{page}.results')
to(page, 'searchResults', f'{page}.results')
to(page, 'refreshHandler', f'{page}.refreshEnabled {page}.onRefresh')
to(page, 'beginRefreshing()', f'{page}.refreshing', 'set true')
to(page, 'endRefreshing()', f'{page}.refreshing', 'set false')
to(page, 'reloadResults()', f'{page}.results', 'a new list reloads the rows')
to(page, 'setQuery(_:submit:)', f'{page}.query', 'without submit')
to(page, 'suggestionsFoldControl', f'{page}.suggestionsFoldControlPosition {page}.suggestionsFoldControlContent')
to(page, 'clearSuggestionCache()', f'{listing}.clearHistory', 'the list only')
for swift in ('showSearch()', 'showSearch(animated:)', 'showSearch(in:animated:)', 'init(frame:)', 'install(in:)'):
    to(page, swift, page, 'open while it is rendered, as a full screen')
for name in ('noResultsText', 'scrimColor', 'supportsSwipeToDismissSearch'):
    to(page, name, f'{listing}.{name}', 'the search page of the list only')
to(page, 'setSnapsHeader(_:for:in:)', f'{listing}.snapsHeaderSearchBar')

# The controller and the table: CYLSearchListView.
search = 'CYLSearchController'
to(search, search, listing, 'the list with its search page')
to('CYLSearchTableViewController', 'CYLSearchTableViewController', listing)
to(search, 'searchResultsDelegate', f'{listing}.results {listing}.onSelectResult')
for owner, swift in (('CYLSearchControllerDelegate', 'CYLSearchControllerDelegate'),
                     ('CYLSearchControllerDelegate', '-searchController:updateResultsForSearchString:'),
                     ('CYLSearchTableViewController', 'searchController(_:updateResultsFor:)')):
    to(owner, swift, f'{listing}.onUpdateResults {listing}.results')
to(search, 'dimmingColor', f'{listing}.scrimColor')
to(search, 'historyStore', f'{listing}.clearHistory {listing}.onHistoryChange', 'clearing and the added query; no list of queries')
to(search, 'historyDidChangeNotification', f'{listing}.onHistoryChange')
to('CYLSearchResources', 'historyDidChangeNotification', f'{listing}.onHistoryChange')
for swift in ('init(contentsViewController:resultsViewController:)', 'init(contentsViewController:resultsTableViewStyle:)',
              'init(contentsViewController:)', 'install(in:)'):
    to(search, swift, listing)
for swift in ('showSearch(animated:)', 'closeSearch(animated:)'):
    to(search, swift, f'{listing}.setActive')
to(search, 'installSearchBar(asHeaderOf:)', f'{listing}.showsSearchBar', 'the header of its own list')
to('CYLSearchNavigationBar', 'CYLSearchNavigationBar', f'{bar}.embedsInNavigationBar')
to('CYLSearchNavigationBar', 'init(frame:)', f'{bar}.embedsInNavigationBar')
to('CYLSearchNavigationBar', 'backHandler', f'{bar}.onBackButtonTap')
to('CYLSearchNavigationBar', 'holding(_:)', f'{bar}.embedsInNavigationBar')
to('CYLSearchNavigationBar', 'holding(_:showsBackButton:)', f'{bar}.embedsInNavigationBar {bar}.showsBackButton')
to('CYLSearchTagListStyle', 'applyGrid(columns:to:)', 'CYLTagListView.columns')
to('CYLSearchTagListStyle', 'applyBackgroundStyle(named:to:)', 'CYLTagListView.backgroundStyle')

# The aliases and additions the iOS core took from Android, Flutter and QMUI.
to(bar, 'textFieldMargins', f'{bar}.fieldMargins {bar}.searchingFieldMargins', 'the same value for both states')
to(bar, 'trailingAccessoryViewMargins', f'{bar}.trailingAccessoryViewsMargins')
to(bar, 'leadingAccessoryViewMargins', f'{bar}.leadingViewMargins')
to(bar, 'trailingAccessoryView', f'{bar}.trailingAccessoryViews', 'a list of one')
to(bar, 'showsTrailingAccessoryView', f'{bar}.showsTrailingAccessoryViews')
to(bar, 'setShowsTrailingAccessoryView(_:animated:)', f'{bar}.showsTrailingAccessoryViews {bar}.animatesChanges')
to(bar, 'leadingAccessoryView', f'{bar}.leadingView')
to(bar, 'showsLeadingAccessoryView', f'{bar}.showsLeadingView')
to(bar, 'setShowsLeadingAccessoryView(_:animated:)', f'{bar}.showsLeadingView {bar}.animatesChanges')
to(bar, 'setSearchButtonLook(_:)', f'{bar}.searchButtonItem', 'the Android bridge passes it to the core as is')
to(bar, 'segmentedControl', f'{bar}.scopeButtonTitles {bar}.onScopeChange', 'the selection arrives as an event')
to(bar, 'submitFromKeyboard()', f'{bar}.shouldSubmitText', 'the Android bridge calls it once the answer allows the submit')
to(bar, 'saveFieldLook()', f'{bar}.preset', 'the Android bridge puts the look back when `preset` is left out')
MANUAL[(bar, 'usedAsTableHeaderView')] = ('N/A: set by the native list that installs the bar as its header '
                                          '(CYLSearchListView.showsSearchBar); a bar component is never a table header')
MANUAL[(bar, 'backgroundView')] = ('N/A: a native view; no native view handle crosses to TypeScript '
                                   '(appearanceStyle.barBackgroundColor colors it)')
MANUAL[(bar, 'keyboardOverlapHandler')] = ('N/A: reports after pinToKeyboard(in:), which is N/A; the framework tracks the '
                                          'keyboard (Keyboard events, KeyboardAvoidingView)')
to(table, 'opensSearchViewOnTap', f'{listing}.opensSearchViewOnTap')
MANUAL[(table, 'footerHeight')] = ('N/A: a length of the native table\'s scroll layout, which the list keeps by itself; '
                                   'nothing in TypeScript lays out around it')
MANUAL[(table, 'searchBarHiddenHeight')] = ('N/A: the scroll position of the native table, which TypeScript does not scroll '
                                            'or lay out around; the list settles the bar by itself')
MANUAL[(table, 'settleSearchBar()')] = ('N/A: the native list settles the bar by itself when a drag ends '
                                        '(snapsHeaderSearchBar); TypeScript does not scroll the native table')
to(page, 'listsContent', 'CYLSearchViewState.listsContent', 'from `getState()`')
to(page, 'useMirroredSuggestionCache(_:)', f'{page}.suggestionCache', 'the Android bridge makes your store the page\'s store with it')
to(resources, 'imagePNGData(named:)', f'{resources}.image', 'a data URI of the PNG')
to(style, 'tagContentHorizontalInset', tag_list, 'its native tag list takes the default inset')
to(style, 'backgroundStyle(named:)', f'{tag_list}.backgroundStyle', 'a string')
mirrored = 'CYLSearchMirroredSuggestionCache'
to(mirrored, mirrored, f'{store} {page}.suggestionCache', 'the Android bridge keeps the native copy of your store with it')
to(mirrored, 'init(onChange:String?:)', f'{page}.suggestionCache', 'a change calls your store')
to(mirrored, 'cachedQueries()', f'{store}.cachedQueries')
to(mirrored, 'addQuery(_:)', f'{store}.addQuery {page}.addQuery')
to(mirrored, 'removeQuery(_:)', f'{store}.removeQuery {page}.removeQuery')
to(mirrored, 'removeAllQueries()', f'{store}.removeAllQueries {page}.clearHistory')
to(mirrored, 'replace(_:)', f'{page}.suggestionCache', 'the package sends the list of your store after each change')
settings_class = 'CYLSearchViewSettings'
to(settings_class, settings_class, page, 'the settings props, which the Android bridge applies with it')
to(settings_class, 'init(view:loadImage:@escaping:)', page, 'the Android bridge makes one per page')
to(settings_class, 'apply(_:)', ' '.join(f'{page}.{name}' for name in (
    'dividerColor', 'backgroundColor', 'resultsHeaderTextColor', 'suggestionTextColor', 'clearsQueryOnClose')),
   'the settings props, applied after each update')
to(settings_class, 'state()', f'{page}.getState')
ANDROID_ONLY |= {f'{bar}.{name}' for name in ('onScopeChange',)} | {
    f'{page}.{name}' for name in ('clearsQueryOnClose', 'hidesNavigationBarDuringPresentation')} | {
    f'{listing}.opensSearchViewOnTap'}

# The search icon that follows a page load, the engines, the HUD and the address of the field (Android bridge and TypeScript only).
engines, load_state = 'CYLSearchIconEngines', 'CYLSearchPageLoadState'
to(bar, 'searchIconLoadProgress', f'{bar}.searchIconLoadProgress', 'a prop; `useCYLSearchLoadState` follows a `CYLSearchPageLoadState` instead')
to(bar, 'preferredSearchIconEngine', f'{bar}.preferredSearchIconEngine')
to(bar, 'searchIconAnimatesFramesWithoutEngine', f'{bar}.searchIconAnimatesFramesWithoutEngine')
to(bar, 'availableSearchIconEngines', f'{engines}.available', 'asynchronous')
to(bar, 'resolvedSearchIconEngine', f'{engines}.resolve', 'pass the bar prop `preferredSearchIconEngine` and `available()`')
to(bar, 'defaultSearchIcon', f'{bar}.showsSearchIcon', 'the core magnifier is the only icon a bar component can show')
to(bar, 'submittedAddress', 'CYLSearchURLCompletion.address', 'pass the text your `onTextChange` saw and your `searchEngineURLTemplate`')
to(bar, 'bindLoadState(_:)', 'useCYLSearchLoadState', 'spread its result on the bar')
to(bar, 'bindLoadState(_:hudContainer:)', 'useCYLSearchLoadState CYLSearchLoadProgressHUD', 'the container is the children of the HUD component')
to('CYLSearchLoadProgressHUD', 'hud', 'CYLSearchLoadProgressHUD', 'its props `topBarHeight` and `color`')
to('CYLSearchLoadProgressHUD', 'init(state:container:)', 'CYLSearchLoadProgressHUD', 'the container is its children')
MANUAL[('CYLSearchLoadProgressHUD', 'stop()')] = ('N/A: the component follows the state while it is mounted and stops when it unmounts; '
                                                 'a native HUD object has no component counterpart to stop')
# The iOS URL field rows of PR 97: the wrappers' stop-button event and URL field preset.
to('CYLSearchBarViewDelegate', '-searchBarViewStopButtonClicked:', f'{bar}.onStopButtonClicked', 'the host calls its web view\'s `stopLoading`')
to(bar, 'applyURLFieldInput()', f'{bar}.urlFieldInput', 'a parameter; the page has the same one')
# Compiled and unit tested, not run on a device: the error page and the page lifecycle.
err = 'CYLSearchLoadErrorPage'
to(bar, 'loadRetryHandler', f'{err}.onRetry', 'the error page is a component placed over the web view, not a bar member')
to(err, 'retryHandler', f'{err}.onRetry')
to(err, 'scenario', f'{err}.placeholderStyle', 'the native placeholder image; `message` and `retryTitle` are the texts')
to(err, 'isShowing', 'CYLSearchPageLoadState.showsFailure', 'the component follows the state you give it')
to(err, 'init(state:container:)', f'{err} {err}.state', 'the container is its children')
MANUAL[('CYLSearchView', 'launchTagView')] = 'N/A: no native view handle crosses the bridge'
MANUAL[(err, 'stop()')] = ('N/A: the component follows the state while it is mounted and stops when it unmounts; '
                           'a native error page object has no component counterpart to stop')
# Compiled and unit tested, not run on a device: the page load coordinator; the views it creates on iOS are components over the same state.
coord = 'CYLSearchPageLoadCoordinator'
to(coord, 'init(container:scrollView:searchBarView:)', coord, 'only the address field is a parameter; the container is the children of the components and the scroll view is the app\'s `RefreshControl`')
to(coord, 'container', 'CYLSearchLoadProgressHUD CYLSearchLoadErrorPage', 'the children of both components; no native view handle crosses')
to(coord, 'scrollView', f'{coord}.refreshHandler', 'no view handle crosses: give your `ScrollView` a `RefreshControl` with `state.isRefreshing` and `beginRefreshing()`')
to(coord, 'progressHUD', 'CYLSearchLoadProgressHUD', 'a component with the props `topBarHeight` and `color`')
to(coord, 'errorPage', 'CYLSearchLoadErrorPage', 'a component; pass `onRetry` the coordinator\'s `retry()`')
life = 'CYLSearchPageLifecycle'
to(life, 'onPageDealloc(_:teardown:)', f'{life}.onPageDealloc', '`FinalizationRegistry`, asynchronous (Hermes support is for the owner to check)')
to(life, 'cancelTeardown(_:identifier:)', f'{life}.cancelTeardown')
for case in ('idle', 'loading', 'finished', 'failed'):
    to('CYLSearchPageLoadPhase', f'CYLSearchPageLoadPhase.{case}', f'CYLSearchPageLoadPhase.{case.capitalize()}')
ANDROID_ONLY |= {f'{bar}.searchIconLoadProgress', f'{bar}.preferredSearchIconEngine', f'{bar}.searchIconAnimatesFramesWithoutEngine',
                 f'{engines}.available'}



def unknown_values():
    """The hand-written string values that neither the prop's declaration nor a native bridge knows."""
    missing = []
    for (owner, swift), (ref, text) in VALUES.items():
        component, prop = ref.split('.')
        if component in COMPONENTS:
            spec = wrapper.read(os.path.join(SRC, COMPONENTS[component] + 'NativeComponent.ts'))
            sources = [code_only(side) for side in bridges_of(component).values()]
        else:
            spec, sources = wrapper.read(os.path.join(SRC, 'CYLSearchProps.ts')), []
        declared = re.search(r'(/\*\*(?:(?!\*/).)*\*/)?\s*\n\s*' + prop + r'\??:([^;]*);', spec, re.S)
        words = (declared.group(1) or '') + declared.group(2) if declared else ''
        if not any(re.search(r'["\'`]' + text + r'["\'`]', source) for source in [words] + sources):
            missing.append(f'{owner} {swift}: "{text}" is not a value of `{ref}` in the sources')
    return missing


def main():
    index = typescript_index()
    if '--index' in sys.argv:
        print('\n'.join(f'{key} {kind}' for key, kind in index.items()))
        return 0
    missing = unknown_values()
    if missing:
        print('\n'.join(missing), file=sys.stderr)
        return 1
    natives = {component: {side: code_only(text) for side, text in bridges_of(component).items()} for component in COMPONENTS}
    parsers = {side: code_only(wrapper.read(path)) for side, path in ITEM_PARSERS.items()}

    def bridge_note(refs):
        notes = []
        for ref in refs:
            owner = ref.split('.')[0]
            if '.' not in ref:
                continue
            if owner == 'CYLSearchBarItem' and index[ref] == 'field' and not ref.endswith('.onPress'):
                # An item crosses as JSON that each core parses itself (iOS item(dictionary:), Android fromMap).
                notes += wrapper.one_sided([ref], parsers, lambda r, side, text: f'"{r.split(".")[-1]}"' in text)
            elif owner in natives:
                notes += wrapper.one_sided([ref], natives[owner], reads)
        return notes

    return wrapper.build('react-native', DOC, index, OWNERS, MANUAL, bridge_note, ANDROID_ONLY)


if __name__ == '__main__':
    sys.exit(main())
