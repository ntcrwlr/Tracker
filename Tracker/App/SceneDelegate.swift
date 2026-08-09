//
//  SceneDelegate.swift
//  Tracker
//
//  Created by Сергей Бушков on 07.06.2026.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    static let hasSeenOnboardingKey = "hasSeenOnboarding"

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let window = UIWindow(windowScene: windowScene)
        self.window = window

        if UserDefaults.standard.bool(forKey: Self.hasSeenOnboardingKey) {
            window.rootViewController = makeTabBarController()
        } else {
            window.rootViewController = makeOnboardingViewController()
        }

        window.makeKeyAndVisible()
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        refreshTabBarLocalizedTitles()
    }

    private func refreshTabBarLocalizedTitles() {
        guard let tabBarController = window?.rootViewController as? UITabBarController,
              let viewControllers = tabBarController.viewControllers,
              viewControllers.count >= 2 else {
            return
        }

        viewControllers[0].tabBarItem.title = NSLocalizedString("trackers.title", comment: "")
        viewControllers[1].tabBarItem.title = NSLocalizedString("tab.statistics", comment: "")
    }

    private func makeOnboardingViewController() -> UIViewController {
        let onboardingViewController = OnboardingViewController()
        onboardingViewController.onFinish = { [weak self] in
            self?.showMainInterface()
        }
        return onboardingViewController
    }

    private func showMainInterface() {
        guard let window else { return }

        window.rootViewController = makeTabBarController()
        UIView.transition(
            with: window,
            duration: 0.3,
            options: .transitionCrossDissolve,
            animations: nil
        )
    }

    private func makeTabBarController() -> UITabBarController {
        let trackersViewController = TrackersViewController()
        trackersViewController.tabBarItem = makeTabBarItem(
            title: NSLocalizedString("trackers.title", comment: ""),
            systemImageName: AppSymbol.trackers
        )
        
        let statisticsViewController = StatisticsViewController()
        statisticsViewController.tabBarItem = makeTabBarItem(
            title: NSLocalizedString("tab.statistics", comment: ""),
            imageName: AppSymbol.statistics
        )
        
        let tabBarController = UITabBarController()
        tabBarController.viewControllers = [
            UINavigationController(rootViewController: trackersViewController),
            UINavigationController(rootViewController: statisticsViewController)
        ]
        
        AppDesign.configureTabBarAppearance(tabBarController.tabBar)

        return tabBarController
    }

    private func makeTabBarItem(title: String, systemImageName: String) -> UITabBarItem {
        UITabBarItem(
            title: title,
            image: UIImage(systemName: systemImageName),
            selectedImage: UIImage(systemName: systemImageName)
        )
    }

    private func makeTabBarItem(title: String, imageName: String) -> UITabBarItem {
        UITabBarItem(
            title: title,
            image: UIImage(named: imageName),
            selectedImage: UIImage(named: imageName)
        )
    }
}
