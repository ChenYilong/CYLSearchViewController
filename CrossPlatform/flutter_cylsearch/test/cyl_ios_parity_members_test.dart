import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> options(CYLSearchBarView bar) => cylSearchBarViewParameters(bar)['options']! as Map<String, Object?>;

void main() {
  test('the cancel, header and scope options are sent under their iOS names only when set', () {
    expect(options(const CYLSearchBarView()).keys,
        isNot(anyOf(contains('showsCancelButtonWhenEditing'), contains('scopeButtonTitles'))));
    final sent = options(const CYLSearchBarView(
      showsCancelButtonWhenEditing: true,
      alwaysEnablesCancelButton: false,
      usedAsTableHeaderView: true,
      scopeButtonTitles: <String>['All', 'Docs'],
    ));
    expect(sent['showsCancelButtonWhenEditing'], true);
    expect(sent['alwaysEnablesCancelButton'], false);
    expect(sent['usedAsTableHeaderView'], true);
    expect(sent['scopeButtonTitles'], <String>['All', 'Docs']);
  });

  test('a selected scope button reaches onScopeButtonSelected by index', () {
    int? selected;
    cylSearchBarViewDispatch(CYLSearchBarView(onScopeButtonSelected: (index) => selected = index),
        const MethodCall('scopeButtonSelected', <String, Object?>{'index': 1}));
    expect(selected, 1);
  });

  test('clearsQueryOnClose is sent only when set', () {
    expect(cylSearchViewParameters(const CYLSearchView()).containsKey('clearsQueryOnClose'), isFalse);
    expect(cylSearchViewParameters(const CYLSearchView(clearsQueryOnClose: true))['clearsQueryOnClose'], true);
  });

  Widget list(GlobalKey<CYLSearchListViewState> key, ScrollController controller, {required int rows, bool snaps = true}) =>
      Directionality(
        textDirection: TextDirection.ltr,
        // Aligned, so the 400 holds: the root widget of a test is forced to the size of the test surface (600 high).
        child: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: 400,
            child: CYLSearchListView(
              key: key,
              controller: controller,
              searchBar: const SizedBox.expand(),
              searchBarHeight: 50,
              snapsHeaderSearchBar: snaps,
              itemCount: rows,
              itemBuilder: (context, index) => const SizedBox(height: 40),
            ),
          ),
        ),
      );

  testWidgets('a short list reports the room below its last row', (tester) async {
    final key = GlobalKey<CYLSearchListViewState>();
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(list(key, controller, rows: 2));
    // The viewport plus the bar, minus the bar and the two rows.
    expect(key.currentState!.footerHeight, 400 + 50 - 50 - 80);
    expect(key.currentState!.searchBarHiddenHeight, 0);
  });

  testWidgets('settleSearchBar settles a half hidden bar by hand', (tester) async {
    final key = GlobalKey<CYLSearchListViewState>();
    final controller = ScrollController();
    addTearDown(controller.dispose);
    // Without the automatic settle, so only the call moves the bar.
    await tester.pumpWidget(list(key, controller, rows: 30, snaps: false));
    final state = key.currentState!;
    expect(state.footerHeight, 0);

    controller.jumpTo(30);
    await tester.pump();
    expect(state.searchBarHiddenHeight, 30);
    state.settleSearchBar();
    await tester.pumpAndSettle();
    expect(state.searchBarHiddenHeight, 50);

    controller.jumpTo(20);
    await tester.pump();
    state.settleSearchBar();
    await tester.pumpAndSettle();
    expect(state.searchBarHiddenHeight, 0);
  });
}
