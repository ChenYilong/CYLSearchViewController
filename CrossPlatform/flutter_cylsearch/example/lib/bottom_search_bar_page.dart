import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';
import 'package:flutter/material.dart';

import 'demo_appearance.dart';
import 'example_texts.dart';

/// Whether the tab bar's body shows the bottom search bar demo: it stays above the tab bar, as on iOS.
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
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) cylShowsBottomSearchBarDemo.value = false;
      },
      child: Scaffold(
        // An opaque page, so the fade into the page color shows.
        backgroundColor: background,
        appBar: AppBar(
          leading: BackButton(onPressed: () => cylShowsBottomSearchBarDemo.value = false),
          title: Text(cylExampleText('Bottom search bar')),
        ),
        body: CYLSearchBarView.bottomSearchBar(
          placeholder: cylExampleText('Filter results'),
          navigationImage: 'assets/tab_list.png',
          navigationAccessibilityLabel: cylExampleText('Reverse order'),
          onNavigationButtonTap: () => setState(() => _reversed = !_reversed),
          onTextChanged: (text) => setState(() => _query = text),
        ).installAtBottom(
          bottomFadeColor: background,
          // The Liquid Glass capsule of CYLTabBarController's Android core floats 16 from the edges; this page ends above it.
          sideInset: cylDemoFlatStyle.value ? 12 : 16,
          restingGap: cylDemoFlatStyle.value ? 16 : 21,
          scrollView: ListView.builder(
            itemCount: shown.length,
            itemBuilder: (context, index) => ListTile(title: Text(shown[index])),
          ),
        ),
      ),
    );
  }
}
