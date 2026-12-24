import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Curves, Theme;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'cyl_search_resources.dart';
import 'cyl_search_web_support.dart';

/// How the suggestions are shown under the search bar (iOS `CYLSearchSuggestionStyle`).
enum CYLSearchSuggestionStyle {
  /// One suggestion per row with its icon.
  list,

  /// Tags that wrap like words (CollectionViewClassifyMenu's tag list).
  tags,
}

/// Where a pull to refresh may start (iOS and Android `CYLRefreshTriggerMode`).
enum CYLRefreshTriggerMode {
  /// Also a drag that started below the top of the list and reaches it.
  anywhere,

  /// Only a drag that started at the top.
  onEdge,
}

/// What a [CYLSearchBarView] holds (iOS and Android `CYLSearchBarMode`).
enum CYLSearchBarMode {
  /// One search field (the default).
  single,

  /// Several searches side by side: the new search button starts one, and a completed search becomes an entry of
  /// `searches`, with an indicator under the selected one and a remove button on it.
  multiple,
}

/// The CYLTableViewPlaceHolder scenario of the empty results placeholder (iOS `CYLPlaceholderScenario`).
enum CYLPlaceholderScenario {
  /// Nothing to show: an illustration and "Nothing here yet".
  noContent,

  /// A search found nothing: an icon, "No matching results" and a hint.
  noSearchResults,
}

/// Where the search page caches submitted queries for its suggestion list (iOS `CYLSearchSuggestionCachePolicy`).
enum CYLSearchSuggestionCachePolicy {
  /// No cache: the list shows only the suggestions.
  none,

  /// A local SQLite database (the default).
  database,

  /// `NSUserDefaults` on iOS, `SharedPreferences` on Android.
  userDefaults,

  /// A JSON file in the app's sandbox.
  sandboxFile,
}

/// Where a tag list's fold control is (CollectionViewClassifyMenu's `CYLMenuFoldControlPosition`).
enum CYLTagFoldControlPosition {
  /// No control: every tag shows.
  none,

  /// A chevron as the last tag (the default).
  inline,

  /// Under the tags.
  bottom,

  /// At the top trailing corner.
  topTrailing,

  /// At the top leading corner.
  topLeading,
}

/// [CYLTagListView.titleMaxLines]: one line, the default; a title too wide for its tag is truncated.
const int cylTagTitleSingleLine = 1;

/// [CYLTagListView.titleMaxLines]: no limit, a title wraps onto as many lines as it needs.
const int cylTagTitleUnlimited = 0;

/// What a tag list's fold control shows (CollectionViewClassifyMenu's `CYLMenuFoldControlContent`).
enum CYLTagFoldControlContent {
  /// An icon and a title.
  iconAndTitle,

  /// A title.
  title,

  /// An icon (the default).
  icon,
}

/// Whether taps on a tag list select tags (CollectionViewClassifyMenu's `CYLMenuSelectionMode`).
enum CYLTagSelectionMode {
  /// Taps report the tag and select nothing (the default).
  none,

  /// Taps select and deselect tags.
  multiple,
}

/// The image of a [CYLPlaceholderView] (CYLTableViewPlaceHolder's `CYLPlaceholderStyle`).
enum CYLPlaceholderStyle {
  /// An empty tray.
  empty,

  /// A magnifier with a cross.
  noResults,

  /// A person with a slash (no contacts).
  personOff,
}

/// How a long suggestion is cut (iOS `NSLineBreakMode`, Android `CYLLineBreakMode`).
enum CYLLineBreakMode {
  /// The whole text on several lines, wrapped at word boundaries.
  wordWrapping,

  /// The whole text on several lines, wrapped at any character.
  charWrapping,

  /// One line, cut off at the edge.
  clipping,

  /// One line with an ellipsis at the start.
  truncatingHead,

  /// One line with an ellipsis at the end.
  truncatingTail,

  /// One line with an ellipsis in the middle.
  truncatingMiddle,
}

/// The view types the platform side registers.
@visibleForTesting
class CYLSearchViewTypes {
  CYLSearchViewTypes._();

  /// The native search page (iOS `CYLSearchView`, Android `com.cyl.search.CYLSearchView`).
  static const String searchView = 'cyl_search/search_view';

  /// The native search bar (iOS and Android `CYLSearchBarView`).
  static const String searchBarView = 'cyl_search/search_bar_view';

  /// The native tag list (CollectionViewClassifyMenu's `CYLTagListView`, the tags of `suggestionsTagView`).
  static const String tagListView = 'cyl_search/tag_list_view';

  /// CYLTableViewPlaceHolder's `CYLPlaceholderView`.
  static const String placeholderView = 'cyl_search/placeholder_view';

  /// The channel of the platform view with `id`.
  static String channel(int id) => 'cyl_search/view_$id';
}

/// Sends calls to the native view of one widget; calls made before the view exists do nothing.
abstract class _CYLPlatformViewController {
  MethodChannel? _channel;

  /// Connects the controller to the channel of its widget's native view, or disconnects it (null).
  @visibleForTesting
  void attach(MethodChannel? channel) => _channel = channel;

  /// True while a native view is connected.
  bool get isAttached => _channel != null;

  Future<T?> _invoke<T>(String method, [Object? arguments]) async {
    final channel = _channel;
    if (channel == null) return null;
    return channel.invokeMethod<T>(method, arguments);
  }

  // For the members that are Android only so far: where the native view lacks one, the call does nothing and answers
  // null.
  Future<T?> _invokeIfSupported<T>(String method, [Object? arguments]) async {
    try {
      return await _invoke<T>(method, arguments);
    } on MissingPluginException {
      return null;
    }
  }
}

/// Drives a [CYLSearchView] from code (iOS and Android `CYLSearchView` methods): the refresh of its results and their
/// reload. Pass it as [CYLSearchView.controller]; one controller serves one search view at a time.
class CYLSearchViewWidgetController extends _CYLPlatformViewController with ChangeNotifier {
  bool _isActive = true;

  void _setActiveState(bool active) {
    if (_isActive == active) return;
    _isActive = active;
    notifyListeners();
  }

  /// Whether the search is active, that is open (iOS `isActive`, Android `isActive`): true from the moment the page opens
  /// until a Cancel, the back arrow or [setActive] closes it. Listen to this controller to follow it.
  bool get isActive => _isActive;

  /// Opens or closes the search from code (iOS `setActive(_:animated:)`, Android `setActive`). Closing ends with
  /// [CYLSearchView.onClose] (pop the route there); opening again shows the page as it was.
  Future<void> setActive(bool active, {bool animated = true}) async {
    await _invoke<void>('setActive', <String, Object?>{'active': active, 'animated': animated});
  }

  /// Sets the query and, with [submit], submits it (iOS `setQuery(_:submit:)`, Android `setQuery`): the results follow
  /// through [CYLSearchView.onTextChanged], and a submit goes into the history and [CYLSearchView.onSubmitted]. A tapped
  /// recent tag does this natively (with [CYLSearchView.submitsOnSuggestionSelection]); call it for a query of your own.
  Future<void> setQuery(String? query, {bool submit = false}) =>
      _invoke<void>('setQuery', <String, Object?>{'query': query, 'submit': submit});

  /// The submitted queries kept in the search page's cache, newest first (iOS `historyStore.cachedQueries()`); empty with
  /// [CYLSearchSuggestionCachePolicy.none].
  Future<List<String>> history() async =>
      (await _invoke<List<Object?>>('history'))?.whereType<String>().toList() ?? const <String>[];

  /// Clears that cache (iOS `historyStore.removeAllQueries()`); [CYLSearchView.onHistoryChanged] reports the empty list.
  Future<void> clearHistory() => _invoke<void>('clearHistory');

  /// Adds [query] at the front of that cache, as a submit does (iOS `historyStore.addQuery(_:)`). Android only so far.
  Future<void> addQuery(String query) async => _invokeIfSupported<void>('addQuery', query);

  /// Removes [query] from that cache (iOS `historyStore.removeQuery(_:)`). Android only so far.
  Future<void> removeQuery(String query) async => _invokeIfSupported<void>('removeQuery', query);

  /// Starts the refresh of the results, as a pull would; the native view then calls [CYLSearchView.onRefresh] (iOS and
  /// Android `beginRefreshing()`).
  Future<void> beginRefreshing() => _invoke<void>('beginRefreshing');

  /// Stops the refresh of the results (iOS and Android `endRefreshing()`). Call it on every completion path of
  /// [CYLSearchView.onRefresh].
  Future<void> endRefreshing() => _invoke<void>('endRefreshing');

  /// Whether the results refresh (iOS and Android `isRefreshing`); false before the native view exists.
  Future<bool> isRefreshing() async => await _invoke<bool>('isRefreshing') ?? false;

  /// Queries the results again for the current query and reloads their list (iOS and Android `reloadResults()`). A new
  /// [CYLSearchView.results] list reloads them already.
  Future<void> reloadResults() => _invoke<void>('reloadResults');

  // The members below are Android only so far: where the native view lacks one, the call does nothing and answers its
  // empty value.

  VoidCallback? _emptyViewAction;

  Future<Map<Object?, Object?>> _state() async =>
      await _invokeIfSupported<Map<Object?, Object?>>('state') ?? const <Object?, Object?>{};

  /// Lists the suggestions that match the current query (iOS `showSuggestions()`).
  Future<void> showSuggestions() => _invokeIfSupported<void>('showSuggestions');

  /// Hides the suggestions (iOS `dismissSuggestions()`).
  Future<void> dismissSuggestions() => _invokeIfSupported<void>('dismissSuggestions');

  /// The suggestions that match the current query, in their original order (iOS `filteredSuggestions`).
  Future<List<String>> filteredSuggestions() async =>
      ((await _state())['filteredSuggestions'] as List<Object?>?)?.whereType<String>().toList() ?? const <String>[];

  /// The bottom edge of the search field in the native view, in logical pixels (iOS `searchBarMaxY`); 0 before the view
  /// exists.
  Future<double> searchBarMaxY() async => ((await _state())['searchBarMaxY'] as num?)?.toDouble() ?? 0;

  /// Whether the placeholder of [showEmptyView] is on screen (iOS `isEmptyViewShowing`).
  Future<bool> isEmptyViewShowing() async => (await _state())['isEmptyViewShowing'] == true;

  /// Whether anything is listed under the bar: results, suggestions or a placeholder (iOS and Android `listsContent`);
  /// false while the page is only the search bar. True where the native view does not answer.
  Future<bool> listsContent() async => (await _state())['listsContent'] != false;

  /// Shows CYLTableViewPlaceHolder's placeholder under the bar, over the results (iOS `showEmptyView`): the one of
  /// [scenario], else one with [text], [detailText] and a button titled [buttonTitle] that calls [buttonAction]. Nothing
  /// happens while the query is empty.
  Future<void> showEmptyView({
    String? text,
    String? detailText,
    String? buttonTitle,
    VoidCallback? buttonAction,
    CYLPlaceholderScenario? scenario,
  }) {
    _emptyViewAction = buttonAction;
    return _invokeIfSupported<void>('showEmptyView', <String, Object?>{
      'text': text,
      'detailText': detailText,
      'buttonTitle': buttonTitle,
      'scenario': scenario?.name,
    });
  }

  /// Removes the placeholder of [showEmptyView] (iOS `hideEmptyView()`).
  Future<void> hideEmptyView() => _invokeIfSupported<void>('hideEmptyView');
}

/// Drives a [CYLSearchBarView] in [CYLSearchBarMode.multiple] from code (iOS and Android `CYLSearchBarView`). Pass it as
/// [CYLSearchBarView.controller]; one controller serves one search bar at a time.
class CYLSearchBarWidgetController extends _CYLPlatformViewController with ChangeNotifier {
  bool _disposed = false;

  // Listeners hear of a native view that came or went (a page load coordinator hands the address over again then). In a
  // microtask: widgets attach and detach while they build or are disposed, where a listener must not rebuild.
  /// Counts the native views this controller was given, for the package's page load coordinator.
  int get viewGeneration => _viewGeneration;
  int _viewGeneration = 0;

  @override
  void attach(MethodChannel? channel) {
    if (channel != null) _viewGeneration++;
    super.attach(channel);
    scheduleMicrotask(() {
      if (!_disposed) notifyListeners();
    });
  }

  bool? _showsLeadingView;
  bool? _showsTrailingAccessoryViews;
  bool _animatesAccessoryViews = false;

  /// Shows or hides Cancel, with an animation when [animated] is true (iOS `setShowsCancelButton(_:animated:)`, Android
  /// `setShowsCancelButton`). The last call decides: two quick calls end in the state of the second.
  Future<void> setShowsCancelButton(bool shows, {bool animated = true}) =>
      _invoke<void>('setShowsCancelButton', <String, Object?>{'shows': shows, 'animated': animated});

  /// Focuses the field and raises the keyboard (iOS and Android `showKeyboard()`).
  Future<void> showKeyboard() => _invoke<void>('showKeyboard');

  /// Plays the animation of the item at [index] of [CYLSearchBarView.items] again from the start (iOS and Android
  /// `CYLSearchBarItem.restartAnimation()`); nothing happens for an item without [CYLSearchBarItem.animationURL].
  Future<void> restartItemAnimation(int index) => _invoke<void>('restartItemAnimation', <String, Object?>{'index': index});

  // The members below are Android only so far: where the native view lacks one, the call does nothing and answers null
  // or false.

  /// What the native bar shows now; null before the native view exists.
  Future<CYLSearchBarState?> state() async {
    final map = await _invokeIfSupported<Map<Object?, Object?>>('state');
    return map == null
        ? null
        : CYLSearchBarState(
            selectedIndex: map['selectedIndex'] as int? ?? -1,
            selectedSearchIndex: map['selectedSearchIndex'] as int? ?? -1,
            isEditingNewSearch: map['isEditingNewSearch'] == true,
            isBackButtonShown: map['isBackButtonShown'] == true,
            backButtonProgress: (map['backButtonProgress'] as num?)?.toDouble() ?? 0,
            isEmbeddedInNavigationBar: map['isEmbeddedInNavigationBar'] == true,
          );
  }

  /// Sets the text; with [submit], a text that is not empty is submitted as if the search key were tapped (iOS
  /// `setText(_:submit:)`). Android and iOS.
  Future<void> setText(String text, {bool submit = false}) =>
      _invokeIfSupported<void>('setText', <String, Object?>{'text': text, 'submit': submit});

  /// Submits the current text (iOS `submit()`). False when the text is empty, or while
  /// [CYLSearchBarView.shouldSubmitText] is still to answer.
  Future<bool> submit() async => await _invokeIfSupported<bool>('submit') ?? false;

  /// What a tap on the field of a first-level bar does (iOS `performFirstLevelTap()`).
  Future<void> performFirstLevelTap() => _invokeIfSupported<void>('performFirstLevelTap');

  /// Takes the back button before the field out (iOS `hideBackButton(animated:)`).
  Future<void> hideBackButton({bool animated = true}) =>
      _invokeIfSupported<void>('hideBackButton', <String, Object?>{'animated': animated});

  /// Ends editing and hides the keyboard (iOS `hideKeyboard()`).
  Future<void> hideKeyboard() => _invokeIfSupported<void>('hideKeyboard');

  /// The engines the app loaded, among [CYLSearchIconEngines.all] (iOS and Android `availableSearchIconEngines`); empty
  /// without a native view.
  Future<List<String>> availableSearchIconEngines() async =>
      (await _invokeIfSupported<List<Object?>>('availableSearchIconEngines'))?.whereType<String>().toList() ?? <String>[];

  /// The engine the icon plays with now ([CYLSearchBarView.preferredSearchIconEngine], or the only one loaded), null
  /// when none plays it (iOS and Android `resolvedSearchIconEngine`).
  Future<String?> resolvedSearchIconEngine() => _invokeIfSupported<String>('resolvedSearchIconEngine');

  /// The address the bar's text stands for (iOS and Android `submittedAddress`): a web address completed, any other
  /// text searched with [CYLSearchBarView.searchEngineURLTemplate]; empty when the field is empty.
  Future<String> submittedAddress() async => await _invokeIfSupported<String>('submittedAddress') ?? '';

  CYLSearchPageLoadState? _boundLoadState;
  Object? _loadStateObserver;

  @override
  void dispose() {
    _disposed = true;
    bindLoadState(null);
    super.dispose();
  }

  /// Makes the search icon follow [state]: its progress while a page loads, at rest in every other phase (iOS and Android
  /// `bindLoadState`). Null unbinds the bar. A state can have other observers ([CYLSearchPageLoadState.addChangeObserver]).
  /// For the progress bar along the page, wrap the page in a [CYLSearchLoadProgressHUD] with the same state (iOS
  /// `bindLoadState(_:hudContainer:)`).
  void bindLoadState(CYLSearchPageLoadState? state) {
    final old = _boundLoadState;
    final token = _loadStateObserver;
    if (old != null && token != null) old.removeChangeObserver(token);
    _loadStateObserver = null;
    _boundLoadState = state;
    if (state == null) {
      _invokeIfSupported<void>('setSearchIconLoadProgress', <String, Object?>{'progress': 0.0});
      return;
    }
    void follow(CYLSearchPageLoadState current) => _invokeIfSupported<void>('setSearchIconLoadProgress', <String, Object?>{
          'progress': current.phase == CYLSearchPageLoadPhase.loading ? current.progress : 0.0,
        });
    _loadStateObserver = state.addChangeObserver(follow);
    follow(state);
  }

  /// Opens or closes the field of an iconified bar (iOS `setIconified(_:animated:)`).
  Future<void> setIconified(bool iconified, {bool animated = true}) =>
      _invokeIfSupported<void>('setIconified', <String, Object?>{'iconified': iconified, 'animated': animated});

  /// Does what a tap on the back arrow does (iOS and Android `goBack()`): with [CYLSearchBarView.embedsInNavigationBar] a
  /// shown arrow slides out first, then [CYLSearchBarView.onBackPressed] is called; otherwise the navigation button's
  /// tap, [CYLSearchBarView.onNavigationButtonTap].
  Future<void> goBack() => _invokeIfSupported<void>('goBack');

