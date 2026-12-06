# Build guide — NEXORA

## Requirements

- macOS with Xcode 15 or 16
- iOS 17.0+ deployment target
- Apple Developer account for device signing

## Open and run

1. Open `NEXORA.xcodeproj`
2. Select scheme **NEXORA**
3. Signing & Capabilities → Team + unique Bundle ID
4. Choose simulator or device → Run

## CI

GitHub Actions builds for simulator by default. Device IPA requires signing secrets (see README).
