//
//  AppDelegate.swift
//  Sample-SwiftUI
//
//  Standard APNs + UNUserNotificationCenter path. Push registration is automatic —
//  there is no register button in the UI. Chat push flows through
//  `processNotificationWithInfo` / `handlePushNotificationAction`; call VoIP through
//  `enableVoIP` / `handleVOIPNotificationAction`.
//
//  The NotificationService and NotificationContent extension targets handle SalesIQ pushes
//  before the app runs and show chat media on long press.
//

import UIKit
import UserNotifications
import Mobilisten
import MobilistenCalls

final class AppDelegate: NSObject, UIApplicationDelegate {

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        // Ask for notification permission and register for remote notifications on the
        // standard APNs path. The token is handed to the SDK in didRegister... below.
        UNUserNotificationCenter.current().delegate = self
        registerNotificationCategories()
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            EventsStore.shared.push("notificationAuthorization", payload: ["granted": granted], source: .notification)
            if granted {
                DispatchQueue.main.async { application.registerForRemoteNotifications() }
            }
        }
        return true
    }

    // MARK: - Notification categories

    /// iOS shows a notification's buttons only for categories the app registers: Reply on chat
    /// messages, Accept / Decline on call invitations. `handlePushNotificationAction` relies on
    /// these action identifiers, so keep them as they are.
    private func registerNotificationCategories() {
        let reply = UNTextInputNotificationAction(identifier: "Reply", title: "Reply", options: [],
                                                  textInputButtonTitle: "Send", textInputPlaceholder: "Message")
        let chat = UNNotificationCategory(identifier: "GRPCHATMSG", actions: [reply],
                                          intentIdentifiers: [], options: [])

        let accept = UNNotificationAction(identifier: "Accept", title: "Accept", options: [.foreground])
        let decline = UNNotificationAction(identifier: "Decline", title: "Decline", options: [.destructive])
        let invite = UNNotificationCategory(identifier: "INVITE", actions: [accept, decline],
                                            intentIdentifiers: [], options: [])

        UNUserNotificationCenter.current().setNotificationCategories([chat, invite])
    }

    // MARK: - APNs token

    func application(_ application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        SDKManager.shared.registerPush(deviceToken: deviceToken)
    }

    func application(_ application: UIApplication,
                     didFailToRegisterForRemoteNotificationsWithError error: Error) {
        SDKManager.shared.registerPushFailed(error)
    }

    // MARK: - Silent / data push

    func application(_ application: UIApplication,
                     didReceiveRemoteNotification userInfo: [AnyHashable: Any],
                     fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        // Check whether this push payload belongs to the SalesIQ SDK.
        if ZohoSalesIQ.isMobilistenNotification(userInfo) {
            // Hand the payload to the SDK so it can show/update the chat notification.
            ZohoSalesIQ.processNotificationWithInfo(userInfo)
            EventsStore.shared.push("remoteNotificationReceived", payload: userInfo as? [String: Any], source: .notification)
        }
        // Let the calls module handle any incoming VoIP call payload.
        ZohoSalesIQCalls.handleVOIPNotificationAction(userInfo) { completionHandler(.newData) }
    }
}

// MARK: - UNUserNotificationCenterDelegate

extension AppDelegate: UNUserNotificationCenterDelegate {

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        let userInfo = notification.request.content.userInfo
        // A foreground delivery: the SDK reports it as delivered and records the payload
        // without opening the chat.
        if ZohoSalesIQ.isMobilistenNotification(userInfo) {
            ZohoSalesIQ.processNotificationWithInfo(userInfo)
        }
        completionHandler([.banner, .list, .badge, .sound])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
        // Only forward the tapped notification to the SDK if it is a SalesIQ one.
        if ZohoSalesIQ.isMobilistenNotification(userInfo) {
            // Tell the SDK which notification action the user tapped (and any typed reply).
            ZohoSalesIQ.handlePushNotificationAction(
                actionIdentifier: response.actionIdentifier,
                userInfo: userInfo,
                responseText: (response as? UNTextInputNotificationResponse)?.userText
            ) {
                EventsStore.shared.push("notificationActionHandled",
                                        payload: ["action": response.actionIdentifier], source: .notification)
                completionHandler()
            }
        } else {
            completionHandler()
        }
    }
}
