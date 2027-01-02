// The error page and the page lifecycle's deterministic part.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';
import 'package:cyl_search_view_controller/src/cyl_search_page_lifecycle.dart' show cylRunPendingTeardown;

void main() {
  testWidgets('shows only while the load has failed and Retry calls the handler after retryStarted', (tester) async {
    final state = CYLSearchPageLoadState();
    final phases = <CYLSearchPageLoadPhase>[];
    const image = Key('placeholder');
    Map<String, Object?>? imageParams;
    cylPlatformViewOverride = (type, params, onCreated) {
      imageParams = params;
      return const SizedBox.expand(key: image);
    };
    addTearDown(() => cylPlatformViewOverride = null);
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
    expect(tester.getSize(find.byKey(image)).height, 200);
    expect(imageParams?['placeholderStyle'], 'empty');
    expect(imageParams?['text'], isNotEmpty);
    final button = find.ancestor(of: find.text('Retry'), matching: find.byType(Container)).first;
    expect(tester.getSize(button).height, greaterThanOrEqualTo(44));
    expect(tester.getSize(button).width, lessThan(400));
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(phases, [CYLSearchPageLoadPhase.loading]);
    expect(find.text('Retry'), findsNothing);
  });

  test('the page lifecycle runs a teardown at most once and cancels', () {
    var calls = 0;
    final page = Object();
    final id = CYLSearchPageLifecycle.onPageDealloc(page, () => calls++);
    expect(cylRunPendingTeardown(id), isTrue);
    expect(cylRunPendingTeardown(id), isFalse);
    expect(CYLSearchPageLifecycle.cancelTeardown(page, id), isFalse);
    final other = Object();
    final id2 = CYLSearchPageLifecycle.onPageDealloc(other, () => calls += 10);
    expect(CYLSearchPageLifecycle.cancelTeardown(other, id2), isTrue);
    expect(calls, 1);
  });

  test('cancelling one teardown of a page keeps the other teardown', () {
    var calls = 0;
    final page = Object();
    final first = CYLSearchPageLifecycle.onPageDealloc(page, () => calls += 1);
    final second = CYLSearchPageLifecycle.onPageDealloc(page, () => calls += 10);
    expect(CYLSearchPageLifecycle.cancelTeardown(page, first), isTrue);
    // The second teardown is still pending and runs once (the finalizer runs it the same way).
    expect(cylRunPendingTeardown(second), isTrue);
    expect(CYLSearchPageLifecycle.cancelTeardown(page, second), isFalse);
    expect(calls, 10);
  });
}
