import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var browser: BrowserModel
    var onSearchRequested: (() -> Void)? = nil
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    /// Built-in suggestions only — not user bookmarks (no persistence in Phase 1).
    private let suggestions: [(title: String, host: String, url: String)] = [
        ("Apple", "apple.com", "https://www.apple.com"),
        ("Wikipedia", "wikipedia.org", "https://www.wikipedia.org"),
        ("Swift.org", "swift.org", "https://www.swift.org"),
        ("GitHub", "github.com", "https://github.com")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: NEXORASpacing.lg) {
                Spacer(minLength: NEXORASpacing.xxl)

                VStack(spacing: NEXORASpacing.xs) {
                    Text("NEXORA")
                        .font(NEXORATypography.brandHero)
                        .tracking(4)
                        .foregroundStyle(NEXORAColors.textPrimary)
                    Text("Beyond Browsing.")
                        .font(NEXORATypography.subtitle)
                        .foregroundStyle(NEXORAColors.textSecondary)
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 12)

                Button {
                    onSearchRequested?()
                } label: {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(NEXORAColors.textSecondary)
                        Text("Search the web")
                            .foregroundStyle(NEXORAColors.textSecondary)
                        Spacer()
                    }
                    .font(NEXORATypography.body)
                    .padding(.horizontal, NEXORASpacing.md)
                    .padding(.vertical, NEXORASpacing.md)
                    .glassPanel(cornerRadius: NEXORARadius.xl, strong: true)
                }
                .buttonStyle(GlassPressButtonStyle())
                .padding(.horizontal, NEXORASpacing.lg)
                .accessibilityLabel("Search the web")
                .accessibilityHint("Focuses the address bar")

                VStack(alignment: .leading, spacing: NEXORASpacing.sm) {
                    Text("Suggested")
                        .font(NEXORATypography.caption)
                        .foregroundStyle(NEXORAColors.textSecondary)
                        .padding(.horizontal, NEXORASpacing.lg)

                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: NEXORASpacing.sm),
                            GridItem(.flexible(), spacing: NEXORASpacing.sm)
                        ],
                        spacing: NEXORASpacing.sm
                    ) {
                        ForEach(suggestions, id: \.url) { item in
                            Button {
                                browser.navigate(item.url)
                            } label: {
                                suggestionCard(title: item.title, host: item.host)
                            }
                            .buttonStyle(GlassPressButtonStyle())
                        }
                    }
                    .padding(.horizontal, NEXORASpacing.lg)
                }
                .opacity(appeared ? 1 : 0)

                Text("Suggestions are built-in shortcuts, not saved bookmarks.")
                    .font(NEXORATypography.caption2)
                    .foregroundStyle(NEXORAColors.textTertiary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, NEXORASpacing.xl)

                Spacer(minLength: NEXORASpacing.xxl)
            }
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .onAppear {
            if reduceMotion {
                appeared = true
            } else {
                withAnimation(.easeOut(duration: 0.45)) {
                    appeared = true
                }
            }
        }
    }

    private func suggestionCard(title: String, host: String) -> some View {
        VStack(alignment: .leading, spacing: NEXORASpacing.xs) {
            ZStack {
                Circle()
                    .fill(NEXORAColors.brandPrimary.opacity(0.15))
                    .frame(width: 36, height: 36)
                Text(String(title.prefix(1)))
                    .font(NEXORATypography.bodyEmphasized)
                    .foregroundStyle(NEXORAColors.brandPrimary)
            }
            Text(title)
                .font(NEXORATypography.bodyEmphasized)
                .foregroundStyle(NEXORAColors.textPrimary)
                .lineLimit(1)
            Text(host)
                .font(NEXORATypography.caption2)
                .foregroundStyle(NEXORAColors.textSecondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(NEXORASpacing.md)
        .glassCard(cornerRadius: NEXORARadius.lg)
    }
}
