//
//  CYLSearchCoreRuntimeNameTests.swift
//  CYLSearchExampleTests
//
//  The core's public API as the Objective-C runtime sees it (docs/swift-migration.md). Objective-C callers use these
//  names, so each member is named by its Objective-C string: `#selector` would follow a renamed `@objc` name and hide
//  the break. It replaces the Objective-C smoke test; that Objective-C can import the generated header is compiled by
//  `scripts/ci-build-core.sh`.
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
 * The behaviour of the core's main types, and the API fence of their Objective-C names.
 */
final class CYLSearchCoreRuntimeNameTests: XCTestCase {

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
        let history = CYLSearchResources.suggestionCache(policy: .userDefaults, name: "CYLObjectiveCSmoke")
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

        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.3))
        search.setActive(true, animated: false)
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.6))
        XCTAssertTrue(search.isActive)
        XCTAssertEqual(delegate.strings.first, "")
        search.searchBar.text = "Obj"
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.3))
        XCTAssertEqual(delegate.strings.last, "Obj")
        search.showEmptyView(text: "None", detailText: nil, buttonTitle: nil, buttonAction: nil)
        XCTAssertTrue(search.isEmptyViewShowing)
        search.hideEmptyView()
        XCTAssertGreaterThan(search.searchBarMaxY, 0)
        search.setActive(false, animated: false)
        XCTAssertFalse(search.isActive)

        let withTable = CYLSearchController(contentsViewController: contents, resultsTableViewStyle: .grouped)
        XCTAssertNotNil(withTable.tableView)
        let withResults = CYLSearchController(contentsViewController: contents, resultsViewController: UIViewController())
        XCTAssertNil(withResults.tableView)
        withResults.install(in: contents.navigationItem)
        XCTAssertIdentical(contents.navigationItem.titleView, withResults.searchBar)
        window.rootViewController = nil
        window.isHidden = true
    }

    func testResources() {
        XCTAssertGreaterThan(CYLSearchResources.localizedString(forKey: "search.cancel").count, 0)
        XCTAssertEqual(CYLSearchResources.localizedString(forKey: "search.cancel", language: "zh-Hans"), "取消")
    }

    // MARK: - API fence (docs/qmui-search-controller.md, "Merge design", phase 0)

    /*
     * Every @objc member of the seven classes, the four protocols and the seven enums, taken from the generated header.
     * Removing or renaming a member fails these tests.
     */

    func testSearchBarViewObjectiveCMembersAreFenced() {
        assertProperties(of: CYLSearchBarView.self,
        readOnly: [
            "textField", "fieldView", "searchIconView", "cancelButton", "placeholderLabel", "navigationButton",
            "voiceButton", "submitButton", "iconButton", "items", "itemViews", "selectedItem", "selectedIndex",
            "isEditingBar", "searches", "selectedSearchIndex", "isEditingNewSearch", "newSearchButton",
            "intrinsicContentSize",
        ],
        readWrite: [
            "delegate", "text", "placeholder", "font", "textColor", "placeholderColor", "cursorColor", "fieldHeight",
            "contentInsets", "fieldBackgroundColor", "fieldCornerRadius", "fieldBorderColor", "fieldBorderWidth",
            "fieldShadowOpacity", "searchIcon", "searchIconTintColor", "trailingAccessoryViews", "itemTintColor",
            "searchBarStyle", "fieldBackgroundImage", "leadingView", "showsCancelButton", "centersPlaceholder",
            "textFieldMarginsProvider", "cancelButtonMarginsProvider", "cancelButtonFont", "appearanceStyle",
            "showsLeadingView", "showsTrailingAccessoryViews", "cancelButtonTitle", "cancelButtonEndsEditing",
            "clearsTextOnCancel", "editingSubmitHandler", "clearsTextOnEndEditing", "navigationIcon",
            "navigationImage", "navigationAccessibilityLabel", "navigationBackgroundColor",
            "navigationShadowOpacity", "navigationHandler", "showsVoiceButton", "voiceImage", "showsSubmitButton",
            "submitImage", "clearImage", "keyboardType", "returnKeyType", "autocapitalizationType",
            "autocorrectionType", "secureTextEntry", "maximumTextLength", "iconified", "iconifiedByDefault",
            "expansionAnimation", "iconPosition", "animationDuration", "mode", "minimumTextLength",
            "searchIndicatorColor", "unselectedSearchAlpha", "searchFieldWidth", "newSearchImage",
            "removeSearchImage",
        ])
        assertInstances(CYLSearchBarView.self, respondTo: [
            "addItem:", "insertItem:atIndex:", "addItemWithStyle:title:image:index:handler:", "removeItem:",
            "removeAllItems", "hasItemOfStyle:", "pinToKeyboardInView:", "beginNewSearch", "completeSearch",
            "addSearch:", "selectSearchAtIndex:", "removeSearchAtIndex:", "initWithFrame:", "initWithCoder:",
            "setText:submit:", "submit", "showKeyboard", "hideKeyboard", "setIconified:animated:",
            "encodeRestorableStateWithCoder:", "decodeRestorableStateWithCoder:", "traitCollectionDidChange:",
            "tintColorDidChange", "sizeThatFits:", "layoutSubviews", "textFieldShouldBeginEditing:",
            "textFieldShouldReturn:", "textField:shouldChangeCharactersInRange:replacementString:",
            "textFieldDidBeginEditing:", "textFieldDidEndEditing:", "becomeFirstResponder", "resignFirstResponder",
        ])
        assertClass(CYLSearchBarView.self, respondTo: [
            "editingBarWithPlaceholder:actionTitle:",
        ])

        // The optional CYLBottomSearchBar component.
        assertClass(CYLSearchBarView.self, respondTo: ["bottomSearchBarWithPlaceholder:"])
        assertProperties(of: CYLSearchBarView.self, readWrite: ["bottomFadeColor"])
        assertInstances(CYLSearchBarView.self, respondTo: ["installAtBottomOfViewController:scrollView:"])
        assertProtocol(CYLSearchBottomBarGeometry.self, requires: [
            "bottomBarRestingGapIn:", "bottomBarSideInsetIn:", "bottomBarCoveredHeightIn:",
        ])
    }

    func testSearchBarItemObjectiveCMembersAreFenced() {
        assertProperties(of: CYLSearchBarItem.self,
        readOnly: [
            "style", "searchBarView", "index", "itemView",
        ],
        readWrite: [
            "title", "image", "selectedImage", "animatedImage", "animationURL", "imageSize",
            "itemAccessibilityLabel", "itemAccessibilityIdentifier", "isEnabled", "isSelectable", "isSelected",
            "tintColor", "backgroundColor", "selectedBackgroundColor", "contentInsets", "imagePositionAdjustment",
            "titlePositionAdjustment", "badgeValue", "badgeColor", "badgeSize", "badgeContentInsets",
            "badgePositionAdjustment", "handler",
        ])
        assertInstances(CYLSearchBarItem.self, respondTo: [
            "initWithStyle:title:image:", "initWithTitle:image:", "initWithTitle:image:selectedImage:",
            "setTitleTextAttributes:forState:", "titleTextAttributesForState:", "setBadgeTextAttributes:forState:",
            "badgeTextAttributesForState:", "actualBadgeSuperView", "init",
        ])
        assertClass(CYLSearchBarItem.self, respondTo: [
            "iconItemWithImage:title:handler:", "textItemWithTitle:handler:", "dividerItem", "itemWithDictionary:",
            "new",
        ])
    }

    func testSearchViewObjectiveCMembersAreFenced() {
        assertProperties(of: CYLSearchView.self,
        readOnly: [
            "searchBarView", "dividerView", "suggestionsTableView", "suggestionsTagView", "emptyResultsView",
            "resultsTableView", "searchResults", "isRefreshing", "filteredSuggestions", "suggestionCacheHeaderView",
            "suggestionCacheTitleLabel", "clearSuggestionCacheButton", "emptySuggestionsView", "isSearchOpen",
        ],
        readWrite: [
            "delegate", "suggestionsFoldControl", "suggestionsFoldedRowCount", "suggestionStyle",
            "showsEmptyResultsPlaceholder", "emptyResultsScenario", "resultsDataSource", "highlightsResultMatches",
            "resultMatchHighlightColor", "resultsHeaderTitleProvider", "resultsHeaderTextColor",
            "suggestionCacheFooterTitle", "isActive", "supportsSwipeToDismissSearch", "refreshHandler",
            "dividerColor", "contentView", "scrimColor", "suggestions", "suggestionFilter",
            "showsSuggestionsForEmptyQuery", "suggestionImage", "suggestionImageTintColor",
            "suggestionBackgroundColor", "suggestionTextColor", "suggestionLineBreakMode",
            "submitsOnSuggestionSelection", "suggestionCellConfiguration", "suggestionCachePolicy",
            "suggestionCacheName", "suggestionCache", "noResultsText", "showsSuggestionCacheHeader",
            "showsEmptySuggestionsPlaceholder", "emptySuggestionsScenario", "focusesSearchFieldOnShow",
            "animationDuration", "closesOnSubmit", "query", "backgroundColor",
        ])
        assertInstances(CYLSearchView.self, respondTo: [
            "setSnapsHeader:forHeaderView:inTableView:", "beginRefreshing", "endRefreshing", "initWithFrame:",
            "initWithCoder:", "layoutSubviews", "safeAreaInsetsDidChange", "installInView:", "showSearch",
            "showSearchAnimated:", "setActive:animated:", "showSearchInViewController:animated:", "closeSearch",
            "closeSearchAnimated:", "closeSearchAnimated:completion:", "encodeRestorableStateWithCoder:",
            "decodeRestorableStateWithCoder:", "accessibilityPerformEscape", "attachToBarButtonItem:",
            "setQuery:submit:", "showSuggestions", "reloadResults", "dismissSuggestions", "clearSuggestionCache",
            "searchBarView:textDidChange:", "searchBarViewSearchButtonClicked:",
            "searchBarViewNavigationButtonClicked:", "searchBarViewVoiceButtonClicked:",
            "searchBarViewCancelButtonClicked:", "searchBarViewDidBeginEditing:", "searchBarViewDidEndEditing:",
            "tableView:numberOfRowsInSection:", "tableView:cellForRowAtIndexPath:",
            "tableView:didSelectRowAtIndexPath:",
        ])
        assertClass(CYLSearchView.self, respondTo: [
            "setRefreshHandler:forScrollView:", "beginRefreshingInScrollView:", "endRefreshingInScrollView:",
            "isRefreshingInScrollView:",
        ])
        XCTAssertEqual(CYLSearchResources.historyDidChangeNotification.rawValue, "CYLSearchSuggestionStoreDidChange")
    }

    func testSearchBarAppearanceObjectiveCMembersAreFenced() {
        assertProperties(of: CYLSearchBarAppearance.self,
        readWrite: [
            "font", "textColor", "placeholderColor", "placeholder", "cancelTitle", "tintColor", "searchIconImage",
            "clearIconImage", "textFieldBackgroundColor", "textFieldBackgroundImage", "textFieldBorderColor",
            "textFieldCornerRadius", "barBackgroundImage", "barBackgroundColor", "barBorderColor",
            "hidesBarBackground",
        ])
        assertClass(CYLSearchBarAppearance.self, respondTo: [
            "defaultAppearance",
        ])
        assertInstances(CYLSearchBarAppearance.self, respondTo: [
            "init", "copyWithZone:",
        ])
    }

    func testSearchControllerObjectiveCMembersAreFenced() {
        assertProperties(of: CYLSearchController.self,
        readOnly: [
            "searchResultsController", "searchBar", "tableView", "isSearchOpen", "swipeGestureRecognizer",
            "searchBarMaxY", "isEmptyViewShowing",
        ],
        readWrite: [
            "searchResultsDelegate", "launchView", "showsSuggestionsLaunchView", "suggestions", "dimmingColor",
            "isActive", "highlightsResultMatches", "resultMatchHighlightColor", "noResultsText",
            "alwaysShowsSearchResultsController", "supportsSwipeToDismissSearch", "historyStore",
            "snapsHeaderSearchBar",
        ])
        assertClass(CYLSearchController.self, respondTo: [
            "historyDidChangeNotification",
        ])
        assertInstances(CYLSearchController.self, respondTo: [
            "initWithContentsViewController:resultsViewController:",
            "initWithContentsViewController:resultsTableViewStyle:", "initWithContentsViewController:",
            "initWithCoder:", "viewDidLoad", "setActive:animated:", "showSearchAnimated:", "closeSearchAnimated:",
            "installSearchBarAsHeaderOf:", "installInNavigationItem:",
            "showEmptyViewWithText:detailText:buttonTitle:buttonAction:", "showEmptyViewWithScenario:",
            "hideEmptyView", "initWithNibName:bundle:", "gestureRecognizerShouldBegin:",
            "gestureRecognizer:shouldBeRequiredToFailByGestureRecognizer:",
        ])
    }

    func testSearchTableViewControllerObjectiveCMembersAreFenced() {
        assertProperties(of: CYLSearchTableViewController.self,
        readOnly: [
            "searchController", "searchBar", "isEmptyViewShowing",
        ],
        readWrite: [
            "showsSearchBar", "hidesSearchBarWhenEmptyViewShowing", "hidesSearchBarInitially",
        ])
        assertInstances(CYLSearchTableViewController.self, respondTo: [
            "viewDidLoad", "viewWillAppear:", "viewDidLayoutSubviews", "setUpSearchBar",
            "searchController:updateResultsForSearchString:", "showEmptyViewWithText:detailText:",
            "showEmptyViewWithScenario:", "hideEmptyView", "initWithStyle:", "initWithNibName:bundle:",
            "initWithCoder:",
        ])
    }

    func testReverseParityObjectiveCMembersAreFenced() {
        assertInstances(CYLSearchBarView.self, respondTo: [
            "textFieldMargins", "setTextFieldMargins:", "trailingAccessoryViewsMargins",
            "setTrailingAccessoryViewsMargins:", "trailingAccessoryView", "setTrailingAccessoryView:",
            "showsTrailingAccessoryView", "setShowsTrailingAccessoryView:", "trailingAccessoryViewMargins",
            "setTrailingAccessoryViewMargins:", "leadingViewMargins", "setLeadingViewMargins:",
            "leadingAccessoryViewMargins", "setLeadingAccessoryViewMargins:", "leadingAccessoryView",
            "setLeadingAccessoryView:", "showsLeadingAccessoryView", "setShowsLeadingAccessoryView:",
            "showsCancelButtonWhenEditing", "setShowsCancelButtonWhenEditing:", "alwaysEnablesCancelButton",
            "setAlwaysEnablesCancelButton:", "usedAsTableHeaderView", "setUsedAsTableHeaderView:",
            "scopeButtonTitles", "setScopeButtonTitles:", "keyboardOverlapHandler", "setKeyboardOverlapHandler:",
            "backButtonProgress", "setBackButtonProgress:", "backgroundView", "segmentedControl",
            "setShowsTrailingAccessoryView:animated:", "setShowsLeadingAccessoryView:animated:",
            "setSearchButtonLook:", "saveFieldLook", "submitFromKeyboard", "hideBackButtonAnimated:completion:",
            "goBack",
        ])
        assertInstances(CYLSearchView.self, respondTo: [
            "clearsQueryOnClose", "setClearsQueryOnClose:", "hidesNavigationBarDuringPresentation",
            "setHidesNavigationBarDuringPresentation:", "listsContent", "useMirroredSuggestionCache:",
        ])
        assertInstances(CYLSearchTableViewController.self, respondTo: [
            "opensSearchViewOnTap", "setOpensSearchViewOnTap:", "footerHeight", "searchBarHiddenHeight",
            "settleSearchBar",
        ])
        assertInstances(CYLSearchMirroredSuggestionCache.self, respondTo: [
            "initOnChange:", "replace:", "cachedQueries",
        ])
        assertInstances(CYLSearchViewSettings.self, respondTo: [
            "initWithView:loadImage:", "apply:", "state",
        ])
        assertClass(CYLSearchResources.self, respondTo: [
            "imagePNGDataNamed:",
        ])
        assertClass(CYLSearchTagListStyle.self, respondTo: [
            "backgroundStyleNamed:", "tagContentHorizontalInset",
        ])
        XCTAssertTrue(CYLSearchMirroredSuggestionCache.self.conforms(to: CYLSearchSuggestionCache.self))
        XCTAssertEqual(CYLSearchTagListStyle.tagContentHorizontalInset, 14.0)
    }

    func testEnumsKeepEveryCase() {
        let expansionAnimations: [CYLSearchBarExpansionAnimation] = [.fade, .circularReveal]
        XCTAssertEqual(expansionAnimations.count, 2)
        let iconPositions: [CYLSearchBarIconPosition] = [.trailing, .center, .leading]
        XCTAssertEqual(iconPositions.count, 3)
        let itemStyles: [CYLSearchBarItemStyle] = [.icon, .divider, .text]
        XCTAssertEqual(itemStyles.count, 3)
        let modes: [CYLSearchBarMode] = [.single, .multiple]
        XCTAssertEqual(modes.count, 2)
        let navigationIcons: [CYLSearchBarNavigationIcon] = [.none, .arrow, .search]
        XCTAssertEqual(navigationIcons.count, 3)
        let barStyles: [CYLSearchBarStyle] = [.plain, .bordered]
        XCTAssertEqual(barStyles.count, 2)
        let suggestionStyles: [CYLSearchSuggestionStyle] = [.list, .tags]
        XCTAssertEqual(suggestionStyles.count, 2)
    }

    func testProtocolsKeepEveryMethodFromObjectiveC() {
        assertProtocol(CYLSearchBarViewDelegate.self, declaresOptional: [
            "searchBarViewShouldBeginEditing:", "searchBarViewDidTapWhileNotEditable:",
            "searchBarViewDidBeginEditing:", "searchBarViewDidEndEditing:", "searchBarView:textDidChange:",
            "searchBarViewSearchButtonClicked:", "searchBarViewCancelButtonClicked:",
            "searchBarViewNavigationButtonClicked:", "searchBarViewVoiceButtonClicked:",
            "searchBarView:shouldSubmitText:", "searchBarView:didChangeIconified:", "searchBarView:didSelectItem:",
            "searchBarView:textDidChange:atIndex:", "searchBarView:didCompleteSearch:atIndex:",
            "searchBarView:didRemoveSearchAtIndex:", "searchBarView:didSelectSearch:atIndex:",
        ])
        assertProtocol(CYLSearchViewDelegate.self, declaresOptional: [
            "searchViewWillShow:", "searchViewWillClose:", "searchViewDidShow:", "searchViewDidClose:",
            "searchView:textDidChange:", "searchView:didSubmitText:", "searchView:didChangeFocus:",
            "searchView:didSelectSuggestion:atIndex:", "searchViewVoiceButtonClicked:",
            "searchViewNavigationButtonClicked:", "searchView:didSelectResult:",
        ])
        assertProtocol(CYLSearchViewDataSource.self, requires: [
            "searchView:resultsForQuery:", "searchView:configureResultCell:withResult:",
        ])
        assertProtocol(CYLSearchControllerDelegate.self, requires: [
            "searchController:updateResultsForSearchString:",
        ])
        assertProtocol(CYLSearchControllerDelegate.self, declaresOptional: [
            "willPresentSearchController:", "didPresentSearchController:", "willDismissSearchController:",
            "didDismissSearchController:", "searchController:didLoadSearchResultsTableView:",
            "searchController:willShowEmptyView:",
        ])
    }

    // MARK: - Runtime lookups

    /**
     * Each name is a declared property with a getter; the `readWrite` ones have a setter too. An accessor renamed with
     * its own `@objc(...)` is not in the property's attributes, so those are listed in `renamedAccessors`.
     */
    private static let renamedAccessors = [
        "secureTextEntry": (getter: "isSecureTextEntry", setter: "setSecureTextEntry:"),
        "iconified": (getter: "isIconified", setter: "setIconified:"),
        "isActive": (getter: "isActive", setter: "setActive:"),
    ]

    private func assertProperties(of type: AnyClass, readOnly: [String] = [], readWrite: [String] = [],
                                  file: StaticString = #filePath, line: UInt = #line) {
        for name in readOnly + readWrite {
            guard let property = class_getProperty(type, name) else {
                XCTFail("\(type) has no property \(name)", file: file, line: line)
                continue
            }
            let attributes = property_getAttributes(property).map { String(cString: $0) } ?? ""
            let parts = attributes.split(separator: ",")
            let renamed = Self.renamedAccessors[name]
            let getter = renamed?.getter ?? parts.first { $0.hasPrefix("G") }.map { String($0.dropFirst()) } ?? name
            assertInstances(type, respondTo: [getter], file: file, line: line)
            guard readWrite.contains(name) else { continue }
            let setter = renamed?.setter ?? parts.first { $0.hasPrefix("S") }.map { String($0.dropFirst()) }
                ?? "set" + name.prefix(1).uppercased() + name.dropFirst() + ":"
            assertInstances(type, respondTo: [setter], file: file, line: line)
        }
    }

    private func assertInstances(_ type: AnyClass, respondTo selectors: [String],
                                 file: StaticString = #filePath, line: UInt = #line) {
        for name in selectors {
            XCTAssertTrue(class_respondsToSelector(type, NSSelectorFromString(name)), "\(type) \(name)",
                          file: file, line: line)
        }
    }

    private func assertClass(_ type: AnyClass, respondTo selectors: [String],
                             file: StaticString = #filePath, line: UInt = #line) {
        for name in selectors {
            XCTAssertNotNil(class_getClassMethod(type, NSSelectorFromString(name)), "\(type) +\(name)",
                            file: file, line: line)
        }
    }

    private func assertProtocol(_ proto: Protocol, requires required: [String] = [],
                                declaresOptional optional: [String] = [],
                                file: StaticString = #filePath, line: UInt = #line) {
        for (selectors, isRequired) in [(required, true), (optional, false)] {
            for name in selectors {
                let method = protocol_getMethodDescription(proto, NSSelectorFromString(name), isRequired, true)
                XCTAssertNotNil(method.name, "\(NSStringFromProtocol(proto)) \(name)", file: file, line: line)
            }
        }
    }
}
