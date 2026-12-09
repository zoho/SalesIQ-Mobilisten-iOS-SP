//
//  StoreProductViewController.swift  — Zylker product detail (UIKit)
//  Product page whose "Ask about this product" button opens a chat scoped to the
//  item (via customChatId) with the product name/SKU attached as context.
//

import UIKit
import Mobilisten
import MobilistenCore

final class StoreProductViewController: ScaffoldViewController {
    private let productId: String

    init(productId: String) {
        self.productId = productId
        super.init(title: storeProduct(productId)?.name ?? "Product", subtitle: "Zylker · product")
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        guard let product = storeProduct(productId) else { return }

        let imageBox = UIView(); imageBox.backgroundColor = product.tint.bg; imageBox.layer.cornerRadius = 16
        let icon = UIImageView(image: UIImage(systemName: product.symbol)); icon.tintColor = product.tint.fg; icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false; imageBox.addSubview(icon)
        NSLayoutConstraint.activate([imageBox.heightAnchor.constraint(equalToConstant: 170), icon.centerXAnchor.constraint(equalTo: imageBox.centerXAnchor), icon.centerYAnchor.constraint(equalTo: imageBox.centerYAnchor), icon.widthAnchor.constraint(equalToConstant: 68), icon.heightAnchor.constraint(equalToConstant: 68)])

        let star = UIImageView(image: UIImage(systemName: "star.fill")); star.tintColor = DT.Colors.accent; star.contentMode = .scaleAspectFit
        star.widthAnchor.constraint(equalToConstant: 14).isActive = true
        let rating = UILabel(); rating.text = String(format: "%.1f · %d reviews", product.rating, product.reviews); rating.font = .systemFont(ofSize: 12.5); rating.textColor = DT.Colors.textSecondary
        let ratingRow = UIStackView(arrangedSubviews: [star, rating]); ratingRow.axis = .horizontal; ratingRow.spacing = 6; ratingRow.alignment = .center

        let price = UILabel()
        let priceText = NSMutableAttributedString(string: money(product.price), attributes: [.font: UIFont.systemFont(ofSize: 22, weight: .semibold), .foregroundColor: DT.Colors.textPrimary])
        if let old = product.oldPrice {
            priceText.append(NSAttributedString(string: "  " + money(old), attributes: [.font: UIFont.systemFont(ofSize: 14), .foregroundColor: DT.Colors.textSecondary, .strikethroughStyle: NSUnderlineStyle.single.rawValue]))
        }
        price.attributedText = priceText

        let blurb = UILabel(); blurb.text = product.blurb; blurb.numberOfLines = 0; blurb.font = .systemFont(ofSize: 15); blurb.textColor = DT.Colors.textSecondary

        let addBtn = DTButton(title: "Add to cart") { StoreCart.shared.add(product); Toast.show("Added to cart", tone: .success) }
        let askBtn = DTButton(title: "Ask about this product", variant: .secondary) {
            // Attach this product's name and SKU to the conversation so agents see the context.
            ZohoSalesIQ.Conversation.setAttribute([.name(product.name), .additionalInfo("SKU \(product.id)")])
            openStoreChat("I have a question about \(product.name)", chatID: product.id)
        }
        let hint = UILabel(); hint.text = "Opens a chat scoped to this item"; hint.font = .systemFont(ofSize: 12); hint.textColor = DT.Colors.textSecondary; hint.textAlignment = .center
        let viewCart = DTButton(title: "View cart", variant: .ghost) { [weak self] in self?.navigationController?.pushViewController(StoreCartViewController(), animated: true) }

        let stack = UIStackView(arrangedSubviews: [imageBox, ratingRow, price, blurb, addBtn, askBtn, hint, viewCart])
        stack.axis = .vertical; stack.spacing = 12
        stack.setCustomSpacing(14, after: imageBox)
        stack.setCustomSpacing(8, after: ratingRow)
        stack.setCustomSpacing(18, after: blurb)
        stack.setCustomSpacing(9, after: askBtn)
        add(stack)
    }
}
