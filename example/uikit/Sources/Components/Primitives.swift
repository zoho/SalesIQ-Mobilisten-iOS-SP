//
//  Primitives.swift
//  Sample-UIKit
//
//  Reusable programmatic UIView primitives — the UIKit translation of the design
//  system. Every color/size/font comes from DesignTokens (dynamic UIColor via trait
//  collection), so this app renders identically to the SwiftUI one and the other
//  four. Composition matches DESIGN_SYSTEM.md.
//

import UIKit

// MARK: - Section header

/// Uppercase 11/600 letter-spaced label in textTertiary.
final class SectionHeaderView: UILabel {
    init(_ text: String) {
        super.init(frame: .zero)
        attributedText = NSAttributedString(string: text.uppercased(), attributes: [
            .font: UIFont.systemFont(ofSize: 11, weight: .semibold),
            .foregroundColor: DT.Colors.textTertiary,
            .kern: 1.0,
        ])
        translatesAutoresizingMaskIntoConstraints = false
    }
    required init?(coder: NSCoder) { fatalError() }
}

// MARK: - Card

/// Card surface: `card` bg, 1pt border, radius 16, subtle elevation. Rows are added
/// with `addRow(_:)`; hairline separators are inserted automatically.
final class CardView: UIView {
    private let stack = UIStackView()
    private var rowCount = 0
    private let separated: Bool

    init(separated: Bool = true) {
        self.separated = separated
        super.init(frame: .zero)
        backgroundColor = DT.Colors.card
        layer.cornerRadius = DT.Radius.card
        layer.borderWidth = 1
        layer.borderColor = DT.Colors.border.cgColor
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = DT.Elevation.cardOpacity
        layer.shadowRadius = DT.Elevation.cardRadius
        layer.shadowOffset = CGSize(width: 0, height: DT.Elevation.cardOffsetY)
        translatesAutoresizingMaskIntoConstraints = false

        stack.axis = .vertical
        stack.translatesAutoresizingMaskIntoConstraints = false
        let clip = UIView()
        clip.layer.cornerRadius = DT.Radius.card
        clip.clipsToBounds = true
        clip.translatesAutoresizingMaskIntoConstraints = false
        clip.addSubview(stack)
        addSubview(clip)
        NSLayoutConstraint.activate([
            clip.topAnchor.constraint(equalTo: topAnchor),
            clip.leadingAnchor.constraint(equalTo: leadingAnchor),
            clip.trailingAnchor.constraint(equalTo: trailingAnchor),
            clip.bottomAnchor.constraint(equalTo: bottomAnchor),
            stack.topAnchor.constraint(equalTo: clip.topAnchor),
            stack.leadingAnchor.constraint(equalTo: clip.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: clip.trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: clip.bottomAnchor),
        ])
    }
    required init?(coder: NSCoder) { fatalError() }

    override func traitCollectionDidChange(_ previous: UITraitCollection?) {
        super.traitCollectionDidChange(previous)
        layer.borderColor = DT.Colors.border.cgColor
    }

    @discardableResult
    func addRow(_ view: UIView) -> UIView {
        if separated && rowCount > 0 {
            let hairline = UIView()
            hairline.backgroundColor = DT.Colors.hairline
            hairline.translatesAutoresizingMaskIntoConstraints = false
            hairline.heightAnchor.constraint(equalToConstant: 1).isActive = true
            stack.addArrangedSubview(hairline)
        }
        stack.addArrangedSubview(view)
        rowCount += 1
        return view
    }

    /// Removes every row (and hairline) so the card can be rebuilt after an async load.
    func clearRows() {
        for sub in stack.arrangedSubviews {
            stack.removeArrangedSubview(sub)
            sub.removeFromSuperview()
        }
        rowCount = 0
    }
}

// MARK: - Icon box

/// 34×34 tinted icon box (radius 10) with a colored glyph.
final class IconBoxView: UIView {
    init(_ systemName: String, tint: IconTint) {
        super.init(frame: .zero)
        backgroundColor = tint.background
        layer.cornerRadius = DT.Radius.icon
        translatesAutoresizingMaskIntoConstraints = false
        let imageView = UIImageView(image: UIImage(systemName: systemName))
        imageView.tintColor = tint.glyph
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(imageView)
        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: DT.Sizing.listRowIconBox),
            heightAnchor.constraint(equalToConstant: DT.Sizing.listRowIconBox),
            imageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: centerYAnchor),
            imageView.widthAnchor.constraint(equalToConstant: DT.Sizing.listRowIconGlyph),
            imageView.heightAnchor.constraint(equalToConstant: DT.Sizing.listRowIconGlyph),
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
}

