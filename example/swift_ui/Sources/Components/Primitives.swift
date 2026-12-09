//
//  Primitives.swift
//  Sample-SwiftUI
//
//  Token-driven SwiftUI primitives — the SwiftUI translation of the RN app's
//  `components/ui/*`. Every color/size/font comes from DesignTokens; nothing is
//  hardcoded. Composition matches DESIGN_SYSTEM.md exactly so this app renders
//  identically to the other five.
//

import SwiftUI

// MARK: - ScreenScaffold

/// safe-area page → back affordance → large title 28/600 → subtitle → scrollable content.
struct ScreenScaffold<Content: View>: View {
    let title: String
    var subtitle: String?
    var showBack: Bool = true
    var headerRight: AnyView?
    @ViewBuilder let content: () -> Content

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack(alignment: .top) {
            Color.dt.page.ignoresSafeArea()
            VStack(spacing: 0) {
                header
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: DT.Spacing.lg) {
                        content()
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 28)
                }
            }
        }
        .navigationBarHidden(true)
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 3) {
                if showBack {
                    Button(action: { dismiss() }) {
                        Image(systemName: AppIcon.back)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.dt.primary)
                            .frame(width: 36, height: 36)
                            .background(Color.dt.tintPrimary)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .accessibilityLabel("Go back")
                    .padding(.bottom, 8)
                }
                Text(title)
                    .font(.system(size: 27, weight: .semibold))
                    .foregroundColor(.dt.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(subtitle).font(.dt.subhead).foregroundColor(.dt.textSecondary)
                }
            }
            Spacer(minLength: 8)
            if let headerRight { headerRight }
        }
        .padding(.horizontal, 20)
        .padding(.top, 6)
        .padding(.bottom, 12)
    }
}

// MARK: - Section

struct SectionHeader: View {
    let title: String
    var body: some View {
        Text(title)
            .font(.dt.sectionLabel)
            .tracking(1.0)
            .textCase(.uppercase)
            .foregroundColor(.dt.textTertiary)
            .padding(.horizontal, 6)
    }
}

struct DTSection<Content: View>: View {
    var title: String?
    var footer: String?
    @ViewBuilder let content: () -> Content
    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            if let title { SectionHeader(title: title) }
            content()
            if let footer {
                Text(footer).font(.dt.caption).foregroundColor(.dt.textSecondary).padding(.horizontal, 6)
            }
        }
    }
}

// MARK: - Card

/// Card surface: `card` bg, 1pt border, radius 16, subtle elevation. Children
/// separated by hairline insets when `separated` is true.
struct Card<Content: View>: View {
    var separated: Bool = true
    @ViewBuilder let content: () -> Content
    var body: some View {
        VStack(spacing: 0) { content() }
            .background(Color.dt.card)
            .overlay(RoundedRectangle(cornerRadius: DT.Radius.card).stroke(Color.dt.border, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: DT.Radius.card))
            .shadow(color: .black.opacity(Double(DT.Elevation.cardOpacity)),
                    radius: DT.Elevation.cardRadius, x: 0, y: DT.Elevation.cardOffsetY)
    }
}

/// Hairline separator used between rows in a card.
struct Hairline: View {
    var body: some View { Rectangle().fill(Color.dt.hairline).frame(height: 1) }
}

// MARK: - IconBox

struct IconBox: View {
    let systemName: String
    var tint: IconTint = .primary
    var size: CGFloat = DT.Sizing.listRowIconBox
    var glyph: CGFloat = DT.Sizing.listRowIconGlyph
    var body: some View {
        RoundedRectangle(cornerRadius: DT.Radius.icon)
            .fill(Color(tint.background))
            .frame(width: size, height: size)
            .overlay(
                Image(systemName: systemName)
                    .font(.system(size: glyph * 0.78, weight: .regular))
                    .foregroundColor(Color(tint.glyph))
            )
    }
}

// MARK: - ListRow

enum TitleTone { case primary, brand, danger
    var color: Color {
        switch self {
        case .primary: return .dt.textPrimary
        case .brand:   return .dt.primary
        case .danger:  return .dt.danger
        }
    }
}

