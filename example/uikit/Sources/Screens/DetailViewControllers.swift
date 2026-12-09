//
//  DetailViewControllers.swift
//  Detail / destination / showcase screens reached from the primary screens.
//  Mirrors the SwiftUI Sample's DetailScreens.swift.
//

import UIKit
import Mobilisten
import MobilistenCalls
import MobilistenCallsCore

// MARK: - Chat detail (from getList)

final class ChatDetailViewController: ScaffoldViewController {
    private let referenceID: String
    private let result = ResultBlockView(label: "Last result")

    init(referenceID: String, attenderName: String? = nil, department: String? = nil, question: String? = nil) {
        self.referenceID = referenceID
        super.init(title: "Conversation", subtitle: "chatId · \(referenceID)")
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        let card = CardView()
        card.addRow(ListRowView(title: "Reference ID", value: referenceID))
        addSection("Details", card)
        add(DTButton(title: "Open chat", icon: AppIcon.chat) { [weak self] in self?.open() })
        add(DTButton(title: "Dismiss conversation UI", variant: .destructive) { [weak self] in self?.dismissUI() })
        result.isHidden = true
        add(result)
    }

    private func open() {
        // Open this conversation's chat window by its reference ID.
        ZohoSalesIQ.Chat.show(referenceID: referenceID)
        show("{\"opened\": \"\(referenceID)\"}")
        Toast.show("Opening chat", tone: .success)
    }

    private func dismissUI() {
        // iOS has no public endChat(id:) — dismiss the SDK UI instead.
        ZohoSalesIQ.dismissUI()
        show("{\"dismissed\": \"\(referenceID)\"}")
        Toast.show("Conversation UI dismissed")
    }

    private func show(_ text: String) { result.setText(text); result.isHidden = false }
}

// MARK: - Call detail (from Calls history → present)

final class CallDetailViewController: ScaffoldViewController {
    private let conversation: SalesIQConversation
    private let result = ResultBlockView(label: "Last result")

    init(conversation: SalesIQConversation) {
        self.conversation = conversation
        super.init(title: "Call", subtitle: "conversationId · \(conversation.id ?? "—")")
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        let card = CardView()
        card.addRow(ListRowView(title: conversation.attenderName ?? "Unassigned",
                                subtitle: conversation.departmentName ?? "Operator", icon: AppIcon.visitor))
        card.addRow(ListRowView(title: "Question", value: conversation.question ?? "—"))
        addSection("Details", card)
        add(DTButton(title: "Open conversation", icon: AppIcon.calls) { [weak self] in self?.open() })
        result.isHidden = true
        add(result)
    }

    private func open() {
        guard let id = conversation.id else { Toast.show("Call has no ID", tone: .danger); return }
        // Describe the specific call conversation to open.
        let screen = ZSIQConversation(id: id, sessionType: .call)
        // Present that call conversation's screen.
        ZohoSalesIQ.present(screen, showHomepage: false) { [weak self] error, _ in
            if let error { self?.result.setText("{\"error\": \"\(error.message)\"}"); self?.result.isHidden = false
                Toast.show("Failed to open conversation", tone: .danger)
            } else { self?.result.setText("{\"opened\": \"\(id)\"}"); self?.result.isHidden = false }
        }
    }
}

// MARK: - Resource detail (getSingleResource)

final class ResourceDetailViewController: ScaffoldViewController {
    private let resourceID: String
    private let result = ResultBlockView(label: "getSingleResource")
    private let card = CardView()

    init(resourceID: String) {
        self.resourceID = resourceID
        super.init(title: "Article", subtitle: "resourceId · \(resourceID)")
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        card.addRow(ListRowView(title: "Loading article…"))
        addSection("Details", card)
        add(DTButton(title: "Open article", icon: AppIcon.article) { [weak self] in self?.open() })
        result.isHidden = true
        add(result)
        load()
    }