enum TitleTone { case primary, brand, danger
    var color: UIColor {
        switch self {
        case .primary: return DT.Colors.textPrimary
        case .brand:   return DT.Colors.primary
        case .danger:  return DT.Colors.danger
        }
    }
}

// MARK: - ListRow

/// [icon box] + title/subtitle + trailing value/chevron/control. Tappable when a
/// handler is supplied.
final class ListRowView: UIControl {
    private let onTap: (() -> Void)?
    private var valueLabel: UILabel?

    /// Update the trailing value text (e.g. after a cycle action).
    func setValue(_ value: String) { valueLabel?.text = value }

    init(title: String, subtitle: String? = nil, icon: String? = nil, tint: IconTint = .primary,
         value: String? = nil, chevron: Bool = false, titleTone: TitleTone = .primary,
         trailing: UIView? = nil, onTap: (() -> Void)? = nil) {
        self.onTap = onTap
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false

        let hStack = UIStackView()
        hStack.axis = .horizontal
        hStack.alignment = .center
        hStack.spacing = 13
        hStack.isUserInteractionEnabled = false
        hStack.translatesAutoresizingMaskIntoConstraints = false

        if let icon { hStack.addArrangedSubview(IconBoxView(icon, tint: tint)) }

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 14.5, weight: .medium)
        titleLabel.textColor = titleTone.color
        titleLabel.numberOfLines = 0

        let textStack = UIStackView(arrangedSubviews: [titleLabel])
        textStack.axis = .vertical
        textStack.spacing = 1
        if let subtitle {
            let sub = UILabel()
            sub.text = subtitle
            sub.font = .systemFont(ofSize: 12)
            sub.textColor = DT.Colors.textSecondary
            sub.numberOfLines = 0
            textStack.addArrangedSubview(sub)
        }
        hStack.addArrangedSubview(textStack)
        hStack.setContentHuggingPriority(.defaultLow, for: .horizontal)

        let spacer = UIView()
        spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        hStack.addArrangedSubview(spacer)

        if let value {
            let label = UILabel()
            label.text = value
            label.font = .systemFont(ofSize: 13, weight: .medium)
            label.textColor = DT.Colors.textSecondary
            hStack.addArrangedSubview(label)
            valueLabel = label
        }
        if let trailing { hStack.addArrangedSubview(trailing) }
        if chevron {
            let chev = UIImageView(image: UIImage(systemName: AppIcon.chevronRight))
            chev.tintColor = DT.Colors.textTertiary
            chev.contentMode = .scaleAspectFit
            chev.setContentHuggingPriority(.required, for: .horizontal)
            hStack.addArrangedSubview(chev)
        }

        addSubview(hStack)
        NSLayoutConstraint.activate([
            hStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            hStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            hStack.topAnchor.constraint(equalTo: topAnchor, constant: 13),
            hStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -13),
            heightAnchor.constraint(greaterThanOrEqualToConstant: DT.Sizing.listRowMinHeight),
        ])

        if onTap != nil {
            addTarget(self, action: #selector(tapped), for: .touchUpInside)
            accessibilityTraits = .button
            accessibilityLabel = title
        }
    }
    required init?(coder: NSCoder) { fatalError() }

    @objc private func tapped() {
        onTap?()
        UIView.animate(withDuration: 0.08, animations: { self.backgroundColor = DT.Colors.cardAlt }) { _ in
            UIView.animate(withDuration: 0.15) { self.backgroundColor = .clear }
        }
    }
}

// MARK: - Button

enum DTButtonVariant { case primary, secondary, ghost, destructive }

final class DTButton: UIButton {
    private let onTap: () -> Void

