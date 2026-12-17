//
//  CYLSearchPageLoadState.swift
//  CYLSearchViewController
//
//  The state machine of a page load, ported from the Android core (`CYLSearchPageLoadState.kt`). No view: a container feeds
//  it the events of a page (a `WKWebView` navigation delegate and its `estimatedProgress`) and shows what it says. The
//  coordinator that drives the field, the progress HUD, the error page and pull to refresh is not ported yet
//  (docs/web-view-support.md). Foundation only.
//

import Foundation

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
     * Calls `handler`, on the thread of the event, after `phase` or `progress` changed. Any number of observers (the search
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
        failureDescription = description
        if let url { self.url = url }
        phase = .failed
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
