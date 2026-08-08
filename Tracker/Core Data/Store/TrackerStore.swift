//
//  TrackerStore.swift
//  Tracker
//
//  Created by Сергей Бушков on 12.07.2026.
//

import CoreData
import UIKit

final class TrackerStore: NSObject {

    weak var delegate: StoreDelegate?

    private let context: NSManagedObjectContext

    private lazy var fetchedResultsController: NSFetchedResultsController<TrackerCoreData> = {
        let request = TrackerCoreData.fetchRequest()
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
            assertionFailure("Failed to fetch trackers: \(error)")
        }

        return controller
    }()

    init(context: NSManagedObjectContext) {
        self.context = context
        super.init()
        _ = fetchedResultsController
    }

    func addTracker(_ tracker: Tracker, to category: TrackerCategoryCoreData) throws {
        let trackerCoreData = TrackerCoreData(context: context)
        trackerCoreData.id = tracker.id
        trackerCoreData.title = tracker.title
        trackerCoreData.emoji = tracker.emoji
        trackerCoreData.colorHex = colorHex(from: tracker.color)
        trackerCoreData.schedule = scheduleString(from: tracker.schedule)
        trackerCoreData.category = category
        try saveContext()
    }

    func updateTracker(_ tracker: Tracker, category: TrackerCategoryCoreData) throws {
        guard let trackerCoreData = try fetchTrackerCoreData(id: tracker.id) else {
            throw StoreError.trackerNotFound
        }

        trackerCoreData.title = tracker.title
        trackerCoreData.emoji = tracker.emoji
        trackerCoreData.colorHex = colorHex(from: tracker.color)
        trackerCoreData.schedule = scheduleString(from: tracker.schedule)
        trackerCoreData.category = category
        try saveContext()
    }

    func deleteTracker(id: UUID) throws {
        guard let trackerCoreData = try fetchTrackerCoreData(id: id) else {
            throw StoreError.trackerNotFound
        }

        context.delete(trackerCoreData)
        try saveContext()
    }

    func fetchTrackerCoreData(id: UUID) throws -> TrackerCoreData? {
        let request = TrackerCoreData.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    func tracker(from coreData: TrackerCoreData) throws -> Tracker {
        guard
            let id = coreData.id,
            let title = coreData.title,
            let emoji = coreData.emoji,
            let colorHex = coreData.colorHex,
            let schedule = coreData.schedule
        else {
            throw StoreError.decodingErrorInvalidColor
        }

        return Tracker(
            id: id,
            title: title,
            color: color(from: colorHex),
            emoji: emoji,
            schedule: weekDays(from: schedule)
        )
    }

    private func scheduleString(from schedule: [WeekDay]) -> String {
        schedule.map { String($0.rawValue) }.joined(separator: ",")
    }

    private func weekDays(from value: String) -> [WeekDay] {
        value
            .split(separator: ",")
            .compactMap { Int($0) }
            .compactMap { WeekDay(rawValue: $0) }
    }

    private func colorHex(from color: UIColor) -> String {
        let resolvedColor = color.resolvedColor(with: .current)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0

        guard resolvedColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            return "#007AFF"
        }

        return String(
            format: "#%02X%02X%02X",
            Int(red * 255),
            Int(green * 255),
            Int(blue * 255)
        )
    }

    private func color(from hex: String) -> UIColor {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        guard hexSanitized.count == 6,
              let rgb = UInt64(hexSanitized, radix: 16) else {
            return .systemBlue
        }

        return UIColor(
            red: CGFloat((rgb & 0xFF0000) >> 16) / 255,
            green: CGFloat((rgb & 0x00FF00) >> 8) / 255,
            blue: CGFloat(rgb & 0x0000FF) / 255,
            alpha: 1
        )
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

extension TrackerStore: NSFetchedResultsControllerDelegate {

    func controllerDidChangeContent(
        _ controller: NSFetchedResultsController<NSFetchRequestResult>
    ) {
        delegate?.storeDidUpdate()
    }
}
