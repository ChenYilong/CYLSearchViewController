//
//  CYLSearchPageLoadState.swift
//  CYLSearchViewController
//
//  The state machine of a page load, ported from the Android core (`CYLSearchPageLoadState.kt`). No view: a container feeds
//  it the events of a page (a `WKWebView` navigation delegate and its `estimatedProgress`) and shows what it says.
//  `CYLSearchPageLoadCoordinator`, at the end of this file, drives the field, the progress HUD, the error page and pull to
//  refresh from it, as the Android coordinator does.
//

import UIKit

/**
 * Where the load of a page stands (`CYLSearchPageLoadState.phase`).
 */
@objc(CYLSearchPageLoadPhase)
public enum CYLSearchPageLoadPhase: Int {
    /**
     * No page: nothing was loaded yet, or the page was left.
     */
    case idle
    /**
     * A page is loading.
     */
    case loading
    /**
     * The page finished loading.
     */
    case finished
    /**
     * The page could not be loaded.
     */
    case failed
}

/**
 * The state machine of a page load, without views: the events keep the names of the Android `CYLSearchPageLoadCoordinator`.
 */
@objc(CYLSearchPageLoadState)
public final class CYLSearchPageLoadState: NSObject {

    /**
     * Where the load stands.
     */
    @objc public private(set) var phase: CYLSearchPageLoadPhase = .idle {
        didSet { if phase != oldValue { notifyObservers() } }
    }

    private var observers: [(token: NSObject, handler: (CYLSearchPageLoadState) -> Void)] = []

    /**
     * Calls `handler`, on the thread of the event, after `phase` or `progress` changed, or a second failure replaced the text or address. Any number of observers (the search
     * icon of `CYLSearchBarView.bindLoadState(_:)`, a progress bar of the page container); keep the token and pass it to
     * `removeChangeObserver(_:)`.
     */
    @objc @discardableResult public func addChangeObserver(_ handler: @escaping (CYLSearchPageLoadState) -> Void) -> NSObject {
        let token = NSObject()
        observers.append((token, handler))
        return token
    }

    /**
     * Stops the calls of the observer that `addChangeObserver(_:)` returned `token` for.
     */
    @objc public func removeChangeObserver(_ token: NSObject) {
        observers.removeAll { $0.token === token }
    }

    private func notifyObservers() {
        observers.forEach { $0.handler(self) }
    }

    /**
     * The address of the page that loads, is shown or failed; nil before the first page and after the page was left.
     */
    @objc public private(set) var url: String?

    /**
     * The load progress, 0 to 1.
     */
    @objc public private(set) var progress: Float = 0 {
        didSet { if progress != oldValue { notifyObservers() } }
    }

    /**
     * The description of the failure while `phase` is `.failed`, else nil.
     */
    @objc public private(set) var failureDescription: String?

    /**
     * True from a pull to refresh until the page finishes, fails or is left.
     */
    @objc public private(set) var isRefreshing = false

    /**
     * Whether the field shows its stop button: a page is loading.
     */
    @objc public var isLoading: Bool { phase == .loading }

    /**
     * Whether the progress shows: a page is loading, is not at the end yet, and no pull to refresh shows its own indicator.
     */
    @objc public var showsProgress: Bool { phase == .loading && !isRefreshing && progress < 1 }

    /**
     * Whether the error page shows.
     */
    @objc public var showsFailure: Bool { phase == .failed }

    // Whether the start of the load that runs was reported: a web view can report a failure or progress before the start.
    private var startReported = false

    // The address whose failure arrived before its start: that start keeps the error page.
    private var failedBeforeStart: String?

    /**
     * A page started loading (`url` may be nil); keeps an error page whose failure arrived before this start.
     */
    @objc public func pageStarted(_ url: String?) {
        let keepsFailure = phase == .failed && url != nil && url == failedBeforeStart
        failedBeforeStart = nil
        startReported = true
        if keepsFailure { return }
        if phase != .loading { progress = 0 }
        phase = .loading
        failureDescription = nil
        if let url { self.url = url }
    }

    /**
     * The load progress changed (0 to 1, clamped); progress before the start begins the load.
     */
    @objc public func progressChanged(_ progress: Float) {
        if phase == .failed { return }
        let value = progress.isNaN ? 0 : min(1, max(0, progress))
        if value < 1 && phase != .loading {
            phase = .loading
            startReported = false
        }
        if phase == .loading { self.progress = value }
    }

