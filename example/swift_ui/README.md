![Platform](https://img.shields.io/badge/platform-iOS%2015%2B-black.svg)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-orange.svg)
![Mobilisten](https://img.shields.io/badge/Mobilisten-11.2.0-1a73e8.svg)
![MobilistenCalls](https://img.shields.io/badge/MobilistenCalls-1.4.0-1a73e8.svg)

# Mobilisten sample app — iOS (SwiftUI)

A unified showcase of the Zoho SalesIQ Mobilisten SDK for iOS, built with SwiftUI. The app walks
through every major capability of the SDK — live chat, calls, the visitor API, the launcher,
knowledge base, help center, notifications, and events — across eleven purpose-built screens that
share one design system.

The SDK is initialized automatically at app launch and push registration is automatic; the UI only
reports status and lets you exercise each API. Nothing here uses deprecated APIs.

## Features

Eleven screens, in a fixed order, each mapping to a slice of the SDK:

1. **Home** — dashboard for every module, with a hero that reflects the automatic SDK init status.
2. **Core & configuration** — global runtime configuration and live init status. No manual init
   button; startup is automatic.
3. **Launcher** — launcher visibility modes, drag-to-dismiss, operator image, and position.
4. **Visitor** — full visitor profile via `updateProfile`, plus registration/deregistration.
5. **Chat** — start conversations and toggle chat-window components.
6. **Calls** — audio/video call entry points and live call state via MobilistenCalls.
7. **Knowledge base** — browse and search self-service articles and categories.
8. **Homepage & help center** — homepage widget visibility and the AI/agent-backed help center.
9. **Notifications** — push status (registered automatically), in-app notification toggle, action
   source, and the last received payload.
10. **Events console** — a live feed of every SDK event across chat, calls, launcher, KB, and
    notifications.
11. **Settings** — set your App key / Access key, choose light / dark / system appearance, and view
    the SDK version.

## Prerequisites

- Xcode 15 or newer and iOS 15 or newer.
- A Zoho SalesIQ account with an App key and Access key for your bundle identifier.

Dependencies come through Swift Package Manager, from the
[`SalesIQ-Mobilisten-iOS-SP`](https://github.com/zoho/SalesIQ-Mobilisten-iOS-SP) package pinned to
11.2.0: `Mobilisten` 11.2.0 and `MobilistenCalls` 1.4.0 for the app, `MobilistenNotification` and
`MobilistenNotificationContent` for the extension targets. There is no Podfile.

## Install and run

```sh
cd swift_ui
open Sample-SwiftUI.xcodeproj
```

Xcode resolves the package on first open (it downloads the binary frameworks from GitHub, so the
first resolve needs a network connection). Select the `Sample-SwiftUI` scheme and run. The project ships
with generic bundle ids and no signing team, so set your own team in the target's Signing &
Capabilities before running on a device. Calls features are best exercised on a physical device.

## Adding your App key and Access key

The app ships with placeholder credentials (`<YOUR_APP_KEY>` / `<YOUR_ACCESS_KEY>`, defined in
`Sources/Core/SettingsStore.swift`) and starts in a graceful "keys required" state until you provide
real keys.

- **Recommended:** open the **Settings** screen in the running app, paste your App key and Access
  key, and save. They are persisted (via `@AppStorage`) and used on the next launch.
- Initialization happens automatically at app launch in `SampleApp.init`, which calls
  `SDKManager.shared.bootstrap()` with the stored keys.

Generate keys for your bundle id from the SalesIQ portal.

## Notification extensions

The project has two extension targets next to the app, so SalesIQ pushes are handled before the
app runs and chat photos and videos show on long press:

| Target | Package product | What it does |
|--------|-----------------|--------------|
| `NotificationService` | `MobilistenNotification` | Sets the sender name and message text, reports delivery, and queues chat pushes for the app. |
| `NotificationContent` | `MobilistenNotificationContent` | The expanded view on long press. `NotificationViewController` subclasses the SDK's view controller and sets its download-ring colour. |

Each extension links only its own product, never `Mobilisten`. The app target links both extension
products as well: package frameworks are dynamic and Xcode embeds them only in the app, so that is
what puts them in `Frameworks/` where the extensions load them from.

The app and both extensions share one App Group, `group.<app bundle id>.mobilisten`, which is the
group the SDK looks for by default. When you change the app's bundle identifier:

1. Give the extensions `<app bundle id>.NotificationService` and
   `<app bundle id>.NotificationContent` as bundle identifiers.
2. Update the App Group in all three `.entitlements` files to match, and set your team on all three
   targets.

Test on a device: the Simulator hands an extension the App Group even without the entitlement.
The app also registers the `GRPCHATMSG` and `INVITE` notification categories at launch, which is
what makes the **Reply**, **Accept** and **Decline** buttons appear.

## Screenshots

Placeholder references — drop images in `screenshots/` to populate this section.

| Home | Visitor | Settings |
|---|---|---|
| ![Home](screenshots/home-light.png) | ![Visitor](screenshots/visitor.png) | ![Settings](screenshots/settings.png) |

## Design system

All six Mobilisten sample apps (React Native, Android/Compose, Flutter, Cordova, iOS SwiftUI, iOS
UIKit) share a single design system — one token set for color, spacing, and type, and the same
component vocabulary and eleven-screen inventory. No screen hardcodes a color, size, or font value;
everything comes from `../Shared/DesignTokens.swift`.

## Light and dark mode

The app follows the OS appearance by default and provides a light / dark / system override in
**Settings**. Every color token is defined as a light/dark pair pre-checked for WCAG-AA contrast.
