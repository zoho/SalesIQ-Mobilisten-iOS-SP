//
//  KnowledgeBaseScreen.swift  — Screen 07
//  Browse, search, and drill into self-service articles, categories, and
//  departments (KnowledgeBase, not FAQ).
//

import SwiftUI
import Mobilisten

private struct RecentArticle: Identifiable {
    let id: String
    let title: String
    let category: String
}

struct KnowledgeBaseScreen: View {
    @State private var search = ""
    @State private var resourceId = ""
    @State private var showKnowledgeBase = true
    @State private var groupByCategory = true
    @State private var combineDepartments = false
    @State private var searchResults: [SIQKnowledgeBaseResource] = []
    @State private var categories: [SIQKnowledgeBaseCategory] = []
    @State private var departments: [SIQResourceDepartment] = []
    @State private var result: String?

    private let recentlyViewed: [RecentArticle] = [
        .init(id: "a1", title: "Getting started with live chat", category: "Onboarding"),
        .init(id: "a2", title: "Setting up push notifications", category: "Configuration"),
        .init(id: "a3", title: "Routing chats to departments", category: "Advanced"),
    ]

    var body: some View {
        ScreenScaffold(title: "Knowledge Base", subtitle: "Articles, categories, and departments") {
            HStack(spacing: 10) {
                Image(systemName: AppIcon.search).font(.system(size: 16)).foregroundColor(.dt.textTertiary)
                TextField("Search articles", text: $search)
                    .font(.system(size: 14.5)).foregroundColor(.dt.textPrimary)
                    .onSubmit(searchArticles)
                    .accessibilityLabel("Search articles")
            }
            .padding(.horizontal, 13).padding(.vertical, 11)
            .background(
                RoundedRectangle(cornerRadius: DT.Radius.card).fill(Color.dt.card)
                    .overlay(RoundedRectangle(cornerRadius: DT.Radius.card).stroke(Color.dt.border, lineWidth: 1))
            )

            DTButton(title: "Search articles", variant: .secondary, icon: AppIcon.search, action: searchArticles)

            if !searchResults.isEmpty {
                DTSection(title: "Results") {
                    Card {
                        ForEach(Array(searchResults.enumerated()), id: \.offset) { index, resource in
                            if index > 0 { Hairline() }
                            NavigationLink(destination: ResourceDetailScreen(
                                resourceID: resource.id ?? "", title: resource.title ?? "Article", category: "")) {
                                ListRow(title: resource.title ?? "Article", subtitle: "Tap to view details",
                                        icon: AppIcon.article, tint: .accent, chevron: true)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            DTSection(title: "Visibility & behavior") {
                Card {
                    SwitchRow(title: "Show knowledge base", isOn: $showKnowledgeBase)
                    Hairline()
                    SwitchRow(title: "Group by category", isOn: $groupByCategory)
                    Hairline()
                    SwitchRow(title: "Combine departments", isOn: $combineDepartments)
                    Hairline()
                    ListRow(title: "Articles enabled?", value: "Check", chevron: true, onTap: checkEnabled)
                }
            }

            DTSection(title: "Recently viewed") {
                Card {
                    ForEach(Array(recentlyViewed.enumerated()), id: \.element.id) { index, article in
                        if index > 0 { Hairline() }
                        ListRow(title: article.title, subtitle: article.category,
                                icon: AppIcon.article, tint: .accent, chevron: true) { open(article.id) }
                    }
                }
            }

            DTSection(title: "Single resource", footer: "Fetch one article by ID (getSingleResource) and open its detail.") {
                Card {
                    DTField(label: "Resource ID", text: $resourceId, placeholder: "e.g. a1", autocapitalization: .never)
                }
                NavigationLink(destination: ResourceDetailScreen(
                    resourceID: resourceId.trimmingCharacters(in: .whitespaces),
                    title: "Article", category: "")) {
                    DTButtonLabel(title: "Open resource detail", variant: .secondary)
                }
                .disabled(resourceId.trimmingCharacters(in: .whitespaces).isEmpty)
            }

            DTButton(title: "Fetch categories", variant: .secondary, icon: AppIcon.knowledgeBase, action: fetchCategories)

            if !categories.isEmpty {
                DTSection(title: "Categories") {
                    Card {
                        ForEach(Array(categories.enumerated()), id: \.offset) { index, cat in
                            if index > 0 { Hairline() }
                            NavigationLink(destination: ResourceListScreen(
                                title: cat.name ?? "Category", categoryId: cat.id)) {
                                ListRow(title: cat.name ?? cat.id ?? "Category",
                                        icon: AppIcon.knowledgeBase, tint: .primary, chevron: true)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            DTButton(title: "Fetch resource departments", variant: .ghost, action: fetchDepartments)

            if !departments.isEmpty {
                DTSection(title: "Departments") {
                    Card {
                        ForEach(Array(departments.enumerated()), id: \.offset) { index, dept in
                            if index > 0 { Hairline() }
                            NavigationLink(destination: ResourceListScreen(
                                title: dept.name ?? "Department", departmentId: dept.id)) {
                                ListRow(title: dept.name ?? dept.id ?? "Department",
                                        icon: AppIcon.knowledgeBase, tint: .secondary, chevron: true)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            if let result { ResultBlock(label: "Last result", text: result) }
        }
        .onAppear {
            // Report the current screen name to the SDK for visitor tracking.
            ZohoSalesIQ.Tracking.setPageTitle("Knowledge Base")
            // Cap the "recently viewed" resources shown in the list.
            ZohoSalesIQ.KnowledgeBase.setRecentShowLimit(5)
        }
        // Show or hide the articles knowledge base.
        .onChange(of: showKnowledgeBase) { ZohoSalesIQ.KnowledgeBase.setVisibility(.articles, enable: $0) }
        // Toggle grouping articles by category.
        .onChange(of: groupByCategory) { ZohoSalesIQ.KnowledgeBase.categorize(.articles, enable: $0) }
        // Toggle merging articles from all departments into one list.
        .onChange(of: combineDepartments) { ZohoSalesIQ.KnowledgeBase.combineDepartments(.articles, enable: $0) }
    }

    private func open(_ id: String) {
        // Open a single article by ID in the SDK's resource viewer.
        ZohoSalesIQ.KnowledgeBase.open(.articles, id: id) { success, error in
            if let error { result = "{\"error\": \"\(error.message)\"}" }
            else { result = "{\"opened\": \(success)}" }
        }
    }

    private func searchArticles() {
        // Fetch a page of articles, optionally filtered by a search term.
        ZohoSalesIQ.KnowledgeBase.getResources(.articles, departmentId: nil, parentCategoryId: nil,
                                               searchKey: search.isEmpty ? nil : search,
                                               page: 1, limit: 25) { success, error, list, _ in
            if let error {
                result = "{\"error\": \"\(error.message)\"}"
                ToastCenter.shared.show("Search failed", tone: .danger)
            } else {
                searchResults = list ?? []
                result = EventsStore.stringify(["query": search, "count": searchResults.count])
                ToastCenter.shared.show("Found \(searchResults.count) articles", tone: .success)
            }
        }
    }

    private func checkEnabled() {
        // Check whether the articles knowledge base is currently enabled.
        let enabled = ZohoSalesIQ.KnowledgeBase.isEnabled(.articles)
        result = EventsStore.stringify(["articlesEnabled": enabled])
        ToastCenter.shared.show(enabled ? "Articles enabled" : "Articles disabled")
    }

    private func fetchCategories() {
        // Fetch the list of article categories.
        ZohoSalesIQ.KnowledgeBase.getCategories(.articles) { success, error, list in
            if let error {
                result = "{\"error\": \"\(error.message)\"}"
                ToastCenter.shared.show("Failed to load categories", tone: .danger)
            } else {
                categories = list ?? []
                result = EventsStore.stringify(["categories": categories.count])
                ToastCenter.shared.show("Categories loaded", tone: .success)
            }
        }
    }

    private func fetchDepartments() {
        // Fetch the list of departments that own knowledge base resources.
        ZohoSalesIQ.KnowledgeBase.getResourceDepartments { error, list in
            if let error {
                result = "{\"error\": \"\(error.message)\"}"
                ToastCenter.shared.show("Failed to load departments", tone: .danger)
            } else {
                departments = list ?? []
                result = EventsStore.stringify(["departments": departments.count])
                ToastCenter.shared.show("Departments loaded", tone: .success)
            }
        }
    }
}
