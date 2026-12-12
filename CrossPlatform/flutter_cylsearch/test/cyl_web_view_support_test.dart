// The scheme completion of the URL field and the state machine of a page load (web view support), ported from the Android
// tests CYLSearchURLCompletionTest and CYLSearchPageLoadStateTest: the same cases, case by case.
import 'package:cyl_search_view_controller/cyl_search_view_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const page = 'https://example.com/';
  String completedURL(String text) => CYLSearchURLCompletion.completedURL(text);

  test('aTextWithoutASchemeGetsHttps', () {
    expect(completedURL("example.com"), "https://example.com");
    expect(completedURL("example.com/a?b=c#d"), "https://example.com/a?b=c#d");
    expect(completedURL("example.com:8443/x"), "https://example.com:8443/x");
    expect(completedURL("user@example.com"), "https://user@example.com");
    expect(completedURL("localhost.example.com"), "https://localhost.example.com");
    expect(completedURL("1.2.3.example"), "https://1.2.3.example");
    expect(completedURL("999.1.1.1"), "https://999.1.1.1");
  });

  test('localhostAndIPLiteralsGetHttp', () {
    expect(completedURL("localhost"), "http://localhost");
    expect(completedURL("localhost:8080"), "http://localhost:8080");
    expect(completedURL("localhost:8766/tall.html"), "http://localhost:8766/tall.html");
    expect(completedURL("LOCALHOST/x"), "http://LOCALHOST/x");
    expect(completedURL("app.localhost:3000"), "http://app.localhost:3000");
    expect(completedURL("127.0.0.1"), "http://127.0.0.1");
    expect(completedURL("127.0.0.1:8000/index.html"), "http://127.0.0.1:8000/index.html");
    expect(completedURL("10.0.2.2:8766"), "http://10.0.2.2:8766");
    expect(completedURL("192.168.1.20/admin"), "http://192.168.1.20/admin");
    expect(completedURL("[::1]:8080/x"), "http://[::1]:8080/x");
    expect(completedURL("[fe80::1]"), "http://[fe80::1]");
    expect(completedURL("user@localhost:9000"), "http://user@localhost:9000");
  });

  test('aTextWithASchemeStays', () {
    for (final text in ['https://example.com', 'http://example.com', 'HTTP://EXAMPLE.COM', 'file:///sdcard/a.html', 'ftp://host/x', 'about:blank', 'mailto:someone@example.com', 'data:text/html,<b>x</b>', 'javascript:void(0)', 'tel:+123', 'http://localhost:8080']) {
      expect(completedURL(text), text);
      expect(CYLSearchURLCompletion.hasScheme(text), isTrue, reason: text);
    }
  });

  test('aHostWithAPortIsNotAScheme', () {
    expect(CYLSearchURLCompletion.hasScheme("localhost:8080"), isFalse);
    expect(CYLSearchURLCompletion.hasScheme("example.com:80/path"), isFalse);
    expect(CYLSearchURLCompletion.hasScheme("example.com:65535?x=1"), isFalse);
    expect(CYLSearchURLCompletion.hasScheme("example.com"), isFalse);
    expect(CYLSearchURLCompletion.hasScheme("//example.com"), isFalse);
    expect(CYLSearchURLCompletion.hasScheme("name:123456"), isTrue, reason: "six digits are no port");
  });

  test('whitespaceIsTrimmedAndAnEmptyTextStaysEmpty', () {
    expect(completedURL("  example.com \n"), "https://example.com");
    expect(completedURL(" https://example.com "), "https://example.com");
    expect(completedURL(""), "");
    expect(completedURL("   "), "");
  });

  test('aProtocolRelativeTextGetsOnlyTheScheme', () {
    expect(completedURL("//example.com/x"), "https://example.com/x");
    expect(completedURL("//localhost:8080"), "http://localhost:8080");
  });

  test('aNewStateIsIdle', () {
    final state = CYLSearchPageLoadState();
    expect(state.phase, CYLSearchPageLoadPhase.idle);
    expect(state.url, isNull);
    expect(state.progress, 0);
    expect(state.isLoading, isFalse);
    expect(state.showsProgress, isFalse);
    expect(state.showsFailure, isFalse);
    expect(state.isRefreshing, isFalse);
  });

  test('aLoadStartsProgressesAndFinishes', () {
    final state = CYLSearchPageLoadState();
    state.pageStarted(page);
    expect(state.phase, CYLSearchPageLoadPhase.loading);
    expect(state.url, page);
    expect(state.isLoading, isTrue);
    expect(state.showsProgress, isTrue, reason: "the bar shows from the start, at 0");
    state.progressChanged(0.4);
    expect(state.progress, 0.4);
    state.progressChanged(1);
    expect(state.isLoading, isTrue, reason: "still loading until the end is reported");
    expect(state.showsProgress, isFalse, reason: "a full bar ends");
    state.pageFinished(page);
    expect(state.phase, CYLSearchPageLoadPhase.finished);
    expect(state.progress, 1);
    expect(state.isLoading, isFalse);
    expect(state.showsProgress, isFalse);
  });

  test('progressIsClamped', () {
    final state = CYLSearchPageLoadState();
    state.pageStarted(page);
    state.progressChanged(-3);
    expect(state.progress, 0);
    state.progressChanged(7);
    expect(state.progress, 1);
    state.progressChanged(double.nan);
    expect(state.progress, 0);
  });

  test('progressBeforeTheStartBeginsTheLoadAndIsKept', () {
    final state = CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFinished(page);
    state.progressChanged(0.1);
    expect(state.isLoading, isTrue, reason: "a slow response: progress arrives before the page starts");
    expect(state.url, page, reason: "the old address until the new page starts");
    state.pageStarted("https://example.com/slow");
    expect(state.progress, 0.1);
    expect(state.url, "https://example.com/slow");
  });

  test('aFullProgressAfterTheEndStartsNothing', () {
    final state = CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFinished(page);
    state.progressChanged(1);
    expect(state.phase, CYLSearchPageLoadPhase.finished);
  });

  test('aSecondLoadStartsAtZero', () {
    final state = CYLSearchPageLoadState();
    state.pageStarted(page);
    state.progressChanged(0.8);
    state.pageFinished(page);
    state.pageStarted("https://example.com/next");
    expect(state.progress, 0);
    expect(state.showsProgress, isTrue);
  });

  test('aFailureAfterTheStartShowsTheErrorPageAndTheEndKeepsIt', () {
    final state = CYLSearchPageLoadState();
    state.pageStarted(page);
    state.progressChanged(0.3);
    state.pageFailed(page, "net::ERR_CONNECTION_REFUSED");
    expect(state.phase, CYLSearchPageLoadPhase.failed);
    expect(state.failureDescription, "net::ERR_CONNECTION_REFUSED");
    expect(state.showsFailure, isTrue);
    expect(state.isLoading, isFalse);
    expect(state.showsProgress, isFalse);
    state.progressChanged(0.9);
    expect(state.showsProgress, isFalse, reason: "progress of the web view's own error page shows nothing");
    state.pageFinished(page);
    expect(state.showsFailure, isTrue, reason: "a web view reports the end of a failed load too");
  });

  test('aReloadAfterAFailureRemovesTheErrorPage', () {
    final state = CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFailed(page, "refused");
    state.pageFinished(page);
    state.pageStarted(page);
    expect(state.phase, CYLSearchPageLoadPhase.loading);
    expect(state.failureDescription, isNull);
    expect(state.showsFailure, isFalse);
  });

  test('aReloadWithoutAReportedEndRemovesTheErrorPageToo', () {
    final state = CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFailed(page, "refused");
    state.pageStarted(page);
    expect(state.phase, CYLSearchPageLoadPhase.loading);
  });

  test('aFailureBeforeItsStartSurvivesThatStart', () {
    final state = CYLSearchPageLoadState();
    state.pageFailed(page, "HTTP 404");
    state.pageStarted(page);
    expect(state.showsFailure, isTrue, reason: "an HTTP error arrives before the page starts");
    expect(state.failureDescription, "HTTP 404");
    state.pageFinished(page);
    expect(state.showsFailure, isTrue);
    state.pageStarted(page);
    expect(state.showsFailure, isFalse, reason: "the next start is a new load");
  });

  test('aFailureBeforeItsStartSurvivesAlsoAfterEarlyProgress', () {
    final state = CYLSearchPageLoadState();
    state.progressChanged(0.1);
    state.pageFailed(page, "HTTP 500");
    state.pageStarted(page);
    expect(state.showsFailure, isTrue);
  });

  test('aFailureOfAnotherAddressThanTheOneThatLoadsSurvivesItsStart', () {
    final state = CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFailed("https://example.com/missing", "HTTP 404");
    state.pageStarted("https://example.com/missing");
    expect(state.showsFailure, isTrue, reason: "the first load never reported its end");
  });

  test('aStartOfAnotherAddressRemovesAFailureReportedBeforeIt', () {
    final state = CYLSearchPageLoadState();
    state.pageFailed(page, "HTTP 404");
    state.pageStarted("https://example.com/other");
    expect(state.phase, CYLSearchPageLoadPhase.loading);
    expect(state.url, "https://example.com/other");
  });

  test('theFailedAddressIsTheAddress', () {
    final state = CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFinished(page);
    state.pageFailed("https://nowhere.example/", "refused");
    expect(state.url, "https://nowhere.example/");
    state.pageFailed(null, "again");
    expect(state.url, "https://nowhere.example/", reason: "a failure without an address keeps it");
  });

  test('retryLeavesTheFailureAtOnce', () {
    final state = CYLSearchPageLoadState();
    state.pageFailed(page, "HTTP 404");
    state.retryStarted();
    expect(state.phase, CYLSearchPageLoadPhase.loading);
    expect(state.url, page);
    expect(state.showsProgress, isTrue);
    state.pageFailed(page, "HTTP 404");
    state.pageStarted(page);
    expect(state.showsFailure, isTrue, reason: "the retry failed the same way");
  });

  test('aPullToRefreshHidesTheProgressUntilTheLoadEnds', () {
    final state = CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFinished(page);
    state.refreshStarted();
    expect(state.isRefreshing, isTrue);
    state.pageStarted(page);
    state.progressChanged(0.5);
    expect(state.isLoading, isTrue);
    expect(state.showsProgress, isFalse, reason: "the pull has its own indicator");
    state.pageFinished(page);
    expect(state.isRefreshing, isFalse);
  });

  test('aFailureEndsThePullToRefresh', () {
    final state = CYLSearchPageLoadState();
    state.refreshStarted();
    state.pageStarted(page);
    state.pageFailed(page, "refused");
    expect(state.isRefreshing, isFalse);
    expect(state.showsFailure, isTrue);
  });

  test('leavingThePageResetsEverything', () {
    final state = CYLSearchPageLoadState();
    state.refreshStarted();
    state.pageStarted(page);
    state.progressChanged(0.5);
    state.pageLeft();
    expect(state.phase, CYLSearchPageLoadPhase.idle);
    expect(state.url, isNull);
    expect(state.progress, 0);
    expect(state.isRefreshing, isFalse);
    state.pageFailed(page, "x");
    state.pageLeft();
    expect(state.showsFailure, isFalse);
    expect(state.failureDescription, isNull);
  });

  test('anAddressChangeKeepsThePhase', () {
    final state = CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFinished(page);
    state.addressChanged("https://example.com/#section");
    expect(state.url, "https://example.com/#section");
    expect(state.phase, CYLSearchPageLoadPhase.finished);
    state.addressChanged(null);
    expect(state.url, "https://example.com/#section");
  });
}
