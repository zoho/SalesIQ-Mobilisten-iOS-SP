//
//  ChatViewController.swift  — Screen 05
//  Conversations, triggers, history, operator image, components, Orders showcase.
//

import UIKit
import Mobilisten
import MobilistenCore

final class ChatViewController: ScaffoldViewController {

    private let questionField = FieldView(label: "Question", placeholder: "How can we help?")
    private let chatIdField = FieldView(label: "Chat ID", placeholder: "Paste a conversation ID", autocapitalization: .none)
    private let triggerField = FieldView(label: "Trigger action name", text: "promo_trigger", autocapitalization: .none)
    private let attenderField = FieldView(label: "Attender ID", placeholder: "fetchAttenderImage(attenderId)", autocapitalization: .none)
    private let onlineTitleField = FieldView(label: "Online title", text: "We are online")
    private let offlineTitleField = FieldView(label: "Offline title", text: "Leave us a message")
    private let waitingTimeField = FieldView(label: "Waiting time (s)", text: "30", keyboard: .numberPad)
    private let actionField = FieldView(label: "Chat action", text: "apply_coupon", autocapitalization: .none)
    private let attrNameField = FieldView(label: "Conversation name", placeholder: "attribute: name")
    private let attrInfoField = FieldView(label: "Additional info", placeholder: "attribute: additionalInfo")
    private let conversationTitleField = FieldView(label: "Conversations title", text: "Conversations")
    private var department = "Support"
    private let resultBlock = ResultBlockView(label: "Last result")

    init() { super.init(title: "Chat", subtitle: "Conversations, triggers & components") }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()

        add(DTButton(title: "Start a conversation", icon: AppIcon.chat) { [weak self] in self?.startConversation() })

        let newChat = CardView()
        newChat.addRow(questionField)
        newChat.addRow(ListRowView(title: "Department", value: department, chevron: true) { [weak self] in
            guard let self else { return }
            self.department = self.department == "Support" ? "Sales" : "Support"
            Toast.show("Department: \(self.department)")
        })
        addSection("New chat", newChat)

        let trigger = CardView()
        trigger.addRow(triggerField)
        trigger.addRow(ListRowView(title: "Fire trigger", subtitle: "startWithTrigger(actionName:)", chevron: true, titleTone: .brand) { [weak self] in self?.startWithTrigger() })
        addSection("Start with trigger", trigger)

        let existing = CardView()
        existing.addRow(chatIdField)
        existing.addRow(ListRowView(title: "Open by ID", chevron: true, titleTone: .brand) { [weak self] in self?.openById() })
        existing.addRow(ListRowView(title: "Fetch by ID", subtitle: "get(chatID:) — no UI", chevron: true, titleTone: .brand) { [weak self] in self?.fetchById() })
        existing.addRow(ListRowView(title: "Start (simple)", subtitle: "startChat(question:)", chevron: true, titleTone: .brand) { [weak self] in self?.startChatSimple() })
        existing.addRow(ListRowView(title: "Get chats → detail", subtitle: "getList(filter:)", chevron: true, titleTone: .brand) { [weak self] in self?.getChats() })
        addSection("Open & history", existing)

        let attributes = CardView()
        attributes.addRow(attrNameField)
        attributes.addRow(attrInfoField)
        attributes.addRow(ListRowView(title: "Apply conversation attributes", subtitle: "Conversation.setAttribute", chevron: true, titleTone: .brand) { [weak self] in self?.applyAttributes() })
        addSection("Conversation attributes", attributes)
        add(DTButton(title: "End & clear conversation", variant: .destructive) { [weak self] in self?.endAndClear() })

        let opImage = CardView()
        opImage.addRow(attenderField)
        opImage.addRow(ListRowView(title: "Fetch operator image", subtitle: "fetchAttenderImage", chevron: true, titleTone: .brand) { [weak self] in self?.fetchAttenderImage() })
        addSection("Operator image", opImage)

        let titles = CardView()
        titles.addRow(onlineTitleField)
        titles.addRow(offlineTitleField)
        titles.addRow(waitingTimeField)
        // Toggle whether the estimated queue wait time is shown in the chat window.
        titles.addRow(SwitchRowView(title: "Hide queue time", isOn: false) { ZohoSalesIQ.Chat.hideQueueTime($0) })
        addSection("Titles & queue", titles)
        add(DTButton(title: "Apply titles", variant: .secondary) { [weak self] in self?.applyTitles() })
        add(DTButton(title: "Apply waiting time", variant: .secondary) { [weak self] in self?.applyWaitingTime() })
        add(DTButton(title: "Show feedback (after skip)", variant: .ghost) {
            // Still ask for feedback even when the visitor skips the rating prompt.
            ZohoSalesIQ.Chat.showFeedbackAfterSkip(true)
            // Keep the feedback form available for up to 300 seconds after the chat ends.
            ZohoSalesIQ.Chat.showFeedback(uptoDuration: 300)
            Toast.show("Feedback configured", tone: .success)
        })

