//
//  StoreView.swift  — Zylker demo store shell (Shop / Orders / Help / Account)
//

import SwiftUI
import Mobilisten
import MobilistenCalls

/// Opens a support conversation; `chatID` scopes it to a product/order.
func openStoreChat(_ question: String, chatID: String? = nil) {
    if let chatID {
        // Start (or resume) the chat tied to this product/order id.
        ZohoSalesIQ.Chat.start(question: question, chatID: chatID) { _, _ in }
    } else {
        // Start a general support chat with the given opening question.
        ZohoSalesIQ.Chat.start(question: question, department: "Support") { _, _ in }
    }
    ToastCenter.shared.show("Opening chat…", tone: .success)
}

struct StoreView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var cart = StoreCart.shared
    @State private var tab = 0

    private let tabs: [(title: String, icon: String)] = [
        ("Shop", "storefront"), ("Orders", "shippingbox"), ("Help", "lifepreserver"), ("Account", "person"),
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.dt.page.ignoresSafeArea()
            VStack(spacing: 0) {
                header
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        switch tab {
                        case 0: ShopTab()
                        case 1: OrdersTab()
                        case 2: HelpTab()
                        default: AccountTab()
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 130)
                }
            }
            .overlay(alignment: .bottomTrailing) {
                Button(action: { openStoreChat("Hi, I need help with Zylker") }) {
                    Image(systemName: "message.fill")
                        .font(.system(size: 22)).foregroundColor(.white)
                        .frame(width: 52, height: 52).background(Color.dt.primary).clipShape(Circle())
                }
                .padding(.trailing, 18).padding(.bottom, 92)
            }
            tabBar
        }
        .navigationBarHidden(true)
        .onAppear {
            // Keep the floating chat launcher visible throughout the store.
            ZohoSalesIQ.Launcher.show(.always)
            // Report the current screen name to the SDK for visitor tracking.
            ZohoSalesIQ.Tracking.setPageTitle("Zylker store")
        }
    }

    private var header: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left").font(.system(size: 18, weight: .semibold)).foregroundColor(.dt.textPrimary)
            }
            Text("Zylker").font(.system(size: 20, weight: .semibold)).foregroundColor(.dt.textPrimary).padding(.leading, 4)
            Spacer()
            NavigationLink(destination: StoreCartView()) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "cart").font(.system(size: 20)).foregroundColor(.dt.textPrimary)
                    if cart.count > 0 {
                        Text("\(cart.count)").font(.system(size: 10)).foregroundColor(.white)
                            .frame(minWidth: 15, minHeight: 15).background(Color.dt.primary).clipShape(Capsule())
                            .offset(x: 8, y: -8)
                    }
                }
            }
        }
        .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 10)
    }

    private var tabBar: some View {
        HStack {
            ForEach(Array(tabs.enumerated()), id: \.offset) { i, entry in
                Button(action: { tab = i }) {
                    VStack(spacing: 3) {
                        Image(systemName: entry.icon).font(.system(size: 20))
                        Text(entry.title).font(.system(size: 10.5))
                    }
                    .foregroundColor(tab == i ? .dt.primary : .dt.textSecondary)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.top, 8).padding(.bottom, 24)
        .background(Color.dt.card.ignoresSafeArea(edges: .bottom))
        .overlay(Rectangle().frame(height: 0.5).foregroundColor(.dt.border), alignment: .top)
    }
}

// MARK: - Shop
private struct ShopTab: View {
    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").font(.system(size: 15)).foregroundColor(.dt.textSecondary)
                Text("Search products").font(.system(size: 13)).foregroundColor(.dt.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading).frame(height: 40).padding(.horizontal, 12)
            .background(Color.dt.card).overlay(RoundedRectangle(cornerRadius: 11).stroke(Color.dt.border, lineWidth: 0.5)).clipShape(RoundedRectangle(cornerRadius: 11))
            .padding(.top, 4)

            VStack(alignment: .leading, spacing: 2) {
                Text("Summer sale · up to 20% off").font(.system(size: 14, weight: .semibold)).foregroundColor(.dt.primary)
                Text("Free delivery over $50").font(.system(size: 12)).foregroundColor(.dt.primary)
            }
            .padding(15).frame(maxWidth: .infinity, alignment: .leading).background(Color.dt.tintPrimary).clipShape(RoundedRectangle(cornerRadius: 14))
            .padding(.vertical, 14)

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(storeProducts) { product in
                    NavigationLink(destination: StoreProductView(productId: product.id)) { ProductCard(product) }.buttonStyle(.plain)
                }
            }
        }
    }
}

private struct ProductCard: View {
    let product: StoreProduct
    init(_ product: StoreProduct) { self.product = product }
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack {
                Image(systemName: product.symbol).font(.system(size: 32)).foregroundColor(product.tint.fg)
            }
            .frame(maxWidth: .infinity).frame(height: 78).background(product.tint.bg).clipShape(RoundedRectangle(cornerRadius: 10))
            Text(product.name).font(.system(size: 12.5)).foregroundColor(.dt.textPrimary).padding(.top, 8)
            HStack(spacing: 6) {
                Text(money(product.price)).font(.system(size: 13.5, weight: .semibold)).foregroundColor(.dt.textPrimary)
                if let old = product.oldPrice {
                    Text(money(old)).font(.system(size: 11)).foregroundColor(.dt.textSecondary).strikethrough()
                }
            }.padding(.top, 3)
        }
        .padding(10).background(Color.dt.card).overlay(RoundedRectangle(cornerRadius: 13).stroke(Color.dt.border, lineWidth: 0.5)).clipShape(RoundedRectangle(cornerRadius: 13))
    }
}

