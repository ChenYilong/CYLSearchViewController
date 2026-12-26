#!/usr/bin/env python3
"""The reverse tables of the Flutter and React Native tables: docs/<package>-reverse-api-alignment.md.

One row per public name of the package's Dart or TypeScript API (the index of the forward script) with its doc comment
and the iOS core declarations whose forward row names it. A name no forward row names is TODO unless REVERSE below gives
it an iOS counterpart or an N/A reason.

Usage: python3 scripts/wrapper-reverse-alignment.py [--check] [--todo]
"""
import importlib.util, os, re, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.dont_write_bytecode = True
import wrapper_api_alignment as wrapper


def load(name):
    spec = importlib.util.spec_from_file_location(name.replace('-', '_'), os.path.join(HERE, name + '.py'))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


# Hand entries: (platform, package name) -> 'N/A: reason', 'TODO: what iOS lacks' or ([references], note). A reference is
# an iOS core declaration, spelled as the first column of the forward table, or 'CVCM:Type.member' / 'PH:Type.member'
# in a sub-repository, checked in its checkout at the pinned commit.
REVERSE = {}
SUB_REPOSITORIES = {
    # prefix: (title, folder of the checkout, folder of its iOS sources, pin key in android/merged/gradle.properties)
    'CVCM': ('CollectionViewClassifyMenu', 'CollectionViewClassifyMenu', 'CollectionViewClassifyMenu', 'cyl.classifymenu.commit'),
    'PH': ('CYLTableViewPlaceHolder', 'CYLTableViewPlaceHolder', 'CYLTableViewPlaceHolder/CYLTableViewPlaceHolder',
           'cyl.placeholder.commit'),
}


def deps_dir():
    return os.environ.get('CYL_DEPS_DIR') or os.path.join(wrapper.ROOT, 'android', 'merged', '.cyl-deps')


def git(folder, *args, data=None):
    return subprocess.run(['git', '-C', folder, *args], input=data, capture_output=True, check=True).stdout


def sub_sources(prefix, cache={}):
    """The iOS sources of a sub-repository at its pin, as {path: text}; None without a checkout."""
    title, name, sources, pin = SUB_REPOSITORIES[prefix]
    folder = os.path.join(deps_dir(), name)
    if folder not in cache:
        if not os.path.isdir(os.path.join(folder, '.git')):
            return None
        commit = re.search(r'^' + re.escape(pin) + r'=(\w+)', wrapper.read(
            os.path.join(wrapper.ROOT, 'android', 'merged', 'gradle.properties')), re.M).group(1)
        paths = [path for path in git(folder, 'ls-tree', '-r', '--name-only', commit, '--', sources).decode().split('\n')
                 if path.endswith(('.swift', '.h'))]
        output = git(folder, 'cat-file', '--batch', data=''.join(f'{commit}:{path}\n' for path in paths).encode())
        files, position = {}, 0
        for path in paths:
            end = output.index(b'\n', position)
            size = int(output[position:end].split()[-1])
            files[path] = output[end + 1:end + 1 + size].decode('utf-8', 'replace')
            position = end + 2 + size
        cache[folder] = files
    return cache[folder]


def declared_in_sub(files, ref):
    """Whether `Type` or `Type.member` is declared: the member in a file that declares or extends the type."""
    owner, _, member = ref.partition('.')
    declares = re.compile(r'\b(?:class|struct|enum|protocol|extension)\s+' + owner + r'\b|@interface\s+' + owner
                          + r'\b|@protocol\s+' + owner + r'\b|NS_(?:ENUM|OPTIONS)\(\w+,\s*' + owner + r'\)')
    texts = [text for text in files.values() if declares.search(text)]
    if not member:
        return bool(texts)
    name, _, selector = member.partition('(')
    if selector:
        labels = [label for label in selector.rstrip(')').split(':') if label and label != '_']
        pattern = r'\bfunc\s+' + name + r'\s*\(' + ''.join(r'[^{]*?\b' + label + r'\b' for label in labels)
    else:
        pattern = (r'\b(?:var|let|func|case)\s+' + name + r'\b|@property[^;\n]*\b' + name + r'\b|\b' + owner
                   + name[:1].upper() + name[1:] + r'\b')
    return any(re.search(pattern, text) for text in texts)


