import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';
import 'package:cyl_search_view_controller/src/cyl_search_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// The BottomSearchBar style (docs/bottom-search-bar.md): the parameters it sends and where installAtBottom puts it.
void main() {
  const viewKey = Key('nativeBar');

  setUp(() => cylPlatformViewOverride = (type, params, onCreated) => const SizedBox.expand(key: viewKey));
  tearDown(() => cylPlatformViewOverride = null);

  Widget host(Widget body, {EdgeInsets padding = EdgeInsets.zero}) => MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(padding: padding),
            child: Scaffold(body: body),
          ),
        ),
      );

  test('the style turns off the search button and the navigation embed', () {
    final parameters = cylSearchBarViewParameters(CYLSearchBarView.bottomSearchBar(placeholder: 'Search'));
    expect(parameters['bottomSearchBarStyle'], true);
    expect(parameters['showsSearchButton'], false);
    expect(parameters['embedsInNavigationBar'], false);
    expect(parameters['placeholder'], 'Search');
  });

  test('the default bar sends no bottom style', () {
    final parameters = cylSearchBarViewParameters(const CYLSearchBarView());
    expect(parameters.containsKey('bottomSearchBarStyle'), false);
    expect(parameters['showsSearchButton'], true);
  });

  testWidgets('rests 16 above the safe area and pads the list by what it covers', (tester) async {
    double? listPadding;
    await tester.pumpWidget(host(
      CYLSearchBarView.bottomSearchBar().installAtBottom(
        scrollView: Builder(builder: (context) {
          listPadding = MediaQuery.paddingOf(context).bottom;
          return const SizedBox.expand();
        }),
      ),
      padding: const EdgeInsets.only(bottom: 20),
    ));
    final screen = tester.getSize(find.byType(Scaffold));
    final bar = tester.getRect(find.byKey(viewKey));
    expect(screen.height - bar.bottom, 36);
    expect(bar.height, 44);
    expect(listPadding, 116); // the bar, its gap and the 36 of the fade
  });

  testWidgets('a tap on the opaque strip does not reach a row under it', (tester) async {
    var taps = 0;
    await tester.pumpWidget(host(CYLSearchBarView.bottomSearchBar().installAtBottom(
      scrollView: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => taps++, child: const SizedBox.expand()),
    )));
    final screen = tester.getSize(find.byType(Scaffold));
    await tester.tapAt(Offset(screen.width / 2, screen.height - 4));
    expect(taps, 0);
    await tester.tapAt(Offset(screen.width / 2, 20));
    expect(taps, 1);
  });

  testWidgets('stays above the tab bar while a keyboard moves under a Scaffold that extends its body', (tester) async {
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        extendBody: true,
        bottomNavigationBar: const SizedBox(height: 80),
        body: CYLSearchBarView.bottomSearchBar().installAtBottom(scrollView: const SizedBox.expand()),
      ),
    ));
    await tester.pumpAndSettle();
    final window = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    for (final keyboard in <double>[0, 50, 90, 300, 50, 0]) {
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard * tester.view.devicePixelRatio);
      await tester.pumpAndSettle();
      final below = window - tester.getRect(find.byKey(viewKey)).bottom;
      // 16 above the 80 high bar, or 8 above a keyboard higher than that.
      expect(below, keyboard + 8 > 96 ? keyboard + 8 : 96, reason: 'keyboard $keyboard');
    }
  });

  testWidgets('rests 21 above the capsule of a stand-in tab bar with a clear strip', (tester) async {
    // 90 high: a 76 high capsule under 14 that draw nothing (the raised plus button's rise).
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        extendBody: true,
        bottomNavigationBar: const SizedBox(height: 90),
        body: Builder(
          builder: (context) => MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: CYLSearchBarView.bottomSearchBar()
                .installAtBottom(scrollView: const SizedBox.expand(), restingGap: 21, sideInset: 16, coveredHeight: 76),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    final window = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(window - tester.getRect(find.byKey(viewKey)).bottom, 76 + 21);
  });

  testWidgets('rides 8 above the keyboard', (tester) async {
    tester.view.viewInsets = FakeViewPadding(bottom: 300 * tester.view.devicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(host(CYLSearchBarView.bottomSearchBar().installAtBottom(scrollView: const SizedBox.expand())));
    final window = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(window - tester.getRect(find.byKey(viewKey)).bottom, 308);
  });

  testWidgets('forgets the rest height when the screen rotates with the keyboard up', (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        resizeToAvoidBottomInset: false,
        body: CYLSearchBarView.bottomSearchBar().installAtBottom(scrollView: const SizedBox.expand()),
      ),
    ));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(800, 400);
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    await tester.pumpAndSettle();
    expect(400 - tester.getRect(find.byKey(viewKey)).bottom, 208);
  });

  testWidgets('counts only the part of the page the keyboard covers', (tester) async {
    tester.view.viewInsets = FakeViewPadding(bottom: 300 * tester.view.devicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Column(children: <Widget>[
          Expanded(child: CYLSearchBarView.bottomSearchBar().installAtBottom(scrollView: const SizedBox.expand())),
          const SizedBox(height: 100),
        ]),
      ),
    ));
    await tester.pumpAndSettle();
    final window = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(window - tester.getRect(find.byKey(viewKey)).bottom, 308);
  });

  test('does not drop while the keyboard starts to show over a tab bar', () {
    double gap(double keyboard) =>
        cylBottomSearchBarKeyboardGap(keyboard: keyboard, restBelow: 80, restInset: 21, resized: true);
    expect(gap(10), 21);
    expect(gap(90), 11);
    expect(gap(300), 8);
  });

  testWidgets('holds its place as the keyboard rises over a Scaffold with a tab bar, and comes back', (tester) async {
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        bottomNavigationBar: const SizedBox(height: 80),
        body: CYLSearchBarView.bottomSearchBar().installAtBottom(scrollView: const SizedBox.expand(), restingGap: 21),
      ),
    ));
    final window = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    for (final (keyboard, distance) in <(double, double)>[(0, 101), (10, 101), (90, 101), (300, 308), (10, 101), (0, 101)]) {
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard * tester.view.devicePixelRatio);
      await tester.pumpAndSettle();
      expect(window - tester.getRect(find.byKey(viewKey)).bottom, moreOrLessEquals(distance), reason: 'keyboard $keyboard');
    }
  });

  testWidgets('paints the strip down to the page bottom under a keyboard the page does not resize for', (tester) async {
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        resizeToAvoidBottomInset: false,
        body: CYLSearchBarView.bottomSearchBar().installAtBottom(scrollView: const SizedBox.expand(), coveredHeight: 83),
      ),
    ));
    final strip = find.byWidgetPredicate((widget) => widget is AbsorbPointer && widget.child is SizedBox);
    final window = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    // At rest and under a keyboard lower than the tab bar the strip ends at the tab bar.
    for (final (keyboard, below) in <(double, double)>[(0, 83), (50, 83), (300, 0), (0, 83)]) {
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard * tester.view.devicePixelRatio);
      await tester.pumpAndSettle();
      expect(window - tester.getRect(strip).bottom, moreOrLessEquals(below), reason: 'keyboard $keyboard');
    }
  });

  testWidgets('stays inside the left and right safe areas', (tester) async {
    await tester.pumpWidget(host(CYLSearchBarView.bottomSearchBar().installAtBottom(scrollView: const SizedBox.expand()),
        padding: const EdgeInsets.only(left: 30, right: 48)));
    final screen = tester.getSize(find.byType(Scaffold));
    final bar = tester.getRect(find.byKey(viewKey));
    expect(bar.left, 30);
    expect(screen.width - bar.right, 48);
  });

  testWidgets('keeps the gaps a floating tab bar asks for', (tester) async {
    await tester.pumpWidget(host(CYLSearchBarView.bottomSearchBar()
        .installAtBottom(scrollView: const SizedBox.expand(), restingGap: 21, sideInset: 21, coveredHeight: 80)));
    final screen = tester.getSize(find.byType(Scaffold));
    final bar = tester.getRect(find.byKey(viewKey));
    expect(screen.height - bar.bottom, 101);
    expect(bar.left, 9);
  });
}
