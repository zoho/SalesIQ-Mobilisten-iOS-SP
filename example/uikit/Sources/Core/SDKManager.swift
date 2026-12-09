//
//  SDKManager.swift
//  Sample-UIKit
//
//  Central Mobilisten integration: automatic initialization, delegate wiring, and
//  the bridge between SDK callbacks and the Events Console. Uses ONLY current
//  (non-deprecated) iOS APIs. Identical delegate coverage to the SwiftUI sample.
//

import UIKit
import Mobilisten
import MobilistenCalls
import MobilistenCallsCore

final class SDKManager: NSObject {

    static let shared = SDKManager()

    private let events = EventsStore.shared
    private let settings = SettingsStore.shared

    private override init() { super.init() }

    // MARK: - Automatic initialization

    /// Initializes with stored keys, or enters the keys-required state. Called once
    /// from `AppDelegate.didFinishLaunching` — no manual init button in the UI.
    @MainActor
    func bootstrap() {
        let appKey = settings.appKey
        let accessKey = settings.accessKey

        guard !hasPlaceholderKeys(appKey, accessKey) else {
            settings.initStatus = .keysRequired
            return
        }

        // Register this object to receive SDK-wide callbacks (agent status, triggers, etc.).
        ZohoSalesIQ.delegate = self
        // Receive chat lifecycle callbacks (opened, attended, closed, unread count…).
        ZohoSalesIQ.Chat.delegate = self
        // Receive knowledge base callbacks (resource opened, liked…).
        ZohoSalesIQ.KnowledgeBase.delegate = self
        // Receive voice-call callbacks (call state, queue position…).
        ZohoSalesIQCalls.delegate = self

        // Start the SDK with your portal credentials; the completion reports success or failure.
        ZohoSalesIQ.initWithAppKey(appKey, accessKey: accessKey) { [weak self] error in
            guard let self else { return }
            if let error {
                self.settings.initStatus = .failed(error.message)
                self.events.push("initFailed", payload: error.message, source: .system)
                Toast.show("SDK initialization failed", tone: .danger)
            } else {
                self.settings.initStatus = .initialized
                self.applyDefaultRuntimeConfig()
                self.events.push("initialized", source: .system)
            }
        }
    }

    private func applyDefaultRuntimeConfig() {
        // Keep the floating chat launcher visible at all times.
        ZohoSalesIQ.Launcher.show(.always)
        // Let the user swipe the launcher away.
        ZohoSalesIQ.Launcher.enableDragToDismiss(true)
        // Allow visitors to leave a message when no agent is online.
        ZohoSalesIQ.Chat.showOfflineMessage(true)
    }

    // MARK: - Push registration (standard APNs path)

    @MainActor
    func registerPush(deviceToken: Data) {
        let token = deviceToken.map { String(format: "%02x", $0) }.joined()
        // Hand the APNs device token to the SDK so it can deliver chat push notifications.
        ZohoSalesIQ.enablePush(token, isTestDevice: true, mode: .sandbox)
        // Register the same token for VoIP push so incoming calls can wake the app.
        ZohoSalesIQCalls.enableVoIP(token, isTestDevice: true, mode: .sandbox)
        events.push("pushTokenRegistered", payload: ["length": token.count], source: .notification)
    }

    func registerPushFailed(_ error: Error) {
        events.push("pushRegistrationFailed", payload: error.localizedDescription, source: .notification)
    }

    // MARK: - Conversation data provider (setDataProvider equivalent)

    /// Registers/unregisters this manager as the `ZohoSalesIQConversationDelegate` on
    /// `ZohoSalesIQ.Conversation.delegate`. When registered, the SDK invokes
    /// `getDisplayFields` / `getSecretFields` before a conversation request (and when
    /// `refreshData(_:)` is called); the resolved fields come from `DataProviderStore`
    /// and each invocation is logged to the Events console.
    @MainActor
    func setConversationDataProviderRegistered(_ registered: Bool) {
        // Register (or clear) the data provider that supplies extra fields before a conversation starts.
        ZohoSalesIQ.Conversation.delegate = registered ? self : nil
        events.push("dataProviderRegistered", payload: ["registered": registered], source: .system)
    }

