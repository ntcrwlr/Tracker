//
//  NewCategoryViewModel.swift
//  Tracker
//
//  Created by Сергей Бушков on 03.08.2026.
//

import Foundation

final class NewCategoryViewModel {

    var onDoneButtonStateChange: ((Bool) -> Void)?
    var onCategoryAdded: (() -> Void)?
    var onError: ((String) -> Void)?

    private let categoryStore: TrackerCategoryStore
    private var categoryTitle = ""

    init(categoryStore: TrackerCategoryStore) {
        self.categoryStore = categoryStore
    }

    func updateTitle(_ title: String) {
        categoryTitle = title
        let isEnabled = !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        onDoneButtonStateChange?(isEnabled)
    }

    func saveCategory() {
        let trimmedTitle = categoryTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }

        do {
            try categoryStore.addCategory(title: trimmedTitle)
            onCategoryAdded?()
        } catch {
            onError?(NSLocalizedString("error.saveCategory", comment: ""))
        }
    }
}
