//
//  Tracker.swift
//  Tracker
//
//  Created by Сергей Бушков on 18.06.2026.
//

import UIKit

struct Tracker {
    let id: UUID
    let title: String
    let color: UIColor
    let emoji: String
    let schedule: [WeekDay]
}

enum WeekDay: Int, CaseIterable {
    
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday
    case sunday
    
    var title: String {
        switch self {
        case .monday: NSLocalizedString("weekday.monday", comment: "")
        case .tuesday: NSLocalizedString("weekday.tuesday", comment: "")
        case .wednesday: NSLocalizedString("weekday.wednesday", comment: "")
        case .thursday: NSLocalizedString("weekday.thursday", comment: "")
        case .friday: NSLocalizedString("weekday.friday", comment: "")
        case .saturday: NSLocalizedString("weekday.saturday", comment: "")
        case .sunday: NSLocalizedString("weekday.sunday", comment: "")
        }
    }

    var shortTitle: String {
        switch self {
        case .monday: NSLocalizedString("weekday.short.monday", comment: "")
        case .tuesday: NSLocalizedString("weekday.short.tuesday", comment: "")
        case .wednesday: NSLocalizedString("weekday.short.wednesday", comment: "")
        case .thursday: NSLocalizedString("weekday.short.thursday", comment: "")
        case .friday: NSLocalizedString("weekday.short.friday", comment: "")
        case .saturday: NSLocalizedString("weekday.short.saturday", comment: "")
        case .sunday: NSLocalizedString("weekday.short.sunday", comment: "")
        }
    }
}

extension WeekDay {
    init?(date: Date, calendar: Calendar = .current) {
        switch calendar.component(.weekday, from: date) {
        case 2: self = .monday
        case 3: self = .tuesday
        case 4: self = .wednesday
        case 5: self = .thursday
        case 6: self = .friday
        case 7: self = .saturday
        case 1: self = .sunday
        default: return nil
        }
    }
}