    // MARK: - Trigger data delegate (ZohoSalesIQ.Trigger.delegate)

    /// Registers/unregisters this manager as the `ZohoSalesIQTriggerDelegate` on
    /// `ZohoSalesIQ.Trigger.delegate`. When registered, the SDK invokes
    /// `getDisplayFields(trigger:completion:)` before every trigger request; the fields come
    /// from `DataProviderStore` (shared with the conversation delegate) and each invocation is
    /// logged to the Events console.
    @MainActor
    func setTriggerDataProviderRegistered(_ registered: Bool) {
        // Set (or clear) the delegate that supplies display fields before a trigger request.
        ZohoSalesIQ.Trigger.delegate = registered ? self : nil
        events.push("triggerDataProviderRegistered", payload: ["registered": registered], source: .system)
    }
}

// MARK: - ZohoSalesIQConversationDelegate (data provider)

extension SDKManager: ZohoSalesIQConversationDelegate {
    func getDisplayFields(chat: SIQVisitorChat?, completion: @escaping ([String: Any]) -> Void) -> [String: Any]? {
        let fields = DataProviderStore.shared.displayFieldsDictionary
        events.push("getDisplayFields", payload: ["id": chat?.referenceID ?? "", "count": fields.count], source: .system)
        return fields
    }

    func getSecretFields(chat: SIQVisitorChat?, completion: @escaping ([String: Any]) -> Void) -> [String: Any]? {
        let fields = DataProviderStore.shared.secretFieldsDictionary
        events.push("getSecretFields", payload: ["id": chat?.referenceID ?? "", "count": fields.count], source: .system)
        return fields
    }
}

// MARK: - ZohoSalesIQTriggerDelegate (trigger display fields)

extension SDKManager: ZohoSalesIQTriggerDelegate {
    /// The SDK calls this just before it sends a trigger request (app landed / page accessed /
    /// widget opened / custom action) — before any conversation exists. The returned fields are
    /// merged into that request's `visitor_info` for the server to match trigger criteria on.
    func getDisplayFields(trigger: SalesIQTrigger, completion: @escaping ([String: Any]) -> Void) -> [String: Any]? {
        let fields = DataProviderStore.shared.displayFieldsDictionary
        events.push("getTriggerDisplayFields",
                    payload: ["source": describe(trigger.source), "customChatID": trigger.customChatID ?? "", "count": fields.count],
                    source: .system)
        return fields
    }

    private func describe(_ source: SalesIQTriggerSource) -> String {
        switch source {
        case .landedOnApp: return "landedOnApp"
        case .accessedPage(let pageTitle): return "accessedPage(\(pageTitle ?? "nil"))"
        case .clickedOnChatWidget: return "clickedOnChatWidget"
        case .performedCustomAction(let actionName): return "performedCustomAction(\(actionName))"
        @unknown default: return "unknown"
        }
    }
}

// MARK: - ZohoSalesIQDelegate

extension SDKManager: ZohoSalesIQDelegate {
    func agentsOnline()  { events.push("agentsOnline", source: .system) }
    func agentsOffline() { events.push("agentsOffline", source: .system) }
    func supportOpened() { events.push("supportOpened", source: .system) }
    func supportClosed() { events.push("supportClosed", source: .system) }
    func chatViewOpened(id: String?) { events.push("chatViewOpened", payload: ["id": id ?? ""], source: .chat) }
    func chatViewClosed(id: String?) { events.push("chatViewClosed", payload: ["id": id ?? ""], source: .chat) }
    func homeViewOpened() { events.push("homeViewOpened", source: .system) }
    func homeViewClosed() { events.push("homeViewClosed", source: .system) }
    func visitorIPBlocked() { events.push("visitorIPBlocked", source: .system) }
    func handleTrigger(name: String, visitorInformation: SIQVisitor) {
        events.push("handleTrigger", payload: ["name": name], source: .system)
    }
    func handleBotTrigger() { events.push("handleBotTrigger", source: .system) }
    func handleCustomLauncherVisibility(_ visible: Bool) {
        events.push("customLauncherVisibility", payload: ["visible": visible], source: .launcher)
    }
    func shouldReRegisterPushNotification() {
        events.push("shouldReRegisterPushNotification", source: .notification)
    }
}

