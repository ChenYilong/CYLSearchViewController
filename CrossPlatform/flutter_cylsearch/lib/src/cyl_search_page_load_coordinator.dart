import 'dart:async';

import 'package:flutter/widgets.dart';

import 'cyl_search_load_error_page.dart';
import 'cyl_search_load_progress_hud.dart';
import 'cyl_search_web_support.dart';

/// What the address field of a [CYLSearchPageLoadCoordinator] takes. UNVERIFIED (static, not built).
typedef CYLSearchPageAddressBarValues = ({
  String? text,
  bool isLoading,
  bool canGoBack,
  bool canGoForward,
  VoidCallback onBeginEditing,
  VoidCallback onEndEditing,
});

/// UNVERIFIED (static, not built).
///
/// Drives what a page shows while it loads, together (iOS and Android `CYLSearchPageLoadCoordinator`): the address field
/// ([searchBarView]), the progress ([progressHUD]), the error page ([errorPage], with Retry) and pull to refresh
/// ([onRefresh]). The container is the `child` of those two widgets. The app reports the web view's events: [pageStarted],
/// [progressChanged], [pageFinished], [pageFailed], [pageLeft], and [addressChanged] / [historyChanged] for the field.
/// Listen to the coordinator (a [ListenableBuilder]) to rebuild the bar. Call [dispose] when the page goes away.
class CYLSearchPageLoadCoordinator extends ChangeNotifier {
  /// A coordinator for one page; the views take its values, so it needs no arguments.
  CYLSearchPageLoadCoordinator();

  /// The state the views show: the phase, the address, the progress, the failure.
  final CYLSearchPageLoadState state = CYLSearchPageLoadState();

  /// Called by the error page's Retry button and by [retry]: load the failed address again here.
  VoidCallback? retryHandler;

  /// Called on each pull of [onRefresh] and by [beginRefreshing]: reload the page here; the refresh ends with
  /// [pageFinished], [pageFailed] or [pageLeft].
  VoidCallback? refreshHandler;

  String? _shownURL;
  String? _text;
  bool _textTaken = false;
  bool _editing = false;
  bool _canGoBack = true;
  bool _canGoForward = true;
  bool _disposed = false;
  Completer<void>? _refresh;

  /// What the address field takes: its text follows the address, except while the person edits it. Pass the values to a
  /// `CYLSearchBarView`. `text` is a new address only until it was read and the next event came, else null: the native bar
  /// puts a non-null text over what the person typed on every rebuild.
  CYLSearchPageAddressBarValues get searchBarView {
    _textTaken = _text != null;
    return (
      text: _text,
      isLoading: state.isLoading,
      canGoBack: _canGoBack,
      canGoForward: _canGoForward,
      onBeginEditing: _beganEditing,
      onEndEditing: _endedEditing,
    );
  }

  /// The progress bar over [child].
  Widget progressHUD({required Widget child}) => CYLSearchLoadProgressHUD(state: state, child: child);

  /// The error page over [child]: its Retry button leaves the failure, then [retryHandler] runs.
  Widget errorPage({required Widget child}) =>
      CYLSearchLoadErrorPage(state: state, retryHandler: _retried, child: child);

  /// For the `RefreshIndicator` of your scroll view: a pull calls [refreshHandler] and completes when the load ends.
  Future<void> onRefresh() {
    beginRefreshing();
    return _refresh?.future ?? Future<void>.value();
  }

  /// A page starts to load, a reload too: the error page goes away, the field shows [url] and its stop button.
  void pageStarted(String? url) {
    state.pageStarted(url);
    _render();
  }

  /// The load progress, 0 to 1. Ignored while the error page shows.
  void progressChanged(double progress) {
    state.progressChanged(progress);
    _render();
  }

  /// The load ended: the progress bar and the refresh end. After [pageFailed] the error page stays.
  void pageFinished(String? url) {
    state.pageFinished(url);
    _render();
  }

  /// The page could not be loaded: the error page shows with [description].
  void pageFailed(String? url, String? description) {
    state.pageFailed(url, description);
    _render();
  }

  /// The page is gone and nothing loads. The field keeps its text.
  void pageLeft() {
    state.pageLeft();
    _render();
  }

  /// The address changed without a new load (a redirect, Back, a fragment).
  void addressChanged(String? url) {
    state.addressChanged(url);
    _render();
  }

  /// Enables the field's back and forward buttons.
  void historyChanged({required bool canGoBack, required bool canGoForward}) {
    _canGoBack = canGoBack;
    _canGoForward = canGoForward;
    notifyListeners();
  }

  /// What the error page's Retry button does: the loading state starts, [retryHandler] is called.
  void retry() {
    state.retryStarted();
    _retried();
  }

  /// Starts a refresh and calls [refreshHandler], like a pull. Nothing without a handler or while refreshing.
  void beginRefreshing() {
    if (refreshHandler == null || state.isRefreshing) return;
    _refresh = Completer<void>();
    state.refreshStarted();
    _render();
    refreshHandler?.call();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    refreshHandler = null;
    _endRefresh();
    super.dispose();
  }

  void _retried() {
    _render();
    retryHandler?.call();
  }

  void _beganEditing() {
    _editing = true;
    _text = null;
  }

  void _endedEditing() => _editing = false;

  void _endRefresh() {
    final refresh = _refresh;
    _refresh = null;
    if (refresh != null && !refresh.isCompleted) refresh.complete();
  }

  void _render() {
    // A web view reports events after its page left the tree.
    if (_disposed) return;
    // Only an address the field has not shown yet: between a submit and the start of its page the state still holds the old
    // address, and the text the person or the app put into the field stays.
    final url = state.url;
    if (url != null && url != _shownURL && !_editing) {
      _shownURL = url;
      _text = url;
      _textTaken = false;
    } else if (_textTaken) {
      _text = null;
    }
    if (!state.isRefreshing) _endRefresh();
    notifyListeners();
  }
}
