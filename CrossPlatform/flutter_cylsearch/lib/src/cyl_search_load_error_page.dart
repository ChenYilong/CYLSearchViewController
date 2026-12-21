import 'package:flutter/widgets.dart';

import 'cyl_search_web_support.dart';

/// UNVERIFIED (static, not analyzed or run: no Dart SDK on the writing machine).
///
/// The error page of a page that failed to load (iOS and Android `CYLSearchLoadErrorPage`). While
/// [CYLSearchPageLoadState.showsFailure] it covers [child] (the widget that wraps the web page) with [message], the state's
/// `failureDescription` as a hint and a Retry button. The button calls [CYLSearchPageLoadState.retryStarted] (the page leaves
/// the failure at once) and then [retryHandler], where the app reloads. It follows [state] until it leaves the tree.
///
/// The package has no localization files of its own, so the app passes the localized [message] and [retryTitle] (the English
/// defaults are not localized).
class CYLSearchLoadErrorPage extends StatefulWidget {
  /// An error page over [child] that follows [state].
  const CYLSearchLoadErrorPage({
    super.key,
    required this.state,
    required this.child,
    this.retryHandler,
    this.message = 'The page could not be loaded.',
    this.retryTitle = 'Retry',
  });

  /// The state the error page follows.
  final CYLSearchPageLoadState state;

  /// The widget that wraps the web page.
  final Widget child;

  /// Called after the Retry action started the retry; the app reloads the page here.
  final VoidCallback? retryHandler;

  /// The text of a failed load.
  final String message;

  /// The title of the Retry button; it is also its semantics label.
  final String retryTitle;

  @override
  State<CYLSearchLoadErrorPage> createState() => _CYLSearchLoadErrorPageState();
}

class _CYLSearchLoadErrorPageState extends State<CYLSearchLoadErrorPage> {
  Object? _token;

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(CYLSearchLoadErrorPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _unfollow(oldWidget.state);
      _follow();
    }
  }

  void _follow() => _token = widget.state.addChangeObserver((_) {
        if (mounted) setState(() {});
      });

  void _unfollow(CYLSearchPageLoadState state) {
    final token = _token;
    if (token != null) state.removeChangeObserver(token);
    _token = null;
  }

  @override
  void dispose() {
    _unfollow(widget.state);
    super.dispose();
  }

  void _retry() {
    widget.state.retryStarted();
    widget.retryHandler?.call();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final hint = state.failureDescription;
    // The page covers the web view: light on dark in a dark theme, never a fixed white page under light text.
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return Stack(
      children: [
        widget.child,
        if (state.showsFailure)
          Positioned.fill(
            child: ColoredBox(
              color: dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
              child: DefaultTextStyle.merge(
                style: TextStyle(color: dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000)),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(widget.message, textAlign: TextAlign.center),
                      if (hint != null && hint.isNotEmpty) Text(hint, textAlign: TextAlign.center),
                      Semantics(
                        button: true,
                        label: widget.retryTitle,
                        child: GestureDetector(
                          onTap: _retry,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(widget.retryTitle),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