  /// What the keyboard's search key does (iOS and Android `submitFromKeyboard()`): [submit], and on an
  /// [CYLSearchBarView.editingBar] the editing submit ([CYLSearchBarView.onEditingSubmitted]).
  Future<void> submitFromKeyboard() => _invokeIfSupported<void>('submitFromKeyboard');

  /// Shows or hides [CYLSearchBarView.leadingView], with an animation when [animated] is true (iOS
  /// `setShowsLeadingView(_:animated:)`). The last call decides.
  void setShowsLeadingView(bool shows, {bool animated = true}) {
    _showsLeadingView = shows;
    _animatesAccessoryViews = animated;
    notifyListeners();
  }

  /// Shows or hides [CYLSearchBarView.trailingAccessoryViews], with an animation when [animated] is true (iOS
  /// `setShowsTrailingAccessoryViews(_:animated:)`). The last call decides.
  void setShowsTrailingAccessoryViews(bool shows, {bool animated = true}) {
    _showsTrailingAccessoryViews = shows;
    _animatesAccessoryViews = animated;
    notifyListeners();
  }

  /// Starts a new search and shows the keyboard (`beginNewSearch()`).
  Future<void> beginNewSearch() => _invoke<void>('beginNewSearch');

  /// Completes the search being typed (`completeSearch()`): it becomes the selected search, or is dropped when it is
  /// too short.
  Future<void> completeSearch() => _invoke<void>('completeSearch');

  /// Adds a completed search without typing it, and selects it (`addSearch(_:)`).
  Future<void> addSearch(String text) => _invoke<void>('addSearch', <String, Object?>{'text': text});

  /// Selects a search, like a tap on it (`selectSearch(at:)`).
  Future<void> selectSearch(int index) => _invoke<void>('selectSearch', <String, Object?>{'index': index});

  /// Removes a search, like a tap on its remove button (`removeSearch(at:)`).
  Future<void> removeSearch(int index) => _invoke<void>('removeSearch', <String, Object?>{'index': index});

  /// The texts of the searches, completed searches first, then the one being typed (`searches`).
  Future<List<String>> searches() async =>
      (await _invoke<List<Object?>>('searches'))?.whereType<String>().toList() ?? const <String>[];

  /// The index of the selected search, or -1 when none is selected (`selectedSearchIndex`; iOS `NSNotFound`).
  Future<int> selectedSearchIndex() async => await _invoke<int>('selectedSearchIndex') ?? -1;
}

/// The recognizers the tag list's platform view joins the gesture arena with. A platform view without one gets its touches only
/// after the arena is decided, and an ancestor scroll view wins every vertical drag, so the native list never saw a long press.
/// With a long press recognizer, a finger that stays still for the long press time wins the pointer for the native list (its drag
/// starts, the held touches reach it) and the scroll view does not scroll with it; a swipe that began earlier scrolls as usual.
Set<Factory<OneSequenceGestureRecognizer>> _tagListGestureRecognizers() => <Factory<OneSequenceGestureRecognizer>>{
      Factory<LongPressGestureRecognizer>(LongPressGestureRecognizer.new),
    };

/// Replaces the native view of every widget of this library, so widget tests can run the Dart side (overlays, callbacks)
/// without a platform view: the builder gets the view type and the creation parameters, and calls `onCreated(id)` as
/// the engine would, after which native events reach the widget on the channel `CYLSearchViewTypes.channel(id)`.
@visibleForTesting
Widget Function(String viewType, Map<String, Object?> creationParams, void Function(int id) onCreated)? cylPlatformViewOverride;

Widget _platformView(
  String viewType,
  Map<String, Object?> creationParams,
  void Function(int id) onCreated, {
  Set<Factory<OneSequenceGestureRecognizer>>? gestureRecognizers,
}) {
  final override = cylPlatformViewOverride;
  if (override != null) return override(viewType, creationParams, onCreated);
  const codec = StandardMessageCodec();
  switch (defaultTargetPlatform) {
    case TargetPlatform.iOS:
      return UiKitView(
        viewType: viewType,
        creationParams: creationParams,
        creationParamsCodec: codec,
        onPlatformViewCreated: onCreated,
        gestureRecognizers: gestureRecognizers,
      );
    case TargetPlatform.android:
      // Hybrid composition: the native view is in the Android view hierarchy, so its keyboard, focus and text
      // selection behave as in a native app.
      return PlatformViewLink(
        viewType: viewType,
        surfaceFactory: (context, controller) => AndroidViewSurface(
          controller: controller as AndroidViewController,
          gestureRecognizers: gestureRecognizers ?? const <Factory<OneSequenceGestureRecognizer>>{},
          hitTestBehavior: PlatformViewHitTestBehavior.opaque,
        ),
        onCreatePlatformView: (params) {
          final controller = PlatformViewsService.initExpensiveAndroidView(
            id: params.id,
            viewType: viewType,
            layoutDirection: TextDirection.ltr,
            creationParams: creationParams,
            creationParamsCodec: codec,
            onFocus: () => params.onFocusChanged(true),
          );
          controller.addOnPlatformViewCreatedListener(params.onPlatformViewCreated);
          controller.addOnPlatformViewCreatedListener(onCreated);
          controller.create();
          return controller;
        },
      );
    default:
      return Center(child: Text('$viewType is not available on $defaultTargetPlatform'));
  }
}

/// The search page of CYLSearchViewController (iOS `CYLSearchView`, Android `CYLSearchView`) as a widget: its native
/// search bar at the top of the safe area, the suggestions filtered as the user types (a list or tags), and
/// CYLTableViewPlaceHolder's placeholder for a query without results. With [results] it lists your results instead of
/// the suggestions while the query is not empty, with an optional pull-to-refresh ([refreshEnabled], [onRefresh]). It
/// is open while it is shown; push it as a full screen route so its bar takes the place of the navigation bar, and pop
/// the route in [onClose].
class CYLSearchView extends StatefulWidget {
  /// Creates the search page.
  const CYLSearchView({
    super.key,
    this.controller,
    this.results,
    this.onSelectResult,
    this.refreshEnabled = false,
    this.onRefresh,
    this.refreshTriggerMode = CYLRefreshTriggerMode.anywhere,
    this.suggestions = const <String>[],
    this.suggestionStyle = CYLSearchSuggestionStyle.tags,
    this.placeholder,
    this.query,
    this.showsSuggestionsForEmptyQuery = false,
    this.submitsOnSuggestionSelection = false,
    this.showsEmptyResultsPlaceholder = false,
    this.showsCopiedTextTag = false,
    this.emptyResultsScenario = CYLPlaceholderScenario.noSearchResults,
    this.suggestionCachePolicy = CYLSearchSuggestionCachePolicy.database,
    this.suggestionCacheName = 'CYLSearchView',
    this.suggestionCache,
    this.focusesSearchFieldOnShow = true,
    this.showsSuggestionCacheHeader = true,
    this.suggestionsFoldControlPosition = CYLTagFoldControlPosition.inline,
    this.suggestionsFoldControlContent = CYLTagFoldControlContent.icon,
    this.suggestionsFoldedRowCount = 2,
    this.onTextChanged,
    this.onSubmitted,
    this.onSuggestionSelected,
    this.onClose,
    this.launchViewBuilder,
    this.scrimColor,
    this.supportsSwipeToDismissSearch = false,
    this.highlightsResultMatches = false,
    this.resultMatchHighlightColor,
    this.noResultsText,
    this.onWillShow,
    this.onDidShow,
    this.onWillClose,
    this.onHistoryChanged,
    this.resultsHeaderTitleProvider,
    this.resultsHeaderTextColor,
    this.dividerColor,
    this.contentView,
    this.suggestionFilter,
    this.suggestionImage,
    this.suggestionImageTintColor,
    this.suggestionBackgroundColor,
    this.suggestionTextColor,
    this.suggestionLineBreakMode,
    this.suggestionCacheFooterTitle,
    this.showsEmptySuggestionsPlaceholder,
    this.emptySuggestionsScenario,
    this.animationDuration,
    this.closesOnSubmit,
    this.clearsQueryOnClose,
    this.backgroundColor,
    this.showsSuggestionsLaunchView,
    this.alwaysShowsSearchResultsController,
    this.showsVoiceButton,
    this.onWillShowEmptyView,
    this.onFocusChanged,
    this.onVoiceButtonTap,
    this.onNavigationButtonTap,
    this.showsHistoryAndSuggestionsLaunchView = false,
    this.suggestionsSectionTitle,
    this.showsLaunchViewUntilTextChanges = false,
    this.urlFieldInput = false,
    this.selectsAllOnFocus,
    this.isURLField,
  });

  // The values below are null by default, which keeps the native view's own. The Android view applies them; the iOS view
  // does not yet.

  /// What the header above the results says for a query (iOS `resultsHeaderTitleProvider`); null for a query shows no
  /// header. It is asked in Dart as the query changes, so the header follows the text by one message.
  final String? Function(String query)? resultsHeaderTitleProvider;

  /// The color of the results header text (iOS `resultsHeaderTextColor`).
  final Color? resultsHeaderTextColor;

  /// The color of the divider under the bar (iOS `dividerColor`); transparent hides it.
  final Color? dividerColor;

  /// A widget of yours under the bar while the native page lists nothing there (iOS `contentView`, which sits behind the
  /// suggestions: it shows where nothing covers it).
  final WidgetBuilder? contentView;

  /// Whether a suggestion matches the query (iOS `suggestionFilter`), in place of the native "contains" test. It runs in
  /// Dart over [suggestions] and the submitted queries as the query changes, so the list follows the text by one message.
  /// An empty query lists as without it.
  final bool Function(String suggestion, String query)? suggestionFilter;

  /// An asset for the icon before each suggestion (iOS `suggestionImage`); "" shows none.
  final String? suggestionImage;

  /// The tint of that icon (iOS `suggestionImageTintColor`).
  final Color? suggestionImageTintColor;

  /// The background of the suggestion rows (iOS `suggestionBackgroundColor`).
  final Color? suggestionBackgroundColor;

  /// The color of the suggestion text (iOS `suggestionTextColor`).
  final Color? suggestionTextColor;

  /// How a long suggestion is cut (iOS `suggestionLineBreakMode`).
  final CYLLineBreakMode? suggestionLineBreakMode;

  /// A text button under the cached queries that clears them (iOS `suggestionCacheFooterTitle`).
  final String? suggestionCacheFooterTitle;

  /// Whether a placeholder shows while the query is empty and nothing is cached (iOS
  /// `showsEmptySuggestionsPlaceholder`).
  final bool? showsEmptySuggestionsPlaceholder;

  /// The scenario of that placeholder (iOS `emptySuggestionsScenario`).
  final CYLPlaceholderScenario? emptySuggestionsScenario;

  /// The length of the open and close animations in seconds (iOS `animationDuration`).
  final double? animationDuration;

  /// Closes the search after a submitted query (iOS `closesOnSubmit`). In this package the page stays open by default.
  final bool? closesOnSubmit;

  /// Clears the query when the search closes and reports the empty text to [onTextChanged] (iOS and Android
  /// `clearsQueryOnClose`). Null keeps the native default, false.
  final bool? clearsQueryOnClose;

  /// The page background (iOS `backgroundColor`).
  final Color? backgroundColor;

  /// Makes the built-in launch view the launch view (iOS `showsSuggestionsLaunchView`): the history, else
  /// [suggestions], as folded tags while the query is empty.
  final bool? showsSuggestionsLaunchView;

  /// Lists [results] even while the query is empty (iOS `alwaysShowsSearchResultsController`).
  final bool? alwaysShowsSearchResultsController;

  /// Shows the voice button in the search bar (iOS `searchBarView.showsVoiceButton`); see [onVoiceButtonTap].
  final bool? showsVoiceButton;

  /// A placeholder of [CYLSearchViewWidgetController.showEmptyView] is about to show (iOS
  /// `searchController(_:willShowEmptyView:)`). It reports only: the native view cannot be styled from Dart.
  final VoidCallback? onWillShowEmptyView;

  /// The field started or stopped editing (iOS `searchView(_:didChangeFocus:)`).
  final ValueChanged<bool>? onFocusChanged;

  /// The voice button was tapped (iOS `searchViewVoiceButtonClicked(_:)`): recognize speech, then call
  /// [CYLSearchViewWidgetController.setQuery].
  final VoidCallback? onVoiceButtonTap;

  /// The back arrow was tapped (iOS `searchViewNavigationButtonClicked(_:)`). With it the search stays open: close it
  /// yourself. Without it the tap closes the search.
  final VoidCallback? onNavigationButtonTap;

  /// Whether the built-in launch view lists the history and [suggestions] together, as the two sections of one tag list
  /// (Android `showsHistoryAndSuggestionsLaunchView`): the submitted queries, newest first, under "Recent searches" with
  /// the list's clear button, then [suggestions] under [suggestionsSectionTitle]. A section with nothing to list is left
  /// out; a tapped tag is a selected suggestion ([onSuggestionSelected], [submitsOnSuggestionSelection]). It replaces
  /// [showsSuggestionsLaunchView], so set only one of the two. False by default. Android and iOS.
  final bool showsHistoryAndSuggestionsLaunchView;

  /// The title of the suggestions section of that launch view (Android `suggestionsSectionTitle`). Null (the default)
  /// is the localized "Popular searches". Android and iOS.
  final String? suggestionsSectionTitle;

  /// Whether a launch view also shows while the field has text, until the person changes that text (Android
  /// `showsLaunchViewUntilTextChanges`): the page can open with [query] in the field, selected when [selectsAllOnFocus]
  /// is on, over the launch view. False by default: a launch view shows only while the query is empty. Android and
  /// iOS.
  final bool showsLaunchViewUntilTextChanges;

  /// The URL field preset on the page's bar (Android `searchBarView.applyURLFieldInput()`): the URL keyboard, no
  /// capitalization, no correction, Go as the return key, the whole text selected on focus, Cancel shown while editing
  /// and [isURLField] on. It is applied once, when it becomes true, before [selectsAllOnFocus] and [isURLField], so a
  /// value set there wins; false later does not take it back. False by default. Android and iOS.
  final bool urlFieldInput;

  /// Whether the whole text is selected when the page's field gets the focus (Android
  /// `searchBarView.selectsAllOnFocus`). Null (the default) keeps what the bar has: false, or true with [urlFieldInput].
  /// Android and iOS.
  final bool? selectsAllOnFocus;

  /// Whether the page's field holds an address (Android `searchBarView.isURLField`): a submitted text is recorded in the
  /// history as its completed address ([CYLSearchURLCompletion.completedURL]); [onSubmitted] still gets the text as
  /// typed. Null (the default) keeps what the bar has: false, or true with [urlFieldInput]. Android and iOS.
  final bool? isURLField;

  /// A widget of yours under the search bar while the query is empty, in place of the core's launch area. The core
  /// already has a launch area, the ClassifyMenu tag list with the recent searches, their header and the trash button,
  /// folded with the fold control last: set [suggestions] and [showsSuggestionsForEmptyQuery] and use that. This builder
  /// exists only for content that is not tags, and is Dart because a platform view cannot host a Flutter widget: the page
  /// lays the widget over the native view, from the bottom edge of the native bar down. It gets the submitted queries
  /// (the history, newest first), read again after each change of the history. Null by default.
  final Widget Function(BuildContext context, List<String> history)? launchViewBuilder;

  /// The color of the scrim under the bar while the query is empty (iOS `scrimColor`): the page below the bar is dimmed
  /// with it, and a tap on it ends the search. Null shows no scrim. The native overlay, one view for every platform.
  final Color? scrimColor;

  /// Lets a swipe from the left edge drag the page sideways and end the search when it passes a quarter of the width
  /// (iOS `supportsSwipeToDismissSearch`, the native gesture); a shorter swipe springs back. False by default.
  final bool supportsSwipeToDismissSearch;

  /// Colors the first part of each result that matches the query, ignoring case and diacritics ("e" matches "É"), in
  /// [resultMatchHighlightColor] (iOS `highlightsResultMatches`). False lists plain texts.
  final bool highlightsResultMatches;

  /// The color of the highlighted match (iOS `resultMatchHighlightColor`); null uses the tint color.
  final Color? resultMatchHighlightColor;

  /// The title of the empty results placeholder (iOS `CYLSearchController.noResultsText`): shown with
  /// [showsEmptyResultsPlaceholder] while a query has no result. Null keeps the placeholder's own title.
  final String? noResultsText;

  /// The search is about to open (iOS `searchViewWillShow(_:)`): when the page is built, and when
  /// [CYLSearchViewWidgetController.setActive] opens it again.
  final VoidCallback? onWillShow;

  /// The search is open (iOS `searchViewDidShow(_:)`): the native page exists, or was opened again.
  final VoidCallback? onDidShow;

  /// The search is about to close (iOS `searchViewWillClose(_:)`): [CYLSearchViewWidgetController.setActive] with false,
  /// Cancel, the back arrow or a swipe. [onClose] follows it.
  final VoidCallback? onWillClose;

  /// The submitted queries changed (iOS `historyDidChangeNotification`): after a submit and after
  /// [CYLSearchViewWidgetController.clearHistory], with the history, newest first. Also once when the page opens.
  final ValueChanged<List<String>>? onHistoryChanged;

  /// Calls the native view's refresh and results methods; optional.
  final CYLSearchViewWidgetController? controller;

  /// The results of the current query, one row each (iOS and Android `resultsDataSource`, `searchResults`). Non-null
  /// lists them in `resultsTableView` while the query is not empty, instead of the suggestions; an empty list shows the
  /// empty results placeholder when [showsEmptyResultsPlaceholder] is true. Update it as the query changes
  /// ([onTextChanged], [onSubmitted]): a new list reloads the rows. Null (the default) keeps the suggestions only.
  final List<String>? results;

