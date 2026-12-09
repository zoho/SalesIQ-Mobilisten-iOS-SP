//
//  StoreCartViewController.swift  — Zylker cart / checkout (UIKit)
//  Cart and checkout; placing an order fires a proactive SalesIQ trigger and the
//  "Chat about payment" button opens a cart-scoped conversation.
//

import UIKit
import Mobilisten

final class StoreCartViewController: ScaffoldViewController {
    init() { super.init(title: "Your cart", subtitle: "Zylker") }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        let items = StoreCart.shared.items

        if items.isEmpty {
            let card = CardView()
            let block = UIStackView()
            block.axis = .vertical; block.alignment = .center; block.spacing = 4
            block.isLayoutMarginsRelativeArrangement = true
            block.layoutMargins = .init(top: 30, left: 20, bottom: 30, right: 20)
            let box = UIView(); box.backgroundColor = DT.Colors.cardAlt; box.layer.cornerRadius = 14
            let icon = UIImageView(image: UIImage(systemName: "cart")); icon.tintColor = DT.Colors.textSecondary; icon.contentMode = .scaleAspectFit
            icon.translatesAutoresizingMaskIntoConstraints = false; box.addSubview(icon)
            NSLayoutConstraint.activate([box.widthAnchor.constraint(equalToConstant: 46), box.heightAnchor.constraint(equalToConstant: 46), icon.centerXAnchor.constraint(equalTo: box.centerXAnchor), icon.centerYAnchor.constraint(equalTo: box.centerYAnchor), icon.widthAnchor.constraint(equalToConstant: 22), icon.heightAnchor.constraint(equalToConstant: 22)])
            let title = UILabel(); title.text = "Your cart is empty"; title.font = .systemFont(ofSize: 14, weight: .semibold); title.textColor = DT.Colors.textPrimary
            let sub = UILabel(); sub.text = "Browse the store and add something you like"; sub.font = .systemFont(ofSize: 12); sub.textColor = DT.Colors.textSecondary; sub.numberOfLines = 0; sub.textAlignment = .center
            block.addArrangedSubview(box); block.setCustomSpacing(12, after: box)
            block.addArrangedSubview(title); block.addArrangedSubview(sub)
            card.addRow(block)
            add(card)
            add(DTButton(title: "Continue shopping", variant: .secondary) { [weak self] in self?.navigationController?.popViewController(animated: true) })
            return
        }

        let card = CardView()
        for item in items {
            let thumb = UIView(); thumb.backgroundColor = item.product.tint.bg; thumb.layer.cornerRadius = 9
            let iconView = UIImageView(image: UIImage(systemName: item.product.symbol)); iconView.tintColor = item.product.tint.fg; iconView.contentMode = .scaleAspectFit
            iconView.translatesAutoresizingMaskIntoConstraints = false; thumb.addSubview(iconView)
            NSLayoutConstraint.activate([thumb.widthAnchor.constraint(equalToConstant: 34), thumb.heightAnchor.constraint(equalToConstant: 34), iconView.centerXAnchor.constraint(equalTo: thumb.centerXAnchor), iconView.centerYAnchor.constraint(equalTo: thumb.centerYAnchor), iconView.widthAnchor.constraint(equalToConstant: 18), iconView.heightAnchor.constraint(equalToConstant: 18)])
            let remove = UIButton(type: .system); remove.setImage(UIImage(systemName: "xmark"), for: .normal); remove.tintColor = DT.Colors.textSecondary
            let id = item.product.id
            remove.addAction(UIAction { [weak self] _ in StoreCart.shared.remove(id); self?.reload() }, for: .touchUpInside)
            let trailing = UIStackView(arrangedSubviews: [thumb, remove]); trailing.axis = .horizontal; trailing.spacing = 12; trailing.alignment = .center
            card.addRow(ListRowView(title: item.product.name, subtitle: "Qty \(item.qty) · \(money(item.product.price))", trailing: trailing))
        }
        add(card)

        let total = UILabel(); total.font = .systemFont(ofSize: 20, weight: .semibold); total.textColor = DT.Colors.textPrimary; total.text = money(StoreCart.shared.total)
        let totalLabel = UILabel(); totalLabel.text = "Total"; totalLabel.font = .systemFont(ofSize: 14); totalLabel.textColor = DT.Colors.textSecondary
        let spacer = UIView()
        let totalRow = UIStackView(arrangedSubviews: [totalLabel, spacer, total]); totalRow.axis = .horizontal; totalRow.alignment = .center
        add(totalRow)

        add(DTButton(title: "Place order") { [weak self] in
            // Proactive trigger — offer help at checkout the way a store would.
            ZohoSalesIQ.Chat.startWithTrigger(actionName: "checkout_completed", chatID: "cart") { _, _ in }
            StoreCart.shared.clear()
            Toast.show("Order placed 🎉", tone: .success)
            self?.navigationController?.popViewController(animated: true)
        })
        add(DTButton(title: "Chat about payment", variant: .secondary) { openStoreChat("I have a question about payment", chatID: "cart") })
    }

    private func reload() {
        let nav = navigationController
        nav?.popViewController(animated: false)
        nav?.pushViewController(StoreCartViewController(), animated: false)
    }
}