def reference_cell(ref, labels, errors, where):
    prefix, colon, rest = ref.partition(':')
    if colon and prefix in SUB_REPOSITORIES:
        files = sub_sources(prefix)
        if files is not None and not declared_in_sub(files, rest):
            errors.append(f'{where}: {SUB_REPOSITORIES[prefix][0]} does not declare `{rest}`')
        return f'`{rest}` ({SUB_REPOSITORIES[prefix][0]})'
    if ref not in labels:
        errors.append(f'{where}: `{ref}` is not a declaration of the iOS core')
    return f'`{ref}`'


def both(platform_names, entry):
    for platform in ('flutter', 'react-native'):
        for name in platform_names.split():
            REVERSE[(platform, name)] = entry


def give(platform, name, refs, note=''):
    REVERSE[(platform, name)] = (refs.split(' | '), note)


# The score of each table when its hand entries were written (2026-11-30).
HISTORY = {'flutter': 99, 'react-native': 99}


def mark(platform, names, text):
    for name in names.split():
        REVERSE[(platform, name)] = text


FL, RN = 'flutter', 'react-native'
tags = 'CVCM:CYLTagListView'
source = 'CVCM:CYLMenuDataSource'
events = 'CVCM:CYLMenuDelegate'

# The BottomSearchBar style: the flag its factory sets and the value standing for the page's color.
for platform in (FL, RN):
    give(platform, 'CYLSearchBarView.bottomSearchBarStyle', 'CYLSearchBarView.bottomSearchBar(placeholder:)')
give(FL, 'CYLSearchBarView.pageFadeColor', 'CYLSearchBarView.bottomFadeColor')

# ClassifyMenu's tag list: members both packages have under one name.
for platform in (FL, RN):
    give(platform, 'CYLTagListView.tags', f'{tags}.setTags(withTitles:colors:)')
    give(platform, 'CYLTagListView.sectionTitle', f'{source}.menuTitle')
    give(platform, 'CYLTagListView.editing', f'{tags}.setEditing(_:animated:) | {tags}.isEditing')
    give(platform, 'CYLTagListView.foldControlContent', 'CVCM:CYLMenuFoldControl.content')
    give(platform, 'CYLTagListView.foldControlPosition', 'CVCM:CYLMenuFoldControl.position')
    give(platform, 'CYLTagListView.foldedRowCount', f'{tags}.defaultVisibleRows')
    give(platform, 'CYLTagListView.selectionMode', f'{tags}.selectionMode')
    give(platform, 'CYLTagListView.selectedIds', f'{tags}.selectedIndexPaths | {source}.menuIdentifierForItem',
         'the identifiers of the items at those index paths')
    give(platform, 'CYLTagListView.tagIds', f'{source}.menuIdentifierForItem')
    give(platform, 'CYLTagListView.tagSubtitles', f'{source}.menuSubtitleForItem')
    give(platform, 'CYLTagListView.tagImages', f'{source}.menuImageForItem | CVCM:CYLMenuStyle.imagePlacement | '
         f'{source}.menuKeepsImageSizeForItem', "trailing, at the image's own size")
    give(platform, 'CYLTagListView.tagImageLabels', f'{source}.menuImageForItem',
         "the image's `accessibilityLabel`, which the tag reads")
    give(platform, 'CYLTagListView.showsClearButton', f'{source}.menuShowsClearButton')
    give(platform, 'CYLTagListView.supportsRenaming', f'{source}.menuRenameItem | {tags}.renamesOnTitleTapWhileEditing',
         'renaming is offered when the data source implements it')
    give(platform, 'CYLTagListView.titleMaxLines', 'CVCM:CYLMenuStyle.titleMaxLines')
for name, case in (('bottom', 'footer'), ('inline', 'tail'), ('none', 'none'), ('topLeading', 'headerLeading'),
                   ('topTrailing', 'headerTrailing')):
    give(FL, f'CYLTagFoldControlPosition.{name}', f'CVCM:CYLMenuFoldControlPosition.{case}')
