import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var browser: BrowserModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Theme", selection: $browser.theme) {
                        ForEach(BrowserModel.ThemeChoice.allCases) { choice in
                            Text(choice.label).tag(choice)
                        }
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                } header: {
                    GlassSectionHeader(title: "Appearance")
                }

                Section {
                    LabeledContent("Browser", value: "NEXORA")
                    LabeledContent("Version", value: "1.1.0")
                    LabeledContent("Build", value: "1.1.0")
                    Text("NEXORA is a native iOS/iPadOS browser. Bookmarks, history and advanced privacy controls will arrive in later phases.")
                        .font(NEXORATypography.caption)
                        .foregroundStyle(NEXORAColors.textSecondary)
                } header: {
                    GlassSectionHeader(title: "About")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
