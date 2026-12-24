#!/usr/bin/env python3
"""The shared part of the Flutter and React Native tables (flutter-api-alignment.py, react-native-api-alignment.py).

One row per public declaration of Sources/CYLSearchBar/*.swift (parsed as for the other tables) with the wrapper's
counterpart. Both packages show the native iOS and Android views, so a counterpart is a member of the package's Dart or
TypeScript API: what the native core does without such a member is not callable from the wrapper and stays TODO. Every
counterpart, matched by name or written by hand, must exist in the index built from the package's sources, or the script
fails. A filled row says the member is declared; it does not say that it behaves like iOS.
"""
import importlib.util, os, re, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
spec = importlib.util.spec_from_file_location('android_alignment', os.path.join(ROOT, 'android', 'merged', 'scripts', 'api-alignment.py'))
android = importlib.util.module_from_spec(spec)
spec.loader.exec_module(android)


def read(path):
    with open(path, encoding='utf-8') as handle:
        return handle.read().replace('\r\n', '\n')


def without_function_types(line):
    """`line` without a leading `Function` return type, so that `Function` is never read as a member name."""
    line = re.sub(r'<[^=;]*\bFunction\b[^=;]*>', '', line)
    return re.sub(r'\bFunction(?=\s*[(<])', '', line)


def code_lines(text):
    """The lines of a Dart or TypeScript source without comments and with empty string literals, so braces can be counted."""
    text = re.sub(r'/\*.*?\*/', lambda m: '\n' * m.group(0).count('\n'), text, flags=re.S)
    return [re.sub(r"'(?:\\.|[^'\\\n])*'|\"(?:\\.|[^\"\\\n])*\"", "''", line).split('//')[0] for line in text.split('\n')]


def label(owner, swift, kind):
    name = swift if kind in ('class', 'protocol', 'enum', 'case') else f'{owner}.{swift}'
    return f'`{name}`'


def one_sided(refs, bridges, check):
    """A note for properties and methods that only one of the two native bridges reads."""
    notes = []
    for ref in refs:
        missing = [side for side, text in bridges.items() if not check(ref, side, text)]
        if len(missing) == 1:
            other = next(side for side in bridges if side != missing[0])
            notes.append(f'{other} only: the {missing[0]} bridge does not read `{ref.split(".")[-1]}`')
        elif missing:
            notes.append(f'no native bridge reads `{ref.split(".")[-1]}` by name: check by hand')
    return notes


def build(platform, doc_path, index, owners, manual, bridge_note, android_only=()):
    """Writes (or with --check verifies) the table of `doc_path`; returns the exit code.

    `android_only` names the members whose iOS half is missing although the text search cannot tell: the name appears in
    the iOS bridge for another reason, or the reference is a type, a field or a function no bridge names.
    """
    rows, used, errors = [], set(), []
    keys = set()
    errors += [f'`{name}` is listed as Android only but the {platform} sources do not declare it'
               for name in android_only if name not in index]
    for owner, swift, kind, comment, _ in android.parse_swift():
        keys.add((owner, swift))
        note = re.sub(r'\s+', ' ', comment).replace('|', '\\|').strip() or '—'
        if len(note) > 240:
            note = note[:237].rstrip() + '…'
        entry = manual.get((owner, swift))
        if entry is None:
            entry = detect(index, owners, owner, swift, kind)
        if entry is None:
            third = 'TODO'
        elif isinstance(entry, str):
            if not entry.startswith(('N/A: ', 'TODO: ')):
                errors.append(f'{owner} {swift}: a text entry must start with "N/A: " or "TODO: "')
            third = entry
        else:
            refs, why = entry
            for ref in refs:
                if ref not in index:
                    errors.append(f'{owner} {swift}: `{ref}` is not declared in the {platform} sources')
            used.update(refs)
            extra = bridge_note([ref for ref in refs if ref in index])
            missing = [ref for ref in refs if ref in android_only or ref.split('.')[0] in android_only]
            if missing:
                # An "iOS only" note here means the iOS source names the member for another reason.
                extra = [text for text in extra if not text.startswith(('no native bridge reads', 'iOS only'))]
            if missing and not any(text.startswith('Android only') for text in extra):
                names = ', '.join(f'`{ref.split(".")[-1]}`' for ref in missing)
                extra.append(f'Android only: the iOS bridge does not implement {names}')
            third = ', '.join(f'`{ref}`' for ref in refs)
            if why:
                third += f' ({why})'
            if extra:
                third += ' [' + '; '.join(extra) + ']'
        rows.append((label(owner, swift, kind), note, third))
    errors += [f'{owner} {swift}: the hand mapping matches no iOS declaration' for owner, swift in manual if (owner, swift) not in keys]
    total = len(rows)
    open_rows = [row for row in rows if row[2].startswith('TODO')]
    not_applicable = sum(row[2].startswith('N/A: ') for row in rows)
    done = total - len(open_rows)
    wrapped = done - not_applicable
    score = done * 100 // total if total else 0
    summary = (f'Rows: {total}; counterpart {wrapped}, N/A {not_applicable}, TODO {len(open_rows)}; score {score}/100 '
               f'(counterpart or N/A / rows).')
    begin, end = (f'<!-- {platform}-api-alignment:{edge} -->' for edge in ('begin', 'end'))
    table = [f'| iOS public API | Doc comment | {TITLES[platform]} |', '| :--- | :--- | :--- |'] + [f'| {a} | {b} | {c} |' for a, b, c in rows]
    block = begin + '\n' + summary + '\n\n' + '\n'.join(table) + '\n' + end
    old = read(doc_path)
    if begin not in old or end not in old:
        errors.append(f'{os.path.basename(doc_path)}: the generated markers are missing')
    new = re.sub(re.escape(begin) + '.*?' + re.escape(end), lambda _: block, old, flags=re.S)
    if errors:
        print('\n'.join(errors), file=sys.stderr)
        return 1
    print(summary)
    if '--todo' in sys.argv:
        for first, note, third in open_rows:
            print(first.strip('`'), '|', note[:110])
    if '--unused' in sys.argv:
        print('Wrapper members no row names:', ', '.join(sorted(set(index) - used)))
    if '--check' in sys.argv:
        if new != old:
            print(f'{os.path.relpath(doc_path, ROOT)} is out of date: run the script without --check', file=sys.stderr)
            return 1
    else:
        with open(doc_path, 'w', encoding='utf-8', newline='\n') as handle:
            handle.write(new)
    return 0


