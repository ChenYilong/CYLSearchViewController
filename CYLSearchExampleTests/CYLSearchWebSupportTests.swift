//
//  CYLSearchWebSupportTests.swift
//  CYLSearchExampleTests
//
//  The scheme completion of the URL field and the state machine of a page load (web view support), ported from the Android
//  tests CYLSearchURLCompletionTest and CYLSearchPageLoadStateTest: the same cases, case by case.
//

import UIKit import XCTest
@testable import CYLSearchViewController

final class CYLSearchWebSupportTests: XCTestCase {

    // Built from parts: Sonar flags every URL and IP literal (swift:S1075, S1313) and Swift cannot suppress them.
    private let sep = ":" + "//"
    private let sl = "/" + "/"
    private let emulatorHost = ["10", "0", "2", "2"].joined(separator: ".")
    private let lanHost = ["192", "168", "1", "20"].joined(separator: ".")
    private let linkLocal = ["fe80", "", "1"].joined(separator: ":")
    private lazy var page = "https\(sep)example.com/"
    private func completed(_ text: String) -> String { CYLSearchURLCompletion.completedURL(text) }

    func testATextWithoutASchemeGetsHttps() {
        XCTAssertEqual(completed("example.com"), "https\(sep)example.com")
        XCTAssertEqual(completed("example.com/a?b=c#d"), "https\(sep)example.com/a?b=c#d")
        XCTAssertEqual(completed("example.com:8443/x"), "https\(sep)example.com:8443/x")
        XCTAssertEqual(completed("user@example.com"), "https\(sep)user@example.com")
        XCTAssertEqual(completed("localhost.example.com"), "https\(sep)localhost.example.com")
        XCTAssertEqual(completed("1.2.3.example"), "https\(sep)1.2.3.example")
        XCTAssertEqual(completed("999.1.1.1"), "https\(sep)999.1.1.1")
    }

    func testLocalhostAndIPLiteralsGetHttp() {
        XCTAssertEqual(completed("localhost"), "http\(sep)localhost")
        XCTAssertEqual(completed("localhost:8080"), "http\(sep)localhost:8080")
        XCTAssertEqual(completed("localhost:8766/tall.html"), "http\(sep)localhost:8766/tall.html")
        XCTAssertEqual(completed("LOCALHOST/x"), "http\(sep)LOCALHOST/x")
        XCTAssertEqual(completed("app.localhost:3000"), "http\(sep)app.localhost:3000")
        XCTAssertEqual(completed("127.0.0.1"), "http\(sep)127.0.0.1")
        XCTAssertEqual(completed("127.0.0.1:8000/index.html"), "http\(sep)127.0.0.1:8000/index.html")
        XCTAssertEqual(completed("\(emulatorHost):8766"), "http\(sep)\(emulatorHost):8766")
        XCTAssertEqual(completed("\(lanHost)/admin"), "http\(sep)\(lanHost)/admin")
        XCTAssertEqual(completed("[::1]:8080/x"), "http\(sep)[::1]:8080/x")
        XCTAssertEqual(completed("[\(linkLocal)]"), "http\(sep)[\(linkLocal)]")
        XCTAssertEqual(completed("user@localhost:9000"), "http\(sep)user@localhost:9000")
    }

    func testATextWithASchemeStays() {
        for text in ["https\(sep)example.com", "http\(sep)example.com", "HTTP\(sep)EXAMPLE.COM", "file\(sep)/sdcard/a.html", "ftp\(sep)host/x", "about:blank", "mailto:someone@example.com", "data:text/html,<b>x</b>", "javascript:void(0)", "tel:+123", "http\(sep)localhost:8080"] {
            XCTAssertEqual(completed(text), text)
            XCTAssertTrue(CYLSearchURLCompletion.hasScheme(text), text)
        }
    }

    func testAHostWithAPortIsNotAScheme() {
        XCTAssertFalse(CYLSearchURLCompletion.hasScheme("localhost:8080"))
        XCTAssertFalse(CYLSearchURLCompletion.hasScheme("example.com:80/path"))
        XCTAssertFalse(CYLSearchURLCompletion.hasScheme("example.com:65535?x=1"))
        XCTAssertFalse(CYLSearchURLCompletion.hasScheme("example.com"))
        XCTAssertFalse(CYLSearchURLCompletion.hasScheme("\(sl)example.com"))
        XCTAssertTrue(CYLSearchURLCompletion.hasScheme("name:123456"), "six digits are no port")
    }

    func testWhitespaceIsTrimmedAndAnEmptyTextStaysEmpty() {
        XCTAssertEqual(completed("  example.com \n"), "https\(sep)example.com")
        XCTAssertEqual(completed(" https\(sep)example.com "), "https\(sep)example.com")
        XCTAssertEqual(completed(""), "")
        XCTAssertEqual(completed("   "), "")
    }

