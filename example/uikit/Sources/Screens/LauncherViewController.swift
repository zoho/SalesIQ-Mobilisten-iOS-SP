//
//  LauncherViewController.swift  — Screen 03
//  Launcher visibility, drag-to-dismiss, operator image, custom launcher.
//

import UIKit
import Mobilisten

final class LauncherViewController: ScaffoldViewController {

    private var visibilityIndex = 0            // 0 always, 1 activeChat, 2 never
    private var dragToDismiss = true
    private var operatorImage = true
    private var customLauncher = false

    private let captionLabel = UILabel()
    private let minPressField = FieldView(label: "Minimum press duration (s)", text: "0.25", keyboard: .decimalPad)

    init() { super.init(title: "Launcher", subtitle: "How and where the launcher appears") }
    required init?(coder: NSCoder) { fatalError() }

    private let visibilityCaptions = [
        "Shown at all times, even without an active conversation.",
        "Only shown while the visitor has an active conversation.",
        "The launcher never appears; present the SDK from your own UI.",
    ]

    override func viewDidLoad() {
        super.viewDidLoad()

        let segmented = DTSegmentedControl(items: ["Always", "Active chat", "Never"]) { [weak self] index in
            self?.visibilityIndex = index
            self?.captionLabel.text = self?.visibilityCaptions[index]
        }
        segmented.heightAnchor.constraint(equalToConstant: 40).isActive = true
        captionLabel.text = visibilityCaptions[0]
        captionLabel.font = .systemFont(ofSize: 12)
        captionLabel.textColor = DT.Colors.textSecondary
        captionLabel.numberOfLines = 0
        let captionWrap = UIStackView(arrangedSubviews: [captionLabel])
        captionWrap.isLayoutMarginsRelativeArrangement = true
        captionWrap.layoutMargins = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: 6)
        let visStack = UIStackView(arrangedSubviews: [segmented, captionWrap])
        visStack.axis = .vertical
        visStack.spacing = 9
        addSection("Visibility mode", visStack)

        let behavior = CardView()
        behavior.addRow(SwitchRowView(title: "Drag to dismiss", subtitle: "Let users swipe the launcher away", isOn: dragToDismiss) { [weak self] in self?.dragToDismiss = $0 })
        behavior.addRow(SwitchRowView(title: "Operator image", subtitle: "Show agent photo in launcher", isOn: operatorImage) { [weak self] in self?.operatorImage = $0 })
        behavior.addRow(SwitchRowView(title: "Custom launcher", subtitle: "Use your own trigger view", isOn: customLauncher) { [weak self] in self?.customLauncher = $0 })
        addSection("Behavior", behavior)

        let gesture = CardView()
        gesture.addRow(minPressField)
        addSection("Gesture", footer: "Long-press duration (seconds) before the drag gesture activates.", gesture)

        add(DTButton(title: "Apply launcher settings", icon: AppIcon.launcher) { [weak self] in self?.apply() })
    }

    private func apply() {
        let mode: VisibilityMode = [.always, .whenActiveChat, .never][visibilityIndex]
        if customLauncher {
            // Apply the visibility mode to your own custom launcher view.
            ZohoSalesIQ.Launcher.setVisibilityModeToCustomLauncher(mode)
        } else {
            // Apply the visibility mode to the SDK's built-in floating launcher.
            ZohoSalesIQ.Launcher.show(mode)
        }
        // Allow (or block) swiping the launcher away.
        ZohoSalesIQ.Launcher.enableDragToDismiss(dragToDismiss)
        // Show or hide the operator's photo on the launcher.
        ZohoSalesIQ.Chat.setVisibility(.attenderImageOnLauncher, visible: operatorImage)
        // Custom launcher icon for the chat action.
        ZohoSalesIQ.Launcher.setIcon(UIImage(systemName: "bubble.left.fill") ?? UIImage(), for: .chat)
        if let duration = Double(minPressField.value.trimmingCharacters(in: .whitespaces)) {
            // Set the long-press duration required before the drag gesture starts.
            ZohoSalesIQ.Launcher.minimumPressDuration(duration)
        }
        Toast.show("Launcher settings applied", tone: .success)
    }
}
