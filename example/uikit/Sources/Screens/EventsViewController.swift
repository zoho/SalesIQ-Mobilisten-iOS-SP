//
//  EventsViewController.swift  — Screen 10
//  Live feed of every SDK event across chat, calls, launcher, KB, notifications.
//

import UIKit
import Mobilisten

final class EventsViewController: ScaffoldViewController {

    private let countLabel = UILabel()
    private let clearButton = UIButton(type: .system)
    private let listContainer = UIView()

    init() { super.init(title: "Events", subtitle: "Real-time SDK event stream") }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()

        countLabel.font = .systemFont(ofSize: 13)
        countLabel.textColor = DT.Colors.textSecondary

        var config = UIButton.Configuration.plain()
        config.image = UIImage(systemName: AppIcon.close)?.withConfiguration(UIImage.SymbolConfiguration(pointSize: 12))
        config.title = "Clear"
        config.imagePadding = 5
        config.baseForegroundColor = DT.Colors.danger
        config.contentInsets = .zero
        config.attributedTitle = AttributedString("Clear", attributes: AttributeContainer([.font: UIFont.systemFont(ofSize: 12, weight: .semibold)]))
        clearButton.configuration = config
        clearButton.accessibilityLabel = "Clear events"
        clearButton.addAction(UIAction { [weak self] _ in EventsStore.shared.clear(); self?.rebuild() }, for: .touchUpInside)

        let headerRow = UIStackView(arrangedSubviews: [countLabel, UIView(), clearButton])
        headerRow.axis = .horizontal
        headerRow.alignment = .center
        let headerWrap = UIStackView(arrangedSubviews: [headerRow])
        headerWrap.isLayoutMarginsRelativeArrangement = true
        headerWrap.layoutMargins = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: 6)
        add(headerWrap)

        listContainer.translatesAutoresizingMaskIntoConstraints = false
        add(listContainer)

        NotificationCenter.default.addObserver(self, selector: #selector(rebuild), name: EventsStore.didChange, object: nil)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        EventsStore.shared.markSeen()
        rebuild()
    }

    @objc private func rebuild() {
        let events = EventsStore.shared.events
        countLabel.attributedText = {
            let attributed = NSMutableAttributedString(string: "\(events.count)", attributes: [
                .font: UIFont.systemFont(ofSize: 13, weight: .semibold), .foregroundColor: DT.Colors.textSecondary])
            attributed.append(NSAttributedString(string: " events", attributes: [
                .font: UIFont.systemFont(ofSize: 13), .foregroundColor: DT.Colors.textSecondary]))
            return attributed
        }()
        clearButton.isEnabled = !events.isEmpty
        clearButton.alpha = events.isEmpty ? 0.4 : 1

        let card = CardView()
        if events.isEmpty {
            let empty = UILabel()
            empty.text = "No events yet — interact with the SDK to see them appear here."
            empty.font = .systemFont(ofSize: 13)
            empty.textColor = DT.Colors.textSecondary
            empty.textAlignment = .center
            empty.numberOfLines = 0
            let wrap = UIView()
            empty.translatesAutoresizingMaskIntoConstraints = false
            wrap.addSubview(empty)
            NSLayoutConstraint.activate([
                empty.topAnchor.constraint(equalTo: wrap.topAnchor, constant: 24),
                empty.bottomAnchor.constraint(equalTo: wrap.bottomAnchor, constant: -24),
                empty.leadingAnchor.constraint(equalTo: wrap.leadingAnchor, constant: 24),
                empty.trailingAnchor.constraint(equalTo: wrap.trailingAnchor, constant: -24),
            ])
            card.addRow(wrap)
        } else {
            for event in events {
                let rowView = makeEventRow(event)
                let control = UIControl()
                control.translatesAutoresizingMaskIntoConstraints = false
                rowView.isUserInteractionEnabled = false
                control.addSubview(rowView)
                NSLayoutConstraint.activate([
                    rowView.topAnchor.constraint(equalTo: control.topAnchor),
                    rowView.bottomAnchor.constraint(equalTo: control.bottomAnchor),
                    rowView.leadingAnchor.constraint(equalTo: control.leadingAnchor),
                    rowView.trailingAnchor.constraint(equalTo: control.trailingAnchor),
                ])
                control.addAction(UIAction { [weak self] _ in
                    self?.navigationController?.pushViewController(EventDetailViewController(event: event), animated: true)
                }, for: .touchUpInside)
                card.addRow(control)
            }
        }
        listContainer.subviews.forEach { $0.removeFromSuperview() }
        card.translatesAutoresizingMaskIntoConstraints = false
        listContainer.addSubview(card)
        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: listContainer.topAnchor),
            card.bottomAnchor.constraint(equalTo: listContainer.bottomAnchor),
            card.leadingAnchor.constraint(equalTo: listContainer.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: listContainer.trailingAnchor),
        ])
    }

    private func makeEventRow(_ event: SDKEvent) -> UIView {
        let stripe = UIView()
        stripe.backgroundColor = event.source.stripeTint.glyph
        stripe.layer.cornerRadius = 1.5
        stripe.translatesAutoresizingMaskIntoConstraints = false
        stripe.widthAnchor.constraint(equalToConstant: 3).isActive = true

        let name = UILabel()
        name.text = event.name
        name.font = .systemFont(ofSize: 13, weight: .semibold)
        name.textColor = DT.Colors.textPrimary

        let payload = UILabel()
        payload.text = event.payload
        payload.font = .monospacedSystemFont(ofSize: 11.5, weight: .regular)
        payload.textColor = DT.Colors.textSecondary
        payload.numberOfLines = 2

        let textStack = UIStackView(arrangedSubviews: [name, payload])
        textStack.axis = .vertical
        textStack.spacing = 2

        let time = UILabel()
        time.text = Self.formatter.string(from: event.timestamp)
        time.font = .systemFont(ofSize: 12)
        time.textColor = DT.Colors.textTertiary
        time.setContentHuggingPriority(.required, for: .horizontal)

        let hStack = UIStackView(arrangedSubviews: [stripe, textStack, time])
        hStack.axis = .horizontal
        hStack.spacing = 11
        hStack.alignment = .center
        hStack.translatesAutoresizingMaskIntoConstraints = false

        let wrap = UIView()
        wrap.addSubview(hStack)
        NSLayoutConstraint.activate([
            hStack.topAnchor.constraint(equalTo: wrap.topAnchor, constant: 12),
            hStack.bottomAnchor.constraint(equalTo: wrap.bottomAnchor, constant: -12),
            hStack.leadingAnchor.constraint(equalTo: wrap.leadingAnchor, constant: 12),
            hStack.trailingAnchor.constraint(equalTo: wrap.trailingAnchor, constant: -12),
            stripe.topAnchor.constraint(equalTo: hStack.topAnchor),
            stripe.bottomAnchor.constraint(equalTo: hStack.bottomAnchor),
        ])
        return wrap
    }

    private static let formatter: DateFormatter = {
        let formatter = DateFormatter(); formatter.dateFormat = "HH:mm:ss"; return formatter
    }()
}
