# cyl_search_view_controller

```sh
flutter pub add cyl_search_view_controller
```

```dart
import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';
```

Named `flutter_cylsearch` up to 0.1.2 (discontinued); see CHANGELOG.md, 0.1.3, for the migration.

CYLSearchViewController for Flutter: the native search page and search bar of the CYLSearchBar core (iOS
`Sources/CYLSearchBar`, Android `cylsearch`), shown as platform views (`UiKitView` on iOS, hybrid composition on
Android). The widgets follow the core's classes: `CYLSearchView` (suggestions as a list or as tags from
CollectionViewClassifyMenu, results, pull-to-refresh, and CYLTableViewPlaceHolder's placeholder for a query without
results) and `CYLSearchBarView` (one field, or several searches side by side with `mode: CYLSearchBarMode.multiple`).
The plugin depends on no other search library; CYLTableViewPlaceHolder comes only through the core.

```dart
// The search page: push it as a full screen route, its bar takes the navigation bar's place.
CYLSearchView(
  suggestions: const ['Android', 'iOS', 'Kotlin', 'Swift'],
  suggestionStyle: CYLSearchSuggestionStyle.tags,
  showsEmptyResultsPlaceholder: true,
  onSubmitted: (query) {},
  onSuggestionSelected: (suggestion, index) {},
  onClose: () => Navigator.of(context).pop(),
);

// Results with pull to refresh: filter `results` yourself as the query changes.
final controller = CYLSearchViewWidgetController();
CYLSearchView(
  controller: controller,
  results: matches,
  refreshEnabled: true,
  onRefresh: () async {
    await reload();
    await controller.endRefreshing(); // on every completion path
  },
  onTextChanged: (query) => setState(() => matches = filter(query)),
  onSelectResult: (result, index) {},
);

// The search bar, inline (give it a height of about 48).
CYLSearchBarView(placeholder: 'Search', showsCancelButton: true, onTextChanged: (text) {});

// Several searches side by side (a height of about 56).
CYLSearchBarView(
  mode: CYLSearchBarMode.multiple,
  controller: barController, // beginNewSearch(), completeSearch(), addSearch(), selectSearch(), removeSearch()
  searches: const ['Swift', 'Kotlin'],
  onCompleteSearch: (text, index) {},
  onRemoveSearch: (index) {},
  onSelectSearch: (text, index) {},
  onTextChange: (text, index) {},
);
CYLTagListView(tags: const ['Swift', 'Kotlin'], onTagSelected: (index, title) {});
```

| Widget | Native view | Parameters (iOS names) | Events |
|:---|:---|:---|:---|
| `CYLSearchView` | `CYLSearchView` | `suggestions`, `suggestionStyle`, `placeholder`, `query`, `showsSuggestionsForEmptyQuery`, `submitsOnSuggestionSelection`, `showsEmptyResultsPlaceholder`, `emptyResultsScenario`, `results` (`resultsDataSource`), `refreshEnabled` (`refreshHandler`), `controller` (`beginRefreshing()`, `endRefreshing()`, `isRefreshing`, `reloadResults()`) | `onTextChanged`, `onSubmitted`, `onSuggestionSelected`, `onSelectResult`, `onRefresh`, `onClose` |
| `CYLSearchBarView` | `CYLSearchBarView` | `placeholder`, `text`, `showsCancelButton`, `fieldShadowOpacity`, `searchBarStyle`, `items`, `mode`, `searches`, `controller` (`beginNewSearch()`, `completeSearch()`, `addSearch(_:)`, `selectSearch(at:)`, `removeSearch(at:)`, `searches`, `selectedSearchIndex`) | `onTextChanged` (single), `onSubmitted`, `onCancel`, `onItemSelected`, `onTextChange`, `onCompleteSearch`, `onRemoveSearch`, `onSelectSearch` (multiple) |
| `CYLTagListView` | CollectionViewClassifyMenu's `CYLTagListView` (the tags of `suggestionsTagView`); takes the height its tags need | `tags` | `onTagSelected` |

The native views use the app's theme brightness (`Theme.of(context)`), whatever the system setting is.

## BottomSearchBar style

On iOS the style needs a release of the native library that contains the `CYLBottomSearchBar` component; none does yet,
so iOS shows the default search bar. The app must also add the component: the SwiftPM product `CYLBottomSearchBar`, or
the pod's `CYLSearchViewController/BottomBar` subspec (UNVERIFIED: not run with the app linking the component).

```dart
Scaffold(
  body: CYLSearchBarView.bottomSearchBar(placeholder: 'Search', onTextChanged: filter)
      .installAtBottom(scrollView: ListView(children: rows)),
)
```

`bottomFadeColor`, `restingGap`, `sideInset` and `coveredHeight` of `installAtBottom` change the fade and the room.
Above a `CYLTabBar`, take the last three from the optional package in `../flutter_cylsearch_bottombar`. See
`docs/bottom-search-bar.md` of the repository.

## Building

- Android: the plugin depends on `io.github.chenyilong:cyl-search-view-controller`; an app in this repository includes `../../android/merged`
  as a composite build that substitutes it (`example/android/settings.gradle.kts`). A composite build allows one
  Android Gradle plugin version, so `android/merged` and the app use AGP 8.11.1 and Kotlin 2.2.20 (Flutter 3.47's
  minimums).
- iOS: the example uses Swift Package Manager and has no Podfile (next section). An iOS build of the plugin from this
  repository needs Flutter 3.50 or later.

Tests: `flutter test` (the parameters and events of both widgets). Details and screenshots:
`docs/android-and-cross-platform.md`.

## Swift Package Manager (iOS, added 2026-12-04)

The plugin's iOS side has a `Package.swift`. An app that enables Flutter's Swift Package Manager support
(`flutter: config: enable-swift-package-manager: true` in its `pubspec.yaml`) needs no Podfile for this plugin. It takes the published
`CYLSearchViewController-Swift` (from 0.1.5) with no animation engine. The example in this folder uses Swift Package
Manager and has no Podfile.
