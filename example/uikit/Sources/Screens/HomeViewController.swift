//
//  HomeViewController.swift  — Screen 01
//  Dashboard for every module; the hero reflects the automatic SDK init state.
//

import UIKit
import Mobilisten

final class HomeViewController: ScaffoldViewController {

    private let heroDot = UIView()
    private let heroTitleLabel = UILabel()
    private let heroBodyLabel = UILabel()
    private let eventsBadgeHolder = UIView()

    init() {
        let settingsButton = UIButton(type: .system)
        super.init(title: "Mobilisten", subtitle: "SalesIQ SDK showcase", headerAccessory: settingsButton)
        configureSettingsButton(settingsButton)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        buildContent()
        NotificationCenter.default.addObserver(self, selector: #selector(refresh), name: SettingsStore.didChange, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(refresh), name: EventsStore.didChange, object: nil)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refresh()
    }

    private func configureSettingsButton(_ button: UIButton) {
        button.setImage(UIImage(systemName: AppIcon.settings), for: .normal)
        button.tintColor = DT.Colors.primary
        button.backgroundColor = DT.Colors.tintPrimary
        button.layer.cornerRadius = 10
        button.translatesAutoresizingMaskIntoConstraints = false
        button.widthAnchor.constraint(equalToConstant: 38).isActive = true
        button.heightAnchor.constraint(equalToConstant: 38).isActive = true
        button.accessibilityLabel = "Settings"
        button.addAction(UIAction { [weak self] _ in
            self?.navigationController?.pushViewController(SettingsViewController(), animated: true)
        }, for: .touchUpInside)
    }

    private func buildContent() {
        add(buildHero())

        let demo = CardView()
        demo.addRow(ListRowView(title: "Zylker store", subtitle: "A shopping app with SalesIQ built in", icon: AppIcon.homepage, tint: .primary, chevron: true) { [weak self] in self?.push(StoreViewController()) })
        addSection("Demo app", demo)

        let engage = CardView()
        engage.addRow(ListRowView(title: "Chat", subtitle: "Start & manage conversations", icon: AppIcon.chat, tint: .primary, chevron: true) { [weak self] in self?.push(ChatViewController()) })
        engage.addRow(ListRowView(title: "Calls", subtitle: "Voice calls & history", icon: AppIcon.calls, tint: .secondary, chevron: true) { [weak self] in self?.push(CallsViewController()) })
        engage.addRow(ListRowView(title: "Launcher", subtitle: "Visibility & position", icon: AppIcon.launcher, tint: .accent, chevron: true) { [weak self] in self?.push(LauncherViewController()) })
        addSection("Engage", engage)

        let audience = CardView()
        audience.addRow(ListRowView(title: "Visitor", icon: AppIcon.visitor, tint: .secondary, chevron: true) { [weak self] in self?.push(VisitorViewController()) })
        audience.addRow(ListRowView(title: "Knowledge base", icon: AppIcon.knowledgeBase, tint: .accent, chevron: true) { [weak self] in self?.push(KnowledgeBaseViewController()) })
        audience.addRow(ListRowView(title: "Homepage & help center", icon: AppIcon.homepage, tint: .primary, chevron: true) { [weak self] in self?.push(HomepageHelpCenterViewController()) })
        addSection("Audience & content", audience)

        let system = CardView()
        system.addRow(ListRowView(title: "Core & configuration", icon: AppIcon.core, tint: .primary, chevron: true) { [weak self] in self?.push(CoreViewController()) })
        system.addRow(ListRowView(title: "Notifications", icon: AppIcon.notifications, tint: .accent, chevron: true) { [weak self] in self?.push(NotificationsViewController()) })
        eventsBadgeHolder.translatesAutoresizingMaskIntoConstraints = false
        let chevron = UIImageView(image: UIImage(systemName: AppIcon.chevronRight))
        chevron.tintColor = DT.Colors.textTertiary
        let trailing = UIStackView(arrangedSubviews: [eventsBadgeHolder, chevron])
        trailing.spacing = 8
        trailing.alignment = .center
        system.addRow(ListRowView(title: "Events console", icon: AppIcon.events, tint: .secondary, trailing: trailing) { [weak self] in self?.push(EventsViewController()) })
        addSection("System", system)
    }

    private func buildHero() -> UIView {
        let card = CardView(separated: false)
        heroDot.translatesAutoresizingMaskIntoConstraints = false
        heroDot.layer.cornerRadius = 4
        heroDot.widthAnchor.constraint(equalToConstant: 8).isActive = true
        heroDot.heightAnchor.constraint(equalToConstant: 8).isActive = true

        heroTitleLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        heroTitleLabel.textColor = DT.Colors.textPrimary
        let top = UIStackView(arrangedSubviews: [heroDot, heroTitleLabel])
        top.spacing = 8
        top.alignment = .center

        heroBodyLabel.font = .systemFont(ofSize: 12)
        heroBodyLabel.textColor = DT.Colors.textSecondary
        heroBodyLabel.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [top, heroBodyLabel])
        stack.axis = .vertical
        stack.spacing = 7
        stack.translatesAutoresizingMaskIntoConstraints = false
        let container = UIView()
        container.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 15),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -15),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 15),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -15),
        ])
        card.addRow(container)
        return card
    }

    private func push(_ vc: UIViewController) { navigationController?.pushViewController(vc, animated: true) }

    @objc private func refresh() {
        switch SettingsStore.shared.initStatus {
        case .initialized:
            heroTitleLabel.text = "SDK initialized at launch"
            heroBodyLabel.text = "Brand online · chat & calls available"
            heroDot.backgroundColor = DT.Colors.secondary
        case .keysRequired:
            heroTitleLabel.text = "Keys required"
            heroBodyLabel.text = "Add your app key and access key in Settings to initialize"
            heroDot.backgroundColor = DT.Colors.accent
        case .failed(let msg):
            heroTitleLabel.text = "Initialization failed"
            heroBodyLabel.text = msg
            heroDot.backgroundColor = DT.Colors.danger
        case .pending:
            heroTitleLabel.text = "Initializing…"
            heroBodyLabel.text = "The SDK starts automatically at launch"
            heroDot.backgroundColor = DT.Colors.accent
        }

        eventsBadgeHolder.subviews.forEach { $0.removeFromSuperview() }
        let count = EventsStore.shared.unseenCount
        if count > 0 {
            let badge = BadgeView("\(count)", tone: .warning)
            eventsBadgeHolder.addSubview(badge)
            NSLayoutConstraint.activate([
                badge.topAnchor.constraint(equalTo: eventsBadgeHolder.topAnchor),
                badge.bottomAnchor.constraint(equalTo: eventsBadgeHolder.bottomAnchor),
                badge.leadingAnchor.constraint(equalTo: eventsBadgeHolder.leadingAnchor),
                badge.trailingAnchor.constraint(equalTo: eventsBadgeHolder.trailingAnchor),
            ])
        }
    }
}
