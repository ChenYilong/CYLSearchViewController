//
//  AppDelegate.swift
//  CYLTabBarSPM
//
//  The smallest app that takes CYLTabBarController through Swift Package Manager only (no CocoaPods).
//

import CYLBadge
import CYLTabBarController
import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    // iOS 27 asks for the scene life cycle: the window belongs to a scene (SceneDelegate below).
    func application(_ application: UIApplication,
                     configurationForConnecting connectingSceneSession: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }

    fileprivate static func makeTabBarController() -> CYLTabBarController {
        let titles = ["Home", "Messages", "Me"]
        let symbols = ["house", "bubble.left", "person"]
        let selectedSymbols = ["house.fill", "bubble.left.fill", "person.fill"]
        let controllers = titles.map { UINavigationController(rootViewController: PageViewController(title: $0)) }
        let attributes: [[AnyHashable: Any]] = zip(titles, zip(symbols, selectedSymbols)).map { title, symbol in
            [CYLTabBarItemTitle: title,
             CYLTabBarItemImage: UIImage(systemName: symbol.0) as Any,
             CYLTabBarItemSelectedImage: UIImage(systemName: symbol.1) as Any]
        }
        let tabBarController = CYLTabBarController(viewControllers: controllers,
                                                    tabBarItemsAttributes: attributes,
                                                    imageInsets: .zero,
                                                    titlePositionAdjustment: .zero,
                                                    context: "")
        // A badge on the second tab, drawn by CYLBadge (the second SwiftPM product this app links).
        controllers[1].tabBarItem.badgeValue = "3"
        return tabBarController
    }
}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = AppDelegate.makeTabBarController()
        window.makeKeyAndVisible()
        self.window = window
    }
}

/// One empty page per tab; it shows the integration status so a screenshot can be read on its own.
final class PageViewController: UIViewController {
    init(title: String) {
        super.init(nibName: nil, bundle: nil)
        self.title = title
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        let label = UILabel()
        label.text = "CYLTabBarController\nSwift Package Manager only\n(products CYLTabBarController, CYLBadge)"
        label.numberOfLines = 0
        label.textAlignment = .center
        label.font = .preferredFont(forTextStyle: .headline)
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            label.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 16),
        ])
    }
}
