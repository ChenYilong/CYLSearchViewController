import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'cyl_search_load_error_page.dart';
import 'cyl_search_load_progress_hud.dart';
import 'cyl_search_view.dart';
import 'cyl_search_web_support.dart';

// Unit tested, not run on a device.

/// Drives the address field, the progress bar, the error page and pull to refresh of a page together (iOS and Android `CYLSearchPageLoadCoordinator`); put [errorPage] in the tree.
class CYLSearchPageLoadCoordinator extends ChangeNotifier {
  /// A coordinator for the page in [container], with the scroll controller of the page and the address field when it has them.
  CYLSearchPageLoadCoordinator({required this.container, this.scrollView, CYLSearchBarWidgetController? searchBarView})
      : _searchBarView = searchBarView {
    _searchBarView?.addListener(_barChanged);
    _shownGeneration = _searchBarView?.viewGeneration ?? 0;
  }

  /// The widget around the page (the web view); the progress bar and the error page are laid over it.
  final Widget container;

  /// The controller of the scrollable inside [container], for pull to refresh; null for a page without it.
  final ScrollController? scrollView;

  CYLSearchBarWidgetController? _searchBarView;
  String? _shownURL;
  int _shownGeneration = 0;
  Completer<void>? _pull;
  bool _disposed = false;
  final _refreshKey = GlobalKey<RefreshIndicatorState>();

  /// The address field, or null: its text follows the page's address; [state] `isLoading` and [canGoBack] feed its widget.
  CYLSearchBarWidgetController? get searchBarView => _searchBarView;
  set searchBarView(CYLSearchBarWidgetController? value) {
    if (_disposed || identical(value, _searchBarView)) return;
    _searchBarView?.removeListener(_barChanged);
    _searchBarView = value;
    _shownGeneration = value?.viewGeneration ?? 0;
    value?.addListener(_barChanged);
    _shownURL = null;
    isEditing = false;
    _render();
  }

  /// The state the views show: the phase, the address, the progress, the failure.
  final CYLSearchPageLoadState state = CYLSearchPageLoadState();

  /// Whether the page can go back, set by [historyChanged]; pass it to [CYLSearchBarView.canGoBack] and rebuild on this notifier.
  bool canGoBack = true;

  /// Whether the page can go forward, set by [historyChanged]; pass it to [CYLSearchBarView.canGoForward].
  bool canGoForward = true;

  /// The progress bar over [container] (a [CYLSearchLoadProgressHUD] that follows [state]).
  CYLSearchLoadProgressHUD get progressHUD => CYLSearchLoadProgressHUD(state: state, child: _page);

  /// The error page over [progressHUD], shown while the load failed; its Retry button runs the steps of [retry].
  CYLSearchLoadErrorPage get errorPage => CYLSearchLoadErrorPage(
      state: state, retryHandler: _retried, message: errorMessage, retryTitle: errorRetryTitle, child: progressHUD);

  /// The app's own text of a failed load on [errorPage]; null for the package's localized text.
  String? errorMessage;

  /// The app's own title of the Retry button on [errorPage]; null for the package's localized text.
  String? errorRetryTitle;

  /// Called by the error page's Retry button and by [retry]: load the failed address again here (a web view's `reload`).
  VoidCallback? retryHandler;

  /// Non-null (with a [scrollView]) adds pull to refresh at the next build, null removes it; called on each pull, it reloads the page.
  VoidCallback? refreshHandler;

  Widget get _page => refreshHandler != null && scrollView != null
      ? RefreshIndicator(key: _refreshKey, onRefresh: _pulled, child: container)
      : container;

  /// A page starts to load, a reload too: the error page goes away, the field shows [url], the progress bar starts.
  void pageStarted(String? url) {
    state.pageStarted(url);
    _render();
  }

  /// The load progress, 0 to 1; progress below 1 before [pageStarted] starts the loading state too; ignored while the error page shows.
  void progressChanged(double progress) {
    state.progressChanged(progress);
    _render();
  }

  /// The load ended: the progress bar and the refresh indicator end; after [pageFailed] the error page stays.
  void pageFinished(String? url) {
    state.pageFinished(url);
    _render();
  }

  /// The page could not be loaded: the error page covers [container] with [description]; its Retry button runs [retry]'s steps.
  void pageFailed(String? url, String? description) {
    state.pageFailed(url, description);
    _render();
  }

  /// The page is gone and nothing loads: the progress bar, the error page and the refresh indicator go away; the field keeps its text.
  void pageLeft() {
    state.pageLeft();
    _render();
  }

  /// The address changed without a new load being reported (a redirect, Back, a fragment): the field shows [url].
  void addressChanged(String? url) {
    state.addressChanged(url);
    _render();
  }

  /// Whether the page can go back and forward in its history: sets [canGoBack] and [canGoForward] and notifies.
  void historyChanged({required bool canGoBack, required bool canGoForward}) {
    if (_disposed) return;
    this.canGoBack = canGoBack;
    this.canGoForward = canGoForward;
    notifyListeners();
  }

  /// What the error page's Retry button does: the error page goes away, the loading state starts, [retryHandler] is called.
  void retry() {
    state.retryStarted();
    _retried();
  }

  /// Shows the refresh indicator and calls [refreshHandler], like a pull; nothing without [refreshHandler] and [scrollView].
  void beginRefreshing() {
    if (refreshHandler == null) return;
    _refreshKey.currentState?.show();
  }

  /// Whether the person edits the address field now ([editingBegan] to [editingEnded]); the field's text stays as typed.
  bool isEditing = false;

  /// Editing started: pass it to [CYLSearchBarView.onBeginEditing]. A new address does not replace what the person types.
  void editingBegan() => isEditing = true;

  /// Editing ended: pass it to [CYLSearchBarView.onEndEditing]. The field shows the address of the page if it changed meanwhile.
  void editingEnded() {
    isEditing = false;
    _render();
  }

  /// Ends the coordinator: a running pull completes, later page events change nothing here.
  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _searchBarView?.removeListener(_barChanged);
    refreshHandler = null;
    _pull?.complete();
    _pull = null;
    super.dispose();
  }

  // The bar's native view came or went. It can be told during a rebuild of the host, so this never notifies.
  void _barChanged() {
    if (_searchBarView?.isAttached ?? false) {
      // Another native field in the same frame: it has not seen the address.
      if (_searchBarView!.viewGeneration != _shownGeneration) {
        isEditing = false;
        _shownURL = null;
        _shownGeneration = _searchBarView!.viewGeneration;
      }
      _deliver();
    } else {
      // A field that is gone is not edited, and its successor has not seen the address.
      isEditing = false;
      _shownURL = null;
    }
  }

  // An address counts as shown only when the native field can take it.
  void _deliver() {
    final url = state.url;
    final bar = _searchBarView;
    if (_disposed || bar == null || !bar.isAttached || isEditing || url == null || url == _shownURL) return;
    _shownURL = url;
    _shownGeneration = bar.viewGeneration;
    bar.setText(url);
  }

  // The error page already ran `retryStarted`.
  void _retried() {
    _render();
    retryHandler?.call();
  }

  Future<void> _pulled() {
    if (_disposed) return Future<void>.value();
    final pull = _pull ??= Completer<void>();
    state.refreshStarted();
    _render();
    refreshHandler?.call();
    return pull.future;
  }

  // The field's text, the end of the refresh indicator, and the listeners (the stop button, back and forward).
  void _render() {
    if (_disposed) return;
    _deliver();
    if (!state.isRefreshing) {
      _pull?.complete();
      _pull = null;
    }
    notifyListeners();
  }
}
