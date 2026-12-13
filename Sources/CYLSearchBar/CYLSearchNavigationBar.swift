//
//  CYLSearchNavigationBar.swift
//  CYLSearchViewController
//
//  The search bar in a navigation bar, always: `CYLSearchBarView.embedInNavigationBar(of:)` puts the bar into the
//  navigation bar of a view controller, and creates one, a `CYLSearchNavigationBar`, when the view controller has none
//  (docs/animated-icon-component.md, "Refresh, hot data and navigation bar contract", part C).
//

import UIKit

/**
 * A navigation bar the core creates for a view controller that has none, holding the search bar as its title view,
 * attached to the top edge so its background reaches under the status bar.
 */
@objc(CYLSearchNavigationBar)
public final class CYLSearchNavigationBar: UINavigationBar, UINavigationBarDelegate {

    /**
     * The height of a navigation bar below the status bar, 44 pt.
     */
    @objc public static let standardHeight: CGFloat = 44

    override public init(frame: CGRect) {
        super.init(frame: frame)
        delegate = self
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    /**
     * Called when the back button is tapped (a bar made with `showsBackButton`); the bar itself never pops, the host
     * decides (a Flutter route pops, a React Native screen closes).
     */
    @objc public var backHandler: (() -> Void)?

    /**
     * A navigation bar holding `searchBar` as its title view, with the bar set up for it (36 pt field, no side inset of
     * its own, `isEmbeddedInNavigationBar`). The bridges use it as the content of their native view.
     */
    @objc(navigationBarHoldingSearchBar:)
    public static func holding(_ searchBar: CYLSearchBarView) -> CYLSearchNavigationBar {
        holding(searchBar, showsBackButton: false)
    }

    /**
     * As `holding(_:)`, and with `showsBackButton` the bar has the back button of a second-level page on its leading
     * side (a root item titled "Back" below the item of the search bar); the search bar takes the width that is left.
     * A tap on it calls `backHandler`.
     */
    @objc(navigationBarHoldingSearchBar:showsBackButton:)
    public static func holding(_ searchBar: CYLSearchBarView, showsBackButton: Bool) -> CYLSearchNavigationBar {
        searchBar.removeFromSuperview()
        searchBar.fieldHeight = 36
        searchBar.contentInsets = UIEdgeInsets(top: 4, left: 0, bottom: 4, right: 0)
        searchBar.isEmbeddedInNavigationBar = true
        let navigationBar = CYLSearchNavigationBar()
        let item = UINavigationItem()
        item.titleView = searchBar
        if showsBackButton {
            let root = UINavigationItem(title: CYLSearchResources.localizedString(forKey: "navigationBar.back"))
            navigationBar.items = [root, item]
        } else {
            navigationBar.items = [item]
        }
        return navigationBar
    }

    /**
     * The back button was tapped: the host's `backHandler` runs, the bar keeps its items.
     */
    public func navigationBar(_ navigationBar: UINavigationBar, shouldPop item: UINavigationItem) -> Bool {
        backHandler?()
        return false
    }

    /**
     * Attached to the top edge: the background extends under the status bar.
     */
    public func position(for bar: any UIBarPositioning) -> UIBarPosition {
        .topAttached
    }
}

extension CYLSearchBarView {

