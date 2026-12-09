//
//  CoreViewController.swift  — Screen 02
//  No init buttons; startup is automatic. Global config + live status only.
//

import UIKit
import Mobilisten

final class CoreViewController: ScaffoldViewController {

    private var language = "English"
    private var department = "Support"
    private let pageTitleField = FieldView(label: "Page title", text: "Checkout screen")
    private let sessionIdField = FieldView(label: "Session ID", placeholder: "Optional identifier", autocapitalization: .none)
    private let languageRow: ListRowView
    private let departmentRow: ListRowView
    private let resultBlock = ResultBlockView(label: "Last result")
    private let statusCard = CardView(separated: false)
    private var banner: StatusBannerView

    // Conversation data-provider editors (display / secret key-value fields).
    private enum DPKind { case display, secret }
    private let displayCard = CardView()
    private let secretCard = CardView()
    private var displayFieldViews: [(FieldView, FieldView)] = []
    private var secretFieldViews: [(FieldView, FieldView)] = []

    // present() builder — mirrors the Native Android / RN PresentOptions builder so
    // every screen/list/session-behavior combination is demonstrable (not a hardcoded screen).
    private enum ScreenKind { case conversation, knowledgeBase }
    private enum SessionTypeKind { case chat, call }
    private enum SessionBehaviorKind { case none, alwaysNew, continueOrNew }
    private enum ListTypeKind { case chat, call, all, none }
    private enum ListFilterKind { case ongoing, ended, all }
    private var screenKind: ScreenKind = .conversation
    private var sessionTypeKind: SessionTypeKind = .chat
    private var sessionBehaviorKind: SessionBehaviorKind = .continueOrNew
    private var listTypeKind: ListTypeKind = .all
    private var listFilterKind: ListFilterKind = .ongoing
    private let screenKindRow: ListRowView
    private let sessionTypeRow: ListRowView
    private let sessionBehaviorRow: ListRowView
    private let listTypeRow: ListRowView
    private let listFilterRow: ListRowView
    // Knowledge base rows (only ARTICLES exists; optional article id opens it directly).
    private let kbTypeRow: ListRowView
    private let articleIdField = FieldView(label: "Article ID", placeholder: "Optional — open a specific article", autocapitalization: .none)
    // Separate cards so the whole conversation/KB block can be shown or hidden cleanly
    // (a UIStackView collapses a hidden arranged subview; hiding interleaved rows would not).
    private let conversationCard = CardView()
    private let kbCard = CardView()

