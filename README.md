# NEXORA — native iOS browser

NEXORA is a SwiftUI browser for iPhone and iPad, powered by WebKit.

**Version:** 1.1.0  
**Slogan:** Beyond Browsing.

## Repository

https://github.com/spetthayn/NEXORA-iOS

## Build (local)

1. Open `NEXORA.xcodeproj` in Xcode 15+
2. Select scheme **NEXORA**
3. Set your Team + unique Bundle Identifier
4. Run on iOS 17+ simulator or device

## CI (GitHub Actions)

Workflow: `.github/workflows/ios-build.yml`

- **Always:** builds for **iOS Simulator** and uploads `.app` zip as artifact
- **Optional IPA:** runs only if repository secrets for Apple signing are set:
  - `BUILD_CERTIFICATE_BASE64`
  - `P12_PASSWORD`
  - `PROVISIONING_PROFILE_BASE64`
  - `KEYCHAIN_PASSWORD`
  - `APPLE_TEAM_ID`
  - `BUNDLE_ID` (optional)

Without those secrets, **no installable device IPA** is produced (Apple requires code signing).

## Included

- WKWebView browsing, tabs, liquid-glass UI
- Theme (System / Light / Dark)
- Custom App Icon asset

## Not included

Bookmarks, history persistence, private mode, VPN, AI, accounts.
