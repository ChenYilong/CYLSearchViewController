//
//  CYLSearchDemoMenuViewController.swift
//  CYLSearchExample
//
//  The examples menu, its placeholder gallery and the SVGA demo header (translated from Objective-C,
//  docs/swift-migration.md).
//

import CYLAnimatedItem
import CYLSearchViewController
import CYLTableViewPlaceHolder
import CollectionViewClassifyMenu
import UIKit

/**
 * A text of the example's own strings (CYLSearchTabs.bundle), as the tab titles.
 */
private func cylExampleText(_ key: String) -> String {
    cylSearchTabTitle(key)
}

/**
 * The SVGA demo above the Examples list, as CYLTabBarController's Example-Rive shows its Rive and SVGA demos above the Bell
 * list: a `CYLTagButton` (CollectionViewClassifyMenu) with an `.svga` `animationURL` that plays once (tap to play it again,
 * `playAnimation`), and a button that switches where the tab icons come from (SF Symbols, SVGA through the initialization
 * keys, SVGA through a configuration file) and rebuilds the tab bar (`CYLDemoTabIconSource`, also a launch argument).
 */
private final class CYLSVGADemoHeaderView: UIView {

    private let animationButton: CYLTagButton
    private let sourceButton = UIButton(type: .system)
    private let styleButton = UIButton(type: .system)

