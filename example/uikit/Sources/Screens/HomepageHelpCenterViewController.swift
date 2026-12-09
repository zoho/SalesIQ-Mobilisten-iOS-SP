//
//  HomepageHelpCenterViewController.swift  — Screen 08
//  Homepage widget visibility + the AI/agent-backed Help Center (HelpCenter.ask).
//

import UIKit
import Mobilisten

private struct WidgetRow { let widget: SIQWidget; let title: String; let icon: String; let tint: IconTint }

final class HomepageHelpCenterViewController: ScaffoldViewController {

    private let questionField = FieldView(label: "Question", placeholder: "Ask anything about the product")
    private let resultBlock = ResultBlockView(label: "Last result")

    private let widgets: [WidgetRow] = [
        .init(widget: .chat, title: "Chat", icon: AppIcon.chat, tint: .primary),
        .init(widget: .call, title: "Call", icon: AppIcon.calls, tint: .secondary),
        .init(widget: .articles, title: "Articles", icon: AppIcon.knowledgeBase, tint: .accent),
        .init(widget: .previousConversation, title: "Previous conversation", icon: AppIcon.events, tint: .primary),
        .init(widget: .imageCard, title: "Image card", icon: AppIcon.article, tint: .secondary),
        .init(widget: .videoCard, title: "Video card", icon: AppIcon.article, tint: .accent),
    ]
    private let initialOn: [SIQWidget: Bool] = [.chat: true, .call: true, .articles: true, .previousConversation: false, .imageCard: false, .videoCard: false]

    init() { super.init(title: "Homepage", subtitle: "Widgets & the help center") }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()

        let homepage = CardView()
        // Turn the SDK's homepage landing view on or off.
        homepage.addRow(SwitchRowView(title: "Enable homepage", subtitle: "Show the SDK landing view", isOn: true) {
            ZohoSalesIQ.Homepage.setEnabled($0)
        })
        addSection("Homepage", homepage)

        let widgetCard = CardView()
        for row in widgets {
            let on = initialOn[row.widget] ?? false
            // Show or hide an individual homepage widget (chat, call, articles…).
            widgetCard.addRow(SwitchRowView(title: row.title, icon: row.icon, tint: row.tint, isOn: on) {
                ZohoSalesIQ.Homepage.setVisibility(row.widget, visible: $0)
            })
        }
        addSection("Widgets", widgetCard)

        let helpCard = CardView()
        helpCard.addRow(questionField)
        let helpStack = UIStackView(arrangedSubviews: [helpCard, DTButton(title: "Ask help center", icon: AppIcon.help) { [weak self] in self?.ask() }])
        helpStack.axis = .vertical
        helpStack.spacing = 9
        addSection("Help center", helpStack)

        resultBlock.isHidden = true
        add(resultBlock)
    }

    private func ask() {
        let question = questionField.value.isEmpty ? nil : questionField.value
        // Open the AI/agent-backed help center, optionally seeded with the visitor's question.
        ZohoSalesIQ.HelpCenter.ask(question) { [weak self] error, success in
            if let error {
                self?.showResult("{\"error\": \"\(error.message)\"}")
                Toast.show("Help center failed to open", tone: .danger)
            } else {
                self?.showResult("{\"opened\": \(success)}")
                Toast.show("Help center opened", tone: .success)
            }
        }
    }

    private func showResult(_ text: String) {
        resultBlock.setText(text)
        resultBlock.isHidden = false
    }
}
