//
//  SettingsViewController.swift  — Screen 11
//  Appearance override, language, credentials (keys-required state), logger, SDK version.
//

import UIKit
import Mobilisten

private let sdkVersion = "11.0.1"

final class SettingsViewController: ScaffoldViewController {

    private var language = "English"
    private let appKeyField = FieldView(label: "App key", placeholder: "<YOUR_APP_KEY>", autocapitalization: .none)
    private let accessKeyField = FieldView(label: "Access key", placeholder: "<YOUR_ACCESS_KEY>", autocapitalization: .none)
    private let languageRow = ListRowView(title: "Language", icon: AppIcon.globe, tint: .primary, value: "English", chevron: true)
    private let credentialsCard = CardView()

    init() { super.init(title: "Settings", subtitle: "Appearance, credentials, and developer tools") }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()

        let modes = AppearanceMode.allCases
        let current = modes.firstIndex(of: SettingsStore.shared.appearance) ?? 2
        let segmentedControl = DTSegmentedControl(items: modes.map { $0.label }, selected: current) { index in
            SettingsStore.shared.setAppearance(modes[index])
        }
        segmentedControl.heightAnchor.constraint(equalToConstant: 40).isActive = true
        addSection("Appearance", segmentedControl)

        let prefs = CardView()
        prefs.addRow(wrapTappable(languageRow) { [weak self] in self?.cycleLanguage() })
        addSection("Preferences", prefs)

        buildCredentialsCard()
        addSection("Credentials", credentialsCard)

        let dev = CardView()
        // isOn reads whether SDK debug logging is currently enabled; the toggle turns it on/off.
        dev.addRow(SwitchRowView(title: "Debug logs", subtitle: "Capture SDK logs on device", icon: AppIcon.logs, tint: .accent, isOn: ZohoSalesIQ.Logger.isEnabled) {
            ZohoSalesIQ.Logger.setEnabled($0)
        })
        dev.addRow(ListRowView(title: "Write test log", subtitle: "SIQLogger.write", chevron: true) {
            // Write a custom entry to the SDK log at the given level.
            ZohoSalesIQ.Logger.write("Sample log from the demo app", logLevel: .info)
            Toast.show("Log written")
        })
        dev.addRow(ListRowView(title: "Clear logs", subtitle: "SIQLogger.clear", chevron: true) {
            // Delete all captured SDK logs.
            ZohoSalesIQ.Logger.clear()
            Toast.show("Logs cleared")
        })
        dev.addRow(ListRowView(title: "Set log path", subtitle: "SIQLogger.setPath", chevron: true) {
            if let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
                // Tell the SDK where on disk to store its log files.
                ZohoSalesIQ.Logger.setPath(dir.appendingPathComponent("mobilisten/logs"))
                Toast.show("Log path set")
            }
        })
        dev.addRow(ListRowView(title: "Verbose Mobilisten logs", subtitle: "SIQLogger.enableMobilistenLogs", chevron: true) {
            // Enable extra-verbose internal SDK logging.
            ZohoSalesIQ.Logger.enableMobilistenLogs(true)
            Toast.show("Verbose logs enabled")
        })
        dev.addRow(ListRowView(title: "View logs", chevron: true, titleTone: .brand) {
            if let url = URL(string: "https://www.zoho.com/salesiq/help/developer-section/ios-mobile-sdk-logger.html") {
                UIApplication.shared.open(url)
            }
        })
        dev.addRow(ListRowView(title: "SDK version", value: sdkVersion))
        addSection("Developer", dev)

        if !SettingsStore.shared.usingPlaceholderKeys {
            appKeyField.textField.text = SettingsStore.shared.appKey
            accessKeyField.textField.text = SettingsStore.shared.accessKey
        }
    }

    private func buildCredentialsCard() {
        credentialsCard.addRow(appKeyField)
        credentialsCard.addRow(accessKeyField)
        if case .keysRequired = SettingsStore.shared.initStatus {
            credentialsCard.addRow(ListRowView(title: "Keys required",
                                               subtitle: "Add keys — the SDK initializes on next launch",
                                               icon: AppIcon.key, tint: .danger))
        }
        credentialsCard.addRow(ListRowView(title: "Save keys", titleTone: .brand) { [weak self] in self?.saveCredentials() })
    }

    private func wrapTappable(_ row: ListRowView, _ handler: @escaping () -> Void) -> UIView {
        let control = UIControl()
        control.translatesAutoresizingMaskIntoConstraints = false
        control.addSubview(row)
        row.isUserInteractionEnabled = false
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: control.topAnchor),
            row.bottomAnchor.constraint(equalTo: control.bottomAnchor),
            row.leadingAnchor.constraint(equalTo: control.leadingAnchor),
            row.trailingAnchor.constraint(equalTo: control.trailingAnchor),
        ])
        control.addAction(UIAction { _ in handler() }, for: .touchUpInside)
        return control
    }

    private func cycleLanguage() {
        let next = nextLanguage(after: language)
        language = next.label
        languageRow.setValue(next.label)
        SettingsStore.shared.languageLabel = next.label
        // Set the chat UI language by ISO code (e.g. "en", "fr").
        ZohoSalesIQ.Chat.setLanguageWithCode(next.code)
        Toast.show("Language set to \(next.label)")
    }

    private func saveCredentials() {
        let appKey = appKeyField.value.trimmingCharacters(in: .whitespaces)
        let accessKey = accessKeyField.value.trimmingCharacters(in: .whitespaces)
        guard !appKey.isEmpty, !accessKey.isEmpty else { Toast.show("Both keys are required", tone: .danger); return }
        SettingsStore.shared.saveCredentials(appKey: appKey, accessKey: accessKey)
        Toast.show("Keys saved — restart the app to initialize", tone: .success)
    }
}
