# NEXORA — native iOS browser

NEXORA is a SwiftUI browser shell for iPhone and iPad, powered by WebKit. The current build focuses on reliable browsing, independent tabs, a clean liquid-glass interface and lightweight local preferences.

## Included
- WKWebView browsing with address entry and web search
- Back / forward / reload / stop controls and loading progress
- Tab overview with independent selection and close actions
- Home shortcuts, menu and appearance settings
- System / Light / Dark theme selection saved on the device
- Custom universal iOS app icon

## Not included in this release
Bookmarks, persistent history, private mode, downloads, extensions, VPN/proxy, AI assistant, accounts or cloud services. The menu labels reserved for later phases are intentionally non-interactive.

## Build
Requires macOS and Xcode 15 or newer. Open `NEXORA.xcodeproj`, select the `NEXORA` scheme, set a unique Bundle Identifier and your signing team, then run on an iOS 17+ simulator or device. See `docs/BUILD_GUIDE.md`.

## CI
GitHub Actions (`.github/workflows/ios-build.yml`):
- push/main & workflow_dispatch → simulator build artifact
- workflow_dispatch + Apple signing secrets → signed IPA artifact

## Project status
The source archive has received static checks, but this environment cannot run Xcode or install the app on an iPhone. A successful Xcode build and device test are still required before calling this release runtime-verified.
