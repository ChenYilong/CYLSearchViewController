import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { CYLSearchResources } from '../src/core/CYLSearchResources.js';

const root = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const images = path.join(root, 'src', 'images');
const iosBundle = path.join(root, '..', '..', 'Resources', 'CYLSearchViewController.bundle');

test('every image of the iOS core bundle has a byte-identical copy', () => {
  const iosImages = fs.readdirSync(iosBundle).filter((file) => file.endsWith('.png') && !file.startsWith('._'));
  assert.ok(iosImages.length > 0);
  const differing = iosImages.filter((file) => {
    const copy = path.join(images, file);
    return !fs.existsSync(copy) || !fs.readFileSync(copy).equals(fs.readFileSync(path.join(iosBundle, file)));
  });
  assert.deepEqual(differing, []);
});

test('imageNamed names a file of the package', () => {
  for (const name of ['CYLSearchMagnifier', 'CYLSearchNoResults', 'CYLSearchError', 'CYLSearchEmpty']) {
    assert.ok(fs.existsSync(fileURLToPath(CYLSearchResources.imageNamed(name))), name);
  }
});

test('a language tag picks one of the four languages', () => {
  const expected = { 'en-US': 'en', fr: 'en', '': 'en', ja: 'ja', 'zh-CN': 'zh-Hans', 'zh-Hans-SG': 'zh-Hans',
    'zh-TW': 'zh-Hant', 'zh-HK': 'zh-Hant', 'zh-Hant': 'zh-Hant' };
  for (const [tag, language] of Object.entries(expected)) {
    assert.equal(CYLSearchResources.language(tag), language, tag);
  }
});

test('every language has every key, with a text', () => {
  const keys = Object.keys(CYLSearchResources.strings.en).sort();
  for (const [language, strings] of Object.entries(CYLSearchResources.strings)) {
    assert.deepEqual(Object.keys(strings).sort(), keys, language);
    assert.ok(Object.values(strings).every(Boolean), language);
  }
});
