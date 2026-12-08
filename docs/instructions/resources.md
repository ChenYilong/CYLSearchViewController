# Resource files (tag: `resources`)

Details of the `resources` tag of [AGENTS.md](../../AGENTS.md) and [instructions.md](../../instructions.md). Read it
when a task adds, changes or compares an image, an icon or another file of a core's resources. Skill: `cyl-resources`.

## The same resource images on every platform (added 2026-11-30)

- Prompt (verbatim): "找到本项目instructions 相关文件（可能包含根目录的agent Claude文件instructions 文件， 首先确认下面内容的归类。如果agent Claude文件文件超出每个文件200行限制，则优先放入docs 里的instructions文件夹合适文件，）以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入，并且在本次任务中就执行一次下面的指令：
  新建或更新 资源文件 tag
   全平台资源图保持一致 复制iOS端icon到croasplatform平台，放进core核心代码资源包文件中，修复资源图不一致的问题。"
- Prompt (English): "Find this project's instruction files and skill files (add files when missing, make sure the write
  succeeds), write in English, and carry this out once in this task: create or update the resource files tag. Keep the
  resource images the same on every platform: copy the iOS icons to the cross-platform ports, put them into the cores'
  resource files, and fix the differences."
- Second prompt (verbatim): "先让iOS增加资源，使用图片而非 sf symbols ，然后再复制资源给其他平台，以此达到多端统一资源文件目的"
- Second prompt (English): "First have iOS add the resources, using image files instead of SF Symbols, then copy the
  resources to the other platforms, so that every platform uses the same resource files."

### Rules

1. The source is the iOS core bundle, `Resources/CYLSearchViewController.bundle`. Every other core holds a
   byte-identical copy of each of its images:

   | Core | Folder | File name |
   |:---|:---|:---|
   | Android (Flutter and React Native Android use it) | `android/merged/cylsearch/src/main/res/drawable-xhdpi` | `cyl_search_<snake_case>.png` |
   | HarmonyOS | `harmonyos/cylsearch/src/main/resources/base/media` (more scales: below) | `cyl_search_<snake_case>.png` |
   | WeChat mini program | `CrossPlatform/wechat-miniprogram-cylsearch/src/images` | the iOS file name |

   `<snake_case>` is the iOS name without `CYLSearch` (`CYLSearchWifiOff@2x.png` becomes `cyl_search_wifi_off.png`). An
   `@2x` file goes to Android's `drawable-xhdpi`; when iOS adds `@1x` and `@3x` files, they go to `drawable-mdpi` and
   `drawable-xxhdpi`. `CYLSearchEmpty.png` has no scale suffix in the iOS bundle; its Android copy stays in
   `drawable-xhdpi`, where it is today. An image with three scales goes on HarmonyOS to `mdpi/media`,
   `xldpi/media` and `xxldpi/media` under the same name, with the `@2x` file also in `base/media` as the fallback
   (added 2026-11-30).
2. Order: a new or changed image lands in the iOS core first (macOS session), then the same files are copied to the
   other cores (Windows session). A port does not draw its own version, and does not use a Material icon or a system
   symbol where iOS ships an image.
3. An icon that iOS draws as an SF Symbol and that another platform must show the same way first becomes an image file in
   the iOS bundle (second prompt). Never export or rasterize an SF Symbol: Apple licenses them for Apple platforms only.
   Use artwork that may ship on every platform.
4. Every copy keeps its origin and license: update the `ICON-SOURCES` files beside the images and in each package's
   resource folder, and the notice and license files they name (tag `licenses`).
5. Examples use the core's images; they bring no own artwork for an icon the core has. Changing an example needs the
   owner's permission (tag `core`, fix in the core).
6. Check before committing. From the repository root, no output means every core has every iOS image:

   ```sh
   for d in "android/merged/cylsearch/src/main/res/drawable-*" "harmonyos/cylsearch/src/main/resources/*/media" \
     CrossPlatform/wechat-miniprogram-cylsearch/src/images; do
     hashes=$(git hash-object --no-filters $d/*.png)
     for f in Resources/CYLSearchViewController.bundle/*.png; do
       printf '%s\n' "$hashes" | grep -qx "$(git hash-object --no-filters "$f")" || echo "$d lacks $f"
     done
   done
   ```

   The mini program's `npm test` repeats it for that core (`test/core_resource_images.test.js`).

## Image resources: folder bundles (added 2026-11-19; moved here from `core.md` on 2026-11-30)

- New image files of a core live in a folder bundle, never in an asset catalog (user's prompt, verbatim:
  "请确保新增的图片资源文件在core代码仓库中均以文件夹形式管理，以iOS为例，图片资源文件均存放在.bundle的文件夹形式中"). On iOS: PNG files
  (@1x, @2x, @3x) in a `<Name>.bundle` folder under the core's resources, copied by the podspec and by `Package.swift`
  (`.copy`), and read through the core's resource lookup (as CYLTabBarController's `CYLAnimatedItem.bundle` and
  CollectionViewClassifyMenu's `CYLClassifyMenuImages.bundle`). Other platforms keep images in a resource folder of the
  same kind.
- Corrected 2026-11-30: the sentence "This repository's core has no image files today" was out of date. The iOS core
  ships the placeholder images in `Resources/CYLSearchViewController.bundle`; its search bar icons are still SF Symbols.
  The podspec copies the bundle; since 2026-12-02 the root `Package.swift` copies it too (`.copy`, read through `Bundle.module`), but SwiftPM resolution does not work yet (README, "Swift Package Manager").

## State (2026-11-30)

| Resource | iOS | Android | HarmonyOS | Mini program |
|:---|:---|:---|:---|:---|
| The 41 images of the iOS bundle | source | identical | identical | identical (added 2026-11-30) |
| Found by name (`imageNamed`) | yes | yes | TODO: system symbols only | yes (added 2026-11-30) |
| Magnifier and viewfinder camera | `CYLSearchMagnifier`, `CYLSearchCameraViewfinder` (added 2026-11-30) | default icons since 2026-12-09: `cyl_search_ic_search` and `cyl_search_ic_camera` are `<bitmap>` drawables of the copied PNGs (both seen on emulator-5558) | files copied; TODO: default icons (needs an API change, see below) | default icons since 2026-12-09: `images/search.svg`, `images/camera.svg` and the `.cyl-mask-search` mask use the paths of `scripts/search-icons/*.svg`, the drawings the PNGs come from (not seen in DevTools yet) |
| Mic, back and the other bar icons | SF Symbols (TODO: no artwork yet) | own or Material drawings | system symbols | own SVG drawings |

Done 2026-12-09 for Android and the mini program (the line "the other cores still draw their own magnifier and camera").
TODO (HarmonyOS): the core draws every icon with `SymbolGlyph`, and its public properties (`searchIcon`, `newSearchImage`,
`suggestionImage`, the named item images) are `sys.symbol` resources; a media PNG cannot go through `SymbolGlyph`. Using
the files needs an `Image` path beside the symbol path and properties that take either kind: an API change of its own,
then screenshots. TODO: the remaining search bar icons stay different until the iOS bundle has image files for them (rules 2 and 3; task log, "the
same search bar icon files on every platform"). HarmonyOS `imageNamed` does not return the bundle images it ships.
