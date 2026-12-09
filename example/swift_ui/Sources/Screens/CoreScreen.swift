//
//  CoreScreen.swift  — Screen 02
//  The deepest screen. present() builder, configuration (language/department/page/session),
//  configuration builder (auth/fonts), advanced (theme/refresh/timeout/URI), config flags,
//  the conversation data provider, and live status. Startup stays automatic.
//

import SwiftUI
import Mobilisten

struct CoreScreen: View {
    @EnvironmentObject private var settings: SettingsStore
    @ObservedObject private var dataProvider = DataProviderStore.shared

    // Present() builder
    private enum ScreenKind: Hashable { case conversation, knowledgeBase }
    private enum SessionType: Hashable { case chat, call }
    private enum SessionBehavior: Hashable { case none, alwaysNew, continueOrNew }
    private enum ListType: Hashable { case chat, call, all, none }
    private enum ListFilter: Hashable { case ongoing, ended, all }
    @State private var screenKind: ScreenKind = .conversation
    @State private var sessionType: SessionType = .chat
    @State private var sessionBehavior: SessionBehavior = .continueOrNew
    @State private var listType: ListType = .all
    @State private var listFilter: ListFilter = .ongoing

    // Configuration
    @State private var language = "English"
    @State private var department = "Support"
    @State private var operatorEmail = ""
    @State private var pageTitle = "Checkout screen"
    @State private var sessionId = ""

    // Configuration builder
    private enum AuthMode: Hashable { case guest, userID, jwt }
    @State private var authMode: AuthMode = .guest
    @State private var userIdOrToken = ""
    @State private var customFonts = false

    // Advanced
    private enum ThemeSource: Hashable { case portal, sdk }
    @State private var themeSource: ThemeSource = .portal

    // Configuration flags
    @State private var neutralRatingDisabled = false
    @State private var trackStorageSpace = true
    @State private var endSessionInApp = false

    // Status
    @State private var chatEnabled: Bool? = nil
    @State private var unreadCount: Int? = nil
    @State private var communicationMode = "—"
    @State private var result: String?

    var body: some View {
        ScreenScaffold(title: "Core & Config", subtitle: "Configuration, navigation & status") {
            StatusBanner(title: bannerTitle, message: bannerBody, variant: bannerVariant)

            statusSection
            presentSection
            configurationSection
            configBuilderSection
            advancedSection
            configFlagsSection
            dataProviderSection
            triggerDataProviderSection

            if let result { ResultBlock(label: "Response", text: result) }
        }
        .onAppear {
            // Report the current screen name to the SDK for visitor tracking.
            ZohoSalesIQ.Tracking.setPageTitle("Core & Configuration")
            refreshStatus()
        }
    }

    // MARK: - Status

