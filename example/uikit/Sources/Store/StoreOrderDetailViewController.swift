//
//  StoreOrderDetailViewController.swift  — Zylker order detail (UIKit)
//  Order status timeline whose help/return buttons open a chat scoped to the order.
//

import UIKit
import Mobilisten

final class StoreOrderDetailViewController: ScaffoldViewController {
    private let orderId: String

    init(orderId: String) {
        self.orderId = orderId
        super.init(title: "Order #\(orderId)", subtitle: "Zylker")
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        guard let order = storeOrders.first(where: { $0.id == orderId }), let product = storeProduct(order.productId) else { return }
        let delivered = order.status == "Delivered"

        let card = CardView()
        card.addRow(ListRowView(title: product.name, subtitle: "Qty 1 · \(money(product.price))", icon: product.symbol, tint: product.tint.iconTint, trailing: BadgeView(order.status, tone: delivered ? .success : .primary)))
        add(card)

        let steps: [(String, Bool)] = [
            ("Ordered · \(order.placed)", true),
            ("Shipped · Jul 5", order.status != "Processing"),
            (order.eta, delivered),
        ]
        let timeline = UIStackView(); timeline.axis = .vertical; timeline.spacing = 0
        timeline.isLayoutMarginsRelativeArrangement = true
        timeline.layoutMargins = .init(top: 16, left: 6, bottom: 0, right: 0)
        for (i, step) in steps.enumerated() {
            let iconView = UIImageView(image: UIImage(systemName: step.1 ? "checkmark.circle.fill" : "shippingbox"))
            iconView.tintColor = step.1 ? DT.Colors.secondary : DT.Colors.textSecondary; iconView.contentMode = .scaleAspectFit
            iconView.widthAnchor.constraint(equalToConstant: 18).isActive = true; iconView.heightAnchor.constraint(equalToConstant: 18).isActive = true
            let label = UILabel(); label.text = step.0; label.font = .systemFont(ofSize: 12.5); label.textColor = step.1 ? DT.Colors.textPrimary : DT.Colors.textSecondary
            let row = UIStackView(arrangedSubviews: [iconView, label]); row.axis = .horizontal; row.spacing = 10; row.alignment = .center
            timeline.addArrangedSubview(row)
            if i < steps.count - 1 {
                let bar = UIView(); bar.backgroundColor = DT.Colors.border; bar.translatesAutoresizingMaskIntoConstraints = false
                let wrap = UIView(); wrap.addSubview(bar)
                NSLayoutConstraint.activate([bar.widthAnchor.constraint(equalToConstant: 1.5), bar.heightAnchor.constraint(equalToConstant: 14), bar.leadingAnchor.constraint(equalTo: wrap.leadingAnchor, constant: 8), bar.topAnchor.constraint(equalTo: wrap.topAnchor, constant: 2), bar.bottomAnchor.constraint(equalTo: wrap.bottomAnchor, constant: -2)])
                timeline.addArrangedSubview(wrap)
            }
        }
        add(timeline)

        let getHelp = { openStoreChat("I need help with order \(order.id)", chatID: order.id) }
        add(DTButton(title: "Get help with this order") { getHelp() })
        let track = DTButton(title: "Track", variant: .secondary) { Toast.show("Tracking opened", tone: .success) }
        let ret = DTButton(title: "Return", variant: .secondary) { getHelp() }
        let row = UIStackView(arrangedSubviews: [track, ret]); row.axis = .horizontal; row.spacing = 10; row.distribution = .fillEqually
        add(row)
    }
}
