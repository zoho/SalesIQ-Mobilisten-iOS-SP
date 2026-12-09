//
//  DataProviderStore.swift
//  Sample-SwiftUI
//
//  Backs the Conversation data provider (setDataProvider) UI on Core & Config.
//  Holds the display / secret field JSON the ZohoSalesIQConversationDelegate returns
//  when the SDK asks for them, plus the registered flag.
//

import Foundation
import Combine

/// One editable key/value pair for the data-provider field editors.
struct DataProviderField: Identifiable {
    let id = UUID()
    var key: String
    var value: String
}

/// Global store for the conversation data provider's display / secret fields.
final class DataProviderStore: ObservableObject {
    static let shared = DataProviderStore()

    @Published var registered = false
    /// Whether the trigger delegate (`ZohoSalesIQ.Trigger.delegate`) is registered.
    @Published var triggerRegistered = false
    @Published var displayFields: [DataProviderField] = [DataProviderField(key: "order_id", value: "A-1024")]
    @Published var secretFields: [DataProviderField] = [DataProviderField(key: "auth_token", value: "••••")]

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