give(FL, 'CYLTagFoldControlPosition', 'CVCM:CYLMenuFoldControlPosition')
handler = 'CYLSearchView.setRefreshHandler(_:)'
for platform in (FL, RN):
    give(platform, 'CYLSearchView.refreshTriggerMode', handler, "the `triggerMode` argument, for the page's own refresh")
for name in ('CYLRefreshTriggerMode', 'CYLRefreshTriggerMode.anywhere', 'CYLRefreshTriggerMode.onEdge'):
    give(FL, name, handler, 'CYLTableViewPlaceHolder type of its `triggerMode` argument')

give(FL, 'CYLTagFoldControlContent', 'CVCM:CYLMenuFoldControlContent')
for case in ('icon', 'iconAndTitle', 'title'):
    give(FL, f'CYLTagFoldControlContent.{case}', f'CVCM:CYLMenuFoldControlContent.{case}')
give(FL, 'CYLTagSelectionMode', 'CVCM:CYLMenuSelectionMode')
for case in ('multiple', 'none'):
    give(FL, f'CYLTagSelectionMode.{case}', f'CVCM:CYLMenuSelectionMode.{case}')
for platform, constant in ((FL, 'cylTagTitle'), (RN, 'CYL_TAG_TITLE_')):
    single, unlimited = ('SingleLine', 'Unlimited') if platform == FL else ('SINGLE_LINE', 'UNLIMITED')
    give(platform, constant + single, 'CVCM:CYLTagTitleMaxLines.single')
    give(platform, constant + unlimited, 'CVCM:CYLTagTitleMaxLines.unlimited', 'the packages write 0, iOS `Int.max`')
give(FL, 'CYLTagListView.new', tags)
for platform, names in ((FL, ('onTagSelected', 'onTagDeleted', 'onTagMoved', 'onClearButtonTapped', 'onRenameRequested',
                              'onRefreshButtonTapped')),
                        (RN, ('onTagSelect', 'onTagDelete', 'onTagMove', 'onClearButtonTap', 'onRenameRequest',
                              'onRefreshButtonTap'))):
    for name, ref in zip(names, (f'{tags}.tagClickHandler', f'{tags}.tagDeleteHandler', f'{tags}.tagMoveHandler',
                                 f'{tags}.clearButtonHandler', f'{tags}.renameRequestHandler',
                                 f'{events}.menu(_:didTapMoreButtonInSection:)')):
        give(platform, f'CYLTagListView.{name}', ref)
give(FL, 'CYLTagListView.onTagToggled', f'{events}.menu(_:didSelectItemAt:) | {events}.menu(_:didDeselectItemAt:)')
give(FL, 'CYLTagListView.onDraggingChanged', f'{events}.menu(_:didChangeReordering:) | {events}.menu(_:didChangeSmearing:)')
give(RN, 'CYLTagListView.onReorderingChange', f'{events}.menu(_:didChangeReordering:)')
give(RN, 'CYLTagListView.onSmearingChange', f'{events}.menu(_:didChangeSmearing:)')
give(RN, 'CYLTagListView.allowsSmearSelection', f'{tags}.allowsSmearSelection')
give(RN, 'CYLTagListView.onHeightChange', f'{events}.menu(_:didChangeContentHeight:) | {tags}.contentHeight')

# CYLTableViewPlaceHolder.
both('CYLPlaceholderView', (['PH:CYLPlaceholderView'], ''))
give(FL, 'CYLPlaceholderView.new', 'PH:CYLPlaceholderView', '`init(style:text:)`')
for platform in (FL, RN):
    give(platform, 'CYLPlaceholderView.placeholderStyle', 'PH:CYLPlaceholderStyle', 'the first argument of `init(style:text:)`')
    give(platform, 'CYLPlaceholderView.text', 'PH:CYLPlaceholderView.textLabel', 'or `init(style:text:)`')
give(FL, 'CYLPlaceholderStyle', 'PH:CYLPlaceholderStyle')
for case in ('empty', 'noResults', 'personOff'):
    give(FL, f'CYLPlaceholderStyle.{case}', f'PH:CYLPlaceholderStyle.{case}')
