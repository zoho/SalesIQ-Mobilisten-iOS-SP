//
//  KnowledgeBaseViewController.swift  — Screen 07
//  Browse, search, and drill into self-service articles, categories, and
//  departments (KnowledgeBase, not FAQ).
//

import UIKit
import Mobilisten

private struct RecentArticle { let id: String; let title: String; let category: String }

final class KnowledgeBaseViewController: ScaffoldViewController {

    private let searchField = UITextField()
    private let resourceIdField = FieldView(label: "Resource ID", placeholder: "e.g. a1", autocapitalization: .none)
    private let resultsContainer = UIView()
    private let categoriesContainer = UIView()
    private let departmentsContainer = UIView()
    private let resultBlock = ResultBlockView(label: "Last result")

    private let recentlyViewed: [RecentArticle] = [
        .init(id: "a1", title: "Getting started with live chat", category: "Onboarding"),
        .init(id: "a2", title: "Setting up push notifications", category: "Configuration"),
        .init(id: "a3", title: "Routing chats to departments", category: "Advanced"),
    ]

    init() { super.init(title: "Knowledge Base", subtitle: "Articles, categories, and departments") }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        add(buildSearchBar())
        add(DTButton(title: "Search articles", variant: .secondary, icon: AppIcon.search) { [weak self] in self?.searchArticles() })
        resultsContainer.translatesAutoresizingMaskIntoConstraints = false
        add(resultsContainer)

        let visibility = CardView()
        // Show or hide the articles knowledge base in the SDK UI.
        visibility.addRow(SwitchRowView(title: "Show knowledge base", isOn: true) { ZohoSalesIQ.KnowledgeBase.setVisibility(.articles, enable: $0) })
        // Group articles by category instead of a flat list.
        visibility.addRow(SwitchRowView(title: "Group by category", isOn: true) { ZohoSalesIQ.KnowledgeBase.categorize(.articles, enable: $0) })
        // Merge articles from all departments into one combined list.
        visibility.addRow(SwitchRowView(title: "Combine departments", isOn: false) { ZohoSalesIQ.KnowledgeBase.combineDepartments(.articles, enable: $0) })
        visibility.addRow(ListRowView(title: "Articles enabled?", value: "Check", chevron: true) { [weak self] in
            // Check whether the articles knowledge base is currently enabled.
            let enabled = ZohoSalesIQ.KnowledgeBase.isEnabled(.articles)
            self?.showResult("{\"articlesEnabled\": \(enabled)}")
            Toast.show(enabled ? "Articles enabled" : "Articles disabled")
        })
        addSection("Visibility & behavior", visibility)

        let recent = CardView()
        for article in recentlyViewed {
            recent.addRow(ListRowView(title: article.title, subtitle: article.category,
                                      icon: AppIcon.article, tint: .accent, chevron: true) { [weak self] in self?.open(article.id) })
        }
        addSection("Recently viewed", recent)

        let single = CardView()
        single.addRow(resourceIdField)
        addSection("Single resource", footer: "Fetch one article by ID (getSingleResource) and open its detail.", single)
        add(DTButton(title: "Open resource detail", variant: .secondary) { [weak self] in
            guard let self else { return }
            let id = self.resourceIdField.value.trimmingCharacters(in: .whitespaces)
            guard !id.isEmpty else { Toast.show("Enter a resource ID", tone: .danger); return }
            self.navigationController?.pushViewController(ResourceDetailViewController(resourceID: id), animated: true)
        })

        add(DTButton(title: "Fetch categories", variant: .secondary, icon: AppIcon.knowledgeBase) { [weak self] in self?.fetchCategories() })
        categoriesContainer.translatesAutoresizingMaskIntoConstraints = false
        add(categoriesContainer)

        add(DTButton(title: "Fetch resource departments", variant: .ghost) { [weak self] in self?.fetchDepartments() })
        departmentsContainer.translatesAutoresizingMaskIntoConstraints = false
        add(departmentsContainer)

