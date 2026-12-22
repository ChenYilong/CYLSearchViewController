import XCTest
import UIKit
import CYLSearchViewController
@testable import CYLSearchExample

/**
 * The BottomSearchBar style of `CYLSearchBarView` (docs/bottom-search-bar.md).
 */
final class CYLSearchBottomBarTests: XCTestCase {

    private var window: UIWindow!

    override func setUp() {
        super.setUp()
        if let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first {
            window = UIWindow(windowScene: scene)
        } else {
            window = UIWindow(frame: UIScreen.main.bounds)
        }
    }

    override func tearDown() {
        window.endEditing(true)
        window.isHidden = true
        window = nil
        super.tearDown()
    }

    private func spin(_ seconds: TimeInterval = 0.6) {
        RunLoop.current.run(until: Date().addingTimeInterval(seconds))
    }

    private func show(_ page: UIViewController) -> UITabBarController {
        let tabs = UITabBarController()
        tabs.viewControllers = [UINavigationController(rootViewController: page)]
        window.rootViewController = tabs
        window.makeKeyAndVisible()
        spin()
        return tabs
    }

    // The keyboard's frame as UIKit would report it, so the test does not depend on the simulator showing one.
    private func postKeyboard(height: CGFloat) {
        let screen = window.screen.bounds
        let frame = CGRect(x: 0, y: screen.maxY - height, width: screen.width, height: height)
        NotificationCenter.default.post(name: UIResponder.keyboardWillChangeFrameNotification, object: nil,
                                        userInfo: [UIResponder.keyboardFrameEndUserInfoKey: frame])
    }

    private func gapAboveSafeArea(_ bar: UIView, in view: UIView) -> CGFloat {
        view.bounds.maxY - view.safeAreaInsets.bottom - bar.frame.maxY
    }

    func testBarSitsAboveTheTabBarWithAFixedGapAndInsetsTheList() {
        let page = CYLSearchBottomBarDemoViewController()
        let tabs = show(page)
        let bar = page.searchBar
        XCTAssertTrue(bar.superview === page.view)
        XCTAssertNil(page.navigationItem.titleView, "the bar stays at the bottom")
        XCTAssertEqual(bar.frame.height, 44, accuracy: 0.5)
        XCTAssertEqual(gapAboveSafeArea(bar, in: page.view), 16, accuracy: 0.5)
        let barTop = bar.convert(bar.bounds, to: window).minY
        // iPadOS shows the tabs at the top: there is no tab bar under the page to compare with.
        if UIDevice.current.userInterfaceIdiom == .phone {
            XCTAssertLessThan(bar.convert(bar.bounds, to: window).maxY, tabs.tabBar.convert(tabs.tabBar.bounds, to: window).minY)
        }

        // The last row scrolls clear of the bar.
        let table = page.tableView
        table.scrollToRow(at: IndexPath(row: 29, section: 0), at: .bottom, animated: false)
        table.layoutIfNeeded()
        let lastRow = table.convert(table.rectForRow(at: IndexPath(row: 29, section: 0)), to: window)
        XCTAssertLessThanOrEqual(lastRow.maxY, barTop + 0.5)
    }

    func testHiddenTabBarKeepsTheGapAboveTheHomeIndicator() {
        let page = CYLSearchBottomBarDemoViewController()
        let tabs = show(page)
        let before = page.searchBar.frame.maxY
        tabs.tabBar.isHidden = true
        tabs.view.setNeedsLayout()
        spin()
        XCTAssertGreaterThanOrEqual(page.searchBar.frame.maxY, before)
        XCTAssertEqual(gapAboveSafeArea(page.searchBar, in: page.view), 16, accuracy: 0.5)
    }

    func testSwitchingTabsKeepsTheBarAndTheInset() {
        let page = CYLSearchBottomBarDemoViewController()
        let tabs = show(page)
        tabs.viewControllers = (tabs.viewControllers ?? []) + [UIViewController()]
        let frame = page.searchBar.frame
        let inset = page.tableView.contentInset.bottom
        tabs.selectedIndex = 1
        spin()
        XCTAssertTrue(tabs.selectedViewController !== page.navigationController)
        tabs.selectedIndex = 0
        spin()
        XCTAssertNotNil(page.searchBar.window)
        XCTAssertEqual(page.searchBar.frame, frame)
        XCTAssertEqual(page.tableView.contentInset.bottom, inset, accuracy: 0.5, "the inset is added once")
        XCTAssertEqual(page.view.subviews.filter { $0 is CYLSearchBarView }.count, 1)
    }

    func testBarFollowsTheWindowSizeAsOnRotation() {
        let page = CYLSearchBottomBarDemoViewController()
        _ = show(page)
        window.frame = CGRect(x: 0, y: 0, width: window.screen.bounds.height, height: window.screen.bounds.width)
        spin()
        let guide = page.view.safeAreaLayoutGuide.layoutFrame
        XCTAssertEqual(page.searchBar.frame.width, guide.width, accuracy: 0.5)
        XCTAssertEqual(gapAboveSafeArea(page.searchBar, in: page.view), 16, accuracy: 0.5)
    }

