//
//  DetailScreens.swift
//  Sample-SwiftUI
//
//  The nine v3 detail / destination / showcase screens reached from their lists:
//  Chat detail, Call detail, Resource detail, Category / Department drill-in,
//  Department picker, Event detail, Orders showcase, Refresh data, URI scheme builder.
//  All use the shared primitives so they render identically to the UIKit twin.
//

import SwiftUI
import Mobilisten
import MobilistenCalls
import MobilistenCallsCore

// MARK: - Chat detail (from Chat › Get chats)

struct ChatDetailScreen: View {
    let referenceID: String
    var visitorName: String = "Maya Rivera"
    var email: String = "maya@brand.com"
    var department: String = "Support"
    var question: String = ""
    @State private var result: String?

    var body: some View {
        ScreenScaffold(title: "Conversation", subtitle: "chatId · \(referenceID)") {
            HStack(spacing: 8) {
                Badge(label: "Connected", tone: .success, icon: AppIcon.check)
                Badge(label: department, tone: .primary)
            }

            DTSection(title: "Details") {
                Card {
                    ListRow(title: visitorName, subtitle: email, icon: AppIcon.visitor, tint: .secondary)
                    Hairline()
                    ListRow(title: "Department", value: department)
                    if !question.isEmpty {
                        Hairline()
                        DTField(label: "Question", text: .constant(question))
                    }
                }
            }

            DTButton(title: "Open chat", icon: AppIcon.chat, action: openChat)
            DTButton(title: "End chat", variant: .destructive, action: endChat)
            Text("Open = Chat.show(referenceID:) · End = dismiss the conversation UI.")
                .font(.dt.caption).foregroundColor(.dt.textSecondary).padding(.horizontal, 6)

            if let result { ResultBlock(label: "Last result", text: result) }
        }
    }

    private func openChat() {
        // Open the chat window for this conversation by its reference ID.
        ZohoSalesIQ.Chat.show(referenceID: referenceID)
        result = "{\"opened\": \"\(referenceID)\"}"
        ToastCenter.shared.show("Opening chat", tone: .success)
    }

    private func endChat() {
        // iOS has no public endChat(id:) — dismiss the SDK UI for this conversation instead.
        ZohoSalesIQ.dismissUI()
        result = "{\"dismissed\": \"\(referenceID)\"}"
        ToastCenter.shared.show("Conversation UI dismissed")
    }
}

// MARK: - Call detail (from Calls › Recent)

struct CallDetailScreen: View {
    let conversation: SalesIQConversation

    var body: some View {
        ScreenScaffold(title: "Call", subtitle: "callId · \(conversation.id ?? "—")") {
            DTSection(title: "Details") {
                Card {
                    ListRow(title: conversation.attenderName ?? "Call",
                            subtitle: conversation.departmentName.map { "Department: \($0)" },
                            icon: AppIcon.calls, tint: .secondary)
                    Hairline()
                    ListRow(title: "Question", value: (conversation.question?.isEmpty == false) ? conversation.question! : "—")
                    Hairline()
                    ListRow(title: "Reference", value: conversation.id ?? "—")
                }
            }

            DTButton(title: "Open conversation", icon: AppIcon.calls, action: openConversation)
            Text("present(ZSIQConversation(id:, sessionType: .call)).")
                .font(.dt.caption).foregroundColor(.dt.textSecondary).padding(.horizontal, 6)
        }
    }

    private func openConversation() {
        guard let id = conversation.id else {
            ToastCenter.shared.show("No conversation ID", tone: .danger); return
        }
        // Describe the call conversation to open by its ID.
        let screen = ZSIQConversation(id: id, sessionType: .call)
        // Present that conversation screen via the SDK.
        ZohoSalesIQ.present(screen, showHomepage: false) { error, _ in
            if let error { ToastCenter.shared.show(error.message, tone: .danger) }
            else { ToastCenter.shared.show("Opening conversation", tone: .success) }
        }
    }
}

// MARK: - Resource detail (from KB › Resources / getSingleResource)

struct ResourceDetailScreen: View {
    let resourceID: String
    var title: String
    var category: String
    @State private var loaded: SIQKnowledgeBaseResource?
    @State private var result: String?

    var body: some View {
        ScreenScaffold(title: "Article", subtitle: title) {
            DTSection(title: "Overview") {
                Card {
                    ListRow(title: loaded?.title ?? title, subtitle: category,
                            icon: AppIcon.knowledgeBase, tint: .accent)
                    if let stats = statsLine {
                        Hairline()
                        ListRow(title: "Stats", value: stats)
                    }
                    Hairline()
                    // Tap to copy the ID for present / open / getSingleResource.
                    ListRow(title: "Resource ID", value: resourceID) {
                        UIPasteboard.general.string = resourceID
                        ToastCenter.shared.show("Article ID copied", tone: .success)
                    }
                }
            }

            DTButton(title: "Open in SDK viewer", icon: AppIcon.knowledgeBase, action: openViewer)
            DTButton(title: "Fetch single resource", variant: .secondary, action: fetchSingle)

            if let result { ResultBlock(label: "getSingleResource", text: result) }
        }
        .onAppear(perform: fetchSingle)
    }