// MARK: - Orders
private struct OrdersTab: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your orders").font(.system(size: 16, weight: .semibold)).foregroundColor(.dt.textPrimary).padding(.top, 8)
            ForEach(storeOrders) { order in
                if let product = storeProduct(order.productId) {
                let delivered = order.status == "Delivered"
                NavigationLink(destination: StoreOrderDetailView(orderId: order.id)) {
                    HStack(spacing: 12) {
                        Image(systemName: product.symbol).font(.system(size: 22)).foregroundColor(product.tint.fg)
                            .frame(width: 46, height: 46).background(product.tint.bg).clipShape(RoundedRectangle(cornerRadius: 10))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(product.name).font(.system(size: 13)).foregroundColor(.dt.textPrimary)
                            Text("#\(order.id) · \(order.placed)").font(.system(size: 12)).foregroundColor(.dt.textSecondary)
                        }
                        Spacer()
                        Text(order.status).font(.system(size: 11, weight: .semibold)).foregroundColor(delivered ? .dt.secondary : .dt.primary)
                            .padding(.horizontal, 9).padding(.vertical, 3).background(delivered ? Color.dt.tintSecondary : Color.dt.tintPrimary).clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .padding(12).background(Color.dt.card).overlay(RoundedRectangle(cornerRadius: 13).stroke(Color.dt.border, lineWidth: 0.5)).clipShape(RoundedRectangle(cornerRadius: 13))
                }.buttonStyle(.plain)
                }
            }
        }
    }
}

// MARK: - Help
private struct HelpTab: View {
    private let topics = ["Track or change my delivery", "Returns and refunds", "Payment and billing"]
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("How can we help?").font(.system(size: 19, weight: .semibold)).foregroundColor(.dt.textPrimary).padding(.top, 8)
            HStack(spacing: 7) {
                Image(systemName: "magnifyingglass").font(.system(size: 15)).foregroundColor(.dt.textSecondary)
                Text("Search help articles").font(.system(size: 12.5)).foregroundColor(.dt.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading).frame(height: 38).padding(.horizontal, 11)
            .background(Color.dt.card).overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.dt.border, lineWidth: 0.5)).clipShape(RoundedRectangle(cornerRadius: 10))
            .padding(.vertical, 14)

            Card {
                ForEach(Array(topics.enumerated()), id: \.offset) { i, topic in
                    if i > 0 { Hairline() }
                    ListRow(title: topic, icon: AppIcon.article, tint: .accent, chevron: true, onTap: { openStoreChat("I need help: \(topic)") })
                }
            }

            VStack(alignment: .leading, spacing: 0) {
                Text("Still need help?").font(.system(size: 13, weight: .semibold)).foregroundColor(.dt.primary)
                Text("Our team replies in a few minutes.").font(.system(size: 12)).foregroundColor(.dt.primary).padding(.bottom, 12)
                DTButton(title: "Start live chat") { openStoreChat("Hi, I have a question") }
                Spacer().frame(height: 10)
                DTButton(title: "Request a callback", variant: .secondary) {
                    // Start a voice call with support and show the active-call screen.
                    ZohoSalesIQCalls.start(id: nil, attributes: nil, displayActiveCall: true) { _, _ in }
                    ToastCenter.shared.show("Callback requested", tone: .success)
                }
            }
            .padding(14).background(Color.dt.tintPrimary).clipShape(RoundedRectangle(cornerRadius: 12)).padding(.top, 16)
        }
        .onAppear {
            // Pre-fetch the first page of help articles so the tab feels instant.
            ZohoSalesIQ.KnowledgeBase.getResources(.articles, departmentId: nil, parentCategoryId: nil, searchKey: nil, page: 1, limit: 10) { _, _, _, _ in }
        }
    }
}

// MARK: - Account
private struct AccountTab: View {
    @State private var name = "Alex Rivera"
    @State private var email = "alex.rivera@example.com"
    @State private var notify = true

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 10) {
                Image(systemName: "person").font(.system(size: 32)).foregroundColor(.dt.primary)
                    .frame(width: 64, height: 64).background(Color.dt.tintPrimary).clipShape(Circle())
                Text(name.isEmpty ? "Guest" : name).font(.system(size: 16, weight: .semibold)).foregroundColor(.dt.textPrimary)
            }
            .frame(maxWidth: .infinity).padding(.vertical, 8)

            Card {
                DTField(label: "Name", text: $name)
                Hairline()
                DTField(label: "Email", text: $email)
            }
            .padding(.top, 10)

            DTButton(title: "Sign in") {
                let profile = SalesIQVisitorProfile()
                let parts = name.split(separator: " ")
                if let firstPart = parts.first { profile.firstName = String(firstPart) }
                if parts.count > 1 { profile.lastName = parts.dropFirst().joined(separator: " ") }
                if !email.isEmpty { profile.emailID = email }
                profile.customInfo = ["tier": "Gold", "lifetimeOrders": "14"]
                // Push the signed-in shopper's profile to the SDK.
                ZohoSalesIQ.Visitor.updateProfile(profile)
                ToastCenter.shared.show("Signed in", tone: .success)
            }
            .padding(.top, 12)

            Card {
                SwitchRow(title: "Order notifications", subtitle: "Shipping and delivery alerts", isOn: Binding(
                    get: { notify },
                    set: {
                        notify = $0
                        // Show or hide in-app chat notification banners.
                        ZohoSalesIQ.Chat.setVisibility(.inAppNotifications, visible: $0)
                        ToastCenter.shared.show($0 ? "Notifications on" : "Notifications off", tone: .success)
                    }
                ))
            }
            .padding(.top, 16)
        }
    }
}
