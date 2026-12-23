#!/usr/bin/env python3
"""Builds the iOS-to-Android API table (docs/android-api-alignment.md, between the generated markers).

Each public declaration of Sources/CYLSearchBar/*.swift (types, enum cases, properties, methods,
initializers and protocol requirements) is one row: the iOS API, the upstream counterparts its doc comment names
(the projects merged in android/merged), the Kotlin counterpart in the cylsearch module, and the status. A row is
DONE only when the Kotlin declaration is found in the module's sources; rows that are UIKit protocol conformances are
N/A. Prints the score: (DONE + N/A) / rows x 100.

Usage: python3 android/merged/scripts/api-alignment.py [--check] [--only=CYLSearchView,CYLSearchBarView]
"""
import os, re, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
SWIFT = os.path.join(ROOT, 'Sources', 'CYLSearchBar')
# The optional BottomSearchBar component's public API.
BOTTOM_BAR = os.path.join(ROOT, 'Sources', 'CYLBottomSearchBar')
KOTLIN = os.path.join(ROOT, 'android', 'merged', 'cylsearch', 'src', 'main', 'kotlin', 'com', 'cyl', 'search')
DOC = os.path.join(ROOT, 'docs', 'android-api-alignment.md')
BEGIN, END = '<!-- api-alignment:begin -->', '<!-- api-alignment:end -->'

