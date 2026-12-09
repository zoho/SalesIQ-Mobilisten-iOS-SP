//
//  StateView.swift
//  Sample-SwiftUI
//
//  Standardized async content for a fetch/list surface — the SwiftUI translation
//  of the RN app's StateView. Precedence: loading → error → empty → content.
//

import SwiftUI

/// Wraps a list [Card] with skeleton / empty / error states. Use in place of a
/// hand-rolled `if loading … else if error … else if empty … else` block.
struct StateCard<Content: View>: View {
    let loading: Bool
    let error: String?
    let isEmpty: Bool
    var onRetry: (() -> Void)?
    var skeletonRows: Int = 3
    var emptyIcon: String = AppIcon.search
    var emptyTitle: String = "Nothing here yet"
    var emptySubtitle: String?
    @ViewBuilder var content: () -> Content

    var body: some View {
        if loading {
            Card {
                ForEach(0..<skeletonRows, id: \.self) { i in
                    if i > 0 { Hairline() }
                    SkeletonRow()
                }
            }
        } else if let error {
            Card {
                StateBlock(icon: AppIcon.alert, danger: true, title: "Couldn’t load",
                           subtitle: error, actionTitle: onRetry != nil ? "Retry" : nil, action: onRetry)
            }
        } else if isEmpty {
            Card {
                StateBlock(icon: emptyIcon, danger: false, title: emptyTitle,
                           subtitle: emptySubtitle, actionTitle: onRetry != nil ? "Refresh" : nil, action: onRetry)
            }
        } else {
            Card { content() }
        }
    }
}

/// One shimmering placeholder row: pulsing icon box + two text bars.
private struct SkeletonRow: View {
    @State private var lit = false

    var body: some View {
        HStack(spacing: 12) {
            bar(width: 34, height: 34, radius: 10)
            GeometryReader { geo in
                VStack(alignment: .leading, spacing: 7) {
                    bar(width: geo.size.width * 0.52, height: 11, radius: 6)
                    bar(width: geo.size.width * 0.78, height: 9, radius: 6)
                }
            }
            .frame(height: 27)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .opacity(lit ? 1 : 0.45)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) { lit = true }
        }
    }

    private func bar(width: CGFloat, height: CGFloat, radius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: radius).fill(Color.dt.cardAlt).frame(width: width, height: height)
    }
}

/// Centered icon + title + subtitle (+ optional action) — shared by empty/error.
private struct StateBlock: View {
    let icon: String
    let danger: Bool
    let title: String
    let subtitle: String?
    let actionTitle: String?
    let action: (() -> Void)?

    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(danger ? Color.dt.tintDanger : Color.dt.cardAlt)
                    .frame(width: 46, height: 46)
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(danger ? .dt.danger : .dt.textSecondary)
            }
            .padding(.bottom, 8)
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.dt.textPrimary)
                .multilineTextAlignment(.center)
            if let subtitle {
                Text(subtitle)
                    .font(.dt.caption)
                    .foregroundColor(.dt.textSecondary)
                    .multilineTextAlignment(.center)
            }
            if let actionTitle, let action {
                DTButton(title: actionTitle, variant: .secondary, action: action)
                    .padding(.top, 10)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
        .padding(.vertical, 30)
    }
}
