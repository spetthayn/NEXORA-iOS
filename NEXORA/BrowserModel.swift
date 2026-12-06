import Foundation
import SwiftUI
import WebKit

/// Central browser state. Owns the list of tabs and high-level navigation commands.
@MainActor
final class BrowserModel: ObservableObject {
    @Published var tabs: [BrowserTab] = []
    @Published var selectedTabID: UUID?
    @Published var addressInput: String = ""
    @Published var isShowingTabs = false
    @Published var isShowingSettings = false
    @Published var isShowingMenu = false
    @Published var theme: ThemeChoice = .system {
        didSet {
            UserDefaults.standard.set(theme.rawValue, forKey: Self.themeDefaultsKey)
        }
    }

    private static let themeDefaultsKey = "nexora.appearance.theme"

    /// Sheet to present after the current sheet dismisses (avoids asyncAfter races).
    @Published var sheetToPresentAfterDismiss: SheetKind? = nil

    /// Draft used while the address field is focused so Cancel can restore the previous URL.
    var addressDraftBackup: String = ""

    @Published var navigationHint: String? = nil

    enum SheetKind: Equatable {
        case tabs
        case settings
    }

    enum ThemeChoice: String, CaseIterable, Identifiable {
        case system, light, dark
        var id: String { rawValue }
        var label: String {
            switch self {
            case .system: return "System"
            case .light: return "Light"
            case .dark: return "Dark"
            }
        }
    }

    var colorScheme: ColorScheme? {
        switch theme {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    var selectedTab: BrowserTab? {
        tabs.first(where: { $0.id == selectedTabID })
    }

    init() {
        if let storedTheme = UserDefaults.standard.string(forKey: Self.themeDefaultsKey),
           let restoredTheme = ThemeChoice(rawValue: storedTheme) {
            theme = restoredTheme
        }
        createTab()
    }

    // MARK: - Tab management

    func createTab(load url: URL? = nil) {
        let tab = BrowserTab()
        tabs.append(tab)
        selectedTabID = tab.id
        addressInput = ""
        addressDraftBackup = ""
        navigationHint = nil
        if let url {
            tab.load(url: url)
            addressInput = url.absoluteString
            addressDraftBackup = addressInput
        }
    }

    func selectTab(_ tab: BrowserTab) {
        guard tabs.contains(where: { $0.id == tab.id }) else { return }
        selectedTabID = tab.id
        addressInput = tab.urlString
        addressDraftBackup = tab.urlString
        navigationHint = nil
        tab.clearError()
    }

    func closeTab(_ tab: BrowserTab) {
        tab.prepareForClose()
        let wasSelected = selectedTabID == tab.id
        tabs.removeAll { $0.id == tab.id }
        if tabs.isEmpty {
            createTab()
        } else if wasSelected {
            let next = tabs.last!
            selectedTabID = next.id
            addressInput = next.urlString
            addressDraftBackup = next.urlString
        }
        navigationHint = nil
    }

    // MARK: - Navigation

    func navigate(_ text: String) {
        guard let tab = selectedTab else { return }

        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            navigationHint = "Enter a website or search query."
            return
        }

        navigationHint = nil
        tab.clearError()

        guard let url = resolveURL(from: trimmed) else {
            navigationHint = "Could not understand this address."
            return
        }

        addressInput = url.absoluteString
        addressDraftBackup = addressInput
        tab.load(url: url)
    }

    /// Only http/https navigations or Google search. Rejects other schemes.
    func resolveURL(from text: String) -> URL? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        if let candidate = URL(string: trimmed),
           let scheme = candidate.scheme?.lowercased() {
            if scheme == "http" || scheme == "https" {
                return candidate.host != nil ? candidate : nil
            }
            return nil
        }

        if trimmed.contains("."), !trimmed.contains(" "), !trimmed.contains("://") {
            if let url = URL(string: "https://" + trimmed), url.host != nil {
                return url
            }
        }

        var components = URLComponents()
        components.scheme = "https"
        components.host = "www.google.com"
        components.path = "/search"
        components.queryItems = [URLQueryItem(name: "q", value: trimmed)]
        return components.url
    }

    func goBack() {
        guard let tab = selectedTab, tab.canGoBack else { return }
        tab.webView.goBack()
        tab.syncNavigationState()
    }

    func goForward() {
        guard let tab = selectedTab, tab.canGoForward else { return }
        tab.webView.goForward()
        tab.syncNavigationState()
    }

    func reload() {
        guard let tab = selectedTab else { return }
        tab.clearError()
        if tab.webView.url != nil {
            tab.isLoading = true
            tab.estimatedProgress = 0
            tab.webView.reload()
        } else if let pending = tab.pendingRequest {
            tab.load(pending)
        } else if !tab.urlString.isEmpty, let url = URL(string: tab.urlString),
                  let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https" {
            tab.load(url: url)
        }
    }

    func stopLoading() {
        guard let tab = selectedTab else { return }
        tab.webView.stopLoading()
        tab.cancelPendingLoad()
        tab.syncNavigationState()
    }

    func reloadOrStop() {
        guard let tab = selectedTab else { return }
        if tab.isLoading || tab.pendingRequest != nil {
            stopLoading()
        } else {
            reload()
        }
    }

    func dismissError() {
        selectedTab?.clearError()
        navigationHint = nil
    }

    func presentAfterMenuDismiss(_ kind: SheetKind) {
        sheetToPresentAfterDismiss = kind
        isShowingMenu = false
    }

    func consumePendingSheet() {
        guard let kind = sheetToPresentAfterDismiss else { return }
        sheetToPresentAfterDismiss = nil
        switch kind {
        case .tabs:
            isShowingTabs = true
        case .settings:
            isShowingSettings = true
        }
    }
}
