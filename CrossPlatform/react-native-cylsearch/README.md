# cyl-search-view-controller-react-native

The npm name follows the iOS pod name (2026-12-08); the package was never published as `react-native-cylsearch`.

CYLSearchViewController (iOS) and its Android port as React Native Fabric components

## Installation


```sh
npm install cyl-search-view-controller-react-native
```


## Usage

The components follow the classes of the native search core (`CYLSearchBar`: iOS `Sources/CYLSearchBar`, Android
`com.cyl.search`, see `docs/search-core-merge.md` in the repository):

| Component | Native class | Main props and events |
| :--- | :--- | :--- |
| `CYLSearchBarView` | `CYLSearchBarView` | `placeholder`, `text`, `items`, `mode` (`single` or `multiple`), `searches`, `onTextChange` (text, index), `onSubmit`, `onCompleteSearch`, `onRemoveSearch`, `onSelectSearch` |
| `CYLSearchView` | `CYLSearchView` | `suggestions`, `suggestionStyle`, `results` (shown through the core's `resultsDataSource`), `onSelectResult`, `refreshEnabled`, `refreshing`, `onRefresh`, `onClose` |
| `CYLTagListView` | CollectionViewClassifyMenu `CYLTagListView` | `tags`, `foldControlPosition`, `onTagSelect` |

```tsx
import { CYLSearchBarView, CYLSearchView } from 'cyl-search-view-controller-react-native';

<CYLSearchBarView style={{ height: 52 }} mode="multiple" searches={['Swift']} onCompleteSearch={(e) => {}} />

<CYLSearchView
  style={{ flex: 1 }}
  results={results}
  onTextChange={(e) => setQuery(e.nativeEvent.text)}
  refreshEnabled
  refreshing={refreshing}
  onRefresh={() => {
    setRefreshing(true);
    reload().finally(() => setRefreshing(false));
  }}
  onClose={goBack}
/>
```

The empty-results placeholder and the pull-to-refresh header come from CYLTableViewPlaceHolder through the core; the
package depends on no other search library.

## BottomSearchBar style

On iOS the style is an optional part of the native library: add `pod 'CYLSearchViewController/BottomBar'` to the app's
Podfile and run `pod install` (this package's podspec brings `Core` only). The `BottomBar` subspec comes with the release after 1.101.2. The component
needs CYLTabBarController 1.100 or later, which the CocoaPods trunk does not have: name it by `:git` and `:tag`, as
[the install section](../../docs/bottom-search-bar.md#install-the-optional-cylbottomsearchbar-component) shows. Without it
the default search bar shows.
A `flatDesign` tab bar also needs `pod 'CYLTabBarController/CYLFlatDesignTabBar'` from the same `:git` and `:tag` (it brings Lottie); without it iOS 26 and later draw the default glass bar, which the flat room does not fit.

```tsx
CYLSearchBarView.installAtBottom(
  CYLSearchBarView.bottomSearchBar({ placeholder: 'Search' }),
  <FlatList data={rows} renderItem={renderRow} />,
  cylBottomSearchBarRoom(tabBarStyle, safeAreaBottom) // above a CYLTabBar
)
```

`cylBottomSearchBarRoom` comes from `cyl-search-view-controller-react-native/bottom-tab-bar`; on a page without a tab bar pass
`cylBottomSearchBarRoom(undefined, safeAreaBottom)` instead of leaving the options out, else the bar lies behind
three-button navigation. `bottomFadeColor` is one of the options. An edge-to-edge app needs React Native 0.86 or later: below it the bar
overlaps the keyboard by the status bar's height. See `docs/bottom-search-bar.md` of the repository.

## Building the example on Windows

- Clone to a short path (for example `C:
s`) or enable long paths (`LongPathsEnabled`): the Android build
  compiles native code under `node_modules` with CMake and ninja, whose object paths pass 260 characters from a deep
  folder (`Filename longer than 260 characters`). A junction does not help, it resolves to the long path.
- The Android SDK path must have no spaces (CMake would call the short `CLANG_~1.EXE`), and `JAVA_HOME` must be a JDK 17
  (React Native does not support 21).
- After the pinned CYLTabBarController commit changes, delete `vendor/CYLTabBarController/CrossPlatform/react-native-cyltabbar/android/build`
  (the path is long: prefix it with `\\?\` for `Remove-Item -LiteralPath <path> -Recurse`): stale classes there fail the build with
  "Cannot access ...: it is internal in file" and unresolved references.

## Contributing

- [Development workflow](CONTRIBUTING.md#development-workflow)
- [Sending a pull request](CONTRIBUTING.md#sending-a-pull-request)
- [Code of conduct](CODE_OF_CONDUCT.md)

## License

MIT

---

Made with [create-react-native-library](https://github.com/callstack/react-native-builder-bob)
