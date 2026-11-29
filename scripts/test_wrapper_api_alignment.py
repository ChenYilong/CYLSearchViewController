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
