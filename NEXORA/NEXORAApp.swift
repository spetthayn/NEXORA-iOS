import SwiftUI

@main
struct NEXORAApp: App {
    @StateObject private var browser = BrowserModel()

    var body: some Scene {
        WindowGroup {
            BrowserView()
                .environmentObject(browser)
                .preferredColorScheme(browser.colorScheme)
        }
    }
}