give(FL, 'CYLPlaceholderScenario', 'PH:CYLPlaceholderScenario')
for case in ('noContent', 'noSearchResults'):
    give(FL, f'CYLPlaceholderScenario.{case}', f'PH:CYLPlaceholderScenario.{case}')

# Values that stand in for UIKit types: the iOS core takes the UIKit type.
for name, kind in (('', ''), ('.charWrapping', 'byCharWrapping'), ('.clipping', 'byClipping'),
                   ('.truncatingHead', 'byTruncatingHead'), ('.truncatingMiddle', 'byTruncatingMiddle'),
                   ('.truncatingTail', 'byTruncatingTail'), ('.wordWrapping', 'byWordWrapping')):
    give(FL, 'CYLLineBreakMode' + name, 'CYLSearchView.suggestionLineBreakMode',
         f'`NSLineBreakMode.{kind}`' if kind else '`NSLineBreakMode`')
for name, kind in (('', ''), ('.no', 'no'), ('.systemDefault', 'default'), ('.yes', 'yes')):
    give(FL, 'CYLTextAutocorrectionType' + name, 'CYLSearchBarView.autocorrectionType',
         f'`UITextAutocorrectionType.{kind}`' if kind else '`UITextAutocorrectionType`')
for name, kind in (('', ''), ('.disabled', 'disabled'), ('.normal', 'normal'), ('.selected', 'selected')):
    give(FL, 'CYLSearchBarItemState' + name, 'CYLSearchBarItem.setTitleTextAttributes(_:for:)',
         f'`UIControl.State.{kind}`' if kind else '`UIControl.State`')
for name, note in (('', 'a `[NSAttributedString.Key: Any]` dictionary'), ('.new', 'a dictionary literal'),
                   ('.color', '`.foregroundColor`'), ('.fontSize', 'the size of `.font`'),
                   ('.weight', 'the weight of `.font`')):
    give(FL, 'CYLSearchBarItemTextAttributes' + name,
         'CYLSearchBarItem.setTitleTextAttributes(_:for:) | CYLSearchBarItem.setBadgeTextAttributes(_:for:)', note)
for name, note in (('', 'an animated `UIImage`'), ('.new', '`UIImage.animatedImage(with:duration:)`'),
                   ('.images', '`UIImage.images`'), ('.duration', '`UIImage.duration`')):
    give(FL, 'CYLSearchBarAnimatedImage' + name, 'CYLSearchBarItem.animatedImage', note)
for name, note in (('', 'a `UIFont`'), ('.new', '`UIFont.systemFont(ofSize:weight:)`'), ('.size', '`pointSize`'),
                   ('.weight', "the font's weight")):
    give(FL, 'CYLSearchBarFont' + name, 'CYLSearchBarAppearance.font', note)
for name in ('', '.size', '.weight'):
    give(RN, 'CYLFont' + name, 'CYLSearchBarView.cancelButtonFont', 'a `UIFont`')
for name in ('', '.top', '.left', '.bottom', '.right'):
    give(RN, 'CYLEdgeInsets' + name,
         'CYLSearchBarView.textFieldMarginsProvider | CYLSearchBarView.cancelButtonMarginsProvider', 'a `UIEdgeInsets`')
for name in ('', '.kind', '.color', '.size', '.label'):
    give(RN, 'CYLSearchBarAccessory' + name, 'CYLSearchBarView.leadingView | CYLSearchBarView.trailingAccessoryViews',
         'iOS takes any `UIView`: its kind, tint, size and accessibility label are your view\'s')

