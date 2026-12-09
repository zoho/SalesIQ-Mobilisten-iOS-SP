//
//  ChatScreen.swift  — Screen 05
//  Start / trigger, open, get chats, end, titles, waiting time, feedback, chat actions,
//  attributes, full component visibility, operator image, and the Orders showcase.
//

import SwiftUI
import Mobilisten
import MobilistenCore

struct ChatScreen: View {
    @State private var question = ""
    @State private var department = "Support"
    @State private var triggerAction = ""
    @State private var attrName = ""
    @State private var attrInfo = ""
    @State private var chatId = ""
    @State private var getFilterAll = true
    @State private var chats: [SIQVisitorChat] = []

    // Behavior
    @State private var onlineTitle = ""
    @State private var offlineTitle = ""
    @State private var waitingTime = "30"
    @State private var hideQueue = false
    @State private var feedbackAfterSkip = true
    @State private var chatActionTimeout = "30"
    @State private var actionName = "apply_coupon"
    @State private var conversationTitle = ""
    @State private var conversationVisible = true

    // Component visibility — the full chat-window ChatComponent set. (attenderImageOnLauncher
    // lives on Launcher, inAppNotifications on Notifications; deprecated/unavailable excluded.)
    @State private var componentVisibility: [ChatComponent: Bool] = [:]

    // Operator image
    @State private var attenderId = ""
    @State private var attenderImage: UIImage?

    @State private var result: String?

    var body: some View {
        ScreenScaffold(title: "Chat", subtitle: "Conversations & window components") {
            DTButton(title: "Start a conversation", icon: AppIcon.chat, action: startConversation)
            NavigationLink(destination: OrdersShowcaseScreen()) {
                DTButtonLabel(title: "Orders demo — a chat per order", icon: AppIcon.grid, variant: .secondary)
            }.buttonStyle(.plain)
            Text("customChatId maps a chat to a business entity (order / ticket). See the Orders showcase →")
                .font(.dt.caption).foregroundColor(.dt.textSecondary).padding(.horizontal, 6)

            newChatSection
            manageSection
            behaviorSection
            chatActionsSection
            conversationsSection
            componentsSection
            operatorImageSection

            if let result { ResultBlock(label: "Last result", text: result) }
        }
        // Report the current screen name to the SDK for visitor tracking.
        .onAppear { ZohoSalesIQ.Tracking.setPageTitle("Chat") }
    }

    // MARK: - New chat

    private var newChatSection: some View {
        DTSection(title: "New chat") {
            Card {
                DTField(label: "Question", text: $question, placeholder: "How can we help?")
                Hairline()
                NavigationLink(destination: DepartmentPickerScreen { department = $0.name }) {
                    ListRow(title: "Department", value: department, chevron: true)
                }.buttonStyle(.plain)
                Hairline()
                DTField(label: "Start with trigger", text: $triggerAction, placeholder: "custom action name", autocapitalization: .never)
                Hairline()
                ListRow(title: "Start with trigger", subtitle: "startWithTrigger(actionName:)", chevron: true, titleTone: .brand, onTap: startWithTrigger)
                ListRow(title: "Start (simple)", subtitle: "startChat(question:)", chevron: true, titleTone: .brand, onTap: startChatSimple)
                Hairline()
                DTField(label: "Conversation name", text: $attrName, placeholder: "attribute: name")
                Hairline()
                DTField(label: "Additional info", text: $attrInfo, placeholder: "attribute: additionalInfo")
                Hairline()
                ListRow(title: "Apply conversation attributes", subtitle: "Conversation.setAttribute", chevron: true, titleTone: .brand, onTap: applyAttributes)
            }
        }
    }

    // MARK: - Manage

