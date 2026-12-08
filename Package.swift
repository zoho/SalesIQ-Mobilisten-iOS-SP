// swift-tools-version: 5.10
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription
let mobilisten_version = "v11.2.0"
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
            checksum: "84c7d55553039c2419ffc6d26baac5d784fd7fbff05f47a44acb931078f9bc38"),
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