SEARCH_BAR_VIEW = 'CYLSearchView.searchBarView'
# The iOS URL field rows of PR 97 (stop button, URL field preset, field traits): the wrappers' members of the same names.
both('CYLSearchView.urlFieldInput', ([SEARCH_BAR_VIEW, 'CYLSearchBarView.applyURLFieldInput()'], ''))
both('CYLSearchView.isURLField', ([SEARCH_BAR_VIEW, 'CYLSearchBarView.isURLField'], ''))
both('CYLSearchView.selectsAllOnFocus', ([SEARCH_BAR_VIEW, 'CYLSearchBarView.selectsAllOnFocus'], ''))
# The search bar and the page.
give(FL, 'CYLSearchBarWidgetController', 'CYLSearchBarView', 'iOS calls the view itself')
give(FL, 'CYLSearchBarWidgetController.searches', 'CYLSearchBarView.searches')
give(FL, 'CYLSearchViewWidgetController', 'CYLSearchView', 'iOS calls the view itself')
for platform in (FL, RN):
    give(platform, 'CYLSearchBarState', 'CYLSearchBarView', 'iOS reads the properties of the view')
    give(platform, 'CYLSearchView.placeholder', 'CYLSearchView.searchBarView | CYLSearchBarView.placeholder')
    give(platform, 'CYLSearchView.showsVoiceButton', 'CYLSearchView.searchBarView | CYLSearchBarView.showsVoiceButton')
give(FL, 'CYLSearchBarState.selectedSearchIndex', 'CYLSearchBarView.selectedSearchIndex')
give(FL, 'CYLSearchNavigationBar', 'CYLSearchNavigationBar')
mark(FL, 'CYLSearchLoadProgressHUD.child CYLSearchLoadProgressHUD.state',
     'N/A: the widget own children and state; iOS `init(state:container:)` takes the state and the container the same way')
mark(FL, 'CYLSearchLoadErrorPage.child', 'N/A: the wrapped view; iOS takes a `container` view and needs no parameter of that name')
mark(RN, 'CYLSearchLoadErrorPage.children', 'N/A: the wrapped view; iOS takes a `container` view and needs no parameter of that name')
for name in ('errorMessage', 'errorRetryTitle'):
    give(FL, f'CYLSearchPageLoadCoordinator.{name}', 'CYLSearchLoadErrorPage.scenario', 'the text of the failed load')
give(FL, 'CYLSearchPageLoadCoordinator.isEditing', 'CYLSearchBarView.textField', 'its first responder state, kept here from the two callbacks')
mark(FL, 'CYLSearchPageLoadCoordinator.editingBegan CYLSearchPageLoadCoordinator.editingEnded',
     'N/A: Flutter cannot read the native focus synchronously, so the host reports it')
for name in ('canGoBack', 'canGoForward'):
    give(FL, f'CYLSearchPageLoadCoordinator.{name}', f'CYLSearchBarView.{name}', 'the coordinator sets it on the field')
for name in ('message', 'retryTitle'):
    give(RN, f'CYLSearchLoadErrorPage.{name}', 'CYLSearchLoadErrorPage.scenario', 'the text of the scenario')
mark(FL, 'CYLSearchBarWidgetController.viewGeneration', 'N/A: tells the package\'s coordinator that the native view was replaced')
mark(FL, 'CYLSearchBarState.new', 'N/A: builds the snapshot a Dart caller reads; iOS has no snapshot, it reads the view')
mark(FL, 'CYLSearchBarWidgetController.state', 'N/A: asks the native view across the channel; iOS reads its properties')
mark(FL, 'CYLSearchBarView.controller CYLSearchView.controller',
     'N/A: connects a Dart caller to the native view; iOS code holds the view')
mark(RN, 'CYLSearchBarView.getState CYLSearchView.ref CYLSearchBarView.ref',
     'N/A: React\'s way to the native view (a ref and an asked-for snapshot); iOS code holds the view')
mark(RN, 'CYLSearchBarView.colorScheme CYLSearchView.colorScheme CYLSearchListView.colorScheme '
     'CYLTagListView.colorScheme CYLPlaceholderView.colorScheme',
     "N/A: carries React Native's color scheme to the native view; an iOS view follows its trait collection")
give(RN, 'CYLSearchViewState', 'CYLSearchView', 'iOS reads the properties of the view')
give(RN, 'CYLSearchViewState.history', 'CYLSearchView.suggestionCache | CYLSearchSuggestionCache.cachedQueries')
give(RN, 'CYLSearchView.showsResults', 'CYLSearchView.resultsDataSource', 'set it, or leave it nil')

