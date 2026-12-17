'use strict';
// A field that is not editable, or a first-level bar (`pushesOnTap`), has no <input>: in WeChat DevTools (2026-12-17) a
// disabled <input> in the field swallowed the first tap, so the first-level push needed two taps. The text is a view and
// the tap cover takes the tap.
const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const path = require('path');

const wxml = fs.readFileSync(path.join(__dirname, '..', 'src', 'cyl-search-bar', 'index.wxml'), 'utf8');

test('the field input exists only for an editable bar that does not push on tap', () => {
  assert.match(wxml, /<input wx:if="\{\{editable && !pushesOnTap\}\}" class="cyl-input"/);
});

test('a bar without the input draws its text in a view, under the tap cover', () => {
  const view = wxml.indexOf('<view wx:else class="cyl-input cyl-input-static"');
  const cover = wxml.indexOf('class="cyl-tap-cover"');
  assert.ok(view > 0 && cover > view);
});
