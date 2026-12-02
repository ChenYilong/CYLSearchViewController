#!/usr/bin/env python3
"""The Flutter and React Native tables: they are current, and a mapping to something that does not exist fails.

Usage: python3 scripts/test_wrapper_api_alignment.py
"""
import contextlib, importlib.util, io, os, sys, unittest
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.dont_write_bytecode = True


def load(name):
    spec = importlib.util.spec_from_file_location(name.replace('-', '_'), os.path.join(HERE, name + '.py'))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def check(module):
    """Runs the script with --check: (exit code, standard error)."""
    errors = io.StringIO()
    with mock.patch.object(sys, 'argv', ['x', '--check']), contextlib.redirect_stderr(errors), contextlib.redirect_stdout(io.StringIO()):
        return module.main(), errors.getvalue()


class WrapperAlignmentTest(unittest.TestCase):
    def test_the_tables_are_current(self):
        for name in ('flutter-api-alignment', 'react-native-api-alignment'):
            self.assertEqual(check(load(name)), (0, ''), name)

    def test_the_reverse_tables_are_current(self):
        self.assertEqual(check(load('wrapper-reverse-alignment')), (0, ''))

    def reverse_errors(self, platform, name, entry):
        module = load('wrapper-reverse-alignment')
        module.REVERSE[(platform, name)] = entry
        _, _, _, open_rows, errors = module.document(platform)
        return module, open_rows, errors

    def test_a_reverse_reference_that_is_not_an_ios_declaration_fails(self):
        _, _, errors = self.reverse_errors('react-native', 'CYLSearchView.showsResults',
                                           (['CYLSearchView.noSuchDeclaration'], ''))
        self.assertIn('CYLSearchView.noSuchDeclaration', '\n'.join(errors))

    def test_a_todo_with_a_reason_stays_open(self):
        _, open_rows, errors = self.reverse_errors('react-native', 'CYLSearchView.showsResults', 'TODO: iOS lacks it')
        self.assertEqual(errors, [])
        self.assertIn('`CYLSearchView.showsResults`', [row[0] for row in open_rows])

    def test_a_reverse_text_without_a_prefix_fails(self):
        _, _, errors = self.reverse_errors('react-native', 'CYLSearchView.showsResults', 'later')
        self.assertTrue(errors)

    def test_a_name_a_sub_repository_does_not_declare_fails(self):
        module = load('wrapper-reverse-alignment')
        if any(module.sub_sources(prefix) is None for prefix in module.SUB_REPOSITORIES):
            self.skipTest('no sub-repository checkout')
        for ref in ('CVCM:CYLTagListView.noSuchMember', 'PH:CYLPlaceholderStyle.noSuchCase',
                    'CVCM:CYLMenuDelegate.menu(_:didNoSuchThing:)'):
            _, _, errors = self.reverse_errors('react-native', 'CYLSearchView.showsResults', ([ref], ''))
            self.assertTrue(errors, ref)

    def test_a_member_that_does_not_exist_fails(self):
        for name in ('flutter-api-alignment', 'react-native-api-alignment'):
            module = load(name)
            module.MANUAL[('CYLSearchBarView', 'font')] = (['CYLSearchBarView.noSuchMember'], '')
            code, errors = check(module)
            self.assertEqual(code, 1, name)
            self.assertIn('CYLSearchBarView.noSuchMember', errors)

    def test_a_mapping_of_no_ios_declaration_fails(self):
        module = load('flutter-api-alignment')
        module.MANUAL[('CYLSearchBarView', 'noSuchDeclaration')] = 'N/A: none'
        code, errors = check(module)
        self.assertEqual(code, 1)
        self.assertIn('noSuchDeclaration', errors)

    def test_a_string_value_that_does_not_exist_fails(self):
        module = load('react-native-api-alignment')
        module.VALUES[('CYLSearchBarStyle', 'CYLSearchBarStyle.plain')] = ('CYLSearchBarView.searchBarStyle', 'noSuchValue')
        code, errors = check(module)
        self.assertEqual(code, 1)
        self.assertIn('noSuchValue', errors)


if __name__ == '__main__':
    unittest.main()
