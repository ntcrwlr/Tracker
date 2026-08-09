//
//  CategoryListViewModel.swift
//  Tracker
//
//  Created by Сергей Бушков on 03.08.2026.
//

import Foundation

struct CategoryCellViewModel {
    let title: String
    let isSelected: Bool
}

final class CategoryListViewModel {

    var onCategoriesChange: (() -> Void)?
    var onSelectionChange: ((String) -> Void)?
    var onError: ((String) -> Void)?

    private let categoryStore: TrackerCategoryStore
    private var categories: [TrackerCategory] = []
    private var selectedCategoryTitle: String?

    init(
        categoryStore: TrackerCategoryStore,
        selectedCategoryTitle: String?
    ) {
        self.categoryStore = categoryStore
        self.selectedCategoryTitle = selectedCategoryTitle
    }

    var numberOfCategories: Int {
        categories.count
    }

    var isEmpty: Bool {
        categories.isEmpty
    }

    func viewDidLoad() {
        fetchCategories()
    }

    func cellViewModel(at index: Int) -> CategoryCellViewModel {
        guard index < categories.count else {
            return CategoryCellViewModel(title: "", isSelected: false)
        }

        let category = categories[index]
        return CategoryCellViewModel(
            title: category.title,
            isSelected: category.title == selectedCategoryTitle
        )
    }

    func didSelectCategory(at index: Int) {
        guard index < categories.count else { return }

        let title = categories[index].title
        selectedCategoryTitle = title
        onCategoriesChange?()
        onSelectionChange?(title)
    }

    func reloadCategories() {
        fetchCategories()
    }

    func addCategory(title: String) {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }

        do {
            try categoryStore.addCategory(title: trimmedTitle)
            fetchCategories()
        } catch {
            onError?(NSLocalizedString("error.saveCategory", comment: ""))
        }
    }

    private func fetchCategories() {
        do {
            categories = try categoryStore.fetchCategories()
            onCategoriesChange?()
        } catch {
            onError?(NSLocalizedString("error.loadCategories", comment: ""))
        }
    }
}
