//
//  ScaffoldViewController.swift
//  Sample-UIKit
//
//  Base VC: page background → large title 28/600 → subtitle → scrollable content with
//  16pt horizontal padding and 16pt gaps between sections. The navigation bar stays
//  hidden — each screen renders its own header, matching the design system scaffold.
//

import UIKit
import Mobilisten

class ScaffoldViewController: UIViewController {

    private let scaffoldTitle: String
    private let scaffoldSubtitle: String?
    private let headerAccessory: UIView?

    /// Human-readable page title reported to SalesIQ on `viewDidAppear`, so the operator
    /// console can follow the visitor's in-app navigation path. Defaults to the screen's
    /// displayed title; a subclass can override before the view appears when the tracked
    /// name should differ from what is shown.
    lazy var pageTitle: String = scaffoldTitle

    /// Vertical stack the subclass fills via `add(_:)` / `addSection(...)`.
    let contentStack = UIStackView()

    init(title: String, subtitle: String? = nil, headerAccessory: UIView? = nil) {
        self.scaffoldTitle = title
        self.scaffoldSubtitle = subtitle
        self.headerAccessory = headerAccessory
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = DT.Colors.page
        navigationController?.setNavigationBarHidden(true, animated: false)
        buildHeaderAndScroll()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Report the current screen to SalesIQ (shows in the operator console),
        // tracking the visitor's in-app navigation path — once per appearance.
        ZohoSalesIQ.Tracking.setPageTitle(pageTitle)
    }

    private func buildHeaderAndScroll() {
        // Header
        let titleLabel = UILabel()
        titleLabel.text = scaffoldTitle
        titleLabel.font = .systemFont(ofSize: 27, weight: .semibold)
        titleLabel.textColor = DT.Colors.textPrimary
        titleLabel.accessibilityTraits = .header
        titleLabel.numberOfLines = 0

        let titleStack = UIStackView(arrangedSubviews: [titleLabel])
        titleStack.axis = .vertical
        titleStack.spacing = 3

        if navigationController?.viewControllers.first !== self {
            let back = UIButton(type: .system)
            var config = UIButton.Configuration.filled()
            config.image = UIImage(systemName: AppIcon.back)
            config.contentInsets = .zero
            config.baseForegroundColor = DT.Colors.primary
            config.baseBackgroundColor = DT.Colors.tintPrimary
            config.cornerStyle = .medium
            back.configuration = config
            back.addAction(UIAction { [weak self] _ in self?.navigationController?.popViewController(animated: true) }, for: .touchUpInside)
            back.accessibilityLabel = "Go back"
            back.translatesAutoresizingMaskIntoConstraints = false
            back.widthAnchor.constraint(equalToConstant: 36).isActive = true
            back.heightAnchor.constraint(equalToConstant: 36).isActive = true
            let backRow = UIStackView(arrangedSubviews: [back, UIView()])
            backRow.axis = .horizontal
            titleStack.insertArrangedSubview(backRow, at: 0)
            titleStack.setCustomSpacing(9, after: backRow)
        }
        if let scaffoldSubtitle {
            let sub = UILabel()
            sub.text = scaffoldSubtitle
            sub.font = .systemFont(ofSize: 13)
            sub.textColor = DT.Colors.textSecondary
            sub.numberOfLines = 0
            titleStack.addArrangedSubview(sub)
        }

        let headerRow = UIStackView(arrangedSubviews: [titleStack])
        headerRow.axis = .horizontal
        headerRow.alignment = .top
        headerRow.spacing = 8
        if let headerAccessory {
            let spacer = UIView()
            spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
            headerRow.addArrangedSubview(spacer)
            headerRow.addArrangedSubview(headerAccessory)
        }
        headerRow.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headerRow)

        // Scroll + content stack
        let scroll = UIScrollView()
        scroll.showsVerticalScrollIndicator = false
        scroll.keyboardDismissMode = .interactive
        scroll.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)

        contentStack.axis = .vertical
        contentStack.spacing = 16
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(contentStack)

        NSLayoutConstraint.activate([
            headerRow.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 6),
            headerRow.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            headerRow.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            scroll.topAnchor.constraint(equalTo: headerRow.bottomAnchor, constant: 12),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            contentStack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -28),
            contentStack.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -16),
        ])
    }

    // MARK: - Content helpers

    func add(_ view: UIView) { contentStack.addArrangedSubview(view) }

    /// Adds a labeled section: header + content + optional footer, wrapped so the
    /// gap to the section content is 9pt and the outer gap stays 16pt.
    func addSection(_ title: String?, footer: String? = nil, _ content: UIView) {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 9
        if let title {
            let header = SectionHeaderView(title)
            let wrap = UIStackView(arrangedSubviews: [header])
            wrap.isLayoutMarginsRelativeArrangement = true
            wrap.layoutMargins = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: 6)
            stack.addArrangedSubview(wrap)
        }
        stack.addArrangedSubview(content)
        if let footer {
            let label = UILabel()
            label.text = footer
            label.font = .systemFont(ofSize: 12)
            label.textColor = DT.Colors.textSecondary
            label.numberOfLines = 0
            let wrap = UIStackView(arrangedSubviews: [label])
            wrap.isLayoutMarginsRelativeArrangement = true
            wrap.layoutMargins = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: 6)
            stack.addArrangedSubview(wrap)
        }
        contentStack.addArrangedSubview(stack)
    }

    /// A caption line (12 secondary) with 6pt horizontal inset, used under segmented controls.
    func caption(_ text: String) -> UIView {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 12)
        label.textColor = DT.Colors.textSecondary
        label.numberOfLines = 0
        let wrap = UIStackView(arrangedSubviews: [label])
        wrap.isLayoutMarginsRelativeArrangement = true
        wrap.layoutMargins = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: 6)
        return wrap
    }
}
