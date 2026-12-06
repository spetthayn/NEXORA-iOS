import SwiftUI

/// Main browser menu. Only actions that exist today are interactive.
struct MenuView: View {
    @EnvironmentObject private var browser: BrowserModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    menuRow(title: "New Tab", systemImage: "plus.square") {
                        browser.createTab()
                        dismiss()
                    }
                    menuRow(title: "Tabs", systemImage: "square.on.square") {
                        browser.presentAfterMenuDismiss(.tabs)
                        dismiss()
                    }
                    menuRow(title: "Settings", systemImage: "gearshape") {
                        browser.presentAfterMenuDismiss(.settings)
                        dismiss()
                    }
                }

                Section {
                    unavailableRow(title: "Bookmarks", systemImage: "bookmark", note: "Coming later")
                    unavailableRow(title: "History", systemImage: "clock", note: "Coming later")
                    unavailableRow(title: "Downloads", systemImage: "arrow.down.circle", note: "Coming later")
                    unavailableRow(title: "Privacy", systemImage: "hand.raised", note: "Coming later")
                } header: {
                    Text("Later phases")
                } footer: {
                    Text("These items are reserved for future releases and are not available yet.")
                        .font(NEXORATypography.caption2)
                }
            }
            .navigationTitle("Menu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func menuRow(title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .foregroundStyle(NEXORAColors.textPrimary)
        }
        .accessibilityLabel(title)
    }

    private func unavailableRow(title: String, systemImage: String, note: String) -> some View {
        HStack {
            Label(title, systemImage: systemImage)
                .foregroundStyle(NEXORAColors.textTertiary)
            Spacer()
            Text(note)
                .font(NEXORATypography.caption2)
                .foregroundStyle(NEXORAColors.textTertiary)
        }
        .accessibilityLabel("\(title), \(note)")
        .accessibilityAddTraits(.isStaticText)
    }
}
