//
//  OnboardingViewController.swift
//  Tracker
//
//  Created by Сергей Бушков on 30.07.2026.
//

import UIKit

final class OnboardingViewController: UIViewController {

    private enum Constants {
        static let hasSeenOnboardingKey = "hasSeenOnboarding"
    }

    var onFinish: (() -> Void)?

    // MARK: - UI

    private let pageControl: UIPageControl = {
        let control = UIPageControl()
        control.numberOfPages = 2
        control.currentPage = 0
        control.currentPageIndicatorTintColor = .black
        control.pageIndicatorTintColor = .lightGray
        control.translatesAutoresizingMaskIntoConstraints = false
        return control
    }()

    private let actionButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Вот это технологии!", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .black
        button.layer.cornerRadius = 16
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let pageViewController = OnboardingPageViewController(
        transitionStyle: .scroll,
        navigationOrientation: .horizontal
    )

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .white

        setupPageViewController()
        setupButton()
        setupPageControl()

        actionButton.addTarget(
            self,
            action: #selector(buttonTapped),
            for: .touchUpInside
        )
    }

    // MARK: - Setup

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
            actionButton.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -84),
            actionButton.heightAnchor.constraint(equalToConstant: 60)

        ])
    }

    // MARK: - Actions

    @objc
    private func buttonTapped() {

        UserDefaults.standard.set(true, forKey: Constants.hasSeenOnboardingKey)
        onFinish?()
    }
}

// MARK: - OnboardingPageDelegate

extension OnboardingViewController: OnboardingPageDelegate {

    func didUpdatePage(index: Int) {
        pageControl.currentPage = index
    }
}
