//
//  StoreCartView.swift  — Zylker cart / checkout
//

import SwiftUI
import Mobilisten

struct StoreCartView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var cart = StoreCart.shared

    var body: some View {
        ScreenScaffold(title: "Your cart") {
            if cart.items.isEmpty {
                Card {
                    VStack(spacing: 4) {
                        Image(systemName: "cart").font(.system(size: 22)).foregroundColor(.dt.textSecondary)
                            .frame(width: 46, height: 46).background(Color.dt.cardAlt).clipShape(RoundedRectangle(cornerRadius: 14)).padding(.bottom, 8)
                        Text("Your cart is empty").font(.system(size: 14, weight: .semibold)).foregroundColor(.dt.textPrimary)
                        Text("Browse the store and add something you like").font(.dt.caption).foregroundColor(.dt.textSecondary).multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity).padding(.vertical, 30).padding(.horizontal, 20)
                }
                DTButton(title: "Continue shopping", variant: .secondary) { dismiss() }.padding(.top, 12)
            } else {
                Card {
                    ForEach(Array(cart.items.enumerated()), id: \.offset) { i, item in
                        if i > 0 { Hairline() }
                        ListRow(title: item.product.name, subtitle: "Qty \(item.qty) · \(money(item.product.price))") {
                            HStack(spacing: 12) {
                                Image(systemName: item.product.symbol).font(.system(size: 18)).foregroundColor(item.product.tint.fg)
                                    .frame(width: 34, height: 34).background(item.product.tint.bg).clipShape(RoundedRectangle(cornerRadius: 9))
                                Button(action: { cart.remove(item.product.id) }) {
                                    Image(systemName: "xmark").font(.system(size: 15)).foregroundColor(.dt.textSecondary)
                                }
                            }
                        }
                    }
                }
                HStack {
                    Text("Total").font(.system(size: 14)).foregroundColor(.dt.textSecondary)
                    Spacer()
                    Text(money(cart.total)).font(.system(size: 20, weight: .semibold)).foregroundColor(.dt.textPrimary)
                }.padding(.horizontal, 4).padding(.top, 16)

                DTButton(title: "Place order") {
                    // Proactive trigger — offer help at checkout the way a store would.
                    // Fire a checkout trigger that can proactively start a chat scoped to the cart.
                    ZohoSalesIQ.Chat.startWithTrigger(actionName: "checkout_completed", chatID: "cart") { _, _ in }
                    cart.clear()
                    ToastCenter.shared.show("Order placed 🎉", tone: .success)
                    dismiss()
                }.padding(.top, 12)

                DTButton(title: "Chat about payment", variant: .secondary) {
                    openStoreChat("I have a question about payment", chatID: "cart")
                }.padding(.top, 10)
            }
        }
    }
}
