[![Platform](https://img.shields.io/badge/platforms-iOS-orange.svg)](https://github.com/zoho/SalesIQ-Mobilisten-iOS-SP)
[![SupportedLanguages](https://img.shields.io/badge/languages-Swift%20%7C%20%20ObjectiveC-green.svg)](https://www.zoho.com/salesiq/help/developer-guides/mobilisten/ios/intro)
[![Version](https://img.shields.io/badge/version-11.2.0-blue.svg)](https://github.com/zoho/SalesIQ-Mobilisten-iOS-SP/releases/tag/11.2.0)

# Swift Package for SalesIQ Mobilisten iOS SDK

Connect with your customers at every step of their journey. With Mobilisten, offer seamless in-app live chat and voice call support through Mobilisten Calls. Empower users to reach you instantly from any screen within your app, get their queries resolved in real time, and make smarter, faster purchase decisions.

## Installation

Mobilisten supports iOS 15 and later.

### CocoaPods

> [!WARNING]
> CocoaPods support is deprecated. We no longer publish new versions of the `Mobilisten` pod to the CocoaPods trunk, which became [read-only](https://blog.cocoapods.org/CocoaPods-Specs-Repo/) on 2 December 2026. Starting with 11.2.0, new versions are published only through [Swift Package Manager](#swift-package-manager) and as downloadable frameworks for [manual installation](#manual-installation). Versions already published to CocoaPods will continue to install as normal.

### Swift Package Manager

1. In Xcode, open **File → Add Package Dependencies…** (or the **Package Dependencies** tab of your project settings).
2. Enter `https://github.com/zoho/SalesIQ-Mobilisten-iOS-SP` as the package URL and click **Add Package**.
3. Choose the latest release (`11.2.0`) under **Dependency Rule**.
4. Under **Choose Package Products**, assign each product to the target that needs it (see below) and click **Add Package**.
5. The installation is now complete 🎉 🥳

![Choose Package Products dialog in Xcode](assets/package-products.png)

The package ships four products. Add each one only to the target shown:

| Package Product | Add to Target | When |
| --- | --- | --- |
| `Mobilisten` | Your **app** target | Always required. |
| `MobilistenCalls` | Your **app** target | Only if you use audio call support. Requires `Mobilisten`. |
| `MobilistenNotification` | Your **Notification Service Extension** target | Only if you use the SDK's rich push notifications. |
| `MobilistenNotificationContent` | Your **Notification Content Extension** target | Only if you use the SDK's custom notification UI. |

> Note: Do not add `MobilistenNotification` or `MobilistenNotificationContent` to the app target, and do not add `Mobilisten` to the extension targets. Each product is built for the target it is listed against.

### Manual Installation

You can also add the Mobilisten frameworks to your project manually:

| Zip | Contains | Download |
| --- | --- | --- |
| Mobilisten | `Mobilisten` with its three core libraries `MobilistenCore`, `MobilistenCallsCore` and `AVCallKitBridge`, plus `MobilistenNotification` and `MobilistenNotificationContent` | [Download](https://github.com/zoho/SalesIQ-Mobilisten-iOS-SP/releases/download/11.2.0/Mobilisten.zip) |
| MobilistenCalls | `MobilistenCalls` and its dependencies (only if you use audio call support) | [Download](https://github.com/zoho/SalesIQ-Mobilisten-iOS-SP/releases/download/11.2.0/MobilistenCalls.zip) |

1. Download the Mobilisten zip, and the MobilistenCalls zip if you need audio calls, then extract them.
2. Drag the `.xcframework` bundles into your project, matching the same target mapping as the table above:
   - `Mobilisten.xcframework`, `MobilistenCore.xcframework`, `MobilistenCallsCore.xcframework` and `AVCallKitBridge.xcframework` (plus everything from the MobilistenCalls zip, if needed) into your app target.
   - `MobilistenNotification.xcframework` into your Notification Service Extension target.
   - `MobilistenNotificationContent.xcframework` into your Notification Content Extension target.
3. In each target's **General → Frameworks, Libraries, and Embedded Content**, set the frameworks to **Embed & Sign**.

## Getting the keys

Mobilisten comes with a set of highly configurable APIs to suit your needs. Register your app's Bundle ID via the SalesIQ Console to generate the `App` and `Access` keys for Mobilisten.

## Initializing Mobilisten

Use the `ZohoSalesIQ.initWithAppKey(:accessKey:completion:)` API to initialize Mobilisten.

Use the `ZohoSalesIQCalls.initialise()` API to initialize Mobilisten Calls.

```swift
import Mobilisten
import MobilistenCalls // Only if using audio call support

// Initialize MobilistenCalls (only if you're using it)
ZohoSalesIQCalls.initialise()

ZohoSalesIQ.initWithAppKey("app_key", accessKey: "access_key") { error in
    if error == nil {
       // Initialization successful
    } else {
      // Initialization failed, handle error
    }
}
```

## Documentation

The full developer guide, including installation, push notifications, and the complete API reference, is available at
[https://www.zoho.com/salesiq/help/developer-guides/mobilisten/ios/intro](https://www.zoho.com/salesiq/help/developer-guides/mobilisten/ios/intro).