    private var statusSection: some View {
        DTSection(title: "Status") {
            Card(separated: false) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Badge(label: chatBadgeLabel, tone: (chatEnabled ?? false) ? .success : .warning, icon: AppIcon.check)
                        Badge(label: "Brand online", tone: .success)
                        Badge(label: "Mode: \(communicationMode)", tone: .primary)
                        Badge(label: unreadCount.map { "\($0) unread" } ?? "Unread…", tone: .warning)
                        Badge(label: "Single-chat: off", tone: .primary)
                    }
                    .padding(14)
                }
            }
        }
    }

    // MARK: - present() builder

    private var presentSection: some View {
        DTSection(title: "Present a screen") {
            Card {
                VStack {
                    DTSegmentedControl(segments: [(ScreenKind.conversation, "Conversation"), (.knowledgeBase, "Knowledge base")],
                                       selection: $screenKind)
                }.padding(.horizontal, 14).padding(.top, 12).padding(.bottom, 4)
                if screenKind == .conversation {
                    Hairline()
                    ListRow(title: "Session type", subtitle: "chat / call", value: sessionType == .chat ? "Chat" : "Call") {
                        sessionType = sessionType == .chat ? .call : .chat
                    }
                    Hairline()
                    ListRow(title: "Session behavior", value: sessionBehaviorLabel, chevron: true) {
                        sessionBehavior = nextBehavior(sessionBehavior)
                    }
                    Hairline()
                    ListRow(title: "List", subtitle: "withList(type, filter)", value: "\(listTypeLabel) · \(listFilterLabel)") {
                        cycleList()
                    }
                }
            }
            DTButton(title: "present(...)", icon: AppIcon.list, action: presentSDK)
            DTButton(title: "Dismiss UI", variant: .secondary, action: dismissUI)
        }
    }

    // MARK: - Configuration

    private var configurationSection: some View {
        DTSection(title: "Configuration") {
            Card {
                ListRow(title: "Language", icon: AppIcon.globe, tint: .primary, value: language, chevron: true, onTap: cycleLanguage)
                Hairline()
                NavigationLink(destination: DepartmentPickerScreen { department = $0.name }) {
                    ListRow(title: "Department", subtitle: "Route new chats", value: department, chevron: true)
                }.buttonStyle(.plain)
                Hairline()
                DTField(label: "Operator email · iOS: n/a", text: $operatorEmail, placeholder: "agent@brand.com", autocapitalization: .never)
                Hairline()
                DTField(label: "Page title", text: $pageTitle)
                Hairline()
                DTField(label: "Session ID", text: $sessionId, placeholder: "Optional identifier", autocapitalization: .never)
            }
            HStack(spacing: 10) {
                DTButton(title: "Apply page title", variant: .secondary, action: applyPageTitle)
                DTButton(title: "Apply session ID", variant: .secondary, action: applySessionId)
            }
        }
    }

    // MARK: - Configuration builder

    private var configBuilderSection: some View {
        DTSection(title: "Configuration builder", footer: "Illustrative only — not applied in this demo. In a real app, auth mode drives SalesIQConfiguration and fonts require bundled font files, both wired at the init call.") {
            Card {
                VStack {
                    DTSegmentedControl(segments: [(AuthMode.guest, "Guest"), (.userID, "User ID"), (.jwt, "JWT")],
                                       selection: $authMode)
                }.padding(.horizontal, 14).padding(.vertical, 12)
                if authMode != .guest {
                    Hairline()
                    DTField(label: "User ID / token", text: $userIdOrToken, placeholder: "Provide for registered visitor", autocapitalization: .never)
                }
                Hairline()
                SwitchRow(title: "Custom fonts", subtitle: "regular · medium", icon: AppIcon.doc, isOn: $customFonts)
            }
        }
    }

    // MARK: - Advanced

    private var advancedSection: some View {
        DTSection(title: "Advanced") {
            Card {
                ListRow(title: "Theme source", subtitle: "setThemeSource · iOS: n/a",
                        icon: AppIcon.theme, tint: .primary, value: themeSource == .portal ? "Portal" : "SDK") {
                    ToastCenter.shared.show("iOS: setThemeSource is not available", tone: .danger)
                }
                Hairline()
                NavigationLink(destination: RefreshDataScreen()) {
                    ListRow(title: "Refresh data", subtitle: "display / secret fields",
                            icon: AppIcon.refresh, tint: .secondary, chevron: true)
                }.buttonStyle(.plain)
                Hairline()
                ListRow(title: "Timeout", subtitle: "secret / card / display · iOS: plist FLAGS",
                        icon: AppIcon.clock, tint: .accent, value: "n/a") {
                    ToastCenter.shared.show("iOS: timeouts are configured via MobilistenConfiguration.plist", tone: .danger)
                }
                Hairline()
                NavigationLink(destination: URISchemeScreen()) {
                    ListRow(title: "URI scheme", subtitle: "setUriScheme · iOS: n/a",
                            icon: AppIcon.link, tint: .primary, chevron: true)
                }.buttonStyle(.plain)
            }
        }
    }

    // MARK: - Configuration flags

    private var configFlagsSection: some View {
        DTSection(title: "Configuration flags") {
            Card {
                SwitchRow(title: "Neutral rating disabled", isOn: flagBinding($neutralRatingDisabled, .neutralRatingDisabled))
                Hairline()
                SwitchRow(title: "Track storage space", isOn: flagBinding($trackStorageSpace, .trackStorageSpace))
                Hairline()
                SwitchRow(title: "End session in in-app", isOn: flagBinding($endSessionInApp, .showEndSessionInAppNotification))
            }
        }
    }

    private func flagBinding(_ state: Binding<Bool>, _ flag: MobilistenFlag) -> Binding<Bool> {
        Binding(get: { state.wrappedValue }, set: {
            state.wrappedValue = $0
            // Toggle an SDK configuration flag (e.g. neutral rating, storage tracking) at runtime.
            ZohoSalesIQ.updateConfigurationFlag(flag, value: $0)
        })
    }

    // MARK: - Data provider

    private var dataProviderSection: some View {
        DTSection(title: "Conversation data provider",
                  footer: "The SDK calls this to fetch display / secret fields; refreshData(…) triggers it, and each request is logged to Events. iOS uses ZohoSalesIQConversationDelegate.") {
            Card {
                SwitchRow(title: "Register data provider", subtitle: "setDataProvider", icon: AppIcon.refresh, tint: .secondary,
                          isOn: dataProviderBinding)
            }
            dataProviderFieldEditor(title: "Display fields", fields: $dataProvider.displayFields,
                                    keyPlaceholder: "e.g. order_id", valuePlaceholder: "e.g. A-1024")
            dataProviderFieldEditor(title: "Secret fields", fields: $dataProvider.secretFields,
                                    keyPlaceholder: "e.g. auth_token", valuePlaceholder: "value")
        }
    }

    private var triggerDataProviderSection: some View {
        DTSection(title: "Trigger data delegate",
                  footer: "The SDK calls this before every trigger request (app landed, page accessed, widget opened, custom action) — before any conversation exists — and merges the fields into visitor_info. Reuses the display fields above. iOS uses ZohoSalesIQTriggerDelegate.") {
            Card {
                SwitchRow(title: "Register trigger delegate", subtitle: "Trigger.delegate", icon: AppIcon.refresh, tint: .secondary,
                          isOn: triggerDataProviderBinding)
            }
        }
    }

    /// Dynamic key/value editor (same UX as Visitor custom info) for a set of
    /// data-provider fields — add rows, edit key + value, remove per row.
    @ViewBuilder
    private func dataProviderFieldEditor(title: String, fields: Binding<[DataProviderField]>,
                                         keyPlaceholder: String, valuePlaceholder: String) -> some View {
        Text(title)
            .font(.system(size: 12))
            .foregroundColor(.dt.textSecondary)
            .padding(.horizontal, 6)
        Card {
            ForEach(fields) { $field in
                HStack(spacing: 0) {
                    DTField(label: "Key", text: $field.key, placeholder: keyPlaceholder, autocapitalization: .never)
                    DTField(label: "Value", text: $field.value, placeholder: valuePlaceholder)
                    Button(action: { fields.wrappedValue.removeAll { $0.id == field.id } }) {
                        Image(systemName: AppIcon.close)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.dt.danger)
                            .frame(width: 34, height: 44)
                    }
                    .accessibilityLabel("Remove field")
                }
                Hairline()
            }
            ListRow(title: "Add key / value", icon: AppIcon.plus, tint: .primary, titleTone: .brand) {
                fields.wrappedValue.append(DataProviderField(key: "", value: ""))
            }
        }
    }

    private var dataProviderBinding: Binding<Bool> {
        Binding(get: { dataProvider.registered }, set: {
            dataProvider.registered = $0
            SDKManager.shared.setConversationDataProviderRegistered($0)
            ToastCenter.shared.show($0 ? "Data provider registered" : "Data provider removed",
                                    tone: $0 ? .success : .default)
        })
    }

    private var triggerDataProviderBinding: Binding<Bool> {
        Binding(get: { dataProvider.triggerRegistered }, set: {
            dataProvider.triggerRegistered = $0
            SDKManager.shared.setTriggerDataProviderRegistered($0)
            ToastCenter.shared.show($0 ? "Trigger delegate registered" : "Trigger delegate removed",
                                    tone: $0 ? .success : .default)
        })
    }

    // MARK: - Actions

    private func refreshStatus() {
        // Check whether chat is currently available to visitors.
        chatEnabled = ZohoSalesIQ.Chat.isEnabled
        // Read how many unread chat messages are waiting.
        unreadCount = ZohoSalesIQ.Chat.getUnreadMessageCount()
        // Read the current communication mode (chat, call, etc.).
        communicationMode = ZohoSalesIQ.getCommunicationMode.stringValue
    }

    private func applyPageTitle() {
        // Report a custom page title to the SDK for visitor tracking.
        ZohoSalesIQ.Tracking.setPageTitle(pageTitle)
        ToastCenter.shared.show("Page title updated", tone: .success)
    }

    private func applySessionId() {
        let trimmed = sessionId.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        // Tag the visitor's chats with a custom session identifier.
        ZohoSalesIQ.Chat.setUserSessionID(trimmed)
        ToastCenter.shared.show("Session ID updated", tone: .success)
    }

    private func cycleLanguage() {
        let next = nextLanguage(after: language)
        language = next.label
        // Keep the shared settings language in sync so the Settings picker matches.
        settings.languageLabel = next.label
        // Set the chat UI language using a language code (e.g. "en", "fr").
        ZohoSalesIQ.Chat.setLanguageWithCode(next.code)
        ToastCenter.shared.show("Language set to \(next.label)", tone: .success)
    }

    private func presentSDK() {
        let screen: ZSIQScreen
        if screenKind == .knowledgeBase {
            // Describe a knowledge base screen (articles) to present.
            screen = ZSIQKnowledgeBase(type: .articles)
        } else {
            let list = buildList()
            let behavior = buildBehavior()
            // Describe a conversation screen with the chosen list and session behavior.
            screen = ZSIQConversation(list: list, sessionBehavior: behavior)
        }
        // Present the chosen SDK screen; the callback reports success or an error.
        ZohoSalesIQ.present(screen, showHomepage: false) { error, success in
            if let error {
                result = "{\"error\": \"\(error.message)\"}"
                ToastCenter.shared.show("Present failed", tone: .danger)
            } else {
                result = "{\"success\": \(success)}"
            }
        }
    }

    private func buildList() -> ZSIQConversationList {
        let filter: ZSIQConversationFilter = listFilter == .ongoing ? .ongoing : (listFilter == .ended ? .ended : .all)
        switch listType {
        case .chat: return .chat(filter)
        case .call: return .call(filter)
        case .all:  return .all(filter)
        case .none: return .none(filter)
        }
    }

    private func buildBehavior() -> ZSIQSessionBehavior {
        let type: ZSIQSessionType = sessionType == .chat ? .chat : .call
        switch sessionBehavior {
        case .none: return .none
        case .alwaysNew: return .alwaysNew(type)
        case .continueOrNew: return .continueOrNew(type)
        }
    }

    private func dismissUI() {
        // Close any SDK screen currently on top.
        ZohoSalesIQ.dismissUI()
        ToastCenter.shared.show("SDK UI dismissed")
    }

    // MARK: - Labels

    private func nextBehavior(_ current: SessionBehavior) -> SessionBehavior {
        switch current { case .none: return .alwaysNew; case .alwaysNew: return .continueOrNew; case .continueOrNew: return .none }
    }
    private var sessionBehaviorLabel: String {
        switch sessionBehavior { case .none: return "None"; case .alwaysNew: return "Always new"; case .continueOrNew: return "Continue / new" }
    }
    private func cycleList() {
        // Cycle filter first, then type when wrapping.
        switch listFilter {
        case .ongoing: listFilter = .ended
        case .ended: listFilter = .all
        case .all:
            listFilter = .ongoing
            switch listType {
            case .chat: listType = .call
            case .call: listType = .all
            case .all: listType = .none
            case .none: listType = .chat
            }
        }
    }
    private var listTypeLabel: String {
        switch listType { case .chat: return "Chat"; case .call: return "Call"; case .all: return "All"; case .none: return "None" }
    }
    private var listFilterLabel: String {
        switch listFilter { case .ongoing: return "ongoing"; case .ended: return "ended"; case .all: return "all" }
    }

    private var chatBadgeLabel: String {
        guard let chatEnabled else { return "Chat status…" }
        return chatEnabled ? "Chat available" : "Chat unavailable"
    }
    private var bannerVariant: BannerVariant {
        switch settings.initStatus {
        case .initialized: return .ok
        case .failed: return .danger
        default: return .info
        }
    }
    private var bannerTitle: String {
        switch settings.initStatus {
        case .initialized: return "Initialized at app launch"
        case .keysRequired: return "Keys required"
        case .failed: return "Initialization failed"
        case .pending: return "Initializing…"
        }
    }
    private var bannerBody: String {
        if case .keysRequired = settings.initStatus {
            return "Add your app key and access key in Settings — the SDK initializes on next launch."
        }
        return "Automatic with your stored keys — no manual init."
    }
}
