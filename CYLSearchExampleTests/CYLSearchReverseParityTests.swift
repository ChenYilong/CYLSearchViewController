//
//  CYLSearchReverseParityTests.swift
//  CYLSearchExampleTests
//
//  The iOS core APIs that were added so that every Android core API has an iOS counterpart (the reverse parity table): the
//  accessory aliases and margins, the scope bar, the Cancel button options, the back button progress, `goBack`, the search
//  button look, `saveFieldLook`, the mirrored suggestion cache, `CYLSearchViewSettings` and the list screen's header helpers.
//

import CollectionViewClassifyMenu
@testable import CYLSearchViewController
import CYLTableViewPlaceHolder
import UIKit
import XCTest
import ImageIO
@testable import CYLSearchExample

/**
 * Tests of the APIs of the reverse parity table. Only synchronous paths (no animation) are checked.
 */
@MainActor
final class CYLSearchReverseParityTests: CYLSearchExampleTestCase {

    private func laidOutBar() -> CYLSearchBarView {
        let bar = CYLSearchBarView(frame: CGRect(x: 0, y: 0, width: 375, height: 56))
        bar.layoutIfNeeded()
        return bar
    }

    // MARK: - Accessory views

    func testAccessoryAliasesForwardToTheirOriginals() {
        let bar = laidOutBar()
        let leading = UIView(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
        bar.leadingAccessoryView = leading
        XCTAssertTrue(bar.leadingView === leading)
        bar.showsLeadingAccessoryView = false
        XCTAssertFalse(bar.showsLeadingView)
        bar.setShowsLeadingAccessoryView(true, animated: false)
        XCTAssertTrue(bar.showsLeadingView)

        let first = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
        let second = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
        bar.trailingAccessoryViews = [first, second]
        XCTAssertTrue(bar.trailingAccessoryView === first)
        bar.trailingAccessoryView = second
        XCTAssertEqual(bar.trailingAccessoryViews.count, 1)
        XCTAssertTrue(bar.trailingAccessoryViews.first === second)
        bar.showsTrailingAccessoryView = false
        XCTAssertFalse(bar.showsTrailingAccessoryViews)
        bar.setShowsTrailingAccessoryView(true, animated: false)
        XCTAssertTrue(bar.showsTrailingAccessoryViews)
        bar.trailingAccessoryView = nil
        XCTAssertTrue(bar.trailingAccessoryViews.isEmpty)

        bar.leadingAccessoryViewMargins = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
        XCTAssertEqual(bar.leadingViewMargins, UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4))
        bar.trailingAccessoryViewMargins = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
        XCTAssertEqual(bar.trailingAccessoryViewsMargins, UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4))
    }

    func testLeadingViewMarginsMoveTheField() {
        let bar = laidOutBar()
        bar.leadingView = UIView(frame: CGRect(x: 0, y: 0, width: 44, height: 44))
        bar.layoutIfNeeded()
        let before = bar.fieldView.frame.minX
        bar.leadingViewMargins = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: 10)
        bar.layoutIfNeeded()
        XCTAssertEqual(bar.fieldView.frame.minX, before + 16, accuracy: 0.5)
    }

    func testTrailingAccessoryViewsMarginsMoveOnlyThoseViews() {
        let bar = laidOutBar()
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
        bar.trailingAccessoryViews = [view]
        bar.layoutIfNeeded()
        let before = view.center.x
        bar.trailingAccessoryViewsMargins = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 12)
        bar.layoutIfNeeded()
        XCTAssertEqual(view.center.x, before - 12, accuracy: 0.5)
    }

    func testTextFieldMarginsAddToContentInsetsAndHeight() {
        let bar = laidOutBar()
        let height = bar.intrinsicContentSize.height
        let minX = bar.fieldView.frame.minX
        bar.textFieldMargins = UIEdgeInsets(top: 3, left: 5, bottom: 7, right: 0)
        bar.layoutIfNeeded()
        XCTAssertEqual(bar.intrinsicContentSize.height, height + 10, accuracy: 0.01)
        XCTAssertEqual(bar.fieldView.frame.minX, minX + 5, accuracy: 0.5)
    }

    // MARK: - Scope bar

    func testScopeButtonTitlesMakeTheSegmentedControl() {
        let bar = laidOutBar()
        XCTAssertNil(bar.segmentedControl)
        let height = bar.intrinsicContentSize.height
        bar.scopeButtonTitles = ["All", "People"]
        XCTAssertEqual(bar.segmentedControl?.numberOfSegments, 2)
        XCTAssertEqual(bar.segmentedControl?.selectedSegmentIndex, 0)
        XCTAssertGreaterThan(bar.intrinsicContentSize.height, height)
        XCTAssertTrue(bar.segmentedControl?.superview === bar)
        bar.scopeButtonTitles = []
        XCTAssertNil(bar.segmentedControl)
        XCTAssertEqual(bar.intrinsicContentSize.height, height, accuracy: 0.01)
    }

    func testBackgroundViewIsTheBarAndTheTableHeaderFlagIsWrittenByTheInstaller() {
        let bar = laidOutBar()
        XCTAssertTrue(bar.backgroundView === bar)
        XCTAssertFalse(bar.usedAsTableHeaderView)
        let controller = CYLSearchController(contentsViewController: UIViewController())
        let table = UITableView(frame: CGRect(x: 0, y: 0, width: 375, height: 600))
        controller.installSearchBar(asHeaderOf: table)
        XCTAssertTrue(controller.searchBar.usedAsTableHeaderView)
    }

    // MARK: - Cancel button

    func testShowsCancelButtonWhenEditingFollowsEditing() throws {
        let window = testWindow(CGRect(x: 0, y: 0, width: 375, height: 600))
        let bar = CYLSearchBarView(frame: CGRect(x: 0, y: 0, width: 375, height: 56))
        window.addSubview(bar)
        window.makeKeyAndVisible()
        bar.showsCancelButtonWhenEditing = true
        bar.layoutIfNeeded()
        XCTAssertFalse(bar.showsCancelButton)
        XCTAssertTrue(bar.cancelButton.isHidden)
        bar.textField.becomeFirstResponder()
        bar.layoutIfNeeded()
        XCTAssertFalse(bar.cancelButton.isHidden)
        XCTAssertFalse(bar.showsCancelButton, "the flag the search controller sets is not touched")
        bar.textField.resignFirstResponder()
        bar.layoutIfNeeded()
        XCTAssertTrue(bar.cancelButton.isHidden)
        window.isHidden = true
    }

    func testAlwaysEnablesCancelButton() {
        let bar = laidOutBar()
        XCTAssertTrue(bar.alwaysEnablesCancelButton)
        XCTAssertTrue(bar.cancelButton.isEnabled)
        bar.alwaysEnablesCancelButton = false
        XCTAssertFalse(bar.cancelButton.isEnabled)
        bar.alwaysEnablesCancelButton = true
        XCTAssertTrue(bar.cancelButton.isEnabled)
    }

    // MARK: - Back button

    func testBackButtonProgressInBetweenSlidesTheArrow() {
        let bar = laidOutBar()
        bar.backButtonProgress = 0.5
        bar.layoutIfNeeded()
        XCTAssertEqual(bar.backButtonProgress, 0.5, accuracy: 0.001)
        XCTAssertFalse(bar.isBackButtonShown)
        XCTAssertEqual(bar.navigationButton.alpha, 0.5, accuracy: 0.001)
        XCTAssertFalse(bar.navigationButton.isHidden)
        let half = bar.fieldView.frame.minX
        bar.backButtonProgress = 1
        bar.layoutIfNeeded()
        XCTAssertTrue(bar.isBackButtonShown)
        XCTAssertEqual(bar.navigationButton.alpha, 1, accuracy: 0.001)
        XCTAssertGreaterThan(bar.fieldView.frame.minX, half)
        bar.backButtonProgress = 0
        bar.layoutIfNeeded()
        XCTAssertFalse(bar.isBackButtonShown)
        XCTAssertEqual(bar.backButtonProgress, 0)
    }

    func testHideBackButtonCompletionRunsExactlyOnce() {
        let bar = laidOutBar()
        var count = 0
        bar.hideBackButton(animated: false) { count += 1 }
        XCTAssertEqual(count, 1, "already hidden: at once")
        bar.showBackButton(animated: false)
        bar.hideBackButton(animated: false) { count += 1 }
        XCTAssertEqual(count, 2)
        XCTAssertFalse(bar.isBackButtonShown)
    }

    func testGoBackFiresTheNavigationTapOnce() {
        let bar = laidOutBar()
        let recorder = CYLSearchBarBackRecorder()
        bar.delegate = recorder
        var handled = 0
        bar.navigationHandler = { _ in handled += 1 }
        bar.goBack()
        XCTAssertEqual(recorder.taps, 1, "no arrow: the tap fires at once")
        XCTAssertEqual(handled, 1)
        bar.showBackButton(animated: false)
        bar.goBack()
        runLoop(0.6)
        XCTAssertFalse(bar.isBackButtonShown, "the arrow slid out")
        XCTAssertEqual(recorder.taps, 2)
        XCTAssertEqual(handled, 2)
    }

    // MARK: - Submit, looks

    func testSubmitFromKeyboardSubmitsLikeTheSearchKey() {
        let bar = laidOutBar()
        let recorder = CYLSearchBarRecorder()
        bar.delegate = recorder
        bar.submitFromKeyboard()
        XCTAssertTrue(recorder.events.isEmpty, "empty text submits nothing")
        bar.text = "lottie"
        bar.submitFromKeyboard()
        XCTAssertEqual(recorder.events.last, "search")

        let editing = CYLSearchBarView.editingBar(placeholder: nil, actionTitle: "Add")
        var submitted: [String] = []
        editing.editingSubmitHandler = { _, text in submitted.append(text) }
        editing.text = "  tag  "
        editing.submitFromKeyboard()
        XCTAssertEqual(submitted, ["tag"])
    }

    func testSaveFieldLookPutsTheLookBack() {
        let bar = laidOutBar()
        bar.applyPreset(.rounded)
        let style = bar.searchBarStyle
        let radius = bar.fieldCornerRadius
        let centers = bar.centersPlaceholder
        let restore = bar.saveFieldLook()
        bar.applyPreset(.centeredCapsule)
        XCTAssertTrue(bar.centersPlaceholder)
        restore()
        XCTAssertEqual(bar.searchBarStyle, style)
        XCTAssertEqual(bar.fieldCornerRadius, radius)
        XCTAssertEqual(bar.centersPlaceholder, centers)
    }

    func testSetSearchButtonLookKeepsTheLookAndTakesItBack() {
        let bar = laidOutBar()
        let identifier = bar.searchButtonItem.itemAccessibilityIdentifier
        bar.setSearchButtonLook(["badgeValue": "3", "accessibilityIdentifier": "wrapper-search", "tintColor": "#FF0000", "itemHeight": 40])
        XCTAssertEqual(bar.searchButtonItem.badgeValue, "3")
        XCTAssertEqual(bar.searchButtonItem.itemAccessibilityIdentifier, "wrapper-search")
        XCTAssertEqual(bar.searchButtonItem.itemHeight, 40)
        XCTAssertEqual(bar.searchButtonItem.tintColor, UIColor(red: 1, green: 0, blue: 0, alpha: 1))
        bar.searchButtonTitle = "Go"
        XCTAssertEqual(bar.searchButtonItem.badgeValue, "3", "the look stays when the button is rebuilt")
        bar.setSearchButtonLook([:])
        XCTAssertNil(bar.searchButtonItem.badgeValue)
        XCTAssertEqual(bar.searchButtonItem.itemAccessibilityIdentifier, identifier)
        XCTAssertEqual(bar.searchButtonItem.itemHeight, 28)
    }

    // MARK: - Resources and the mirrored cache

    func testImagePNGDataIsAPNGOrNil() throws {
        let data = try XCTUnwrap(CYLSearchResources.imagePNGData(named: "CYLSearchMagnifier"))
        XCTAssertEqual(Array(data.prefix(4)), [0x89, 0x50, 0x4E, 0x47])
        XCTAssertNil(CYLSearchResources.imagePNGData(named: "NoSuchImageInTheBundle"))
    }

    func testMirroredSuggestionCacheReportsAndReplaces() {
        var calls: [String] = []
        let cache = CYLSearchMirroredSuggestionCache { call, query in calls.append(call + ":" + (query ?? "-")) }
        cache.addQuery("  one ")
        cache.addQuery("two")
        cache.addQuery("one")
        cache.addQuery("   ")
        XCTAssertEqual(cache.cachedQueries(), ["one", "two"])
        cache.removeQuery("two")
        cache.removeAllQueries()
        XCTAssertEqual(calls, ["addQuery:one", "addQuery:two", "addQuery:one", "removeQuery:two", "removeAllQueries:-"])
        var posted = 0
        let token = NotificationCenter.default.addObserver(forName: CYLSearchResources.historyDidChangeNotification, object: cache,
                                                           queue: nil) { _ in posted += 1 }
        cache.replace(["x", "y"])
        cache.replace(["x", "y"])
        NotificationCenter.default.removeObserver(token)
        XCTAssertEqual(cache.cachedQueries(), ["x", "y"])
        XCTAssertEqual(posted, 2, "also when the list equals the copy")
    }

    func testUseMirroredSuggestionCacheSetsAndTakesTheStoreBack() {
        let view = CYLSearchView(frame: .zero)
        let cache = CYLSearchMirroredSuggestionCache { _, _ in /* the changes are not read in this test */ }
        view.useMirroredSuggestionCache(cache)
        XCTAssertTrue(view.suggestionCache === cache)
        view.useMirroredSuggestionCache(nil)
        XCTAssertFalse(view.suggestionCache is CYLSearchMirroredSuggestionCache)
        XCTAssertNotNil(view.suggestionCache, "the built-in store of the policy is back")
    }

    func testTagListStyleNamesAndInset() {
        XCTAssertEqual(CYLSearchTagListStyle.backgroundStyle(named: "LiquidGlass"), .liquidGlass)
        XCTAssertEqual(CYLSearchTagListStyle.backgroundStyle(named: "flat"), .flat)
        XCTAssertEqual(CYLSearchTagListStyle.backgroundStyle(named: ""), .flat)
        XCTAssertEqual(CYLSearchTagListStyle.tagContentHorizontalInset, 14)
    }

    // MARK: - CYLSearchView

    func testListsContentFollowsWhatIsListed() {
        let view = CYLSearchView(frame: CGRect(x: 0, y: 0, width: 375, height: 600))
        view.suggestionCachePolicy = .none
        view.suggestions = ["apple", "apricot"]
        XCTAssertFalse(view.listsContent)
        view.setQuery("ap", submit: false)
        XCTAssertTrue(view.listsContent)
        view.setQuery("zzz", submit: false)
        XCTAssertFalse(view.listsContent)
    }

    func testClearsQueryOnCloseAndTheNavigationBarOption() throws {
        let window = testWindow(CGRect(x: 0, y: 0, width: 375, height: 600))
        let root = UIViewController()
        let navigation = UINavigationController(rootViewController: root)
        window.rootViewController = navigation
        window.makeKeyAndVisible()
        let view = CYLSearchView(frame: .zero)
        view.suggestionCachePolicy = .none
        view.install(in: root.view)
        view.clearsQueryOnClose = true
        view.hidesNavigationBarDuringPresentation = true
        view.showSearch(animated: false)
        view.setQuery("abc", submit: false)
        XCTAssertTrue(navigation.isNavigationBarHidden)
        view.closeSearch(animated: false)
        XCTAssertEqual(view.query ?? "", "")
        XCTAssertFalse(navigation.isNavigationBarHidden)
        view.hidesNavigationBarDuringPresentation = false
        view.clearsQueryOnClose = false
        view.showSearch(animated: false)
        view.setQuery("abc", submit: false)
        view.closeSearch(animated: false)
        XCTAssertEqual(view.query, "abc")
        XCTAssertFalse(navigation.isNavigationBarHidden)
        window.isHidden = true
    }

    func testNavigationBarComesBackWhenTheViewLeavesItsWindow() {
        let window = testWindow(CGRect(x: 0, y: 0, width: 375, height: 600))
        let root = UIViewController()
        let navigation = UINavigationController(rootViewController: root)
        window.rootViewController = navigation
        window.makeKeyAndVisible()
        let view = CYLSearchView(frame: .zero)
        view.suggestionCachePolicy = .none
        view.install(in: root.view)
        // The root's view enters the window with the navigation controller's first layout; the hook under test needs a window.
        navigation.view.layoutIfNeeded()
        XCTAssertNotNil(view.window)
        view.hidesNavigationBarDuringPresentation = true
        view.showSearch(animated: false)
        XCTAssertTrue(navigation.isNavigationBarHidden)
        view.removeFromSuperview()
        XCTAssertFalse(navigation.isNavigationBarHidden, "restored without the search being closed")
        XCTAssertTrue(view.searchOpen)
        // Back in the window with the search still open, as after popping a pushed screen: hidden again.
        view.install(in: root.view)
        view.layoutIfNeeded()
        XCTAssertTrue(navigation.isNavigationBarHidden, "hidden again when the open search returns to the window")
        view.closeSearch(animated: false)
        XCTAssertFalse(navigation.isNavigationBarHidden)
        window.isHidden = true
    }

    func testSettingsApplyAndTakeKeysBack() {
        let view = CYLSearchView(frame: .zero)
        // The default built-in cache lists its history, or the empty-suggestions placeholder, from the first layout of the view.
        view.suggestionCachePolicy = .none
        let settings = CYLSearchViewSettings(view: view) { _, done in done(nil) }
        XCTAssertTrue(view.closesOnSubmit)
        settings.apply(["closesOnSubmit": false, "dividerColor": "#FF0000", "suggestionLineBreakMode": "truncatingTail"])
        XCTAssertFalse(view.closesOnSubmit)
        XCTAssertEqual(view.dividerColor, UIColor(red: 1, green: 0, blue: 0, alpha: 1))
        XCTAssertEqual(view.suggestionLineBreakMode, .byTruncatingTail)
        settings.apply([:])
        XCTAssertTrue(view.closesOnSubmit)
        XCTAssertEqual(view.suggestionLineBreakMode, .byWordWrapping)
        XCTAssertEqual(view.dividerColor, .separator)
        XCTAssertEqual(settings.state()["listsContent"] as? Bool, false)
        XCTAssertEqual(settings.state()["searchOpen"] as? Bool, false)
    }

    // MARK: - CYLSearchTableViewController

    func testListScreenOptionsAndHeaderHelpers() {
        let screen = CYLSearchTableRecorder(style: .plain)
        screen.showsSearchBar = true
        screen.loadViewIfNeeded()
        let bar = screen.searchBar
        XCTAssertNotNil(bar)
        XCTAssertEqual(bar?.usedAsTableHeaderView, true)
        XCTAssertTrue(screen.opensSearchViewOnTap)
        XCTAssertEqual(screen.searchBarHiddenHeight, 0)
        screen.settleSearchBar()
        screen.opensSearchViewOnTap = false
        if let bar, let controller = screen.searchController {
            controller.searchBarViewDidBeginEditing(bar)
            XCTAssertFalse(controller.isActive, "editing in place opens no page")
        }
        XCTAssertEqual(bar?.showsCancelButtonWhenEditing, true)
        XCTAssertEqual(bar?.clearsTextOnCancel, true)
        screen.opensSearchViewOnTap = true
        XCTAssertEqual(bar?.showsCancelButtonWhenEditing, false)
        XCTAssertGreaterThanOrEqual(screen.footerHeight, 0)
    }
}