        let actions = CardView()
        actions.addRow(actionField)
        addSection("Chat actions", footer: "Registers a custom chat action; the handler runs when a bot script or operator triggers it during a conversation.", actions)
        add(DTButton(title: "Register chat action") { [weak self] in self?.registerChatAction() })
        add(DTButton(title: "Set action timeout (30s)", variant: .secondary) {
            // Give a bot/custom chat action 30 seconds to complete before it times out.
            ZohoSalesIQ.ChatActions.setTimeout(30)
            Toast.show("Chat action timeout set", tone: .success)
        })

        // Full chat-window ChatComponent set (attenderImageOnLauncher → Launcher,
        // inAppNotifications → Notifications; deprecated/unavailable excluded).
        let chatComponents: [(component: ChatComponent, title: String, on: Bool)] = [
            (.attenderImageInChat, "Operator image", true),
            (.rating, "Rating", true),
            (.feedback, "Feedback", true),
            (.preChatForm, "Pre-chat form", false),
            (.visitorName, "Visitor name", true),
            (.emailTranscript, "Email transcript", true),
            (.fileSharing, "File sharing", true),
            (.screenshotOption, "Screenshot", true),
            (.photoLibrary, "Photo library", true),
            (.takePhoto, "Take photo", true),
            (.recordVideo, "Record video", true),
            (.reopen, "Reopen", true),
            (.end, "End", true),
            (.endWhenInQueue, "End · when in queue", true),
            (.endWhenBotConnected, "End · when bot connected", true),
            (.endWhenOperatorConnected, "End · when operator connected", true),
            (.queuePosition, "Queue position", true),
            (.callIcon, "Call", true),
            (.attachmentIconWhenBotConnected, "Attachment · when bot connected", true),
            (.voiceNoteIconWhenBotConnected, "Voice note · when bot connected", true),
        ]
        let components = CardView()
        for item in chatComponents {
            let component = item.component
            // Show or hide an individual piece of the chat window (rating, file sharing, etc.).
            components.addRow(SwitchRowView(title: item.title, isOn: item.on) { ZohoSalesIQ.Chat.setVisibility(component, visible: $0) })
        }
        addSection("Visible components", components)

        // Conversation-level APIs (the conversations experience, distinct from a single chat).
        let conversations = CardView()
        // Show or hide the conversations experience in the Mobilisten UI.
        conversations.addRow(SwitchRowView(title: "Show conversations", subtitle: "Conversation.setVisibility", isOn: true) {
            ZohoSalesIQ.Conversation.setVisibility($0)
        })
        conversations.addRow(conversationTitleField)
        conversations.addRow(ListRowView(title: "Apply conversations title", subtitle: "Conversation.setTitle", chevron: true, titleTone: .brand) { [weak self] in self?.applyConversationsTitle() })
        conversations.addRow(ListRowView(title: "Get departments", subtitle: "Conversation.getDepartments", chevron: true, titleTone: .brand) { [weak self] in self?.getConversationDepartments() })
        addSection("Conversations experience", conversations)

        add(DTButton(title: "Orders demo (customChatId)", variant: .ghost, icon: AppIcon.grid) { [weak self] in
            self?.navigationController?.pushViewController(OrdersShowcaseViewController(), animated: true)
        })

