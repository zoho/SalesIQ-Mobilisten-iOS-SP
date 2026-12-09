//
//  SettingsStore.swift
//  Sample-SwiftUI
//
//  Credentials + SDK init status. Mirrors the RN app's `state/settings.ts`.
//  Init is automatic (App init) — there are no manual init buttons anywhere.
//

import SwiftUI
import Combine

/// Lifecycle of the automatic SDK initialization.
enum SDKInitStatus: Equatable {
    case pending
    case initialized
    case failed(String)
    case keysRequired
}

/// Appearance override offered in Settings (maps to `preferredColorScheme`).
enum AppearanceMode: String, CaseIterable, Identifiable {
    case light, dark, system
    var id: String { rawValue }
    var label: String {
        switch self {
        case .light: return "Light"
        case .dark: return "Dark"
        case .system: return "System"
        }
    }
    var colorScheme: ColorScheme? {
        switch self {
        case .light: return .light
        case .dark: return .dark
        case .system: return nil
        }
    }
}

/// Placeholder credentials — replace with real keys from the SalesIQ portal.
/// https://www.zoho.com/salesiq/help/developer-guides/ios-mobile-sdk-installation-2.0.html
private let placeholderAppKey = "<YOUR_APP_KEY>"
private let placeholderAccessKey = "<YOUR_ACCESS_KEY>"

/// True while the app still ships the placeholder credentials.
func hasPlaceholderKeys(_ appKey: String, _ accessKey: String) -> Bool {
    appKey.hasPrefix("<YOUR_") || accessKey.hasPrefix("<YOUR_")
}

/// App-wide observable settings store. Persists credentials in `UserDefaults`.
final class SettingsStore: ObservableObject {

    static let shared = SettingsStore()

    @AppStorage("mobilisten.appKey") private var storedAppKey: String = placeholderAppKey
    @AppStorage("mobilisten.accessKey") private var storedAccessKey: String = placeholderAccessKey

    @Published var appKey: String
    @Published var accessKey: String
    @Published var initStatus: SDKInitStatus = .pending
    @Published var appearance: AppearanceMode = .system
    @Published var languageLabel: String = "English"

    private init() {
        let savedAppKey = UserDefaults.standard.string(forKey: "mobilisten.appKey") ?? placeholderAppKey
        let savedAccessKey = UserDefaults.standard.string(forKey: "mobilisten.accessKey") ?? placeholderAccessKey
        appKey = savedAppKey
        accessKey = savedAccessKey
        initStatus = hasPlaceholderKeys(savedAppKey, savedAccessKey) ? .keysRequired : .pending
        if let raw = UserDefaults.standard.string(forKey: "mobilisten.appearance"),
           let mode = AppearanceMode(rawValue: raw) {
            appearance = mode
        }
    }

    var usingPlaceholderKeys: Bool { hasPlaceholderKeys(appKey, accessKey) }

    /// Persist new credentials. The SDK initializes on next launch (matching RN).
    func saveCredentials(appKey: String, accessKey: String) {
        self.appKey = appKey
        self.accessKey = accessKey
        storedAppKey = appKey
        storedAccessKey = accessKey
        initStatus = hasPlaceholderKeys(appKey, accessKey) ? .keysRequired : .pending
    }

    func setAppearance(_ mode: AppearanceMode) {
        appearance = mode
        UserDefaults.standard.set(mode.rawValue, forKey: "mobilisten.appearance")
    }
}
