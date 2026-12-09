//
//  StoreOrderDetailView.swift  — Zylker order detail
//

import SwiftUI
import Mobilisten

struct StoreOrderDetailView: View {
    let orderId: String

    var body: some View {
        let order = storeOrders.first { $0.id == orderId }
        ScreenScaffold(title: order.map { "Order #\($0.id)" } ?? "Order") {
            if let order, let product = storeProduct(order.productId) {
                let delivered = order.status == "Delivered"
                Card {
                    HStack(spacing: 12) {
                        Image(systemName: product.symbol).font(.system(size: 22)).foregroundColor(product.tint.fg)
                            .frame(width: 46, height: 46).background(product.tint.bg).clipShape(RoundedRectangle(cornerRadius: 10))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(product.name).font(.system(size: 13)).foregroundColor(.dt.textPrimary)
                            Text("Qty 1 · \(money(product.price))").font(.system(size: 12)).foregroundColor(.dt.textSecondary)
                        }
                        Spacer()
                        Text(order.status).font(.system(size: 11, weight: .semibold)).foregroundColor(delivered ? .dt.secondary : .dt.primary)
                            .padding(.horizontal, 9).padding(.vertical, 3).background(delivered ? Color.dt.tintSecondary : Color.dt.tintPrimary).clipShape(RoundedRectangle(cornerRadius: 8))
                    }.padding(12)
                }

                let steps: [(String, Bool)] = [
                    ("Ordered · \(order.placed)", true),
                    ("Shipped · Jul 5", order.status != "Processing"),
                    (order.eta, delivered),
                ]
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(steps.enumerated()), id: \.offset) { i, step in
                        HStack(spacing: 10) {
                            Image(systemName: step.1 ? "checkmark.circle.fill" : "shippingbox").font(.system(size: 16))
                                .foregroundColor(step.1 ? .dt.secondary : .dt.textSecondary)
                            Text(step.0).font(.system(size: 12.5)).foregroundColor(step.1 ? .dt.textPrimary : .dt.textSecondary)
                        }
                        if i < steps.count - 1 {
                            Rectangle().frame(width: 1.5, height: 14).foregroundColor(.dt.border).padding(.leading, 7).padding(.vertical, 2)
                        }
                    }
                }.padding(.top, 16).padding(.leading, 6)

                let getHelp = { openStoreChat("I need help with order \(order.id)", chatID: order.id) }
                DTButton(title: "Get help with this order", action: getHelp).padding(.top, 18)
                HStack(spacing: 10) {
                    DTButton(title: "Track", variant: .secondary) { ToastCenter.shared.show("Tracking opened", tone: .success) }
                    DTButton(title: "Return", variant: .secondary, action: getHelp)
                }.padding(.top, 10)
            }
        }
    }
}