    private func load() {
        // Fetch one knowledge base article's details by ID (data only, no UI).
        ZohoSalesIQ.KnowledgeBase.getSingleResource(.articles, id: resourceID) { [weak self] _, error, resource in
            guard let self else { return }
            self.card.clearRows()
            if let error {
                self.card.addRow(ListRowView(title: "Failed to load", subtitle: error.message))
            } else {
                self.card.addRow(ListRowView(title: resource?.title ?? "Article",
                                             subtitle: resource?.category?.name ?? "Knowledge base",
                                             icon: AppIcon.article, tint: .accent))
                self.card.addRow(ListRowView(title: "Department", value: resource?.departmentId ?? "—"))
            }
            // Tap to copy the ID for present / open / getSingleResource.
            self.card.addRow(ListRowView(title: "Resource ID", value: self.resourceID) { [weak self] in
                guard let self else { return }
                UIPasteboard.general.string = self.resourceID
                Toast.show("Article ID copied", tone: .success)
            })
        }
    }

    private func open() {
        // Open the article's reader UI by ID.
        ZohoSalesIQ.KnowledgeBase.open(.articles, id: resourceID) { [weak self] success, error in
            if let error { self?.result.setText("{\"error\": \"\(error.message)\"}") }
            else { self?.result.setText("{\"opened\": \(success)}") }
            self?.result.isHidden = false
        }
    }
}

// MARK: - Resource list (category / department drill-in)

final class ResourceListViewController: ScaffoldViewController {
    private let departmentId: String?
    private let categoryId: String?
    private let card = CardView()

    init(title: String, departmentId: String? = nil, categoryId: String? = nil) {
        self.departmentId = departmentId
        self.categoryId = categoryId
        super.init(title: title, subtitle: "Loading…")
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        add(card)
        load()
    }

    private func render(loading: Bool, error: String?, resources: [SIQKnowledgeBaseResource]) {
        card.clearRows()
        stateRows(loading: loading, error: error, isEmpty: resources.isEmpty,
                  onRetry: { [weak self] in self?.load() },
                  skeletonRows: 5, emptyIcon: AppIcon.article, emptyTitle: "No articles here",
                  emptySubtitle: "This group has no published resources",
                  rows: { [weak self] in
                      guard let self else { return [] }
                      return resources.map { resource in
                          let id = resource.id ?? ""
                          return ListRowView(title: resource.title ?? "Article", icon: AppIcon.article,
                                             tint: .accent, chevron: true) { [weak self] in
                              self?.navigationController?.pushViewController(ResourceDetailViewController(resourceID: id), animated: true)
                          }
                      }
                  }).forEach { self.card.addRow($0) }
    }

    private func load() {
        render(loading: true, error: nil, resources: [])
        // Fetch a page of articles, optionally filtered by department/category.
        ZohoSalesIQ.KnowledgeBase.getResources(.articles, departmentId: departmentId,
                                               parentCategoryId: categoryId, searchKey: nil,
                                               page: 1, limit: 25) { [weak self] _, error, list, _ in
            self?.render(loading: false, error: error?.message, resources: list ?? [])
        }
    }
}

// MARK: - Department picker (getDepartments → setDepartment)

final class DepartmentPickerViewController: ScaffoldViewController {
    private let onSelect: ((String) -> Void)?
    private let card = CardView()

    init(onSelect: ((String) -> Void)? = nil) {
        self.onSelect = onSelect
        super.init(title: "Departments", subtitle: "Tap to route new chats")
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        add(card)
        load()
    }

