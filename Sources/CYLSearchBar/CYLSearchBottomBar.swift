//
//  CYLSearchBottomBar.swift
//  CYLSearchViewController
//
//  The BottomSearchBar style of `CYLSearchBarView` (docs/bottom-search-bar.md): the bar floats above the tab bar and rides on
//  the keyboard. Its public API is in Sources/CYLBottomSearchBar. The design follows Orca's BottomSearchBar (MIT), written anew in UIKit.
//

import UIKit

/**
 * The room a docked bar leaves around itself, asked at every layout. The optional `CYLBottomSearchBar` component supplies it
 * from the host's `CYLSearchBottomBarGeometry`.
 */
@_spi(CYLBottomBar) public struct CYLSearchBottomBarRoom {

    let restingGap: CGFloat
    let sideInset: CGFloat
    let coveredHeight: CGFloat

    /**
     * The three values, in points.
     */
    public init(restingGap: CGFloat, sideInset: CGFloat, coveredHeight: CGFloat) {
        self.restingGap = restingGap
        self.sideInset = sideInset
        self.coveredHeight = coveredHeight
    }
}

extension CYLSearchBarView {

    // The BottomSearchBar style's internals. The public API is the optional `CYLBottomSearchBar` component's (its SwiftPM
    // product, the pod's `BottomBar` subspec).

