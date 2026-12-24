//
//  CYLSearchPageLoadCoordinatorTests.swift
//  CYLSearchExampleTests
//
//  The page load coordinator: error page, retry, address field, loading state and the pull-to-refresh header it installs.
//

@testable import CYLSearchViewController
import CYLTableViewPlaceHolder
import UIKit
import XCTest

@MainActor
final class CYLSearchPageLoadCoordinatorTests: XCTestCase {

    /// The coordinator holds its container weakly (like the page it covers), so the test keeps every container alive.
    private var containers: [UIView] = []

    private func makeContainer() -> UIView {
        let container = UIView(frame: CGRect(x: 0, y: 0, width: 375, height: 600))
        containers.append(container)
        return container
    }

    func testFailureShowsTheErrorPageAndRetryHidesItAndCallsTheHandlerOnce() {
        let coordinator = CYLSearchPageLoadCoordinator(container: makeContainer())
        var retries = 0
        coordinator.retryHandler = { retries += 1 }
        coordinator.pageStarted("example.com/a")
        coordinator.pageFailed("example.com/a", description: "offline")
        XCTAssertTrue(coordinator.errorPage.isShowing)
        coordinator.retry()
        XCTAssertFalse(coordinator.errorPage.isShowing, "retry clears the error page at once")
        XCTAssertEqual(retries, 1)
        XCTAssertTrue(coordinator.state.isLoading)
    }

    func testPageStartedShowsTheAddressInTheField() {
        let bar = CYLSearchBarView(frame: CGRect(x: 0, y: 0, width: 375, height: 56))
        let coordinator = CYLSearchPageLoadCoordinator(container: makeContainer(), searchBarView: bar)
        coordinator.pageStarted("example.com/a")
        XCTAssertEqual(bar.text, "example.com/a")
        XCTAssertTrue(bar.isLoading)
        coordinator.pageFinished("example.com/a")
        XCTAssertFalse(bar.isLoading)
    }

    func testPageLeftEndsTheLoadingStateAndKeepsTheFieldText() {
        let bar = CYLSearchBarView(frame: CGRect(x: 0, y: 0, width: 375, height: 56))
        let coordinator = CYLSearchPageLoadCoordinator(container: makeContainer(), searchBarView: bar)
        coordinator.pageStarted("example.com/b")
        coordinator.pageFailed("example.com/b", description: "offline")
        coordinator.pageLeft()
        XCTAssertFalse(coordinator.errorPage.isShowing)
        XCTAssertFalse(bar.isLoading)
        XCTAssertEqual(bar.text, "example.com/b")
    }

    func testRefreshHandlerAddsAndRemovesTheHeader() {
        let scrollView = UIScrollView()
        let coordinator = CYLSearchPageLoadCoordinator(container: makeContainer(), scrollView: scrollView)
        XCTAssertNil(scrollView.cylHeader)
        coordinator.refreshHandler = { /* the test only needs a handler to exist */ }
        XCTAssertNotNil(scrollView.cylHeader)
        // A web page scrolls far: a drag from the middle must not refresh it (as on Android).
        XCTAssertEqual(scrollView.cylHeader?.triggerMode, .onEdge)
        coordinator.refreshHandler = nil
        XCTAssertNil(scrollView.cylHeader)
    }

    func testRefreshHandlerTriggerModeIsAnywhereUnlessAsked() {
        let scrollView = UIScrollView()
        CYLSearchView.setRefreshHandler({ /* the test only needs a handler to exist */ }, for: scrollView)
        XCTAssertEqual(scrollView.cylHeader?.triggerMode, .anywhere)
        CYLSearchView.setRefreshHandler({ /* the test only needs a handler to exist */ }, for: scrollView, triggerMode: .onEdge)
        XCTAssertEqual(scrollView.cylHeader?.triggerMode, .onEdge)
        CYLSearchView.setRefreshHandler(nil, for: scrollView, triggerMode: .onEdge)
        XCTAssertNil(scrollView.cylHeader)
    }

    func testReleasingTheCoordinatorRemovesTheHeaderItInstalled() {
        let scrollView = UIScrollView()
        autoreleasepool {
            let coordinator = CYLSearchPageLoadCoordinator(container: makeContainer(), scrollView: scrollView)
            coordinator.refreshHandler = { /* the test only needs a handler to exist */ }
            XCTAssertNotNil(scrollView.cylHeader)
        }
        XCTAssertNil(scrollView.cylHeader, "a pull after the release would spin for ever")
    }

    func testReleasingTheCoordinatorKeepsAHeaderTheAppSetUp() {
        let scrollView = UIScrollView()
        CYLSearchView.setRefreshHandler({ /* the test only needs a handler to exist */ }, for: scrollView)
        autoreleasepool {
            _ = CYLSearchPageLoadCoordinator(container: makeContainer(), scrollView: scrollView)
        }
        XCTAssertNotNil(scrollView.cylHeader)
    }
    func testASecondFailureTellsTheObserversOfTheNewText() {
        let state = CYLSearchPageLoadState()
        state.pageFailed("example.com/a", description: "first")
        var seen: [String?] = []
        state.addChangeObserver { seen.append($0.failureDescription) }
        state.pageFailed("example.com/a", description: "second")
        state.pageFailed("example.com/a", description: "second")
        XCTAssertEqual(seen, ["second"])
    }

    func testASecondFailureShowsItsTextOnOnePageAndRetryRemovesIt() {
        let container = makeContainer()
        let coordinator = CYLSearchPageLoadCoordinator(container: container)
        coordinator.pageFailed("example.com/a", description: "first failure")
        coordinator.pageFailed("example.com/a", description: "second failure")
        let pages = container.subviews.filter { $0.accessibilityIdentifier == "CYLSearchLoadErrorPage" }
        XCTAssertEqual(pages.count, 1)
        func texts(in view: UIView) -> [String] {
            let own = (view as? UILabel)?.text.map { [$0] } ?? []
            return own + view.subviews.flatMap { texts(in: $0) }
        }
        container.layoutIfNeeded()
        let shown = pages.first.map { texts(in: $0) } ?? []
        XCTAssertTrue(shown.contains("second failure"), "\(shown)")
        XCTAssertFalse(shown.contains("first failure"), "\(shown)")
        coordinator.retry()
        XCTAssertFalse(coordinator.errorPage.isShowing)
    }
}
