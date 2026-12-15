//
//  CYLSearchPageLifecycle.swift
//  CYLSearchViewController
//
//  The per-page teardown of a web page, through CYLDeallocBlockExecutor, which this library re-exports so that an app (CYLWeb)
//  that names only CYLSearch can use it.
//

import UIKit
@_exported import CYLDeallocBlockExecutor

/**
 * Runs a teardown when a page object (a web view, a page view controller) deallocates: remove its KVO observers, script
 * handlers and refresh handler there. The teardown must not capture the page itself.
 */
@objc(CYLSearchPageLifecycle)
public final class CYLSearchPageLifecycle: NSObject {

    /**
     * Calls `teardown` once, on the thread the page deallocates on; returns the identifier for `cancelTeardown(_:identifier:)`.
     */
    @discardableResult
    @objc public static func onPageDealloc(_ page: NSObject, teardown: @escaping () -> Void) -> UInt {
        page.cylWillDealloc { _, _, _ in teardown() }
    }

    /**
     * Cancels a teardown that `onPageDealloc(_:teardown:)` returned the identifier of; false when it already ran.
     */
    @discardableResult
    @objc public static func cancelTeardown(_ page: NSObject, identifier: UInt) -> Bool {
        page.cylCancelDeallocCallback(identifier: identifier)
    }
}
