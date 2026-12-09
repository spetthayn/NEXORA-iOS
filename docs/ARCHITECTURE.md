# Architecture — NEXORA iOS

## Overview

NEXORA is a native SwiftUI browser for iPhone and iPad using WKWebView.

## Core types

- `NEXORAApp` — app entry, owns `BrowserModel`
- `BrowserModel` — tabs, navigation, theme, sheet routing
- `BrowserTab` — one `WKWebView` per tab, KVO, pending load queue
- `WebViewContainer` — UIViewRepresentable bridge + navigation policy
- Views: `BrowserView`, `HomeView`, `TabsView`, `MenuView`, `SettingsView`
- Design system: colors, typography, metrics, glass styles/components

## Lifecycle notes

Load requests issued before the SwiftUI representable attaches are queued on `pendingRequest` and flushed after delegates are set. Tab close clears delegates and stops loading.

## Navigation policy

Only `http`, `https`, and `about` navigations are allowed. Search queries are encoded via `URLComponents` + `URLQueryItem`.
