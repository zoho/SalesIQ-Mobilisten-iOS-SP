//
//  StoreProductView.swift  — Zylker product detail
//

import SwiftUI
import Mobilisten
import MobilistenCore

struct StoreProductView: View {
    let productId: String
    @ObservedObject private var cart = StoreCart.shared

    var body: some View {
        let product = storeProduct(productId)
        ScreenScaffold(title: product?.name ?? "Product") {
            if let product {
                ZStack {
                    Image(systemName: product.symbol).font(.system(size: 68)).foregroundColor(product.tint.fg)
                }
                .frame(maxWidth: .infinity).frame(height: 170).background(product.tint.bg).clipShape(RoundedRectangle(cornerRadius: 16))

                HStack(spacing: 6) {
                    Image(systemName: "star.fill").font(.system(size: 13)).foregroundColor(.dt.accent)
                    Text("\(product.rating, specifier: "%.1f") · \(product.reviews) reviews").font(.system(size: 12.5)).foregroundColor(.dt.textSecondary)
                }.padding(.top, 14)

                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(money(product.price)).font(.system(size: 22, weight: .semibold)).foregroundColor(.dt.textPrimary)
                    if let old = product.oldPrice {
                        Text(money(old)).font(.system(size: 14)).foregroundColor(.dt.textSecondary).strikethrough()
                    }
                }.padding(.top, 8)

                Text(product.blurb).font(.dt.body).foregroundColor(.dt.textSecondary).padding(.top, 10)

                DTButton(title: "Add to cart") {
                    cart.add(product)
                    ToastCenter.shared.show("Added to cart", tone: .success)
                }.padding(.top, 18)

                DTButton(title: "Ask about this product", variant: .secondary) {
                    // Product-scoped chat: attributes + chatID pin it to this SKU.
                    // Tag the next conversation with this product's name and SKU.
                    ZohoSalesIQ.Conversation.setAttribute([.name(product.name), .additionalInfo("SKU \(product.id)")])
                    openStoreChat("I have a question about \(product.name)", chatID: product.id)
                }.padding(.top, 10)

                Text("Opens a chat scoped to this item").font(.dt.caption).foregroundColor(.dt.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .center).padding(.top, 9)

                NavigationLink(destination: StoreCartView()) {
                    Text("View cart").font(.system(size: 14.5, weight: .semibold)).foregroundColor(.dt.primary)
                        .frame(maxWidth: .infinity).frame(height: 44)
                }.padding(.top, 12)
            }
        }
    }
}
