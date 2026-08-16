import Combine
import Foundation
import WebKit

final class WebShellStore: NSObject, ObservableObject {
    static let homeURL = URL(string: "https://chatgpt.com/")!

    @Published private(set) var canGoBack = false
    @Published private(set) var sessionState: WebSessionState = .loading
    @Published private(set) var isShowingLaunchAnimation = true

    private let websiteDataStore: WKWebsiteDataStore
    private var hasCompletedInitialLoad = false
    private(set) var webView: WKWebView!

    override init() {
        self.websiteDataStore = .default()
        super.init()

        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = websiteDataStore

        webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.isOpaque = false
        webView.backgroundColor = .systemBackground

        loadHome()
    }

    func loadHome() {
        sessionState = .loading
        if LaunchAnimationPolicy.shouldShowLaunchAnimation(hasCompletedInitialLoad: hasCompletedInitialLoad) {
            isShowingLaunchAnimation = true
        }
        webView.load(URLRequest(url: Self.homeURL, cachePolicy: .useProtocolCachePolicy))
    }

    func reload() {
        sessionState = .loading
        webView.reload()
    }

    func goBack() {
        guard webView.canGoBack else { return }
        sessionState = .loading
        webView.goBack()
    }

    func clearWebsiteData(completion: @escaping () -> Void) {
        sessionState = .loading
        let types = WKWebsiteDataStore.allWebsiteDataTypes()
        websiteDataStore.removeData(ofTypes: types, modifiedSince: .distantPast) { [weak self] in
            DispatchQueue.main.async {
                self?.loadHome()
                completion()
            }
        }
    }

    private func updateNavigationState() {
        canGoBack = webView.canGoBack
    }
}

extension WebShellStore: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        sessionState = .loading
        updateNavigationState()
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        sessionState = .ready
        hasCompletedInitialLoad = true
        isShowingLaunchAnimation = false
        updateNavigationState()
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        guard !isCancelledNavigation(error) else { return }
        sessionState = .recoveryRequired
        isShowingLaunchAnimation = false
        updateNavigationState()
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        guard !isCancelledNavigation(error) else { return }
        sessionState = .recoveryRequired
        isShowingLaunchAnimation = false
        updateNavigationState()
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        sessionState = .recoveryRequired
        isShowingLaunchAnimation = false
        updateNavigationState()
    }

    private func isCancelledNavigation(_ error: Error) -> Bool {
        let nsError = error as NSError
        return nsError.domain == NSURLErrorDomain && nsError.code == NSURLErrorCancelled
    }
}