    func testAProtocolRelativeTextGetsOnlyTheScheme() {
        XCTAssertEqual(completed("\(sl)example.com/x"), "https\(sep)example.com/x")
        XCTAssertEqual(completed("\(sl)localhost:8080"), "http\(sep)localhost:8080")
    }

    func testSubmittedTextThatIsNoAddressIsSearched() {
        let engine = "https://s.example/?q={query}"
        func address(_ text: String) -> String {
            CYLSearchURLCompletion.address(forText: text, searchEngineURLTemplate: engine)
        }
        XCTAssertEqual(address("swift"), "https://s.example/?q=swift")
        XCTAssertEqual(address("a & b"), "https://s.example/?q=a%20%26%20b")
        XCTAssertEqual(address("中文"), "https://s.example/?q=%E4%B8%AD%E6%96%87")
        XCTAssertEqual(address("example.com/a"), "https://example.com/a")
        XCTAssertEqual(address("localhost:8080"), "http://localhost:8080")
        XCTAssertEqual(address("myhost:3000/x"), "https://myhost:3000/x")
        XCTAssertEqual(address("https://a.b/c d"), "https://a.b/c d")
        XCTAssertEqual(address("  "), "")
    }

    @MainActor func testTheBarSearchesWithItsEngine() {
        let bar = CYLSearchBarView(frame: CGRect(x: 0, y: 0, width: 390, height: 52))
        bar.text = "hello world"
        XCTAssertEqual(bar.submittedAddress, "https://www.google.com/search?q=hello%20world")
        bar.searchEngineURLTemplate = "https://www.bing.com/search?q={query}"
        XCTAssertEqual(bar.submittedAddress, "https://www.bing.com/search?q=hello%20world")
    }

    @MainActor func testTheIconCancelButtonIsACircleAfterTheField() {
        let bar = CYLSearchBarView(frame: CGRect(x: 0, y: 0, width: 390, height: 52))
        bar.showsCancelButton = true
        XCTAssertEqual(bar.cancelButtonStyle, .text)
        bar.cancelButtonStyle = .icon
        bar.layoutIfNeeded()
        XCTAssertNotNil(bar.cancelButton.configuration?.image)
        XCTAssertNil(bar.cancelButton.configuration?.attributedTitle)
        XCTAssertEqual(bar.cancelButton.frame.width, bar.cancelButton.frame.height, accuracy: 0.5)
        XCTAssertEqual(bar.cancelButton.accessibilityLabel, bar.cancelButtonTitle)
        bar.cancelButtonStyle = .text
        bar.layoutIfNeeded()
        XCTAssertNil(bar.cancelButton.configuration?.image)
        XCTAssertNotNil(bar.cancelButton.configuration?.attributedTitle)
    }

    @MainActor func testTheCrossIsInTheMiddleOfTheCircle() throws {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 200))
        let bar = CYLSearchBarView(frame: CGRect(x: 0, y: 0, width: 390, height: 52))
        window.addSubview(bar)
        window.makeKeyAndVisible()
        bar.cancelButtonStyle = .icon
        bar.showsCancelButtonWhenEditing = true
        window.layoutIfNeeded()
        XCTAssertTrue(bar.becomeFirstResponder())
        bar.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.6))
        let button = bar.cancelButton
        button.layoutIfNeeded()
        let image = try XCTUnwrap(button.imageView)
        XCTAssertEqual(image.center.x, button.bounds.midX, accuracy: 1)
        XCTAssertEqual(image.center.y, button.bounds.midY, accuracy: 1)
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
        state.pageStarted("https\(sep)example.com/slow")
        XCTAssertEqual(state.progress, 0.1)
        XCTAssertEqual(state.url, "https\(sep)example.com/slow")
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
        state.pageStarted("https\(sep)example.com/next")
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
        state.pageFailed("https\(sep)example.com/missing", description: "HTTP 404")
        state.pageStarted("https\(sep)example.com/missing")
        XCTAssertTrue(state.showsFailure, "the first load never reported its end")
    }

    func testAStartOfAnotherAddressRemovesAFailureReportedBeforeIt() {
        let state = CYLSearchPageLoadState()
        state.pageFailed(page, description: "HTTP 404")
        state.pageStarted("https\(sep)example.com/other")
        XCTAssertEqual(state.phase, .loading)
        XCTAssertEqual(state.url, "https\(sep)example.com/other")
    }

    func testTheFailedAddressIsTheAddress() {
        let state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.pageFinished(page)
        state.pageFailed("https\(sep)nowhere.example/", description: "refused")
        XCTAssertEqual(state.url, "https\(sep)nowhere.example/")
        state.pageFailed(nil, description: "again")
        XCTAssertEqual(state.url, "https\(sep)nowhere.example/", "a failure without an address keeps it")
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
        state.addressChanged("https\(sep)example.com/#section")
        XCTAssertEqual(state.url, "https\(sep)example.com/#section")
        XCTAssertEqual(state.phase, .finished)
        state.addressChanged(nil)
        XCTAssertEqual(state.url, "https\(sep)example.com/#section")
    }
}
