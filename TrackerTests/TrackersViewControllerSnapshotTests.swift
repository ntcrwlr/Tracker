//
//  TrackersViewControllerSnapshotTests.swift
//  Tracker
//
//  Created by Сергей Бушков on 08.08.2026.
//

import XCTest
import SnapshotTesting
@testable import Tracker

final class TrackersViewControllerSnapshotTests: XCTestCase {

    func testTrackersViewControllerLight() {
        let viewController = TrackersViewController()
        
        assertSnapshot(
            of: viewController,
            as: .image(traits: .init(userInterfaceStyle: .light))
        )
    }
    
    func testTrackersViewControllerDark() {
        let viewController = TrackersViewController()
        
        assertSnapshot(
            of: viewController,
            as: .image(traits: .init(userInterfaceStyle: .dark))
        )
    }
}
