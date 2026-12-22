//
//  CYLSearchBottomBar.swift
//  CYLSearchViewController
//
//  The BottomSearchBar style of `CYLSearchBarView` (docs/bottom-search-bar.md): the bar floats above the tab bar and rides on
//  the keyboard. The design follows Orca's BottomSearchBar (MIT), written anew in UIKit.
//

import UIKit

extension CYLSearchBarView {

    /**
     * A search bar of the BottomSearchBar style: a 44 pt capsule with a magnifier that floats at the bottom of a page, above
     * the tab bar, and rides on the keyboard. Set `navigationImage` and `navigationHandler` for a round button before the field
     * (none by default); while searching it gives way to a round close button after the field. Place it with
     * `installAtBottom(of:scrollView:)`.
     */
    @objc(bottomSearchBarWithPlaceholder:)
    public static func bottomSearchBar(placeholder: String?) -> CYLSearchBarView {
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
     * The color of the fade behind a BottomSearchBar, the page's background (`systemBackground` by default); nil draws none.
     * Other bars ignore it.
     */
    @objc public var bottomFadeColor: UIColor? {
        get { bottomBar?.fadeColor }
        set { bottomBar?.fadeColor = newValue; bottomBar?.layout(self) }
    }

    /**
     * Puts a BottomSearchBar at the bottom of the view controller's view: 16 pt above its bottom safe area (the tab bar, or the
     * home indicator while the tab bar is hidden) and 8 pt above the keyboard, following it through show, hide and interactive
     * dismissal. `scrollView`, the page's list, gets a bottom content inset so that the bar never hides its last row.
     */
    @objc(installAtBottomOfViewController:scrollView:)
    public func installAtBottom(of viewController: UIViewController, scrollView: UIScrollView?) {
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
        bottomBar.scrollView = scrollView
        // Auto Layout moves the bar without laying it out, as with the keyboard: redraw the fade and the list's inset then too.
        bottomBar.positionObservation = layer.observe(\.position) { [weak self] _, _ in
            MainActor.assumeIsolated {
                if let self { self.bottomBar?.layout(self) }
            }
        }
        let bottom = bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor, constant: -CYLSearchBottomBar.restingGap)
        bottomBar.bottomConstraint = bottom
        bottomBar.keyboard = CYLSearchKeyboardOverlap(host: { [weak view] in view }, changed: { [weak self] in
            self?.bottomBarKeyboardChanged()
        })
        NSLayoutConstraint.activate([
            leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            bottom,
        ])
    }

    private func bottomBarKeyboardChanged() {
        guard let bottomBar, let host = superview, let keyboard = bottomBar.keyboard else { return }
        let isUp = keyboard.overlap > host.safeAreaInsets.bottom
        bottomBar.bottomConstraint?.constant = -(isUp ? CYLSearchBottomBar.keyboardGap : CYLSearchBottomBar.restingGap)
        // Posted inside the keyboard's animation: laying out here moves the bar with it.
        if window != nil { host.layoutIfNeeded() }
    }

    // The round button gives way to Close while the bar is searching: it has the focus or a query.
    func updateBottomBarSearching() {
        guard bottomBar != nil else { return }
        let searching = textField.isFirstResponder || !(textField.text ?? "").isEmpty
        if searching == showsLeadingView {
            // The layout fades the round button (alpha), so it animates with the field taking or giving up its room.
            let apply = {
                self.showsLeadingView = !searching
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
    var keyboard: CYLSearchKeyboardOverlap?
    var positionObservation: NSKeyValueObservation?
    weak var scrollView: UIScrollView? {
        didSet {
            guard scrollView !== oldValue else { return }
            oldValue?.contentInset.bottom -= addedInset
            oldValue?.verticalScrollIndicatorInsets.bottom -= addedInset
            addedInset = 0
        }
    }
    private var addedInset: CGFloat = 0
    private let fade = CAGradientLayer()

    // Draws the fade and insets the list, after the bar moved or changed size.
    func layout(_ bar: CYLSearchBarView) {
        guard let host = bar.superview else { return }
        let frame = bar.frame
        guard frame.height > 0 else { return }
        if fade.superlayer !== bar.layer { bar.layer.insertSublayer(fade, at: 0) }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        // From above the bar down to the keyboard or the tab bar: clear at the top, the page's color from the bar's top edge on.
        let height = Self.fadeHeight + frame.height - (bottomConstraint?.constant ?? 0)
        fade.frame = CGRect(x: host.bounds.minX - frame.minX, y: -Self.fadeHeight, width: host.bounds.width, height: height)
        let color = fadeColor?.resolvedColor(with: bar.traitCollection)
        fade.colors = color.map { [$0.withAlphaComponent(0).cgColor, $0.cgColor] }
        fade.locations = [0, NSNumber(value: Double(Self.fadeHeight / height))]
        fade.isHidden = color == nil
        CATransaction.commit()
        insetScrollView(barTop: frame.minY, in: host)
    }

    private func insetScrollView(barTop: CGFloat, in host: UIView) {
        guard let scrollView, scrollView.window != nil else { return }
        let top = scrollView === host ? barTop : scrollView.convert(CGPoint(x: 0, y: barTop), from: host).y
        let covered = scrollView.bounds.maxY - top
        // What the system already insets (the tab bar, the home indicator).
        let system = scrollView.adjustedContentInset.bottom - scrollView.contentInset.bottom
        let inset = max(0, covered - system)
        guard abs(inset - addedInset) > 0.5 else { return }
        let change = inset - addedInset
        addedInset = inset
        scrollView.contentInset.bottom += change
        scrollView.verticalScrollIndicatorInsets.bottom += change
    }

    // The bar takes back what it added to the list.
    func detach() {
        scrollView = nil
        keyboard = nil
        positionObservation = nil
        bottomConstraint = nil
    }
}