    private var statsLine: String? {
        guard let stats = loaded?.stats else { return nil }
        let liked = stats.liked?.intValue ?? 0
        let viewed = stats.viewed?.intValue ?? 0
        return "\(liked) liked · \(viewed) viewed"
    }

    private func openViewer() {
        // Open this article by ID in the SDK's built-in resource viewer.
        ZohoSalesIQ.KnowledgeBase.open(.articles, id: resourceID) { success, error in
            if let error { ToastCenter.shared.show(error.message, tone: .danger) }
            else { ToastCenter.shared.show("Opened in viewer", tone: .success) }
        }
    }

    private func fetchSingle() {
        // Fetch one article's full data (title, stats) by ID without opening UI.
        ZohoSalesIQ.KnowledgeBase.getSingleResource(.articles, id: resourceID) { success, error, resource in
            if let error {
                result = "{\"error\": \"\(error.message)\"}"
            } else {
                loaded = resource
                result = EventsStore.stringify([
                    "id": resource?.id ?? resourceID,
                    "title": resource?.title ?? title,
                    "liked": resource?.stats?.liked?.intValue ?? 0,
                    "viewed": resource?.stats?.viewed?.intValue ?? 0
                ])
            }
        }
    }
}

// MARK: - Category / Department drill-in (from KB)

struct ResourceListScreen: View {
    let title: String
    /// nil = department filter; otherwise category filter.
    var departmentId: String?
    var categoryId: String?
    @State private var resources: [SIQKnowledgeBaseResource] = []
    @State private var loading = true
    @State private var error: String?

    var body: some View {
        ScreenScaffold(title: title, subtitle: subtitle) {
            StateCard(loading: loading, error: error, isEmpty: resources.isEmpty,
                      onRetry: fetch, skeletonRows: 5, emptyIcon: AppIcon.article,
                      emptyTitle: "No articles here",
                      emptySubtitle: "This group has no published resources") {
                ForEach(Array(resources.enumerated()), id: \.offset) { index, resource in
                    if index > 0 { Hairline() }
                    NavigationLink(destination: ResourceDetailScreen(
                        resourceID: resource.id ?? "", title: resource.title ?? "Resource", category: title)) {
                        ListRow(title: resource.title ?? "Resource",
                                subtitle: resource.category?.name, icon: AppIcon.article, tint: .accent, chevron: true)
                    }
                    .buttonStyle(.plain)
                }
            }
            if !loading && error == nil && !resources.isEmpty {
                Text("Rows tap through to Resource detail.")
                    .font(.dt.caption).foregroundColor(.dt.textSecondary).padding(.horizontal, 6)
            }
        }
        .onAppear(perform: fetch)
    }

    private var subtitle: String {
        loading ? "Loading…" : "\(resources.count) articles in this group"
    }

    private func fetch() {
        loading = true
        error = nil
        // Fetch a page of articles filtered by department or category.
        ZohoSalesIQ.KnowledgeBase.getResources(.articles, departmentId: departmentId,
                                                parentCategoryId: categoryId, searchKey: nil,
                                                page: 1, limit: 25) { success, err, list, _ in
            loading = false
            if let err { error = err.message }
            else { resources = list ?? [] }
        }
    }
}

// MARK: - Department picker (from getDepartments)