  /// A result row was tapped (iOS `searchView(_:didSelectResult:)`), with the result and its index in [results].
  final void Function(String result, int index)? onSelectResult;

  /// Adds pull-to-refresh to the results list (iOS and Android `refreshHandler`, CYLTableViewPlaceHolder's normal
  /// header). A pull, or [CYLSearchViewWidgetController.beginRefreshing], calls [onRefresh].
  final bool refreshEnabled;

  /// The results list was pulled to refresh (iOS and Android `refreshHandler`). Call
  /// [CYLSearchViewWidgetController.endRefreshing] on every completion path.
  final VoidCallback? onRefresh;

  /// Where a pull of the results list may start (iOS `setRefreshHandler(_:for:triggerMode:)`, Android
  /// `setRefreshHandler(handler, scrollView, triggerMode)`). [CYLRefreshTriggerMode.anywhere] by default.
  final CYLRefreshTriggerMode refreshTriggerMode;

  /// The suggestions to filter as the text changes (iOS `suggestions`).
  final List<String> suggestions;

  /// How the suggestions are shown (iOS `suggestionStyle`): tags by default.
  final CYLSearchSuggestionStyle suggestionStyle;

  /// The search bar's placeholder (iOS `searchBarView.placeholder`).
  final String? placeholder;

  /// The query to start with (iOS `query`).
  final String? query;

  /// Lists every suggestion while the query is empty (iOS `showsSuggestionsForEmptyQuery`).
  final bool showsSuggestionsForEmptyQuery;

  /// Submits a suggestion as soon as it is tapped (iOS `submitsOnSuggestionSelection`).
  final bool submitsOnSuggestionSelection;

  /// Shows CYLTableViewPlaceHolder's placeholder while a query matches nothing (iOS `showsEmptyResultsPlaceholder`).
  final bool showsEmptyResultsPlaceholder;

  /// Whether the tag suggestions start with the reserved tag "Text that you copied" while the clipboard holds text.
  /// The clipboard is only asked what it holds, never read; a tap reads it, puts the text in the field and submits it.
  /// Default false.
  final bool showsCopiedTextTag;

  /// The scenario of that placeholder (iOS `emptyResultsScenario`).
  final CYLPlaceholderScenario emptyResultsScenario;

  /// Where submitted queries are cached (iOS `suggestionCachePolicy`): an empty query lists them, newest first, under a
  /// header whose delete button clears them. A local database by default.
  final CYLSearchSuggestionCachePolicy suggestionCachePolicy;

  /// Separates the caches of different search pages (iOS `suggestionCacheName`).
  final String suggestionCacheName;

  /// A store of yours in place of the built-in one of [suggestionCachePolicy] (iOS `suggestionCache`). Keep one
  /// instance: a new one is read again. The page lists a copy of its queries, read again after each call the page makes;
  /// a change you make to the store yourself shows when the page gets another instance. Android only so far.
  final CYLSearchSuggestionCache? suggestionCache;

  /// Focuses the search field when the page opens, which raises the keyboard (iOS `focusesSearchFieldOnShow`). False
  /// shows the suggestion list (or an empty placeholder) with the keyboard down until the field is tapped.
  final bool focusesSearchFieldOnShow;

  /// Shows the header above the cached queries: the title and the trash button (iOS `showsSuggestionCacheHeader`).
  /// False takes it away, for a page that clears the history with its own control.
  final bool showsSuggestionCacheHeader;

  /// Where the tag suggestions' fold control is (iOS `suggestionsFoldControl.position`): a chevron as the last tag by
  /// default.
  final CYLTagFoldControlPosition suggestionsFoldControlPosition;

  /// What that control shows (iOS `suggestionsFoldControl.content`).
  final CYLTagFoldControlContent suggestionsFoldControlContent;

  /// The rows of tag suggestions shown while folded (iOS `suggestionsFoldedRowCount`); 0 shows every row.
  final int suggestionsFoldedRowCount;

  /// The query changed (iOS `searchView(_:textDidChange:)`).
  final ValueChanged<String>? onTextChanged;

  /// The query was submitted (iOS `searchView(_:didSubmitText:)`); the page stays open.
  final ValueChanged<String>? onSubmitted;

  /// A suggestion was tapped (iOS `searchView(_:didSelectSuggestion:at:)`), with its index.
  final void Function(String suggestion, int index)? onSuggestionSelected;

  /// The search closed, by the back arrow, Cancel, a swipe or [CYLSearchViewWidgetController.setActive] (iOS
  /// `searchViewDidClose(_:)`): pop the route here.
  final VoidCallback? onClose;

  @override
  State<CYLSearchView> createState() => _CYLSearchViewState();
}

class _CYLSearchViewState extends State<CYLSearchView> {
  MethodChannel? _channel;
  late String _query = widget.query ?? '';
  List<String> _history = const <String>[];
  // The bottom edge of the native bar, as the native view reports it; null until it did.
  double? _barBottom;

  // False while the native page lists nothing under the bar: [CYLSearchView.contentView] shows there.
  bool _listsContent = true;

  Map<String, Object?> get _parameters =>
      cylSearchViewParameters(widget, brightness: Theme.of(context).brightness, query: _query, history: _history);

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_controllerChanged);
    // The native page opens when it is created, before Dart listens to it: the first show is announced here.
    widget.onWillShow?.call();
  }

  void _controllerChanged() => setState(() {});

  void _created(int id) {
    final channel = MethodChannel(CYLSearchViewTypes.channel(id));
    channel.setMethodCallHandler(_handle);
    widget.controller?.attach(channel);
    setState(() => _channel = channel);
    // The native view has the creation parameters; a change made before it existed reaches it now.
    channel.invokeMethod<void>('update', _parameters);
    _syncSuggestionCache();
    widget.onDidShow?.call();
    channel.invokeMethod<List<Object?>>('history').then((list) {
      if (!mounted || list == null) return;
      _history = list.whereType<String>().toList();
      setState(() {});
      if (widget.suggestionFilter != null) channel.invokeMethod<void>('update', _parameters);
      widget.onHistoryChanged?.call(_history);
    });
  }

  // The calls to the app's store run one after the other, each followed by its list for the native copy.
  Future<void> _cacheQueue = Future<void>.value();

  void _syncSuggestionCache([Future<void> Function(CYLSearchSuggestionCache cache)? change]) {
    final cache = widget.suggestionCache;
    if (cache == null) return;
    _cacheQueue = _cacheQueue.then((_) async {
      await change?.call(cache);
      final queries = await cache.cachedQueries();
      if (mounted && identical(cache, widget.suggestionCache)) {
        await _channel?.invokeMethod<void>('setCachedQueries', queries);
      }
    }).catchError((Object error, StackTrace stack) {
      FlutterError.reportError(FlutterErrorDetails(exception: error, stack: stack, library: 'cyl_search_view_controller'));
    });
  }

  Future<Object?> _handle(MethodCall call) async {
    final arguments = (call.arguments as Map<Object?, Object?>?) ?? const <Object?, Object?>{};
    switch (call.method) {
      case 'suggestionCacheCall':
        final query = arguments['query'] as String? ?? '';
        switch (arguments['call']) {
          case 'addQuery':
            _syncSuggestionCache((cache) => cache.addQuery(query));
          case 'removeQuery':
            _syncSuggestionCache((cache) => cache.removeQuery(query));
          case 'removeAllQueries':
            _syncSuggestionCache((cache) => cache.removeAllQueries());
        }
      case 'textDidChange':
        setState(() => _query = arguments['text'] as String? ?? '');
        // The filter and the header answer for the new text.
        if (widget.suggestionFilter != null || widget.resultsHeaderTitleProvider != null) {
          _channel?.invokeMethod<void>('update', _parameters);
        }
      case 'didChangeContent':
        final lists = arguments['listsContent'] == true;
        if (lists != _listsContent) setState(() => _listsContent = lists);
      case 'emptyViewButton':
        widget.controller?._emptyViewAction?.call();
      case 'didLayoutSearchBar':
        final bottom = (arguments['bottom'] as num?)?.toDouble();
        if (bottom != null && bottom != _barBottom) setState(() => _barBottom = bottom);
      case 'didShow':
        widget.controller?._setActiveState(true);
      case 'historyDidChange':
        _history = (arguments['history'] as List<Object?>?)?.whereType<String>().toList() ?? const <String>[];
        setState(() {});
        if (widget.suggestionFilter != null) _channel?.invokeMethod<void>('update', _parameters);
      case 'didClose':
        widget.controller?._setActiveState(false);
    }
    cylSearchViewDispatch(widget, call);
    return null;
  }

  @override
  void didUpdateWidget(CYLSearchView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_controllerChanged);
      oldWidget.controller?.attach(null);
      widget.controller?.addListener(_controllerChanged);
      widget.controller?.attach(_channel);
    }
    _channel?.invokeMethod<void>('update', _parameters);
    if (!identical(oldWidget.suggestionCache, widget.suggestionCache) && _channel != null) _syncSuggestionCache();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The app's theme changed (light / dark): the native view follows it.
    _channel?.invokeMethod<void>('update', _parameters);
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_controllerChanged);
    widget.controller?.attach(null);
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.controller?.isActive ?? true;
    final top = _barBottom ?? MediaQuery.paddingOf(context).top + 56;
    final launch = widget.launchViewBuilder;
    final content = widget.contentView;
    return Stack(
      children: <Widget>[
        // The native page first and always: the launch area (tags, history), the scrim, the results, the empty view and
        // the swipe to dismiss are the core's; the children after it come and go without creating it again.
        Positioned.fill(child: _platformView(CYLSearchViewTypes.searchView, _parameters, _created)),
        if (active && !_listsContent && content != null && !(_query.isEmpty && launch != null))
          Positioned(left: 0, right: 0, top: top, bottom: 0, child: content(context)),
        // A launch widget of yours replaces the core's launch area while the query is empty, under the bar.
        if (active && _query.isEmpty && launch != null)
          Positioned(
            left: 0,
            right: 0,
            top: top,
            bottom: 0,
            child: ColoredBox(color: Theme.of(context).scaffoldBackgroundColor, child: launch(context, _history)),
          ),
      ],
    );
  }
}

/// A state of an item (iOS `UIControlState`, Android `CYLSearchBarItemState`).
enum CYLSearchBarItemState {
  /// At rest.
  normal,

  /// Selected.
  selected,

  /// Disabled.
  disabled,
}

/// How an item draws its title or badge text in one state (Android `CYLSearchBarItemTextAttributes`).
@immutable
class CYLSearchBarItemTextAttributes {
  /// Attributes; a null value keeps the item's own.
  const CYLSearchBarItemTextAttributes({this.color, this.fontSize, this.weight});

  /// The text color.
  final Color? color;

  /// The text size.
  final double? fontSize;

  /// The font weight.
  final FontWeight? weight;

  /// The values the native view reads.
  Map<String, Object?> toMap() => <String, Object?>{
        if (color != null) 'color': color!.toARGB32(),
        if (fontSize != null) 'fontSize': fontSize,
        if (weight != null) 'weight': weight!.value,
      };
}

Map<String, Object?> _attributesMap(Map<CYLSearchBarItemState, CYLSearchBarItemTextAttributes> states) =>
    <String, Object?>{for (final entry in states.entries) entry.key.name: entry.value.toMap()};

/// An animated icon from its frames (iOS `UIImage.animatedImage(with:duration:)`).
@immutable
class CYLSearchBarAnimatedImage {
  /// The frames, each named as [CYLSearchBarItem.image] is, shown over [duration] seconds, again and again.
  const CYLSearchBarAnimatedImage({required this.images, required this.duration});

  /// The names of the frames.
  final List<String> images;

  /// The seconds of one pass.
  final double duration;

  /// The values the native view reads.
  Map<String, Object?> toMap() => <String, Object?>{'images': images, 'duration': duration};
}

/// The looks of a search bar the core ships (iOS and Android `CYLSearchBarPreset`).
enum CYLSearchBarPreset {
  /// The navigation field, the Discover look.
  navigationField,

  /// A borderless full capsule with a magnifier.
  pill,

  /// A borderless rounded rectangle with a magnifier.
  rounded,

  /// A bordered rounded rectangle with a magnifier.
  outlined,

  /// A bordered full capsule with a magnifier, a soft shadow and a centered placeholder.
  centeredCapsule,
}

/// The measures of the navigation bar that holds a search bar (iOS and Android `CYLSearchNavigationBar`).
class CYLSearchNavigationBar {
  CYLSearchNavigationBar._();

  /// The height of a navigation bar below the status bar: 44 on iOS, 56 on Android, as each native core has it.
  static double get standardHeight => defaultTargetPlatform == TargetPlatform.iOS ? 44 : 56;
}

/// How an item appended to a search bar looks (iOS and Android `CYLSearchBarItemStyle`).
enum CYLSearchBarItemStyle {
  /// An icon button with a 36-point touch area (a camera, a filter).
  icon,

  /// A thin vertical line between two items; screen readers skip it.
  divider,

  /// A text button (a "Search" button).
  text,
}

/// What the default search button of a bar shows (iOS and Android `CYLSearchBarSearchButtonStyle`).
enum CYLSearchBarSearchButtonStyle {
  /// A title, the localized "Search" by default ([CYLSearchBarView.searchButtonTitle] changes it).
  text,

  /// An icon, the core's built-in magnifier, in a filled capsule in the inverse color (28 high, black in light mode, white in dark mode).
  icon,
}

/// The look of the Cancel button (Android `CYLSearchBarCancelButtonStyle`, iOS `CYLSearchBarCancelButtonStyle`).
enum CYLSearchBarCancelButtonStyle {
  /// The word of the cancel button's title (the default).
  text,

  /// A cross in a grey circle after the field, as tall as the field.
  icon,
}

/// The look of the back and forward buttons of [CYLSearchBarView.showsBackForwardButtons] (Android
/// `CYLSearchBarBackForwardButtonStyle`, iOS `.liquidGlass`).
enum CYLSearchBarBackForwardButtonStyle {
  /// A solid circle.
  flat,

  /// A translucent, lightly bordered circle that lets the page behind show through.
  liquidGlass,
}

/// The fixed look of the whole bar (iOS and Android `CYLSearchBarStyle`).
enum CYLSearchBarStyle {
  /// The field as configured by its own parameters.
  plain,

  /// A capsule with a 1-point outline: the field and its items inside one outline.
  bordered,
}

/// One element after the text of a [CYLSearchBarView] (iOS and Android `CYLSearchBarItem`, like the FlatDesign tab
/// bar's items). The field stays; the bar only appends items.
@immutable
class CYLSearchBarItem {
  /// An item of the given style.
  const CYLSearchBarItem({
    required this.style,
    this.title,
    this.image,
    this.accessibilityIdentifier,
    this.isEnabled = true,
    this.isSelectable = false,
    this.isSelected = false,
    this.badgeValue,
    this.animationURL,
    this.animationLoops = false,
    this.animationSpeed = 1,
    this.onTap,
    this.selectedImage,
    this.itemAccessibilityLabel,
    this.tintColor,
    this.backgroundColor,
    this.selectedBackgroundColor,
    this.borderColor,
    this.badgeColor,
    this.cornerRadius,
    this.borderWidth,
    this.itemHeight,
    this.badgeSize,
    this.imageSize,
    this.contentInsets,
    this.badgeContentInsets,
    this.imagePositionAdjustment,
    this.titlePositionAdjustment,
    this.badgePositionAdjustment,
    this.animatedImage,
    this.titleTextAttributes,
    this.badgeTextAttributes,
  });

  /// An icon item; [title] is what screen readers read.
  const CYLSearchBarItem.icon({required String this.image, required String this.title, this.accessibilityIdentifier, this.isEnabled = true, this.isSelectable = false, this.isSelected = false, this.badgeValue, this.animationURL, this.animationLoops = false, this.animationSpeed = 1, this.onTap, this.selectedImage, this.itemAccessibilityLabel, this.tintColor, this.backgroundColor, this.selectedBackgroundColor, this.borderColor, this.badgeColor, this.cornerRadius, this.borderWidth, this.itemHeight, this.badgeSize, this.imageSize, this.contentInsets, this.badgeContentInsets, this.imagePositionAdjustment, this.titlePositionAdjustment, this.badgePositionAdjustment, this.animatedImage, this.titleTextAttributes, this.badgeTextAttributes})
      : style = CYLSearchBarItemStyle.icon;

  /// A text item (a "Search" button).
  const CYLSearchBarItem.text({required String this.title, this.accessibilityIdentifier, this.isEnabled = true, this.onTap, this.selectedImage, this.itemAccessibilityLabel, this.tintColor, this.backgroundColor, this.selectedBackgroundColor, this.borderColor, this.badgeColor, this.cornerRadius, this.borderWidth, this.itemHeight, this.badgeSize, this.imageSize, this.contentInsets, this.badgeContentInsets, this.imagePositionAdjustment, this.titlePositionAdjustment, this.badgePositionAdjustment, this.titleTextAttributes, this.badgeTextAttributes})
      : style = CYLSearchBarItemStyle.text,
        animatedImage = null,
        image = null,
        isSelectable = false,
        isSelected = false,
        badgeValue = null,
        animationURL = null,
        animationLoops = false,
        animationSpeed = 1;

  /// A divider between two items.
  const CYLSearchBarItem.divider()
      : style = CYLSearchBarItemStyle.divider,
        title = null,
        image = null,
        accessibilityIdentifier = null,
        isEnabled = true,
        isSelectable = false,
        isSelected = false,
        badgeValue = null,
        animationURL = null,
        animationLoops = false,
        animationSpeed = 1,
        onTap = null,
        selectedImage = null,
        itemAccessibilityLabel = null,
        tintColor = null,
        backgroundColor = null,
        selectedBackgroundColor = null,
        borderColor = null,
        badgeColor = null,
        cornerRadius = null,
        borderWidth = null,
        itemHeight = null,
        badgeSize = null,
        imageSize = null,
        contentInsets = null,
        badgeContentInsets = null,
        imagePositionAdjustment = null,
        titlePositionAdjustment = null,
        badgePositionAdjustment = null,
        animatedImage = null,
        titleTextAttributes = null,
        badgeTextAttributes = null;

