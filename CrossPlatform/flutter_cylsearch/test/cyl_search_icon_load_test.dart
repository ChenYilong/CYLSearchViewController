// The observers of a page load state, the address of a submitted text and the engine names: the same cases as the Android
// tests CYLSearchIconEnginesTest and CYLSearchURLCompletionTest.
import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String address(String text) => CYLSearchURLCompletion.address(text);

  test('aWebAddressIsCompletedAndAnyOtherTextIsSearched', () {
    expect(address('example.com'), 'https://example.com');
    expect(address('localhost:8080'), 'http://localhost:8080');
    expect(address('https://a.com/x'), 'https://a.com/x');
    expect(address('hello world'), 'https://www.google.com/search?q=hello%20world');
    expect(address('a+b*c'), 'https://www.google.com/search?q=a%2Bb%2Ac');
    expect(address('   '), '');
    expect(CYLSearchURLCompletion.address('cats', searchEngineURLTemplate: 'https://x.test/?q={query}'), 'https://x.test/?q=cats');
  });

  test('observersHearPhaseAndProgressChangesUntilRemoved', () {
    final state = CYLSearchPageLoadState();
    final heard = <double>[];
    final token = state.addChangeObserver((current) => heard.add(current.progress));
    state.pageStarted('https://a.com');
    state.progressChanged(0.5);
    state.removeChangeObserver(token);
    state.pageFinished('https://a.com');
    expect(heard, [0.0, 0.5]);
  });

  test('theEngineNamesAreTheTypeNamesOfCYLAnimatedItem', () {
    expect(CYLSearchIconEngines.all, ['Lottie', 'GIF', 'Rive', 'PAG', 'SVGA']);
  });

  testWidgets('theHudShowsTheBarWhileAPageLoadsOnly', (tester) async {
    final state = CYLSearchPageLoadState();
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: CYLSearchLoadProgressHUD(state: state, child: const SizedBox(width: 100, height: 100)),
    ));
    expect(find.byType(Positioned), findsNothing);
    state.pageStarted('https://a.com');
    state.progressChanged(0.4);
    await tester.pump();
    expect(find.byType(Positioned), findsOneWidget);
    // The bar is drawn: the test surface is 800 wide, and the bar is 3 high.
    expect(tester.getSize(find.byType(ColoredBox)), const Size(320, 3));
    state.pageFinished('https://a.com');
    await tester.pump();
    expect(find.byType(Positioned), findsNothing);
  });
}