struct DepartmentPickerScreen: View {
    /// Called when the user selects a department (setDepartment).
    var onSelect: (SIQDepartment) -> Void
    @State private var departments: [SIQDepartment] = []
    @State private var selectedId: String?
    @State private var loading = true
    @State private var error: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScreenScaffold(title: "Department", subtitle: "Route new chats to…") {
            StateCard(loading: loading, error: error, isEmpty: departments.isEmpty,
                      onRetry: fetch, skeletonRows: 4, emptyIcon: AppIcon.visitor,
                      emptyTitle: "No departments",
                      emptySubtitle: "Sign in with real keys to list departments") {
                ForEach(Array(departments.enumerated()), id: \.offset) { index, dept in
                    if index > 0 { Hairline() }
                    ListRow(title: dept.name,
                            subtitle: dept.available ? "Online" : "Offline",
                            onTap: { select(dept) }) {
                        if selectedId == dept.id {
                            Image(systemName: AppIcon.check).foregroundColor(.dt.primary)
                        }
                    }
                }
            }
            if !loading && error == nil && !departments.isEmpty {
                Text("Tap selects (setDepartment). Same pattern for Chat's department field.")
                    .font(.dt.caption).foregroundColor(.dt.textSecondary).padding(.horizontal, 6)
            }
        }
        .onAppear(perform: fetch)
    }

    private func fetch() {
        loading = true
        error = nil
        // Fetch the list of chat departments and their online/offline status.
        ZohoSalesIQ.Chat.getDepartments { err, depts in
            loading = false
            if let err { error = err.localizedDescription }
            else { departments = depts ?? [] }
        }
    }

    private func select(_ dept: SIQDepartment) {
        selectedId = dept.id
        // Route the next chat to the selected department.
        ZohoSalesIQ.Chat.setDepartment(dept.name)
        onSelect(dept)
        ToastCenter.shared.show("Department set to \(dept.name)", tone: .success)
    }
}

// MARK: - Event detail (from Events console)

struct EventDetailScreen: View {
    let event: SDKEvent

    var body: some View {
        ScreenScaffold(title: event.name, subtitle: "\(event.source.rawValue) · \(timeString)") {
            DTSection(title: "Payload") {
                ResultBlock(text: fullPayload)
            }
            DTButton(title: "Copy payload", variant: .secondary, action: copy)
        }
    }

    private var timeString: String {
        let formatter = DateFormatter(); formatter.dateFormat = "HH:mm:ss"; return formatter.string(from: event.timestamp)
    }

    private var fullPayload: String {
        EventsStore.stringify([
            "event": event.name,
            "source": event.source.rawValue,
            "timestamp": timeString,
            "payload": event.payload
        ])
    }

    private func copy() {
        UIPasteboard.general.string = fullPayload
        ToastCenter.shared.show("Payload copied", tone: .success)
    }
}

// MARK: - Orders showcase (customChatId business case)

private struct DemoOrder: Identifiable {
    let id: String
    let title: String
    let status: String
    let statusTone: BadgeTone
    let price: String
    let faqs: [String]
}

struct OrdersShowcaseScreen: View {
    @State private var result: String?

    private let orders: [DemoOrder] = [
        .init(id: "A-1024", title: "Order #A-1024", status: "Delivered", statusTone: .success,
              price: "$129.00", faqs: ["Where is my package?", "Start a return"]),
        .init(id: "A-1057", title: "Order #A-1057", status: "Shipped", statusTone: .primary,
              price: "$58.00", faqs: ["Change delivery address?"]),
    ]

    var body: some View {
        ScreenScaffold(title: "Your orders", subtitle: "A conversation per order") {
            Text("Demonstrates customChatId — the SDK opens (or resumes) the chat mapped to each order id.")
                .font(.dt.caption).foregroundColor(.dt.textSecondary).padding(.horizontal, 4)

            ForEach(orders) { order in
                Card {
                    ListRow(title: order.title, subtitle: "\(order.status) · \(order.price)",
                            icon: AppIcon.grid, tint: .accent) {
                        Badge(label: order.status, tone: order.statusTone)
                    }
                    ForEach(order.faqs, id: \.self) { faq in
                        Hairline()
                        ListRow(title: faq, icon: AppIcon.chat, tint: .primary, titleTone: .primary) {
                            askFAQ(faq, orderId: order.id)
                        }
                    }
                    Hairline()
                    VStack {
                        DTButton(title: "Chat about this order", icon: AppIcon.chat) {
                            chatAboutOrder(order.id)
                        }
                    }.padding(12)
                }
            }

            Text("FAQ chat icon → Chat.start(question, customChatId). \"Chat about this order\" → Chat.startWithTrigger(chatID:) — no question.")
                .font(.dt.caption).foregroundColor(.dt.textSecondary).padding(.horizontal, 4)

            if let result { ResultBlock(label: "Last result", text: result) }
        }
    }

    /// FAQ row → Chat.start with the order id as the custom chat id (chatID param).
    private func askFAQ(_ faq: String, orderId: String) {
        // Start (or resume) the chat mapped to this order id, seeded with the FAQ question.
        ZohoSalesIQ.Chat.start(question: faq, chatID: orderId) { error, chat in
            if let error {
                result = "{\"error\": \"\(error.message)\"}"
                ToastCenter.shared.show("Failed to open chat", tone: .danger)
                presentOrderConversation(orderId)
            } else {
                result = EventsStore.stringify(["customChatId": orderId, "question": faq])
                ToastCenter.shared.show("Chat opened for \(orderId)", tone: .success)
            }
        }
    }

