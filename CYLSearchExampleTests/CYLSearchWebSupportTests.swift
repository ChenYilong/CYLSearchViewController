//
//  CYLSearchWebSupportTests.swift
//  CYLSearchExampleTests
//
//  The scheme completion of the URL field and the state machine of a page load (web view support), ported from the Android
//  tests CYLSearchURLCompletionTest and CYLSearchPageLoadStateTest: the same cases, case by case.
//

import XCTest
@testable import CYLSearchViewController

final class CYLSearchWebSupportTests: XCTestCase {

    private let page = "https://example.com/"  // NOSONAR: test input
    private func completed(_ text: String) -> String { CYLSearchURLCompletion.completedURL(text) }

    func testATextWithoutASchemeGetsHttps() {
        XCTAssertEqual(completed("example.com"), "https://example.com")  // NOSONAR: test input
        XCTAssertEqual(completed("example.com/a?b=c#d"), "https://example.com/a?b=c#d")  // NOSONAR: test input
        XCTAssertEqual(completed("example.com:8443/x"), "https://example.com:8443/x")  // NOSONAR: test input
        XCTAssertEqual(completed("user@example.com"), "https://user@example.com")  // NOSONAR: test input
        XCTAssertEqual(completed("localhost.example.com"), "https://localhost.example.com")  // NOSONAR: test input
        XCTAssertEqual(completed("1.2.3.example"), "https://1.2.3.example")  // NOSONAR: test input
        XCTAssertEqual(completed("999.1.1.1"), "https://999.1.1.1")  // NOSONAR: test input
    }

    func testLocalhostAndIPLiteralsGetHttp() {
        XCTAssertEqual(completed("localhost"), "http://localhost")  // NOSONAR: test input
        XCTAssertEqual(completed("localhost:8080"), "http://localhost:8080")  // NOSONAR: test input
        XCTAssertEqual(completed("localhost:8766/tall.html"), "http://localhost:8766/tall.html")  // NOSONAR: test input
        XCTAssertEqual(completed("LOCALHOST/x"), "http://LOCALHOST/x")  // NOSONAR: test input
        XCTAssertEqual(completed("app.localhost:3000"), "http://app.localhost:3000")  // NOSONAR: test input
        XCTAssertEqual(completed("127.0.0.1"), "http://127.0.0.1")  // NOSONAR: test input
        XCTAssertEqual(completed("127.0.0.1:8000/index.html"), "http://127.0.0.1:8000/index.html")  // NOSONAR: test input
        XCTAssertEqual(completed("10.0.2.2:8766"), "http://10.0.2.2:8766")  // NOSONAR: test input
        XCTAssertEqual(completed("192.168.1.20/admin"), "http://192.168.1.20/admin")  // NOSONAR: test input
        XCTAssertEqual(completed("[::1]:8080/x"), "http://[::1]:8080/x")  // NOSONAR: test input
        XCTAssertEqual(completed("[fe80::1]"), "http://[fe80::1]")  // NOSONAR: test input
        XCTAssertEqual(completed("user@localhost:9000"), "http://user@localhost:9000")  // NOSONAR: test input
    }

    func testATextWithASchemeStays() {
        for text in ["https://example.com", "http://example.com", "HTTP://EXAMPLE.COM", "file:///sdcard/a.html", "ftp://host/x", "about:blank", "mailto:someone@example.com", "data:text/html,<b>x</b>", "javascript:void(0)", "tel:+123", "http://localhost:8080"] {  // NOSONAR: test input
            XCTAssertEqual(completed(text), text)
            XCTAssertTrue(CYLSearchURLCompletion.hasScheme(text), text)
        }
    }

    func testAHostWithAPortIsNotAScheme() {
        XCTAssertFalse(CYLSearchURLCompletion.hasScheme("localhost:8080"))
        XCTAssertFalse(CYLSearchURLCompletion.hasScheme("example.com:80/path"))
        XCTAssertFalse(CYLSearchURLCompletion.hasScheme("example.com:65535?x=1"))
        XCTAssertFalse(CYLSearchURLCompletion.hasScheme("example.com"))
        XCTAssertFalse(CYLSearchURLCompletion.hasScheme("//example.com"))
        XCTAssertTrue(CYLSearchURLCompletion.hasScheme("name:123456"), "six digits are no port")
    }