        resultBlock.isHidden = true
        add(resultBlock)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Cap the "recently viewed" resources shown in the list.
        ZohoSalesIQ.KnowledgeBase.setRecentShowLimit(5)
    }

    private func searchArticles() {
        let key = searchField.text?.trimmingCharacters(in: .whitespaces)
        // Search articles by keyword; pass nil searchKey to list everything.
        ZohoSalesIQ.KnowledgeBase.getResources(.articles, departmentId: nil, parentCategoryId: nil,
                                               searchKey: (key?.isEmpty ?? true) ? nil : key,
                                               page: 1, limit: 25) { [weak self] _, error, list, _ in
            guard let self else { return }
            if let error {
                self.showResult("{\"error\": \"\(error.message)\"}"); Toast.show("Search failed", tone: .danger)
                return
            }
            let resources = list ?? []
            self.showResult("{\"count\": \(resources.count)}")
            let card = CardView()
            if resources.isEmpty {
                card.addRow(ListRowView(title: "No results"))
            } else {
                for resource in resources {
                    let id = resource.id ?? ""
                    card.addRow(ListRowView(title: resource.title ?? "Article", subtitle: "Tap to view details",
                                            icon: AppIcon.article, tint: .accent, chevron: true) { [weak self] in
                        self?.navigationController?.pushViewController(ResourceDetailViewController(resourceID: id), animated: true)
                    })
                }
            }
            self.fill(self.resultsContainer, with: card)
            Toast.show("Found \(resources.count) articles", tone: .success)
        }
    }

    private func fetchCategories() {
        // Fetch the article categories to browse by.
        ZohoSalesIQ.KnowledgeBase.getCategories(.articles) { [weak self] _, error, categories in
            guard let self else { return }
            if let error {
                self.showResult("{\"error\": \"\(error.message)\"}"); Toast.show("Failed to load categories", tone: .danger)
                return
            }
            let list = categories ?? []
            self.showResult("{\"categories\": \(list.count)}")
            let card = CardView()
            if list.isEmpty { card.addRow(ListRowView(title: "No categories")) }
            for cat in list {
                let title = cat.name ?? cat.id ?? "Category"
                let id = cat.id
                card.addRow(ListRowView(title: title, icon: AppIcon.knowledgeBase, tint: .primary, chevron: true) { [weak self] in
                    self?.navigationController?.pushViewController(ResourceListViewController(title: title, categoryId: id), animated: true)
                })
            }
            self.fill(self.categoriesContainer, with: card)
            Toast.show("Categories loaded", tone: .success)
        }
    }

    private func fetchDepartments() {
        // Fetch the departments that own knowledge base resources.
        ZohoSalesIQ.KnowledgeBase.getResourceDepartments { [weak self] error, departments in
            guard let self else { return }
            if let error {
                self.showResult("{\"error\": \"\(error.message)\"}"); Toast.show("Failed to load departments", tone: .danger)
                return
            }
            let list = departments ?? []
            self.showResult("{\"departments\": \(list.count)}")
            let card = CardView()
            if list.isEmpty { card.addRow(ListRowView(title: "No departments")) }
            for dept in list {
                let title = dept.name ?? dept.id ?? "Department"
                let id = dept.id
                card.addRow(ListRowView(title: title, icon: AppIcon.knowledgeBase, tint: .secondary, chevron: true) { [weak self] in
                    self?.navigationController?.pushViewController(ResourceListViewController(title: title, departmentId: id), animated: true)
                })
            }
            self.fill(self.departmentsContainer, with: card)
            Toast.show("Departments loaded", tone: .success)
        }
    }

    private func open(_ id: String) {
        // Open an article's reader UI by ID.
        ZohoSalesIQ.KnowledgeBase.open(.articles, id: id) { [weak self] success, error in
            self?.showResult(error != nil ? "{\"error\": \"\(error!.message)\"}" : "{\"opened\": \(success)}")
        }
    }

    private func fill(_ container: UIView, with view: UIView) {
        container.subviews.forEach { $0.removeFromSuperview() }
        view.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(view)
        NSLayoutConstraint.activate([
            view.topAnchor.constraint(equalTo: container.topAnchor),
            view.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            view.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            view.trailingAnchor.constraint(equalTo: container.trailingAnchor),
        ])
    }

    private func buildSearchBar() -> UIView {
        let container = UIView()
        container.backgroundColor = DT.Colors.card
        container.layer.cornerRadius = DT.Radius.card
        container.layer.borderWidth = 1
        container.layer.borderColor = DT.Colors.border.cgColor
        let icon = UIImageView(image: UIImage(systemName: AppIcon.search))
        icon.tintColor = DT.Colors.textTertiary
        icon.contentMode = .scaleAspectFit
        searchField.placeholder = "Search articles"
        searchField.font = .systemFont(ofSize: 14.5)
        searchField.textColor = DT.Colors.textPrimary
        searchField.autocapitalizationType = .none
        searchField.returnKeyType = .search
        searchField.accessibilityLabel = "Search articles"
        let stack = UIStackView(arrangedSubviews: [icon, searchField])
        stack.axis = .horizontal
        stack.spacing = 10
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(stack)
        NSLayoutConstraint.activate([
            icon.widthAnchor.constraint(equalToConstant: 18),
            icon.heightAnchor.constraint(equalToConstant: 18),
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 11),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -11),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 13),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -13),
        ])
        return container
    }

    private func showResult(_ text: String) {
        resultBlock.setText(text)
        resultBlock.isHidden = false
    }
}
