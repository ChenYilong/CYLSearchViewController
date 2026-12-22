//
//  CYLSearchBottomBarDemoViewController.swift
//  CYLSearchExample
//
//  The BottomSearchBar style (docs/bottom-search-bar.md): a list above the tab bar, its search bar floating at the bottom.
//

import CYLSearchViewController
import UIKit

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

    func searchBarView(_ searchBarView: CYLSearchBarView, textDidChange text: String) {
        reload()
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        shown.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CYLBottomRow")
            ?? UITableViewCell(style: .default, reuseIdentifier: "CYLBottomRow")
        cell.textLabel?.text = shown[indexPath.row]
        return cell
    }
}
