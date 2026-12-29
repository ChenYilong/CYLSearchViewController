import js from '@eslint/js';
import globals from 'globals';

export default [
  { ignores: ['**/node_modules/**', 'CrossPlatform/react-native-cylsearch/**', '.agents/**', 'docs/instructions/skills/**'] },
  js.configs.recommended,
  {
    files: ['**/*.js'],
    languageOptions: {
      sourceType: 'commonjs',
      globals: { ...globals.node, wx: 'readonly', App: 'readonly', Page: 'readonly', Component: 'readonly', Behavior: 'readonly', getApp: 'readonly', getCurrentPages: 'readonly', requirePlugin: 'readonly' },
    },
  },
  { files: ['**/*.mjs'], languageOptions: { sourceType: 'module', globals: globals.node } },
  // The web port: ES modules in the browser, their tests in node.
  { files: ['CrossPlatform/web-cylsearch/**/*.js'], languageOptions: { sourceType: 'module', globals: globals.browser } },
];