    private func render(loading: Bool, error: String?, departments: [SIQDepartment]) {
        card.clearRows()
        stateRows(loading: loading, error: error, isEmpty: departments.isEmpty,
                  onRetry: { [weak self] in self?.load() },
                  skeletonRows: 4, emptyIcon: AppIcon.visitor, emptyTitle: "No departments",
                  emptySubtitle: "Sign in with real keys to list departments",
                  rows: { [weak self] in
                      guard let self else { return [] }
                      return departments.map { dept in
                          let name = dept.name
                          return ListRowView(title: name, subtitle: dept.available ? "Online" : "Offline",
                                             chevron: true) { [weak self] in
                              // Route new conversations to the tapped department.
                              ZohoSalesIQ.Chat.setDepartment(name)
                              self?.onSelect?(name)
                              Toast.show("Routing to \(name)", tone: .success)
                              self?.navigationController?.popViewController(animated: true)
                          }
                      }
                  }).forEach { self.card.addRow($0) }
    }

    private func load() {
        render(loading: true, error: nil, departments: [])
        // Fetch the list of chat departments configured in your SalesIQ portal.
        ZohoSalesIQ.Chat.getDepartments { [weak self] error, depts in
            self?.render(loading: false, error: error?.localizedDescription, departments: depts ?? [])
        }
    }
}

// MARK: - Event detail

final class EventDetailViewController: ScaffoldViewController {
    private let event: SDKEvent

    init(event: SDKEvent) {
        self.event = event
        super.init(title: "Event", subtitle: event.name)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        let summary = CardView()
        summary.addRow(ListRowView(title: "Name", value: event.name))
        summary.addRow(ListRowView(title: "Source", value: event.source.rawValue.capitalized))
        let formatter = DateFormatter(); formatter.dateFormat = "HH:mm:ss"
        summary.addRow(ListRowView(title: "Time", value: formatter.string(from: event.timestamp)))
        addSection("Summary", summary)

        let payload = ResultBlockView(label: "Raw payload")
        payload.setText(event.payload.isEmpty ? "{}" : event.payload)
        addSection("Payload", payload)
    }
}

// MARK: - Orders showcase (customChatId)

private struct DemoOrder { let id: String; let title: String; let status: String; let tone: BadgeTone; let faqs: [String] }

final class OrdersShowcaseViewController: ScaffoldViewController {
    private let result = ResultBlockView(label: "Last result")
    private let orders: [DemoOrder] = [
        .init(id: "A-1024", title: "Order #A-1024", status: "Delivered", tone: .success, faqs: ["Where is my package?", "Start a return"]),
        .init(id: "A-1057", title: "Order #A-1057", status: "Shipped", tone: .primary, faqs: ["Change delivery address?"]),
        .init(id: "A-1090", title: "Order #A-1090", status: "Processing", tone: .warning, faqs: ["Can I cancel this order?"]),
    ]

    init() { super.init(title: "Your orders", subtitle: "customChatId — a chat per order") }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        add(StatusBannerView(title: "Order-scoped conversations",
                             message: "customChatId maps a chat to a business entity so agents see full context.",
                             variant: .info))
        for order in orders {
            let card = CardView()
            card.addRow(ListRowView(title: order.title, subtitle: "Order \(order.id)", icon: AppIcon.homepage,
                                    tint: .accent, trailing: BadgeView(order.status, tone: order.tone)))
            for faq in order.faqs {
                card.addRow(ListRowView(title: faq, icon: AppIcon.chat, tint: .primary, chevron: true) { [weak self] in
                    self?.askFaq(order.id, faq)
                })
            }
            addSection(order.id, card)
            add(DTButton(title: "Chat about this order", icon: AppIcon.chat) { [weak self] in self?.chatAbout(order.id) })
        }
        result.isHidden = true
        add(result)
    }

    private func askFaq(_ orderId: String, _ faq: String) {
        // Start a chat scoped to this order — chatID maps the conversation to the order.
        ZohoSalesIQ.Chat.start(question: faq, chatID: orderId) { [weak self] error, _ in
            if let error { self?.show("{\"error\": \"\(error.message)\"}"); Toast.show("Failed to start chat", tone: .danger); self?.presentOrderConversation(orderId) }
            else { self?.show("{\"customChatId\": \"\(orderId)\", \"question\": \"\(faq)\"}"); Toast.show("Chat for \(orderId)", tone: .success) }
        }
    }

    private func chatAbout(_ orderId: String) {
        // Fire a portal-configured trigger for a chat scoped to this order.
        ZohoSalesIQ.Chat.startWithTrigger(actionName: "order_chat", chatID: orderId) { [weak self] error, _ in
            if let error { self?.show("{\"error\": \"\(error.message)\"}"); Toast.show("Failed to start chat", tone: .danger); self?.presentOrderConversation(orderId) }
            else { self?.show("{\"startWithTrigger\": \"order_chat\", \"customChatId\": \"\(orderId)\"}"); Toast.show("Chat for \(orderId)", tone: .success) }
        }
    }

    /// Fallback: land the visitor in the order's conversation even if start fails.
    private func presentOrderConversation(_ orderId: String) {
        // Directly present the order's chat conversation by ID.
        ZohoSalesIQ.present(ZSIQConversation(id: orderId, sessionType: .chat), showHomepage: false)
    }

    private func show(_ text: String) { result.setText(text); result.isHidden = false }
}

