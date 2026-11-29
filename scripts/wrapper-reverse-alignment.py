#!/usr/bin/env python3
"""The reverse tables of the Flutter and React Native tables: docs/<package>-reverse-api-alignment.md.

One row per public name of the package's Dart or TypeScript API (the index of the forward script) with its doc comment
and the iOS core declarations whose forward row names it. A name no forward row names is TODO unless REVERSE below gives
it an iOS counterpart or an N/A reason.

Usage: python3 scripts/wrapper-reverse-alignment.py [--check] [--todo]
"""
import importlib.util, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.dont_write_bytecode = True
import wrapper_api_alignment as wrapper


def load(name):
    spec = importlib.util.spec_from_file_location(name.replace('-', '_'), os.path.join(HERE, name + '.py'))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


# Hand entries: (platform, package name) -> 'N/A: reason' or ([iOS declarations as `Type.member`], note).
REVERSE = {}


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
                              or re.match(r'^(?:static )?(?:final |const )?[\w<>?, .]+?[\w>?] (?:get )?(\w+)\s*(?:;|\(|=>|=|\{|<)', text)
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
    errors += [f'{platform} {name}: the hand entry matches no package name' for p, name in REVERSE
               if p == platform and name not in index]
    for name in sorted(index):
        entry = REVERSE.get((platform, name))
        if name in named:
            sources = named[name]
            third = ', '.join(sources[:4]) + (f' and {len(sources) - 4} more' if len(sources) > 4 else '')
        elif isinstance(entry, str):
            third = entry
        elif entry:
            third = ', '.join(f'`{ref}`' for ref in entry[0]) + (f' ({entry[1]})' if entry[1] else '')
        else:
            third = 'TODO'
        comment = comments.get(name, '') if comments is not None else typescript_comment(module, name)
        rows.append((f'`{name}`', cell(comment), third))
    open_rows = [row for row in rows if row[2] == 'TODO']
    not_applicable = sum(row[2].startswith('N/A: ') for row in rows)
    done = len(rows) - len(open_rows)
    summary = (f'Rows: {len(rows)}; counterpart {done - not_applicable}, N/A {not_applicable}, TODO {len(open_rows)}; '
               f'score {done * 100 // len(rows)}/100 (counterpart or N/A / rows).')
    text = f'''# {title} reverse API alignment

Every public name of [`{package}`](../CrossPlatform/{package}) next to the iOS core (`Sources/CYLSearchBar`) declarations
whose row of [{platform}-api-alignment.md]({platform}-api-alignment.md) names it. It is the reverse table the parity rule
asks for once the forward table reaches 100. `TODO` marks a name no forward row names: it may be plumbing of the
package, a member of a sub-repository's view (the tag list and the placeholder are not in `Sources/CYLSearchBar`), or a
member the iOS core lacks. Nobody has checked these rows by hand yet, and a filled row says only that the forward table
names the member.

Run `python3 scripts/wrapper-reverse-alignment.py` (`--check` fails when a table is out of date, `--todo` lists the open
rows). This file is generated; edit the script. Score log: first table 2026-11-29, 75/100 for both packages.

{summary}

| {title} public API | Doc comment | iOS core |
| :--- | :--- | :--- |
''' + ''.join(f'| {a} | {b} | {c} |\n' for a, b, c in rows)
    return os.path.join(wrapper.ROOT, 'docs', f'{platform}-reverse-api-alignment.md'), text, summary, open_rows, errors


def main():
    code = 0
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
