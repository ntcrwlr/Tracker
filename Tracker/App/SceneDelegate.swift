//
//  SceneDelegate.swift
//  Tracker
//
//  Created by Сергей Бушков on 07.06.2026.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    private enum Constants {
        static let hasSeenOnboardingKey = "hasSeenOnboarding"
    }

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let window = UIWindow(windowScene: windowScene)
        self.window = window

        if UserDefaults.standard.bool(forKey: Constants.hasSeenOnboardingKey) {
            window.rootViewController = makeTabBarController()
        } else {
            window.rootViewController = makeOnboardingViewController()
        }

        window.makeKeyAndVisible()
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
            title: "Трекеры",
            systemImageName: AppSymbol.trackers
        )
        
        let statisticsViewController = StatisticsViewController()
        statisticsViewController.tabBarItem = makeTabBarItem(
            title: "Статистика",
            imageName: AppSymbol.statistics
        )
        
        let tabBarController = UITabBarController()
        tabBarController.viewControllers = [
            UINavigationController(rootViewController: trackersViewController),
            UINavigationController(rootViewController: statisticsViewController)
        ]
        
        configureTabBarAppearance(tabBarController.tabBar)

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

    private func configureTabBarAppearance(_ tabBar: UITabBar) {
        let selectedColor = UIColor(red: 0.216, green: 0.447, blue: 0.898, alpha: 1)
        let unselectedColor = UIColor(red: 0.682, green: 0.686, blue: 0.706, alpha: 1)

        tabBar.tintColor = selectedColor
        tabBar.unselectedItemTintColor = unselectedColor
        tabBar.backgroundColor = .white

        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .white
        appearance.shadowColor = UIColor(red: 0.827, green: 0.827, blue: 0.827, alpha: 1)

        [appearance.stackedLayoutAppearance, appearance.inlineLayoutAppearance, appearance.compactInlineLayoutAppearance].forEach { itemAppearance in
            itemAppearance.normal.iconColor = unselectedColor
            itemAppearance.selected.iconColor = selectedColor
        }

        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
    }
}