# The list with a search bar: a Dart list in Flutter, the core's table view controller on iOS.
table = 'CYLSearchTableViewController'
give(FL, 'CYLSearchListView.new', table)
for name, note in (('itemBuilder', 'the table\'s `UITableViewDataSource` cells'),
                   ('itemCount', 'the table\'s `UITableViewDataSource` row count'),
                   ('controller', "the table's own scrolling (`tableView.contentOffset`)")):
    give(FL, f'CYLSearchListView.{name}', table, note)
give(FL, 'CYLSearchListViewState', table, 'the controller itself; Flutter reaches the state with a `GlobalKey`')
give(FL, 'CYLSearchListView.searchBarHeight', f'{table}.searchBar', "the table's header; its frame has the height")
give(RN, 'CYLSearchListView.rows', table, 'its `UITableViewDataSource`')
give(RN, 'CYLSearchListView.onSelectRow', table, 'its `UITableViewDelegate`')
give(RN, 'CYLSearchListView.onDidDismiss', 'CYLSearchViewDelegate.-searchViewDidClose:')
give(RN, 'CYLSearchListView.onSubmit', 'CYLSearchViewDelegate.-searchView:didSubmitText:')
give(RN, 'CYLSearchListView.placeholder', f'{table}.searchBar | CYLSearchBarView.placeholder')
give(RN, 'CYLSearchListView.centersPlaceholder', f'{table}.searchBar | CYLSearchBarView.centersPlaceholder')
for name in ('submitsOnSuggestionSelection', 'suggestionCacheName', 'suggestionCachePolicy'):
    give(RN, f'CYLSearchListView.{name}', f'CYLSearchView.{name}', "of the controller's search page")
mark(RN, 'CYLSearchListView.resultsQuery', 'N/A: drops results that arrive late across the bridge; the iOS data '
     'source is asked with the query')

# React Native helpers the module exports for itself and its tests.
mark(RN, 'cylAccessoriesJSON cylAccessoryJSON cylAppearanceJSON cylFontJSON cylSearchBarItemsJSON cylSearchButtonLookJSON '
     'cylSearchViewSettingsJSON cylInsetsArray', 'N/A: turns a value into what crosses to the native view; iOS code '
     'passes the typed value')
mark(RN, 'CYL_SEARCH_BAR_OPTION_KEYS CYL_SEARCH_VIEW_SETTING_KEYS cylSearchBarOptions cylSearchViewSplit '
     'cylBarForwards cylListForwards', 'N/A: sorts or renames the props the component sends to the native view')
mark(RN, 'cylSearchBarAppearance cylSearchBarSelectedItem cylSearchBarStateRequests cylResultsForQuery '
     'cylSearchViewShowsResults cylSearchViewSuggestionStyle cylSplitMatch cylTagSubtitles',
     'N/A: the logic of the TypeScript components, exported for their tests; the iOS core does this inside its views')


def forward(module):
    """Maps each package name to the iOS declarations whose forward row names it."""
    index = module.dart_index() if hasattr(module, 'dart_index') else module.typescript_index()
    named = {}
    for owner, swift, kind, _, _ in wrapper.android.parse_swift():
        entry = module.MANUAL.get((owner, swift))
        if entry is None:
            entry = wrapper.detect(index, module.OWNERS, owner, swift, kind)
        if entry is None or isinstance(entry, str):
            continue
        for ref in entry[0]:
            named.setdefault(ref, []).append(wrapper.label(owner, swift, kind))
    return index, named


def cell(text):
    text = re.sub(r'\s+', ' ', text).replace('|', '\\|').strip() or '—'
    return text if len(text) <= 240 else text[:237].rstrip() + '…'