  /// The look (iOS `style`).
  final CYLSearchBarItemStyle style;

  /// The text of a text item, and the screen reader label of an icon item (iOS `title`).
  final String? title;

  /// The icon: `camera`, `mic`, `search` or `back` (drawn by the core on both platforms), else an image of the app
  /// (an iOS asset or SF Symbol name, an Android drawable name).
  final String? image;

  /// A test identifier of the item view (iOS `itemAccessibilityIdentifier`).
  final String? accessibilityIdentifier;

  /// False dims the item and ignores taps (iOS `isEnabled`).
  final bool isEnabled;

  /// Each tap toggles [isSelected] on the native side (iOS `isSelectable`).
  final bool isSelectable;

  /// The selected state (iOS `isSelected`).
  final bool isSelected;

  /// The badge text; an empty string draws a dot (iOS `badgeValue`).
  final String? badgeValue;

  /// The animated file of the icon (iOS and Android `animationURL`): Lottie `.json`, `.pag`, `.riv`, `.svga` or `.gif`,
  /// with `#` options; null shows [image] still. It plays on each tap, and again after each pass with [animationLoops].
  final String? animationURL;

  /// Whether [animationURL] plays again after each pass (iOS and Android `animationLoops`); false plays once on each tap.
  final bool animationLoops;

  /// The playback speed of [animationURL] (iOS and Android `animationSpeed`); 1 is the file's own.
  final double animationSpeed;

  /// Called on each tap with the selected state after the tap (iOS `handler`).
  final ValueChanged<bool>? onTap;

  // The look of the item, null by default (the core's own). The Android core reads these keys; the iOS core does not yet.

  /// The icon while the item is selected, named as [image] is (iOS `selectedImage`).
  final String? selectedImage;

  /// What a screen reader reads; null reads [title] (iOS `itemAccessibilityLabel`).
  final String? itemAccessibilityLabel;

  /// The icon and title color (iOS `tintColor`).
  final Color? tintColor;

  /// The background of the item (iOS `backgroundColor`).
  final Color? backgroundColor;

  /// The background while selected (iOS `selectedBackgroundColor`).
  final Color? selectedBackgroundColor;

  /// The color of the outline of the item (iOS `borderColor`).
  final Color? borderColor;

  /// The badge background (iOS `badgeColor`).
  final Color? badgeColor;

  /// The corner radius; null follows the item (iOS `cornerRadius` and `automaticCornerRadius`).
  final double? cornerRadius;

  /// The width of the outline (iOS `borderWidth`).
  final double? borderWidth;

  /// The height of the item (iOS `itemHeight`).
  final double? itemHeight;

  /// The smallest badge size (iOS `badgeSize`).
  final double? badgeSize;

  /// The icon size (iOS `imageSize`).
  final Size? imageSize;

  /// The space around the icon and title (iOS `contentInsets`).
  final EdgeInsets? contentInsets;

  /// The space around the badge text (iOS `badgeContentInsets`).
  final EdgeInsets? badgeContentInsets;

  /// Moves the icon without resizing the item (iOS `imagePositionAdjustment`).
  final Offset? imagePositionAdjustment;

  /// Moves the title without resizing the item (iOS `titlePositionAdjustment`).
  final Offset? titlePositionAdjustment;

  /// Moves the badge from its corner (iOS `badgePositionAdjustment`).
  final Offset? badgePositionAdjustment;

  /// An animated icon drawn instead of [image] (iOS `animatedImage`).
  final CYLSearchBarAnimatedImage? animatedImage;

  /// The title attributes per state (iOS `setTitleTextAttributes(_:for:)` and `titleTextAttributes(for:)`).
  final Map<CYLSearchBarItemState, CYLSearchBarItemTextAttributes>? titleTextAttributes;

  /// The badge text attributes per state (iOS `setBadgeTextAttributes(_:for:)` and `badgeTextAttributes(for:)`).
  final Map<CYLSearchBarItemState, CYLSearchBarItemTextAttributes>? badgeTextAttributes;

  /// The parameters the native view builds the item from.
  Map<String, Object?> toMap() => <String, Object?>{
        'style': style.name,
        'title': title,
        'image': image,
        'accessibilityIdentifier': accessibilityIdentifier,
        'isEnabled': isEnabled,
        'isSelectable': isSelectable,
        'isSelected': isSelected,
        'badgeValue': badgeValue,
        'animationURL': animationURL,
        'animationLoops': animationLoops,
        'animationSpeed': animationSpeed,
        if (selectedImage != null) 'selectedImage': selectedImage,
        if (itemAccessibilityLabel != null) 'itemAccessibilityLabel': itemAccessibilityLabel,
        if (tintColor != null) 'tintColor': tintColor!.toARGB32(),
        if (backgroundColor != null) 'backgroundColor': backgroundColor!.toARGB32(),
        if (selectedBackgroundColor != null) 'selectedBackgroundColor': selectedBackgroundColor!.toARGB32(),
        if (borderColor != null) 'borderColor': borderColor!.toARGB32(),
        if (badgeColor != null) 'badgeColor': badgeColor!.toARGB32(),
        if (cornerRadius != null) 'cornerRadius': cornerRadius,
        if (borderWidth != null) 'borderWidth': borderWidth,
        if (itemHeight != null) 'itemHeight': itemHeight,
        if (badgeSize != null) 'badgeSize': badgeSize,
        if (imageSize != null) 'imageSize': <double>[imageSize!.width, imageSize!.height],
        if (contentInsets != null) 'contentInsets': _insetsList(contentInsets!),
        if (badgeContentInsets != null) 'badgeContentInsets': _insetsList(badgeContentInsets!),
        if (imagePositionAdjustment != null) 'imagePositionAdjustment': <double>[imagePositionAdjustment!.dx, imagePositionAdjustment!.dy],
        if (titlePositionAdjustment != null) 'titlePositionAdjustment': <double>[titlePositionAdjustment!.dx, titlePositionAdjustment!.dy],
        if (badgePositionAdjustment != null) 'badgePositionAdjustment': <double>[badgePositionAdjustment!.dx, badgePositionAdjustment!.dy],
        if (animatedImage != null) 'animatedImage': animatedImage!.toMap(),
        if (titleTextAttributes != null) 'titleTextAttributes': _attributesMap(titleTextAttributes!),
        if (badgeTextAttributes != null) 'badgeTextAttributes': _attributesMap(badgeTextAttributes!),
      };
}

/// The merged default style of a [CYLSearchBarView] (iOS `CYLSearchBarAppearance`, Android `CYLSearchBarAppearance`): the
/// field's colors and corners, the tint and the Cancel title. A null value leaves the native default of that property.
@immutable
class CYLSearchBarAppearance {
  /// An appearance; every value is optional.
  const CYLSearchBarAppearance({
    this.fieldBackgroundColor,
    this.fieldBorderColor,
    this.fieldCornerRadius,
    this.tintColor,
    this.barBackgroundColor,
    this.cancelTitle,
    this.font,
    this.searchIconImage,
    this.clearIconImage,
    this.textFieldBackgroundImage,
    this.barBackgroundImage,
    this.barBorderColor,
    this.hidesBarBackground,
  });

  /// The app-wide style of the bars with [CYLSearchBarView.usesDefaultAppearance] (iOS `CYLSearchBarAppearance.default`).
  /// A bar takes the value there is when it is created, so a change affects bars created afterwards; what stays null
  /// keeps the core's own default.
  static CYLSearchBarAppearance defaultAppearance = const CYLSearchBarAppearance();

  /// The field's background (iOS `textFieldBackgroundColor`).
  final Color? fieldBackgroundColor;

  /// The field's border (iOS `textFieldBorderColor`).
  final Color? fieldBorderColor;

  /// The field's corner radius; negative makes a capsule (iOS `textFieldCornerRadius`).
  final double? fieldCornerRadius;

  /// The color of Cancel and of the cursor (iOS `tintColor`).
  final Color? tintColor;

  /// The color behind the whole bar (iOS `barBackgroundColor`).
  final Color? barBackgroundColor;

  /// The Cancel button's title (iOS `cancelTitle`).
  final String? cancelTitle;

  /// The font of the text and of the placeholder (iOS `font`).
  final CYLSearchBarFont? font;

  /// An asset key for the magnifier (iOS `searchIconImage`).
  final String? searchIconImage;

  /// An asset key for the clear button (iOS `clearIconImage`).
  final String? clearIconImage;

  /// An asset key for the background of the field (iOS `textFieldBackgroundImage`); it wins over
  /// [fieldBackgroundColor].
  final String? textFieldBackgroundImage;

  /// An asset key for the background of the whole bar (iOS `barBackgroundImage`); it wins over the color and the
  /// border.
  final String? barBackgroundImage;

  /// The color of the line under the bar (iOS `barBorderColor`).
  final Color? barBorderColor;

  /// False draws the window background behind a bar that has no background of its own (iOS `hidesBarBackground`).
  final bool? hidesBarBackground;

  /// A copy of this style with the given values in place of its own (iOS `copy(with:)`).
  CYLSearchBarAppearance copyWith({
    Color? fieldBackgroundColor,
    Color? fieldBorderColor,
    double? fieldCornerRadius,
    Color? tintColor,
    Color? barBackgroundColor,
    String? cancelTitle,
    CYLSearchBarFont? font,
    String? searchIconImage,
    String? clearIconImage,
    String? textFieldBackgroundImage,
    String? barBackgroundImage,
    Color? barBorderColor,
    bool? hidesBarBackground,
  }) =>
      CYLSearchBarAppearance(
        fieldBackgroundColor: fieldBackgroundColor ?? this.fieldBackgroundColor,
        fieldBorderColor: fieldBorderColor ?? this.fieldBorderColor,
        fieldCornerRadius: fieldCornerRadius ?? this.fieldCornerRadius,
        tintColor: tintColor ?? this.tintColor,
        barBackgroundColor: barBackgroundColor ?? this.barBackgroundColor,
        cancelTitle: cancelTitle ?? this.cancelTitle,
        font: font ?? this.font,
        searchIconImage: searchIconImage ?? this.searchIconImage,
        clearIconImage: clearIconImage ?? this.clearIconImage,
        textFieldBackgroundImage: textFieldBackgroundImage ?? this.textFieldBackgroundImage,
        barBackgroundImage: barBackgroundImage ?? this.barBackgroundImage,
        barBorderColor: barBorderColor ?? this.barBorderColor,
        hidesBarBackground: hidesBarBackground ?? this.hidesBarBackground,
      );

  // This style with every value `over` sets in place of its own.
  CYLSearchBarAppearance _under(CYLSearchBarAppearance? over) => over == null
      ? this
      : copyWith(
          fieldBackgroundColor: over.fieldBackgroundColor,
          fieldBorderColor: over.fieldBorderColor,
          fieldCornerRadius: over.fieldCornerRadius,
          tintColor: over.tintColor,
          barBackgroundColor: over.barBackgroundColor,
          cancelTitle: over.cancelTitle,
          font: over.font,
          searchIconImage: over.searchIconImage,
          clearIconImage: over.clearIconImage,
          textFieldBackgroundImage: over.textFieldBackgroundImage,
          barBackgroundImage: over.barBackgroundImage,
          barBorderColor: over.barBorderColor,
          hidesBarBackground: over.hidesBarBackground,
        );

  /// The parameters the native view applies.
  Map<String, Object?> toMap() => <String, Object?>{
        'fieldBackgroundColor': fieldBackgroundColor?.toARGB32(),
        'fieldBorderColor': fieldBorderColor?.toARGB32(),
        'fieldCornerRadius': fieldCornerRadius,
        'tintColor': tintColor?.toARGB32(),
        'barBackgroundColor': barBackgroundColor?.toARGB32(),
        'cancelTitle': cancelTitle,
        if (font != null) 'font': font!.toMap(),
        if (searchIconImage != null) 'searchIconImage': searchIconImage,
        if (clearIconImage != null) 'clearIconImage': clearIconImage,
        if (textFieldBackgroundImage != null) 'textFieldBackgroundImage': textFieldBackgroundImage,
        if (barBackgroundImage != null) 'barBackgroundImage': barBackgroundImage,
        if (barBorderColor != null) 'barBorderColor': barBorderColor!.toARGB32(),
        if (hidesBarBackground != null) 'hidesBarBackground': hidesBarBackground,
      };
}

/// A font of the system family for [CYLSearchBarAppearance.font].
@immutable
class CYLSearchBarFont {
  /// A size, a weight or both.
  const CYLSearchBarFont({this.size, this.weight});

  /// The size; null keeps the bar's own.
  final double? size;

  /// The weight; null keeps the bar's own.
  final FontWeight? weight;

  /// The parameters the native view applies.
  Map<String, Object?> toMap() => <String, Object?>{'size': size, 'weight': weight?.value};
}

/// What a [CYLSearchBarView] shows now, read from its native view with [CYLSearchBarWidgetController.state].
@immutable
class CYLSearchBarState {
  /// A state from the values of the native view.
  const CYLSearchBarState({
    this.selectedIndex = -1,
    this.selectedSearchIndex = -1,
    this.isEditingNewSearch = false,
    this.isBackButtonShown = false,
    this.backButtonProgress = 0,
    this.isEmbeddedInNavigationBar = false,
  });

  /// The index in [CYLSearchBarView.items] of the first selected item, -1 when none is (iOS `selectedIndex`).
  final int selectedIndex;

  /// "multiple" mode: the index of the selected search, -1 when none is (iOS `selectedSearchIndex`).
  final int selectedSearchIndex;

  /// "multiple" mode: whether a new search is being typed (iOS `isEditingNewSearch`).
  final bool isEditingNewSearch;

  /// Whether the back button before the field is shown (iOS `isBackButtonShown`).
  final bool isBackButtonShown;

  /// 1 while that button is in, 0 while it is out (iOS `backButtonProgress`).
  final double backButtonProgress;

  /// Whether the native bar is the title of a native navigation bar (iOS `isEmbeddedInNavigationBar`).
  final bool isEmbeddedInNavigationBar;
}

List<double> _insetsList(EdgeInsets insets) => <double>[insets.left, insets.top, insets.right, insets.bottom];

/// The built-in navigation button before the field (iOS `CYLSearchBarNavigationIcon`).
enum CYLSearchBarNavigationIcon {
  /// No button.
  none,

  /// A back arrow.
  arrow,

  /// A magnifier.
  search,
}

/// Where the button of an iconified bar sits (iOS `CYLSearchBarIconPosition`).
enum CYLSearchBarIconPosition {
  /// At the end.
  trailing,

  /// In the middle.
  center,

  /// At the start.
  leading,
}

/// How the field of an iconified bar opens and closes (iOS `CYLSearchBarExpansionAnimation`).
enum CYLSearchBarExpansionAnimation {
  /// The field grows from the icon and fades in.
  fade,

  /// A circle grows from the icon until it uncovers the field.
  circularReveal,
}

/// Autocorrection in the field (iOS `UITextAutocorrectionType`, Android `CYLTextAutocorrectionType`).
enum CYLTextAutocorrectionType {
  /// The default of the keyboard.
  systemDefault,

  /// Off.
  no,

  /// On.
  yes,
}

/// The search bar of CYLSearchViewController (iOS and Android `CYLSearchBarView`) as a widget: a rounded field with a
/// magnifier, the text, a clear button, appended [items] and an optional Cancel button. With [mode] set to
/// [CYLSearchBarMode.multiple] it holds several searches side by side instead ([searches], [controller]). Give it a
/// height (about 48 logical pixels, 56 in multiple mode).
class CYLSearchBarView extends StatefulWidget {
  /// Creates the search bar.
  const CYLSearchBarView({
    super.key,
    this.controller,
    this.mode = CYLSearchBarMode.single,
    this.searches = const <String>[],
    this.onTextChange,
    this.onCompleteSearch,
    this.onRemoveSearch,
    this.onSelectSearch,
    this.placeholder,
    this.text,
    this.showsCancelButton = false,
    this.fieldShadowOpacity = 0.06,
    this.searchBarStyle = CYLSearchBarStyle.bordered,
    this.showsSearchIcon = false,
    this.navigationFieldStyle = false,
    this.bottomSearchBarStyle = false,
    this.showsBackForwardButtons = false,
    this.canGoBack = true,
    this.canGoForward = true,
    this.backForwardButtonStyle = CYLSearchBarBackForwardButtonStyle.flat,
    this.cancelButtonStyle = CYLSearchBarCancelButtonStyle.text,
    this.searchEngineURLTemplate = 'https://www.google.com/search?q={query}',
    this.onBackButtonClicked,
    this.onForwardButtonClicked,
    this.urlFieldInput = false,
    this.isLoading = false,
    this.onStopButtonClicked,
    this.showsSearchButton = true,
    this.searchButtonStyle = CYLSearchBarSearchButtonStyle.icon,
    this.searchButtonTitle,
    this.searchButtonImage,
    this.searchButtonHandler,
    this.focusesOnAppear = false,
    this.embedsInNavigationBar = true,
    this.showsBackButton = false,
    this.onBackPressed,
    this.animatesBackButton = true,
    this.pushesOnTap = false,
    this.onFirstLevelTap,
    this.items = const <CYLSearchBarItem>[],
    this.onTextChanged,
    this.onSubmitted,
    this.onCancel,
    this.onItemSelected,
    this.editingBar = false,
    this.actionTitle,
    this.onEditingSubmitted,
    this.isEditable = true,
    this.usesDefaultAppearance = false,
    this.shouldSubmitText,
    this.searchButtonItem,
    this.preset,
    this.onBeginEditing,
    this.onEndEditing,
    this.onTapWhileNotEditable,
    this.onVoiceButtonTap,
    this.onNavigationButtonTap,
    this.onIconifiedChanged,
    this.cursorColor,
    this.fieldHeight,
    this.contentInsets,
    this.fieldBorderWidth,
    this.searchIconTintColor,
    this.itemTintColor,
    this.fieldBackgroundImage,
    this.cancelButtonEndsEditing,
    this.clearsTextOnCancel,
    this.clearsTextOnEndEditing,
    this.navigationIcon,
    this.navigationImage,
    this.navigationAccessibilityLabel,
    this.navigationBackgroundColor,
    this.navigationShadowOpacity,
    this.showsVoiceButton,
    this.voiceImage,
    this.showsSubmitButton,
    this.submitImage,
    this.clearImage,
    this.keyboardType,
    this.returnKeyType,
    this.autocapitalizationType,
    this.autocorrectionType,
    this.isSecureTextEntry,
    this.maximumTextLength,
    this.isIconified,
    this.iconifiedByDefault,
    this.expansionAnimation,
    this.iconPosition,
    this.animationDuration,
    this.minimumTextLength,
    this.searchIndicatorColor,
    this.unselectedSearchAlpha,
    this.searchFieldWidth,
    this.newSearchImage,
    this.removeSearchImage,
    this.dismissesKeyboardOnOutsideTouch,
    this.showsCancelButtonWhenEditing,
    this.selectsAllOnFocus,
    this.isURLField,
    this.alwaysEnablesCancelButton,
    this.usedAsTableHeaderView,
    this.scopeButtonTitles,
    this.searchIconLoadProgress,
    this.preferredSearchIconEngine,
    this.searchIconAnimatesFramesWithoutEngine,
    this.onScopeButtonSelected,
    this.placeholderColor,
    this.textColor,
    this.fontSize,
    this.centersPlaceholder = false,
    this.textFieldMargins = EdgeInsets.zero,
    this.activeTextFieldMargins,
    this.cancelButtonMargins = EdgeInsets.zero,
    this.activeCancelButtonMargins,
    this.cancelButtonFontSize,
    this.appearance,
    this.leadingView,
    this.showsLeadingView = true,
    this.leadingViewMargins = EdgeInsets.zero,
    this.trailingAccessoryViews = const <Widget>[],
    this.showsTrailingAccessoryViews = true,
    this.trailingAccessoryViewsMargins = EdgeInsets.zero,
  });

