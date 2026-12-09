//
//  NotificationsViewController.swift  — Screen 09
//  Push registers automatically; LIVE OS permission status, in-app toggle, action
//  source, and last payload. Mirrors RN's Notifications screen + permission store.
//

import UIKit
import UserNotifications
import Mobilisten

/// Normalized OS notification-permission status driving the top banner. Mirrors RN's
/// `NotificationPermissionStatus` (scripts/permissions.ts).
private enum NotifPermission { case granted, denied, notDetermined, unknown }

final class NotificationsViewController: ScaffoldViewController {

    /// Holds the live-permission banner (+ optional "Open Settings" button) so it can be
    /// rebuilt whenever the status changes (initial read + every foreground).
    private let permissionContainer = UIStackView()
    private let payloadBlock = ResultBlockView()

    init() { super.init(title: "Notifications", subtitle: "Push status & in-app alerts") }
    required init?(coder: NSCoder) { fatalError() }

    deinit { NotificationCenter.default.removeObserver(self) }

    override func viewDidLoad() {
        super.viewDidLoad()

        // Live OS notification-permission banner, refreshed on appear and on foreground.
        permissionContainer.axis = .vertical
        permissionContainer.spacing = 8
        add(permissionContainer)

        let prefs = CardView()
        // Toggle in-app chat notification banners shown while the app is open.
        prefs.addRow(SwitchRowView(title: "In-app notifications", subtitle: "Show alerts inside the app", isOn: true) {
            ZohoSalesIQ.Chat.setVisibility(.inAppNotifications, visible: $0)
        })
        addSection("Preferences", prefs)

        // Choose who handles a notification tap: your app's code or the SDK itself.
        let segmentedControl = DTSegmentedControl(items: ["App", "SDK"]) { index in
            ZohoSalesIQ.Notification.setAction(with: index == 0 ? .app : .sdk)
        }
        segmentedControl.heightAnchor.constraint(equalToConstant: 40).isActive = true
        let sourceStack = UIStackView(arrangedSubviews: [segmentedControl, caption("Who handles a tap on a chat notification.")])
        sourceStack.axis = .vertical
        sourceStack.spacing = 9
        addSection("Action source", sourceStack)

        let pushHandling = CardView()
        pushHandling.addRow(ListRowView(title: "Handle sample push", subtitle: "isMobilistenNotification → process → getPayload", chevron: true, titleTone: .brand) { [weak self] in self?.handleSamplePush() })
        addSection("Push handling", pushHandling)

        payloadBlock.setText(EventsStore.shared.lastNotificationPayload ?? "{\"status\": \"No notification received yet\"}")
        addSection("Last payload received", payloadBlock)

        // Re-check the OS permission after the user returns from Settings (or the launch prompt).
        NotificationCenter.default.addObserver(self, selector: #selector(refreshPermissionStatus),
                                               name: UIApplication.didBecomeActiveNotification, object: nil)
        refreshPermissionStatus()
    }

    /// The flow from a `didReceive` handler: is this a SalesIQ push at all, then let the
    /// SDK process it and parse the payload out of the notification userInfo. Mirrors RN's
    /// isSDKMessage → process → getPayload path so the branch is meaningful (the sample
    /// dictionary is intentionally not a real SalesIQ push).
    private func handleSamplePush() {
        let info: [AnyHashable: Any] = ["sender": "salesiq", "type": "chat"]
        // Only SalesIQ pushes should be handed to the SDK — everything else is your app's.
        guard ZohoSalesIQ.isMobilistenNotification(info) else {
            Toast.show("Not a SalesIQ push (as expected for the sample)")
            return
        }
        // Whether the SDK is configured to act on the notification itself (vs. the app).
        let allowed = ZohoSalesIQ.Notification.isSDKActionAllowed()
        // Let the SDK process the chat push (unread counts, alerts, etc.).
        ZohoSalesIQ.processNotificationWithInfo(info)
        // Parse a SalesIQ notification payload out of the raw userInfo dictionary.
        ZohoSalesIQ.Notification.getPayload(info) { payload in
            Toast.show(payload == nil ? "No payload (SDK action allowed: \(allowed))" : "Payload parsed", tone: .success)
        }
    }

    // MARK: - Live permission status

    /// Reads the current OS authorization asynchronously (UNUserNotificationCenter) and
    /// rebuilds the banner on the main thread. Safe to call repeatedly.
    @objc private func refreshPermissionStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            let status: NotifPermission
            switch settings.authorizationStatus {
            // authorized / provisional / ephemeral all mean the app may post notifications.
            case .authorized, .provisional, .ephemeral: status = .granted
            case .denied: status = .denied
            case .notDetermined: status = .notDetermined
            @unknown default: status = .unknown
            }
            DispatchQueue.main.async { self.applyPermission(status) }
        }
    }

    private func applyPermission(_ status: NotifPermission) {
        permissionContainer.arrangedSubviews.forEach {
            permissionContainer.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        switch status {
        case .denied:
            // Mirrors RN's warning banner + "Open notification settings" CTA.
            permissionContainer.addArrangedSubview(StatusBannerView(
                title: "Notifications are turned off",
                message: "Notifications are disabled for this app, so you won't receive chat replies, call alerts, or other messages. The system won't ask again — turn them on in Settings.",
                variant: .warning, icon: AppIcon.alert))
            permissionContainer.addArrangedSubview(
                DTButton(title: "Open notification settings", variant: .secondary) { [weak self] in self?.openSettings() })
        case .notDetermined:
            permissionContainer.addArrangedSubview(StatusBannerView(
                title: "Notifications not yet enabled",
                message: "Allow notifications when prompted to receive chat replies and call alerts.",
                variant: .info, icon: AppIcon.notifications))
        case .granted, .unknown:
            permissionContainer.addArrangedSubview(StatusBannerView(
                title: "Push connected",
                message: "Registered automatically at startup and handled by the platform messaging service.",
                variant: .ok, icon: AppIcon.notifications))
        }
    }

    private func openSettings() {
        // Deep-link to this app's system Settings page so the user can re-enable notifications.
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        payloadBlock.setText(EventsStore.shared.lastNotificationPayload ?? "{\"status\": \"No notification received yet\"}")
        refreshPermissionStatus()
    }
}
