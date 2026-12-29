//
//  CYLSearchH5DemoViewController.swift
//  CYLSearchExample
//
//  The H5 port of the search bar (CrossPlatform/web-cylsearch), its demo page shown in CYLWebViewController's web view.
//

import CYLWebViewController
import UIKit
import UniformTypeIdentifiers
import WebKit

/**
 * The H5 demo page, in the app's look (liquid glass or flat).
 */
final class CYLSearchH5DemoViewController: UIViewController {

    private(set) var webView: CYLWebView?

    init() {
        super.init(nibName: nil, bundle: nil)
        hidesBottomBarWhenPushed = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = cylSearchTabTitle("demo.h5")
        view.backgroundColor = .systemBackground

        let configuration = WKWebViewConfiguration()
        configuration.setURLSchemeHandler(CYLSearchH5SchemeHandler(), forURLScheme: CYLSearchH5SchemeHandler.scheme)
        let webView = CYLWebView(frame: .zero, configuration: configuration)
        webView.accessibilityIdentifier = "CYLSearchH5WebView"
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        self.webView = webView

        let style = CYLDemoAppearance.usesLiquidGlass ? "liquidGlass" : "flat"
        if let url = URL(string: "\(CYLSearchH5SchemeHandler.scheme)://web-cylsearch/example/index.html?style=\(style)") {
            webView.load(URLRequest(url: url))
        }
    }
}

/**
 * Serves the bundled `web-cylsearch` folder under its own scheme: the page uses ES modules, which `file://` does not load.
 */
private final class CYLSearchH5SchemeHandler: NSObject, WKURLSchemeHandler {

    static let scheme = "cyl-h5"

    func webView(_ webView: WKWebView, start urlSchemeTask: any WKURLSchemeTask) {
        guard let url = urlSchemeTask.request.url,
              let root = Bundle.main.url(forResource: "web-cylsearch", withExtension: nil)?.standardizedFileURL else {
            urlSchemeTask.didFailWithError(URLError(.fileDoesNotExist))
            return
        }
        let file = root.appendingPathComponent(url.path).standardizedFileURL
        guard file.path.hasPrefix(root.path + "/"), let data = try? Data(contentsOf: file) else {
            urlSchemeTask.didFailWithError(URLError(.fileDoesNotExist))
            return
        }
        let mimeType = UTType(filenameExtension: file.pathExtension)?.preferredMIMEType ?? "application/octet-stream"
        urlSchemeTask.didReceive(URLResponse(url: url, mimeType: mimeType, expectedContentLength: data.count,
                                             textEncodingName: "utf-8"))
        urlSchemeTask.didReceive(data)
        urlSchemeTask.didFinish()
    }

    // Every request is answered in `start`, so there is nothing to cancel.
    func webView(_ webView: WKWebView, stop urlSchemeTask: any WKURLSchemeTask) {}
}