    /**
     * A bar of the BottomSearchBar style, not yet placed; `bottomSearchBar(placeholder:)` is the public factory.
     */
    @_spi(CYLBottomBar) public static func makeBottomBarStyle(placeholder: String?) -> CYLSearchBarView {
        let bar = CYLSearchBarView(frame: .zero)
        bar.bottomBar = CYLSearchBottomBar()
        bar.isPlacedByCore = true
        bar.placeholder = placeholder
        bar.showsSearchButton = false
        bar.searchBarStyle = .plain
        bar.searchIcon = CYLSearchResources.magnifierIcon
        bar.fieldHeight = CYLSearchBottomBar.controlSize
        bar.fieldShadowOpacity = 0
        bar.fieldBackgroundColor = CYLSearchBottomBar.fillColor
        bar.fieldBorderColor = CYLSearchBottomBar.borderColor
        bar.fieldBorderWidth = 1 / UIScreen.main.scale
        bar.contentInsets = UIEdgeInsets(top: 0, left: CYLSearchBottomBar.sideMargin, bottom: 0, right: CYLSearchBottomBar.sideMargin)
        // Around the 44 pt round button: flush with the side margin, and 8 pt from the field.
        bar.leadingViewMargins = UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 6)
        bar.navigationBackgroundColor = CYLSearchBottomBar.fillColor
        bar.cancelButtonStyle = .icon
        bar.clearsTextOnCancel = true
        bar.textField.clearButtonMode = .never
        bar.textStateChanged()
        return bar
    }

    /**
     * The color of the fade behind a BottomSearchBar, nil for none; `bottomFadeColor` is the public property.
     */
    @_spi(CYLBottomBar) public var bottomBarFadeColor: UIColor? {
        get { bottomBar?.fadeColor }
        set { bottomBar?.fadeColor = newValue; bottomBar?.layout(self) }
    }

    /**
     * Places a BottomSearchBar at the bottom of the view, asking `room` at every layout; see `installAtBottom(of:scrollView:)`.
     */
    @_spi(CYLBottomBar) public func dockAtBottom(of viewController: UIViewController, scrollView: UIScrollView?,
                                                 room: @escaping (UIView) -> CYLSearchBottomBarRoom?) {
        guard let bottomBar else {
            assertionFailure("installAtBottom(of:scrollView:) needs a bar made with bottomSearchBar(placeholder:)")
            return
        }
        viewController.loadViewIfNeeded()
        let view: UIView = viewController.view
        removeFromSuperview()
        view.addSubview(self)
        translatesAutoresizingMaskIntoConstraints = false
        // Above the rows a list adds later.
        layer.zPosition = 1
        bottomBar.host = view
        bottomBar.isDocked = true
        bottomBar.scrollView = scrollView
        bottomBar.room = room
        // Auto Layout moves the bar without laying it out, as with the keyboard: redraw the fade and the list's inset then too.
        bottomBar.positionObservation = layer.observe(\.position) { [weak self] _, _ in
            MainActor.assumeIsolated {
                if let self { self.bottomBar?.layout(self) }
            }
        }
        let bottom = bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor, constant: -CYLSearchBottomBar.restingGap)
        bottomBar.bottomConstraint = bottom
        // Used instead of the guide while that is turned. A scroll view's own bottom anchor is its content's.
        let visibleBottom = (view as? UIScrollView)?.frameLayoutGuide.bottomAnchor ?? view.bottomAnchor
        bottomBar.keyboardFrameConstraint = bottomAnchor.constraint(equalTo: visibleBottom)
        bottomBar.keyboard = CYLSearchKeyboardOverlap(host: { [weak view] in view }, changed: { [weak self] in
            self?.bottomBarKeyboardChanged()
        })
        bottomBar.keyboard?.settled = { [weak self] in self?.bottomBarKeyboardChanged() }
        NSLayoutConstraint.activate([
            leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            bottom,
        ])
        readBottomBarKeyboard()
    }

    // Installed, or brought to a window: what UIKit last reported holds. A keyboard already up then is read from the
    // guide, which during a pop still shows the popped page's keyboard.
    func readBottomBarKeyboard() {
        guard let bottomBar, bottomBar.isDocked, let view = superview, view === bottomBar.host, view.window != nil,
              let keyboard = bottomBar.keyboard else { return }
        view.layoutIfNeeded()
        // A guide first read while the keyboard is up can still say it is down (iOS 17.5), whether or not UIKit already
        // reported the keyboard: reloading the input views of the field that has the focus makes UIKit report it again.
        // The same for a guide already turned with nothing reported: only a report gives the frame to stand on.
        // Never while that field composes, which the reload would break.
        let knownDown = keyboard.hasReported && keyboard.dockedOverlap <= view.safeAreaInsets.bottom
        let turnedUnreported = !keyboard.hasReported && Self.isGuideTurned(in: view)
        if !knownDown, turnedUnreported || !Self.isKeyboard(over: view), let field = view.window.flatMap(Self.firstResponder(in:)),
           let input = field as? UITextInput, input.markedTextRange == nil {
            field.reloadInputViews()
            view.layoutIfNeeded()
        }
        bottomBar.isKeyboardUp = keyboard.hasReported ? keyboard.dockedOverlap > view.safeAreaInsets.bottom
                                                      : Self.isKeyboard(over: view)
        bottomBar.applyGeometry(self, in: view)
    }

    private static func isKeyboard(over view: UIView) -> Bool {
        view.keyboardLayoutGuide.layoutFrame.minY < view.bounds.maxY - view.safeAreaInsets.bottom - 0.5
    }

    static func isGuideTurned(in view: UIView) -> Bool {
        CYLSearchBottomBar.isTurned(guide: view.keyboardLayoutGuide.layoutFrame, hostWidth: view.bounds.width,
                                    windowWidth: view.window?.bounds.width)
    }

    private static func firstResponder(in view: UIView) -> UIView? {
        if view.isFirstResponder { return view }
        for subview in view.subviews {
            if let found = firstResponder(in: subview) { return found }
        }
        return nil
    }

    private func bottomBarKeyboardChanged() {
        guard let bottomBar, let host = superview, let keyboard = bottomBar.keyboard else { return }
        bottomBar.isKeyboardUp = keyboard.dockedOverlap > host.safeAreaInsets.bottom
        bottomBar.applyGeometry(self, in: host)
        // Posted inside the keyboard's animation: laying out here moves the bar with it.
        if window != nil { host.layoutIfNeeded() }
    }

    // The round button gives way to Close while the bar is searching: it has the focus or a query.
    func updateBottomBarSearching() {
        guard bottomBar != nil else { return }
        let searching = textField.isFirstResponder || !(textField.text ?? "").isEmpty
        // Only what the search hid comes back: a host's `showsLeadingView = false` stays.
        if searching ? showsLeadingView : bottomBar?.hidLeadingView == true {
            // The layout fades the round button (alpha), so it animates with the field taking or giving up its room.
            let apply = {
                self.showsLeadingView = !searching
                self.bottomBar?.hidLeadingView = searching
                self.layoutIfNeeded()
            }
            if window != nil {
                UIView.animate(withDuration: 0.25, animations: apply)
            } else {
                apply()
            }
        }
        if searching != showsCancelButton { setShowsCancelButton(searching, animated: window != nil) }
    }
}

// The state of a BottomSearchBar.
@MainActor
final class CYLSearchBottomBar {

