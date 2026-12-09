//
//  StateView.swift  — UIKit
//  Standardized async content (skeleton / empty / error) for a fetch/list CardView.
//  The UIKit translation of the SwiftUI Sample's StateCard.
//

import UIKit

/// Rows to place inside a `CardView` for the current async state. Precedence:
/// loading → error → empty → `rows()`. Typical use:
///
///     card.clearRows()
///     stateRows(loading: loading, error: error, isEmpty: items.isEmpty,
///               onRetry: { [weak self] in self?.fetch() },
///               emptyIcon: AppIcon.article, emptyTitle: "No articles here",
///               rows: { items.map(self.row) }).forEach { card.addRow($0) }
func stateRows(
    loading: Bool,
    error: String?,
    isEmpty: Bool,
    onRetry: (() -> Void)? = nil,
    skeletonRows: Int = 3,
    emptyIcon: String = AppIcon.search,
    emptyTitle: String = "Nothing here yet",
    emptySubtitle: String? = nil,
    rows: () -> [UIView]
) -> [UIView] {
    if loading {
        return (0..<max(1, skeletonRows)).map { _ in SkeletonRowView() }
    }
    if let error {
        return [StateBlockView(icon: AppIcon.alert, danger: true, title: "Couldn’t load",
                               subtitle: error, actionTitle: onRetry != nil ? "Retry" : nil, onAction: onRetry)]
    }
    if isEmpty {
        return [StateBlockView(icon: emptyIcon, danger: false, title: emptyTitle,
                               subtitle: emptySubtitle, actionTitle: onRetry != nil ? "Refresh" : nil, onAction: onRetry)]
    }
    return rows()
}

/// One shimmering placeholder row: pulsing icon box + two text bars.
final class SkeletonRowView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        let box = bar(width: 34, height: 34, radius: 10)
        let line1 = bar(width: nil, height: 11, radius: 6)
        let line2 = bar(width: nil, height: 9, radius: 6)
        let lines = UIStackView(arrangedSubviews: [line1, line2])
        lines.axis = .vertical
        lines.spacing = 7
        lines.alignment = .leading
        line1.widthAnchor.constraint(equalTo: lines.widthAnchor, multiplier: 0.52).isActive = true
        line2.widthAnchor.constraint(equalTo: lines.widthAnchor, multiplier: 0.78).isActive = true

        let row = UIStackView(arrangedSubviews: [box, lines])
        row.axis = .horizontal
        row.spacing = 12
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: topAnchor, constant: 13),
            row.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -13),
            row.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            row.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
        ])
    }
    required init?(coder: NSCoder) { fatalError() }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard window != nil else { return }
        alpha = 0.45
        UIView.animate(withDuration: 0.7, delay: 0,
                       options: [.repeat, .autoreverse, .allowUserInteraction],
                       animations: { self.alpha = 1 })
    }

    private func bar(width: CGFloat?, height: CGFloat, radius: CGFloat) -> UIView {
        let view = UIView()
        view.backgroundColor = DT.Colors.cardAlt
        view.layer.cornerRadius = radius
        view.translatesAutoresizingMaskIntoConstraints = false
        view.heightAnchor.constraint(equalToConstant: height).isActive = true
        if let width { view.widthAnchor.constraint(equalToConstant: width).isActive = true }
        return view
    }
}

/// Centered icon + title + subtitle (+ optional action) — shared by empty/error.
final class StateBlockView: UIView {
    init(icon: String, danger: Bool, title: String, subtitle: String?, actionTitle: String?, onAction: (() -> Void)?) {
        super.init(frame: .zero)

        let iconBox = UIView()
        iconBox.backgroundColor = danger ? DT.Colors.tintDanger : DT.Colors.cardAlt
        iconBox.layer.cornerRadius = 14
        iconBox.translatesAutoresizingMaskIntoConstraints = false
        let imageView = UIImageView(image: UIImage(systemName: icon))
        imageView.tintColor = danger ? DT.Colors.danger : DT.Colors.textSecondary
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        iconBox.addSubview(imageView)

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        titleLabel.textColor = DT.Colors.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [iconBox, titleLabel])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 4
        stack.setCustomSpacing(12, after: iconBox)
        var lastContent: UIView = titleLabel

        if let subtitle {
            let sub = UILabel()
            sub.text = subtitle
            sub.font = .systemFont(ofSize: 12.5)
            sub.textColor = DT.Colors.textSecondary
            sub.textAlignment = .center
            sub.numberOfLines = 0
            stack.addArrangedSubview(sub)
            lastContent = sub
        }
        if let actionTitle, let onAction {
            let button = DTButton(title: actionTitle, variant: .secondary, onTap: onAction)
            stack.addArrangedSubview(button)
            stack.setCustomSpacing(14, after: lastContent)
            button.widthAnchor.constraint(lessThanOrEqualToConstant: 260).isActive = true
        }

        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            iconBox.widthAnchor.constraint(equalToConstant: 46),
            iconBox.heightAnchor.constraint(equalToConstant: 46),
            imageView.centerXAnchor.constraint(equalTo: iconBox.centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: iconBox.centerYAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 22),
            imageView.heightAnchor.constraint(equalToConstant: 22),
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 30),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -30),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
}
