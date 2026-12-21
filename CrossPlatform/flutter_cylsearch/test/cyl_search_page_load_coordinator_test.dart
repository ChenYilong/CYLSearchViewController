// UNVERIFIED (static): the cases of the Android CYLSearchPageLoadCoordinatorTest and the iOS
// CYLSearchPageLoadCoordinatorTests, on what the coordinator hands to the widgets.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';

const page = 'https://example.com/';

void main() {
  test('a load drives the field and the progress together', () {
    final coordinator = CYLSearchPageLoadCoordinator();
    coordinator.pageStarted(page);
    expect(coordinator.searchBarView.text, page);
    expect(coordinator.searchBarView.isLoading, isTrue);
    expect(coordinator.state.showsProgress, isTrue);
    coordinator.pageFinished(page);
    expect(coordinator.searchBarView.isLoading, isFalse);
  });

  test('the field keeps what the person types', () {
    final coordinator = CYLSearchPageLoadCoordinator();
    coordinator.pageStarted(page);
    coordinator.pageFinished(page);
    coordinator.searchBarView.onBeginEditing();
    coordinator.addressChanged('https://example.com/redirected');
    // Null leaves the native field as it is; the new address arrives with the first event after editing.
    expect(coordinator.searchBarView.text, isNull);
    coordinator.searchBarView.onEndEditing();
    coordinator.progressChanged(0.5);
    expect(coordinator.searchBarView.text, 'https://example.com/redirected');
  });

  test('an address is handed to the field once, so a rebuild keeps the typed text', () {
    final coordinator = CYLSearchPageLoadCoordinator();
    coordinator.pageStarted(page);
    coordinator.progressChanged(0.2);
    // Not read yet: the address is still there for the first rebuild.
    expect(coordinator.searchBarView.text, page);
    coordinator.progressChanged(0.4);
    expect(coordinator.searchBarView.text, isNull);
  });

  testWidgets('the Retry button calls the handler once', (tester) async {
    final coordinator = CYLSearchPageLoadCoordinator();
    var retries = 0;
    coordinator.retryHandler = () => retries++;
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(data: const MediaQueryData(), child: coordinator.errorPage(child: const SizedBox.expand())),
    ));
    coordinator.pageFailed(page, 'offline');
    await tester.pump();
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(retries, 1);
    expect(coordinator.state.isLoading, isTrue);
    coordinator.pageFailed(page, 'offline');
    coordinator.retry();
    expect(retries, 2);
    coordinator.dispose();
  });

  test('leaving the page clears everything and keeps the text', () {
    final coordinator = CYLSearchPageLoadCoordinator();
    coordinator.pageStarted(page);
    coordinator.pageFailed(page, 'refused');
    coordinator.pageLeft();
    expect(coordinator.state.showsFailure, isFalse);
    // The first read still hands over the address; nothing replaces it with an empty text.
    expect(coordinator.searchBarView.text, page);
  });

  test('the history enables back and forward', () {
    final coordinator = CYLSearchPageLoadCoordinator();
    coordinator.historyChanged(canGoBack: true, canGoForward: false);
    expect(coordinator.searchBarView.canGoBack, isTrue);
    expect(coordinator.searchBarView.canGoForward, isFalse);
  });

  test('a pull completes when the load ends', () async {
    final coordinator = CYLSearchPageLoadCoordinator();
    var pulls = 0;
    var done = false;
    coordinator.refreshHandler = () => pulls++;
    final refresh = coordinator.onRefresh().then((_) => done = true);
    expect(pulls, 1);
    coordinator.pageStarted(page);
    expect(coordinator.state.showsProgress, isFalse);
    expect(done, isFalse);
    coordinator.pageFinished(page);
    await refresh;
    expect(done, isTrue);
  });

  test('events after dispose do nothing', () {
    final coordinator = CYLSearchPageLoadCoordinator();
    coordinator.dispose();
    coordinator.pageFinished(page);
    coordinator.dispose();
  });

  test('the failure text is ready when the phase changes', () {
    final state = CYLSearchPageLoadState();
    String? seen;
    state.addChangeObserver((value) => seen = value.failureDescription);
    state.pageFailed(page, 'offline');
    expect(seen, 'offline');
  });
}
