//
//  AppDelegate.swift
//  CYLSearchSPM
//
//  The smallest app that takes the CYLSearchViewController core through Swift Package Manager only (no CocoaPods).
//  It shows the search bar and two resources of the core's bundle, and it can check every resource (see SelfCheck).
//

import CYLSearchViewController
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

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        if CommandLine.arguments.contains("-CYLSelfCheck") {
            SelfCheck.run()
        }
        return true
    }
}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = UINavigationController(rootViewController: SearchPageViewController())
        window.makeKeyAndVisible()
        self.window = window
    }
}

/// One page: the core's search bar, the placeholder image and text from the core's resource bundle, and a status line.
final class SearchPageViewController: UIViewController {
    private var searchView: CYLSearchView?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "CYLSearchViewController"
        view.backgroundColor = .systemBackground

        let searchBar = CYLSearchBarView(frame: .zero)
        searchBar.placeholder = CYLSearchResources.localizedString(forKey: "search.placeholder")
        searchBar.translatesAutoresizingMaskIntoConstraints = false

        let imageView = UIImageView(image: CYLSearchResources.image(named: "CYLSearchEmpty"))
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = CYLSearchResources.localizedString(forKey: "placeholder.empty")
            + "\nSwift Package Manager only (product CYLSearchViewController)"
        label.numberOfLines = 0
        label.textAlignment = .center
        label.font = .preferredFont(forTextStyle: .headline)
        label.translatesAutoresizingMaskIntoConstraints = false

        [searchBar, imageView, label].forEach(view.addSubview)
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            searchBar.heightAnchor.constraint(equalToConstant: 56),
            imageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -40),
            imageView.widthAnchor.constraint(equalToConstant: 120),
            imageView.heightAnchor.constraint(equalToConstant: 120),
            label.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 16),
            label.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
        ])
    }

    /// Launch with `-CYLTags`: the core's search view with its tag suggestions (CollectionViewClassifyMenu through the core).
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard CommandLine.arguments.contains("-CYLTags"), searchView == nil else { return }
        let searchView = CYLSearchView(frame: .zero)
        searchView.suggestions = ["Swift", "Objective-C", "SwiftPM", "CocoaPods", "UIKit", "Search", "Tags", "Dark mode"]
        // Tags without typing, and no keyboard over them.
        searchView.showsSuggestionsForEmptyQuery = true
        searchView.focusesSearchFieldOnShow = false
        self.searchView = searchView
        searchView.showSearch(in: self, animated: false)
    }
}

/// Launch with `-CYLSelfCheck`: every image file and every string key of the core's resource bundle must resolve through
/// the core's own accessors (which read `Bundle.module` under Swift Package Manager). Prints one line and exits.
enum SelfCheck {
    static func run() {
        guard let bundle = CYLSearchResources.resourceBundle else {
            finish("CYLSPM-SELFCHECK FAIL resource bundle not found", ok: false)
            return
        }
        let files = (try? FileManager.default.contentsOfDirectory(atPath: bundle.bundlePath)) ?? []
        let imageNames = Set(files.filter { $0.hasSuffix(".png") }.map {
            $0.replacingOccurrences(of: ".png", with: "")
                .replacingOccurrences(of: "@2x", with: "").replacingOccurrences(of: "@3x", with: "")
        })
        let missingImages = imageNames.filter { CYLSearchResources.image(named: $0) == nil }.sorted()

        var missingKeys: [String] = []
        var keyCount = 0
        for language in ["en", "zh-Hans", "ja"] {
            let path = bundle.bundlePath + "/\(language).lproj/CYLSearchViewController.strings"
            guard let table = NSDictionary(contentsOfFile: path) as? [String: String] else {
                missingKeys.append("\(language): strings file unreadable"); continue
            }
            for key in table.keys {
                keyCount += 1
                let text = CYLSearchResources.localizedString(forKey: key, language: language)
                if text != table[key] { missingKeys.append("\(language):\(key)") }
            }
        }
        let ok = missingImages.isEmpty && missingKeys.isEmpty
        finish("CYLSPM-SELFCHECK \(ok ? "OK" : "FAIL") images=\(imageNames.count) missingImages=\(missingImages) "
               + "strings=\(keyCount) missingStrings=\(missingKeys) bundle=\(bundle.bundlePath)", ok: ok)
    }

    private static func finish(_ line: String, ok: Bool) {
        print(line)
        fflush(stdout)
        exit(ok ? 0 : 1)
    }
}
