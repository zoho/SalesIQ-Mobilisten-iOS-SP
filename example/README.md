![Platform](https://img.shields.io/badge/platform-iOS%2015%2B-black.svg)
![Mobilisten](https://img.shields.io/badge/Mobilisten-11.2.0-1a73e8.svg)
![MobilistenCalls](https://img.shields.io/badge/MobilistenCalls-1.4.0-1a73e8.svg)

# Mobilisten sample apps — iOS

Two iOS showcases of the Zoho SalesIQ Mobilisten SDK, one per UI framework. Both apps implement the
same eleven-screen tour of the SDK — live chat, calls, the visitor API, the launcher, knowledge
base, help center, notifications, and events — and share a single design system and set of design
tokens.

- **[SwiftUI sample](swift_ui/README.md)** — the SwiftUI implementation.
- **[UIKit sample](uikit/README.md)** — the UIKit implementation.

Shared assets and the design token source live in [`Shared/`](Shared) (`DesignTokens.swift`,
`Assets.xcassets`).

## At a glance

- iOS 15 or newer, Xcode 15 or newer. No CocoaPods: the SDK comes in through Swift Package Manager.
- Dependency: the [`SalesIQ-Mobilisten-iOS-SP`](https://github.com/zoho/SalesIQ-Mobilisten-iOS-SP)
  package pinned to 11.2.0, which ships `Mobilisten` 11.2.0 and `MobilistenCalls` 1.4.0.
- In each sample: open the `.xcodeproj`, let Xcode resolve the package, and run.
- Both apps ship placeholder credentials and start in a "keys required" state; add your App key and
  Access key from the in-app **Settings** screen.
- Each project also has `NotificationService` and `NotificationContent` extension targets, which
  link the `MobilistenNotification` and `MobilistenNotificationContent` package products.

See each sample's README for full prerequisites, run steps, and how to add your keys.

## Design system

All six Mobilisten sample apps (React Native, Android/Compose, Flutter, Cordova, iOS SwiftUI, iOS
UIKit) share a single design system — one token set for color, spacing, and type, and the same
component vocabulary and eleven-screen inventory. On iOS both samples read from
[`Shared/DesignTokens.swift`](Shared/DesignTokens.swift); no screen hardcodes a color, size, or font
value.

## Light and dark mode

Both apps follow the OS appearance by default and provide a light / dark / system override in
**Settings**. Every color token is defined as a light/dark pair pre-checked for WCAG-AA contrast.
