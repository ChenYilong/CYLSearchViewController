import 'package:flutter/material.dart' show Theme, ThemeData;
import 'package:flutter/widgets.dart';

import 'cyl_search_load_error_texts.dart';
import 'cyl_search_view.dart';
import 'cyl_search_web_support.dart';

/// The error page of a page that failed to load (iOS and Android `CYLSearchLoadErrorPage`). While
/// [CYLSearchPageLoadState.showsFailure] it covers [child] (the widget that wraps the web page) with the placeholder image and
/// [message] ([CYLPlaceholderView]), the state's `failureDescription` as a hint and a Retry button. The button calls [CYLSearchPageLoadState.retryStarted] (the page leaves
/// the failure at once) and then [retryHandler], where the app reloads. It follows [state] until it leaves the tree.
///
/// Without [message] and [retryTitle] the page shows its own texts in the device's language: English, Japanese, Simplified
/// or Traditional Chinese.
class CYLSearchLoadErrorPage extends StatefulWidget {
  /// An error page over [child] that follows [state].
  const CYLSearchLoadErrorPage({
    super.key,
    required this.state,
    required this.child,
    this.retryHandler,
    this.message,
    this.retryTitle,
  });

  /// The state the error page follows.
  final CYLSearchPageLoadState state;

  /// The widget that wraps the web page.
  final Widget child;

  /// Called after the Retry action started the retry; the app reloads the page here.
  final VoidCallback? retryHandler;

  /// The text of a failed load; null for the package's text.
  final String? message;

  /// The title of the Retry button, also its semantics label; null for the package's text.
  final String? retryTitle;

  @override
  State<CYLSearchLoadErrorPage> createState() => _CYLSearchLoadErrorPageState();
}

class _CYLSearchLoadErrorPageState extends State<CYLSearchLoadErrorPage> {
  static const Color _retryColor = Color(0xFF007AFF);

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
    final locale = View.of(context).platformDispatcher.locale;
    final texts = cylSearchLoadErrorTextsFor(locale.languageCode, locale.scriptCode, locale.countryCode);
    final retryTitle = widget.retryTitle ?? texts.retry;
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
                      SizedBox(
                        width: double.infinity,
                        height: 200,
                        // The placeholder takes its text color from the theme; this page follows the system setting.
                        child: Theme(
                          data: dark ? ThemeData.dark() : ThemeData.light(),
                          child: CYLPlaceholderView(text: widget.message ?? texts.message),
                        ),
                      ),
                      if (hint != null && hint.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8, left: 24, right: 24),
                          child: Text(hint, textAlign: TextAlign.center),
                        ),
                      const SizedBox(height: 16),
                      Semantics(
                        button: true,
                        label: retryTitle,
                        excludeSemantics: true,
                        onTap: _retry,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _retry,
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 44),
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            decoration: BoxDecoration(
                              border: Border.all(color: _retryColor),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              widthFactor: 1,
                              heightFactor: 1,
                              child: Text(retryTitle, style: const TextStyle(color: _retryColor)),
                            ),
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
