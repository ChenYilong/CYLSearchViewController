//
//  CYLSearchBottomBarDemoViewController.swift
//  CYLSearchExample
//
//  The BottomSearchBar style (docs/bottom-search-bar.md): a list above the tab bar, its search bar floating at the bottom.
//

import CYLSearchViewController
import CYLTabBarController
import UIKit

/**
 * The example's tab bar tells a BottomSearchBar its room. Liquid glass floats 21 pt inside the screen, so the bar takes the
 * same side margin and a 21 pt gap, and clears the raised plus button, which would take its taps. The flat bar keeps 16 / 12.
 */
extension CYLTabBarController: @retroactive CYLSearchBottomBarGeometry {

    private static let glassMargin: CGFloat = 21

    // The floating glass tab bar, while it is on screen under `view`; nil for the flat design and below iOS 26.
    private func glassTabBar(under view: UIView) -> UITabBar? {
        guard #available(iOS 26.0, *), !self.view.subviews.contains(where: { $0 is CYLFlatDesignTabBar }),
              !tabBar.isHidden, tabBar.window != nil, tabBar.convert(tabBar.bounds, to: view).minY < view.bounds.maxY else {
            return nil
        }
        return tabBar
    }

    public func bottomBarRestingGap(in view: UIView) -> CGFloat {
        glassTabBar(under: view) == nil ? 16 : Self.glassMargin
    }

    public func bottomBarSideInset(in view: UIView) -> CGFloat {
        glassTabBar(under: view) == nil ? 12 : Self.glassMargin
    }

    public func bottomBarCoveredHeight(in view: UIView) -> CGFloat {
        guard let tabBar = glassTabBar(under: view) else { return 0 }
        let bar = view.bounds.maxY - tabBar.convert(tabBar.bounds, to: view).minY
        let raised = tabBar.subviews.filter { $0 is CYLPlusButton && !$0.isHidden }
            .map { view.bounds.maxY - $0.convert($0.bounds, to: view).minY }.max() ?? 0
        // The gap is added above this height, and the raised button needs none: only its frame must stay clear.
        return max(bar, raised - Self.glassMargin)
    }
}

/**
 * A list searched by a BottomSearchBar, with a round button that reverses the order.
 */
final class CYLSearchBottomBarDemoViewController: UIViewController, UITableViewDataSource, CYLSearchBarViewDelegate {

    let tableView = UITableView(frame: .zero, style: .plain)
    private(set) var searchBar = CYLSearchBarView()
    private let items: [String] = (1...30).map {
        String(format: CYLSearchResources.localizedString(forKey: "sample.result"), UInt($0))
    }
    private var shown: [String] = []
    private var reversed = false

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = cylSearchTabTitle("demo.bottomSearchBar")
        view.backgroundColor = .systemBackground
        tableView.frame = view.bounds
        tableView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        tableView.keyboardDismissMode = .interactive
        tableView.dataSource = self
        view.addSubview(tableView)

        searchBar = CYLSearchBarView.bottomSearchBar(placeholder: CYLSearchResources.localizedString(forKey: "search.placeholder"))
        searchBar.navigationImage = UIImage(systemName: "slider.horizontal.3")
        searchBar.navigationAccessibilityLabel = cylSearchTabTitle("demo.bottomSearchBar.reverse")
        searchBar.navigationHandler = { [weak self] _ in
            self?.reversed.toggle()
            self?.reload()
        }
        // An interactive drag of the list takes the keyboard down, so a touch outside the bar must not.
        searchBar.dismissesKeyboardOnOutsideTouch = false
        searchBar.delegate = self
        searchBar.accessibilityIdentifier = "CYLBottomSearchBar"
        searchBar.installAtBottom(of: self, scrollView: tableView)
        reload()
    }

    private func reload() {
        let query = searchBar.text ?? ""
        let found = query.isEmpty ? items : items.filter { $0.localizedCaseInsensitiveContains(query) }
        shown = reversed ? found.reversed() : found
        tableView.reloadData()
    }

    func searchBarView(_: CYLSearchBarView, textDidChange _: String) {
        reload()
    }

    func tableView(_: UITableView, numberOfRowsInSection _: Int) -> Int {
        shown.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CYLBottomRow")
            ?? UITableViewCell(style: .default, reuseIdentifier: "CYLBottomRow")
        cell.textLabel?.text = shown[indexPath.row]
        return cell
    }
}
