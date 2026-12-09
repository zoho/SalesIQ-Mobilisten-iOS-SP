//
//  DesignTokens.swift
//  Mobilisten unified sample apps (SwiftUI + UIKit)
//
//  SINGLE SOURCE OF TRUTH — generated from the canonical
//  `react_native_zohosalesiq_mobilisten/example/design/design-tokens.json` (v1.0.0,
//  approved via reference mockups v2.1). No screen may hardcode a color, size, or
//  font value: everything comes from here. Light + dark are pairs and resolve
//  dynamically against the active trait collection, so a single token drives both
//  UIKit (`UIColor`) and SwiftUI (`Color`).
//
//  Shared verbatim between Sample-SwiftUI and Sample-UIKit so both render identically.
//

import UIKit
import SwiftUI

// MARK: - Dynamic color factory

/// Builds a `UIColor` that resolves to `light` in light mode and `dark` in dark mode.
/// This is the ONLY place appearance-dependent color is produced.
private func dynamicColor(_ light: UInt32, _ dark: UInt32) -> UIColor {
    UIColor { trait in
        trait.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light)
    }
}

extension UIColor {
    /// Hex in 0xRRGGBB form.
    fileprivate convenience init(hex: UInt32) {
        let red = CGFloat((hex >> 16) & 0xFF) / 255.0
        let green = CGFloat((hex >> 8) & 0xFF) / 255.0
        let blue = CGFloat(hex & 0xFF) / 255.0
        self.init(red: red, green: green, blue: blue, alpha: 1.0)
    }
}

// MARK: - Colors (UIKit)

/// Token colors as dynamic `UIColor`s. Names match `design-tokens.json` exactly.
public enum DT {

    public enum Colors {
        public static let primary        = dynamicColor(0x2E63F6, 0x5A86FF)
        public static let onPrimary      = dynamicColor(0xFFFFFF, 0xFFFFFF)
        public static let secondary      = dynamicColor(0x12A06E, 0x35C79A)
        public static let accent         = dynamicColor(0xD8722F, 0xF0955A)
        public static let danger         = dynamicColor(0xE24B4A, 0xF0706F)
        public static let success        = dynamicColor(0x12A06E, 0x35C79A)
        public static let warning        = dynamicColor(0xD8722F, 0xF0955A)

        public static let page           = dynamicColor(0xFBFBFD, 0x0B1220)
        public static let card           = dynamicColor(0xFFFFFF, 0x151B2B)
        public static let cardAlt        = dynamicColor(0xF6F7F9, 0x1B2233)
        public static let border         = dynamicColor(0xECEEF2, 0x232B3E)
        public static let borderSubtle   = dynamicColor(0xF1F2F5, 0x1E2536)
        public static let hairline       = dynamicColor(0xEFF1F5, 0x1E2537)

        public static let textPrimary    = dynamicColor(0x0B1220, 0xF4F6FA)
        public static let textSecondary  = dynamicColor(0x6E7683, 0xA0A8B8)
        public static let textTertiary   = dynamicColor(0x9098A3, 0x6E7788)

        public static let tintPrimary    = dynamicColor(0xEAF0FF, 0x17233F)
        public static let tintSecondary  = dynamicColor(0xE7F7F0, 0x123027)
        public static let tintAccent     = dynamicColor(0xFBEFE6, 0x33251A)
        public static let tintDanger     = dynamicColor(0xFCEBEB, 0x3A1D1D)

        public static let segmentTrack   = dynamicColor(0xEFF1F5, 0x1B2233)
        public static let segmentThumb   = dynamicColor(0xFFFFFF, 0x2B344B)
        public static let switchOn       = dynamicColor(0x12A06E, 0x35C79A)
        public static let switchOff      = dynamicColor(0xECEEF2, 0x232B3E)
        public static let resultBlockBg  = dynamicColor(0xF6F7F9, 0x1B2233)
    }

    // MARK: - Typography