  /// The placeholder's color (iOS `placeholderColor`); null keeps the native default.
  final Color? placeholderColor;

  /// The text's color (iOS `textColor`); null keeps the native default.
  final Color? textColor;

  /// The text and placeholder size in logical pixels (iOS `font`); null keeps the native default.
  final double? fontSize;

  /// Draws the magnifier and the placeholder in the middle of the field while the bar is not edited and has no text, and
  /// at the start otherwise (iOS `centersPlaceholder`, QMUI `qmui_centerPlaceholder`).
  final bool centersPlaceholder;

  /// The space around the field at rest, on top of the native margins (iOS `textFieldMargins`).
  final EdgeInsets textFieldMargins;

  /// The space around the field while the bar is active, that is edited (iOS `textFieldMarginsProvider(bar, true)`);
  /// null uses [textFieldMargins] in both states.
  final EdgeInsets? activeTextFieldMargins;

  /// The space around the Cancel button at rest (iOS `cancelButtonMarginsProvider(bar, false)`). A negative left value
  /// pulls Cancel toward the field.
  final EdgeInsets cancelButtonMargins;

  /// The space around the Cancel button while the bar is active (iOS `cancelButtonMarginsProvider(bar, true)`); null
  /// uses [cancelButtonMargins].
  final EdgeInsets? activeCancelButtonMargins;

  /// The Cancel button's text size (iOS `cancelButtonFont`); null uses the text's.
  final double? cancelButtonFontSize;

  /// The merged default style (iOS `appearanceStyle`); null keeps the native default.
  final CYLSearchBarAppearance? appearance;

  /// The bar starts from [CYLSearchBarAppearance.defaultAppearance] (iOS `applyDefaultAppearance()`); what [appearance]
  /// sets wins over it.
  final bool usesDefaultAppearance;

  /// Asks whether a text may be submitted, before [onSubmitted] (iOS `searchBarView(_:shouldSubmitText:)`). The native
  /// view holds the submit and runs it once the answer is true; a text changed in the meantime is not submitted. Android
  /// only so far.
  final FutureOr<bool> Function(String text)? shouldSubmitText;

  /// The look of the default search button (iOS `searchButtonItem`): the look values of the item, its `badgeValue` and
  /// its `accessibilityIdentifier`; the rest is not used. Android only so far.
  final CYLSearchBarItem? searchButtonItem;

  /// One of the looks the core ships (iOS `applyPreset(_:)`). While it is set it decides the field's look:
  /// [searchBarStyle], [fieldShadowOpacity], [showsSearchIcon], [centersPlaceholder] and [navigationFieldStyle] are
  /// not applied. Android
  /// only so far.
  final CYLSearchBarPreset? preset;

  /// Whether [items] holds an item of [style] (iOS `hasItem(of:)`).
  bool hasItem(CYLSearchBarItemStyle style) => items.any((item) => item.style == style);

  /// A widget of yours beside the field, before it (iOS `leadingView`), centered on the field. Dart only, on purpose: the
  /// native `leadingView` is a native view, and a platform view cannot host a Flutter widget, so the bar lays this widget
  /// out in a row with the native field, which takes the remaining width. Native icon buttons and text buttons after the
  /// text are [items]. Toggle it with [showsLeadingView] or [CYLSearchBarWidgetController.setShowsLeadingView].
  final Widget? leadingView;

  /// Whether [leadingView] is shown (iOS `showsLeadingView`); true by default.
  final bool showsLeadingView;

  /// The space around [leadingView]; this widget lays it out (the iOS bar has no such property).
  final EdgeInsets leadingViewMargins;

  /// Widgets of yours beside the field, after it, in order (iOS `trailingAccessoryViews`); Dart only like [leadingView].
  final List<Widget> trailingAccessoryViews;

  /// Whether [trailingAccessoryViews] is shown (iOS `showsTrailingAccessoryViews`); true by default.
  final bool showsTrailingAccessoryViews;

  /// The space around [trailingAccessoryViews]; this widget lays them out (the iOS bar has no such property).
  final EdgeInsets trailingAccessoryViewsMargins;

  /// The core's editing bar (iOS and Android `CYLSearchBarView.editingBar`) in place of the search bar: a field and an
  /// action button ("Add", "Done") to put above the keyboard. Read when the native view is created; give the widget
  /// another key to switch. Given a new non-empty [text] (a title to rename), it takes the keyboard with the text
  /// selected.
  final bool editingBar;

  /// [editingBar]: the action button's title.
  final String? actionTitle;

  /// [editingBar]: the action button or the return key, with the trimmed text; the field is cleared after it and
  /// [onSubmitted] is not called.
  final ValueChanged<String>? onEditingSubmitted;

  /// Calls the native bar's multiple-search methods; optional.
  final CYLSearchBarWidgetController? controller;

  /// One field, or several searches side by side (iOS and Android `mode`).
  final CYLSearchBarMode mode;

  /// [CYLSearchBarMode.multiple]: the completed searches (iOS and Android `searches`, filled with `addSearch(_:)`).
  /// The native bar takes a list that differs from its own completed searches, unless a search is being typed; keep
  /// it in sync through [onCompleteSearch] and [onRemoveSearch], or leave it empty and let the bar keep its own.
  final List<String> searches;

  /// [CYLSearchBarMode.multiple]: the text of the search being typed changed, with its index (iOS
  /// `searchBarView(_:textDidChange:at:)`). [CYLSearchBarMode.single] reports [onTextChanged] instead.
  final void Function(String text, int index)? onTextChange;

  /// [CYLSearchBarMode.multiple]: a search was completed and became an entry of the searches, with its index (iOS
  /// `searchBarView(_:didCompleteSearch:at:)`).
  final void Function(String text, int index)? onCompleteSearch;

  /// [CYLSearchBarMode.multiple]: a search was removed by its remove button or
  /// [CYLSearchBarWidgetController.removeSearch] (iOS `searchBarView(_:didRemoveSearchAt:)`).
  final ValueChanged<int>? onRemoveSearch;

  /// [CYLSearchBarMode.multiple]: a search was selected by a tap or [CYLSearchBarWidgetController.selectSearch] (iOS
  /// `searchBarView(_:didSelectSearch:at:)`).
  final void Function(String text, int index)? onSelectSearch;

  /// The fixed look of the bar (iOS `searchBarStyle`).
  final CYLSearchBarStyle searchBarStyle;

  /// Draws the magnifier at the start of the field (iOS `searchIcon` set or nil).
  final bool showsSearchIcon;

  /// The core navigation field preset (iOS `applyNavigationFieldStyle()`): bordered capsule radius 18, soft shadow 0.06, no
  /// magnifier, 16 text that scales, an opaque white (light) or black (dark) fill. It wins over [searchBarStyle],
  /// [fieldShadowOpacity] and [showsSearchIcon].
  final bool navigationFieldStyle;

  /// The BottomSearchBar style (iOS `bottomSearchBar(placeholder:)`, docs/bottom-search-bar.md): a 44 pt capsule with a
  /// magnifier, a round button before the field when [navigationImage] is set, and a round close button after it while
  /// searching. Place it with [installAtBottom]. Read at creation. On iOS it needs a release of the native library that
  /// contains the `CYLBottomSearchBar` component (none does yet), and the app must add that component too (the SwiftPM
  /// product, or the pod's `BottomBar` subspec; UNVERIFIED with the app linking it); without it the default search bar shows.
  final bool bottomSearchBarStyle;

  /// The `bottomFadeColor` of [installAtBottom] that stands for the page's own color (the theme's scaffold background).
  static const Color pageFadeColor = Color(0x00000001);

  /// A search bar of the BottomSearchBar style (iOS `bottomSearchBar(placeholder:)`). Place it with [installAtBottom].
  static CYLSearchBarView bottomSearchBar({
    Key? key,
    CYLSearchBarWidgetController? controller,
    String? placeholder,
    String? navigationImage,
    String? navigationAccessibilityLabel,
    VoidCallback? onNavigationButtonTap,
    ValueChanged<String>? onTextChanged,
    ValueChanged<String>? onSubmitted,
  }) =>
      CYLSearchBarView(
        key: key,
        controller: controller,
        placeholder: placeholder,
        navigationImage: navigationImage,
        navigationAccessibilityLabel: navigationAccessibilityLabel,
        onNavigationButtonTap: onNavigationButtonTap,
        onTextChanged: onTextChanged,
        onSubmitted: onSubmitted,
        bottomSearchBarStyle: true,
        showsSearchButton: false,
        embedsInNavigationBar: false,
      );

  /// Puts a BottomSearchBar at the bottom of a page (iOS `installAtBottom(of:scrollView:)`): 16 pt above the bottom safe
  /// area (the tab bar, or the home indicator) and 8 pt above the keyboard. [scrollView], the page's list, is padded so
  /// that the bar never hides its last row: a list without its own `padding` takes it from [MediaQuery]. A list with its own
  /// padding, or a `CustomScrollView`, adds `MediaQuery.paddingOf(context).bottom` itself.
  /// [bottomFadeColor] is the color fading in behind the bar; null draws none.
  /// For a floating tab bar pass [restingGap], [sideInset] and [coveredHeight], what it covers of the page's bottom
  /// (iOS `CYLSearchBottomBarGeometry`).
  Widget installAtBottom({
    required Widget scrollView,
    Color? bottomFadeColor = pageFadeColor,
    double restingGap = 16,
    double sideInset = 12,
    double coveredHeight = 0,
  }) {
    assert(bottomSearchBarStyle, 'installAtBottom needs a bar made with CYLSearchBarView.bottomSearchBar');
    return _CYLSearchBottomBarHost(
        bar: this,
        scrollView: scrollView,
        fadeColor: bottomFadeColor,
        restingGap: restingGap,
        sideInset: sideInset,
        coveredHeight: coveredHeight);
  }

  /// Shows a back button before the bar and a forward button after it, for a web view's `goBack` / `goForward` (Android
  /// `showsBackForwardButtons`); meant for the [navigationFieldStyle] bar. Default false.
  final bool showsBackForwardButtons;

  /// Whether the back button is enabled (a web view's `canGoBack`). A disabled button is dimmed and sends no click. Default true.
  final bool canGoBack;

  /// Whether the forward button is enabled (a web view's `canGoForward`). A disabled button is dimmed and sends no click. Default true.
  final bool canGoForward;

  /// The look of the back and forward buttons: [CYLSearchBarBackForwardButtonStyle.flat] (default) or
  /// [CYLSearchBarBackForwardButtonStyle.liquidGlass].
  final CYLSearchBarBackForwardButtonStyle backForwardButtonStyle;

  /// The look of the Cancel button: its title (the default) or a cross in a grey circle.
  final CYLSearchBarCancelButtonStyle cancelButtonStyle;

  /// The search engine of `submittedAddress`: a URL with `{query}` for the encoded text.
  /// Default `https://www.google.com/search?q={query}`.
  final String searchEngineURLTemplate;

  /// The back button was tapped (Android `searchBarViewBackButtonClicked`): call the web view's `goBack`.
  final VoidCallback? onBackButtonClicked;

  /// The forward button was tapped (Android `searchBarViewForwardButtonClicked`): call the web view's `goForward`.
  final VoidCallback? onForwardButtonClicked;

  /// The URL field preset, for a field that holds an address (Android `applyURLFieldInput()`): the URL keyboard, no
  /// capitalization, no correction, Go as the return key, the whole text selected on focus, Cancel shown while editing
  /// and [isURLField] on. It sets input behaviour only, so it combines with any look ([preset], [navigationFieldStyle]).
  /// It is applied once, when it becomes true, before the optional settings ([selectsAllOnFocus], [isURLField],
  /// [keyboardType], [returnKeyType], [showsCancelButtonWhenEditing] and the others), so a value set there wins; false
  /// later does not take it back. False by default. Android and iOS.
  final bool urlFieldInput;

  /// Whether the page of the field's address is loading (Android `isLoading`): while true the default search button is
  /// a stop button and a tap calls [onStopButtonClicked] instead of searching ([searchButtonHandler] is not called). A
  /// bar without the default search button shows no stop button. False by default. Android and iOS.
  final bool isLoading;

  /// The stop button was tapped (Android `searchBarViewStopButtonClicked`): the default search button while [isLoading]
  /// is true; call the web view's `stopLoading`. Android and iOS.
  final VoidCallback? onStopButtonClicked;

  /// The core's default search button after the field and the items (iOS and Android `showsSearchButton`): true by default; an
  /// editing bar ([editingBar]) and [CYLSearchBarMode.multiple] never show it. A tap submits the text ([onSubmitted]), also when
  /// the text is empty.
  final bool showsSearchButton;

  /// Whether the default search button shows an icon in a filled capsule (the default) or a title (`searchButtonStyle`).
  final CYLSearchBarSearchButtonStyle searchButtonStyle;

  /// The title of the default search button; null is the localized "Search" (`searchButtonTitle`).
  final String? searchButtonTitle;

  /// The Flutter asset key of the default search button's icon in the icon style; null (the default) or empty is the core's built-in
  /// magnifier (`searchButtonImage`).
  final String? searchButtonImage;

  /// Called with the text instead of the default submit when the default search button is tapped (`searchButtonHandler`).
  final ValueChanged<String>? searchButtonHandler;

  /// The field focuses itself (and the keyboard shows) every time the bar appears on screen, like a `viewDidAppear`: the first
  /// entry, a tab switch, a push and pop and the return from the background. The native core handles attach, visibility and
  /// resume; this widget adds the route (the route above this one was popped) and [AppLifecycleState.resumed] by sending a
  /// `focus` call. Page-depth rule (owner, 2026-11-26): it focuses only on a second-level or deeper page, never on a
  /// first-level one: the route is not the first of its navigator (`ModalRoute.isFirst`); the depth travels to the native core
  /// as `pageDepth`, and this widget sends no `focus` call on a first route. Default false.
  final bool focusesOnAppear;

  /// The bar sits in a navigation bar the core creates (`CYLSearchNavigationBar`, 44 pt high, the field 36 pt) instead of
  /// being a plain view: the page always has its search bar in a navigation bar. Place it as the `Scaffold.appBar` of
  /// a `PreferredSize` 44 pt high. Read when the platform view is created. Default true, as on iOS; pass false to keep the bar a
  /// plain view where it is laid out. The editing bar ([editingBar]) and [CYLSearchBarMode.multiple] are never embedded.
  final bool embedsInNavigationBar;

  /// With [embedsInNavigationBar]: the navigation bar has the back button of a second-level page on its leading side and
  /// the search bar takes the width that is left; a tap calls [onBackPressed]. Read when the platform view is created.
  /// Default false.
  final bool showsBackButton;

  /// The back button of the navigation bar was tapped ([showsBackButton]): pop the route.
  final VoidCallback? onBackPressed;

  /// With [showsBackButton]: the bar starts whole (no back button) and the back button slides in while the width shrinks, the
  /// continuation of the first-level bar that pushed this page (native `CYLSearchBarView.showBackButton(animated)`); a later
  /// change of [showsBackButton] animates too. False: the button is in at once. Default true.
  final bool animatesBackButton;

  /// First-level page (with [embedsInNavigationBar]): the bar is shown whole and a tap on its field does not edit. The native core
  /// brings the back button in (animated) and calls [onFirstLevelTap], where the page pushes the second-level search page, whose
  /// bar sets [showsBackButton]. Default false.
  final bool pushesOnTap;

  /// The first-level field was tapped ([pushesOnTap]): push the second-level search page.
  final VoidCallback? onFirstLevelTap;

  /// The items appended after the text, in order (iOS `addItem(_:)`).
  final List<CYLSearchBarItem> items;

  /// An item was tapped, with its index (iOS `searchBarView(_:didSelect:)`), after the item's own `onTap`.
  final void Function(CYLSearchBarItem item, int index)? onItemSelected;

  /// The placeholder (iOS `placeholder`).
  final String? placeholder;