    private var manageSection: some View {
        DTSection(title: "Manage") {
            Card {
                DTField(label: "Chat ID", text: $chatId, placeholder: "Paste a conversation ID", autocapitalization: .never)
                Hairline()
                ListRow(title: "Open by ID", chevron: true, titleTone: .brand, onTap: openById)
                ListRow(title: "Fetch by ID", subtitle: "get(chatID:) — no UI", chevron: true, titleTone: .brand, onTap: fetchById)
                Hairline()
                SwitchRow(title: "Get chats: all", subtitle: getFilterAll ? "filter: all" : "filter: open", isOn: $getFilterAll)
                Hairline()
                ListRow(title: "Get chats", subtitle: "getList(filter:) → list", chevron: true, titleTone: .brand, onTap: getChats)
                Hairline()
                ListRow(title: "End chat", titleTone: .danger, onTap: endChat)
            }
            if !chats.isEmpty {
                Card {
                    ForEach(Array(chats.enumerated()), id: \.offset) { index, chat in
                        if index > 0 { Hairline() }
                        NavigationLink(destination: ChatDetailScreen(
                            referenceID: chat.referenceID ?? "",
                            department: chat.departmentName ?? "Support",
                            question: chat.question ?? "")) {
                            ListRow(title: chat.attenderName ?? chat.departmentName ?? "Conversation",
                                    subtitle: chat.question, icon: AppIcon.chat, tint: .primary, chevron: true)
                        }.buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - Behavior

    private var behaviorSection: some View {
        DTSection(title: "Behavior") {
            Card {
                DTField(label: "Online title", text: $onlineTitle, placeholder: "We're here")
                Hairline()
                DTField(label: "Offline title", text: $offlineTitle, placeholder: "Leave a message")
                Hairline()
                ListRow(title: "Apply titles", subtitle: "setTitle(online:offline:)", chevron: true, titleTone: .brand, onTap: applyTitles)
                Hairline()
                DTField(label: "Waiting time (s)", text: $waitingTime, keyboard: .numberPad)
                Hairline()
                ListRow(title: "Apply waiting time", subtitle: "setWaitingTime", chevron: true, titleTone: .brand, onTap: applyWaitingTime)
                Hairline()
                SwitchRow(title: "Hide queue time", isOn: hideQueueBinding)
                Hairline()
                SwitchRow(title: "Show feedback after skip", isOn: feedbackSkipBinding)
                Hairline()
                DTField(label: "Chat action timeout (s)", text: $chatActionTimeout, keyboard: .numberPad)
                Hairline()
                ListRow(title: "Apply chat action timeout", subtitle: "setChatActionTimeout", chevron: true, titleTone: .brand, onTap: applyChatActionTimeout)
            }
        }
    }

    // MARK: - Components

    static let chatComponents: [(component: ChatComponent, title: String)] = [
        (.attenderImageInChat, "Operator image"),
        (.rating, "Rating"),
        (.feedback, "Feedback"),
        (.preChatForm, "Pre-chat form"),
        (.visitorName, "Visitor name"),
        (.emailTranscript, "Email transcript"),
        (.fileSharing, "File sharing"),
        (.screenshotOption, "Screenshot"),
        (.photoLibrary, "Photo library"),
        (.takePhoto, "Take photo"),
        (.recordVideo, "Record video"),
        (.reopen, "Reopen"),
        (.end, "End"),
        (.endWhenInQueue, "End · when in queue"),
        (.endWhenBotConnected, "End · when bot connected"),
        (.endWhenOperatorConnected, "End · when operator connected"),
        (.queuePosition, "Queue position"),
        (.callIcon, "Call"),
        (.attachmentIconWhenBotConnected, "Attachment · when bot connected"),
        (.voiceNoteIconWhenBotConnected, "Voice note · when bot connected"),
    ]

    private func componentBinding(_ component: ChatComponent) -> Binding<Bool> {
        Binding(
            get: { componentVisibility[component] ?? (component != .preChatForm) },
            set: {
                componentVisibility[component] = $0
                // Show or hide a single element inside the chat window (rating, file sharing, etc.).
                ZohoSalesIQ.Chat.setVisibility(component, visible: $0)
            }
        )
    }

    private var componentsSection: some View {
        DTSection(title: "Visible components", footer: "The full chat-window ChatComponent set.") {
            Card {
                ForEach(Array(Self.chatComponents.enumerated()), id: \.offset) { index, item in
                    if index > 0 { Hairline() }
                    SwitchRow(title: item.title, isOn: componentBinding(item.component))
                }
            }
        }
    }

    // MARK: - Operator image

    private var operatorImageSection: some View {
        DTSection(title: "Operator image") {
            Card {
                DTField(label: "Attender ID", text: $attenderId, placeholder: "operator id", autocapitalization: .never)
                Hairline()
                HStack(spacing: 13) {
                    if let image = attenderImage {
                        Image(uiImage: image).resizable().scaledToFill()
                            .frame(width: 34, height: 34).clipShape(Circle())
                    } else {
                        IconBox(systemName: AppIcon.visitor, tint: .secondary)
                    }
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Fetched avatar").font(.system(size: 14.5, weight: .medium)).foregroundColor(.dt.textPrimary)
                        Text("fetchAttenderImage").font(.dt.caption).foregroundColor(.dt.textSecondary)
                    }
                    Spacer()
                    Button("Fetch", action: fetchAttenderImage).foregroundColor(.dt.primary).font(.system(size: 13, weight: .semibold))
                }
                .padding(.horizontal, 14).padding(.vertical, 13)
            }
        }
    }

    // MARK: - Bindings

    private var hideQueueBinding: Binding<Bool> {
        // Show or hide the visitor's position-in-queue time in the chat window.
        Binding(get: { hideQueue }, set: { hideQueue = $0; ZohoSalesIQ.Chat.hideQueueTime($0) })
    }
    private var feedbackSkipBinding: Binding<Bool> {
        // Still ask for feedback even if the visitor skipped the rating.
        Binding(get: { feedbackAfterSkip }, set: { feedbackAfterSkip = $0; ZohoSalesIQ.Chat.showFeedbackAfterSkip($0) })
    }

    // MARK: - Chat actions

    private var chatActionsSection: some View {
        DTSection(title: "Chat actions") {
            Card {
                DTField(label: "Action name", text: $actionName, placeholder: "apply_coupon", autocapitalization: .never)
                Hairline()
                ListRow(title: "Register action", subtitle: "ChatActions.register", chevron: true, titleTone: .brand, onTap: registerChatAction)
            }
        }
    }

    /// Registers a custom chat action — a named handler that runs app-side logic when a bot
    /// script or operator triggers it during a conversation (ZohoSalesIQ.ChatActions.register).
    private func registerChatAction() {
        let name = actionName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { ToastCenter.shared.show("Enter a chat action name", tone: .danger); return }
        // Build the action; the handler fires when the SDK invokes `name` in a conversation.
        let action = SIQChatAction(name: name) { arguments, handler in
            EventsStore.shared.push("chatActionInvoked",
                                    payload: ["identifier": arguments.identifier, "label": arguments.label, "type": arguments.type],
                                    source: .chat)
            // Report the outcome back to the conversation (success shows the message inline).
            handler.success(message: "\(name) completed")
        }
        ZohoSalesIQ.ChatActions.register(action: action)
        result = "{\"registeredChatAction\": \"\(name)\"}"
        ToastCenter.shared.show("Chat action registered", tone: .success)
    }

    // MARK: - Conversations experience

    private var conversationsSection: some View {
        DTSection(title: "Conversations experience") {
            Card {
                SwitchRow(title: "Show conversations", subtitle: "Conversation.setVisibility", isOn: conversationVisibleBinding)
                Hairline()
                DTField(label: "Conversations title", text: $conversationTitle, placeholder: "Conversations")
                Hairline()
                ListRow(title: "Apply conversations title", subtitle: "Conversation.setTitle", chevron: true, titleTone: .brand, onTap: applyConversationsTitle)
                Hairline()
                ListRow(title: "Get departments", subtitle: "Conversation.getDepartments", chevron: true, titleTone: .brand, onTap: getConversationDepartments)
            }
        }
    }

    private var conversationVisibleBinding: Binding<Bool> {
        // Show or hide the conversations screen.
        Binding(get: { conversationVisible }, set: { conversationVisible = $0; ZohoSalesIQ.Conversation.setVisibility($0) })
    }

    /// Conversation.setTitle — the title shown on the conversations screen.
    private func applyConversationsTitle() {
        let title = conversationTitle.trimmingCharacters(in: .whitespaces)
        guard !title.isEmpty else { ToastCenter.shared.show("Enter a title", tone: .danger); return }
        ZohoSalesIQ.Conversation.setTitle(title)
        ToastCenter.shared.show("Conversations title set", tone: .success)
    }

    /// Conversation.getDepartments — departments for the conversations experience
    /// (completion returns a non-optional [SIQDepartment], unlike Chat.getDepartments).
    private func getConversationDepartments() {
        ZohoSalesIQ.Conversation.getDepartments { error, departments in
            if let error { result = "{\"error\": \"\(error.message)\"}"; ToastCenter.shared.show("Failed to load departments", tone: .danger) }
            else { result = EventsStore.stringify(["departments": departments.map { $0.name }]) }
        }
    }

    // MARK: - Actions

    private func startConversation() {
        let resolvedQuestion = question.isEmpty ? "How can we help?" : question
        // Pre-configure the next conversation before starting it.
        // Set the opening question shown to the agent.
        ZohoSalesIQ.Chat.setQuestion(resolvedQuestion)
        // Route the conversation to the given department(s).
        ZohoSalesIQ.Chat.setDepartments([department])
        // Optionally target a specific agent by email (nil = no specific agent).
        ZohoSalesIQ.Chat.setAgentEmail(nil)
        // Record a custom tracking action for this interaction.
        ZohoSalesIQ.Tracking.setCustomAction("chat_started")
        // Open the chat window and start the conversation; the callback returns the new chat or an error.
        ZohoSalesIQ.Chat.start(question: resolvedQuestion,
                               department: department) { error, chat in
            if let error {
                result = "{\"error\": \"\(error.message)\"}"
                ToastCenter.shared.show("Failed to start chat", tone: .danger)
            } else {
                result = "{\"chat\": \"\(chat?.referenceID ?? "started")\"}"
                ToastCenter.shared.show("Conversation started", tone: .success)
            }
        }
    }

    private func startWithTrigger() {
        let action = triggerAction.trimmingCharacters(in: .whitespaces)
        guard !action.isEmpty else { ToastCenter.shared.show("Enter an action name", tone: .danger); return }
        // Start a chat driven by a named trigger configured in the SalesIQ portal.
        ZohoSalesIQ.Chat.startWithTrigger(actionName: action, department: department) { error, _ in
            if let error {
                result = "{\"error\": \"\(error.message)\"}"
                ToastCenter.shared.show("Trigger failed", tone: .danger)
            } else {
                result = EventsStore.stringify(["startWithTrigger": action])
                ToastCenter.shared.show("Trigger started", tone: .success)
            }
        }
    }

    private func applyAttributes() {
        var attrs: Set<SalesIQConversationAttributes> = []
        let name = attrName.trimmingCharacters(in: .whitespaces)
        let info = attrInfo.trimmingCharacters(in: .whitespaces)
        if !name.isEmpty { attrs.insert(.name(name)) }
        if !info.isEmpty { attrs.insert(.additionalInfo(info)) }
        guard !attrs.isEmpty else { ToastCenter.shared.show("Enter a name or info", tone: .danger); return }
        // Attach a set of attributes to the conversation in one call.
        ZohoSalesIQ.Conversation.setAttribute(attrs)
        // Equivalent granular setters (name / info / display picture).
        // Set the conversation's display name.
        ZohoSalesIQ.Conversation.setName(name.isEmpty ? nil : name)
        // Set extra free-form info shown to the agent.
        ZohoSalesIQ.Conversation.setAdditionalInfo(info.isEmpty ? nil : info)
        // Set (or clear) the conversation's display picture.
        ZohoSalesIQ.Conversation.setDisplayPicture(nil)
        result = EventsStore.stringify(["name": name, "additionalInfo": info])
        ToastCenter.shared.show("Attributes applied", tone: .success)
    }

    /// Fetch a single conversation by id — `Chat.get(chatID:completion:)`.
    private func fetchById() {
        let trimmed = chatId.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { ToastCenter.shared.show("Enter a chat ID first", tone: .danger); return }
        // Fetch a conversation's data by ID without opening any UI.
        ZohoSalesIQ.Chat.get(chatID: trimmed) { error, chat in
            if let error {
                result = "{\"error\": \"\(error.message)\"}"
                ToastCenter.shared.show("Fetch failed", tone: .danger)
            } else {
                result = EventsStore.stringify(["get": chat?.referenceID ?? "none"])
                ToastCenter.shared.show("Fetched chat", tone: .success)
            }
        }
    }

    /// Minimal start variant with no completion handler — `Chat.startChat(question:)`.
    private func startChatSimple() {
        // Open a chat with just an opening question — the simplest way to start one.
        ZohoSalesIQ.Chat.startChat(question: question.isEmpty ? "How can we help?" : question)
        ToastCenter.shared.show("Chat started", tone: .success)
    }

    private func openById() {
        let trimmed = chatId.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { ToastCenter.shared.show("Enter a chat ID first", tone: .danger); return }
        // Open the chat window for an existing conversation by its reference ID.
        ZohoSalesIQ.Chat.show(referenceID: trimmed)
        result = "{\"opened\": \"\(trimmed)\"}"
        ToastCenter.shared.show("Opening chat", tone: .success)
    }

    private func getChats() {
        // Fetch the list of conversations, filtered to all or only open ones.
        ZohoSalesIQ.Chat.getList(filter: getFilterAll ? .all : .open) { error, conversations in
            if let error {
                result = "{\"error\": \"\(error.localizedDescription)\"}"
                ToastCenter.shared.show("Failed to load chats", tone: .danger)
            } else {
                chats = Array((conversations ?? []).prefix(10))
                result = EventsStore.stringify(["count": chats.count])
                ToastCenter.shared.show("Loaded \(chats.count) chats", tone: .success)
            }
        }
    }

    private func endChat() {
        let ref = chatId.trimmingCharacters(in: .whitespaces)
        // End the given conversation on the server.
        if !ref.isEmpty { ZohoSalesIQ.Chat.endSession(referenceID: ref) }
        // Clear cached messages / local chat data, then dismiss the UI.
        // Remove locally cached chat messages.
        ZohoSalesIQ.Chat.clearMessages()
        // Clear all locally stored chat data.
        ZohoSalesIQ.Chat.clearData()
        // Close any SDK screen currently on top.
        ZohoSalesIQ.dismissUI()
        result = "{\"endChat\": \"ended session + cleared data\"}"
        ToastCenter.shared.show("Conversation ended")
    }

    private func applyTitles() {
        // Set the chat-window title shown when agents are online vs. offline.
        ZohoSalesIQ.Chat.setTitle(online: onlineTitle.isEmpty ? nil : onlineTitle,
                                  offline: offlineTitle.isEmpty ? nil : offlineTitle)
        // System / offline messages, chat language, feedback window and custom icon.
        // Customize a built-in system message (here, the chat-completed message).
        ZohoSalesIQ.Chat.setMessage(.chatCompleted, message: "Thanks for chatting with us!")
        // Set the message shown when no agents are available.
        ZohoSalesIQ.Chat.setOfflineMessage(offlineTitle.isEmpty ? "We are away — leave a message." : offlineTitle)
        // Set the language used inside the chat UI.
        ZohoSalesIQ.Chat.setLanguage(.english)
        // Allow feedback to be submitted for up to the given number of seconds after a chat.
        ZohoSalesIQ.Chat.showFeedback(uptoDuration: 300)
        // Replace the default chat icon with a custom image.
        ZohoSalesIQ.Chat.setCustomChatIcon(image: UIImage(systemName: "bubble.left.fill"))
        ToastCenter.shared.show("Titles & messages applied", tone: .success)
    }

    private func applyWaitingTime() {
        guard let seconds = Int(waitingTime) else { ToastCenter.shared.show("Enter seconds", tone: .danger); return }
        // Set how long the visitor waits before being shown as unattended.
        ZohoSalesIQ.Chat.setWaitingTime(upTo: seconds)
        ToastCenter.shared.show("Waiting time set", tone: .success)
    }

    private func applyChatActionTimeout() {
        guard let seconds = Double(chatActionTimeout) else { ToastCenter.shared.show("Enter seconds", tone: .danger); return }
        // Set how long a chat action (like a button prompt) stays valid before timing out.
        ZohoSalesIQ.ChatActions.setTimeout(seconds)
        ToastCenter.shared.show("Chat action timeout set", tone: .success)
    }

    private func fetchAttenderImage() {
        let id = attenderId.trimmingCharacters(in: .whitespaces)
        guard !id.isEmpty else { ToastCenter.shared.show("Enter an attender ID", tone: .danger); return }
        // fetchAttenderImage takes a SIQVisitorChat; construct one carrying the attender id.
        let chat = SIQVisitorChat()
        chat.attenderID = id
        // Download the operator's (attender's) avatar image for the given chat.
        ZohoSalesIQ.Chat.fetchAttenderImage(chat: chat) { error, image in
            if let error {
                result = "{\"error\": \"\(error.localizedDescription)\"}"
                ToastCenter.shared.show("Fetch failed", tone: .danger)
            } else {
                attenderImage = image
                result = "{\"fetched\": true}"
                ToastCenter.shared.show("Image fetched", tone: .success)
            }
        }
    }
}

/// A button-styled label used inside a NavigationLink so a nav row can look like a
/// secondary button (matches the mockup's "Orders demo" button).
struct DTButtonLabel: View {
    let title: String
    var icon: String?
    var variant: DTButtonVariant = .secondary
    var body: some View {
        HStack(spacing: 8) {
            if let icon { Image(systemName: icon).font(.system(size: 18)) }
            Text(title).font(.system(size: 14.5, weight: .semibold))
        }
        .frame(maxWidth: .infinity).frame(height: DT.Sizing.buttonHeight)
        .foregroundColor(.dt.primary)
        .background(Color.dt.card)
        .overlay(RoundedRectangle(cornerRadius: DT.Radius.control).stroke(Color.dt.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: DT.Radius.control))
    }
}