    /**
     * Puts this bar into the navigation bar of `viewController` and returns that navigation bar; a navigation bar always
     * exists afterwards. With a `navigationController` the bar becomes the `navigationItem`'s title view and the
     * controller's own navigation bar is returned. Without one the core creates a `CYLSearchNavigationBar` at the top of
     * the view controller's view, raises the view controller's top safe area by its height (so content laid out under
     * `safeAreaLayoutGuide.topAnchor` never sits under it) and returns it. The field becomes 36 pt high with no side inset
     * of its own (the navigation bar's 16 pt margin is the inset that lines it up with the tag lists), which fits the
     * 44 pt bar.
     */
    @objc(embedInNavigationBarOfViewController:)
    @discardableResult
    public func embedInNavigationBar(of viewController: UIViewController) -> UINavigationBar {
        if let navigationController = viewController.navigationController {
            // Already there, by an earlier call or by default.
            if viewController.navigationItem.titleView === self { return navigationController.navigationBar }
            removeFromSuperview()
            fieldHeight = 36
            contentInsets = UIEdgeInsets(top: 4, left: 0, bottom: 4, right: 0)
            isEmbeddedInNavigationBar = true
            viewController.navigationItem.titleView = self
            return navigationController.navigationBar
        }
        viewController.loadViewIfNeeded()
        // A second call returns the bar the core created: one bar, one raised inset.
        if let existing = viewController.view.subviews.compactMap({ $0 as? CYLSearchNavigationBar })
            .first(where: { $0.items?.contains { $0.titleView === self } == true }) {
            return existing
        }
        let height = CYLSearchNavigationBar.standardHeight
        let navigationBar = CYLSearchNavigationBar.holding(self)
        navigationBar.translatesAutoresizingMaskIntoConstraints = false
        let view = viewController.view!
        view.addSubview(navigationBar)
        viewController.additionalSafeAreaInsets.top += height
        NSLayoutConstraint.activate([
            // The guide includes the raised inset: the bar starts where the safe area started before.
            navigationBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: -height),
            navigationBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            navigationBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            navigationBar.heightAnchor.constraint(equalToConstant: height),
        ])
        return navigationBar
    }
}

extension CYLSearchBarView {

    // A table header and a multi search field are part of the content; the core's own bars are not the integrator's to place.
    var isPageSearchBar: Bool {
        embedsInNavigationBar && !isEmbeddedInNavigationBar && !isPlacedByCore && !usedAsTableHeaderView && mode != .multiple
    }

    func embedByDefault() {
        guard window != nil, isPageSearchBar, let host = superview else { return }
        // The custom view of a bar button item is in a navigation bar already: nothing to move or report.
        guard !sequence(first: host, next: \.superview).contains(where: { $0 is UINavigationBar }) else { return }
        // Only a direct subview of a view controller's view is moved: a bar in a container belongs to that layout.
        guard !isOwnedBySearchController, !(host is UIScrollView), let viewController = host.next as? UIViewController else {
            return reportNavigationBarPlacement("is not in a navigation bar")
        }
        // A child view controller's navigation item is not the one on screen.
        let parent = viewController.parent
        guard parent == nil || parent is UINavigationController
                || (parent is UITabBarController && viewController.navigationController == nil) else {
            return reportNavigationBarPlacement("not moved: its view controller is a child of \(type(of: parent!))")
        }
        if let navigationController = viewController.navigationController {
            guard !navigationController.isNavigationBarHidden else {
                return reportNavigationBarPlacement("not moved: the navigation bar is hidden")
            }
            guard viewController.navigationItem.titleView == nil else {
                return reportNavigationBarPlacement("not moved: navigationItem.titleView is already set")
            }
        }
        let anchored = constraintsOfSiblings(in: host)
        // A size meant for the page (a 52 pt field) does not fit a 44 pt navigation bar; the bar's own size rules there.
        NSLayoutConstraint.deactivate(constraints.filter {
            type(of: $0) == NSLayoutConstraint.self && $0.firstItem === self && $0.secondItem == nil
                && ($0.firstAttribute == .height || $0.firstAttribute == .width)
        })
        embedInNavigationBar(of: viewController)
        // The content that was laid out against this bar now starts at the top of the safe area, which is below it.
        NSLayoutConstraint.activate(anchored.map { constraint in
            constraint.replacing(self, with: host.safeAreaLayoutGuide)
        })
        reportNavigationBarPlacement("moved into the navigation bar by default", from: host)
    }

    // The constraints of `host` that put the top of another view against this bar; removing the bar drops them.
    private func constraintsOfSiblings(in host: UIView) -> [NSLayoutConstraint] {
        host.constraints.filter { constraint in
            guard constraint.isActive, constraint.firstItem === self || constraint.secondItem === self else { return false }
            let isFirst = constraint.firstItem === self
            let other = isFirst ? constraint.secondItem : constraint.firstItem
            let otherAttribute = isFirst ? constraint.secondAttribute : constraint.firstAttribute
            return other != nil && other !== host && other !== host.safeAreaLayoutGuide && otherAttribute == .top
        }
    }