    /**
     * The page finished loading; the end of a failed load keeps the error page.
     */
    @objc public func pageFinished(_ url: String?) {
        failedBeforeStart = nil
        startReported = false
        isRefreshing = false
        if phase == .failed { return }
        phase = .finished
        progress = 1
        if let url { self.url = url }
    }

    /**
     * The page could not be loaded; `description` is shown by the error page.
     */
    @objc public func pageFailed(_ url: String?, description: String?) {
        failedBeforeStart = startReported && (url == nil || url == self.url) ? nil : url
        startReported = false
        isRefreshing = false
        // The text and the address first: the observers run when the phase changes, and the error page reads them then.
        // A second failure changes no phase, so the observers are told here.
        let replaced = phase == .failed && (failureDescription != description || (url != nil && url != self.url))
        failureDescription = description
        if let url { self.url = url }
        phase = .failed
        if replaced { notifyObservers() }
    }

    /**
     * The page was left: the state is idle again.
     */
    @objc public func pageLeft() {
        phase = .idle
        url = nil
        progress = 0
        failureDescription = nil
        isRefreshing = false
        startReported = false
        failedBeforeStart = nil
    }

    /**
     * The address changed without a new load (a fragment, a history step); nil keeps the old one.
     */
    @objc public func addressChanged(_ url: String?) {
        if let url { self.url = url }
    }

    /**
     * A pull to refresh started: the progress hides until the load ends.
     */
    @objc public func refreshStarted() {
        isRefreshing = true
        failedBeforeStart = nil
    }

    /**
     * The retry of a failed load started: the error page leaves at once.
     */
    @objc public func retryStarted() {
        phase = .loading
        progress = 0
        failureDescription = nil
        failedBeforeStart = nil
        startReported = false
    }
}

/**
 * Drives what a page shows while it loads, together: the address field (`CYLSearchBarView`: its text, its stop button, its
 * back and forward buttons), the progress (`CYLSearchLoadProgressHUD`, a bar along the top edge), the error page
 * (`CYLSearchLoadErrorPage`, with Retry) and pull to refresh (`CYLSearchView.setRefreshHandler(_:for:)`). The owner of the
 * page (a web view's container) reports the page's events: `pageStarted(_:)`, `progressChanged(_:)`, `pageFinished(_:)`,
 * `pageFailed(_:description:)`, `pageLeft()`, and `addressChanged(_:)` / `historyChanged(canGoBack:canGoForward:)` for the
 * field. The coordinator knows no web view class and sets no delegate: the owner stays the field's delegate, and reloads or
 * stops in `retryHandler`, `refreshHandler` and `searchBarViewStopButtonClicked(_:)`. Call every method on the main thread.
 */
@objc(CYLSearchPageLoadCoordinator)
public final class CYLSearchPageLoadCoordinator: NSObject {

    /**
     * The view around the page: the progress bar and the error page are added to it.
     */
    @objc public private(set) weak var container: UIView?

    /**
     * The view that scrolls the page (the web view's scroll view), for pull to refresh; nil for a page without it.
     */
    @objc public private(set) weak var scrollView: UIScrollView?

    /**
     * The address field, or nil: its text follows the page's address (not while the person edits it), its `isLoading` the
     * load, and `historyChanged(canGoBack:canGoForward:)` sets its `canGoBack` and `canGoForward`.
     */
    @objc public weak var searchBarView: CYLSearchBarView? {
        didSet {
            shownURL = nil
            render()
        }
    }

    /**
     * The state the views show: the phase, the address, the progress, the failure.
     */
    @objc public let state = CYLSearchPageLoadState()

    /**
     * The progress bar over `container` (the `.topBar` style of CYLTableViewPlaceHolder's HUD): change its look through its
     * `hud`.
     */
    @objc public let progressHUD: CYLSearchLoadProgressHUD

    /**
     * The error page, shown over `container` while the load failed (`CYLSearchLoadErrorPage.isShowing`).
     */
    @objc public let errorPage: CYLSearchLoadErrorPage

    /**
     * Called by the error page's Retry button and by `retry()`: load the failed address again here (a web view's `reload`).
     */
    @objc public var retryHandler: (() -> Void)?

    /**
     * Non-nil adds pull to refresh to `scrollView`, started by a drag that began at the top only, nil removes it. Called on
     * each pull: reload the page here; the indicator ends with `pageFinished(_:)`, `pageFailed(_:description:)` or
     * `pageLeft()`. No progress bar shows during a pull, which has its own indicator.
     */
    @objc public var refreshHandler: (() -> Void)? {
        didSet {
            guard let scrollView else { return }
            if refreshHandler == nil {
                CYLSearchView.setRefreshHandler(nil, for: scrollView)
            } else {
                CYLSearchView.setRefreshHandler({ [weak self] in self?.pulled() }, for: scrollView, triggerMode: .onEdge)
            }
        }
    }

