//
//  CYLSearchBarView+CYLBottomSearchBar.swift
//  CYLSearchViewController
//
//  The BottomSearchBar style's public API, in the optional component that brings CYLTabBarController (docs/bottom-search-bar.md):
//  the SwiftPM product `CYLBottomSearchBar`, the pod's `BottomBar` subspec.
//

#if SWIFT_PACKAGE
@_spi(CYLBottomBar) import CYLSearchViewController
#endif
import UIKit

/**
 * The room a BottomSearchBar leaves around itself. The bar asks its view controller, else that controller's tab bar
 * controller, at every layout; `CYLTabBarController` answers by default.
 */
@MainActor
@objc public protocol CYLSearchBottomBarGeometry {
    /**
     * The gap between the bar at rest and what covers the bottom of `view`, in points; 16 without this protocol.
     * Over the keyboard the bar keeps 8.
     */
    func bottomBarRestingGap(in view: UIView) -> CGFloat
    /**
     * The margin between the bar's controls and the left and right safe area edges, in points; 12 without this protocol.
     * It replaces the bar's left and right `contentInsets`.
     */
    func bottomBarSideInset(in view: UIView) -> CGFloat
    /**
     * The height from the bottom of `view` that is covered, such as by a floating tab bar.
     * The bar rests above the larger of this and the bottom safe area; 0 leaves the safe area alone to decide.
     */
    func bottomBarCoveredHeight(in view: UIView) -> CGFloat
}

extension CYLSearchBarView {

    /**
     * A search bar of the BottomSearchBar style: a 44 pt capsule with a magnifier that floats at the bottom of a page, above
     * the tab bar, and rides on the keyboard. Set `navigationImage`, `navigationAccessibilityLabel` and `navigationHandler` for a round button before the field
     * (none by default); while searching it gives way to a round close button after the field. Place it with
     * `installAtBottom(of:scrollView:)`.
     */
    @objc(bottomSearchBarWithPlaceholder:)
    public static func bottomSearchBar(placeholder: String?) -> CYLSearchBarView {
        makeBottomBarStyle(placeholder: placeholder)
    }

    /**
     * The color of the fade behind a BottomSearchBar, the page's background (`systemBackground` by default); nil draws none.
     * Other bars ignore it.
     */
    @objc public var bottomFadeColor: UIColor? {
        get { bottomBarFadeColor }
        set { bottomBarFadeColor = newValue }
    }

    /**
     * Puts a BottomSearchBar at the bottom of the view controller's view, above the tab bar (16 pt, 21 pt in liquid glass) or
     * the home indicator, and 8 pt above the keyboard, following show, hide and interactive dismissal.
     * `scrollView` gets a bottom content inset so the last row stays reachable. See `CYLSearchBottomBarGeometry`.
     * The bar follows `tabBar.isHidden`; call `setNeedsLayout()` on it after showing a toolbar over a hidden tab bar,
     * or hiding or showing an outer tab bar.
     */
    @objc(installAtBottomOfViewController:scrollView:)
    public func installAtBottom(of viewController: UIViewController, scrollView: UIScrollView?) {
        dockAtBottom(of: viewController, scrollView: scrollView) { [weak viewController] view in
            guard let geometry = (viewController as? CYLSearchBottomBarGeometry)
                    ?? (viewController?.tabBarController as? CYLSearchBottomBarGeometry) else { return nil }
            return CYLSearchBottomBarRoom(restingGap: geometry.bottomBarRestingGap(in: view),
                                          sideInset: geometry.bottomBarSideInset(in: view),
                                          coveredHeight: geometry.bottomBarCoveredHeight(in: view))
        }
    }
}