    init(title: String, variant: DTButtonVariant = .primary, icon: String? = nil, onTap: @escaping () -> Void) {
        self.onTap = onTap
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        var config = UIButton.Configuration.plain()
        config.title = title
        config.attributedTitle = AttributedString(title, attributes: AttributeContainer([
            .font: UIFont.systemFont(ofSize: 14.5, weight: .semibold)
        ]))
        if let icon { config.image = UIImage(systemName: icon); config.imagePadding = 8 }
        config.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 12, bottom: 0, trailing: 12)
        configuration = config

        heightAnchor.constraint(equalToConstant: DT.Sizing.buttonHeight).isActive = true
        layer.cornerRadius = DT.Radius.control
        layer.masksToBounds = false

        switch variant {
        case .primary:
            backgroundColor = DT.Colors.primary
            tintColor = DT.Colors.onPrimary
            setTitleColor(DT.Colors.onPrimary, for: .normal)
            configuration?.baseForegroundColor = DT.Colors.onPrimary
            layer.shadowColor = DT.Colors.primary.cgColor
            layer.shadowOpacity = 0.28
            layer.shadowRadius = 12
            layer.shadowOffset = CGSize(width: 0, height: 4)
        case .secondary:
            backgroundColor = DT.Colors.card
            layer.borderWidth = 1
            layer.borderColor = DT.Colors.border.cgColor
            configuration?.baseForegroundColor = DT.Colors.primary
        case .ghost:
            backgroundColor = .clear
            configuration?.baseForegroundColor = DT.Colors.primary
        case .destructive:
            backgroundColor = .clear
            layer.borderWidth = 1
            layer.borderColor = DT.Colors.danger.cgColor
            configuration?.baseForegroundColor = DT.Colors.danger
        }
        addAction(UIAction { [weak self] _ in self?.onTap() }, for: .touchUpInside)
    }
    required init?(coder: NSCoder) { fatalError() }
}

// MARK: - Field

/// Label 11/600 uppercase → value 14.5 input.
final class FieldView: UIView {
    let textField = UITextField()

    init(label: String, text: String = "", placeholder: String? = nil,
         keyboard: UIKeyboardType = .default, autocapitalization: UITextAutocapitalizationType = .sentences) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false

        let labelView = UILabel()
        labelView.attributedText = NSAttributedString(string: label.uppercased(), attributes: [
            .font: UIFont.systemFont(ofSize: 11, weight: .semibold),
            .foregroundColor: DT.Colors.textTertiary, .kern: 0.4,
        ])

        textField.text = text
        textField.placeholder = placeholder
        textField.font = .systemFont(ofSize: 14.5)
        textField.textColor = DT.Colors.textPrimary
        textField.keyboardType = keyboard
        textField.autocapitalizationType = autocapitalization
        textField.autocorrectionType = autocapitalization == .none ? .no : .default
        textField.accessibilityLabel = label

        let stack = UIStackView(arrangedSubviews: [labelView, textField])
        stack.axis = .vertical
        stack.spacing = 4
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 10),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -10),
        ])
    }
    required init?(coder: NSCoder) { fatalError() }

    var value: String { textField.text ?? "" }
}

// MARK: - SwitchRow

final class SwitchRowView: UIView {
    let toggle = UISwitch()
    private let onChange: (Bool) -> Void

    init(title: String, subtitle: String? = nil, icon: String? = nil, tint: IconTint = .primary,
         isOn: Bool, onChange: @escaping (Bool) -> Void) {
        self.onChange = onChange
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false

        let hStack = UIStackView()
        hStack.axis = .horizontal
        hStack.alignment = .center
        hStack.spacing = 13
        hStack.translatesAutoresizingMaskIntoConstraints = false
        if let icon { hStack.addArrangedSubview(IconBoxView(icon, tint: tint)) }

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 14.5, weight: .medium)
        titleLabel.textColor = DT.Colors.textPrimary
        titleLabel.numberOfLines = 0
        let textStack = UIStackView(arrangedSubviews: [titleLabel])
        textStack.axis = .vertical
        textStack.spacing = 1
        if let subtitle {
            let sub = UILabel()
            sub.text = subtitle
            sub.font = .systemFont(ofSize: 12)
            sub.textColor = DT.Colors.textSecondary
            sub.numberOfLines = 0
            textStack.addArrangedSubview(sub)
        }
        hStack.addArrangedSubview(textStack)
        let spacer = UIView(); spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        hStack.addArrangedSubview(spacer)

