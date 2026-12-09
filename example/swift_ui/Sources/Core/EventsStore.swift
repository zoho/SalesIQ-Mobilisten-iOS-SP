//
//  EventsStore.swift
//  Sample-SwiftUI
//
//  In-memory feed backing the Events Console. Fed by every SDK delegate + the
//  notification/call handlers. Tracks an unseen badge count. Mirrors RN's
//  `state/events.ts`.
//

import Foundation
import Combine

enum EventSource: String {
    case chat, calls, launcher, knowledgeBase, notification, system

    /// Stripe token color name per DESIGN_SYSTEM EventRow (chat=primary,
    /// calls/support=secondary, system/notification/launcher=accent).
    var stripeTint: IconTint {
        switch self {
        case .chat:          return .primary
        case .calls:         return .secondary
        case .knowledgeBase: return .secondary
        case .launcher:      return .accent
        case .notification:  return .accent
        case .system:        return .accent
        }
    }
}

struct SDKEvent: Identifiable {
    let id = UUID()
    let timestamp: Date
    let name: String
    let payload: String
    let source: EventSource
}

/// Global, observable event log (newest first) with an unseen counter.
final class EventsStore: ObservableObject {

    static let shared = EventsStore()

    private let maxEvents = 200

    @Published private(set) var events: [SDKEvent] = []
    @Published private(set) var unseenCount: Int = 0

    private init() {}

    /// Push an event. Safe to call from any thread.
    func push(_ name: String, payload: Any? = nil, source: EventSource) {
        let text = Self.stringify(payload)
        DispatchQueue.main.async {
            self.events.insert(SDKEvent(timestamp: Date(), name: name, payload: text, source: source), at: 0)
            if self.events.count > self.maxEvents {
                self.events.removeLast(self.events.count - self.maxEvents)
            }
            self.unseenCount += 1
        }
    }

    func clear() {
        events.removeAll()
    }

    func markSeen() {
        guard unseenCount != 0 else { return }
        unseenCount = 0
    }

    /// Payload of the most recent notification event (Notifications screen).
    var lastNotificationPayload: String? {
        events.first(where: { $0.source == .notification })?.payload
    }

    static func stringify(_ payload: Any?) -> String {
        guard let payload else { return "{}" }
        if let string = payload as? String { return string }
        if JSONSerialization.isValidJSONObject(payload),
           let data = try? JSONSerialization.data(withJSONObject: payload),
           let string = String(data: data, encoding: .utf8) {
            return string
        }
        return String(describing: payload)
    }
}