    static let controlSize: CGFloat = 44
    static let sideMargin: CGFloat = 12
    static let restingGap: CGFloat = 16
    static let keyboardGap: CGFloat = 8
    static let fadeHeight: CGFloat = 36
    static let fillColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.149, alpha: 1) : UIColor(white: 0.961, alpha: 1) }
    static let borderColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.98, alpha: 0.09) : UIColor(white: 0.04, alpha: 0.11) }

    var fadeColor: UIColor? = .systemBackground
    var bottomConstraint: NSLayoutConstraint?
    // Active in place of `bottomConstraint` while `keyboardLayoutGuide` is turned under a docked keyboard.
    var keyboardFrameConstraint: NSLayoutConstraint?
    var keyboard: CYLSearchKeyboardOverlap?
    var isKeyboardUp = false
    var room: ((UIView) -> CYLSearchBottomBarRoom?)?
    // Whether a room set the side insets, to give the style's own back once it is gone.
    private var hasRoomSides = false
    var positionObservation: NSKeyValueObservation?
    // UIKit lays nothing out when `tabBar.isHidden` changes.
    private var tabBarObservation: NSKeyValueObservation?
    private weak var observedTabBar: UITabBar?
    // The view the bar was placed in; in any other the bar is not docked.
    weak var host: UIView?
    var isDocked = false
    var hidLeadingView = false
    weak var scrollView: UIScrollView? {
        didSet {
            guard scrollView !== oldValue else { return }
            oldValue?.contentInset.bottom -= addedInset
            oldValue?.verticalScrollIndicatorInsets.bottom -= addedInset
            addedInset = 0
        }
    }
    private var addedInset: CGFloat = 0
    // Whether something covers the bottom of the page under the resting bar, as a floating tab bar does, and the gap to it.
    private var isOverCover = false
    private var namesCover = false
    private var coverGap = CYLSearchBottomBar.restingGap
    // The fade's opaque part, in the bar's coordinates: taps there are the bar's. Nil without a fade.
    private(set) var opaqueRect: CGRect?
    private let fade = CAGradientLayer()

    // Draws the fade and insets the list, after the bar moved or changed size.
    func layout(_ bar: CYLSearchBarView) {
        guard isDocked, let host = bar.superview, host === self.host else { return }
        applyGeometry(bar, in: host)
        let frame = bar.frame
        guard frame.height > 0 else { return }
        if fade.superlayer !== bar.layer { bar.layer.insertSublayer(fade, at: 0) }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        // Clear at the top, the page's color from the bar's top edge on. Over a floating tab bar it ends at that bar's top,
        // so the rows show in the glass; else it reaches the bottom of the page, behind the keyboard too.
        let outer = namesCover ? nil : Self.outerTabBarTop(over: host, under: frame.maxY)
        let covered = outer ?? frame.maxY + coverGap
        let height = Self.fadeHeight + (isOverCover && !isKeyboardUp ? covered : host.bounds.maxY) - frame.minY
        fade.frame = CGRect(x: host.bounds.minX - frame.minX, y: -Self.fadeHeight, width: host.bounds.width, height: height)
        let color = fadeColor?.resolvedColor(with: bar.traitCollection)
        fade.colors = color.map { [$0.withAlphaComponent(0).cgColor, $0.cgColor] }
        fade.locations = [0, NSNumber(value: Double(Self.fadeHeight / height))]
        fade.isHidden = color == nil
        CATransaction.commit()
        opaqueRect = color == nil ? nil : CGRect(x: fade.frame.minX, y: 0, width: fade.frame.width, height: height - Self.fadeHeight)
        // The last row ends above the fade, not under it.
        insetScrollView(top: frame.minY - (color == nil ? 0 : Self.fadeHeight), in: host)
    }

    // Where the bar rests and how far it stands off the sides, asked anew each time: a tab bar hides, shrinks or changes style.
    func applyGeometry(_ bar: CYLSearchBarView, in host: UIView) {
        observeTabBar(over: host, for: bar)
        let room = room?(host)
        var constant = -Self.keyboardGap
        // A cover is what a host names, or what grows the page's safe area beyond the window's, as a tab bar does.
        let system = host.window.map { host.safeAreaInsets.bottom > $0.safeAreaInsets.bottom + 0.5 } ?? false
        namesCover = (room?.coveredHeight ?? 0) > 0
        isOverCover = namesCover || (system && !Self.keepsRoomForAHiddenTabBarOnly(host))
        coverGap = room?.restingGap ?? Self.restingGap
        if !isKeyboardUp {
            let covered = room?.coveredHeight ?? 0
            let gap = room?.restingGap ?? Self.restingGap
            constant = -(max(0, covered - host.safeAreaInsets.bottom) + gap)
        }
        // After a rotation with the keyboard up, iPadOS 26.5 (and, by a CI run, iOS 26.5 on iPhone) can leave the guide
        // turned by 90 degrees: the bar then stands on the keyboard frame UIKit reported, or rests on the host's own bottom
        // where no keyboard reaches it (a form sheet that moved above the keyboard).
        let overlap = keyboard?.dockedOverlap ?? 0
        let fromFrame = CYLSearchBarView.isGuideTurned(in: host)
        if fromFrame {
            constant = isKeyboardUp && overlap > host.safeAreaInsets.bottom
                ? -(overlap + Self.keyboardGap)
                : -(host.safeAreaInsets.bottom + max(0, (room?.coveredHeight ?? 0) - host.safeAreaInsets.bottom) + coverGap)
        }
        let used = fromFrame ? keyboardFrameConstraint : bottomConstraint
        let unused = fromFrame ? bottomConstraint : keyboardFrameConstraint
        if let used {
            if abs(used.constant - constant) > 0.1 { used.constant = constant }
            if !used.isActive {
                unused?.isActive = false
                used.isActive = true
            }
        }
        guard room != nil || hasRoomSides else { return }
        hasRoomSides = room != nil
        let side = room?.sideInset ?? Self.sideMargin
        if bar.contentInsets.left != side || bar.contentInsets.right != side {
            bar.contentInsets.left = side
            bar.contentInsets.right = side
        }
    }

    // The turned shape seen on iOS 26.5: the guide is as high as the window is wide, and not as wide as the host. A
    // narrower host (split view, sheet) or landscape insets alone leave the bar on the guide, as does an interactive drag.
    nonisolated static func isTurned(guide: CGRect, hostWidth: CGFloat, windowWidth: CGFloat?) -> Bool {
        guard let windowWidth else { return false }
        return abs(guide.height - windowWidth) <= 1 && abs(guide.width - hostWidth) > 0.5
    }

    // Under a hidden tab bar of its own, a visible outer one begins below the safe area line: the fade goes down to it.
    private static func outerTabBarTop(over host: UIView, under barBottom: CGFloat) -> CGFloat? {
        guard var page = host.next as? UIViewController, let inner = page.tabBarController, inner.tabBar.isHidden,
              page.additionalSafeAreaInsets.bottom <= 0 else { return nil }
        while let parent = page.parent {
            if parent.additionalSafeAreaInsets.bottom > 0 { return nil }
            if (parent as? UINavigationController)?.isToolbarHidden == false { return nil }
            if let tabs = parent as? UITabBarController, tabs !== inner, !tabs.tabBar.isHidden {
                // Not a tab bar at the top, as on an iPad, or one that left the window.
                let top = host.convert(tabs.tabBar.bounds, from: tabs.tabBar).minY
                return tabs.tabBar.window === host.window && top >= barBottom - 0.5 ? top : nil
            }
            page = parent
        }
        return nil
    }

    private func observeTabBar(over host: UIView, for bar: CYLSearchBarView) {
        let tabBar = (host.next as? UIViewController)?.tabBarController?.tabBar
        guard tabBar !== observedTabBar else { return }
        observedTabBar = tabBar
        tabBarObservation = tabBar?.layer.observe(\.isHidden) { [weak bar] _, _ in
            MainActor.assumeIsolated { bar?.setNeedsLayout() }
        }
    }

    // `tabBar.isHidden` alone leaves the safe area as it was: what stays free for that tab bar covers nothing. A
    // toolbar, an outer tab bar, or additional insets (as CYLTabBarController's flat design sets while it hides the
    // system bar), still do.
    private static func keepsRoomForAHiddenTabBarOnly(_ host: UIView) -> Bool {
        guard var page = host.next as? UIViewController,
              page.tabBarController?.tabBar.isHidden == true else { return false }
        while true {
            if page.additionalSafeAreaInsets.bottom > 0 { return false }
            if let tabs = page as? UITabBarController, !tabs.tabBar.isHidden { return false }
            if let navigation = page as? UINavigationController, !navigation.isToolbarHidden { return false }
            guard let parent = page.parent else { return true }
            page = parent
        }
    }

    private func insetScrollView(top: CGFloat, in host: UIView) {
        guard let scrollView, scrollView.window != nil else { return }
        let edge = scrollView === host ? top : scrollView.convert(CGPoint(x: 0, y: top), from: host).y
        let covered = scrollView.bounds.maxY - edge
        // What the system already insets (the tab bar, the home indicator).
        let system = scrollView.adjustedContentInset.bottom - scrollView.contentInset.bottom
        let inset = max(0, covered - system)
        guard abs(inset - addedInset) > 0.5 else { return }
        let change = inset - addedInset
        addedInset = inset
        scrollView.contentInset.bottom += change
        scrollView.verticalScrollIndicatorInsets.bottom += change
    }

    // The bar takes back what it added to the list and to itself.
    func detach(_ bar: CYLSearchBarView) {
        isDocked = false
        host = nil
        bar.layer.zPosition = 0
        fade.removeFromSuperlayer()
        if hasRoomSides {
            hasRoomSides = false
            bar.contentInsets.left = Self.sideMargin
            bar.contentInsets.right = Self.sideMargin
        }
        scrollView = nil
        keyboard = nil
        positionObservation = nil
        tabBarObservation = nil
        observedTabBar = nil
        bottomConstraint = nil
        keyboardFrameConstraint = nil
        room = nil
        isKeyboardUp = false
        opaqueRect = nil
    }
}
