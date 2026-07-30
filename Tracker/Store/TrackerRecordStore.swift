//
//  TrackerRecordStore.swift
//  Tracker
//
//  Created by Сергей Бушков on 12.07.2026.
//

import CoreData

final class TrackerRecordStore: NSObject {

    weak var delegate: StoreDelegate?

    private let context: NSManagedObjectContext
    private let trackerStore: TrackerStore

    private lazy var fetchedResultsController: NSFetchedResultsController<TrackerRecordCoreData> = {
        let request = TrackerRecordCoreData.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(key: "date", ascending: true)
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
            assertionFailure("Failed to fetch records: \(error)")
        }

        return controller
    }()

    init(context: NSManagedObjectContext) {
        self.context = context
        self.trackerStore = TrackerStore(context: context)
        super.init()
        _ = fetchedResultsController
    }

    func addRecord(_ record: TrackerRecord) throws {
        guard let trackerCoreData = try trackerStore.fetchTrackerCoreData(id: record.trackerID) else {
            throw StoreError.trackerNotFound
        }

        let recordCoreData = TrackerRecordCoreData(context: context)
        recordCoreData.id = UUID()
        recordCoreData.date = Calendar.current.startOfDay(for: record.date)
        recordCoreData.tracker = trackerCoreData

        try saveContext()
    }

    func deleteRecord(_ record: TrackerRecord) throws {
        let request = TrackerRecordCoreData.fetchRequest()
        request.predicate = NSPredicate(
            format: "tracker.id == %@",
            record.trackerID as CVarArg
        )

        let recordsCoreData = try context.fetch(request)
        let calendar = Calendar.current

        recordsCoreData
            .filter { coreData in
                guard let date = coreData.date else { return false }
                return calendar.isDate(date, inSameDayAs: record.date)
            }
            .forEach { context.delete($0) }

        try saveContext()
    }

    func fetchRecords() throws -> [TrackerRecord] {
        let request = TrackerRecordCoreData.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: true)]

        let recordsCoreData = try context.fetch(request)

        return recordsCoreData.compactMap { coreData in
            guard
                let trackerID = coreData.tracker?.id,
                let date = coreData.date
            else {
                return nil
            }

            return TrackerRecord(trackerID: trackerID, date: date)
        }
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

extension TrackerRecordStore: NSFetchedResultsControllerDelegate {

    func controllerDidChangeContent(
        _ controller: NSFetchedResultsController<NSFetchRequestResult>
    ) {
        delegate?.storeDidUpdate()
    }
}