    func testKeyboardGapAndButtonsWhileSearching() {
        let page = CYLSearchBottomBarDemoViewController()
        _ = show(page)
        let bar = page.searchBar
        XCTAssertEqual(bar.navigationButton.alpha, 1)
        XCTAssertTrue(bar.cancelButton.isHidden)
        XCTAssertEqual(bar.navigationButton.frame.minX, 12, accuracy: 0.5)
        XCTAssertEqual(bar.navigationButton.frame.width, 44, accuracy: 0.5)
        XCTAssertEqual(bar.fieldView.frame.minX - bar.navigationButton.frame.maxX, 8, accuracy: 0.5)
        XCTAssertEqual(bar.bounds.width - bar.fieldView.frame.maxX, 12, accuracy: 0.5)

        bar.text = "1"
        spin()
        XCTAssertEqual(bar.navigationButton.alpha, 0, "a query counts as searching")
        XCTAssertFalse(bar.cancelButton.isHidden)
        XCTAssertEqual(bar.textField.clearButtonMode, .never, "Close is the one way out")
        XCTAssertEqual(bar.fieldView.frame.minX, 12, accuracy: 0.5)
        XCTAssertEqual(bar.cancelButton.frame.minX - bar.fieldView.frame.maxX, 8, accuracy: 0.5)

        bar.cancelButton.sendActions(for: .touchUpInside)
        spin()
        XCTAssertEqual(bar.text ?? "", "")
        XCTAssertEqual(bar.navigationButton.alpha, 1)
        XCTAssertEqual(bar.navigationButton.frame.minX, 12, accuracy: 0.5)
        XCTAssertTrue(bar.cancelButton.isHidden)

        let restingInset = page.tableView.contentInset.bottom
        postKeyboard(height: 336)
        spin()
        // The bar moved without a layout pass of its own: the list's inset follows it.
        XCTAssertEqual(page.tableView.contentInset.bottom, restingInset - 8, accuracy: 0.5)
        // The notification decides the gap; the guide itself follows the real keyboard only.
        let constraint = page.view.constraints.first { $0.firstItem === bar && $0.firstAttribute == .bottom }
        XCTAssertEqual(constraint?.constant, -8)
        postKeyboard(height: 0)
        spin()
        XCTAssertEqual(constraint?.constant, -16)
        XCTAssertEqual(page.tableView.contentInset.bottom, restingInset, accuracy: 0.5)
    }

    func testNoLeadingButtonUnlessTheHostSetsOne() {
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: "Search")
        let page = UIViewController()
        _ = show(page)
        bar.installAtBottom(of: page, scrollView: nil)
        spin()
        XCTAssertTrue(bar.navigationButton.isHidden)
        XCTAssertEqual(bar.fieldView.frame.minX, 12, accuracy: 0.5)
    }

    func testTableViewControllerKeepsTheBarInPlaceWhileScrolling() {
        let page = UITableViewController(style: .plain)
        let source = CYLSearchBottomBarRows()
        page.tableView.dataSource = source
        _ = show(page)
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: "Search")
        bar.installAtBottom(of: page, scrollView: page.tableView)
        spin()
        let before = bar.convert(bar.bounds, to: window)
        page.tableView.scrollToRow(at: IndexPath(row: 29, section: 0), at: .bottom, animated: false)
        page.tableView.layoutIfNeeded()
        spin()
        let after = bar.convert(bar.bounds, to: window)
        XCTAssertEqual(before.minY, after.minY, accuracy: 0.5)
        let lastRow = page.tableView.convert(page.tableView.rectForRow(at: IndexPath(row: 29, section: 0)), to: window)
        XCTAssertLessThanOrEqual(lastRow.maxY, after.minY + 0.5)
    }

    func testRemovingTheBarGivesTheInsetBack() {
        let page = CYLSearchBottomBarDemoViewController()
        _ = show(page)
        XCTAssertGreaterThan(page.tableView.contentInset.bottom, 0)
        page.searchBar.removeFromSuperview()
        XCTAssertEqual(page.tableView.contentInset.bottom, 0, accuracy: 0.5)
    }

    func testDefaultBarIsUnchanged() {
        let bar = CYLSearchBarView()
        XCTAssertNil(bar.bottomFadeColor)
        XCTAssertTrue(bar.showsSearchButton)
        XCTAssertFalse(bar.showsCancelButton)
        XCTAssertEqual(bar.fieldHeight, 36)
        bar.text = "a"
        XCTAssertFalse(bar.showsCancelButton)
    }
}

private final class CYLSearchBottomBarRows: NSObject, UITableViewDataSource {
    func tableView(_: UITableView, numberOfRowsInSection _: Int) -> Int { 30 }
    func tableView(_: UITableView, cellForRowAt _: IndexPath) -> UITableViewCell {
        UITableViewCell(style: .default, reuseIdentifier: nil)
    }
}