    private var shownURL: String?

    /**
     * A coordinator for the page in `container`, with the scroll view of the page and the address field when it has them.
     */
    @objc public init(container: UIView, scrollView: UIScrollView? = nil, searchBarView: CYLSearchBarView? = nil) {
        self.container = container
        self.scrollView = scrollView
        self.searchBarView = searchBarView
        progressHUD = CYLSearchLoadProgressHUD(state: state, container: container)
        errorPage = CYLSearchLoadErrorPage(state: state, container: container)
        super.init()
        errorPage.retryHandler = { [weak self] in
            self?.render()
            self?.retryHandler?()
        }
        render()
    }

    deinit {
        progressHUD.stop()
        errorPage.stop()
        // The header's closure only holds `self` weakly: left on a scroll view that outlives the coordinator, a pull would spin
        // for ever. Only when this coordinator installed it (`refreshHandler`), never a header the app set up itself.
        if refreshHandler != nil, let scrollView {
            CYLSearchView.setRefreshHandler(nil, for: scrollView)
        }
    }

    /**
     * A page starts to load, a reload too (a web view's `didStartProvisionalNavigation`): the error page goes away, the field
     * shows `url` and its stop button, the progress bar starts. A start that follows a failure of the same address reported
     * before it keeps the error page.
     */
    @objc public func pageStarted(_ url: String?) {
        state.pageStarted(url)
        render()
    }

    /**
     * The load progress, 0 to 1 (a web view's `estimatedProgress`). Progress below 1 that arrives before `pageStarted(_:)`
     * starts the loading state too. Ignored while the error page shows.
     */
    @objc public func progressChanged(_ progress: Float) {
        state.progressChanged(progress)
        render()
    }

    /**
     * The load ended (a web view's `didFinish`): the progress bar and the refresh indicator end, the field shows its search
     * button again. After `pageFailed(_:description:)` the error page stays.
     */
    @objc public func pageFinished(_ url: String?) {
        state.pageFinished(url)
        render()
    }

    /**
     * The page could not be loaded (a web view's `didFail` or `didFailProvisionalNavigation` for the main frame): the error
     * page covers `container` with `description`; its Retry button calls `retry()`'s steps.
     */
    @objc public func pageFailed(_ url: String?, description: String?) {
        state.pageFailed(url, description: description)
        render()
    }

    /**
     * The page is gone and nothing loads (the web view is released or hidden): the progress bar, the error page and the
     * refresh indicator go away and the field leaves its loading state. The field keeps its text.
     */
    @objc public func pageLeft() {
        state.pageLeft()
        render()
    }

    /**
     * The address of the page changed without a new load being reported (a redirect, Back, a change of the fragment): the field
     * shows it, unless the person is editing.
     */
    @objc public func addressChanged(_ url: String?) {
        state.addressChanged(url)
        render()
    }

    /**
     * Whether the page can go back and forward in its history (a web view's `canGoBack` and `canGoForward`): enables the
     * field's back and forward buttons (`showsBackForwardButtons`).
     */
    @objc public func historyChanged(canGoBack: Bool, canGoForward: Bool) {
        guard let bar = searchBarView else { return }
        bar.canGoBack = canGoBack
        bar.canGoForward = canGoForward
    }

    /**
     * What the error page's Retry button does: the error page goes away, the loading state starts, `retryHandler` is called.
     */
    @objc public func retry() {
        state.retryStarted()
        render()
        retryHandler?()
    }

    /**
     * Shows the refresh indicator of `scrollView` and calls `refreshHandler`, like a pull. Nothing without `refreshHandler`.
     */
    @objc public func beginRefreshing() {
        if let scrollView { CYLSearchView.beginRefreshing(in: scrollView) }
    }

    private func pulled() {
        state.refreshStarted()
        render()
        refreshHandler?()
    }

    // Shows the state in the field and the refresh indicator; the progress bar and the error page follow the state themselves.
    private func render() {
        if let bar = searchBarView {
            bar.isLoading = state.isLoading
            // Only an address the field has not shown yet: between a submit and the start of its page the state still holds the
            // old address, and the text the owner put into the field stays.
            if let url = state.url, url != shownURL, !bar.textField.isFirstResponder {
                shownURL = url
                bar.text = url
            }
        }
        if let scrollView, !state.isRefreshing, CYLSearchView.isRefreshing(in: scrollView) {
            CYLSearchView.endRefreshing(in: scrollView)
        }
    }
}