  /// The text (iOS `text`); null keeps what the user typed. A value is applied once, when it changes: to put the same
  /// value back after the person typed, call [CYLSearchBarWidgetController.setText].
  final String? text;

  /// Shows Cancel after the field (iOS `showsCancelButton`).
  final bool showsCancelButton;

  /// The field's shadow, 0 to 1 (iOS `fieldShadowOpacity`).
  final double fieldShadowOpacity;

  /// [CYLSearchBarMode.single]: the text changed (iOS `searchBarView(_:textDidChange:)`).
  final ValueChanged<String>? onTextChanged;

  /// The search key or the submit button (iOS `searchBarViewSearchButtonClicked(_:)`), with the text.
  final ValueChanged<String>? onSubmitted;

  /// Cancel was tapped (iOS `searchBarViewCancelButtonClicked(_:)`).
  final VoidCallback? onCancel;

  /// Whether a tap may start editing; false uses the bar as a button, reported by [onTapWhileNotEditable] (a fixed answer
  /// to iOS `searchBarViewShouldBeginEditing(_:)`). Default true.
  final bool isEditable;

  /// Editing started (iOS `searchBarViewDidBeginEditing(_:)`).
  final VoidCallback? onBeginEditing;

  /// Editing ended (iOS `searchBarViewDidEndEditing(_:)`).
  final VoidCallback? onEndEditing;

  /// The bar was tapped while [isEditable] is false (iOS `searchBarViewDidTapWhileNotEditable(_:)`).
  final VoidCallback? onTapWhileNotEditable;

  /// The voice button was tapped (iOS `searchBarViewVoiceButtonClicked(_:)`); [showsVoiceButton] shows it.
  final VoidCallback? onVoiceButtonTap;

  /// The button of [navigationIcon] or [navigationImage] was tapped (iOS `searchBarViewNavigationButtonClicked(_:)`).
  final VoidCallback? onNavigationButtonTap;

  /// The field opened or closed (iOS `searchBarView(_:didChangeIconified:)`; see [isIconified]).
  final ValueChanged<bool>? onIconifiedChanged;

  // The settings below are null by default, which keeps what the native core has. Only the Android bridge reads them so far, but for `navigationImage` and
  // `navigationAccessibilityLabel`, which iOS reads too.

  /// The color of the text cursor (iOS `cursorColor`; Android needs API 29).
  final Color? cursorColor;

  /// The height of the field (iOS `fieldHeight`).
  final double? fieldHeight;

  /// The space around the field (iOS `contentInsets`).
  final EdgeInsets? contentInsets;

  /// The width of the field border (iOS `fieldBorderWidth`).
  final double? fieldBorderWidth;

  /// The tint of the magnifier (iOS `searchIconTintColor`).
  final Color? searchIconTintColor;

  /// The icon and title color of items without their own (iOS `itemTintColor`).
  final Color? itemTintColor;

  /// An asset drawn behind the content of the field (iOS `fieldBackgroundImage`).
  final String? fieldBackgroundImage;

  /// Whether Cancel ends editing (iOS `cancelButtonEndsEditing`).
  final bool? cancelButtonEndsEditing;

  /// Whether Cancel clears the text (iOS `clearsTextOnCancel`).
  final bool? clearsTextOnCancel;

  /// Whether ending editing clears the text (iOS `clearsTextOnEndEditing`).
  final bool? clearsTextOnEndEditing;

  /// A built-in navigation button before the field (iOS `navigationIcon`).
  final CYLSearchBarNavigationIcon? navigationIcon;

  /// An asset for the navigation button; it wins over [navigationIcon] (iOS `navigationImage`).
  final String? navigationImage;

  /// What a screen reader reads for the navigation button (iOS `navigationAccessibilityLabel`).
  final String? navigationAccessibilityLabel;

  /// A circle behind the navigation icon (iOS `navigationBackgroundColor`).
  final Color? navigationBackgroundColor;

  /// The shadow of that circle, 0 to 1 (iOS `navigationShadowOpacity`).
  final double? navigationShadowOpacity;

  /// Shows the voice button while the text is empty (iOS `showsVoiceButton`).
  final bool? showsVoiceButton;

  /// An asset for the voice button (iOS `voiceImage`).
  final String? voiceImage;

  /// Shows the submit button while there is text (iOS `showsSubmitButton`).
  final bool? showsSubmitButton;

  /// An asset for the submit button (iOS `submitImage`).
  final String? submitImage;

  /// An asset for the clear button (iOS `clearImage`).
  final String? clearImage;

  /// The keyboard (iOS `keyboardType`). Sent: text, e-mail address, URL, phone, number and decimal number; any
  /// other type is sent as text.
  final TextInputType? keyboardType;

  /// The return key (iOS `returnKeyType`). Android knows search, go, done, send and next; another value keeps the
  /// key the core has.
  final TextInputAction? returnKeyType;

  /// Automatic capitalization (iOS `autocapitalizationType`).
  final TextCapitalization? autocapitalizationType;

  /// Autocorrection (iOS `autocorrectionType`).
  final CYLTextAutocorrectionType? autocorrectionType;

  /// Hides the typed characters (iOS `isSecureTextEntry`).
  final bool? isSecureTextEntry;

  /// The longest text a person can type, 0 for no limit (iOS `maximumTextLength`).
  final int? maximumTextLength;

  /// Shows only a search button instead of the field (iOS `isIconified`). The native view follows a new value; the
  /// user opens and closes the field in between, reported by [onIconifiedChanged].
  final bool? isIconified;

  /// Whether the field closes to its icon when editing ends with no text (iOS `iconifiedByDefault`).
  final bool? iconifiedByDefault;

  /// How the field opens and closes (iOS `expansionAnimation`).
  final CYLSearchBarExpansionAnimation? expansionAnimation;

  /// Where the button of an iconified bar sits (iOS `iconPosition`).
  final CYLSearchBarIconPosition? iconPosition;

  /// The length of the opening and closing animations (iOS `animationDuration`).
  final Duration? animationDuration;

  /// [CYLSearchBarMode.multiple]: a shorter search is dropped (iOS `minimumTextLength`).
  final int? minimumTextLength;

  /// [CYLSearchBarMode.multiple]: the color of the indicator (iOS `searchIndicatorColor`).
  final Color? searchIndicatorColor;

  /// [CYLSearchBarMode.multiple]: the opacity of unselected searches (iOS `unselectedSearchAlpha`).
  final double? unselectedSearchAlpha;

  /// [CYLSearchBarMode.multiple]: the width of the field of a new search (iOS `searchFieldWidth`).
  final double? searchFieldWidth;

  /// [CYLSearchBarMode.multiple]: an asset for the new search button (iOS `newSearchImage`).
  final String? newSearchImage;

  /// [CYLSearchBarMode.multiple]: an asset for the remove button (iOS `removeSearchImage`).
  final String? removeSearchImage;

  /// Whether a touch outside the bar hides the keyboard (iOS `dismissesKeyboardOnOutsideTouch`).
  final bool? dismissesKeyboardOnOutsideTouch;

  /// Shows Cancel while the bar is being edited, also when [showsCancelButton] is false (iOS and Android
  /// `showsCancelButtonWhenEditing`).
  final bool? showsCancelButtonWhenEditing;

  /// Whether the whole text is selected when the field gets the focus, as a browser's address field does (Android
  /// `selectsAllOnFocus`). Null (the default) keeps the core's value: false, or true with [urlFieldInput]. Android
  /// and iOS.
  final bool? selectsAllOnFocus;

  /// Whether the field holds an address (Android `isURLField`); a [CYLSearchView] records a submitted text of such a
  /// field as its completed address. Null (the default) keeps the core's value: false, or true with [urlFieldInput].
  /// Android and iOS.
  final bool? isURLField;

  /// Whether Cancel stays enabled while the field is not being edited (iOS and Android `alwaysEnablesCancelButton`,
  /// QMUI `qmui_alwaysEnableCancelButton`); false disables it until the field has the focus.
  final bool? alwaysEnablesCancelButton;

  /// Whether the bar is a list's header item (iOS and Android `usedAsTableHeaderView`, QMUI
  /// `qmui_usedAsTableHeaderView`), such as the [CYLSearchListView.searchBar].
  final bool? usedAsTableHeaderView;

  /// The titles of the scope bar under the field (iOS `scopeButtonTitles`, Android `scopeButtonTitles`); null or empty has
  /// none. The first title is selected. The native bar grows by the scope bar's height (36 on Android), so give the
  /// widget that much more room.
  final List<String>? scopeButtonTitles;

  /// The progress of a page load, 0 to 1, that animates the search icon (Android `searchIconLoadProgress`): from the start
  /// of the load (above 0) to its end (1) the icon plays, and at 0 or 1 it rests. To follow a [CYLSearchPageLoadState]
  /// leave it null and call [CYLSearchBarWidgetController.bindLoadState]. Android only so far.
  final double? searchIconLoadProgress;

  /// The animation engine that plays the search icon, one of [CYLSearchIconEngines] (Android
  /// `preferredSearchIconEngine`). Null takes the engine the app loaded; when the app loaded several, name one here, else
  /// none plays. Android only so far.
  final String? preferredSearchIconEngine;

  /// Whether, when no engine plays the icon, the static magnifier is drawn frame by frame while the page loads (Android
  /// `searchIconAnimatesFramesWithoutEngine`; native default true). Android only so far.
  final bool? searchIconAnimatesFramesWithoutEngine;

  /// A scope button of [scopeButtonTitles] was selected, by index (the value-changed event of iOS `segmentedControl`,
  /// Android `segmentedControl`'s checked-change listener).
  final ValueChanged<int>? onScopeButtonSelected;

  @override
  State<CYLSearchBarView> createState() => _CYLSearchBarViewState();
}

/// The BottomSearchBar's height: 44, or more so that the field's 17 text is not cut at a large system font size.
@visibleForTesting
double cylBottomSearchBarHeight(TextScaler scaler) => math.max(44, (scaler.scale(17) * 1.2).ceilToDouble() + 12);

/// The space below a BottomSearchBar while the keyboard is up, so that it never drops as the keyboard starts to show:
/// `keyboard` is the window's inset, `restBelow` the room between the page and the window's bottom with the keyboard down,
/// `restInset` the bar's space below it then. A `resized` page (a Scaffold that ends at the keyboard) moves up by itself.
@visibleForTesting
double cylBottomSearchBarKeyboardGap(
    {required double keyboard, required double restBelow, required double restInset, required bool resized}) {
  final hostBelow = resized ? math.max(restBelow, keyboard) : restBelow;
  return math.max(restBelow + restInset, keyboard + _CYLSearchBottomBarHost._keyboardGap) - hostBelow;
}

// The page of an installed BottomSearchBar: the list, the fade behind the bar and the bar.
class _CYLSearchBottomBarHost extends StatefulWidget {
  const _CYLSearchBottomBarHost(
      {required this.bar,
      required this.scrollView,
      required this.fadeColor,
      required this.restingGap,
      required this.sideInset,
      required this.coveredHeight});

  // The side margin the native view draws itself.
  static const double _nativeSideInset = 12;
  static const double _keyboardGap = 8;
  static const double _fadeHeight = 36;

  final Widget bar;
  final Widget scrollView;
  final Color? fadeColor;
  final double restingGap;
  final double sideInset;
  final double coveredHeight;

  @override
  State<_CYLSearchBottomBarHost> createState() => _CYLSearchBottomBarHostState();
}

class _CYLSearchBottomBarHostState extends State<_CYLSearchBottomBarHost> with WidgetsBindingObserver {
  // With the keyboard down: the room between the page's bottom and the window's, and the bar's space below it.
  double _restBelow = 0;
  double? _restInset;
  // The page's height with the keyboard down: a lower one means the page was resized for the keyboard.
  double? _restHeight;
  // The width that height was built at: after a rotation it says nothing.
  double? _restWidth;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // A Scaffold with extendBody keeps the page's constraints and MediaQuery while a low keyboard moves.
  @override
  void didChangeMetrics() => setState(() {});

  // A page that ends at the keyboard has moved: only the other measures are of its place at rest.
  void _measureBelow(bool keyboardUp, bool resized) {
    if (!mounted || (keyboardUp && resized)) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final view = View.of(context);
    final window = view.physicalSize.height / view.devicePixelRatio;
    final below = math.max(0.0, window - box.localToGlobal(Offset(0, box.size.height)).dy);
    if ((below - _restBelow).abs() <= 0.5) return;
    if (keyboardUp) {
      setState(() => _restBelow = below);
    } else {
      _restBelow = below;
    }
  }

  // LayoutBuilder: a host that resizes for the keyboard changes only the constraints here.
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
        final media = MediaQuery.of(context);
        // The window's own inset: a Scaffold that resizes for the keyboard removes it from its body's MediaQuery.
        final keyboardUp = View.of(context).viewInsets.bottom > 0;
        final view = View.of(context);
        final rest = _restWidth == constraints.maxWidth ? _restHeight : null;
        final resized = rest == null ? media.viewInsets.bottom == 0 : constraints.maxHeight < rest - 0.5;
        WidgetsBinding.instance.addPostFrameCallback((_) => _measureBelow(keyboardUp, resized));
        final inset = math.max(media.padding.bottom, widget.coveredHeight) + widget.restingGap;
        if (!keyboardUp) {
          _restInset = inset;
          _restHeight = constraints.maxHeight;
          _restWidth = constraints.maxWidth;
        }
        final gap = keyboardUp
            ? cylBottomSearchBarKeyboardGap(
                keyboard: view.viewInsets.bottom / view.devicePixelRatio,
                restBelow: _restBelow,
                restInset: _restInset ?? widget.coveredHeight + widget.restingGap,
                resized: resized)
            : inset;
        final height = cylBottomSearchBarHeight(MediaQuery.textScalerOf(context));
        const fadeHeight = _CYLSearchBottomBarHost._fadeHeight;
        final covered = gap + height;
        // The fade ends where a floating tab bar begins (iOS): nothing is painted under it. Once a keyboard has moved the
        // bar, or the page was resized for it, the strip reaches the page's bottom, behind the keyboard too (iOS).
        final lift = keyboardUp && (resized || gap > (_restInset ?? inset) + 0.5) ? 0.0 : widget.coveredHeight;
        final side = math.max(0.0, widget.sideInset - _CYLSearchBottomBarHost._nativeSideInset);
        final color = widget.fadeColor == CYLSearchBarView.pageFadeColor
            ? Theme.of(context).scaffoldBackgroundColor
            : widget.fadeColor;
        // The last row ends above the fade, not under it (iOS).
        final listInset = color == null ? covered : covered + fadeHeight;
        return Stack(children: <Widget>[
          Positioned.fill(
            child: MediaQuery(
              data: media.copyWith(padding: media.padding.copyWith(bottom: listInset)),
              child: widget.scrollView,
            ),
          ),
          if (color != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: lift,
              height: covered + fadeHeight - lift,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[color.withValues(alpha: 0), color],
                      stops: <double>[0, fadeHeight / (covered + fadeHeight - lift)],
                    ),
                  ),
                ),
              ),
            ),
          // The opaque strip takes its own taps, so none reaches a row hidden under it (iOS).
          if (color != null)
            Positioned(
                left: 0,
                right: 0,
                bottom: lift,
                height: covered - lift,
                child: const AbsorbPointer(child: SizedBox.expand())),
          // Inside the left and right safe areas (a landscape cutout or navigation bar), as on iOS.
          Positioned(
              left: media.padding.left + side,
              right: media.padding.right + side,
              bottom: gap,
              height: height,
              child: widget.bar),
        ]);
      });
}

