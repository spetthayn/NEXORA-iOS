import SwiftUI

struct TabsView: View {
    @EnvironmentObject private var browser: BrowserModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var sizeClass

    private var columns: [GridItem] {
        if sizeClass == .regular {
            return [
                GridItem(.flexible(), spacing: NEXORASpacing.sm),
                GridItem(.flexible(), spacing: NEXORASpacing.sm),
                GridItem(.flexible(), spacing: NEXORASpacing.sm)
            ]
        }
        return [
            GridItem(.flexible(), spacing: NEXORASpacing.sm),
            GridItem(.flexible(), spacing: NEXORASpacing.sm)
        ]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: NEXORASpacing.sm) {
                    ForEach(browser.tabs) { tab in
                        TabCardView(
                            tab: tab,
                            isSelected: tab.id == browser.selectedTabID,
                            onSelect: {
                                browser.selectTab(tab)
                                dismiss()
                            },
                            onClose: {
                                browser.closeTab(tab)
                            }
                        )
                    }
                }
                .padding(NEXORASpacing.md)
            }
            .background(NEXORAColors.background)
            .navigationTitle("Tabs · \(browser.tabs.count)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        browser.createTab()
                        dismiss()
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("New Tab")
                }
            }
        }
    }
}

/// Card with independent select and close hit targets (no nested Buttons).
private struct TabCardView: View {
    @ObservedObject var tab: BrowserTab
    let isSelected: Bool
    let onSelect: () -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: NEXORASpacing.xs) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: NEXORARadius.sm, style: .continuous)
                    .fill(NEXORAColors.brandPrimary.opacity(0.12))
                    .frame(height: 72)
                    .overlay {
                        Image(systemName: tab.shouldShowWebView ? "globe" : "plus.square.dashed")
                            .font(.system(size: 28, weight: .light))
                            .foregroundStyle(NEXORAColors.brandPrimary.opacity(0.8))
                    }
                    .contentShape(Rectangle())
                    .onTapGesture(perform: onSelect)
                    .accessibilityAddTraits(.isButton)
                    .accessibilityLabel(accessibilityTitle)
                    .accessibilityHint("Opens this tab")

                Button(action: onClose) {
                    Image(systemName: "xmark.circle.fill")
                        .symbolRenderingMode(.hierarchical)
                        .font(.system(size: 22))
                        .foregroundStyle(NEXORAColors.textSecondary)
                        .padding(8)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close \(accessibilityTitle)")
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(tab.title)
                    .font(NEXORATypography.bodyEmphasized)
                    .foregroundStyle(NEXORAColors.textPrimary)
                    .lineLimit(1)
                Text(tab.urlString.isEmpty ? "New Tab" : compactHost(tab.urlString))
                    .font(NEXORATypography.caption2)
                    .foregroundStyle(NEXORAColors.textSecondary)
                    .lineLimit(1)
                if isSelected {
                    Text("Current")
                        .font(NEXORATypography.caption2)
                        .foregroundStyle(NEXORAColors.brandPrimary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .onTapGesture(perform: onSelect)
            .accessibilityHidden(true)
        }
        .padding(NEXORASpacing.sm)
        .glassCard(cornerRadius: NEXORARadius.lg)
        .overlay {
            if isSelected {
                RoundedRectangle(cornerRadius: NEXORARadius.lg, style: .continuous)
                    .strokeBorder(NEXORAColors.brandPrimary.opacity(0.45), lineWidth: 1.5)
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var accessibilityTitle: String {
        tab.title.isEmpty ? "New Tab" : tab.title
    }

    private func compactHost(_ urlString: String) -> String {
        if let url = URL(string: urlString), let host = url.host {
            return host.replacingOccurrences(of: "www.", with: "")
        }
        return urlString
    }
}