        resultBlock.isHidden = true
        add(resultBlock)
    }

    private func startConversation() {
        let question = questionField.value.isEmpty ? "How can we help?" : questionField.value
        // Pre-fill the opening question for the next conversation.
        ZohoSalesIQ.Chat.setQuestion(question)
        // Route the next conversation to the chosen department(s).
        ZohoSalesIQ.Chat.setDepartments([department])
        // Optionally target a specific agent by email; nil = no specific agent.
        ZohoSalesIQ.Chat.setAgentEmail(nil)
        // Record a custom tracking action against the visitor's timeline.
        ZohoSalesIQ.Tracking.setCustomAction("chat_started")
        // Open the chat window and start a conversation with the given question/department.
        ZohoSalesIQ.Chat.start(question: question, department: department) { [weak self] error, chat in
            if let error {
                self?.showResult("{\"error\": \"\(error.message)\"}"); Toast.show("Failed to start chat", tone: .danger)
            } else {
                self?.showResult("{\"chat\": \"\(chat?.referenceID ?? "started")\"}"); Toast.show("Conversation started", tone: .success)
            }
        }
    }

    private func startWithTrigger() {
        let action = triggerField.value.trimmingCharacters(in: .whitespaces)
        guard !action.isEmpty else { Toast.show("Enter a trigger action name", tone: .danger); return }
        // Start a conversation via a proactive trigger configured in the SalesIQ portal.
        ZohoSalesIQ.Chat.startWithTrigger(actionName: action, department: department) { [weak self] error, _ in
            if let error { self?.showResult("{\"error\": \"\(error.message)\"}"); Toast.show("Failed to fire trigger", tone: .danger) }
            else { self?.showResult("{\"startWithTrigger\": \"\(action)\"}"); Toast.show("Trigger fired", tone: .success) }
        }
    }

    private func openById() {
        let trimmed = chatIdField.value.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { Toast.show("Enter a chat ID first", tone: .danger); return }
        // Open an existing conversation's UI by its reference ID.
        ZohoSalesIQ.Chat.show(referenceID: trimmed)
        showResult("{\"opened\": \"\(trimmed)\"}"); Toast.show("Opening chat", tone: .success)
    }

    private func getChats() {
        // Fetch the visitor's conversations (data only, no UI); .all returns every chat.
        ZohoSalesIQ.Chat.getList(filter: .all) { [weak self] error, conversations in
            guard let self else { return }
            if let error {
                self.showResult("{\"error\": \"\(error.localizedDescription)\"}"); Toast.show("Failed to load chats", tone: .danger)
            } else {
                let list = conversations ?? []
                self.showResult("{\"count\": \(list.count)}")
                if let first = list.first, let ref = first.referenceID {
                    self.navigationController?.pushViewController(ChatDetailViewController(referenceID: ref), animated: true)
                } else {
                    Toast.show("No conversations found")
                }
            }
        }
    }

    private func fetchAttenderImage() {
        let id = attenderField.value.trimmingCharacters(in: .whitespaces)
        guard !id.isEmpty else { Toast.show("Enter an attender ID", tone: .danger); return }
        // Build a chat object the SDK can use to identify which operator's image to fetch.
        let chat = SIQVisitorChat()
        chat.attenderID = id
        // Download the operator's (attender's) profile image for the given chat.
        ZohoSalesIQ.Chat.fetchAttenderImage(chat: chat) { [weak self] error, _ in
            if let error { self?.showResult("{\"error\": \"\(error.localizedDescription)\"}"); Toast.show("Fetch failed", tone: .danger) }
            else { self?.showResult("{\"fetched\": true}"); Toast.show("Image fetched", tone: .success) }
        }
    }

    private func applyTitles() {
        // Set the chat-window header text shown when agents are online vs. offline.
        ZohoSalesIQ.Chat.setTitle(online: onlineTitleField.value.isEmpty ? nil : onlineTitleField.value,
                                  offline: offlineTitleField.value.isEmpty ? nil : offlineTitleField.value)
        // Customize a specific system message (here, the message shown when a chat completes).
        ZohoSalesIQ.Chat.setMessage(.chatCompleted, message: "Thanks for chatting with us!")
        // Set the message shown to visitors when no agent is available.
        ZohoSalesIQ.Chat.setOfflineMessage(offlineTitleField.value.isEmpty ? "We are away — leave a message." : offlineTitleField.value)
        // Force the chat UI language.
        ZohoSalesIQ.Chat.setLanguage(.english)
        // Replace the default chat window icon with a custom image.
        ZohoSalesIQ.Chat.setCustomChatIcon(image: UIImage(systemName: "bubble.left.fill"))
        Toast.show("Titles & messages applied", tone: .success)
    }

    /// `Chat.get(chatID:)` — fetch a single conversation by id (vs. `show` which opens UI).
    private func fetchById() {
        let trimmed = chatIdField.value.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { Toast.show("Enter a chat ID first", tone: .danger); return }
        // Fetch a single conversation's data by ID (no UI), unlike show(referenceID:).
        ZohoSalesIQ.Chat.get(chatID: trimmed) { [weak self] error, chat in
            if let error { self?.showResult("{\"error\": \"\(error.message)\"}"); Toast.show("Fetch failed", tone: .danger) }
            else { self?.showResult("{\"get\": \"\(chat?.referenceID ?? "none")\"}"); Toast.show("Fetched chat", tone: .success) }
        }
    }

    /// Minimal start variant with no completion — `Chat.startChat(question:)`.
    private func startChatSimple() {
        // Simplest way to open a chat: just pass a question, no completion handler.
        ZohoSalesIQ.Chat.startChat(question: questionField.value.isEmpty ? "How can we help?" : questionField.value)
        Toast.show("Chat started", tone: .success)
    }

    /// `Conversation` attributes — the set-based API plus the granular setters.
    private func applyAttributes() {
        let name = attrNameField.value.trimmingCharacters(in: .whitespaces)
        let info = attrInfoField.value.trimmingCharacters(in: .whitespaces)
        var attrs: Set<SalesIQConversationAttributes> = []
        if !name.isEmpty { attrs.insert(.name(name)) }
        if !info.isEmpty { attrs.insert(.additionalInfo(info)) }
        guard !attrs.isEmpty else { Toast.show("Enter a name or info", tone: .danger); return }
        // Apply a set of conversation attributes in one call.
        ZohoSalesIQ.Conversation.setAttribute(attrs)
        // Granular setter: label this conversation with a display name.
        ZohoSalesIQ.Conversation.setName(name.isEmpty ? nil : name)
        // Granular setter: attach extra context agents can see.
        ZohoSalesIQ.Conversation.setAdditionalInfo(info.isEmpty ? nil : info)
        // Granular setter: set (or clear) the conversation's display picture.
        ZohoSalesIQ.Conversation.setDisplayPicture(nil)
        showResult("{\"name\": \"\(name)\", \"additionalInfo\": \"\(info)\"}")
        Toast.show("Attributes applied", tone: .success)
    }

    /// End the active session and clear cached data — `endSession` / `clearMessages` / `clearData`.
    private func endAndClear() {
        let ref = chatIdField.value.trimmingCharacters(in: .whitespaces)
        // End a specific active conversation by its reference ID.
        if !ref.isEmpty { ZohoSalesIQ.Chat.endSession(referenceID: ref) }
        // Clear locally cached chat messages.
        ZohoSalesIQ.Chat.clearMessages()
        // Clear all locally stored chat data for the visitor.
        ZohoSalesIQ.Chat.clearData()
        showResult("{\"endChat\": \"ended session + cleared data\"}")
        Toast.show("Conversation ended")
    }

    private func applyWaitingTime() {
        guard let seconds = Int(waitingTimeField.value) else { Toast.show("Enter seconds", tone: .danger); return }
        // Set how long (seconds) a visitor waits in queue before the offline flow kicks in.
        ZohoSalesIQ.Chat.setWaitingTime(upTo: seconds)
        Toast.show("Waiting time set", tone: .success)
    }

    /// Registers a custom chat action — a named handler that runs app-side logic when a bot
    /// script or operator triggers it during a conversation (`ZohoSalesIQ.ChatActions.register`).
    private func registerChatAction() {
        let name = actionField.value.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { Toast.show("Enter a chat action name", tone: .danger); return }
        // Build the action; the handler fires when the SDK invokes `name` in a conversation.
        let action = SIQChatAction(name: name) { arguments, handler in
            EventsStore.shared.push("chatActionInvoked",
                                    payload: ["identifier": arguments.identifier, "label": arguments.label, "type": arguments.type],
                                    source: .chat)
            // Report the outcome back to the conversation (success shows the message inline).
            handler.success(message: "\(name) completed")
        }
        // Register the action with the SDK's client-action registry.
        ZohoSalesIQ.ChatActions.register(action: action)
        showResult("{\"registeredChatAction\": \"\(name)\"}")
        Toast.show("Chat action registered", tone: .success)
    }

    /// `Conversation.setTitle` — the title shown on the conversations screen.
    private func applyConversationsTitle() {
        let title = conversationTitleField.value.trimmingCharacters(in: .whitespaces)
        guard !title.isEmpty else { Toast.show("Enter a title", tone: .danger); return }
        // Set the title displayed on the conversations screen.
        ZohoSalesIQ.Conversation.setTitle(title)
        Toast.show("Conversations title set", tone: .success)
    }

    /// `Conversation.getDepartments` — departments for the conversations experience
    /// (completion returns a non-optional [SIQDepartment], unlike Chat.getDepartments).
    private func getConversationDepartments() {
        ZohoSalesIQ.Conversation.getDepartments { [weak self] error, departments in
            if let error { self?.showResult("{\"error\": \"\(error.message)\"}"); Toast.show("Failed to load departments", tone: .danger) }
            else { self?.showResult(EventsStore.stringify(["departments": departments.map { $0.name }])) }
        }
    }

    private func showResult(_ text: String) { resultBlock.setText(text); resultBlock.isHidden = false }
}