@MainActor
final class CYLSearchBackForwardButtonsTests: CYLSearchExampleTestCase {

    private func laidOutBar() -> CYLSearchBarView {
        let bar = CYLSearchBarView(frame: CGRect(x: 0, y: 0, width: 375, height: 56))
        bar.layoutIfNeeded()
        return bar
    }

    func testButtonsAreHiddenByDefaultAndFlankTheBar() {
        let bar = laidOutBar()
        XCTAssertFalse(bar.showsBackForwardButtons)
        XCTAssertTrue(bar.canGoBack)
        XCTAssertTrue(bar.canGoForward)
        XCTAssertEqual(bar.backForwardButtonStyle, .flat)
        XCTAssertTrue(bar.backButton.isHidden)
        XCTAssertTrue(bar.forwardButton.isHidden)
        let plainField = bar.fieldView.frame
        bar.showsBackForwardButtons = true
        bar.layoutIfNeeded()
        XCTAssertFalse(bar.backButton.isHidden)
        XCTAssertFalse(bar.forwardButton.isHidden)
        XCTAssertEqual(bar.backButton.frame.size, CGSize(width: 36, height: 36))
        XCTAssertEqual(bar.forwardButton.frame.size, CGSize(width: 36, height: 36))
        XCTAssertLessThanOrEqual(bar.backButton.frame.maxX, bar.fieldView.frame.minX)
        XCTAssertGreaterThanOrEqual(bar.forwardButton.frame.minX, bar.fieldView.frame.maxX)
        XCTAssertLessThan(bar.fieldView.frame.width, plainField.width)
    }

