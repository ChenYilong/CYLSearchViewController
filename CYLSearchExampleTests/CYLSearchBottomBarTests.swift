import XCTest
import UIKit
import CYLBottomSearchBar
@testable import CYLSearchViewController
import CYLTabBarController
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

    // The Flutter and React Native iOS bridges find the factory at run time when the component is a CocoaPods subspec.
    func testFactoryIsFoundAtRunTime() {
        XCTAssertTrue((CYLSearchBarView.self as AnyObject).responds(to: NSSelectorFromString("bottomSearchBarWithPlaceholder:")))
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
        XCTAssertLessThanOrEqual(lastRow.maxY, barTop - 36 + 0.5)
    }

    func testHiddenTabBarKeepsTheGapAboveTheHomeIndicator() {
        let page = CYLSearchBottomBarDemoViewController()
        let tabs = show(page)
        let before = page.searchBar.frame.maxY
        // `tabBar.isHidden` alone leaves the safe area as it was (seen on iOS 26.5).
        if #available(iOS 18.0, *) {
            tabs.setTabBarHidden(true, animated: false)
        } else {
            tabs.tabBar.isHidden = true
        }
        tabs.view.setNeedsLayout()
        spin()
        if #available(iOS 18.0, *), UIDevice.current.userInterfaceIdiom == .phone {
            XCTAssertGreaterThan(page.searchBar.frame.maxY, before, "the bar went down")
        } else {
            XCTAssertGreaterThanOrEqual(page.searchBar.frame.maxY, before)
        }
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
        let width = page.view.bounds.width
        window.frame = CGRect(x: 0, y: 0, width: window.screen.bounds.height, height: window.screen.bounds.width)
        spin()
        XCTAssertNotEqual(page.view.bounds.width, width, "the page changed size")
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
        XCTAssertLessThanOrEqual(lastRow.maxY, after.minY - 36 + 0.5)

        // The bar is a subview of the table: it still takes its own taps after the rows are made again.
        page.tableView.reloadData()
        spin()
        let field = bar.fieldView.convert(bar.fieldView.bounds, to: window)
        let hit = window.hitTest(CGPoint(x: field.midX, y: field.midY), with: nil)
        XCTAssertTrue(hit?.isDescendant(of: bar) == true, "\(String(describing: hit))")
        // The strip under the field is the bar's, not a row's. A unit test cannot tap: that no row is selected was
        // checked with a real tap (`axe tap`, iPhone 17, iOS 27.2).
        let under = bar.convert(CGPoint(x: bar.bounds.midX, y: bar.bounds.maxY + 8), to: window)
        XCTAssertTrue(window.hitTest(under, with: nil) === bar)
    }

    func testRemovingTheBarGivesTheInsetBack() {
        let page = CYLSearchBottomBarDemoViewController()
        _ = show(page)
        XCTAssertGreaterThan(page.tableView.contentInset.bottom, 0)
        page.searchBar.removeFromSuperview()
        XCTAssertEqual(page.tableView.contentInset.bottom, 0, accuracy: 0.5)
    }

    func testAHostGeometryDecidesTheRoomWhileContentPassesUnder() {
        let page = CYLSearchGeometryPage()
        _ = show(page)
        let table = UITableView(frame: page.view.bounds)
        let source = CYLSearchBottomBarRows()
        table.dataSource = source
        // A host that ignores the safe area for its content: the whole inset is the bar's.
        table.contentInsetAdjustmentBehavior = .never
        page.view.addSubview(table)
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: "Search")
        bar.navigationImage = UIImage(systemName: "slider.horizontal.3")
        bar.installAtBottom(of: page, scrollView: table)
        spin()
        XCTAssertEqual(page.view.bounds.maxY - bar.frame.maxY, 200 + 24, accuracy: 0.5)
        XCTAssertEqual(bar.navigationButton.frame.minX, 30, accuracy: 0.5)
        XCTAssertEqual(bar.bounds.width - bar.fieldView.frame.maxX, 30, accuracy: 0.5)
        XCTAssertEqual(table.frame.maxY, page.view.bounds.maxY, "content still reaches the bottom edge")
        XCTAssertEqual(table.contentInset.bottom, page.view.bounds.maxY - bar.frame.minY + 36, accuracy: 0.5)
        XCTAssertEqual(fadeBottom(of: bar, in: page.view), page.view.bounds.maxY - 200, accuracy: 0.5)
        let cover = UIView(frame: CGRect(x: 0, y: page.view.bounds.maxY - 200, width: page.view.bounds.width, height: 200))
        page.view.insertSubview(cover, belowSubview: bar)
        let inCover = page.view.convert(CGPoint(x: page.view.bounds.midX, y: cover.frame.minY + 4), to: window)
        XCTAssertTrue(window.hitTest(inCover, with: nil) === cover)
        cover.removeFromSuperview()

        // Over the keyboard the covered height no longer counts.
        postKeyboard(height: 336)
        spin()
        XCTAssertEqual(page.view.constraints.first { $0.firstItem === bar && $0.firstAttribute == .bottom }?.constant, -8)
    }

    // The example's real CYLTabBarController: the bar sits 21 pt above the tab bar and takes its taps, except under the raised
    // plus button, which may overlap it and handles its own.
    func testBarIsTappableAboveTheGlassTabBar() throws {
        var glass = false
        if #available(iOS 26.0, *) { glass = CYLDemoAppearance.usesLiquidGlass }
        let appWindow = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows).first { $0.rootViewController is UITabBarController })
        let tabs = try XCTUnwrap(appWindow.rootViewController as? UITabBarController)
        let selected = tabs.selectedIndex
        appWindow.makeKeyAndVisible()
        tabs.selectedIndex = 1
        let navigation = try XCTUnwrap(tabs.selectedViewController as? UINavigationController)
        let page = CYLSearchBottomBarDemoViewController()
        navigation.pushViewController(page, animated: false)
        defer {
            navigation.popViewController(animated: false)
            tabs.selectedIndex = selected
        }
        spin(1.5)
        let bar = page.searchBar
        let frame = bar.convert(bar.bounds, to: appWindow)
        guard glass else {
            // The flat design and systems without liquid glass: the flat tab bar is in the safe area.
            XCTAssertEqual(gapAboveSafeArea(bar, in: page.view), 16, accuracy: 0.5)
            XCTAssertEqual(bar.fieldView.convert(bar.fieldView.bounds, to: appWindow).maxX, appWindow.bounds.maxX - 12, accuracy: 0.5)
            // The flat tab bar covers the bottom: the fade ends where it begins.
            XCTAssertEqual(fadeBottom(of: bar, in: appWindow), appWindow.bounds.maxY - page.view.safeAreaInsets.bottom,
                           accuracy: 0.5)
            // The tab bar still takes its taps.
            let tab = CGPoint(x: appWindow.bounds.width / 8, y: appWindow.bounds.maxY - appWindow.safeAreaInsets.bottom - 20)
            let tabHit = appWindow.hitTest(tab, with: nil)
            XCTAssertNotNil(tabHit)
            XCTAssertFalse(tabHit?.isDescendant(of: page.view) == true)
            // The bar and the raised plus button take theirs.
            let centre = appWindow.hitTest(CGPoint(x: frame.midX, y: frame.midY), with: nil)
            XCTAssertTrue(centre?.isDescendant(of: bar) == true, "\(String(describing: centre))")
            let plus = try XCTUnwrap(plusButton(in: appWindow))
            let raised = plus.convert(plus.bounds, to: appWindow)
            let plusHit = appWindow.hitTest(CGPoint(x: raised.midX, y: raised.midY), with: nil)
            XCTAssertTrue(plusHit?.isDescendant(of: plus) == true, "\(String(describing: plusHit))")
            return
        }
        XCTAssertLessThanOrEqual(frame.maxY, tabs.tabBar.convert(tabs.tabBar.bounds, to: appWindow).minY - 21 + 0.5)
        XCTAssertEqual(bar.fieldView.convert(bar.fieldView.bounds, to: appWindow).maxX, appWindow.bounds.maxX - 21, accuracy: 0.5)
        let plus = try XCTUnwrap(tabs.tabBar.subviews.first { $0 is CYLPlusButton })
        let raised = plus.convert(plus.bounds, to: appWindow)
        for x in stride(from: frame.minX + 22, through: frame.maxX - 22, by: 8) {
            for y in [frame.minY + 1, frame.midY, frame.maxY - 1] {
                let point = CGPoint(x: x, y: y)
                let hit = appWindow.hitTest(point, with: nil)
                XCTAssertTrue(hit?.isDescendant(of: bar) == true || (raised.contains(point) && hit?.isDescendant(of: plus) == true),
                              "\(x), \(y) hits \(String(describing: hit))")
            }
        }
        // The last row still scrolls clear of the bar.
        let last = IndexPath(row: 29, section: 0)
        page.tableView.scrollToRow(at: last, at: .bottom, animated: false)
        page.tableView.layoutIfNeeded()
        XCTAssertLessThanOrEqual(page.tableView.convert(page.tableView.rectForRow(at: last), to: appWindow).maxY, frame.minY - 36 + 0.5)
        // The list still runs under the glass.
        XCTAssertEqual(page.tableView.convert(page.tableView.bounds, to: appWindow).maxY, appWindow.bounds.maxY, accuracy: 0.5)
        // The fade stops above the glass, so the rows show in it.
        let glassTop = tabs.tabBar.convert(tabs.tabBar.bounds, to: appWindow).minY
        XCTAssertLessThanOrEqual(fadeBottom(of: bar, in: appWindow), glassTop + 0.5)

        // `isHidden` alone leaves the safe area as it was: nothing covers the bottom, so the fade reaches it.
        tabs.tabBar.isHidden = true
        defer { tabs.tabBar.isHidden = false }
        spin()
        XCTAssertEqual(fadeBottom(of: bar, in: appWindow), appWindow.bounds.maxY, accuracy: 0.5)
        // And the bar takes the flat room: 16 pt above the unchanged safe area, 12 pt sides.
        XCTAssertEqual(gapAboveSafeArea(bar, in: page.view), 16, accuracy: 0.5)
        XCTAssertEqual(bar.fieldView.convert(bar.fieldView.bounds, to: appWindow).maxX, appWindow.bounds.maxX - 12,
                       accuracy: 0.5)
        tabs.tabBar.isHidden = false
        spin()

        // A page that hides the tab bar: the bar goes down to the flat room, above the home indicator.
        let full = CYLSearchBottomBarDemoViewController()
        full.hidesBottomBarWhenPushed = true
        navigation.pushViewController(full, animated: true)
        defer { navigation.popViewController(animated: false) }
        spin(1.5)
        XCTAssertEqual(gapAboveSafeArea(full.searchBar, in: full.view), 16, accuracy: 0.5)
        XCTAssertEqual(full.searchBar.fieldView.convert(full.searchBar.fieldView.bounds, to: appWindow).maxX,
                       appWindow.bounds.maxX - 12, accuracy: 0.5)
    }

    // `tabBar.isHidden` keeps the safe area. The fade takes that room, unless something else still holds it.
    func testAHiddenTabBarLeavesTheRoomToTheFadeUnlessSomethingElseHoldsIt() {
        let page = UIViewController()
        let tabs = show(page)
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: nil)
        bar.installAtBottom(of: page, scrollView: nil)
        spin()
        let pageBottom = { self.window.bounds.maxY }
        let safeLine = { self.window.bounds.maxY - page.view.safeAreaInsets.bottom }
        tabs.tabBar.isHidden = true
        spin()
        XCTAssertEqual(fadeBottom(of: bar, in: window), pageBottom(), accuracy: 0.5)
        // Before the toolbar below: after showing and hiding it, iOS 17.5 no longer keeps the tab bar's room in the
        // safe area.
        tabs.tabBar.isHidden = false
        spin()
        // iPadOS shows the tabs at the top: nothing comes back to cover the bottom.
        if UIDevice.current.userInterfaceIdiom == .phone {
            XCTAssertEqual(fadeBottom(of: bar, in: window), safeLine(), accuracy: 0.5, "the tab bar is back")
        }
        tabs.tabBar.isHidden = true
        spin()

        page.additionalSafeAreaInsets.bottom = 40
        spin()
        XCTAssertEqual(fadeBottom(of: bar, in: window), safeLine(), accuracy: 0.5, "additional insets hold the room")
        page.additionalSafeAreaInsets.bottom = 0
        spin()
        XCTAssertEqual(fadeBottom(of: bar, in: window), pageBottom(), accuracy: 0.5)

        page.navigationController?.setToolbarHidden(false, animated: false)
        // Over the room the hidden tab bar leaves, a toolbar moves no safe area: nothing lays the bar out by itself.
        bar.setNeedsLayout()
        spin()
        // iPadOS 26.5 never puts this empty toolbar in the window: nothing covers the bottom there.
        if UIDevice.current.userInterfaceIdiom == .phone {
            XCTAssertEqual(fadeBottom(of: bar, in: window), safeLine(), accuracy: 0.5, "a toolbar holds the room")
        } else {
            XCTAssertEqual(fadeBottom(of: bar, in: window), pageBottom(), accuracy: 0.5)
        }
        page.navigationController?.setToolbarHidden(true, animated: false)
        spin()
    }

    // An inner tab bar hidden inside an outer visible one: the outer one still covers the bottom.
    func testAVisibleOuterTabBarStillCoversTheBottom() throws {
        try XCTSkipIf(UIDevice.current.userInterfaceIdiom != .phone, "iPadOS shows the tabs at the top")
        let page = UIViewController()
        let inner = UITabBarController()
        inner.viewControllers = [page]
        let outer = UITabBarController()
        outer.viewControllers = [inner]
        window.rootViewController = outer
        window.makeKeyAndVisible()
        spin()
        inner.tabBar.isHidden = true
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: nil)
        bar.installAtBottom(of: page, scrollView: nil)
        spin()
        // Not the safe area line: on iOS 17.5 that still holds the hidden inner bar's room, a strip above the outer
        // bar.
        let outerTop = outer.tabBar.convert(outer.tabBar.bounds, to: window).minY
        XCTAssertEqual(fadeBottom(of: bar, in: window), outerTop, accuracy: 0.5,
                       "no strip between the fade and the outer tab bar")
    }

    // A cover the host names stays the host's: the fade ends at its top and its taps go to it.
    func testACoverTheHostNamesEndsTheFadeUnderAHiddenInnerTabBar() {
        let page = CYLSearchGeometryPage()
        let bar = nestedBar(on: page)
        let coverTop = window.bounds.maxY - 200
        XCTAssertEqual(fadeBottom(of: bar, in: window), coverTop, accuracy: 0.5)
        let inCover = CGPoint(x: window.bounds.midX, y: coverTop + 20)
        XCTAssertFalse(window.hitTest(inCover, with: nil)?.isDescendant(of: bar) == true)
    }

    // With the tabs at the top (iPadOS) the outer tab bar is above the search bar: it bounds nothing.
    func testAnOuterTabBarNeverShrinksTheFadeAboveTheBar() throws {
        let page = UIViewController()
        let bar = nestedBar(on: page)
        let outer = try XCTUnwrap(window.rootViewController as? UITabBarController)
        func assertTheFadeHoldsTheBar(_ message: String) {
            bar.setNeedsLayout()
            bar.layoutIfNeeded()
            let maxY = bar.convert(bar.bounds, to: window).maxY
            XCTAssertGreaterThanOrEqual(fadeBottom(of: bar, in: window), maxY - 0.5, message)
        }
        assertTheFadeHoldsTheBar("as laid out")
        // As iPadOS may put the tabs at the top, and as a tab bar taken out of the window.
        let frame = outer.tabBar.frame
        outer.tabBar.frame.origin.y = 0
        assertTheFadeHoldsTheBar("tab bar above")
        // Back where it was, so that only the window guard can reject it.
        outer.tabBar.frame = frame
        outer.tabBar.removeFromSuperview()
        assertTheFadeHoldsTheBar("tab bar gone")
        // An iPad's tabs are at the top: the bar's own room is all there is in every step.
        if UIDevice.current.userInterfaceIdiom == .phone {
            let bottom = CGPoint(x: 0, y: page.view.bounds.maxY - page.view.safeAreaInsets.bottom)
            let line = window.convert(bottom, from: page.view).y
            XCTAssertEqual(fadeBottom(of: bar, in: window), line, accuracy: 0.5, "tab bar gone")
        }
    }

    func testAToolbarUnderAHiddenInnerTabBarEndsTheFade() {
        let page = UIViewController()
        page.toolbarItems = [UIBarButtonItem(title: "a", style: .plain, target: nil, action: nil)]
        let navigation = UINavigationController(rootViewController: page)
        let inner = UITabBarController()
        inner.viewControllers = [navigation]
        let outer = UITabBarController()
        outer.viewControllers = [inner]
        window.rootViewController = outer
        window.makeKeyAndVisible()
        spin()
        inner.tabBar.isHidden = true
        navigation.setToolbarHidden(false, animated: false)
        spin()
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: nil)
        bar.installAtBottom(of: page, scrollView: nil)
        spin()
        // iOS 27.2 never puts `navigation.toolbar` in the window: the safe area line is where the toolbar begins.
        let bottom = CGPoint(x: 0, y: page.view.bounds.maxY - page.view.safeAreaInsets.bottom)
        let line = window.convert(bottom, from: page.view).y
        XCTAssertFalse(navigation.isToolbarHidden)
        XCTAssertLessThanOrEqual(fadeBottom(of: bar, in: window), line + 0.5)
    }

    // `page` inside a tab bar controller, hidden tab bar, inside another one.
    private func nestedBar(on page: UIViewController) -> CYLSearchBarView {
        let inner = UITabBarController()
        inner.viewControllers = [page]
        let outer = UITabBarController()
        outer.viewControllers = [inner]
        window.rootViewController = outer
        window.makeKeyAndVisible()
        spin()
        inner.tabBar.isHidden = true
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: nil)
        bar.installAtBottom(of: page, scrollView: nil)
        spin()
        return bar
    }

    func testOnlyTheTurnedShapeOfTheGuideCountsAsTurned() {
        func turned(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat, host: CGFloat, window: CGFloat) -> Bool {
            CYLSearchBottomBar.isTurned(guide: CGRect(x: x, y: y, width: width, height: height), hostWidth: host,
                                        windowWidth: window)
        }
        XCTAssertFalse(turned(0, 539, 402, 335, host: 402, window: 402))
        // Lower than the keyboard, as during an interactive drag.
        XCTAssertFalse(turned(0, 700, 402, 174, host: 402, window: 402))
        // Narrower than its host with a keyboard's height, as a split view or a sheet might report it.
        XCTAssertFalse(turned(0, 700, 200, 335, host: 320, window: 1210))
        // Printed by the iPad run.
        XCTAssertTrue(turned(0, -376, 428, 1210, host: 1210, window: 1210))
        XCTAssertTrue(turned(870, 376, 340, 834, host: 834, window: 834))
        // Printed by the iPhone 17 run on iOS 26.5.
        XCTAssertTrue(turned(0, -472, 204, 874, host: 874, window: 874))
        XCTAssertTrue(turned(539, 472, 335, 402, host: 402, window: 402))
        XCTAssertFalse(CYLSearchBottomBar.isTurned(guide: CGRect(x: 0, y: -376, width: 428, height: 1210),
                                                   hostWidth: 1210, windowWidth: nil))
    }

    // The keyboard's notifications during a rotation can come before the screen's bounds change.
    func testRotatingWithTheKeyboardUpKeepsTheBarOverIt() throws {
        Self.orientations = .allButUpsideDown
        // Here, not in the defer below: a skip while the keyboard is raised leaves before that one is registered.
        defer { Self.orientations = .portrait }
        allowLandscape()
        let page = UIViewController()
        _ = show(page)
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: nil)
        bar.installAtBottom(of: page, scrollView: nil)
        // A view with no code of the library on the same guide: its printed frame tells UIKit's behaviour from ours.
        let plain = UIView()
        plain.translatesAutoresizingMaskIntoConstraints = false
        page.view.addSubview(plain)
        NSLayoutConstraint.activate([
            plain.leadingAnchor.constraint(equalTo: page.view.leadingAnchor),
            plain.widthAnchor.constraint(equalToConstant: 60),
            plain.heightAnchor.constraint(equalToConstant: 4),
            plain.bottomAnchor.constraint(equalTo: page.view.keyboardLayoutGuide.topAnchor),
        ])
        spin()
        var shown = try raiseKeyboard(for: bar.textField)
        let name = UIResponder.keyboardDidShowNotification
        // The last keyboard event: after a hide, `shown` is only where the keyboard was.
        var hidden = false
        let observer = NotificationCenter.default.addObserver(forName: name, object: nil, queue: nil) { note in
            shown = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect ?? shown
            hidden = false
        }
        let hideObserver = NotificationCenter.default.addObserver(forName: UIResponder.keyboardDidHideNotification,
                                                                  object: nil, queue: nil) { _ in hidden = true }
        defer {
            NotificationCenter.default.removeObserver(observer)
            NotificationCenter.default.removeObserver(hideObserver)
            Self.orientations = .portrait
            rotate(to: .portrait)
            XCTAssertGreaterThan(window.bounds.height, window.bounds.width, "turned back")
        }
        // Waits for the place itself (a busy machine shows the keyboard late), then prints what it saw, pass or fail.
        func waitForTheBar(at expected: () -> CGFloat) -> CGFloat {
            let start = Date()
            var maxY: CGFloat = 0
            repeat {
                maxY = bar.convert(bar.bounds, to: window).maxY
                if abs(maxY - expected()) <= 0.5 { break }
                spin(0.5)
            } while Date().timeIntervalSince(start) < 10
            print("CYLRotation landscape=\(window.bounds.width > window.bounds.height) window=\(window.bounds.size) "
                + "guide=\(page.view.keyboardLayoutGuide.layoutFrame) "
                + "keyboard=\(window.convert(shown, from: window.screen.coordinateSpace)) barMaxY=\(maxY) "
                + "expected=\(expected()) plain=\(plain.frame) turned=\(isTurned(page.view)) "
                + "hidden=\(hidden) first=\(bar.textField.isFirstResponder) "
                + "waited=\(String(format: "%.1f", Date().timeIntervalSince(start)))")
            return maxY
        }
        func overTheKeyboard() -> CGFloat { window.convert(shown, from: window.screen.coordinateSpace).minY - 8 }
        func atRest() -> CGFloat {
            let line = CGPoint(x: 0, y: page.view.bounds.maxY - page.view.safeAreaInsets.bottom)
            return window.convert(line, from: page.view).y - 16
        }
        for orientation in [UIInterfaceOrientationMask.landscapeRight, .portrait] {
            rotate(to: orientation)
            let landscape = window.bounds.width > window.bounds.height
            if orientation == .landscapeRight {
                try XCTSkipUnless(landscape, "this simulator does not rotate the app")
            } else {
                XCTAssertFalse(landscape, "turned back")
            }
            var maxY = waitForTheBar(at: overTheKeyboard)
            // The simulator can drop the keyboard in a rotation while the field keeps the focus: ask for it again.
            if hidden, bar.textField.isFirstResponder {
                bar.textField.resignFirstResponder()
                spin()
                shown = try raiseKeyboard(for: bar.textField)
                hidden = false
                maxY = waitForTheBar(at: overTheKeyboard)
            }
            XCTAssertFalse(hidden, "the keyboard left in the rotation")
            // On a loaded CI runner (run 51659466724) the keyboard was reported at 194 to 402 and UIKit's guide stood at
            // rest (338) for 10 s. Whether the keyboard was still on screen is not known: the test did not record a hide
            // then. If it was, the bar stood behind it, so this is a failure with its state, not a skip.
            let guideTop = window.convert(plain.frame, from: page.view).maxY
            if !isTurned(page.view), abs(guideTop - (overTheKeyboard() + 8)) > 0.5 {
                XCTFail("UIKit's guide did not follow: guide=\(page.view.keyboardLayoutGuide.layoutFrame) "
                    + "keyboard=\(window.convert(shown, from: window.screen.coordinateSpace)) plain=\(plain.frame) "
                    + "bar=\(bar.convert(bar.bounds, to: window)) hidden=\(hidden) first=\(bar.textField.isFirstResponder)")
            }
            XCTAssertEqual(maxY, overTheKeyboard(), accuracy: 0.5, "landscape \(landscape)")
            guard landscape else { continue }
            // The way back while turned: the keyboard goes, the bar rests on the guide again.
            bar.textField.resignFirstResponder()
            let resting = waitForTheBar(at: atRest)
            XCTAssertEqual(resting, atRest(), accuracy: 0.5, "at rest in landscape")
            let constraint = page.view.constraints.first { $0.firstItem === bar && $0.firstAttribute == .bottom }
            XCTAssertTrue(constraint?.secondItem === page.view.keyboardLayoutGuide, "on the guide again")
            XCTAssertEqual(constraint?.constant, -16)
            // The simulator showed a keyboard a moment ago: none now is a failure, not a skip.
            do {
                shown = try raiseKeyboard(for: bar.textField)
            } catch {
                XCTFail("no keyboard the second time: \(error)")
                return
            }
        }
    }

    // Another field holds the keyboard through the rotation, so the guide is still turned when the bar is installed: nothing
    // was reported to its new listener.
    func testInstallingOnATurnedGuideRestsOverTheKeyboard() throws {
        Self.orientations = .allButUpsideDown
        defer {
            Self.orientations = .portrait
            rotate(to: .portrait)
        }
        allowLandscape()
        let page = UIViewController()
        _ = show(page)
        let plain = UIView()
        plain.translatesAutoresizingMaskIntoConstraints = false
        page.view.addSubview(plain)
        NSLayoutConstraint.activate([
            plain.leadingAnchor.constraint(equalTo: page.view.leadingAnchor),
            plain.widthAnchor.constraint(equalToConstant: 60),
            plain.heightAnchor.constraint(equalToConstant: 4),
            plain.bottomAnchor.constraint(equalTo: page.view.keyboardLayoutGuide.topAnchor),
        ])
        var shown = try showKeyboard(on: page.view)
        let observer = NotificationCenter.default.addObserver(forName: UIResponder.keyboardDidChangeFrameNotification,
                                                              object: nil, queue: nil) { note in
            shown = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect ?? shown
        }
        defer { NotificationCenter.default.removeObserver(observer) }
        rotate(to: .landscapeRight)
        try XCTSkipUnless(window.bounds.width > window.bounds.height, "this simulator does not rotate the app")
        print("CYLRotation install turned=\(isTurned(page.view)) guide=\(page.view.keyboardLayoutGuide.layoutFrame)")
        try XCTSkipUnless(isTurned(page.view), "the guide is not turned here: nothing to prove")
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: nil)
        bar.installAtBottom(of: page, scrollView: nil)
        func expected() -> CGFloat { window.convert(shown, from: window.screen.coordinateSpace).minY - 8 }
        let deadline = Date(timeIntervalSinceNow: 10)
        repeat { spin(0.5) } while abs(bar.convert(bar.bounds, to: window).maxY - expected()) > 0.5 && Date() < deadline
        print("CYLRotation installed barMaxY=\(bar.convert(bar.bounds, to: window).maxY) expected=\(expected()) "
            + "guide=\(page.view.keyboardLayoutGuide.layoutFrame) turned=\(isTurned(page.view))")
        XCTAssertEqual(bar.convert(bar.bounds, to: window).maxY, expected(), accuracy: 0.5)
    }

    // Prints only: the guide of a host that ends above the window's bottom, turned or not. No rule changes before these numbers.
    func testRotationPrintsTheGuideOfAHostAboveAnOpaqueTabBar() throws {
        try XCTSkipIf(UIDevice.current.userInterfaceIdiom != .phone, "iPadOS shows the tabs at the top")
        Self.orientations = .allButUpsideDown
        defer {
            Self.orientations = .portrait
            rotate(to: .portrait)
        }
        allowLandscape()
        let page = UIViewController()
        page.edgesForExtendedLayout = []
        let tabs = show(page)
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        tabs.tabBar.standardAppearance = appearance
        tabs.tabBar.scrollEdgeAppearance = appearance
        tabs.tabBar.isTranslucent = false
        spin()
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: nil)
        bar.installAtBottom(of: page, scrollView: nil)
        spin()
        try printRotation("CYLShortHost", of: page, bar: bar)
    }

    // The editing bar of `pinToKeyboard(in:)` stays on the keyboard when the guide is turned, and back.
    func testRotatingKeepsTheBarPinnedToTheKeyboardOverIt() throws {
        Self.orientations = .allButUpsideDown
        defer {
            Self.orientations = .portrait
            rotate(to: .portrait)
        }
        allowLandscape()
        let page = UIViewController()
        _ = show(page)
        let bar = CYLSearchBarView.editingBar(placeholder: nil, actionTitle: "Add")
        bar.pinToKeyboard(in: page.view)
        spin()
        var shown = try raiseKeyboard(for: bar.textField)
        let observer = NotificationCenter.default.addObserver(forName: UIResponder.keyboardDidShowNotification,
                                                              object: nil, queue: nil) { note in
            shown = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect ?? shown
        }
        defer { NotificationCenter.default.removeObserver(observer) }
        func keyboardTop() -> CGFloat { window.convert(shown, from: window.screen.coordinateSpace).minY }
        func assertOnTheKeyboard() {
            let deadline = Date(timeIntervalSinceNow: 10)
            while abs(bar.convert(bar.bounds, to: window).maxY - keyboardTop()) > 0.5 && Date() < deadline { spin(0.5) }
            let maxY = bar.convert(bar.bounds, to: window).maxY
            print("CYLPinned window=\(window.bounds.size) turned=\(isTurned(page.view)) "
                + "guide=\(page.view.keyboardLayoutGuide.layoutFrame) barMaxY=\(maxY) keyboardTop=\(keyboardTop())")
            XCTAssertEqual(maxY, keyboardTop(), accuracy: 0.5)
        }
        // Down, the bar stands at the bottom of the safe area, whatever the guide says.
        func lowerAndAssertAtTheBottom() {
            bar.textField.resignFirstResponder()
            func bottom() -> CGFloat {
                let line = CGPoint(x: 0, y: page.view.bounds.maxY - page.view.safeAreaInsets.bottom)
                return window.convert(line, from: page.view).y
            }
            let deadline = Date(timeIntervalSinceNow: 10)
            repeat { spin(0.5) } while abs(bar.convert(bar.bounds, to: window).maxY - bottom()) > 0.5 && Date() < deadline
            let maxY = bar.convert(bar.bounds, to: window).maxY
            print("CYLPinned down window=\(window.bounds.size) turned=\(isTurned(page.view)) "
                + "guide=\(page.view.keyboardLayoutGuide.layoutFrame) barMaxY=\(maxY) safeBottom=\(bottom())")
            XCTAssertEqual(maxY, bottom(), accuracy: 0.5)
        }
        assertOnTheKeyboard()
        rotate(to: .landscapeRight)
        try XCTSkipUnless(window.bounds.width > window.bounds.height, "this simulator does not rotate the app")
        assertOnTheKeyboard()
        lowerAndAssertAtTheBottom()
        shown = try raiseKeyboard(for: bar.textField)
        assertOnTheKeyboard()
        rotate(to: .portrait)
        assertOnTheKeyboard()
        lowerAndAssertAtTheBottom()
    }

    // The bar's pin keeps its host weakly: a page with a pinned bar is freed.
    func testAPageWithAPinnedBarIsFreed() {
        weak var view: UIView?
        weak var bar: UIView?
        autoreleasepool {
            let page = UIViewController()
            let pinned = CYLSearchBarView.editingBar(placeholder: nil, actionTitle: "Add")
            pinned.pinToKeyboard(in: page.view)
            page.view.layoutIfNeeded()
            view = page.view
            bar = pinned
        }
        spin()
        XCTAssertNil(view, "the page's view")
        XCTAssertNil(bar, "the bar")
    }

    // A floating keyboard leaves the pinned bar on the guide.
    func testAFloatingKeyboardLeavesThePinnedBarOnTheGuide() {
        let page = UIViewController()
        _ = show(page)
        let bar = CYLSearchBarView.editingBar(placeholder: nil, actionTitle: "Add")
        bar.pinToKeyboard(in: page.view)
        let screen = window.screen.bounds
        let floating = CGRect(x: 40, y: screen.midY - 100, width: 320, height: 260)
        NotificationCenter.default.post(name: UIResponder.keyboardWillChangeFrameNotification, object: nil,
                                        userInfo: [UIResponder.keyboardFrameEndUserInfoKey: floating])
        spin()
        let bottom = page.view.constraints.filter { $0.firstItem === bar && $0.firstAttribute == .bottom }
        XCTAssertEqual(bottom.count, 1)
        XCTAssertTrue(bottom.first?.secondItem === page.view.keyboardLayoutGuide)
    }

    // A form sheet, which does not fill the window on an iPad, with the keyboard up through a rotation.
    @MainActor
    func testRotatingKeepsTheBarOfAFormSheetOverTheKeyboard() throws {
        Self.orientations = .allButUpsideDown
        defer {
            Self.orientations = .portrait
            rotate(to: .portrait)
        }
        allowLandscape()
        let under = UIViewController()
        _ = show(under)
        let page = UIViewController()
        page.view.backgroundColor = .systemBackground
        page.modalPresentationStyle = .formSheet
        under.present(page, animated: false)
        defer { under.dismiss(animated: false) }
        spin()
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: nil)
        bar.installAtBottom(of: page, scrollView: nil)
        spin()
        var shown = try raiseKeyboard(for: bar.textField)
        let observer = NotificationCenter.default.addObserver(forName: UIResponder.keyboardDidShowNotification,
                                                              object: nil, queue: nil) { note in
            shown = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect ?? shown
        }
        defer { NotificationCenter.default.removeObserver(observer) }
        // 8 pt over a keyboard that reaches into the sheet; 16 pt over the sheet's own bottom where it ends above the
        // keyboard (iPad, portrait).
        func expected() -> CGFloat {
            let line = CGPoint(x: 0, y: page.view.bounds.maxY - page.view.safeAreaInsets.bottom)
            let bottom = window.convert(line, from: page.view).y
            let top = window.convert(shown, from: window.screen.coordinateSpace).minY
            return top < bottom - 0.5 ? top - 8 : bottom - 16
        }
        func assertOverTheKeyboard() {
            let deadline = Date(timeIntervalSinceNow: 10)
            while abs(bar.convert(bar.bounds, to: window).maxY - expected()) > 0.5 && Date() < deadline { spin(0.5) }
            let maxY = bar.convert(bar.bounds, to: window).maxY
            print("CYLSheet window=\(window.bounds.size) host=\(page.view.convert(page.view.bounds, to: window)) "
                + "guide=\(page.view.keyboardLayoutGuide.layoutFrame) turned=\(isTurned(page.view)) "
                + "barMaxY=\(maxY) expected=\(expected())")
            XCTAssertEqual(maxY, expected(), accuracy: 0.5)
        }
        assertOverTheKeyboard()
        rotate(to: .landscapeRight)
        try XCTSkipUnless(window.bounds.width > window.bounds.height, "this simulator does not rotate the app")
        assertOverTheKeyboard()
        rotate(to: .portrait)
        printSheetState("turned back", page: page, bar: bar, keyboard: shown)
        spin(1)
        printSheetState("a second later", page: page, bar: bar, keyboard: shown)
        assertOverTheKeyboard()
    }

    // The same sheet with a pinned editing bar: on the keyboard, or on the sheet's safe area where it ends above it.
    @MainActor
    func testRotatingKeepsThePinnedBarOfAFormSheetOverTheKeyboard() throws {
        Self.orientations = .allButUpsideDown
        defer {
            Self.orientations = .portrait
            rotate(to: .portrait)
        }
        allowLandscape()
        let under = UIViewController()
        _ = show(under)
        let page = UIViewController()
        page.modalPresentationStyle = .formSheet
        under.present(page, animated: false)
        defer { under.dismiss(animated: false) }
        spin()
        let bar = CYLSearchBarView.editingBar(placeholder: nil, actionTitle: "Add")
        bar.pinToKeyboard(in: page.view)
        spin()
        var shown = try raiseKeyboard(for: bar.textField)
        let observer = NotificationCenter.default.addObserver(forName: UIResponder.keyboardDidShowNotification,
                                                              object: nil, queue: nil) { note in
            shown = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect ?? shown
        }
        defer { NotificationCenter.default.removeObserver(observer) }
        func expected() -> CGFloat {
            let line = CGPoint(x: 0, y: page.view.bounds.maxY - page.view.safeAreaInsets.bottom)
            return min(window.convert(shown, from: window.screen.coordinateSpace).minY, window.convert(line, from: page.view).y)
        }
        func assertInPlace() {
            let deadline = Date(timeIntervalSinceNow: 10)
            while abs(bar.convert(bar.bounds, to: window).maxY - expected()) > 0.5 && Date() < deadline { spin(0.5) }
            let maxY = bar.convert(bar.bounds, to: window).maxY
            print("CYLSheet pinned window=\(window.bounds.size) turned=\(isTurned(page.view)) barMaxY=\(maxY) expected=\(expected())")
            XCTAssertEqual(maxY, expected(), accuracy: 0.5)
        }
        assertInPlace()
        rotate(to: .landscapeRight)
        try XCTSkipUnless(window.bounds.width > window.bounds.height, "this simulator does not rotate the app")
        assertInPlace()
        rotate(to: .portrait)
        assertInPlace()
    }

    // Raises the keyboard of the bar's field, turns to landscape, and prints where the host, its guide and the bar are.
    private func printRotation(_ prefix: String, of page: UIViewController, bar: CYLSearchBarView) throws {
        var shown = try raiseKeyboard(for: bar.textField)
        let observer = NotificationCenter.default.addObserver(forName: UIResponder.keyboardDidShowNotification,
                                                              object: nil, queue: nil) { note in
            shown = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect ?? shown
        }
        defer { NotificationCenter.default.removeObserver(observer) }
        func printNow() {
            let view: UIView = page.view
            print("\(prefix) window=\(window.bounds.size) host=\(view.convert(view.bounds, to: window)) "
                + "safeArea=\(view.safeAreaInsets) windowSafeArea=\(window.safeAreaInsets) "
                + "guide=\(view.keyboardLayoutGuide.layoutFrame) turned=\(isTurned(view)) "
                + "keyboard=\(window.convert(shown, from: window.screen.coordinateSpace)) "
                + "bar=\(bar.convert(bar.bounds, to: window)) onPage=\(bar.superview === view)")
        }
        printNow()
        rotate(to: .landscapeRight)
        try XCTSkipUnless(window.bounds.width > window.bounds.height, "this simulator does not rotate the app")
        spin(3)
        printNow()
        rotate(to: .portrait)
        spin(3)
        printNow()
    }

    private func isTurned(_ view: UIView) -> Bool {
        CYLSearchBottomBar.isTurned(guide: view.keyboardLayoutGuide.layoutFrame, hostWidth: view.bounds.width,
                                    windowWidth: view.window?.bounds.width)
    }

    private func rotate(to orientations: UIInterfaceOrientationMask) {
        // Below iOS 16 nothing turns and the test skips.
        guard #available(iOS 16.0, *) else { return }
        window.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
        window.windowScene?.requestGeometryUpdate(.iOS(interfaceOrientations: orientations))
        // A busy machine turns late: wait for the window's size, then for the keyboard and the layout to follow.
        let landscape = orientations != .portrait
        let deadline = Date(timeIntervalSinceNow: 10)
        while (window.bounds.width > window.bounds.height) != landscape && Date() < deadline { spin(0.5) }
        spin(1.5)
    }

    // What the method added below answers: a method cannot be taken away again, its answer can.
    private nonisolated(unsafe) static var orientations = UIInterfaceOrientationMask.portrait

    // The example is portrait only. Its delegate's answer, added here, overrides the Info.plist for this process.
    private func allowLandscape() {
        guard let delegate = UIApplication.shared.delegate else { return }
        let selector = #selector(UIApplicationDelegate.application(_:supportedInterfaceOrientationsFor:))
        let answer: @convention(block) (AnyObject, UIApplication, UIWindow?) -> UInt = { _, _, _ in
            CYLSearchBottomBarTests.orientations.rawValue
        }
        if class_addMethod(type(of: delegate), selector, imp_implementationWithBlock(answer), "Q@:@@") {
            // UIKit reads what a delegate answers to when it is set.
            // The property does not retain, and UIKit lets go of the app's delegate when it is replaced.
            _ = Unmanaged.passRetained(delegate)
            UIApplication.shared.delegate = nil
            UIApplication.shared.delegate = delegate
        }
    }

    // Installed off screen, then the keyboard comes up, then the page arrives: the notification was heard, the guide is
    // new.
    func testArrivingAfterTheKeyboardCameUpRestsOverIt() throws {
        let page = UIViewController()
        _ = show(page)
        let child = UIViewController()
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: nil)
        bar.installAtBottom(of: child, scrollView: nil)
        let keyboard = try showKeyboard(on: page.view)
        page.addChild(child)
        child.view.frame = page.view.bounds
        page.view.addSubview(child.view)
        child.didMove(toParent: page)
        spin()
        assertBar(bar, restsOver: keyboard)
    }

    // An iPad's floating keyboard covers nothing under the bar: a frame that stops short of the screen's bottom.
    func testAFloatingKeyboardDoesNotLiftTheBar() {
        let page = UIViewController()
        _ = show(page)
        let child = UIViewController()
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: nil)
        bar.installAtBottom(of: child, scrollView: nil)
        let screen = window.screen.bounds
        let floating = CGRect(x: 40, y: screen.midY - 100, width: 320, height: 260)
        NotificationCenter.default.post(name: UIResponder.keyboardWillChangeFrameNotification, object: nil,
                                        userInfo: [UIResponder.keyboardFrameEndUserInfoKey: floating])
        page.addChild(child)
        child.view.frame = page.view.bounds
        page.view.addSubview(child.view)
        child.didMove(toParent: page)
        spin()
        XCTAssertEqual(bottomConstant(bar, in: child.view), -16)
        // And one that comes up while the bar is on screen.
        NotificationCenter.default.post(name: UIResponder.keyboardWillChangeFrameNotification, object: nil,
                                        userInfo: [UIResponder.keyboardFrameEndUserInfoKey: floating])
        spin()
        XCTAssertEqual(bottomConstant(bar, in: child.view), -16)
    }

    // Reloading the input views would break the text a field is still composing.
    func testArrivingDoesNotReloadAFieldThatIsComposing() {
        let page = UIViewController()
        _ = show(page)
        let field = CYLSearchReloadCountingField(frame: CGRect(x: 20, y: 100, width: 200, height: 40))
        field.inputView = UIView()
        page.view.addSubview(field)
        field.becomeFirstResponder()
        field.setMarkedText("zh", selectedRange: NSRange(location: 2, length: 0))
        XCTAssertNotNil(field.markedTextRange)
        let reloads = field.reloads
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: nil)
        bar.installAtBottom(of: page, scrollView: nil)
        spin()
        XCTAssertEqual(field.reloads, reloads)
    }

    // A CYLTabBarController subclass in the app changes the room; this compiles only while the methods are open.
    @MainActor
    func testASubclassOfTheTabBarControllerOverridesTheRoom() {
        let geometry: CYLSearchBottomBarGeometry = CYLSearchRoomTabs()
        XCTAssertEqual(geometry.bottomBarRestingGap(in: UIView()), 30)
    }

    func testTheFadeReachesTheBottomAndTheStripUnderTheFieldIsTheBars() {
        let page = CYLSearchBottomBarDemoViewController()
        window.rootViewController = page
        window.makeKeyAndVisible()
        spin()
        let bar = page.searchBar
        let fade = bar.layer.sublayers?.compactMap { $0 as? CAGradientLayer }.first
        XCTAssertEqual(bar.convert(fade?.frame ?? .zero, to: page.view).maxY, page.view.bounds.maxY, accuracy: 0.5,
                       "no tab bar covers the bottom")
        let under = bar.convert(CGPoint(x: bar.bounds.midX, y: bar.bounds.maxY + 8), to: window)
        XCTAssertTrue(window.hitTest(under, with: nil) === bar, "a hidden row takes no tap")
        let above = bar.convert(CGPoint(x: bar.bounds.midX, y: -10), to: window)
        XCTAssertFalse(window.hitTest(above, with: nil)?.isDescendant(of: bar) == true, "rows under the gradient stay tappable")
    }

    func testReinstallingAfterTheKeyboardClosedRestsAgain() {
        let page = CYLSearchBottomBarDemoViewController()
        _ = show(page)
        let bar = page.searchBar
        postKeyboard(height: 336)
        spin()
        bar.removeFromSuperview()
        postKeyboard(height: 0)
        bar.installAtBottom(of: page, scrollView: page.tableView)
        spin()
        XCTAssertEqual(page.view.constraints.first { $0.firstItem === bar && $0.firstAttribute == .bottom }?.constant, -16)
    }

    func testTheRoundButtonIsNeverReadAsBack() {
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: nil)
        bar.navigationImage = UIImage(systemName: "slider.horizontal.3")
        XCTAssertNotEqual(bar.navigationButton.accessibilityLabel, CYLSearchResources.localizedString(forKey: "search.back"))
        let arrow = CYLSearchBarView.bottomSearchBar(placeholder: nil)
        arrow.navigationIcon = .arrow
        XCTAssertEqual(arrow.navigationButton.accessibilityLabel, CYLSearchResources.localizedString(forKey: "search.back"))
        bar.navigationAccessibilityLabel = "Filter"
        XCTAssertEqual(bar.navigationButton.accessibilityLabel, "Filter")
    }

    // A tab bar above the middle of the page covers nothing at the bottom.
    @MainActor
    func testATabBarAtTheTopCoversNothing() {
        let tabs = CYLTabBarController()
        window.rootViewController = UIViewController()
        window.makeKeyAndVisible()
        window.addSubview(tabs.tabBar)
        tabs.tabBar.frame = CGRect(x: 0, y: 60, width: window.bounds.width, height: 50)
        XCTAssertEqual(tabs.bottomBarCoveredHeight(in: window), 0)
    }

    // The visible plus button under `view`, wherever the tab bar design keeps it.
    private func plusButton(in view: UIView) -> UIView? {
        if view.isHidden { return nil }
        if view is CYLPlusButton { return view }
        return view.subviews.lazy.compactMap { self.plusButton(in: $0) }.first
    }

    private func fadeBottom(of bar: CYLSearchBarView, in view: UIView) -> CGFloat {
        let fade = bar.layer.sublayers?.compactMap { $0 as? CAGradientLayer }.first
        return bar.convert(fade?.frame ?? .zero, to: view).maxY
    }

    // A host that leaves the cover to the safe area: the fade still ends at what grows it.
    func testTheFadeEndsAtACoverTheSafeAreaHolds() {
        let page = CYLSearchBottomBarDemoViewController()
        _ = show(page)
        page.additionalSafeAreaInsets.bottom = 40
        spin()
        let bar = page.searchBar
        XCTAssertEqual(fadeBottom(of: bar, in: page.view), page.view.bounds.maxY - page.view.safeAreaInsets.bottom, accuracy: 0.5)
    }

    func testTheFadesSidesTakeTapsAndNoFadeTakesNone() {
        let page = CYLSearchBottomBarDemoViewController()
        window.rootViewController = page
        window.makeKeyAndVisible()
        page.additionalSafeAreaInsets = UIEdgeInsets(top: 0, left: 40, bottom: 0, right: 40)
        spin()
        let bar = page.searchBar
        let beside = page.view.convert(CGPoint(x: 10, y: bar.frame.midY), to: window)
        XCTAssertTrue(window.hitTest(beside, with: nil) === bar, "a row beside the bar takes no tap")
        let inset = page.tableView.contentInset.bottom
        bar.bottomFadeColor = nil
        spin()
        XCTAssertEqual(page.tableView.contentInset.bottom, inset - 36, accuracy: 0.5)
        let under = bar.convert(CGPoint(x: bar.bounds.midX, y: bar.bounds.maxY + 8), to: window)
        XCTAssertFalse(window.hitTest(under, with: nil)?.isDescendant(of: bar) == true)
    }

    // A text field of `view` brings the keyboard up; skipped where the simulator shows none.
    private func showKeyboard(on view: UIView) throws -> CGRect {
        let other = UITextField(frame: CGRect(x: 20, y: 100, width: 200, height: 40))
        view.addSubview(other)
        return try raiseKeyboard(for: other)
    }

    // Whether there is a keyboard is read from UIKit's notification, never from the layout guide the bar itself reads.
    @discardableResult
    private func raiseKeyboard(for field: UITextField) throws -> CGRect {
        let keyboard = CYLSearchKeyboardRecorder()
        field.becomeFirstResponder()
        spin(1.5)
        // A busy machine shows it late: wait before calling it absent.
        let deadline = Date(timeIntervalSinceNow: 10)
        while keyboard.shown == nil && Date() < deadline { spin(0.5) }
        try XCTSkipUnless((keyboard.shown?.minY ?? .infinity) < window.screen.bounds.maxY - 100,
                          "no software keyboard on this simulator")
        return try XCTUnwrap(keyboard.shown)
    }

    // On screen, not only in its constraint: its own height, 8 pt above the keyboard.
    private func assertBar(_ bar: UIView, restsOver keyboard: CGRect,
                           file: StaticString = #filePath, line: UInt = #line) {
        let frame = bar.convert(bar.bounds, to: window)
        XCTAssertEqual(frame.height, 44, accuracy: 0.5, file: file, line: line)
        XCTAssertEqual(frame.maxY, keyboard.minY - 8, accuracy: 0.5, file: file, line: line)
    }

    private func bottomConstant(_ bar: UIView, in view: UIView) -> CGFloat? {
        view.constraints.first { $0.firstItem === bar && $0.firstAttribute == .bottom }?.constant
    }

    func testInstallingWhileTheKeyboardIsUpRestsOverIt() throws {
        let page = UIViewController()
        _ = show(page)
        page.view.layoutIfNeeded()
        let keyboard = try showKeyboard(on: page.view)
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: nil)
        bar.installAtBottom(of: page, scrollView: nil)
        // iOS 17.5 reports the keyboard on the next turn of the run loop, not inside the call.
        spin()
        XCTAssertEqual(bottomConstant(bar, in: page.view), -8)
        assertBar(bar, restsOver: keyboard)
    }

    // Installed in a view outside any window, as from `viewDidLoad`: the keyboard is read when the view arrives.
    func testEnteringTheWindowWhileTheKeyboardIsUpRestsOverIt() throws {
        let page = UIViewController()
        _ = show(page)
        let keyboard = try showKeyboard(on: page.view)
        let child = UIViewController()
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: nil)
        bar.installAtBottom(of: child, scrollView: nil)
        XCTAssertEqual(bottomConstant(bar, in: child.view), -16)
        page.addChild(child)
        child.view.frame = page.view.bounds
        page.view.addSubview(child.view)
        child.didMove(toParent: page)
        spin()
        XCTAssertEqual(bottomConstant(bar, in: child.view), -8)
        assertBar(bar, restsOver: keyboard)
    }

    // A pushed page's keyboard goes away with the page: the bar below rests again once the pop has ended.
    func testPoppingAPageWithTheKeyboardUpLeavesTheBarAtRest() throws {
        let page = CYLSearchBottomBarDemoViewController()
        let tabs = show(page)
        let navigation = try XCTUnwrap(tabs.viewControllers?.first as? UINavigationController)
        let pushed = UIViewController()
        navigation.pushViewController(pushed, animated: true)
        spin(1.5)
        try showKeyboard(on: pushed.view)
        navigation.popViewController(animated: true)
        spin(2)
        XCTAssertEqual(bottomConstant(page.searchBar, in: page.view), -16)
        XCTAssertEqual(gapAboveSafeArea(page.searchBar, in: page.view), 16, accuracy: 0.5)
    }

    // A host that is itself the scroll view: the bar stays where it is on screen at every offset.
    func testTheBarOfATableViewControllerStaysOnScreenWhileItScrolls() throws {
        let page = UITableViewController(style: .plain)
        let source = CYLSearchBottomBarRows()
        page.tableView.dataSource = source
        try scrollUnderTheBar(of: page, list: page.tableView)
    }

    func testTheBarOfACollectionViewControllerStaysOnScreenWhileItScrolls() throws {
        let page = UICollectionViewController(collectionViewLayout: UICollectionViewFlowLayout())
        let source = CYLSearchBottomBarCells()
        page.collectionView.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "cell")
        page.collectionView.dataSource = source
        try scrollUnderTheBar(of: page, list: page.collectionView)
    }

    // The keyboard of a text field in a row, not the bar's: the bar rides on it too.
    func testATextFieldInARowTakesTheBarOverTheKeyboard() throws {
        let page = UITableViewController(style: .plain)
        let source = CYLSearchBottomBarRows()
        page.tableView.dataSource = source
        _ = show(page)
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: nil)
        bar.installAtBottom(of: page, scrollView: page.tableView)
        spin()
        let field = UITextField(frame: CGRect(x: 100, y: 0, width: 200, height: 40))
        try XCTUnwrap(page.tableView.cellForRow(at: IndexPath(row: 1, section: 0))).contentView.addSubview(field)
        let keyboard = try raiseKeyboard(for: field)
        assertBar(bar, restsOver: keyboard)
        page.tableView.setContentOffset(CGPoint(x: 0, y: 400), animated: false)
        spin()
        assertBar(bar, restsOver: keyboard)
    }

    private func scrollUnderTheBar(of page: UIViewController, list: UIScrollView) throws {
        _ = show(page)
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: "Search")
        bar.installAtBottom(of: page, scrollView: list)
        spin()
        let rest = bar.convert(bar.bounds, to: window)
        XCTAssertEqual(rest.height, 44, accuracy: 0.5)
        let end = { list.contentSize.height + list.adjustedContentInset.bottom - list.bounds.height }
        func scroll(to y: CGFloat, animated: Bool) {
            list.setContentOffset(CGPoint(x: 0, y: y), animated: animated)
            spin()
        }
        let keyboard = try raiseKeyboard(for: bar.textField)
        for animated in [false, true] {
            for y in [300, 0, end(), 600] {
                scroll(to: y, animated: animated)
                XCTContext.runActivity(named: "keyboard up, offset \(y), animated \(animated)") { _ in
                    assertBar(bar, restsOver: keyboard)
                    let frame = bar.convert(bar.bounds, to: window)
                    XCTAssertEqual(frame.minX, window.bounds.minX, accuracy: 0.5)
                    XCTAssertEqual(frame.maxX, window.bounds.maxX, accuracy: 0.5)
                }
            }
        }
        bar.textField.resignFirstResponder()
        spin(1.5)
        for y in [0, 500, end()] {
            scroll(to: y, animated: false)
            let frame = bar.convert(bar.bounds, to: window)
            XCTAssertEqual(frame.height, 44, accuracy: 0.5, "keyboard down, offset \(y)")
            XCTAssertEqual(frame.maxY, rest.maxY, accuracy: 0.5, "keyboard down, offset \(y)")
        }
    }

    // A real keyboard over a `UITableViewController`, which makes its own room too: the bar's inset adds nothing on
    // top.
    func testTableViewControllerWithTheKeyboardUpEndsTheLastRowAboveTheFade() throws {
        let page = UITableViewController(style: .plain)
        let source = CYLSearchBottomBarRows()
        page.tableView.dataSource = source
        _ = show(page)
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: "Search")
        bar.installAtBottom(of: page, scrollView: page.tableView)
        spin()
        let keyboard = try raiseKeyboard(for: bar.textField)
        let table = page.tableView!
        table.scrollToRow(at: IndexPath(row: 29, section: 0), at: .bottom, animated: false)
        table.layoutIfNeeded()
        // To the very end, past the row itself, so an inset counted twice shows as a gap.
        let end = table.contentSize.height + table.adjustedContentInset.bottom - table.bounds.height
        table.setContentOffset(CGPoint(x: 0, y: end), animated: false)
        spin()
        let lastRow = table.convert(table.rectForRow(at: IndexPath(row: 29, section: 0)), to: window)
        // A collapsed bar would still end 36 pt under the last row.
        assertBar(bar, restsOver: keyboard)
        XCTAssertEqual(lastRow.maxY, bar.convert(bar.bounds, to: window).minY - 36, accuracy: 0.5)
    }

    func testABarTakesTheRoomOfATabBarControllerSubclass() {
        let tabs = CYLSearchRoomTabs()
        window.makeKeyAndVisible()
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: nil)
        bar.navigationImage = UIImage(systemName: "slider.horizontal.3")
        let inside = CYLSearchRoomPage()
        inside.tabs = tabs
        window.rootViewController = inside
        spin()
        bar.installAtBottom(of: inside, scrollView: nil)
        spin()
        XCTAssertEqual(gapAboveSafeArea(bar, in: inside.view), 30, accuracy: 0.5)
        XCTAssertEqual(bar.navigationButton.frame.minX, 30, accuracy: 0.5)
        XCTAssertEqual(bar.bounds.width - bar.fieldView.frame.maxX, 30, accuracy: 0.5)
    }

    func testAHostsHiddenLeadingViewStaysHidden() {
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: nil)
        bar.navigationImage = UIImage(systemName: "slider.horizontal.3")
        bar.showsLeadingView = false
        bar.text = "a"
        bar.text = ""
        XCTAssertFalse(bar.showsLeadingView)
        bar.showsLeadingView = true
        bar.text = "a"
        XCTAssertFalse(bar.showsLeadingView)
        bar.text = ""
        XCTAssertTrue(bar.showsLeadingView)
    }

    func testMovingTheBarAwayUndocksIt() {
        let page = CYLSearchGeometryPage()
        _ = show(page)
        let table = UITableView(frame: page.view.bounds)
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: nil)
        bar.installAtBottom(of: page, scrollView: table)
        page.view.insertSubview(table, belowSubview: bar)
        spin()
        XCTAssertEqual(bar.contentInsets.left, 30)
        // To another view without being removed first.
        let other = UIView(frame: page.view.bounds)
        page.view.addSubview(other)
        other.addSubview(bar)
        bar.setNeedsLayout()
        spin()
        XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5)
        XCTAssertEqual(bar.layer.zPosition, 0)
        XCTAssertEqual(bar.contentInsets.left, 12)
        XCTAssertFalse(bar.layer.sublayers?.contains { $0 is CAGradientLayer } == true)
    }

    // The round button stays a circle with its symbol inside at the largest text size, and is as before at the default one.
    @MainActor
    func testTheRoundButtonStaysRoundAtTheLargestTextSize() throws {
        guard #available(iOS 17.0, *) else { throw XCTSkip("trait overrides need iOS 17") }
        let page = UIViewController()
        _ = show(page)
        defer { window.traitOverrides.preferredContentSizeCategory = .large }
        let bar = CYLSearchBarView.bottomSearchBar(placeholder: "Filter results")
        bar.navigationImage = UIImage(systemName: "slider.horizontal.3")
        bar.installAtBottom(of: page, scrollView: nil)
        func image(at size: UIContentSizeCategory) throws -> (button: CGSize, image: CGRect) {
            window.traitOverrides.preferredContentSizeCategory = size
            spin()
            bar.setNeedsLayout()
            bar.layoutIfNeeded()
            bar.navigationButton.layoutIfNeeded()
            let imageView = try XCTUnwrap(bar.navigationButton.imageView)
            print("CYLRound size=\(size.rawValue) button=\(bar.navigationButton.frame.size) image=\(imageView.frame) "
                + "field=\(bar.fieldView.frame.height)")
            return (bar.navigationButton.frame.size, imageView.frame)
        }
        let usual = try image(at: .large)
        XCTAssertEqual(usual.button, CGSize(width: 44, height: 44))
        // The same symbol as a button without any cap draws it at this size.
        let plain = UIButton(configuration: .plain())
        plain.configuration?.image = UIImage(systemName: "slider.horizontal.3")
        page.view.addSubview(plain)
        plain.sizeToFit()
        plain.layoutIfNeeded()
        XCTAssertEqual(usual.image.size, try XCTUnwrap(plain.imageView).frame.size)
        let largest = try image(at: .accessibilityExtraExtraExtraLarge)
        XCTAssertEqual(largest.button.width, largest.button.height, accuracy: 0.5)
        XCTAssertEqual(largest.button.height, bar.fieldView.frame.height, accuracy: 0.5)
        XCTAssertTrue(CGRect(origin: .zero, size: largest.button).insetBy(dx: 6, dy: 6).contains(largest.image),
                      "\(largest.image) in \(largest.button)")
    }

    // The round button of the bottom style must not reach the bar in the navigation bar: the expected frames were read from the
    // code before that change (commit d32e509).
    @MainActor func testTheDefaultBarKeepsItsButtonAndFieldFrames() throws {
        guard #available(iOS 17.0, *) else { throw XCTSkip("trait overrides need iOS 17") }
        let page = UIViewController()
        _ = show(page)
        defer { window.traitOverrides.preferredContentSizeCategory = .large }
        // Text size, bar height, then the button and the field in the bar. At the largest size the symbol of this style already
        // grew past the button before the change; that is not this test's subject.
        let large = UIContentSizeCategory.large
        let largest = UIContentSizeCategory.accessibilityExtraExtraExtraLarge
        let expected = [
            BarFrames(category: large, height: 44,
                      button: CGRect(x: -8, y: 0, width: 44, height: 44),
                      field: CGRect(x: 50, y: 4, width: 256, height: 36)),
            BarFrames(category: large, height: 32,
                      button: CGRect(x: 8, y: 0, width: 44, height: 32),
                      field: CGRect(x: 64, y: 6, width: 250, height: 20)),
            BarFrames(category: largest, height: 44,
                      button: CGRect(x: 8, y: 0, width: 84, height: 44),
                      field: CGRect(x: 104.667, y: 6, width: 207.333, height: 32)),
            BarFrames(category: largest, height: 32,
                      button: CGRect(x: 8, y: -6, width: 84, height: 44),
                      field: CGRect(x: 104, y: 6, width: 210, height: 20)),
        ]
        for (row, wantedFrames) in expected.enumerated() {
            let (category, height) = (wantedFrames.category, wantedFrames.height)
            let (button, field) = (wantedFrames.button, wantedFrames.field)
            window.traitOverrides.preferredContentSizeCategory = category
            let bar = CYLSearchBarView(frame: CGRect(x: 0, y: 100, width: 390, height: height))
            bar.navigationImage = UIImage(systemName: "slider.horizontal.3")
            // The first row is the bar in the navigation bar, the others are plain bars on the page. Each asks for its
            // place: the automatic move runs on a later turn of the main queue, so a busy machine read either layout.
            bar.embedsInNavigationBar = false
            if row == 0 {
                bar.embedInNavigationBar(of: page)
                let start = Date()
                while bar.window == nil, Date().timeIntervalSince(start) < 10 { spin(0.1) }
                XCTAssertNotNil(bar.window, "in the navigation bar")
                bar.superview?.layoutIfNeeded()
            } else {
                page.view.addSubview(bar)
            }
            bar.setNeedsLayout()
            bar.layoutIfNeeded()
            spin(0.2)
            let found = [bar.navigationButton.frame, bar.textField.convert(bar.textField.bounds, to: bar)]
            for (frame, wanted) in zip(found, [button, field]) {
                let name = "\(category.rawValue) \(height): \(frame), not \(wanted)"
                XCTAssertEqual(frame.minX, wanted.minX, accuracy: 0.5, name)
                XCTAssertEqual(frame.minY, wanted.minY, accuracy: 0.5, name)
                XCTAssertEqual(frame.width, wanted.width, accuracy: 0.5, name)
                XCTAssertEqual(frame.height, wanted.height, accuracy: 0.5, name)
            }
            bar.removeFromSuperview()
            if row == 0 { page.navigationItem.titleView = nil }
        }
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

@MainActor
private extension CYLSearchBottomBarTests {
    // What the fallback works from, and which constraint holds the bar.
    func printSheetState(_ when: String, page: UIViewController, bar: CYLSearchBarView, keyboard shown: CGRect) {
        let keyboard = bar.bottomBar?.keyboard
        let held = page.view.constraints.first { $0.firstItem === bar && $0.firstAttribute == .bottom && $0.isActive }
        print("CYLSheetState \(when) sheet=\(page.view.convert(page.view.bounds, to: window)) "
            + "guide=\(page.view.keyboardLayoutGuide.layoutFrame) turned=\(isTurned(page.view)) "
            + "keyboard=\(window.convert(shown, from: window.screen.coordinateSpace)) "
            + "dockedOverlap=\(keyboard?.dockedOverlap ?? -1) "
            + "held=\(held?.secondItem === page.view.keyboardLayoutGuide ? "guide" : "frame") constant=\(held?.constant ?? 0)")
    }
}

// The frames of the bar's button and field at one text size and bar height.
private struct BarFrames {
    let category: UIContentSizeCategory
    let height: CGFloat
    let button: CGRect
    let field: CGRect
}

// The end frame of the last keyboard UIKit showed while this lives.
private final class CYLSearchKeyboardRecorder: NSObject {
    private(set) var shown: CGRect?

    override init() {
        super.init()
        NotificationCenter.default.addObserver(self, selector: #selector(didShow(_:)),
                                               name: UIResponder.keyboardDidShowNotification, object: nil)
    }

    @objc private func didShow(_ notification: Notification) {
        shown = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect
    }
}

private final class CYLSearchReloadCountingField: UITextField {
    private(set) var reloads = 0
    override func reloadInputViews() {
        reloads += 1
        super.reloadInputViews()
    }
}

private final class CYLSearchBottomBarRows: NSObject, UITableViewDataSource {
    func tableView(_: UITableView, numberOfRowsInSection _: Int) -> Int { 30 }
    func tableView(_: UITableView, cellForRowAt _: IndexPath) -> UITableViewCell {
        UITableViewCell(style: .default, reuseIdentifier: nil)
    }
}

private final class CYLSearchGeometryPage: UIViewController, CYLSearchBottomBarGeometry {
    func bottomBarRestingGap(in _: UIView) -> CGFloat { 24 }
    func bottomBarSideInset(in _: UIView) -> CGFloat { 30 }
    func bottomBarCoveredHeight(in _: UIView) -> CGFloat { 200 }
}

private final class CYLSearchRoomTabs: CYLTabBarController {
    override func bottomBarRestingGap(in _: UIView) -> CGFloat { 30 }
    override func bottomBarSideInset(in _: UIView) -> CGFloat { 30 }
    override func bottomBarCoveredHeight(in _: UIView) -> CGFloat { 0 }
}

// A page that says it sits in `tabs`, so the bar asks that controller for its room.
private final class CYLSearchRoomPage: UIViewController {
    var tabs: UITabBarController?
    override var tabBarController: UITabBarController? { tabs }
}

private final class CYLSearchBottomBarCells: NSObject, UICollectionViewDataSource {

    func collectionView(_: UICollectionView, numberOfItemsInSection _: Int) -> Int { 200 }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath)
    }
}