    /// "Chat about this order" → startWithTrigger(actionName:chatID:) — no question.
    private func chatAboutOrder(_ orderId: String) {
        // Start the chat mapped to this order id via a named trigger, with no question.
        ZohoSalesIQ.Chat.startWithTrigger(actionName: "order_chat", chatID: orderId) { error, _ in
            if let error {
                result = "{\"error\": \"\(error.message)\"}"
                ToastCenter.shared.show("Failed to start", tone: .danger)
                presentOrderConversation(orderId)
            } else {
                result = EventsStore.stringify(["startWithTrigger": "order_chat", "customChatId": orderId])
                ToastCenter.shared.show("Chat started for \(orderId)", tone: .success)
            }
        }
    }

    /// Fallback: land the visitor in the order's conversation even if start fails.
    private func presentOrderConversation(_ orderId: String) {
        // Directly present the conversation screen for this order id.
        ZohoSalesIQ.present(ZSIQConversation(id: orderId, sessionType: .chat), showHomepage: false)
    }
}

// MARK: - Refresh data (from Core › Advanced)

struct RefreshDataScreen: View {
    private enum FieldKind: Hashable { case display, secret }
    @State private var kind: FieldKind = .display
    @State private var conversationID = ""
    @State private var result: String?

    private let segments: [(value: FieldKind, label: String)] = [
        (.display, "Display fields"), (.secret, "Secret fields")
    ]

    var body: some View {
        ScreenScaffold(title: "Refresh data", subtitle: "refreshData(SalesIQData)") {
            DTSection(title: "Field type") {
                DTSegmentedControl(segments: segments, selection: $kind)
            }
            DTSection(title: "Conversation") {
                Card {
                    DTField(label: "Conversation ID", text: $conversationID,
                            placeholder: "c_8f2a", autocapitalization: .never)
                }
            }
            Text("Invokes the registered conversation data provider, then pushes the resolved fields to the server.")
                .font(.dt.caption).foregroundColor(.dt.textSecondary).padding(.horizontal, 6)

            DTButton(title: "Refresh", icon: AppIcon.refresh, action: refresh)

            if let result { ResultBlock(label: "Response", text: result) }
        }
    }

    private func refresh() {
        let id = conversationID.trimmingCharacters(in: .whitespaces)
        guard !id.isEmpty else { ToastCenter.shared.show("Enter a conversation ID", tone: .danger); return }
        let data: SalesIQData = kind == .display ? .displayFields(id) : .secretFields(id)
        // Re-run the registered data provider and push the refreshed fields to the server.
        ZohoSalesIQ.refreshData(data) { error in
            if let error {
                result = "{\"error\": \"\(error.message)\"}"
                ToastCenter.shared.show("Refresh failed", tone: .danger)
            } else {
                result = "{\"success\": true}"
                ToastCenter.shared.show("Data refreshed", tone: .success)
            }
        }
    }
}

// MARK: - URI scheme builder (from Core › Advanced) — iOS: n/a

struct URISchemeScreen: View {
    @State private var scheme = "myapp"
    @State private var hosts: [String] = ["example.com"]
    @State private var newHost = ""

    var body: some View {
        ScreenScaffold(title: "URI scheme", subtitle: "setUriScheme(scheme, hosts, paths)") {
            StatusBanner(title: "iOS: n/a",
                         message: "The SalesIQ iOS SDK has no public setUriScheme API. This builder mirrors the native SalesIQUriScheme shape; on Android it maps to setUriScheme.",
                         variant: .warning)

            DTSection(title: "Scheme") {
                Card { DTField(label: "Scheme", text: $scheme, autocapitalization: .never) }
            }
            DTSection(title: "Hosts") {
                Card {
                    ForEach(Array(hosts.enumerated()), id: \.offset) { index, host in
                        if index > 0 { Hairline() }
                        ListRow(title: host)
                    }
                    Hairline()
                    HStack(spacing: 0) {
                        DTField(label: "Add host", text: $newHost, placeholder: "another.com", autocapitalization: .never)
                    }
                    Hairline()
                    ListRow(title: "Add host", icon: AppIcon.plus, tint: .primary, titleTone: .brand) {
                        let host = newHost.trimmingCharacters(in: .whitespaces)
                        guard !host.isEmpty else { return }
                        hosts.append(host); newHost = ""
                    }
                }
            }
            DTSection(title: "Path matchers") {
                Card {
                    ListRow(title: "/orders", subtitle: "Prefix")
                    Hairline()
                    ListRow(title: "/support/faq", subtitle: "Exact")
                }
            }
            DTButton(title: "Apply URI scheme", icon: AppIcon.link) {
                ToastCenter.shared.show("iOS: setUriScheme is not available", tone: .danger)
            }
        }
    }
}