# Swift names whose Kotlin counterpart has another name (Kotlin property and method conventions, Android types).
RENAMES = {
    'searchOpen': 'isSearchOpen', 'presented': 'isPresented', 'inSearchMode': 'isInSearchMode',
    'install(in:)': 'installInView', 'attach(to:)': 'attachToMenuItem', 'show(in:)': 'showInViewController',
    'hide(_:)': 'hide', 'imageName(for:)': 'imageNameForStyle', 'image(named:)': 'imageNamed',
    'localizedString(forKey:)': 'localizedString', 'localizedString(forKey:language:)': 'localizedString',
    'selectItem(at:)': 'selectItemAtIndex', 'removeItem(at:)': 'removeItemAtIndex',
    'addSearchText(_:)': 'addSearchText', 'setText(_:submit:)': 'setText', 'setQuery(_:submit:)': 'setQuery',
    'setIconified(_:animated:)': 'setIconified', 'showSearch(animated:)': 'showSearch',
    'closeSearch(animated:)': 'closeSearch', 'updateSearchResults(for:)': 'updateSearchResults',
    'resourceBundle': 'resourceBundle',
    'cache(policy:name:)': 'cacheWithPolicy',
    'item(dictionary:)': 'fromMap',
    'default': 'defaultAppearance',
    # CYLSearchBarAppearance: the Android names say "field" for the iOS "textField", "Icon" for "IconImage".
    'searchIconImage': 'searchIcon', 'clearIconImage': 'clearIcon', 'textFieldBackgroundColor': 'fieldBackgroundColor',
    'textFieldBorderColor': 'fieldBorderColor', 'textFieldCornerRadius': 'fieldCornerRadius',
    # CYLSearchTagListHeader / CYLSearchTagListStyle / CYLSearchNavigationBar / CYLSearchResources.
    'refreshAccessibilityLabel': 'refreshLabel', 'standardHeight': 'STANDARD_HEIGHT',
    'embedInNavigationBar(of:)': 'embedInToolbar', 'historyDidChangeNotification': 'observeHistoryDidChange',
    'isEmbeddedInNavigationBar': 'embedsInToolbar',
    'backgroundStyle(named:)': 'backgroundStyleNamed',
    # CYLSearchURLCompletion: the default template is a Kotlin constant; the method is `addressFor`.
    'defaultSearchEngineURLTemplate': 'DEFAULT_SEARCH_ENGINE_URL_TEMPLATE',
    'address(forText:searchEngineURLTemplate:)': 'addressFor',
}
# iOS types whose Android counterpart is another class (docs/search-core-merge.md): iOS type -> (Kotlin class, its file).
# Their members are looked for in that file only, so a name found elsewhere does not count.
ALIASES = {
    'CYLSearchBar': ('CYLSearchBarView', 'CYLSearchBarView'),
    'CYLSearchController': ('CYLSearchView', 'CYLSearchView'),
    'CYLSearchControllerDelegate': ('CYLSearchViewDelegate', 'CYLSearchView'),
    'CYLSearchTableViewController': ('CYLSearchListView', 'CYLSearchListView'),
}
# Members of those types that have another name or live on another class: (iOS type, Swift member) -> (Kotlin class,
# Kotlin member, its file).
MEMBERS = {
    ('CYLSearchController', 'searchResultsDelegate'): ('CYLSearchView', 'delegate', 'CYLSearchView'),
    ('CYLSearchController', 'searchResultsController'): ('CYLSearchView', 'resultsTableView', 'CYLSearchView'),
    ('CYLSearchController', 'tableView'): ('CYLSearchView', 'resultsTableView', 'CYLSearchView'),
    ('CYLSearchController', 'searchBar'): ('CYLSearchView', 'searchBarView', 'CYLSearchView'),
    ('CYLSearchController', 'historyStore'): ('CYLSearchView', 'suggestionCache', 'CYLSearchView'),
    ('CYLSearchController', 'historyDidChangeNotification'): ('CYLSearchView', 'addHistoryDidChangeListener', 'CYLSearchView'),
    ('CYLSearchController', 'updateSearchResults(for:)'): ('CYLSearchViewDelegate', 'searchViewUpdateResults', 'CYLSearchView'),
    ('CYLSearchController', 'willPresentSearchController(_:)'): ('CYLSearchViewDelegate', 'searchViewWillShow', 'CYLSearchView'),
    ('CYLSearchController', 'didPresentSearchController(_:)'): ('CYLSearchViewDelegate', 'searchViewDidShow', 'CYLSearchView'),
    ('CYLSearchController', 'willDismissSearchController(_:)'): ('CYLSearchViewDelegate', 'searchViewWillClose', 'CYLSearchView'),
    ('CYLSearchController', 'didDismissSearchController(_:)'): ('CYLSearchViewDelegate', 'searchViewDidClose', 'CYLSearchView'),
    ('CYLSearchControllerDelegate', '-searchController:updateResultsForSearchString:'): ('CYLSearchViewDelegate', 'searchViewUpdateResults', 'CYLSearchView'),
    ('CYLSearchControllerDelegate', '-searchController:didLoadSearchResultsTableView:'): ('CYLSearchViewDelegate', 'searchViewDidLoadResultsTableView', 'CYLSearchView'),
    ('CYLSearchControllerDelegate', '-searchController:willShowEmptyView:'): ('CYLSearchViewDelegate', 'searchViewWillShowEmptyView', 'CYLSearchView'),
    ('CYLSearchTableViewController', 'searchController'): ('CYLSearchListView', 'searchView', 'CYLSearchListView'),
    ('CYLSearchTableViewController', 'searchBar'): ('CYLSearchListView', 'searchBarView', 'CYLSearchListView'),
    ('CYLSearchTableViewController', 'searchController(_:updateResultsFor:)'): ('CYLSearchListView', 'updateResultsForSearchString', 'CYLSearchListView'),
    # A Kotlin constant is upper case: the companion's `AUTOMATIC_CORNER_RADIUS` (-1, the same rule as iOS).
    ('CYLSearchBarItem', 'automaticCornerRadius'): ('CYLSearchBarItem', 'AUTOMATIC_CORNER_RADIUS', 'CYLSearchBarView'),
    # The Flutter and React Native names that iOS took over (2026-12-12): Android keeps its own names for the same values.
    ('CYLSearchBarView', 'leadingViewMargins'): ('CYLSearchBarView', 'leadingAccessoryViewMargins', 'CYLSearchBarView'),
    ('CYLSearchBarView', 'trailingAccessoryViewsMargins'): ('CYLSearchBarView', 'trailingAccessoryViewMargins', 'CYLSearchBarView'),
    ('CYLSearchTagListStyle', 'tagContentHorizontalInset'): ('CYLSearchTagListStyle', 'TAG_CONTENT_HORIZONTAL_INSET', 'CYLSearchTagListStyle'),
}
# Rows with no Android counterpart for a platform reason: (iOS type, Swift member) -> the reason.
NOT_APPLICABLE = {
    ('CYLSearchController', 'searchController'): 'none: `CYLSearchView` is the search UI itself, there is no system search controller inside it',
    ('CYLSearchController', 'forwardsAppearanceFromContentsViewController'): 'none: Android has no appearance transition methods (`viewWillDisappear`); the results are views of the same window and share the host\'s lifecycle',
    ('CYLSearchController', 'swipeGestureRecognizer'): 'none: Android has no gesture recognizers; the swipe is the system back gesture (`OnBackPressedCallback`), enabled by `supportsSwipeToDismissSearch`',
    ('CYLSearchController', 'gestureRecognizer(_:shouldBeRequiredToFailBy:)'): 'none: Android has no gesture recognizers to order; the system back gesture goes to `OnBackPressedCallback`',
    ('CYLSearchController', 'gestureRecognizerShouldBegin(_:)'): 'none: Android has no gesture recognizers; the back gesture starts in `OnBackPressedCallback.handleOnBackStarted`',
    ('CYLSearchController', 'init(contentsViewController:resultsTableViewStyle:)'): 'none: `UITableView.Style` (plain, grouped, inset grouped) does not exist on Android, the results are one `RecyclerView` (`resultsTableView`)',
    ('CYLSearchPageLoadCoordinator', 'errorPage'): 'internal: the error page is `failureView` (the `PageLoadFailed` placeholder, null while nothing failed); Android has no separate error page object',
    ('CYLSearchNavigationBar', 'navigationBar(_:shouldPop:)'): 'internal listener (UIKit protocol conformance): the toolbar\'s navigation click calls `backHandler`',
    ('CYLSearchNavigationBar', 'position(for:)'): 'internal listener (UIKit protocol conformance): a `Toolbar` sits in the layout, it has no bar position',
}
# Kotlin constructors that stand for Swift initializers: a regex on the class's file.
INITIALIZERS = {
    ('CYLSearchBarAppearance', 'init()'): (r'class CYLSearchBarAppearance \{', 'constructor()'),
    ('CYLSearchPlaceholderView', 'init(kind:)'): (r'constructor\(context: Context, kind: CYLSearchPlaceholderKind\)', 'constructor(context, kind)'),
    ('CYLSearchPlaceholderView', 'init(style:message:)'): (r'constructor\(context: Context, style: CYLSearchPlaceholderStyle, message:', 'constructor(context, style, message)'),
    ('CYLSearchPlaceholderView', 'init(style:text:)'): (r'constructor\(context: Context, style: CYLSearchPlaceholderStyle, text:', 'constructor(context, style, text)'),
    ('CYLSearchPlaceholderView', 'init(image:message:)'): (r'constructor\(context: Context, image: Drawable\?, message:', 'constructor(context, image, message)'),
    ('CYLSearchPlaceholderView', 'init(image:text:)'): (r'class CYLSearchPlaceholderView\(context: Context, image: Drawable\?, text: String\)', 'constructor(context, image, text)'),
    ('CYLSearchController', 'init(searchDataSource:)'): (r'constructor\(searchDataSource: CYLSearchResultsDataSource\)', 'constructor(searchDataSource)'),
    ('CYLSearchSuggestionStore', 'init(policy:name:)'): (r'class CYLSearchSuggestionStore\(context: Context, val policy: CYLSearchSuggestionCachePolicy, name: String\)', 'constructor(context, policy, name)'),
    ('CYLSearchBarItem', 'init(style:title:image:)'): (r'class CYLSearchBarItem @JvmOverloads constructor\(\s*(/\*\*[\s\S]*?\*/\s*)?val style: CYLSearchBarItemStyle,\s*title: String\?', 'constructor(style, title, image)'),
    ('CYLSearchBarItem', 'init(title:image:)'): (r'constructor\(title: String\?, image: Drawable\?\) :', 'constructor(title, image)'),
    ('CYLSearchBarItem', 'init(title:image:selectedImage:)'): (r'constructor\(title: String\?, image: Drawable\?, selectedImage: Drawable\?\)', 'constructor(title, image, selectedImage)'),
    ('CYLSearchBarItemView', 'init(item:)'): (r'class CYLSearchBarItemView\(context: Context, item: CYLSearchBarItem\)', 'constructor(context, item)'),
    ('CYLSearchResultsViewController', 'init(searchDataSource:)'): (r'constructor\(searchDataSource: CYLSearchResultsDataSource\)', 'constructor(searchDataSource)'),
    # The search controller is `CYLSearchView` (docs/search-core-merge.md): its host is given to `showSearch(view)` and the
    # results view of the iOS initializer is `contentView`.
    ('CYLSearchController', 'init(contentsViewController:resultsViewController:)'): (r'class CYLSearchView @JvmOverloads constructor\(\s*context: Context', 'CYLSearchView `constructor(context)`, `contentView`, host in `showSearch(view)`'),
    ('CYLSearchMirroredSuggestionCache', 'init(onChange:String?:)'): (r'class CYLSearchMirroredSuggestionCache\(private val onChange: \(call: String, query: String\?\) -> Unit\)', 'constructor(onChange)'),
    ('CYLSearchViewSettings', 'init(view:loadImage:@escaping:)'): (r'class CYLSearchViewSettings\(\s*private val view: CYLSearchView,\s*private val loadImage:', 'constructor(view, loadImage)'),
    ('CYLSearchPageLoadCoordinator', 'init(container:scrollView:searchBarView:)'): (r'class CYLSearchPageLoadCoordinator @JvmOverloads constructor\(', 'constructor(container, scrollView, searchBarView)'),
    ('CYLSearchLoadProgressHUD', 'init(state:container:)'): (r'class CYLSearchLoadProgressHUD\(state: CYLSearchPageLoadState, container: ViewGroup\)', 'constructor(state, container)'),
    ('CYLSearchLoadErrorPage', 'init(state:container:)'): (r'class CYLSearchLoadErrorPage\(state: CYLSearchPageLoadState, container: ViewGroup\)', 'constructor(state, container)'),
    ('CYLSearchController', 'init(contentsViewController:)'): (r'class CYLSearchView @JvmOverloads constructor\(\s*context: Context', 'CYLSearchView `constructor(context)`, host in `showSearch(view)`'),
}
# init(coder:): a view's Kotlin counterpart is the XML constructor; a fragment's is the no-argument constructor the
# system uses to recreate it.
CODER = {
    'CYLMultiSearchView': (r'class CYLMultiSearchView @JvmOverloads constructor\(\s*context: Context,\s*attrs: AttributeSet\?', 'constructor(context, attrs) (XML)'),
    'CYLSearchBarView': (r'class CYLSearchBarView @JvmOverloads constructor\(\s*context: Context,\s*attrs: AttributeSet\?', 'constructor(context, attrs) (XML)'),
    'CYLSearchView': (r'class CYLSearchView @JvmOverloads constructor\(\s*context: Context,\s*attrs: AttributeSet\?', 'constructor(context, attrs) (XML)'),
    # Not available on iOS either: the controller is created from its contents view controller.
    'CYLSearchController': (r'class CYLSearchView @JvmOverloads constructor\(\s*context: Context,\s*attrs: AttributeSet\?', 'none: not available on iOS either (`@available(*, unavailable)`)', 'N/A'),
    'CYLSearchResultsViewController': (r'open class CYLSearchResultsViewController\(\) : Fragment\(\)', 'no-argument constructor (fragment recreation)'),
    # iOS returns nil (an item view is created from its item, never from a storyboard): no XML constructor either.
    'CYLSearchBarItemView': (r'class CYLSearchBarItemView\(context: Context, item: CYLSearchBarItem\)', 'none: created from its item (iOS returns nil too)', 'N/A'),
    'CYLSearchBar': (r'class CYLSearchBarView @JvmOverloads constructor\(\s*context: Context,\s*attrs: AttributeSet\?', 'CYLSearchBarView `constructor(context, attrs)` (XML)'),
}
# Model classes (not views): UIKit view overrides such as `backgroundColor` are their own properties there.
MODELS = {'CYLSearchBarItem'}
# UIKit overrides: (Kotlin regex in the class's file or None, Android counterpart, status when found).
OVERRIDES = {
    'init(frame:)': (r'@JvmOverloads constructor\(\s*context: Context,', 'constructor(context)', 'DONE'),
    'init(nibName:bundle:)': (None, 'not available on iOS either (`@available(*, unavailable)`)', 'N/A'),
    'init(style:)': (None, 'not available on iOS either (`@available(*, unavailable)`)', 'N/A'),
    'encodeRestorableState(with:)': (r'override fun onSaveInstanceState\(\)', '`onSaveInstanceState()`', 'DONE'),
    'decodeRestorableState(with:)': (r'override fun onRestoreInstanceState\(', '`onRestoreInstanceState(state)`', 'DONE'),
    'becomeFirstResponder()': (r'override fun requestFocus\(', '`requestFocus()`', 'DONE'),
    'resignFirstResponder()': (r'override fun clearFocus\(\)', '`clearFocus()`', 'DONE'),
    'backgroundColor': (r'override fun setBackgroundColor\(', '`setBackgroundColor(color)` (the page)', 'DONE'),
    'accessibilityPerformEscape()': (r'OnBackPressedCallback', 'the back key closes the search (`OnBackPressedCallback`)', 'DONE'),
    'point(inside:with:)': (None, 'framework override (iOS BottomSearchBar, which Android does not have yet)', 'N/A'),
    'layoutSubviews()': (None, 'framework override (Android lays out with its layout classes)', 'N/A'),
    'intrinsicContentSize': (None, 'framework override (Android: measured height, `minimumHeight`)', 'N/A'),
    'sizeThatFits(_:)': (None, 'framework override (Android: `onMeasure`)', 'N/A'),
    'traitCollectionDidChange(_:)': (None, 'framework override (Android recreates views on configuration changes)', 'N/A'),
    'tintColorDidChange()': (None, 'framework override (Android has no inherited tint)', 'N/A'),
    'safeAreaInsetsDidChange()': (None, 'framework override (Android: window insets listener)', 'N/A'),
    'viewWillAppear(_:)': (None, 'framework override (iOS clears the tapped result\'s selection on return; the Android result rows keep none)', 'N/A'),
    'viewDidLoad()': (None, 'framework override (Android: `onViewCreated`)', 'N/A'),
    'willMove(toWindow:)': (r'override fun onDetachedFromWindow\(\) \{\s*applySystemBars\(false\)', '`onDetachedFromWindow()` gives the action bar and the status bar back', 'DONE'),
    'didMoveToWindow()': (r'override fun onAttachedToWindow\(\) \{\s*super\.onAttachedToWindow\(\)', '`onAttachedToWindow()` (the bar embeds itself by default there and resumes the icon animation)', 'DONE'),
    'didMoveToSuperview()': (None, 'framework override (Android has no superview callback; `onAttachedToWindow` runs once the bar is in the window and posts the default embedding after the page layout, which iOS tells apart with `wasAddedOffScreen`)', 'N/A'),
    'viewDidLayoutSubviews()': (None, 'framework override (Android lays out with its layout classes)', 'N/A'),
}
# UIKit protocol conformances: public in Swift only because the protocol requires it.
CONFORMANCE = re.compile(r'^(textField|textFieldShouldReturn|textFieldShouldBeginEditing|textFieldDidBeginEditing|'
                         r'textFieldDidEndEditing|tableView|searchBarView\w*)\(')
