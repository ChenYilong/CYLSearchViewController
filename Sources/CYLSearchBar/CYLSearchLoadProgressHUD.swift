//
//  CYLSearchLoadProgressHUD.swift
//  CYLSearchViewController
//
//  The URL load progress bar of a page: CYLTableViewPlaceHolder's HUD in its `.topBar` style along the top edge of the
//  container that wraps the web page, driven by a `CYLSearchPageLoadState`.
//

import UIKit
import CYLTableViewPlaceHolder

/**
 * Shows the load of a page as a thin bar along the top edge of `container` (the view that wraps the web page): it fills with
 * the state's progress while a page loads and ends when the page finishes, fails or is left. It follows the state as one
 * observer, next to the search icon of `CYLSearchBarView.bindLoadState(_:)`.
 */
@objc(CYLSearchLoadProgressHUD)
public final class CYLSearchLoadProgressHUD: NSObject {

    /**
     * The HUD that draws the bar (`progressStyle` is `.topBar`): set its `foregroundColor` or `topBarHeight` to restyle it.
     */
    @objc public let hud: CYLPlaceholderHUD

    private weak var state: CYLSearchPageLoadState?
    private var token: NSObject?

    /**
     * A bar in `container` that follows `state` until `stop()` or until this object goes.
     */
    @objc public init(state: CYLSearchPageLoadState, container: UIView) {
        hud = CYLPlaceholderHUD(containerView: container)
        hud.progressStyle = .topBar
        self.state = state
        super.init()
        token = state.addChangeObserver { [weak self] state in self?.follow(state) }
        follow(state)
    }

    // A page that loads shows the bar at its progress; every other phase (finished, failed, left) lets it end.
    private func follow(_ state: CYLSearchPageLoadState) {
        if state.phase == .loading && !state.isRefreshing {
            hud.show(progress: CGFloat(state.progress))
        } else {
            hud.dismiss()
        }
    }

    /**
     * Stops following the state and ends the bar.
     */
    @objc public func stop() {
        if let state, let token { state.removeChangeObserver(token) }
        token = nil
        hud.dismiss()
    }

    deinit {
        if let state, let token { state.removeChangeObserver(token) }
    }
}