class _CYLSearchBarViewState extends State<CYLSearchBarView> with WidgetsBindingObserver {
  MethodChannel? _channel;
  late bool _showsLeading = widget.showsLeadingView;
  late bool _showsTrailing = widget.showsTrailingAccessoryViews;
  bool _animatesAccessories = false;
  Animation<double>? _secondaryAnimation;
  bool _routeWasCurrent = true;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_controllerChanged);
    WidgetsBinding.instance.addObserver(this);
  }

  // focusesOnAppear: the return from the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _focusIfAppearing();
  }

  // focusesOnAppear: the route above this one was popped (its secondary animation is dismissed again).
  void _secondaryAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed) _focusIfAppearing();
  }

  // A first-level bar that pushed (pushesOnTap) is whole again once the second-level page is popped (its route is current again, a
  // dependency change of ModalRoute whatever route class pushed): the native core takes the back button out and the width back to
  // full (Android; iOS has no such method, the system push owns the back button there).
  void _restoreAfterPush() {
    final current = ModalRoute.of(context)?.isCurrent ?? true;
    final returned = current && !_routeWasCurrent;
    _routeWasCurrent = current;
    if (returned && widget.pushesOnTap && !widget.showsBackButton) {
      _channel?.invokeMethod<void>('hideBackButton').catchError((Object _) {});
    }
  }

  void _watchRoute() {
    final animation = ModalRoute.of(context)?.secondaryAnimation;
    if (animation == _secondaryAnimation) return;
    _secondaryAnimation?.removeStatusListener(_secondaryAnimationStatus);
    _secondaryAnimation = animation?..addStatusListener(_secondaryAnimationStatus);
  }

  // The page-depth rule of focusesOnAppear: 0 on the first route of its navigator, 1 on any later route (Navigator.canPop).
  int get _pageDepth => ModalRoute.of(context)?.isFirst == false ? 1 : 0;

  void _focusIfAppearing() {
    if (!widget.focusesOnAppear || !mounted) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    if (_pageDepth == 0) return;
    _channel?.invokeMethod<void>('focus');
  }

  void _controllerChanged() {
    final controller = widget.controller;
    if (controller == null) return;
    setState(() {
      _showsLeading = controller._showsLeadingView ?? _showsLeading;
      _showsTrailing = controller._showsTrailingAccessoryViews ?? _showsTrailing;
      _animatesAccessories = controller._animatesAccessoryViews;
    });
  }

  // The app-wide default this bar was created with.
  final CYLSearchBarAppearance _defaultAppearance = CYLSearchBarAppearance.defaultAppearance;

  Map<String, Object?> get _parameters => cylSearchBarViewParameters(widget,
      brightness: Theme.of(context).brightness, pageDepth: _pageDepth, defaultAppearance: _defaultAppearance);

  void _created(int id) {
    final channel = MethodChannel(CYLSearchViewTypes.channel(id));
    channel.setMethodCallHandler(_handle);
    widget.controller?.attach(channel);
    setState(() => _channel = channel);
    // The native view has the creation parameters; a change made before it existed reaches it now.
    channel.invokeMethod<void>('update', _parameters);
  }

  Future<Object?> _handle(MethodCall call) async {
    if (call.method == 'shouldSubmitText') return cylSearchBarViewShouldSubmit(widget, call);
    cylSearchBarViewDispatch(widget, call);
    return null;
  }

  @override
  void didUpdateWidget(CYLSearchBarView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_controllerChanged);
      oldWidget.controller?.attach(null);
      widget.controller?.addListener(_controllerChanged);
      widget.controller?.attach(_channel);
    }
    // A changed flag of the widget wins over an earlier call of the controller.
    if (oldWidget.showsLeadingView != widget.showsLeadingView) _showsLeading = widget.showsLeadingView;
    if (oldWidget.showsTrailingAccessoryViews != widget.showsTrailingAccessoryViews) _showsTrailing = widget.showsTrailingAccessoryViews;
    _channel?.invokeMethod<void>('update', _parameters);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _watchRoute();
    _restoreAfterPush();
    _channel?.invokeMethod<void>('update', _parameters);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _secondaryAnimation?.removeStatusListener(_secondaryAnimationStatus);
    widget.controller?.removeListener(_controllerChanged);
    widget.controller?.attach(null);
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  /// One accessory slot: nothing while hidden, the widget with its margins while shown, animated in width when asked.
  Widget _accessory(List<Widget> children, bool shows, EdgeInsets margins) {
    final content = children.isNotEmpty && shows
        ? Padding(padding: margins, child: Row(mainAxisSize: MainAxisSize.min, children: children))
        : const SizedBox.shrink();
    return _animatesAccessories
        ? AnimatedSize(duration: const Duration(milliseconds: 250), curve: Curves.easeInOut, child: content)
        : content;
  }

  @override
  Widget build(BuildContext context) => Row(
        // The row's structure never changes, so the native view is not created again when an accessory comes or goes.
        children: <Widget>[
          _accessory(<Widget>[if (widget.leadingView != null) widget.leadingView!], _showsLeading, widget.leadingViewMargins),
          Expanded(child: _platformView(CYLSearchViewTypes.searchBarView, _parameters, _created)),
          _accessory(widget.trailingAccessoryViews, _showsTrailing, widget.trailingAccessoryViewsMargins),
        ],
      );
}

/// The parameters a [CYLSearchView] sends to its native view, at creation and on every update. `brightness` is the
/// app's theme brightness: the native view uses its light or dark colors, whatever the system setting is.
@visibleForTesting
Map<String, Object?> cylSearchViewParameters(CYLSearchView widget,
    {Brightness brightness = Brightness.light, String? query, List<String> history = const <String>[]}) {
  final settings = _pageSettings(widget, query ?? widget.query ?? '', history);
  return <String, Object?>{
      if (settings.isNotEmpty) 'pageSettings': settings,
      if (widget.onNavigationButtonTap != null) 'handlesNavigationButton': true,
      if (widget.contentView != null) 'reportsContent': true,
      'brightness': brightness.name,
      'results': widget.results,
      'refreshEnabled': widget.refreshEnabled,
      'refreshTriggerMode': widget.refreshTriggerMode.name,
      'suggestions': widget.suggestions,
      'suggestionStyle': widget.suggestionStyle.name,
      'placeholder': widget.placeholder,
      'query': widget.query,
      'showsSuggestionsForEmptyQuery': widget.showsSuggestionsForEmptyQuery,
      'submitsOnSuggestionSelection': widget.submitsOnSuggestionSelection,
      'showsEmptyResultsPlaceholder': widget.showsEmptyResultsPlaceholder,
      'showsCopiedTextTag': widget.showsCopiedTextTag,
      'emptyResultsScenario': widget.emptyResultsScenario.name,
      'suggestionCachePolicy': widget.suggestionCachePolicy.name,
      'suggestionCacheName': widget.suggestionCacheName,
      if (widget.suggestionCache != null) 'ownsSuggestionCache': true,
      if (widget.clearsQueryOnClose != null) 'clearsQueryOnClose': widget.clearsQueryOnClose,
      'focusesSearchFieldOnShow': widget.focusesSearchFieldOnShow,
      'showsSuggestionCacheHeader': widget.showsSuggestionCacheHeader,
      'suggestionsFoldControlPosition': widget.suggestionsFoldControlPosition.name,
      'suggestionsFoldControlContent': widget.suggestionsFoldControlContent.name,
      'suggestionsFoldedRowCount': widget.suggestionsFoldedRowCount,
      'highlightsResultMatches': widget.highlightsResultMatches,
      'resultMatchHighlightColor': widget.resultMatchHighlightColor?.toARGB32(),
      'noResultsText': widget.noResultsText,
      'scrimColor': widget.scrimColor?.toARGB32(),
      'supportsSwipeToDismissSearch': widget.supportsSwipeToDismissSearch,
      'showsHistoryAndSuggestionsLaunchView': widget.showsHistoryAndSuggestionsLaunchView,
      'suggestionsSectionTitle': widget.suggestionsSectionTitle,
      'showsLaunchViewUntilTextChanges': widget.showsLaunchViewUntilTextChanges,
      'urlFieldInput': widget.urlFieldInput,
      if (widget.selectsAllOnFocus != null) 'selectsAllOnFocus': widget.selectsAllOnFocus,
      if (widget.isURLField != null) 'isURLField': widget.isURLField,
    };
}

// The optional settings of the search page that are set, under their iOS names (Android `CYLSearchViewSettings`).
Map<String, Object?> _pageSettings(CYLSearchView widget, String query, List<String> history) {
  final filter = widget.suggestionFilter;
  final header = widget.resultsHeaderTitleProvider?.call(query);
  return <String, Object?>{
    if (widget.resultsHeaderTextColor != null) 'resultsHeaderTextColor': widget.resultsHeaderTextColor!.toARGB32(),
    'resultsHeaderTitle': ?header,
    if (header != null) 'resultsHeaderQuery': query,
    if (widget.dividerColor != null) 'dividerColor': widget.dividerColor!.toARGB32(),
    if (filter != null) 'suggestionFilter': true,
    if (filter != null)
      'suggestionMatches': <String>{...history, ...widget.suggestions}.where((item) => filter(item, query)).toList(),
    if (widget.suggestionImage != null) 'suggestionImage': widget.suggestionImage,
    if (widget.suggestionImageTintColor != null) 'suggestionImageTintColor': widget.suggestionImageTintColor!.toARGB32(),
    if (widget.suggestionBackgroundColor != null) 'suggestionBackgroundColor': widget.suggestionBackgroundColor!.toARGB32(),
    if (widget.suggestionTextColor != null) 'suggestionTextColor': widget.suggestionTextColor!.toARGB32(),
    if (widget.suggestionLineBreakMode != null) 'suggestionLineBreakMode': widget.suggestionLineBreakMode!.name,
    if (widget.suggestionCacheFooterTitle != null) 'suggestionCacheFooterTitle': widget.suggestionCacheFooterTitle,
    if (widget.showsEmptySuggestionsPlaceholder != null)
      'showsEmptySuggestionsPlaceholder': widget.showsEmptySuggestionsPlaceholder,
    if (widget.emptySuggestionsScenario != null) 'emptySuggestionsScenario': widget.emptySuggestionsScenario!.name,
    if (widget.animationDuration != null) 'animationDuration': widget.animationDuration,
    if (widget.closesOnSubmit != null) 'closesOnSubmit': widget.closesOnSubmit,
    if (widget.backgroundColor != null) 'backgroundColor': widget.backgroundColor!.toARGB32(),
    if (widget.showsSuggestionsLaunchView != null) 'showsSuggestionsLaunchView': widget.showsSuggestionsLaunchView,
    if (widget.alwaysShowsSearchResultsController != null)
      'alwaysShowsSearchResultsController': widget.alwaysShowsSearchResultsController,
    if (widget.showsVoiceButton != null) 'showsVoiceButton': widget.showsVoiceButton,
  };
}

/// Calls the [CYLSearchView] callback of an event from its native view.
@visibleForTesting
void cylSearchViewDispatch(CYLSearchView widget, MethodCall call) {
  final arguments = (call.arguments as Map<Object?, Object?>?) ?? const <Object?, Object?>{};
  switch (call.method) {
    case 'textDidChange':
      widget.onTextChanged?.call(arguments['text'] as String? ?? '');
    case 'didSubmit':
      widget.onSubmitted?.call(arguments['text'] as String? ?? '');
    case 'didSelectSuggestion':
      widget.onSuggestionSelected?.call(arguments['suggestion'] as String? ?? '', arguments['index'] as int? ?? 0);
    case 'willShow':
      widget.onWillShow?.call();
    case 'didShow':
      widget.onDidShow?.call();
    case 'willClose':
      widget.onWillClose?.call();
    case 'historyDidChange':
      widget.onHistoryChanged?.call((arguments['history'] as List<Object?>?)?.whereType<String>().toList() ?? const <String>[]);
    case 'didClose':
      widget.onClose?.call();
    case 'willShowEmptyView':
      widget.onWillShowEmptyView?.call();
    case 'didChangeFocus':
      widget.onFocusChanged?.call(arguments['focused'] == true);
    case 'voiceButtonClicked':
      widget.onVoiceButtonTap?.call();
    case 'navigationButtonClicked':
      widget.onNavigationButtonTap?.call();
    case 'didSelectResult':
      widget.onSelectResult?.call(arguments['result'] as String? ?? '', arguments['index'] as int? ?? 0);
    case 'refresh':
      widget.onRefresh?.call();
  }
}

/// The parameters a [CYLSearchBarView] sends to its native view, at creation and on every update (`brightness`: see
/// [cylSearchViewParameters]).
@visibleForTesting
Map<String, Object?> cylSearchBarViewParameters(CYLSearchBarView widget,
        {Brightness brightness = Brightness.light, int pageDepth = 0, CYLSearchBarAppearance? defaultAppearance}) =>
    <String, Object?>{
      'brightness': brightness.name,
      'mode': widget.mode.name,
      'searches': widget.searches,
      'placeholder': widget.placeholder,
      'text': widget.text,
      'showsCancelButton': widget.showsCancelButton,
      'fieldShadowOpacity': widget.fieldShadowOpacity,
      'searchBarStyle': widget.searchBarStyle.name,
      'showsSearchIcon': widget.showsSearchIcon,
      'navigationFieldStyle': widget.navigationFieldStyle,
      if (widget.bottomSearchBarStyle) 'bottomSearchBarStyle': true,
      'showsBackForwardButtons': widget.showsBackForwardButtons,
      'canGoBack': widget.canGoBack,
      'canGoForward': widget.canGoForward,
      'backForwardButtonStyle': widget.backForwardButtonStyle.name,
      'cancelButtonStyle': widget.cancelButtonStyle.name,
      'searchEngineURLTemplate': widget.searchEngineURLTemplate,
      'urlFieldInput': widget.urlFieldInput,
      'isLoading': widget.isLoading,
      'showsSearchButton': widget.showsSearchButton,
      'searchButtonStyle': widget.searchButtonStyle.name,
      'searchButtonTitle': widget.searchButtonTitle,
      'searchButtonImage': widget.searchButtonImage,
      'hasSearchButtonHandler': widget.searchButtonHandler != null,
      'focusesOnAppear': widget.focusesOnAppear,
      'pageDepth': pageDepth,
      // The editing bar and the multi search field are never moved into a navigation bar (iOS and Android core rule).
      'embedsInNavigationBar': widget.embedsInNavigationBar &&
          !widget.editingBar &&
          !widget.bottomSearchBarStyle &&
          widget.mode != CYLSearchBarMode.multiple,
      'showsBackButton': widget.showsBackButton,
      'animatesBackButton': widget.animatesBackButton,
      'pushesOnTap': widget.pushesOnTap,
      'items': widget.items.map((item) => item.toMap()).toList(),
      'editingBar': widget.editingBar,
      'actionTitle': widget.actionTitle,
      'placeholderColor': widget.placeholderColor?.toARGB32(),
      'textColor': widget.textColor?.toARGB32(),
      'fontSize': widget.fontSize,
      'centersPlaceholder': widget.centersPlaceholder,
      'textFieldMargins': _insetsList(widget.textFieldMargins),
      'activeTextFieldMargins': _insetsList(widget.activeTextFieldMargins ?? widget.textFieldMargins),
      'cancelButtonMargins': _insetsList(widget.cancelButtonMargins),
      'activeCancelButtonMargins': _insetsList(widget.activeCancelButtonMargins ?? widget.cancelButtonMargins),
      'cancelButtonFontSize': widget.cancelButtonFontSize,
      'appearance': _appearanceOf(widget, defaultAppearance)?.toMap(),
      if (widget.usesDefaultAppearance) 'usesDefaultAppearance': true,
      if (widget.preset != null) 'preset': widget.preset!.name,
      if (widget.shouldSubmitText != null) 'asksBeforeSubmit': true,
      if (widget.searchButtonItem != null) 'searchButtonLook': widget.searchButtonItem!.toMap(),
      'options': _barOptions(widget),
    };

// The optional settings that are set, under their iOS names; the native bridges apply them after everything else.
Map<String, Object?> _barOptions(CYLSearchBarView widget) => <String, Object?>{
      if (!widget.isEditable) 'isEditable': false,
      if (widget.cursorColor != null) 'cursorColor': widget.cursorColor!.toARGB32(),
      if (widget.fieldHeight != null) 'fieldHeight': widget.fieldHeight,
      if (widget.contentInsets != null) 'contentInsets': _insetsList(widget.contentInsets!),
      if (widget.fieldBorderWidth != null) 'fieldBorderWidth': widget.fieldBorderWidth,
      if (widget.searchIconTintColor != null) 'searchIconTintColor': widget.searchIconTintColor!.toARGB32(),
      if (widget.itemTintColor != null) 'itemTintColor': widget.itemTintColor!.toARGB32(),
      if (widget.fieldBackgroundImage != null) 'fieldBackgroundImage': widget.fieldBackgroundImage,
      if (widget.cancelButtonEndsEditing != null) 'cancelButtonEndsEditing': widget.cancelButtonEndsEditing,
      if (widget.clearsTextOnCancel != null) 'clearsTextOnCancel': widget.clearsTextOnCancel,
      if (widget.clearsTextOnEndEditing != null) 'clearsTextOnEndEditing': widget.clearsTextOnEndEditing,
      if (widget.navigationIcon != null) 'navigationIcon': widget.navigationIcon!.name,
      if (widget.navigationImage != null) 'navigationImage': widget.navigationImage,
      if (widget.navigationAccessibilityLabel != null) 'navigationAccessibilityLabel': widget.navigationAccessibilityLabel,
      if (widget.navigationBackgroundColor != null) 'navigationBackgroundColor': widget.navigationBackgroundColor!.toARGB32(),
      if (widget.navigationShadowOpacity != null) 'navigationShadowOpacity': widget.navigationShadowOpacity,
      if (widget.showsVoiceButton != null) 'showsVoiceButton': widget.showsVoiceButton,
      if (widget.voiceImage != null) 'voiceImage': widget.voiceImage,
      if (widget.showsSubmitButton != null) 'showsSubmitButton': widget.showsSubmitButton,
      if (widget.submitImage != null) 'submitImage': widget.submitImage,
      if (widget.clearImage != null) 'clearImage': widget.clearImage,
      if (widget.keyboardType != null) 'keyboardType': _keyboardName(widget.keyboardType!),
      if (widget.returnKeyType != null) 'returnKeyType': widget.returnKeyType!.name,
      if (widget.autocapitalizationType != null) 'autocapitalizationType': widget.autocapitalizationType!.name,
      if (widget.autocorrectionType != null) 'autocorrectionType': widget.autocorrectionType!.name,
      if (widget.isSecureTextEntry != null) 'isSecureTextEntry': widget.isSecureTextEntry,
      if (widget.maximumTextLength != null) 'maximumTextLength': widget.maximumTextLength,
      if (widget.isIconified != null) 'isIconified': widget.isIconified,
      if (widget.iconifiedByDefault != null) 'iconifiedByDefault': widget.iconifiedByDefault,
      if (widget.expansionAnimation != null) 'expansionAnimation': widget.expansionAnimation!.name,
      if (widget.iconPosition != null) 'iconPosition': widget.iconPosition!.name,
      if (widget.animationDuration != null) 'animationDuration': widget.animationDuration!.inMicroseconds / Duration.microsecondsPerSecond,
      if (widget.minimumTextLength != null) 'minimumTextLength': widget.minimumTextLength,
      if (widget.searchIndicatorColor != null) 'searchIndicatorColor': widget.searchIndicatorColor!.toARGB32(),
      if (widget.unselectedSearchAlpha != null) 'unselectedSearchAlpha': widget.unselectedSearchAlpha,
      if (widget.searchFieldWidth != null) 'searchFieldWidth': widget.searchFieldWidth,
      if (widget.newSearchImage != null) 'newSearchImage': widget.newSearchImage,
      if (widget.removeSearchImage != null) 'removeSearchImage': widget.removeSearchImage,
      if (widget.dismissesKeyboardOnOutsideTouch != null) 'dismissesKeyboardOnOutsideTouch': widget.dismissesKeyboardOnOutsideTouch,
      if (widget.showsCancelButtonWhenEditing != null) 'showsCancelButtonWhenEditing': widget.showsCancelButtonWhenEditing,
      if (widget.selectsAllOnFocus != null) 'selectsAllOnFocus': widget.selectsAllOnFocus,
      if (widget.isURLField != null) 'isURLField': widget.isURLField,
      if (widget.alwaysEnablesCancelButton != null) 'alwaysEnablesCancelButton': widget.alwaysEnablesCancelButton,
      if (widget.usedAsTableHeaderView != null) 'usedAsTableHeaderView': widget.usedAsTableHeaderView,
      if (widget.scopeButtonTitles != null) 'scopeButtonTitles': widget.scopeButtonTitles,
      if (widget.searchIconLoadProgress != null) 'searchIconLoadProgress': widget.searchIconLoadProgress,
      if (widget.preferredSearchIconEngine != null) 'preferredSearchIconEngine': widget.preferredSearchIconEngine,
      if (widget.searchIconAnimatesFramesWithoutEngine != null) 'searchIconAnimatesFramesWithoutEngine': widget.searchIconAnimatesFramesWithoutEngine,
    };