    override init(frame: CGRect) {
        let url = Bundle.main.url(forResource: "tab_activity", withExtension: "svga")
        animationButton = CYLSVGADemoTagButton.button(title: cylExampleText("svga.demo"), animationURL: url)
        super.init(frame: frame)
        animationButton.accessibilityHint = cylExampleText("svga.demo.hint")
        animationButton.accessibilityIdentifier = "CYLSVGADemoTagButton"
        addSubview(animationButton)

        sourceButton.titleLabel?.numberOfLines = 0
        sourceButton.titleLabel?.adjustsFontForContentSizeCategory = true
        sourceButton.accessibilityIdentifier = "CYLSVGADemoSourceButton"
        sourceButton.accessibilityHint = cylExampleText("svga.source.hint")
        sourceButton.addTarget(self, action: #selector(switchSource), for: .touchUpInside)
        sourceButton.setTitle(String(format: cylExampleText("svga.source"), Self.sourceName()), for: .normal)
        addSubview(sourceButton)

        styleButton.titleLabel?.numberOfLines = 0
        styleButton.titleLabel?.adjustsFontForContentSizeCategory = true
        styleButton.accessibilityIdentifier = "CYLDemoStyleButton"
        styleButton.accessibilityHint = cylExampleText("demo.style.hint")
        styleButton.addTarget(self, action: #selector(switchStyle), for: .touchUpInside)
        let styleName = cylExampleText(CYLDemoAppearance.usesLiquidGlass ? "demo.style.liquid" : "demo.style.flat")
        styleButton.setTitle(String(format: cylExampleText("demo.style"), styleName), for: .normal)
        addSubview(styleButton)
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        // Plays once when shown, as the tab icons do when selected.
        if window != nil {
            animationButton.playAnimation()
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let inset: CGFloat = 16
        let width = bounds.width
        animationButton.frame = CGRect(x: inset, y: 12, width: width - inset * 2, height: 64)
        sourceButton.frame = CGRect(x: inset, y: 84, width: width - inset * 2, height: 44)
        sourceButton.contentHorizontalAlignment = .leading
        styleButton.frame = CGRect(x: inset, y: 128, width: width - inset * 2, height: 44)
        styleButton.contentHorizontalAlignment = .leading
    }

    @objc private func switchStyle() {
        UserDefaults.standard.set(CYLDemoAppearance.usesLiquidGlass, forKey: CYLDemoAppearance.flatStyleKey)
        rebuildRoot()
    }

    private static func sourceName() -> String {
        let names = ["svga.source.symbols", "svga.source.keys", "svga.source.file"]
        let source = UserDefaults.standard.integer(forKey: "CYLDemoTabIconSource")
        return cylExampleText(names[max(0, min(source, 2))])
    }

    @objc private func switchSource() {
        let source = (UserDefaults.standard.integer(forKey: "CYLDemoTabIconSource") + 1) % 3
        UserDefaults.standard.set(source, forKey: "CYLDemoTabIconSource")
        rebuildRoot()
    }

    private func rebuildRoot() {
        // The examples tab stays selected in the new tab bar.
        UserDefaults.standard.set("1", forKey: "CYLDemoTab")
        window?.rootViewController = CYLSearchExampleAppDelegate.rootViewController()
        UserDefaults.standard.removeObject(forKey: "CYLDemoTab")
        UIAccessibility.post(notification: .screenChanged, argument: nil)
    }
}

/**
 * One tag of a demo tag list: the cell's main title and icon; `subtitle` is what a long press shows in the tag list's callout
 * (`menuSubtitleForItem`).
 */
struct CYLDemoTagItem {
    let title: String
    let image: UIImage?
    let subtitle: String?
    let action: (UIViewController) -> Void
}

/**
 * A titled section of a demo tag list: a table view section's header and rows.
 */
struct CYLDemoTagSection {
    let title: String
    let items: [CYLDemoTagItem]
}

/**
 * The page behind a demo glass tag list (docs/instructions/example-demos.md, rule 7): a diagonal gradient with light and dark
 * variants, so the Liquid Glass board and tags have something to blur and refract.
 */
final class CYLDemoGradientView: UIView {

    override class var layerClass: AnyClass {
        CAGradientLayer.self
    }

    /// The two colors of the gradient, #00033F and #00FFBC (docs/instructions/example-demos.md, "Liquid Glass first").
    private static let navy = (red: CGFloat(0x00) / 255, green: CGFloat(0x03) / 255, blue: CGFloat(0x3F) / 255)
    private static let mint = (red: CGFloat(0x00) / 255, green: CGFloat(0xFF) / 255, blue: CGFloat(0xBC) / 255)

    /// `share` of `color` over a base gray level (0 black, 1 white), so that text stays readable in both modes.
    private static func mix(_ color: (red: CGFloat, green: CGFloat, blue: CGFloat), _ share: CGFloat,
                            _ base: (red: CGFloat, green: CGFloat, blue: CGFloat)) -> UIColor {
        UIColor(red: color.red * share + base.red * (1 - share), green: color.green * share + base.green * (1 - share),
                blue: color.blue * share + base.blue * (1 - share), alpha: 1)
    }

    private static let white = (red: CGFloat(1), green: CGFloat(1), blue: CGFloat(1))
    /// Light, a pale base (#A6FFE8 to #B8B8C9): both colors mixed into white. Dark, a deep base (#00033F to #005B6B):
    /// the navy as it is, to 35% mint over it. The owner confirmed both on 2026-11-30.
    private static let lightColors = [mix(mint, 0.35, white), mix(navy, 0.28, white)]
    private static let darkColors = [mix(navy, 1, white), mix(mint, 0.35, navy)]

    /// Whether waves may move at all: not under unit tests (their timing must not depend on a running animation).
    static var allowsMotion = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] == nil
    /// The system's Reduce Motion setting (a test replaces it).
    static var reducesMotion: () -> Bool = { UIAccessibility.isReduceMotionEnabled }
    static let waveAnimationKey = "CYLDemoWave"

    /// One wave: a sine whose length is the view's width, so that moving it by one length repeats without a jump.
    private struct Wave {
        let baseline: CGFloat  // share of the view's height
        let amplitude: CGFloat
        let period: CFTimeInterval
        let movesLeft: Bool
        let lightFill: UIColor
        let darkFill: UIColor
    }

    private static let waves = [
        Wave(baseline: 0.60, amplitude: 22, period: 9, movesLeft: true,
             lightFill: UIColor(white: 1, alpha: 0.35), darkFill: mix(mint, 1, white).withAlphaComponent(0.10)),
        Wave(baseline: 0.72, amplitude: 28, period: 14, movesLeft: false,
             lightFill: mix(mint, 1, white).withAlphaComponent(0.16), darkFill: mix(mint, 1, white).withAlphaComponent(0.07)),
    ]

    /// The wave layers, empty for a still gradient.
    private(set) var waveLayers: [CAShapeLayer] = []
    private var wavePathSize = CGSize.zero

    /// - Parameter waves: false for the still gradient behind a navigation controller, whose waves would not line up with
    ///   the page's own above it.
    init(frame: CGRect, waves: Bool = true) {
        super.init(frame: frame)
        guard let gradient = layer as? CAGradientLayer else { return }
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        clipsToBounds = true
        isUserInteractionEnabled = false
        if waves {
            waveLayers = Self.waves.map { _ in CAShapeLayer() }
            waveLayers.forEach { gradient.addSublayer($0) }
            let center = NotificationCenter.default
            center.addObserver(self, selector: #selector(updateMotion),
                               name: UIAccessibility.reduceMotionStatusDidChangeNotification, object: nil)
            center.addObserver(self, selector: #selector(updateMotion),
                               name: UIApplication.willEnterForegroundNotification, object: nil)
        }
        updateColors()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.size != wavePathSize, bounds.width > 0 else { return }
        wavePathSize = bounds.size
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        for (wave, shape) in zip(Self.waves, waveLayers) {
            shape.frame = CGRect(x: 0, y: 0, width: bounds.width * 2, height: bounds.height)
            shape.path = Self.path(of: wave, in: bounds.size)
            shape.removeAnimation(forKey: Self.waveAnimationKey)  // its length is the old width
        }
        CATransaction.commit()
        updateMotion()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        updateMotion()
    }

    private static func path(of wave: Wave, in size: CGSize) -> CGPath {
        let path = UIBezierPath()
        let baseline = size.height * wave.baseline
        path.move(to: CGPoint(x: 0, y: size.height))
        for x in stride(from: CGFloat(0), through: size.width * 2, by: 4) {
            path.addLine(to: CGPoint(x: x, y: baseline + wave.amplitude * sin(x / size.width * 2 * .pi)))
        }
        path.addLine(to: CGPoint(x: size.width * 2, y: size.height))
        path.close()
        return path.cgPath
    }

    /// Core Animation moves the waves (no timer); with Reduce Motion on they stand still.
    @objc func updateMotion() {
        let moves = Self.allowsMotion && !Self.reducesMotion() && window != nil && wavePathSize.width > 0
        for (wave, shape) in zip(Self.waves, waveLayers) {
            guard moves else {
                shape.removeAnimation(forKey: Self.waveAnimationKey)
                continue
            }
            guard shape.animation(forKey: Self.waveAnimationKey) == nil else { continue }
            let move = CABasicAnimation(keyPath: "transform.translation.x")
            move.fromValue = wave.movesLeft ? 0 : -wavePathSize.width
            move.toValue = wave.movesLeft ? -wavePathSize.width : 0
            move.duration = wave.period
            move.repeatCount = .infinity
            move.isRemovedOnCompletion = false
            shape.add(move, forKey: Self.waveAnimationKey)
        }
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if traitCollection.userInterfaceStyle != previousTraitCollection?.userInterfaceStyle {
            updateColors()
        }
    }

    required init?(coder: NSCoder) {
        nil
    }

    private func updateColors() {
        guard let gradient = layer as? CAGradientLayer else { return }
        let isDark = traitCollection.userInterfaceStyle == .dark
        gradient.colors = (isDark ? Self.darkColors : Self.lightColors).map { $0.cgColor }
        // CGColors do not follow the trait collection: set the waves' fills here too.
        for (wave, shape) in zip(Self.waves, waveLayers) {
            shape.fillColor = (isDark ? wave.darkFill : wave.lightFill).cgColor
        }
    }
}

/**
 * The example's look (docs/instructions/example-demos.md, "Liquid Glass first"): Liquid Glass unless the switch on the
 * Examples page (or the `-CYLDemoFlatStyle YES` launch argument) chose the flat style.
 */
enum CYLDemoAppearance {

    /// The user default behind the switch; unset means Liquid Glass.
    static let flatStyleKey = "CYLDemoFlatStyle"

    static var usesLiquidGlass: Bool { !UserDefaults.standard.bool(forKey: flatStyleKey) }

    /// CYLTabBarController's style name for the tab bar.
    static var tabBarStyle: String { usesLiquidGlass ? "liquidGlass" : "flatDesign" }

    /// The name `CYLSearchTagListStyle.applyBackgroundStyle(named:)` takes.
    static var tagListStyle: String { usesLiquidGlass ? "liquidGlass" : "flat" }

    /// The fill of an example's own tag style: clear over glass, a visible card color when flat.
    static var tagFill: UIColor { usesLiquidGlass ? .clear : .tertiarySystemFill }
}

extension UITableViewController {

    /**
     * Puts the demo gradient behind the table (the tab pages' background).
     */
    func cylInstallDemoGradientBehindTable() {
        tableView.backgroundView = CYLDemoGradientView(frame: tableView.bounds)
    }
}

extension UIViewController {

    /**
     * Puts the demo gradient behind everything on the page (docs/instructions/example-demos.md, rule 7): the page is a
     * gradient and the glass tag lists on it have a backdrop to blur and refract.
     */
    func cylInstallDemoGradient(waves: Bool = true) {
        let gradient = CYLDemoGradientView(frame: view.bounds, waves: waves)
        gradient.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.insertSubview(gradient, at: 0)
    }
}

/**
 * The example's grouped demo lists (docs/instructions/example-demos.md): a sectioned CollectionViewClassifyMenu tag list in
 * place of a grouped table view. Every tag is a Liquid Glass tag (the core's one `backgroundStyle` parameter, set through
 * `CYLSearchTagListStyle`), a tag title may wrap (up to `titleLines`), the tag width follows its content so a row holds as many tags as fit, each
 * section shows 3 rows and then the core's tail fold control (its default content, the chevron icon), and a tap does what the cell did.
 */
class CYLDemoTagListViewController: UIViewController, CYLMenuDataSource, CYLMenuDelegate {

    /**
     * Rows shown while a section is folded.
     */
    static let foldedRows = 3

    /**
     * The most lines a tag title may take in the example, as the rule's 3.
     */
    static let titleLines = 3

    let sections: [CYLDemoTagSection]
    let tagList = CYLTagListView(foldControl: CYLMenuFoldControl(position: .tail))

    init(title: String, sections: [CYLDemoTagSection]) {
        self.sections = sections
        super.init(nibName: nil, bundle: nil)
        self.title = title
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        // Rule 7: a gradient page, a clear list background, Liquid Glass board and tags that sample it.
        cylInstallDemoGradient()
        CYLSearchTagListStyle.applyDefaultStyle(to: tagList)
        CYLSearchTagListStyle.applyBackgroundStyle(named: CYLDemoAppearance.tagListStyle, to: tagList)
        let style = tagList.style.copy() as! CYLMenuStyle
        style.titleMaxLines = Self.titleLines
        tagList.style = style
        tagList.selectionMode = .none
        tagList.defaultVisibleRows = Self.foldedRows
        // A long press shows the subtitle in the core's callout with an arrow (ClassifyMenu's long-press customization API).
        tagList.longPressAction = CYLTagLongPressActions.callout
        tagList.menuDataSource = self
        tagList.menuDelegate = self
        tagList.accessibilityIdentifier = "CYLDemoTagList"
        tagList.frame = view.bounds
        tagList.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(tagList)
        tagList.reloadMenuData()
    }

    // MARK: CYLMenuDataSource

    func numberOfSectionsInMenu() -> Int {
        sections.count
    }

    func menuNumberOfItems(inSection section: Int) -> Int {
        sections[section].items.count
    }

    func menuTitle(forSection section: Int) -> String {
        sections[section].title
    }

    func menuTitleForItem(at indexPath: IndexPath) -> String {
        sections[indexPath.section].items[indexPath.item].title
    }

    func menuImageForItem(at indexPath: IndexPath) -> UIImage? {
        sections[indexPath.section].items[indexPath.item].image
    }

    func menuSubtitleForItem(at indexPath: IndexPath) -> String? {
        sections[indexPath.section].items[indexPath.item].subtitle
    }

    // MARK: CYLMenuDelegate

    func menu(_ menu: Any, didSelectItemAt indexPath: IndexPath) {
        sections[indexPath.section].items[indexPath.item].action(self)
    }
}

/**
 * Every `CYLPlaceholderStyle` with four messages, and three custom placeholders, as demo tag lists (a section per style).
 * The styles, images and texts are CYLTableViewPlaceHolder's `CYLPlaceholderView` (the core's former
 * CYLSearchPlaceholderView was a duplicate of it and is gone).
 */
@objc(CYLSearchPlaceholderGalleryViewController)
final class CYLSearchPlaceholderGalleryViewController: CYLDemoTagListViewController {

    private static let messages: [CYLPlaceholderMessage] = [.empty, .noResults, .noInternet, .error]
    private static let styleCount = CYLPlaceholderStyle.count.rawValue

    init() {
        super.init(title: cylDemoText("demo.styles"), sections: Self.makeSections())
    }

    required init?(coder: NSCoder) {
        nil
    }

    /**
     * A section per style (titled with the style's image name) and the custom section.
     */
    private static func makeSections() -> [CYLDemoTagSection] {
        var sections: [CYLDemoTagSection] = []
        for index in 0..<styleCount {
            guard let style = CYLPlaceholderStyle(rawValue: index) else { continue }
            let image = CYLPlaceholderView.image(for: style)
            let icon = (style == .empty ? image : image?.withRenderingMode(.alwaysTemplate))
            let title = CYLPlaceholderView.imageName(for: style) ?? "\(index)"
            sections.append(CYLDemoTagSection(title: title, items: messages.map { message in
                let text = CYLPlaceholderView.localizedText(for: message) ?? title
                return CYLDemoTagItem(title: text, image: icon, subtitle: nil) { host in
                    show(CYLPlaceholderView(style: style, message: message), title: text, from: host)
                }
            }))
        }
        let heart = UIImage(systemName: "heart.fill")
        let noResults = CYLPlaceholderView.image(for: .noResults)?.withRenderingMode(.alwaysTemplate)
        let custom: [(key: String, image: UIImage?, make: () -> CYLPlaceholderView)] = [
            ("demo.custom.textOnly", noResults, { CYLPlaceholderView(style: .noResults, text: cylDemoText("demo.custom.text")) }),
            ("demo.custom.imageOnly", heart, { customHeart(text: nil) }),
            ("demo.custom.both", heart, { customHeart(text: cylDemoText("demo.custom.text")) }),
        ]
        sections.append(CYLDemoTagSection(title: cylDemoText("demo.custom"), items: custom.map { entry in
            let text = cylDemoText(entry.key)
            return CYLDemoTagItem(title: text, image: entry.image, subtitle: nil) { host in
                show(entry.make(), title: text, from: host)
            }
        }))
        return sections
    }

    private static func customHeart(text: String?) -> CYLPlaceholderView {
        let placeholder = CYLPlaceholderView(image: UIImage(systemName: "heart.fill"), text: text)
        placeholder.imageView.tintColor = .systemPink
        return placeholder
    }

    /**
     * The tapped tag's placeholder, full screen, as the table row's tap pushed it.
     */
    private static func show(_ placeholder: CYLPlaceholderView, title: String, from host: UIViewController) {
        let detail = UIViewController()
        detail.title = title
        detail.view.backgroundColor = .systemBackground
        placeholder.frame = detail.view.bounds
        placeholder.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        detail.view.addSubview(placeholder)
        host.navigationController?.pushViewController(detail, animated: true)
    }
}

/**
 * The examples menu: the SVGA demo above a list of the example screens.
 */
@objc(CYLSearchDemoMenuViewController)
public final class CYLSearchDemoMenuViewController: UITableViewController {

    /**
     * `-CYLDemoRow 2` on launch opens that row, once, for screenshots.
     */
    private static var openedLaunchRow = false

    public override func viewDidLoad() {
        super.viewDidLoad()
        // The navigation title only: `title` would also rename the tab this menu sits in.
        navigationItem.title = cylDemoText("demo.title")
        tableView.tableHeaderView = CYLSVGADemoHeaderView(frame: CGRect(x: 0, y: 0, width: view.bounds.width, height: 180))
        cylInstallDemoGradientBehindTable()
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !Self.openedLaunchRow, let row = UserDefaults.standard.string(forKey: "CYLDemoRow"), !row.isEmpty else { return }
        Self.openedLaunchRow = true
        guard let index = Int(row), index >= 0, index < tableView(tableView, numberOfRowsInSection: 0) else { return }
        tableView(tableView, didSelectRowAt: IndexPath(row: index, section: 0))
    }

    public override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // The fifth row: the SVGA tab bar hosted in SwiftUI (CYLSVGASwiftUIDemo.swift); the sixth: the contact tags demo
        // ported from CollectionViewClassifyMenu (CYLContactTagStore.swift); the seventh: the original demo of the README
        // screenshot, rebuilt on CYLSearchView (CYLOriginalSearchDemoViewController.swift).
        // The eighth: the QMUI search bar styles screen (CYLSearchBarStylesViewController.swift); the ninth: the QMUI search
        // controller screen (CYLSearchControllerDemoViewController.swift); the tenth to the thirteenth: the owner's issue
        // scenarios (docs/qmui-search-controller.md): navigation item (#1229), bar in a view (#1251), short list (#1160) and
        // collection view (#1313). The fourteenth: the BottomSearchBar style (docs/bottom-search-bar.md);
        // the fifteenth: the address page over a web view (CYLSearchAddressDemoViewController.swift).
        15
    }

    public override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CYLDemoMenu")
            ?? UITableViewCell(style: .default, reuseIdentifier: "CYLDemoMenu")
        let rows = ["demo.reproduction", "demo.styles", "demo.searchBar", "demo.ports"]
        if indexPath.row < rows.count {
            cell.textLabel?.text = cylDemoText(rows[indexPath.row])
        } else if indexPath.row == 4 {
            cell.textLabel?.text = cylExampleText("svga.swiftui")
        } else if indexPath.row == 13 {
            cell.textLabel?.text = cylExampleText("demo.bottomSearchBar")
        } else if indexPath.row == 14 {
            cell.textLabel?.text = cylExampleText("demo.addressPage")
        } else if indexPath.row >= 9 {
            cell.textLabel?.text = cylDemoText(["demo.navigationItem", "demo.barInView", "demo.shortList",
                                                "demo.collectionView"][indexPath.row - 9])
        } else if indexPath.row == 8 {
            cell.textLabel?.text = cylDemoText("demo.searchController")
        } else if indexPath.row == 7 {
            cell.textLabel?.text = cylDemoText("demo.searchBarStyles")
        } else if indexPath.row == 6 {
            cell.textLabel?.text = CYLOriginalSearchDemoViewController.rowTitle()
        } else {
            cell.textLabel?.text = CYLContactTagsDemo.rowTitle()
        }
        cell.textLabel?.numberOfLines = 0
        cell.accessibilityIdentifier = "CYLDemoRow\(indexPath.row)"
        cell.accessoryType = .disclosureIndicator
        cell.backgroundColor = .clear  // the gradient page shows through
        return cell
    }