        toggle.isOn = isOn
        toggle.onTintColor = DT.Colors.switchOn
        toggle.accessibilityLabel = title
        toggle.addAction(UIAction { [weak self] _ in self?.onChange(self?.toggle.isOn ?? false) }, for: .valueChanged)
        hStack.addArrangedSubview(toggle)

        addSubview(hStack)
        NSLayoutConstraint.activate([
            hStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            hStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            hStack.topAnchor.constraint(equalTo: topAnchor, constant: 13),
            hStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -13),
            heightAnchor.constraint(greaterThanOrEqualToConstant: DT.Sizing.listRowMinHeight),
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
}

// MARK: - SegmentedControl

/// Token-styled segmented control (track radius 12, selected thumb radius 9).
final class DTSegmentedControl: UIView {
    private let onChange: (Int) -> Void
    private var buttons: [UIButton] = []
    private(set) var selectedIndex: Int
    private let thumb = UIView()
    private let stack = UIStackView()

    init(items: [String], selected: Int = 0, onChange: @escaping (Int) -> Void) {
        self.onChange = onChange
        self.selectedIndex = selected
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = DT.Colors.segmentTrack
        layer.cornerRadius = 12

        thumb.backgroundColor = DT.Colors.segmentThumb
        thumb.layer.cornerRadius = 9
        thumb.layer.shadowColor = UIColor.black.cgColor
        thumb.layer.shadowOpacity = 0.14
        thumb.layer.shadowRadius = 3
        thumb.layer.shadowOffset = CGSize(width: 0, height: 1)
        addSubview(thumb)

        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 3),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -3),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 3),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -3),
        ])

        for (i, title) in items.enumerated() {
            let button = UIButton(type: .system)
            button.setTitle(title, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 12.5, weight: .medium)
            button.addAction(UIAction { [weak self] _ in self?.select(i, animated: true, notify: true) }, for: .touchUpInside)
            buttons.append(button)
            stack.addArrangedSubview(button)
        }
        updateColors()
    }
    required init?(coder: NSCoder) { fatalError() }

    override func layoutSubviews() {
        super.layoutSubviews()
        positionThumb(animated: false)
    }

    func select(_ index: Int, animated: Bool, notify: Bool) {
        selectedIndex = index
        positionThumb(animated: animated)
        updateColors()
        if notify { onChange(index) }
    }

    private func positionThumb(animated: Bool) {
        guard !buttons.isEmpty else { return }
        let segmentWidth = (bounds.width - 6) / CGFloat(buttons.count)
        let frame = CGRect(x: 3 + segmentWidth * CGFloat(selectedIndex), y: 3, width: segmentWidth, height: bounds.height - 6)
        if animated {
            UIView.animate(withDuration: 0.2) { self.thumb.frame = frame }
        } else {
            thumb.frame = frame
        }
    }

    private func updateColors() {
        for (i, button) in buttons.enumerated() {
            let selected = i == selectedIndex
            button.setTitleColor(selected ? DT.Colors.textPrimary : DT.Colors.textSecondary, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 12.5, weight: selected ? .semibold : .medium)
        }
    }
}

// MARK: - Badge

enum BadgeTone { case primary, success, warning, danger
    var bg: UIColor { switch self {
        case .primary: return DT.Colors.tintPrimary
        case .success: return DT.Colors.tintSecondary
        case .warning: return DT.Colors.tintAccent
        case .danger:  return DT.Colors.tintDanger } }
    var fg: UIColor { switch self {
        case .primary: return DT.Colors.primary
        case .success: return DT.Colors.secondary
        case .warning: return DT.Colors.accent
        case .danger:  return DT.Colors.danger } }
}

final class BadgeView: UIView {
    init(_ label: String, tone: BadgeTone = .primary, icon: String? = nil) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = tone.bg
        layer.cornerRadius = 12

        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 6
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        if let icon {
            let imageView = UIImageView(image: UIImage(systemName: icon))
            imageView.tintColor = tone.fg
            imageView.contentMode = .scaleAspectFit
            imageView.widthAnchor.constraint(equalToConstant: 12).isActive = true
            imageView.heightAnchor.constraint(equalToConstant: 12).isActive = true
            stack.addArrangedSubview(imageView)
        }
        let labelView = UILabel()
        labelView.text = label
        labelView.font = .systemFont(ofSize: 12, weight: .medium)
        labelView.textColor = tone.fg
        stack.addArrangedSubview(labelView)
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 6),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -6),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 11),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -11),
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
}

