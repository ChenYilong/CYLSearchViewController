import 'package:flutter/widgets.dart';

import 'cyl_search_web_support.dart';

/// Shows the load of a page as a thin bar along the top edge of [child] (the widget that wraps the web page): it fills
/// with the state's progress while a page loads and ends when the page finishes, fails or is left (iOS and Android
/// `CYLSearchLoadProgressHUD`). It follows [state] as one observer, next to the search icon of
/// `CYLSearchBarWidgetController.bindLoadState`, until it leaves the tree.
class CYLSearchLoadProgressHUD extends StatefulWidget {
  /// A bar over the top edge of [child] that follows [state].
  const CYLSearchLoadProgressHUD({
    super.key,
    required this.state,
    required this.child,
    this.topBarHeight = 3,
    this.color,
  });

  /// The state the bar follows.
  final CYLSearchPageLoadState state;

  /// The widget that wraps the web page.
  final Widget child;

  /// The height of the bar in logical pixels; 3 by default.
  final double topBarHeight;

  /// The color of the bar; null takes the ambient text color.
  final Color? color;

  @override
  State<CYLSearchLoadProgressHUD> createState() => _CYLSearchLoadProgressHUDState();
}

class _CYLSearchLoadProgressHUDState extends State<CYLSearchLoadProgressHUD> {
  Object? _token;

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(CYLSearchLoadProgressHUD oldWidget) {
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

  // A page that loads shows the bar at its progress; every other phase (finished, failed, left) lets it end.
  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return Stack(
      children: [
        widget.child,
        if (state.showsProgress)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: widget.topBarHeight,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: state.progress.clamp(0.0, 1.0),
                heightFactor: 1,
                child: ColoredBox(color: widget.color ?? DefaultTextStyle.of(context).style.color ?? const Color(0xFF000000)),
              ),
            ),
          ),
      ],
    );
  }
}
