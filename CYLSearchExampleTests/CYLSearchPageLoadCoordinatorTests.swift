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
        coordinator.pageStarted("https://example.com/a")
        coordinator.pageFailed("https://example.com/a", description: "offline")
        XCTAssertTrue(coordinator.errorPage.isShowing)
        coordinator.retry()
        XCTAssertFalse(coordinator.errorPage.isShowing, "retry clears the error page at once")
        XCTAssertEqual(retries, 1)
        XCTAssertTrue(coordinator.state.isLoading)
    }

    func testPageStartedShowsTheAddressInTheField() {
        let bar = CYLSearchBarView(frame: CGRect(x: 0, y: 0, width: 375, height: 56))
        let coordinator = CYLSearchPageLoadCoordinator(container: makeContainer(), searchBarView: bar)
        coordinator.pageStarted("https://example.com/a")
        XCTAssertEqual(bar.text, "https://example.com/a")
        XCTAssertTrue(bar.isLoading)
        coordinator.pageFinished("https://example.com/a")
        XCTAssertFalse(bar.isLoading)
    }

    func testPageLeftEndsTheLoadingStateAndKeepsTheFieldText() {
        let bar = CYLSearchBarView(frame: CGRect(x: 0, y: 0, width: 375, height: 56))
        let coordinator = CYLSearchPageLoadCoordinator(container: makeContainer(), searchBarView: bar)
        coordinator.pageStarted("https://example.com/b")
        coordinator.pageFailed("https://example.com/b", description: "offline")
        coordinator.pageLeft()
        XCTAssertFalse(coordinator.errorPage.isShowing)
        XCTAssertFalse(bar.isLoading)
        XCTAssertEqual(bar.text, "https://example.com/b")
    }

    func testRefreshHandlerAddsAndRemovesTheHeader() {
        let scrollView = UIScrollView()
        let coordinator = CYLSearchPageLoadCoordinator(container: makeContainer(), scrollView: scrollView)
        XCTAssertNil(scrollView.cylHeader)
        coordinator.refreshHandler = {}
        XCTAssertNotNil(scrollView.cylHeader)
        coordinator.refreshHandler = nil
        XCTAssertNil(scrollView.cylHeader)
    }

    func testReleasingTheCoordinatorRemovesTheHeaderItInstalled() {
        let scrollView = UIScrollView()
        autoreleasepool {
            let coordinator = CYLSearchPageLoadCoordinator(container: makeContainer(), scrollView: scrollView)
            coordinator.refreshHandler = {}
            XCTAssertNotNil(scrollView.cylHeader)
        }
        XCTAssertNil(scrollView.cylHeader, "a pull after the release would spin for ever")
    }

    func testReleasingTheCoordinatorKeepsAHeaderTheAppSetUp() {
        let scrollView = UIScrollView()
        CYLSearchView.setRefreshHandler({}, for: scrollView)
        autoreleasepool {
            _ = CYLSearchPageLoadCoordinator(container: makeContainer(), scrollView: scrollView)
        }
        XCTAssertNotNil(scrollView.cylHeader)
    }
}