// MARK: - StatusBanner

enum BannerVariant { case info, ok, warning, danger }

final class StatusBannerView: UIView {
    init(title: String, message: String? = nil, variant: BannerVariant = .info, icon: String? = nil) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false

        let (bg, fg, glyph): (UIColor, UIColor, String) = {
            switch variant {
            case .info:    return (DT.Colors.tintPrimary, DT.Colors.primary, icon ?? AppIcon.info)
            case .ok:      return (DT.Colors.tintSecondary, DT.Colors.secondary, icon ?? AppIcon.check)
            case .warning: return (DT.Colors.tintAccent, DT.Colors.accent, icon ?? AppIcon.alert)
            case .danger:  return (DT.Colors.tintDanger, DT.Colors.danger, icon ?? AppIcon.alert)
            }
        }()
        backgroundColor = bg
        layer.cornerRadius = 14

        let iconBox = UIView()
        iconBox.backgroundColor = fg.withAlphaComponent(0.14)
        iconBox.layer.cornerRadius = DT.Radius.icon
        iconBox.translatesAutoresizingMaskIntoConstraints = false
        let imageView = UIImageView(image: UIImage(systemName: glyph))
        imageView.tintColor = fg
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        iconBox.addSubview(imageView)

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 13.5, weight: .semibold)
        titleLabel.textColor = fg
        titleLabel.numberOfLines = 0
        let textStack = UIStackView(arrangedSubviews: [titleLabel])
        textStack.axis = .vertical
        textStack.spacing = 2
        if let message {
            let body = UILabel()
            body.text = message
            body.font = .systemFont(ofSize: 12)
            body.textColor = DT.Colors.textSecondary
            body.numberOfLines = 0
            textStack.addArrangedSubview(body)
        }

        let hStack = UIStackView(arrangedSubviews: [iconBox, textStack])
        hStack.axis = .horizontal
        hStack.alignment = .top
        hStack.spacing = 11
        hStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(hStack)
        NSLayoutConstraint.activate([
            iconBox.widthAnchor.constraint(equalToConstant: 34),
            iconBox.heightAnchor.constraint(equalToConstant: 34),
            imageView.centerXAnchor.constraint(equalTo: iconBox.centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: iconBox.centerYAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 18),
            imageView.heightAnchor.constraint(equalToConstant: 18),
            hStack.topAnchor.constraint(equalTo: topAnchor, constant: 13),
            hStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -13),
            hStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            hStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
}

// MARK: - ResultBlock

final class ResultBlockView: UIView {
    private let label = UILabel()
    private let valueLabel = UILabel()

    init(label: String? = nil, text: String = "") {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false

        if let label {
            let header = SectionHeaderView(label)
            stack.addArrangedSubview(header)
        }
        let box = UIView()
        box.backgroundColor = DT.Colors.resultBlockBg
        box.layer.cornerRadius = DT.Radius.control
        box.layer.borderWidth = 1
        box.layer.borderColor = DT.Colors.border.cgColor
        box.translatesAutoresizingMaskIntoConstraints = false

        valueLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        valueLabel.textColor = DT.Colors.textSecondary
        valueLabel.numberOfLines = 0
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        box.addSubview(valueLabel)
        NSLayoutConstraint.activate([
            valueLabel.topAnchor.constraint(equalTo: box.topAnchor, constant: 11),
            valueLabel.bottomAnchor.constraint(equalTo: box.bottomAnchor, constant: -11),
            valueLabel.leadingAnchor.constraint(equalTo: box.leadingAnchor, constant: 13),
            valueLabel.trailingAnchor.constraint(equalTo: box.trailingAnchor, constant: -13),
        ])
        stack.addArrangedSubview(box)
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
        ])
        setText(text)
    }
    required init?(coder: NSCoder) { fatalError() }

    func setText(_ text: String) { valueLabel.text = Self.pretty(text) }

    private static func pretty(_ text: String) -> String {
        guard let data = text.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(with: data),
              let prettyData = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
              let prettyString = String(data: prettyData, encoding: .utf8) else { return text }
        return prettyString
    }
}