    func testTapsReachTheDelegateOnlyWhileEnabled() {
        let bar = laidOutBar()
        bar.showsBackForwardButtons = true
        let recorder = BackForwardRecorder()
        bar.delegate = recorder
        bar.backButton.sendActions(for: .touchUpInside)
        bar.forwardButton.sendActions(for: .touchUpInside)
        XCTAssertEqual(recorder.events, ["back", "forward"])
        bar.canGoBack = false
        bar.canGoForward = false
        XCTAssertEqual(bar.backButton.alpha, 0.35, accuracy: 0.001)
        XCTAssertFalse(bar.forwardButton.isEnabled)
        bar.backButton.sendActions(for: .touchUpInside)
        bar.forwardButton.sendActions(for: .touchUpInside)
        XCTAssertEqual(recorder.events, ["back", "forward"])
        bar.canGoBack = true
        XCTAssertEqual(bar.backButton.alpha, 1)
    }

    func testStyleSwitchesAtAnyTime() {
        let bar = laidOutBar()
        bar.showsBackForwardButtons = true
        bar.backForwardButtonStyle = .liquidGlass
        XCTAssertNotNil(bar.backButton.configuration)
        bar.backForwardButtonStyle = .flat
        XCTAssertNotNil(bar.forwardButton.configuration?.image)
    }
}

