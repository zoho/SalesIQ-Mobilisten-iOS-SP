//
//  SettingsScreen.swift  — Screen 11
//  Appearance override, language, credentials (keys-required state), logger, SDK version.
//

import SwiftUI
import Mobilisten

/// Mirrors the `Mobilisten` pod version this app targets.
private let sdkVersion = "11.0.1"

struct SettingsScreen: View {
    @EnvironmentObject private var settings: SettingsStore

    @State private var language = "English"
    @State private var loggerEnabled = false
    @State private var appKeyDraft = ""
    @State private var accessKeyDraft = ""

    private let appearanceSegments: [(value: AppearanceMode, label: String)] =
        AppearanceMode.allCases.map { ($0, $0.label) }

    var body: some View {
        ScreenScaffold(title: "Settings", subtitle: "Appearance, credentials, and developer tools") {
            DTSection(title: "Appearance") {
                DTSegmentedControl(segments: appearanceSegments,
                                   selection: appearanceBinding)
            }

            DTSection(title: "Preferences") {
                Card {
                    ListRow(title: "Language", icon: AppIcon.globe, tint: .primary, value: language, chevron: true, onTap: cycleLanguage)
                }
            }

            DTSection(title: "Credentials") {
                Card {
                    DTField(label: "App key", text: $appKeyDraft, placeholder: "<YOUR_APP_KEY>", autocapitalization: .never)
                    Hairline()
                    DTField(label: "Access key", text: $accessKeyDraft, placeholder: "<YOUR_ACCESS_KEY>", autocapitalization: .never)
                    if case .keysRequired = settings.initStatus {
                        Hairline()
                        ListRow(title: "Keys required",
                                subtitle: "Add keys — the SDK initializes on next launch",
                                icon: AppIcon.key, tint: .danger)
                    }
                    Hairline()
                    ListRow(title: "Save keys", titleTone: .brand, onTap: saveCredentials)
                }
            }

            DTSection(title: "Developer") {
                Card {
                    SwitchRow(title: "Debug logs", subtitle: "Capture SDK logs on device",
                              icon: AppIcon.logs, tint: .accent, isOn: loggerBinding)
                    Hairline()
                    ListRow(title: "Write test log", subtitle: "SIQLogger.write", chevron: true) {
                        // Write a message to the SDK's on-device log at the given level.
                        ZohoSalesIQ.Logger.write("Sample log from the demo app", logLevel: .info)
                        ToastCenter.shared.show("Log written")
                    }
                    Hairline()
                    ListRow(title: "Clear logs", subtitle: "SIQLogger.clear", chevron: true) {
                        // Delete all captured SDK logs.
                        ZohoSalesIQ.Logger.clear()
                        ToastCenter.shared.show("Logs cleared")
                    }
                    Hairline()
                    ListRow(title: "Set log path", subtitle: "SIQLogger.setPath", chevron: true) {
                        if let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
                            // Choose the folder where the SDK writes its log files.
                            ZohoSalesIQ.Logger.setPath(dir.appendingPathComponent("mobilisten/logs"))
                            ToastCenter.shared.show("Log path set")
                        }
                    }
                    Hairline()
                    ListRow(title: "Verbose Mobilisten logs", subtitle: "SIQLogger.enableMobilistenLogs", chevron: true) {
                        // Enable extra-detailed internal SDK logging.
                        ZohoSalesIQ.Logger.enableMobilistenLogs(true)
                        ToastCenter.shared.show("Verbose logs enabled")
                    }
                    Hairline()
                    ListRow(title: "View logs", chevron: true, titleTone: .brand) {
                        if let url = URL(string: "https://www.zoho.com/salesiq/help/developer-section/ios-mobile-sdk-logger.html") {
                            UIApplication.shared.open(url)
                        }
                    }
                    Hairline()
                    ListRow(title: "SDK version", value: sdkVersion)
                }
            }
        }
        .onAppear {
            // Report the current screen name to the SDK for visitor tracking.
            ZohoSalesIQ.Tracking.setPageTitle("Settings")
            // Read whether SDK logging is currently on.
            loggerEnabled = ZohoSalesIQ.Logger.isEnabled
            language = settings.languageLabel
            if !settings.usingPlaceholderKeys {
                appKeyDraft = settings.appKey
                accessKeyDraft = settings.accessKey
            }
        }
    }

    private var appearanceBinding: Binding<AppearanceMode> {
        Binding(get: { settings.appearance }, set: { settings.setAppearance($0) })
    }
    private var loggerBinding: Binding<Bool> {
        // Turn SDK logging on or off.
        Binding(get: { loggerEnabled }, set: { loggerEnabled = $0; ZohoSalesIQ.Logger.setEnabled($0) })
    }

    private func cycleLanguage() {
        let next = nextLanguage(after: language)
        language = next.label
        settings.languageLabel = next.label
        // Set the chat UI language using a language code (e.g. "en", "fr").
        ZohoSalesIQ.Chat.setLanguageWithCode(next.code)
    }

    private func saveCredentials() {
        let appKey = appKeyDraft.trimmingCharacters(in: .whitespaces)
        let accessKey = accessKeyDraft.trimmingCharacters(in: .whitespaces)
        guard !appKey.isEmpty, !accessKey.isEmpty else {
            ToastCenter.shared.show("Both keys are required", tone: .danger); return
        }
        settings.saveCredentials(appKey: appKey, accessKey: accessKey)
        ToastCenter.shared.show("Keys saved — restart the app to initialize", tone: .success)
    }
}