// The name of a keyboard on the channel.
String _keyboardName(TextInputType type) {
  if (type == TextInputType.emailAddress) return 'emailAddress';
  if (type == TextInputType.url) return 'url';
  if (type == TextInputType.phone) return 'phone';
  if (type.index == TextInputType.number.index) return type.decimal == true ? 'decimal' : 'number';
  return 'text';
}

// The widget's own appearance, over the app-wide default when the bar uses it.
CYLSearchBarAppearance? _appearanceOf(CYLSearchBarView widget, CYLSearchBarAppearance? defaultAppearance) => widget.usesDefaultAppearance
    ? (defaultAppearance ?? CYLSearchBarAppearance.defaultAppearance)._under(widget.appearance)
    : widget.appearance;

/// The answer to a question of the native view: whether [CYLSearchBarView.shouldSubmitText] allows the text.
@visibleForTesting
Future<bool> cylSearchBarViewShouldSubmit(CYLSearchBarView widget, MethodCall call) async {
  final arguments = (call.arguments as Map<Object?, Object?>?) ?? const <Object?, Object?>{};
  return await widget.shouldSubmitText?.call(arguments['text'] as String? ?? '') ?? true;
}

/// Calls the [CYLSearchBarView] callback of an event from its native view.
@visibleForTesting
void cylSearchBarViewDispatch(CYLSearchBarView widget, MethodCall call) {
  final arguments = (call.arguments as Map<Object?, Object?>?) ?? const <Object?, Object?>{};
  switch (call.method) {
    case 'textDidChange':
      widget.onTextChanged?.call(arguments['text'] as String? ?? '');
    case 'didSubmit':
      widget.onSubmitted?.call(arguments['text'] as String? ?? '');
    case 'didCancel':
      widget.onCancel?.call();
    case 'didTapSearchButton':
      widget.searchButtonHandler?.call(arguments['text'] as String? ?? '');
    case 'didTapFirstLevel':
      widget.onFirstLevelTap?.call();
    case 'didTapBackButton':
      widget.onBackPressed?.call();
    case 'didClickBackButton':
      widget.onBackButtonClicked?.call();
    case 'didClickForwardButton':
      widget.onForwardButtonClicked?.call();
    case 'didClickStopButton':
      widget.onStopButtonClicked?.call();
    case 'didSubmitEditing':
      widget.onEditingSubmitted?.call(arguments['text'] as String? ?? '');
    case 'textDidChangeAtIndex':
      widget.onTextChange?.call(arguments['text'] as String? ?? '', arguments['index'] as int? ?? 0);
    case 'didCompleteSearch':
      widget.onCompleteSearch?.call(arguments['text'] as String? ?? '', arguments['index'] as int? ?? 0);
    case 'didRemoveSearch':
      widget.onRemoveSearch?.call(arguments['index'] as int? ?? 0);
    case 'didSelectSearch':
      widget.onSelectSearch?.call(arguments['text'] as String? ?? '', arguments['index'] as int? ?? 0);
    case 'didBeginEditing':
      widget.onBeginEditing?.call();
    case 'didEndEditing':
      widget.onEndEditing?.call();
    case 'didTapWhileNotEditable':
      widget.onTapWhileNotEditable?.call();
    case 'didTapVoiceButton':
      widget.onVoiceButtonTap?.call();
    case 'didTapNavigationButton':
      widget.onNavigationButtonTap?.call();
    case 'didChangeIconified':
      widget.onIconifiedChanged?.call(arguments['iconified'] as bool? ?? false);
    case 'scopeButtonSelected':
      widget.onScopeButtonSelected?.call(arguments['index'] as int? ?? 0);
    case 'didSelectItem':
      final index = arguments['index'] as int? ?? -1;
      if (index < 0 || index >= widget.items.length) return;
      final item = widget.items[index];
      item.onTap?.call(arguments['selected'] as bool? ?? false);
      widget.onItemSelected?.call(item, index);
  }
}

/// CollectionViewClassifyMenu's tag list (iOS and Android `CYLTagListView`, the view of `CYLSearchView`'s tag style) as
/// a widget: the tags wrap like words. It takes the height its tags need at its width, so put it in a scrolling or
/// unbounded column.
class CYLTagListView extends StatefulWidget {
  /// Creates the tag list.
  const CYLTagListView({
    super.key,
    this.tags = const <String>[],
    this.foldControlPosition = CYLTagFoldControlPosition.inline,
    this.foldControlContent = CYLTagFoldControlContent.icon,
    this.foldedRowCount = 2,
    this.tagSubtitles = const <String>[],
    this.titleMaxLines = cylTagTitleSingleLine,
    this.onTagSelected,
    this.tagIds = const <String>[],
    this.selectedIds = const <String>[],
    this.selectionMode = CYLTagSelectionMode.none,
    this.sectionTitle = '',
    this.columns = 0,
    this.backgroundStyle = '',
    this.tagCornerRadius,
    this.tagImages = const <String>[],
    this.tagImageLabels = const <String>[],
    this.showsClearButton = false,
    this.showsRefreshButton = false,
    this.editing = false,
    this.supportsRenaming = false,
    this.onTagToggled,
    this.onTagDeleted,
    this.onTagMoved,
    this.onRenameRequested,
    this.onClearButtonTapped,
    this.onRefreshButtonTapped,
    this.onDraggingChanged,
  });

  /// The tags' ids, one per title (iOS `menuIdentifierForItem(at:)`): kept by renaming and reordering, and reported by
  /// the callbacks. Empty: the titles are the ids.
  final List<String> tagIds;

  /// The subtitle of each tag, parallel to [tags] ('' none). A long press on a tag with one shows it in a small callout with
  /// an arrow (CollectionViewClassifyMenu's `longPressAction` callout, `menuSubtitleForItem`); a tap is unchanged.
  final List<String> tagSubtitles;

  /// The most lines a tag's title may wrap onto: [cylTagTitleSingleLine] (default, one line, truncated), [cylTagTitleUnlimited],
  /// or a count (ClassifyMenu's `titleMaxLines`).
  final int titleMaxLines;

  /// The ids of the selected tags ([CYLTagSelectionMode.multiple]).
  final List<String> selectedIds;

  /// Whether taps select tags (`selectionMode`).
  final CYLTagSelectionMode selectionMode;

  /// The section's header title; with [showsClearButton] or a title, the header shows.
  final String sectionTitle;

  /// More than 0 shows the tags as a grid of that many plain titles per row (CollectionViewClassifyMenu's
  /// `gridStyle(itemsPerRow:)`, the iOS example's discover topics); 0 (default) is the flowing capsule tags.
  final int columns;

  /// The background of every tag: 'liquidGlass' is the Liquid Glass material (flat where the system draws none),
  /// '' or 'flat' (default) the tag's own colors. The one parameter that turns a list into Liquid Glass tags
  /// (CollectionViewClassifyMenu's `backgroundStyle`).
  final String backgroundStyle;

  /// The corner radius of every tag of this list (iOS `CYLSearchTagListStyle.tagCornerRadius`, there for every list):
  /// null is the core's value, a capsule; 0 is square corners. Not used with [columns]. Android only so far.
  final double? tagCornerRadius;

  /// An image after each tag's title, one Flutter asset key per tag ('' for none), shown at its own size: the discover
  /// topics' hot icon. The 2.0x and 3.0x variants beside the asset are used as Flutter does.
  final List<String> tagImages;

  /// The accessibility label of each tag's image, localized, parallel to [tagImages] ('' for none): VoiceOver and
  /// TalkBack read it as the tag's value (for the hot icon, "Hot").
  final List<String> tagImageLabels;

  /// A trash button in the header (iOS `menuShowsClearButton(forSection:)`): [onClearButtonTapped].
  final bool showsClearButton;

  /// A refresh icon (the SF Symbol "arrow.clockwise", a localized VoiceOver label) at the trailing end of the header,
  /// in place of the three dots of the More button: [onRefreshButtonTapped]. One header action: it wins over
  /// [showsClearButton].
  final bool showsRefreshButton;

  /// Editing mode (iOS `setEditing(_:animated:)`): a cross on each tag ([onTagDeleted]) and dragging ([onTagMoved]).
  final bool editing;

  /// While [editing], an edit icon before each cross; it and a title tap call [onRenameRequested] (rename by id and
  /// send the new [tags]).
  final bool supportsRenaming;

  /// A tag was tapped, with its index, id and whether it is now selected ([CYLTagSelectionMode.multiple]).
  final void Function(int index, String id, bool selected)? onTagToggled;

  /// A tag's cross was tapped; the list already dropped it: update [tags] and [tagIds].
  final void Function(int index, String id)? onTagDeleted;

  /// A tag was dragged from one index to another; the list already moved it.
  final void Function(int from, int to)? onTagMoved;

  /// The edit icon or the title of a tag was tapped while [editing] with [supportsRenaming].
  final void Function(int index, String id, String title)? onRenameRequested;

  /// The header's clear button was tapped.
  final VoidCallback? onClearButtonTapped;

  /// The refresh icon of the header was tapped ([showsRefreshButton]).
  final VoidCallback? onRefreshButtonTapped;

  /// A drag of a tag or a smear selection started (true) or ended or was cancelled (false), the counterpart of the mini
  /// program's `reorderingchange` and `smearingchange`. The list already keeps an ancestor scroll view from scrolling with
  /// the drag (a long press wins the pointer in the gesture arena); nothing else is needed in the app.
  final ValueChanged<bool>? onDraggingChanged;

  /// The titles of the tags (`setTagsWithTitles`).
  final List<String> tags;

  /// Where the fold control is (`foldControl.position`): a chevron as the last tag by default.
  final CYLTagFoldControlPosition foldControlPosition;

  /// What the fold control shows (`foldControl.content`).
  final CYLTagFoldControlContent foldControlContent;

  /// The rows shown while folded (`defaultVisibleRows`); 0 shows every row.
  final int foldedRowCount;

  /// A tag was tapped (`tagClickHandler`), with its index and title.
  final void Function(int index, String title)? onTagSelected;

  @override
  State<CYLTagListView> createState() => _CYLTagListViewState();
}

class _CYLTagListViewState extends State<CYLTagListView> {
  MethodChannel? _channel;

  /// Until the native view reports its height: about one row of tags.
  double _height = 44;

  Map<String, Object?> get _parameters => cylTagListViewParameters(widget, brightness: Theme.of(context).brightness);

  void _created(int id) {
    final channel = MethodChannel(CYLSearchViewTypes.channel(id));
    channel.setMethodCallHandler(_handle);
    setState(() => _channel = channel);
    // The native view has the creation parameters; a change made before it existed (the Discover tab root's title,
    // loaded from the assets) reaches it now.
    channel.invokeMethod<void>('update', _parameters);
  }

  Future<Object?> _handle(MethodCall call) async {
    final height = cylTagListViewDispatch(widget, call);
    if (height != null && height != _height && mounted) setState(() => _height = height);
    return null;
  }

  @override
  void didUpdateWidget(CYLTagListView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.tags, widget.tags) ||
        !listEquals(oldWidget.tagIds, widget.tagIds) ||
        !listEquals(oldWidget.selectedIds, widget.selectedIds) ||
        oldWidget.selectionMode != widget.selectionMode ||
        oldWidget.sectionTitle != widget.sectionTitle ||
        oldWidget.columns != widget.columns ||
        oldWidget.backgroundStyle != widget.backgroundStyle ||
        oldWidget.tagCornerRadius != widget.tagCornerRadius ||
        !listEquals(oldWidget.tagImages, widget.tagImages) ||
        !listEquals(oldWidget.tagImageLabels, widget.tagImageLabels) ||
        oldWidget.showsClearButton != widget.showsClearButton ||
        oldWidget.showsRefreshButton != widget.showsRefreshButton ||
        oldWidget.editing != widget.editing ||
        oldWidget.supportsRenaming != widget.supportsRenaming ||
        oldWidget.foldControlPosition != widget.foldControlPosition ||
        oldWidget.foldControlContent != widget.foldControlContent ||
        oldWidget.foldedRowCount != widget.foldedRowCount ||
        !listEquals(oldWidget.tagSubtitles, widget.tagSubtitles) ||
        oldWidget.titleMaxLines != widget.titleMaxLines) {
      _channel?.invokeMethod<void>('update', _parameters);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _channel?.invokeMethod<void>('update', _parameters);
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        height: _height,
        child: _platformView(CYLSearchViewTypes.tagListView, _parameters, _created, gestureRecognizers: _tagListGestureRecognizers()),
      );
}

/// The parameters a [CYLTagListView] sends to its native view (`brightness`: see [cylSearchViewParameters]).
@visibleForTesting
Map<String, Object?> cylTagListViewParameters(CYLTagListView widget, {Brightness brightness = Brightness.light}) => <String, Object?>{
      'brightness': brightness.name,
      'tags': widget.tags,
      'foldControlPosition': widget.foldControlPosition.name,
      'foldControlContent': widget.foldControlContent.name,
      'foldedRowCount': widget.foldedRowCount,
      'tagSubtitles': widget.tagSubtitles,
      'titleMaxLines': widget.titleMaxLines,
      'tagIds': widget.tagIds,
      'selectedIds': widget.selectedIds,
      'selectionMode': widget.selectionMode.name,
      'sectionTitle': widget.sectionTitle,
      'columns': widget.columns,
      'backgroundStyle': widget.backgroundStyle,
      if (widget.tagCornerRadius != null) 'tagCornerRadius': widget.tagCornerRadius,
      'tagImages': widget.tagImages,
      'tagImageLabels': widget.tagImageLabels,
      'showsClearButton': widget.showsClearButton,
      'showsRefreshButton': widget.showsRefreshButton,
      'editing': widget.editing,
      'supportsRenaming': widget.supportsRenaming,
    };

/// Calls the [CYLTagListView] callback of an event from its native view; returns the height it reported, if any.
@visibleForTesting
double? cylTagListViewDispatch(CYLTagListView widget, MethodCall call) {
  final arguments = (call.arguments as Map<Object?, Object?>?) ?? const <Object?, Object?>{};
  switch (call.method) {
    case 'didSelectTag':
      final index = arguments['index'] as int? ?? 0;
      final title = arguments['title'] as String? ?? '';
      widget.onTagSelected?.call(index, title);
      widget.onTagToggled?.call(index, arguments['id'] as String? ?? title, arguments['selected'] as bool? ?? false);
    case 'didDeleteTag':
      widget.onTagDeleted?.call(arguments['index'] as int? ?? 0, arguments['id'] as String? ?? '');
    case 'didMoveTag':
      widget.onTagMoved?.call(arguments['from'] as int? ?? 0, arguments['to'] as int? ?? 0);
    case 'didRequestRename':
      widget.onRenameRequested?.call(
          arguments['index'] as int? ?? 0, arguments['id'] as String? ?? '', arguments['title'] as String? ?? '');
    case 'didTapClearButton':
      widget.onClearButtonTapped?.call();
    case 'didTapRefreshButton':
      widget.onRefreshButtonTapped?.call();
    case 'didChangeDragging':
      widget.onDraggingChanged?.call(arguments['dragging'] as bool? ?? false);
    case 'didChangeHeight':
      return (arguments['height'] as num?)?.toDouble();
  }
  return null;
}

/// CYLTableViewPlaceHolder's placeholder (iOS and Android `CYLPlaceholderView`): the image of a [CYLPlaceholderStyle]
/// above a text, centred in the size it is given.
class CYLPlaceholderView extends StatefulWidget {
  /// Creates the placeholder.
  const CYLPlaceholderView({super.key, this.placeholderStyle = CYLPlaceholderStyle.empty, this.text = ''});

  /// The image.
  final CYLPlaceholderStyle placeholderStyle;

  /// The text under the image.
  final String text;

  @override
  State<CYLPlaceholderView> createState() => _CYLPlaceholderViewState();
}

class _CYLPlaceholderViewState extends State<CYLPlaceholderView> {
  MethodChannel? _channel;

  Map<String, Object?> get _parameters => cylPlaceholderViewParameters(widget, brightness: Theme.of(context).brightness);

  void _created(int id) {
    final channel = MethodChannel(CYLSearchViewTypes.channel(id));
    setState(() => _channel = channel);
    // The native view has the creation parameters; a change made before it existed reaches it now.
    channel.invokeMethod<void>('update', _parameters);
  }

  @override
  void didUpdateWidget(CYLPlaceholderView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.placeholderStyle != widget.placeholderStyle || oldWidget.text != widget.text) {
      _channel?.invokeMethod<void>('update', _parameters);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _channel?.invokeMethod<void>('update', _parameters);
  }

  @override
  Widget build(BuildContext context) => _platformView(CYLSearchViewTypes.placeholderView, _parameters, _created);
}

/// The parameters a [CYLPlaceholderView] sends to its native view.
@visibleForTesting
Map<String, Object?> cylPlaceholderViewParameters(CYLPlaceholderView widget, {Brightness brightness = Brightness.light}) =>
    <String, Object?>{'brightness': brightness.name, 'placeholderStyle': widget.placeholderStyle.name, 'text': widget.text};
