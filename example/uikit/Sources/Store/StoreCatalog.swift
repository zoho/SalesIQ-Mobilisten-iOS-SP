//
//  StoreCatalog.swift  — Zylker demo store data + cart (UIKit)
//

import UIKit
import Mobilisten

enum StoreTint {
    case primary, secondary, accent
    var bg: UIColor {
        switch self {
        case .primary: return DT.Colors.tintPrimary
        case .secondary: return DT.Colors.tintSecondary
        case .accent: return DT.Colors.tintAccent
        }
    }
    var fg: UIColor {
        switch self {
        case .primary: return DT.Colors.primary
        case .secondary: return DT.Colors.secondary
        case .accent: return DT.Colors.accent
        }
    }
}

struct StoreProduct {
    let id: String
    let name: String
    let price: Int
    let oldPrice: Int?
    let rating: Double
    let reviews: Int
    let blurb: String
    let symbol: String
    let tint: StoreTint
}

struct StoreOrder {
    let id: String
    let productId: String
    let status: String
    let placed: String
    let eta: String
}

let storeProducts: [StoreProduct] = [
    StoreProduct(id: "ZY-HP1", name: "Wireless headphones", price: 129, oldPrice: 159, rating: 4.6, reviews: 2318, blurb: "Active noise cancellation, 30-hour battery, USB-C fast charge.", symbol: "headphones", tint: .primary),
    StoreProduct(id: "ZY-WT2", name: "Smart watch", price: 199, oldPrice: nil, rating: 4.4, reviews: 1102, blurb: "AMOLED display, GPS, heart-rate and SpO2 tracking, 7-day battery.", symbol: "applewatch", tint: .secondary),
    StoreProduct(id: "ZY-SP3", name: "Bluetooth speaker", price: 89, oldPrice: 99, rating: 4.7, reviews: 845, blurb: "360° sound, IP67 waterproof, 20-hour playtime.", symbol: "hifispeaker.fill", tint: .accent),
    StoreProduct(id: "ZY-EB4", name: "Wireless earbuds", price: 59, oldPrice: nil, rating: 4.3, reviews: 3760, blurb: "Compact, sweat-resistant, wireless charging case.", symbol: "airpods", tint: .primary),
    StoreProduct(id: "ZY-PC5", name: "Phone case", price: 19, oldPrice: nil, rating: 4.1, reviews: 512, blurb: "Shock-absorbing bumper with a matte finish.", symbol: "iphone", tint: .secondary),
    StoreProduct(id: "ZY-CM6", name: "Action camera", price: 249, oldPrice: 279, rating: 4.5, reviews: 289, blurb: "4K60 video, stabilization, waterproof to 10m.", symbol: "camera.fill", tint: .accent),
]

let storeOrders: [StoreOrder] = [
    StoreOrder(id: "A-1024", productId: "ZY-HP1", status: "Shipped", placed: "Jul 3", eta: "Arriving Jul 9"),
    StoreOrder(id: "A-1009", productId: "ZY-SP3", status: "Delivered", placed: "Jun 21", eta: "Delivered Jun 25"),
]

func storeProduct(_ id: String) -> StoreProduct? { storeProducts.first { $0.id == id } }

func money(_ amount: Int) -> String { "$\(amount)" }

struct StoreCartItem { let product: StoreProduct; var qty: Int }

/// Shared in-memory cart for the Zylker store.
final class StoreCart {
    static let shared = StoreCart()
    private(set) var items: [StoreCartItem] = []

    var count: Int { items.reduce(0) { $0 + $1.qty } }
    var total: Int { items.reduce(0) { $0 + $1.product.price * $1.qty } }

    func add(_ product: StoreProduct) {
        if let index = items.firstIndex(where: { $0.product.id == product.id }) { items[index].qty += 1 }
        else { items.append(StoreCartItem(product: product, qty: 1)) }
    }

    func remove(_ id: String) { items.removeAll { $0.product.id == id } }
    func clear() { items.removeAll() }
}

/// Opens a support conversation; `chatID` scopes it to a product/order.
func openStoreChat(_ question: String, chatID: String? = nil) {
    if let chatID {
        // Start a chat scoped to a specific product/order via chatID.
        ZohoSalesIQ.Chat.start(question: question, chatID: chatID) { _, _ in }
    } else {
        // Start a general support chat routed to the Support department.
        ZohoSalesIQ.Chat.start(question: question, department: "Support") { _, _ in }
    }
    Toast.show("Opening chat…", tone: .success)
}
