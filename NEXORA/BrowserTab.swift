import Foundation
import WebKit

/// Represents a single browser tab. Owns one WKWebView for the lifetime of the tab.
/// Published properties are updated from the navigation delegate / KVO so SwiftUI stays reactive.
@MainActor
final class BrowserTab: ObservableObject, Identifiable {
    let id = UUID()

    @Published var title: String = "New Tab"
    @Published var urlString: String = ""
    @Published var isLoading: Bool = false
    @Published var estimatedProgress: Double = 0
    @Published var canGoBack: Bool = false
    @Published var canGoForward: Bool = false
    @Published var lastErrorMessage: String? = nil

    /// Queued until `WebViewContainer` assigns navigation/ui delegates.
    @Published private(set) var pendingRequest: URLRequest? = nil

    let webView: WKWebView

    private var progressObservation: NSKeyValueObservation?
    private var canGoBackObservation: NSKeyValueObservation?
    private var canGoForwardObservation: NSKeyValueObservation?
    private var titleObservation: NSKeyValueObservation?
    private var urlObservation: NSKeyValueObservation?
    private var loadingObservation: NSKeyValueObservation?

    /// Prevents double-flush of the same pending request from concurrent make/updateUIView.
    private var isFlushingPending = false

    init() {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        webView = WKWebView(frame: .zero, configuration: configuration)
        webView.allowsBackForwardNavigationGestures = true
        webView.allowsLinkPreview = true

        setupObservations()
    }

    private func setupObservations() {
        progressObservation = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] webView, _ in
            Task { @MainActor in
                self?.estimatedProgress = webView.estimatedProgress
            }
        }
        canGoBackObservation = webView.observe(\.canGoBack, options: [.new]) { [weak self] webView, _ in
            Task { @MainActor in
                self?.canGoBack = webView.canGoBack
            }
        }
        canGoForwardObservation = webView.observe(\.canGoForward, options: [.new]) { [weak self] webView, _ in
            Task { @MainActor in
                self?.canGoForward = webView.canGoForward
            }
        }
        loadingObservation = webView.observe(\.isLoading, options: [.new]) { [weak self] webView, _ in
            Task { @MainActor in
                if !webView.isLoading {
                    self?.isLoading = false
                }
            }
        }
        titleObservation = webView.observe(\.title, options: [.new]) { [weak self] webView, _ in
            Task { @MainActor in
                guard let self else { return }
                if let t = webView.title, !t.isEmpty {
                    self.title = t
                } else if let host = webView.url?.host, !host.isEmpty {
                    self.title = host
                }
            }
        }
        urlObservation = webView.observe(\.url, options: [.new, .old]) { [weak self] webView, _ in
            Task { @MainActor in
                guard let self else { return }
                if let absolute = webView.url?.absoluteString, !absolute.isEmpty {
                    self.urlString = absolute
                } else if webView.url == nil && !self.isLoading && self.pendingRequest == nil {
                    if webView.backForwardList.currentItem == nil {
                        self.urlString = ""
                        if self.title == "New Tab" || self.title.isEmpty {
                            self.title = "New Tab"
                        }
                    }
                }
            }
        }
    }

    func syncNavigationState() {
        canGoBack = webView.canGoBack
        canGoForward = webView.canGoForward
        isLoading = webView.isLoading || pendingRequest != nil
        estimatedProgress = webView.isLoading ? webView.estimatedProgress : (isLoading ? estimatedProgress : 0)
        if let absolute = webView.url?.absoluteString {
            urlString = absolute
        }
        if let t = webView.title, !t.isEmpty {
            title = t
        } else if let host = webView.url?.host {
            title = host
        }
    }

    func load(_ request: URLRequest) {
        lastErrorMessage = nil
        if webView.navigationDelegate != nil {
            pendingRequest = nil
            isFlushingPending = false
            isLoading = true
            estimatedProgress = 0
            if let url = request.url {
                urlString = url.absoluteString
            }
            webView.load(request)
        } else {
            pendingRequest = request
            isLoading = true
            estimatedProgress = 0
            if let url = request.url {
                urlString = url.absoluteString
            }
        }
    }

    func load(url: URL) {
        load(URLRequest(url: url))
    }

    func flushPendingLoadIfNeeded() {
        guard !isFlushingPending, let request = pendingRequest else { return }
        isFlushingPending = true
        pendingRequest = nil
        isLoading = true
        estimatedProgress = 0
        webView.load(request)
        isFlushingPending = false
    }

    func clearError() {
        lastErrorMessage = nil
    }

    func cancelPendingLoad() {
        pendingRequest = nil
        isFlushingPending = false
        isLoading = false
        estimatedProgress = 0
    }

    func prepareForClose() {
        webView.stopLoading()
        webView.navigationDelegate = nil
        webView.uiDelegate = nil
        cancelPendingLoad()
        isLoading = false
        estimatedProgress = 0
    }

    var shouldShowWebView: Bool {
        webView.url != nil
            || isLoading
            || pendingRequest != nil
            || lastErrorMessage != nil
    }

    deinit {
        progressObservation?.invalidate()
        canGoBackObservation?.invalidate()
        canGoForwardObservation?.invalidate()
        titleObservation?.invalidate()
        urlObservation?.invalidate()
        loadingObservation?.invalidate()
    }
}