    init() {
        languageRow = ListRowView(title: "Language", icon: AppIcon.globe, tint: .primary, value: "English", chevron: true)
        departmentRow = ListRowView(title: "Department", subtitle: "Route new chats", value: "Support", chevron: true)
        screenKindRow = ListRowView(title: "Screen", subtitle: "Conversation / Knowledge base", value: "Conversation", chevron: true)
        sessionTypeRow = ListRowView(title: "Session type", subtitle: "chat / call", value: "Chat", chevron: true)
        sessionBehaviorRow = ListRowView(title: "Session behavior", value: "Continue or new", chevron: true)
        listTypeRow = ListRowView(title: "List", subtitle: "chat / call / all / none", value: "All", chevron: true)
        listFilterRow = ListRowView(title: "List filter", value: "Ongoing", chevron: true)
        kbTypeRow = ListRowView(title: "Type", subtitle: "ResourceType.articles", value: "Articles")
        banner = StatusBannerView(title: "Initializing…", message: "The SDK starts automatically with your stored keys — no manual step.")
        super.init(title: "Core & Config", subtitle: "Global settings and SDK status")
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        add(banner)
        addSection("Status", statusCard)

        let config = CardView()
        config.addRow(makeTappable(languageRow) { [weak self] in self?.cycleLanguage() })
        config.addRow(makeTappable(departmentRow) { [weak self] in self?.cycleDepartment() })
        config.addRow(pageTitleField)
        config.addRow(sessionIdField)
        let configStack = UIStackView(arrangedSubviews: [
            config,
            DTButton(title: "Apply page title", variant: .secondary) { [weak self] in self?.applyPageTitle() },
            DTButton(title: "Apply session ID", variant: .secondary) { [weak self] in self?.applySessionId() },
        ])
        configStack.axis = .vertical
        configStack.spacing = 9
        addSection("Configuration", configStack)

        // present() builder: pick the screen, list, filter and session behavior (like Native Android),
        // then present. "Present SDK" jumps straight to the built screen (showHomepage: false);
        // "Present with homepage" opens the same screen but starts at the homepage (showHomepage: true).
        let screenKindCard = CardView()
        screenKindCard.addRow(makeTappable(screenKindRow) { [weak self] in self?.cycleScreenKind() })
        conversationCard.addRow(makeTappable(sessionTypeRow) { [weak self] in self?.cycleSessionType() })
        conversationCard.addRow(makeTappable(sessionBehaviorRow) { [weak self] in self?.cycleSessionBehavior() })
        conversationCard.addRow(makeTappable(listTypeRow) { [weak self] in self?.cycleListType() })
        conversationCard.addRow(makeTappable(listFilterRow) { [weak self] in self?.cycleListFilter() })
        kbCard.addRow(kbTypeRow)
        kbCard.addRow(articleIdField)
        let present = DTButton(title: "Present SDK") { [weak self] in self?.presentSDK(showHomepage: false) }
        let dismiss = DTButton(title: "Dismiss UI", variant: .secondary) { [weak self] in self?.dismissUI() }
        let row = UIStackView(arrangedSubviews: [present, dismiss])
        row.axis = .horizontal
        row.spacing = 10
        row.distribution = .fillEqually
        let presentStack = UIStackView(arrangedSubviews: [
            screenKindCard,
            conversationCard,
            kbCard,
            row,
            DTButton(title: "Present with homepage", variant: .secondary, icon: AppIcon.homepage) { [weak self] in self?.presentSDK(showHomepage: true) },
        ])
        presentStack.axis = .vertical
        presentStack.spacing = 9
        addSection("Present a screen", presentStack)
        updatePresentRows()
        add(DTButton(title: "Fetch departments", variant: .ghost) { [weak self] in self?.fetchDepartments() })

        let advanced = CardView()
        advanced.addRow(ListRowView(title: "Department picker", subtitle: "getDepartments → setDepartment",
                                    icon: AppIcon.visitor, chevron: true) { [weak self] in
            self?.navigationController?.pushViewController(DepartmentPickerViewController { self?.department = $0 }, animated: true)
        })
        advanced.addRow(ListRowView(title: "Refresh data", subtitle: "refreshData(displayFields / secretFields)",
                                    icon: AppIcon.refresh, chevron: true) { [weak self] in
            self?.navigationController?.pushViewController(RefreshDataViewController(), animated: true)
        })
        advanced.addRow(ListRowView(title: "URI scheme", subtitle: "setUriScheme(scheme, hosts, paths)",
                                    icon: AppIcon.link, chevron: true) { [weak self] in
            self?.navigationController?.pushViewController(URISchemeViewController(), animated: true)
        })
        advanced.addRow(ListRowView(title: "Theme source", subtitle: "setThemeSource · iOS: n/a", chevron: true) {
            Toast.show("iOS: setThemeSource is not available", tone: .danger)
        })
        addSection("Advanced", advanced)

        // Runtime configuration flags via updateConfigurationFlag(_:value:) / MobilistenFlag.
        let flags = CardView()
        flags.addRow(SwitchRowView(title: "Neutral rating disabled", isOn: false) {
            ZohoSalesIQ.updateConfigurationFlag(.neutralRatingDisabled, value: $0)
        })
        flags.addRow(SwitchRowView(title: "Track storage space", isOn: true) {
            ZohoSalesIQ.updateConfigurationFlag(.trackStorageSpace, value: $0)
        })
        flags.addRow(SwitchRowView(title: "End session in in-app", isOn: false) {
            ZohoSalesIQ.updateConfigurationFlag(.showEndSessionInAppNotification, value: $0)
        })
        addSection("Configuration flags", flags)

        // Conversation data provider — registers this app as ZohoSalesIQConversationDelegate,
        // supplying display / secret fields the SDK requests before a conversation / on refreshData.
        let dpToggle = CardView()
        dpToggle.addRow(SwitchRowView(title: "Register data provider", subtitle: "setDataProvider",
                                      icon: AppIcon.refresh, tint: .secondary,
                                      isOn: DataProviderStore.shared.registered) { [weak self] in self?.setDataProviderRegistered($0) })
        addSection("Conversation data provider",
                   footer: "The SDK calls this to fetch display / secret fields; refreshData(…) triggers it, and each request is logged to Events. iOS uses ZohoSalesIQConversationDelegate.",
                   dpToggle)
        // Trigger data delegate — registers this app as ZohoSalesIQTriggerDelegate, supplying
        // display fields the SDK requests before every trigger request (before any conversation).
        let triggerToggle = CardView()
        triggerToggle.addRow(SwitchRowView(title: "Register trigger delegate", subtitle: "Trigger.delegate",
                                           icon: AppIcon.refresh, tint: .secondary,
                                           isOn: DataProviderStore.shared.triggerRegistered) { [weak self] in self?.setTriggerDataProviderRegistered($0) })
        addSection("Trigger data delegate",
                   footer: "The SDK calls this before every trigger request (app landed, page accessed, widget opened, custom action) — before any conversation exists — and merges the fields into visitor_info. Reuses the display fields below. iOS uses ZohoSalesIQTriggerDelegate.",
                   triggerToggle)
        addSection("Display fields", displayCard)
        addSection("Secret fields", secretCard)
        rebuildDataProvider(.display)
        rebuildDataProvider(.secret)

        resultBlock.isHidden = true
        add(resultBlock)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshStatus()
    }