// MARK: - ZohoSalesIQChatDelegate

extension SDKManager: ZohoSalesIQChatDelegate {
    func chatOpened(chat: SIQVisitorChat?) { events.push("chatOpened", payload: ["id": chat?.referenceID ?? ""], source: .chat) }
    func chatAttended(chat: SIQVisitorChat?) { events.push("chatAttended", payload: ["id": chat?.referenceID ?? ""], source: .chat) }
    func chatMissed(chat: SIQVisitorChat?) { events.push("chatMissed", payload: ["id": chat?.referenceID ?? ""], source: .chat) }
    func chatClosed(chat: SIQVisitorChat?) { events.push("chatClosed", payload: ["id": chat?.referenceID ?? ""], source: .chat) }
    func chatReopened(chat: SIQVisitorChat?) { events.push("chatReopened", payload: ["id": chat?.referenceID ?? ""], source: .chat) }
    func chatRatingRecieved(chat: SIQVisitorChat?) { events.push("chatRatingReceived", source: .chat) }
    func chatFeedbackRecieved(chat: SIQVisitorChat?) { events.push("chatFeedbackReceived", source: .chat) }
    func chatQueuePositionChanged(chat: SIQVisitorChat?) { events.push("chatQueuePositionChanged", source: .chat) }
    func unreadCountChanged(_ count: Int) { events.push("unreadCountChanged", payload: ["count": count], source: .chat) }
    func shouldOpenURL(_ url: URL, in chat: SIQVisitorChat?) -> Bool { true }
    func handleNotificationAction(_ payload: SalesIQNotificationPayload?) {
        events.push("handleNotificationAction", source: .notification)
    }
}

// MARK: - ZohoSalesIQKnowledgeBaseDelegate

extension SDKManager: ZohoSalesIQKnowledgeBaseDelegate {
    func handleResourceOpened(_ type: SIQResourceType, resource: SIQKnowledgeBaseResource?) {
        events.push("resourceOpened", payload: ["id": resource?.id ?? ""], source: .knowledgeBase)
    }
    func handleResourceClosed(_ type: SIQResourceType, resource: SIQKnowledgeBaseResource?) {
        events.push("resourceClosed", payload: ["id": resource?.id ?? ""], source: .knowledgeBase)
    }
    func handleResourceLiked(_ type: SIQResourceType, resource: SIQKnowledgeBaseResource?) {
        events.push("resourceLiked", payload: ["id": resource?.id ?? ""], source: .knowledgeBase)
    }
    func handleResourceDisliked(_ type: SIQResourceType, resource: SIQKnowledgeBaseResource?) {
        events.push("resourceDisliked", payload: ["id": resource?.id ?? ""], source: .knowledgeBase)
    }
}

// MARK: - ZohoSalesIQCallDelegate

extension SDKManager: ZohoSalesIQCallDelegate {
    func queuePositionDidChange(for conversationID: String, position: Int) {
        events.push("callQueuePositionChanged", payload: ["position": position], source: .calls)
    }
    func callStateDidChange(for state: SalesIQCallState) {
        events.push("callStateChanged", payload: ["status": state.status.stringValue], source: .calls)
    }
    func callScreenDidAppear() { events.push("callScreenDidAppear", source: .calls) }
    func callScreenDidDisappear() { events.push("callScreenDidDisappear", source: .calls) }
    func callScreenDidEnterPiPMode() { events.push("callScreenDidEnterPiP", source: .calls) }
    func callScreenDidEnterFullScreenMode() { events.push("callScreenDidEnterFullScreen", source: .calls) }
}
