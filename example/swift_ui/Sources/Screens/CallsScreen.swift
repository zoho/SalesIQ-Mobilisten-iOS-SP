//
//  CallsScreen.swift  — Screen 06
//  Start/end voice calls, monitor active call, titles, component visibility,
//  and browse recent conversations (→ Call detail).
//  Note: there is no ON_HOLD call status on iOS.
//

import SwiftUI
import Mobilisten
import MobilistenCalls
import MobilistenCallsCore

private enum ViewModeKey: Hashable { case fullScreen, floating }

private let callComponents: [(component: CallComponent, label: String)] = [
    (.operatorName, "Operator name"),
    (.operatorImage, "Operator image"),
    (.preChatForm, "Pre-chat form"),
    (.queuePosition, "Queue position"),
]

struct CallsScreen: View {
    @State private var callStatus: SalesIQCallStatus = .none
    @State private var viewMode: ViewModeKey = .fullScreen
    @State private var recent: [SalesIQConversation] = []
    @State private var recentLoading = true
    @State private var recentError: String?
    @State private var onlineTitle: String = "On a call"
    @State private var offlineTitle: String = "Call us back"
    @State private var visible: [Bool] = [true, true, false, true]

    private let viewModeSegments: [(value: ViewModeKey, label: String)] = [
        (.fullScreen, "Full screen"), (.floating, "Floating")
    ]

    var body: some View {
        ScreenScaffold(title: "Calls", subtitle: "Voice calls with your operators") {
            DTSection(title: "Active call") {
                Card {
                    ListRow(title: "Support line", subtitle: callStatus.stringValue,
                            icon: AppIcon.calls, tint: isActive ? .secondary : .primary) {
                        Badge(label: isActive ? "Live" : "Idle", tone: isActive ? .success : .primary)
                    }
                    Hairline()
                    ListRow(title: "View mode", subtitle: "Full screen or floating widget")
                    VStack {
                        DTSegmentedControl(segments: viewModeSegments, selection: $viewMode, onChange: applyViewMode)
                    }
                    .padding(.horizontal, 14).padding(.bottom, 13)
                }
            }

            HStack(spacing: 10) {
                DTButton(title: "Start call", icon: AppIcon.calls, action: startCall)
                DTButton(title: "End", variant: .destructive, action: endCall)
            }

            DTSection(title: "Configuration") {
                Card {
                    DTField(label: "Online title", text: $onlineTitle)
                    Hairline()
                    DTField(label: "Offline title", text: $offlineTitle)
                }
                DTButton(title: "Apply call titles", variant: .secondary, action: applyTitles)
            }

            DTSection(title: "Visible components") {
                Card {
                    ForEach(Array(callComponents.enumerated()), id: \.offset) { index, item in
                        if index > 0 { Hairline() }
                        SwitchRow(title: item.label, isOn: binding(index, item.component))
                    }
                }
            }

            DTSection(title: "Recent calls") {
                StateCard(loading: recentLoading, error: recentError, isEmpty: recent.isEmpty,
                          onRetry: refresh, skeletonRows: 3, emptyIcon: AppIcon.calls,
                          emptyTitle: "No recent calls yet",
                          emptySubtitle: "Completed calls will appear here") {
                    ForEach(Array(recent.enumerated()), id: \.offset) { index, conversation in
                        if index > 0 { Hairline() }
                        NavigationLink(destination: CallDetailScreen(conversation: conversation)) {
                            ListRow(title: conversation.attenderName ?? conversation.departmentName ?? "Call",
                                    subtitle: conversation.question,
                                    icon: AppIcon.calls, tint: .secondary, chevron: true)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .onAppear {
            // Report the current screen name to the SDK for visitor tracking.
            ZohoSalesIQ.Tracking.setPageTitle("Calls")
            refresh()
        }
    }

    private var isActive: Bool { callStatus.isCallActive }

    private func binding(_ index: Int, _ component: CallComponent) -> Binding<Bool> {
        Binding(
            get: { visible[index] },
            set: {
                visible[index] = $0
                // Show or hide a single element on the call screen (operator name, image, etc.).
                ZohoSalesIQCalls.setVisibility(component, visible: $0)
            }
        )
    }

    private func refresh() {
        // Read the status of the current call (idle, ringing, connected, etc.).
        callStatus = ZohoSalesIQCalls.currentState.status
        recentLoading = true
        recentError = nil
        // Fetch the list of recent call conversations.
        ZohoSalesIQCalls.getList { error, conversations in
            recentLoading = false
            if let error { recentError = error.message }
            else { recent = Array(conversations.prefix(5)) }
        }
    }

    private func applyTitles() {
        // Set the call-screen title shown when operators are available vs. offline.
        ZohoSalesIQCalls.setTitle(online: onlineTitle.isEmpty ? nil : onlineTitle,
                                  offline: offlineTitle.isEmpty ? nil : offlineTitle)
        ToastCenter.shared.show("Call titles applied", tone: .success)
    }

    private func startCall() {
        // Start a new voice call and show the active-call screen.
        ZohoSalesIQCalls.start(id: nil, attributes: nil, displayActiveCall: true) { error, _ in
            if let error {
                ToastCenter.shared.show("Failed to start call: \(error.message)", tone: .danger)
            } else {
                ToastCenter.shared.show("Call started", tone: .success)
                refresh()
            }
        }
    }

    private func endCall() {
        // End the currently active call.
        ZohoSalesIQCalls.end { error, _ in
            if let error {
                ToastCenter.shared.show("Failed to end call: \(error.message)", tone: .danger)
            } else {
                ToastCenter.shared.show("Call ended")
                refresh()
            }
        }
    }

    private func applyViewMode(_ mode: ViewModeKey) {
        // Switch the call UI between full-screen and a small floating widget.
        if mode == .fullScreen { ZohoSalesIQCalls.switchToFullScreen() }
        else { ZohoSalesIQCalls.switchToFloatingScreen() }
    }
}