    // Since ListRowView captures its handler at init, wrap value-only rows for tap.
    private func makeTappable(_ row: ListRowView, _ handler: @escaping () -> Void) -> UIView {
        let control = UIControl()
        control.translatesAutoresizingMaskIntoConstraints = false
        control.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: control.topAnchor),
            row.bottomAnchor.constraint(equalTo: control.bottomAnchor),
            row.leadingAnchor.constraint(equalTo: control.leadingAnchor),
            row.trailingAnchor.constraint(equalTo: control.trailingAnchor),
        ])
        row.isUserInteractionEnabled = false
        control.addAction(UIAction { _ in handler() }, for: .touchUpInside)
        return control
    }

    private func refreshStatus() {
        statusCard.subviews.forEach { $0.removeFromSuperview() }
        // Whether chat is currently available (brand online / within business hours).
        let chatEnabled = ZohoSalesIQ.Chat.isEnabled
        // Number of unread chat messages waiting for the visitor.
        let unread = ZohoSalesIQ.Chat.getUnreadMessageCount()
        // The active communication mode (chat / call / chatAndCall / none).
        let mode = ZohoSalesIQ.getCommunicationMode.stringValue
        let badges = UIStackView(arrangedSubviews: [
            BadgeView(chatEnabled ? "Chat available" : "Chat unavailable", tone: chatEnabled ? .success : .warning, icon: AppIcon.check),
            BadgeView("Mode: \(mode)", tone: .primary),
            BadgeView("\(unread) unread", tone: .warning),
        ])
        badges.axis = .horizontal
        badges.spacing = 8
        badges.translatesAutoresizingMaskIntoConstraints = false
        let container = UIView()
        container.addSubview(badges)
        NSLayoutConstraint.activate([
            badges.topAnchor.constraint(equalTo: container.topAnchor, constant: 14),
            badges.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -14),
            badges.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 14),
            badges.trailingAnchor.constraint(lessThanOrEqualTo: container.trailingAnchor, constant: -14),
        ])
        statusCard.addRow(container)
        updateBanner()
    }

    private func updateBanner() {
        // Rebuild banner content by swapping the view.
        let (title, message, variant): (String, String, BannerVariant) = {
            switch SettingsStore.shared.initStatus {
            case .initialized: return ("Initialized at app launch", "The SDK starts automatically with your stored keys — no manual step.", .ok)
            case .keysRequired: return ("Keys required", "Add your app key and access key in Settings — the SDK initializes on next launch.", .info)
            case .failed(let msg): return ("Initialization failed", msg, .danger)
            case .pending: return ("Initializing…", "The SDK starts automatically with your stored keys — no manual step.", .info)
            }
        }()
        let fresh = StatusBannerView(title: title, message: message, variant: variant)
        if let index = contentStack.arrangedSubviews.firstIndex(of: banner) {
            contentStack.removeArrangedSubview(banner)
            banner.removeFromSuperview()
            contentStack.insertArrangedSubview(fresh, at: index)
            banner = fresh
        }
    }

    // MARK: - Actions

    private func applyPageTitle() {
        // Set the page/screen name reported to SalesIQ for visitor tracking.
        ZohoSalesIQ.Tracking.setPageTitle(pageTitleField.value)
        Toast.show("Page title updated", tone: .success)
    }
    private func applySessionId() {
        let trimmed = sessionIdField.value.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        // Tag the visitor's chat activity with your own session identifier.
        ZohoSalesIQ.Chat.setUserSessionID(trimmed)
        Toast.show("Session ID updated", tone: .success)
    }
    private func cycleDepartment() {
        department = department == "Support" ? "Sales" : "Support"
        departmentRow.setValue(department)
        // Set the default department new conversations route to.
        ZohoSalesIQ.Chat.setDepartment(department)
        Toast.show("Default department set to \(department)", tone: .success)
    }
    private func cycleLanguage() {
        let next = nextLanguage(after: language)
        language = next.label
        languageRow.setValue(next.label)
        // Set the chat UI language by ISO code (e.g. "en", "fr").
        ZohoSalesIQ.Chat.setLanguageWithCode(next.code)
        Toast.show("Language set to \(next.label)", tone: .success)
    }
    // Builds the ZSIQScreen described by the present() builder rows above.
    private func buildScreen() -> ZSIQScreen {
        if screenKind == .knowledgeBase {
            // Show the knowledge base articles screen, or a specific article by id.
            let id = articleIdField.value.trimmingCharacters(in: .whitespacesAndNewlines)
            return ZSIQKnowledgeBase(type: .articles, id: id.isEmpty ? nil : id)
        }
        // Pick the conversation list (chat / call / all / none) + its status filter.
        let filter: ZSIQConversationFilter = listFilterKind == .ongoing ? .ongoing : (listFilterKind == .ended ? .ended : .all)
        let list: ZSIQConversationList
        switch listTypeKind {
        case .chat: list = .chat(filter)
        case .call: list = .call(filter)
        case .all:  list = .all(filter)
        case .none: list = .none(filter)
        }
        // Choose how a session opens: reuse an ongoing one, or force a new one.
        let type: ZSIQSessionType = sessionTypeKind == .chat ? .chat : .call
        let behavior: ZSIQSessionBehavior
        switch sessionBehaviorKind {
        case .none: behavior = .none
        case .alwaysNew: behavior = .alwaysNew(type)
        case .continueOrNew: behavior = .continueOrNew(type)
        }
        return ZSIQConversation(list: list, sessionBehavior: behavior)
    }

    private func presentSDK(showHomepage: Bool) {
        // Present the fully-configured screen; showHomepage controls whether the
        // homepage appears on back navigation.
        let screen = buildScreen()
        ZohoSalesIQ.present(screen, showHomepage: showHomepage) { [weak self] error, success in
            self?.showResult(error != nil ? "{\"error\": \"\(error!.message)\"}" : "{\"success\": \(success)}")
        }
    }

    private func cycleScreenKind() {
        screenKind = screenKind == .conversation ? .knowledgeBase : .conversation
        screenKindRow.setValue(screenKind == .conversation ? "Conversation" : "Knowledge base")
        updatePresentRows()
    }
    // Show the conversation card for a conversation screen, the KB card for a knowledge base screen.
    private func updatePresentRows() {
        let isConversation = screenKind == .conversation
        conversationCard.isHidden = !isConversation
        kbCard.isHidden = isConversation
    }
    private func cycleSessionType() {
        sessionTypeKind = sessionTypeKind == .chat ? .call : .chat
        sessionTypeRow.setValue(sessionTypeKind == .chat ? "Chat" : "Call")
    }
    private func cycleSessionBehavior() {
        switch sessionBehaviorKind {
        case .none: sessionBehaviorKind = .alwaysNew
        case .alwaysNew: sessionBehaviorKind = .continueOrNew
        case .continueOrNew: sessionBehaviorKind = .none
        }
        let label: String
        switch sessionBehaviorKind {
        case .none: label = "None"
        case .alwaysNew: label = "Always new"
        case .continueOrNew: label = "Continue or new"
        }
        sessionBehaviorRow.setValue(label)
    }
    private func cycleListType() {
        switch listTypeKind {
        case .chat: listTypeKind = .call
        case .call: listTypeKind = .all
        case .all:  listTypeKind = .none
        case .none: listTypeKind = .chat
        }
        let label: String
        switch listTypeKind {
        case .chat: label = "Chat"
        case .call: label = "Call"
        case .all:  label = "All"
        case .none: label = "None"
        }
        listTypeRow.setValue(label)
    }
    private func cycleListFilter() {
        switch listFilterKind {
        case .ongoing: listFilterKind = .ended
        case .ended: listFilterKind = .all
        case .all: listFilterKind = .ongoing
        }
        let label: String
        switch listFilterKind {
        case .ongoing: label = "Ongoing"
        case .ended: label = "Ended"
        case .all: label = "All"
        }
        listFilterRow.setValue(label)
    }
    private func dismissUI() {
        // Close any SalesIQ UI the SDK is currently showing.
        ZohoSalesIQ.dismissUI()
        Toast.show("SDK UI dismissed")
    }

    // MARK: - Conversation data provider

    private func setDataProviderRegistered(_ on: Bool) {
        // Capture any edits made in the field editors before (un)registering.
        captureDataProvider(.display)
        captureDataProvider(.secret)
        DataProviderStore.shared.registered = on
        // Register (or clear) the ZohoSalesIQConversationDelegate on the SDK.
        SDKManager.shared.setConversationDataProviderRegistered(on)
        Toast.show(on ? "Data provider registered" : "Data provider removed", tone: on ? .success : .default)
    }

    private func setTriggerDataProviderRegistered(_ on: Bool) {
        // Capture any edits made in the display-field editor before (un)registering.
        captureDataProvider(.display)
        DataProviderStore.shared.triggerRegistered = on
        // Set (or clear) the ZohoSalesIQTriggerDelegate on the SDK.
        SDKManager.shared.setTriggerDataProviderRegistered(on)
        Toast.show(on ? "Trigger delegate registered" : "Trigger delegate removed", tone: on ? .success : .default)
    }

    private func fields(_ kind: DPKind) -> [DataProviderField] {
        kind == .display ? DataProviderStore.shared.displayFields : DataProviderStore.shared.secretFields
    }
    private func setFields(_ kind: DPKind, _ value: [DataProviderField]) {
        if kind == .display { DataProviderStore.shared.displayFields = value }
        else { DataProviderStore.shared.secretFields = value }
    }
    private func fieldViews(_ kind: DPKind) -> [(FieldView, FieldView)] {
        kind == .display ? displayFieldViews : secretFieldViews
    }

    /// Reads the live field views back into the store before an add/remove rebuild.
    private func captureDataProvider(_ kind: DPKind) {
        var current = fields(kind)
        for (i, pair) in fieldViews(kind).enumerated() where i < current.count {
            current[i] = DataProviderField(key: pair.0.value, value: pair.1.value)
        }
        setFields(kind, current)
    }

    private func addDataProviderRow(_ kind: DPKind) {
        captureDataProvider(kind)
        var current = fields(kind)
        current.append(DataProviderField(key: "", value: ""))
        setFields(kind, current)
        rebuildDataProvider(kind)
    }

    private func removeDataProviderRow(_ kind: DPKind, _ index: Int) {
        captureDataProvider(kind)
        var current = fields(kind)
        guard current.indices.contains(index) else { return }
        current.remove(at: index)
        setFields(kind, current)
        rebuildDataProvider(kind)
    }

    /// Rebuilds a data-provider card: key/value rows + per-row remove, then the add row.
    private func rebuildDataProvider(_ kind: DPKind) {
        let card = kind == .display ? displayCard : secretCard
        card.clearRows()
        var views: [(FieldView, FieldView)] = []
        for (index, entry) in fields(kind).enumerated() {
            let keyField = FieldView(label: index == 0 ? "Key" : "Key \(index + 1)", text: entry.key,
                                     placeholder: kind == .display ? "e.g. order_id" : "e.g. auth_token", autocapitalization: .none)
            let valueField = FieldView(label: index == 0 ? "Value" : "Value \(index + 1)", text: entry.value,
                                       placeholder: kind == .display ? "e.g. A-1024" : "value")
            views.append((keyField, valueField))

            let fieldsRow = UIStackView(arrangedSubviews: [keyField, valueField])
            fieldsRow.axis = .horizontal
            fieldsRow.distribution = .fillEqually

            let removeBtn = UIButton(type: .system)
            var config = UIButton.Configuration.plain()
            config.image = UIImage(systemName: AppIcon.close)
            config.baseForegroundColor = DT.Colors.danger
            config.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8)
            removeBtn.configuration = config
            removeBtn.accessibilityLabel = "Remove field"
            removeBtn.setContentHuggingPriority(.required, for: .horizontal)
            removeBtn.addAction(UIAction { [weak self] _ in self?.removeDataProviderRow(kind, index) }, for: .touchUpInside)

            let row = UIStackView(arrangedSubviews: [fieldsRow, removeBtn])
            row.axis = .horizontal
            row.alignment = .center
            card.addRow(row)
        }
        if kind == .display { displayFieldViews = views } else { secretFieldViews = views }
        card.addRow(ListRowView(title: "Add key / value", icon: AppIcon.plus, tint: .primary, titleTone: .brand) { [weak self] in self?.addDataProviderRow(kind) })
    }
    private func fetchDepartments() {
        // Fetch the list of chat departments configured in your SalesIQ portal.
        ZohoSalesIQ.Chat.getDepartments { [weak self] error, departments in
            if let error { self?.showResult("{\"error\": \"\(error.localizedDescription)\"}") }
            else { self?.showResult(EventsStore.stringify(["departments": (departments ?? []).map { $0.name }])) }
        }
    }
    private func showResult(_ text: String) {
        resultBlock.setText(text)
        resultBlock.isHidden = false
    }
}
