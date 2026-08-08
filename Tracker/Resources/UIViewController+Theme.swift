//
//  UIViewController+Theme.swift
//  Tracker
//
//  Created by Сергей Бушков on 08.08.2026.
//

import UIKit

extension UIViewController {

    func applyNavigationBarAppearance() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = AppDesign.backgroundMain
        appearance.shadowColor = .clear

        guard let navigationBar = navigationController?.navigationBar else { return }

        navigationBar.standardAppearance = appearance
        navigationBar.scrollEdgeAppearance = appearance
        navigationBar.compactAppearance = appearance
        navigationBar.compactScrollEdgeAppearance = appearance
        navigationBar.tintColor = AppDesign.labelPrimary
    }

    func applyStatusBarForTheme() {
        setNeedsStatusBarAppearanceUpdate()
    }
}

extension UILabel {

    func applyPrimaryStyle(font: UIFont) {
        self.font = font
        textColor = AppDesign.labelPrimary
    }
}
