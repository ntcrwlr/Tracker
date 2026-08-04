//
//  CoreDataStack.swift
//  Tracker
//
//  Created by Сергей Бушков on 12.07.2026.
//

import CoreData

final class CoreDataStack {

    static let shared = CoreDataStack()

    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "Tracker")
        let description = container.persistentStoreDescriptions.first
        description?.shouldMigrateStoreAutomatically = true
        description?.shouldInferMappingModelAutomatically = true

        var loadError: Error?
        container.loadPersistentStores { _, error in
            loadError = error
        }

        if let loadError, let storeURL = description?.url {
            try? FileManager.default.removeItem(at: storeURL)
            let shmURL = URL(fileURLWithPath: storeURL.path + "-shm")
            let walURL = URL(fileURLWithPath: storeURL.path + "-wal")
            try? FileManager.default.removeItem(at: shmURL)
            try? FileManager.default.removeItem(at: walURL)

            container.loadPersistentStores { _, retryError in
                if let retryError {
                    fatalError("Failed to load persistent stores: \(retryError). Previous error: \(loadError)")
                }
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return container
    }()

    var context: NSManagedObjectContext {
        persistentContainer.viewContext
    }

    func saveContext() {
        let context = persistentContainer.viewContext
        guard context.hasChanges else { return }

        do {
            try context.save()
        } catch {
            assertionFailure("Failed to save context: \(error)")
        }
    }
}
