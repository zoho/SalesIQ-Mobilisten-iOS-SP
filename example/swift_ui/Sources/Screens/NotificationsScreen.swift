//
//  NotificationsScreen.swift  — Screen 09
//  Push registers automatically; status, in-app toggle, action source, last payload.
//

import SwiftUI
import Mobilisten

private enum SourceKey: Hashable { case app, sdk }

struct NotificationsScreen: View {
    @EnvironmentObject private var events: EventsStore
    @State private var inAppEnabled = true
    @State private var source: SourceKey = .app

    private let sourceSegments: [(value: SourceKey, label: String)] = [(.app, "App"), (.sdk, "SDK")]

    var body: some View {
        ScreenScaffold(title: "Notifications", subtitle: "Push status & in-app alerts") {
            StatusBanner(
                title: "Push connected",
                message: "Registered automatically at startup and handled by the platform messaging service.",
                variant: .ok, icon: AppIcon.notifications
            )

            DTSection(title: "Preferences") {
                Card {
                    SwitchRow(title: "In-app notifications", subtitle: "Show alerts inside the app", isOn: inAppBinding)
                }
            }

            DTSection(title: "Action source") {
                DTSegmentedControl(segments: sourceSegments, selection: $source, onChange: applySource)
                Text("Who handles a tap on a chat notification.")
                    .font(.dt.caption).foregroundColor(.dt.textSecondary).padding(.horizontal, 6)
            }

            DTSection(title: "Push handling") {
                Card {
                    ListRow(title: "Handle sample push",
                            subtitle: "isMobilistenNotification → process → getPayload",
                            chevron: true, titleTone: .brand, onTap: handleSamplePush)
                }
            }

            DTSection(title: "Last payload received") {
                ResultBlock(text: events.lastNotificationPayload ?? "{\"status\": \"No notification received yet\"}")
            }
        }
        // Report the current screen name to the SDK for visitor tracking.
        .onAppear { ZohoSalesIQ.Tracking.setPageTitle("Notifications") }
    }

    /// The full flow from a `didReceive` handler: only SalesIQ pushes should reach the SDK,
    /// so gate on isMobilistenNotification, then let the SDK process it and parse the payload.
    private func handleSamplePush() {
        let info: [AnyHashable: Any] = ["sender": "salesiq", "type": "chat"]
        // Only SalesIQ pushes should be handed to the SDK — everything else is your app's.
        guard ZohoSalesIQ.isMobilistenNotification(info) else {
            ToastCenter.shared.show("Not a SalesIQ push (as expected for the sample)")
            return
        }
        // Whether the SDK is configured to act on the notification itself (vs. the app).
        let allowed = ZohoSalesIQ.Notification.isSDKActionAllowed()
        // Let the SDK process the chat push (unread counts, alerts, etc.).
        ZohoSalesIQ.processNotificationWithInfo(info)
        // Parse a SalesIQ payload out of the raw notification userInfo (nil if not ours).
        ZohoSalesIQ.Notification.getPayload(info) { payload in
            ToastCenter.shared.show(
                payload == nil ? "No payload (SDK action allowed: \(allowed))" : "Payload parsed",
                tone: .success)
        }
    }

    private var inAppBinding: Binding<Bool> {
        Binding(get: { inAppEnabled }, set: {
            inAppEnabled = $0
            // Show or hide in-app chat notification banners.
            ZohoSalesIQ.Chat.setVisibility(.inAppNotifications, visible: $0)
        })
    }

    private func applySource(_ value: SourceKey) {
        // Choose whether the app or the SDK handles taps on chat notifications.
        ZohoSalesIQ.Notification.setAction(with: value == .app ? .app : .sdk)
    }
}
