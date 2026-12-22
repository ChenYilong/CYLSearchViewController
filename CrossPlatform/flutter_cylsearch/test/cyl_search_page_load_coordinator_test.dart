// The coordinator's state transitions and its address field handling.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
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

  test('the failure description is set before an observer sees the failed phase', () {
    final state = CYLSearchPageLoadState();
    String? seen;
    state.addChangeObserver((s) {
      if (s.phase == CYLSearchPageLoadPhase.failed) seen = s.failureDescription;
    });
    state.pageFailed('https://a.b/', 'offline');
    expect(seen, 'offline');
  });

  test('a new address waits while the person edits, and the field shows it when editing ends', () async {
    const channel = MethodChannel('cyl_coordinator_editing_test');
    final texts = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'setText') texts.add((call.arguments as Map)['text'] as String);
      return null;
    });
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    final bar = CYLSearchBarWidgetController()..attach(channel);
    final coordinator = CYLSearchPageLoadCoordinator(container: const SizedBox(), searchBarView: bar);
    coordinator.pageStarted('https://a.b/');
    coordinator.editingBegan();
    coordinator.addressChanged('https://a.b/next');
    coordinator.pageFinished('https://a.b/next');
    await Future<void>.delayed(Duration.zero);
    expect(texts, ['https://a.b/']);
    coordinator.editingEnded();
    await Future<void>.delayed(Duration.zero);
    expect(texts, ['https://a.b/', 'https://a.b/next']);
    coordinator.pageFinished('https://a.b/next');
    await Future<void>.delayed(Duration.zero);
    expect(texts.length, 2, reason: 'an address is handed to the field once');
  });
}
