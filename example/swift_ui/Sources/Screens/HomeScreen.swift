//
//  HomeScreen.swift  — Screen 01
//  Dashboard for every module; the hero reflects the automatic SDK init state.
//

import SwiftUI
import Mobilisten

struct HomeScreen: View {
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var events: EventsStore

    var body: some View {
        ScreenScaffold(
            title: "Mobilisten",
            subtitle: "SalesIQ SDK showcase",
            showBack: false,
            headerRight: AnyView(settingsButton)
        ) {
            heroCard
            demoSection
            engageSection
            audienceSection
            systemSection
        }
        // Report the current screen name to the SDK for visitor tracking.
        .onAppear { ZohoSalesIQ.Tracking.setPageTitle("Home") }
    }

    private var settingsButton: some View {
        NavigationLink(destination: SettingsScreen()) {
            Image(systemName: AppIcon.settings)
                .font(.system(size: 20)).foregroundColor(.dt.primary)
                .frame(width: 38, height: 38)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color.dt.tintPrimary))
        }
        .accessibilityLabel("Settings")
    }

    private var heroCard: some View {
        Card(separated: false) {
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 8) {
                    Circle().fill(dotColor).frame(width: 8, height: 8)
                    Text(heroTitle).font(.system(size: 13, weight: .semibold)).foregroundColor(.dt.textPrimary)
                }
                Text(heroBody).font(.dt.caption).foregroundColor(.dt.textSecondary).fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(15)
        }
    }

    private var demoSection: some View {
        DTSection(title: "Demo app") {
            Card {
                navRow(StoreView(), title: "Zylker store", subtitle: "A shopping app with SalesIQ built in", icon: AppIcon.homepage, tint: .primary)
            }
        }
    }

    private var engageSection: some View {
        DTSection(title: "Engage") {
            Card {
                navRow(ChatScreen(), title: "Chat", subtitle: "Start & manage conversations", icon: AppIcon.chat, tint: .primary)
                Hairline()
                navRow(CallsScreen(), title: "Calls", subtitle: "Voice calls & history", icon: AppIcon.calls, tint: .secondary)
                Hairline()
                navRow(LauncherScreen(), title: "Launcher", subtitle: "Visibility & position", icon: AppIcon.launcher, tint: .accent)
            }
        }
    }

    private var audienceSection: some View {
        DTSection(title: "Audience & content") {
            Card {
                navRow(VisitorScreen(), title: "Visitor", subtitle: nil, icon: AppIcon.visitor, tint: .secondary)
                Hairline()
                navRow(KnowledgeBaseScreen(), title: "Knowledge base", subtitle: nil, icon: AppIcon.knowledgeBase, tint: .accent)
                Hairline()
                navRow(HomepageHelpCenterScreen(), title: "Homepage & help center", subtitle: nil, icon: AppIcon.homepage, tint: .primary)
            }
        }
    }

    private var systemSection: some View {
        DTSection(title: "System") {
            Card {
                navRow(CoreScreen(), title: "Core & configuration", subtitle: nil, icon: AppIcon.core, tint: .primary)
                Hairline()
                navRow(NotificationsScreen(), title: "Notifications", subtitle: nil, icon: AppIcon.notifications, tint: .accent)
                Hairline()
                NavigationLink(destination: EventsScreen()) {
                    ListRow(title: "Events console", icon: AppIcon.events, tint: .secondary) {
                        if events.unseenCount > 0 { Badge(label: "\(events.unseenCount)", tone: .warning) }
                        Image(systemName: AppIcon.chevronRight).font(.system(size: 16)).foregroundColor(.dt.textTertiary)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// A card row that pushes `destination`.
    private func navRow<D: View>(_ destination: D, title: String, subtitle: String?, icon: String, tint: IconTint) -> some View {
        NavigationLink(destination: destination) {
            ListRow(title: title, subtitle: subtitle, icon: icon, tint: tint, chevron: true)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Hero copy

    private var heroTitle: String {
        switch settings.initStatus {
        case .initialized: return "SDK initialized at launch"
        case .keysRequired: return "Keys required"
        case .failed: return "Initialization failed"
        case .pending: return "Initializing…"
        }
    }
    private var heroBody: String {
        switch settings.initStatus {
        case .initialized: return "Brand online · chat & calls available"
        case .keysRequired: return "Add your app key and access key in Settings to initialize"
        case .failed(let msg): return msg
        case .pending: return "The SDK starts automatically at launch"
        }
    }
    private var dotColor: Color {
        switch settings.initStatus {
        case .initialized: return .dt.secondary
        case .failed: return .dt.danger
        default: return .dt.accent
        }
    }
}
