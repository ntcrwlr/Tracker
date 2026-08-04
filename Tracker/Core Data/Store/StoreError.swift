//
//  StoreError.swift
//  Tracker
//
//  Created by Сергей Бушков on 12.07.2026.
//

import Foundation

enum StoreError: Error {
    case decodingErrorInvalidSchedule
    case decodingErrorInvalidColor
    case trackerNotFound
    case saveFailed
}
