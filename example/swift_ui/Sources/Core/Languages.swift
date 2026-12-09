//
//  Languages.swift
//  Sample-SwiftUI
//
//  Representative subset of the SDK's supported languages for the Core/Settings
//  language pickers. Codes map to `ZohoSalesIQ.Chat.setLanguageWithCode`.
//

import Foundation

struct SupportedLanguage {
    let code: String
    let label: String
}

let supportedLanguages: [SupportedLanguage] = [
    .init(code: "en", label: "English"),
    .init(code: "fr", label: "French"),
    .init(code: "de", label: "German"),
    .init(code: "es", label: "Spanish"),
    .init(code: "ja", label: "Japanese"),
    .init(code: "zh", label: "Chinese"),
]

/// Cycles to the next language, wrapping around.
func nextLanguage(after label: String) -> SupportedLanguage {
    let index = supportedLanguages.firstIndex(where: { $0.label == label }) ?? -1
    return supportedLanguages[(index + 1) % supportedLanguages.count]
}