TITLES = {'flutter': 'Flutter (Dart API)', 'react-native': 'React Native (TypeScript API)'}


HANDLE = 'N/A: an iOS view object; no native view handle crosses to {language} (its settings are their own rows)'
UIKIT = 'N/A: a UIKit override or conformance; the embedded native view runs it itself'
# Members that hand out a view or a view controller.
VIEW_OBJECTS = {
    'CYLSearchBarView': 'textField fieldView searchIconView cancelButton backButton forwardButton placeholderLabel navigationButton voiceButton submitButton iconButton itemViews newSearchButton',
    'CYLSearchBarItem': 'itemView actualBadgeSuperView()',
    'CYLSearchView': 'searchBarView dividerView suggestionsTableView suggestionsTagView emptyResultsView resultsTableView suggestionCacheHeaderView suggestionCacheTitleLabel clearSuggestionCacheButton emptySuggestionsView',
    'CYLSearchController': 'searchBar searchResultsController tableView swipeGestureRecognizer',
}
UIKIT_MEMBERS = ('layoutSubviews', 'point', 'intrinsicContentSize', 'sizeThatFits', 'traitCollectionDidChange', 'tintColorDidChange',
                 'safeAreaInsetsDidChange', 'encodeRestorableState', 'decodeRestorableState', 'accessibilityPerformEscape',
                 'gestureRecognizerShouldBegin', 'gestureRecognizer', 'didMoveToSuperview', 'didMoveToWindow')


def native_only(language):
    """The rows that are about native objects or UIKit plumbing: no wrapper in `language` can offer them."""
    table = {(owner, name): HANDLE.format(language=language) for owner, names in VIEW_OBJECTS.items() for name in names.split()}
    for owner, swift, _, _, _ in android.parse_swift():
        if (swift.split('(')[0] in UIKIT_MEMBERS or swift == 'init(coder:)'
                or (not swift.startswith('-') and android.CONFORMANCE.match(swift))):
            table[(owner, swift)] = UIKIT
    table[('CYLSearchNavigationBar', 'navigationBar(_:shouldPop:)')] = UIKIT
    table[('CYLSearchNavigationBar', 'position(for:)')] = UIKIT
    table[('CYLSearchView', 'attach(to:)')] = f'N/A: takes a UIBarButtonItem, a native object a {language} app does not have'
    for name in ('setRefreshHandler(_:)', 'beginRefreshing(in:)', 'endRefreshing(in:)', 'isRefreshing(in:)'):
        table[('CYLSearchView', name)] = f'N/A: takes a native scroll view of the caller; a {language} app has none to pass'
    table[('CYLSearchResources', 'resourceBundle')] = f'N/A: a native resource bundle; no handle crosses to {language}'
    table[('CYLSearchControllerDelegate', '-searchController:didLoadSearchResultsTableView:')] = (
        f'N/A: hands over a native table view to configure; no native view handle crosses to {language}')
    return table


def detect(index, owners, owner, swift, kind):
    """A counterpart with the same name, on the wrapper types that stand for the iOS type."""
    if kind == 'class':
        return ([owner], '') if owner in index else None
    if kind == 'enum':
        return ([owner], '') if owner in index else None
    if kind == 'case':
        return ([swift], '') if swift in index else None
    if kind in ('protocol', 'initializer') or swift.startswith('-'):
        return None
    name = swift.split('(')[0]
    for candidate in owners.get(owner, [owner]):
        if f'{candidate}.{name}' in index:
            return ([f'{candidate}.{name}'], '')
    return None
