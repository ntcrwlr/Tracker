//
//  OnboardingViewController.swift
//  Tracker
//
//  Created by Сергей Бушков on 30.07.2026.
//

import UIKit

final class OnboardingViewController: UIViewController {

    var onFinish: (() -> Void)?

    private let pageControl: UIPageControl = {
        let control = UIPageControl()
        control.numberOfPages = 2
        control.currentPage = 0
        control.currentPageIndicatorTintColor = AppDesign.labelPrimary
        control.pageIndicatorTintColor = AppDesign.searchPlaceholder
        control.translatesAutoresizingMaskIntoConstraints = false
        return control
    }()

    private let actionButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(NSLocalizedString("onboarding.button", comment: ""), for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .black
        button.layer.cornerRadius = 16
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let pageViewController = OnboardingPageViewController(
        transitionStyle: .scroll,
        navigationOrientation: .horizontal
    )

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = AppDesign.backgroundMain

        setupPageViewController()
        setupButton()
        setupPageControl()
        applyAppearance()

        view.bringSubviewToFront(pageControl)
        view.bringSubviewToFront(actionButton)

        actionButton.addTarget(
            self,
            action: #selector(buttonTapped),
            for: .touchUpInside
        )
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)

        guard traitCollection.hasDifferentColorAppearance(comparedTo: previousTraitCollection) else {
            return
        }

        applyAppearance()
    }

    private func applyAppearance() {
        view.backgroundColor = AppDesign.backgroundMain
        pageControl.currentPageIndicatorTintColor = AppDesign.labelPrimary
        pageControl.pageIndicatorTintColor = AppDesign.searchPlaceholder
    }

    private func setupPageViewController() {
        addChild(pageViewController)
        view.addSubview(pageViewController.view)

        pageViewController.view.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            pageViewController.view.topAnchor.constraint(equalTo: view.topAnchor),
            pageViewController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            pageViewController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            pageViewController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        pageViewController.didMove(toParent: self)
        pageViewController.onboardingDelegate = self
    }

    private func setupPageControl() {
        view.addSubview(pageControl)

        NSLayoutConstraint.activate([
            pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            pageControl.bottomAnchor.constraint(equalTo: actionButton.topAnchor, constant: -24)
        ])
    }

    private func setupButton() {
        view.addSubview(actionButton)

        NSLayoutConstraint.activate([
            actionButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            actionButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            actionButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            actionButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }

    @objc
    private func buttonTapped() {
        UserDefaults.standard.set(true, forKey: SceneDelegate.hasSeenOnboardingKey)
        onFinish?()
    }
}

extension OnboardingViewController: OnboardingPageDelegate {

    func didUpdatePage(index: Int) {
        pageControl.currentPage = index
    }
}
