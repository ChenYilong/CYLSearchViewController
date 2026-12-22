import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'cyl_search_load_error_page.dart';
import 'cyl_search_load_progress_hud.dart';
import 'cyl_search_view.dart';
import 'cyl_search_web_support.dart';

/// Compiled and unit tested, not run on a device.
///
/// Drives the address field, the progress bar, the error page and pull to refresh of a page together (iOS and Android `CYLSearchPageLoadCoordinator`); put [errorPage] in the tree.
class CYLSearchPageLoadCoordinator extends ChangeNotifier {
  /// Compiled and unit tested, not run on a device.
  ///
  /// A coordinator for the page in [container], with the scroll controller of the page and the address field when it has them.
  CYLSearchPageLoadCoordinator({required this.container, this.scrollView, CYLSearchBarWidgetController? searchBarView})
      : _searchBarView = searchBarView;

  /// Compiled and unit tested, not run on a device.
  ///
  /// The widget around the page (the web view); the progress bar and the error page are laid over it.
  final Widget container;

  /// Compiled and unit tested, not run on a device.
  ///
  /// The controller of the scrollable inside [container], for pull to refresh; null for a page without it.
  final ScrollController? scrollView;

  CYLSearchBarWidgetController? _searchBarView;
  String? _shownURL;
  Completer<void>? _pull;
  final _refreshKey = GlobalKey<RefreshIndicatorState>();

  /// Compiled and unit tested, not run on a device.
  ///
  /// The address field, or null: its text follows the page's address; [state] `isLoading` and [canGoBack] feed its widget.
  CYLSearchBarWidgetController? get searchBarView => _searchBarView;
  set searchBarView(CYLSearchBarWidgetController? value) {
    _searchBarView = value;
    _shownURL = null;
    _render();
  }

  /// Compiled and unit tested, not run on a device.
  ///
  /// The state the views show: the phase, the address, the progress, the failure.
  final CYLSearchPageLoadState state = CYLSearchPageLoadState();

  /// Compiled and unit tested, not run on a device.
  ///
  /// Whether the page can go back, set by [historyChanged]; pass it to [CYLSearchBarView.canGoBack] and rebuild on this notifier.
  bool canGoBack = true;

  /// Compiled and unit tested, not run on a device.
  ///
  /// Whether the page can go forward, set by [historyChanged]; pass it to [CYLSearchBarView.canGoForward].
  bool canGoForward = true;

  /// Compiled and unit tested, not run on a device.
  ///
  /// The progress bar over [container] (a [CYLSearchLoadProgressHUD] that follows [state]).
  CYLSearchLoadProgressHUD get progressHUD => CYLSearchLoadProgressHUD(state: state, child: _page);

  /// Compiled and unit tested, not run on a device.
  ///
  /// The error page over [progressHUD], shown while the load failed; its Retry button runs the steps of [retry].
  CYLSearchLoadErrorPage get errorPage => CYLSearchLoadErrorPage(state: state, retryHandler: _retried, child: progressHUD);

  /// Compiled and unit tested, not run on a device.
  ///
  /// Called by the error page's Retry button and by [retry]: load the failed address again here (a web view's `reload`).
  VoidCallback? retryHandler;

  /// Compiled and unit tested, not run on a device.
  ///
  /// Non-null (with a [scrollView]) adds pull to refresh at the next build, null removes it; called on each pull, it reloads the page.
  VoidCallback? refreshHandler;

  Widget get _page => refreshHandler != null && scrollView != null
      ? RefreshIndicator(key: _refreshKey, onRefresh: _pulled, child: container)
      : container;

  /// Compiled and unit tested, not run on a device.
  ///
  /// A page starts to load, a reload too: the error page goes away, the field shows [url], the progress bar starts.
  void pageStarted(String? url) {
    state.pageStarted(url);
    _render();
  }

  /// Compiled and unit tested, not run on a device.
  ///
  /// The load progress, 0 to 1; progress below 1 before [pageStarted] starts the loading state too; ignored while the error page shows.
  void progressChanged(double progress) {
    state.progressChanged(progress);
    _render();
  }

  /// Compiled and unit tested, not run on a device.
  ///
  /// The load ended: the progress bar and the refresh indicator end; after [pageFailed] the error page stays.
  void pageFinished(String? url) {
    state.pageFinished(url);
    _render();
  }

  /// Compiled and unit tested, not run on a device.
  ///
  /// The page could not be loaded: the error page covers [container] with [description]; its Retry button runs [retry]'s steps.
  void pageFailed(String? url, String? description) {
    state.pageFailed(url, description);
    _render();
  }

  /// Compiled and unit tested, not run on a device.
  ///
  /// The page is gone and nothing loads: the progress bar, the error page and the refresh indicator go away; the field keeps its text.
  void pageLeft() {
    state.pageLeft();
    _render();
  }

  /// Compiled and unit tested, not run on a device.
  ///
  /// The address changed without a new load being reported (a redirect, Back, a fragment): the field shows [url].
  void addressChanged(String? url) {
    state.addressChanged(url);
    _render();
  }

  /// Compiled and unit tested, not run on a device.
  ///
  /// Whether the page can go back and forward in its history: sets [canGoBack] and [canGoForward] and notifies.
  void historyChanged({required bool canGoBack, required bool canGoForward}) {
    this.canGoBack = canGoBack;
    this.canGoForward = canGoForward;
    notifyListeners();
  }

  /// Compiled and unit tested, not run on a device.
  ///
  /// What the error page's Retry button does: the error page goes away, the loading state starts, [retryHandler] is called.
  void retry() {
    state.retryStarted();
    _retried();
  }

  /// Compiled and unit tested, not run on a device.
  ///
  /// Shows the refresh indicator and calls [refreshHandler], like a pull; nothing without [refreshHandler] and [scrollView].
  void beginRefreshing() {
    if (refreshHandler == null) return;
    _refreshKey.currentState?.show();
  }

  /// Compiled and unit tested, not run on a device.
  ///
  /// Whether the person edits the address field now ([editingBegan] to [editingEnded]); the field's text stays as typed.
  bool isEditing = false;

  /// Compiled and unit tested, not run on a device.
  ///
  /// Editing started: pass it to [CYLSearchBarView.onBeginEditing]. A new address does not replace what the person types.
  void editingBegan() => isEditing = true;

  /// Compiled and unit tested, not run on a device.
  ///
  /// Editing ended: pass it to [CYLSearchBarView.onEndEditing]. The field shows the address of the page if it changed meanwhile.
  void editingEnded() {
    isEditing = false;
    _render();
  }

  // The error page already ran `retryStarted`.
  void _retried() {
    _render();
    retryHandler?.call();
  }

  Future<void> _pulled() {
    final pull = _pull ??= Completer<void>();
    state.refreshStarted();
    _render();
    refreshHandler?.call();
    return pull.future;
  }

  // The field's text, the end of the refresh indicator, and the listeners (the stop button, back and forward).
  void _render() {
    final url = state.url;
    if (url != null && url != _shownURL && !isEditing) {
      _shownURL = url;
      _searchBarView?.setText(url);
    }
    if (!state.isRefreshing) {
      _pull?.complete();
      _pull = null;
    }
    notifyListeners();
  }
}