// MARK: - Refresh data

final class RefreshDataViewController: ScaffoldViewController {
    private enum Kind { case display, secret }
    private var kind: Kind = .display
    private let idField = FieldView(label: "Conversation ID", placeholder: "conversation / chat id", autocapitalization: .none)
    private let result = ResultBlockView(label: "refreshData")

    init() { super.init(title: "Refresh data", subtitle: "refreshData(SalesIQData)") }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        let segmentedControl = DTSegmentedControl(items: ["Display fields", "Secret fields"]) { [weak self] index in
            self?.kind = index == 0 ? .display : .secret
        }
        addSection("Field type", segmentedControl)
        let card = CardView(); card.addRow(idField)
        addSection("Target", card)
        add(DTButton(title: "Refresh data", icon: AppIcon.refresh) { [weak self] in self?.refresh() })
        result.isHidden = true
        add(result)
    }

    private func refresh() {
        let id = idField.value.trimmingCharacters(in: .whitespaces)
        guard !id.isEmpty else { Toast.show("Enter a conversation ID", tone: .danger); return }
        // Choose which visitor field set to refresh (display fields vs. secret fields).
        let data: SalesIQData = kind == .display ? .displayFields(id) : .secretFields(id)
        // Ask the SDK to re-fetch that data for the given conversation.
        ZohoSalesIQ.refreshData(data) { [weak self] error in
            if let error { self?.result.setText("{\"error\": \"\(error.message)\"}"); Toast.show("Refresh failed", tone: .danger) }
            else { self?.result.setText("{\"refreshed\": \"\(id)\"}"); Toast.show("Refresh requested", tone: .success) }
            self?.result.isHidden = false
        }
    }
}

// MARK: - URI scheme (iOS: no public setUriScheme; builder mirrors the shape)

final class URISchemeViewController: ScaffoldViewController {
    private let schemeField = FieldView(label: "Scheme", text: "myapp", autocapitalization: .none)
    private let hostField = FieldView(label: "Hosts", text: "salesiq", autocapitalization: .none)
    private let pathField = FieldView(label: "Paths", text: "/chat", autocapitalization: .none)

    init() { super.init(title: "URI scheme", subtitle: "setUriScheme(scheme, hosts, paths)") }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        add(StatusBannerView(title: "iOS note",
                             message: "The SalesIQ iOS SDK has no public setUriScheme API. This builder mirrors the shape; on Android it maps to setUriScheme.",
                             variant: .info))
        let card = CardView()
        card.addRow(schemeField); card.addRow(hostField); card.addRow(pathField)
        addSection("Deep link", card)
        add(DTButton(title: "Apply URI scheme", icon: AppIcon.link) {
            Toast.show("iOS: setUriScheme is not available", tone: .danger)
        })
    }
}