    func testWhitespaceIsTrimmedAndAnEmptyTextStaysEmpty() {
        XCTAssertEqual(completed("  example.com \n"), "https://example.com")  // NOSONAR: test input
        XCTAssertEqual(completed(" https://example.com "), "https://example.com")  // NOSONAR: test input
        XCTAssertEqual(completed(""), "")
        XCTAssertEqual(completed("   "), "")
    }

    func testAProtocolRelativeTextGetsOnlyTheScheme() {
        XCTAssertEqual(completed("//example.com/x"), "https://example.com/x")  // NOSONAR: test input
        XCTAssertEqual(completed("//localhost:8080"), "http://localhost:8080")  // NOSONAR: test input
    }

    func testANewStateIsIdle() {
        let state = CYLSearchPageLoadState()
        XCTAssertEqual(state.phase, .idle)
        XCTAssertNil(state.url)
        XCTAssertEqual(state.progress, 0)
        XCTAssertFalse(state.isLoading)
        XCTAssertFalse(state.showsProgress)
        XCTAssertFalse(state.showsFailure)
        XCTAssertFalse(state.isRefreshing)
    }

    func testALoadStartsProgressesAndFinishes() {
        let state = CYLSearchPageLoadState()
        state.pageStarted(page)
        XCTAssertEqual(state.phase, .loading)
        XCTAssertEqual(state.url, page)
        XCTAssertTrue(state.isLoading)
        XCTAssertTrue(state.showsProgress, "the bar shows from the start, at 0")
        state.progressChanged(0.4)
        XCTAssertEqual(state.progress, 0.4)
        state.progressChanged(1)
        XCTAssertTrue(state.isLoading, "still loading until the end is reported")
        XCTAssertFalse(state.showsProgress, "a full bar ends")
        state.pageFinished(page)
        XCTAssertEqual(state.phase, .finished)
        XCTAssertEqual(state.progress, 1)
        XCTAssertFalse(state.isLoading)
        XCTAssertFalse(state.showsProgress)
    }

    func testProgressIsClamped() {
        let state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.progressChanged(-3)
        XCTAssertEqual(state.progress, 0)
        state.progressChanged(7)
        XCTAssertEqual(state.progress, 1)
        state.progressChanged(Float.nan)
        XCTAssertEqual(state.progress, 0)
    }

    func testProgressBeforeTheStartBeginsTheLoadAndIsKept() {
        let state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.pageFinished(page)
        state.progressChanged(0.1)
        XCTAssertTrue(state.isLoading, "a slow response: progress arrives before the page starts")
        XCTAssertEqual(state.url, page, "the old address until the new page starts")
        state.pageStarted("https://example.com/slow")  // NOSONAR: test input
        XCTAssertEqual(state.progress, 0.1)
        XCTAssertEqual(state.url, "https://example.com/slow")  // NOSONAR: test input
    }

    func testAFullProgressAfterTheEndStartsNothing() {
        let state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.pageFinished(page)
        state.progressChanged(1)
        XCTAssertEqual(state.phase, .finished)
    }

    func testASecondLoadStartsAtZero() {
        let state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.progressChanged(0.8)
        state.pageFinished(page)
        state.pageStarted("https://example.com/next")  // NOSONAR: test input
        XCTAssertEqual(state.progress, 0)
        XCTAssertTrue(state.showsProgress)
    }

    func testAFailureAfterTheStartShowsTheErrorPageAndTheEndKeepsIt() {
        let state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.progressChanged(0.3)
        state.pageFailed(page, description: "net::ERR_CONNECTION_REFUSED")
        XCTAssertEqual(state.phase, .failed)
        XCTAssertEqual(state.failureDescription, "net::ERR_CONNECTION_REFUSED")
        XCTAssertTrue(state.showsFailure)
        XCTAssertFalse(state.isLoading)
        XCTAssertFalse(state.showsProgress)
        state.progressChanged(0.9)
        XCTAssertFalse(state.showsProgress, "progress of the web view's own error page shows nothing")
        state.pageFinished(page)
        XCTAssertTrue(state.showsFailure, "a web view reports the end of a failed load too")
    }

    func testAReloadAfterAFailureRemovesTheErrorPage() {
        let state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.pageFailed(page, description: "refused")
        state.pageFinished(page)
        state.pageStarted(page)
        XCTAssertEqual(state.phase, .loading)
        XCTAssertNil(state.failureDescription)
        XCTAssertFalse(state.showsFailure)
    }

    func testAReloadWithoutAReportedEndRemovesTheErrorPageToo() {
        let state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.pageFailed(page, description: "refused")
        state.pageStarted(page)
        XCTAssertEqual(state.phase, .loading)
    }

