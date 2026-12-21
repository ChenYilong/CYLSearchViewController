// Prepares the example for WeChat DevTools, because a mini program cannot load files outside its miniprogramRoot:
// 1. copies the package's components (src/) into example/miniprogram/components/;
// 2. installs the sub-repositories the example uses, as the iOS example does through CocoaPods, into
//    example/miniprogram/miniprogram_npm/, each with its licenses, from a sparse checkout at the commit pinned in
//    package.json, cloned into example/vendor/:
//    - CYLTabBarController (`cylTabBarControllerCommit`): its tab bar (cyl-tab-bar-controller-miniprogram), Lottie player
//      (cyl-animated-item-lottie-miniprogram) and SVGA player (cyl-animated-item-svga-miniprogram, the SVGA tab icons); CYL_TABBAR_DIR=<checkout> uses a local checkout instead;
//    - CYLTableViewPlaceHolder (`cylTableViewPlaceHolderCommit`), the sub-dependency of the core: cyl-placeholder (the
//      empty placeholders of cyl-search, the default of its cyl-empty-view node) and cyl-refresh (the pull-to-refresh of
//      its results, CYLRefreshNormalHeader), as cyl-placeholder-miniprogram; an app that installs the package from
//      npm installs these two folders at the same commit (the package is not on the npm registry);
//      CYL_PLACEHOLDER_DIR=<checkout> uses a local checkout instead;
//    - CollectionViewClassifyMenu (`collectionViewClassifyMenuCommit`), the other sub-dependency of the core:
//      cyl-tag-button (the one icon + title + animated icon component, which draws the search bar items) with the rest
//      of its package, as cyl-tag-list-miniprogram, including cyl-animated-item (CYLTabBarController's shared animated
//      icon + title component, vendored there by commit, see its COMMIT file) and cyl-animation-placeholder (the default
//      engine); CYL_CLASSIFYMENU_DIR=<checkout> uses a local checkout instead.
// Runs from `npm run sync-example`, from `npm test` (`pretest`, step 1 only) and from the DevTools beforeCompile / beforePreview / beforeUpload hooks of
// project.config.json. The outputs are git-ignored.
'use strict';
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

const root = path.join(__dirname, '..');
const pkg = require(path.join(root, 'package.json'));
const miniprogram = path.join(root, 'example', 'miniprogram');

// fs.cpSync crashes Node 22 on Windows (0xC0000409) for some source folders; a plain recursive copy does not.
function copyDir(from, to, filter = () => true) {
  fs.mkdirSync(to, { recursive: true });
  for (const entry of fs.readdirSync(from, { withFileTypes: true })) {
    const source = path.join(from, entry.name);
    const target = path.join(to, entry.name);
    if (!filter(source)) continue;
    if (entry.isDirectory()) copyDir(source, target, filter);
    else fs.copyFileSync(source, target);
  }
}

function sync(from, to, filter = () => true) {
  fs.rmSync(to, { recursive: true, force: true });
  // AppleDouble files (._name) of a macOS checkout stay out.
  copyDir(from, to, (file) => !path.basename(file).startsWith('._') && filter(file));
  console.log('synced', path.relative(root, to));
}

// A sparse checkout of `folders` of a GitHub repository at `commit`, in example/vendor/<name>. A sparse checkout also
// keeps Windows below its path length limit, which full checkouts (deep Xcode folders) exceed with "Filename too long".
// Only the pinned commit is fetched, shallow (docs/instructions/dependencies.md, "Sub-dependencies come from the `-Swift`
// mirrors"): no mirror carries the mini program files, and `git clone --filter=blob:none` still downloads every commit and
// tree of the repository's history, which took more than 15 minutes for CYLTabBarController (2026-12-09).
function checkout(name, commit, folders) {
  const dir = path.join(root, 'example', 'vendor', name);
  // Network git over HTTP/1.1 (docs/instructions/git.md): over HTTP/2 a clone hung with no output (2026-12-09).
  // A developer tool: git comes from the developer's PATH on purpose, its folder differs per machine (Sonar S4036).
  const runGit = (args, options) => execFileSync('git', ['-c', 'http.version=HTTP/1.1', ...args], options); // NOSONAR
  const git = (...args) => runGit(args, { cwd: dir, stdio: ['ignore', 'pipe', 'inherit'] }).toString().trim();
  if (!fs.existsSync(path.join(dir, '.git'))) {
    fs.mkdirSync(dir, { recursive: true });
    git('init', '-q');
    git('remote', 'add', 'origin', `https://github.com/ChenYilong/${name}.git`);
  }
  git('config', 'core.longpaths', 'true');
  git('config', 'http.version', 'HTTP/1.1');
  git('sparse-checkout', 'set', ...folders);
  let head = '';
  try { head = git('rev-parse', 'HEAD'); } catch (error) { head = ''; }
  if (head !== commit || !folders.every((folder) => fs.existsSync(path.join(dir, folder)))) {
    // A stalled connection ends after a minute and the fetch is tried again (a runner timed out for 5 minutes once, 2026-12-18).
    for (let attempt = 1; ; attempt += 1) {
      try {
        git('-c', 'http.lowSpeedLimit=1000', '-c', 'http.lowSpeedTime=60', 'fetch', '--depth', '1', '--filter=blob:none', 'origin', commit);
        break;
      } catch (error) {
        if (attempt === 3) throw error;
        console.log(`fetch of ${name} ${commit} failed (attempt ${attempt} of 3), trying again`);
        Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, 5000 * attempt);
      }
    }
    git('checkout', '--force', 'FETCH_HEAD');
  }
  return dir;
}

