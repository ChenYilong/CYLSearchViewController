//
//  CYLSearchAddressDemoViewController.swift
//  CYLSearchExample
//
//  A web view under an address field: `CYLSearchPageLoadCoordinator` shows the load in the field and the page, and a tap on
//  the field opens the address page with the history and the popular addresses. Nothing here needs a network.
//

import CYLSearchViewController
import UIKit
import WebKit

/**
 * The address page demo. Its pages come from the `cyl-demo` scheme; a closed local port gives a load that fails.
 */
final class CYLSearchAddressDemoViewController: UIViewController, CYLSearchBarViewDelegate, CYLSearchViewDelegate,
    WKNavigationDelegate {

    static let popularAddresses = [
        "cyl-demo://example/first",
        "cyl-demo://example/second",
        "http://127.0.0.1:59999/closed",
        "cyl-demo://example/missing",
    ]

    let addressBar = CYLSearchBarView()
    let searchView = CYLSearchView(frame: .zero)
    private let container = UIView()
    private let webView: WKWebView = {
        let configuration = WKWebViewConfiguration()
        configuration.setURLSchemeHandler(CYLSlowDemoPages(), forURLScheme: CYLSlowDemoPages.scheme)
        return WKWebView(frame: .zero, configuration: configuration)
    }()
    private(set) var coordinator: CYLSearchPageLoadCoordinator?
    private var progressObservation: NSKeyValueObservation?
    // The address of the last load: Retry and pull to refresh load it again (a web view cannot reload a load that failed).
    private var requested: URL?

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = cylSearchTabTitle("demo.addressPage")
        view.backgroundColor = .systemBackground

        addressBar.applyURLFieldInput()
        addressBar.delegate = self
        addressBar.accessibilityIdentifier = "CYLAddressBar"
        addressBar.translatesAutoresizingMaskIntoConstraints = false
        container.translatesAutoresizingMaskIntoConstraints = false
        webView.frame = container.bounds
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.navigationDelegate = self
        container.addSubview(webView)
        view.addSubview(addressBar)
        view.addSubview(container)
        NSLayoutConstraint.activate([
            addressBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            addressBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            addressBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            container.topAnchor.constraint(equalTo: addressBar.bottomAnchor),
            container.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            container.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
        ])

        let coordinator = CYLSearchPageLoadCoordinator(container: container, scrollView: webView.scrollView,
                                                       searchBarView: addressBar)
        coordinator.retryHandler = { [weak self] in self?.loadRequested() }
        coordinator.refreshHandler = { [weak self] in self?.loadRequested() }
        self.coordinator = coordinator
        progressObservation = webView.observe(\.estimatedProgress) { [weak self] webView, _ in
            MainActor.assumeIsolated {
                guard webView.isLoading else { return }
                self?.coordinator?.progressChanged(Float(webView.estimatedProgress))
            }
        }

        searchView.delegate = self
        searchView.searchBarView.applyURLFieldInput()
        searchView.suggestionCacheName = "CYLAddressDemo"
        searchView.suggestions = Self.popularAddresses
        searchView.submitsOnSuggestionSelection = true
        searchView.showsHistoryAndSuggestionsLaunchView = true
        searchView.showsLaunchViewUntilTextChanges = true

        load(Self.popularAddresses[0])
    }

    private func load(_ address: String) {
        guard let url = URL(string: CYLSearchURLCompletion.completedURL(address)) else { return }
        requested = url
        loadRequested()
    }

    private func loadRequested() {
        guard let requested else { return }
        // In the field at once: a first load can report its progress well before its start.
        coordinator?.addressChanged(requested.absoluteString)
        webView.load(URLRequest(url: requested))
    }

    // MARK: - CYLSearchBarViewDelegate

    // The field of this page never edits: a tap opens the address page with the address in its field.
    func searchBarViewShouldBeginEditing(_: CYLSearchBarView) -> Bool {
        false
    }

    func searchBarViewDidTapWhileNotEditable(_: CYLSearchBarView) {
        searchView.setQuery(requested?.absoluteString, submit: false)
        searchView.showSearch(in: navigationController ?? self, animated: true)
    }

    func searchBarViewStopButtonClicked(_: CYLSearchBarView) {
        webView.stopLoading()
        coordinator?.pageFinished(requested?.absoluteString)
    }

    // MARK: - CYLSearchViewDelegate

    func searchView(_: CYLSearchView, didSubmitText text: String) -> Bool {
        load(text)
        return false
    }

    // MARK: - WKNavigationDelegate

    /**
     * The only addresses this demo opens: its own `cyl-demo` pages, and the closed port that shows a load that fails.
     */
    static func allows(_ url: URL?) -> Bool {
        guard let url else { return false }
        if url.scheme == CYLSlowDemoPages.scheme { return true }
        return url.scheme == "http" && url.host == "127.0.0.1" && url.port == 59999
    }

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction) async -> WKNavigationActionPolicy {
        if Self.allows(action.request.url) { return .allow }
        // A refused frame inside a page is only dropped; a refused page stops the load before it and says why.
        if action.targetFrame?.isMainFrame != false {
            webView.stopLoading()
            coordinator?.pageFailed(action.request.url?.absoluteString,
                                    description: cylSearchTabTitle("demo.addressPage.refused"))
        }
        return .cancel
    }

    func webView(_: WKWebView, didStartProvisionalNavigation _: WKNavigation!) {
        coordinator?.pageStarted(requested?.absoluteString)
    }

    func webView(_: WKWebView, didFinish _: WKNavigation!) {
        coordinator?.pageFinished(requested?.absoluteString)
    }

    func webView(_: WKWebView, didFail _: WKNavigation!, withError error: Error) {
        failed(error)
    }

    func webView(_: WKWebView, didFailProvisionalNavigation _: WKNavigation!, withError error: Error) {
        failed(error)
    }

    private func failed(_ error: Error) {
        // A load that another one or the stop button cancelled is not a failed page; one the policy refused already says so.
        let failure = error as NSError
        guard failure.code != NSURLErrorCancelled, !(failure.domain == "WebKitErrorDomain" && failure.code == 102) else { return }
        coordinator?.pageFailed(requested?.absoluteString, description: error.localizedDescription)
    }
}

