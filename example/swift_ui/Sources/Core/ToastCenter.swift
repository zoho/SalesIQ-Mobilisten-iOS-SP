//
//  ToastCenter.swift
//  Sample-SwiftUI
//
//  Bottom toast surfaced after every SDK action resolves — success or error, never
//  silent. Mirrors RN's `components/ui/Toast.tsx` + `showToast`.
//

import SwiftUI
import Combine

enum ToastTone {
    case `default`, success, danger

    var icon: String {
        switch self {
        case .default: return AppIcon.info
        case .success: return AppIcon.check
        case .danger:  return AppIcon.alert
        }
    }
    var color: Color {
        switch self {
        case .default: return .dt.textPrimary
        case .success: return .dt.secondary
        case .danger:  return .dt.danger
        }
    }
}

struct ToastMessage: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let tone: ToastTone
    static func == (lhs: ToastMessage, rhs: ToastMessage) -> Bool { lhs.id == rhs.id }
}

/// Global toast dispatcher. Call `ToastCenter.shared.show(...)` from anywhere.
final class ToastCenter: ObservableObject {
    static let shared = ToastCenter()
    @Published var current: ToastMessage?
    private var dismissWork: DispatchWorkItem?
    private init() {}

    func show(_ text: String, tone: ToastTone = .default) {
        DispatchQueue.main.async {
            self.dismissWork?.cancel()
            withAnimation(.easeOut(duration: 0.18)) { self.current = ToastMessage(text: text, tone: tone) }
            let work = DispatchWorkItem { withAnimation(.easeIn(duration: 0.22)) { self.current = nil } }
            self.dismissWork = work
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5, execute: work)
        }
    }
}

/// Overlay host — mount once near the root.
struct ToastHost: ViewModifier {
    @ObservedObject private var center = ToastCenter.shared

    func body(content: Content) -> some View {
        content.overlay(alignment: .bottom) {
            if let toast = center.current {
                HStack(spacing: 10) {
                    Image(systemName: toast.tone.icon)
                        .font(.system(size: 18))
                        .foregroundColor(toast.tone.color)
                    Text(toast.text)
                        .font(.dt.body)
                        .foregroundColor(.dt.textPrimary)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 14)
                .background(
                    RoundedRectangle(cornerRadius: DT.Radius.control)
                        .fill(Color.dt.card)
                        .overlay(RoundedRectangle(cornerRadius: DT.Radius.control).stroke(Color.dt.border, lineWidth: 1))
                )
                .shadow(color: .black.opacity(0.16), radius: 12, x: 0, y: 6)
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }
}

extension View {
    func toastHost() -> some View { modifier(ToastHost()) }
}