final class BackForwardRecorder: NSObject, CYLSearchBarViewDelegate {
    var events: [String] = []

    func searchBarViewBackButtonClicked(_: CYLSearchBarView) { events.append("back") }
    func searchBarViewForwardButtonClicked(_: CYLSearchBarView) { events.append("forward") }
}

/**
 * Counts the taps on the navigation button the delegate is told about.
 */
final class CYLSearchBarBackRecorder: NSObject, CYLSearchBarViewDelegate {
    var taps = 0

    func searchBarViewNavigationButtonClicked(_: CYLSearchBarView) { taps += 1 }
}

/**
 * The reserved "Text that you copied" tag: opt-in and the pure decisions (the pasteboard itself is not controlled here).
 */
@MainActor
final class CYLSearchCopiedTextTests: CYLSearchExampleTestCase {

    func testTagIsOffByDefault() {
        XCTAssertFalse(CYLSearchView(frame: CGRect(x: 0, y: 0, width: 375, height: 600)).showsCopiedTextTag)
    }

    func testTagStandsAloneWithoutHistoryOrSuggestions() {
        let previous = UIPasteboard.general.string
        defer { UIPasteboard.general.string = previous }
        UIPasteboard.general.string = "copied words"
        let view = CYLSearchView(frame: CGRect(x: 0, y: 0, width: 375, height: 600))
        view.suggestionCachePolicy = .none
        view.suggestions = []
        view.showsCopiedTextTag = true
        view.showSuggestions()
        XCTAssertFalse(view.suggestionsTagView.isHidden, "the tag shows with no history and no suggestions")
        view.showsCopiedTextTag = false
        view.showSuggestions()
        XCTAssertTrue(view.suggestionsTagView.isHidden, "off: nothing shows")
    }