/**
 * Serves `cyl-demo://example/…` in pieces over three seconds, so the progress bar and the stop button can be seen;
 * `…/missing` fails after one second.
 */
private final class CYLSlowDemoPages: NSObject, WKURLSchemeHandler {

    static let scheme = "cyl-demo"

    // The tasks still wanted: WebKit raises an exception for a callback on a task it stopped.
    private var running: Set<ObjectIdentifier> = []

    func webView(_: WKWebView, start task: WKURLSchemeTask) {
        guard let url = task.request.url else { return }
        let identifier = ObjectIdentifier(task)
        running.insert(identifier)
        if url.lastPathComponent == "missing" {
            after(1, identifier) { [weak self] in
                task.didFailWithError(URLError(.fileDoesNotExist))
                self?.running.remove(identifier)
            }
            return
        }
        let format = CYLSearchResources.localizedString(forKey: "sample.result")
        let rows = (1...60).map { "<p>\(url.lastPathComponent) · \(String(format: format, UInt($0)))</p>" }.joined()
        let page = "<!doctype html><meta charset=utf-8><meta name=viewport content='width=device-width'>"
            + "<meta name=color-scheme content='light dark'><body style='font:-apple-system-body'>\(rows)"
        let data = Data(page.utf8)
        let response = URLResponse(url: url, mimeType: "text/html", expectedContentLength: data.count,
                                   textEncodingName: "utf-8")
        let pieces = 6
        let size = data.count / pieces + 1
        after(0.2, identifier) { task.didReceive(response) }
        for piece in 0..<pieces {
            let start = min(data.count, piece * size)
            let end = min(data.count, start + size)
            after(0.5 * Double(piece + 1), identifier) { task.didReceive(data.subdata(in: start..<end)) }
        }
        after(0.5 * Double(pieces + 1), identifier) { [weak self] in
            task.didFinish()
            self?.running.remove(identifier)
        }
    }

    func webView(_: WKWebView, stop task: WKURLSchemeTask) {
        running.remove(ObjectIdentifier(task))
    }

    private func after(_ delay: TimeInterval, _ identifier: ObjectIdentifier, _ work: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard self?.running.contains(identifier) == true else { return }
            work()
        }
    }
}