UPSTREAM = re.compile(r'\((?:[^()]*?)(lapism|MiguelCatalan|MaterialSearchView|MultiSearchView|iammert|Android|yechaoa|'
                      r'cjj|MaterialSearchBar|NavigationIconCompat)[^()]*\)')


def read(path):
    # Closed at once: an open file left to the garbage collector prints a ResourceWarning, which fails
    # scripts/test_wrapper_api_alignment.py when it lands on standard error (2026-12-09).
    with open(path, encoding='utf-8') as handle:
        return handle.read()


def kotlin_sources():
    # --only=A,B counts only those Kotlin files (to replay the score after each added class).
    only = next((a.split('=', 1)[1].split(',') for a in sys.argv if a.startswith('--only=')), None)
    return {name[:-3]: read(os.path.join(KOTLIN, name)) for name in os.listdir(KOTLIN)
            if name.endswith('.kt') and (only is None or name[:-3] in only)}


def declared(sources, name):
    pattern = re.compile(r'\b(class|interface|object|enum class|fun|val|var)\s+(`?)' + re.escape(name) + r'\b|^\s+' + re.escape(name) + r'\s*[,(]?$', re.M)
    return any(pattern.search(text) for text in sources.values())


def selector_name(selector):
    parts = [p for p in selector.split(':') if p]
    return parts[0] + (parts[1][0].upper() + parts[1][1:] if len(parts) > 1 else '')


