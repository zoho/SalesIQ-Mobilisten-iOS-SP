//
//  CallsViewController.swift  — Screen 06
//  Start/end voice calls, monitor active call, browse recent conversations.
//  Note: there is no ON_HOLD call status on iOS.
//

import UIKit
import Mobilisten
import MobilistenCalls
import MobilistenCallsCore

final class CallsViewController: ScaffoldViewController {

    // Fixed containers we clear + repopulate on refresh (cards inside are rebuilt).
    private let activeContainer = UIView()
    private let recentContainer = UIView()
    private var viewModeIndex = 0
    private let onlineTitleField = FieldView(label: "Online title", text: "On a call")
    private let offlineTitleField = FieldView(label: "Offline title", text: "Call us back")

    private let callComponents: [(component: CallComponent, label: String, on: Bool)] = [
        (.operatorName, "Operator name", true),
        (.operatorImage, "Operator image", true),
        (.preChatForm, "Pre-chat form", false),
        (.queuePosition, "Queue position", true),
    ]

    init() { super.init(title: "Calls", subtitle: "Voice calls with your operators") }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        activeContainer.translatesAutoresizingMaskIntoConstraints = false
        recentContainer.translatesAutoresizingMaskIntoConstraints = false
        addSection("Active call", activeContainer)

        let start = DTButton(title: "Start call", icon: AppIcon.calls) { [weak self] in self?.startCall() }
        let end = DTButton(title: "End", variant: .destructive) { [weak self] in self?.endCall() }
        let row = UIStackView(arrangedSubviews: [start, end])
        row.axis = .horizontal
        row.spacing = 10
        row.distribution = .fillEqually
        add(row)

        let config = CardView()
        config.addRow(onlineTitleField)
        config.addRow(offlineTitleField)
        addSection("Configuration", config)
        add(DTButton(title: "Apply call titles", variant: .secondary) { [weak self] in
            guard let self else { return }
            // Set the call-screen header text shown when agents are online vs. offline.
            ZohoSalesIQCalls.setTitle(online: self.onlineTitleField.value.isEmpty ? nil : self.onlineTitleField.value,
                                      offline: self.offlineTitleField.value.isEmpty ? nil : self.offlineTitleField.value)
            Toast.show("Call titles applied", tone: .success)
        })

        let components = CardView()
        for item in callComponents {
            let component = item.component
            // Show or hide an individual piece of the call screen (operator name, image, etc.).
            components.addRow(SwitchRowView(title: item.label, isOn: item.on) { on in
                ZohoSalesIQCalls.setVisibility(component, visible: on)
            })
        }
        addSection("Visible components", components)

        addSection("Recent calls", recentContainer)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refresh()
    }

    private func refresh() {
        // Read the current call's live state (idle, ringing, connected…).
        let status = ZohoSalesIQCalls.currentState.status
        let active = status.isCallActive

        let card = CardView()
        let badge = BadgeView(active ? "Live" : "Idle", tone: active ? .success : .primary)
        card.addRow(ListRowView(title: "Support line", subtitle: status.stringValue,
                                icon: AppIcon.calls, tint: active ? .secondary : .primary, trailing: badge))
        card.addRow(ListRowView(title: "View mode", subtitle: "Full screen or floating widget"))
        let segmentedControl = DTSegmentedControl(items: ["Full screen", "Floating"], selected: viewModeIndex) { [weak self] index in
            self?.viewModeIndex = index
            // Switch the active call between full-screen and a small floating widget.
            if index == 0 { ZohoSalesIQCalls.switchToFullScreen() } else { ZohoSalesIQCalls.switchToFloatingScreen() }
        }
        segmentedControl.heightAnchor.constraint(equalToConstant: 40).isActive = true
        let segmentWrap = UIView()
        segmentedControl.translatesAutoresizingMaskIntoConstraints = false
        segmentWrap.translatesAutoresizingMaskIntoConstraints = false
        segmentWrap.addSubview(segmentedControl)
        NSLayoutConstraint.activate([
            segmentedControl.topAnchor.constraint(equalTo: segmentWrap.topAnchor),
            segmentedControl.bottomAnchor.constraint(equalTo: segmentWrap.bottomAnchor, constant: -13),
            segmentedControl.leadingAnchor.constraint(equalTo: segmentWrap.leadingAnchor, constant: 14),
            segmentedControl.trailingAnchor.constraint(equalTo: segmentWrap.trailingAnchor, constant: -14),
        ])
        card.addRow(segmentWrap)
        fill(activeContainer, with: card)

        renderRecent(loading: true, error: nil, conversations: [])
        // Fetch the visitor's recent call conversations to list them.
        ZohoSalesIQCalls.getList { [weak self] error, conversations in
            self?.renderRecent(loading: false, error: error?.message, conversations: Array(conversations.prefix(5)))
        }
    }

    private func renderRecent(loading: Bool, error: String?, conversations: [SalesIQConversation]) {
        let card = CardView()
        stateRows(loading: loading, error: error, isEmpty: conversations.isEmpty,
                  onRetry: { [weak self] in self?.refresh() },
                  skeletonRows: 3, emptyIcon: AppIcon.calls, emptyTitle: "No recent calls yet",
                  emptySubtitle: "Completed calls will appear here",
                  rows: { [weak self] in
                      guard let self else { return [] }
                      return conversations.map { conversation in
                          ListRowView(title: conversation.attenderName ?? conversation.departmentName ?? "Call",
                                      subtitle: conversation.question, icon: AppIcon.calls, tint: .secondary, chevron: true) { [weak self] in
                              self?.navigationController?.pushViewController(CallDetailViewController(conversation: conversation), animated: true)
                          }
                      }
                  }).forEach { card.addRow($0) }
        fill(recentContainer, with: card)
    }

    /// Clears a container and pins a single subview to its edges.
    private func fill(_ container: UIView, with view: UIView) {
        container.subviews.forEach { $0.removeFromSuperview() }
        view.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(view)
        NSLayoutConstraint.activate([
            view.topAnchor.constraint(equalTo: container.topAnchor),
            view.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            view.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            view.trailingAnchor.constraint(equalTo: container.trailingAnchor),
        ])
    }

    private func startCall() {
        // Place an outgoing voice call to an operator; displayActiveCall shows the call UI.
        ZohoSalesIQCalls.start(id: nil, attributes: nil, displayActiveCall: true) { [weak self] error, _ in
            if let error { Toast.show("Failed to start call: \(error.message)", tone: .danger) }
            else { Toast.show("Call started", tone: .success); self?.refresh() }
        }
    }

    private func endCall() {
        // Hang up the currently active call.
        ZohoSalesIQCalls.end { [weak self] error, _ in
            if let error { Toast.show("Failed to end call: \(error.message)", tone: .danger) }
            else { Toast.show("Call ended"); self?.refresh() }
        }
    }
}