    /// Two weights only — regular (400) and medium/semibold (600) — per the design system.
    public enum Typography {
        public struct Style {
            public let size: CGFloat
            public let weight: UIFont.Weight
            public let tracking: CGFloat
            public let uppercase: Bool
            public init(_ size: CGFloat, _ weight: UIFont.Weight, _ tracking: CGFloat = 0, uppercase: Bool = false) {
                self.size = size; self.weight = weight; self.tracking = tracking; self.uppercase = uppercase
            }
            /// System font for this style (Dynamic Type friendly via scaledValue helpers below).
            public var uiFont: UIFont { UIFont.systemFont(ofSize: size, weight: weight) }
        }

        public static let largeTitle   = Style(28, .semibold, -0.6)
        public static let title        = Style(20, .semibold, -0.3)
        public static let headline     = Style(16, .semibold, 0)
        public static let body         = Style(15, .regular, 0)
        public static let subhead      = Style(13, .regular, 0)
        public static let caption      = Style(12, .regular, 0)
        public static let sectionLabel = Style(11, .semibold, 1.0, uppercase: true)
        public static let mono         = Style(12, .regular, 0)

        public static func mono(_ size: CGFloat = 12) -> UIFont {
            UIFont.monospacedSystemFont(ofSize: size, weight: .regular)
        }
    }

    // MARK: - Spacing / radius / sizing / elevation

    public enum Spacing {
        public static let xs: CGFloat = 4
        public static let sm: CGFloat = 8
        public static let md: CGFloat = 12
        public static let lg: CGFloat = 16
        public static let xl: CGFloat = 20
        public static let xxl: CGFloat = 24
        public static let xxxl: CGFloat = 32
    }

    public enum Radius {
        public static let control: CGFloat = 13
        public static let card: CGFloat = 16
        public static let icon: CGFloat = 10
        public static let input: CGFloat = 12
        public static let pill: CGFloat = 100
    }

    public enum Sizing {
        public static let minTouchTarget: CGFloat = 44
        public static let listRowIconBox: CGFloat = 34
        public static let listRowIconGlyph: CGFloat = 19
        public static let listRowMinHeight: CGFloat = 52
        public static let buttonHeight: CGFloat = 48
        public static let switchWidth: CGFloat = 44
        public static let switchHeight: CGFloat = 27
    }

    public enum Elevation {
        public static let cardOpacity: Float = 0.05
        public static let cardRadius: CGFloat = 2
        public static let cardOffsetY: CGFloat = 1
        public static let buttonOpacity: Float = 0.28
        public static let buttonRadius: CGFloat = 12
        public static let buttonOffsetY: CGFloat = 4
    }
}

// MARK: - SwiftUI bridge

/// SwiftUI `Color` accessors backed by the same dynamic `UIColor`s, so SwiftUI and
/// UIKit are pixel-identical. Usage: `Color.dt.primary`, `Font.dt.largeTitle`, etc.
public extension Color {
    struct DTColors {
        public var primary:       Color { Color(DT.Colors.primary) }
        public var onPrimary:     Color { Color(DT.Colors.onPrimary) }
        public var secondary:     Color { Color(DT.Colors.secondary) }
        public var accent:        Color { Color(DT.Colors.accent) }
        public var danger:        Color { Color(DT.Colors.danger) }
        public var success:       Color { Color(DT.Colors.success) }
        public var warning:       Color { Color(DT.Colors.warning) }
        public var page:          Color { Color(DT.Colors.page) }
        public var card:          Color { Color(DT.Colors.card) }
        public var cardAlt:       Color { Color(DT.Colors.cardAlt) }
        public var border:        Color { Color(DT.Colors.border) }
        public var borderSubtle:  Color { Color(DT.Colors.borderSubtle) }
        public var hairline:      Color { Color(DT.Colors.hairline) }
        public var textPrimary:   Color { Color(DT.Colors.textPrimary) }
        public var textSecondary: Color { Color(DT.Colors.textSecondary) }
        public var textTertiary:  Color { Color(DT.Colors.textTertiary) }
        public var tintPrimary:   Color { Color(DT.Colors.tintPrimary) }
        public var tintSecondary: Color { Color(DT.Colors.tintSecondary) }
        public var tintAccent:    Color { Color(DT.Colors.tintAccent) }
        public var tintDanger:    Color { Color(DT.Colors.tintDanger) }
        public var segmentTrack:  Color { Color(DT.Colors.segmentTrack) }
        public var segmentThumb:  Color { Color(DT.Colors.segmentThumb) }
        public var switchOn:      Color { Color(DT.Colors.switchOn) }
        public var switchOff:     Color { Color(DT.Colors.switchOff) }
        public var resultBlockBg: Color { Color(DT.Colors.resultBlockBg) }
    }
    static let dt = DTColors()
}

