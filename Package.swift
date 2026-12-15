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
            checksum: "af72b77d255db91614cc5a6deed5aff426f05bce0909dc93f67ec66fd694f068"),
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
