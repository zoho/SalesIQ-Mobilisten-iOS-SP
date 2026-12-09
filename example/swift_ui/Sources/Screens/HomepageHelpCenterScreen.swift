//
//  HomepageHelpCenterScreen.swift  — Screen 08
//  Homepage widget visibility + the AI/agent-backed Help Center (HelpCenter.ask).
//

import SwiftUI
import Mobilisten

private struct WidgetRow {
    let widget: SIQWidget
    let title: String
    let icon: String
    let tint: IconTint
}

struct HomepageHelpCenterScreen: View {
    @State private var homepageEnabled = true
    @State private var widgetState: [SIQWidget: Bool] = [
        .chat: true, .call: true, .articles: true, .previousConversation: false,
        .imageCard: false, .videoCard: false
    ]
    @State private var question = ""
    @State private var result: String?

    private let widgets: [WidgetRow] = [
        .init(widget: .chat, title: "Chat", icon: AppIcon.chat, tint: .primary),
        .init(widget: .call, title: "Call", icon: AppIcon.calls, tint: .secondary),
        .init(widget: .articles, title: "Articles", icon: AppIcon.knowledgeBase, tint: .accent),
        .init(widget: .previousConversation, title: "Previous conversation", icon: AppIcon.events, tint: .primary),
        .init(widget: .imageCard, title: "Image card", icon: AppIcon.article, tint: .secondary),
        .init(widget: .videoCard, title: "Video card", icon: AppIcon.article, tint: .accent),
    ]

    var body: some View {
        ScreenScaffold(title: "Homepage", subtitle: "Widgets & the help center") {
            DTSection(title: "Homepage") {
                Card {
                    SwitchRow(title: "Enable homepage", subtitle: "Show the SDK landing view", isOn: homepageBinding)
                }
            }

            DTSection(title: "Widgets") {
                Card {
                    ForEach(Array(widgets.enumerated()), id: \.offset) { index, row in
                        if index > 0 { Hairline() }
                        SwitchRow(title: row.title, icon: row.icon, tint: row.tint, isOn: widgetBinding(row.widget))
                    }
                }
            }

            DTSection(title: "Help center") {
                Card {
                    DTField(label: "Question", text: $question, placeholder: "Ask anything about the product")
                }
                DTButton(title: "Ask help center", icon: AppIcon.help, action: askHelpCenter)
            }

            if let result { ResultBlock(label: "Last result", text: result) }
        }
        // Report the current screen name to the SDK for visitor tracking.
        .onAppear { ZohoSalesIQ.Tracking.setPageTitle("Homepage & Help Center") }
    }

    private var homepageBinding: Binding<Bool> {
        // Turn the SDK's homepage landing view on or off.
        Binding(get: { homepageEnabled }, set: { homepageEnabled = $0; ZohoSalesIQ.Homepage.setEnabled($0) })
    }
    private func widgetBinding(_ widget: SIQWidget) -> Binding<Bool> {
        // Show or hide a single homepage widget (chat, call, articles, etc.).
        Binding(get: { widgetState[widget] ?? false },
                set: { widgetState[widget] = $0; ZohoSalesIQ.Homepage.setVisibility(widget, visible: $0) })
    }

    private func askHelpCenter() {
        // Open the AI/agent-backed help center, optionally pre-filled with a question.
        ZohoSalesIQ.HelpCenter.ask(question.isEmpty ? nil : question) { error, success in
            if let error {
                result = "{\"error\": \"\(error.message)\"}"
                ToastCenter.shared.show("Help center failed to open", tone: .danger)
            } else {
                result = "{\"opened\": \(success)}"
                ToastCenter.shared.show("Help center opened", tone: .success)
            }
        }
    }
}
