//
//  LauncherScreen.swift  — Screen 03
//  Launcher visibility, drag-to-dismiss, operator image, custom launcher.
//

import SwiftUI
import Mobilisten

private enum VisibilityKey: Hashable { case always, activeChat, never }

struct LauncherScreen: View {
    @State private var visibility: VisibilityKey = .always
    @State private var dragToDismiss = true
    @State private var operatorImage = true
    @State private var customLauncher = false
    @State private var minPressDuration = "0.25"

    private let segments: [(value: VisibilityKey, label: String)] = [
        (.always, "Always"), (.activeChat, "Active chat"), (.never, "Never")
    ]

    var body: some View {
        ScreenScaffold(title: "Launcher", subtitle: "How and where the launcher appears") {
            DTSection(title: "Visibility mode") {
                DTSegmentedControl(segments: segments, selection: $visibility)
                Text(visibilityCopy).font(.dt.caption).foregroundColor(.dt.textSecondary).padding(.horizontal, 6)
            }

            DTSection(title: "Behavior") {
                Card {
                    SwitchRow(title: "Drag to dismiss", subtitle: "Let users swipe the launcher away", isOn: $dragToDismiss)
                    Hairline()
                    SwitchRow(title: "Operator image", subtitle: "Show agent photo in launcher", isOn: $operatorImage)
                    Hairline()
                    SwitchRow(title: "Custom launcher", subtitle: "Use your own trigger view", isOn: $customLauncher)
                }
            }

            DTSection(title: "Gesture", footer: "Long-press duration (seconds) before the drag gesture activates.") {
                Card {
                    DTField(label: "Minimum press duration (s)", text: $minPressDuration, keyboard: .decimalPad)
                }
            }

            DTButton(title: "Apply launcher settings", icon: AppIcon.launcher, action: apply)
        }
        // Report the current screen name to the SDK for visitor tracking.
        .onAppear { ZohoSalesIQ.Tracking.setPageTitle("Launcher") }
    }

    private var visibilityCopy: String {
        switch visibility {
        case .always: return "Shown at all times, even without an active conversation."
        case .activeChat: return "Only shown while the visitor has an active conversation."
        case .never: return "The launcher never appears; present the SDK from your own UI."
        }
    }

    private func apply() {
        let mode: VisibilityMode
        switch visibility {
        case .always: mode = .always
        case .activeChat: mode = .whenActiveChat
        case .never: mode = .never
        }
        if customLauncher {
            // Apply the visibility mode to your own custom launcher view.
            ZohoSalesIQ.Launcher.setVisibilityModeToCustomLauncher(mode)
        } else {
            // Apply the visibility mode to the SDK's built-in launcher.
            ZohoSalesIQ.Launcher.show(mode)
        }
        // Enable/disable dragging the launcher off-screen to dismiss it.
        ZohoSalesIQ.Launcher.enableDragToDismiss(dragToDismiss)
        // Show or hide the operator's photo on the launcher.
        ZohoSalesIQ.Chat.setVisibility(.attenderImageOnLauncher, visible: operatorImage)
        // Custom launcher icon for the chat action.
        ZohoSalesIQ.Launcher.setIcon(UIImage(systemName: "bubble.left.fill") ?? UIImage(), for: .chat)
        if let duration = Double(minPressDuration.trimmingCharacters(in: .whitespaces)) {
            // Set how long the user must press before the drag gesture activates.
            ZohoSalesIQ.Launcher.minimumPressDuration(duration)
        }
        ToastCenter.shared.show("Launcher settings applied", tone: .success)
    }
}
