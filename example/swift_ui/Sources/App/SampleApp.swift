//
//  SampleApp.swift
//  Sample-SwiftUI
//
//  @main entry. Automatic SDK bootstrap on init (no manual init button anywhere).
//  Appearance override from Settings is applied via `preferredColorScheme`.
//

import SwiftUI

@main
struct SampleApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var settings = SettingsStore.shared

    init() {
        // Automatic startup: initialize with stored keys, or enter the keys-required
        // state gracefully when the placeholders are still present. App init runs on
        // the main thread, so it is safe to enter the main actor here.
        MainActor.assumeIsolated { SDKManager.shared.bootstrap() }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(settings)
                .environmentObject(EventsStore.shared)
                .preferredColorScheme(settings.appearance.colorScheme)
                .tint(.dt.primary)
                .toastHost()
        }
    }
}
