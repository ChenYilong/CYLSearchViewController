//
//  CYLSearchCoreBehaviorTests.swift
//  CYLSearchExampleTests
//
//  The behaviour of the core's main types. Their Objective-C names are fenced in
//  CYLSearchCoreRuntimeNameTests.swift.
//

import CYLBottomSearchBar
import CYLSearchViewController
import CYLTableViewPlaceHolder
import ObjectiveC
import UIKit
import XCTest

/**
 * A search controller delegate that records the strings and has no rows.
 */
private final class CYLSearchControllerSmokeDelegate: NSObject, CYLSearchControllerDelegate {
    var strings: [String] = []

    func searchController(_ searchController: CYLSearchController, updateResultsFor searchString: String) {
        strings.append(searchString)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 0 }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell { UITableViewCell() }
}

/**
 * The behaviour of the core's main types.
 */
final class CYLSearchCoreBehaviorTests: XCTestCase {

    func testSearchBarView() {
        let bar = CYLSearchBarView(frame: CGRect(x: 0, y: 0, width: 320, height: 56))
        bar.placeholder = "Search"
        bar.text = "IDG"
        bar.showsCancelButton = true
        bar.cancelButtonTitle = "Cancel"
        bar.fieldBackgroundColor = .secondarySystemBackground
        bar.navigationIcon = .none
        bar.layoutIfNeeded()
        XCTAssertEqual(bar.text, "IDG")
        XCTAssertEqual(bar.placeholder, "Search")
        XCTAssertNotNil(bar.textField)
        XCTAssertFalse(bar.cancelButton.isHidden)
        XCTAssertGreaterThan(bar.sizeThatFits(CGSize(width: 320, height: CGFloat.greatestFiniteMagnitude)).height, 0)
    }

    func testSearchView() {
        let searchView = CYLSearchView(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        searchView.suggestionCacheName = "CYLSearchCoreRuntimeNameTests"
        searchView.suggestions = ["Swift", "Objective-C"]
        searchView.showsSuggestionCacheHeader = false
        searchView.clearSuggestionCache()
        searchView.searchBarView.text = "Swift"
        searchView.searchBarView(searchView.searchBarView, textDidChange: "Swift")
        XCTAssertEqual(searchView.suggestionsTableView.numberOfRows(inSection: 0), 1)
        searchView.searchBarViewSearchButtonClicked(searchView.searchBarView)
        XCTAssertEqual(searchView.suggestionCache?.cachedQueries().first, "Swift")
        searchView.clearSuggestionCache()
        XCTAssertEqual(searchView.suggestionCache?.cachedQueries().count, 0)
    }

    func testSearchTableViewController() {
        let screen = CYLSearchTableViewController(style: .plain)
        screen.showsSearchBar = true
        screen.hidesSearchBarWhenEmptyViewShowing = true
        screen.hidesSearchBarInitially = false
        XCTAssertNil(screen.searchController, "nothing before the view loads")
        screen.loadViewIfNeeded()
        XCTAssertNotNil(screen.searchController)
        XCTAssertIdentical(screen.tableView.tableHeaderView, screen.searchBar)
        screen.showEmptyView(text: "None", detailText: nil)
        XCTAssertTrue(screen.isEmptyViewShowing)
        XCTAssertNil(screen.tableView.tableHeaderView)
        screen.hideEmptyView()
        XCTAssertIdentical(screen.tableView.tableHeaderView, screen.searchBar)
        screen.showsSearchBar = false
        XCTAssertNil(screen.searchBar)
        XCTAssertNil(screen.searchController)
    }

    func testSearchController() {
        XCTAssertEqual(NSStringFromClass(CYLSearchController.self), "CYLSearchController")
        XCTAssertTrue(CYLSearchController.isSubclass(of: UIViewController.self))
        let contents = UITableViewController(style: .plain)
        let navigation = UINavigationController(rootViewController: contents)
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        let window = scene.map(UIWindow.init(windowScene:)) ?? UIWindow()
        window.frame = CGRect(x: 0, y: 0, width: 402, height: 874)
        window.rootViewController = navigation
        window.makeKeyAndVisible()
        contents.loadViewIfNeeded()

        let search = CYLSearchController(contentsViewController: contents)
        let delegate = CYLSearchControllerSmokeDelegate()
        search.searchResultsDelegate = delegate
        let launchView = UIView()
        search.launchView = launchView
        search.dimmingColor = .black
        search.supportsSwipeToDismissSearch = true
        search.alwaysShowsSearchResultsController = false
        search.installSearchBar(asHeaderOf: contents.tableView)
        // The history hook: the built-in store of CYLSearchResources, set as the controller's historyStore.
        let history = CYLSearchResources.suggestionCache(policy: .userDefaults, name: "CYLSearchCoreBehaviorTests")
        XCTAssertNotNil(history)
        search.historyStore = history
        XCTAssertIdentical(search.historyStore, history)
        history?.removeAllQueries()
        XCTAssertTrue((search.searchBar as AnyObject) is CYLSearchBarView)
        XCTAssertIdentical(contents.tableView.tableHeaderView, search.searchBar)
        XCTAssertIdentical(search.launchView, launchView)
        XCTAssertEqual(search.dimmingColor, .black)
        XCTAssertTrue(search.supportsSwipeToDismissSearch)
        XCTAssertFalse(search.isActive)

        // The window has to be on screen first; there is no state to wait for.
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.3))
        search.setActive(true, animated: false)
        waitUntil(search.isActive && !delegate.strings.isEmpty)
        XCTAssertTrue(search.isActive)
        XCTAssertEqual(delegate.strings.first, "")
        search.searchBar.text = "Obj"
        waitUntil(delegate.strings.last == "Obj")
        XCTAssertEqual(delegate.strings.last, "Obj")
        search.showEmptyView(text: "None", detailText: nil, buttonTitle: nil, buttonAction: nil)
        XCTAssertTrue(search.isEmptyViewShowing)
        search.hideEmptyView()
        XCTAssertGreaterThan(search.searchBarMaxY, 0)
        search.setActive(false, animated: false)
        XCTAssertFalse(search.isActive)

        assertOtherControllerInitializers(contents: contents)
        history?.removeAllQueries()
        window.rootViewController = nil
        window.isHidden = true
    }

    func testResources() {
        XCTAssertGreaterThan(CYLSearchResources.localizedString(forKey: "search.cancel").count, 0)
        XCTAssertEqual(CYLSearchResources.localizedString(forKey: "search.cancel", language: "zh-Hans"), "取消")
    }

    private func waitUntil(_ condition: @autoclosure () -> Bool, timeout: TimeInterval = 5) {
        let deadline = Date(timeIntervalSinceNow: timeout)
        while !condition() && Date() < deadline {
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
        }
    }

    private func assertOtherControllerInitializers(contents: UITableViewController) {
        let withTable = CYLSearchController(contentsViewController: contents, resultsTableViewStyle: .grouped)
        XCTAssertNotNil(withTable.tableView)
        let withResults = CYLSearchController(contentsViewController: contents, resultsViewController: UIViewController())
        XCTAssertNil(withResults.tableView)
        withResults.install(in: contents.navigationItem)
        XCTAssertIdentical(contents.navigationItem.titleView, withResults.searchBar)
    }
}