def parse_swift():
    rows = []
    for folder, file in [(d, f) for d in (SWIFT, BOTTOM_BAR) for f in sorted(os.listdir(d))]:
        # The CYLTabBarController conformance repeats the CYLSearchBottomBarGeometry rows.
        if not file.endswith('.swift') or file.startswith('._') or file.startswith('CYLTabBarController+'):
            continue
        lines = read(os.path.join(folder, file)).split('\n')
        owner, kind, comment, objc = None, None, [], None
        for number, line in enumerate(lines):
            stripped = line.strip()
            if stripped.startswith('/**') or stripped.startswith('*') or stripped.startswith('*/'):
                comment.append(stripped.lstrip('/*').strip())
                continue
            m = re.match(r'@objc\((\S+)\)', stripped)
            if m:
                objc = m.group(1)
            note = ' '.join(comment)
            # A comment belongs to the next declaration; an attribute line alone (`@objc(name)`) keeps it.
            comment_now = note
            if stripped and not re.fullmatch(r'@\w+(\(.*\))?', stripped):
                comment = []
            m = re.match(r'^(?:@objc(?:\(\S+\))?\s+)*(open|public)\s+(?:final\s+)?(class|protocol|enum)\s+(\w+)', stripped)
            if m and not line.startswith(' '):
                owner, kind = m.group(3), m.group(2)
                rows.append((owner, owner, kind, comment_now, None))
                objc = None
                continue
            # A top-level type that is not public ends the public one before it: its members are no rows.
            if not line.startswith(' ') and re.match(r'^(?:@\w+(?:\([^)]*\))?\s+)*(?:(?:internal|private|fileprivate)\s+)?(?:final\s+)?(?:class|struct|enum|protocol)\s+\w+', line):
                owner, kind = None, None
                continue
            # Members of an `extension` belong to the extended type, not to whatever type was declared before it.
            m = re.match(r'^(?:(?:public|private|fileprivate|internal)\s+)?extension\s+(\w+)', line)
            if m:
                owner, kind = m.group(1), 'extension'
                continue
            if owner is None or not line.startswith('    ') or line.startswith('        '):
                continue
            if kind == 'enum':
                m = re.match(r'case (\w+)', stripped)
                if m:
                    rows.append((owner, owner + '.' + m.group(1), 'case', comment_now, m.group(1)[0].upper() + m.group(1)[1:]))
                continue
            if kind == 'protocol':
                m = re.match(r'(?:optional )?func (\w+)', stripped)
                if m:
                    selector = objc or m.group(1)
                    rows.append((owner, ('-' + selector) if objc else m.group(1), 'requirement', comment_now, selector_name(selector)))
                    objc = None
                continue
            m = re.match(r'^(?:@objc(?:\(\S+\))?\s+)*(?:@discardableResult\s+)?(?:override\s+)?(open|public)\s+(.*)$', stripped)
            if not m or 'private(set)' in stripped and False:
                continue
            body = m.group(2).split(' {')[0].strip()
            # Modifiers between the access level and the keyword say nothing about which row it is.
            body = re.sub(r'^(?:(?:override|final|lazy|weak|(?:private|internal|fileprivate)\(set\))\s+)+', '', body)
            # A method may have default arguments (`animated: Bool = true`); only a property is cut at its value.
            if not re.match(r'(?:static\s+)?func\s|(?:convenience\s+|required\s+)*init', body):
                body = body.split(' =')[0].strip()
            elif body.count('(') > body.count(')'):
                # A signature over several lines: take the following lines until its parentheses close.
                for following in lines[number + 1:]:
                    body += ' ' + following.strip().split(' {')[0]
                    if body.count('(') <= body.count(')'):
                        break
            pm = re.match(r'(?:static\s+)?(?:let|var)\s+`?(\w+)', body)
            fm = re.match(r'(?:static\s+)?func\s+(\w+)\((.*?)\)', body)
            im = re.match(r'(?:convenience\s+|required\s+)*init\??\((.*?)\)', body)
            if pm:
                name = pm.group(1)
                rows.append((owner, name, 'property', comment_now, RENAMES.get(name, name)))
            elif fm:
                labels = ''.join((a.strip().split(' ')[0].split(':')[0]) + ':' for a in fm.group(2).split(',') if a.strip())
                swift = f'{fm.group(1)}({labels})'
                rows.append((owner, swift, 'method', comment_now, RENAMES.get(swift, fm.group(1))))
            elif im:
                labels = ''.join((a.strip().split(' ')[0].split(':')[0]) + ':' for a in im.group(1).split(',') if a.strip())
                rows.append((owner, f'init({labels})', 'initializer', comment_now, None))
            objc = None
    return rows


