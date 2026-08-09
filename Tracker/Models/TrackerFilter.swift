//
//  TrackerFilter.swift
//  Tracker
//
//  Created by Сергей Бушков on 08.08.2026.
//

import Foundation

enum TrackerFilter: Equatable {
    case all
    case completed
    case incomplete

    var isActive: Bool {
        switch self {
        case .all:
            return false
        case .completed, .incomplete:
            return true
        }
    }
}

enum FilterListOption: Int, CaseIterable {
    case all
    case today
    case completed
    case incomplete

    var title: String {
        switch self {
        case .all:
            return NSLocalizedString("filters.all", comment: "")
        case .today:
            return NSLocalizedString("filters.today", comment: "")
        case .completed:
            return NSLocalizedString("filters.completed", comment: "")
        case .incomplete:
            return NSLocalizedString("filters.incomplete", comment: "")
        }
    }

    func showsCheckmark(for currentFilter: TrackerFilter) -> Bool {
        switch self {
        case .completed:
            return currentFilter == .completed
        case .incomplete:
            return currentFilter == .incomplete
        case .all, .today:
            return false
        }
    }
}
