//
//  AppDelegate.swift
//  Tracker
//
//  Created by Сергей Бушков on 07.06.2026.
//

import UIKit
import AppMetricaCore

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        _ = CoreDataStack.shared.persistentContainer
        
        let configuration = AppMetricaConfiguration(
            apiKey: "46871b14-a3d5-4041-a41b-44519a06f99d"
        )

        if let configuration {
            AppMetrica.activate(with: configuration)
        }
        
        return true
    }

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(
        _ application: UIApplication,
        didDiscardSceneSessions sceneSessions: Set<UISceneSession>
    ) {}
}
