// UNVERIFIED (static, not run): the error page and the page lifecycle's deterministic part.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';

void main() {
  testWidgets('shows only while the load has failed and Retry calls the handler after retryStarted', (tester) async {
    final state = CYLSearchPageLoadState();
    final phases = <CYLSearchPageLoadPhase>[];
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: CYLSearchLoadErrorPage(
        state: state,
        retryHandler: () => phases.add(state.phase),
        child: const SizedBox.expand(),
      ),
    ));
    expect(find.text('Retry'), findsNothing);
    state.pageFailed('https://a.b/', 'offline');
    await tester.pump();
    expect(find.text('offline'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(phases, [CYLSearchPageLoadPhase.loading]);
    expect(find.text('Retry'), findsNothing);
  });

  test('the page lifecycle runs a teardown at most once and cancels', () {
    var calls = 0;
    final page = Object();
    final id = CYLSearchPageLifecycle.onPageDealloc(page, () => calls++);
    expect(CYLSearchPageLifecycle.runPending(id), isTrue);
    expect(CYLSearchPageLifecycle.runPending(id), isFalse);
    expect(CYLSearchPageLifecycle.cancelTeardown(page, id), isFalse);
    final other = Object();
    final id2 = CYLSearchPageLifecycle.onPageDealloc(other, () => calls += 10);
    expect(CYLSearchPageLifecycle.cancelTeardown(other, id2), isTrue);
    expect(calls, 1);
  });
}
