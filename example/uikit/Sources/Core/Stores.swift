//
//  Stores.swift
//  Sample-UIKit
//
//  Lightweight observable stores (Settings, Events, Toast dispatch) built on
//  NotificationCenter so plain UIKit view controllers can subscribe. Mirrors the
//  SwiftUI app's Core stores and the RN app's `state/*`.
//

import UIKit

// MARK: - SDK init status

enum SDKInitStatus: Equatable {
    case pending, initialized, keysRequired
    case failed(String)
}

// MARK: - Appearance override

enum AppearanceMode: String, CaseIterable {
    case light, dark, system
    var label: String { rawValue.capitalized }
    var uiStyle: UIUserInterfaceStyle {
        switch self {
        case .light: return .light
        case .dark: return .dark
        case .system: return .unspecified
        }
    }
}

private let placeholderAppKey = "<YOUR_APP_KEY>"
private let placeholderAccessKey = "<YOUR_ACCESS_KEY>"

func hasPlaceholderKeys(_ appKey: String, _ accessKey: String) -> Bool {
    appKey.hasPrefix("<YOUR_") || accessKey.hasPrefix("<YOUR_")
}

// MARK: - SettingsStore

/// Credentials + init status + appearance/language prefs. Persists to UserDefaults.
final class SettingsStore {
    static let shared = SettingsStore()

    static let didChange = Notification.Name("SettingsStoreDidChange")

    private(set) var appKey: String
    private(set) var accessKey: String
    var initStatus: SDKInitStatus { didSet { notify() } }
    private(set) var appearance: AppearanceMode
    var languageLabel = "English"

    private init() {
        let defaults = UserDefaults.standard
        appKey = defaults.string(forKey: "mobilisten.appKey") ?? placeholderAppKey
        accessKey = defaults.string(forKey: "mobilisten.accessKey") ?? placeholderAccessKey
        appearance = AppearanceMode(rawValue: defaults.string(forKey: "mobilisten.appearance") ?? "system") ?? .system
        initStatus = hasPlaceholderKeys(appKey, accessKey) ? .keysRequired : .pending
    }

    var usingPlaceholderKeys: Bool { hasPlaceholderKeys(appKey, accessKey) }

    func saveCredentials(appKey: String, accessKey: String) {
        self.appKey = appKey
        self.accessKey = accessKey
        UserDefaults.standard.set(appKey, forKey: "mobilisten.appKey")
        UserDefaults.standard.set(accessKey, forKey: "mobilisten.accessKey")
        initStatus = hasPlaceholderKeys(appKey, accessKey) ? .keysRequired : .pending
    }

    func setAppearance(_ mode: AppearanceMode) {
        appearance = mode
        UserDefaults.standard.set(mode.rawValue, forKey: "mobilisten.appearance")
        notify()
    }

    private func notify() { NotificationCenter.default.post(name: Self.didChange, object: nil) }
}

// MARK: - Events

enum EventSource: String {
    case chat, calls, launcher, knowledgeBase, notification, system
    var stripeTint: IconTint {
        switch self {
        case .chat: return .primary
        case .calls, .knowledgeBase: return .secondary
        case .launcher, .notification, .system: return .accent
        }
    }
}

struct SDKEvent {
    let timestamp: Date
    let name: String
    let payload: String
    let source: EventSource
}

/// In-memory event feed with an unseen counter, backing the Events Console.
final class EventsStore {
    static let shared = EventsStore()
    static let didChange = Notification.Name("EventsStoreDidChange")

    private let maxEvents = 200
    private(set) var events: [SDKEvent] = []
    private(set) var unseenCount = 0

    private init() {}

    func push(_ name: String, payload: Any? = nil, source: EventSource) {
        let text = Self.stringify(payload)
        DispatchQueue.main.async {
            self.events.insert(SDKEvent(timestamp: Date(), name: name, payload: text, source: source), at: 0)
            if self.events.count > self.maxEvents { self.events.removeLast(self.events.count - self.maxEvents) }
            self.unseenCount += 1
            NotificationCenter.default.post(name: Self.didChange, object: nil)
        }
    }

    func clear() {
        events.removeAll()
        unseenCount = 0
        NotificationCenter.default.post(name: Self.didChange, object: nil)
    }

    func markSeen() {
        guard unseenCount != 0 else { return }
        unseenCount = 0
        NotificationCenter.default.post(name: Self.didChange, object: nil)
    }

    var lastNotificationPayload: String? {
        events.first(where: { $0.source == .notification })?.payload
    }

    static func stringify(_ payload: Any?) -> String {
        guard let payload else { return "{}" }
        if let string = payload as? String { return string }
        if JSONSerialization.isValidJSONObject(payload),
           let data = try? JSONSerialization.data(withJSONObject: payload),
           let string = String(data: data, encoding: .utf8) { return string }
        return String(describing: payload)
    }
}

// MARK: - Conversation data provider

/// One editable key/value pair for the data-provider field editors.
struct DataProviderField { var key: String; var value: String }

/// Backs the Conversation data provider (`ZohoSalesIQConversationDelegate`) UI on Core &
/// Config. Holds the display / secret fields the delegate returns when the SDK asks for
/// them, plus the registered flag. Mirrors the SwiftUI sample's `DataProviderStore`.
final class DataProviderStore {
    static let shared = DataProviderStore()

    var registered = false
    /// Whether the trigger delegate (`ZohoSalesIQ.Trigger.delegate`) is registered.
    var triggerRegistered = false
    var displayFields: [DataProviderField] = [DataProviderField(key: "order_id", value: "A-1024")]
    var secretFields: [DataProviderField] = [DataProviderField(key: "auth_token", value: "••••")]

    private init() {}

    /// Non-blank display entries as the dictionary the delegate returns to the SDK.
    var displayFieldsDictionary: [String: Any] { Self.dictionary(displayFields) }
    var secretFieldsDictionary: [String: Any] { Self.dictionary(secretFields) }

    private static func dictionary(_ fields: [DataProviderField]) -> [String: Any] {
        var result: [String: Any] = [:]
        for field in fields {
            let key = field.key.trimmingCharacters(in: .whitespaces)
            if !key.isEmpty { result[key] = field.value }
        }
        return result
    }
}

// MARK: - Languages

struct SupportedLanguage { let code: String; let label: String }

let supportedLanguages: [SupportedLanguage] = [
    .init(code: "en", label: "English"), .init(code: "fr", label: "French"),
    .init(code: "de", label: "German"), .init(code: "es", label: "Spanish"),
    .init(code: "ja", label: "Japanese"), .init(code: "zh", label: "Chinese"),
]

func nextLanguage(after label: String) -> SupportedLanguage {
    let index = supportedLanguages.firstIndex(where: { $0.label == label }) ?? -1
    return supportedLanguages[(index + 1) % supportedLanguages.count]
}
