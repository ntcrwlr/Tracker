//
//  TrackerCategoryStore.swift
//  Tracker
//
//  Created by Сергей Бушков on 12.07.2026.
//

import CoreData

final class TrackerCategoryStore: NSObject {

    weak var delegate: StoreDelegate?

    private let context: NSManagedObjectContext
    private let trackerStore: TrackerStore

    private lazy var fetchedResultsController: NSFetchedResultsController<TrackerCategoryCoreData> = {
        let request = TrackerCategoryCoreData.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(key: "title", ascending: true)
        ]

        let controller = NSFetchedResultsController(
            fetchRequest: request,
            managedObjectContext: context,
            sectionNameKeyPath: nil,
            cacheName: nil
        )
        controller.delegate = self

        do {
            try controller.performFetch()
        } catch {
            assertionFailure("Failed to fetch categories: \(error)")
        }

        return controller
    }()

    init(context: NSManagedObjectContext) {
        self.context = context
        self.trackerStore = TrackerStore(context: context)
        super.init()
        _ = fetchedResultsController
    }

    func fetchCategories() throws -> [TrackerCategory] {
        let request = TrackerCategoryCoreData.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "title", ascending: true)]

        let categoriesCoreData = try context.fetch(request)

        return try categoriesCoreData.map { categoryCoreData in
            let trackers = try (categoryCoreData.trackers as? Set<TrackerCoreData> ?? [])
                .sorted { ($0.title ?? "") < ($1.title ?? "") }
                .map { try trackerStore.tracker(from: $0) }

            return TrackerCategory(
                title: categoryCoreData.title ?? "",
                trackers: trackers
            )
        }
    }

    func addTracker(_ tracker: Tracker, toCategoryTitle title: String) throws {
        let categoryCoreData = try fetchOrCreateCategory(title: title)
        try trackerStore.addTracker(tracker, to: categoryCoreData)
    }

    func updateTracker(_ tracker: Tracker, toCategoryTitle title: String) throws {
        let categoryCoreData = try fetchOrCreateCategory(title: title)
        try trackerStore.updateTracker(tracker, category: categoryCoreData)
    }

    func deleteTracker(id: UUID) throws {
        try trackerStore.deleteTracker(id: id)
    }

    func addCategory(_ category: TrackerCategory) throws {
        let categoryCoreData = try fetchOrCreateCategory(title: category.title)

        for tracker in category.trackers {
            try trackerStore.addTracker(tracker, to: categoryCoreData)
        }
    }

    func addCategory(title: String) throws {
        _ = try fetchOrCreateCategory(title: title)
    }

    private func fetchOrCreateCategory(title: String) throws -> TrackerCategoryCoreData {
        let request = TrackerCategoryCoreData.fetchRequest()
        request.predicate = NSPredicate(format: "title == %@", title)
        request.fetchLimit = 1

        if let existingCategory = try context.fetch(request).first {
            return existingCategory
        }

        let categoryCoreData = TrackerCategoryCoreData(context: context)
        categoryCoreData.title = title
        try saveContext()
        return categoryCoreData
    }

    private func saveContext() throws {
        guard context.hasChanges else { return }

        do {
            try context.save()
        } catch {
            context.rollback()
            throw StoreError.saveFailed
        }
    }
}

extension TrackerCategoryStore: NSFetchedResultsControllerDelegate {

    func controllerDidChangeContent(
        _ controller: NSFetchedResultsController<NSFetchRequestResult>
    ) {
        delegate?.storeDidUpdate()
    }
}
