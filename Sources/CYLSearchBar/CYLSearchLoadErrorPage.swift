//
//  CYLSearchLoadErrorPage.swift
//  CYLSearchViewController
//
//  The error page of a page that failed to load: CYLTableViewPlaceHolder's retry scenario over the container that wraps
//  the web page, driven by a `CYLSearchPageLoadState`, like Android's `pageFailed` plus `retryHandler`.
//

import UIKit
import CYLTableViewPlaceHolder

/**
 * Covers `container` (the view that wraps the web page) with a CYLTableViewPlaceHolder scenario while the state has failed
 * (`CYLSearchPageLoadState.showsFailure`) and removes it when a load starts again or the page is left. Its Retry action calls
 * `CYLSearchPageLoadState.retryStarted()` (the page leaves at once) and then `retryHandler`, where the app reloads.
 */
@objc(CYLSearchLoadErrorPage)
public final class CYLSearchLoadErrorPage: NSObject {

    /**
     * Called after the Retry action started the retry; the app reloads the page here.
     */
    @objc public var retryHandler: (() -> Void)?

    /**
     * The scenario shown for a failed load: a message with a Retry button by default, and the state's `failureDescription`
     * as a hint above the button when there is one. Set it before the failure.
     */
    @objc public var scenario: CYLPlaceholderScenario = .retryButton

    /**
     * Whether the error page shows now.
     */
    @objc public private(set) var isShowing = false

    private weak var state: CYLSearchPageLoadState?
    private var shownDescription: String?
    private weak var container: UIView?
    private var token: NSObject?
    private var pageView: UIView?

    /**
     * An error page in `container` that follows `state` until `stop()` or until this object goes.
     */
    @objc public init(state: CYLSearchPageLoadState, container: UIView) {
        self.state = state
        self.container = container
        super.init()
        token = state.addChangeObserver { [weak self] state in self?.follow(state) }
        follow(state)
    }

    private func follow(_ state: CYLSearchPageLoadState) {
        if state.showsFailure {
            // A second failure: the page is built again with its text.
            if isShowing, state.failureDescription != shownDescription { hide() }
            show()
        } else {
            hide()
        }
    }

    private func show() {
        guard !isShowing, let container else { return }
        var components = CYLPlaceholderScenarioCatalog.components(for: scenario)
        shownDescription = state?.failureDescription
        // The state's own text (the error the web view reported) goes before the last component, the Retry button.
        if let text = state?.failureDescription, !text.isEmpty, !components.isEmpty {
            components.insert(CYLPlaceholderComponent.hint(text: text), at: components.count - 1)
        }
        let page = CYLPlaceholderStackView(components: components, actions: [
            .retry: { [weak self] _, _ in self?.retry() },
        ])
        let backdrop = UIView()
        backdrop.backgroundColor = .systemBackground
        backdrop.accessibilityIdentifier = "CYLSearchLoadErrorPage"
        backdrop.translatesAutoresizingMaskIntoConstraints = false
        page.translatesAutoresizingMaskIntoConstraints = false
        backdrop.addSubview(page)
        container.addSubview(backdrop)
        NSLayoutConstraint.activate([
            backdrop.topAnchor.constraint(equalTo: container.topAnchor),
            backdrop.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            backdrop.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            backdrop.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            page.centerXAnchor.constraint(equalTo: backdrop.centerXAnchor),
            page.centerYAnchor.constraint(equalTo: backdrop.centerYAnchor),
            page.leadingAnchor.constraint(greaterThanOrEqualTo: backdrop.leadingAnchor, constant: 24),
            page.trailingAnchor.constraint(lessThanOrEqualTo: backdrop.trailingAnchor, constant: -24),
        ])
        pageView = backdrop
        isShowing = true
    }

    private func hide() {
        pageView?.removeFromSuperview()
        pageView = nil
        isShowing = false
    }

    private func retry() {
        state?.retryStarted()
        retryHandler?()
    }

    /**
     * Stops following the state and removes the error page.
     */
    @objc public func stop() {
        if let state, let token { state.removeChangeObserver(token) }
        token = nil
        hide()
    }

    deinit {
        if let state, let token { state.removeChangeObserver(token) }
    }
}
