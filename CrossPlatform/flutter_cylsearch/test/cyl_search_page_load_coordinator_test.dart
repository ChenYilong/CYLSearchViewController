// UNVERIFIED (static, not analyzed or run: no Dart SDK on the writing machine): the coordinator's state transitions.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';

void main() {
  test('events move the state and notify', () {
    final coordinator = CYLSearchPageLoadCoordinator(container: const SizedBox());
    var notified = 0;
    coordinator.addListener(() => notified++);
    final state = coordinator.state;
    coordinator.pageStarted('https://a.b/');
    expect(state.phase, CYLSearchPageLoadPhase.loading);
    expect(state.url, 'https://a.b/');
    coordinator.progressChanged(0.5);
    expect(state.progress, 0.5);
    coordinator.pageFinished('https://a.b/');
    expect(state.phase, CYLSearchPageLoadPhase.finished);
    coordinator.pageFailed('https://a.b/', 'offline');
    expect(state.showsFailure, isTrue);
    expect(state.failureDescription, 'offline');
    coordinator.pageLeft();
    expect(state.phase, CYLSearchPageLoadPhase.idle);
    expect(state.url, isNull);
    expect(notified, 5);
  });

  test('retry leaves the failure, loads again and calls the handler; history sets the buttons', () {
    final coordinator = CYLSearchPageLoadCoordinator(container: const SizedBox());
    final seen = <CYLSearchPageLoadPhase>[];
    coordinator.retryHandler = () => seen.add(coordinator.state.phase);
    coordinator.pageFailed('https://a.b/', 'offline');
    coordinator.retry();
    expect(seen, [CYLSearchPageLoadPhase.loading]);
    expect(coordinator.state.failureDescription, isNull);
    coordinator.historyChanged(canGoBack: false, canGoForward: true);
    expect(coordinator.canGoBack, isFalse);
    expect(coordinator.canGoForward, isTrue);
  });

  test('aFailureObserverReadsTheNewAddressAndText', () {
    final state = CYLSearchPageLoadState();
    state.pageStarted('https://a.b/');
    List<String?>? seen;
    state.addChangeObserver((s) {
      if (s.phase == CYLSearchPageLoadPhase.failed) seen = [s.url, s.failureDescription];
    });
    state.pageFailed('https://a.b/missing', 'offline');
    expect(seen, ['https://a.b/missing', 'offline']);
  });
}