    public override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        defer { tableView.deselectRow(at: indexPath, animated: true) }
        if indexPath.row == 4 {
            // The SVGA tab bar hosted in SwiftUI, full screen (a tab bar cannot be pushed inside another one).
            present(CYLSVGASwiftUIDemo.viewController(), animated: true)
            return
        }
        let controller: UIViewController
        switch indexPath.row {
        case 5:
            // The contact tags demo: "Edit Remarks", whose tags open "Edit Tags" with CYLSearchBarView.
            controller = CYLContactTagsDemo.viewController()
        case 6:
            // The original demo (the README screenshot): a Ken Burns sky, the history, the results.
            controller = CYLOriginalSearchDemoViewController()
        case 9:
            controller = CYLSearchNavigationItemDemoViewController(style: .plain)
        case 10:
            controller = CYLSearchBarInViewDemoViewController()
        case 11:
            controller = CYLSearchShortListDemoViewController(style: .plain)
        case 12:
            controller = CYLSearchCollectionViewDemoViewController()
        case 13:
            controller = CYLSearchBottomBarDemoViewController()
        case 14:
            controller = CYLSearchAddressDemoViewController()
        case 8:
            // QMUI's QDSearchViewController: CYLSearchController with a launch view and swipe to dismiss.
            controller = CYLSearchControllerDemoViewController(style: .plain)
        case 7:
            // QMUI's QDSearchBarViewController: the styles of CYLSearchBar.
            controller = CYLSearchBarStylesViewController(style: .grouped)
        case 0:
            let source = CYLSearchExampleDataSource()
            controller = CYLSearchExampleViewController(searchDataSource: source, refreshProvider: source)
        case 1:
            controller = CYLSearchPlaceholderGalleryViewController()
        case 2:
            controller = CYLSearchBarDemoViewController()
        default:
            // The Swift ports of five other search libraries' examples (docs/search-api-comparison.md).
            controller = CYLSearchPortsViewController()
        }
        navigationController?.pushViewController(controller, animated: true)
    }
}

