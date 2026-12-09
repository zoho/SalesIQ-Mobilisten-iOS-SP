//
//  StoreViewController.swift  — Zylker demo store shell (UIKit)
//  A realistic shopping app (shop/orders/help/account tabs) with SalesIQ embedded:
//  the floating launcher, a chat FAB, help articles, callbacks, and visitor sign-in.
//

import UIKit
import Mobilisten
import MobilistenCalls

final class StoreViewController: UIViewController {
    private let cartBadge = UILabel()
    private let contentStack = UIStackView()
    private var selectedTab = 0
    private let tabs: [(title: String, icon: String)] = [("Shop", "storefront"), ("Orders", "shippingbox"), ("Help", "lifepreserver"), ("Account", "person")]
    private var tabButtons: [UIButton] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = DT.Colors.page
        buildHeader()
        buildScroll()
        buildTabBar()
        buildFab()
        renderTab()
        // Keep the floating chat launcher visible throughout the store.
        ZohoSalesIQ.Launcher.show(.always)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshCartBadge()
        if selectedTab == 1 { renderTab() } // refresh orders/cart-derived state
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Report the current screen to SalesIQ (shows in the operator console),
        // tracking the visitor's in-app navigation path — once per appearance.
        ZohoSalesIQ.Tracking.setPageTitle("Zylker store")
    }

    // MARK: - Chrome
    private let header = UIStackView()
    private func buildHeader() {
        let back = UIButton(type: .system)
        back.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        back.tintColor = DT.Colors.textPrimary
        back.addAction(UIAction { [weak self] _ in self?.navigationController?.popViewController(animated: true) }, for: .touchUpInside)

        let title = UILabel()
        title.text = "Zylker"
        title.font = .systemFont(ofSize: 20, weight: .semibold)
        title.textColor = DT.Colors.textPrimary

        let cart = UIButton(type: .system)
        cart.setImage(UIImage(systemName: "cart"), for: .normal)
        cart.tintColor = DT.Colors.textPrimary
        cart.addAction(UIAction { [weak self] _ in self?.navigationController?.pushViewController(StoreCartViewController(), animated: true) }, for: .touchUpInside)
        cartBadge.font = .systemFont(ofSize: 10)
        cartBadge.textColor = .white
        cartBadge.backgroundColor = DT.Colors.primary
        cartBadge.textAlignment = .center
        cartBadge.layer.cornerRadius = 7.5
        cartBadge.clipsToBounds = true
        cartBadge.translatesAutoresizingMaskIntoConstraints = false
        cart.addSubview(cartBadge)
        NSLayoutConstraint.activate([
            cartBadge.topAnchor.constraint(equalTo: cart.topAnchor),
            cartBadge.trailingAnchor.constraint(equalTo: cart.trailingAnchor),
            cartBadge.widthAnchor.constraint(greaterThanOrEqualToConstant: 15),
            cartBadge.heightAnchor.constraint(equalToConstant: 15),
        ])

        header.axis = .horizontal
        header.alignment = .center
        header.addArrangedSubview(back)
        header.addArrangedSubview(title)
        header.setCustomSpacing(6, after: back)
        let spacer = UIView(); spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        header.addArrangedSubview(spacer)
        header.addArrangedSubview(cart)
        header.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(header)
        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            header.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            header.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
        ])
    }

    private func buildScroll() {
        let scroll = UIScrollView()
        scroll.showsVerticalScrollIndicator = false
        scroll.translatesAutoresizingMaskIntoConstraints = false
        contentStack.axis = .vertical
        contentStack.spacing = 0
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(contentStack)
        view.addSubview(scroll)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 10),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            contentStack.topAnchor.constraint(equalTo: scroll.topAnchor),
            contentStack.leadingAnchor.constraint(equalTo: scroll.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: scroll.trailingAnchor, constant: -16),
            contentStack.widthAnchor.constraint(equalTo: scroll.widthAnchor, constant: -32),
            contentStack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor, constant: -130),
        ])
    }

    private let tabBar = UIStackView()
    private func buildTabBar() {
        tabBar.axis = .horizontal
        tabBar.distribution = .fillEqually
        tabBar.backgroundColor = DT.Colors.card
        tabBar.translatesAutoresizingMaskIntoConstraints = false
        tabBar.isLayoutMarginsRelativeArrangement = true
        tabBar.layoutMargins = .init(top: 8, left: 0, bottom: 8, right: 0)
        for (i, tab) in tabs.enumerated() {
            let button = UIButton(type: .system)
            var config = UIButton.Configuration.plain()
            config.image = UIImage(systemName: tab.icon)
            config.title = tab.title
            config.imagePlacement = .top
            config.imagePadding = 3
            config.titleTextAttributesTransformer = .init { var attributes = $0; attributes.font = .systemFont(ofSize: 10.5); return attributes }
            button.configuration = config
            button.addAction(UIAction { [weak self] _ in self?.selectedTab = i; self?.renderTab(); self?.updateTabTint() }, for: .touchUpInside)
            tabButtons.append(button)
            tabBar.addArrangedSubview(button)
        }
        let hair = UIView(); hair.backgroundColor = DT.Colors.border; hair.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tabBar); tabBar.addSubview(hair)
        NSLayoutConstraint.activate([
            tabBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tabBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tabBar.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            hair.topAnchor.constraint(equalTo: tabBar.topAnchor),
            hair.leadingAnchor.constraint(equalTo: tabBar.leadingAnchor),
            hair.trailingAnchor.constraint(equalTo: tabBar.trailingAnchor),
            hair.heightAnchor.constraint(equalToConstant: 0.5),
        ])
        updateTabTint()
    }

    private func updateTabTint() {
        for (i, button) in tabButtons.enumerated() { button.tintColor = i == selectedTab ? DT.Colors.primary : DT.Colors.textSecondary }
    }

    private func buildFab() {
        let fab = UIButton(type: .system)
        fab.setImage(UIImage(systemName: "message.fill"), for: .normal)
        fab.tintColor = .white
        fab.backgroundColor = DT.Colors.primary
        fab.layer.cornerRadius = 26
        fab.translatesAutoresizingMaskIntoConstraints = false
        fab.addAction(UIAction { _ in openStoreChat("Hi, I need help with Zylker") }, for: .touchUpInside)
        view.addSubview(fab)
        NSLayoutConstraint.activate([
            fab.widthAnchor.constraint(equalToConstant: 52),
            fab.heightAnchor.constraint(equalToConstant: 52),
            fab.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
            fab.bottomAnchor.constraint(equalTo: tabBar.topAnchor, constant: -18),
        ])
    }

    private func refreshCartBadge() {
        let count = StoreCart.shared.count
        cartBadge.text = " \(count) "
        cartBadge.isHidden = count == 0
    }

    // MARK: - Tabs
    private func renderTab() {
        contentStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        refreshCartBadge()
        switch selectedTab {
        case 0: buildShop()
        case 1: buildOrders()
        case 2: buildHelp()
        default: buildAccount()
        }
    }

    private func spacer(_ height: CGFloat) -> UIView { let view = UIView(); view.heightAnchor.constraint(equalToConstant: height).isActive = true; return view }

    private func buildShop() {
        contentStack.addArrangedSubview(searchPill("Search products"))
        contentStack.addArrangedSubview(spacer(14))
        contentStack.addArrangedSubview(hero())
        contentStack.addArrangedSubview(spacer(16))
        for pair in stride(from: 0, to: storeProducts.count, by: 2).map({ Array(storeProducts[$0..<min($0 + 2, storeProducts.count)]) }) {
            let row = UIStackView(); row.axis = .horizontal; row.distribution = .fillEqually; row.spacing = 12
            for product in pair { row.addArrangedSubview(productCard(product)) }
            if pair.count == 1 { row.addArrangedSubview(UIView()) }
            contentStack.addArrangedSubview(row)
            contentStack.addArrangedSubview(spacer(12))
        }
    }

    private func productCard(_ product: StoreProduct) -> UIView {
        let card = UIView()
        card.backgroundColor = DT.Colors.card
        card.layer.cornerRadius = 13
        card.layer.borderWidth = 0.5
        card.layer.borderColor = DT.Colors.border.cgColor

        let thumb = UIView(); thumb.backgroundColor = product.tint.bg; thumb.layer.cornerRadius = 10
        let icon = UIImageView(image: UIImage(systemName: product.symbol)); icon.tintColor = product.tint.fg; icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false; thumb.addSubview(icon)
        NSLayoutConstraint.activate([icon.centerXAnchor.constraint(equalTo: thumb.centerXAnchor), icon.centerYAnchor.constraint(equalTo: thumb.centerYAnchor), icon.widthAnchor.constraint(equalToConstant: 32), icon.heightAnchor.constraint(equalToConstant: 32), thumb.heightAnchor.constraint(equalToConstant: 78)])

        let name = UILabel(); name.text = product.name; name.font = .systemFont(ofSize: 12.5); name.textColor = DT.Colors.textPrimary
        let price = UILabel(); price.font = .systemFont(ofSize: 13.5, weight: .semibold); price.textColor = DT.Colors.textPrimary
        let priceText = NSMutableAttributedString(string: money(product.price))
        if let old = product.oldPrice {
            priceText.append(NSAttributedString(string: "  " + money(old), attributes: [.font: UIFont.systemFont(ofSize: 11), .foregroundColor: DT.Colors.textSecondary, .strikethroughStyle: NSUnderlineStyle.single.rawValue]))
        }
        price.attributedText = priceText

        let stack = UIStackView(arrangedSubviews: [thumb, name, price]); stack.axis = .vertical; stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        NSLayoutConstraint.activate([stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 10), stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 10), stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -10), stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -10)])
        card.isUserInteractionEnabled = true
        card.addAction(product: product, self)
        return card
    }

    private func searchPill(_ text: String) -> UIView {
        let pill = UIView(); pill.backgroundColor = DT.Colors.card; pill.layer.cornerRadius = 11; pill.layer.borderWidth = 0.5; pill.layer.borderColor = DT.Colors.border.cgColor
        let icon = UIImageView(image: UIImage(systemName: "magnifyingglass")); icon.tintColor = DT.Colors.textSecondary; icon.contentMode = .scaleAspectFit
        let label = UILabel(); label.text = text; label.font = .systemFont(ofSize: 13); label.textColor = DT.Colors.textSecondary
        let stack = UIStackView(arrangedSubviews: [icon, label]); stack.axis = .horizontal; stack.spacing = 8; stack.alignment = .center; stack.translatesAutoresizingMaskIntoConstraints = false
        pill.addSubview(stack)
        NSLayoutConstraint.activate([pill.heightAnchor.constraint(equalToConstant: 40), icon.widthAnchor.constraint(equalToConstant: 18), stack.leadingAnchor.constraint(equalTo: pill.leadingAnchor, constant: 12), stack.centerYAnchor.constraint(equalTo: pill.centerYAnchor)])
        return pill
    }

    private func hero() -> UIView {
        let banner = UIView(); banner.backgroundColor = DT.Colors.tintPrimary; banner.layer.cornerRadius = 14
        let titleLabel = UILabel(); titleLabel.text = "Summer sale · up to 20% off"; titleLabel.font = .systemFont(ofSize: 14, weight: .semibold); titleLabel.textColor = DT.Colors.primary
        let subtitleLabel = UILabel(); subtitleLabel.text = "Free delivery over $50"; subtitleLabel.font = .systemFont(ofSize: 12); subtitleLabel.textColor = DT.Colors.primary
        let stack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel]); stack.axis = .vertical; stack.spacing = 2; stack.translatesAutoresizingMaskIntoConstraints = false
        banner.addSubview(stack)
        NSLayoutConstraint.activate([stack.topAnchor.constraint(equalTo: banner.topAnchor, constant: 15), stack.leadingAnchor.constraint(equalTo: banner.leadingAnchor, constant: 15), stack.trailingAnchor.constraint(equalTo: banner.trailingAnchor, constant: -15), stack.bottomAnchor.constraint(equalTo: banner.bottomAnchor, constant: -15)])
        return banner
    }

    private func buildOrders() {
        contentStack.addArrangedSubview(sectionLabel("Your orders"))
        contentStack.addArrangedSubview(spacer(12))
        let card = CardView()
        for order in storeOrders {
            guard let product = storeProduct(order.productId) else { continue }
            let delivered = order.status == "Delivered"
            let badge = BadgeView(order.status, tone: delivered ? .success : .primary)
            card.addRow(ListRowView(title: product.name, subtitle: "#\(order.id) · \(order.placed)", icon: product.symbol, tint: product.tint.iconTint, trailing: badge) { [weak self] in
                self?.navigationController?.pushViewController(StoreOrderDetailViewController(orderId: order.id), animated: true)
            })
        }
        contentStack.addArrangedSubview(card)
    }

    private func buildHelp() {
        // Warm up the knowledge base by pre-fetching a few help articles.
        ZohoSalesIQ.KnowledgeBase.getResources(.articles, departmentId: nil, parentCategoryId: nil, searchKey: nil, page: 1, limit: 10) { _, _, _, _ in }
        contentStack.addArrangedSubview(sectionLabel("How can we help?", big: true))
        contentStack.addArrangedSubview(spacer(12))
        contentStack.addArrangedSubview(searchPill("Search help articles"))
        contentStack.addArrangedSubview(spacer(14))
        let card = CardView()
        for topic in ["Track or change my delivery", "Returns and refunds", "Payment and billing"] {
            card.addRow(ListRowView(title: topic, icon: AppIcon.article, tint: .accent, chevron: true) { openStoreChat("I need help: \(topic)") })
        }
        contentStack.addArrangedSubview(card)
        contentStack.addArrangedSubview(spacer(16))

        let box = UIView(); box.backgroundColor = DT.Colors.tintPrimary; box.layer.cornerRadius = 12
        let titleLabel = UILabel(); titleLabel.text = "Still need help?"; titleLabel.font = .systemFont(ofSize: 13, weight: .semibold); titleLabel.textColor = DT.Colors.primary
        let subtitleLabel = UILabel(); subtitleLabel.text = "Our team replies in a few minutes."; subtitleLabel.font = .systemFont(ofSize: 12); subtitleLabel.textColor = DT.Colors.primary
        let chat = DTButton(title: "Start live chat") { openStoreChat("Hi, I have a question") }
        let call = DTButton(title: "Request a callback", variant: .secondary) {
            // Place a voice call to an operator, showing the active-call UI.
            ZohoSalesIQCalls.start(id: nil, attributes: nil, displayActiveCall: true) { _, _ in }
            Toast.show("Callback requested", tone: .success)
        }
        let inner = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel, chat, call]); inner.axis = .vertical; inner.spacing = 10; inner.setCustomSpacing(2, after: titleLabel); inner.setCustomSpacing(12, after: subtitleLabel)
        inner.translatesAutoresizingMaskIntoConstraints = false
        box.addSubview(inner)
        NSLayoutConstraint.activate([inner.topAnchor.constraint(equalTo: box.topAnchor, constant: 14), inner.leadingAnchor.constraint(equalTo: box.leadingAnchor, constant: 14), inner.trailingAnchor.constraint(equalTo: box.trailingAnchor, constant: -14), inner.bottomAnchor.constraint(equalTo: box.bottomAnchor, constant: -14)])
        contentStack.addArrangedSubview(box)
    }

    private func buildAccount() {
        let name = FieldView(label: "Name", text: "Alex Rivera")
        let email = FieldView(label: "Email", text: "alex.rivera@example.com", autocapitalization: .none)
        let card = CardView(); card.addRow(name); card.addRow(email)
        contentStack.addArrangedSubview(spacer(8))
        contentStack.addArrangedSubview(card)
        contentStack.addArrangedSubview(spacer(12))
        contentStack.addArrangedSubview(DTButton(title: "Sign in") {
            // Build a visitor profile from the sign-in form fields.
            let profile = SalesIQVisitorProfile()
            let parts = name.value.split(separator: " ")
            if let first = parts.first { profile.firstName = String(first) }
            if parts.count > 1 { profile.lastName = parts.dropFirst().joined(separator: " ") }
            if !email.value.isEmpty { profile.emailID = email.value }
            profile.customInfo = ["tier": "Gold", "lifetimeOrders": "14"]
            // Send the signed-in user's details to SalesIQ.
            ZohoSalesIQ.Visitor.updateProfile(profile)
            Toast.show("Signed in", tone: .success)
        })
        contentStack.addArrangedSubview(spacer(16))
        let notifCard = CardView()
        notifCard.addRow(SwitchRowView(title: "Order notifications", subtitle: "Shipping and delivery alerts", isOn: true) { on in
            // Toggle in-app chat notification banners for this visitor.
            ZohoSalesIQ.Chat.setVisibility(.inAppNotifications, visible: on)
            Toast.show(on ? "Notifications on" : "Notifications off", tone: .success)
        })
        contentStack.addArrangedSubview(notifCard)
    }

    private func sectionLabel(_ text: String, big: Bool = false) -> UILabel {
        let label = UILabel(); label.text = text; label.font = .systemFont(ofSize: big ? 19 : 16, weight: .semibold); label.textColor = DT.Colors.textPrimary; return label
    }
}

// Tap-to-open helper for product cards.
private extension UIView {
    func addAction(product: StoreProduct, _ vc: StoreViewController) {
        let tap = ProductTap(product: product, vc: vc)
        objc_setAssociatedObject(self, &ProductTap.key, tap, .OBJC_ASSOCIATION_RETAIN)
        addGestureRecognizer(UITapGestureRecognizer(target: tap, action: #selector(ProductTap.fire)))
    }
}

private final class ProductTap: NSObject {
    static var key: UInt8 = 0
    let product: StoreProduct
    weak var vc: StoreViewController?
    init(product: StoreProduct, vc: StoreViewController) { self.product = product; self.vc = vc }
    @objc func fire() { vc?.navigationController?.pushViewController(StoreProductViewController(productId: product.id), animated: true) }
}

extension StoreTint {
    var iconTint: IconTint {
        switch self { case .primary: return .primary; case .secondary: return .secondary; case .accent: return .accent }
    }
}
