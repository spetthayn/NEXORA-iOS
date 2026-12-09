import SwiftUI

struct BrowserView: View {
    @EnvironmentObject private var browser: BrowserModel
    @FocusState private var addressFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            if let tab = browser.selectedTab {
                topChrome(tab: tab)
                progressBar(for: tab)
                errorBanner(for: tab)
            }

            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            bottomToolbar
        }
        .background(NEXORAColors.background)
        .sheet(isPresented: $browser.isShowingTabs) {
            TabsView()
                .environmentObject(browser)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $browser.isShowingSettings) {
            SettingsView()
                .environmentObject(browser)
        }
        .sheet(isPresented: $browser.isShowingMenu, onDismiss: {
            browser.consumePendingSheet()
        }) {
            MenuView()
                .environmentObject(browser)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .onChange(of: browser.selectedTabID) { _, _ in
            addressFocused = false
            if let tab = browser.selectedTab {
                browser.addressInput = tab.urlString
                browser.addressDraftBackup = tab.urlString
            }
        }
        .onChange(of: addressFocused) { _, focused in
            if focused {
                browser.addressDraftBackup = browser.addressInput
            }
        }
    }

    private func topChrome(tab: BrowserTab) -> some View {
        VStack(spacing: NEXORASpacing.xs) {
            HStack(spacing: NEXORASpacing.sm) {
                Text("NEXORA")
                    .font(NEXORATypography.brandMark)
                    .tracking(1.6)
                    .foregroundStyle(NEXORAColors.textPrimary)
                Spacer()
                if let host = displayHost(for: tab) {
                    Text(host)
                        .font(NEXORATypography.caption)
                        .foregroundStyle(NEXORAColors.textSecondary)
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, NEXORASpacing.md)
            .padding(.top, NEXORASpacing.xs)

            addressBar(tab: tab)
                .padding(.horizontal, NEXORASpacing.md)
                .padding(.bottom, NEXORASpacing.xs)
        }
        .background {
            Rectangle()
                .fill(.ultraThinMaterial)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(NEXORAColors.glassStrokeSubtle)
                        .frame(height: 0.5)
                }
                .ignoresSafeArea(edges: .top)
        }
    }

    private func addressBar(tab: BrowserTab) -> some View {
        GlassSearchFieldChrome {
            HStack(spacing: NEXORASpacing.xs) {
                Image(systemName: addressFocused ? "magnifyingglass" : lockSymbol(for: tab))
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(NEXORAColors.textSecondary)
                    .frame(width: 20)

                TextField("Search or enter website", text: $browser.addressInput)
                    .font(NEXORATypography.secondary)
                    .focused($addressFocused)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.go)
                    .onSubmit { submitAddress() }
                    .accessibilityLabel("Address or search")

                if addressFocused {
                    if !browser.addressInput.isEmpty {
                        Button {
                            browser.addressInput = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(NEXORAColors.textTertiary)
                        }
                        .accessibilityLabel("Clear")
                    }
                    Button("Cancel") {
                        browser.addressInput = browser.addressDraftBackup
                        addressFocused = false
                    }
                    .font(NEXORATypography.caption)
                    .foregroundStyle(NEXORAColors.brandPrimary)
                } else if tab.isLoading {
                    GlassIconButton(systemName: "xmark", size: 28) {
                        browser.stopLoading()
                    }
                    .accessibilityLabel("Stop")
                } else if tab.shouldShowWebView {
                    GlassIconButton(systemName: "arrow.clockwise", size: 28) {
                        browser.reload()
                    }
                    .accessibilityLabel("Reload")
                }
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        if let tab = browser.selectedTab, tab.shouldShowWebView {
            WebViewContainer(tab: tab)
                .id(tab.id)
        } else {
            HomeView(onSearchRequested: {
                addressFocused = true
            })
        }
    }

    private var bottomToolbar: some View {
        GlassToolbar {
            HStack(spacing: 0) {
                GlassIconButton(
                    systemName: "chevron.left",
                    enabled: browser.selectedTab?.canGoBack ?? false
                ) { browser.goBack() }
                .accessibilityLabel("Back")
                .frame(maxWidth: .infinity)

                GlassIconButton(
                    systemName: "chevron.right",
                    enabled: browser.selectedTab?.canGoForward ?? false
                ) { browser.goForward() }
                .accessibilityLabel("Forward")
                .frame(maxWidth: .infinity)

                GlassIconButton(systemName: "square.on.square") {
                    browser.isShowingTabs = true
                }
                .accessibilityLabel("Tabs, \(browser.tabs.count)")
                .frame(maxWidth: .infinity)

                GlassIconButton(systemName: "ellipsis.circle") {
                    browser.isShowingMenu = true
                }
                .accessibilityLabel("Menu")
                .frame(maxWidth: .infinity)
            }
            .frame(height: NEXORASize.toolbarHeight)
        }
    }

    @ViewBuilder
    private func progressBar(for tab: BrowserTab) -> some View {
        if tab.isLoading {
            ProgressView(value: max(0.02, min(tab.estimatedProgress, 1.0)))
                .progressViewStyle(.linear)
                .tint(NEXORAColors.progress)
                .frame(height: NEXORASize.progressHeight)
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.15), value: tab.estimatedProgress)
        } else {
            Color.clear.frame(height: NEXORASize.progressHeight)
        }
    }

    @ViewBuilder
    private func errorBanner(for tab: BrowserTab) -> some View {
        if let message = tab.lastErrorMessage ?? browser.navigationHint {
            GlassBanner(
                message: message,
                onDismiss: { browser.dismissError() },
                onRetry: tab.lastErrorMessage != nil ? {
                    browser.dismissError()
                    if !browser.addressInput.isEmpty {
                        browser.navigate(browser.addressInput)
                    } else if let url = tab.webView.url {
                        tab.load(url: url)
                    }
                } : nil
            )
        }
    }

    private func submitAddress() {
        browser.navigate(browser.addressInput)
        addressFocused = false
    }

    private func displayHost(for tab: BrowserTab) -> String? {
        guard let url = tab.webView.url, let host = url.host, !host.isEmpty else { return nil }
        return host.replacingOccurrences(of: "www.", with: "")
    }

    private func lockSymbol(for tab: BrowserTab) -> String {
        guard let url = tab.webView.url else { return "magnifyingglass" }
        return url.scheme == "https" ? "lock.fill" : "lock.open"
    }
}
