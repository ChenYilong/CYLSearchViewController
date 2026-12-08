## 0.1.4

* The main library follows the package name: `lib/flutter_cylsearch.dart` is now `lib/cyl_search_view_controller.dart`
  (0.1.3 kept the old file and added a re-export; both are gone). Migration: replace
  `import 'package:cyl_search_view_controller/flutter_cylsearch.dart';` with
  `import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';`. Nothing else changes.

## 0.1.3

* Renamed on pub.dev: this package was `flutter_cylsearch` (0.1.2 and earlier, discontinued); from 0.1.3 it is
  `cyl_search_view_controller`, the snake_case of the pod name CYLSearchViewController, as every ChenYilong Flutter package.
  Migration: in `pubspec.yaml` replace `flutter_cylsearch: ^0.1.2` with `cyl_search_view_controller: ^0.1.3`, and
  `import 'package:flutter_cylsearch/flutter_cylsearch.dart';` with
  `import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';` (`.../flutter_cylsearch.dart` still works). Nothing else changes: the Dart API, the channels, the
  Android package and the plugin classes are the same. On iOS the Swift package, module and product are now
  `cyl_search_view_controller` / `cyl-search-view-controller`. Do not depend on both packages: they register the same native classes.

## 0.1.2

* Android: the plugin depends on `io.github.chenyilong:cylsearch:0.1.2` from Maven Central (was the source module), so an app
  needs no extra repository for the search core. The first version on pub.dev.

## 0.1.0

* Merge phase 5 (docs/qmui-search-controller.md): one implementation per concept, with the iOS names. `CYLSearchView` takes
  `scrimColor` (the native scrim; a tap ends the search), `noResultsText`, `resultMatchHighlightColor` (the match ignores case
  and diacritics), `onWillShow`, `onDidShow`, `onWillClose` (`onClose` is the did-close event), and its native launch area
  (the ClassifyMenu tag list with the recent searches, folded, fold control last) is used through `suggestions`,
  `showsSuggestionsForEmptyQuery` and `submitsOnSuggestionSelection`; a tapped tag submits. The controller has
  `setQuery(query, submit:)`. `CYLSearchBarView` has `leadingView` and `trailingAccessoryViews` (Flutter widgets in a row
  beside the native field: a platform view cannot host them). `launchViewBuilder` stays for content that is not tags.
  The Dart overlays for dimming, the empty view and the edge swipe are removed (native now); `dimmingColor`,
  `onUpdateResults`, `onWillPresent`, `onDidPresent`, `onWillDismiss`, `onDidDismiss`, `showEmptyView`, `hideEmptyView`,
  `isEmptyViewShowing` and the `...AccessoryView` names of the unreleased QMUI port are gone.

* Moved onto the merged CYLSearchBar core (iOS `Sources/CYLSearchBar`, Android `cylsearch`): `CYLSearchView` gains
  results (`results`, `onSelectResult`) and pull-to-refresh (`refreshEnabled`, `onRefresh`, and
  `CYLSearchViewWidgetController.beginRefreshing()` / `endRefreshing()` / `isRefreshing()` / `reloadResults()`);
  `CYLSearchBarView` gains `mode` (`CYLSearchBarMode.single` / `multiple`), `searches`, `onTextChange`,
  `onCompleteSearch`, `onRemoveSearch`, `onSelectSearch` and `CYLSearchBarWidgetController`. The iOS pod no longer
  declares CYLTableViewPlaceHolder: the placeholder and refresh come only through the core.

* `CYLTagListView`: CollectionViewClassifyMenu's native tag list as a widget, sized to its tags (the example's discover
  page uses it).

* First version: `CYLSearchView` (the native search page with list or tag suggestions and CYLTableViewPlaceHolder's empty
  results placeholder) and `CYLSearchBarView` (the native search bar) as platform views on iOS and Android; the views
  follow the app's theme brightness.