    func testAFailureBeforeItsStartSurvivesThatStart() {
        let state = CYLSearchPageLoadState()
        state.pageFailed(page, description: "HTTP 404")
        state.pageStarted(page)
        XCTAssertTrue(state.showsFailure, "an HTTP error arrives before the page starts")
        XCTAssertEqual(state.failureDescription, "HTTP 404")
        state.pageFinished(page)
        XCTAssertTrue(state.showsFailure)
        state.pageStarted(page)
        XCTAssertFalse(state.showsFailure, "the next start is a new load")
    }

    func testAFailureBeforeItsStartSurvivesAlsoAfterEarlyProgress() {
        let state = CYLSearchPageLoadState()
        state.progressChanged(0.1)
        state.pageFailed(page, description: "HTTP 500")
        state.pageStarted(page)
        XCTAssertTrue(state.showsFailure)
    }

    func testAFailureOfAnotherAddressThanTheOneThatLoadsSurvivesItsStart() {
        let state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.pageFailed("https://example.com/missing", description: "HTTP 404")  // NOSONAR: test input
        state.pageStarted("https://example.com/missing")  // NOSONAR: test input
        XCTAssertTrue(state.showsFailure, "the first load never reported its end")
    }

    func testAStartOfAnotherAddressRemovesAFailureReportedBeforeIt() {
        let state = CYLSearchPageLoadState()
        state.pageFailed(page, description: "HTTP 404")
        state.pageStarted("https://example.com/other")  // NOSONAR: test input
        XCTAssertEqual(state.phase, .loading)
        XCTAssertEqual(state.url, "https://example.com/other")  // NOSONAR: test input
    }

    func testTheFailedAddressIsTheAddress() {
        let state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.pageFinished(page)
        state.pageFailed("https://nowhere.example/", description: "refused")  // NOSONAR: test input
        XCTAssertEqual(state.url, "https://nowhere.example/")  // NOSONAR: test input
        state.pageFailed(nil, description: "again")
        XCTAssertEqual(state.url, "https://nowhere.example/", "a failure without an address keeps it")  // NOSONAR: test input
    }

    func testRetryLeavesTheFailureAtOnce() {
        let state = CYLSearchPageLoadState()
        state.pageFailed(page, description: "HTTP 404")
        state.retryStarted()
        XCTAssertEqual(state.phase, .loading)
        XCTAssertEqual(state.url, page)
        XCTAssertTrue(state.showsProgress)
        state.pageFailed(page, description: "HTTP 404")
        state.pageStarted(page)
        XCTAssertTrue(state.showsFailure, "the retry failed the same way")
    }

    func testAPullToRefreshHidesTheProgressUntilTheLoadEnds() {
        let state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.pageFinished(page)
        state.refreshStarted()
        XCTAssertTrue(state.isRefreshing)
        state.pageStarted(page)
        state.progressChanged(0.5)
        XCTAssertTrue(state.isLoading)
        XCTAssertFalse(state.showsProgress, "the pull has its own indicator")
        state.pageFinished(page)
        XCTAssertFalse(state.isRefreshing)
    }

    func testAFailureEndsThePullToRefresh() {
        let state = CYLSearchPageLoadState()
        state.refreshStarted()
        state.pageStarted(page)
        state.pageFailed(page, description: "refused")
        XCTAssertFalse(state.isRefreshing)
        XCTAssertTrue(state.showsFailure)
    }

    func testLeavingThePageResetsEverything() {
        let state = CYLSearchPageLoadState()
        state.refreshStarted()
        state.pageStarted(page)
        state.progressChanged(0.5)
        state.pageLeft()
        XCTAssertEqual(state.phase, .idle)
        XCTAssertNil(state.url)
        XCTAssertEqual(state.progress, 0)
        XCTAssertFalse(state.isRefreshing)
        state.pageFailed(page, description: "x")
        state.pageLeft()
        XCTAssertFalse(state.showsFailure)
        XCTAssertNil(state.failureDescription)
    }

    func testAnAddressChangeKeepsThePhase() {
        let state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.pageFinished(page)
        state.addressChanged("https://example.com/#section")  // NOSONAR: test input
        XCTAssertEqual(state.url, "https://example.com/#section")  // NOSONAR: test input
        XCTAssertEqual(state.phase, .finished)
        state.addressChanged(nil)
        XCTAssertEqual(state.url, "https://example.com/#section")  // NOSONAR: test input
    }
}
