//
//  Toast.swift
//  Sample-UIKit
//
//  Bottom toast surfaced after every SDK action — success or error, never silent.
//  Presented in the active key window so any VC can call `Toast.show(...)`.
//

import UIKit

enum ToastTone {
    case `default`, success, danger
    var icon: String {
        switch self {
        case .default: return AppIcon.info
        case .success: return AppIcon.check
        case .danger:  return AppIcon.alert
        }
    }
    var color: UIColor {
        switch self {
        case .default: return DT.Colors.textPrimary
        case .success: return DT.Colors.secondary
        case .danger:  return DT.Colors.danger
        }
    }
}

enum Toast {
    private static var current: UIView?
    private static var dismissWork: DispatchWorkItem?

    static func show(_ text: String, tone: ToastTone = .default) {
        DispatchQueue.main.async {
            guard let window = activeWindow() else { return }
            dismissWork?.cancel()
            current?.removeFromSuperview()

            let container = UIView()
            container.translatesAutoresizingMaskIntoConstraints = false
            container.backgroundColor = DT.Colors.card
            container.layer.cornerRadius = DT.Radius.control
            container.layer.borderWidth = 1
            container.layer.borderColor = DT.Colors.border.cgColor
            container.layer.shadowColor = UIColor.black.cgColor
            container.layer.shadowOpacity = 0.16
            container.layer.shadowRadius = 12
            container.layer.shadowOffset = CGSize(width: 0, height: 6)

            let icon = UIImageView(image: UIImage(systemName: tone.icon))
            icon.tintColor = tone.color
            icon.contentMode = .scaleAspectFit
            icon.translatesAutoresizingMaskIntoConstraints = false

            let label = UILabel()
            label.text = text
            label.font = .systemFont(ofSize: 14)
            label.textColor = DT.Colors.textPrimary
            label.numberOfLines = 2
            label.translatesAutoresizingMaskIntoConstraints = false

            let stack = UIStackView(arrangedSubviews: [icon, label])
            stack.axis = .horizontal
            stack.spacing = 10
            stack.alignment = .center
            stack.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview(stack)
            window.addSubview(container)

            NSLayoutConstraint.activate([
                icon.widthAnchor.constraint(equalToConstant: 18),
                icon.heightAnchor.constraint(equalToConstant: 18),
                stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 14),
                stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -14),
                stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 12),
                stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12),
                container.leadingAnchor.constraint(equalTo: window.leadingAnchor, constant: 16),
                container.trailingAnchor.constraint(equalTo: window.trailingAnchor, constant: -16),
                container.bottomAnchor.constraint(equalTo: window.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            ])

            container.alpha = 0
            container.transform = CGAffineTransform(translationX: 0, y: 12)
            UIView.animate(withDuration: 0.18) {
                container.alpha = 1
                container.transform = .identity
            }
            current = container

            let work = DispatchWorkItem {
                UIView.animate(withDuration: 0.22, animations: { container.alpha = 0 }) { _ in
                    container.removeFromSuperview()
                }
            }
            dismissWork = work
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5, execute: work)
        }
    }

    private static func activeWindow() -> UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow } ??
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }.first
    }
}