    func testTagShowsOnlyWhenEnabledAndThePasteboardHasText() {
        XCTAssertFalse(CYLSearchCopiedText.shouldShow(hasStrings: false, enabled: true), "no strings: absent")
        XCTAssertFalse(CYLSearchCopiedText.shouldShow(hasStrings: true, enabled: false), "off: absent")
        XCTAssertTrue(CYLSearchCopiedText.shouldShow(hasStrings: true, enabled: true))
    }

    func testTextFromThePasteboardReadIsNilWhenEmptyOrRefused() {
        XCTAssertNil(CYLSearchCopiedText.text(from: nil))
        XCTAssertNil(CYLSearchCopiedText.text(from: "  \n"))
        XCTAssertEqual(CYLSearchCopiedText.text(from: " hello world \n"), "hello world")
    }

    func testTagTitleIsLocalized() {
        XCTAssertFalse(CYLSearchResources.localizedString(forKey: "search.copiedText").isEmpty)
    }
}

final class CYLSearchIconLoadProgressTests: XCTestCase {

    private static let noEngine = "None"

    // A new bar has no search icon (the navigation field look): give it the magnifier.
    private func makeBar() -> CYLSearchBarView {
        let bar = CYLSearchBarView(frame: .zero)
        bar.searchIcon = CYLSearchBarView.defaultSearchIcon
        // The example loads an engine, which would play the built-in file: name none, so that the frame loop is what is tested.
        bar.preferredSearchIconEngine = Self.noEngine
        return bar
    }

    func testNoLoadLeavesTheStaticIcon() {
        let bar = makeBar()
        XCTAssertTrue(bar.searchIconView.image === bar.searchIcon)
        bar.searchIconLoadProgress = 1
        XCTAssertTrue(bar.searchIconView.image === bar.searchIcon)
    }

    func testALoadStartsATimeLoopThatStopsAtTheEnds() {
        let bar = makeBar()
        XCTAssertFalse(bar.isSearchIconAnimating)
        bar.searchIconLoadProgress = 0.4
        XCTAssertTrue(bar.isSearchIconAnimating)
        bar.showSearchIconFrame(phase: 0.0)
        let first = bar.searchIconView.image
        XCTAssertFalse(first === bar.searchIcon)
        bar.showSearchIconFrame(phase: 0.5)
        XCTAssertNotEqual(bar.searchIconView.image?.pngData(), first?.pngData(), "the icon moves with time at the same progress")
        bar.searchIconLoadProgress = 0.4001
        XCTAssertTrue(bar.isSearchIconAnimating, "a progress change does not restart the loop")
        bar.searchIconLoadProgress = 0
        XCTAssertFalse(bar.isSearchIconAnimating)
        XCTAssertTrue(bar.searchIconView.image === bar.searchIcon)
        bar.searchIconLoadProgress = 1
        XCTAssertFalse(bar.isSearchIconAnimating)
    }

