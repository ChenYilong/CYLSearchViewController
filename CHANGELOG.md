# Changelog

## Unreleased (`feat/harmonyos-parity`, pull request 11), compared with `master` at `55022ba`

### Android, HarmonyOS, WeChat mini program, Flutter, React Native

New in this release. `master` has no code for these platforms (no file under `android/`, `harmonyos/` or
`CrossPlatform/`), so no public API of theirs is removed, renamed or changed against `master`, and no migration is
needed.

| Platform | Package folder |
|:---|:---|
| Android | `android/merged/cylsearch` |
| HarmonyOS | `harmonyos/cylsearch` |
| WeChat mini program | `CrossPlatform/wechat-miniprogram-cylsearch` |
| Flutter | `CrossPlatform/flutter_cylsearch` |
| React Native | `CrossPlatform/react-native-cylsearch` |

### iOS

Not complete: row D1 of [the merge assessment](docs/merge-readiness-feat-harmonyos-parity.md), owned by the macOS
session. The comparison with `master` is not done. Known behavior changes so far:

- The default magnifier and the item names `search` and `camera` are now image files of the core's bundle
  (`CYLSearchMagnifier`, `CYLSearchCameraViewfinder`, the project's own drawings) instead of SF Symbols. As PNG
  templates they take the tint, but they do not follow symbol configurations or scale with the text size.
- `CYLSearchView` with a `scrimColor`: results, suggestions and placeholders now fill the view; before, the page was
  only as tall as them and the dimmed host showed below. The scrim shows only when there is nothing to show.
