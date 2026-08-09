//
//  OnboardingContentViewController.swift
//  Tracker
//
//  Created by Сергей Бушков on 30.07.2026.
//

import UIKit

final class OnboardingContentViewController: UIViewController {
    
    private let imageView = UIImageView()
    private let titleLabel = UILabel()
    
    var page: OnboardingPage?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = AppDesign.backgroundMain
        
        setupImageView()
        setupTitle()
        applyAppearance()
        
        imageView.image = page?.image
        titleLabel.text = page?.title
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
        titleLabel.textColor = AppDesign.labelPrimary
    }
    
    private func setupImageView() {
        
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        
        view.addSubview(imageView)
        
        NSLayoutConstraint.activate([
            
            imageView.topAnchor.constraint(equalTo: view.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupTitle() {
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.numberOfLines = 0
        titleLabel.textAlignment = .center
        titleLabel.font = .systemFont(ofSize: 32, weight: .bold)
        titleLabel.textColor = AppDesign.labelPrimary
        
        view.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            titleLabel.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -304)
        ])
    }
    
    
}