    func testAFrameIsAsLargeAsTheIconAndKeepsTheGlyphInside() {
        let icon = CYLSearchBarView.defaultSearchIcon!
        for i in 0..<CYLSearchIconFrames.frameCount {
            let frame = CYLSearchIconFrames.image(of: icon, phase: Double(i) / Double(CYLSearchIconFrames.frameCount))
            XCTAssertEqual(frame.size, icon.size)
            guard let cg = frame.cgImage else { return XCTFail("no image") }
            let w = cg.width
            let h = cg.height
            let bytes = CFDataGetBytePtr(cg.dataProvider!.data!)!
            let bpr = cg.bytesPerRow
            let alpha = { (x: Int, y: Int) in bytes[y * bpr + x * 4 + 3] }
            for x in 0..<w { XCTAssertEqual(alpha(x, 0), 0, "top edge clear in frame \(i)"); XCTAssertEqual(alpha(x, h - 1), 0, "bottom edge clear in frame \(i)") }
            for y in 0..<h { XCTAssertEqual(alpha(0, y), 0, "left edge clear in frame \(i)"); XCTAssertEqual(alpha(w - 1, y), 0, "right edge clear in frame \(i)") }
        }
    }

    @MainActor func testTheDefaultSearchButtonIconAnimatesAndRests() {
        let bar = CYLSearchBarView(frame: .zero)
        XCTAssertTrue(bar.showsSearchButton)
        let resting = bar.searchButtonItem.image
        XCTAssertNotNil(resting)
        bar.searchIconLoadProgress = 0.3
        bar.showSearchIconFrame(phase: 0)
        let early = bar.searchButtonItem.image
        XCTAssertFalse(early === resting, "the button's image is a frame while the page loads")
        bar.showSearchIconFrame(phase: 0.5)
        XCTAssertNotEqual(bar.searchButtonItem.image?.pngData(), early?.pngData())
        bar.searchIconLoadProgress = 1
        XCTAssertEqual(bar.searchButtonItem.image?.pngData(), resting?.pngData(), "the resting icon returns at the end")
        bar.searchIconLoadProgress = 0.5
        bar.searchButtonImage = UIImage(systemName: "star")
        XCTAssertFalse(bar.searchButtonItem.image === resting, "a rebuilt button keeps playing")
        bar.searchIconLoadProgress = 0
        XCTAssertNotNil(bar.searchButtonItem.image)
    }

    @MainActor func testTheDefaultButtonAnimatesEvenWithoutALeadingIcon() {
        let bar = CYLSearchBarView(frame: .zero)
        bar.preferredSearchIconEngine = Self.noEngine
        XCTAssertNil(bar.searchIcon)
        let resting = bar.searchButtonItem.image
        bar.searchIconLoadProgress = 0.5
        XCTAssertTrue(bar.isSearchIconAnimating)
        bar.showSearchIconFrame(phase: 0)
        let first = bar.searchButtonItem.image
        bar.showSearchIconFrame(phase: 0.5)
        XCTAssertNotEqual(bar.searchButtonItem.image?.pngData(), first?.pngData())
        bar.searchIconLoadProgress = 0
        XCTAssertEqual(bar.searchButtonItem.image?.pngData(), resting?.pngData())
    }

    func testFramesCanBeSwitchedOff() {
        let bar = makeBar()
        bar.searchIconAnimatesFramesWithoutEngine = false
        bar.searchIconLoadProgress = 0.5
        XCTAssertTrue(bar.searchIconView.image === bar.searchIcon)
    }

    func testBoundLoadStateDrivesTheIconThroughThePhases() {
        let bar = makeBar()
        let state = CYLSearchPageLoadState()
        bar.bindLoadState(state)
        state.pageStarted("page")
        state.progressChanged(0.5)
        XCTAssertEqual(bar.searchIconLoadProgress, 0.5)
        state.pageFinished(nil)
        XCTAssertEqual(bar.searchIconLoadProgress, 0)
        XCTAssertTrue(bar.searchIconView.image === bar.searchIcon)
        state.progressChanged(0.3)
        bar.bindLoadState(nil)
        XCTAssertEqual(bar.searchIconLoadProgress, 0)
        state.progressChanged(0.7)
        XCTAssertEqual(bar.searchIconLoadProgress, 0, "an unbound bar ignores the state")
    }

    func testALoadStateHasManyObservers() {
        let state = CYLSearchPageLoadState()
        let bar = makeBar()
        bar.bindLoadState(state)
        var seen: [Float] = []
        let token = state.addChangeObserver { seen.append($0.progress) }
        state.pageStarted("page")
        state.progressChanged(0.4)
        XCTAssertEqual(bar.searchIconLoadProgress, 0.4)
        XCTAssertEqual(seen.last, 0.4)
        state.removeChangeObserver(token)
        state.progressChanged(0.8)
        XCTAssertEqual(seen.last, 0.4)
        XCTAssertEqual(bar.searchIconLoadProgress, 0.8)
        XCTAssertNotNil(CYLSearchBarView.defaultSearchIcon)
    }

    @MainActor func testTheLoadProgressHUDFollowsTheStateInTheContainer() {
        let container = UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let state = CYLSearchPageLoadState()
        let bar = makeBar()
        bar.bindLoadState(state, hudContainer: container)
        state.pageStarted("page")
        state.progressChanged(0.4)
        XCTAssertEqual(bar.searchIconLoadProgress, 0.4, "the icon follows the same state")
        let hud = container.subviews.compactMap { $0 as? CYLPlaceholderHUD }.first
        XCTAssertNotNil(hud, "the HUD is in the page container")
        XCTAssertEqual(hud?.progressStyle, .topBar)
        XCTAssertEqual(hud?.progress ?? 0, 0.4, accuracy: 0.001)
        state.pageFinished(nil)
        XCTAssertEqual(bar.searchIconLoadProgress, 0)
        bar.bindLoadState(nil, hudContainer: nil)
        XCTAssertEqual(state.phase, .finished)
    }