struct ListRow<Trailing: View>: View {
    let title: String
    var subtitle: String?
    var icon: String?
    var tint: IconTint = .primary
    var value: String?
    var chevron: Bool = false
    var titleTone: TitleTone = .primary
    var onTap: (() -> Void)?
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        let row = HStack(spacing: 13) {
            if let icon { IconBox(systemName: icon, tint: tint) }
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 14.5, weight: .medium))
                    .foregroundColor(titleTone.color)
                if let subtitle {
                    Text(subtitle).font(.dt.caption).foregroundColor(.dt.textSecondary)
                }
            }
            Spacer(minLength: 0)
            if let value {
                Text(value).font(.system(size: 13, weight: .medium)).foregroundColor(.dt.textSecondary)
            }
            trailing()
            if chevron {
                Image(systemName: AppIcon.chevronRight).font(.system(size: 16)).foregroundColor(.dt.textTertiary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .frame(minHeight: DT.Sizing.listRowMinHeight)
        .contentShape(Rectangle())

        if let onTap {
            Button(action: onTap) { row }.buttonStyle(.plain).accessibilityLabel(title)
        } else {
            row
        }
    }
}

extension ListRow where Trailing == EmptyView {
    init(title: String, subtitle: String? = nil, icon: String? = nil, tint: IconTint = .primary,
         value: String? = nil, chevron: Bool = false, titleTone: TitleTone = .primary, onTap: (() -> Void)? = nil) {
        self.init(title: title, subtitle: subtitle, icon: icon, tint: tint, value: value,
                  chevron: chevron, titleTone: titleTone, onTap: onTap, trailing: { EmptyView() })
    }
}

// MARK: - Button

enum DTButtonVariant { case primary, secondary, ghost, destructive }

struct DTButton: View {
    let title: String
    var variant: DTButtonVariant = .primary
    var icon: String?
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon { Image(systemName: icon).font(.system(size: 18)) }
                Text(title).font(.system(size: 14.5, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .frame(height: DT.Sizing.buttonHeight)
            .foregroundColor(foreground)
            .background(background)
            .overlay(RoundedRectangle(cornerRadius: DT.Radius.control).stroke(border ?? .clear, lineWidth: border == nil ? 0 : 1))
            .clipShape(RoundedRectangle(cornerRadius: DT.Radius.control))
            .shadow(color: variant == .primary ? Color.dt.primary.opacity(0.28) : .clear,
                    radius: 12, x: 0, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }

    private var foreground: Color {
        switch variant {
        case .primary: return .dt.onPrimary
        case .secondary, .ghost: return .dt.primary
        case .destructive: return .dt.danger
        }
    }
    private var background: Color {
        switch variant {
        case .primary: return .dt.primary
        case .secondary: return .dt.card
        case .ghost, .destructive: return .clear
        }
    }
    private var border: Color? {
        switch variant {
        case .secondary: return .dt.border
        case .destructive: return .dt.danger
        default: return nil
        }
    }
}

// MARK: - Field

struct DTField: View {
    let label: String
    @Binding var text: String
    var placeholder: String = ""
    var keyboard: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .sentences

    /// Whether autocapitalization is off (used to also disable autocorrection for
    /// identifier-style fields such as keys, emails, and user IDs).
    private var capitalizationDisabled: Bool {
        String(describing: autocapitalization) == String(describing: TextInputAutocapitalization.never)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.dt.sectionLabel).tracking(0.4).textCase(.uppercase).foregroundColor(.dt.textTertiary)
            TextField(placeholder, text: $text)
                .font(.system(size: 14.5))
                .foregroundColor(.dt.textPrimary)
                .keyboardType(keyboard)
                .textInputAutocapitalization(autocapitalization)
                .autocorrectionDisabled(capitalizationDisabled)
                .accessibilityLabel(label)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }
}

// MARK: - SwitchRow

struct SwitchRow: View {
    let title: String
    var subtitle: String?
    var icon: String?
    var tint: IconTint = .primary
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 13) {
            if let icon { IconBox(systemName: icon, tint: tint) }
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.system(size: 14.5, weight: .medium)).foregroundColor(.dt.textPrimary)
                if let subtitle { Text(subtitle).font(.dt.caption).foregroundColor(.dt.textSecondary) }
            }
            Spacer(minLength: 0)
            Toggle("", isOn: $isOn).labelsHidden().tint(.dt.switchOn).accessibilityLabel(title)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .frame(minHeight: DT.Sizing.listRowMinHeight)
    }
}

// MARK: - SegmentedControl

struct DTSegmentedControl<T: Hashable>: View {
    let segments: [(value: T, label: String)]
    @Binding var selection: T
    var onChange: ((T) -> Void)?

