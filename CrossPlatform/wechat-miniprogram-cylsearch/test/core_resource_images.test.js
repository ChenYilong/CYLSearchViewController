// The mini program core carries byte-identical copies of the images of the iOS core bundle (docs/instructions/resources.md).
const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('fs');
const path = require('path');
const { CYLSearchResources } = require('../src/core/CYLSearchResources');

const images = path.join(__dirname, '..', 'src', 'images');
const iosBundle = path.join(__dirname, '..', '..', '..', 'Resources', 'CYLSearchViewController.bundle');
const iosImages = fs.readdirSync(iosBundle).filter((file) => file.endsWith('.png'));

test('every image of the iOS core bundle has a byte-identical copy in the core', () => {
  assert.ok(iosImages.length > 0);
  const differing = iosImages.filter((file) => {
    const copy = path.join(images, file);
    return !fs.existsSync(copy) || !fs.readFileSync(copy).equals(fs.readFileSync(path.join(iosBundle, file)));
  });
  assert.deepEqual(differing, []);
});

test('imageNamed finds each of them by its iOS name', () => {
  // iOS names an image without its scale; the core answers with the @2x file, else the file without a suffix.
  for (const name of new Set(iosImages.map((file) => file.replace(/(@[23]x)?\.png$/, '')))) {
    const file = iosImages.includes(`${name}@2x.png`) ? `${name}@2x.png` : `${name}.png`;
    assert.equal(CYLSearchResources.imageNamed(name), `${CYLSearchResources.imageRoot}/${file}`, name);
  }
  assert.equal(CYLSearchResources.imageNamed('CYLSearchNothing'), undefined);
});
