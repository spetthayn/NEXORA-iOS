import SwiftUI
import WebKit

/// Bridges a persistent WKWebView (owned by BrowserTab) into SwiftUI.
/// Same WKWebView instance is always returned; SwiftUI must not recreate it.
struct WebViewContainer: UIViewRepresentable {
    @ObservedObject var tab: BrowserTab

    func makeUIView(context: Context) -> WKWebView {
        let webView = tab.webView
        context.coordinator.tab = tab
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        tab.flushPendingLoadIfNeeded()
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        context.coordinator.tab = tab
        if uiView.navigationDelegate !== context.coordinator {
            uiView.navigationDelegate = context.coordinator
        }
        if uiView.uiDelegate !== context.coordinator {
            uiView.uiDelegate = context.coordinator
        }
        tab.flushPendingLoadIfNeeded()
    }

    static func dismantleUIView(_ uiView: WKWebView, coordinator: Coordinator) {
        if uiView.navigationDelegate === coordinator {
            uiView.navigationDelegate = nil
        }
        if uiView.uiDelegate === coordinator {
            uiView.uiDelegate = nil
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(tab: tab)
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        var tab: BrowserTab

        init(tab: BrowserTab) {
            self.tab = tab
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            Task { @MainActor in
                tab.isLoading = true
                tab.estimatedProgress = max(0.02, webView.estimatedProgress)
                tab.lastErrorMessage = nil
                tab.canGoBack = webView.canGoBack
                tab.canGoForward = webView.canGoForward
            }
        }

        func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
            Task { @MainActor in
                tab.isLoading = true
                if let absolute = webView.url?.absoluteString {
                    tab.urlString = absolute
                }
                tab.canGoBack = webView.canGoBack
                tab.canGoForward = webView.canGoForward
            }
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            Task { @MainActor in
                tab.isLoading = false
                tab.estimatedProgress = 1.0
                tab.title = webView.title ?? webView.url?.host ?? "Website"
                if let absolute = webView.url?.absoluteString {
                    tab.urlString = absolute
                }
                tab.canGoBack = webView.canGoBack
                tab.canGoForward = webView.canGoForward
                tab.lastErrorMessage = nil
            }
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            handleFailure(webView: webView, error: error)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            handleFailure(webView: webView, error: error)
        }

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            if let url = navigationAction.request.url,
               let scheme = url.scheme?.lowercased(),
               scheme != "http", scheme != "https", scheme != "about" {
                decisionHandler(.cancel)
                return
            }
            decisionHandler(.allow)
        }

        private func handleFailure(webView: WKWebView, error: Error) {
            let nsError = error as NSError
            if nsError.domain == NSURLErrorDomain && nsError.code == NSURLErrorCancelled {
                Task { @MainActor in
                    tab.isLoading = false
                    tab.estimatedProgress = webView.estimatedProgress
                    tab.canGoBack = webView.canGoBack
                    tab.canGoForward = webView.canGoForward
                }
                return
            }

            Task { @MainActor in
                tab.isLoading = false
                tab.estimatedProgress = 0
                tab.canGoBack = webView.canGoBack
                tab.canGoForward = webView.canGoForward
                if let absolute = webView.url?.absoluteString {
                    tab.urlString = absolute
                }
                tab.lastErrorMessage = Self.userFacingMessage(for: nsError)
            }
        }

        private static func userFacingMessage(for error: NSError) -> String {
            switch error.code {
            case NSURLErrorNotConnectedToInternet:
                return "No internet connection."
            case NSURLErrorTimedOut:
                return "The request timed out."
            case NSURLErrorCannotFindHost, NSURLErrorDNSLookupFailed:
                return "Server not found."
            case NSURLErrorCannotConnectToHost:
                return "Could not connect to the server."
            case NSURLErrorSecureConnectionFailed, NSURLErrorServerCertificateUntrusted:
                return "Secure connection failed."
            case NSURLErrorBadURL:
                return "Invalid address."
            default:
                return error.localizedDescription.isEmpty
                    ? "Page could not be loaded."
                    : error.localizedDescription
            }
        }

        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            if navigationAction.targetFrame == nil, let url = navigationAction.request.url {
                Task { @MainActor in
                    tab.load(URLRequest(url: url))
                }
            }
            return nil
        }
    }
}