function copyLicenses(fromDirs, to) {
  for (const from of fromDirs) {
    if (!fs.existsSync(from)) continue;
    for (const name of fs.readdirSync(from)) {
      if (/^(LICENSE|NOTICE)/.test(name) && fs.statSync(path.join(from, name)).isFile()) fs.copyFileSync(path.join(from, name), path.join(to, name));
    }
  }
}

sync(path.join(root, 'src'), path.join(miniprogram, 'components'));
// `--components-only` (the `pretest` script): step 1 only, no network; the example tests load these components.
if (process.argv.includes('--components-only')) process.exit(0);

// CYLTabBarController: the tab bar, the Lottie player and the SVGA player (SVGA tab icons, docs/svga-tab-icons.md).
const tabBarRoot = process.env.CYL_TABBAR_DIR || checkout('CYLTabBarController', pkg.cylTabBarControllerCommit,
  ['CrossPlatform/wechat-miniprogram-cyltabbar', 'CrossPlatform/lottie-miniprogram', 'CrossPlatform/svga-miniprogram']);
for (const library of [
  { name: 'cyl-tab-bar-controller-miniprogram', from: 'CrossPlatform/wechat-miniprogram-cyltabbar', dist: 'src' },
  { name: 'cyl-animated-item-lottie-miniprogram', from: 'CrossPlatform/lottie-miniprogram', dist: 'miniprogram_dist' },
  { name: 'cyl-animated-item-svga-miniprogram', from: 'CrossPlatform/svga-miniprogram', dist: 'miniprogram_dist' },
]) {
  const libraryRoot = path.join(tabBarRoot, library.from);
  const to = path.join(miniprogram, 'miniprogram_npm', library.name);
  sync(path.join(libraryRoot, library.dist), to);
  copyLicenses([tabBarRoot, libraryRoot], to);
}

// CYLTableViewPlaceHolder: the scenario placeholders, the HUD, the status views and the pull-to-refresh header, kept side
// by side as in the package (cyl-refresh uses ../cyl-placeholder and ../cyl-placeholder-hud). The locale .json tables stay out: the code loads their generated .js twins.
const placeholderRoot = process.env.CYL_PLACEHOLDER_DIR || checkout('CYLTableViewPlaceHolder', pkg.cylTableViewPlaceHolderCommit,
  ['CrossPlatform/wechat-miniprogram-cylplaceholder']);
const placeholderPackage = path.join(placeholderRoot, 'CrossPlatform', 'wechat-miniprogram-cylplaceholder');
const placeholderTo = path.join(miniprogram, 'miniprogram_npm', 'cyl-placeholder-miniprogram');
fs.rmSync(placeholderTo, { recursive: true, force: true });
// Every component of the package: they require one another (cyl-refresh uses cyl-placeholder-hud since 62e40c0), so a
// fixed list broke the example when one was added (WeChat DevTools: "module …/cyl-placeholder-hud/… is not defined").
const placeholderComponents = fs.readdirSync(path.join(placeholderPackage, 'src'), { withFileTypes: true })
  .filter((entry) => entry.isDirectory()).map((entry) => entry.name);
for (const component of placeholderComponents) {
  sync(path.join(placeholderPackage, 'src', component), path.join(placeholderTo, component),
    (file) => !(file.endsWith('.json') && file.includes(`${path.sep}locales${path.sep}`)));
}
copyLicenses([placeholderPackage], placeholderTo);

// CollectionViewClassifyMenu: its mini program package (cyl-tag-button draws the search bar items; it needs the rest of
// the package: cyl-tag-list's model and animations, cyl-animated-item, cyl-animation-placeholder, the strings).
// cyl-animated-item draws the icon with the engines the app passes through cyl-search-bar's abstract nodes.
const classifyMenuRoot = process.env.CYL_CLASSIFYMENU_DIR || checkout('CollectionViewClassifyMenu', pkg.collectionViewClassifyMenuCommit,
  ['CrossPlatform/wechat-miniprogram/packages/cyl-tag-list-miniprogram']);
const tagListPackage = path.join(classifyMenuRoot, 'CrossPlatform', 'wechat-miniprogram', 'packages', 'cyl-tag-list-miniprogram');
const tagListTo = path.join(miniprogram, 'miniprogram_npm', 'cyl-tag-list-miniprogram');
sync(path.join(tagListPackage, 'miniprogram_dist'), tagListTo);
copyLicenses([classifyMenuRoot, tagListPackage], tagListTo);
// cyl-animated-item keeps its own LICENSE in its folder (copied with miniprogram_dist).
for (const folder of ['cyl-animated-item', 'cyl-animation-placeholder', 'cyl-tag-button']) {
  if (!fs.existsSync(path.join(tagListTo, folder))) {
    throw new Error(`cyl-tag-list-miniprogram at ${pkg.collectionViewClassifyMenuCommit} has no ${folder}: pin a commit with CYLAnimatedItem`);
  }
}
