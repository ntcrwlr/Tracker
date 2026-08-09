//
//  StatisticsCalculator.swift
//  Tracker
//
//  Created by Сергей Бушков on 08.08.2026.
//

import Foundation

struct StatisticsMetrics {
    let bestPeriod: Int
    let idealDays: Int
    let completedTrackers: Int
    let averageValue: Int

    var isEmpty: Bool {
        completedTrackers == 0
    }
}

enum StatisticsCalculator {

    static func calculate(
        categories: [TrackerCategory],
        records: [TrackerRecord],
        calendar: Calendar = .current
    ) -> StatisticsMetrics {
        let trackers = categories.flatMap(\.trackers)

        let completedTrackers = records.count
        let bestPeriod = bestPeriod(for: trackers, records: records, calendar: calendar)
        let idealDays = idealDaysCount(for: trackers, records: records, calendar: calendar)
        let averageValue = averageCompletionsPerDay(records: records, calendar: calendar)

        return StatisticsMetrics(
            bestPeriod: bestPeriod,
            idealDays: idealDays,
            completedTrackers: completedTrackers,
            averageValue: averageValue
        )
    }

    private static func bestPeriod(
        for trackers: [Tracker],
        records: [TrackerRecord],
        calendar: Calendar
    ) -> Int {
        trackers
            .map { maxStreak(for: $0.id, records: records, calendar: calendar) }
            .max() ?? 0
    }

    private static func maxStreak(
        for trackerID: UUID,
        records: [TrackerRecord],
        calendar: Calendar
    ) -> Int {
        let uniqueDates = records
            .filter { $0.trackerID == trackerID }
            .map { calendar.startOfDay(for: $0.date) }
            .reduce(into: Set<Date>()) { $0.insert($1) }
            .sorted()

        guard let firstDate = uniqueDates.first else { return 0 }

        var maxStreak = 1
        var currentStreak = 1
        var previousDate = firstDate

        for date in uniqueDates.dropFirst() {
            let dayDifference = calendar.dateComponents([.day], from: previousDate, to: date).day ?? 0

            if dayDifference == 1 {
                currentStreak += 1
                maxStreak = max(maxStreak, currentStreak)
            } else if dayDifference > 1 {
                currentStreak = 1
            }

            previousDate = date
        }

        return maxStreak
    }

    private static func idealDaysCount(
        for trackers: [Tracker],
        records: [TrackerRecord],
        calendar: Calendar
    ) -> Int {
        guard !records.isEmpty else { return 0 }

        let normalizedRecords = records.map {
            (trackerID: $0.trackerID, date: calendar.startOfDay(for: $0.date))
        }

        let dates = normalizedRecords.map(\.date)
        guard let startDate = dates.min(), let endDate = dates.max() else { return 0 }

        var idealDays = 0
        var currentDate = startDate

        while currentDate <= endDate {
            let scheduledTrackers = trackersScheduled(on: currentDate, trackers: trackers, calendar: calendar)
            if !scheduledTrackers.isEmpty {
                let completedIDs = Set(
                    normalizedRecords
                        .filter { calendar.isDate($0.date, inSameDayAs: currentDate) }
                        .map(\.trackerID)
                )

                if scheduledTrackers.allSatisfy({ completedIDs.contains($0.id) }) {
                    idealDays += 1
                }
            }

            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else {
                break
            }
            currentDate = nextDate
        }

        return idealDays
    }

    private static func trackersScheduled(
        on date: Date,
        trackers: [Tracker],
        calendar: Calendar
    ) -> [Tracker] {
        guard let weekDay = WeekDay(date: date, calendar: calendar) else { return [] }

        return trackers.filter { tracker in
            tracker.schedule.isEmpty || tracker.schedule.contains(weekDay)
        }
    }

    private static func averageCompletionsPerDay(
        records: [TrackerRecord],
        calendar: Calendar
    ) -> Int {
        guard !records.isEmpty else { return 0 }

        let uniqueDaysCount = Set(
            records.map { calendar.startOfDay(for: $0.date) }
        ).count

        guard uniqueDaysCount > 0 else { return 0 }

        return Int((Double(records.count) / Double(uniqueDaysCount)).rounded())
    }
}