def dart_comments(module):
    """The /// comment above each declaration, by the names of `dart_index`."""
    comments = {}
    for file in sorted(os.listdir(module.LIB)):
        if not file.endswith('.dart') or file.startswith('._'):
            continue
        owner, pending, depth = None, [], 0
        for raw in wrapper.read(os.path.join(module.LIB, file)).split('\n'):
            text = raw.strip()
            if text.startswith('///'):
                pending.append(text[3:].strip())
                continue
            if text.startswith('@') or not text:
                continue
            declared = re.match(r'^(?:abstract )?(?:final )?(?:class|enum) (\w+)', text) if depth == 0 else None
            if declared:
                owner = declared.group(1)
                comments.setdefault(owner, ' '.join(pending))
            elif depth <= 1 and pending:
                if depth == 1 and owner:
                    constructor = re.match(r'^(?:const |factory )?' + owner + r'(?:\.(\w+))?\(', text)
                    member = (re.search(r'\bFunction\(.*\)\?? (\w+);', text)
                              or re.match(r'^(?:static )?(?:final |const )?[\w<>?, .]+?[\w>?] (?:get )?(\w+)\s*(?:;|\(|=>|=|\{|<)', wrapper.without_function_types(text))
                              or re.match(r'^(\w+),?$', text))
                    key = (f'{owner}.{constructor.group(1) or "new"}' if constructor
                           else f'{owner}.{member.group(1)}' if member else None)
                else:
                    top = re.match(r'^const \w+ (\w+) =', text)
                    key = top.group(1) if top else None
                if key:
                    comments.setdefault(key, ' '.join(pending))
            pending = []
            code = wrapper.code_lines(raw)[0]
            depth = max(0, depth + code.count('{') - code.count('}'))
    return comments


def typescript_comment(module, name):
    """The /** */ comment above the declaration of `name`, searched in the declarations of its owner."""
    owner, _, member = name.partition('.')
    files = {file: wrapper.read(os.path.join(module.SRC, file))
             for file in ('index.tsx', 'CYLSearchProps.ts', 'CYLSearchResources.ts')}
    blocks = []
    if member:
        stem = module.COMPONENTS.get(owner)
        if stem:
            blocks.append((wrapper.read(os.path.join(module.SRC, stem + 'NativeComponent.ts')),
                           r'export interface NativeProps extends ViewProps \{'))
        extra = {'CYLSearchBarView': [r'export type CYLSearchBarHandle = \{', r'export type SearchBarProps = Omit<[^&]*> & \{'],
                 'CYLSearchView': [r'export type CYLSearchViewHandle = \{', r'CYLSearchViewSettings & \{',
                                   r'export type CYLSearchViewSettings = \{'],
                 'CYLSearchListView': [r'export type CYLSearchListHandle = \{']}.get(owner, [])
        extra += [r'export (?:type|interface|const) ' + owner + r'(?: =)? \{']
        for pattern in extra:
            blocks += [(text, pattern) for text in files.values() if re.search(pattern, text)]
        for text, pattern in blocks:
            found = re.search(pattern, text)
            if not found:
                continue
            body = module.block_after(text, pattern, name)
            hit = re.search(r'/\*\*((?:(?!\*/).)*?)\*/\s*(?:readonly )?' + re.escape(member) + r'\b', body, re.S)
            if hit:
                return re.sub(r'\n\s*\*', ' ', hit.group(1))
        return ''
    for text in files.values():
        hit = re.search(r'/\*\*((?:(?!\*/).)*?)\*/\s*export (?:default )?(?:type|interface|const|function) ' + re.escape(owner) + r'\b',
                        text, re.S)
        if hit:
            return re.sub(r'\n\s*\*', ' ', hit.group(1))
    return ''


PACKAGES = {
    'flutter': ('flutter-api-alignment', 'flutter_cylsearch', 'Flutter'),
    'react-native': ('react-native-api-alignment', 'react-native-cylsearch', 'React Native'),
}