def upstream_of(comment):
    found = []
    for m in re.finditer(r'\(([^()]*)\)', comment):
        text = m.group(1)
        if '`' in text and not text.lstrip().startswith(('`-', 'the ', 'a ', 'an ')):
            found.append(text.strip())
    return '; '.join(found)


def main():
    sources = kotlin_sources()
    table = ['| iOS API | Upstream counterpart (named in the iOS doc comment) | Android (`cylsearch`) | Status |',
             '| :--- | :--- | :--- | :--- |']
    done = na = todo = 0
    current = None
    for owner, swift, kind, comment, kotlin in parse_swift():
        if owner != current:
            current = owner
        upstream = upstream_of(comment).replace('|', '\\|') or '—'
        status, android = 'TODO', '—'
        alias = ALIASES.get(owner)
        if (owner, swift) in NOT_APPLICABLE:
            status, android = 'N/A', NOT_APPLICABLE[(owner, swift)]
            swift = f'`{owner}.{swift}`'
        elif kind in ('class', 'protocol', 'enum'):
            android = alias[0] if alias else owner
            scope = {alias[1]: sources.get(alias[1], '')} if alias else sources
            status = 'DONE' if declared(scope, android) else 'TODO'
            swift = f'**{kind} `{owner}`**'
        elif (swift if kind != 'initializer' or swift != 'init(coder:)' else None) in OVERRIDES and (owner, swift) not in INITIALIZERS and owner not in MODELS:
            pattern, android, found = OVERRIDES[swift]
            status = found if pattern is None or re.search(pattern, sources.get(owner, '')) else 'TODO'
            swift = f'`{owner}.{swift}`'
        elif kind == 'initializer' and swift == 'init(coder:)':
            pattern, android, *found = CODER.get(owner, (None, '—'))
            # A view class declared in another class's file (CYLSearchBarItemView in CYLSearchBarItem.kt).
            text = sources.get(owner) or '\n'.join(sources.values())
            status = (found[0] if found else 'DONE') if pattern and re.search(pattern, text) else 'TODO'
            swift = f'`{owner}.{swift}`'
        elif kind == 'initializer':
            pattern, android = INITIALIZERS.get((owner, swift), (None, '—'))
            # A class declared in another class's file (CYLSearchSuggestionStore in CYLSearchSuggestionCache.kt).
            status = 'DONE' if pattern and re.search(pattern, sources.get(owner) or '\n'.join(sources.values())) else 'TODO'
            swift = f'`{owner}.{swift}`'
        elif kind == 'method' and CONFORMANCE.match(swift) and owner in ('CYLSearchBarView', 'CYLSearchView', 'CYLMultiSearchView'):
            status, android = 'N/A', 'internal listener (UIKit protocol conformance)'
            swift = f'`{owner}.{swift}`'
        elif kind == 'case':
            android = f'`{owner}.{kotlin}`'
            status = 'DONE' if re.search(r'^\s+' + kotlin + r'\b', sources.get(owner if owner in sources else '', ''), re.M) or any(
                re.search(r'enum class ' + owner + r'[^{]*\{[^}]*\b' + kotlin + r'\b', t, re.S) for t in sources.values()) else 'TODO'
            swift = f'`{swift}`'
        elif alias or (owner, swift) in MEMBERS:
            # A member of an iOS type that Android merged into another class: found in that class's file only.
            kclass, kname, kfile = MEMBERS.get((owner, swift)) or (alias[0], kotlin, alias[1])
            android = f'`{kclass}.{kname}`'
            status = 'DONE' if declared({kfile: sources.get(kfile, '')}, kname) else 'TODO'
            swift = f'`{owner}.{swift}`'
        else:
            android = f'`{owner}.{kotlin}`'
            status = 'DONE' if declared(sources, kotlin) else 'TODO'
            swift = f'`{owner}.{swift}`'
        done += status == 'DONE'
        na += status == 'N/A'
        todo += status == 'TODO'
        table.append(f'| {swift} | {upstream} | {android} | {status} |')
    total = done + na + todo
    score = (done + na) * 100 // total if total else 0
    summary = f'Rows: {total}; DONE {done}, N/A {na}, TODO {todo}; score {score}/100.'
    block = BEGIN + '\n' + summary + '\n\n' + '\n'.join(table) + '\n' + END
    doc = read(DOC)
    doc = re.sub(re.escape(BEGIN) + '.*?' + re.escape(END), lambda _: block, doc, flags=re.S)
    if '--check' not in sys.argv:
        with open(DOC, 'w', encoding='utf-8', newline='\n') as handle:
            handle.write(doc)
    print(summary)


if __name__ == '__main__':
    main()
