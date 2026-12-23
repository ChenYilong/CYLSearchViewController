//
//  CYLTabBarController+CYLBottomSearchBar.swift
//  CYLSearchViewController
//
//  The default room of a BottomSearchBar above a CYLTabBarController (docs/bottom-search-bar.md, "Room for the tab bar").
//

import CYLTabBarController
#if canImport(CYLUtilsKit)
import CYLUtilsKit
#elseif canImport(CYLUtils)
import CYLUtils
#endif
import UIKit

/**
 * Liquid glass floats 21 pt inside the screen, so the bar takes the same side margin and a 21 pt gap above it; the raised
 * plus button may overlap the bar. The flat bar keeps 16 / 12. A subclass overrides the methods to change the room.
 */
extension CYLTabBarController: CYLSearchBottomBarGeometry {

    // Measured on iOS 26.5 and 27.2 (iPhone 17): the platter's inset. Neither UIKit nor CYLTabBarController has an API
    // for it.
    private static let glassMargin: CGFloat = 21

    // The floating glass tab bar, while it is on screen under `view`; nil for the flat design (the system bar is hidden) and
    // without liquid glass.
    private func glassTabBar(under view: UIView) -> UITabBar? {
        guard CYLUtils.isLiquidGlassActive(), !tabBar.isHidden, tabBar.window != nil,
              // At the bottom of `view`: a tab bar shown at the top covers nothing there.
              case let top = tabBar.convert(tabBar.bounds, to: view).minY, top > view.bounds.midY, top < view.bounds.maxY else {
            return nil
        }
        return tabBar
    }

    /**
     * The gap above the tab bar: 21 pt in liquid glass, else 16.
     */
    @objc open func bottomBarRestingGap(in view: UIView) -> CGFloat {
        glassTabBar(under: view) == nil ? 16 : Self.glassMargin
    }

    /**
     * The side margin: 21 pt in liquid glass, else 12.
     */
    @objc open func bottomBarSideInset(in view: UIView) -> CGFloat {
        glassTabBar(under: view) == nil ? 12 : Self.glassMargin
    }

    /**
     * The height of the floating glass tab bar, else 0.
     */
    @objc open func bottomBarCoveredHeight(in view: UIView) -> CGFloat {
        guard let tabBar = glassTabBar(under: view) else { return 0 }
        return view.bounds.maxY - tabBar.convert(tabBar.bounds, to: view).minY
    }
}