def document(platform):
    script, package, title = PACKAGES[platform]
    module = load(script)
    index, named = forward(module)
    comments = dart_comments(module) if platform == 'flutter' else None
    rows, errors = [], []
    labels = {wrapper.label(owner, swift, kind).strip('`') for owner, swift, kind, _, _ in wrapper.android.parse_swift()}
    public = [name for name in sorted(index) if not name.endswith('._')]
    errors += [f'{platform} {name}: the hand entry matches no package name' for p, name in REVERSE
               if p == platform and name not in public]
    errors += [f'{platform} {name}: the hand entry is unused, a forward row names it' for p, name in REVERSE
               if p == platform and name in named]
    for name in public:
        entry = REVERSE.get((platform, name))
        if name in named:
            sources = named[name]
            third = ', '.join(sources[:4]) + (f' and {len(sources) - 4} more' if len(sources) > 4 else '')
        elif isinstance(entry, str):
            if not entry.startswith(('N/A: ', 'TODO: ')):
                errors.append(f'{platform} {name}: a text entry must start with "N/A: " or "TODO: "')
            third = entry
        elif entry:
            cells = [reference_cell(ref, labels, errors, f'{platform} {name}') for ref in entry[0]]
            third = ', '.join(cells) + (f' ({entry[1]})' if entry[1] else '')
        else:
            third = 'TODO'
        comment = comments.get(name, '') if comments is not None else typescript_comment(module, name)
        rows.append((f'`{name}`', cell(comment), third))
    open_rows = [row for row in rows if row[2].startswith('TODO')]
    not_applicable = sum(row[2].startswith('N/A: ') for row in rows)
    done = len(rows) - len(open_rows)
    score = done * 100 // len(rows)
    summary = (f'Rows: {len(rows)}; counterpart {done - not_applicable}, N/A {not_applicable}, TODO {len(open_rows)}; '
               f'score {score}/100 (counterpart or N/A / rows).')
    text = f'''# {title} reverse API alignment

Every public name of [`{package}`](../CrossPlatform/{package}) next to its iOS counterpart: the iOS core
(`Sources/CYLSearchBar`) declarations whose row of [{platform}-api-alignment.md]({platform}-api-alignment.md) names
it, or a hand entry of the script. A name in a sub-repository (CollectionViewClassifyMenu, CYLTableViewPlaceHolder) says
so; it was read from the iOS sources at the pinned commit. `N/A` marks what only a wrapper needs. `TODO` marks what
the iOS code lacks. A filled row says that the counterpart is declared; it does not say that the two behave alike.

Run `python3 scripts/wrapper-reverse-alignment.py` (`--check` fails when a table is out of date, `--todo` lists the
open rows). Sub-repository names are checked only where their checkouts exist (`android/merged/.cyl-deps` or
`CYL_DEPS_DIR`), which CI does not have. This file is generated; edit the script.

| Date | Change | Score |
| :--- | :--- | ---: |
| 2026-11-29 | First table: only the names the forward table's rows hold | 75 |
| 2026-11-30 | Hand entries for the rest, checked against the iOS sources | {HISTORY[platform]} |
| 2026-12-23 | The page load coordinator's names, checked against this table | 99 |
| 2026-12-24 | The wrapped view of the error page is N/A (owner's decision) | {score} |

{summary}

| {title} public API | Doc comment | iOS core |
| :--- | :--- | :--- |
''' + ''.join(f'| {a} | {b} | {c} |\n' for a, b, c in rows)
    return os.path.join(wrapper.ROOT, 'docs', f'{platform}-reverse-api-alignment.md'), text, summary, open_rows, errors


def main():
    code = 0
    if any(sub_sources(prefix) is None for prefix in SUB_REPOSITORIES):
        print('Sub-repository references not checked: no checkout in', os.path.relpath(deps_dir(), wrapper.ROOT))
    for platform in PACKAGES:
        path, text, summary, open_rows, errors = document(platform)
        if errors:
            print('\n'.join(errors), file=sys.stderr)
            return 1
        print(platform, summary)
        if '--todo' in sys.argv:
            print('\n'.join(row[0].strip('`') for row in open_rows))
        if '--check' in sys.argv:
            if not os.path.exists(path) or wrapper.read(path) != text:
                print(f'{os.path.relpath(path, wrapper.ROOT)} is out of date: run the script without --check', file=sys.stderr)
                code = 1
        else:
            with open(path, 'w', encoding='utf-8', newline='\n') as handle:
                handle.write(text)
    return code


if __name__ == '__main__':
    sys.exit(main())