    @MainActor private func assertEnginePlays(_ engine: String, file: String, contains: String? = nil) throws {
        try XCTSkipUnless(CYLSearchIconEngines.available.contains(engine), "no \(engine) engine in this build")
        let bar = CYLSearchBarView(frame: .zero)
        bar.preferredSearchIconEngine = engine
        XCTAssertEqual(bar.resolvedSearchIconEngine, engine)
        bar.searchIconLoadProgress = 0.4
        let url = try XCTUnwrap(bar.searchButtonItem.animationURL, "the built-in \(engine) icon plays while the page loads")
        XCTAssertEqual(url.lastPathComponent, file)
        if let contains { XCTAssertTrue(url.absoluteString.contains(contains)) }
        XCTAssertFalse(bar.isSearchIconAnimating, "the engine plays, not the frame loop")
        bar.searchIconLoadProgress = 1
        XCTAssertNil(bar.searchButtonItem.animationURL, "the engine stops at the end")
    }

    @MainActor func testTheRiveEnginePlaysTheDefaultButtonIconForTheLoad() throws {
        try assertEnginePlays(CYLSearchIconEngines.rive, file: "CYLSearchIcon.riv", contains: "SEARCH_Interactivity")
    }

    @MainActor func testTheLottieEnginePlaysTheDefaultButtonIconForTheLoad() throws {
        try assertEnginePlays(CYLSearchIconEngines.lottie, file: "CYLSearchIcon.json")
    }

    @MainActor func testTheLottieRendererAcceptsTheBuiltInFile() throws {
        try XCTSkipUnless(CYLSearchIconEngines.available.contains(CYLSearchIconEngines.lottie), "no Lottie engine in this build")
        let bar = CYLSearchBarView(frame: CGRect(x: 0, y: 0, width: 320, height: 44))
        bar.preferredSearchIconEngine = CYLSearchIconEngines.lottie
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        window.addSubview(bar)
        window.isHidden = false
        bar.searchIconLoadProgress = 0.5
        var failed = false
        bar.searchButtonItem.itemControl.onAnimationFailed = { failed = true }
        let deadline = Date().addingTimeInterval(3)
        while Date() < deadline, bar.searchButtonItem.itemControl.animationView == nil, !failed {
            RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        }
        XCTAssertFalse(failed, "the renderer rejected the file")
        XCTAssertNotNil(bar.searchButtonItem.itemControl.animationView, "the renderer is ready with the file")
        window.isHidden = true
    }

    // Writes what the bar shows, per engine and moment, to CYL_ICON_SHOTS (when set), to look at the icons on screen.
    @MainActor func testSnapshotsOfEveryEngineIcon() throws {
        guard let dir = ProcessInfo.processInfo.environment["CYL_ICON_SHOTS"] else { throw XCTSkip("CYL_ICON_SHOTS not set") }
        try FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
        let ids = CYLTabBarItemAnimatorRegistry.animators().map { "\($0.identifier) \($0.fileExtensions)" }
        try "available: \(CYLSearchIconEngines.available) registry: \(ids)".write(toFile: (dir as NSString).appendingPathComponent("available.txt"), atomically: true, encoding: .utf8)
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        let window = scene.map { UIWindow(windowScene: $0) } ?? UIWindow()
        window.frame = CGRect(x: 0, y: 0, width: 320, height: 120)
        window.windowLevel = .alert + 1
        window.backgroundColor = .white
        try "scene: \(scene != nil)".write(toFile: (dir as NSString).appendingPathComponent("scene.txt"), atomically: true, encoding: .utf8)
        window.isHidden = false
        for engine in CYLSearchIconEngines.all {
            let bar = CYLSearchBarView(frame: CGRect(x: 0, y: 30, width: 320, height: 44))
            bar.preferredSearchIconEngine = engine
            bar.showsSearchButton = true
            bar.searchIcon = CYLSearchBarView.defaultSearchIcon
            window.addSubview(bar)
            bar.layoutIfNeeded()
            bar.searchIconLoadProgress = 0.5
            for (i, wait) in [0.3, 0.4, 0.4, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2].enumerated() {
                RunLoop.current.run(until: Date().addingTimeInterval(wait))
                let png = UIGraphicsImageRenderer(bounds: window.bounds).pngData { _ in
                    window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
                }
                try png.write(to: URL(fileURLWithPath: dir).appendingPathComponent("\(engine)-\(i).png"))
                let item = bar.searchButtonItem.itemControl
                let line = "\(engine)-\(i) url=\(String(describing: item.animationURL?.lastPathComponent)) view=\(String(describing: item.animationView)) hidden=\(item.animationView?.isHidden ?? true) frame=\(String(describing: item.animationView?.frame)) playing=\(String(describing: item.animationPlayer?.isPlaying)) loops=\(item.animationLoops) frames=\(bar.isSearchIconAnimating)\n"
                let diag = (dir as NSString).appendingPathComponent("diag.txt")
                if let h = FileHandle(forWritingAtPath: diag) { h.seekToEndOfFile(); h.write(Data(line.utf8)) } else { try line.write(toFile: diag, atomically: true, encoding: .utf8) }
            }
            bar.removeFromSuperview()
        }
        window.isHidden = true
    }