    private func reportNavigationBarPlacement(_ outcome: String, from container: UIView? = nil) {
        #if DEBUG
        guard embedsInNavigationBarChoice == nil, !reportedNavigationBarPlacement else { return }
        reportedNavigationBarPlacement = true
        // The bar of a search controller is placed by the controller.
        let place = isOwnedBySearchController ? "install(in:) of its CYLSearchController" : "embedInNavigationBar(of:)"
        NSLog("[CYLSearch] CYLSearchBarView in %@ %@. Call %@ to place it, or set "
              + "embedsInNavigationBar = false to keep it where it is.",
              (container ?? superview).map { String(describing: type(of: $0)) } ?? "no superview", outcome, place)
        #endif
    }
}

private extension NSLayoutConstraint {

    // The same constraint with `view` replaced by the top edge of `guide`.
    func replacing(_ view: UIView, with guide: UILayoutGuide) -> NSLayoutConstraint {
        let isFirst = firstItem === view
        let replaced = NSLayoutConstraint(
            item: isFirst ? guide : firstItem as Any, attribute: isFirst ? .top : firstAttribute, relatedBy: relation,
            toItem: isFirst ? secondItem : guide, attribute: isFirst ? secondAttribute : .top,
            multiplier: multiplier, constant: constant)
        replaced.priority = priority
        replaced.identifier = identifier
        return replaced
    }
}

extension CYLSearchBarView {

    /**
     * The look of the input box of a navigation bar, the one every screen uses and the look of a new bar: a bordered capsule (`.bordered`, corner
     * radius 18) with a soft shadow, an opaque white (light) or black (dark) fill, no magnifier, 16 pt text that scales with Dynamic Type. The border, the divider
     * and the items (a camera, a search button) adapt to light and dark mode as in the core's bar. Call it before
     * `addItem(_:)` and `embedInNavigationBar(of:)`; items, text and delegate stay the caller's.
     */
    @objc(applyNavigationFieldStyle)
    public func applyNavigationFieldStyle() {
        searchIcon = nil
        searchBarStyle = .bordered
        // Also on a bar that is already bordered, whose outline the caller may have changed.
        applySearchBarStyle()
        fieldCornerRadius = 18
        fieldShadowOpacity = 0.06
        // An opaque fill in both modes (white, black) on any page: a sheet's elevated trait or a gradient never shows through.
        fieldBackgroundColor = UIColor { $0.userInterfaceStyle == .dark ? .black : .white }
        font = UIFontMetrics(forTextStyle: .body).scaledFont(for: .systemFont(ofSize: 16))
    }
}

/**
 * The looks of a search bar the core ships, one per tab of the example (`CYLSearchBarView.applyPreset(_:)`); the same names on
 * every platform.
 */
@objc(CYLSearchBarPreset)
public enum CYLSearchBarPreset: Int {
    /**
     * The navigation field, the Discover look (bordered capsule radius 18, soft shadow, no magnifier, opaque fill).
     */
    case navigationField = 0
    /**
     * A borderless full capsule with a magnifier.
     */
    case pill = 1
    /**
     * A borderless rounded rectangle (radius 10) with a magnifier.
     */
    case rounded = 2
    /**
     * A bordered rounded rectangle (radius 8) with a magnifier.
     */
    case outlined = 3
    /**
     * A bordered full capsule with a magnifier, a soft shadow and a centered placeholder.
     */
    case centeredCapsule = 4
}

extension CYLSearchBarView {

    /**
     * Applies one of the core's looks. Every preset starts from the plain look, so applying another one replaces the first.
     * Call it before `addItem(_:)` and `embedInNavigationBar(of:)`.
     */
    @objc(applyPreset:)
    public func applyPreset(_ preset: CYLSearchBarPreset) {
        resetFieldLook()
        switch preset {
        case .navigationField:
            applyNavigationFieldStyle()
        case .pill:
            break
        case .rounded:
            fieldCornerRadius = 10
        case .outlined:
            searchBarStyle = .bordered
            fieldCornerRadius = 8
        case .centeredCapsule:
            searchBarStyle = .bordered
            fieldShadowOpacity = 0.06
            centersPlaceholder = true
        }
    }
}
