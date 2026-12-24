import 'package:cyl_search_bottom_bar/cyl_search_bottom_bar.dart';
import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';
import 'package:flutter/material.dart';

import 'demo_appearance.dart';
import 'example_texts.dart';

/// Whether the tab bar's body shows the bottom search bar demo: the page runs behind the tab bar, as on iOS.
final ValueNotifier<bool> cylShowsBottomSearchBarDemo = ValueNotifier<bool>(false);

/// A list searched by a BottomSearchBar, with a round button that reverses the order (docs/bottom-search-bar.md).
class CYLBottomSearchBarDemoPage extends StatefulWidget {
  /// Creates the page.
  const CYLBottomSearchBarDemoPage({super.key});

  @override
  State<CYLBottomSearchBarDemoPage> createState() => _CYLBottomSearchBarDemoPageState();
}

class _CYLBottomSearchBarDemoPageState extends State<CYLBottomSearchBarDemoPage> {
  String _query = '';
  bool _reversed = false;

  @override
  Widget build(BuildContext context) {
    final row = cylExampleText('Sample result {n}');
    final items = <String>[for (var n = 1; n <= 30; n++) row.replaceFirst('{n}', '$n')];
    final found = items.where((item) => item.toLowerCase().contains(_query.toLowerCase())).toList();
    final shown = _reversed ? found.reversed.toList() : found;
    final background = Theme.of(context).colorScheme.surface;
    final view = View.of(context);
    // The screen's own inset: the page runs behind the tab bar, whose height the room below holds.
    final room = cylBottomSearchBarRoom(cylDemoTabBarStyle, bottomInset: view.viewPadding.bottom / view.devicePixelRatio);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) cylShowsBottomSearchBarDemo.value = false;
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        // An opaque page, so the fade into the page color shows.
        backgroundColor: background,
        appBar: AppBar(
          leading: BackButton(onPressed: () => cylShowsBottomSearchBarDemo.value = false),
          title: Text(cylExampleText('Bottom search bar')),
        ),
        body: MediaQuery.removePadding(context: context, removeTop: true, removeBottom: true, child: CYLSearchBarView.bottomSearchBar(
          placeholder: cylExampleText('Filter results'),
          navigationImage: 'assets/slider_horizontal.png',
          navigationAccessibilityLabel: cylExampleText('Reverse order'),
          onNavigationButtonTap: () => setState(() => _reversed = !_reversed),
          onTextChanged: (text) => setState(() => _query = text),
        ).installAtBottom(
          bottomFadeColor: background,
          sideInset: room.sideInset,
          restingGap: room.restingGap,
          coveredHeight: room.coveredHeight,
          scrollView: ListView.builder(
            itemCount: shown.length,
            itemBuilder: (context, index) => ListTile(title: Text(shown[index])),
          ),
        )),
      ),
    );
  }
}
