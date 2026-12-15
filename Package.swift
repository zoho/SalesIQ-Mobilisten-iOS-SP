// swift-tools-version: 5.10
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription
let mobilisten_version = "11.2.1"
let package = Package(
    name: "Mobilisten",
    platforms: [
        .iOS(.v15),
        .macCatalyst(.v15)
    ],
    products: [
        .library(
            name: "Mobilisten",
            targets: ["Mobilisten", "MobilistenCore", "MobilistenCallsCore", "AVCallKitBridge"]),

        .library(
            name: "MobilistenCalls",
            targets: ["MobilistenCalls", "MeetingClient", "WebRTCExtras", "WebRTC"]),

        .library(
            name: "MobilistenNotification",
            targets: ["MobilistenNotification"]),

        .library(
            name: "MobilistenNotificationContent",
            targets: ["MobilistenNotificationContent"]),
    ],
    targets: [
        .binaryTarget(
            name: "Mobilisten",
            url: "https://github.com/zoho/SalesIQ-Mobilisten-iOS-SP/releases/download/\(mobilisten_version)/MobilistenMain.zip",
            checksum: "7516a67a5c1b6cb8b64bdfdacd3b5987bea566ee30c1ce97b4d316269028aa9a"),
        .binaryTarget(
            name: "MobilistenCore",
            path: "Frameworks/MobilistenCore.zip"),
        .binaryTarget(
            name: "MobilistenCallsCore",
            path: "Frameworks/MobilistenCallsCore.zip"),
        .binaryTarget(
            name: "AVCallKitBridge",
            path: "Frameworks/AVCallKitBridge.zip"),

        .binaryTarget(
            name: "MobilistenNotification",
            path: "Frameworks/MobilistenNotification.zip"),
        .binaryTarget(
            name: "MobilistenNotificationContent",
            path: "Frameworks/MobilistenNotificationContent.zip"),

        .binaryTarget(
            name: "MobilistenCalls",
            path: "Frameworks/MobilistenCalls.zip"),
        .binaryTarget(
            name: "MeetingClient",
            path: "Frameworks/MeetingClient.zip"),
        .binaryTarget(
            name: "WebRTCExtras",
            path: "Frameworks/WebRTCExtras.zip"),
        .binaryTarget(
            name: "WebRTC",
            path: "Frameworks/WebRTC.zip"),
    ]
)