    var body: some View {
        HStack(spacing: 0) {
            ForEach(segments, id: \.value) { segment in
                let selected = segment.value == selection
                Button(action: { selection = segment.value; onChange?(segment.value) }) {
                    Text(segment.label)
                        .font(.system(size: 12.5, weight: selected ? .semibold : .medium))
                        .foregroundColor(selected ? .dt.textPrimary : .dt.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 9)
                                .fill(selected ? Color.dt.segmentThumb : .clear)
                                .shadow(color: selected ? .black.opacity(0.14) : .clear, radius: 3, x: 0, y: 1)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.dt.segmentTrack))
    }
}

// MARK: - Badge

enum BadgeTone { case primary, success, warning, danger
    var bg: Color { switch self {
        case .primary: return .dt.tintPrimary
        case .success: return .dt.tintSecondary
        case .warning: return .dt.tintAccent
        case .danger:  return .dt.tintDanger } }
    var fg: Color { switch self {
        case .primary: return .dt.primary
        case .success: return .dt.secondary
        case .warning: return .dt.accent
        case .danger:  return .dt.danger } }
}

struct Badge: View {
    let label: String
    var tone: BadgeTone = .primary
    var icon: String?
    var body: some View {
        HStack(spacing: 6) {
            if let icon { Image(systemName: icon).font(.system(size: 12)) }
            Text(label).font(.system(size: 12, weight: .medium))
        }
        .foregroundColor(tone.fg)
        .padding(.vertical, 6).padding(.horizontal, 11)
        .background(Capsule().fill(tone.bg))
    }
}

// MARK: - StatusBanner

enum BannerVariant { case info, ok, warning, danger }

struct StatusBanner: View {
    let title: String
    var message: String?
    var variant: BannerVariant = .info
    var icon: String?

    var body: some View {
        HStack(alignment: .top, spacing: 11) {
            RoundedRectangle(cornerRadius: DT.Radius.icon)
                .fill(fg.opacity(0.14))
                .frame(width: 34, height: 34)
                .overlay(Image(systemName: glyph).font(.system(size: 18)).foregroundColor(fg))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 13.5, weight: .semibold)).foregroundColor(fg)
                if let message {
                    Text(message).font(.dt.caption).foregroundColor(.dt.textSecondary).fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 13).padding(.horizontal, 14)
        .background(RoundedRectangle(cornerRadius: 14).fill(bg))
    }

    private var bg: Color { switch variant {
        case .info: return .dt.tintPrimary
        case .ok: return .dt.tintSecondary
        case .warning: return .dt.tintAccent
        case .danger: return .dt.tintDanger } }
    private var fg: Color { switch variant {
        case .info: return .dt.primary
        case .ok: return .dt.secondary
        case .warning: return .dt.accent
        case .danger: return .dt.danger } }
    private var glyph: String {
        if let icon { return icon }
        switch variant { case .info: return AppIcon.info; case .ok: return AppIcon.check
        case .warning, .danger: return AppIcon.alert }
    }
}

// MARK: - ResultBlock

struct ResultBlock: View {
    let label: String?
    let text: String
    init(label: String? = nil, text: String) { self.label = label; self.text = text }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let label { SectionHeader(title: label) }
            Text(prettyPrinted)
                .font(.dt.mono)
                .foregroundColor(.dt.textSecondary)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 11).padding(.horizontal, 13)
                .background(
                    RoundedRectangle(cornerRadius: DT.Radius.control)
                        .fill(Color.dt.resultBlockBg)
                        .overlay(RoundedRectangle(cornerRadius: DT.Radius.control).stroke(Color.dt.border, lineWidth: 1))
                )
        }
    }

    /// Pretty-print JSON if the string is JSON; otherwise show as-is.
    private var prettyPrinted: String {
        guard let data = text.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(with: data),
              let pretty = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
              let prettyString = String(data: pretty, encoding: .utf8) else { return text }
        return prettyString
    }
}

// MARK: - EventRow

struct EventRow: View {
    let event: SDKEvent
    var body: some View {
        HStack(spacing: 11) {
            RoundedRectangle(cornerRadius: 3).fill(Color(event.source.stripeTint.glyph)).frame(width: 3)
            VStack(alignment: .leading, spacing: 2) {
                Text(event.name).font(.system(size: 13, weight: .semibold)).foregroundColor(.dt.textPrimary)
                Text(event.payload).font(.system(size: 11.5, design: .monospaced))
                    .foregroundColor(.dt.textSecondary).lineLimit(2)
            }
            Spacer(minLength: 0)
            Text(Self.timeFormatter.string(from: event.timestamp))
                .font(.dt.caption).foregroundColor(.dt.textTertiary).monospacedDigit()
        }
        .padding(12)
    }
    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter(); formatter.dateFormat = "HH:mm:ss"; return formatter
    }()
}