/// SwiftUI fonts from the token type scale. Two weights only.
public extension Font {
    struct DTFonts {
        private func font(_ style: DT.Typography.Style) -> Font {
            .system(size: style.size, weight: style.weight == .semibold ? .semibold : .regular)
        }
        public var largeTitle: Font { font(DT.Typography.largeTitle) }
        public var title:       Font { font(DT.Typography.title) }
        public var headline:    Font { font(DT.Typography.headline) }
        public var body:        Font { font(DT.Typography.body) }
        public var subhead:     Font { font(DT.Typography.subhead) }
        public var caption:     Font { font(DT.Typography.caption) }
        public var sectionLabel: Font { font(DT.Typography.sectionLabel) }
        public var mono:        Font { .system(size: DT.Typography.mono.size, weight: .regular, design: .monospaced) }
    }
    static let dt = DTFonts()
}

// MARK: - Icon vocabulary (SF Symbols)

/// One icon vocabulary across all sample apps (DESIGN_SYSTEM rule 4), mapped onto
/// SF Symbols. Same semantic names as the RN app's `AppIcons`.
public enum AppIcon {
    public static let chat            = "message"
    public static let calls           = "phone"
    public static let launcher        = "target"
    public static let visitor         = "person"
    public static let knowledgeBase   = "book"
    public static let homepage        = "square.grid.2x2"
    public static let help            = "questionmark.circle"
    public static let core            = "bolt"
    public static let notifications   = "bell"
    public static let events          = "waveform.path.ecg"
    public static let settings        = "gearshape"
    public static let logs            = "doc.text"
    public static let globe           = "globe"
    public static let key             = "key"
    public static let search          = "magnifyingglass"
    public static let check           = "checkmark"
    public static let close           = "xmark"
    public static let chevronRight    = "chevron.right"
    public static let back            = "chevron.left"
    public static let plus            = "plus"
    public static let article         = "doc.text"
    public static let info            = "info.circle"
    public static let alert           = "exclamationmark.triangle"
    // v3 additions
    public static let link            = "link"
    public static let clock           = "clock"
    public static let shield          = "checkmark.shield"
    public static let refresh         = "arrow.triangle.2.circlepath"
    public static let history         = "clock.arrow.circlepath"
    public static let list            = "line.3.horizontal"
    public static let grid            = "square.grid.2x2"
    public static let doc             = "doc.text"
    public static let theme           = "sun.max"
    public static let bolt            = "bolt"
}

/// Tints available for the 34×34 list-row icon box.
public enum IconTint {
    case primary, secondary, accent, danger

    public var background: UIColor {
        switch self {
        case .primary:   return DT.Colors.tintPrimary
        case .secondary: return DT.Colors.tintSecondary
        case .accent:    return DT.Colors.tintAccent
        case .danger:    return DT.Colors.tintDanger
        }
    }
    public var glyph: UIColor {
        switch self {
        case .primary:   return DT.Colors.primary
        case .secondary: return DT.Colors.secondary
        case .accent:    return DT.Colors.accent
        case .danger:    return DT.Colors.danger
        }
    }
}