    @MainActor func testAFailedLoadShowsTheErrorPageAndRetryReloads() throws {
        let state = CYLSearchPageLoadState()
        let container = UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let bar = CYLSearchBarView(frame: .zero)
        var reloads = 0
        bar.loadRetryHandler = { reloads += 1 }
        bar.bindLoadState(state, hudContainer: container)
        let address = ["https:", "", "example.com"].joined(separator: "/")
        func errorPage() -> UIView? { container.subviews.first { $0.accessibilityIdentifier == "CYLSearchLoadErrorPage" } }
        XCTAssertNil(errorPage(), "no failure, no error page")
        state.pageStarted(address)
        XCTAssertNil(errorPage())
        state.pageFailed(address, description: "The server could not be found.")
        let page = try XCTUnwrap(errorPage(), "a failed load shows the error page")
        func texts(_ view: UIView) -> [String] {
            let own = [(view as? UILabel)?.text, (view as? UITextView)?.text, view.accessibilityLabel].compactMap { $0 }
            return own + view.subviews.flatMap(texts)
        }
        XCTAssertTrue(texts(page).contains("The server could not be found."), "the error the web view reported is shown: \(texts(page))")
        let placeholder = try XCTUnwrap(page.subviews.compactMap { $0 as? CYLPlaceholderStackView }.first)
        XCTAssertTrue(placeholder.performAction(.retry), "the scenario has a Retry action")
        XCTAssertEqual(reloads, 1, "the app reloads")
        XCTAssertEqual(state.phase, .loading, "the retry started")
        XCTAssertNil(errorPage(), "the error page leaves at once")
        state.pageFailed(address, description: nil)
        XCTAssertNotNil(errorPage())
        state.pageLeft()
        XCTAssertNil(errorPage(), "a page that is left shows none")
        bar.bindLoadState(nil, hudContainer: nil)
    }

    func testPageTeardownRunsWhenThePageDeallocates() {
        var runs = 0
        var cancelledRuns = 0
        autoreleasepool {
            let page = NSObject()
            CYLSearchPageLifecycle.onPageDealloc(page) { runs += 1 }
            let id = CYLSearchPageLifecycle.onPageDealloc(page) { cancelledRuns += 1 }
            XCTAssertTrue(CYLSearchPageLifecycle.cancelTeardown(page, identifier: id))
            XCTAssertEqual(runs, 0, "not before the page goes")
        }
        XCTAssertEqual(runs, 1, "once, when the page deallocates")
        XCTAssertEqual(cancelledRuns, 0, "a cancelled teardown does not run")
    }

    @MainActor func testTheBuiltInLottieFileIsOneWhiteStrokeLoop() throws {
        let url = try XCTUnwrap(CYLSearchResources.searchIconAnimationURL(engine: CYLSearchIconEngines.lottie))
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
        XCTAssertEqual(json["op"] as? Int, 36)
        XCTAssertEqual(json["w"] as? Int, 24)
        let svga = try XCTUnwrap(CYLSearchResources.searchIconAnimationURL(engine: CYLSearchIconEngines.svga))
        XCTAssertEqual(svga.pathExtension, "svga")
        XCTAssertGreaterThan(try Data(contentsOf: svga).count, 1000, "the SVGA file ships")
        let gif = try XCTUnwrap(CYLSearchResources.searchIconAnimationURL(engine: CYLSearchIconEngines.gif))
        XCTAssertEqual(CGImageSourceGetCount(try XCTUnwrap(CGImageSourceCreateWithURL(gif as CFURL, nil))), 24)
        XCTAssertNil(CYLSearchResources.searchIconAnimationURL(engine: CYLSearchIconEngines.pag), "no PAG file ships")
    }

    func testEngineChoice() {
        XCTAssertNil(CYLSearchIconEngines.resolve(preferred: nil, available: []))
        XCTAssertEqual(CYLSearchIconEngines.resolve(preferred: nil, available: ["Rive"]), "Rive")
        XCTAssertNil(CYLSearchIconEngines.resolve(preferred: nil, available: ["Rive", "SVGA"]), "several engines: the app names one")
        XCTAssertEqual(CYLSearchIconEngines.resolve(preferred: "svga", available: ["Rive", "SVGA"]), "SVGA")
        XCTAssertNil(CYLSearchIconEngines.resolve(preferred: "PAG", available: ["Rive"]), "a named engine that is not loaded plays nothing")
        XCTAssertEqual(CYLSearchIconEngines.resolve(preferred: nil, available: ["Lottie", "GIF"]), "Lottie", "GIF is built in: it does not count")
        XCTAssertNil(CYLSearchIconEngines.resolve(preferred: nil, available: ["GIF"]), "no loaded library: the frame loop plays")
        XCTAssertEqual(CYLSearchIconEngines.resolve(preferred: nil, available: ["Rive", "GIF"]), "Rive")
        XCTAssertNil(CYLSearchIconEngines.resolve(preferred: nil, available: ["Rive", "SVGA", "GIF"]))
        XCTAssertEqual(CYLSearchIconEngines.resolve(preferred: "GIF", available: ["Lottie", "GIF"]), "GIF", "a named GIF plays")
    }

    func testFramesLoopWithThePhase() {
        XCTAssertEqual(CYLSearchIconFrames.index(forPhase: 0), 0)
        XCTAssertEqual(CYLSearchIconFrames.index(forPhase: 1), 0, "a whole loop starts again")
        XCTAssertEqual(CYLSearchIconFrames.index(forPhase: 0.999), CYLSearchIconFrames.frameCount - 1)
    }
}