// MARK: - First-level search bars (example-demos.md, rule 10)

/**
 * The second-level search page behind a first-level search bar: the same look, the keyboard up, "Recently searched" and "Popular"
 * as glass tag lists. Its bar brings the back button in with the push and focuses itself (`focusesOnAppear`); the page never animates
 * the back button or the width.
 */
final class CYLSearchSecondLevelViewController: CYLDemoTagListViewController {

    private let placeholder: String?
    private let searchBar = CYLSearchBarView()

    init(placeholder: String?) {
        self.placeholder = placeholder
        let recent = ["Swift concurrency", "SwiftUI animations", "Core Data sync", "Combine publishers"]
        let popular = ["Spring camping gear", "Pour-over coffee", "Pomodoro technique", "Weekend road trips", "Low-sugar bread"]
        func items(_ titles: [String], _ symbol: String) -> [CYLDemoTagItem] {
            titles.map { title in
                CYLDemoTagItem(title: title, image: UIImage(systemName: symbol), subtitle: nil) { controller in
                    (controller as? CYLSearchSecondLevelViewController)?.searchBar.text = title
                }
            }
        }
        super.init(title: placeholder ?? "", sections: [
            CYLDemoTagSection(title: cylDiscoverText("discover.recent"), items: items(recent, "clock")),
            CYLDemoTagSection(title: cylDiscoverText("discover.title"), items: items(popular, "flame")),
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        searchBar.placeholder = placeholder
        searchBar.focusesOnAppear = true
        searchBar.embedInNavigationBar(of: self)
    }
}

extension UIViewController {

    /**
     * Puts the whole, real search bar of a first-level page (a tab root) into its navigation bar, in the core's default look; a tap on
     * the field pushes `CYLSearchSecondLevelViewController`, whose bar brings the back button in. Call it with the page already in
     * its navigation controller.
     */
    @discardableResult
    func cylInstallFirstLevelSearchBar(placeholder: String?) -> CYLSearchBarView {
        let bar = CYLSearchBarView()
        bar.placeholder = placeholder
        bar.pushesOnTap = true
        bar.onFirstLevelTap = { [weak self] _ in
            self?.navigationController?.pushViewController(CYLSearchSecondLevelViewController(placeholder: placeholder), animated: true)
        }
        bar.embedInNavigationBar(of: self)
        return bar
    }
}
